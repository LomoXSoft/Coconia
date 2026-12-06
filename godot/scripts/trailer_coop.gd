extends Node
## Matritellus 0.4.0 Co-op Multiplayer Trailer Director ("Hasta que llegan los colegas", 50.0 s).
## Features permanent floating player nameplates over every player (on foot AND on cars),
## varied cinematic camera framing, live 2P and 4P split-screen SubViewports, and full friendly-fire stunts.
##
## CLI user args:
##   --trailer-coop --preview [--vertical]    Captures preview stills in logs/trailer_coop/preview/
##   --trailer-coop --grabar [--vertical] [--4k]  Records all 3000 frames @ 60 fps in logs/trailer_coop/frames_*/

const Chara = preload("res://scripts/chara.gd")
const CarS = preload("res://scripts/car.gd")
const Creator = preload("res://scripts/creator.gd")
const MenuS = preload("res://scripts/menu.gd")

const DURATION := 50.0
const FPS := 60
const TOTAL_FRAMES := 3000

const CAST_DEF := [
	{"name": "Lomero", "col": Color("e8553d"), "sel": [4, 4, 2, 0, 0, 0, 0, 0, 2, 0, 14, 0, 1, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]},
	{"name": "Manolo", "col": Color("2a9d8f"), "sel": [0, 2, 1, 1, 2, 0, 2, 0, 4, 0, 38, 1, 0, 0, 0, 5, 1, 1, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0]},
	{"name": "Pili",   "col": Color("e6b422"), "sel": [1, 3, 4, 0, 3, 1, 3, 1, 0, 1, 22, 2, 3, 2, 6, 12, 0, 2, 4, 1, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0]},
	{"name": "Chiqui", "col": Color("9d4edd"), "sel": [10, 1, 0, 2, 1, 2, 0, 6, 8, 0, 36, 3, 5, 0, 0, 23, 2, 5, 1, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0]},
]

const SHOTS := [
	{"id": 1,  "t0": 0.0,  "t1": 4.5,  "hour": 19.65, "preview": 2.4, "name": "01_calle_real_tranquilo"},
	{"id": 2,  "t0": 4.5,  "t1": 8.30, "hour": 19.85, "preview": 7.4, "name": "02_constitucion_acercamiento"},
	{"id": 3,  "t0": 8.30, "t1": 12.0, "hour": 20.05, "preview": 8.85, "name": "03_atropello_fuego_amigo"},
	{"id": 4,  "t0": 12.0, "t1": 15.5, "hour": 19.35, "preview": 13.8, "name": "04_plaza_reunion_sala"},
	{"id": 5,  "t0": 15.5, "t1": 19.2, "hour": 18.65, "preview": 17.4, "name": "05_tinf_pasada_copiloto"},
	{"id": 6,  "t0": 19.2, "t1": 23.0, "hour": 19.75, "preview": 21.1, "name": "06_plaza_ajedrez_1v1"},
	{"id": 7,  "t0": 23.0, "t1": 27.5, "hour": 22.60, "preview": 25.3, "name": "07_xandro_carrera_noche"},
	{"id": 8,  "t0": 27.5, "t1": 33.0, "hour": 19.25, "preview": 29.8, "name": "08_split_2p_bateazo"},
	{"id": 9,  "t0": 33.0, "t1": 41.5, "hour": 20.15, "preview": 36.5, "name": "09_split_4p_cuadricula"},
	{"id": 10, "t0": 41.5, "t1": 45.5, "hour": 20.75, "preview": 43.4, "name": "10_plaza_espalda_comedia"},
	{"id": 11, "t0": 45.5, "t1": 50.0, "hour": 21.25, "preview": 48.6, "name": "11_plaza_final_carta"},
]

const SCREEN_FX_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float u_time = 0.0;
uniform float u_vig = 0.24;
uniform float u_chroma = 0.0;
uniform float u_speed = 0.0;
uniform float u_flash = 0.0;
uniform float u_halo = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 d = uv - vec2(0.5);
	float dist = length(d);
	vec2 dir = dist > 0.0005 ? d / dist : vec2(0.0);

	vec3 col;
	if (u_chroma > 0.0001) {
		float off = u_chroma * smoothstep(0.08, 0.72, dist);
		col.r = texture(screen_tex, clamp(uv + dir * off, vec2(0.001), vec2(0.999))).r;
		col.g = texture(screen_tex, uv).g;
		col.b = texture(screen_tex, clamp(uv - dir * off, vec2(0.001), vec2(0.999))).b;
	} else {
		col = texture(screen_tex, uv).rgb;
	}

	if (u_speed > 0.005) {
		float ang = atan(d.y, d.x);
		float s1 = sin(ang * 44.0 + floor(u_time * 18.0) * 1.9);
		float s2 = sin(ang * 79.0 - floor(u_time * 24.0) * 2.7);
		float line = pow(max(0.0, s1 * 0.55 + s2 * 0.45), 4.0);
		float radial = smoothstep(0.30, 0.66, dist);
		col += vec3(1.0, 0.92, 0.76) * line * radial * u_speed * 0.45;
	}

	float vig = smoothstep(0.42, 0.96, dist);
	col *= 1.0 - vig * u_vig;

	if (u_halo > 0.001) {
		float g = exp(-dist * dist * 10.5);
		col += vec3(1.0, 0.80, 0.36) * g * u_halo;
	}

	if (u_flash > 0.001) {
		col = mix(col, vec3(1.0, 0.94, 0.80), clamp(u_flash, 0.0, 0.92));
	}

	COLOR = vec4(clamp(col, vec3(0.0), vec3(1.0)), 1.0);
}
"""

const TRANS_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform sampler2D u_prev_tex : filter_linear;
uniform float u_prog = 1.0;
uniform int u_mode = 0;

void fragment() {
	vec2 uv = SCREEN_UV;
	float t = clamp(u_prog, 0.0, 1.0);
	float et = t * t * (3.0 - 2.0 * t);
	vec3 cur = texture(screen_tex, uv).rgb;
	vec3 col = cur;

	if (u_mode == 0) {
		vec3 prev = texture(u_prev_tex, uv).rgb;
		col = mix(prev, cur, et);
	} else if (u_mode == 1) {
		vec2 p_uv = (uv - 0.5) * (1.0 - t * 0.14) + 0.5;
		vec2 c_uv = (uv - 0.5) * (1.0 + (1.0 - et) * 0.10) + 0.5;
		vec3 prev = texture(u_prev_tex, clamp(p_uv, vec2(0.0), vec2(1.0))).rgb;
		vec3 cur_z = texture(screen_tex, clamp(c_uv, vec2(0.0), vec2(1.0))).rgb;
		float flash = exp(-pow((t - 0.24) * 5.2, 2.0));
		col = mix(prev, cur_z, smoothstep(0.12, 0.58, t));
		col = mix(col, vec3(1.0, 0.93, 0.78), flash * 0.82);
	} else if (u_mode == 2) {
		float slide = et;
		vec2 p_uv = uv + vec2(slide * 0.65, 0.0);
		vec2 c_uv = uv - vec2((1.0 - slide) * 0.65, 0.0);
		vec3 prev = 0.55 * texture(u_prev_tex, clamp(p_uv, vec2(0.0), vec2(1.0))).rgb
			+ 0.45 * texture(u_prev_tex, clamp(p_uv + vec2(0.035, 0.0), vec2(0.0), vec2(1.0))).rgb;
		vec3 cur_s = 0.55 * texture(screen_tex, clamp(c_uv, vec2(0.0), vec2(1.0))).rgb
			+ 0.45 * texture(screen_tex, clamp(c_uv - vec2(0.035, 0.0), vec2(0.0), vec2(1.0))).rgb;
		col = mix(prev, cur_s, et);
		col += vec3(1.0, 0.85, 0.55) * sin(t * 3.14159) * 0.14;
	} else if (u_mode == 3) {
		float band = uv.x * 0.78 + (1.0 - uv.y) * 0.22;
		float edge = mix(-0.18, 1.18, et);
		float mask = smoothstep(edge - 0.09, edge + 0.09, band);
		vec3 prev = texture(u_prev_tex, uv).rgb;
		float flare = exp(-pow((band - edge) * 14.0, 2.0)) * sin(t * 3.14159);
		col = mix(cur, prev, mask) + vec3(1.0, 0.78, 0.30) * flare * 0.85;
	} else if (u_mode == 4) {
		float d = abs(uv.x - 0.5) * 2.0;
		float edge = et * 1.12;
		float mask = smoothstep(edge - 0.06, edge + 0.06, d);
		vec3 prev = texture(u_prev_tex, uv).rgb;
		float slit = exp(-pow((d - edge) * 18.0, 2.0)) * (1.0 - t);
		col = mix(cur, prev, mask) + vec3(1.0, 0.90, 0.65) * slit * 0.90;
	} else {
		float dip = sin(t * 3.14159);
		vec3 prev = texture(u_prev_tex, uv).rgb;
		col = mix(prev, cur, smoothstep(0.32, 0.68, t));
		col *= 1.0 - dip * 0.78;
		float flare = exp(-length(uv - 0.5) * 6.5) * dip;
		col += vec3(0.95, 0.68, 0.28) * flare * 0.42;
	}

	COLOR = vec4(clamp(col, vec3(0.0), vec3(1.0)), 1.0);
}
"""

var g
var vertical := false
var preview := false
var grabar := false
var target_size := Vector2i(1920, 1080)
var ui_k := 1.0

var _render_vp: SubViewport = null
var _cam: Camera3D = null
var _ui_layer: CanvasLayer = null
var _root_ui: Control = null
var _split_root: Control = null
var _split_2_root: Control = null
var _split_4_root: Control = null
var _split_2_vps: Array = []   # [{vp, cam, ui, badge, tag_idx}]
var _split_4_vps: Array = []   # [{vp, cam, ui, badge, tag_idx}]
var _split_banner: Label = null
var _room_pill: Label = null
var _cap_panel: PanelContainer = null
var _cap_label: Label = null
var _flash_rect: ColorRect = null
var _card_veil: ColorRect = null
var _card_box: Control = null
var _card_logo: TextureRect = null
var _card_l1: Label = null
var _card_l2: Label = null
var _card_l3: Label = null
var _fx_rect: ColorRect = null
var _fx_mat: ShaderMaterial = null
var _bar_top: ColorRect = null
var _bar_bot: ColorRect = null
var _bar_h := 0.0
var _trans_rect: ColorRect = null
var _trans_tex: ImageTexture = null
var _trans_mat: ShaderMaterial = null

var _real_pts := PackedVector2Array()
var _real_cum := PackedFloat32Array()
var _const_pts := PackedVector2Array()
var _const_cum := PackedFloat32Array()
var _zara_pts := PackedVector2Array()
var _zara_cum := PackedFloat32Array()
var _tinf_pts := PackedVector2Array()
var _tinf_cum := PackedFloat32Array()
var _xandro_pts := PackedVector2Array()
var _xandro_cum := PackedFloat32Array()

var _cast: Array = []          # [{chara, label, bubble, name, col, look}]
var _cars: Array = []          # [{car, kind, labels, wheels, steers, rads, siren_b, siren_r, siren_bm, siren_rm, exhaust_l}]
var _shot_lights: Array = []   # [Light3D]
var _fx_nodes: Array = []      # [Node3D]
var _s9_manolo: Dictionary = {}
var _s9_chiqui: Dictionary = {}
var _actor_root: Node3D = null
var _cur_shot := -1
var _shot_t := 0.0
var _global_t := 0.0
var _frame_idx := 0
var _frames_dir := ""
var _hidden_npcs: Array = []
var _trans_t := 1.0
var _trans_dur := 0.35
var _s8_hit_done := false
var _s8_stop := 0.0
var _s9_hit_done := false
var _hit_chroma := 0.0
var _hit_flash := 0.0
var _col_flash_light: OmniLight3D = null
var _fx_vig := 0.24
var _fx_speed := 0.0
var _fx_halo := 0.0

static func _ease(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	vertical = args.has("--vertical")
	preview = args.has("--preview")
	grabar = args.has("--grabar")
	var use_4k := args.has("--4k")
	if preview:
		target_size = Vector2i(720, 1280) if vertical else Vector2i(1280, 720)
	elif use_4k:
		target_size = Vector2i(2160, 3840) if vertical else Vector2i(3840, 2160)
	else:
		target_size = Vector2i(1080, 1920) if vertical else Vector2i(1920, 1080)

	ui_k = minf(float(target_size.x) / 1280.0 * (1.45 if vertical else 1.0), float(target_size.y) / 720.0)
	if preview:
		ui_k = float(target_size.x) / 720.0 if vertical else float(target_size.y) / 720.0

	if DisplayServer.get_name() != "headless":
		var scr := DisplayServer.screen_get_usable_rect()
		var wh := mini(880, scr.size.y - 80)
		var ww := wh * 9 / 16 if vertical else wh * 16 / 9
		DisplayServer.window_set_size(Vector2i(ww, wh))
		DisplayServer.window_set_position(scr.position + Vector2i((scr.size.x - ww) / 2, (scr.size.y - wh) / 2))

	_hide_game_ui()
	_configure_graphics()
	_build_paths()
	_build_render_rig()

	if grabar:
		_frames_dir = ProjectSettings.globalize_path("res://../logs/trailer_coop/%s" % ("frames_9x16" if vertical else "frames_16x9"))
		DirAccess.make_dir_recursive_absolute(_frames_dir)
		for fn in DirAccess.get_files_at(_frames_dir):
			DirAccess.remove_absolute(_frames_dir + "/" + fn)

	if preview:
		call_deferred("_run_preview")
	else:
		call_deferred("_run_record")

func _hide_game_ui() -> void:
	if g.menu != null:
		g.menu.close()
		g.menu.visible = false
	if g.hud != null:
		g.hud.play_ui.visible = false
		g.hud.bar_top.visible = false
		g.hud.bar_bottom.visible = false
		g.hud.dlg_slot.visible = false
		g.hud.bigmap.visible = false
		g.hud.title_name.visible = false
		g.hud.title_press.visible = false
		g.hud.fps_label.visible = false
		g.hud.fade.modulate.a = 0.0
	if g.arrow != null:
		g.arrow.visible = false
	if g.beacon != null:
		g.beacon.visible = false
	if g.player != null:
		g.player.visible = false
		if g.player is CollisionObject3D:
			g.player.collision_layer = 0
			g.player.collision_mask = 0
	Touch._show(false)
	Ambience.town(0.0, "morning", 999.0, false)
	for p in Ambience._players:
		if p != null and p.playing:
			p.stop()
	if g.traffic != null:
		g.traffic.clear()
		g.traffic.max_cars = 0
	# Hide roaming/static NPCs near our hero Plaza & avenue spots so cast reads cleanly
	for n in g.npcs:
		if is_instance_valid(n):
			n.visible = false
			n.away = true
			_hidden_npcs.append(n)
	for c in g.cars:
		if is_instance_valid(c):
			c.visible = false

func _configure_graphics() -> void:
	if g.luz_fx != null:
		g.luz_fx.silent = false
		g.luz_fx.fog_base = 0.00024
		g.luz_fx._was_on = true
		g.luz_fx.set_level(2)
		g.luz_fx.set_process(false)
	if g.sun != null:
		g.sun.shadow_enabled = true
		g.sun.directional_shadow_max_distance = 175.0
		g.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		RenderingServer.directional_shadow_atlas_set_size(4096, true)
	_boost_env_look(0.0)

func _boost_env_look(night_k := 0.0) -> void:
	if g.env == null:
		return
	g.env.ssao_enabled = true
	g.env.ssao_radius = 1.65
	g.env.ssao_intensity = 1.75
	g.env.glow_enabled = true
	g.env.glow_bloom = lerpf(0.14, 0.24, night_k)
	g.env.glow_intensity = lerpf(0.28, 0.42, night_k)
	g.env.glow_hdr_threshold = lerpf(1.18, 0.90, night_k)
	g.env.glow_hdr_scale = 1.75
	g.env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	g.env.tonemap_white = 1.85
	g.env.tonemap_exposure = lerpf(1.01, 1.05, night_k)
	g.env.adjustment_enabled = true
	g.env.adjustment_saturation = lerpf(1.20, 1.24, night_k)
	g.env.adjustment_contrast = lerpf(1.07, 1.11, night_k)
	g.env.fog_enabled = true
	g.env.fog_density = clampf(maxf(0.00022, g.env.fog_density), 0.00020, 0.00034)
	g.env.fog_sky_affect = 0.14

func _road_cum(pts: PackedVector2Array) -> PackedFloat32Array:
	var cum := PackedFloat32Array()
	cum.append(0.0)
	for i in range(1, pts.size()):
		cum.append(cum[i - 1] + pts[i].distance_to(pts[i - 1]))
	return cum

func _find_road(sub: String, k_req: int) -> PackedVector2Array:
	var best := PackedVector2Array()
	var best_l := 0.0
	for r in MapData.roads:
		if int(r.get("k", 0)) != k_req:
			continue
		if not String(r.get("n", "")).contains(sub):
			continue
		var p: PackedInt32Array = r["p"]
		var pts := PackedVector2Array()
		for i in p:
			pts.append(MapData.nodes[i])
		var l := 0.0
		for i in range(1, pts.size()):
			l += pts[i].distance_to(pts[i - 1])
		if l > best_l:
			best_l = l
			best = pts
	return best

func _sample(pts: PackedVector2Array, cum: PackedFloat32Array, d: float, lane_off := 0.0) -> Dictionary:
	if pts.size() < 2 or cum.is_empty():
		return {"pos": Vector2.ZERO, "dir": Vector2(0, 1)}
	var max_d: float = cum[cum.size() - 1]
	var cd := clampf(d, 0.0, max_d)
	var i := 0
	while i < cum.size() - 2 and cum[i + 1] < cd:
		i += 1
	var seg_l := maxf(0.01, cum[i + 1] - cum[i])
	var f := clampf((cd - cum[i]) / seg_l, 0.0, 1.0)
	var dir := (pts[i + 1] - pts[i]).normalized()
	var rt := Vector2(-dir.y, dir.x)
	return {"pos": pts[i].lerp(pts[i + 1], f) + rt * lane_off, "dir": dir}

func _build_paths() -> void:
	# Calle Real pedestrian reversed (from north end heading towards Plaza/Colón, same as cine.gd)
	for r in MapData.roads:
		if String(r.get("n", "")) == "Calle Real" and int(r["k"]) == 2:
			var p: PackedInt32Array = r["p"]
			for i in range(p.size() - 1, -1, -1):
				_real_pts.append(MapData.nodes[p[i]])
	_real_cum = _road_cum(_real_pts)

	_const_pts = _find_road("Avenida de la Constitución", 0)
	_const_cum = _road_cum(_const_pts)

	_zara_pts = _find_road("Calle de Zaragoza", 0)
	_zara_cum = _road_cum(_zara_pts)

	_tinf_pts = _find_road("Teniente Infante", 0)
	_tinf_cum = _road_cum(_tinf_pts)

	if g.xandro != null:
		var rd: Dictionary = g.xandro.get_route(0)
		_xandro_pts = rd.get("pts", PackedVector2Array())
		_xandro_cum = _road_cum(_xandro_pts)

func _build_render_rig() -> void:
	var w3d: World3D = get_viewport().find_world_3d()
	_actor_root = Node3D.new()
	_actor_root.name = "CoopTrailerActors"
	g.add_child(_actor_root)

	_render_vp = SubViewport.new()
	_render_vp.size = target_size
	_render_vp.world_3d = w3d
	_render_vp.msaa_3d = Viewport.MSAA_4X
	_render_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	_render_vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	_render_vp.scaling_3d_scale = 1.0
	_render_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_render_vp)
	get_viewport().disable_3d = true

	var preview_layer := CanvasLayer.new()
	preview_layer.layer = 90
	add_child(preview_layer)
	var preview_rect := TextureRect.new()
	preview_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	preview_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview_rect.texture = _render_vp.get_texture()
	preview_layer.add_child(preview_rect)

	_cam = Camera3D.new()
	_cam.near = 0.25
	_cam.far = 1800.0
	_cam.fov = 56.0 if vertical else 50.0
	_cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_render_vp.add_child(_cam)
	_cam.make_current()

	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 10
	_render_vp.add_child(_ui_layer)

	_root_ui = Control.new()
	_root_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_root_ui)

	_build_split_overlay(w3d)
	_build_hud_overlay()

func _make_split_vp(w3d: World3D, name_idx: int, compact: bool) -> Dictionary:
	var cd: Dictionary = CAST_DEF[name_idx]
	var svc := SubViewportContainer.new()
	svc.stretch = true
	svc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	svc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vp := SubViewport.new()
	vp.world_3d = w3d
	vp.msaa_3d = Viewport.MSAA_2X
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	svc.add_child(vp)

	var cam := Camera3D.new()
	cam.near = 0.25
	cam.far = 1600.0
	cam.fov = 60.0 if vertical else 54.0
	vp.add_child(cam)
	cam.make_current()

	var ui := Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var badge := Label.new()
	badge.text = "J%d · %s" % [name_idx + 1, String(cd["name"])]
	var pad := roundi((12.0 if compact else 16.0) * ui_k)
	badge.position = Vector2(pad, roundi((10.0 if compact else 14.0) * ui_k))
	badge.add_theme_font_size_override("font_size", roundi((16.0 if compact else 20.0) * ui_k))
	badge.add_theme_color_override("font_color", Color("fff6e0"))
	var sb := StyleBoxFlat.new()
	sb.bg_color = cd["col"]
	sb.border_color = MenuS.INK
	sb.set_border_width_all(maxi(1, roundi(2.0 * ui_k)))
	sb.set_corner_radius_all(maxi(2, roundi(5.0 * ui_k)))
	sb.content_margin_left = roundi(9.0 * ui_k)
	sb.content_margin_right = roundi(9.0 * ui_k)
	sb.content_margin_top = roundi(3.0 * ui_k)
	sb.content_margin_bottom = roundi(4.0 * ui_k)
	badge.add_theme_stylebox_override("normal", sb)
	ui.add_child(badge)

	return {"svc": svc, "vp": vp, "cam": cam, "ui": ui, "badge": badge}

func _h_bar() -> ColorRect:
	var c := ColorRect.new()
	c.color = Color("1f1914")
	c.custom_minimum_size = Vector2(maxi(3, roundi(4.0 * ui_k)), 0)
	return c

func _v_bar() -> ColorRect:
	var c := ColorRect.new()
	c.color = Color("1f1914")
	c.custom_minimum_size = Vector2(0, maxi(3, roundi(4.0 * ui_k)))
	return c

func _build_split_overlay(w3d: World3D) -> void:
	_split_root = Control.new()
	_split_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_split_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_split_root.visible = false
	_root_ui.add_child(_split_root)

	# 2-Player Split layout
	_split_2_root = Control.new()
	_split_2_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_split_2_root.visible = false
	_split_root.add_child(_split_2_root)
	var box2: BoxContainer = VBoxContainer.new() if vertical else HBoxContainer.new()
	box2.set_anchors_preset(Control.PRESET_FULL_RECT)
	box2.add_theme_constant_override("separation", 0)
	_split_2_root.add_child(box2)
	var c2_0 := _make_split_vp(w3d, 0, false)
	var c2_1 := _make_split_vp(w3d, 1, false)
	box2.add_child(c2_0["svc"])
	box2.add_child(_v_bar() if vertical else _h_bar())
	box2.add_child(c2_1["svc"])
	for i in range(2):
		var c: Dictionary = c2_0 if i == 0 else c2_1
		var u: Control = c["ui"]
		if vertical:
			u.anchor_left = 0.0; u.anchor_right = 1.0
			u.anchor_top = 0.0 if i == 0 else 0.5
			u.anchor_bottom = 0.5 if i == 0 else 1.0
		else:
			u.anchor_left = 0.0 if i == 0 else 0.5
			u.anchor_right = 0.5 if i == 0 else 1.0
			u.anchor_top = 0.0; u.anchor_bottom = 1.0
		_split_2_root.add_child(u)
	_split_2_vps = [c2_0, c2_1]

	# 4-Player 2x2 Split layout
	_split_4_root = Control.new()
	_split_4_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_split_4_root.visible = false
	_split_root.add_child(_split_4_root)
	var vbox4 := VBoxContainer.new()
	vbox4.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox4.add_theme_constant_override("separation", 0)
	_split_4_root.add_child(vbox4)
	var row_top := HBoxContainer.new()
	row_top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row_top.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row_top.add_theme_constant_override("separation", 0)
	var row_bot := HBoxContainer.new()
	row_bot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row_bot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row_bot.add_theme_constant_override("separation", 0)
	vbox4.add_child(row_top)
	vbox4.add_child(_v_bar())
	vbox4.add_child(row_bot)

	var rects4 := [Rect2(0, 0, 0.5, 0.5), Rect2(0.5, 0, 0.5, 0.5), Rect2(0, 0.5, 0.5, 0.5), Rect2(0.5, 0.5, 0.5, 0.5)]
	_split_4_vps = []
	for i in range(4):
		var c4 := _make_split_vp(w3d, i, true)
		if i < 2:
			row_top.add_child(c4["svc"])
			if i == 0:
				row_top.add_child(_h_bar())
		else:
			row_bot.add_child(c4["svc"])
			if i == 2:
				row_bot.add_child(_h_bar())
		var u4: Control = c4["ui"]
		var rc: Rect2 = rects4[i]
		u4.anchor_left = rc.position.x; u4.anchor_top = rc.position.y
		u4.anchor_right = rc.end.x; u4.anchor_bottom = rc.end.y
		_split_4_root.add_child(u4)
		_split_4_vps.append(c4)

	var font := load("res://assets/fuentes/KaushanScript-Regular.ttf") as FontFile
	_split_banner = Label.new()
	_split_banner.anchor_left = 0.1; _split_banner.anchor_right = 0.9
	_split_banner.anchor_top = 0.455; _split_banner.anchor_bottom = 0.545
	_split_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_split_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if font != null:
		_split_banner.add_theme_font_override("font", font)
	_split_banner.add_theme_font_size_override("font_size", roundi((26.0 if vertical else 34.0) * ui_k))
	_split_banner.add_theme_color_override("font_color", Color("fff6e0"))
	_split_banner.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.04, 0.96))
	_split_banner.add_theme_constant_override("outline_size", roundi(8.0 * ui_k))
	_split_root.add_child(_split_banner)

func _build_hud_overlay() -> void:
	var font := load("res://assets/fuentes/KaushanScript-Regular.ttf") as FontFile

	var fx_sh := Shader.new()
	fx_sh.code = SCREEN_FX_SHADER
	_fx_mat = ShaderMaterial.new()
	_fx_mat.shader = fx_sh
	_fx_rect = ColorRect.new()
	_fx_rect.material = _fx_mat
	_fx_rect.color = Color.WHITE
	_fx_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ui.add_child(_fx_rect)

	_bar_h = 0.0 if vertical else roundf(44.0 * ui_k)
	_room_pill = Label.new()
	_room_pill.text = "Sala: MADR · 4/4"
	_room_pill.anchor_left = 1.0; _room_pill.anchor_right = 1.0
	_room_pill.anchor_top = 0.0; _room_pill.anchor_bottom = 0.0
	_room_pill.offset_left = -roundi(240.0 * ui_k)
	_room_pill.offset_right = -roundi(24.0 * ui_k)
	_room_pill.offset_top = roundi(14.0 * ui_k + _bar_h)
	_room_pill.offset_bottom = roundi(56.0 * ui_k + _bar_h)
	_room_pill.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_room_pill.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_room_pill.add_theme_font_size_override("font_size", roundi(20.0 * ui_k))
	_room_pill.add_theme_color_override("font_color", Color("fff6e0"))
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.11, 0.09, 0.07, 0.85)
	psb.border_color = Color("e6b422")
	psb.set_border_width_all(maxi(1, roundi(2.0 * ui_k)))
	psb.set_corner_radius_all(maxi(4, roundi(8.0 * ui_k)))
	psb.content_margin_left = roundi(12.0 * ui_k)
	psb.content_margin_right = roundi(12.0 * ui_k)
	_room_pill.add_theme_stylebox_override("normal", psb)
	_room_pill.visible = false
	_root_ui.add_child(_room_pill)

	_cap_panel = PanelContainer.new()
	_cap_panel.anchor_left = 0.08 if vertical else 0.14
	_cap_panel.anchor_right = 0.92 if vertical else 0.86
	_cap_panel.anchor_top = 0.80 if vertical else 0.79
	_cap_panel.anchor_bottom = 0.92 if vertical else 0.90
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(0.08, 0.06, 0.05, 0.72)
	csb.border_color = Color(0.95, 0.86, 0.65, 0.45)
	csb.set_border_width_all(maxi(1, roundi(1.5 * ui_k)))
	csb.set_corner_radius_all(maxi(4, roundi(8.0 * ui_k)))
	csb.content_margin_left = roundi(20.0 * ui_k)
	csb.content_margin_right = roundi(20.0 * ui_k)
	csb.content_margin_top = roundi(8.0 * ui_k)
	csb.content_margin_bottom = roundi(8.0 * ui_k)
	_cap_panel.add_theme_stylebox_override("panel", csb)
	_cap_panel.visible = false
	_root_ui.add_child(_cap_panel)

	_cap_label = Label.new()
	_cap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cap_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cap_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if font != null:
		_cap_label.add_theme_font_override("font", font)
	_cap_label.add_theme_font_size_override("font_size", roundi((24.0 if vertical else 32.0) * ui_k))
	_cap_label.add_theme_color_override("font_color", Color("fff6e0"))
	_cap_label.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.03, 0.95))
	_cap_label.add_theme_constant_override("outline_size", roundi(6.0 * ui_k))
	_cap_panel.add_child(_cap_label)

	_card_veil = ColorRect.new()
	_card_veil.color = Color(0.03, 0.04, 0.09, 0.0)
	_card_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_ui.add_child(_card_veil)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", roundi(14.0 * ui_k))
	_root_ui.add_child(vbox)
	_card_box = vbox

	_card_logo = TextureRect.new()
	var tex := load("res://assets/titulo/matritellus.png") as Texture2D
	_card_logo.texture = tex
	_card_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_card_logo.custom_minimum_size = Vector2(0, roundi((135.0 if vertical else 185.0) * ui_k))
	_card_logo.modulate.a = 0.0
	vbox.add_child(_card_logo)

	_card_l1 = Label.new()
	_card_l1.text = "MODO COOPERATIVO · HASTA 4 JUGADORES"
	_card_l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if font != null:
		_card_l1.add_theme_font_override("font", font)
	_card_l1.add_theme_font_size_override("font_size", roundi((26.0 if vertical else 38.0) * ui_k))
	_card_l1.add_theme_color_override("font_color", Color("fff6e0"))
	_card_l1.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_card_l1.add_theme_constant_override("outline_size", roundi(7.0 * ui_k))
	_card_l1.modulate.a = 0.0
	vbox.add_child(_card_l1)

	_card_l2 = Label.new()
	_card_l2.text = "Online por código · LAN · Pantalla dividida · Fuego amigo"
	_card_l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_l2.add_theme_font_size_override("font_size", roundi((18.0 if vertical else 24.0) * ui_k))
	_card_l2.add_theme_color_override("font_color", Color("f4d58d"))
	_card_l2.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_card_l2.add_theme_constant_override("outline_size", roundi(5.0 * ui_k))
	_card_l2.modulate.a = 0.0
	vbox.add_child(_card_l2)

	_card_l3 = Label.new()
	_card_l3.text = "Versión 0.4.0 — Gratis en Windows · SteamOS · Android"
	_card_l3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_l3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_l3.add_theme_font_size_override("font_size", roundi((16.0 if vertical else 22.0) * ui_k))
	_card_l3.add_theme_color_override("font_color", Color("d8e2dc"))
	_card_l3.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_card_l3.add_theme_constant_override("outline_size", roundi(5.0 * ui_k))
	_card_l3.modulate.a = 0.0
	vbox.add_child(_card_l3)

	_flash_rect = ColorRect.new()
	_flash_rect.color = Color(1.0, 0.96, 0.88, 0.0)
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ui.add_child(_flash_rect)

	_bar_top = ColorRect.new()
	_bar_top.color = Color(0.03, 0.025, 0.02, 1.0)
	_bar_top.anchor_left = 0.0; _bar_top.anchor_right = 1.0
	_bar_top.anchor_top = 0.0; _bar_top.anchor_bottom = 0.0
	_bar_top.offset_bottom = _bar_h
	_bar_top.visible = _bar_h > 0.5
	_bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ui.add_child(_bar_top)

	_bar_bot = ColorRect.new()
	_bar_bot.color = Color(0.03, 0.025, 0.02, 1.0)
	_bar_bot.anchor_left = 0.0; _bar_bot.anchor_right = 1.0
	_bar_bot.anchor_top = 1.0; _bar_bot.anchor_bottom = 1.0
	_bar_bot.offset_top = -_bar_h
	_bar_bot.visible = _bar_h > 0.5
	_bar_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ui.add_child(_bar_bot)

	var bbc := BackBufferCopy.new()
	bbc.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_root_ui.add_child(bbc)

	var t_sh := Shader.new()
	t_sh.code = TRANS_SHADER
	_trans_mat = ShaderMaterial.new()
	_trans_mat.shader = t_sh
	_trans_rect = ColorRect.new()
	_trans_rect.material = _trans_mat
	_trans_rect.color = Color.WHITE
	_trans_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_trans_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trans_rect.visible = false
	_root_ui.add_child(_trans_rect)

func _make_nameplate(txt: String, col: Color, y_off: float, x_off := 0.0) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = false
	lbl.pixel_size = 0.0058
	lbl.font_size = 44
	lbl.modulate = Color.WHITE
	lbl.outline_modulate = col
	lbl.outline_size = 11
	lbl.position = Vector3(x_off, y_off, 0.0)
	return lbl

func _make_bubble(txt: String, y_off := 2.90) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.pixel_size = 0.0052
	lbl.font_size = 38
	lbl.modulate = Color("fff6e0")
	lbl.outline_modulate = Color("1f1914")
	lbl.outline_size = 10
	lbl.position = Vector3(0.0, y_off, 0.0)
	return lbl

func _clear_actors() -> void:
	for a in _cast:
		var ch = a.get("chara")
		if ch != null and is_instance_valid(ch):
			ch.knock_clear()
			ch.queue_free()
	_cast.clear()
	for ce in _cars:
		var c = ce.get("car")
		if c != null and is_instance_valid(c):
			c.queue_free()
	_cars.clear()
	for l in _shot_lights:
		if l != null and is_instance_valid(l):
			l.queue_free()
	_shot_lights.clear()
	for fx in _fx_nodes:
		if fx != null and is_instance_valid(fx):
			fx.queue_free()
	_fx_nodes.clear()
	_col_flash_light = null

func _sync_world_fx(dt: float, focus_2d: Vector2, active_cam: Camera3D, allow_rays: bool) -> void:
	if g.sky_fx != null and active_cam != null:
		g.sky_fx.tick(dt, active_cam.global_position, focus_2d)
	if g.lights != null:
		g.lights.tick(dt, focus_2d)
	if g.luz_fx == null or g.luz_fx.rays == null:
		return
	var s := 0.0
	if allow_rays and active_cam != null and g.luz_fx.level >= 2 and g.luz_fx._ray_strength > 0.005 and g.sun != null:
		var to_sun: Vector3 = g.sun.global_basis.z
		var facing := (-active_cam.global_basis.z).dot(to_sun)
		var far := active_cam.global_position + to_sun * 1000.0
		if facing > 0.0 and not active_cam.is_position_behind(far):
			var uv := active_cam.unproject_position(far) / Vector2(maxf(1.0, float(target_size.x)), maxf(1.0, float(target_size.y)))
			var off := maxf(maxf(-uv.x, uv.x - 1.0), maxf(-uv.y, uv.y - 1.0))
			s = g.luz_fx._ray_strength * smoothstep(0.0, 0.45, facing) * (1.0 - smoothstep(0.0, 0.6, off))
			g.luz_fx._rmat.set_shader_parameter("sun_uv", uv)
	g.luz_fx.rays.visible = s > 0.003
	if g.luz_fx.rays.visible and active_cam != null:
		g.luz_fx.rays.global_position = active_cam.global_position
		g.luz_fx._rmat.set_shader_parameter("strength", s)
		g.luz_fx._rmat.set_shader_parameter("ray_col", Vector3(g.luz_fx._ray_col.r, g.luz_fx._ray_col.g, g.luz_fx._ray_col.b))

func _add_omni(pos_3d: Vector3, col: Color, energy: float, rng: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos_3d
	l.light_color = col
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.25
	l.shadow_enabled = false
	_actor_root.add_child(l)
	_shot_lights.append(l)
	return l

func _make_emissive_box(sz: Vector3, col: Color, mult: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = mult
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _spawn_impact_burst(pos_3d: Vector3, dir_3d: Vector3, strength := 1.0) -> void:
	var sp := GPUParticles3D.new()
	sp.position = pos_3d
	sp.one_shot = true
	sp.explosiveness = 0.94
	sp.amount = roundi(32.0 * strength)
	sp.lifetime = 0.55
	var mat := ParticleProcessMaterial.new()
	mat.direction = dir_3d.normalized() if dir_3d.length() > 0.01 else Vector3(0.0, 1.0, 0.0)
	mat.spread = 58.0
	mat.initial_velocity_min = 4.5 * strength
	mat.initial_velocity_max = 10.5 * strength
	mat.gravity = Vector3(0.0, -14.0, 0.0)
	mat.scale_min = 0.85
	mat.scale_max = 1.65
	mat.color = Color(1.0, 0.78, 0.28, 1.0)
	sp.process_material = mat
	var bm := BoxMesh.new()
	bm.size = Vector3(0.06, 0.06, 0.14)
	sp.draw_pass_1 = bm
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(1.0, 0.88, 0.36)
	smat.emission_enabled = true
	smat.emission = Color(1.0, 0.65, 0.14)
	smat.emission_energy_multiplier = 3.4
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sp.material_override = smat
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_actor_root.add_child(sp)
	sp.emitting = true
	_fx_nodes.append(sp)

	var dp := GPUParticles3D.new()
	dp.position = pos_3d - Vector3(0.0, 0.25, 0.0)
	dp.one_shot = true
	dp.explosiveness = 0.90
	dp.amount = roundi(14.0 * strength)
	dp.lifetime = 0.60
	var dmat := ParticleProcessMaterial.new()
	dmat.direction = Vector3(0.0, 0.65, 0.0) + dir_3d.normalized() * 0.45
	dmat.spread = 65.0
	dmat.initial_velocity_min = 2.0 * strength
	dmat.initial_velocity_max = 4.6 * strength
	dmat.gravity = Vector3(0.0, -3.0, 0.0)
	dmat.scale_min = 0.65
	dmat.scale_max = 1.35
	dmat.color = Color(0.92, 0.84, 0.72, 0.42)
	dp.process_material = dmat
	var dbm := BoxMesh.new()
	dbm.size = Vector3(0.14, 0.14, 0.14)
	dp.draw_pass_1 = dbm
	var dsmat := StandardMaterial3D.new()
	dsmat.albedo_color = Color(0.90, 0.82, 0.68, 0.38)
	dsmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dsmat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	dp.material_override = dsmat
	dp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_actor_root.add_child(dp)
	dp.emitting = true
	_fx_nodes.append(dp)

func _spawn_ambient_motes(center_2d: Vector2, spread := 14.0, col := Color(1.0, 0.86, 0.52, 0.75), count := 42) -> void:
	var mp := GPUParticles3D.new()
	mp.position = MapData.at(center_2d, 2.2)
	mp.amount = count
	mp.lifetime = 3.2
	mp.preprocess = 1.8
	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents = Vector3(spread, 2.4, spread)
	mat.direction = Vector3(0.15, 0.35, 0.1)
	mat.spread = 180.0
	mat.initial_velocity_min = 0.25
	mat.initial_velocity_max = 0.75
	mat.gravity = Vector3(0.0, 0.08, 0.0)
	mat.scale_min = 0.6
	mat.scale_max = 1.3
	mat.color = col
	mp.process_material = mat
	var bm := BoxMesh.new()
	bm.size = Vector3(0.06, 0.06, 0.06)
	mp.draw_pass_1 = bm
	var mmat := StandardMaterial3D.new()
	mmat.albedo_color = col
	mmat.emission_enabled = true
	mmat.emission = Color(col.r, col.g, col.b)
	mmat.emission_energy_multiplier = 2.6
	mmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mp.material_override = mmat
	mp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_actor_root.add_child(mp)
	mp.emitting = true
	_fx_nodes.append(mp)

func _start_transition(prev_id: int, next_id: int, prev_img: Image) -> void:
	if _trans_mat == null or _trans_rect == null or prev_img == null:
		return
	if _trans_tex == null:
		_trans_tex = ImageTexture.create_from_image(prev_img)
	else:
		_trans_tex.update(prev_img)
	_trans_mat.set_shader_parameter("u_prev_tex", _trans_tex)
	var mode := 0
	var dur := 0.34
	if prev_id == 2 and next_id == 3:
		mode = 1
		dur = 0.30
	elif next_id in [5, 7]:
		mode = 3 if next_id == 7 else 2
		dur = 0.32
	elif next_id in [8, 9]:
		mode = 4
		dur = 0.40
	elif next_id in [10, 11]:
		mode = 5
		dur = 0.52 if next_id == 11 else 0.40
	_trans_mat.set_shader_parameter("u_mode", mode)
	_trans_mat.set_shader_parameter("u_prog", 0.0)
	_trans_dur = dur
	_trans_t = 0.0
	_trans_rect.visible = true

func _spawn_player(idx: int, pos: Vector2, heading: float, bubble_txt := "") -> Dictionary:
	var cd: Dictionary = CAST_DEF[idx]
	var lk: Dictionary = Creator.look(Creator.clean(cd["sel"]))
	var ch = Chara.new()
	ch.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_actor_root.add_child(ch)
	ch.setup(lk)
	ch.collision_layer = 0
	ch.collision_mask = 0
	ch.p = pos
	ch.h = heading
	ch.sync()

	var lbl := _make_nameplate(String(cd["name"]), cd["col"], 2.38)
	ch.add_child(lbl)
	var bbl: Label3D = null
	if bubble_txt != "":
		bbl = _make_bubble(bubble_txt, 2.86)
		ch.add_child(bbl)

	var d := {
		"idx": idx,
		"name": String(cd["name"]),
		"col": cd["col"],
		"look": lk,
		"chara": ch,
		"label": lbl,
		"bubble": bbl,
	}
	_cast.append(d)
	return d

func _spawn_car(kind: String, paint: int, pos: Vector2, heading: float, driver_idx: int, pax_idx := -1, opts: Dictionary = {}) -> Dictionary:
	var c = CarS.new()
	c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_actor_root.add_child(c)
	c.setup(kind, paint, pos, heading)
	c.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	c.freeze = true
	c.set_physics_process(false)
	c.collision_layer = 0
	c.collision_mask = 0
	c.place(pos, heading)

	if driver_idx >= 0:
		var dlk: Dictionary = Creator.look(Creator.clean(CAST_DEF[driver_idx]["sel"]))
		c.seat(dlk, 0)
	elif kind in ["pitufo", "tricornio"]:
		c.seat(g.officer_look(kind), 0)

	if pax_idx >= 0:
		var plk: Dictionary = Creator.look(Creator.clean(CAST_DEF[pax_idx]["sel"]))
		c.seat(plk, 1)

	# Re-parent wheels to inner pivot so kinematic wheel spin stays smooth
	var wheel_nodes: Array = []
	var wheel_rads: Array = []
	for w in c.wheels:
		var rad: float = maxf(0.2, float(w.wheel_radius))
		var spin_hub := Node3D.new()
		spin_hub.position = Vector3(w.position.x, CarS.GROUND + rad, w.position.z)
		c.inner.add_child(spin_hub)
		for wch in w.get_children():
			w.remove_child(wch)
			wch.position = Vector3.ZERO
			spin_hub.add_child(wch)
		wheel_nodes.append(spin_hub)
		wheel_rads.append(rad)
		w.queue_free()
	c.wheels.clear()

	var car_len: float = float(c.spec.get("len", 3.8))
	var car_wid: float = float(c.spec.get("wid", 1.7))
	if bool(opts.get("lights", false)):
		c.set_lights(true, true)
		var spot := SpotLight3D.new()
		spot.position = Vector3(0.0, 0.68, car_len * 0.48)
		spot.basis = Basis.looking_at(Vector3(0.0, -0.15, 1.0).normalized(), Vector3.UP)
		spot.spot_range = 26.0
		spot.spot_angle = 36.0
		spot.spot_attenuation = 1.15
		spot.light_energy = 6.2
		spot.light_color = Color(1.0, 0.94, 0.78)
		spot.shadow_enabled = false
		c.add_child(spot)
		var tail := OmniLight3D.new()
		tail.position = Vector3(0.0, 0.62, -car_len * 0.50)
		tail.light_color = Color(1.0, 0.14, 0.10)
		tail.light_energy = 1.9
		tail.omni_range = 4.4
		tail.shadow_enabled = false
		c.add_child(tail)

	var exhaust_l: OmniLight3D = null
	if bool(opts.get("boost", false)):
		c.boosting = true
		if c.flame == null:
			c.flame = c._emitter(Vector3(0, float(c.spec["wheel"]) * 0.85, -car_len / 2.0 - 0.1), Vector3(0, 0.1, -1), Color(1.0, 0.55, 0.12, 0.95), 34, 0.28, 6.2, 0.46, 1.0)
		c.flame.emitting = true
		var sparks := c._emitter(Vector3(0, float(c.spec["wheel"]) * 0.82, -car_len / 2.0 - 0.15), Vector3(0, 0.22, -1), Color(1.0, 0.86, 0.34, 0.95), 26, 0.36, 9.0, 0.14, 0.4)
		sparks.emitting = true
		exhaust_l = OmniLight3D.new()
		exhaust_l.position = Vector3(0.0, 0.42, -car_len * 0.56)
		exhaust_l.light_color = Color(1.0, 0.52, 0.14)
		exhaust_l.light_energy = 3.4
		exhaust_l.omni_range = 5.5
		exhaust_l.shadow_enabled = false
		c.add_child(exhaust_l)

	var siren_b: OmniLight3D = null
	var siren_r: OmniLight3D = null
	var siren_bm: MeshInstance3D = null
	var siren_rm: MeshInstance3D = null
	if bool(opts.get("siren", false)):
		siren_bm = _make_emissive_box(Vector3(0.24, 0.11, 0.18), Color(0.18, 0.56, 1.0), 4.5)
		siren_bm.position = Vector3(-car_wid * 0.16, 1.56, 0.05)
		c.add_child(siren_bm)
		siren_rm = _make_emissive_box(Vector3(0.24, 0.11, 0.18), Color(1.0, 0.22, 0.16), 4.5)
		siren_rm.position = Vector3(car_wid * 0.16, 1.56, 0.05)
		c.add_child(siren_rm)
		siren_b = OmniLight3D.new()
		siren_b.position = Vector3(-car_wid * 0.18, 1.72, 0.05)
		siren_b.light_color = Color(0.18, 0.55, 1.0)
		siren_b.light_energy = 7.5
		siren_b.omni_range = 10.5
		siren_b.shadow_enabled = false
		c.add_child(siren_b)
		siren_r = OmniLight3D.new()
		siren_r.position = Vector3(car_wid * 0.18, 1.72, 0.05)
		siren_r.light_color = Color(1.0, 0.22, 0.16)
		siren_r.light_energy = 0.2
		siren_r.omni_range = 10.5
		siren_r.shadow_enabled = false
		c.add_child(siren_r)

	if bool(opts.get("smoke", false)):
		var sm := c._emitter(Vector3(0, 0.18, -car_len * 0.36), Vector3(0, 0.25, -1), Color(0.88, 0.84, 0.76, 0.74), 30, 0.45, 3.4, 0.56, 1.4)
		sm.emitting = true

	var ny: float = 3.65 if kind in ["yondir", "tractor"] else 2.40
	var lbls: Array = []
	if driver_idx >= 0 and pax_idx >= 0:
		var dd: Dictionary = CAST_DEF[driver_idx]
		var pd: Dictionary = CAST_DEF[pax_idx]
		var l0 := _make_nameplate(String(dd["name"]), dd["col"], ny, -0.55)
		var l1 := _make_nameplate(String(pd["name"]), pd["col"], ny, 0.55)
		c.add_child(l0); c.add_child(l1)
		lbls.append(l0); lbls.append(l1)
	elif driver_idx >= 0:
		var dd2: Dictionary = CAST_DEF[driver_idx]
		var l0b := _make_nameplate(String(dd2["name"]), dd2["col"], ny, 0.0)
		c.add_child(l0b)
		lbls.append(l0b)

	var bbl_txt: String = String(opts.get("bubble", ""))
	if bbl_txt != "":
		var cb := _make_bubble(bbl_txt, ny + 0.52)
		c.add_child(cb)

	var d := {
		"car": c, "wheels": wheel_nodes, "rads": wheel_rads, "prev_pos": pos,
		"exhaust_l": exhaust_l, "siren_b": siren_b, "siren_r": siren_r,
		"siren_bm": siren_bm, "siren_rm": siren_rm,
	}
	_cars.append(d)
	return d

func _move_car(entry: Dictionary, pos: Vector2, heading: float, dt: float) -> void:
	var c = entry["car"]
	if c == null or not is_instance_valid(c):
		return
	var dist: float = (entry["prev_pos"] as Vector2).distance_to(pos)
	entry["prev_pos"] = pos
	var up := MapData.normal(pos)
	var fwd := Vector3(sin(heading), 0.0, cos(heading))
	fwd = (fwd - up * fwd.dot(up)).normalized()
	c.global_transform = Transform3D(Basis(up.cross(fwd), up, fwd), MapData.at(pos, 0.12))
	c.p = pos
	c.h = heading
	var wheels: Array = entry["wheels"]
	var rads: Array = entry["rads"]
	for i in range(wheels.size()):
		var w: Node3D = wheels[i]
		var rad: float = float(rads[i])
		if dist > 0.0001:
			w.rotate_x(dist / maxf(0.2, rad))
	var spd := dist / maxf(0.001, dt)
	c.vel = Vector2(sin(heading), cos(heading)) * spd

func _set_split_mode(mode: int, banner_txt := "") -> void:
	# mode: 0 = full single cam, 2 = 2P split, 4 = 4P split
	_split_root.visible = mode > 0
	_split_2_root.visible = mode == 2
	_split_4_root.visible = mode == 4
	_split_banner.visible = mode > 0 and banner_txt != ""
	_split_banner.text = banner_txt
	if _bar_top != null:
		_bar_top.visible = (mode == 0 and _bar_h > 0.5)
	if _bar_bot != null:
		_bar_bot.visible = (mode == 0 and _bar_h > 0.5)
	for s2 in _split_2_vps:
		var vp2: SubViewport = s2["vp"]
		vp2.render_target_update_mode = SubViewport.UPDATE_ALWAYS if mode == 2 else SubViewport.UPDATE_DISABLED
	for s4 in _split_4_vps:
		var vp4: SubViewport = s4["vp"]
		vp4.render_target_update_mode = SubViewport.UPDATE_ALWAYS if mode == 4 else SubViewport.UPDATE_DISABLED

func _set_caption(txt: String) -> void:
	_cap_panel.visible = txt != ""
	_cap_label.text = txt

func _aim_cam(c: Camera3D, from: Vector3, at: Vector3, roll_deg := 0.0, fov_val := 50.0) -> void:
	c.position = from
	c.look_at(at, Vector3.UP)
	if absf(roll_deg) > 0.01:
		c.rotate_object_local(Vector3.FORWARD, deg_to_rad(roll_deg))
	c.fov = fov_val + (8.0 if vertical else 0.0)

func _plaza():
	return g.world.get("plaza") if g.world != null else null

func _spot(u: float, n: float) -> Vector2:
	var pz = _plaza()
	return pz.spot(u, n) if pz != null else Vector2(0.0, 20.0)

func _door() -> Vector2:
	var pz = _plaza()
	return pz.hall_door if pz != null else Vector2(0.0, 0.0)

func _water() -> Vector2:
	var pz = _plaza()
	return pz.water if pz != null else Vector2(0.0, 50.0)

func _stage_shot(id: int) -> void:
	_cur_shot = id
	_shot_t = 0.0
	_clear_actors()
	_room_pill.visible = false
	_room_pill.modulate.a = 1.0
	_cap_panel.modulate.a = 1.0
	_cap_panel.scale = Vector2.ONE
	_split_banner.modulate.a = 1.0
	_split_banner.scale = Vector2.ONE
	_flash_rect.color.a = 0.0
	_card_veil.color.a = 0.0
	_card_logo.modulate.a = 0.0
	_card_logo.scale = Vector2.ONE
	_card_l1.modulate.a = 0.0
	_card_l2.modulate.a = 0.0
	_card_l3.modulate.a = 0.0
	_s8_hit_done = false
	_s8_stop = 0.0
	_s9_hit_done = false
	_hit_chroma = 0.0
	_hit_flash = 0.0
	_fx_vig = 0.24
	_fx_speed = 0.0
	_fx_halo = 0.0

	var sh: Dictionary = SHOTS[id - 1]
	var hr: float = float(sh["hour"])
	g.set_time(hr)
	if g.sky_fx != null:
		g.sky_fx.moon_fixed = Vector3(-0.79, 0.28, -0.54)
	var night_k: float = clampf((hr - 19.2) / 2.2, 0.0, 1.0)
	_boost_env_look(night_k)
	if g.lights != null:
		g.lights._t = 0.0

	var focus_2d := _spot(0.0, 12.0)

	if id == 1:
		_set_split_mode(0)
		_set_caption("En Madridejos se vive mu tranquilo…")
		var s := _sample(_real_pts, _real_cum, 46.0)
		var dir: Vector2 = s["dir"]
		_spawn_player(0, s["pos"], atan2(dir.x, dir.y))
		focus_2d = s["pos"]
		_spawn_ambient_motes(focus_2d, 12.0, Color(1.0, 0.88, 0.56, 0.72), 34)
		_fx_vig = 0.22
	elif id == 2:
		_set_split_mode(0)
		_set_caption("En Madridejos se vive mu tranquilo…")
		var s0 := _sample(_const_pts, _const_cum, 290.0, 2.4)
		var dir0: Vector2 = s0["dir"]
		_spawn_player(0, s0["pos"], atan2(dir0.x, dir0.y))
		var sc0 := _sample(_const_pts, _const_cum, 250.0, 1.5)
		_spawn_car("panda", 0xe6c229, sc0["pos"], atan2(sc0["dir"].x, sc0["dir"].y), 1, -1, {"lights": true, "smoke": true})
		focus_2d = s0["pos"]
		_spawn_ambient_motes(focus_2d, 13.0, Color(1.0, 0.84, 0.48, 0.65), 28)
		_fx_vig = 0.28
		_fx_speed = 0.14
	elif id == 3:
		_set_split_mode(0)
		_set_caption("…hasta que llegan los colegas.")
		var s_hit := _sample(_const_pts, _const_cum, 306.0, 2.0)
		var dir_h: Vector2 = s_hit["dir"]
		var lom := _spawn_player(0, s_hit["pos"], atan2(dir_h.x, dir_h.y))
		var ch = lom["chara"]
		ch.knock_launch(dir_h * 11.0 + Vector2(-dir_h.y, dir_h.x) * 1.4, 6.2, 11.5)
		var sc_h := _sample(_const_pts, _const_cum, 303.0, 1.8)
		_spawn_car("panda", 0xe6c229, sc_h["pos"], atan2(dir_h.x, dir_h.y), 1, -1, {"lights": true, "smoke": true, "boost": true, "bubble": "¡Perdón, perdón!"})
		focus_2d = s_hit["pos"]
		var hit3 := MapData.at(s_hit["pos"], 1.0)
		_spawn_impact_burst(hit3, Vector3(dir_h.x, 0.45, dir_h.y), 1.35)
		_col_flash_light = _add_omni(hit3 + Vector3(0.0, 0.7, 0.0), Color(1.0, 0.82, 0.42), 8.5, 11.0)
		_hit_chroma = 1.0
		_hit_flash = 0.72
		_fx_vig = 0.32
		_fx_speed = 0.42
	elif id == 4:
		_set_split_mode(0)
		_set_caption("Multijugador cooperativo · Hasta 4 jugadores")
		_room_pill.visible = true
		var fc := _spot(-1.0, 14.0)
		var to_door := (_door() - fc).normalized()
		var side := Vector2(-to_door.y, to_door.x)
		var base_h := atan2(to_door.x, to_door.y)
		_spawn_player(0, fc - side * 2.2, base_h)
		_spawn_player(1, fc - side * 0.75 + to_door * 0.4, base_h, "¡Ya semos cuatro!")
		_spawn_player(2, fc + side * 0.75 + to_door * 0.4, base_h)
		_spawn_player(3, fc + side * 2.2, base_h)
		focus_2d = fc
		_add_omni(MapData.at(fc + to_door * 4.5, 4.2), Color(1.0, 0.88, 0.66), 2.1, 16.0)
		_add_omni(MapData.at(fc - to_door * 4.8, 4.4), Color(1.0, 0.72, 0.36), 2.2, 16.0)
		_spawn_ambient_motes(fc, 11.0, Color(1.0, 0.88, 0.56, 0.80), 40)
		_fx_vig = 0.20
	elif id == 5:
		_set_split_mode(0)
		_set_caption("Conduce juntos o cada uno a lo suyo")
		_room_pill.visible = true
		var t0 := _sample(_tinf_pts, _tinf_cum, 70.0, -1.5)
		var d0: Vector2 = t0["dir"]
		_spawn_car("julietta", 0xd42027, t0["pos"], atan2(d0.x, d0.y), 1, 0, {"lights": true, "boost": true, "bubble": "¡Sube al coche!"})
		var t1 := _sample(_tinf_pts, _tinf_cum, 54.0, 1.5)
		_spawn_car("cuatrolatas", 0xe8a818, t1["pos"], atan2(t1["dir"].x, t1["dir"].y), 2, -1, {"lights": true})
		var t2 := _sample(_tinf_pts, _tinf_cum, 42.0, -1.6)
		_spawn_car("z15", 0xf2c81e, t2["pos"], atan2(t2["dir"].x, t2["dir"].y), 3, -1, {"lights": true})
		focus_2d = t0["pos"]
		_fx_vig = 0.25
		_fx_speed = 0.36
	elif id == 6:
		_set_split_mode(0)
		_set_caption("Ajedrez 1v1, carreras, trabajos y más")
		var brd := _spot(-17.0, 9.6)
		_spawn_player(0, brd + Vector2(-1.4, -2.5), 0.15, "¡Echamos un ajedrez!")
		_spawn_player(2, brd + Vector2(-1.4, 2.5), PI - 0.15)
		_spawn_player(1, brd + Vector2(3.6, -0.6), -1.2)
		_spawn_player(3, brd + Vector2(3.6, 1.3), -1.8)
		focus_2d = brd
		_add_omni(MapData.at(brd, 4.2), Color(1.0, 0.85, 0.56), 2.4, 13.0)
		_add_omni(MapData.at(brd + Vector2(4.0, 2.0), 3.6), Color(0.72, 0.86, 1.0), 1.6, 14.0)
		_spawn_ambient_motes(brd, 8.5, Color(1.0, 0.90, 0.62, 0.72), 30)
		_fx_vig = 0.26
	elif id == 7:
		_set_split_mode(0)
		_set_caption("Online por código · LAN · Cross-play")
		var cols := [0x6fb7e6, 0xe6c229, 0x3b5fa8, 0xef7f1a]
		var lanes := [-2.4, -0.8, 0.8, 2.4]
		var starts := [95.0, 97.5, 92.0, 89.5]
		for i in range(4):
			var rs := _sample(_xandro_pts, _xandro_cum, starts[i], lanes[i])
			var d: Vector2 = rs["dir"]
			_spawn_car("panda", cols[i], rs["pos"], atan2(d.x, d.y), i, -1, {"lights": true, "boost": i < 2, "smoke": true})
			if i == 0:
				focus_2d = rs["pos"]
		_fx_vig = 0.34
		_fx_speed = 0.48
	elif id == 8:
		_set_split_mode(2, "FUEGO AMIGO · PANTALLA DIVIDIDA")
		_set_caption("")
		var c8 := _spot(0.0, 12.0)
		var ns := (_water() - _door()).normalized()
		var fwd := Vector2(-ns.y, ns.x)
		var h8 := atan2(fwd.x, fwd.y)
		_spawn_player(0, c8 - fwd * 3.0, h8)
		_spawn_player(1, c8 + fwd * 1.1, h8)
		focus_2d = c8
		_add_omni(MapData.at(c8, 4.6), Color(1.0, 0.86, 0.58), 2.0, 16.0)
		_fx_vig = 0.14
	elif id == 9:
		_set_split_mode(4, "HASTA 4 JUGADORES EN LOCAL Y ONLINE")
		_set_caption("")
		_s9_manolo = {}
		_s9_chiqui = {}
		# J1: Tractor Yondir on Zaragoza pursued by Pitufo with flashing siren
		var z1 := _sample(_zara_pts, _zara_cum, 100.0, -1.2)
		_spawn_car("yondir", 0x2f8a3a, z1["pos"], atan2(z1["dir"].x, z1["dir"].y), 0, -1, {"lights": true, "smoke": true})
		var zc := _sample(_zara_pts, _zara_cum, 87.0, -1.0)
		_spawn_car("pitufo", 0x2456b8, zc["pos"], atan2(zc["dir"].x, zc["dir"].y), -1, -1, {"lights": true, "siren": true})
		# J2: Manolo in the open Plaza launched & dazed
		var pz2 := _spot(4.0, 13.0)
		_s9_manolo = _spawn_player(1, pz2, 0.8)
		_s9_manolo["chara"].knock_launch(Vector2(-2.2, 1.2), 5.4, 9.5)
		_spawn_impact_burst(MapData.at(pz2, 0.9), Vector3(-0.6, 0.8, 0.4), 0.9)
		# J3: Pili drifting Renol 4L on Constitución
		var c3 := _sample(_const_pts, _const_cum, 160.0, 0.5)
		_spawn_car("cuatrolatas", 0xc82220, c3["pos"], atan2(c3["dir"].x, c3["dir"].y), 2, -1, {"lights": true, "smoke": true, "boost": true})
		# J4: Chiqui bat combo in open Plaza
		var pz4 := _spot(-6.0, 12.0)
		_s9_chiqui = _spawn_player(3, pz4, 2.2)
		focus_2d = z1["pos"]
		_add_omni(MapData.at(_spot(-1.0, 12.5), 4.8), Color(1.0, 0.86, 0.58), 2.3, 20.0)
		_fx_vig = 0.12
	elif id == 10:
		_set_split_mode(0)
		_set_caption("")
		var p10 := _spot(-1.5, 11.5)
		var f10 := (_door() - _water()).normalized()
		var l10 := _spawn_player(0, p10, atan2(f10.x, f10.y) - 0.35, "¡Ay va, so bruto!")
		l10["chara"].rub_t = 4.0
		var cp10 := _spot(7.0, 13.5)
		_spawn_car("cuatrolatas", 0xe8a818, cp10, atan2(p10.x - cp10.x, p10.y - cp10.y), 1, -1, {"lights": true})
		focus_2d = p10
		_add_omni(MapData.at(p10 - f10 * 3.2, 4.2), Color(1.0, 0.84, 0.52), 2.2, 15.0)
		_add_omni(MapData.at(p10 + f10 * 3.5, 3.4), Color(0.66, 0.82, 1.0), 1.4, 14.0)
		_spawn_ambient_motes(p10, 10.0, Color(1.0, 0.88, 0.54, 0.72), 34)
		_fx_vig = 0.28
	elif id == 11:
		_set_split_mode(0)
		_set_caption("")
		var ctr := _spot(0.0, 11.5)
		var f11 := (_water() - _door()).normalized()
		var s11 := Vector2(-f11.y, f11.x)
		var bh := atan2(f11.x, f11.y)
		for i in range(4):
			var off_x: float = (-2.7 + i * 1.8)
			_spawn_player(i, ctr + s11 * off_x, bh)
		_spawn_car("panda", 0xe6c229, ctr - s11 * 6.0 - f11 * 3.0, bh - 0.35, -1, -1, {"lights": true})
		_spawn_car("cuatrolatas", 0xc82220, ctr - s11 * 3.4 - f11 * 4.0, bh - 0.15, -1, -1, {"lights": true})
		_spawn_car("julietta", 0xd42027, ctr + s11 * 3.6 - f11 * 4.0, bh + 0.18, -1, -1, {"lights": true})
		_spawn_car("yondir", 0x2f8a3a, ctr + s11 * 6.4 - f11 * 2.8, bh + 0.40, -1, -1, {"lights": true})
		focus_2d = ctr
		_add_omni(MapData.at(ctr + f11 * 3.2, 4.4), Color(1.0, 0.86, 0.56), 2.4, 18.0)
		_add_omni(MapData.at(_door() - s11 * 5.0, 4.8), Color(1.0, 0.74, 0.36), 4.2, 22.0)
		_add_omni(MapData.at(_door() + s11 * 5.0, 4.8), Color(1.0, 0.74, 0.36), 4.2, 22.0)
		_spawn_ambient_motes(ctr, 14.0, Color(1.0, 0.86, 0.52, 0.85), 52)
		_fx_vig = 0.30

	_sync_world_fx(0.0, focus_2d, _cam, id < 8 or id >= 10)

func _step_shot(t_global: float, dt: float) -> void:
	_shot_t += dt
	_global_t = t_global
	var sh: Dictionary = SHOTS[_cur_shot - 1]
	var dur: float = maxf(0.01, float(sh["t1"]) - float(sh["t0"]))
	var k := clampf(_shot_t / dur, 0.0, 1.0)
	var ek := _ease(k)
	var focus_2d := _spot(0.0, 12.0)

	_hit_chroma = maxf(0.0, _hit_chroma - dt * 2.2)
	_hit_flash = maxf(0.0, _hit_flash - dt * 2.6)
	if _col_flash_light != null and is_instance_valid(_col_flash_light):
		_col_flash_light.light_energy = maxf(0.0, _col_flash_light.light_energy - dt * 18.0)

	if _cur_shot == 1:
		var d: float = lerpf(46.0, 56.5, k)
		var s := _sample(_real_pts, _real_cum, d)
		var dir: Vector2 = s["dir"]
		var ch = _cast[0]["chara"]
		ch.p = s["pos"]
		ch.h = atan2(dir.x, dir.y)
		ch.walk(dir, 2.3)
		ch.sync()
		ch.anim(true, dt, 2.3)
		var side := Vector2(-dir.y, dir.x)
		var cam_p := MapData.at(s["pos"] - dir * lerpf(6.5, 4.4, ek) + side * 1.6, lerpf(3.2, 2.0, ek))
		var look_at := MapData.at(s["pos"] + dir * 2.5, 1.35)
		_aim_cam(_cam, cam_p, look_at, -1.5, lerpf(52.0, 44.0, ek))
		focus_2d = s["pos"]

	elif _cur_shot == 2:
		var d_p: float = lerpf(290.0, 298.5, k)
		var s0 := _sample(_const_pts, _const_cum, d_p, 2.4)
		var ch = _cast[0]["chara"]
		ch.p = s0["pos"]
		ch.h = atan2(s0["dir"].x, s0["dir"].y)
		ch.sync()
		ch.anim(true, dt, 2.4)
		var d_c: float = lerpf(268.0, 297.5, _ease(k))
		var sc := _sample(_const_pts, _const_cum, d_c, 1.9)
		_move_car(_cars[0], sc["pos"], atan2(sc["dir"].x, sc["dir"].y), dt)
		var side := Vector2(-sc["dir"].y, sc["dir"].x)
		var cam_p := MapData.at(s0["pos"] + s0["dir"] * 6.2 - side * 2.8, 0.95)
		var look_at := MapData.at(s0["pos"].lerp(sc["pos"], 0.45), 1.15)
		_aim_cam(_cam, cam_p, look_at, 2.0, 52.0)
		focus_2d = s0["pos"]

	elif _cur_shot == 3:
		var ch = _cast[0]["chara"]
		if ch.is_knocked():
			ch.knock_tick(dt, g.land_dust)
		var dc: float = lerpf(303.0, 315.5 if vertical else 319.0, _ease(minf(1.0, k * 1.15)))
		var sc := _sample(_const_pts, _const_cum, dc, -0.4)
		var sdir: Vector2 = sc["dir"]
		_move_car(_cars[0], sc["pos"], atan2(sdir.x, sdir.y), dt)
		var side := Vector2(-sdir.y, sdir.x)
		var focus := Vector3((ch.global_position.x + sc["pos"].x) * 0.5, MapData.foot(ch.p) + 1.35, (ch.global_position.z + sc["pos"].y) * 0.5)
		var dist_s: float = 7.5 if vertical else lerpf(8.0, 9.2, ek)
		var dist_f: float = 9.5 if vertical else 2.2
		var cam_p := Vector3(focus.x - side.x * dist_s + sdir.x * dist_f, MapData.foot(ch.p) + lerpf(1.5, 2.2, ek), focus.z - side.y * dist_s + sdir.y * dist_f)
		var shk := maxf(0.0, 1.0 - _shot_t * 2.0) * 0.24
		cam_p += Vector3(sin(_global_t * 58.0), cos(_global_t * 67.0), sin(_global_t * 49.0)) * shk
		_aim_cam(_cam, cam_p, focus, lerpf(-10.5, 2.5, ek), lerpf(64.0, 58.0, ek) if vertical else lerpf(55.0, 48.0, ek))
		_fx_speed = lerpf(0.46, 0.14, ek)
		focus_2d = Vector2(focus.x, focus.z)

	elif _cur_shot == 4:
		var fc := _spot(-1.0, 14.0)
		var to_door := (_door() - fc).normalized()
		var side := Vector2(-to_door.y, to_door.x)
		for i in range(4):
			var ch = _cast[i]["chara"]
			ch.anim(false, dt, 0.0)
		var d4: float = lerpf(11.0, 8.2, ek) if vertical else lerpf(9.5, 6.4, ek)
		var cam_p := MapData.at(fc + to_door * d4 + side * lerpf(2.2, -1.2, ek), lerpf(2.4, 1.8, ek))
		var look_at := MapData.at(fc, 1.35)
		_aim_cam(_cam, cam_p, look_at, 0.0, lerpf(60.0, 55.0, ek) if vertical else lerpf(50.0, 45.0, ek))
		focus_2d = fc

	elif _cur_shot == 5:
		var dc0: float = lerpf(65.0, 132.0, k)
		var s0 := _sample(_tinf_pts, _tinf_cum, dc0, -1.5)
		_move_car(_cars[0], s0["pos"], atan2(s0["dir"].x, s0["dir"].y), dt)
		var s1 := _sample(_tinf_pts, _tinf_cum, dc0 - 15.0, 1.5)
		_move_car(_cars[1], s1["pos"], atan2(s1["dir"].x, s1["dir"].y), dt)
		var s2 := _sample(_tinf_pts, _tinf_cum, dc0 - 26.0, -1.6)
		_move_car(_cars[2], s2["pos"], atan2(s2["dir"].x, s2["dir"].y), dt)
		var side := Vector2(-s0["dir"].y, s0["dir"].x)
		var cam_p := MapData.at(s0["pos"] + s0["dir"] * lerpf(13.0, 7.5, ek) + side * 4.2, lerpf(1.0, 1.5, ek))
		_aim_cam(_cam, cam_p, MapData.at(s0["pos"], 1.05), lerpf(-4.0, 4.0, ek), 50.0)
		focus_2d = s0["pos"]

	elif _cur_shot == 6:
		var brd := _spot(-17.0, 9.6)
		for i in range(4):
			_cast[i]["chara"].anim(false, dt, 0.0)
		var side := Vector2(1.0, 0.4).normalized()
		var cam_p := MapData.at(brd + side * lerpf(10.5, 6.8, ek), lerpf(6.5, 3.4, ek))
		_aim_cam(_cam, cam_p, MapData.at(brd, 0.9), 0.0, 48.0)
		focus_2d = brd

	elif _cur_shot == 7:
		var offsets := [0.0, 2.2, -3.5, -5.8]
		var lanes := [-2.4, -0.8, 0.8, 2.4]
		var lead_d: float = lerpf(85.0, 175.0, k)
		var s_lead := _sample(_xandro_pts, _xandro_cum, lead_d, 0.0)
		for i in range(4):
			var rs := _sample(_xandro_pts, _xandro_cum, lead_d + offsets[i] + sin(_shot_t * 1.8 + i) * 1.1, lanes[i])
			_move_car(_cars[i], rs["pos"], atan2(rs["dir"].x, rs["dir"].y), dt)
		var side := Vector2(-s_lead["dir"].y, s_lead["dir"].x)
		var cam_p := MapData.at(s_lead["pos"] + s_lead["dir"] * lerpf(11.5, 7.6, ek) + side * lerpf(-1.2, 1.2, ek), 1.20)
		_aim_cam(_cam, cam_p, MapData.at(s_lead["pos"] - s_lead["dir"] * 2.0, 1.05), lerpf(-3.0, 3.0, ek), 50.0)
		focus_2d = s_lead["pos"]

	elif _cur_shot == 8:
		var ch1 = _cast[0]["chara"]
		var ch2 = _cast[1]["chara"]
		var c8 := _spot(0.0, 12.0)
		var ns := (_water() - _door()).normalized()
		var fwd := Vector2(-ns.y, ns.x)
		var h8 := atan2(fwd.x, fwd.y)
		var eff_dt := dt
		if _s8_stop > 0.0:
			_s8_stop = maxf(0.0, _s8_stop - dt)
			eff_dt = 0.0
		if _shot_t < 1.85:
			var run1: float = lerpf(-3.2, 0.0, _shot_t / 1.85)
			ch1.p = c8 + fwd * run1
			ch1.h = h8
			ch1.sync()
			ch1.anim(true, eff_dt, 7.0)
			var run2: float = lerpf(1.0, 1.5, _shot_t / 1.85)
			ch2.p = c8 + fwd * run2
			ch2.h = h8
			ch2.sync()
			ch2.anim(true, eff_dt, 5.2)
		elif not _s8_hit_done:
			_s8_hit_done = true
			_s8_stop = 0.075
			ch1.swing_bat()
			ch2.knock_launch(fwd * 4.5 + ns * 0.6, 4.2, 7.5)
			var hp := Vector3(ch2.global_position.x, MapData.foot(ch2.p) + 1.15, ch2.global_position.z)
			_spawn_impact_burst(hp, Vector3(fwd.x, 0.4, fwd.y), 1.15)
			_col_flash_light = _add_omni(hp + Vector3(0.0, 0.5, 0.0), Color(1.0, 0.85, 0.45), 7.2, 9.0)
			_hit_chroma = 0.90
			_hit_flash = 0.52
		else:
			ch1.anim(false, eff_dt, 0.0)
			if ch2.is_knocked():
				ch2.knock_tick(eff_dt, g.land_dust)
			else:
				ch2.anim(false, eff_dt, 0.0)

		var cam1: Camera3D = _split_2_vps[0]["cam"]
		var cam2: Camera3D = _split_2_vps[1]["cam"]
		_aim_cam(cam1, MapData.at(ch1.p - fwd * 3.8 - ns * 1.4, 1.9), MapData.at(ch2.p, 1.2), 0.0, 52.0)
		var shk8 := maxf(0.0, 1.0 - maxf(0.0, _shot_t - 1.85) * 2.4) * (0.22 if _shot_t >= 1.85 else 0.0)
		var sh_off8 := Vector3(sin(_global_t * 64.0), cos(_global_t * 71.0), sin(_global_t * 53.0)) * shk8
		_aim_cam(cam2, Vector3(ch2.global_position.x + fwd.x * 3.2 - ns.x * 2.2, MapData.foot(ch2.p) + 1.5, ch2.global_position.z + fwd.y * 3.2 - ns.y * 2.2) + sh_off8, Vector3(ch2.global_position.x, MapData.foot(ch2.p) + 1.1, ch2.global_position.z), -4.0, 54.0)
		focus_2d = c8

	elif _cur_shot == 9:
		# J1: Yondir + Pitufo on Zaragoza
		var dz: float = lerpf(100.0, 185.0, k)
		var sz1 := _sample(_zara_pts, _zara_cum, dz, -1.2)
		_move_car(_cars[0], sz1["pos"], atan2(sz1["dir"].x, sz1["dir"].y), dt)
		var szc := _sample(_zara_pts, _zara_cum, dz - 13.5, -1.0)
		_move_car(_cars[1], szc["pos"], atan2(szc["dir"].x, szc["dir"].y), dt)
		var cam_q1: Camera3D = _split_4_vps[0]["cam"]
		_aim_cam(cam_q1, MapData.at(sz1["pos"] - sz1["dir"] * 15.5 + Vector2(-sz1["dir"].y, sz1["dir"].x) * 1.8, 2.7), MapData.at(sz1["pos"], 1.5), 0.0, 52.0)

		# J2: Manolo knocked down in open Plaza
		var m2 = _s9_manolo["chara"]
		if m2.is_knocked():
			m2.knock_tick(dt, g.land_dust)
		else:
			if _shot_t > 2.2 and not _s9_hit_done:
				_s9_hit_done = true
				m2.knock_launch(Vector2(-2.2, 1.2), 4.6, 8.5)
				_spawn_impact_burst(Vector3(m2.global_position.x, MapData.foot(m2.p) + 0.9, m2.global_position.z), Vector3(-0.7, 0.7, 0.4), 0.85)
			m2.anim(false, dt, 0.0)
		var cam_q2: Camera3D = _split_4_vps[1]["cam"]
		var ang2 := _shot_t * 0.55
		_aim_cam(cam_q2, Vector3(m2.global_position.x + sin(ang2) * 4.5, MapData.foot(m2.p) + 1.8, m2.global_position.z + cos(ang2) * 4.5), Vector3(m2.global_position.x, MapData.foot(m2.p) + 1.0, m2.global_position.z), 0.0, 52.0)

		# J3: Pili speeding Renol 4L on Constitución
		var dc3: float = lerpf(160.0, 265.0, k)
		var sc3 := _sample(_const_pts, _const_cum, dc3, 0.4)
		_move_car(_cars[2], sc3["pos"], atan2(sc3["dir"].x, sc3["dir"].y), dt)
		var cam_q3: Camera3D = _split_4_vps[2]["cam"]
		_aim_cam(cam_q3, MapData.at(sc3["pos"] + sc3["dir"] * 7.8 + Vector2(-sc3["dir"].y, sc3["dir"].x) * 2.4, 1.45), MapData.at(sc3["pos"], 1.0), -4.0, 52.0)

		# J4: Chiqui swinging bat & turning in open Plaza looking toward Town Hall
		var ch4 = _s9_chiqui["chara"]
		if int(floor(_shot_t * 1.4)) != int(floor((_shot_t - dt) * 1.4)):
			ch4.swing_bat()
		ch4.h += dt * 0.8
		ch4.sync()
		ch4.anim(false, dt, 0.0)
		var fp4 := (_water() - _door()).normalized()
		var sp4 := Vector2(-fp4.y, fp4.x)
		var cam_q4: Camera3D = _split_4_vps[3]["cam"]
		_aim_cam(cam_q4, MapData.at(ch4.p + fp4 * 4.6 + sp4 * 1.4, 1.8), MapData.at(ch4.p, 1.15), 0.0, 50.0)
		focus_2d = sz1["pos"]

	elif _cur_shot == 10:
		var ch = _cast[0]["chara"]
		ch.rub_t = maxf(ch.rub_t, 1.5)
		ch.anim(false, dt, 0.0)
		var p10: Vector2 = ch.p
		var cp_start := _spot(7.0, 13.5)
		var cp_end := _spot(3.2, 12.2)
		var cur_cp := cp_start.lerp(cp_end, minf(1.0, ek * 1.3))
		var hd := atan2(p10.x - cur_cp.x, p10.y - cur_cp.y)
		_move_car(_cars[0], cur_cp, hd, dt)
		var cam10 := _spot(1.0, 5.8)
		_aim_cam(_cam, MapData.at(cam10, 1.55), MapData.at(p10.lerp(cur_cp, 0.35), 1.35), 0.0, 44.0)
		focus_2d = p10

	elif _cur_shot == 11:
		var h_cur: float = lerpf(21.25, 21.70, k)
		g.set_time(h_cur)
		_boost_env_look(lerpf(0.75, 0.94, ek))
		for i in range(4):
			_cast[i]["chara"].anim(false, dt, 0.0)
		var ctr := _spot(0.0, 11.5)
		var f11 := (_water() - _door()).normalized()
		var s11 := Vector2(-f11.y, f11.x)
		var cam_p := MapData.at(ctr + f11 * lerpf(6.5, 9.2, ek) - s11 * lerpf(0.0, 2.0, ek), lerpf(2.6, 7.8, ek))
		_aim_cam(_cam, cam_p, MapData.at(ctr - f11 * 4.0, 1.8), 0.0, lerpf(58.0, 63.0, ek) if vertical else lerpf(50.0, 56.0, ek))
		var c := _ease(clampf((_shot_t - 0.55) / 1.25, 0.0, 1.0))
		_card_veil.color.a = 0.62 * c
		_fx_halo = 0.18 * c
		_card_logo.pivot_offset = _card_logo.size * 0.5
		_card_logo.modulate.a = c
		var sc_l: float = lerpf(0.84, 1.0, c)
		_card_logo.scale = Vector2(sc_l, sc_l)
		_card_l1.modulate.a = _ease(clampf((_shot_t - 1.05) / 0.90, 0.0, 1.0))
		_card_l2.modulate.a = _ease(clampf((_shot_t - 1.55) / 0.90, 0.0, 1.0))
		_card_l3.modulate.a = _ease(clampf((_shot_t - 2.05) / 0.90, 0.0, 1.0))
		focus_2d = ctr

	# Dynamic lights on cars (flickering exhaust glow & alternating police sirens)
	for ce in _cars:
		var ex_l = ce.get("exhaust_l")
		if ex_l != null and is_instance_valid(ex_l):
			ex_l.light_energy = 2.6 + sin(_global_t * 42.0) * 0.95
		var sb = ce.get("siren_b")
		var sr = ce.get("siren_r")
		if sb != null and is_instance_valid(sb) and sr != null and is_instance_valid(sr):
			var phase := sin(_global_t * 24.0) > 0.0
			sb.light_energy = 8.5 if phase else 0.25
			sr.light_energy = 0.25 if phase else 8.5
			var sbm = ce.get("siren_bm")
			var srm = ce.get("siren_rm")
			if sbm != null and is_instance_valid(sbm) and sbm.material_override is StandardMaterial3D:
				(sbm.material_override as StandardMaterial3D).emission_energy_multiplier = 6.5 if phase else 0.4
			if srm != null and is_instance_valid(srm) and srm.material_override is StandardMaterial3D:
				(srm.material_override as StandardMaterial3D).emission_energy_multiplier = 0.4 if phase else 6.5

	# Kinetic UI pop-ins
	var ui_pop := _ease(clampf(_shot_t / 0.28, 0.0, 1.0))
	if _cap_panel.visible:
		_cap_panel.pivot_offset = _cap_panel.size * 0.5
		_cap_panel.modulate.a = ui_pop
		var cp_s: float = lerpf(0.92, 1.0, ui_pop)
		_cap_panel.scale = Vector2(cp_s, cp_s)
	if _room_pill.visible:
		_room_pill.pivot_offset = _room_pill.size * 0.5
		_room_pill.modulate.a = ui_pop
		var rp_s: float = lerpf(0.86, 1.0, ui_pop) + sin(minf(ui_pop, 1.0) * PI) * 0.08
		_room_pill.scale = Vector2(rp_s, rp_s)
	if _split_banner.visible:
		_split_banner.pivot_offset = _split_banner.size * 0.5
		_split_banner.modulate.a = ui_pop
		var sb_s: float = lerpf(0.88, 1.0, ui_pop) + sin(minf(ui_pop, 1.0) * PI) * 0.06
		_split_banner.scale = Vector2(sb_s, sb_s)

	# Post-processing & transition progress
	if _fx_mat != null:
		_fx_mat.set_shader_parameter("u_time", _global_t)
		_fx_mat.set_shader_parameter("u_vig", _fx_vig)
		_fx_mat.set_shader_parameter("u_chroma", _hit_chroma * 0.011)
		_fx_mat.set_shader_parameter("u_speed", _fx_speed)
		_fx_mat.set_shader_parameter("u_flash", _hit_flash)
		_fx_mat.set_shader_parameter("u_halo", _fx_halo)

	if _trans_rect != null and _trans_rect.visible:
		_trans_t += dt
		var tp := clampf(_trans_t / maxf(0.01, _trans_dur), 0.0, 1.0)
		_trans_mat.set_shader_parameter("u_prog", tp)
		if tp >= 1.0:
			_trans_rect.visible = false

	_sync_world_fx(dt, focus_2d, _cam, _cur_shot < 8 or _cur_shot >= 10)

func _run_preview() -> void:
	var dir := ProjectSettings.globalize_path("res://../logs/trailer_coop/preview")
	DirAccess.make_dir_recursive_absolute(dir)
	var prefix := "p_9x16" if vertical else "p_16x9"
	var dt := 1.0 / 30.0
	print("COOP TRAILER PREVIEW (%s): %d shots..." % [prefix, SHOTS.size()])
	for sh in SHOTS:
		var id: int = int(sh["id"])
		_stage_shot(id)
		if _trans_rect != null:
			_trans_rect.visible = false
		var target_st: float = float(sh["preview"]) - float(sh["t0"])
		var steps: int = maxi(4, int(round(target_st / dt)))
		for _s in range(steps):
			_step_shot(float(sh["t0"]) + _shot_t, dt)
			await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img: Image = _render_vp.get_texture().get_image()
		var out := "%s/%s_%s.jpg" % [dir, prefix, String(sh["name"])]
		img.save_jpg(out, 0.92)
		print("  ok preview %s" % out)
	_finish()

func _run_record() -> void:
	var dt := 1.0 / float(FPS)
	print("COOP TRAILER RECORD (%s, %dx%d): %d frames..." % ["9x16" if vertical else "16x9", target_size.x, target_size.y, TOTAL_FRAMES])
	var t0_ms := Time.get_ticks_msec()
	var prev_img: Image = null
	for f in range(TOTAL_FRAMES):
		var t_now: float = f * dt
		for sh in SHOTS:
			if t_now >= float(sh["t0"]) - 0.0001 and t_now < float(sh["t1"]) - 0.0001:
				var next_id := int(sh["id"])
				if _cur_shot != next_id:
					var prev_id := _cur_shot
					_stage_shot(next_id)
					if prev_img != null and prev_id > 0:
						_start_transition(prev_id, next_id, prev_img)
				break
		_step_shot(t_now, dt)
		await RenderingServer.frame_post_draw
		var img: Image = _render_vp.get_texture().get_image()
		prev_img = img
		img.save_jpg("%s/f_%05d.jpg" % [_frames_dir, f], 0.94)
		if f % 300 == 0 or f == TOTAL_FRAMES - 1:
			print("  frame %4d/%d (t=%.2fs, shot %02d) [%.1fs]" % [f + 1, TOTAL_FRAMES, t_now, _cur_shot, float(Time.get_ticks_msec() - t0_ms) / 1000.0])
	_finish()

func _finish() -> void:
	_clear_actors()
	if g.luz_fx != null:
		g.luz_fx.set_process(true)
	for n in _hidden_npcs:
		if is_instance_valid(n):
			n.visible = true
			n.away = false
	if get_viewport() != null:
		get_viewport().disable_3d = false
	print("COOP_TRAILER OK (0 failed)")
	get_tree().quit(0)
