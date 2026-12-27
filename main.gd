extends Node

enum Phase { INTRO, IDLE, WINDUP, PITCH, FLIGHT, RESULT, SHOP }

const CONTACT := Vector3(0.15, 1.02, 0.1)

var world: World
var batter: Batter
var pitcher: Pitcher
var ball: Ball
var cam: CamRig
var hud: HUD
var shop: Shop

var phase: Phase = Phase.INTRO
var t := 0.0
var idle_delay := 1.2
var pitch_T := 1.2
var pitch_p := 0.0
var swung := false
var flight_t := 0.0
var result_t := 0.0
var target_hit := false
var wall_bonus := 0
var hit_q := 0
var hit_crit := false
var slow := false
var last_dist := 0.0


func _ready() -> void:
	randomize()

	# Камера первой — гарантируем, что 3D вообще рендерится.
	cam = CamRig.new()
	add_child(cam)
	cam.current = true

	world = World.new()
	add_child(world)

	batter = Batter.new()
	add_child(batter)

	pitcher = Pitcher.new()
	add_child(pitcher)

	ball = Ball.new()
	add_child(ball)
	ball.setup(Game.ball_def())
	ball.landed.connect(_on_landed)
	ball.bounced.connect(_on_bounce)
	ball.wall_hit.connect(_on_wall)
	ball.reset()

	var l1 := CanvasLayer.new()
	l1.layer = 1
	add_child(l1)
	hud = HUD.new()
	l1.add_child(hud)

	var l2 := CanvasLayer.new()
	l2.layer = 2
	add_child(l2)
	shop = Shop.new()
	l2.add_child(shop)

	hud.swing_pressed.connect(_swing)
	hud.next_pressed.connect(_next)
	hud.shop_pressed.connect(_open_shop)
	hud.mute_pressed.connect(_toggle_mute)
	hud.start_pressed.connect(_start)
	shop.closed.connect(_close_shop)
	Game.changed.connect(_on_game_changed)

	_on_game_changed()

	if Game.seen_intro:
		phase = Phase.IDLE
		t = 0.0
		hud.hide_intro()
	else:
		phase = Phase.INTRO
		hud.show_intro()

	hud.set_phase(phase)

	# Пересчёт раскладки после первого кадра, когда вьюпорт уже имеет размер.
	call_deferred("_relayout")


func _relayout() -> void:
	hud.apply_layout()


func _process(dt: float) -> void:
	t += dt
	match phase:
		Phase.IDLE:
			if t >= idle_delay:
				_windup()
		Phase.WINDUP:
			pitcher.set_charge(minf(t / 0.9, 1.0))
			hud.set_marker(0.0)
			if t >= 0.9:
				_pitch()
		Phase.PITCH:
			pitch_p = t / pitch_T
			var mp := pitcher.muzzle()
			var pos := mp + (CONTACT - mp) * pitch_p
			pos.y += sin(clampf(pitch_p, 0.0, 1.0) * PI) * 0.35
			ball.global_position = pos
			hud.set_marker(pitch_p)
			if pitch_p >= 1.22:
				_miss()
		Phase.FLIGHT:
			flight_t += dt
			hud.update_flight(ball.distance(), ball.velocity.length(), ball.global_position.y)
			if not target_hit and ball.distance() >= Game.target():
				target_hit = true
				Sfx.play("target", -4)
				hud.toast("ЦЕЛЬ ПРОБИТА! +75 монет", DB.P.acid)
				world.flash_target()
			if flight_t > 15.0:
				_finalize()
		Phase.RESULT:
			result_t += dt


func _windup() -> void:
	phase = Phase.WINDUP
	t = 0.0
	swung = false
	hud.set_phase(phase)
	hud.setup_timing(Game.stats())
	ball.visible = true
	ball.blob.visible = true
	ball.state = Ball.St.PITCH
	ball.global_position = pitcher.muzzle()
	cam.pitch_view()
	Sfx.play("charge", -14)


func _pitch() -> void:
	phase = Phase.PITCH
	t = 0.0
	var s := Game.stats()
	pitch_T = 17.2 / (Game.pitch_speed() * s.pitch_mult)
	pitcher.fire()
	Sfx.play("pitch", -6)
	hud.set_phase(phase)


func _swing() -> void:
	if phase != Phase.PITCH or swung:
		return
	swung = true
	batter.swing()
	Sfx.play("whoosh", -7)
	var s := Game.stats()
	var err := absf(pitch_p - 1.0)
	if err <= s.w_ok:
		var q := 0
		if err <= s.w_perfect:
			q = 2
		elif err <= s.w_good:
			q = 1
		_contact(q, s)
	else:
		hud.freeze_marker(DB.P.amber)
		hud.popup("РАНО!" if pitch_p < 1.0 else "ПОЗДНО!", DB.P.amber)


func _contact(q: int, s: Dictionary) -> void:
	hit_q = q
	hit_crit = randf() < s.crit
	wall_bonus = 0

	var qm: float = [0.62, 0.82, 1.0][q]
	var speed: float = s.speed * qm * (1.35 if hit_crit else 1.0)
	var ang := deg_to_rad(32.0 + randf_range(-s.jitter, s.jitter))
	var side := deg_to_rad(randf_range(-s.side, s.side))
	var vel := Vector3(sin(side) * cos(ang), sin(ang), -cos(side) * cos(ang)) * speed

	ball.launch(CONTACT, vel)
	phase = Phase.FLIGHT
	flight_t = 0.0
	target_hit = false
	cam.chase(ball)
	hud.set_phase(phase)

	var qc: Color = [DB.P.amber, DB.P.cyan, DB.P.acid][q]
	hud.freeze_marker(qc)
	var qt: String = ["СЛАБО", "ХОРОШО", "ИДЕАЛЬНО!"][q]
	hud.popup(
		("КРИТ! " if hit_crit else "") + qt,
		DB.P.magenta if hit_crit else qc,
		"×1.35 к скорости" if hit_crit else ""
	)

	Game.streak = Game.streak + 1 if q >= 1 else 0
	Game.changed.emit()

	world.burst(CONTACT, qc, 30 if q == 2 else 18, 7.0)
	cam.shake(0.55 if q == 2 else 0.3)
	Sfx.play("crack", -3, 1.0 + q * 0.08)
	if q == 2:
		Sfx.play("perfect", -6)
	if q == 2 or hit_crit:
		_slowmo()


func _miss() -> void:
	if phase != Phase.PITCH:
		return
	Sfx.play("strike", -6)
	hud.popup("СТРАЙК", DB.P.red)
	Game.streak = 0
	Game.hits += 1
	Game.save()
	Game.changed.emit()
	cam.shake(0.15)
	phase = Phase.RESULT
	result_t = 0.0
	hud.set_phase(phase)

	var tw := create_tween()
	tw.tween_property(ball, "global_position", Vector3(0, 1.0, 2.9), 0.12)
	tw.tween_callback(func():
		Sfx.play("thud", -8)
		world.burst(Vector3(0, 1, 2.9), DB.P.cyan, 10, 3.0)
		ball.reset())
	tw.tween_interval(0.35)
	tw.tween_callback(func(): hud.show_result({"miss": true}))


func _on_bounce(impact: float) -> void:
	Sfx.play("bounce", clampf(-14.0 + impact * 0.5, -16.0, -4.0), randf_range(0.9, 1.1))
	world.burst(
		Vector3(ball.global_position.x, 0.05, ball.global_position.z),
		DB.P.grass2.lightened(0.2), 8, 2.5
	)


func _on_wall() -> void:
	Sfx.play("thud", -10)
	world.burst(ball.global_position, DB.P.cyan, 12, 4.0)
	if phase == Phase.FLIGHT and wall_bonus == 0:
		wall_bonus = 50
		hud.toast("СТЕНА! +50 монет", DB.P.amber)
		cam.shake(0.4)


func _on_landed() -> void:
	if phase != Phase.FLIGHT:
		return
	Sfx.play("thud", -6)
	world.burst(ball.global_position, DB.P.dirt.lightened(0.25), 16, 4.0)
	_finalize()


func _finalize() -> void:
	var dist := ball.distance()
	last_dist = dist
	var s := Game.stats()

	var base := int(dist * s.coin_mult)
	var rows: Array = []
	rows.append(["Дальность · %.1f м × %.1f" % [dist, s.coin_mult], base])

	var jb := 0
	if hit_q == 2 and s.jackpot:
		jb = base
		base *= 2
		rows.append(["Джекпот ×2", jb])

	var pb := 0
	if hit_q == 2:
		pb = 15
		rows.append(["Идеальный тайминг", pb])

	var sb := 0
	if Game.streak >= 3:
		sb = int(base * 0.25)
		rows.append(["Серия ×%d (+25%%)" % Game.streak, sb])

	var tb := 75 if target_hit else 0
	if target_hit:
		rows.append(["Цель пробита", tb])

	if wall_bonus > 0:
		rows.append(["Удар о стену", wall_bonus])

	var rec := dist > Game.best
	var rb := 0
	if rec:
		rb = int(100 * s.record_mult)
		rows.append(["Новый рекорд!", rb])

	var total := base + pb + sb + tb + wall_bonus + rb
	var old_level := Game.level

	Game.hits += 1
	Game.add_coins(total)
	var gained := Game.add_xp(dist * 0.4 + (10.0 if hit_q == 2 else 0.0))
	if rec:
		Game.best = dist
	if target_hit:
		Game.target_idx += 1
	Game.save()
	Game.changed.emit()

	for i in gained:
		hud.toast("УРОВЕНЬ %d!" % (old_level + i + 1), DB.P.violet)
	if gained > 0:
		Sfx.play("levelup", -5)
		for b in DB.BALLS:
			if b.lvl > old_level and b.lvl <= Game.level:
				hud.toast("Открыт мяч: " + b.name, b.color)

	world.set_best(Game.best)
	world.set_target(Game.target())
	world.set_score(Game.best, dist)

	if rec:
		Sfx.play("fanfare", -4)
		Sfx.play("cheer", -10)
		world.confetti(ball.global_position)
		batter.cheer()

	get_tree().create_timer(0.3).timeout.connect(func(): Sfx.play("coin", -7))

	var qt: String = ["СЛАБО", "ХОРОШО", "ИДЕАЛЬНО"][hit_q]
	var qc: Color = [DB.P.amber, DB.P.cyan, DB.P.acid][hit_q]
	hud.show_result({
		"miss": false,
		"dist": dist,
		"qtext": qt,
		"qcolor": qc,
		"crit": hit_crit,
		"record": rec,
		"rows": rows,
		"total": total
	})

	phase = Phase.RESULT
	result_t = 0.0
	hud.set_phase(phase)
	cam.result(ball)


func _next() -> void:
	if phase != Phase.RESULT:
		return
	hud.hide_result()
	ball.reset()
	cam.idle()
	phase = Phase.IDLE
	t = 0.0
	idle_delay = 0.7
	hud.set_phase(phase)


func _open_shop(tab: int) -> void:
	if phase in [Phase.WINDUP, Phase.PITCH, Phase.FLIGHT, Phase.INTRO]:
		return
	Engine.time_scale = 1.0
	if phase == Phase.RESULT:
		hud.hide_result()
		ball.reset()
		cam.idle()
	phase = Phase.SHOP
	hud.set_phase(phase)
	shop.open(tab)


func _close_shop() -> void:
	shop.visible = false
	phase = Phase.IDLE
	t = 0.0
	idle_delay = 0.8
	hud.set_phase(phase)
	hud.refresh()


func _toggle_mute() -> void:
	Game.muted = not Game.muted
	Sfx.set_muted(Game.muted)
	Game.save()
	hud.refresh()
	Sfx.play("click", -8)


func _start() -> void:
	Game.seen_intro = true
	Game.save()
	hud.hide_intro()
	phase = Phase.IDLE
	t = 0.0
	idle_delay = 0.9
	hud.set_phase(phase)


func _on_game_changed() -> void:
	world.set_best(Game.best)
	world.set_target(Game.target())
	world.set_score(Game.best, last_dist)
	if ball.def.get("id", "") != Game.ball_id and phase != Phase.FLIGHT:
		ball.setup(Game.ball_def())


func _slowmo() -> void:
	if slow:
		return
	slow = true
	Engine.time_scale = 0.3
	get_tree().create_timer(0.13, true, false, true).timeout.connect(func():
		Engine.time_scale = 1.0
		slow = false)


func _unhandled_input(e: InputEvent) -> void:
	var act := false
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE, KEY_ENTER:
				act = true
			KEY_M:
				_toggle_mute()
			KEY_ESCAPE:
				if phase == Phase.SHOP:
					_close_shop()
	elif e is InputEventScreenTouch and e.pressed:
		act = true
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		act = true

	if act:
		if phase == Phase.PITCH:
			_swing()
		elif phase == Phase.RESULT and result_t > 0.3:
			_next()