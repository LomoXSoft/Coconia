extends CanvasLayer
## All 2D interface, built in code: objective, timer, minimap, prompts, dialogue box, title cards, overlays.

const Minimap = preload("res://scripts/minimap.gd")
const Gauge = preload("res://scripts/gauge.gd")
const Bits = preload("res://scripts/hud_bits.gd")
const Portrait = preload("res://scripts/portrait.gd")
const INK := Color("4a3424")
const CREAM := Color("fff6e0")
const TERRA := Color("d9643a")
const GOLD := Color("f2b632")
const INDIGO := Color("3b5fa8")

var root: Control
var obj_tag: Label
var obj_text: Label
var timer_slot: Control
var timer_label: Label
var bottle_rects: Array = []
var counts: Label
var street_slot: Control
var street: Label
var speed_slot: Control
var speed: Label
var car_name: Label
var minimap: Control
var bigmap: Control
var prompt_slot: Control
var prompt: RichTextLabel
var prompt_bounds: Rect2 = Rect2()
var _split_hud := false
var _split_count := 2
var toast_slot: Control
var toast_label: RichTextLabel
var limit_slot: Control                # out of town: the count-down to turn back (limite.gd)
var limit_title: Label
var limit_count: Label
var limit_sub: Label
var _toast_t := 0.0
var card_box: Control
var fx                          # what speed, nitro and a wrecked car do to the edges of the screen (hud_bits.gd ScreenFx)
var heat_arc                    # how fed up the police are: an arc over the map (hud_bits.gd HeatArc)
var obj_box: Control            # the objective, top left
var obj_slot: Control           # ...and what holds it, and the map, in their corners: both slide off the left of the
var map_slot: Control           # screen while somebody is talking or a scene is playing, and back afterwards
var stowed := 0.0               # 0 in their places .. 1 put away
const STOW := 470               # how far to the left "away" is
const MAP_SIZE := 184           # the plate of the little map, in pixels (it was 226: it took up too much of the screen)
const MAP_REACH := 95.0         # how many metres round you it shows (it was 150: closer in now)
var _day_shown := ""
var _day_t := 0.0
var day_key := ""               # the day and the part of it (game.gd _tag): the leaf comes out when this changes
var street_box: Control
var _street_name := ""
var _street_tween: Tween
var phone_panel: Control
var tally: Array = []           # the counters on the slate: [icon, label] for money, saffron, Puntos Cívicos, tags
var _tally_was: Array = ["", "", "", ""]
var _tally_vals: Array = []     # the numbers it showed last (to say how much each has gone up or down)
var tally_slot: MarginContainer
var bare := false               # the Modo Chavisca: no calendar, no slate and no minimap (the user, 23 Nov 2026: "Aquí no
                                # hace falta saber la hora ni el dinero ni el azafrán que tienes. Ni tampoco el minimapa")
var _tally_tween: Tween
const TALLY_UP := -96           # where it waits, off the top of the screen
const TALLY_DOWN := 16
var dlg_bubble: Control
var dlg_pointer                 # its tail, reaching towards whoever is talking (hud_bits.gd Pointer)
var phone_face: Control         # the caller's photo, on the screen of the phone
var _phone_who := ""
var _phone_tween: Tween
var stamp_box: Control          # the rubber stamp that comes down when an errand is done
var fps_label: Label            # developer mode: the frames per second, in a corner
var stamp_text: Label
var _stamp_tween: Tween
var _stamp_wait := ""          # a stamp waiting for the screen to come back from black
var _card_tween: Tween
var _tilts: Array = []          # [control, degrees]: boxes that hang a little crooked
var radio_box                   # the car radio's front, with the station just tuned in and what is playing (hud_bits.gd CarRadio)
var radio_slot: MarginContainer
const RADIO_IN := -130          # where the radio waits, under the bottom of the screen...
const RADIO_OUT := 12           # ...and where it comes up to, between the map and the dials
var _radio_tween: Tween
var card_title: Label
var card_sub: RichTextLabel
var dlg_slot: Control
var dlg_name: Label
var dlg_tag: PanelContainer     # the speaker's name on a tab over the bubble's top left-hand edge (set_dlg_name)
var dlg_tag_text: Label
var dlg_top_pad: Control        # breathing room above the first line of dialogue when the speaker tag is shown
## (the user, 25 Nov 2026: "si puedes añadir la etiqueta con el nombre de quién habla a la burbuja de diálogo [...]
## Propón diseños"; of the three shown -- almagre, the sign-writer's letters on paper, the colour of what the speaker
## wears -- "Me quedo con la C": the speaker's own colour)
var _tag_col: Color = Color("d9643a")
var dlg_text: RichTextLabel
var dlg_key: RichTextLabel
var dlg_arrow: Control
var dlg_more: Control
var _heat_elite := -1
var dlg_ready := false       # the line on screen has been said in full: show the "go on" marker
var gauge: Control
var fade: ColorRect
var flash: ColorRect
var title_name: TextureRect           # the title screen's name, and its "press any button"
var title_press: Label
var fp_line: RichTextLabel      # through your own eyes, still: how to leave it, breathing slowly (game.gd _fp_ui)
var _fp_tw: Tween
var _title_tw: Tween
var _press_tw: Tween
var phone_slot: MarginContainer
var phone_name: Label
var phone_status: Label
var box_slot: Control
var box_you: ProgressBar
var box_foe: ProgressBar
var box_foe_name: Label
var box_info: Label
var box_aim: Label
var box_cue: Label
var box_controls: RichTextLabel
var overlay: Control
var ov_title: Label
var ov_logo: TextureRect
var ov_sub: Label
var ov_body: Label
var ov_foot: RichTextLabel
var play_ui: Control
var car_hints_slot: Control              # vehicle controls card shown after 5 s stationary in a car (non-touch only)
var car_hints_box: PanelContainer
var _car_hints_title: Label
var _car_hints_row1: HBoxContainer
var _car_hints_row2: HBoxContainer
var _car_idle_on := false
var _car_idle_fade := 0.0                # 0 normal HUD .. 1 HUD faded out (and controls shown on desktop/pad)
var _car_idle_turbo := false
var _car_idle_auto := false
var _car_idle_foot := false     # (standing still on foot: the card shows what you do on foot)
var _car_idle_sig := ""
var _hud_fade_nodes: Array = []
var heat_bar: ProgressBar
var heat_label: Label
var heat_fill: StyleBoxFlat
var suspicion_slot: Control
var suspicion_label: Label
var suspicion_bar: ProgressBar
var suspicion_fill: StyleBoxFlat
var meter_slot: Control         # a plain meter, top centre: how hot Javi's roast chicken still is (trabajos.gd)
var meter_label: Label
var meter_bar: ProgressBar
var meter_fill: StyleBoxFlat
var hp_bar: ProgressBar
var hp_fill: StyleBoxFlat
var bar_top: ColorRect
var bar_bottom: ColorRect
var story_box: Control
var story: Label
var story_hint: RichTextLabel
var creator_slot: Control
var creator_title: Label
var creator_text: Label
var creator_foot: Label
var creator_tabs: HBoxContainer
var creator_tab_boxes: Array = []      # [panel, label] for each page of the creator
## The creator's buttons (the user, 13 November 2026): no instructions written out; the button pictures by the page
## tabs say how to turn the page; at the foot, on Lustre "Siguiente", on Pintas "Volver" and "Así me quedo", each with
## the picture of its button; and curved arrows either side of the character, with theirs, say it can be turned.
signal creator_pick(what: String)      # a creator button clicked: "accept" | "back" | "random"
var creator_tab_l: TextureRect         # LB (on a pad) before the tabs...
var creator_tab_r: TextureRect         # ...RB (or Tab on the keyboard) after them
var creator_btns: HBoxContainer
var creator_rand: Button
var creator_back: Button
var creator_rows_box: VBoxContainer      # the rows (hidden while a shop's grid shows instead)
var creator_more_up: Button              # bouncing scroll arrows above/below creator rows when more options lie off-screen
var creator_more_dn: Button
var _creator_more_up := 0
var _creator_more_dn := 0
var shop_scroll: ScrollContainer         # a clothes shop's fitting room: every garment as a picture (show_shop_grid)
var shop_grid: GridContainer
var shop_cells: Array = []               # [{"btn", "icon", "name", "tag", "sb"}]
var shop_colour: HBoxContainer           # under the grid: ‹ the colour of what you try on › (LT / RT, Z / X, or a finger)
var shop_colour_sw: PanelContainer
var shop_colour_lab: Label
var shop_colour_keys: Array = []         # [left picture, right picture]
const SHOP_COLS := 4
var creator_next: Button
var creator_turn: Control              # the arrows round the character
var creator_turn_l: Array = []         # [arrow, button picture] on each side
var creator_turn_r: Array = []
var creator_drag: TextureRect          # the mouse, dragged (keyboard and mouse only)
var _creator_page := 0
var creator_panel: Control             # the creator's panel itself (what a finger presses there is its buttons)
const CREATOR_SIZE := Vector2(600, 620) # the panel, always this size (at 1280 x 720; 688 with twelve rows)
const CREATOR_ROWS := 10               # rows shown at a time; a longer page scrolls (the user, 28 Nov 2026: "Salen demasiadas opciones a la vez en el creador de personaje y casi se salen de la pantalla, pondría una o dos menos cada vez"; it was 12)
const CREATOR_ROW_H := 32
var creator_rows: Array = []           # each row: {"box", "name", "lt", "swatch", "value", "gt", "btn_row", "btn_val", "btn_prev", "btn_next"}
var _creator_said := ""                # what the rows say, as text (the self-test reads it)
var _creator_grab := Rect2()            # round the character and its arrows: a finger dragged there turns it

func _ready() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	play_ui = Control.new()
	play_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	play_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(play_ui)
	fp_line = _rich(22, Color("fff6e0"))
	fp_line.add_theme_color_override("font_outline_color", Color(0.12, 0.07, 0.03, 0.9))
	fp_line.add_theme_constant_override("outline_size", 8)
	fp_line.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	fp_line.offset_top = -92
	fp_line.offset_bottom = -52
	fp_line.visible = false
	root.add_child(fp_line)
	fx = Bits.ScreenFx.new()               # (first: everything else is drawn over it)
	play_ui.add_child(fx)

	# objective (top left) — the tag shows the day and the scripted moment, never a clock
	var op := _skinned("calendar")         # the errand, on a leaf of a desk calendar: the day on the añil band, rings along the top
	op.draw.connect(func(): Bits.rings(op))
	obj_box = op
	var ov := VBoxContainer.new()
	ov.add_theme_constant_override("separation", 4)
	obj_tag = _label(15, Color("fff6e0"))
	obj_text = _label(21, INK)
	obj_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	obj_text.custom_minimum_size = Vector2(360, 0)
	ov.add_child(obj_tag); ov.add_child(obj_text); op.add_child(ov)
	obj_slot = _slot(play_ui, op, Control.SIZE_SHRINK_BEGIN, Control.SIZE_SHRINK_BEGIN)

	# timer + bottles (top centre)
	var tp := _skinned("slate")
	var tv := VBoxContainer.new()
	timer_label = _label(46, CREAM)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 5)
	for i in range(6):
		var r := ColorRect.new()
		r.custom_minimum_size = Vector2(11, 24)
		hb.add_child(r)
		bottle_rects.append(r)
	tv.add_child(timer_label); tv.add_child(hb); tp.add_child(tv)
	timer_slot = _slot(play_ui, tp, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_BEGIN)
	timer_slot.visible = false

	# suspicion meter (top centre, below timer): used while tailing the kebab delivery van
	var sup := _panel(Color("f5ebd6f0"), 14, 3, INK)
	var suv := VBoxContainer.new()
	suv.alignment = BoxContainer.ALIGNMENT_CENTER
	suv.add_theme_constant_override("separation", 4)
	suspicion_label = _label(15, INK)
	suspicion_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	suspicion_label.text = Loc.t("sab_susp")
	var sub := _bar(210, GOLD)
	suspicion_bar = sub[0]
	suspicion_fill = sub[1]
	suspicion_bar.custom_minimum_size = Vector2(210, 14)
	suv.add_child(suspicion_label)
	suv.add_child(suspicion_bar)
	sup.add_child(suv)
	suspicion_slot = _slot(play_ui, sup, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_BEGIN, 16, 68)
	suspicion_slot.visible = false
	var mp := _panel(Color("f5ebd6f0"), 14, 3, INK)          # (the same look, in the same place)
	var mv := VBoxContainer.new()
	mv.alignment = BoxContainer.ALIGNMENT_CENTER
	mv.add_theme_constant_override("separation", 4)
	meter_label = _label(15, INK)
	meter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var mb := _bar(210, GOLD)
	meter_bar = mb[0]
	meter_fill = mb[1]
	meter_bar.custom_minimum_size = Vector2(210, 14)
	mv.add_child(meter_label)
	mv.add_child(meter_bar)
	mp.add_child(mv)
	meter_slot = _slot(play_ui, mp, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_BEGIN, 16, 68)
	meter_slot.visible = false

	# counters (top right)
	var cp := _skinned("slate")            # the tally, chalked up on the bar's slate
	counts = _label(19, Color("f4f0e4"))   # (the old line of text: kept for whoever reads it, never shown)
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 6)
	for kind in ["coin", "saffron", "pc", "spray"]:
		var pic = Bits.Icon.new(kind)
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var num := _label(20, Color("f4f0e4"))
		num.custom_minimum_size = Vector2(34, 0)
		# "+15", "-100": how much it has just gone up or down. It hangs under the slate, outside it, big and outlined
		var change := _label(30, Color("35f06a"))
		change.add_theme_color_override("font_outline_color", Color("1a120c"))
		change.add_theme_constant_override("outline_size", 10)
		change.mouse_filter = Control.MOUSE_FILTER_IGNORE
		change.visible = false
		play_ui.add_child(change)
		th.add_child(pic)
		th.add_child(num)
		if kind != "spray":
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(8, 0)
			th.add_child(gap)
		tally.append([pic, num, change])
	cp.add_child(th)
	tally_slot = _slot(play_ui, cp, Control.SIZE_SHRINK_END, Control.SIZE_SHRINK_BEGIN, 16, TALLY_UP)

	# heat: how fed up the local police are with you. It is drawn as an arc over the map (further down); the label and
	# the bar are kept, unseen, for whoever reads them.
	heat_label = _label(15, TERRA)
	var hb1 := _bar(170, GOLD)
	heat_bar = hb1[0]
	heat_fill = hb1[1]

	# street name (bottom centre)
	var sp := _skinned("tile")             # the name of the street, on a tile like the ones on the corners
	street = _label(18, Color("1e45a8"))
	sp.add_child(street)
	street_slot = _slot(play_ui, sp, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_END, 16)
	street_box = sp
	sp.modulate.a = 0.0                    # (it only comes up for a moment as you turn into a street)

	# speedometer (bottom right)
	speed = _label(40, INK)                # (kept, unseen, for whoever still sets them: the dashboard draws all of this itself)
	car_name = _label(14, TERRA)
	var hb2 := _bar(150, Color("5aa84f"))
	hp_bar = hb2[0]
	hp_fill = hb2[1]
	gauge = Gauge.new()
	speed_slot = _slot(play_ui, gauge, Control.SIZE_SHRINK_END, Control.SIZE_SHRINK_END, 10)
	speed_slot.visible = false

	# minimap (bottom left)
	# (a plate of painted ware: the map shows through a disc, turns with the camera, and the rim says where north is)
	var plate := Control.new()
	plate.custom_minimum_size = Vector2(MAP_SIZE, MAP_SIZE)
	var disc = Bits.Disc.new()
	disc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate.add_child(disc)
	minimap = Minimap.new()
	minimap.round = true
	minimap.radius = MAP_REACH
	minimap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	disc.add_child(minimap)
	var rim = Bits.PlateRim.new()
	rim.map = minimap
	rim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate.add_child(rim)
	heat_arc = Bits.HeatArc.new()
	heat_arc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plate.add_child(heat_arc)
	map_slot = _slot(play_ui, plate, Control.SIZE_SHRINK_BEGIN, Control.SIZE_SHRINK_END, 12)

	# prompt, toast
	# (a small tag that hangs by whoever or whatever it is about: over a neighbour's head, under your own car; the paper
	# white of the speech bubbles since 30 Nov 2026 -- the user: «siguen con ese bocadillo color amarillo IA que no me
	# gusta. Lo haremos del mismo color que los bocadillos de texto, tirando más a blanco»; it was a brass tag)
	var pb := make_prompt_bubble()
	prompt = pb["label"]
	prompt_slot = pb["panel"]
	play_ui.add_child(prompt_slot)
	var top := _skinned("bubble")                 # (what the game tells you: the bubbles' paper white too, ink on it -- it was fired clay)
	toast_label = _rich(21, INK)
	top.add_child(toast_label)
	toast_slot = _slot(play_ui, top, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_BEGIN, 16, 118)
	toast_slot.visible = false
	# over the menus too: play_ui comes before the menu in root, and "Guardao" from the pause went under it (the user,
	# 30 Nov 2026: «el mensaje de "guardao" salía detrás del menú de pausa y no se veía bien»)
	toast_slot.z_index = 20
	# out of town: TURN BACK and the seconds left, big and red (limite.gd)
	var lim := VBoxContainer.new()
	lim.add_theme_constant_override("separation", -6)
	limit_title = _label(34, Color("ff3b30"))
	limit_count = _label(92, Color("ff3b30"))
	limit_sub = _label(19, Color.WHITE)
	for l in [limit_title, limit_count, limit_sub]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_constant_override("outline_size", 12)
		l.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.02, 0.85))
		lim.add_child(l)
	limit_slot = _slot(play_ui, lim, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_BEGIN, 16, 190)
	limit_slot.visible = false

	# the car radio: when you change station (or the tune changes) the front of the radio slides up out of the bottom of
	# the screen, between the map and the dials, for a few seconds: the station's logo, who is playing and what. Then it
	# goes back down. Everything else about the stations is in the Agenda.
	radio_box = Bits.CarRadio.new()
	radio_slot = _slot(play_ui, radio_box, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_END, RADIO_IN)
	radio_box.modulate.a = 0.0

	# the mobile phone: slides up from the bottom when somebody rings. All screen, a thin dark rim, three buttons under it.
	var ph := PanelContainer.new()
	var body := StyleBoxFlat.new()
	body.bg_color = Color("17181c")
	body.border_color = Color("3d4048")
	body.set_border_width_all(2)
	body.set_corner_radius_all(26)
	body.content_margin_left = 8; body.content_margin_right = 8; body.content_margin_top = 9; body.content_margin_bottom = 7
	body.shadow_color = Color(0, 0, 0, 0.4)
	body.shadow_size = 8
	body.shadow_offset = Vector2(2, 6)
	ph.add_theme_stylebox_override("panel", body)
	phone_panel = ph
	var phv := VBoxContainer.new()
	phv.add_theme_constant_override("separation", 5)
	var screen := PanelContainer.new()
	var glass := StyleBoxFlat.new()
	glass.bg_color = Color("243b52")               # a wallpaper of evening sky
	glass.set_corner_radius_all(19)
	glass.content_margin_left = 8; glass.content_margin_right = 8; glass.content_margin_top = 4; glass.content_margin_bottom = 12
	screen.add_theme_stylebox_override("panel", glass)
	var scv := VBoxContainer.new()
	scv.add_theme_constant_override("separation", 5)
	scv.add_child(Bits.StatusBar.new())
	phone_face = Control.new()
	phone_face.custom_minimum_size = Vector2(158, 176)
	phone_face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	phone_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	phone_name = _label(22, Color.WHITE)
	phone_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	phone_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	phone_name.custom_minimum_size = Vector2(150, 0)
	phone_status = _label(13, Color("8fe3a4"))
	phone_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scv.add_child(phone_face); scv.add_child(phone_name); scv.add_child(phone_status); screen.add_child(scv)
	phv.add_child(screen)
	var nav = Bits.NavKeys.new()
	nav.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	phv.add_child(nav)
	ph.add_child(phv)
	phone_slot = _slot(play_ui, ph, Control.SIZE_SHRINK_END, Control.SIZE_SHRINK_END, -420)
	phone_slot.add_theme_constant_override("margin_right", 16)

	# boxing: your bar and his
	var bx := _skinned("paper")
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 14)
	box_aim = _label(17, INK)
	var b1 := _bar(230, Color("5aa84f"))
	box_you = b1[0]
	box_you.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var vs := _label(19, TERRA)
	vs.text = "VS"
	var b2 := _bar(230, Color("e23b3b"))
	box_foe = b2[0]
	box_foe.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box_foe.fill_mode = ProgressBar.FILL_END_TO_BEGIN
	box_foe_name = _label(17, INK)
	for c in [box_aim, box_you, vs, box_foe, box_foe_name]:
		bh.add_child(c)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 4)
	box_info = _label(15, TERRA)
	box_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(box_info)
	bv.add_child(bh)
	box_cue = _label(23, TERRA)
	box_cue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(box_cue)
	box_controls = _rich(15, INK)
	box_controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(box_controls)
	bx.add_child(bv)
	box_slot = _slot(play_ui, bx, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_BEGIN, 16, 12)
	box_slot.visible = false

	# moment / mission card
	card_box = _skinned("poster")
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", -2)
	card_sub = _rich(19, TERRA)
	card_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_title = _label(40, INK)
	card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var rule := ColorRect.new()                # a printer's rule between the two
	rule.color = Color(0.29, 0.2, 0.14, 0.55)
	rule.custom_minimum_size = Vector2(120, 2)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cv.add_child(card_sub); cv.add_child(rule); cv.add_child(card_title)
	card_box.add_child(cv)
	_slot(play_ui, card_box, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_BEGIN, 16, 150)
	_tilts.append([card_box, -2.5])
	card_box.modulate.a = 0.0

	# the stamp: comes down in the middle of the screen when an errand is done
	stamp_box = PanelContainer.new()
	var outer := StyleBoxFlat.new()
	outer.bg_color = Color(0.78, 0.1, 0.1, 0.06)
	outer.border_color = Color(0.78, 0.1, 0.1, 0.9)
	outer.set_border_width_all(7)
	outer.set_corner_radius_all(14)
	outer.set_content_margin_all(9)
	stamp_box.add_theme_stylebox_override("panel", outer)
	var inner_p := PanelContainer.new()
	var inner := StyleBoxFlat.new()
	inner.bg_color = Color(0, 0, 0, 0)
	inner.border_color = Color(0.78, 0.1, 0.1, 0.9)
	inner.set_border_width_all(2)
	inner.set_corner_radius_all(8)
	inner.content_margin_left = 26; inner.content_margin_right = 26; inner.content_margin_top = 0; inner.content_margin_bottom = 4
	inner_p.add_theme_stylebox_override("panel", inner)
	stamp_text = _label(70, Color(0.78, 0.1, 0.1, 0.92))
	inner_p.add_child(stamp_text)
	stamp_box.add_child(inner_p)
	_slot(play_ui, stamp_box, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_CENTER, 16, 150)
	_tilts.append([stamp_box, -10.0])
	stamp_box.modulate.a = 0.0
	_hud_fade_nodes = [fx, obj_slot, timer_slot, suspicion_slot, meter_slot, tally_slot, street_slot, speed_slot, map_slot, prompt_slot]

	# vehicle controls card: appears along the bottom after 5 s stationary inside a vehicle (desktop & gamepad only;
	# touch screens already have situational buttons so they only fade the HUD)
	car_hints_box = _skinned("paper")
	var chv := VBoxContainer.new()
	chv.add_theme_constant_override("separation", 7)
	_car_hints_title = _label(14, TERRA)
	_car_hints_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var ch_rule := ColorRect.new()
	ch_rule.color = Color(0.29, 0.2, 0.14, 0.25)
	ch_rule.custom_minimum_size = Vector2(220, 2)
	ch_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_car_hints_row1 = HBoxContainer.new()
	_car_hints_row1.alignment = BoxContainer.ALIGNMENT_CENTER
	_car_hints_row1.add_theme_constant_override("separation", 22)
	_car_hints_row2 = HBoxContainer.new()
	_car_hints_row2.alignment = BoxContainer.ALIGNMENT_CENTER
	_car_hints_row2.add_theme_constant_override("separation", 22)
	chv.add_child(_car_hints_title)
	chv.add_child(ch_rule)
	chv.add_child(_car_hints_row1)
	chv.add_child(_car_hints_row2)
	car_hints_box.add_child(chv)
	car_hints_slot = _slot(root, car_hints_box, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_END, 20)
	car_hints_box.modulate.a = 0.0
	car_hints_slot.visible = false

	# dialogue box
	var dp := _skinned("bubble")               # a bubble; its tail (below) points at whoever is talking
	dp.custom_minimum_size = Vector2(780, 140)
	dlg_bubble = dp
	var dv := VBoxContainer.new()
	dlg_top_pad = Control.new()
	dlg_top_pad.custom_minimum_size = Vector2(0, 14)
	dlg_top_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_top_pad.visible = false
	dlg_name = _label(22, TERRA)
	dlg_text = RichTextLabel.new()          # rich text, so names can be picked out in colour
	dlg_text.bbcode_enabled = true
	dlg_text.scroll_active = false
	dlg_text.fit_content = true
	dlg_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_text.add_theme_font_size_override("normal_font_size", 25)
	dlg_text.add_theme_color_override("default_color", INK)
	dlg_text.custom_minimum_size = Vector2(730, 74)
	dv.add_child(dlg_top_pad); dv.add_child(dlg_name); dv.add_child(dlg_text)
	# "go on": the button to press and an arrow that bobs, once the line has been said in full
	var more := HBoxContainer.new()
	more.alignment = BoxContainer.ALIGNMENT_END
	more.add_theme_constant_override("separation", 8)
	dlg_key = _rich(16, TERRA)
	dlg_arrow = Control.new()
	dlg_arrow.custom_minimum_size = Vector2(20, 16)
	dlg_arrow.draw.connect(func():
		var bob := sin(Time.get_ticks_msec() / 140.0) * 3.0
		dlg_arrow.draw_colored_polygon(PackedVector2Array([Vector2(2, 3 + bob), Vector2(18, 3 + bob), Vector2(10, 13 + bob)]), TERRA))
	more.add_child(dlg_key); more.add_child(dlg_arrow)
	dlg_more = more
	dv.add_child(more)
	dp.add_child(dv)
	# cinematic black bars (cutscenes); the dialogue box sits above them and outside play_ui so it works in cutscenes too
	bar_top = ColorRect.new()
	bar_top.color = Color.BLACK
	bar_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar_top)
	bar_bottom = ColorRect.new()
	bar_bottom.color = Color.BLACK
	bar_bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar_bottom)
	dlg_slot = _slot(root, dp, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_END, DLG_MARGIN)
	dlg_pointer = Bits.Pointer.new()
	dlg_pointer.bubble = dp
	dlg_slot.add_child(dlg_pointer)            # (inside the slot: shown and hidden with the bubble, drawn over its edge)
	dlg_pointer.top_level = true
	dlg_tag = PanelContainer.new()
	dlg_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_tag_text = _label(22, Color.WHITE)
	dlg_tag.add_child(dlg_tag_text)
	dlg_slot.add_child(dlg_tag)                # (after the tail: over the bubble's edge and over the tail's root)
	dlg_tag.top_level = true
	dlg_tag.visible = false
	dlg_slot.visible = false

	# big map
	bigmap = Minimap.new()
	bigmap.full = true
	bigmap.set_anchors_preset(Control.PRESET_FULL_RECT)
	bigmap.offset_left = 70; bigmap.offset_right = -70; bigmap.offset_top = 50; bigmap.offset_bottom = -50
	bigmap.visible = false
	bigmap.mouse_filter = Control.MOUSE_FILTER_IGNORE      # (its clicks and fingers are game.gd's, the map block of _unhandled_input:
	# a Control left at STOP took them all, and on a phone no row of the list could be tapped)
	root.add_child(bigmap)

	# the title over the town from the air: the name in a joined-up hand, and "press any button" at the foot
	title_name = TextureRect.new()                   # (no picture yet: the name is written in the sign-writer's letters, menu.gd)
	var title_word := Label.new()
	title_word.text = "Coconia"
	title_word.add_theme_font_override("font", preload("res://scripts/menu.gd").paint_font())
	title_word.add_theme_font_size_override("font_size", 132)
	title_word.add_theme_color_override("font_color", Color("fbf3df"))
	title_word.add_theme_color_override("font_outline_color", Color("3a2a1e"))
	title_word.add_theme_constant_override("outline_size", 16)
	title_word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_word.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_name.add_child(title_word)
	title_name.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_name.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_name.anchor_left = 0.18; title_name.anchor_right = 0.82
	title_name.anchor_top = 0.2; title_name.anchor_bottom = 0.42
	title_name.modulate.a = 0.0
	root.add_child(title_name)
	if Settings.lite:                            # (Matritellus Lite: the word on the name's corner, menu.gd)
		preload("res://scripts/menu.gd").lite_badge(title_name, 64)
	title_press = _label(28, Color("fff6e0"))
	title_press.add_theme_color_override("font_outline_color", Color(0.12, 0.07, 0.03, 0.9))
	title_press.add_theme_constant_override("outline_size", 10)
	title_press.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_press.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	title_press.offset_top = -120; title_press.offset_bottom = -70
	title_press.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_press.modulate.a = 0.0
	root.add_child(title_press)

	fps_label = _label(18, Color(0.6, 1.0, 0.6))
	fps_label.add_theme_color_override("font_outline_color", Color.BLACK)
	fps_label.add_theme_constant_override("outline_size", 6)
	fps_label.position = Vector2(12, 8)
	fps_label.visible = false
	root.add_child(fps_label)

	# fade to black (sleep) and the generic centre overlay (title, pause, fail, end of day)
	fade = ColorRect.new()
	fade.color = Color.BLACK
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.modulate.a = 0.0
	root.add_child(fade)
	# story text on black (prologue)
	story_box = VBoxContainer.new()
	story_box.add_theme_constant_override("separation", 30)
	story = _label(30, Color("fff6e0"))
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.custom_minimum_size = Vector2(820, 0)
	story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_hint = _rich(18, GOLD)
	story_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_box.add_child(story); story_box.add_child(story_hint)
	_slot(root, story_box, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_CENTER)
	story_box.visible = false

	# character creation panel (right-hand side). The user, 16 November 2026: no yellowish tint ("si usamos blancos usamos
	# blancos y si las letras son negras, negras"), and one size that never changes as you go through tabs and options
	# ("haz toda la interfaz más grande y que tenga un tamaño estable"): pure white, pure black, every row built once.
	var crp := _panel(Color.WHITE, 22, 4, Color.BLACK)
	(crp.get_theme_stylebox("panel") as StyleBoxFlat).shadow_color = Color(0, 0, 0, 0.35)
	(crp.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_top = 14
	(crp.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_bottom = 16
	(crp.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_left = 20
	(crp.get_theme_stylebox("panel") as StyleBoxFlat).content_margin_right = 20
	crp.custom_minimum_size = CREATOR_SIZE
	crp.clip_contents = true
	creator_panel = crp
	var crv := VBoxContainer.new()
	crv.add_theme_constant_override("separation", 8)
	creator_title = _label(36, Color.BLACK)
	creator_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	creator_text = _label(18, Color.BLACK)         # (no longer shown: the rows are below; it keeps what they say)
	creator_text.visible = false
	creator_foot = _label(15, Color.BLACK)
	creator_foot.visible = false
	creator_tabs = HBoxContainer.new()             # the two pages: the one you are on in black, the other in white
	creator_tabs.add_theme_constant_override("separation", 10)
	creator_tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	creator_tab_l = _icon_rect(36)
	creator_tab_r = _icon_rect(36)
	creator_tabs.add_child(creator_tab_l)
	creator_tabs.add_child(creator_tab_r)
	var cr_rule := ColorRect.new()                 # a black rule under the tabs
	cr_rule.color = Color.BLACK
	cr_rule.custom_minimum_size = Vector2(0, 3)
	creator_more_up = _creator_more_btn(true)
	var cr_rows := VBoxContainer.new()
	cr_rows.add_theme_constant_override("separation", 2)
	cr_rows.custom_minimum_size = Vector2(0, CREATOR_ROWS * (CREATOR_ROW_H + 2))
	cr_rows.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for i in range(CREATOR_ROWS):
		cr_rows.add_child(_creator_row(i))
	creator_rows_box = cr_rows
	creator_more_dn = _creator_more_btn(false)
	shop_scroll = ScrollContainer.new()            # (the fitting room's grid: in the rows' room, scrolling when it is longer)
	shop_scroll.custom_minimum_size = Vector2(0, CREATOR_ROWS * (CREATOR_ROW_H + 3) - 52)
	shop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shop_scroll.visible = false
	shop_grid = GridContainer.new()
	shop_grid.columns = SHOP_COLS
	shop_grid.add_theme_constant_override("h_separation", 8)
	shop_grid.add_theme_constant_override("v_separation", 8)
	shop_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_scroll.add_child(shop_grid)
	shop_colour = HBoxContainer.new()
	shop_colour.add_theme_constant_override("separation", 10)
	shop_colour.alignment = BoxContainer.ALIGNMENT_CENTER
	shop_colour.custom_minimum_size = Vector2(0, 42)
	shop_colour.visible = false
	for k in range(2):
		var b := Button.new()                    # (a click or a finger on either arrow does it too)
		b.focus_mode = Control.FOCUS_NONE
		b.flat = true
		b.text = "‹" if k == 0 else "›"
		b.add_theme_font_size_override("font_size", 30)
		b.add_theme_color_override("font_color", Color.BLACK)
		b.add_theme_color_override("font_hover_color", Color.BLACK)
		b.add_theme_color_override("font_pressed_color", Color.BLACK)
		var what: String = "col_prev" if k == 0 else "col_next"
		b.pressed.connect(func(): creator_pick.emit(what))
		var key := _icon_rect(30)
		if k == 0:
			shop_colour.add_child(key)
			shop_colour.add_child(b)
			shop_colour_sw = PanelContainer.new()
			var ss := StyleBoxFlat.new()
			ss.set_corner_radius_all(14)
			ss.border_color = Color.BLACK
			ss.set_border_width_all(2)
			shop_colour_sw.add_theme_stylebox_override("panel", ss)
			shop_colour_sw.custom_minimum_size = Vector2(28, 28)
			shop_colour_sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			shop_colour_lab = _label(20, Color.BLACK)
			shop_colour_lab.custom_minimum_size = Vector2(230, 0)
			shop_colour_lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			shop_colour.add_child(shop_colour_sw)
			shop_colour.add_child(shop_colour_lab)
		else:
			shop_colour.add_child(b)
			shop_colour.add_child(key)
		shop_colour_keys.append(key)
	creator_btns = HBoxContainer.new()
	creator_btns.add_theme_constant_override("separation", 10)
	creator_rand = _creator_button(false)
	var cr_spacer := Control.new()
	cr_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cr_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	creator_back = _creator_button(false)
	creator_next = _creator_button(true)
	creator_rand.pressed.connect(func(): creator_pick.emit("random"))
	creator_back.pressed.connect(func(): creator_pick.emit("back"))
	creator_next.pressed.connect(func(): creator_pick.emit("accept"))
	creator_btns.add_child(creator_rand)
	creator_btns.add_child(cr_spacer)
	creator_btns.add_child(creator_back)
	creator_btns.add_child(creator_next)
	crv.add_child(creator_title); crv.add_child(creator_tabs); crv.add_child(cr_rule); crv.add_child(creator_more_up); crv.add_child(cr_rows); crv.add_child(creator_more_dn); crv.add_child(shop_scroll); crv.add_child(shop_colour); crv.add_child(creator_text); crv.add_child(creator_foot); crv.add_child(creator_btns)
	crp.add_child(crv)
	creator_turn = Control.new()
	creator_turn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	creator_turn.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		var arrow := TextureRect.new()
		arrow.texture = load(Controls.ICONS + "rot_%s.png" % side)
		arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		arrow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		arrow.size = Vector2(84, 56)
		arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var key := _icon_rect(34)
		creator_turn.add_child(arrow)
		creator_turn.add_child(key)
		if side == "left":
			creator_turn_l = [arrow, key]
		else:
			creator_turn_r = [arrow, key]
	creator_drag = _icon_rect(34)
	creator_turn.add_child(creator_drag)
	creator_turn.visible = false
	root.add_child(creator_turn)
	creator_slot = _slot(root, crp, Control.SIZE_SHRINK_END, Control.SIZE_SHRINK_CENTER)
	creator_slot.add_theme_constant_override("margin_right", 28)
	creator_slot.visible = false

	flash = ColorRect.new()                 # a white flash (the title appearing)
	flash.color = Color.WHITE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.modulate.a = 0.0
	root.add_child(flash)
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dim := ColorRect.new()
	dim.color = Color(0.24, 0.16, 0.1, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var pan := _panel(CREAM, 34, 5)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	ov_logo = TextureRect.new()
	ov_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ov_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ov_logo.custom_minimum_size = Vector2(84, 84)
	ov_logo.visible = false
	vb.add_child(ov_logo)
	ov_title = _label(64, TERRA)
	ov_title.add_theme_color_override("font_outline_color", INK)
	ov_title.add_theme_constant_override("outline_size", 10)
	ov_sub = _label(24, INK)
	ov_body = _label(17, INK)
	ov_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ov_body.custom_minimum_size = Vector2(660, 0)
	ov_foot = _rich(22, TERRA)
	for l in [ov_title, ov_sub, ov_body, ov_foot]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(l)
	pan.add_child(vb)
	_slot(overlay, pan, Control.SIZE_SHRINK_CENTER, Control.SIZE_SHRINK_CENTER)
	overlay.visible = false
	root.add_child(overlay)

# ---------------- skins: what the boxes of the HUD are made of ----------------
# Painted here, pixel by pixel, once: a sheet of wrapping paper, a bar's slate in its wooden frame, a glazed street
# tile, fired clay. Each is a small picture stretched by its middle (a nine-patch), with its own shadow under it.
var _skins := {}

func _skin(kind: String) -> StyleBoxTexture:
	if _skins.has(kind):
		return _skins[kind]
	var n := 72
	var img := Image.create(n, n + 6, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind)
	var rad := 9.0 if kind == "slate" else (6.0 if kind in ["tile", "poster", "photo"] else (20.0 if kind == "bubble" else (8.0 if kind == "calendar" else (11.0 if kind == "pill" else 14.0))))
	for y in range(n + 6):
		for x in range(n):
			var px := Vector2(x + 0.5, y + 0.5)
			var q := (px - Vector2(n, n) / 2.0).abs() - (Vector2(n, n) / 2.0 - Vector2(rad, rad))
			var d := Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - rad      # < 0 inside the rounded box
			var qs := (px - Vector2(n, n) / 2.0 - Vector2(1.5, 5.0)).abs() - (Vector2(n, n) / 2.0 - Vector2(rad, rad))
			var ds := Vector2(maxf(qs.x, 0.0), maxf(qs.y, 0.0)).length() + minf(maxf(qs.x, qs.y), 0.0) - rad
			var col := Color(0.16, 0.1, 0.06, 0.34 * clampf(-ds / 3.0 + 0.3, 0.0, 1.0))                   # the shadow it throws
			if d < 0.0:
				var grain := rng.randf()
				var edge := -d                               # how far in from the rim
				match kind:
					"paper":            # wrapping paper: fibres, a soft fold of light, an inked rim and a faint second line
						col = Color(1.0, 0.962, 0.875, 0.95).darkened(grain * 0.045 + (0.05 if rng.randf() < 0.03 else 0.0))
						col = col.lightened(clampf(0.5 - px.y / n, 0.0, 1.0) * 0.06)
						if edge < 2.6:
							col = Color(0.29, 0.2, 0.14, 1.0)
						elif edge > 5.0 and edge < 5.9:
							col = col.darkened(0.2)
					"slate":            # the bar's slate: grey-green stone with chalk dust, in a wooden frame
						col = Color(0.13, 0.17, 0.16, 0.95).lightened(grain * 0.05 + (0.1 if rng.randf() < 0.02 else 0.0))
						if edge < 5.5:
							col = Color(0.5, 0.33, 0.18, 1.0).darkened(0.12 * sin(px.x * 0.9 + px.y * 0.25) + grain * 0.08)
							if edge < 1.0 or edge > 4.7:
								col = col.darkened(0.3)
					"tile":             # a street-name tile: white glaze, cobalt rim and inner line, a shine across it
						col = Color(0.97, 0.97, 0.94, 0.98).darkened(grain * 0.02)
						col = col.lightened(0.5 * clampf(1.0 - absf((px.x + px.y) - n * 0.55) / 7.0, 0.0, 1.0))
						if edge < 4.0:
							col = Color(0.12, 0.27, 0.66, 1.0).lightened(grain * 0.06)
						elif edge > 6.0 and edge < 7.2:
							col = Color(0.12, 0.27, 0.66, 1.0)
					"clay":             # fired clay, for what the game tells you
						col = Color(0.85, 0.39, 0.23, 0.96).darkened(grain * 0.06)
						col = col.lightened(clampf(0.45 - px.y / n, 0.0, 1.0) * 0.16)
						if edge < 2.4:
							col = Color(0.42, 0.17, 0.09, 1.0)
					"calendar":         # a leaf of a desk calendar: a band along the top (the day goes there), paper under it.
						# A Manchego plinth upside down: the band añil, the paper under it the bubbles' white (the user, 30 Nov
						# 2026: «zócalo manchego inverso. Lo coloreado azul y lo de abajo blanco»; it was red over cream)
						col = Color(1.0, 0.992, 0.955, 0.97).darkened(grain * 0.015)
						if px.y < 33.0:
							col = Color("3f5fae").darkened(grain * 0.07)
						elif px.y < 35.0:
							col = Color(0.29, 0.2, 0.14, 0.9)
						if edge < 2.6:
							col = Color(0.29, 0.2, 0.14, 1.0)
					"bubble":           # a speech bubble out of a tebeo: paper white, a fat ink line
						col = Color(1.0, 0.992, 0.955, 0.97).darkened(grain * 0.015)
						if edge < 3.2:
							col = Color(0.29, 0.2, 0.14, 1.0)
					"pill":             # the same paper for the small action tag, round at its height, a thinner line
						col = Color(1.0, 0.992, 0.955, 0.97).darkened(grain * 0.015)
						if edge < 2.4:
							col = Color(0.29, 0.2, 0.14, 1.0)
					"photo":            # a passport photo: white card, a hairline, the corner lifting a little
						col = Color(0.985, 0.98, 0.96, 1.0).darkened(grain * 0.02)
						if edge < 1.2:
							col = Color(0.55, 0.5, 0.45, 1.0)
					"poster":           # a fiestas poster: cream paper, a band of colour top and bottom, tape on the corners
						col = Color(1.0, 0.955, 0.84, 0.98).darkened(grain * 0.05)
						if px.y < 15.0 or px.y > n - 9.0:
							col = Color(0.8, 0.22, 0.16, 1.0).darkened(grain * 0.08)
						elif px.y < 18.0 or px.y > n - 12.0:
							col = Color(0.95, 0.72, 0.2, 1.0)
						if edge < 1.6:
							col = Color(0.29, 0.2, 0.14, 1.0)
						var tape := minf(absf((px.x + px.y) - 16.0), absf((n - px.x + px.y) - 16.0))      # across the two top corners
						if tape < 5.5:
							col = Color(0.93, 0.9, 0.7, 0.82).darkened(grain * 0.06)
					"gold":             # a brass tag, for the key to press
						col = Color(0.96, 0.72, 0.2, 0.97).darkened(grain * 0.04)
						col = col.lightened(clampf(0.5 - px.y / n, 0.0, 1.0) * 0.3)
						if edge < 2.4:
							col = Color(0.29, 0.2, 0.14, 1.0)
				if edge < 1.0:
					col.a *= clampf(edge + 0.2, 0.0, 1.0)        # soften the outline
			img.set_pixel(x, y, col)
	var sb := StyleBoxTexture.new()
	sb.texture = ImageTexture.create_from_image(img)
	var m := 22.0
	sb.texture_margin_left = m; sb.texture_margin_right = m; sb.texture_margin_top = m; sb.texture_margin_bottom = m + 6.0
	sb.content_margin_left = 18; sb.content_margin_right = 18; sb.content_margin_top = 8; sb.content_margin_bottom = 15
	if kind == "slate":
		sb.content_margin_top = 10; sb.content_margin_bottom = 17
	elif kind == "poster":
		sb.content_margin_top = 22; sb.content_margin_bottom = 20; sb.content_margin_left = 34; sb.content_margin_right = 34
	elif kind == "photo":
		sb.content_margin_left = 6; sb.content_margin_right = 6; sb.content_margin_top = 6; sb.content_margin_bottom = 12
	elif kind == "bubble":
		sb.content_margin_left = 22; sb.content_margin_right = 22; sb.content_margin_top = 12; sb.content_margin_bottom = 16
		sb.modulate_color = Color(1, 1, 1, 0.9)        # the box, not what is written in it
	elif kind == "pill":
		sb.texture_margin_left = 13.0; sb.texture_margin_right = 13.0; sb.texture_margin_top = 13.0; sb.texture_margin_bottom = 19.0
		sb.content_margin_left = 11; sb.content_margin_right = 11; sb.content_margin_top = 3; sb.content_margin_bottom = 10
		sb.modulate_color = Color(1, 1, 1, 0.9)
	elif kind == "calendar":
		sb.texture_margin_top = 36.0
		sb.content_margin_top = 13; sb.content_margin_bottom = 14
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	_skins[kind] = sb
	return sb

## a box made of one of those
func _skinned(kind: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _skin(kind))
	return p

func _panel(bg: Color, radius := 18, border := 3, border_col := INK) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border_col
	sb.set_border_width_all(border)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 18; sb.content_margin_right = 18; sb.content_margin_top = 6; sb.content_margin_bottom = 8
	sb.shadow_color = Color(0.29, 0.2, 0.14, 0.35)
	sb.shadow_size = 2
	sb.shadow_offset = Vector2(0, 4)
	p.add_theme_stylebox_override("panel", sb)
	return p

## A line of text that can carry the pictures of buttons (Controls.fill): it sizes itself to what it says, like a Label.
func _rich(font_size: int, color: Color) -> RichTextLabel:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("normal_font_size", font_size)
	l.add_theme_color_override("default_color", color)
	l.set_meta("font", font_size)
	return l

## puts a text with buttons in it into a rich line, the pictures as tall as its letters call for
func rt(l: RichTextLabel, text: String) -> void:
	var t := as_shown(l, text)
	if l.text != t:
		l.text = t

## the text as that line shows it (its pictures resized)
func as_shown(l: RichTextLabel, text: String) -> String:
	var h := int(round(float(l.get_meta("font", 18)) * 1.45))
	return text.replace("[img height=%d]" % Controls.ICON_H, "[img height=%d]" % h)

# ---------------- the title screen (game.gd _after_intro) ----------------
func title_reset() -> void:
	for t in [_title_tw, _press_tw]:
		if t != null:
			t.kill()
	title_name.modulate.a = 0.0
	title_press.modulate.a = 0.0

## the name comes in, slowly, rising a little as it does
func title_name_in() -> void:
	if _title_tw != null:
		_title_tw.kill()
	title_name.pivot_offset = title_name.size / 2.0
	title_name.scale = Vector2(0.96, 0.96)
	_title_tw = create_tween()
	_title_tw.tween_property(title_name, "modulate:a", 1.0, 1.6).set_ease(Tween.EASE_IN_OUT)
	_title_tw.parallel().tween_property(title_name, "scale", Vector2.ONE, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

## the line at the foot comes in and breathes, slowly, until a button is pressed
func title_press_in(touch: bool) -> void:
	title_press.text = Loc.t("t_press_touch") if touch else Loc.t("t_press_any")
	if _press_tw != null:
		_press_tw.kill()
	_press_tw = create_tween()
	_press_tw.tween_property(title_press, "modulate:a", 1.0, 0.9)
	_press_tw.tween_callback(func():
		_press_tw = create_tween().set_loops()
		_press_tw.tween_property(title_press, "modulate:a", 0.45, 1.1).set_trans(Tween.TRANS_SINE)
		_press_tw.tween_property(title_press, "modulate:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE))

## through your own eyes, standing still: the way out at the foot, coming in and breathing slowly; or gone
func fp_hint(on: bool, text := "") -> void:
	if not on:
		if fp_line.visible:
			if _fp_tw != null:
				_fp_tw.kill()
			fp_line.visible = false
		return
	rt(fp_line, "[center]%s[/center]" % text)
	if fp_line.visible:
		return
	fp_line.visible = true
	fp_line.modulate.a = 0.0
	if _fp_tw != null:
		_fp_tw.kill()
	_fp_tw = create_tween()
	_fp_tw.tween_property(fp_line, "modulate:a", 0.95, 1.4).set_trans(Tween.TRANS_SINE)
	_fp_tw.tween_callback(func():
		_fp_tw = create_tween().set_loops()
		_fp_tw.tween_property(fp_line, "modulate:a", 0.25, 1.8).set_trans(Tween.TRANS_SINE)
		_fp_tw.tween_property(fp_line, "modulate:a", 0.95, 1.8).set_trans(Tween.TRANS_SINE))

## both go
func title_out(secs := 0.6) -> void:
	for t in [_title_tw, _press_tw]:
		if t != null:
			t.kill()
	_title_tw = create_tween()
	_title_tw.tween_property(title_name, "modulate:a", 0.0, secs)
	_title_tw.parallel().tween_property(title_press, "modulate:a", 0.0, secs * 0.6)

func _label(font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l

## puts a widget in a full-screen margin wrapper so it hugs a corner/edge and resizes with its content
func _slot(parent: Control, w: Control, hflag: int, vflag: int, margin_bottom := 16, margin_top := 16) -> Control:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 16)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_top", margin_top)
	m.add_theme_constant_override("margin_bottom", margin_bottom)
	w.size_flags_horizontal = hflag
	w.size_flags_vertical = vflag
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(w)
	parent.add_child(m)
	return m

func _bar(width: int, fill_col: Color) -> Array:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.max_value = 1.0
	b.custom_minimum_size = Vector2(width, 12)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.29, 0.2, 0.14, 0.25)
	bg.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_col
	fill.set_corner_radius_all(6)
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fill)
	return [b, fill]

func set_heat(heat: float, chasing: bool, t: float, elite := false) -> void:
	if _heat_elite != int(elite):
		_heat_elite = int(elite)
		heat_label.text = Loc.t("heat_elite") if elite else Loc.t("heat")
		heat_label.add_theme_color_override("font_color", Color("2f8f55") if elite else Color("2f6bff"))
	heat_bar.value = heat / 100.0
	heat_arc.heat = heat / 100.0
	heat_arc.chasing = chasing
	heat_arc.elite = elite
	heat_fill.bg_color = (Color("2f6bff") if int(t * 5.0) % 2 == 0 else Color("e23b3b")) if chasing else GOLD

func set_suspicion(level: float, on: bool) -> void:
	if suspicion_slot == null:
		return
	suspicion_slot.visible = on
	if not on:
		return
	var k := clampf(level, 0.0, 1.0)
	suspicion_label.text = Loc.t("sab_susp")
	suspicion_bar.value = k
	if k >= 0.72:
		suspicion_fill.bg_color = Color("d93829")
	elif k >= 0.4:
		suspicion_fill.bg_color = Color("e88a2a")
	else:
		suspicion_fill.bg_color = GOLD

## A meter with its words over it, top centre (Javi's chicken going cold: trabajos.gd); `on` false hides it
func set_meter(text: String, level: float, colour: Color, on: bool) -> void:
	if meter_slot == null:
		return
	meter_slot.visible = on
	if not on:
		return
	meter_label.text = text
	meter_bar.value = clampf(level, 0.0, 1.0)
	meter_fill.bg_color = colour

## Who is talking: their name on a tab over the bubble's edge, the colour of what they wear (`colour`; null, a voice
## with no figure, leaves it almagre). dlg_name.text is always the name, though the label itself is no longer shown.
func set_dlg_name(who: String, colour = null) -> void:
	dlg_name.text = who
	_tag_col = colour if colour is Color else TERRA
	dress_tag()

func dress_tag() -> void:
	var on: bool = dlg_name.text != ""
	dlg_name.visible = false
	if dlg_top_pad != null:
		dlg_top_pad.visible = on
	dlg_tag.visible = on
	if not on:
		return
	var bg: Color = _tag_col
	var ink: Color = INK if bg.get_luminance() > 0.6 else Color.WHITE      # (a pale colour: dark letters)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = INK
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(18)
	sb.content_margin_left = 20; sb.content_margin_right = 20; sb.content_margin_top = 2; sb.content_margin_bottom = 4
	sb.shadow_color = Color(0.29, 0.2, 0.14, 0.35)
	sb.shadow_size = 2
	sb.shadow_offset = Vector2(0, 3)
	dlg_tag.add_theme_stylebox_override("panel", sb)
	dlg_tag_text.text = dlg_name.text
	dlg_tag_text.add_theme_color_override("font_color", ink)
	dlg_tag_text.add_theme_constant_override("outline_size", 3)       # (the letters a little fatter)
	dlg_tag_text.add_theme_color_override("font_outline_color", ink)
	dlg_tag.reset_size()

## where on the screen the tail of the bubble should point (Vector2), or null for a voice from nowhere
func set_dlg_point(at) -> void:
	dlg_pointer.at = at

## where the bubble points while you are on the phone: at the side of the phone if it stands beside the bubble, at its
## foot if it is up above
func phone_point() -> Vector2:
	if phone_panel.global_position.y + phone_panel.size.y < dlg_bubble.global_position.y:
		return phone_panel.global_position + Vector2(phone_panel.size.x / 2.0, phone_panel.size.y - 22.0)
	return phone_panel.global_position + Vector2(24.0, phone_panel.size.y * 0.72)

## The tally on the slate. It waits off the top of the screen; when a number changes it comes down, says by how much
## (green for more, red for less), stays a few seconds and goes back up.
## (`pc` below zero: nobody has told you about Puntos Cívicos yet, and their place on the slate stays empty)
func set_counts(money: int, saffron: int, pc: int, mine: int, walls: int) -> void:
	var vals := [money, saffron, maxi(pc, 0), maxi(mine, 0)]
	var now := ["%d €" % money, str(saffron), str(maxi(pc, 0)), "%d/%d" % [maxi(mine, 0), walls]]
	tally[1][0].visible = saffron >= 0          # (none in the Modo Chavisca)
	tally[1][1].visible = saffron >= 0
	tally[2][0].visible = pc >= 0
	tally[2][1].visible = pc >= 0
	tally[3][0].visible = mine >= 0             # (the walls: not until La Chiki has given you a spray, pintadas.gd)
	tally[3][1].visible = mine >= 0
	var first: bool = _tally_vals.is_empty()
	var moved := false
	for i in range(4):
		var num: Label = tally[i][1]
		num.text = now[i]
		_tally_was[i] = now[i]
		if first or vals[i] == _tally_vals[i]:
			continue
		moved = true
		var by: int = vals[i] - int(_tally_vals[i])
		var change: Label = tally[i][2]
		change.text = ("+%d" % by) if by > 0 else ("−%d" % -by)
		change.add_theme_color_override("font_color", Color("35f06a") if by > 0 else Color("ff3b30"))
		change.visible = true
		change.reset_size()
		change.pivot_offset = change.size / 2.0
		change.scale = Vector2(1.8, 1.8)               # it lands with a bounce
		var pop := change.create_tween()
		pop.tween_property(change, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if is_inside_tree():
			for part in [tally[i][0], num]:
				var c: Control = part
				c.pivot_offset = c.size / 2.0
				var tw := c.create_tween()
				tw.tween_property(c, "scale", Vector2(1.5, 1.5), 0.08)
				tw.tween_property(c, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tally_vals = vals
	if not moved or not is_inside_tree():
		return
	if _tally_tween != null:
		_tally_tween.kill()
	var from: int = tally_slot.get_theme_constant("margin_top")
	_tally_tween = create_tween()
	_tally_tween.tween_method(_tally_at, float(from), float(TALLY_DOWN), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tally_tween.tween_interval(3.2)
	if not tally_pinned():                       # (held down: it stays, and only the "+15" goes)
		_tally_tween.tween_method(_tally_at, float(TALLY_DOWN), float(TALLY_UP), 0.4).set_ease(Tween.EASE_IN)
	_tally_tween.tween_callback(func():
		for entry in tally:
			entry[2].visible = false)

func _tally_at(y: float) -> void:
	tally_slot.add_theme_constant_override("margin_top", int(y))

## The slate held down on the screen, not only when a number changes (the user, 30 Nov 2026: "cuando la cámara de
## standby en modo peatón se activa. Muestra el HUD de dinero, azafrán, P.C. - el menú de pausa también muestra este HUD
## (encima de la capa del menú de pausa)"): "standby" (on foot, set_car_idle) and "pause" (game.gd, while the pause
## menu is up: the slate goes over it, the last thing on the hud's root, and back among the rest afterwards).
var _tally_pins := {}

func tally_pinned() -> bool:
	return not _tally_pins.is_empty()

func tally_pin(who: String, on: bool) -> void:
	if on == _tally_pins.has(who):
		return
	if on:
		_tally_pins[who] = true
	else:
		_tally_pins.erase(who)
	var over: bool = _tally_pins.has("pause")
	var home: Node = root if over else play_ui
	if tally_slot.get_parent() != home:
		tally_slot.reparent(home, false)
		for entry in tally:
			(entry[2] as Control).reparent(home, false)
	if over:
		root.move_child(tally_slot, -1)
		for entry in tally:
			root.move_child(entry[2], -1)
	tally_slot.modulate.a = 1.0 if tally_pinned() else 1.0 - _car_idle_fade
	if _tally_tween != null:
		_tally_tween.kill()
	if not is_inside_tree():
		_tally_at(float(TALLY_DOWN if tally_pinned() else TALLY_UP))
		return
	var from: int = tally_slot.get_theme_constant("margin_top")
	_tally_tween = create_tween()
	if tally_pinned():
		_tally_tween.tween_method(_tally_at, float(from), float(TALLY_DOWN), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_tally_tween.tween_method(_tally_at, float(from), float(TALLY_UP), 0.4).set_ease(Tween.EASE_IN)
		_tally_tween.tween_callback(func():
			for entry in tally:
				entry[2].visible = false)

func set_hp(frac: float) -> void:
	gauge.hp = frac
	hp_bar.value = frac
	hp_fill.bg_color = Color("5aa84f") if frac > 0.5 else (Color("e8a23a") if frac > 0.25 else Color("e23b3b"))

func _process(dt: float) -> void:
	if fps_label.visible:
		fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	if ans_box != null and ans_box.visible:
		_place_answers()
	if _stamp_wait != "" and fade.modulate.a <= 0.05:
		stamp(_stamp_wait)
	for entry in tally:                           # the amounts just added or taken away hang under their own number
		var change: Label = entry[2]
		if change.visible:
			var pic: Control = entry[0]
			var num: Control = entry[1]
			var box: Control = tally_slot.get_child(0)
			var mid: float = (pic.global_position.x + num.global_position.x + num.size.x) / 2.0
			change.global_position = Vector2(mid - change.size.x / 2.0, box.global_position.y + box.size.y - 2.0)
	# While somebody is talking, or a scene is playing between its black bars, the map and the errand are of no use and
	# only take up room: off the screen they go, to the left, and back when it is over.
	for slot in [obj_slot, tally_slot, map_slot]:
		var hide_split: bool = _split_hud and (slot == tally_slot or (slot == map_slot and _split_count >= 3))
		var want_vis: bool = (not bare) and (not hide_split)
		if slot.visible != want_vis:
			slot.visible = want_vis
	if _split_hud:
		if speed_slot.visible:
			speed_slot.visible = false
		if street_slot.visible:
			street_slot.visible = false
		if radio_slot.visible:
			radio_slot.visible = false
		if car_hints_slot != null and car_hints_slot.visible:
			car_hints_slot.visible = false
	var away: bool = box_slot.visible or dlg_slot.visible or bar_top.offset_bottom > 1.0
	var was := stowed
	stowed = move_toward(stowed, 1.0 if away else 0.0, dt * 3.5)
	if stowed != was:
		var eased := stowed * stowed * (3.0 - 2.0 * stowed)
		for slot in [obj_slot, map_slot]:
			slot.add_theme_constant_override("margin_left", 16 - int(eased * STOW))
	# The leaf of the calendar is there while there is an errand on it. With nothing to do it is put away, and comes
	# out for a few seconds whenever the day moves on (a new morning, noon, evening...), to say so.
	var errand: bool = obj_text.text != ""
	if obj_text.visible != errand:
		obj_text.visible = errand
	var key: String = day_key if day_key != "" else obj_tag.text
	if key != _day_shown:
		_day_shown = key
		_day_t = 4.0
	_day_t = maxf(0.0, _day_t - dt)
	obj_box.modulate.a = move_toward(obj_box.modulate.a, 1.0 if (errand or _day_t > 0.0) else 0.0, dt * 2.5)
	for tilt in _tilts:
		var c: Control = tilt[0]
		if not is_equal_approx(c.rotation_degrees, tilt[1]):
			c.pivot_offset = c.size / 2.0
			c.rotation_degrees = tilt[1]
	if dlg_slot.visible:
		if dlg_tag.visible:                      # the name's tab: astride the bubble's top edge, at its left, a little askew
			dlg_tag.reset_size()
			dlg_tag.pivot_offset = dlg_tag.size / 2.0
			dlg_tag.rotation_degrees = -3.0
			dlg_tag.position = dlg_bubble.global_position + Vector2(34.0, -dlg_tag.size.y * 0.68)
		dlg_pointer.left = (dlg_tag.size.x + 34.0 + 46.0) if dlg_tag.visible else 70.0      # (the tail grows out clear of the tab)
		dlg_more.modulate.a = 1.0 if dlg_ready else 0.0
		var key_text: String = Loc.t("dlg_next")
		rt(dlg_key, key_text)
		dlg_arrow.queue_redraw()
	if creator_slot.visible and creator_rows_box.visible:
		if _creator_more_up > 0 and creator_more_up.visible:
			creator_more_up.queue_redraw()
		if _creator_more_dn > 0 and creator_more_dn.visible:
			creator_more_dn.queue_redraw()
	if story_box.visible:                        # the same for the story cards: the hint breathes
		story_hint.modulate.a = 0.6 + 0.4 * sin(Time.get_ticks_msec() / 260.0)
	if _toast_t > 0.0:
		_toast_t -= dt
		if _toast_t <= 0.0:
			toast_slot.visible = false
	# stationary-in-car idle mode: fade gameplay HUD out, and on non-touch show the full vehicle controls card
	var want_idle := 1.0 if _car_idle_on else 0.0
	var idle_rate := 2.2 if _car_idle_on else 6.0
	var prev_fade := _car_idle_fade
	_car_idle_fade = move_toward(_car_idle_fade, want_idle, dt * idle_rate)
	var show_hints: bool = (not _split_hud) and (not Touch.on) and _car_idle_fade > 0.01 and play_ui.visible and not bigmap.visible and not dlg_slot.visible and not overlay.visible and bar_top.offset_bottom <= 1.0
	if _car_idle_fade != prev_fade:
		var hud_a := 1.0 - _car_idle_fade
		for n in _hud_fade_nodes:
			(n as Control).modulate.a = 1.0 if (n == tally_slot and tally_pinned()) else hud_a
	if show_hints and _car_idle_on:
		refresh_car_hints()
	car_hints_slot.visible = show_hints
	car_hints_box.modulate.a = _car_idle_fade * 0.96 if show_hints else 0.0

## stationary inside a vehicle > 5 s: hides the gameplay HUD, and on non-touch shows every vehicle control
func set_car_idle(on: bool, has_turbo := false, has_autopilot := false, on_foot := false) -> void:
	_car_idle_on = on
	_car_idle_turbo = has_turbo
	_car_idle_auto = has_autopilot
	if on:
		_car_idle_foot = on_foot
	tally_pin("standby", on and on_foot)         # (on foot: the money, the saffron and the P.C. on the screen meanwhile)
	if on and not Touch.on:
		refresh_car_hints()

## builds/updates the vehicle controls card for the active input device, language, keybinds and car capabilities
func refresh_car_hints() -> void:
	if car_hints_slot == null or Touch.on:
		return
	var sig := "%s|%s|%s|%s|%s|%s|%s" % [Controls.pad, Controls.playstation(), Loc.lang, _car_idle_turbo, _car_idle_auto, str(Controls.keys), _car_idle_foot]
	if sig == _car_idle_sig:
		return
	_car_idle_sig = sig
	_car_hints_title.text = Loc.t("foot_ctrl_title" if _car_idle_foot else "car_ctrl_title")
	for row in [_car_hints_row1, _car_hints_row2]:
		for ch in row.get_children():
			row.remove_child(ch)
			ch.queue_free()
	if _car_idle_foot:                           # on foot (the user, 28 Nov 2026: standing still shows them, as in a car)
		for item in [[["left"] if Controls.pad else ["forward", "left", "back", "right"], Loc.t("foot_ctrl_walk")], [["run"], Loc.t("foot_ctrl_run")],
				[["handbrake"], Loc.t("foot_ctrl_jump")], [["interact"], Loc.t("foot_ctrl_use")], [["cam_mode"], Loc.t("car_ctrl_cam")]]:
			_car_hints_row1.add_child(_car_hint_chip(item[0], item[1]))
		for item in [[["punch"], Loc.t("foot_ctrl_punch")], [["inventory"], Loc.t("foot_ctrl_bag")], [["map"], Loc.t("foot_ctrl_map")], [["pause"], Loc.t("foot_ctrl_pause")]]:
			_car_hints_row2.add_child(_car_hint_chip(item[0], item[1]))
		return
	var row1: Array = [
		[["accel"] if Controls.pad else ["forward"], Loc.t("car_ctrl_accel")],
		[["brake"] if Controls.pad else ["back"], Loc.t("car_ctrl_brake")],
		[["left"] if Controls.pad else ["left", "right"], Loc.t("car_ctrl_steer")],
		[["handbrake"], Loc.t("car_ctrl_handbrake")],
	]
	if _car_idle_turbo:
		row1.append([["run"], Loc.t("car_ctrl_turbo")])
	elif _car_idle_auto:
		row1.append([["run"], Loc.t("car_ctrl_auto")])
	var row2: Array = [
		[["interact"], Loc.t("car_ctrl_exit")],
		[["radio"], Loc.t("car_ctrl_radio")],
		[["cam_mode"], Loc.t("car_ctrl_cam")],
		[["horn"], Loc.t("car_ctrl_horn")],
	]
	for item in row1:
		_car_hints_row1.add_child(_car_hint_chip(item[0], item[1]))
	for item in row2:
		_car_hints_row2.add_child(_car_hint_chip(item[0], item[1]))

func _car_hint_chip(actions: Array, text: String) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 5)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for a in actions:
		var act := String(a)
		var path := Controls.icon(act)
		if path != "":
			var ic := _icon_rect(26)
			_set_icon(ic, act)
			hb.add_child(ic)
		else:
			var pill := _panel(CREAM, 6, 2, INK)
			var sb := pill.get_theme_stylebox("panel") as StyleBoxFlat
			sb.content_margin_left = 7; sb.content_margin_right = 7; sb.content_margin_top = 1; sb.content_margin_bottom = 2
			sb.shadow_size = 0
			pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var gl := _label(14, INK)
			gl.text = Controls.glyph(act)
			pill.add_child(gl)
			hb.add_child(pill)
	var lb := _label(16, INK)
	lb.text = text
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(lb)
	return hb

## the calendar leaf out for a while, errand or not (a pitillo: you watch the clock go round, fumar.gd)
func show_day(seconds: float) -> void:
	_day_t = maxf(_day_t, seconds)

func set_objective(tag: String, text: String) -> void:
	obj_tag.text = tag
	obj_text.text = text

## the name of the street you have just turned into: up for a moment, then gone
func show_street(name: String) -> void:
	if name == _street_name:
		return
	_street_name = name
	if name == "":
		return
	street.text = name
	if _street_tween != null:
		_street_tween.kill()
	_street_tween = create_tween()
	_street_tween.tween_property(street_box, "modulate:a", 1.0, 0.25)
	_street_tween.tween_interval(2.6)
	_street_tween.tween_property(street_box, "modulate:a", 0.0, 0.8)

func set_bottles(n: int) -> void:
	for i in range(bottle_rects.size()):
		bottle_rects[i].color = Color("d8c53a") if i < n else Color(1, 1, 1, 0.18)

## out of town: turn back, `left` seconds to go
func show_limit(left: float) -> void:
	limit_title.text = Loc.t("limit_title")
	limit_sub.text = Loc.t("limit_sub")
	limit_count.text = str(maxi(0, int(ceil(left))))
	limit_count.modulate.a = 0.7 + 0.3 * sin(Time.get_ticks_msec() / 110.0)
	limit_slot.visible = true

func hide_limit() -> void:
	limit_slot.visible = false

## back to the title in the middle of a game (game.gd _leave_game): nothing of it left up
func quiet() -> void:
	toast_slot.visible = false
	_toast_t = 0.0
	timer_slot.visible = false
	speed_slot.visible = false
	dlg_slot.visible = false
	set_prompt("")
	hide_answers()
	hide_overlay()
	hide_story()
	hide_limit()
	phone(false)
	cine(false)
	if _card_tween != null:
		_card_tween.kill()
	card_box.modulate.a = 0.0

## low: at the foot of the screen, under the menu's wall, not on its title (a toast while the pause is up)
func toast(text: String, dur := 3.0, low := false) -> void:
	rt(toast_label, text)
	toast_label.get_parent().size_flags_vertical = Control.SIZE_SHRINK_END if low else Control.SIZE_SHRINK_BEGIN
	toast_slot.visible = true
	_toast_t = dur

## the station just tuned in ({} = the radio has been switched off: the card goes away)
func radio_card(st: Dictionary) -> void:
	if _radio_tween != null:
		_radio_tween.kill()
	_radio_tween = create_tween()
	var from: int = radio_slot.get_theme_constant("margin_bottom")
	if st.is_empty():
		_radio_tween.tween_method(_radio_at, float(from), float(RADIO_IN), 0.25).set_ease(Tween.EASE_IN)
		_radio_tween.tween_property(radio_box, "modulate:a", 0.0, 0.05)
		return
	var number: int = Ambience.stations.find(st) + 1
	Ambience.settle(number)                       # (its song may have ended while you were elsewhere: name the next one)
	var song: Array = Ambience.playing(st)
	if song[1] == "":                             # nothing with a name playing: the station's own, then
		radio_box.tune(st.get("logo"), String(st.get("name", "")), "", number, Ambience.stations.size())
	else:
		radio_box.tune(st.get("logo"), String(song[0]) if song[0] != "" else String(st.get("name", "")), String(song[1]), number, Ambience.stations.size())
	radio_box.modulate.a = 1.0
	var radio_out := float(RADIO_OUT)
	if car_hints_slot != null and car_hints_slot.visible:
		radio_out += maxf(car_hints_box.size.y, 100.0) + 18.0
	_radio_tween.tween_method(_radio_at, float(from), radio_out, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_radio_tween.tween_interval(4.0)
	_radio_tween.tween_method(_radio_at, radio_out, float(RADIO_IN), 0.4).set_ease(Tween.EASE_IN)
	_radio_tween.tween_property(radio_box, "modulate:a", 0.0, 0.05)

## how far out of the bottom of the screen the radio is (the street's name keeps above it)
func _radio_at(y: float) -> void:
	radio_slot.add_theme_constant_override("margin_bottom", int(y))
	street_slot.add_theme_constant_override("margin_bottom", maxi(16, int(y) + int(radio_box.SIZE.y) + 10))

func make_prompt_bubble() -> Dictionary:
	var pp := PanelContainer.new()
	var tag: StyleBoxTexture = _skin("pill")
	pp.add_theme_stylebox_override("panel", tag)
	pp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pp.visible = false
	var lbl := _rich(15, INK)
	pp.add_child(lbl)
	return {"panel": pp, "label": lbl}

func set_split_hud(on: bool, count := 2) -> void:
	_split_hud = on
	_split_count = clampi(count, 2, 4)
	if on:
		speed_slot.visible = false
		street_slot.visible = false
		tally_slot.visible = false
		radio_slot.visible = false
		if car_hints_slot != null:
			car_hints_slot.visible = false
		if _split_count >= 3:
			map_slot.visible = false
	else:
		prompt_bounds = Rect2()
		street_slot.visible = true
		radio_slot.visible = true
		tally_slot.visible = not bare
		map_slot.visible = not bare

## `at`: where on the screen the thing it is about is (null: nowhere in particular, so bottom centre);
## `below`: hang under that spot (your own feet, your own car) instead of over it (somebody's head)
func set_prompt(text: String, at = null, below := false) -> void:
	var was: bool = prompt_slot.visible
	prompt_slot.visible = text != ""
	var before := prompt.text
	rt(prompt, text)
	if prompt.text != before:
		prompt_slot.reset_size()
	if text == "":
		return
	var bounds := prompt_bounds if (prompt_bounds.size.x > 1.0 and prompt_bounds.size.y > 1.0) else Rect2(Vector2.ZERO, root.size)
	var size: Vector2 = prompt_slot.size
	var want: Vector2
	if at == null:
		want = Vector2(bounds.position.x + bounds.size.x * 0.5 - size.x * 0.5, bounds.end.y - (95.0 if _split_hud else 150.0))
	elif below:
		want = (at as Vector2) + Vector2(-size.x * 0.5, 30.0)
	else:
		want = (at as Vector2) + Vector2(-size.x * 0.5, -size.y - 4.0)
	var bot_pad := 42.0 if _split_hud else 60.0
	want.x = clampf(want.x, bounds.position.x + 8.0, maxf(bounds.position.x + 8.0, bounds.end.x - size.x - 8.0))
	want.y = clampf(want.y, bounds.position.y + 8.0, maxf(bounds.position.y + 8.0, bounds.end.y - size.y - bot_pad))
	prompt_slot.position = want if not was else prompt_slot.position.lerp(want, 0.35)      # it follows without trembling

func show_card(title: String, sub: String) -> void:
	card_title.text = title
	rt(card_sub, sub)
	card_sub.visible = sub != ""                 # (a mission's card is its title and nothing else: the day is in the corner)
	if _card_tween != null:
		_card_tween.kill()
	card_box.pivot_offset = card_box.size / 2.0
	card_box.scale = Vector2(1.7, 1.7)
	card_box.modulate.a = 0.0
	_card_tween = create_tween()               # slapped up on the wall, a little crooked; a few seconds, and it is gone
	_card_tween.tween_property(card_box, "modulate:a", 1.0, 0.16)
	_card_tween.parallel().tween_property(card_box, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_card_tween.tween_interval(3.2)
	_card_tween.tween_property(card_box, "modulate:a", 0.0, 0.6)
	_card_tween.parallel().tween_property(card_box, "scale", Vector2(0.92, 0.92), 0.6)

## thump: the rubber stamp. It is all the notice an errand done gets, with the money going up on the slate: so if the
## screen is still black (coming back from a scene) it waits, and comes down once you can see it.
func stamp(text: String) -> void:
	if fade.modulate.a > 0.05:
		_stamp_wait = text
		if _stamp_tween != null:                  # (one still up from before gives way to it)
			_stamp_tween.kill()
		stamp_box.modulate.a = 0.0
		return
	_stamp_wait = ""
	stamp_text.text = text
	if _stamp_tween != null:
		_stamp_tween.kill()
	stamp_box.pivot_offset = stamp_box.size / 2.0
	stamp_box.scale = Vector2(3.2, 3.2)
	stamp_box.modulate.a = 0.0
	_stamp_tween = create_tween()
	_stamp_tween.tween_property(stamp_box, "modulate:a", 1.0, 0.1)
	_stamp_tween.parallel().tween_property(stamp_box, "scale", Vector2.ONE, 0.16).set_ease(Tween.EASE_IN)
	_stamp_tween.tween_callback(func():
		Sfx.noise(0.14, -5.0)
		Sfx.beep(110.0, 0.12, 0, -8.0))
	_stamp_tween.tween_property(stamp_box, "scale", Vector2(1.08, 1.08), 0.05)
	_stamp_tween.tween_property(stamp_box, "scale", Vector2.ONE, 0.08)
	_stamp_tween.tween_interval(1.7)
	_stamp_tween.tween_property(stamp_box, "modulate:a", 0.0, 0.5)

func show_overlay(title: String, sub: String, body: String, foot: String, title_size := 64) -> void:
	ov_title.text = title
	ov_title.add_theme_font_size_override("font_size", title_size)
	ov_sub.text = sub
	ov_sub.visible = sub != ""
	ov_body.text = body
	rt(ov_foot, foot)
	overlay.visible = true

func hide_overlay() -> void:
	overlay.visible = false

const CINE_BAR := 46.0                 # (half what it was: the heads are big enough to frame as it is, the user, 15 Nov 2026)
const DLG_MARGIN := 56

var cine_on := false             # the black bars are down, or on their way down (game.in_cutscene)
func cine(on: bool) -> void:
	cine_on = on
	var tw := create_tween().set_parallel(true)
	tw.tween_property(bar_top, "offset_bottom", CINE_BAR if on else 0.0, 0.6)
	tw.tween_property(bar_bottom, "offset_top", -CINE_BAR if on else 0.0, 0.6)
	# the speech bubble rises clear of the bottom bar while it is down, and goes back after (it was sitting on the bar:
	# the user, 13 November 2026)
	var from := dlg_slot.get_theme_constant("margin_bottom")
	var to := int(CINE_BAR) + 14 if on else DLG_MARGIN
	tw.tween_method(func(v: float): dlg_slot.add_theme_constant_override("margin_bottom", int(v)), float(from), float(to), 0.6)

## the space the speech bubble keeps below it just now (more while the cinema bars are down)
func dlg_margin() -> int:
	return dlg_slot.get_theme_constant("margin_bottom")

func show_story(text: String, hint: String) -> void:
	story.text = text
	rt(story_hint, hint)
	story_box.visible = true
	story_box.modulate.a = 0.0
	create_tween().tween_property(story_box, "modulate:a", 1.0, 0.5)

func hide_story() -> void:
	story_box.visible = false

## The creator: `rows` is one {"name", "value", "colour" (a colour to show beside the value, or null), "off" (true: it
## does not apply, as a cap's colour with no cap)} for each option on page `tab`; `at` the one the cursor is on (from 0).
## The tabs are not a row the cursor goes to: the page only turns with the shoulder buttons, Tab, or Siguiente/Volver
## (the user, 16 November 2026).
func show_creator(title: String, rows: Array, tabs: Array = [], tab := 0, at := 0, more_up := 0, more_dn := 0) -> void:
	while creator_tab_boxes.size() < tabs.size():
		var box := PanelContainer.new()
		box.custom_minimum_size = Vector2(176, 46)
		var lab := _label(24, Color.BLACK)
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		box.add_child(lab)
		var tap := Button.new()                  # (shoulder buttons, Tab, click or finger turns the page)
		tap.flat = true
		tap.focus_mode = Control.FOCUS_NONE
		tap.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state in ["normal", "hover", "pressed", "focus"]:
			tap.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var page := creator_tab_boxes.size()
		tap.pressed.connect(func(): creator_pick.emit("tab_%d" % page))
		box.add_child(tap)
		creator_tabs.add_child(box)
		creator_tab_boxes.append([box, lab, tap])
	creator_tabs.visible = not tabs.is_empty()
	for i in range(mini(creator_tab_boxes.size(), tabs.size())):
		var here := i == tab
		(creator_tab_boxes[i][2] as Button).mouse_filter = Control.MOUSE_FILTER_STOP
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color.BLACK if here else Color.WHITE
		sb.set_corner_radius_all(10)
		sb.border_color = Color.BLACK
		sb.set_border_width_all(3)
		sb.content_margin_left = 14; sb.content_margin_right = 14; sb.content_margin_top = 4; sb.content_margin_bottom = 4
		(creator_tab_boxes[i][0] as PanelContainer).add_theme_stylebox_override("panel", sb)
		var lab2: Label = creator_tab_boxes[i][1]
		lab2.text = String(tabs[i])
		lab2.add_theme_color_override("font_color", Color.WHITE if here else Color.BLACK)
	creator_title.text = title
	_creator_more_up = maxi(0, more_up)
	_creator_more_dn = maxi(0, more_dn)
	for pair in [[creator_more_up, _creator_more_up], [creator_more_dn, _creator_more_dn]]:
		var mb: Button = pair[0]
		var mc: int = pair[1]
		mb.visible = true
		mb.modulate.a = 1.0 if mc > 0 else 0.0
		mb.mouse_filter = Control.MOUSE_FILTER_STOP if mc > 0 else Control.MOUSE_FILTER_IGNORE
		mb.queue_redraw()
	var said := ""
	for i in range(creator_rows.size()):
		var r: Dictionary = creator_rows[i]
		var box: PanelContainer = r["box"]
		if i >= rows.size():
			box.modulate.a = 0.0                    # (an empty row keeps its room: the panel never changes size)
			(r["btn_row"] as Button).mouse_filter = Control.MOUSE_FILTER_IGNORE
			(r["btn_val"] as Button).mouse_filter = Control.MOUSE_FILTER_IGNORE
			(r["btn_prev"] as Button).mouse_filter = Control.MOUSE_FILTER_IGNORE
			(r["btn_next"] as Button).mouse_filter = Control.MOUSE_FILTER_IGNORE
			continue
		box.modulate.a = 1.0
		var row: Dictionary = rows[i]
		var here := i == at
		var ink := Color.WHITE if here else Color.BLACK
		(box.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color.BLACK if here else Color.WHITE
		(r["name"] as Label).text = String(row["name"])
		(r["value"] as Label).text = String(row["value"])
		for k in ["name", "lt", "value", "gt"]:
			(r[k] as Label).add_theme_color_override("font_color", ink)
		var off: bool = row.get("off", false)          # (nothing to change there: no arrows, the letters as black as the rest)
		(r["lt"] as Label).modulate.a = 0.0 if off else 1.0
		(r["gt"] as Label).modulate.a = 0.0 if off else 1.0
		var row_hit := Control.MOUSE_FILTER_STOP
		var arr_hit := Control.MOUSE_FILTER_IGNORE if off else Control.MOUSE_FILTER_STOP
		(r["btn_row"] as Button).mouse_filter = row_hit
		(r["btn_val"] as Button).mouse_filter = row_hit
		(r["btn_prev"] as Button).mouse_filter = arr_hit
		(r["btn_next"] as Button).mouse_filter = arr_hit
		var sw: PanelContainer = r["swatch"]
		var colour = row.get("colour")
		sw.modulate.a = 1.0 if (colour != null and not off) else 0.0      # (hidden, it keeps its room: the arrows never move)
		if sw.modulate.a > 0.0:
			var ss := sw.get_theme_stylebox("panel") as StyleBoxFlat
			if colour is Array:                   # two colours (the red-and-gold ribbon): the first inside, the second round it
				ss.bg_color = colour[0]
				ss.border_color = colour[1]
				ss.set_border_width_all(5)
			else:
				ss.bg_color = colour
				ss.border_color = Color.WHITE if here else Color.BLACK
				ss.set_border_width_all(2)
		said += String(row["name"]) + ": " + String(row["value"]) + "\n"
	_creator_said = said
	creator_text.text = said
	_creator_controls(tab)
	creator_slot.visible = true

## what the creator's rows say now, as text
func creator_shown() -> String:
	return _creator_said

func _touch_hit_btn(what: String) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for state in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	b.pressed.connect(func(): creator_pick.emit(what))
	return b

func _creator_more_btn(up: bool) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.custom_minimum_size = Vector2(0, 20)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for state in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	b.pressed.connect(func(): creator_pick.emit("scroll_up" if up else "scroll_down"))
	b.draw.connect(func():
		var count: int = _creator_more_up if up else _creator_more_dn
		if count <= 0:
			return
		var font := ThemeDB.fallback_font
		var txt: String = Loc.t("c_more") % count
		var fs := 14
		var tw: float = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var cx: float = b.size.x * 0.5
		var cy: float = b.size.y * 0.5
		var bob: float = sin(Time.get_ticks_msec() / 160.0) * 2.2 * (-1.0 if up else 1.0)
		b.draw_string(font, Vector2(cx - tw * 0.5, cy + fs * 0.35), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
		for side in [-1.0, 1.0]:
			var ax: float = cx + float(side) * (tw * 0.5 + 18.0)
			var pts := PackedVector2Array([
				Vector2(ax - 7.0, cy + (3.5 if up else -4.5) + bob),
				Vector2(ax + 7.0, cy + (3.5 if up else -4.5) + bob),
				Vector2(ax, cy + (-5.5 if up else 4.5) + bob),
			])
			b.draw_colored_polygon(pts, TERRA))
	return b

## one row of the creator: the name on the left; on the right, in a box of its own width, ‹ the value ›, with a sample
## of the colour when the option is one
func _creator_row(idx: int) -> PanelContainer:
	var box := PanelContainer.new()
	box.custom_minimum_size = Vector2(0, CREATOR_ROW_H)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color.WHITE
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 12; sb.content_margin_right = 8
	box.add_theme_stylebox_override("panel", sb)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	box.add_child(hb)
	var nm := _label(22, Color.BLACK)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var lt := _label(26, Color.BLACK)
	lt.text = "‹"
	lt.custom_minimum_size = Vector2(22, CREATOR_ROW_H)
	lt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var swatch := PanelContainer.new()
	swatch.custom_minimum_size = Vector2(24, 24)
	swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ss := StyleBoxFlat.new()
	ss.set_corner_radius_all(5)
	ss.set_border_width_all(2)
	swatch.add_theme_stylebox_override("panel", ss)
	var value := _label(22, Color.BLACK)
	value.custom_minimum_size = Vector2(194, 0)
	value.clip_text = true
	value.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var gt := _label(26, Color.BLACK)
	gt.text = "›"
	gt.custom_minimum_size = Vector2(22, CREATOR_ROW_H)
	gt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var btn_row := _touch_hit_btn("row_%d" % idx)
	var btn_val := _touch_hit_btn("row_val_%d" % idx)
	var btn_prev := _touch_hit_btn("row_prev_%d" % idx)
	var btn_next := _touch_hit_btn("row_next_%d" % idx)
	btn_prev.offset_left = -8; btn_prev.offset_right = 8
	btn_next.offset_left = -8; btn_next.offset_right = 8
	nm.add_child(btn_row)
	value.add_child(btn_val)
	lt.add_child(btn_prev)
	gt.add_child(btn_next)
	for c in [nm, lt, swatch, value, gt]:
		hb.add_child(c)
	creator_rows.append({"box": box, "name": nm, "lt": lt, "swatch": swatch, "value": value, "gt": gt,
		"btn_row": btn_row, "btn_val": btn_val, "btn_prev": btn_prev, "btn_next": btn_next})
	return box

func hide_creator() -> void:
	creator_slot.visible = false
	creator_turn.visible = false
	creator_tabs.visible = true
	creator_more_up.visible = false
	creator_more_dn.visible = false
	shop_scroll.visible = false
	shop_colour.visible = false
	creator_rows_box.visible = true

## A clothes shop's fitting room (game.gd open_shop_ropa; the user, 23 Nov 2026: "En vez de un selector de dos flechas
## mejor que para seleccionar la ropa salgan los iconos de todo lo disponible (si ocupa más del espacio disponible que
## se pueda hacer scroll)"): the creator's panel with a grid of pictures in place of its rows, the one you have on in
## black. `cells`: [{"name", "tag", "icon" (a texture or null)}]; a click on one sends "pick_<n>" (creator_pick).
func show_shop_grid(title: String, cells: Array, at: int, buy: String, leave: String, colour := {}) -> void:
	show_creator(title, [], [], 1, 0)
	creator_tabs.visible = false
	creator_more_up.visible = false
	creator_more_dn.visible = false
	creator_rand.visible = false
	creator_back.visible = true
	creator_back.text = leave
	creator_next.text = buy
	creator_rows_box.visible = false
	shop_scroll.visible = true
	shop_colour.visible = not colour.is_empty()          # {"name", "colour" (a Color, or null: this one comes in its own)}
	if shop_colour.visible:
		shop_colour_lab.text = String(colour.get("name", ""))
		var c = colour.get("colour")
		shop_colour_sw.modulate.a = 1.0 if c != null else 0.0
		if c != null:
			(shop_colour_sw.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = c
		_set_icon(shop_colour_keys[0], "col_prev")
		_set_icon(shop_colour_keys[1], "col_next")
	while shop_cells.size() < cells.size():
		var k := shop_cells.size()
		var btn := Button.new()
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size = Vector2(126, 160)
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(10)
		sb.border_color = Color.BLACK
		sb.set_border_width_all(2)
		for state in ["normal", "hover", "pressed", "focus"]:
			btn.add_theme_stylebox_override(state, sb)
		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.add_theme_constant_override("separation", 0)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(0, 112)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var nm := _label(15, Color.BLACK)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tag := _label(14, Color.BLACK)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(icon)
		v.add_child(nm)
		v.add_child(tag)
		btn.add_child(v)
		btn.pressed.connect(func(): creator_pick.emit("pick_%d" % k))
		shop_grid.add_child(btn)
		shop_cells.append({"btn": btn, "icon": icon, "name": nm, "tag": tag, "sb": sb})
	var said := ""
	for i in range(shop_cells.size()):
		var c: Dictionary = shop_cells[i]
		(c["btn"] as Button).visible = i < cells.size()
		if i >= cells.size():
			continue
		var here := i == at
		var ink := Color.WHITE if here else Color.BLACK
		(c["sb"] as StyleBoxFlat).bg_color = Color.BLACK if here else Color.WHITE
		(c["name"] as Label).text = String(cells[i]["name"])
		(c["tag"] as Label).text = String(cells[i]["tag"])
		(c["name"] as Label).add_theme_color_override("font_color", ink)
		(c["tag"] as Label).add_theme_color_override("font_color", ink)
		if cells[i].get("icon") != null:
			(c["icon"] as TextureRect).texture = cells[i]["icon"]
		said += "%s: %s\n" % [cells[i]["name"], cells[i]["tag"]]
	_creator_said = said
	if at >= 0 and at < cells.size():
		shop_scroll.ensure_control_visible.call_deferred(shop_cells[at]["btn"])

## one picture of the grid, when it is drawn (they come a few at a time)
func shop_grid_icon(i: int, tex: Texture2D) -> void:
	if i >= 0 and i < shop_cells.size():
		(shop_cells[i]["icon"] as TextureRect).texture = tex

## The wardrobe at home (game.gd _open_armario): the creator's panel, with no pages, its rows what you can put on.
## Volver puts back what you had on; Me lo pongo keeps it.
func show_wardrobe(title: String, rows: Array, at := 0) -> void:
	show_creator(title, rows, [], 1, at)
	creator_tabs.visible = false
	creator_rand.visible = false
	creator_back.visible = true
	creator_back.text = Loc.t("c_back")
	creator_next.text = Loc.t("arm_wear")

## a picture of a button, `h` pixels tall (its width follows the picture)
func _icon_rect(h: int) -> TextureRect:
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.set_meta("h", h)
	return r

## shows the picture of the button for this action in r (or nothing, if it has none: on a touch screen)
func _set_icon(r: TextureRect, action: String) -> void:
	var path := Controls.icon(action) if action != "" else ""
	var tex: Texture2D = load(path) if path != "" else null
	r.texture = tex
	r.visible = tex != null
	if tex != null:
		var h: float = float(r.get_meta("h", 30))
		r.custom_minimum_size = Vector2(h * tex.get_width() / tex.get_height(), h)
		r.size = r.custom_minimum_size

func _creator_button(main: bool) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_constant_override("icon_max_width", 30)
	b.add_theme_constant_override("h_separation", 8)
	b.custom_minimum_size = Vector2(0, 50)
	for state in ["normal", "hover", "pressed"]:
		var sb := StyleBoxFlat.new()            # black with white letters (the main one), white with black (the other)
		var bg := Color.BLACK if main else Color.WHITE
		sb.bg_color = bg
		if state == "hover":
			sb.bg_color = Color(0.2, 0.2, 0.2) if main else Color(0.9, 0.9, 0.9)
		sb.set_corner_radius_all(10)
		sb.border_color = Color.BLACK
		sb.set_border_width_all(3)
		sb.content_margin_left = 11; sb.content_margin_right = 14; sb.content_margin_top = 6; sb.content_margin_bottom = 6
		b.add_theme_stylebox_override(state, sb)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(c, Color.WHITE if main else Color.BLACK)
	return b

## the creator's buttons and their pictures, for page `tab` (0 Lustre, 1 Pintas) and whatever is in the player's hands
func _creator_controls(tab: int) -> void:
	_creator_page = tab
	_set_icon(creator_tab_l, "tab_prev" if Controls.pad else "")
	_set_icon(creator_tab_r, "tab_next")
	creator_tabs.move_child(creator_tab_l, 0)
	creator_tabs.move_child(creator_tab_r, -1)
	creator_rand.visible = true
	creator_rand.text = Loc.t("c_random")
	creator_back.visible = tab == 1
	creator_back.text = Loc.t("c_back")
	creator_next.text = Loc.t("c_next") if tab == 0 else Loc.t("c_done")
	for pair in [[creator_rand, "random"], [creator_back, "esc"], [creator_next, "ok"]]:
		var path := Controls.icon(pair[1])
		pair[0].icon = load(path) if path != "" else null
	_set_icon(creator_turn_l[1], "turn_left")
	_set_icon(creator_turn_r[1], "turn_right")
	_set_icon(creator_drag, "" if Controls.pad else "drag")

## puts the turning arrows either side of the character: `feet` is where the feet are on the screen, `head` the head
func creator_turn_at(feet: Vector2, head: Vector2) -> void:
	creator_turn.visible = creator_slot.visible
	if not creator_turn.visible:
		return
	var y: float = lerpf(feet.y, head.y, 0.18)
	var half: float = clampf((feet.y - head.y) * 0.32, 60.0, 180.0)
	var al: TextureRect = creator_turn_l[0]
	var ar: TextureRect = creator_turn_r[0]
	al.position = Vector2(feet.x - half - al.size.x, y - al.size.y / 2.0)
	ar.position = Vector2(feet.x + half, y - ar.size.y / 2.0)
	var kl: TextureRect = creator_turn_l[1]
	var kr: TextureRect = creator_turn_r[1]
	kl.position = al.position + Vector2(-kl.size.x * 0.4, al.size.y - 6.0)
	kr.position = ar.position + Vector2(ar.size.x - kr.size.x * 0.6, ar.size.y - 6.0)
	creator_drag.position = Vector2(feet.x - creator_drag.size.x / 2.0, feet.y + 14.0)
	_creator_grab = Rect2(Vector2(al.position.x - 20.0, head.y - 40.0), Vector2(ar.position.x + ar.size.x - al.position.x + 40.0, feet.y - head.y + 80.0))

## on a touch screen, in the creator: what a finger put down here is for: "panel" (its buttons), "turn" (the character), ""
func creator_spot(p: Vector2) -> String:
	if not creator_slot.visible:
		return ""
	if creator_panel.get_global_rect().has_point(p):
		return "panel"
	if _creator_grab.has_point(p):
		return "turn"
	return ""

## A photo of somebody held up beside the bubble while a talk is about them (the user, 28 Nov 2026: "poner la foto de la
## Pili que se vea cuando hablas con la dependienta del merkocarry"): a passport photo on its card, a little askew, with
## their name under it, on the left of the screen. It goes when the bubble does (or with photo(false)).
var photo_slot: Control
var _photo_card: PanelContainer
func photo(on: bool, look := {}, caption := "") -> void:
	if photo_slot != null:
		photo_slot.queue_free()
		photo_slot = null
		_photo_card = null
	if not on or look.is_empty():
		return
	var card := _skinned("photo")
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	var px := Vector2i(190, 220)
	var box := SubViewportContainer.new()
	box.stretch = true
	box.custom_minimum_size = Vector2(px)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var who := look.duplicate()
	who.erase("carro")                              # (head and shoulders: no shopping trolley in a passport photo)
	box.add_child(Portrait.viewport(who, px))
	v.add_child(box)
	if caption != "":
		var l := _label(20, INK)
		l.text = caption
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	card.add_child(v)
	photo_slot = _slot(root, card, Control.SIZE_SHRINK_BEGIN, Control.SIZE_SHRINK_CENTER, 120, 16)
	photo_slot.add_theme_constant_override("margin_left", 60)
	card.rotation_degrees = -4.0
	card.resized.connect(func(): card.pivot_offset = card.size / 2.0)
	_photo_card = card
	if dlg_slot != null and dlg_slot.visible:             # (with the bubble it came with)
		dlg_slot.visibility_changed.connect(func():
			if _photo_card == card and not dlg_slot.visible:
				photo(false), CONNECT_ONE_SHOT)

## the phone slides up (or away). status: "Llamada entrante", a call timer...
## `look` (as chara.gd takes it) is the caller: their photo comes up on the screen, as on any phone
func phone(on: bool, who := "", status := "", look := {}) -> void:
	phone_name.text = who
	phone_status.text = status
	if on and who != _phone_who:
		_phone_who = who
		for c in phone_face.get_children():
			c.queue_free()
		if not look.is_empty():
			var px := Vector2i(158, 176)
			var box := SubViewportContainer.new()
			box.stretch = true
			box.size = Vector2(px)
			box.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(Portrait.viewport(look, px))
			phone_face.add_child(box)
			var rim := ReferenceRect.new()             # a hairline round the photo
			rim.editor_only = false
			rim.border_color = Color(1, 1, 1, 0.55)
			rim.border_width = 2.0
			rim.size = Vector2(px)
			rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
			phone_face.add_child(rim)
	elif not on:
		_phone_who = ""
	var from: int = phone_slot.get_theme_constant("margin_bottom")
	var to := (318 if speed_slot.visible else 56) if on else -420      # beside the bubble; over the dashboard if you are driving
	if _phone_tween != null:                     # (put away before it had finished coming out: the first move is called off)
		_phone_tween.kill()
		_phone_tween = null
	if from == to:
		return
	var tw := create_tween()
	_phone_tween = tw
	tw.tween_method(func(v: float): phone_slot.add_theme_constant_override("margin_bottom", int(v)), float(from), float(to), 0.35)

func box(on: bool, foe_name: String) -> void:
	box_slot.visible = on
	box_foe_name.text = foe_name
	if on:
		box_help()
	else:
		clear_box_card()
		box_info.text = ""
		box_cue.text = ""
		box_aim.text = ""

func box_set(you: float, foe: float) -> void:
	box_you.value = you
	box_foe.value = foe

func box_help() -> void:
	var hint := "box_hint_pad" if Controls.pad else "box_hint"
	rt(box_controls, Loc.t("box_hint_touch" if Touch.on else hint))

func clear_box_card() -> void:
	if _card_tween != null:
		_card_tween.kill()
	card_box.modulate.a = 0.0

func box_round(text: String, cue: String, low: bool) -> void:
	box_info.text = text
	box_cue.text = Loc.t(cue) if cue != "" else ""
	box_aim.text = Loc.t("box_aim") % Loc.t("box_body" if low else "box_high")

# ---------------- answers in a talk ----------------
## The answers to something you are asked in a talk, in a small bubble over the dialogue box's right-hand corner, a
## hand at the one picked (the user, 16 November 2026, with a picture of Animal Crossing: "Las opciones de diálogo ...
## no necesitan poner todo el zócalo para sacarlas. Basta con una burbuja encima del diálogo"). game.gd ask() opens
## it; the keys move the hand (game.gd), a finger or the mouse on an answer takes it. Mission offers keep the card.
const ANS_BG := Color("fbe7a6")
const ANS_EDGE := Color("c9963f")
const ANS_ON := Color("f6cf55")
var ans_box: PanelContainer
var _ans_list: VBoxContainer
var _ans_rows: Array = []
var _ans_hand: Control
var _ans_sel := 0

func show_answers(texts: Array, usable: Array, sel: int, on_pick: Callable, on_hover: Callable) -> void:
	if ans_box == null:
		ans_box = PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = ANS_BG
		sb.border_color = ANS_EDGE
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(30)
		sb.content_margin_left = 46; sb.content_margin_right = 26; sb.content_margin_top = 14; sb.content_margin_bottom = 14
		sb.shadow_color = Color(0, 0, 0, 0.25)
		sb.shadow_size = 6
		ans_box.add_theme_stylebox_override("panel", sb)
		ans_box.top_level = true
		_ans_list = VBoxContainer.new()
		_ans_list.add_theme_constant_override("separation", 4)
		ans_box.add_child(_ans_list)
		_ans_hand = Control.new()
		_ans_hand.custom_minimum_size = Vector2(28, 22)
		_ans_hand.size = Vector2(28, 22)
		_ans_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ans_hand.draw.connect(func():                # a pointing hand: the finger, and the fist behind it
			var nudge := sin(Time.get_ticks_msec() / 160.0) * 2.5
			_ans_hand.draw_colored_polygon(PackedVector2Array([Vector2(8 + nudge, 6), Vector2(26 + nudge, 9), Vector2(26 + nudge, 13), Vector2(8 + nudge, 16)]), Color.WHITE)
			_ans_hand.draw_polyline(PackedVector2Array([Vector2(8 + nudge, 6), Vector2(26 + nudge, 9), Vector2(26 + nudge, 13), Vector2(8 + nudge, 16)]), INK, 1.5, true)
			_ans_hand.draw_circle(Vector2(6 + nudge, 13), 6.5, Color.WHITE)
			_ans_hand.draw_arc(Vector2(6 + nudge, 13), 6.5, 0.0, TAU, 20, INK, 1.5, true))
		ans_box.add_child(_ans_hand)
		_ans_hand.top_level = true
		root.add_child(ans_box)
	for r in _ans_rows:
		r.queue_free()
	_ans_rows.clear()
	for k in range(texts.size()):
		var b := Button.new()
		b.text = String(texts[k])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 24)
		var on := bool(usable[k])
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(state, INK if on else Color(INK, 0.4))
		b.add_theme_color_override("font_disabled_color", Color(INK, 0.4))
		var plain := StyleBoxFlat.new()
		plain.bg_color = Color(0, 0, 0, 0)
		plain.content_margin_left = 12; plain.content_margin_right = 12; plain.content_margin_top = 3; plain.content_margin_bottom = 3
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(state, plain)
		b.disabled = not on
		b.pressed.connect(func(): on_pick.call(k))
		b.mouse_entered.connect(func():
			if on:
				on_hover.call(k))
		_ans_list.add_child(b)
		_ans_rows.append(b)
	ans_box.visible = true
	_ans_hand.visible = true
	ans_box.reset_size()
	set_answer(sel)
	_place_answers()

## the hand at answer `sel`, and that one picked out in yellow
func set_answer(sel: int) -> void:
	_ans_sel = sel
	for k in range(_ans_rows.size()):
		var b: Button = _ans_rows[k]
		var sb := StyleBoxFlat.new()
		sb.bg_color = ANS_ON if k == sel else Color(0, 0, 0, 0)
		sb.set_corner_radius_all(12)
		sb.content_margin_left = 12; sb.content_margin_right = 12; sb.content_margin_top = 3; sb.content_margin_bottom = 3
		for state in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(state, sb)

func hide_answers() -> void:
	if ans_box != null:
		ans_box.visible = false
		_ans_hand.visible = false

## over the dialogue box's top right-hand corner, a little in from its edge and a little over its top
func _place_answers() -> void:
	var box: Rect2 = dlg_bubble.get_global_rect()
	var want: Vector2 = ans_box.get_combined_minimum_size()
	ans_box.size = want
	var view: Vector2 = root.get_viewport_rect().size
	var at := Vector2(box.end.x - want.x + 40.0, box.position.y - want.y + 26.0)
	at.x = clampf(at.x, 8.0, view.x - want.x - 8.0)
	at.y = maxf(8.0, at.y)
	ans_box.global_position = at
	if _ans_sel >= 0 and _ans_sel < _ans_rows.size():
		var row: Button = _ans_rows[_ans_sel]
		_ans_hand.global_position = Vector2(at.x + 12.0, row.global_position.y + row.size.y / 2.0 - 11.0)
		_ans_hand.queue_redraw()

## whether answer `k` is shown greyed out (the self-test)
func ans_rows_off(k: int) -> bool:
	return k < _ans_rows.size() and (_ans_rows[k] as Button).disabled

## on a touch screen: whether a finger put down here is on the answers (touch.gd)
func answers_spot(p: Vector2) -> bool:
	return ans_box != null and ans_box.visible and ans_box.get_global_rect().has_point(p)
