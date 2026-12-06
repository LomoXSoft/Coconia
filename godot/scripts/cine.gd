extends Node
## The 0.3.0 trailer (the user, 1 Dec 2026: "la cámara en modo grúa caminando por la remodelada calle real con NPCs
## andando, hablando, haciendo recados [...] Que se haga notar y se luzca la nueva iluminación [...] acabar el trailer
## con Versión 0.3.0 ya disponible gratis (PC y Android)").
##
## One crane shot down the pedestrian Calle Real with the town running as it always does (Modo Golismeo, the self-test's
## saves), from the golden hour through the red sunset to the blue hour with the lamps lit, rising over the roofs at the
## end; then the end card. tools/cine.py runs it with --grabar and puts the song under the frames:
##   selftest --cine            the shot, as it is recorded
##   selftest --cine --grabar   every frame to logs/cine/frames/ (run with --fixed-fps 60: the shot's own time)
##   selftest --cine --fotos    the same run, a picture every 5 s in logs/cine/ (to look at before recording)
## (Godot's Movie Maker records from the loading screen on and at the project's 1280x720: not used.)

const LENGTH := 76.0              # seconds in all
const RISE := 52.0                # the crane starts going up over the roofs
const CARD := 64.0                # the end card starts fading in
## the clock against the shot's seconds: the golden hour, the red sunset, the lamps full on (lights.gd: from 21.5)
## while the crane still walks the street, and the night over the roofs
## (the golden hour at the top of the street, the red sunset in its middle, and the dusk with Pretil's lamps lit as the
## crane passes them on the east pavement, farola_calle.gd, at about 43, 82, 96 and 116 m; the blue hour over the roofs)
const HOURS := [[0.0, 19.7], [34.0, 20.95], [46.0, 21.35], [60.0, 21.6], [76.0, 21.9]]
const WEST := Vector2(-0.99, -0.13)      # (where the sun goes down, flat: lights it the last of it as the crane rises)
## the moon for the shot (sky.gd moon_fixed): over the roofs 28 degrees right of the sunset and 13 up, so that it is in
## the frame as the crane rises and turns west, beside the end card's title (the user, 2 Dec 2026: a moon only at night)
const MOON := Vector3(-0.792, 0.225, -0.565)
const MOON_TALL := Vector3(-0.865, 0.423, -0.272)     # (upright: 10 degrees right of it and 25 up, in the narrower frame)
## Upright for Instagram and TikTok, and 4K (the user, 2 Dec 2026: «Sacame dos. Uno en 16:9 y otro en 9:16 para Instagram
## y TikTok [...] Ambos en 4K»): --4k draws the frames at 3840x2160 whatever the window (the root viewport's own size),
## --vertical turns it to 2160x3840 with the camera keeping its width (KEEP_WIDTH, FOV_TALL across)
const FOV_TALL := 60.0
var vertical := false
var ui_k := 1.0                   # the end card's sizes against the 1280x720 they were made for (1 when the window stretches it)
const WALK_H := 3.5               # the crane's height while it walks the street
const FROM := 16.0                # where along the street it starts (metres; at 8 it began over a shop's flat brown awning, 2 Dec 2026)
const TO := 128.0
const PEOPLE := 18                # neighbours out for a walk up and down the street
const CORROS := [42.0, 96.0]      # two of them stopped for a word, here along it
## The re-recording (the user, 2 Dec 2026: «Arregla las tres cosas (la versión será la próxima que hagamos) y añade coches
## de fondo conduciendo tranquilamente por las zonas no peatonales», and «Cuidado con que los personajes no clippeen
## objetos. Como esta farola»):
const BUBBLE_NEAR := 7.0          # a neighbour's words closer to the camera than this are not shown (one filled half the shot)
const BODY_R := 0.34              # how far a neighbour's middle keeps from a lamp post, a pot, a bench, a wall
const CARS := 14                  # cars about the town for the background, on the asphalt only (the traffic's own, calm)
const CARS_NEAR := 7              # of which at most this many within 150 m of the camera
const CAR_KINDS := ["panda", "panda", "panda", "panda", "cuatrolatas", "cuatrolatas", "z15", "z15", "z15", "edison", "tractor"]
var _car_t := 0.0
## For 0.3.3 (the user, 3 Dec 2026: «que aparezca algún coche al final cuando se enfoca la parte no peatonal de la calle
## real (y coches de fondo si es no peatonal)»): cars put on the Calle Real past the crossroads where the walk ends (it
## is one way, towards the crossroads, and on into La Palma) and on the Calle de Colón, at set moments, so that they
## come up the street towards the crane as it looks down it and turn off in front of it as it rises. [shot second,
## the node it starts from, the next one along, the make]; each waits, a moment at most, until the camera does not see
## where it is put.
const SCRIPTED := [[26.0, 771, 772, ""], [31.0, 771, 772, "panda"], [36.0, 851, 852, ""], [38.0, 771, 772, "z15"], [45.0, 771, 772, ""], [48.0, 851, 852, ""]]
var _sent: Array = []             # [the traffic entry, its SCRIPTED row]
var _next_scripted := 0
var version := ""                 # the end card's: the next one after the project's (--version=X.Y.Z says another)

var g
var t := 0.0
var fotos := false
var grabar := false
var _frame := 0
var _frames_dir := ""
var _next_foto := 0.0
var _path := PackedVector2Array()
var _cum := PackedFloat32Array()
var _len := 0.0
var _card: CanvasLayer
var _veil: ColorRect
var _logo: TextureRect
var _l1: Label
var _l2: Label
var _l3: Label
var _done := false
var _corros: Array = []           # [d, a, b, started]

func _ready() -> void:
	fotos = OS.get_cmdline_user_args().has("--fotos")
	grabar = OS.get_cmdline_user_args().has("--grabar")
	if grabar:
		_frames_dir = ProjectSettings.globalize_path("res://../logs/cine/frames_9x16" if OS.get_cmdline_user_args().has("--vertical") else "res://../logs/cine/frames")
		DirAccess.make_dir_recursive_absolute(_frames_dir)
		for f in DirAccess.get_files_at(_frames_dir):
			DirAccess.remove_absolute(_frames_dir + "/" + f)
	version = _next_version()
	vertical = OS.get_cmdline_user_args().has("--vertical")
	if OS.get_cmdline_user_args().has("--4k") or vertical:
		var size := Vector2i(2160, 3840) if vertical else Vector2i(3840, 2160)
		if not OS.get_cmdline_user_args().has("--4k"):
			size = Vector2i(1080, 1920)
		var win := get_tree().root
		win.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		win.content_scale_size = size
		if DisplayServer.get_name() != "headless":
			var scr := DisplayServer.screen_get_usable_rect()
			var wh := mini(900, scr.size.y - 80)
			DisplayServer.window_set_size(Vector2i(wh * 9 / 16, wh) if vertical else Vector2i(wh * 16 / 9, wh))
		ui_k = minf(size.x / 1280.0 * (1.5 if vertical else 1.0), size.y / 720.0)     # (upright, half as big again: it is seen on a phone)
	if g.sky_fx != null:
		g.sky_fx.moon_fixed = MOON_TALL if vertical else MOON
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--version="):
			version = String(a).trim_prefix("--version=")
	_build_path()
	_build_card()
	if g.traffic != null:                     # (the town's own traffic out: the background's cars are put in by _cars)
		g.traffic.clear()
		g.traffic.max_cars = 0
	if g.player is CollisionObject3D:
		g.player.collision_layer = 0          # (out of the neighbours' way)
	_populate()
	if OS.get_cmdline_user_args().has("--sonda"):
		_sonda()
	print("CINE path %d points, %.1f m" % [_path.size(), _len])

## neighbours on the street: walkers kept to it (the "beat" of game._walker_plan), and two pairs who stop for a word
## (paseos.start_corrillo) as the crane comes up to them
func _populate() -> void:
	var beat := {}
	var drive := {}                           # (the crossroads at the walk's end is the cars': nobody's beat goes on to it,
	for r in MapData.roads:                   # or they stood in it to turn round and the cars of the end waited for them)
		if int(r["k"]) != 2:
			for i in r["p"]:
				drive[int(i)] = true
	for r in MapData.roads:
		if String(r.get("n", "")) == "Calle Real" and int(r["k"]) == 2:
			for i in r["p"]:
				if not drive.has(int(i)):
					beat[int(i)] = true
	var pool: Array = []
	for n in g.npcs:
		if is_instance_valid(n) and n.id == "" and not n.away and not n.still and n.aparte == null and (n.state == "idle" or n.state == "walk"):
			pool.append(n)
	var mid := _at(_len * 0.5)
	pool.sort_custom(func(a, b): return a.p.distance_squared_to(mid) < b.p.distance_squared_to(mid))
	var k := 0
	for n in pool.slice(0, PEOPLE + CORROS.size() * 2):
		var side := 1.0 if k % 2 == 0 else -1.0
		var d: float
		if k < PEOPLE:
			d = FROM + 6.0 + (k + randf() * 0.7) * ((_len - FROM - 6.0) / PEOPLE)
		else:
			var c: int = (k - PEOPLE) / 2
			d = CORROS[c] + (0.0 if k % 2 == 0 else 1.15)
			side = 1.0 if c == 0 else -1.0
		var q := _at(d)
		var fw := (_at(d + 1.0) - q).normalized()
		var sd := Vector2(-fw.y, fw.x)
		n.p = q + sd * side * (randf_range(1.4, 2.6) if k < PEOPLE else 2.7)
		n.home = n.p
		n.walker = k < PEOPLE
		n.beat = beat if k < PEOPLE else {}
		n.wa = -1
		n.wb = -1
		n.wpts = []
		n.wi = 0
		n.wstuck = 0.0
		n.wside = side
		n.state = "idle"
		n.reset_physics_interpolation()
		if k >= PEOPLE and k % 2 == 1:
			_corros.append([d, pool[k - 1], n, false])
		k += 1
	print("CINE %d neighbours on the street, %d corrillos" % [k, _corros.size()])

## the pedestrian Calle Real (the bake's k 2, "paved" 1), from its north end down to the crossroads with Colón and La Palma
func _build_path() -> void:
	for r in MapData.roads:
		if String(r.get("n", "")) == "Calle Real" and int(r["k"]) == 2:
			var p: PackedInt32Array = r["p"]
			for i in range(p.size() - 1, -1, -1):
				_path.append(MapData.nodes[p[i]])
	_cum.append(0.0)
	for i in range(1, _path.size()):
		_cum.append(_cum[i - 1] + _path[i].distance_to(_path[i - 1]))
	_len = _cum[_cum.size() - 1]

## a point d metres along the street, smoothed (each corner rounded over 8 m)
func _at(d: float) -> Vector2:
	var acc := Vector2.ZERO
	var n := 0
	for k in range(-4, 5):
		acc += _raw(d + k * 2.0)
		n += 1
	return acc / n

func _raw(d: float) -> Vector2:
	if _path.size() < 2:
		return Vector2.ZERO
	if d <= 0.0:
		return _path[0] + (_path[1] - _path[0]).normalized() * d
	var i := 1
	while i < _cum.size() - 1 and _cum[i] < d:
		i += 1
	if d > _cum[_cum.size() - 1]:
		var a: Vector2 = _path[_path.size() - 2]
		var b: Vector2 = _path[_path.size() - 1]
		return b + (b - a).normalized() * (d - _cum[_cum.size() - 1])
	var f := (d - _cum[i - 1]) / maxf(0.001, _cum[i] - _cum[i - 1])
	return _path[i - 1].lerp(_path[i], f)

func _build_card() -> void:
	_card = CanvasLayer.new()
	_card.layer = 120
	add_child(_card)
	_veil = ColorRect.new()
	_veil.color = Color(0.03, 0.04, 0.09, 0.0)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(_veil)
	var font := load("res://assets/fuentes/KaushanScript-Regular.ttf") as FontFile
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	_card.add_child(box)
	_logo = TextureRect.new()
	_logo.texture = load("res://assets/titulo/matritellus.png")      # (the title screen's name; the user: "En vez del escudo que salga el texto del título del juego")
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo.custom_minimum_size = Vector2(0, 210 * ui_k)
	_logo.modulate.a = 0.0
	box.add_child(_logo)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 26 * ui_k)
	box.add_child(gap)
	_l1 = _label(font, "Versión " + version, 96, Color(1.0, 0.86, 0.55))
	_l2 = _label(font, "ya disponible, gratis", 58, Color(0.97, 0.95, 0.9))
	_l3 = _label(font, "PC y Android", 50, Color(0.75, 0.85, 1.0))
	for l in [_l1, _l2, _l3]:
		box.add_child(l)

func _label(font: Font, text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", int(size * ui_k))
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", int(3 * ui_k))
	l.add_theme_constant_override("shadow_offset_y", int(4 * ui_k))
	l.modulate.a = 0.0
	return l

## the project's version with its last number one up: the release the trailer comes out with
static func _next_version() -> String:
	var v: PackedStringArray = String(ProjectSettings.get_setting("application/config/version", "0.0.0")).split(".")
	if v.size() < 3:
		return ".".join(v)
	v[2] = str(int(v[2]) + 1)
	return ".".join(v)

## Cars on the asphalt round the walk, driving at the traffic's own easy pace (traffic.gd CRUISE): only ordinary makes,
## no patrols, no tunero; each one put in where the camera cannot see it come into being, at most CARS_NEAR near
func _cars(cam2: Vector2, dt: float) -> void:
	var T = g.traffic
	if T == null:
		return
	_car_t -= dt
	if _car_t > 0.0:
		return
	_car_t = 0.4
	if T.list.size() >= CARS:
		return
	var near: int = T.list.filter(func(e): return is_instance_valid(e["car"]) and e["car"].p.distance_to(cam2) < 150.0).size()
	if near >= CARS_NEAR:
		return
	for i in range(10):
		var spot = MapData.random_node_near(cam2, 30.0, 140.0)
		if spot == null:
			continue
		var a: int = MapData.nearest_node(spot)
		var opts: Array = MapData.neighbours(a).filter(func(o): return T.one_way_ok(a, o))
		if opts.is_empty():
			continue
		var b: int = opts.pick_random()
		var s = MapData.seg_between(a, b)
		if s == null or not MapData.drivable(s) or T.quiet(s) or T.is_closed(a, b):
			continue
		var at: Vector2 = MapData.nodes[a]
		if g.sees(at) or T.list.any(func(e): return is_instance_valid(e["car"]) and e["car"].p.distance_to(at) < 14.0):
			continue
		T.add(CAR_KINDS.pick_random(), 0, a, b)
		return

## two neighbours' words on top of each other in the picture (a pair having a word, 0.3.2's trailer at 34 s): only the
## nearer one's shown
func _one_bubble_at_a_time(said: Array) -> void:
	if said.size() < 2:
		return
	var k: float = get_viewport().get_visible_rect().size.y / 720.0
	var eye: Vector3 = g.cam.global_position
	said.sort_custom(func(a, b): return a.global_position.distance_squared_to(eye) < b.global_position.distance_squared_to(eye))
	var kept: Array = []
	for l in said:
		if g.cam.is_position_behind(l.global_position):
			continue
		var s: Vector2 = g.cam.unproject_position(l.global_position)
		var clash := false
		for q in kept:
			if absf(s.y - q.y) < 70.0 * k and absf(s.x - q.x) < 330.0 * k:
				clash = true
				break
		if clash:
			l.visible = false
		else:
			kept.append(s)

## the cars of SCRIPTED, each at its moment (or a little after, once where it goes is out of the camera's sight)
func _scripted_cars() -> void:
	var T = g.traffic
	if T == null:
		return
	while _next_scripted < SCRIPTED.size() and t >= float(SCRIPTED[_next_scripted][0]):
		var row: Array = SCRIPTED[_next_scripted]
		var at: Vector2 = MapData.nodes[int(row[1])]
		if g.sees(at) and t < float(row[0]) + 4.0:
			return
		if T.list.any(func(e): return is_instance_valid(e["car"]) and e["car"].p.distance_to(at) < 12.0):
			return                            # (the one before has not got out of the way yet)
		var kind: String = String(row[3]) if String(row[3]) != "" else CAR_KINDS.pick_random()
		_sent.append([T.add(kind, 0, int(row[1]), int(row[2])), row])
		_next_scripted += 1

## the neighbours near the camera kept out of the lamp posts, the pots, the benches and the walls: each pushed out of
## what it stands in, and a little on along it, so that a walker goes round a post instead of through it
func _unclip() -> void:
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var ball := SphereShape3D.new()
	ball.radius = BODY_R
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = ball
	q.collide_with_areas = false
	for n in g.npcs:
		if not is_instance_valid(n) or not n.visible or n.p.distance_to(g.player.p) > 70.0:
			continue
		for k in range(2):
			q.transform = Transform3D(Basis(), Vector3(n.p.x, MapData.height(n.p) + 0.95, n.p.y))
			var hit: Dictionary = space.get_rest_info(q)
			if hit.is_empty():
				break
			var who = instance_from_id(int(hit.get("collider_id", 0)))
			if who == null or not (who is StaticBody3D or who is RigidBody3D) or who.get("kind") != null:
				break                         # (only what stands still in the street: not a car)
			var pt: Vector3 = hit["point"]
			var away := Vector2(n.p.x - pt.x, n.p.y - pt.z)
			var dist := away.length()
			if dist < 0.001:
				away = Vector2(hit["normal"].x, hit["normal"].z)
				dist = 0.0
			away = away.normalized()
			var walk := Vector2.ZERO
			if n.walker and n.wi < n.wpts.size():
				walk = ((n.wpts[n.wi] as Vector2) - n.p).normalized()
			var slide := Vector2(-away.y, away.x)
			if slide.dot(walk) < 0.0:
				slide = -slide
			n.p += away * (BODY_R + 0.03 - dist) + slide * 0.04
			n.sync()

static func _hour(at: float) -> float:
	for i in range(HOURS.size() - 1):
		if at <= HOURS[i + 1][0]:
			return lerpf(HOURS[i][1], HOURS[i + 1][1], (at - HOURS[i][0]) / (HOURS[i + 1][0] - HOURS[i][0]))
	return HOURS[HOURS.size() - 1][1]

static func _ease(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)

func _process(delta: float) -> void:
	if _done or _path.size() < 2:
		return
	t += delta
	for f in g.flowers:                       # (no saffron, no arrows into the shops, no mission arrows)
		if is_instance_valid(f.get("node")):
			f["node"].visible = false
	if g.entradas != null:
		for m in g.entradas._marks.values():
			if is_instance_valid(m):
				m.visible = false
	if g.marcas != null:
		for m in g.marcas._arrows.values():
			if is_instance_valid(m):
				m.visible = false
	g.set_time(_hour(t))
	g.set_hud_hidden(true)
	var said: Array = []
	for n in g.npcs:                          # (words said right under the camera: not shown)
		if is_instance_valid(n) and n._label != null and n._label.visible and n._label.global_position.distance_to(g.cam.global_position) < BUBBLE_NEAR:
			n._label.visible = false
		elif is_instance_valid(n) and n._label != null and n._label.visible:
			said.append(n._label)
	_one_bubble_at_a_time(said)
	g.player.vis.visible = false
	# along the street: slow off the mark, a steady walk, slowing as the crane goes up
	var v := (TO - FROM) / (RISE - 3.0)       # (metres a second in the steady part)
	var d: float
	if t < 6.0:
		d = FROM + v * t * t / 12.0           # (from still to v in 6 s)
	else:
		d = FROM + v * 3.0 + v * (t - 6.0)
	if t > RISE:                              # (and to a stop as it rises)
		var k := minf(t - RISE, 12.0)
		d = FROM + v * 3.0 + v * (RISE - 6.0) + v * (k - k * k / 24.0)
	for c in _corros:
		if not c[3] and d > float(c[0]) - 30.0 and is_instance_valid(c[1]) and is_instance_valid(c[2]):
			c[3] = true
			g.paseos.start_corrillo(c[1], c[2])
	var here := _at(d)
	var ahead := _at(d + 14.0)
	var fwd := (ahead - here).normalized()
	var side := Vector2(-fwd.y, fwd.x)
	# a slow drift from one row of houses to the other, as a crane operator would, the look leaning the other way
	var sway := sin(t * TAU / 26.0) * 0.55
	var pos2 := here + side * sway
	var h := WALK_H + 0.35 * sin(t * TAU / 17.0)
	if t < 9.0:                               # the opening: down from over the eaves to the street
		h = lerpf(7.5, h, _ease(t / 9.0))
	var rise := _ease((t - RISE) / (LENGTH - RISE - 4.0)) if t > RISE else 0.0
	h += rise * 24.0
	var ground := MapData.height(pos2)
	var pos := Vector3(pos2.x, ground + h, pos2.y)
	var look2 := ahead - side * sway * 0.6
	if rise > 0.0:                            # going up, it turns to the sunset over the roofs
		var turn := fwd.lerp(WEST.normalized(), _ease(rise * 1.15)).normalized()
		look2 = look2.lerp(pos2 + turn * 90.0, rise)
	var look_h := lerpf(1.7, h * 0.62, rise)
	if t < 9.0:
		look_h = lerpf(0.4, look_h, _ease(t / 9.0))
	var look := Vector3(look2.x, MapData.height(look2) + look_h, look2.y)
	g.cam_fixed = [pos, look]
	g.cam_pos = pos
	g.cam_look = look
	g.cam.position = pos
	g.cam.look_at(look)
	g.cam.keep_aspect = Camera3D.KEEP_WIDTH if vertical else Camera3D.KEEP_HEIGHT
	g.cam.fov = FOV_TALL if vertical else 58.0
	g.cam.reset_physics_interpolation()
	# the player stands behind the crane, unseen, so the town around it stays awake
	g.player.p = _at(maxf(0.0, d - 4.0))
	g.player.sync()
	_cars(pos2, delta)
	_scripted_cars()
	_unclip()
	# the end card
	var c := clampf((t - CARD) / 3.0, 0.0, 1.0)
	_veil.color.a = 0.5 * _ease(c)
	_logo.modulate.a = _ease(c)
	_l1.modulate.a = _ease((t - CARD - 1.2) / 1.5)
	_l2.modulate.a = _ease((t - CARD - 2.2) / 1.5)
	_l3.modulate.a = _ease((t - CARD - 3.0) / 1.5)
	if grabar:
		_grab.call_deferred(_frame)
		_frame += 1
	if fotos and t >= _next_foto:
		_next_foto += 1.0 if _next_foto < 9.0 else 5.0     # (the opening second by second)
		_foto.call_deferred()
	if t >= LENGTH:
		_done = true
		_end.call_deferred()

## where the street's lanterns are along the walk, and where the sun is late in the day (to plan the shot)
func _sonda() -> void:
	var row: Array = []
	var d := 0.0
	while d < _len + 10.0:
		var q := _at(d)
		var k := 0
		for sp in g.lights.spots:
			if Vector2(sp.x, sp.z).distance_to(q) < 12.0:
				k += 1
		row.append("%d:%d" % [int(d), k])
		d += 8.0
	print("CINE lanterns within 12 m along the walk (metres:count) ", " ".join(row))
	var fw := (_at(_len) - _at(0.0)).normalized()
	print("CINE the walk heads ", fw)
	for h in [19.6, 20.0, 20.4, 20.8, 21.0]:
		g.set_time(h)
		var to_sun: Vector3 = g.sun.global_basis.z
		print("CINE sun at %.1f: towards %s (flat %s), night %.2f" % [h, to_sun, Vector2(to_sun.x, to_sun.z).normalized(), g.sky_fx.night])

func _foto() -> void:
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path("res://../logs/cine")
	DirAccess.make_dir_recursive_absolute(dir)
	var near := 0
	for n in g.npcs:
		if is_instance_valid(n) and n.visible and n.p.distance_to(g.player.p) < 35.0:
			near += 1
	var img := get_viewport().get_texture().get_image()
	img.save_jpg("%s/cine_%s%02d.jpg" % [dir, "v" if vertical else "", int(round(t))], 0.9)
	var cars := 0
	if g.traffic != null:
		for e in g.traffic.list:
			if is_instance_valid(e["car"]) and e["car"].p.distance_to(g.player.p) < 150.0:
				cars += 1
	print("CINE foto t=%.1f clock %.2f, %d people within 35 m, %d cars within 150 m (%d in all)" % [t, g.clock, near, cars, g.traffic.list.size() if g.traffic != null else 0])
	var cross: Vector2 = MapData.nodes[778]
	var sent := PackedStringArray()
	for s in _sent:
		var e: Dictionary = s[0]
		if is_instance_valid(e.get("car")):
			var c = e["car"]
			sent.append("%s %.0f m from the crossroads (%s, %.0f m from the camera)" % [c.kind, c.p.distance_to(cross), "seen" if g.sees(c.p) else "unseen", c.p.distance_to(Vector2(g.cam.global_position.x, g.cam.global_position.z))])
	print("CINE   street cars: ", ", ".join(sent))
	var L = g.lights
	var lamps := 0
	for sp in L.spots:
		if Vector2(sp.x, sp.z).distance_to(g.player.p) < 30.0:
			lamps += 1
	var lit := 0
	var best := INF
	for l in L._pool:
		if l.visible:
			lit += 1
			best = minf(best, Vector2(l.global_position.x, l.global_position.z).distance_to(g.player.p))
	print("CINE   night %.2f, %d lanterns within 30 m of %s, %d pool lights on (nearest %.1f m, energy %.2f), %d shop lights" % [L.night, lamps, str(g.player.p), lit, best, L._pool[0].light_energy, L._shop.size()])

func _grab(k: int) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_jpg("%s/f_%05d.jpg" % [_frames_dir, k], 0.95)
	if k % 600 == 0:
		print("CINE frame %d (%dx%d)" % [k, img.get_width(), img.get_height()])

func _end() -> void:
	if grabar:
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		print("CINE %d frames" % _frame)
	await get_tree().create_timer(0.1).timeout
	print("CINE OK (0 failed)")
	get_tree().quit(0)
