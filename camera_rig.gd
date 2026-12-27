class_name CamRig
extends Camera3D

enum Mode { IDLE, PITCH, FLIGHT, RESULT }

var mode: Mode = Mode.IDLE
var ball: Ball = null
var t := 0.0
var shake_amp := 0.0
var look_pos := Vector3(0, 1.2, -5)
var fov_t := 70.0


func _ready() -> void:
	current = true
	keep_aspect = Camera3D.KEEP_HEIGHT
	near = 0.05
	far = 900.0
	fov = 70.0
	position = Vector3(2.2, 2.7, 6.6)


func _portrait() -> bool:
	var s := get_viewport().get_visible_rect().size
	return s.y > s.x


func idle() -> void:
	mode = Mode.IDLE


func pitch_view() -> void:
	mode = Mode.PITCH


func chase(b: Ball) -> void:
	ball = b
	mode = Mode.FLIGHT


func result(b: Ball) -> void:
	ball = b
	mode = Mode.RESULT


func shake(a: float) -> void:
	shake_amp = maxf(shake_amp, a)


func _process(dt: float) -> void:
	t += dt
	var port := _portrait()
	var dp: Vector3 = position
	var dl: Vector3 = look_pos
	var k := 6.0

	match mode:
		Mode.IDLE:
			if port:
				dp = Vector3(2.2 + sin(t * 0.25) * 0.35, 2.7 + sin(t * 0.18) * 0.12, 6.6 + cos(t * 0.21) * 0.3)
				dl = Vector3(0, 1.25, -5)
				fov_t = 70.0
			else:
				dp = Vector3(3.4 + sin(t * 0.25) * 0.5, 2.3 + sin(t * 0.18) * 0.15, 4.8 + cos(t * 0.21) * 0.4)
				dl = Vector3(0, 1.15, -4)
				fov_t = 55.0
		Mode.PITCH:
			if port:
				dp = Vector3(1.9, 2.35, 5.8)
				dl = Vector3(0, 1.35, -9)
				fov_t = 72.0
			else:
				dp = Vector3(2.7, 1.95, 3.6)
				dl = Vector3(0, 1.25, -8)
				fov_t = 57.0
		Mode.FLIGHT:
			if ball != null:
				var bp := ball.global_position
				if port:
					dp = bp + Vector3(1.5, clampf(bp.y * 0.5 + 2.0, 1.8, 28.0), 8.6)
					fov_t = 76.0
				else:
					dp = bp + Vector3(2.6, clampf(bp.y * 0.5 + 1.8, 1.6, 26.0), 6.8)
					fov_t = 62.0
				dl = bp + (ball.velocity.normalized() * 3.0 if ball.velocity.length() > 0.5 else Vector3(0, 0, -3))
				k = 7.5
		Mode.RESULT:
			if ball != null:
				var a := t * 0.3
				var rad := 6.2 if port else 5.5
				var hgt := 2.8 if port else 2.2
				dp = ball.global_position + Vector3(sin(a) * rad, hgt, cos(a) * rad)
				dp.y = maxf(dp.y, 1.3)
				dl = ball.global_position + Vector3(0, 0.4, 0)
				k = 3.0
				fov_t = 64.0 if port else 50.0

	position = position.lerp(dp, 1.0 - exp(-k * dt))
	look_pos = look_pos.lerp(dl, 1.0 - exp(-8.0 * dt))

	if shake_amp > 0.001:
		position += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * shake_amp * 0.12
		shake_amp *= exp(-6.0 * dt)
	else:
		shake_amp = 0.0

	if position.distance_to(look_pos) > 0.1:
		look_at(look_pos)
	fov = lerpf(fov, fov_t, 1.0 - exp(-4.0 * dt))