extends Node

signal changed

const SAVE_PATH := "user://neonbat.cfg"
const TARGETS := [50.0, 80.0, 120.0, 160.0, 210.0, 270.0, 340.0]

var coins := 0
var best := 0.0
var level := 1
var xp := 0.0
var streak := 0
var hits := 0
var muted := false
var seen_intro := false
var target_idx := 0
var upg := {"power": 0, "precision": 0, "control": 0, "luck": 0}
var owned_balls: Array = ["classic"]
var ball_id := "classic"
var cards := {}
var equipped: Array = []


func _ready() -> void:
	load_game()


func load_game() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK:
		return
	coins = cf.get_value("p", "coins", 0)
	best = cf.get_value("p", "best", 0.0)
	level = cf.get_value("p", "level", 1)
	xp = cf.get_value("p", "xp", 0.0)
	hits = cf.get_value("p", "hits", 0)
	muted = cf.get_value("p", "muted", false)
	seen_intro = cf.get_value("p", "seen_intro", false)
	target_idx = cf.get_value("p", "target_idx", 0)
	for k in upg.keys():
		upg[k] = cf.get_value("up", k, 0)
	owned_balls = cf.get_value("balls", "owned", ["classic"])
	ball_id = cf.get_value("balls", "selected", "classic")
	cards = cf.get_value("cards", "counts", {})
	equipped = cf.get_value("cards", "equipped", [])
	if not (ball_id in owned_balls):
		ball_id = "classic"
	var eq: Array = []
	for id in equipped:
		if cards.has(id) and eq.size() < 3:
			eq.append(id)
	equipped = eq


func save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("p", "coins", coins)
	cf.set_value("p", "best", best)
	cf.set_value("p", "level", level)
	cf.set_value("p", "xp", xp)
	cf.set_value("p", "hits", hits)
	cf.set_value("p", "muted", muted)
	cf.set_value("p", "seen_intro", seen_intro)
	cf.set_value("p", "target_idx", target_idx)
	for k in upg.keys():
		cf.set_value("up", k, upg[k])
	cf.set_value("balls", "owned", owned_balls)
	cf.set_value("balls", "selected", ball_id)
	cf.set_value("cards", "counts", cards)
	cf.set_value("cards", "equipped", equipped)
	cf.save(SAVE_PATH)


func reset_all() -> void:
	coins = 0
	best = 0.0
	level = 1
	xp = 0.0
	streak = 0
	hits = 0
	target_idx = 0
	upg = {"power": 0, "precision": 0, "control": 0, "luck": 0}
	owned_balls = ["classic"]
	ball_id = "classic"
	cards = {}
	equipped = []
	save()
	changed.emit()


func ball_def() -> Dictionary:
	return DB.ball(ball_id)


func target() -> float:
	if target_idx < TARGETS.size():
		return TARGETS[target_idx]
	return maxf(best + 10.0, snappedf(best * 1.12, 10.0))


func pitch_speed() -> float:
	return minf(25.0, 13.0 + mini(level - 1, 24) * 0.45 + mini(hits, 150) * 0.02)


func xp_need() -> float:
	return 80.0 + (level - 1) * 60.0


func add_xp(n: float) -> int:
	xp += n
	var gained := 0
	while xp >= xp_need():
		xp -= xp_need()
		level += 1
		gained += 1
	return gained


func add_coins(n: int) -> void:
	coins += n
	save()
	changed.emit()


func upg_cost(id: String) -> int:
	var d := DB.upgrade(id)
	return int(round(d.base * pow(d.growth, upg[id])))


func buy_upgrade(id: String) -> bool:
	if upg[id] >= 10:
		return false
	var c := upg_cost(id)
	if coins < c:
		return false
	coins -= c
	upg[id] += 1
	save()
	changed.emit()
	return true


func buy_ball(id: String) -> bool:
	var d := DB.ball(id)
	if id in owned_balls or level < d.lvl or coins < d.price:
		return false
	coins -= d.price
	owned_balls.append(id)
	ball_id = id
	save()
	changed.emit()
	return true


func select_ball(id: String) -> void:
	if id in owned_balls:
		ball_id = id
		save()
		changed.emit()


func roll_card() -> String:
	var r := randf()
	var acc := 0.0
	var rar := "common"
	for k in ["common", "rare", "epic", "legend"]:
		acc += DB.RARITY[k].w
		if r <= acc:
			rar = k
			break
	var pool: Array = []
	for c in DB.CARDS:
		if c.rarity == rar:
			pool.append(c.id)
	return pool[randi() % pool.size()]


func buy_pack() -> Array:
	if coins < 150:
		return []
	coins -= 150
	var out: Array = []
	for i in 3:
		var id := roll_card()
		var dup: bool = cards.has(id)
		if dup:
			cards[id] += 1
			coins += 40
		else:
			cards[id] = 1
		out.append({"id": id, "dup": dup})
	save()
	changed.emit()
	return out


func toggle_equip(id: String) -> bool:
	if equipped.has(id):
		equipped.erase(id)
		save()
		changed.emit()
		return true
	if equipped.size() >= 3:
		return false
	equipped.append(id)
	save()
	changed.emit()
	return true


func card_fx() -> Dictionary:
	var fx := {"power": 0.0, "window": 0.0, "coins": 0.0, "crit": 0.0, "drag": 0.0,
		"grav": 0.0, "pitch": 1.0, "bounce": 0.0, "jackpot": false, "record": 0.0}
	for id in equipped:
		var c := DB.card(id)
		for k in c.fx.keys():
			if k == "jackpot":
				fx.jackpot = true
			elif k == "pitch":
				fx.pitch *= c.fx[k]
			else:
				fx[k] += c.fx[k]
	return fx


func stats() -> Dictionary:
	var b := ball_def()
	var fx := card_fx()
	var pw: float = upg["precision"]
	var perfect: float = (0.030 + pw * 0.0045) * (1.0 + fx.window)
	var good: float = (0.085 + pw * 0.004) * (1.0 + fx.window * 0.6)
	var ok: float = (0.150 + pw * 0.003) * (1.0 + fx.window * 0.4)
	var power_lvl: float = upg["power"]
	var control_lvl: float = upg["control"]
	var luck_lvl: float = upg["luck"]
	return {
		"speed": (22.0 + power_lvl * 2.2) * (1.0 + fx.power) * b.speed,
		"w_perfect": perfect,
		"w_good": maxf(good, perfect + 0.02),
		"w_ok": maxf(ok, good + 0.03),
		"jitter": maxf(1.5, 7.0 * (1.0 - control_lvl * 0.075)),
		"side": maxf(1.0, 7.0 * (1.0 - control_lvl * 0.08)),
		"crit": minf(0.6, 0.05 + luck_lvl * 0.04 + fx.crit),
		"coin_mult": b.coins * (1.0 + fx.coins),
		"drag": b.drag * (1.0 - minf(0.6, fx.drag)),
		"grav": 9.8 * (1.0 - minf(0.5, fx.grav)),
		"bounce": minf(0.85, b.bounce + fx.bounce),
		"pitch_mult": fx.pitch,
		"jackpot": fx.jackpot,
		"record_mult": 1.0 + fx.record,
	}