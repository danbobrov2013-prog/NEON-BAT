class_name DB
extends RefCounted

static var P := {
	"bg": Color("070B18"), "surface": Color("0E1526"), "overlay": Color("141D36"),
	"line": Color("26355A"), "text": Color("EAF2FF"), "muted": Color("8CA0C4"),
	"acid": Color("A6FF3D"), "cyan": Color("2BD9FF"), "magenta": Color("FF2E88"),
	"amber": Color("FFB300"), "red": Color("FF4757"), "green": Color("3DFFA0"),
	"blue": Color("3D9BFF"), "violet": Color("8B5CFF"),
	"grass1": Color("0C3B2A"), "grass2": Color("0F4732"), "dirt": Color("4A3527"),
	"navy": Color("101A33"), "white": Color("F2F4F8"),
}

static var RARITY := {
	"common": {"name": "ОБЫЧНАЯ", "color": Color("8FA3B8"), "w": 0.62},
	"rare": {"name": "РЕДКАЯ", "color": Color("3D9BFF"), "w": 0.26},
	"epic": {"name": "ЭПИЧЕСКАЯ", "color": Color("FF2E88"), "w": 0.09},
	"legend": {"name": "ЛЕГЕНДАРНАЯ", "color": Color("FFB300"), "w": 0.03},
}

static var UPGRADES := [
	{"id": "power", "name": "Сила удара", "icon": "diamond", "color": Color("FF2E88"),
		"desc": "+2.2 м/с к скорости мяча за уровень", "base": 60, "growth": 1.55},
	{"id": "precision", "name": "Точность", "icon": "eye", "color": Color("2BD9FF"),
		"desc": "Шире зелёная зона идеального тайминга", "base": 50, "growth": 1.55},
	{"id": "control", "name": "Контроль", "icon": "tri", "color": Color("A6FF3D"),
		"desc": "Меньше разброс угла и направления", "base": 55, "growth": 1.55},
	{"id": "luck", "name": "Удача", "icon": "star", "color": Color("FFB300"),
		"desc": "+4% шанс крита (×1.35 к скорости)", "base": 70, "growth": 1.6},
]

static var BALLS := [
	{"id": "classic", "name": "Классика", "desc": "Проверенный мяч лиги. Баланс во всём.",
		"color": Color("F2F4F8"), "trail": Color("BFE8FF"), "metal": 0.0, "glow": 0.0,
		"speed": 1.0, "coins": 1.0, "bounce": 0.42, "drag": 0.012, "price": 0, "lvl": 1, "seam": true},
	{"id": "rubber", "name": "Резина", "desc": "Бешеный отскок — катится дальше всех.",
		"color": Color("3DFFA0"), "trail": Color("3DFFA0"), "metal": 0.0, "glow": 0.0,
		"speed": 0.97, "coins": 1.0, "bounce": 0.68, "drag": 0.012, "price": 300, "lvl": 2, "seam": false},
	{"id": "steel", "name": "Сталь", "desc": "Тяжёлый. Летит ближе, платит вдвое.",
		"color": Color("9FB2C8"), "trail": Color("9FB2C8"), "metal": 0.9, "glow": 0.0,
		"speed": 0.85, "coins": 2.0, "bounce": 0.25, "drag": 0.006, "price": 800, "lvl": 3, "seam": false},
	{"id": "gold", "name": "Золото", "desc": "Роскошь: тройные монеты за каждый метр.",
		"color": Color("FFC93D"), "trail": Color("FFB300"), "metal": 0.95, "glow": 0.0,
		"speed": 0.92, "coins": 3.0, "bounce": 0.35, "drag": 0.010, "price": 2500, "lvl": 5, "seam": false},
	{"id": "plasma", "name": "Плазма", "desc": "Заряжен на дальность: +15% к скорости.",
		"color": Color("2BD9FF"), "trail": Color("2BD9FF"), "metal": 0.0, "glow": 2.0,
		"speed": 1.15, "coins": 1.2, "bounce": 0.45, "drag": 0.008, "price": 5000, "lvl": 8, "seam": false},
	{"id": "neon", "name": "Нео-ядро", "desc": "Ядро лиги: +30% дальности и ×2 монет.",
		"color": Color("FF2E88"), "trail": Color("FF2E88"), "metal": 0.0, "glow": 2.5,
		"speed": 1.3, "coins": 2.0, "bounce": 0.5, "drag": 0.006, "price": 12000, "lvl": 12, "seam": false},
]

static var CARDS := [
	{"id": "warmup", "name": "Разминка", "rarity": "common", "icon": "plus", "desc": "Сила удара +5%", "fx": {"power": 0.05}},
	{"id": "heavy", "name": "Тяжёлая бита", "rarity": "common", "icon": "diamond", "desc": "Сила удара +10%", "fx": {"power": 0.10}},
	{"id": "eagle", "name": "Глаз орла", "rarity": "common", "icon": "eye", "desc": "Окно тайминга +12%", "fx": {"window": 0.12}},
	{"id": "magnet", "name": "Магнит", "rarity": "common", "icon": "coin", "desc": "Монеты +10%", "fx": {"coins": 0.10}},
	{"id": "wind", "name": "Попутный ветер", "rarity": "rare", "icon": "up", "desc": "Сопротивление воздуха −18%", "fx": {"drag": 0.18}},
	{"id": "critmaster", "name": "Крит-мастер", "rarity": "rare", "icon": "bolt", "desc": "Шанс крита +10%", "fx": {"crit": 0.10}},
	{"id": "trampoline", "name": "Батут", "rarity": "rare", "icon": "tri", "desc": "Отскок мяча +15%", "fx": {"bounce": 0.15}},
	{"id": "goldvein", "name": "Золотая жила", "rarity": "rare", "icon": "pct", "desc": "Монеты +25%", "fx": {"coins": 0.25}},
	{"id": "turbo", "name": "Турбо-свинг", "rarity": "epic", "icon": "diamond", "desc": "Сила удара +20%", "fx": {"power": 0.20}},
	{"id": "slowmo", "name": "Замедление", "rarity": "epic", "icon": "down", "desc": "Подача медленнее на 15%", "fx": {"pitch": 0.85}},
	{"id": "moon", "name": "Лунная гравитация", "rarity": "epic", "icon": "circle", "desc": "Гравитация −12% — мяч летит дальше", "fx": {"grav": 0.12}},
	{"id": "jackpot", "name": "Джекпот", "rarity": "legend", "icon": "star", "desc": "Идеальный удар: монеты ×2", "fx": {"jackpot": true}},
	{"id": "recordman", "name": "Рекордсмен", "rarity": "legend", "icon": "tri", "desc": "Бонус за рекорд +50%", "fx": {"record": 0.5}},
]

static func ball(id: String) -> Dictionary:
	for b in BALLS:
		if b.id == id:
			return b
	return BALLS[0]

static func card(id: String) -> Dictionary:
	for c in CARDS:
		if c.id == id:
			return c
	return CARDS[0]

static func upgrade(id: String) -> Dictionary:
	for u in UPGRADES:
		if u.id == id:
			return u
	return UPGRADES[0]