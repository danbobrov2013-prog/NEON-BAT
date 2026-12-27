class_name Batter
extends Node3D

var bob: Node3D
var root_anim: Node3D
var torso: Node3D
var head: Node3D
var hands: Node3D
var trail: CPUParticles3D
var t := 0.0
var swinging := false

func _ready() -> void:
	position = Vector3(0.62, 0, 0.35)
	_build()

func _mat(color: Color, emission: float = 0.0, rough: float = 0.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
	return m

func _part(mesh: Mesh, pos: Vector3, mat: Material, parent: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _build() -> void:
	bob = Node3D.new()
	add_child(bob)
	root_anim = Node3D.new()
	bob.add_child(root_anim)
	var navy := _mat(DB.P.navy)
	var jersey := _mat(DB.P.magenta, 0.0, 0.55)
	for side in [-1, 1]:
		var leg := CapsuleMesh.new()
		leg.radius = 0.09
		leg.height = 0.5
		_part(leg, Vector3(side * 0.13, 0.32, 0), navy, root_anim)
		var shoe := BoxMesh.new()
		shoe.size = Vector3(0.16, 0.1, 0.3)
		_part(shoe, Vector3(side * 0.13, 0.05, -0.05), _mat(Color("0A1020")), root_anim)
	torso = Node3D.new()
	torso.position = Vector3(0, 0.62, 0)
	root_anim.add_child(torso)
	var body := CapsuleMesh.new()
	body.radius = 0.23
	body.height = 0.6
	_part(body, Vector3(0, 0.35, 0), jersey, torso)
	var stripe := BoxMesh.new()
	stripe.size = Vector3(0.47, 0.1, 0.42)
	_part(stripe, Vector3(0, 0.42, 0), _mat(DB.P.white), torso)
	var num := Label3D.new()
	num.text = "07"
	num.font_size = 48
	num.pixel_size = 0.008
	num.modulate = DB.P.white
	num.position = Vector3(0, 0.28, 0.235)
	torso.add_child(num)
	for side in [-1, 1]:
		var sleeve := SphereMesh.new()
		sleeve.radius = 0.09
		sleeve.height = 0.18
		_part(sleeve, Vector3(side * 0.27, 0.52, 0), jersey, torso)
	head = Node3D.new()
	head.position = Vector3(0, 0.78, 0)
	torso.add_child(head)
	var helmet := SphereMesh.new()
	helmet.radius = 0.17
	helmet.height = 0.34
	_part(helmet, Vector3(0, 0.05, 0), navy, head)
	var face := SphereMesh.new()
	face.radius = 0.145
	face.height = 0.29
	_part(face, Vector3(0, 0.02, -0.02), _mat(Color("E8E4DA")), head)
	var visor := BoxMesh.new()
	visor.size = Vector3(0.24, 0.09, 0.06)
	_part(visor, Vector3(0, 0.05, -0.14), _mat(DB.P.cyan, 1.6), head)
	var brim := BoxMesh.new()
	brim.size = Vector3(0.3, 0.03, 0.12)
	_part(brim, Vector3(0, 0.11, -0.16), navy, head)
	hands = Node3D.new()
	hands.position = Vector3(0.34, 1.02, -0.08)
	hands.rotation = Vector3(-0.35, 2.35, 0.15)
	root_anim.add_child(hands)
	for zz in [-0.06, 0.06]:
		var glove := SphereMesh.new()
		glove.radius = 0.07
		glove.height = 0.14
		_part(glove, Vector3(0, 0.02, zz), _mat(DB.P.white), hands)
	var bat_pivot := Node3D.new()
	bat_pivot.rotation.z = -0.85
	hands.add_child(bat_pivot)
	var bat := CylinderMesh.new()
	bat.top_radius = 0.05
	bat.bottom_radius = 0.028
	bat.height = 0.95
	_part(bat, Vector3(0, 0.5, 0), _mat(DB.P.amber, 0.0, 0.4), bat_pivot)
	var grip := CylinderMesh.new()
	grip.top_radius = 0.032
	grip.bottom_radius = 0.032
	grip.height = 0.22
	_part(grip, Vector3(0, 0.12, 0), navy, bat_pivot)
	var tipring := TorusMesh.new()
	tipring.inner_radius = 0.045
	tipring.outer_radius = 0.06
	_part(tipring, Vector3(0, 0.97, 0), _mat(DB.P.amber, 1.2), bat_pivot)
	var tip := Node3D.new()
	tip.position = Vector3(0, 1.0, 0)
	bat_pivot.add_child(tip)
	trail = CPUParticles3D.new()
	trail.amount = 30
	trail.lifetime = 0.16
	trail.local_coords = false
	trail.emitting = false
	trail.gravity = Vector3.ZERO
	trail.direction = Vector3.ZERO
	trail.spread = 0.0
	trail.initial_velocity_min = 0.0
	trail.initial_velocity_max = 0.0
	trail.scale_amount_min = 0.4
	trail.scale_amount_max = 1.0
	var tm := SphereMesh.new()
	tm.radius = 0.03
	tm.height = 0.06
	tm.radial_segments = 4
	tm.rings = 2
	trail.mesh = tm
	var tmat := StandardMaterial3D.new()
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tmat.vertex_color_use_as_albedo = true
	tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	trail.material_override = tmat
	trail.color = DB.P.amber
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color(DB.P.amber, 0.8), Color(DB.P.amber, 0.0)])
	trail.color_ramp = g
	tip.add_child(trail)

func swing() -> void:
	if swinging:
		return
	swinging = true
	trail.emitting = true
	var tw := create_tween()
	tw.tween_property(hands, "rotation:y", 2.9, 0.05).set_trans(Tween.TRANS_SINE)
	tw.tween_property(hands, "rotation:y", -1.9, 0.085).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(torso, "rotation:y", -0.5, 0.12)
	tw.parallel().tween_property(root_anim, "position:z", -0.12, 0.1)
	tw.tween_property(hands, "rotation:y", -2.5, 0.22).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(torso, "rotation:y", 0.35, 0.2)
	tw.parallel().tween_property(root_anim, "position:z", 0.0, 0.35)
	tw.tween_callback(func(): trail.emitting = false)
	tw.tween_property(hands, "rotation:y", 2.35, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.parallel().tween_property(torso, "rotation:y", 0.0, 0.4)
	tw.tween_callback(func(): swinging = false)

func cheer() -> void:
	var tw := create_tween()
	tw.tween_property(root_anim, "position:y", 0.45, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(root_anim, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func _process(dt: float) -> void:
	t += dt
	bob.position.y = sin(t * 2.2) * 0.02
	if not swinging:
		hands.rotation.x = -0.35 + sin(t * 2.2) * 0.03
	head.rotation.y = sin(t * 0.7) * 0.06