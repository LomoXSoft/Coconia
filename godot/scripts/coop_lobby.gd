extends Control
## Local Split-Screen Join Lobby:
##   - Player 1 is pre-joined with whichever device (keyboard/mouse or specific gamepad) selected Local Split-Screen.
##   - Up to 3 additional players (J2..J4) press any button on their controller (or keyboard) to join in real time.
##   - Also exposes Start & Back controls via mouse, touch, or P1's accept/start/back buttons.

const MenuS = preload("res://scripts/menu.gd")
const CoopNetS = preload("res://scripts/coop_net.gd")
const PadronS = preload("res://scripts/padron.gd")

const KB2_KEYS := [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_KP_ENTER, KEY_KP_0, KEY_KP_1, KEY_KP_2, KEY_KP_4, KEY_KP_6]

var G
var active := false
var joined_devs: Array = []   # [p1_dev, p2_dev?, ...] where 99 = WASD+mouse, -1 = Arrow keys, >=0 = joypad id

var _on_start: Callable
var _on_cancel: Callable
var _open_msec := 0

var _center: CenterContainer
var _col: VBoxContainer
var _sub_lbl: Label
var _cards: Array = []
var _start_btn: Button
var _back_btn: Button

func setup(game) -> void:
	G = game
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	resized.connect(_fit)

func open(p1_dev: int, on_start: Callable, on_cancel := Callable()) -> void:
	_on_start = on_start
	_on_cancel = on_cancel
	joined_devs = [p1_dev]
	_open_msec = Time.get_ticks_msec()
	if not is_inside_tree() and G != null and G.hud != null:
		G.hud.root.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_to_front()
	for c in get_children():
		c.queue_free()
	_cards = []
	_build()
	active = true
	visible = true
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_refresh()
	_fit()
	_fit.call_deferred()

func close() -> void:
	if not active:
		return
	active = false
	visible = false

func try_join_device(dev: int) -> bool:
	if not active or joined_devs.size() >= 4 or dev in joined_devs:
		return false
	joined_devs.append(dev)
	Sfx.beep(660.0, 0.07, 1, -14.0)
	_refresh()
	return true

func leave_device(dev: int) -> bool:
	if not active:
		return false
	var at := joined_devs.find(dev)
	if at <= 0:
		return false
	joined_devs.remove_at(at)
	Sfx.beep(360.0, 0.06, 1, -16.0)
	_refresh()
	return true

func start_match() -> void:
	if not active or joined_devs.size() < 2:
		Sfx.beep(200.0, 0.1, 2, -14.0)
		return
	var devs := joined_devs.duplicate()
	Sfx.beep(760.0, 0.08, 1, -12.0)
	close()
	if _on_start.is_valid():
		_on_start.call(devs)

func _cancel() -> void:
	Sfx.beep(320.0, 0.06, 1, -16.0)
	close()
	if _on_cancel.is_valid():
		_on_cancel.call()

func _fit() -> void:
	if _center == null or _col == null or not is_inside_tree():
		return
	var room: Vector2 = size if (size.x > 10.0 and size.y > 10.0) else get_viewport_rect().size
	var need: Vector2 = _col.get_combined_minimum_size()
	var k: float = minf(1.0, minf(room.x * 0.94 / maxf(1.0, need.x), room.y * 0.92 / maxf(1.0, need.y)))
	_center.scale = Vector2(k, k)
	_center.size = room / k
	_center.position = Vector2.ZERO

func _box(bg: Color, border: Color, width: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(radius)
	return sb

func _btn(txt: String, on_press: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.custom_minimum_size = Vector2(300 if primary else 180, 58)
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_color_override("font_color", Color.WHITE if primary else MenuS.INK)
	b.add_theme_color_override("font_hover_color", Color.WHITE if primary else MenuS.ANIL)
	b.add_theme_color_override("font_disabled_color", Color(0.55, 0.52, 0.48))
	var bg := MenuS.ANIL if primary else Color("efe9da")
	b.add_theme_stylebox_override("normal", _box(bg, MenuS.INK, 2, 6))
	b.add_theme_stylebox_override("hover", _box(bg.lightened(0.12), MenuS.INK, 2, 6))
	b.add_theme_stylebox_override("pressed", _box(bg.darkened(0.12), MenuS.ALMAGRE, 2, 6))
	b.add_theme_stylebox_override("disabled", _box(Color("dcd6c8"), Color("a49c8e"), 2, 6))
	b.pressed.connect(on_press)
	return b

func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	_center = CenterContainer.new()
	add_child(_center)

	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 14)
	_col.minimum_size_changed.connect(_fit)
	_center.add_child(_col)

	var sheet := PanelContainer.new()
	var sb := _box(MenuS.LIME, MenuS.INK, 3, 10)
	sb.content_margin_left = 32
	sb.content_margin_right = 32
	sb.content_margin_top = 22
	sb.content_margin_bottom = 22
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 14
	sheet.add_theme_stylebox_override("panel", sb)
	sheet.custom_minimum_size = Vector2(1040, 0)
	_col.add_child(sheet)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	sheet.add_child(v)

	var title := Label.new()
	title.text = Loc.t("coop_split_t")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", MenuS.paint_font())
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", MenuS.INK)
	v.add_child(title)

	_sub_lbl = Label.new()
	_sub_lbl.text = Loc.t("coop_lobby_sub")
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub_lbl.custom_minimum_size = Vector2(960, 0)
	_sub_lbl.add_theme_font_size_override("font_size", 21)
	_sub_lbl.add_theme_color_override("font_color", MenuS.MUTED)
	v.add_child(_sub_lbl)

	if PadronS.on_phone() or OS.get_name() == "Android":
		var warn := Label.new()
		warn.text = Loc.t("coop_split_android_warn")
		warn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warn.custom_minimum_size = Vector2(960, 0)
		warn.add_theme_font_size_override("font_size", 17)
		warn.add_theme_color_override("font_color", MenuS.ALMAGRE)
		v.add_child(warn)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 16)
	v.add_child(grid)

	var colors: Array = CoopNetS.PEER_COLORS
	for i in range(4):
		var col_p: Color = colors[i % colors.size()]
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(478, 158)
		var csb := _box(Color("efe9da"), MenuS.INK, 2, 8)
		csb.content_margin_left = 16
		csb.content_margin_right = 16
		csb.content_margin_top = 12
		csb.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", csb)
		grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 8)
		card.add_child(cv)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 10)
		cv.add_child(top)

		var pill := Label.new()
		pill.text = "J%d" % (i + 1)
		pill.add_theme_font_size_override("font_size", 22)
		pill.add_theme_color_override("font_color", Color("fff6e0"))
		var psb := _box(col_p, MenuS.INK, 2, 5)
		psb.content_margin_left = 10; psb.content_margin_right = 10
		psb.content_margin_top = 2; psb.content_margin_bottom = 3
		pill.add_theme_stylebox_override("normal", psb)
		top.add_child(pill)

		var dev_lbl := Label.new()
		dev_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dev_lbl.clip_text = true
		dev_lbl.add_theme_font_size_override("font_size", 21)
		dev_lbl.add_theme_color_override("font_color", MenuS.INK)
		top.add_child(dev_lbl)

		var state_lbl := Label.new()
		state_lbl.add_theme_font_size_override("font_size", 18)
		top.add_child(state_lbl)

		var body := RichTextLabel.new()
		body.bbcode_enabled = true
		body.fit_content = true
		body.scroll_active = false
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.custom_minimum_size = Vector2(436, 0)
		body.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.size_flags_vertical = Control.SIZE_EXPAND_FILL
		body.add_theme_font_size_override("normal_font_size", 21)
		body.add_theme_color_override("default_color", MenuS.INK)
		cv.add_child(body)

		_cards.append({"card": card, "style": csb, "color": col_p, "dev": dev_lbl, "state": state_lbl, "body": body})

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 18)
	_start_btn = _btn(Loc.t("coop_lobby_start") % 1, start_match, true)
	_back_btn = _btn(Loc.t("m_back"), _cancel, false)
	actions.add_child(_start_btn)
	actions.add_child(_back_btn)
	v.add_child(actions)

func _refresh() -> void:
	var count := joined_devs.size()
	var can_start := count >= 2
	var has_kb := 99 in joined_devs
	var has_kb2 := -1 in joined_devs
	for i in range(4):
		var c: Dictionary = _cards[i]
		var csb: StyleBoxFlat = c["style"]
		var dev_lbl: Label = c["dev"]
		var state_lbl: Label = c["state"]
		var body: RichTextLabel = c["body"]
		if i < count:
			var dev: int = int(joined_devs[i])
			csb.bg_color = Color.WHITE
			csb.border_color = c["color"]
			csb.set_border_width_all(3)
			dev_lbl.text = Controls.device_label(dev)
			state_lbl.text = Loc.t("coop_lobby_ready")
			state_lbl.add_theme_color_override("font_color", Color("2b7a38"))
			var icons := Controls.fill_for("<interact>  <punch>  <handbrake>", dev, false, 30)
			var leave := ("\n[font_size=15][color=#7a6a58]%s[/color][/font_size]" % Loc.t("coop_lobby_leave_hint")) if i >= 1 else ""
			body.text = icons + leave
		else:
			csb.bg_color = Color("e8e2d3")
			csb.border_color = Color("b6ad9c")
			csb.set_border_width_all(2)
			dev_lbl.text = "—"
			state_lbl.text = ""
			var msg := String(Loc.t("coop_lobby_press"))
			if i == 1 and has_kb and not has_kb2:
				msg += "\n[font_size=15][color=#7a6a58]%s[/color][/font_size]" % Loc.t("coop_lobby_press_kb")
			body.text = "[color=#7a6a58]%s[/color]" % msg
	if _sub_lbl != null:
		_sub_lbl.text = Loc.t("coop_lobby_sub") if can_start else Loc.t("coop_lobby_need2")
	if _start_btn != null:
		_start_btn.disabled = not can_start
		_start_btn.text = Loc.t("coop_lobby_start") % count
	_fit.call_deferred()

func _unhandled_input(e: InputEvent) -> void:
	if not active:
		return
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		return
	if e is InputEventJoypadButton and e.pressed:
		if Time.get_ticks_msec() - _open_msec < 250:
			get_viewport().set_input_as_handled()
			return
		var dev: int = e.device
		var p1_dev: int = int(joined_devs[0]) if not joined_devs.is_empty() else 99
		if e.button_index == JOY_BUTTON_B:
			if dev == p1_dev:
				_cancel()
			elif dev in joined_devs:
				leave_device(dev)
			get_viewport().set_input_as_handled()
			return
		if not (dev in joined_devs):
			try_join_device(dev)
			get_viewport().set_input_as_handled()
			return
		if dev == p1_dev and (e.button_index == JOY_BUTTON_START or e.button_index == JOY_BUTTON_A) and joined_devs.size() >= 2:
			start_match()
			get_viewport().set_input_as_handled()
			return
		get_viewport().set_input_as_handled()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_F12:
			return
		if Time.get_ticks_msec() - _open_msec < 250:
			get_viewport().set_input_as_handled()
			return
		var p1_dev: int = int(joined_devs[0]) if not joined_devs.is_empty() else 99
		if e.physical_keycode == KEY_ESCAPE:
			if p1_dev == 99 or 99 in joined_devs:
				if p1_dev == 99:
					_cancel()
				else:
					leave_device(99)
				get_viewport().set_input_as_handled()
				return
		if e.physical_keycode == KEY_BACKSPACE:
			if joined_devs.find(99) >= 1:
				leave_device(99)
				get_viewport().set_input_as_handled()
				return
			if joined_devs.find(-1) >= 1:
				leave_device(-1)
				get_viewport().set_input_as_handled()
				return
		if not (99 in joined_devs):
			try_join_device(99)
			get_viewport().set_input_as_handled()
			return
		if p1_dev == 99 and (e.physical_keycode == KEY_ENTER or e.physical_keycode == KEY_SPACE) and joined_devs.size() >= 2:
			start_match()
			get_viewport().set_input_as_handled()
			return
		if (not (-1 in joined_devs)) and (e.physical_keycode in KB2_KEYS):
			try_join_device(-1)
			get_viewport().set_input_as_handled()
			return
		get_viewport().set_input_as_handled()
		return
	if e.is_action("m_up") or e.is_action("m_down") or e.is_action("m_left") or e.is_action("m_right") or e.is_action("m_accept") or e.is_action("m_back"):
		get_viewport().set_input_as_handled()
