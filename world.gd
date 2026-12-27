class_name World
extends Node3D

const FIELD_W := 140.0
const WALL_Z := -420.0

var target_ring: MeshInstance3D
var target_lbl: Label3D
var best_line: MeshInstance3D
var best_lbl: Label3D
var score_best: Label3D
var score_last: Label3D
var ring_mat: StandardMaterial3D
var t := 0.0
var flash_t := 0.0

func _ready() -> void:
	_build()

func _mat(color: Color, emission: float = 0.0, metal: float = 0.0, rough: float = 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
	return m

func _flat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi

func _label3d(text: String, pos: Vector3, fsize: int, color: Color, px: float = 0.02, bill: bool = true) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = fsize
	l.pixel_size = px
	l.modulate = color
	l.outline_size = 6
	l.outline_modulate = Color(0, 0, 0, 0.6)
	if bill:
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = pos
	add_child(l)
	return l

func _ramp(c: Color) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color(c, 0.85), Color(c, 0.0)])
	return g

func _build() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("04060F")
	sm.sky_horizon_color = Color("16294A")
	sm.ground_horizon_color = Color("0A1220")
	sm.ground_bottom_color = Color("030408")
	sm.sun_angle_max = 20.0
	sm.sun_curve = 0.15
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("2A3B63")
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.15
	env.glow_hdr_threshold = 0.85
	env.fog_enabled = true
	env.fog_light_color = Color("0B1730")
	env.fog_density = 0.003
	env.fog_sky_affect = 0.35
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.15
	env.adjustment_contrast = 1.05
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var moon := DirectionalLight3D.new()
	moon.light_color = Color("7FA8FF")
	moon.light_energy = 0.55
	moon.rotation_degrees = Vector3(-52, -38, 0)
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 60.0
	add_child(moon)

	var ground := MeshInstance3D.new()
	var gp := PlaneMesh.new()
	gp.size = Vector2(560, 560)
	ground.mesh = gp
	ground.material_override = _mat(DB.P.grass1, 0.0, 0.0, 1.0)
	ground.position = Vector3(0, 0, -170)
	add_child(ground)
	for i in 17:
		if i % 2 == 0:
			var strip := MeshInstance3D.new()
			var sp := PlaneMesh.new()
			sp.size = Vector2(FIELD_W, 25)
			strip.mesh = sp
			strip.material_override = _mat(DB.P.grass2, 0.0, 0.0, 1.0)
			strip.position = Vector3(0, 0.005, -12.5 - i * 25)
			add_child(strip)

	var line_mat := _mat(DB.P.acid, 0.6)
	_box(Vector3(0.35, 0.02, 425), Vector3(-70, 0.02, -212), line_mat)
	_box(Vector3(0.35, 0.02, 425), Vector3(70, 0.02, -212), line_mat)
	var arc_mat := _mat(Color("1E5A40"), 0.3)
	for d in range(25, 401, 25):
		_box(Vector3(FIELD_W, 0.015, 0.3), Vector3(0, 0.015, -d), arc_mat)
		_label3d(str(d), Vector3(74, 0.5, -d), 48, Color("9FE8B0"), 0.018)
		if d % 100 == 0:
			_label3d(str(d) + " м", Vector3(-74, 0.5, -d), 48, Color("9FE8B0"), 0.018)

	var mound := MeshInstance3D.new()
	var mc := CylinderMesh.new()
	mc.top_radius = 9.0
	mc.bottom_radius = 9.0
	mc.height = 0.02
	mound.mesh = mc
	mound.material_override = _mat(DB.P.dirt)
	mound.position = Vector3(0, 0.012, 0)
	add_child(mound)
	_box(Vector3(0.55, 0.02, 0.55), Vector3(0, 0.03, 0), _mat(DB.P.white, 0.2))
	_box(Vector3(0.5, 0.02, 1.1), Vector3(-0.75, 0.03, 0.2), _mat(DB.P.acid, 0.5))
	_box(Vector3(0.5, 0.02, 1.1), Vector3(0.75, 0.03, 0.2), _mat(DB.P.acid, 0.5))

	var frame_mat := _mat(DB.P.navy)
	_box(Vector3(0.3, 5, 0.3), Vector3(-7, 2.5, 3), frame_mat)
	_box(Vector3(0.3, 5, 0.3), Vector3(7, 2.5, 3), frame_mat)
	_box(Vector3(14.3, 0.3, 0.3), Vector3(0, 5, 3), frame_mat)
	var net_mat := StandardMaterial3D.new()
	net_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	net_mat.albedo_color = Color("2BD9FF", 0.08)
	net_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_box(Vector3(14, 5, 0.06), Vector3(0, 2.5, 3.05), net_mat)
	for i in 5:
		_box(Vector3(14, 0.04, 0.08), Vector3(0, 0.6 + i * 1.0, 3.05), _mat(Color("2BD9FF", 0.35), 0.4))

	_box(Vector3(FIELD_W + 8, 6, 0.8), Vector3(0, 3, WALL_Z - 0.4), _mat(DB.P.navy))
	_box(Vector3(FIELD_W + 8, 0.25, 0.9), Vector3(0, 6.1, WALL_Z - 0.4), _mat(DB.P.acid, 1.2))
	_label3d("420 м", Vector3(0, 4.4, WALL_Z + 0.2), 96, DB.P.amber, 0.03, false)

	var ad_colors := [DB.P.magenta, DB.P.cyan, DB.P.amber, DB.P.acid]
	var ad_texts := ["NEON LEAGUE", "БУМ!", "ХОУМ-РАН", "ДАЛЬШЕ!", "ЛИГА 3000"]
	for i in 10:
		var z := -20.0 - i * 40.0
		var c: Color = ad_colors[i % 4]
		for side in [-1, 1]:
			_box(Vector3(0.4, 1.1, 16), Vector3(side * 71.0, 0.55, z), _mat(DB.P.navy))
			_box(Vector3(0.12, 0.7, 15), Vector3(side * 70.75, 0.55, z), _mat(c, 0.9))
			_label3d(ad_texts[i % 5], Vector3(side * 70.2, 1.5, z), 40, c, 0.015)

	var stand_mat := _mat(Color("0A1020"))
	for side in [-1, 1]:
		_box(Vector3(12, 9, 440), Vector3(side * 84.0, 4.5, -195), stand_mat)
		for j in 3:
			var sc: Color = [DB.P.cyan, DB.P.magenta, DB.P.amber][j]
			_box(Vector3(0.2, 0.15, 440), Vector3(side * 78.2, 2.5 + j * 2.0, -195), _mat(Color(sc, 0.8), 0.7))
	_box(Vector3(180, 10, 10), Vector3(0, 5, -436), stand_mat)

	var crowd := MultiMesh.new()
	crowd.transform_format = MultiMesh.TRANSFORM_3D
	crowd.use_colors = true
	crowd.instance_count = 700
	var cm := SphereMesh.new()
	cm.radius = 0.12
	cm.height = 0.24
	cm.radial_segments = 6
	cm.rings = 3
	crowd.mesh = cm
	var cmat := StandardMaterial3D.new()
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cmat.vertex_color_use_as_albedo = true
	cmat.albedo_color = Color.WHITE
	var crowd_mi := MultiMeshInstance3D.new()
	crowd_mi.multimesh = crowd
	crowd_mi.material_override = cmat
	add_child(crowd_mi)
	var crowd_cols := [DB.P.cyan, DB.P.magenta, DB.P.amber, DB.P.white, DB.P.acid]
	for i in 700:
		var pos: Vector3
		if randf() < 0.6:
			var side := -1.0 if randf() < 0.5 else 1.0
			pos = Vector3(side * randf_range(79, 89), randf_range(1.5, 8), randf_range(-430, 15))
		else:
			pos = Vector3(randf_range(-85, 85), randf_range(1.5, 8.5), randf_range(-434, -428))
		crowd.set_instance_transform(i, Transform3D(Basis(), pos))
		var cc: Color = crowd_cols[randi() % crowd_cols.size()]
		crowd.set_instance_color(i, Color(cc, 1.0) * 0.7)

	for tp in [Vector2(-62, -70), Vector2(62, -70), Vector2(-62, -300), Vector2(62, -300)]:
		var pole := MeshInstance3D.new()
		var pc := CylinderMesh.new()
		pc.top_radius = 0.3
		pc.bottom_radius = 0.4
		pc.height = 18.0
		pole.mesh = pc
		pole.material_override = _mat(DB.P.navy)
		pole.position = Vector3(tp.x, 9, tp.y)
		add_child(pole)
		_box(Vector3(4, 1.4, 1), Vector3(tp.x, 18.5, tp.y), _mat(DB.P.navy))
		for j in 6:
			_box(Vector3(0.5, 0.5, 0.2), Vector3(tp.x - 1.5 + j * 0.6, 18.5, tp.y + 0.55), _mat(Color("CFE8FF"), 2.0))
		var spot := SpotLight3D.new()
		spot.light_color = Color("CFE8FF")
		spot.light_energy = 3.0
		spot.spot_range = 140.0
		spot.spot_angle = 50.0
		spot.position = Vector3(tp.x, 18.5, tp.y)
		add_child(spot)
		spot.look_at(Vector3(0, 0, tp.y * 0.4))

	_box(Vector3(30, 11, 1), Vector3(0, 13, -437), _mat(DB.P.navy))
	_box(Vector3(30.4, 0.3, 1.1), Vector3(0, 18.6, -437), _mat(DB.P.acid, 1.0))
	_box(Vector3(30.4, 0.3, 1.1), Vector3(0, 7.4, -437), _mat(DB.P.magenta, 1.0))
	_label3d("NEON BAT", Vector3(0, 16.6, -436.3), 140, DB.P.magenta, 0.035, false)
	_label3d("РЕКОРД", Vector3(-8, 13.6, -436.3), 60, DB.P.cyan, 0.02, false)
	score_best = _label3d("0.0", Vector3(-8, 11.4, -436.3), 120, DB.P.white, 0.03, false)
	_label3d("ПОСЛЕДНИЙ", Vector3(8, 13.6, -436.3), 60, DB.P.cyan, 0.02, false)
	score_last = _label3d("0.0", Vector3(8, 11.4, -436.3), 120, DB.P.white, 0.03, false)

	var stars := MultiMesh.new()
	stars.transform_format = MultiMesh.TRANSFORM_3D
	stars.use_colors = true
	stars.instance_count = 240
	var smsh := SphereMesh.new()
	smsh.radius = 0.3
	smsh.height = 0.6
	smsh.radial_segments = 4
	smsh.rings = 2
	stars.mesh = smsh
	var stars_mi := MultiMeshInstance3D.new()
	stars_mi.multimesh = stars
	stars_mi.material_override = cmat
	add_child(stars_mi)
	for i in 240:
		var th := randf() * TAU
		var ph := randf_range(0.15, 1.3)
		var pos := Vector3(cos(th) * cos(ph), sin(ph), sin(th) * cos(ph)) * 250.0
		stars.set_instance_transform(i, Transform3D(Basis(), pos))
		var sc2: Color = [DB.P.white, DB.P.cyan, DB.P.amber][randi() % 3]
		stars.set_instance_color(i, Color(sc2, 1.0) * randf_range(0.4, 1.0))

	var dust := CPUParticles3D.new()
	dust.amount = 90
	dust.lifetime = 6.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(60, 5, 120)
	dust.direction = Vector3(0, 1, 0)
	dust.spread = 180.0
	dust.gravity = Vector3.ZERO
	dust.initial_velocity_min = 0.2
	dust.initial_velocity_max = 0.6
	dust.scale_amount_min = 0.5
	dust.scale_amount_max = 1.2
	var dm := SphereMesh.new()
	dm.radius = 0.03
	dm.height = 0.06
	dm.radial_segments = 4
	dm.rings = 2
	dust.mesh = dm
	dust.material_override = _flat(Color.WHITE)
	dust.color = Color(DB.P.cyan, 0.3)
	var dg := Gradient.new()
	dg.offsets = PackedFloat32Array([0.0, 0.2, 0.8, 1.0])
	dg.colors = PackedColorArray([Color(DB.P.cyan, 0), Color(DB.P.cyan, 0.35), Color(DB.P.cyan, 0.35), Color(DB.P.cyan, 0)])
	dust.color_ramp = dg
	dust.position = Vector3(0, 4, -80)
	add_child(dust)

	ring_mat = _mat(DB.P.acid, 1.5)
	target_ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 2.4
	tm.outer_radius = 2.9
	target_ring.mesh = tm
	target_ring.material_override = ring_mat
	add_child(target_ring)
	target_lbl = _label3d("ЦЕЛЬ", Vector3.ZERO, 56, DB.P.acid, 0.02)

	best_line = _box(Vector3(FIELD_W, 0.02, 0.35), Vector3.ZERO, _mat(DB.P.amber, 1.0))
	best_lbl = _label3d("РЕКОРД", Vector3.ZERO, 52, DB.P.amber, 0.018)
	set_best(Game.best)
	set_target(Game.target())
	set_score(Game.best, 0.0)

func set_best(v: float) -> void:
	best_line.visible = v > 0.0
	best_lbl.visible = v > 0.0
	if v > 0.0:
		best_line.position = Vector3(0, 0.025, -v)
		best_lbl.position = Vector3(0, 1.2, -v)
		best_lbl.text = "РЕКОРД · %.1f м" % v

func set_target(v: float) -> void:
	target_ring.position = Vector3(0, 0.08, -v)
	target_lbl.position = Vector3(0, 2.2, -v)
	target_lbl.text = "ЦЕЛЬ · %d м" % int(v)

func set_score(b: float, last: float) -> void:
	score_best.text = "%.1f" % b
	score_last.text = "%.1f" % last

func flash_target() -> void:
	flash_t = 1.0
	burst(target_ring.position + Vector3(0, 0.3, 0), DB.P.acid, 30, 7.0)

func burst(pos: Vector3, color: Color, amount: int = 24, vel: float = 6.0) -> void:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = 0.9
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector3(0, 1, 0)
	p.spread = 70.0
	p.gravity = Vector3(0, -12, 0)
	p.initial_velocity_min = vel * 0.5
	p.initial_velocity_max = vel
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	p.angular_velocity_min = -300.0
	p.angular_velocity_max = 300.0
	var bm := BoxMesh.new()
	bm.size = Vector3(0.09, 0.09, 0.09)
	p.mesh = bm
	p.material_override = _flat(Color.WHITE)
	p.color = color
	p.color_ramp = _ramp(color)
	p.position = pos
	add_child(p)
	p.emitting = true
	get_tree().create_timer(2.0).timeout.connect(p.queue_free)

func confetti(pos: Vector3) -> void:
	for c in [DB.P.magenta, DB.P.cyan, DB.P.amber]:
		burst(pos + Vector3(0, 1, 0), c, 40, 9.0)

func _process(dt: float) -> void:
	t += dt
	flash_t = maxf(0.0, flash_t - dt * 2.0)
	ring_mat.emission_energy_multiplier = 1.2 + sin(t * 3.0) * 0.6 + flash_t * 4.0
	var s := 1.0 + sin(t * 3.0) * 0.05 + flash_t * 0.4
	target_ring.scale = Vector3(s, 1.0, s)