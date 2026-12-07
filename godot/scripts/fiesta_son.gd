extends Node3D
## What the Pecados y Danzantes sound like (referencias/corpus/LEEME.md): the Danzantes' drum, steady and the same
## over and over, the Porra's wooden clap on it, the sonajas and the Madama's castanets; and of the Pecados, who have
## no music, the salvas (a dry bang), their growls and the rasp of their staffs on the ground, and the Pecado
## Mayor's howl. All but the howls are made here, sample by sample: nothing recorded, nobody's to credit. The howls
## are wolves' (the user, 7 Dec 2026: «Sí, bájatelos»), both CC0 (assets/audio/CREDITOS.txt): the Pecado Mayor's,
## four seconds of a lone wolf recorded by betchkal; and all the Pecados' together ("coro": the user, the same day,
## «quizás el coro de lobos suene bien, ya que aullan varios a la vez a veces y quede bien en grupo»), five seconds of
## a pack recorded by Nivatius. The howl made here (_aullido) is what sounds if either file is not there.
##
## The dance is one loop that sounds from where the drum is; the rest are single sounds from the church's end of
## the square. They are heard from as far as they would be, and from the right side.

const RATE := 22050
const LOOP := 2.0                   # seconds the dance's loop lasts: four beats of the drum
const RECORDED := {"aullido": "res://assets/audio/aullido.ogg", "coro": "res://assets/audio/aullido_coro.ogg"}

var drum: AudioStreamPlayer3D
var _one: Array = []                # the players of the single sounds, by turns
var _next := 0
var _made := {}
var _rng := RandomNumberGenerator.new()
var played := {}                    # name -> how many times (the self-test)

## the players, where each sounds from; the sounds themselves are made when they are first wanted (warm)
func setup(at_drum: Vector3, at_pecados: Vector3) -> void:
	_rng.seed = 1985
	drum = AudioStreamPlayer3D.new()
	drum.bus = "SFX"
	drum.unit_size = 14.0
	drum.max_distance = 130.0
	drum.volume_db = -4.0
	add_child(drum)
	drum.global_position = at_drum
	for k in range(4):
		var p := AudioStreamPlayer3D.new()
		p.bus = "SFX"
		p.unit_size = 22.0
		p.max_distance = 320.0
		add_child(p)
		p.global_position = at_pecados
		_one.append(p)

## makes one of the sounds not made yet, if any is left: true while there was one to make
func warm() -> bool:
	for name in ["danza", "salva", "grunido", "aullido", "coro"]:
		if not _made.has(name):
			sound(name)
			return true
	return false

## the dance's loop on or off; `t`: where in the morning we are, so it falls in with the feet
func dance(on: bool, t: float) -> void:
	if on and not drum.playing:
		if drum.stream == null:
			drum.stream = sound("danza")
		drum.play(fposmod(t, LOOP))
	elif not on and drum.playing:
		drum.stop()

func play(name: String, db := 0.0) -> void:
	var p: AudioStreamPlayer3D = _one[_next]
	_next = (_next + 1) % _one.size()
	p.stream = sound(name)
	p.volume_db = db
	p.play()
	played[name] = int(played.get(name, 0)) + 1

## the game is paused, or goes on
func hold(on: bool) -> void:
	for p: AudioStreamPlayer3D in [drum] + _one:
		if p.playing or p.stream_paused:
			p.stream_paused = on

func sound(name: String) -> AudioStream:
	if not _made.has(name) and RECORDED.has(name) and ResourceLoader.exists(RECORDED[name]):
		_made[name] = load(RECORDED[name])
	if not _made.has(name):
		var x := PackedFloat32Array()
		match name:
			"danza":
				x = _danza()
			"salva":
				x = _salva()
			"grunido":
				x = _grunido()
			"aullido", "coro":
				x = _aullido()
		_made[name] = _wav(x, name == "danza")
	return _made[name]

func _wav(x: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var peak := 0.001
	for v in x:
		peak = maxf(peak, absf(v))
	var data := PackedByteArray()
	data.resize(x.size() * 2)
	for i in range(x.size()):
		data.encode_s16(i * 2, int(clampf(x[i] / peak, -1.0, 1.0) * 26000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = x.size()
	return s

## adds to `x`, from `at` seconds on: a tone that falls from f0 to f1 and dies away in `die` seconds
func _thump(x: PackedFloat32Array, at: float, f0: float, f1: float, die: float, amp: float) -> void:
	var i0 := int(at * RATE)
	var n := int(die * 6.0 * RATE)
	var ph := 0.0
	for i in range(n):
		var t := float(i) / RATE
		ph += lerpf(f1, f0, exp(-t / (die * 0.6))) / RATE
		var k := (i0 + i) % x.size()
		x[k] += sin(ph * TAU) * exp(-t / die) * amp

## ...a burst of noise that dies away; `bright`: 1 hiss, 0 dull
func _burst(x: PackedFloat32Array, at: float, die: float, amp: float, bright: float) -> void:
	var i0 := int(at * RATE)
	var n := int(die * 6.0 * RATE)
	var low := 0.0
	var was := 0.0
	for i in range(n):
		var t := float(i) / RATE
		var w := _rng.randf_range(-1.0, 1.0)
		low = lerpf(low, w, 0.12)
		var v := lerpf(low * 2.2, w - was, bright)
		was = w
		var k := (i0 + i) % x.size()
		x[k] += v * exp(-t / die) * amp

## ...a click of wood: two tones high up, gone at once
func _click(x: PackedFloat32Array, at: float, f: float, die: float, amp: float) -> void:
	_thump(x, at, f, f, die, amp)
	_thump(x, at, f * 1.55, f * 1.55, die * 0.8, amp * 0.6)
	_burst(x, at, die * 0.35, amp * 0.7, 0.6)

## The dance: on every beat the drum and a shake of the sonajas; the drum once more before the fourth; the Porra's
## clap on the first and the third; the castanets' roll into the second and the fourth.
func _danza() -> PackedFloat32Array:
	var x := PackedFloat32Array()
	x.resize(int(LOOP * RATE))
	for b in range(4):
		var t := b * 0.5
		_thump(x, t, 150.0, 82.0, 0.085, 1.0)
		_burst(x, t, 0.012, 0.35, 0.3)
		_burst(x, t + 0.01, 0.06, 0.2, 1.0)
		_burst(x, t + 0.25, 0.045, 0.12, 1.0)
		if b == 3:
			_thump(x, t - 0.25, 150.0, 90.0, 0.06, 0.7)
		if b % 2 == 0:
			_click(x, t + 0.005, 1150.0, 0.016, 0.75)
		else:
			for k in range(4):
				_click(x, t - 0.22 + k * 0.055, 2350.0, 0.006, 0.22 + k * 0.05)
	return x

## A salva: a dry bang, its boom under it, and what comes back off the fronts.
func _salva() -> PackedFloat32Array:
	var x := PackedFloat32Array()
	x.resize(int(1.6 * RATE))
	_burst(x, 0.0, 0.004, 1.6, 1.0)
	_burst(x, 0.002, 0.11, 1.5, 0.15)
	_thump(x, 0.0, 120.0, 46.0, 0.16, 1.2)
	_burst(x, 0.19, 0.12, 0.4, 0.05)
	_burst(x, 0.37, 0.16, 0.2, 0.0)
	return x

## The Pecados at a salva: three or four of them growling low, each at their own pitch, and the staffs rasping.
func _grunido() -> PackedFloat32Array:
	var x := PackedFloat32Array()
	var n := int(1.5 * RATE)
	x.resize(n)
	for voice: Array in [[78.0, 0.0, 23.0], [96.0, 0.12, 29.0], [64.0, 0.2, 19.0], [112.0, 0.33, 31.0]]:
		var ph := 0.0
		var f0: float = voice[0]
		var from := int(float(voice[1]) * RATE)
		var long := int(0.95 * RATE)
		for i in range(long):
			var t := float(i) / RATE
			ph += (f0 + sin(t * 9.0) * 6.0 - t * 8.0) / RATE
			var saw := 2.0 * fmod(ph, 1.0) - 1.0
			var rough := 0.55 + 0.45 * signf(sin(t * TAU * float(voice[2])))        # (the throat's rattle)
			var env := minf(1.0, t / 0.07) * minf(1.0, (0.95 - t) / 0.3)
			if from + i < n:
				x[from + i] += (saw * 0.7 + sin(ph * TAU * 2.0) * 0.3) * rough * env * 0.5
	for k in range(5):                                        # the staffs on the stones
		_burst(x, 0.1 + k * 0.21, 0.07, 0.3, 0.75)
	return x

## The Pecado Mayor's howl: up, held and shaking, and down.
func _aullido() -> PackedFloat32Array:
	var x := PackedFloat32Array()
	var n := int(2.0 * RATE)
	x.resize(n)
	var ph := 0.0
	var low := 0.0
	for i in range(n):
		var t := float(i) / RATE
		var f := lerpf(250.0, 560.0, smoothstep(0.0, 0.55, t)) - 230.0 * smoothstep(1.25, 2.0, t) + sin(t * TAU * 5.5) * 14.0 * smoothstep(0.4, 0.9, t)
		ph += f / RATE
		var env := minf(1.0, t / 0.12) * minf(1.0, (2.0 - t) / 0.55)
		low = lerpf(low, _rng.randf_range(-1.0, 1.0), 0.2)
		x[i] = (sin(ph * TAU) * 0.6 + (2.0 * fmod(ph, 1.0) - 1.0) * 0.22 + sin(ph * TAU * 2.0) * 0.16 + low * 0.1) * env
	return x
