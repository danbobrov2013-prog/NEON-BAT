class_name Ball
extends Node3D

signal landed
signal bounced(impact: float)
signal wall_hit

enum St { HIDDEN, PITCH, FLIGHT, ROLL, STOP }

const R := 0.12

var state: St = St.HIDDEN
var velocity := Vector3.ZERO
var def := {}
var spin_axis := Vector3(1, 0.3, 0).normalized()
var apex := 0.0
var grav := 9.8
var drag := 0.012
var bounce := 0.42

var mesh: MeshInstance3D
var mat: StandardMaterial3D
var seam: Node3D
var trail: CPUParticles3D
var light: OmniLight3D
var blob: MeshInstance3D
var blob_mat: StandardMaterial3D

func _ready() -> void:
	_build()

func _build() -> void:
	mat = StandardMaterial3D.new()
	mat.roughness = 0.6
	mesh = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = R
	sm.height = R * 2.0
	mesh.mesh = sm
	mesh.material_override = mat
	add_child(mesh)
	seam = Node3D.new()
	add_child(seam)
	var seam_mat := StandardMaterial3D.new()
	seam_mat.albedo_color = Color("E23B4E")
	seam_mat.roughness = 0.5
	for rot in [Vector3.ZERO, Vector3(PI / 2.0, 0, 0)]:
		var ti := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.112
		tm.outer_radius = 0.132
		ti.mesh = tm
		ti.material_override = seam_mat
		ti.rotation = rot
		seam.add_child(ti)
	trail = CPUParticles3D.new()
	trail.amount = 70
	trail.lifetime = 0.45
	trail.local_coords = false
	trail.emitting = false
	trail.gravity = Vector3.ZERO
	trail.direction = Vector3.ZERO
	trail.spread = 0.0
	trail.initial_velocity_min = 0.0
	trail.initial_velocity_max = 0.0
	trail.scale_amount_min = 0.5
	trail.scale_amount_max = 1.1
	var tm2 := SphereMesh.new()
	tm2.radius = 0.045
	tm2.height = 0.09
	tm2.radial_segments = 6
	tm2.rings = 3
	trail.mesh = tm2
	var tmat := StandardMaterial3D.new()
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tmat.vertex_color_use_as_albedo = true
	tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	trail.material_override = tmat
	add_child(trail)
	light = OmniLight3D.new()
	light.omni_range = 5.0
	light.light_energy = 0.0
	light.visible = false
	add_child(light)
	blob_mat = StandardMaterial3D.new()
	blob_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blob_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blob_mat.albedo_color = Color(0, 0, 0, 0.35)
	blob = MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.16
	bm.bottom_radius = 0.16
	bm.height = 0.004
	bm.radial_segments = 16
	blob.mesh = bm
	blob.material_override = blob_mat
	blob.top_level = true
	blob.visible = false
	add_child(blob)

func setup(d: Dictionary) -> void:
	def = d
	mat.albedo_color = d.color
	mat.metallic = d.metal
	mat.roughness = 0.35 if d.metal > 0.5 else 0.6
	if d.glow > 0.0:
		mat.emission_enabled = true
		mat.emission = d.color
		mat.emission_energy_multiplier = d.glow * 0.7
		light.light_energy = d.glow
		light.light_color = d.trail
		light.visible = true
	else:
		mat.emission_enabled = false
		light.visible = false
	seam.visible = d.get("seam", false)
	trail.color = d.trail
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color(d.trail, 0.85), Color(d.trail, 0.0)])
	trail.color_ramp = g

func launch(pos: Vector3, vel: Vector3) -> void:
	var st := Game.stats()
	grav = st.grav
	drag = st.drag
	bounce = st.bounce
	global_position = pos
	velocity = vel
	apex = pos.y
	state = St.FLIGHT
	visible = true
	blob.visible = true
	trail.emitting = true
	spin_axis = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()

func distance() -> float:
	return Vector2(global_position.x, global_position.z).length()

func reset() -> void:
	state = St.HIDDEN
	visible = false
	blob.visible = false
	trail.emitting = false
	velocity = Vector3.ZERO

func _process(dt: float) -> void:
	if state == St.PITCH:
		rotate_object_local(spin_axis, dt * 10.0)
	elif state == St.FLIGHT or state == St.ROLL:
		rotate_object_local(spin_axis, dt * (velocity.length() * 1.5 + 2.0))

func _physics_process(dt: float) -> void:
	if state == St.FLIGHT:
		velocity *= maxf(0.0, 1.0 - drag * dt)
		velocity.y -= grav * dt
		global_position += velocity * dt
		apex = maxf(apex, global_position.y)
		if global_position.z <= World.WALL_Z + R:
			global_position.z = World.WALL_Z + R
			velocity.z = absf(velocity.z) * 0.35
			wall_hit.emit()
		if global_position.y <= R:
			global_position.y = R
			if velocity.y < -1.6:
				bounced.emit(-velocity.y)
				velocity.y = -velocity.y * bounce
				velocity.x *= 0.72
				velocity.z *= 0.72
			else:
				velocity.y = 0.0
				state = St.ROLL
				trail.emitting = false
	elif state == St.ROLL:
		var hv := Vector3(velocity.x, 0, velocity.z)
		var sp := hv.length()
		if sp > 0.0:
			var ns := maxf(0.0, sp - 4.5 * dt)
			velocity.x = hv.x / sp * ns
			velocity.z = hv.z / sp * ns
			global_position += Vector3(velocity.x, 0, velocity.z) * dt
			if global_position.z <= World.WALL_Z + R:
				global_position.z = World.WALL_Z + R
				velocity.z = absf(velocity.z) * 0.3
			if ns < 0.35:
				state = St.STOP
				landed.emit()
	if visible and state != St.HIDDEN:
		blob.global_position = Vector3(global_position.x, 0.02, global_position.z)
		var h := global_position.y
		var s := clampf(1.0 / (1.0 + h * 0.12), 0.25, 1.0)
		blob.scale = Vector3(s, 1.0, s)
		blob_mat.albedo_color.a = 0.35 * s