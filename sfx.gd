extends Node

const SR := 16000

var streams := {}
var pool: Array = []
var music: AudioStreamPlayer
var amb: AudioStreamPlayer

func _ready() -> void:
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	call_deferred("_init_audio")

func _init_audio() -> void:
	_gen_all()
	music = AudioStreamPlayer.new()
	music.stream = streams.music
	music.volume_db = -13.0
	add_child(music)
	music.play()
	amb = AudioStreamPlayer.new()
	amb.stream = streams.amb
	amb.volume_db = -26.0
	add_child(amb)
	amb.play()
	set_muted(Game.muted)

func set_muted(m: bool) -> void:
	AudioServer.set_bus_volume_db(0, -80.0 if m else 0.0)

func play(sname: String, vol: float = 0.0, pitch: float = 1.0) -> void:
	if not streams.has(sname):
		return
	var p: AudioStreamPlayer = null
	for q in pool:
		if not q.playing:
			p = q
			break
	if p == null:
		p = pool[0]
	p.stream = streams[sname]
	p.volume_db = vol
	p.pitch_scale = pitch * randf_range(0.97, 1.03)
	p.play()

func _buf(sec: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(sec * SR))
	return b

func _tone(b: PackedFloat32Array, t0: float, dur: float, f0: float, f1: float, amp: float, shape: int = 0, att: float = 0.005, rel: float = 0.05) -> void:
	var s := int(t0 * SR)
	var e := mini(b.size(), int((t0 + dur) * SR))
	var ph := 0.0
	for i in range(s, e):
		var t := float(i - s) / SR
		var k := float(i - s) / maxf(1.0, float(e - s))
		var f := lerpf(f0, f1, k)
		ph += TAU * f / SR
		var v := sin(ph)
		if shape == 1:
			v = signf(v) * 0.6
		elif shape == 2:
			v = (fmod(ph, TAU) / TAU * 2.0 - 1.0) * 0.7
		elif shape == 3:
			v = asin(sin(ph)) * (2.0 / PI) * 0.9
		var env := minf(1.0, t / maxf(att, 0.001)) * minf(1.0, (dur - t) / maxf(rel, 0.001))
		b[i] += v * amp * maxf(env, 0.0)

func _noise(b: PackedFloat32Array, t0: float, dur: float, amp: float, lp0: float, lp1: float, att: float = 0.003, rel: float = 0.05, hp: bool = false) -> void:
	var s := int(t0 * SR)
	var e := mini(b.size(), int((t0 + dur) * SR))
	var y := 0.0
	for i in range(s, e):
		var t := float(i - s) / SR
		var k := float(i - s) / maxf(1.0, float(e - s))
		var cut := minf(lerpf(lp0, lp1, k), 7000.0)
		var a := 1.0 - exp(-TAU * cut / SR)
		var x := randf() * 2.0 - 1.0
		y += a * (x - y)
		var v := (x - y) if hp else y * 3.0
		var env := minf(1.0, t / maxf(att, 0.001)) * minf(1.0, (dur - t) / maxf(rel, 0.001))
		b[i] += v * amp * maxf(env, 0.0)

func _wav(b: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var n := b.size()
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in n:
		var v := b[i] / (1.0 + 0.3 * absf(b[i]))
		bytes.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SR
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = n
	return w

func _gen_all() -> void:
	var b: PackedFloat32Array
	b = _buf(0.07); _tone(b, 0, 0.05, 1300, 700, 0.5, 1, 0.002, 0.03); streams.click = _wav(b)
	b = _buf(0.22); _noise(b, 0, 0.2, 0.7, 600, 4500, 0.05, 0.08); streams.whoosh = _wav(b)
	b = _buf(0.25)
	_noise(b, 0, 0.05, 1.2, 7000, 2000, 0.001, 0.04, true)
	_tone(b, 0, 0.1, 180, 70, 0.9, 0, 0.001, 0.08)
	_noise(b, 0.01, 0.12, 0.5, 3000, 600, 0.002, 0.1)
	streams.crack = _wav(b)
	b = _buf(0.5)
	_tone(b, 0, 0.18, 880, 880, 0.35)
	_tone(b, 0.09, 0.3, 1318.5, 1318.5, 0.3)
	_tone(b, 0.18, 0.28, 1760, 1760, 0.2)
	streams.perfect = _wav(b)
	b = _buf(0.2); _tone(b, 0, 0.07, 1568, 1568, 0.3); _tone(b, 0.07, 0.12, 2093, 2093, 0.3); streams.coin = _wav(b)
	b = _buf(0.3); _noise(b, 0, 0.15, 0.9, 900, 150, 0.002, 0.12); _tone(b, 0, 0.16, 90, 45, 0.8); streams.thud = _wav(b)
	b = _buf(0.15); _noise(b, 0, 0.06, 0.5, 1200, 300, 0.002, 0.05); _tone(b, 0, 0.08, 120, 60, 0.3); streams.bounce = _wav(b)
	b = _buf(0.4); _tone(b, 0, 0.3, 320, 110, 0.5, 2, 0.005, 0.15); streams.strike = _wav(b)
	b = _buf(0.45); _tone(b, 0, 0.1, 1046, 1046, 0.3); _tone(b, 0.09, 0.1, 1318, 1318, 0.3); _tone(b, 0.18, 0.2, 1568, 1568, 0.3); streams.buy = _wav(b)
	b = _buf(0.5); _tone(b, 0, 0.12, 660, 660, 0.25); _tone(b, 0.08, 0.12, 990, 990, 0.25); _tone(b, 0.16, 0.25, 1320, 1320, 0.25); _noise(b, 0.1, 0.3, 0.12, 6000, 7000, 0.05, 0.15, true); streams.card = _wav(b)
	b = _buf(0.7)
	_tone(b, 0, 0.18, 523, 523, 0.35); _tone(b, 0.1, 0.18, 659, 659, 0.35)
	_tone(b, 0.2, 0.18, 784, 784, 0.35); _tone(b, 0.3, 0.35, 1046, 1046, 0.35)
	streams.levelup = _wav(b)
	b = _buf(0.15); _tone(b, 0, 0.12, 420, 980, 0.35, 0, 0.005, 0.05); streams.pitch = _wav(b)
	b = _buf(0.85); _tone(b, 0, 0.8, 180, 720, 0.22, 0, 0.2, 0.1); _noise(b, 0, 0.8, 0.15, 400, 2500, 0.3, 0.1); streams.charge = _wav(b)
	b = _buf(0.4); _tone(b, 0, 0.12, 988, 988, 0.3); _tone(b, 0.1, 0.25, 1480, 1480, 0.3); streams.target = _wav(b)
	b = _buf(1.6)
	var notes := [523.25, 659.25, 783.99, 1046.5, 1318.5]
	for i in 5:
		_tone(b, i * 0.12, 0.5, notes[i], notes[i], 0.32, 0, 0.01, 0.2)
	_tone(b, 0.6, 0.9, 1046.5, 1046.5, 0.2, 3, 0.05, 0.5)
	streams.fanfare = _wav(b)
	b = _buf(2.2)
	var y := 0.0
	var n := b.size()
	for i in n:
		var x := randf() * 2.0 - 1.0
		y = (y + 0.04 * x) / 1.04
		var k := float(i) / n
		var t := float(i) / SR
		var env := pow(sin(PI * k), 0.7) * (0.6 + 0.4 * sin(TAU * 3.0 * t))
		b[i] = y * env * 6.0
	_tone(b, 0.3, 0.25, 2200, 2800, 0.1)
	_tone(b, 0.9, 0.3, 2400, 2000, 0.08)
	streams.cheer = _wav(b)
	b = _buf(0.09); _tone(b, 0, 0.07, 900, 1400, 0.35, 0, 0.002, 0.03); streams.equip = _wav(b)
	_gen_music()
	_gen_amb()

func _gen_music() -> void:
	var beat := 60.0 / 112.0
	var length := beat * 16.0
	var b := _buf(length)
	var bass := [55.0, 55.0, 65.41, 49.0]
	var chords := [[220.0, 261.63, 329.63], [174.61, 220.0, 261.63], [196.0, 261.63, 329.63], [196.0, 246.94, 293.66]]
	var arp := [440.0, 523.25, 659.25, 783.99, 659.25, 523.25]
	for i in 16:
		var t := i * beat
		_tone(b, t, 0.12, 130, 42, 0.85, 0, 0.001, 0.1)
		_noise(b, t, 0.012, 0.4, 7000, 7000, 0.001, 0.01, true)
		_noise(b, t + beat * 0.5, 0.03, 0.12, 7000, 7000, 0.001, 0.025, true)
		if i % 4 == 1 or i % 4 == 3:
			_noise(b, t, 0.12, 0.28, 4000, 1500, 0.001, 0.1)
			_tone(b, t, 0.07, 210, 160, 0.18)
		var f: float = bass[i % 4]
		_tone(b, t, beat * 0.85, f, f, 0.30, 3, 0.01, 0.1)
		_tone(b, t, beat * 0.85, f, f, 0.15, 0, 0.01, 0.1)
		if i % 4 == 3:
			_tone(b, t + beat * 0.5, 0.1, 1568, 1568, 0.06)
	for c in 4:
		for f in chords[c]:
			_tone(b, c * beat * 4.0, beat * 4.0, f, f, 0.055, 0, 0.5, 0.8)
	var steps := int(length / (beat * 0.25))
	for k in steps:
		var t := k * beat * 0.25
		var f: float = arp[k % 6]
		_tone(b, t, 0.1, f, f, 0.085, 0, 0.004, 0.07)
		if t + beat * 0.75 + 0.08 < length:
			_tone(b, t + beat * 0.75, 0.06, f, f, 0.03, 0, 0.004, 0.05)
	streams.music = _wav(b, true)

func _gen_amb() -> void:
	var b := _buf(4.0)
	var y := 0.0
	var n := b.size()
	for i in n:
		var x := randf() * 2.0 - 1.0
		y = (y + 0.03 * x) / 1.03
		var t := float(i) / SR
		b[i] = y * (0.6 + 0.4 * sin(TAU * t / 3.7)) * 4.0
	for i in 800:
		var k := float(i) / 800.0
		b[i] *= k
		b[n - 1 - i] *= k
	streams.amb = _wav(b, true)