class_name HUD
extends Control

signal swing_pressed
signal next_pressed
signal shop_pressed(tab: int)
signal mute_pressed
signal start_pressed

const P_INTRO := 0
const P_IDLE := 1
const P_WINDUP := 2
const P_PITCH := 3
const P_FLIGHT := 4
const P_RESULT := 5
const P_SHOP := 6
const PAD := 14.0

var top_mc: MarginContainer
var top_v: VBoxContainer
var bottom_mc: MarginContainer
var bottom_v: VBoxContainer
var logo_a: Label
var logo_b: Label
var tag: Label
var coins_p: Dictionary
var best_p: Dictionary
var streak_p: Dictionary
var level_lbl: Label
var target_lbl: Label
var xp_bar: ProgressBar
var mute_btn: Button
var shop_btn: Button
var ball_btn: Button
var cards_btn: Button
var timing_root: VBoxContainer
var caption: Label
var track: Control
var zone_ok: ColorRect
var zone_good: ColorRect
var zone_perfect: ColorRect
var tick: ColorRect
var marker: ColorRect
var swing_btn: Button
var hint: Label
var flight_root: VBoxContainer
var dist_lbl: Label
var flight_sub: Label
var popup_root: VBoxContainer
var popup_lbl: Label
var popup_sub: Label
var popup_tw: Tween
var res_root: Control
var res_panel: PanelContainer
var res_header: Label
var res_dist: Label
var res_quality: Label
var res_record: Label
var res_scroll: ScrollContainer
var res_rows: VBoxContainer
var res_total_row: HBoxContainer
var res_total: Label
var res_msg: Label
var res_next: Button
var res_shop: Button
var intro_root: Control
var intro_panel: PanelContainer
var toasts_root: VBoxContainer

var track_w := 600.0
var track_h := 34.0
var top_h := 150.0
var bot_h := 300.0
var frozen := false


func _ready() -> void:
	add_to_group("hud")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UIX.theme()
	_build()
	Game.changed.connect(refresh)
	refresh()
	apply_layout()
	get_viewport().size_changed.connect(apply_layout)


func _spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _safe_insets() -> Vector2:
	var top := 12.0
	var bottom := 12.0
	var ws := DisplayServer.window_get_size()
	var sa := DisplayServer.get_display_safe_area()
	var vs := get_viewport_rect().size
	if ws.y > 0 and sa.size.y > 0 and vs.y > 0.0:
		var k := vs.y / float(ws.y)
		top = maxf(float(sa.position.y) * k, 12.0)
		bottom = maxf(float(ws.y - sa.position.y - sa.size.y) * k, 12.0)
	return Vector2(clampf(top, 12.0, 90.0), clampf(bottom, 12.0, 90.0))


func _build() -> void:
	# ---------- ШАПКА ----------
	top_mc = MarginContainer.new()
	top_mc.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_mc.add_theme_constant_override("margin_left", int(PAD))
	top_mc.add_theme_constant_override("margin_right", int(PAD))
	add_child(top_mc)

	top_v = VBoxContainer.new()
	top_v.add_theme_constant_override("separation", 8)
	top_v.alignment = BoxContainer.ALIGNMENT_BEGIN
	top_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_mc.add_child(top_v)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 7)
	logo_a = UIX.lbl("NEON", 30, DB.P.cyan, true)
	logo_b = UIX.lbl("BAT", 30, DB.P.magenta, true)
	lrow.add_child(logo_a)
	lrow.add_child(logo_b)
	head.add_child(lrow)
	head.add_child(_spacer())
	mute_btn = UIX.btn("ЗВУК ВКЛ", "ghost", 13)
	mute_btn.custom_minimum_size = Vector2(0, 42)
	mute_btn.pressed.connect(func(): mute_pressed.emit())
	head.add_child(mute_btn)
	top_v.add_child(head)

	tag = UIX.lbl("лига дальних ударов", 12, DB.P.muted)
	top_v.add_child(tag)

	var pills := HBoxContainer.new()
	pills.add_theme_constant_override("separation", 8)
	coins_p = UIX.pill("coin", DB.P.amber)
	best_p = UIX.pill("star", DB.P.cyan)
	streak_p = UIX.pill("bolt", DB.P.magenta)
	for p in [coins_p, best_p, streak_p]:
		p.box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var inner: HBoxContainer = p.box.get_child(0)
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		pills.add_child(p.box)
	top_v.add_child(pills)

	var lrow2 := HBoxContainer.new()
	lrow2.add_theme_constant_override("separation", 10)
	level_lbl = UIX.lbl("УР. 1", 16, DB.P.text, true)
	lrow2.add_child(level_lbl)
	xp_bar = ProgressBar.new()
	xp_bar.custom_minimum_size = Vector2(0, 9)
	xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	xp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	xp_bar.show_percentage = false
	xp_bar.max_value = 1.0
	lrow2.add_child(xp_bar)
	target_lbl = UIX.lbl("ЦЕЛЬ 50 м", 14, DB.P.acid, true)
	lrow2.add_child(target_lbl)
	top_v.add_child(lrow2)

	# ---------- ДАЛЬНОСТЬ В ПОЛЁТЕ ----------
	flight_root = VBoxContainer.new()
	flight_root.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	flight_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flight_root.alignment = BoxContainer.ALIGNMENT_CENTER
	dist_lbl = UIX.lbl("0.0 м", 62, DB.P.acid, true)
	dist_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dist_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	dist_lbl.add_theme_constant_override("outline_size", 10)
	flight_sub = UIX.lbl("", 15, DB.P.text)
	flight_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	flight_sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	flight_sub.add_theme_constant_override("outline_size", 6)
	flight_root.add_child(dist_lbl)
	flight_root.add_child(flight_sub)
	flight_root.visible = false
	add_child(flight_root)

	# ---------- НИЖНЯЯ ПАНЕЛЬ ----------
	bottom_mc = MarginContainer.new()
	bottom_mc.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_mc.add_theme_constant_override("margin_left", int(PAD))
	bottom_mc.add_theme_constant_override("margin_right", int(PAD))
	add_child(bottom_mc)

	bottom_v = VBoxContainer.new()
	bottom_v.add_theme_constant_override("separation", 10)
	bottom_v.alignment = BoxContainer.ALIGNMENT_END
	bottom_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_mc.add_child(bottom_v)

	var nav_h := HBoxContainer.new()
	nav_h.add_theme_constant_override("separation", 8)
	shop_btn = UIX.btn("МАГАЗИН", "primary", 16)
	shop_btn.custom_minimum_size = Vector2(0, 48)
	shop_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_btn.pressed.connect(func(): shop_pressed.emit(0))
	ball_btn = UIX.btn("Классика", "ghost", 15)
	ball_btn.custom_minimum_size = Vector2(0, 48)
	ball_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ball_btn.pressed.connect(func(): shop_pressed.emit(1))
	cards_btn = UIX.btn("КАРТЫ 0/3", "ghost", 15)
	cards_btn.custom_minimum_size = Vector2(0, 48)
	cards_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_btn.pressed.connect(func(): shop_pressed.emit(2))
	nav_h.add_child(shop_btn)
	nav_h.add_child(ball_btn)
	nav_h.add_child(cards_btn)
	bottom_v.add_child(nav_h)

	timing_root = VBoxContainer.new()
	timing_root.add_theme_constant_override("separation", 6)
	timing_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption = UIX.lbl("ЖМИ В ЗЕЛЁНОЙ ЗОНЕ", 14, DB.P.muted, true)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	timing_root.add_child(caption)
	track = Control.new()
	track.custom_minimum_size = Vector2(600, 34)
	track.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := ColorRect.new()
	bg.color = Color("0B1220")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(bg)
	zone_ok = ColorRect.new()
	zone_ok.color = Color(DB.P.blue, 0.22)
	zone_ok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(zone_ok)
	zone_good = ColorRect.new()
	zone_good.color = Color(DB.P.cyan, 0.35)
	zone_good.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(zone_good)
	zone_perfect = ColorRect.new()
	zone_perfect.color = Color(DB.P.acid, 0.85)
	zone_perfect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(zone_perfect)
	tick = ColorRect.new()
	tick.color = Color(1, 1, 1, 0.9)
	tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(tick)
	marker = ColorRect.new()
	marker.color = Color.WHITE
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(marker)
	timing_root.add_child(track)
	bottom_v.add_child(timing_root)

	swing_btn = UIX.btn("УДАР!", "primary", 34)
	swing_btn.custom_minimum_size = Vector2(0, 88)
	swing_btn.pressed.connect(func(): swing_pressed.emit())
	bottom_v.add_child(swing_btn)

	hint = UIX.lbl("ТАП ПО ЭКРАНУ ИЛИ ПРОБЕЛ", 13, DB.P.muted)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom_v.add_child(hint)

	# ---------- РЕЗУЛЬТАТ ----------
	res_root = Control.new()
	res_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	res_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	res_root.visible = false
	var scrim := ColorRect.new()
	scrim.color = Color(0, 0, 0, 0.62)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	res_root.add_child(scrim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	res_root.add_child(center)
	res_panel = PanelContainer.new()
	res_panel.custom_minimum_size = Vector2(470, 0)
	res_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(res_panel)
	var rm := MarginContainer.new()
	for m in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		rm.add_theme_constant_override(m, 18)
	res_panel.add_child(rm)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 9)
	rm.add_child(rv)
	res_header = UIX.lbl("РЕЗУЛЬТАТ", 14, DB.P.muted, true)
	res_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(res_header)
	res_dist = UIX.lbl("0.0 м", 56, DB.P.acid, true)
	res_dist.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(res_dist)
	res_quality = UIX.lbl("", 17, DB.P.cyan, true)
	res_quality.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(res_quality)
	res_record = UIX.lbl("НОВЫЙ РЕКОРД!", 19, DB.P.amber, true)
	res_record.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	res_record.visible = false
	rv.add_child(res_record)
	res_scroll = ScrollContainer.new()
	res_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	res_scroll.custom_minimum_size = Vector2(0, 180)
	rv.add_child(res_scroll)
	res_rows = VBoxContainer.new()
	res_rows.add_theme_constant_override("separation", 7)
	res_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	res_scroll.add_child(res_rows)
	res_total_row = HBoxContainer.new()
	res_total_row.add_child(UIX.lbl("ИТОГО", 16, DB.P.text, true))
	res_total_row.add_child(_spacer())
	res_total_row.add_child(UIX.icon("coin", DB.P.amber, 22))
	res_total = UIX.lbl("+0", 28, DB.P.amber, true)
	res_total_row.add_child(res_total)
	rv.add_child(res_total_row)
	res_msg = UIX.lbl("", 14, DB.P.muted)
	res_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	res_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_msg.visible = false
	rv.add_child(res_msg)
	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 8)
	res_next = UIX.btn("ЕЩЁ УДАР", "acid", 22)
	res_next.custom_minimum_size = Vector2(0, 64)
	res_next.pressed.connect(func(): next_pressed.emit())
	btns.add_child(res_next)
	res_shop = UIX.btn("МАГАЗИН", "ghost", 16)
	res_shop.custom_minimum_size = Vector2(0, 52)
	res_shop.pressed.connect(func(): shop_pressed.emit(0))
	btns.add_child(res_shop)
	rv.add_child(btns)
	add_child(res_root)

	# ---------- ТОСТЫ ----------
	toasts_root = VBoxContainer.new()
	toasts_root.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	toasts_root.offset_left = PAD
	toasts_root.offset_right = 400
	toasts_root.alignment = BoxContainer.ALIGNMENT_END
	toasts_root.add_theme_constant_override("separation", 6)
	toasts_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toasts_root)

	# ---------- ВСПЛЫВАЮЩИЙ ТЕКСТ ----------
	popup_root = VBoxContainer.new()
	popup_root.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	popup_root.alignment = BoxContainer.ALIGNMENT_CENTER
	popup_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup_root.visible = false
	popup_lbl = UIX.lbl("", 56, DB.P.acid, true)
	popup_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	popup_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	popup_lbl.add_theme_constant_override("outline_size", 12)
	popup_sub = UIX.lbl("", 20, DB.P.text, true)
	popup_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup_sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	popup_sub.add_theme_constant_override("outline_size", 7)
	popup_root.add_child(popup_lbl)
	popup_root.add_child(popup_sub)
	add_child(popup_root)

	# ---------- ОНБОРДИНГ ----------
	intro_root = Control.new()
	intro_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var iscrim := ColorRect.new()
	iscrim.color = Color(0, 0, 0, 0.78)
	iscrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	iscrim.mouse_filter = Control.MOUSE_FILTER_STOP
	intro_root.add_child(iscrim)
	var ic := CenterContainer.new()
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_root.add_child(ic)
	intro_panel = PanelContainer.new()
	intro_panel.custom_minimum_size = Vector2(560, 0)
	ic.add_child(intro_panel)
	var im := MarginContainer.new()
	for m in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		im.add_theme_constant_override(m, 22)
	intro_panel.add_child(im)
	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 16)
	im.add_child(iv)
	var irow := HBoxContainer.new()
	irow.alignment = BoxContainer.ALIGNMENT_CENTER
	irow.add_theme_constant_override("separation", 9)
	irow.add_child(UIX.lbl("NEON", 40, DB.P.cyan, true))
	irow.add_child(UIX.lbl("BAT", 40, DB.P.magenta, true))
	iv.add_child(irow)
	var isub := UIX.lbl("3D-бейсбол · прокачка · коллекция", 15, DB.P.muted)
	isub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	iv.add_child(isub)
	var texts := [
		"Пушка подаёт мяч. Следи за маркером на шкале внизу экрана.",
		"Жми УДАР, когда маркер в зелёной зоне: идеальный тайминг — максимальная дальность.",
		"Монеты за метры: прокачивай силу, открывай мячи и собирай карты.",
	]
	var cols := [DB.P.cyan, DB.P.acid, DB.P.amber]
	for i in 3:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		row.add_child(UIX.lbl(str(i + 1), 28, cols[i], true))
		var tl := UIX.lbl(texts[i], 16, DB.P.text)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(tl)
		iv.add_child(row)
	var play := UIX.btn("НА ПОЛЕ!", "acid", 24)
	play.custom_minimum_size = Vector2(0, 72)
	play.pressed.connect(func(): start_pressed.emit())
	iv.add_child(play)
	add_child(intro_root)


func refresh() -> void:
	coins_p.val.text = UIX.fmt(Game.coins)
	best_p.val.text = "%.1f м" % Game.best
	streak_p.box.visible = Game.streak >= 2
	streak_p.val.text = "×%d" % Game.streak
	level_lbl.text = "УР. %d" % Game.level
	xp_bar.value = clampf(Game.xp / Game.xp_need(), 0.0, 1.0)
	target_lbl.text = "ЦЕЛЬ %d м" % int(Game.target())
	mute_btn.text = "ЗВУК ВЫКЛ" if Game.muted else "ЗВУК ВКЛ"
	var d := Game.ball_def()
	ball_btn.text = d.name
	ball_btn.add_theme_color_override("font_color", d.color)
	ball_btn.add_theme_color_override("font_hover_color", d.color)
	cards_btn.text = "КАРТЫ %d/3" % Game.equipped.size()


func set_phase(p: int) -> void:
	swing_btn.disabled = p != P_PITCH
	match p:
		P_IDLE: swing_btn.text = "ПОДАЧА…"
		P_WINDUP: swing_btn.text = "ГОТОВЬСЯ…"
		P_PITCH: swing_btn.text = "УДАР!"
		P_FLIGHT: swing_btn.text = "ЛЕТИТ…"
		_: swing_btn.text = "…"
	timing_root.visible = p == P_WINDUP or p == P_PITCH
	flight_root.visible = p == P_FLIGHT
	var nav_ok := p == P_IDLE or p == P_RESULT
	shop_btn.disabled = not nav_ok
	ball_btn.disabled = not nav_ok
	cards_btn.disabled = not nav_ok
	bottom_mc.visible = p in [P_IDLE, P_WINDUP, P_PITCH, P_FLIGHT]
	hint.text = "ЖМИ В ЗЕЛЁНОЙ ЗОНЕ!" if p == P_PITCH else "ТАП ПО ЭКРАНУ ИЛИ ПРОБЕЛ"
	apply_layout()


func setup_timing(s: Dictionary) -> void:
	frozen = false
	marker.color = Color.WHITE
	marker.size = Vector2(6, track_h + 10.0)
	marker.position = Vector2(0, -5)
	var contact := track_w / 1.18
	var xok: float = s.w_ok / 1.18 * track_w
	var xgood: float = s.w_good / 1.18 * track_w
	var xperf: float = s.w_perfect / 1.18 * track_w
	zone_ok.position = Vector2(contact - xok, 0)
	zone_ok.size = Vector2(xok * 2.0, track_h)
	zone_good.position = Vector2(contact - xgood, 0)
	zone_good.size = Vector2(xgood * 2.0, track_h)
	zone_perfect.position = Vector2(contact - xperf, 0)
	zone_perfect.size = Vector2(xperf * 2.0, track_h)
	tick.position = Vector2(contact - 1, 0)
	tick.size = Vector2(2, track_h)
	caption.text = "ПОДАЧА %d м/с · ЖМИ В ЗЕЛЁНОЙ ЗОНЕ" % int(Game.pitch_speed() * s.pitch_mult)


func set_marker(p: float) -> void:
	if frozen:
		return
	marker.position.x = clampf(p / 1.18, 0.0, 1.0) * track_w - 3.0


func freeze_marker(color: Color) -> void:
	frozen = true
	marker.color = color


func update_flight(d: float, sp: float, h: float) -> void:
	dist_lbl.text = "%.1f м" % d
	flight_sub.text = "скорость %d м/с · высота %d м" % [int(sp), int(h)]


func popup(text: String, color: Color, sub: String = "") -> void:
	if popup_tw != null and popup_tw.is_valid():
		popup_tw.kill()
	popup_lbl.text = text
	popup_lbl.add_theme_color_override("font_color", color)
	popup_sub.text = sub
	popup_sub.visible = sub != ""
	popup_root.visible = true
	popup_root.modulate.a = 1.0
	popup_root.scale = Vector2(0.6, 0.6)
	popup_root.pivot_offset = popup_root.size * 0.5
	popup_tw = create_tween()
	popup_tw.tween_property(popup_root, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	popup_tw.tween_interval(0.6)
	popup_tw.tween_property(popup_root, "modulate:a", 0.0, 0.3)
	popup_tw.tween_callback(func(): popup_root.visible = false)


func _row(label: String, amount: int) -> void:
	var hb := HBoxContainer.new()
	var l := UIX.lbl(label, 14, DB.P.muted)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(l)
	hb.add_child(UIX.lbl("+%d" % amount, 16, DB.P.text, true))
	res_rows.add_child(hb)


func show_result(d: Dictionary) -> void:
	for c in res_rows.get_children():
		res_rows.remove_child(c)
		c.queue_free()
	if d.miss:
		res_header.text = "СТРАЙК"
		res_dist.text = "МИМО"
		res_dist.add_theme_color_override("font_color", DB.P.red)
		res_quality.visible = false
		res_record.visible = false
		res_scroll.visible = false
		res_total_row.visible = false
		res_msg.visible = true
		res_msg.text = "Следи за маркером: жми, когда он в зелёной зоне. Прокачай «Точность», чтобы зона стала шире."
	else:
		res_header.text = "РЕЗУЛЬТАТ"
		res_dist.text = "%.1f м" % d.dist
		res_dist.add_theme_color_override("font_color", DB.P.amber if d.record else DB.P.acid)
		res_quality.visible = true
		res_quality.text = str(d.qtext) + (" · КРИТ ×1.35" if d.crit else "")
		res_quality.add_theme_color_override("font_color", DB.P.magenta if d.crit else d.qcolor)
		res_record.visible = d.record
		res_scroll.visible = true
		res_total_row.visible = true
		res_msg.visible = false
		for r in d.rows:
			_row(str(r[0]), int(r[1]))
		res_total.text = "+0"
		var tw := create_tween()
		tw.tween_method(func(v: float): res_total.text = "+%s" % UIX.fmt(int(v)), 0.0, float(d.total), 0.7)
	res_root.visible = true
	res_panel.pivot_offset = res_panel.size * 0.5
	res_panel.scale = Vector2(0.9, 0.9)
	res_panel.modulate.a = 0.0
	var tw2 := create_tween()
	tw2.set_parallel(true)
	tw2.tween_property(res_panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw2.tween_property(res_panel, "modulate:a", 1.0, 0.2)


func hide_result() -> void:
	res_root.visible = false


func toast(text: String, color: Color) -> void:
	if toasts_root.get_child_count() >= 4:
		var old := toasts_root.get_child(0)
		toasts_root.remove_child(old)
		old.queue_free()
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UIX.sb(Color("0E1526"), color, 10, 12, 8))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := UIX.lbl(text, 14, color, true)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pc.add_child(l)
	pc.modulate.a = 0.0
	toasts_root.add_child(pc)
	var tw := create_tween()
	tw.tween_property(pc, "modulate:a", 1.0, 0.2)
	tw.tween_interval(2.4)
	tw.tween_property(pc, "modulate:a", 0.0, 0.3)
	tw.tween_callback(pc.queue_free)


func show_intro() -> void:
	intro_root.visible = true


func hide_intro() -> void:
	intro_root.visible = false


func apply_layout() -> void:
	var sz := get_viewport_rect().size
	if sz.x <= 0.0 or sz.y <= 0.0:
		return
	var portrait := sz.y > sz.x
	var w := sz.x
	var ins := _safe_insets()

	top_h = 150.0 if portrait else 112.0
	bot_h = 300.0 if portrait else 212.0

	top_mc.offset_left = PAD
	top_mc.offset_right = -PAD
	top_mc.offset_top = ins.x
	top_mc.offset_bottom = ins.x + top_h

	bottom_mc.offset_left = PAD
	bottom_mc.offset_right = -PAD
	bottom_mc.offset_bottom = -ins.y
	bottom_mc.offset_top = -ins.y - bot_h

	toasts_root.offset_left = PAD
	toasts_root.offset_right = minf(420.0, w - PAD)
	toasts_root.offset_bottom = -ins.y - bot_h - 12.0
	toasts_root.offset_top = toasts_root.offset_bottom - 220.0

	flight_root.offset_left = -(w * 0.5 - PAD)
	flight_root.offset_right = w * 0.5 - PAD
	flight_root.offset_top = ins.x + top_h + 14.0
	flight_root.offset_bottom = flight_root.offset_top + 130.0

	popup_root.offset_left = -(w * 0.5 - PAD)
	popup_root.offset_right = w * 0.5 - PAD
	popup_root.offset_top = -220.0 if portrait else -260.0
	popup_root.offset_bottom = -20.0 if portrait else -60.0

	var logo_s := 30 if portrait else 24
	logo_a.add_theme_font_size_override("font_size", logo_s)
	logo_b.add_theme_font_size_override("font_size", logo_s)
	tag.visible = portrait or w > 900.0
	for p in [coins_p, best_p, streak_p]:
		p.val.add_theme_font_size_override("font_size", 18 if portrait else 15)
		p.icon.custom_minimum_size = Vector2(20, 20) if portrait else Vector2(18, 18)
	level_lbl.add_theme_font_size_override("font_size", 16 if portrait else 13)
	target_lbl.add_theme_font_size_override("font_size", 14 if portrait else 12)
	mute_btn.add_theme_font_size_override("font_size", 13 if portrait else 12)

	track_w = w - PAD * 2.0
	track_h = 34.0 if portrait else 26.0
	track.custom_minimum_size = Vector2(track_w, track_h)
	caption.add_theme_font_size_override("font_size", 14 if portrait else 12)

	swing_btn.custom_minimum_size = Vector2(0, 88) if portrait else Vector2(0, 64)
	swing_btn.add_theme_font_size_override("font_size", 34 if portrait else 26)
	hint.add_theme_font_size_override("font_size", 13 if portrait else 11)
	for b in [shop_btn, ball_btn, cards_btn]:
		b.custom_minimum_size.y = 48.0 if portrait else 42.0
		b.add_theme_font_size_override("font_size", 16 if portrait else 13)

	dist_lbl.add_theme_font_size_override("font_size", 62 if portrait else 46)
	flight_sub.add_theme_font_size_override("font_size", 15 if portrait else 13)
	popup_lbl.add_theme_font_size_override("font_size", 56 if portrait else 50)
	res_dist.add_theme_font_size_override("font_size", 56 if portrait else 48)
	res_panel.custom_minimum_size.x = minf(520.0, w - 24.0)
	res_scroll.custom_minimum_size.y = clampf(sz.y - 560.0, 60.0, 260.0)
	res_next.custom_minimum_size.y = 64.0 if portrait else 54.0
	intro_panel.custom_minimum_size.x = minf(560.0, w - 24.0)

	if timing_root.visible:
		setup_timing(Game.stats())


func _process(_dt: float) -> void:
	if popup_root.visible:
		popup_root.pivot_offset = popup_root.size * 0.5
	if res_root.visible:
		res_panel.pivot_offset = res_panel.size * 0.5