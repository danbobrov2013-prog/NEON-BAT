class_name Pitcher
extends Node3D

var ring: MeshInstance3D
var ring_mat: StandardMaterial3D
var body: Node3D
var flash := 0.0
var charge := 0.0
var t := 0.0

func _ready() -> void:
	position = Vector3(0, 0, -18)
	_build()

func _mat(color: Color, emission: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.7
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
	return m

func _build() -> void:
	var mound := MeshInstance3D.new()
	var mc := CylinderMesh.new()
	mc.top_radius = 2.2
	mc.bottom_radius = 2.4
	mc.height = 0.18
	mound.mesh = mc
	mound.material_override = _mat(DB.P.dirt)
	mound.position = Vector3(0, 0.09, 0)
	add_child(mound)
	body = Node3D.new()
	add_child(body)
	var bm := BoxMesh.new()
	bm.size = Vector3(1.2, 1.1, 1.5)
	var box := MeshInstance3D.new()
	box.mesh = bm
	box.material_override = _mat(DB.P.navy)
	box.position = Vector3(0, 1.15, 0)
	body.add_child(box)
	for i in 3:
		var leg := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(0.12, 1.0, 0.12)
		leg.mesh = lm
		leg.material_override = _mat(Color("0A1020"))
		var a := i * TAU / 3.0
		leg.position = Vector3(cos(a) * 0.5, 0.5, sin(a) * 0.5)
		leg.rotation.z = cos(a) * 0.25
		leg.rotation.x = -sin(a) * 0.25
		body.add_child(leg)
	ring_mat = _mat(DB.P.cyan, 1.0)
	ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.3
	tm.outer_radius = 0.42
	ring.mesh = tm
	ring.material_override = ring_mat
	ring.rotation.x = PI / 2.0
	ring.position = Vector3(0, 1.35, 0.78)
	body.add_child(ring)
	var barrel := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.28
	cm.bottom_radius = 0.28
	cm.height = 0.6
	barrel.mesh = cm
	barrel.material_override = _mat(Color("0A1020"))
	barrel.rotation.x = PI / 2.0
	barrel.position = Vector3(0, 1.35, 0.55)
	body.add_child(barrel)
	var lbl := Label3D.new()
	lbl.text = "PITCH-3000"
	lbl.font_size = 32
	lbl.pixel_size = 0.012
	lbl.modulate = DB.P.amber
	lbl.rotation.y = PI / 2.0
	lbl.position = Vector3(0.62, 1.5, 0)
	body.add_child(lbl)
	var ant := MeshInstance3D.new()
	var am := CylinderMesh.new()
	am.top_radius = 0.02
	am.bottom_radius = 0.02
	am.height = 0.5
	ant.mesh = am
	ant.material_override = _mat(DB.P.navy)
	ant.position = Vector3(-0.4, 1.95, -0.4)
	body.add_child(ant)
	var tip := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.05
	sm.height = 0.1
	tip.mesh = sm
	tip.material_override = _mat(DB.P.red, 1.5)
	tip.position = Vector3(-0.4, 2.22, -0.4)
	body.add_child(tip)

func muzzle() -> Vector3:
	return global_position + Vector3(0, 1.35, 0.9)

func set_charge(k: float) -> void:
	charge = k

func fire() -> void:
	flash = 1.0
	charge = 0.0
	var tw := create_tween()
	body.position.z = -0.18
	tw.tween_property(body, "position:z", 0.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _process(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt * 3.0)
	ring.rotation.z += dt * (1.0 + charge * 14.0 + flash * 20.0)
	ring_mat.emission_energy_multiplier = 0.6 + charge * 3.5 + flash * 5.0
	if charge > 0.75:
		body.position.x = sin(t * 70.0) * 0.012
	else:
		body.position.x = 0.0