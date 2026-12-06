extends Control
## Modal text-entry popup for Matritellus co-op (room codes, relay URLs, direct IPs).
## Works with physical keyboards, Android native virtual keyboard, Steam keyboard, mouse, touch, and gamepad.

const MenuS = preload("res://scripts/menu.gd")
const PadronS = preload("res://scripts/padron.gd")

const KEY_ROWS := [
	["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
	["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
	["A", "S", "D", "F", "G", "H", "J", "K", "L", "-"],
	["Z", "X", "C", "V", "B", "N", "M", ".", ":", "/"],
]

var G
var active := false
var _uppercase := false
var _max_len := 64
var _on_ok: Callable
var _on_cancel: Callable
var _center: Control
var _col: VBoxContainer
var _title_lbl: Label
var _hint_lbl: Label
var _edit: LineEdit
var _ok_btn: Button
var _cancel_btn: Button
var _first_key: Button
var _lift := 0.0

func setup(game) -> void:
	G = game
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	resized.connect(_fit)

func open(title: String, hint: String, initial: String, max_len: int, uppercase: bool, on_ok: Callable, on_cancel := Callable()) -> void:
	_uppercase = uppercase
	_max_len = maxi(1, max_len)
	_on_ok = on_ok
	_on_cancel = on_cancel
	if not is_inside_tree() and G != null and G.hud != null:
		G.hud.root.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_to_front()
	for c in get_children():
		c.queue_free()
	_build(title, hint, initial)
	active = true
	visible = true
	_lift = 0.0
	_fit()
	_fit.call_deferred()
	_focus_edit.call_deferred()

func close() -> void:
	if not active:
		return
	active = false
	visible = false
	if PadronS.on_phone():
		DisplayServer.virtual_keyboard_hide()

func _focus_edit() -> void:
	if not active or _edit == null or not is_inside_tree():
		return
	_edit.grab_focus()
	_edit.caret_column = _edit.text.length()
	if PadronS.on_phone():
		DisplayServer.virtual_keyboard_show(_edit.text, Rect2(), DisplayServer.KEYBOARD_TYPE_DEFAULT, _max_len)
	elif PadronS.under_steam() and Controls.pad:
		OS.shell_open("steam://open/keyboard")

func _fit() -> void:
	if _center == null or _col == null or not is_inside_tree():
		return
	var room: Vector2 = size if (size.x > 10.0 and size.y > 10.0) else get_viewport_rect().size
	var need: Vector2 = _col.get_combined_minimum_size()
	var k: float = minf(1.0, minf(room.x * 0.94 / maxf(1.0, need.x), room.y * 0.94 / maxf(1.0, need.y)))
	_center.scale = Vector2(k, k)
	_center.size = room / k
	_center.position = Vector2(0.0, -_lift)

func _process(delta: float) -> void:
	if not active or _center == null or _edit == null or not PadronS.on_phone():
		return
	var want := 0.0
	var kb: float = float(DisplayServer.virtual_keyboard_get_height())
	if kb > 0.0 and _edit.has_focus():
		var win: float = maxf(1.0, float(DisplayServer.window_get_size().y))
		var top: float = size.y - kb * size.y / win
		want = maxf(0.0, _edit.get_global_rect().end.y + _lift + 18.0 - top)
	if absf(want - _lift) > 0.5:
		_lift = lerpf(_lift, want, minf(1.0, delta * 12.0))
		_center.position.y = -_lift

func _box(bg: Color, border: Color, width: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(radius)
	return sb

func _build(title: String, hint: String, initial: String) -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	_center = center
	add_child(center)

	var col := VBoxContainer.new()
	_col = col
	col.add_theme_constant_override("separation", 12)
	center.add_child(col)

	var sheet := PanelContainer.new()
	var sb := _box(MenuS.LIME, MenuS.INK, 3, 6)
	sb.content_margin_left = 30
	sb.content_margin_right = 30
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	sheet.add_theme_stylebox_override("panel", sb)
	sheet.custom_minimum_size = Vector2(720, 0)
	col.add_child(sheet)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	sheet.add_child(v)

	_title_lbl = Label.new()
	_title_lbl.text = title
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_override("font", MenuS.paint_font())
	_title_lbl.add_theme_font_size_override("font_size", 36)
	_title_lbl.add_theme_color_override("font_color", MenuS.INK)
	v.add_child(_title_lbl)

	if hint != "":
		_hint_lbl = Label.new()
		_hint_lbl.text = hint
		_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_hint_lbl.custom_minimum_size = Vector2(640, 0)
		_hint_lbl.add_theme_font_size_override("font_size", 18)
		_hint_lbl.add_theme_color_override("font_color", MenuS.MUTED)
		v.add_child(_hint_lbl)

	_edit = LineEdit.new()
	_edit.max_length = _max_len
	_edit.text = initial.to_upper() if _uppercase else initial
	_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_edit.custom_minimum_size = Vector2(620, 54)
	_edit.add_theme_font_size_override("font_size", 28)
	_edit.add_theme_color_override("font_color", MenuS.INK)
	_edit.add_theme_color_override("caret_color", MenuS.ANIL)
	var field := _box(Color.WHITE, MenuS.ANIL, 2, 4)
	field.content_margin_left = 10
	field.content_margin_right = 10
	_edit.add_theme_stylebox_override("normal", field)
	_edit.add_theme_stylebox_override("focus", field)
	_edit.text_changed.connect(_on_changed)
	_edit.text_submitted.connect(func(_t): _submit())
	_edit.gui_input.connect(func(e: InputEvent):
		if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_A:
			_focus_edit())
	v.add_child(_edit)

	var keys_box := VBoxContainer.new()
	keys_box.add_theme_constant_override("separation", 5)
	keys_box.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(keys_box)
	_first_key = null
	for r in KEY_ROWS:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 5)
		for ch in r:
			var label: String = ch if _uppercase else ch.to_lower()
			var b := _key_btn(label, _type_char.bind(label))
			if _first_key == null:
				_first_key = b
			row.add_child(b)
		keys_box.add_child(row)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	var back_ch := _key_btn("⌫", _backspace, 90)
	var clr_btn := _key_btn(Loc.t("coop_clear"), _clear_text, 110)
	_ok_btn = _key_btn(Loc.t("coop_ok"), _submit, 170)
	_cancel_btn = _key_btn(Loc.t("m_back"), _cancel, 140)
	actions.add_child(back_ch)
	actions.add_child(clr_btn)
	actions.add_child(_ok_btn)
	actions.add_child(_cancel_btn)
	v.add_child(actions)

func _key_btn(txt: String, on_press: Callable, min_w := 50) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(min_w, 46)
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", MenuS.INK)
	b.add_theme_color_override("font_focus_color", MenuS.ANIL)
	b.add_theme_color_override("font_hover_color", MenuS.ANIL)
	b.add_theme_stylebox_override("normal", _box(Color("efe9da"), MenuS.INK, 2, 4))
	b.add_theme_stylebox_override("hover", _box(Color("e6dec8"), MenuS.ANIL, 2, 4))
	b.add_theme_stylebox_override("focus", _box(Color("f3e2b3"), MenuS.ANIL, 3, 4))
	b.add_theme_stylebox_override("pressed", _box(Color("d9ceb4"), MenuS.ALMAGRE, 2, 4))
	b.pressed.connect(func():
		Sfx.beep(660.0, 0.04, 1, -18.0)
		on_press.call())
	return b

func _on_changed(txt: String) -> void:
	if _uppercase:
		var up := txt.to_upper()
		if up != txt:
			var col := _edit.caret_column
			_edit.text = up
			_edit.caret_column = mini(col, up.length())

func _type_char(ch: String) -> void:
	if _edit == null or _edit.text.length() >= _max_len:
		return
	var pos := _edit.caret_column
	var t := _edit.text
	_edit.text = t.substr(0, pos) + ch + t.substr(pos)
	_edit.caret_column = pos + ch.length()
	if not PadronS.on_phone():
		_edit.grab_focus()

func _backspace() -> void:
	if _edit == null:
		return
	var pos := _edit.caret_column
	if pos > 0:
		var t := _edit.text
		_edit.text = t.substr(0, pos - 1) + t.substr(pos)
		_edit.caret_column = pos - 1
	if not PadronS.on_phone():
		_edit.grab_focus()

func _clear_text() -> void:
	if _edit != null:
		_edit.text = ""
		_edit.caret_column = 0
		if not PadronS.on_phone():
			_edit.grab_focus()

func _submit() -> void:
	var val := _edit.text.strip_edges() if _edit != null else ""
	if _uppercase:
		val = val.to_upper()
	close()
	if _on_ok.is_valid():
		_on_ok.call(val)

func _cancel() -> void:
	close()
	if _on_cancel.is_valid():
		_on_cancel.call()

func _unhandled_input(e: InputEvent) -> void:
	if not active:
		return
	if e.is_action_pressed("m_back") or e.is_action_pressed("ui_cancel") or (e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE):
		_cancel()
		get_viewport().set_input_as_handled()
		return
	if e is InputEventJoypadButton and e.pressed:
		if e.button_index == JOY_BUTTON_A:
			if PadronS.press_focused(self):
				get_viewport().set_input_as_handled()
			elif _first_key != null:
				_first_key.grab_focus()
				get_viewport().set_input_as_handled()
		elif e.button_index == JOY_BUTTON_X:
			_backspace()
			get_viewport().set_input_as_handled()
		elif e.button_index == JOY_BUTTON_START:
			_submit()
			get_viewport().set_input_as_handled()
		elif e.button_index == JOY_BUTTON_B:
			_cancel()
			get_viewport().set_input_as_handled()
	if e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouseButton or e is InputEventMouseMotion or e.is_action("m_up") or e.is_action("m_down") or e.is_action("m_left") or e.is_action("m_right") or e.is_action("m_accept"):
		get_viewport().set_input_as_handled()
