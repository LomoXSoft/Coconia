extends Node
## Local 2-to-4 player Split-Screen co-op manager:
##   - Spawns extra local player avatars (J2..J4) sharing the town, traffic, NPCs, and vehicles.
##   - 2P: Left (J1) | Right (J2). 3P: Top [J1 | J2] + Bottom [J3]. 4P: 2x2 grid [J1 | J2] / [J3 | J4].
##   - Supports up to 4 gamepads, Keyboard/Mouse (J1) + up to 3 gamepads (J2..J4), or 2P split keyboard.
##   - Full friendly fire (bat hits & vehicle run-overs with NPC knockdown/rise animations) between all players.

const Chara = preload("res://scripts/chara.gd")
const MenuS = preload("res://scripts/menu.gd")

var G
var active := false
var player_count := 2
var slots: Array = []   # Array of local slot Dictionaries for players 2..player_count
var p2 = null           # Backwards-compatible reference to slot 2 Chara

var _layer: CanvasLayer = null
var _root_ctl: Control = null
var _vp1: SubViewport = null
var _cam1: Camera3D = null
var _rect1: TextureRect = null
var _vp2: SubViewport = null   # Backwards-compatible reference to slot 2 SubViewport
var _vp_rects: Array = []      # [{"vp": SubViewport, "rect": TextureRect}]

var _p1_ui: Control = null
var _p1_badge: Label = null
var _p1_speed: Label = null
var _p1_hint: RichTextLabel = null
var _p1_hint_text := ""
## (Optimización, 5 Dec 2026) the tick's own count: the hints are written out again every HINT_EVERY ticks, not each one
## (Controls.fill_for is ~80 us a call), and each player's list of neighbours close by is made again every NEAR_EVERY
var _ticks := 0
const HINT_EVERY := 30
const NEAR_EVERY := 15
const NEAR_R := 12.0          # metres: nobody closes 12 m on a player in NEAR_EVERY ticks

func setup(game) -> void:
	G = game

func devices_summary(count := 2) -> String:
	var n := clampi(count, 2, 4)
	var pads := Input.get_connected_joypads()
	if n == 2:
		if pads.size() >= 2:
			return Loc.t("coop_split_pads2")
		if pads.size() == 1:
			return Loc.t("coop_split_pads1")
		return Loc.t("coop_split_pads0")
	if pads.size() >= n:
		return Loc.t("coop_split_pads_all") % n
	return Loc.t("coop_split_pads_multi") % [n, pads.size(), n - 1]

func start(count := 2, assigned_devs: Array = []) -> void:
	stop()
	if G == null or G.player == null:
		return
	player_count = clampi(assigned_devs.size() if not assigned_devs.is_empty() else count, 2, 4)
	active = true
	Settings.split_30 = true          # (the game's tick at 30 a second while the screen is split: Settings.apply_ticks)
	Settings.apply_ticks()
	Controls.set_split_mode(true, player_count, assigned_devs)

	var base_p: Vector2 = G.player.p
	var base_h: float = G.player.h
	var fwd := Vector2(sin(base_h), cos(base_h))
	var side := Vector2(cos(base_h), -sin(base_h))
	var offsets := [side * 2.0, -side * 2.0, -fwd * 2.2]
	var colors: Array = G.coop_mgr.PEER_COLORS if G.coop_mgr != null else [Color.WHITE]

	slots = []
	for idx in range(player_count - 1):
		var slot_num: int = idx + 2
		var ch = Chara.new()
		G.add_child(ch)
		ch.setup(G.coop_mgr.local_look(slot_num))
		ch.collision_layer = 4
		ch.collision_mask = G.ON_FOOT_MASK
		ch.car_floor = G.car_floor_at
		ch.set_down = true
		var spawn_p: Vector2 = G.coop_street_spot(idx + 1)      # (along the street, not in a huddle: the user, 5 Dec 2026)
		if spawn_p == Vector2.ZERO:
			spawn_p = base_p + (offsets[idx] as Vector2)
		if MapData.has_method("clamp_world"):
			spawn_p = MapData.clamp_world(spawn_p)
		ch.p = spawn_p
		ch.h = base_h
		ch.sync()
		ch.reset_physics_interpolation()

		var col: Color = colors[(slot_num - 1) % colors.size()]
		var lbl := Label3D.new()
		lbl.text = String(G.coop_mgr.local_name(slot_num))
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.no_depth_test = false
		lbl.pixel_size = 0.0045
		lbl.font_size = 38
		lbl.modulate = Color.WHITE
		lbl.outline_modulate = col
		lbl.outline_size = 8
		lbl.position = Vector3(0.0, 2.2, 0.0)
		ch.add_child(lbl)

		var yaw: float = ch.h
		var f := Vector2(sin(yaw), cos(yaw))
		var gy: float = MapData.foot(ch.p)
		var cam_pos := Vector3(ch.p.x - f.x * 5.2, gy + 2.8, ch.p.y - f.y * 5.2)
		var cam_look := Vector3(ch.p.x, gy + 1.4, ch.p.y)

		slots.append({
			"idx": idx,
			"slot": slot_num,
			"color": col,
			"chara": ch,
			"label": lbl,
			"car": null,
			"passenger": null,
			"vp": null,
			"cam": null,
			"rect": null,
			"ui": null,
			"badge": null,
			"speed": null,
			"prompt": null,
			"prompt_box": null,
			"prompt_rt": null,
			"prompt_text": "",
			"hint": null,
			"hint_text": "",
			"cam_yaw": yaw,
			"cam_pitch": 0.28,
			"cam_pos": cam_pos,
			"cam_look": cam_look,
			"look_idle": 0.0,
			"shake": 0.0,
			"bat_cool": 0.0,
			"prev_interact": false,
			"prev_bat": false,
			"prev_jump": false,
			"prev_horn": false,
			"q_interact": false,
			"q_bat": false,
			"q_jump": false,
			"q_horn": false,
		})

	p2 = slots[0]["chara"] if not slots.is_empty() else null

	_build_viewports()
	sync_viewport_settings()

	for s in slots:
		var cam: Camera3D = s["cam"]
		if cam != null:
			cam.position = s["cam_pos"]
			cam.look_at(s["cam_look"])

	if G.get_viewport() != null:
		G.get_viewport().disable_3d = true
	if G.hud != null:
		G.hud.set_split_hud(true, player_count)
		G.hud.prompt_bounds = cell_rect_px(1)

func stop() -> void:
	var was := active
	active = false
	if Settings.split_30:
		Settings.split_30 = false
		Settings.apply_ticks()
	if G != null and G.get_viewport() != null and G.get_viewport().size_changed.is_connected(_update_vp_sizes):
		G.get_viewport().size_changed.disconnect(_update_vp_sizes)
	for s in slots:
		var sc = s.get("car")
		if sc != null and is_instance_valid(sc):
			if G != null and G.coop_mgr != null and G.coop_mgr.riding_as_passenger == sc:
				G.coop_mgr.exit_passenger()
			sc.set_speed(Vector2.ZERO)
			sc.turbo = false
			sc.seat({}, 0)
			sc.park()
		s["car"] = null
		var sp = s.get("passenger")
		if sp != null and is_instance_valid(sp):
			sp.seat({}, 1)
		s["passenger"] = null
		var ch = s.get("chara")
		if ch != null and is_instance_valid(ch):
			ch.knock_clear()
			ch.queue_free()
		s["chara"] = null
	slots = []
	p2 = null
	player_count = 2
	if _layer != null and is_instance_valid(_layer):
		_layer.queue_free()
	_layer = null
	_root_ctl = null
	_vp1 = null
	_cam1 = null
	_rect1 = null
	_vp2 = null
	_vp_rects = []
	_p1_ui = null
	_p1_badge = null
	_p1_speed = null
	_p1_hint = null
	_p1_hint_text = ""
	if G != null and G.hud != null:
		G.hud.set_split_hud(false)
	if G != null and G.get_viewport() != null:
		G.get_viewport().disable_3d = false
	if was or Controls.split_mode:
		Controls.set_split_mode(false)

func _make_vp_cell(w3d: World3D, fov: float, audio_on: bool) -> Dictionary:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	var vp := SubViewport.new()
	vp.size = Vector2i(320, 320)
	vp.world_3d = w3d
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.audio_listener_enable_3d = audio_on
	tr.add_child(vp)
	tr.texture = vp.get_texture()
	tr.resized.connect(_update_vp_sizes)
	_vp_rects.append({"vp": vp, "rect": tr})

	var cam := Camera3D.new()
	cam.fov = fov
	cam.near = 0.3
	cam.far = 1600.0
	vp.add_child(cam)
	cam.make_current()
	return {"rect": tr, "vp": vp, "cam": cam}

func _h_div() -> ColorRect:
	var div := ColorRect.new()
	div.color = Color("2a221c")
	div.custom_minimum_size = Vector2(4.0, 0.0)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return div

func _v_div() -> ColorRect:
	var div := ColorRect.new()
	div.color = Color("2a221c")
	div.custom_minimum_size = Vector2(0.0, 4.0)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return div

func _slot_rect(slot_num: int) -> Rect2:
	if player_count == 2:
		return Rect2(0.0, 0.0, 0.5, 1.0) if slot_num == 1 else Rect2(0.5, 0.0, 0.5, 1.0)
	if player_count == 3:
		if slot_num == 1:
			return Rect2(0.0, 0.0, 0.5, 0.5)
		if slot_num == 2:
			return Rect2(0.5, 0.0, 0.5, 0.5)
		return Rect2(0.0, 0.5, 1.0, 0.5)
	if slot_num == 1:
		return Rect2(0.0, 0.0, 0.5, 0.5)
	if slot_num == 2:
		return Rect2(0.5, 0.0, 0.5, 0.5)
	if slot_num == 3:
		return Rect2(0.0, 0.5, 0.5, 0.5)
	return Rect2(0.5, 0.5, 0.5, 0.5)

func _cell_info(slot_num: int) -> Dictionary:
	if slot_num == 1:
		return {"vp": _vp1, "cam": _cam1, "rect": _rect1}
	var idx := slot_num - 2
	if idx >= 0 and idx < slots.size():
		return slots[idx]
	return {}

func cell_rect_px(slot_num: int) -> Rect2:
	var info := _cell_info(slot_num)
	var tr: TextureRect = info.get("rect")
	if tr != null and is_instance_valid(tr) and tr.size.x >= 2.0 and tr.size.y >= 2.0:
		return tr.get_global_rect()
	var r := _slot_rect(slot_num)
	var vis: Vector2 = G.get_viewport().get_visible_rect().size if (G != null and G.get_viewport() != null) else Vector2(1280.0, 720.0)
	return Rect2(r.position * vis, r.size * vis)

func project_in_cell(slot_num: int, world_pos: Vector3):
	var info := _cell_info(slot_num)
	var cam: Camera3D = info.get("cam")
	var vp: SubViewport = info.get("vp")
	if cam == null or not is_instance_valid(cam) or vp == null or not is_instance_valid(vp):
		return null
	if cam.is_position_behind(world_pos):
		return null
	var cell := cell_rect_px(slot_num)
	if cell.size.x < 1.0 or cell.size.y < 1.0 or vp.size.x < 1 or vp.size.y < 1:
		return null
	var uv: Vector2 = cam.unproject_position(world_pos) / Vector2(vp.size)
	return cell.position + Vector2(uv.x * cell.size.x, uv.y * cell.size.y)

func _update_vp_sizes() -> void:
	if not active or G == null or G.get_viewport() == null:
		return
	var root_vp: Viewport = G.get_viewport()
	var vis: Vector2 = root_vp.get_visible_rect().size
	if vis.x < 1.0 or vis.y < 1.0:
		return
	var max_k := minf(1.0, 1080.0 / maxf(1.0, float(root_vp.size.y)))
	var scale_xy := (Vector2(root_vp.size) * max_k) / vis
	for entry in _vp_rects:
		var vp: SubViewport = entry.get("vp")
		var tr: TextureRect = entry.get("rect")
		if vp == null or not is_instance_valid(vp) or tr == null or not is_instance_valid(tr):
			continue
		if tr.size.x < 2.0 or tr.size.y < 2.0:
			continue
		var want := Vector2i(maxi(64, roundi(tr.size.x * scale_xy.x)), maxi(64, roundi(tr.size.y * scale_xy.y)))
		if vp.size != want:
			vp.size = want

func _make_hint_rt(compact: bool) -> RichTextLabel:
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.scroll_active = false
	rt.autowrap_mode = TextServer.AUTOWRAP_OFF
	rt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rt.anchor_left = 0.0
	rt.anchor_right = 1.0
	rt.anchor_top = 1.0
	rt.anchor_bottom = 1.0
	rt.offset_top = -32.0 if compact else -36.0
	rt.offset_bottom = -4.0 if compact else -6.0
	rt.add_theme_font_size_override("normal_font_size", 13 if compact else 15)
	rt.add_theme_color_override("default_color", Color(1, 0.96, 0.88, 0.92))
	rt.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	rt.add_theme_constant_override("outline_size", 3 if compact else 4)
	return rt

func _make_badge_lbl(text: String, col: Color, compact: bool, top_right := false) -> Label:
	var badge := Label.new()
	badge.text = text
	if top_right:
		badge.anchor_left = 1.0
		badge.anchor_right = 1.0
		badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		badge.offset_left = -220.0
		badge.offset_right = -14.0 if compact else -18.0
		badge.offset_top = 10.0 if compact else 14.0
		badge.offset_bottom = 38.0 if compact else 44.0
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	else:
		badge.position = Vector2(14.0 if compact else 18.0, 10.0 if compact else 14.0)
	badge.add_theme_font_size_override("font_size", 15 if compact else 18)
	badge.add_theme_color_override("font_color", Color("fff6e0"))
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = MenuS.INK
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 8 if compact else 10
	sb.content_margin_right = 8 if compact else 10
	sb.content_margin_top = 2 if compact else 3
	sb.content_margin_bottom = 3 if compact else 4
	badge.add_theme_stylebox_override("normal", sb)
	return badge

func _make_speed_lbl(compact: bool) -> Label:
	var spd_lbl := Label.new()
	spd_lbl.anchor_left = 1.0
	spd_lbl.anchor_right = 1.0
	spd_lbl.anchor_top = 1.0
	spd_lbl.anchor_bottom = 1.0
	spd_lbl.offset_left = -180.0
	spd_lbl.offset_right = -14.0
	spd_lbl.offset_top = -68.0 if compact else -78.0
	spd_lbl.offset_bottom = -34.0 if compact else -40.0
	spd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	spd_lbl.add_theme_font_size_override("font_size", 20 if compact else 24)
	spd_lbl.add_theme_color_override("font_color", Color("fff6e0"))
	spd_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	spd_lbl.add_theme_constant_override("outline_size", 4 if compact else 5)
	spd_lbl.visible = false
	return spd_lbl

func _build_viewports() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = -1
	G.add_child(_layer)

	_root_ctl = Control.new()
	_root_ctl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_root_ctl)

	_vp_rects = []
	var w3d: World3D = G.get_viewport().find_world_3d()
	var fov := float(Settings.data.get("fov", 55.0))
	var c1 := _make_vp_cell(w3d, fov, true)
	_vp1 = c1["vp"]
	_cam1 = c1["cam"]
	_rect1 = c1["rect"]

	var cells: Array = []
	for s in slots:
		var cell := _make_vp_cell(w3d, fov, false)
		s["vp"] = cell["vp"]
		s["cam"] = cell["cam"]
		s["rect"] = cell["rect"]
		cells.append(cell)
	_vp2 = slots[0]["vp"] if not slots.is_empty() else null

	if player_count == 2:
		var hbox := HBoxContainer.new()
		hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		hbox.add_theme_constant_override("separation", 0)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root_ctl.add_child(hbox)
		hbox.add_child(c1["rect"])
		hbox.add_child(_h_div())
		hbox.add_child(cells[0]["rect"])
	else:
		var vbox := VBoxContainer.new()
		vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		vbox.add_theme_constant_override("separation", 0)
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root_ctl.add_child(vbox)

		var top_row := HBoxContainer.new()
		top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		top_row.add_theme_constant_override("separation", 0)
		top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(top_row)
		top_row.add_child(c1["rect"])
		top_row.add_child(_h_div())
		top_row.add_child(cells[0]["rect"])

		vbox.add_child(_v_div())

		if player_count == 3:
			vbox.add_child(cells[1]["rect"])
		else:
			var bot_row := HBoxContainer.new()
			bot_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bot_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
			bot_row.add_theme_constant_override("separation", 0)
			bot_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vbox.add_child(bot_row)
			bot_row.add_child(cells[1]["rect"])
			bot_row.add_child(_h_div())
			bot_row.add_child(cells[2]["rect"])

	if G.get_viewport() != null and not G.get_viewport().size_changed.is_connected(_update_vp_sizes):
		G.get_viewport().size_changed.connect(_update_vp_sizes)

	var compact := player_count >= 3
	var r1: Rect2 = _slot_rect(1)
	_p1_ui = Control.new()
	_p1_ui.anchor_left = r1.position.x
	_p1_ui.anchor_top = r1.position.y
	_p1_ui.anchor_right = r1.end.x
	_p1_ui.anchor_bottom = r1.end.y
	_p1_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ctl.add_child(_p1_ui)

	var colors: Array = G.coop_mgr.PEER_COLORS if G.coop_mgr != null else [Color("e8553d")]
	_p1_badge = _make_badge_lbl("J1 · %s" % String(G.coop_mgr.profile_name), colors[0], compact, true)
	_p1_ui.add_child(_p1_badge)
	_p1_speed = _make_speed_lbl(compact)
	_p1_ui.add_child(_p1_speed)
	_p1_hint = _make_hint_rt(compact)
	_p1_ui.add_child(_p1_hint)

	for s in slots:
		var slot_num: int = int(s["slot"])
		var r: Rect2 = _slot_rect(slot_num)
		var ui := Control.new()
		ui.anchor_left = r.position.x
		ui.anchor_top = r.position.y
		ui.anchor_right = r.end.x
		ui.anchor_bottom = r.end.y
		ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root_ctl.add_child(ui)

		var badge := _make_badge_lbl("J%d · %s" % [slot_num, String(G.coop_mgr.local_name(slot_num))], s["color"], compact, false)
		ui.add_child(badge)

		var spd_lbl := _make_speed_lbl(compact)
		ui.add_child(spd_lbl)

		var pb: Dictionary = G.hud.make_prompt_bubble()
		var pbox: PanelContainer = pb["panel"]
		var prt: RichTextLabel = pb["label"]
		ui.add_child(pbox)

		var hint := _make_hint_rt(compact)
		ui.add_child(hint)

		s["ui"] = ui
		s["badge"] = badge
		s["speed"] = spd_lbl
		s["prompt"] = pbox
		s["prompt_box"] = pbox
		s["prompt_rt"] = prt
		s["prompt_text"] = ""
		s["hint"] = hint
		s["hint_text"] = ""

	_update_vp_sizes.call_deferred()

func _sync_one_vp(vp: SubViewport, root_vp: Viewport, sc: float) -> void:
	if vp == null or not is_instance_valid(vp):
		return
	vp.msaa_3d = Viewport.MSAA_DISABLED if (player_count >= 3 and sc < 0.85) else mini(root_vp.msaa_3d, Viewport.MSAA_2X)
	vp.screen_space_aa = root_vp.screen_space_aa
	vp.use_taa = root_vp.use_taa
	vp.scaling_3d_mode = root_vp.scaling_3d_mode
	vp.scaling_3d_scale = sc
	vp.fsr_sharpness = root_vp.fsr_sharpness
	vp.mesh_lod_threshold = root_vp.mesh_lod_threshold
	vp.texture_mipmap_bias = root_vp.texture_mipmap_bias
	vp.use_occlusion_culling = root_vp.use_occlusion_culling

func sync_viewport_settings() -> void:
	if G == null or G.get_viewport() == null:
		return
	var root_vp: Viewport = G.get_viewport()
	var sc: float = root_vp.scaling_3d_scale
	if OS.get_name() == "Android" and player_count >= 3:
		sc = minf(sc, 0.85)
	_sync_one_vp(_vp1, root_vp, sc)
	for s in slots:
		_sync_one_vp(s.get("vp"), root_vp, sc)
	_update_vp_sizes()

func has_driver(c) -> bool:
	if not active or c == null:
		return false
	for s in slots:
		if s.get("car") == c:
			return true
	return false

func has_passenger(c) -> bool:
	if not active or c == null:
		return false
	for s in slots:
		if s.get("passenger") == c:
			return true
	return false

func owns_car(c) -> bool:
	return has_driver(c) or has_passenger(c)

func exit_passengers_of(c) -> void:
	if not active or c == null:
		return
	for s in slots:
		if s.get("passenger") == c:
			_exit_passenger(s)

func local_map_marks() -> Array:
	var out: Array = []
	if not active:
		return out
	for s in slots:
		var ch = s.get("chara")
		if ch == null or not is_instance_valid(ch):
			continue
		var slot_num: int = int(s["slot"])
		out.append({
			"id": slot_num,
			"p": _slot_pos(s),
			"name": String(G.coop_mgr.local_name(slot_num)),
			"color": s["color"],
			"indoors": false,
		})
	return out

func _slot_pos(s: Dictionary) -> Vector2:
	var sc = s.get("car")
	if sc != null and is_instance_valid(sc):
		return sc.p
	var sp = s.get("passenger")
	if sp != null and is_instance_valid(sp):
		return sp.p
	var ch = s.get("chara")
	if ch != null and is_instance_valid(ch):
		return ch.p
	return Vector2.ZERO

func p2_pos() -> Vector2:
	if slots.is_empty():
		return Vector2.ZERO
	return _slot_pos(slots[0])

func hit_from_bat(from_p: Vector2, dir: Vector2, attacker_slot := 1) -> bool:
	if not active:
		return false
	var any := false
	if attacker_slot != 1 and bool(G.coop_mgr.cfg.get("friendly_fire", true)) and G.player != null and G.in_car == null and G.coop_mgr.riding_as_passenger == null and not G.player.is_knocked() and G.player.knock_cool <= 0.0 and not G.indoors:
		var p_to: Vector2 = G.player.p - from_p
		if p_to.length() <= G.BAT_REACH and p_to.length() >= 0.01 and p_to.normalized().dot(dir) >= 0.25:
			G._coop_knocked(dir * 3.2 + p_to.normalized() * 1.2, 3.4, randf_range(5.0, 8.0) * (1.0 if randf() < 0.5 else -1.0), "bat")
			any = true
	for s in slots:
		if int(s["slot"]) == attacker_slot:
			continue
		var ch = s.get("chara")
		if ch == null or not is_instance_valid(ch) or s.get("car") != null or s.get("passenger") != null:
			continue
		if ch.is_knocked() or ch.knock_cool > 0.0:
			continue
		var to: Vector2 = ch.p - from_p
		if to.length() > G.BAT_REACH or to.length() < 0.01 or to.normalized().dot(dir) < 0.25:
			continue
		ch.knock_launch(dir * 3.2 + to.normalized() * 1.2, 3.4, randf_range(5.0, 8.0) * (1.0 if randf() < 0.5 else -1.0))
		s["shake"] = 0.25
		any = true
	if any:
		Sfx.beep(140.0, 0.12, 2, -6.0, -70.0)
		Sfx.noise(0.12, -9.0)
	return any

func hit_p2_from_bat(from_p: Vector2, dir: Vector2) -> bool:
	return hit_from_bat(from_p, dir, 1)

func check_car_hits(c, v: float, driver_slot := 1) -> void:
	if not active or c == null:
		return
	var ff: bool = bool(G.coop_mgr.cfg.get("friendly_fire", true))
	if not ff:
		return
	var f := Vector2(sin(c.h), cos(c.h))
	var any := false
	for o in [c.off, -c.off]:
		var q: Vector2 = c.p + f * float(o)
		if driver_slot != 1 and G.player != null and G.in_car == null and G.coop_mgr.riding_as_passenger == null and not G.player.is_knocked() and G.player.knock_cool <= 0.0 and not G.indoors:
			var pv: Vector2 = G.player.p - q
			if pv.length_squared() <= (c.r + 0.5) * (c.r + 0.5):
				if v > 4.5:
					G._coop_knocked(c.vel * 0.9 + pv, 5.0 + v * 0.35, randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0), "car")
					any = true
				elif pv.length_squared() > 0.0001:
					G.player.p = q + pv.normalized() * (c.r + 0.55)
		for s in slots:
			if int(s["slot"]) == driver_slot:
				continue
			var ch = s.get("chara")
			if ch == null or not is_instance_valid(ch) or s.get("car") != null or s.get("passenger") != null:
				continue
			if ch.is_knocked() or ch.knock_cool > 0.0:
				continue
			var nv: Vector2 = ch.p - q
			if nv.length_squared() > (c.r + 0.5) * (c.r + 0.5):
				continue
			if v > 4.5:
				ch.knock_launch(c.vel * 0.9 + nv, 5.0 + v * 0.35, randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0))
				G.shake = maxf(G.shake, 0.3)
				s["shake"] = 0.4
				Sfx.noise(0.15, -14.0)
				Sfx.beep(500.0, 0.25, 2, -12.0, 500.0)
				any = true
			elif nv.length_squared() > 0.0001:
				ch.p = q + nv.normalized() * (c.r + 0.55)
	if any and driver_slot >= 2 and driver_slot - 2 < slots.size():
		slots[driver_slot - 2]["shake"] = 0.25

func check_car_hit_p2(c, v: float) -> void:
	check_car_hits(c, v, 1)

func _slot_pad(idx: int) -> int:
	if idx < 0 or idx >= Controls.split_extra_pads.size():
		return -2
	return int(Controls.split_extra_pads[idx])

func _read_slot_input(idx: int) -> Dictionary:
	var dev: int = _slot_pad(idx)
	var mv := Vector2.ZERO
	var accel := 0.0
	var brake := 0.0
	var run := false
	var interact := false
	var bat := false
	var jump := false
	var horn := false
	var cam_turn := 0.0
	var look := Vector2.ZERO

	if dev >= 0:
		mv = Vector2(Input.get_joy_axis(dev, JOY_AXIS_LEFT_X), -Input.get_joy_axis(dev, JOY_AXIS_LEFT_Y))
		var raw_len := mv.length()
		if raw_len < 0.20:
			mv = Vector2.ZERO
		else:
			mv = mv.normalized() * clampf((raw_len - 0.20) / 0.68, 0.0, 1.0)
		accel = Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_RIGHT)
		brake = Input.get_joy_axis(dev, JOY_AXIS_TRIGGER_LEFT)
		run = Input.is_joy_button_pressed(dev, JOY_BUTTON_RIGHT_SHOULDER) or Input.is_joy_button_pressed(dev, JOY_BUTTON_LEFT_STICK)
		interact = Input.is_joy_button_pressed(dev, JOY_BUTTON_A)
		bat = Input.is_joy_button_pressed(dev, JOY_BUTTON_X)
		jump = Input.is_joy_button_pressed(dev, JOY_BUTTON_B)
		horn = Input.is_joy_button_pressed(dev, JOY_BUTTON_Y)
		look = Controls.look_stick_dev(dev)
	elif dev == -1:
		mv.x = float(Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_LEFT))
		mv.y = float(Input.is_physical_key_pressed(KEY_UP)) - float(Input.is_physical_key_pressed(KEY_DOWN))
		run = Input.is_physical_key_pressed(KEY_U) or Input.is_physical_key_pressed(KEY_KP_0) or Input.is_physical_key_pressed(KEY_SHIFT)
		interact = Input.is_physical_key_pressed(KEY_ENTER) or Input.is_physical_key_pressed(KEY_KP_ENTER) or Input.is_physical_key_pressed(KEY_O)
		bat = Input.is_physical_key_pressed(KEY_K) or Input.is_physical_key_pressed(KEY_BACKSPACE) or Input.is_physical_key_pressed(KEY_KP_1)
		jump = Input.is_physical_key_pressed(KEY_L) or Input.is_physical_key_pressed(KEY_KP_PERIOD)
		horn = Input.is_physical_key_pressed(KEY_J) or Input.is_physical_key_pressed(KEY_KP_2)
		cam_turn = (float(Input.is_physical_key_pressed(KEY_COMMA)) + float(Input.is_physical_key_pressed(KEY_KP_4))) - (float(Input.is_physical_key_pressed(KEY_PERIOD)) + float(Input.is_physical_key_pressed(KEY_KP_6)))
	elif dev == 99:
		mv.x = float(Input.is_physical_key_pressed(Controls.keys["right"])) - float(Input.is_physical_key_pressed(Controls.keys["left"]))
		mv.y = float(Input.is_physical_key_pressed(Controls.keys["forward"])) - float(Input.is_physical_key_pressed(Controls.keys["back"]))
		run = Input.is_physical_key_pressed(Controls.keys["run"])
		interact = Input.is_physical_key_pressed(Controls.keys["interact"])
		bat = Input.is_physical_key_pressed(KEY_F) or Input.is_physical_key_pressed(KEY_C)
		jump = Input.is_physical_key_pressed(Controls.keys["handbrake"])
		horn = Input.is_physical_key_pressed(Controls.keys["horn"])
		cam_turn = float(Input.is_physical_key_pressed(KEY_LEFT)) - float(Input.is_physical_key_pressed(KEY_RIGHT))

	return {
		"mv": mv,
		"accel": accel,
		"brake": brake,
		"run": run,
		"interact": interact,
		"bat": bat,
		"jump": jump,
		"horn": horn,
		"cam_turn": cam_turn,
		"look": look,
	}

func _input(e: InputEvent) -> void:
	if not active or G == null:
		return
	var is_pad: bool = (e is InputEventJoypadButton) and (e as InputEventJoypadButton).pressed
	var is_key: bool = (e is InputEventKey) and (e as InputEventKey).pressed and not (e as InputEventKey).echo
	if not is_pad and not is_key:
		return
	var jb := e as InputEventJoypadButton if is_pad else null
	var jk := e as InputEventKey if is_key else null
	for s in slots:
		var dev: int = _slot_pad(int(s["idx"]))
		if jb != null and dev >= 0 and dev < 90 and jb.device == dev:
			if jb.button_index == JOY_BUTTON_A:
				s["q_interact"] = true
			elif jb.button_index == JOY_BUTTON_X:
				s["q_bat"] = true
			elif jb.button_index == JOY_BUTTON_B:
				s["q_jump"] = true
			elif jb.button_index == JOY_BUTTON_Y:
				s["q_horn"] = true
		elif jk != null and dev == -1:
			var kc: int = jk.physical_keycode
			if kc in [KEY_ENTER, KEY_KP_ENTER, KEY_O]:
				s["q_interact"] = true
			elif kc in [KEY_K, KEY_BACKSPACE, KEY_KP_1]:
				s["q_bat"] = true
			elif kc in [KEY_L, KEY_KP_PERIOD]:
				s["q_jump"] = true
			elif kc in [KEY_J, KEY_KP_2]:
				s["q_horn"] = true
		elif jk != null and dev == 99:
			var kc2: int = jk.physical_keycode
			if kc2 == int(Controls.keys["interact"]):
				s["q_interact"] = true
			elif kc2 in [KEY_F, KEY_C]:
				s["q_bat"] = true
			elif kc2 == int(Controls.keys["handbrake"]):
				s["q_jump"] = true
			elif kc2 == int(Controls.keys["horn"]):
				s["q_horn"] = true

func set_board_overlay(hide_split: bool) -> void:
	if not active or G == null:
		return
	if _layer != null and is_instance_valid(_layer):
		_layer.visible = not hide_split
	if G.get_viewport() != null:
		G.get_viewport().disable_3d = not hide_split
	if hide_split:
		Controls.menu_stick_on = true

func exit_all_vehicles() -> void:
	if not active:
		return
	for s in slots:
		var sc = s.get("car")
		if sc != null and is_instance_valid(sc):
			sc.set_speed(Vector2.ZERO)
		if sc != null:
			_exit_car(s)
		if s.get("passenger") != null:
			_exit_passenger(s)

func eject_from_car(c) -> void:
	if not active or c == null:
		return
	for s in slots:
		if s.get("car") == c:
			if is_instance_valid(c):
				c.set_speed(Vector2.ZERO)
			_exit_car(s)
		if s.get("passenger") == c:
			_exit_passenger(s)

func force_enter_car(s: Dictionary, c) -> void:
	if not active or c == null or not is_instance_valid(c):
		return
	_enter_car(s, c)
	var yaw: float = c.h
	s["cam_yaw"] = yaw
	s["cam_pitch"] = 0.25
	s["look_idle"] = 2.0
	var pp: Vector2 = c.p
	var dist := 9.0
	var height := maxf(0.45, 1.6 + dist * sin(0.25))
	var flat: float = dist * cos(0.25)
	var gy: float = c.global_position.y
	var cpos := Vector3(pp.x - sin(yaw) * flat, gy + height, pp.y - cos(yaw) * flat)
	var clook := Vector3(pp.x, gy + 1.4, pp.y)
	s["cam_pos"] = cpos
	s["cam_look"] = clook
	var cam: Camera3D = s.get("cam")
	if cam != null and is_instance_valid(cam):
		cam.position = cpos
		cam.look_at(clook)
		cam.reset_physics_interpolation()

func _process(_delta: float) -> void:
	if not active or G == null or _cam1 == null or G.cam == null:
		return
	_cam1.global_transform = G.cam.global_transform
	_cam1.fov = G.cam.fov
	_cam1.near = G.cam.near
	_cam1.far = G.cam.far

func tick(dt: float) -> void:
	if not active or G == null:
		return
	_ticks += 1
	_update_vp_sizes()
	if _cam1 != null and G.cam != null:
		_cam1.global_transform = G.cam.global_transform
		_cam1.fov = G.cam.fov
		_cam1.near = G.cam.near
		_cam1.far = G.cam.far
	var show_ui: bool = G.hud != null and G.hud.play_ui.visible and not G.hud.bare and not G.hud_hidden and not G.map_open and G.dlg == null and G._ask == null and not G.paused and not G.menu.visible
	var frozen: bool = G.paused or G.menu.visible or G.dlg != null or G._ask != null or G.map_open or G.phase == "failed" or G.phase == "ending" or G.phase == "end"
	Controls.menu_stick_on = frozen
	if G.hud != null:
		G.hud.prompt_bounds = cell_rect_px(1)
	if _p1_ui != null:
		_p1_ui.visible = show_ui
		if show_ui:
			var p1_veh = G.in_car if G.in_car != null else G.coop_mgr.riding_as_passenger
			if _p1_speed != null:
				_p1_speed.visible = p1_veh != null and is_instance_valid(p1_veh)
				if _p1_speed.visible:
					_p1_speed.text = "%d km/h" % int(round(p1_veh.vel.length() * 3.6))
			if _p1_hint != null and (_p1_hint_text == "" or _ticks % HINT_EVERY == 0):
				var p1d: int = Controls.split_p1_pad
				var key_id: String = "coop_p1_hint_pad" if (p1d >= 0 and p1d < 90) else "coop_p1_hint_kb"
				var formatted := Controls.fill_for(Loc.t(key_id), p1d, false, 18)
				if formatted != _p1_hint_text:
					_p1_hint_text = formatted
					_p1_hint.text = formatted

	for s in slots:
		_tick_slot(s, dt, show_ui, frozen)

func _tick_slot(s: Dictionary, dt: float, show_ui: bool, frozen: bool) -> void:
	var ch = s.get("chara")
	if ch == null or not is_instance_valid(ch):
		return
	var idx: int = int(s["idx"])
	var slot_num: int = int(s["slot"])
	var dev: int = _slot_pad(idx)

	var ui: Control = s.get("ui")
	if ui != null:
		ui.visible = show_ui
		var hint: RichTextLabel = s.get("hint")
		if hint != null and (String(s.get("hint_text", "")) == "" or (_ticks + slot_num) % HINT_EVERY == 0):
			var htxt := ""
			if dev >= 0 and dev < 90:
				var k_pad := "coop_p2_hint_pad" if slot_num == 2 else "coop_px_hint_pad"
				htxt = Controls.fill_for(Loc.t(k_pad), dev, false, 18)
			elif dev == 99:
				htxt = Controls.fill_for(Loc.t("coop_px_hint_kb_full"), 99, false, 18)
			elif dev == -1:
				htxt = Controls.fill_for(Loc.t("coop_p2_hint_kb"), -1, false, 18)
			else:
				htxt = String(Loc.t("coop_split_need_pad") % slot_num)
			if htxt != String(s.get("hint_text", "")):
				s["hint_text"] = htxt
				hint.text = htxt

	if float(s["bat_cool"]) > 0.0:
		s["bat_cool"] = maxf(0.0, float(s["bat_cool"]) - dt)

	var inp: Dictionary = {} if frozen else _read_slot_input(idx)
	var mv: Vector2 = inp.get("mv", Vector2.ZERO)
	var interact_now: bool = bool(inp.get("interact", false))
	var bat_now: bool = bool(inp.get("bat", false))
	var jump_now: bool = bool(inp.get("jump", false))
	var horn_now: bool = bool(inp.get("horn", false))

	var interact_pressed: bool = (interact_now and not bool(s["prev_interact"])) or (not frozen and bool(s["q_interact"]))
	var bat_pressed: bool = (bat_now and not bool(s["prev_bat"])) or (not frozen and bool(s["q_bat"]))
	var jump_pressed: bool = (jump_now and not bool(s["prev_jump"])) or (not frozen and bool(s["q_jump"]))
	var horn_pressed: bool = (horn_now and not bool(s["prev_horn"])) or (not frozen and bool(s["q_horn"]))
	s["prev_interact"] = interact_now
	s["prev_bat"] = bat_now
	s["prev_jump"] = jump_now
	s["prev_horn"] = horn_now
	s["q_interact"] = false
	s["q_bat"] = false
	s["q_jump"] = false
	s["q_horn"] = false

	var look: Vector2 = inp.get("look", Vector2.ZERO)
	var cam_turn: float = float(inp.get("cam_turn", 0.0))
	if not frozen:
		if look != Vector2.ZERO:
			s["cam_yaw"] = float(s["cam_yaw"]) - look.x * 2.8 * dt
			s["cam_pitch"] = clampf(float(s["cam_pitch"]) + look.y * 1.8 * dt, -0.3, 1.5)
			s["look_idle"] = 0.0
		if absf(cam_turn) > 0.01:
			s["cam_yaw"] = float(s["cam_yaw"]) + cam_turn * 2.2 * dt
			s["look_idle"] = 0.0

	var target_car_spd := 0.0
	var sc = s.get("car")
	if sc != null and not is_instance_valid(sc):
		s["car"] = null
		sc = null
		ch.visible = true
		ch.collision_layer = 4
		ch.collision_mask = G.ON_FOOT_MASK
	var sp = s.get("passenger")
	if sp != null and not is_instance_valid(sp):
		_exit_passenger(s)
		sp = null

	var spd_lbl: Label = s.get("speed")
	var pbox: Control = s.get("prompt_box")
	var seen: Array = []           # the car near the player on foot, found once a tick for both the key and the hud

	if frozen:
		pass
	elif ch.is_knocked():
		ch.knock_tick(dt, G.land_dust)
		if spd_lbl != null:
			spd_lbl.visible = false
		if pbox != null:
			pbox.visible = false
	elif sc != null:
		var thr: float = clampf(mv.y + float(inp.get("accel", 0.0)) - float(inp.get("brake", 0.0)), -1.0, 1.0)
		var steer: float = -mv.x + cam_turn * 0.6
		sc.turbo = sc.spec.has("turbo") and bool(inp.get("run", false))
		_drive_slot_car(s, sc, dt, thr, steer, jump_now)
		ch.p = sc.p
		target_car_spd = sc.vel.length()
		var rev: bool = sc.vel.dot(Vector2(sin(sc.h), cos(sc.h))) < -1.5
		if float(s["look_idle"]) > 1.2:
			s["cam_yaw"] = lerp_angle(float(s["cam_yaw"]), sc.h + (PI if rev else 0.0), 1.0 - exp(-(2.0 if rev else 4.0) * dt))
		s["look_idle"] = float(s["look_idle"]) + dt
		if horn_pressed:
			Sfx.horn_down(sc.kind)
			get_tree().create_timer(0.18).timeout.connect(Sfx.horn_up)
		if interact_pressed and not (G.get("xandro") != null and G.xandro.running() and G.side.get("stage", "") == "countdown"):
			_exit_car(s)
	elif sp != null:
		ch.p = sp.p
		target_car_spd = sp.vel.length()
		if float(s["look_idle"]) > 1.2:
			s["cam_yaw"] = lerp_angle(float(s["cam_yaw"]), sp.h, 1.0 - exp(-4.0 * dt))
		s["look_idle"] = float(s["look_idle"]) + dt
		if interact_pressed:
			_exit_passenger(s)
	else:
		var cyaw: float = float(s["cam_yaw"]) + cam_turn * 2.2 * dt
		s["cam_yaw"] = cyaw
		var f := Vector2(sin(cyaw), cos(cyaw))
		var world_mv := f * mv.y + Vector2(-f.y, f.x) * mv.x
		var moving := world_mv.length() > 0.05
		var tilt := minf(1.0, mv.length())
		var spd := 0.0
		if moving:
			if dev >= 0 and dev < 90:
				spd = 9.0 if bool(inp.get("run", false)) else G.stick_speed(tilt)
			else:
				spd = 9.0 if bool(inp.get("run", false)) else 5.2
			world_mv = world_mv.normalized()
			ch.h = lerp_angle(ch.h, atan2(world_mv.x, world_mv.y), 1.0 - exp(-14.0 * dt))
		ch.walk(world_mv, spd)
		if jump_pressed:
			ch.hop()
		if jump_now:
			ch.hop_more(dt)
		if bat_pressed and float(s["bat_cool"]) <= 0.0:
			s["bat_cool"] = 0.8
			ch.swing_bat()
			Sfx.noise(0.2, -17.0)
			get_tree().create_timer(G.BAT_LANDS).timeout.connect(_slot_bat_lands.bind(idx))
		var near: Array = s.get("near_npcs", [])
		if near.is_empty() or (_ticks + slot_num) % NEAR_EVERY == 0:
			near = []
			for n in G.npcs:
				if is_instance_valid(n) and n.p.distance_squared_to(ch.p) < NEAR_R * NEAR_R:
					near.append(n)
			near.append(null)          # (never empty, so the list is not made again next tick when nobody is about)
			s["near_npcs"] = near
		for n in near:
			if n == null or not is_instance_valid(n) or n.away or n.state == "fly":
				continue
			var dv2: Vector2 = ch.p - n.p
			var d3: float = dv2.length()
			if d3 < 0.85 and d3 > 0.0:
				ch.p = n.p + dv2 / d3 * 0.85
		if G.player != null and G.in_car == null and G.coop_mgr.riding_as_passenger == null and not G.player.is_knocked():
			var dp: Vector2 = ch.p - G.player.p
			var pd: float = dp.length()
			if pd < 0.78 and pd > 0.001:
				ch.p = G.player.p + dp / pd * 0.78
		for other in slots:
			if int(other["slot"]) == slot_num:
				continue
			var och = other.get("chara")
			if och == null or not is_instance_valid(och) or other.get("car") != null or other.get("passenger") != null or och.is_knocked():
				continue
			var odp: Vector2 = ch.p - och.p
			var opd: float = odp.length()
			if opd < 0.78 and opd > 0.001:
				ch.p = och.p + odp / opd * 0.78
		ch.sync()
		ch.anim(moving, dt, spd)

		var near_car = _find_car(ch.p)
		seen = [near_car]
		if near_car != null and interact_pressed:
			if near_car == G.in_car or has_driver(near_car):
				if (near_car.riders[1] as Dictionary).is_empty() and not has_passenger(near_car) and G.coop_mgr.riding_as_passenger != near_car:
					_enter_passenger(s, near_car)
			elif near_car.flipped():
				near_car.unflip()
				Sfx.beep(260.0, 0.1, 1, -12.0)
			else:
				_enter_car(s, near_car)

	_update_slot_hud(s, target_car_spd, seen)
	_update_slot_cam(s, dt)

func _find_car(at: Vector2):
	var best = null
	var bd := 3.2 * 3.2
	for c in G.cars:
		if not is_instance_valid(c) or not c.visible:
			continue
		var d2: float = c.p.distance_squared_to(at)
		if d2 < bd:
			bd = d2
			best = c
	if G.traffic != null:
		for e in G.traffic.list:
			var tc = e.get("car")
			if tc == null or not is_instance_valid(tc) or not tc.visible:
				continue
			if tc.vel.length() >= 4.5:
				continue
			var d2: float = tc.p.distance_squared_to(at)
			if d2 < bd:
				bd = d2
				best = tc
	return best

func _enter_car(s: Dictionary, c) -> void:
	var ch = s.get("chara")
	if ch == null or c == null or not is_instance_valid(c):
		return
	if G.traffic != null:
		for e in G.traffic.list.duplicate():
			if e.get("car") == c:
				G.traffic.release(e)
				if not (c in G.cars):
					G.cars.append(c)
				G.police.add_heat(15.0)
				break
	if G.cop_car(c) and float(c.spec["hp"]) > float(G.COP_DRIVEN_HP[c.kind]):
		var was := clampf(c.hp / float(c.spec["hp"]), 0.0, 1.0)
		c.spec = (c.spec as Dictionary).duplicate()
		c.spec["hp"] = G.COP_DRIVEN_HP[c.kind]
		c.hp = float(c.spec["hp"]) * was
	s["car"] = c
	c.doze(false)
	c.set_soap(true)
	c.seat(G.coop_mgr.local_look(int(s["slot"])), 0)
	ch.visible = false
	ch.collision_layer = 0
	ch.collision_mask = 0
	Sfx.beep(180.0, 0.08)

func _exit_car(s: Dictionary) -> void:
	var ch = s.get("chara")
	var c = s.get("car")
	if c == null:
		return
	if is_instance_valid(c) and c.vel.length() > 3.5:
		return
	s["car"] = null
	if is_instance_valid(c):
		if G.coop_mgr.riding_as_passenger == c:
			G.coop_mgr.exit_passenger()
		exit_passengers_of(c)
		c.set_speed(Vector2.ZERO)
		c.turbo = false
		c.seat({}, 0)
		c.park()
		ch.p = G._free_side(c)
		ch.h = c.h
	ch.collision_layer = 4
	ch.collision_mask = G.ON_FOOT_MASK
	ch.visible = true
	ch.sync()
	Sfx.beep(140.0, 0.08)

func _enter_passenger(s: Dictionary, c) -> void:
	var ch = s.get("chara")
	if ch == null or c == null or not is_instance_valid(c):
		return
	s["passenger"] = c
	ch.visible = false
	ch.collision_layer = 0
	ch.collision_mask = 0
	c.seat(G.coop_mgr.local_look(int(s["slot"])), 1)
	Sfx.beep(180.0, 0.08)

func _exit_passenger(s: Dictionary) -> void:
	var ch = s.get("chara")
	var c = s.get("passenger")
	if c == null:
		return
	s["passenger"] = null
	if is_instance_valid(c):
		c.seat({}, 1)
		if ch != null and is_instance_valid(ch):
			ch.p = G._free_side(c)
			ch.h = c.h
	if ch != null and is_instance_valid(ch):
		ch.collision_layer = 4
		ch.collision_mask = G.ON_FOOT_MASK
		ch.visible = true
		ch.sync()
	Sfx.beep(140.0, 0.08)

func _drive_slot_car(s: Dictionary, c, dt: float, thr: float, steer: float, hand: bool) -> void:
	if G.get("xandro") != null and G.xandro.countdown_hold(c, thr):
		c.drive(0.0, 0.0, true, true, dt)
		return
	var on_road: bool = MapData.road_edge_dist(c.p) < 1.6
	c.drive(thr, steer, hand, on_road, dt, on_road and G._dirt_hit())
	G._turbo(c, dt)
	var hit: Array = G.props.sweep(c)
	if hit[0] > 0:
		G._knock_heat(hit, dt)
	var v: float = c.vel.length()
	for o in [c.off, -c.off]:
		var q: Vector2 = c.p + Vector2(sin(c.h), cos(c.h)) * float(o)
		for n in G.npcs:
			if n.away or n.state == "fly" or n.state == "down":
				continue
			var nv: Vector2 = n.p - q
			if nv.length_squared() > (c.r + 0.5) * (c.r + 0.5):
				continue
			if v > 4.5:
				n.state = "fly"
				n.vel = c.vel * 0.9 + nv
				n.vy = 5.0 + v * 0.35
				n.spin = randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0)
				G.bumped += 1
				G.folk.hurt(n.id, G.day_n)
				G.police.add_heat(22.0)
				s["shake"] = 0.3
				Sfx.noise(0.15, -14.0)
				Sfx.beep(500.0, 0.25, 2, -12.0, 500.0)
				n.bark(G._hit_line("car", n), 3.5)
			else:
				n.p = q + nv.normalized() * (c.r + 0.55)
	check_car_hits(c, v, int(s["slot"]))
	if G.perros != null:
		G.perros.check_car(c, true)

func _slot_bat_lands(idx: int) -> void:
	if not active or G == null or idx < 0 or idx >= slots.size():
		return
	var s: Dictionary = slots[idx]
	var ch = s.get("chara")
	if ch == null or not is_instance_valid(ch) or s.get("car") != null or s.get("passenger") != null or ch.is_knocked():
		return
	var dir := Vector2(sin(ch.h), cos(ch.h))
	var at: Vector2 = ch.p + dir * 1.0
	var hit: Array = G.props.punch(at, dir)
	if hit[0] > 0:
		G.police.add_heat(hit[1])
		Sfx.noise(0.15, -10.0)
	var floored := 0
	for n in G.npcs:
		if n.away or n.state == "fly" or n.state == "down" or not n.visible:
			continue
		var to: Vector2 = n.p - ch.p
		if to.length() > G.BAT_REACH or to.length() < 0.01 or to.normalized().dot(dir) < 0.25:
			continue
		n.state = "fly"
		n.vel = dir * 3.2 + to.normalized() * 1.2
		n.vy = 3.4
		n.spin = randf_range(5.0, 8.0) * (1.0 if randf() < 0.5 else -1.0)
		G.folk.hurt(n.id, G.day_n)
		if not n.still:
			n.home = n.p
		n.bark(G._hit_line("bat", n), 2.2)
		G.police.add_heat(12.0)
		floored += 1
	if floored > 0:
		Sfx.beep(140.0, 0.12, 2, -6.0, -70.0)
		Sfx.noise(0.12, -9.0)
		s["shake"] = 0.2
	for c in G.cars:
		if is_instance_valid(c) and c.p.distance_to(at) < c.off + 1.5:
			c.apply_central_impulse(Vector3(dir.x, 0.15, dir.y) * c.mass * 0.8)
			Sfx.beep(90.0, 0.18, 2, -6.0, -25.0)
	if hit_from_bat(ch.p, dir, int(s["slot"])):
		s["shake"] = 0.2

func _update_slot_hud(s: Dictionary, spd: float, seen: Array = []) -> void:
	var spd_lbl: Label = s.get("speed")
	var pbox: PanelContainer = s.get("prompt_box")
	var prt: RichTextLabel = s.get("prompt_rt")
	var ui: Control = s.get("ui")
	if spd_lbl == null or pbox == null or prt == null or ui == null:
		return
	var slot_num: int = int(s["slot"])
	var dev: int = _slot_pad(int(s["idx"]))
	var ch = s.get("chara")
	var in_veh: bool = s.get("car") != null or s.get("passenger") != null
	spd_lbl.visible = in_veh
	var raw_pr := ""
	var target_car = null
	if in_veh:
		spd_lbl.text = "%d km/h" % int(round(spd * 3.6))
	elif ch != null and is_instance_valid(ch) and not ch.is_knocked():
		target_car = seen[0] if not seen.is_empty() else _find_car(ch.p)
		if target_car != null and not is_instance_valid(target_car):
			target_car = null
		if target_car != null:
			if target_car == G.in_car or has_driver(target_car):
				if (target_car.riders[1] as Dictionary).is_empty() and not has_passenger(target_car) and G.coop_mgr.riding_as_passenger != target_car:
					raw_pr = String(Loc.t("coop_p2_ride"))
			elif target_car.flipped():
				raw_pr = String(Loc.t("coop_p2_flip"))
			else:
				raw_pr = String(Loc.t("coop_p2_drive") % String(target_car.spec.get("name", "")))
	if raw_pr == "":
		pbox.visible = false
		return
	var was_vis := pbox.visible
	var formatted := Controls.fill_for("<interact> " + raw_pr, dev, false, 20)
	if formatted != String(s.get("prompt_text", "")):
		s["prompt_text"] = formatted
		prt.text = formatted
		pbox.reset_size()
	pbox.visible = true
	var bsz: Vector2 = pbox.size
	var usz: Vector2 = ui.size
	if usz.x < 10.0 or usz.y < 10.0:
		usz = cell_rect_px(slot_num).size
	var gp = project_in_cell(slot_num, target_car.global_position + Vector3(0.0, 2.1, 0.0)) if target_car != null else null
	var want: Vector2
	if gp is Vector2:
		var lp: Vector2 = (gp as Vector2) - ui.global_position
		want = lp + Vector2(-bsz.x * 0.5, -bsz.y - 4.0)
	else:
		want = Vector2(usz.x * 0.5 - bsz.x * 0.5, usz.y - bsz.y - 68.0)
	want.x = clampf(want.x, 8.0, maxf(8.0, usz.x - bsz.x - 8.0))
	want.y = clampf(want.y, 8.0, maxf(8.0, usz.y - bsz.y - 40.0))
	pbox.position = want if not was_vis else pbox.position.lerp(want, 0.35)

## game.gd _clear_to, but from this player's own height (that one starts at player 1's feet, wherever they are)
func _clear_from(pp: Vector2, gy: float, yaw: float, dist: float, height: float) -> float:
	var from := Vector3(pp.x, gy + 1.6, pp.y)
	var to := Vector3(pp.x - sin(yaw) * dist, gy + height, pp.y - cos(yaw) * dist)
	var hit: Dictionary = G.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
	if hit.is_empty():
		return 1.0
	return clampf((from.distance_to(hit["position"]) - 0.7) / from.distance_to(to), 0.0, 1.0)

func _update_slot_cam(s: Dictionary, dt: float) -> void:
	var cam: Camera3D = s.get("cam")
	var ch = s.get("chara")
	if cam == null or not is_instance_valid(cam) or ch == null or not is_instance_valid(ch):
		return
	var c = s.get("car") if s.get("car") != null else s.get("passenger")
	var pp: Vector2 = _slot_pos(s)
	var dist := 9.0 if c != null else 5.2
	var yaw: float = float(s["cam_yaw"])
	var pitch: float = float(s["cam_pitch"])
	var height := maxf(0.45, 1.6 + dist * sin(pitch))
	var flat: float = dist * cos(pitch)
	var gy: float = c.global_position.y if (c != null and is_instance_valid(c)) else ch.global_position.y
	var pull: float = _clear_from(pp, gy, yaw, flat, height)
	var want := Vector3(pp.x - sin(yaw) * flat * pull, gy + 1.6 + (height - 1.6) * pull, pp.y - cos(yaw) * flat * pull)
	if want.y < MapData.height(Vector2(want.x, want.z)) + 0.5:
		want.y = MapData.height(Vector2(want.x, want.z)) + 0.5
	var cpos: Vector3 = (s["cam_pos"] as Vector3).lerp(want, 1.0 - exp(-12.0 * dt))
	s["cam_pos"] = cpos
	var sh: float = maxf(0.0, float(s["shake"]) - dt * 2.2)
	s["shake"] = sh
	var jit := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * sh
	var clook: Vector3 = (s["cam_look"] as Vector3).lerp(Vector3(pp.x, gy + 1.4, pp.y), 1.0 - exp(-14.0 * dt))
	s["cam_look"] = clook
	cam.position = cpos + jit
	cam.look_at(clook)
