extends Node
## "Estoy atascado", on the pause menu (the user, 28 Nov 2026): for a player wedged somewhere the game cannot get them
## out of. You stand still and take out the phone; you ring 112, and the one on the line gives you what for ("a los de
## ciudad os gusta mucho el monte pero luego os perdéis en seguida y el equipo de rescate lo pagamos todos"), and a
## helicopter is on its way. A moment after you hang up its shadow comes over you, low, a rope drops, somebody shouts
## from up there "anda, agárrate, niñato/a de ciudad", and black: you are at the door of the health centre (game.gd
## faint_spot, where you come to after a faint), with Tía Paca's car parked on the street before it. Whatever side job
## you had going is left half done, and no chase follows you there.
##
## The operator and the crew are voices only, nobody of the town: no figure, no name in the Agenda.
## Everything runs on its own clock, which stops while the game is paused; a game left for the title stops it (stop).

const DIAL := 3.2               # seconds of ringing before 112 picks up
const WAIT := 1.4               # after you hang up, until the shadow comes
const COME := 3.6               # seconds the shadow takes to come over you
const ROPE := 1.3               # seconds the rope takes to come down
const FROM := 48.0              # metres away it comes from
const LONG := 13.0              # the helicopter's shadow, nose to tail (metres)
const ROTOR := 11.0             # its rotor's
const ROPE_TOP := 26.0          # where the rope hangs from, over your feet
const EYE_UP := 17.0            # the camera while it comes: this high over your feet

var G
var on := false
var stage := ""                 # dial | call | wait | come | rope | shout | lift
var _t := 0.0
var _tok := -1                  # the game it was started in (game.gd game_run): a game left for the title stops it
var _shadow: Node3D
var _rotor: Node3D
var _rope: MeshInstance3D
var _snd: AudioStreamPlayer
var _from := Vector2.ZERO       # where the shadow comes from, and where it stops (over you)
var _to := Vector2.ZERO
var _feet := 0.0                # the world height of your feet (or the car's floor)
var _dropped := false           # a side job was left half done
const KEEP := ["recress", "eco", "pili"]      # the errands that are not against the clock: kept through a rescue
var speed := 1.0                # (the tests' quick runs: more)

func setup(game) -> void:
	G = game

## can you ask for it now? (the pause menu's line is there only then)
func can() -> bool:
	if on or G.dlg != null or G._ask != null or G.cine_lock or (G.escenas != null and G.escenas.on) or G.mending != null:
		return false
	if G.phone_call != null and G.phone_call.get("on", false):
		return false
	return G.phase == "play" or G.phase == "free"

## from the pause menu: the phone out, ringing 112
func start() -> void:
	if not can():
		return
	on = true
	_tok = G.game_run
	_dropped = false
	if G.phone_call != null:                     # (somebody ringing you just then: they try again later)
		G.llamadas.missed(G.phone_call)
		G.phone_call = null
	G.escenas.hold()                             # (your hands off: G.cine_lock; no calls ring meanwhile)
	if G.in_car != null:
		G.in_car.set_speed(Vector2.ZERO)
	else:
		G.player.phone = true
	G.set_hud_hidden(false)
	G.hud.phone(true, Loc.t("resc_who"), Loc.t("ph_calling"), {})
	_go("dial")
	Sfx.beep(425.0, 0.9, 2, -16.0)               # (the Spanish ringing tone: 425 Hz, a second on, three off)

func _go(s: String) -> void:
	stage = s
	_t = 0.0

func _alive() -> bool:
	return on and _tok == G.game_run

func _process(dt: float) -> void:
	if not on:
		return
	if not _alive():
		stop()
		return
	if _snd != null:
		_snd.stream_paused = G.paused
	if G.paused:
		return
	_t += dt * speed
	if _rotor != null and is_instance_valid(_rotor):
		_rotor.rotate_y(dt * 24.0)
	match stage:
		"dial":
			if _t >= 1.6 and _t - dt < 1.6:
				Sfx.beep(425.0, 0.9, 2, -16.0)
			if _t >= DIAL:
				_answer()
		"wait":
			if _t >= WAIT:
				_heli_in()
		"come":
			var k: float = clampf(_t / COME, 0.0, 1.0)
			var e := 1.0 - pow(1.0 - k, 3.0)     # (fast, slowing as it comes over you)
			_place_shadow(_from.lerp(_to, e) + _sway(_t))
			if _snd != null:
				_snd.volume_db = lerpf(-34.0, -6.0, e)
			if k >= 1.0:
				_rope_down()
		"rope", "shout", "lift":
			_place_shadow(_to + _sway(_t + COME))
			if stage == "rope":
				var k2: float = clampf(_t / ROPE, 0.0, 1.0)
				_set_rope(lerpf(ROPE_TOP - 2.0, 1.9, k2))
				if k2 >= 1.0:
					_shout()
			if stage == "lift" and _snd != null:
				_snd.volume_db = lerpf(-6.0, -30.0, clampf(_t / 0.7, 0.0, 1.0))

func _sway(t: float) -> Vector2:
	return Vector2(sin(t * 0.9), cos(t * 0.7)) * 0.6

## 112 picks up, and gives you what for
func _answer() -> void:
	_go("call")
	G.hud.phone(true, Loc.t("resc_who"), Loc.t("ph_talking"), {})
	Sfx.beep(880.0, 0.08, 1, -14.0)
	G.say(Loc.t("resc_who"), Loc.t("resc_112"), "adult_m", func():
		if not _alive():
			return
		G.player.phone = false
		G.hud.phone(false)
		Sfx.beep(440.0, 0.12, 1, -16.0)
		_go("wait"))

## the shadow comes over you: low over the rooftops, from behind the camera, so that it sweeps up the screen to you
func _heli_in() -> void:
	var c = G.in_car
	var pp: Vector2 = c.p if c != null else G.player.p
	_feet = (c.global_position.y if c != null else G.player.global_position.y)
	var d := Vector2(sin(G.cam_yaw), cos(G.cam_yaw))
	_to = pp
	_from = pp - d * FROM                        # (from behind the camera, up the screen and nose first: it came down from the top, tail first; the user, 29 Nov 2026)
	var eye: Vector2 = pp - d * 3.0                # (high and nearly straight down: over the roofs, whatever street you are in)
	G.cam_fixed = [Vector3(eye.x, _feet + EYE_UP, eye.y), Vector3(pp.x, _feet + 0.6, pp.y)]
	_make_shadow(atan2(-d.x, -d.y))
	_place_shadow(_from)
	_snd = AudioStreamPlayer.new()
	_snd.stream = _chop()
	_snd.volume_db = -34.0
	add_child(_snd)
	_snd.play()
	_go("come")

func _rope_down() -> void:
	_rope = MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = 0.035
	m.bottom_radius = 0.035
	m.height = 1.0
	m.radial_segments = 6
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("d9772b")       # (orange rescue rope)
	mat.roughness = 0.9
	m.material = mat
	_rope.mesh = m
	_rope.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	G.add_child(_rope)
	_set_rope(ROPE_TOP - 2.0)
	_go("rope")

## the rope's end this high over your feet (it hangs from ROPE_TOP)
func _set_rope(end_h: float) -> void:
	if _rope == null or not is_instance_valid(_rope):
		return
	var len := maxf(0.05, ROPE_TOP - end_h)
	_rope.scale = Vector3(1.0, len, 1.0)
	_rope.global_position = Vector3(_to.x + 0.3, _feet + end_h + len * 0.5, _to.y + 0.2)

func _shout() -> void:
	_go("shout")
	G.say(Loc.t("resc_crew"), Loc.t("resc_grab"), "adult_m", func():
		if not _alive():
			return
		_go("lift")
		Sfx.beep(330.0, 0.25, 3, -14.0, 400.0)
		G.escenas.fade(1.0, 0.7, func():
			if _alive():
				_land()))

## on black: at the door of the health centre, Tía Paca's car on the street before it; then the black lifts
func _land() -> void:
	_clear()
	G.cam_fixed = null
	G.cine_lock = false
	G.player.phone = false
	G.police.reset()
	# an errand with no clock running (the Recress, the Ecoletas' masks, La Pili's) carries on where it was: the user, 30
	# Nov 2026, "usé el helicóptero para salir y ahora el marcador de objetivo ha desaparecido". The rest are dropped.
	var kept: bool = G.side != null and KEEP.has(String(G.side.get("id", "")))
	if G.side != null and not kept:
		_dropped = true
		G._side_drop()
	G.faint_wake("-")
	_bring_car()
	G.hud.toast(Loc.t("t_rescate") + ((" " + Loc.t("t_rescate_side")) if _dropped else ""), 7.0)
	Sfx.jingle([392, 523, 659], 0.14)
	on = false
	stage = ""
	G._show_step()
	if kept:
		G._side_show()                           # (its objective and its arrow again)
	G.escenas.fade(0.0, 0.9)

## Tía Paca's car, brought round: parked on the street nearest the door you are at, a few metres along (not before
## the door, nor on another car)
func _bring_car() -> void:
	var c = G.paca_car
	if c == null or not is_instance_valid(c):
		return
	var door: Vector2 = G.player.p
	var r: Dictionary = MapData.nearest_road(door)
	var u: Vector2 = r["u"]
	var side_v: Vector2 = G._perp(u) * (1.0 if (door - (r["p"] as Vector2)).dot(G._perp(u)) >= 0.0 else -1.0)
	var off: float = maxf(0.0, float(r["seg"].hw) - 1.7)
	var at: Vector2 = (r["p"] as Vector2) + side_v * off
	for k in [8.0, -8.0, 14.0, -14.0, 20.0, 0.0]:
		var q: Vector2 = at + u * k
		if not G.cars.any(func(o): return o != c and is_instance_valid(o) and o.p.distance_to(q) < 3.2):
			at = q
			break
	c.repair()
	c.place(at, atan2(u.x, u.y))
	c.park()

## put away at once (a game left for the title, or a test)
func stop() -> void:
	var was := on
	on = false
	stage = ""
	_clear()
	if was and G != null:
		G.cam_fixed = null
		G.cine_lock = false
		G.player.phone = false
		G.hud.phone(false)

func _clear() -> void:
	for n in [_shadow, _rope, _snd]:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_shadow = null
	_rotor = null
	_rope = null
	_snd = null

# ---------------- the shadow: a flat dark shape on the ground, the body and its spinning rotor ----------------
static var _tex_body: ImageTexture
static var _tex_rotor: ImageTexture

func _make_shadow(heading: float) -> void:
	if _tex_body == null:
		_tex_body = ImageTexture.create_from_image(_draw_body())
		_tex_rotor = ImageTexture.create_from_image(_draw_rotor())
	_shadow = Node3D.new()
	_shadow.rotation.y = heading
	G.add_child(_shadow)
	_shadow.add_child(_flat(_tex_body, LONG, 0.62))
	_rotor = _flat(_tex_rotor, ROTOR, 0.5)
	_rotor.position = Vector3(0, 0.01, -0.12 * LONG)
	_shadow.add_child(_rotor)

func _place_shadow(p: Vector2) -> void:
	if _shadow != null and is_instance_valid(_shadow):
		_shadow.global_position = Vector3(p.x, _feet + 0.06, p.y)

func _flat(tex: Texture2D, size: float, alpha: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(size, size)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = tex
	mat.albedo_color = Color(0.02, 0.02, 0.03, alpha)
	mat.no_depth_test = true                     # (on the ground whatever its slope, and over you: it is your shadow too)
	mat.render_priority = 2
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = mat
	mi.mesh = q
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## nose to -z (forward in the picture is up): cabin, tail boom, tail rotor, skids
static func _draw_body() -> Image:
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	for y in range(n):
		for x in range(n):
			var fx := (float(x) + 0.5) / n - 0.5
			var fy := (float(y) + 0.5) / n - 0.5
			var a := 0.0
			if pow(fx / 0.13, 2.0) + pow((fy + 0.14) / 0.24, 2.0) <= 1.0:      # the cabin
				a = 1.0
			elif absf(fx) < 0.025 and fy > 0.0 and fy < 0.42:                  # the tail boom
				a = 1.0
			elif absf(fy - 0.40) < 0.02 and absf(fx) < 0.09:                    # the tail fin, across
				a = 1.0
			elif (absf(fx - 0.17) < 0.012 or absf(fx + 0.17) < 0.012) and fy > -0.36 and fy < 0.02:      # the skids
				a = 0.9
			elif absf(fy + 0.17) < 0.012 and absf(fx) < 0.17:                   # their crossbar
				a = 0.9
			if a > 0.0:
				img.set_pixel(x, y, Color(1, 1, 1, a))
	return img

## the rotor going round: a faint disc and two blades across it
static func _draw_rotor() -> Image:
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	for y in range(n):
		for x in range(n):
			var fx := (float(x) + 0.5) / n - 0.5
			var fy := (float(y) + 0.5) / n - 0.5
			var r := sqrt(fx * fx + fy * fy)
			if r > 0.49:
				continue
			var a := 0.22
			if absf(fx) < 0.018 or absf(fy) < 0.018:
				a = 1.0
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return img

## its noise: a second of chopping blades over a low hum, looped
static func _chop() -> AudioStreamWAV:
	var rate := 22050
	var n := rate
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 112
	var lp := 0.0
	for i in range(n):
		var t := float(i) / rate
		var ph := fmod(t * 6.0, 1.0)             # six chops a second (a whole number: the loop does not click)
		var env := exp(-ph * 7.0)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.18)
		var v := lp * (0.25 + env * 1.6) + sin(t * TAU * 42.0) * 0.18
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 14000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.data = data
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = n
	return s
