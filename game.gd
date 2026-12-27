extends Node3D

const FOOD = {
	"Лаваш": Color("e8cf9a"), "Мясо": Color("8b4a2b"), "Помидор": Color("d93a2b"),
	"Огурец": Color("4e9a3a"), "Соус": Color("f3eee0")
}

var camera := Camera3D.new()
var hud := Label.new()
var order: Array = []
var plate: Array = []
var state := "сборка" # сборка, завернута, жарится, готова
var money := 0
var patience := 40.0
var grill_time := 0.0
var message := "Добро пожаловать!"
var shaurma: Node3D
var customer: StaticBody3D

func _ready():
	camera.position = Vector3(0, 1.8, 0)
	camera.rotation.x = -0.4
	add_child(camera)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, 30, 0)
	add_child(light)
	box(Vector3(8, 0.1, 8), Vector3(0, 0, -1), Color("6b6b6b"))
	box(Vector3(4, 1, 0.8), Vector3(0, 0.5, -1.3), Color("a5673f"))
	var x := -1.6
	for food in FOOD:
		button3d(food, Vector3(x, 1.1, -1.15), Vector3(0.32, 0.18, 0.32), FOOD[food])
		x += 0.45
	button3d("Завернуть", Vector3(0.75, 1.05, -1.15), Vector3(0.4, 0.08, 0.4), Color("4a78c2"))
	button3d("Гриль", Vector3(1.4, 1.1, -1.15), Vector3(0.5, 0.18, 0.4), Color("222222"))
	button3d("Мусор", Vector3(-2.2, 0.8, -1.1), Vector3(0.35, 0.6, 0.35), Color("555555"))
	customer = button3d("Клиент", Vector3(0, 1.4, -2.4), Vector3(0.7, 1.4, 0.4), Color("3f8f8a"))
	shaurma = Node3D.new()
	add_child(shaurma)
	var ui := CanvasLayer.new()
	add_child(ui)
	hud.position = Vector2(20, 15)
	hud.add_theme_font_size_override("font_size", 24)
	hud.add_theme_constant_override("outline_size", 6)
	ui.add_child(hud)
	var cross := Label.new()
	cross.text = "+"
	cross.add_theme_font_size_override("font_size", 32)
	ui.add_child(cross)
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	new_order()

func box(size: Vector3, pos: Vector3, color: Color, parent: Node = self) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	shape.material = mat
	mesh.mesh = shape
	mesh.position = pos
	parent.add_child(mesh)
	return mesh

func button3d(title: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = title
	body.position = pos
	add_child(body)
	box(size, Vector3.ZERO, color, body)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	var label := Label3D.new()
	label.text = title
	label.pixel_size = 0.002
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = size.y / 2 + 0.1
	body.add_child(label)
	return body

func _unhandled_input(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera.rotation.y = clamp(camera.rotation.y - event.relative.x * 0.003, -1.3, 1.3)
		camera.rotation.x = clamp(camera.rotation.x - event.relative.y * 0.003, -1.1, 0.4)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return
		var from := camera.global_position
		var to := from - camera.global_basis.z * 5.0
		var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))
		if hit:
			use(str(hit.collider.name))

func use(target: String):
	if FOOD.has(target):
		if state != "сборка":
			message = "Шаурма уже завернута"
		elif plate.is_empty() and target != "Лаваш":
			message = "Сначала лаваш!"
		else:
			plate.append(target)
			var y := 1.02 + plate.size() * 0.025
			var size := Vector3(0.45, 0.02, 0.3) if target == "Лаваш" else Vector3(0.3, 0.025, 0.08)
			box(size, Vector3(0, y, -0.93), FOOD[target], shaurma)
	elif target == "Завернуть" and state == "сборка" and not plate.is_empty():
		state = "завернута"
		show_roll(Vector3(0, 1.08, -0.95), Color("e8cf9a"))
	elif target == "Гриль" and state == "завернута":
		state = "жарится"
		grill_time = 3.0
		show_roll(Vector3(1.4, 1.26, -1.15), Color("e8cf9a"))
	elif target == "Клиент":
		serve()
	elif target == "Мусор":
		reset_plate()

func show_roll(pos: Vector3, color: Color):
	for child in shaurma.get_children():
		child.queue_free()
	box(Vector3(0.35, 0.13, 0.15), pos, color, shaurma)

func serve():
	if state != "готова":
		message = "Заверните и поджарьте!"
		return
	var a := plate.duplicate()
	var b := order.duplicate()
	a.sort()
	b.sort()
	if a == b:
		money += 100
		message = "Вкусно! +100"
		new_order()
	else:
		message = "Это не мой заказ!"
		reset_plate()

func reset_plate():
	plate.clear()
	state = "сборка"
	for child in shaurma.get_children():
		child.queue_free()

func new_order():
	reset_plate()
	patience = 40.0
	var extra = ["Помидор", "Огурец", "Соус"]
	extra.shuffle()
	order = ["Лаваш", "Мясо"] + extra.slice(0, randi_range(1, 3))
	customer.get_child(0).mesh.material.albedo_color = Color.from_hsv(randf(), 0.5, 0.7)

func _process(delta):
	patience -= delta
	if patience <= 0:
		message = "Клиент ушёл!"
		new_order()
	if state == "жарится":
		grill_time -= delta
		if grill_time <= 0:
			state = "готова"
			message = "Готово! Несите клиенту"
			show_roll(Vector3(1.4, 1.26, -1.15), Color("b9782f"))
	hud.text = "%s\nМонеты: %d   Время: %d\nЗаказ: %s\nШаурма: %s" % [message, money, ceili(patience), ", ".join(order), state]
