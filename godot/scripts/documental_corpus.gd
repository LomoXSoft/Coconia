extends Node
## The Corpus documentary: under a minute of the Pecados y Danzantes as a television report would show them (the
## user, 7 Dec 2026: «cámaras a pie de calle con ligero temblor simulado de mano, vista de dron con tambaleo simulado
## de vuelo. Enfoques a distintos NPCs y partes de la fiesta, cambio de enfoques, zooms, transiciones. Que parezca
## un vídeo reportaje de la televisión. Habría que desactivar los murmullos y jugarlo en ultra con todos los efectos
## y postprocesados puestos»; «Sin rótulos ni mosca. Solo el vídeo»). Nothing is written on the picture: no HUD, no
## player, nothing said over anybody's head.
##
## The festival is the game's own (fiesta.gd), put at the second of the morning each shot wants and let run from
## there: this only says where the camera is. A shot is a stretch of the morning seen from a camera that goes from
## one place to another, with its own framing wide (16:9) and upright (9:16: nearer and taller, not the wide one
## cropped). Three ways of carrying it: by hand (it trembles, and corrects itself clumsily now and then), on a drone
## (it drifts and banks in the wind) and a long lens (the same hand, further off, the background out of focus).
## Cuts are dry; one whip pan, and white after the salva.
##
##   --documental-corpus --preview [--vertical]   a still or two of each shot: logs/documental_corpus/preview/
##   --documental-corpus --grabar [--vertical]    every frame at 60 a second: logs/documental_corpus/frames_*/
##   ... --tramo=12.5,18                          only that stretch of the film (seconds): a part done again, or a trial
##   ... --preview --planos=08c,10                only the stills of the shots whose names begin so
## (tools/make_documental_corpus.py runs both and cuts the films, with the game's own sound under them.)

const FPS := 60
const DIR := "res://../logs/documental_corpus"

const FX := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float u_blur = 0.0;
uniform float u_white = 0.0;
void fragment() {
	vec3 col = vec3(0.0);
	if (u_blur > 0.002) {
		for (int i = -6; i <= 6; i++) {
			col += texture(screen_tex, clamp(SCREEN_UV + vec2(float(i) * u_blur * 0.012, 0.0), vec2(0.001), vec2(0.999))).rgb;
		}
		col /= 13.0;
	} else {
		col = texture(screen_tex, SCREEN_UV).rgb;
	}
	COLOR = vec4(mix(col, vec3(1.0), clamp(u_white, 0.0, 1.0)), 1.0);
}
"""

var g
var fi
var pz
var vertical := false
var preview := false
var grabar := false
var size := Vector2i(1920, 1080)
var shots: Array = []
var total := 0.0
var only := PackedStringArray()     # (the preview: only the shots whose names begin with one of these)
var _veil: ColorRect = null         # the game's name over the last shot: a soft dark veil...
var _title: Label = null            # ...and the word, in the sign-writer's letters of the title screen (hud.gd)

var _vp: SubViewport
var _cam: Camera3D
var _ear: Camera3D                  # the game's own eye and ear, kept where the shot's camera is (fiesta.gd looks from it)
var _fx: ShaderMaterial
var _attr: CameraAttributesPractical
var _frames_dir := ""
var _from := 0.0                    # the stretch of the film to record (--tramo)
var _to := -1.0

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	vertical = args.has("--vertical")
	preview = args.has("--preview")
	grabar = args.has("--grabar")
	for a in args:
		if a.begins_with("--planos="):
			only = a.substr(9).split(",", false)
		if a.begins_with("--tramo="):
			var ab := a.substr(8).split(",")
			_from = float(ab[0])
			_to = float(ab[1]) if ab.size() > 1 else -1.0
	if preview:
		size = Vector2i(720, 1280) if vertical else Vector2i(1280, 720)
	else:
		size = Vector2i(1080, 1920) if vertical else Vector2i(1920, 1080)
	fi = g.fiesta
	pz = fi.pz if fi != null else null
	if pz == null:
		print("DOCUMENTAL FAILED (no festival in this town)")
		get_tree().quit(1)
		return
	_quiet()
	_rig()
	_plan()
	# the same onlookers every time it is filmed, wide or upright (their looks are drawn by lot as they are made)
	for n in fi.publico.figs:
		n.queue_free()
	fi.publico.figs.clear()
	fi.publico.made = 0
	seed(20261207)
	var looks: Array = []
	for k in range(fi.publico.MANY):
		looks.append(g._neighbour_look(fi.publico.VOICES[k % fi.publico.VOICES.size()]))
	randomize()
	fi.publico.looks = looks
	print("DOC LOOKS %d" % var_to_str(looks).hash())
	fi.pose_at(fi.FROM + 60.0 / fi.HOUR)
	if grabar:
		_frames_dir = ProjectSettings.globalize_path("%s/%s" % [DIR, "frames_9x16" if vertical else "frames_16x9"])
		DirAccess.make_dir_recursive_absolute(_frames_dir)
		if _from <= 0.0 and _to < 0.0:
			for fn in DirAccess.get_files_at(_frames_dir):
				DirAccess.remove_absolute(_frames_dir + "/" + fn)
	if preview:
		_run_preview.call_deferred()
	else:
		_run_record.call_deferred()

## Nothing on the picture but the town: no HUD, no player, no traffic through the dance, no rain, nobody's words.
func _quiet() -> void:
	g.menu.close()
	g.menu.visible = false
	for part in [g.hud.play_ui, g.hud.bar_top, g.hud.bar_bottom, g.hud.dlg_slot, g.hud.bigmap, g.hud.title_name, g.hud.title_press, g.hud.fps_label]:
		if part != null:
			part.visible = false
	g.hud.fade.modulate.a = 0.0
	if g.arrow != null:
		g.arrow.visible = false
	if g.beacon != null:
		g.beacon.visible = false
	g.player.visible = false
	g.player.collision_layer = 0
	g.player.collision_mask = 0
	g.player.p = pz._m(-26.0, 10.5)
	g.player.sync()
	Touch._show(false)
	g.raining = false
	if g.traffic != null:
		g.traffic.clear()
		g.traffic.max_cars = 0
	if fi.publico != null:
		fi.publico.mute = true

## (every frame: whoever was saying something says it to nobody)
func _hush() -> void:
	for n in g.npcs:
		if is_instance_valid(n) and n._label != null and n._label.visible:
			n._label.visible = false
	if g.arrow != null and g.arrow.visible:
		g.arrow.visible = false
	if g.beacon != null and g.beacon.visible:
		g.beacon.visible = false
	g.raining = false

func _rig() -> void:
	var root := get_viewport()
	_vp = SubViewport.new()
	_vp.size = size
	_vp.world_3d = root.find_world_3d()
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	_vp.use_debanding = true
	_vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	_vp.scaling_3d_scale = 1.0
	_vp.mesh_lod_threshold = 0.0
	_vp.positional_shadow_atlas_size = maxi(root.positional_shadow_atlas_size, 4096)
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_vp)
	_cam = Camera3D.new()
	_cam.near = 0.12
	_cam.far = 1800.0
	_cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if g.cam != null and g.cam.environment != null:
		_cam.environment = g.cam.environment
	_attr = CameraAttributesPractical.new()
	_cam.attributes = _attr
	_vp.add_child(_cam)
	_cam.make_current()
	var layer := CanvasLayer.new()
	_vp.add_child(layer)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sh := Shader.new()
	sh.code = FX
	_fx = ShaderMaterial.new()
	_fx.shader = sh
	rect.material = _fx
	layer.add_child(rect)
	var card := CanvasLayer.new()
	card.layer = 2
	_vp.add_child(card)
	_veil = ColorRect.new()
	_veil.color = Color(0.03, 0.04, 0.09, 0.0)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	card.add_child(_veil)
	var k := float(size.x) / (1080.0 if vertical else 1920.0)
	_title = Label.new()
	_title.text = "Coconia"
	_title.add_theme_font_override("font", load("res://scripts/menu.gd").paint_font())
	_title.add_theme_font_size_override("font_size", roundi((178.0 if vertical else 240.0) * k))
	_title.add_theme_color_override("font_color", Color("fbf3df"))
	_title.add_theme_color_override("font_outline_color", Color("3a2a1e"))
	_title.add_theme_constant_override("outline_size", roundi((22.0 if vertical else 29.0) * k))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	_title.pivot_offset = Vector2(size) * 0.5
	_title.modulate.a = 0.0
	card.add_child(_title)
	# the window shows what is being shot; the game's own camera goes wherever the shot's is, and draws nothing
	_ear = Camera3D.new()
	_ear.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	g.add_child(_ear)
	_ear.make_current()
	root.disable_3d = true
	var show := CanvasLayer.new()
	show.layer = 90
	add_child(show)
	var tr := TextureRect.new()
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture = _vp.get_texture()
	show.add_child(tr)

## a place of the square (along it from the tower, across it, up) in the world
func _p(v: Vector3) -> Vector3:
	return MapData.at(pz._m(v.x, v.y), v.z)

## One shot. `name`; `long`: seconds of film; `m`: the second of the morning it begins at; `w` and `v`: how it is
## framed wide and upright -- {"eye": [from, to], "aim": [from, to], "fov": [from, to]} in the square's frame, and
##   "who": one of the festival's (fiesta.gd's number), or "pub": one of the onlookers: `aim` is then counted from them
##   "ride": so is `eye` (the camera goes along with them)
##   "auto": [how far, how high]: the camera stands before them, that far off, wherever nobody else is in the way
##           (found as the shot begins, _auto_eye), and comes a little nearer
##   "top": it looks straight down, and `aim` is [the turn it begins at, the turn it ends at]
## `rig`: "mano", "dron" or "tele"; `rate`: how fast the morning goes in it (slow motion under 1); `kick`: the second
## of the shot a salva shakes it; `into`, `out`: "", "white" or "whip"; `stills`: where along it the preview looks.
func _shot(name: String, long: float, m: float, rig: String, w: Dictionary, v: Dictionary, more := {}) -> void:
	var s := {"name": name, "long": long, "m": m, "rig": rig, "w": w, "v": v, "t0": total, "rate": 1.0, "kick": -1.0, "into": "", "out": "", "stills": [0.5]}
	for k in more:
		s[k] = more[k]
	shots.append(s)
	total += long

func _plan() -> void:
	var c0: float = fi.CORDONES[0]
	var whole: float = fi.cordon_for
	var mayor: int = fi.PEC + 1
	var run1: float = fi.RUN_FIRST + fi.RUN_EVERY
	var run2: float = fi.RUN_FIRST + 2.0 * fi.RUN_EVERY
	var run11: float = fi.RUN_FIRST + 11.0 * fi.RUN_EVERY
	var faces := [1, 8, 4]
	_shot("01_dron_torre", 4.5, 118.0, "dron",
		{"eye": [Vector3(-60.0, 2.5, 21.0), Vector3(-25.0, 0.6, 10.5)], "aim": [Vector3(-25.0, 0.0, 3.0), Vector3(-2.3, 0.0, 7.5)], "fov": [60.0, 48.0]},
		{"eye": [Vector3(-52.0, 1.5, 24.0), Vector3(-21.0, 0.4, 12.0)], "aim": [Vector3(-22.0, 0.0, 2.0), Vector3(-2.3, 0.0, 7.0)], "fov": [72.0, 58.0]},
		{"stills": [0.05, 0.95]})
	_shot("02_guirnaldas_baja", 4.2, 24.0, "mano",
		{"eye": [Vector3(-3.0, 1.7, 1.65), Vector3(-3.5, 1.5, 1.6)], "aim": [Vector3(-16.0, 0.0, 8.5), Vector3(-16.0, 0.0, 1.3)], "fov": [58.0, 50.0]},
		{"eye": [Vector3(-3.0, 1.2, 1.65), Vector3(-3.5, 1.0, 1.6)], "aim": [Vector3(-16.0, 0.0, 10.5), Vector3(-16.0, 0.0, 1.6)], "fov": [72.0, 64.0]},
		{"stills": [0.05, 0.95]})
	_shot("03a_tambor", 1.6, 49.5, "tele",
		{"who": fi.TAMBOR, "eye": [Vector3(-12.3, 1.2, 3.4), Vector3(-12.3, 1.35, 3.35)], "aim": [Vector3(0, 0, 1.0), Vector3(0, 0, 1.0)], "fov": [27.0, 21.0]},
		{"who": fi.TAMBOR, "eye": [Vector3(-12.3, 1.2, 3.4), Vector3(-12.3, 1.35, 3.35)], "aim": [Vector3(0, 0, 1.05), Vector3(0, 0, 1.05)], "fov": [38.0, 31.0]})
	_shot("03b_sonajas", 1.6, 51.2, "tele",
		{"who": fi.ROWS, "auto": [5.0, 1.15], "aim": [Vector3(0, 0, 1.05), Vector3(0, 0, 1.05)], "fov": [30.0, 25.0]},
		{"who": fi.ROWS, "auto": [5.0, 1.15], "aim": [Vector3(0, 0, 1.0), Vector3(0, 0, 1.0)], "fov": [31.0, 25.0]})
	_shot("03c_madama", 1.6, 53.0, "tele",
		{"who": fi.MADAMA, "auto": [5.5, 1.25], "aim": [Vector3(0, 0, 1.0), Vector3(0, 0, 1.0)], "fov": [26.0, 19.0]},
		{"who": fi.MADAMA, "auto": [5.5, 1.25], "aim": [Vector3(0, 0, 1.0), Vector3(0, 0, 1.0)], "fov": [36.0, 28.0]})
	_shot("04_salva", 5.0, 52.3, "mano",
		{"eye": [Vector3(-37.2, -0.8, 1.5), Vector3(-37.6, -1.0, 1.5)], "aim": [Vector3(-43.0, -2.0, 1.25), Vector3(-41.6, -3.0, 1.6)], "fov": [55.0, 50.0]},
		{"eye": [Vector3(-38.4, -1.6, 1.45), Vector3(-38.5, -1.7, 1.45)], "aim": [Vector3(-41.2, -3.4, 1.3), Vector3(-41.2, -3.4, 2.2)], "fov": [62.0, 58.0]},
		{"kick": float(fi.SALVAS_0[1]) - 52.3, "out": "white", "stills": [0.3, 0.755]})
	_shot("05_cordon_cenital", 4.5, c0 + whole * 0.3, "dron",
		{"top": true, "eye": [Vector3(-12.3, 0.0, 17.0), Vector3(-12.8, 0.3, 14.5)], "aim": [Vector3(0.0, 0, 0), Vector3(0.45, 0, 0)], "fov": [58.0, 58.0]},
		{"top": true, "eye": [Vector3(-12.3, 0.0, 21.0), Vector3(-12.6, 0.2, 18.0)], "aim": [Vector3(1.57, 0, 0), Vector3(2.0, 0, 0)], "fov": [62.0, 62.0]},
		{"into": "white", "stills": [0.1, 0.9]})
	for k in range(faces.size()):
		_shot("06%s_cara" % "abc"[k], 1.5, c0 + whole * 0.5 + k * 4.0, "mano",
			{"pub": faces[k], "auto": [3.8, 1.3], "aim": [Vector3(0, 0, 1.25), Vector3(0, 0, 1.25)], "fov": [30.0, 27.0]},
			{"pub": faces[k], "auto": [3.8, 1.3], "aim": [Vector3(0, 0, 1.15), Vector3(0, 0, 1.15)], "fov": [44.0, 40.0]})
	_shot("07a_coro", 2.2, fi.RUN_FIRST + 0.5, "mano",
		{"eye": [Vector3(-40.2, 0.6, 0.55), Vector3(-40.6, 0.5, 0.6)], "aim": [Vector3(-46.5, 0.0, 1.3), Vector3(-46.5, 0.0, 1.3)], "fov": [62.0, 58.0]},
		{"eye": [Vector3(-41.0, 0.3, 0.6), Vector3(-41.3, 0.3, 0.62)], "aim": [Vector3(-46.5, 0.0, 1.5), Vector3(-46.5, 0.0, 1.5)], "fov": [75.0, 72.0]})
	_shot("07b_carrera", 3.3, run2 + 2.2, "mano",
		{"who": fi.PEC + 2, "eye": [Vector3(-19.6, -1.9, 0.6), Vector3(-19.6, -1.9, 0.6)], "aim": [Vector3(0, 0, 1.0), Vector3(0, 0, 1.0)], "fov": [46.0, 42.0]},
		{"who": fi.PEC + 2, "eye": [Vector3(-19.8, -1.6, 0.7), Vector3(-19.8, -1.6, 0.7)], "aim": [Vector3(0, 0, 1.1), Vector3(0, 0, 1.1)], "fov": [58.0, 54.0]},
		{"out": "whip", "stills": [0.3, 0.8]})
	_shot("08a_mayor_aullido", 1.6, run1 + 1.3, "tele",
		{"who": mayor, "ride": true, "eye": [Vector3(4.4, 1.0, 1.3), Vector3(4.1, 0.9, 1.3)], "aim": [Vector3(0, 0, 1.2), Vector3(0, 0, 1.2)], "fov": [28.0, 23.0]},
		{"who": mayor, "ride": true, "eye": [Vector3(4.6, 0.5, 1.3), Vector3(4.3, 0.4, 1.3)], "aim": [Vector3(0, 0, 1.15), Vector3(0, 0, 1.15)], "fov": [38.0, 32.0]},
		{"into": "whip"})
	_shot("08b_mayor_lenta", 3.0, run1 + 3.0, "tele",
		{"who": mayor, "eye": [Vector3(-18.2, -1.6, 0.9), Vector3(-18.2, -1.6, 0.9)], "aim": [Vector3(0, 0, 1.0), Vector3(0, 0, 1.0)], "fov": [13.0, 18.0]},
		{"who": mayor, "eye": [Vector3(-18.2, -1.5, 0.9), Vector3(-18.2, -1.5, 0.9)], "aim": [Vector3(0, 0, 1.05), Vector3(0, 0, 1.05)], "fov": [20.0, 27.0]},
		{"rate": 0.4, "stills": [0.2, 0.9]})
	_shot("08c_mayor_careta", 3.6, run1 + 4.0, "tele",
		{"who": mayor, "eye": [Vector3(-17.4, -4.0, 0.42), Vector3(-17.7, -3.8, 0.3)], "aim": [Vector3(0, -0.3, 1.0), Vector3(0.2, -0.38, 0.85)], "fov": [24.5, 21.0]},
		{"who": mayor, "eye": [Vector3(-17.4, -4.0, 0.42), Vector3(-17.7, -3.8, 0.3)], "aim": [Vector3(0.1, 0.1, 1.0), Vector3(0.45, 0.29, 0.85)], "fov": [44.0, 38.0]},
		{"stills": [0.15, 0.6, 0.95]})
	_shot("09a_recarga", 2.4, float(fi.SALVAS_0[0]) + 2.6, "tele",
		{"who": fi.GUN, "eye": [Vector3(-36.4, -1.7, 1.3), Vector3(-36.6, -1.8, 1.3)], "aim": [Vector3(0, 0, 0.95), Vector3(0, 0, 0.95)], "fov": [27.0, 23.0]},
		{"who": fi.GUN, "eye": [Vector3(-36.4, -2.2, 1.3), Vector3(-36.6, -2.3, 1.3)], "aim": [Vector3(0, 0, 1.0), Vector3(0, 0, 1.0)], "fov": [36.0, 31.0]})
	_shot("09b_correa", 3.5, run11 + 1.9, "mano",
		{"who": fi.PEC + 11, "ride": true, "eye": [Vector3(4.0, -3.2, 1.2), Vector3(2.5, -3.0, 1.15)], "aim": [Vector3(0, 0, 1.0), Vector3(0, 0, 1.0)], "fov": [50.0, 46.0]},
		{"who": fi.PEC + 11, "ride": true, "eye": [Vector3(3.2, -2.6, 1.2), Vector3(2.2, -2.4, 1.15)], "aim": [Vector3(0, 0, 1.05), Vector3(0, 0, 1.05)], "fov": [64.0, 58.0]},
		{"stills": [0.2, 0.8]})
	# (the pack howls as they all go, 5.8 s into it, and the game's name comes up over the town as it does; what is
	# heard is heard from the square, wherever the drone has got to)
	_shot("10_despedida", 10.5, fi.T_OUT - 4.9, "dron",
		{"eye": [Vector3(-28.0, 1.5, 7.5), Vector3(20.0, 9.0, 50.0)], "aim": [Vector3(-46.0, -2.0, 3.5), Vector3(-60.0, -6.0, 8.0)], "fov": [58.0, 52.0]},
		{"eye": [Vector3(-30.0, 1.0, 8.0), Vector3(10.0, 6.0, 56.0)], "aim": [Vector3(-46.0, -1.0, 4.0), Vector3(-58.0, -4.0, 10.0)], "fov": [70.0, 62.0]},
		{"stills": [0.05, 0.4, 0.68, 0.97], "card": 6.2, "ear": Vector3(-30.0, 1.5, 6.0)})

## a slow wander between -1 and 1, the same at the same moment every time
func _wob(t: float, k: float) -> float:
	return (sin(t * 1.9 * k + k * 3.1) * 0.5 + sin(t * 3.7 * k + k * 1.7) * 0.3 + sin(t * 0.83 * k + k * 5.3) * 0.6) / 1.4

## Where the morning is `st` seconds into a shot.
func _morning(sh: Dictionary, st: float) -> float:
	return float(sh["m"]) + st * float(sh["rate"])

## Puts the camera where it is `st` seconds into a shot, at `at` seconds of the film, and the festival at its moment.
func _frame(sh: Dictionary, st: float, at: float) -> void:
	var m := _morning(sh, st)
	var hour: float = fi.FROM + m / fi.HOUR
	fi.hold = hour
	g.clock = hour
	var c: Dictionary = sh["v"] if vertical else sh["w"]
	var long: float = sh["long"]
	var u := clampf(st / long, 0.0, 1.0)
	var e := u * u * (3.0 - 2.0 * u)
	var base := Vector3.ZERO
	if c.has("who"):
		fi._at(int(c["who"]), m)
		base = Vector3(fi.o_p.x, fi.o_p.y, 0.0)
	elif c.has("pub"):
		var k := int(c["pub"])
		var q: Vector2 = fi.publico.place(k, m)
		if q == Vector2.INF:
			q = fi.publico.slots[k]
		base = Vector3(q.x, q.y, 0.0)
	var aim: Vector3 = (c["aim"][0] as Vector3).lerp(c["aim"][1], e)
	var eye := Vector3.ZERO
	if c.has("auto"):
		var a0: Vector3 = sh["_auto"]
		eye = a0.lerp(Vector3(base.x, base.y, a0.z), 0.06 * e)
		aim += base
	else:
		eye = (c["eye"][0] as Vector3).lerp(c["eye"][1], e)
	if c.has("auto"):
		pass
	elif c.has("who"):
		aim += base
		if c.get("ride", false):
			eye += base
	var fov := lerpf(float(c["fov"][0]), float(c["fov"][1]), e)
	var rig: String = sh["rig"]
	# what carries it
	var off := Vector3.ZERO
	var turn := Vector3.ZERO                                  # (up and down, to the sides, tilted)
	if rig == "dron":
		off = Vector3(_wob(at * 0.35, 1.0), _wob(at * 0.3, 1.7), _wob(at * 0.4, 2.3) * 0.5) * 0.22
		turn = Vector3(_wob(at * 0.5, 1.3) * 0.006, _wob(at * 0.4, 0.9) * 0.008, _wob(at * 0.32, 1.9) * 0.022)
	else:
		var k := 1.0 if rig == "mano" else 0.75
		off = Vector3(_wob(at, 1.1), _wob(at, 1.9), _wob(at, 2.7)) * 0.014 * k
		turn = Vector3(_wob(at * 1.3, 1.4), _wob(at * 1.2, 2.1), _wob(at, 0.8) * 0.6) * 0.0052 * k
		# a clumsy reframing: off a little, then back, once in the shot
		var r := smoothstep(0.38, 0.46, u) * (1.0 - smoothstep(0.5, 0.64, u))
		turn += Vector3(0.006, -0.011, 0.0) * r * k * (1.0 if long > 2.0 else 0.4)
	var kick: float = sh["kick"]
	if kick >= 0.0 and st >= kick:
		var d := st - kick
		var amp := exp(-d * 7.0) * 0.03
		turn += Vector3(sin(d * 71.0), sin(d * 53.0 + 1.0), sin(d * 37.0) * 0.5) * amp
		off += Vector3(0.0, 0.0, -exp(-d * 9.0) * 0.05)
	# the whip pan out of a shot and into the next, and the white after the salva
	var blur := 0.0
	var white := 0.0
	if sh["out"] == "whip" and st > long - 0.2:
		var x := (st - (long - 0.2)) / 0.2
		turn.y -= x * x * 0.9
		blur = x
	if sh["into"] == "whip" and st < 0.18:
		var x := 1.0 - st / 0.18
		turn.y += x * x * 0.9
		blur = x
	if sh["out"] == "white" and st > long - 0.7:
		white = smoothstep(0.0, 1.0, (st - (long - 0.7)) / 0.62)
	if sh["into"] == "white" and st < 0.4:
		white = 1.0 - smoothstep(0.0, 1.0, st / 0.4)
	# the game's name over the last of it: the veil and the word come in together, the word growing, and stay
	var card := 0.0
	if sh.has("card"):
		var cx := clampf((st - float(sh["card"])) / 1.25, 0.0, 1.0)
		card = cx * cx * (3.0 - 2.0 * cx)
	_veil.color.a = 0.36 * card
	_title.modulate.a = card
	var grown := lerpf(0.84, 1.0, card)
	_title.scale = Vector2(grown, grown)
	_fx.set_shader_parameter("u_blur", blur)
	_fx.set_shader_parameter("u_white", white)
	var from := _p(eye + Vector3(off.x, off.y, off.z))
	if c.get("top", false):
		var yaw := aim.x
		var up2: Vector2 = pz.along * cos(yaw) + pz.across * sin(yaw)
		_cam.look_at_from_position(from, _p(Vector3(eye.x, eye.y, 0.0)), Vector3(up2.x, 0.0, up2.y))
	else:
		_cam.look_at_from_position(from, _p(aim), Vector3.UP)
	_cam.rotate_object_local(Vector3.RIGHT, turn.x)
	_cam.rotate_object_local(Vector3.UP, turn.y)
	_cam.rotate_object_local(Vector3.FORWARD, turn.z)
	_cam.fov = fov
	# the long lens: what is behind whoever it looks at, out of focus
	var far := rig == "tele"
	_attr.dof_blur_far_enabled = far
	_attr.dof_blur_near_enabled = false
	if far:
		var dist := from.distance_to(_p(aim))
		_attr.dof_blur_far_distance = dist + 2.5
		_attr.dof_blur_far_transition = 7.0
		_attr.dof_blur_amount = 0.07
	_ear.global_transform = _cam.global_transform
	if sh.has("ear"):
		_ear.global_position = _p(sh["ear"])
	_ear.fov = fov
	if not _ear.current:
		_ear.make_current()
	_hush()

## A shot begins: everybody put at its first moment, and the camera's place found if it is to find it.
func _stage(sh: Dictionary) -> void:
	var m: float = sh["m"]
	fi.pose_at(fi.FROM + m / fi.HOUR)
	var c: Dictionary = sh["v"] if vertical else sh["w"]
	if c.has("auto"):
		sh["_auto"] = _auto_eye(c, m)

## Where to stand to look at somebody from the front, `auto`[0] metres off: straight before them if nobody is in
## the way, or as little to one side as it takes.
func _auto_eye(c: Dictionary, m: float) -> Vector3:
	var me := Vector2.ZERO
	var h := 0.0
	var others: Array = []
	for i in range(fi.N):
		fi._at(i, m)
		if c.has("who") and i == int(c["who"]):
			me = fi.o_p
			h = fi.figs[i].h
		elif not fi.o_gone:
			others.append(fi.o_p)
	for k in range(fi.publico.count()):
		var q: Vector2 = fi.publico.place(k, m)
		if c.has("pub") and k == int(c["pub"]):
			me = fi.publico.slots[k] if q == Vector2.INF else q
			h = fi.publico.figs[k].h
		elif q != Vector2.INF:
			others.append(q)
	for t in pz.things:                                       # (the square's lamps, boxes and benches)
		var rel: Vector2 = (t[1] as Vector2) - (pz.origin as Vector2)
		others.append(Vector2(rel.dot(pz.along), rel.dot(pz.across)))
	var w := Vector2(sin(h), cos(h))
	var f := Vector2(w.dot(pz.along), w.dot(pz.across)).normalized()
	var d: float = c["auto"][0]
	var best := me + f * d
	var best_s := -1e9
	for deg: float in [0.0, 12.0, -12.0, 25.0, -25.0, 40.0, -40.0, 55.0, -55.0, 75.0, -75.0]:
		var dir := f.rotated(deg_to_rad(deg))
		var e := me + dir * d
		var near := 99.0
		for o: Vector2 in others:
			near = minf(near, Geometry2D.get_closest_point_to_segment(o, me + dir * 0.9, e).distance_to(o))
		var score := minf(near, 1.3) * 10.0 - absf(deg) * 0.05
		if score > best_s:
			best_s = score
			best = e
	return Vector3(best.x, best.y, float(c["auto"][1]))

func _still(path: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	_hush()
	await RenderingServer.frame_post_draw
	var img: Image = _vp.get_texture().get_image()
	img.save_jpg(path, 0.9)

func _run_preview() -> void:
	var dir := ProjectSettings.globalize_path(DIR + "/preview")
	DirAccess.make_dir_recursive_absolute(dir)
	var form := "9x16" if vertical else "16x9"
	print("DOCUMENTAL preview %s: %d shots, %.1f s" % [form, shots.size(), total])
	fi.pose_at(fi.FROM + 60.0 / fi.HOUR)
	await RenderingServer.frame_post_draw
	for sh: Dictionary in shots:
		var n := 0
		var wanted := only.is_empty()
		for pre in only:
			wanted = wanted or String(sh["name"]).begins_with(pre)
		if not wanted:
			continue
		_stage(sh)
		for u: float in sh["stills"]:
			var st: float = u * float(sh["long"])
			# (the half second before it, walked: whoever is on the move is in mid stride, and the smoke has risen)
			for k in range(20):
				_frame(sh, maxf(0.0, st - (19 - k) / 30.0 / maxf(0.05, float(sh["rate"]))), float(sh["t0"]) + st)
				await RenderingServer.frame_post_draw
			n += 1
			var path := "%s/p_%s_%s_%d.jpg" % [dir, form, String(sh["name"]), n]
			await _still(path)
			print("  %s  (film %.1f s, morning %.1f s)" % [path.get_file(), float(sh["t0"]) + st, _morning(sh, st)])
	_done()

func _run_record() -> void:
	var frames := int(round(total * FPS))
	var first := clampi(int(round(_from * FPS)), 0, frames - 1)
	if _to > 0.0:
		frames = clampi(int(round(_to * FPS)), first + 1, frames)
	print("DOCUMENTAL record %s %dx%d: frames %d to %d, %.1f s of %.1f" % ["9x16" if vertical else "16x9", size.x, size.y, first, frames, float(frames - first) / FPS, total])
	fi.pose_at(fi.FROM + float(shots[0]["m"]) / fi.HOUR)
	var at_shot := -1
	var t0 := Time.get_ticks_msec()
	for f in range(first, frames):
		var at := float(f) / FPS
		var i := at_shot
		while i + 1 < shots.size() and at >= float(shots[i + 1]["t0"]) - 0.00001:
			i += 1
		if i != at_shot:
			at_shot = i
			_stage(shots[i])
			print("DOC SHOT %s frame %d" % [shots[i]["name"], f])
		var sh: Dictionary = shots[at_shot]
		_frame(sh, at - float(sh["t0"]), at)
		await RenderingServer.frame_post_draw
		if f == first:
			print("DOC FRAME0 %d %d" % [Engine.get_frames_drawn(), first])
		if grabar:
			_vp.get_texture().get_image().save_jpg("%s/f_%05d.jpg" % [_frames_dir, f], 0.94)
		if f % 300 == 0:
			print("  frame %d of %d  [%.0f s]" % [f, frames, (Time.get_ticks_msec() - t0) / 1000.0])
	print("DOC FRAMES %d %d" % [first, frames])
	_done()

func _done() -> void:
	fi.hold = -1.0
	get_viewport().disable_3d = false
	print("DOCUMENTAL OK (0 failed)")
	get_tree().quit(0)
