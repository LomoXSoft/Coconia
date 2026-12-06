extends "res://scripts/chara.gd"
## A villager: wanders near home, can be talked to, and flies (harmlessly) when hit by a car.

var id := ""

func _init() -> void:
	run_from = 2.6                       # (townspeople run at the speeds they really go: a riot at 5 m/s walked, feet sliding)
	run_full = 4.6
	set_down = true          # (out in the street: on a pavement their figure goes down to it, chara.gd _sink)

var name_key := ""           # Loc key, or "" to use display_name
var display_name := ""
var name_i := -1               # an anonymous neighbour's name in Loc "nombres_<voice>" (game.gd generic_name)
var look_data := {}             # the look it was made with (portraits)
var lines_key := ""          # Loc key holding several dialogues to cycle through
var voice := "adult_m"       # a profile from Sfx.VOICES
var line_i := 0
var state := "idle"          # idle | walk | fly | down
var t := 0.0
var vy := 0.0
var vel := Vector2.ZERO
var spin := 0.0
var home := Vector2.ZERO
var tgt := Vector2.ZERO
var still := false           # mission people stay put
var walker := false          # strolls the pavements instead of pottering about one spot
var wa := -1                 # the road node they are coming from...
var wb := -1                 # ...and the one they are heading for
var wside := 1.0             # which pavement (relative to their direction of travel)
var wpts: Array = []
var wi := 0
var far_skip := false        # far off or hidden when last looked at: game.gd's tick only looks again every fourth tick
var wstuck := 0.0
var wtries := 0                # times in a row it has got stuck on this walk
var wspeed := 1.3
var beat := {}               # a walker who keeps to one street: its road nodes (game._walker_plan)
var away := false            # riding in the player's car
var aparte = null            # the set off the map they stand in (apartes.gd), null in the town
var _label: Label3D
var _bark_t := 0.0

func shown_name() -> String:
	return Loc.t(name_key) if name_key != "" else display_name

func bark(text: String, dur := 2.6) -> void:
	if _label == null:
		_label = Label3D.new()
		_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_label.no_depth_test = true
		_label.pixel_size = 0.011
		_label.font_size = 34
		_label.outline_size = 12
		_label.modulate = Color(1, 1, 1)
		_label.outline_modulate = Color(0.29, 0.2, 0.14)
		_label.position = Vector3(0, 2.5 * size, 0)
		_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_label.width = 420
		add_child(_label)
	_label.text = text
	_label.visible = true
	_bark_t = dur

func is_barking() -> bool:
	return _bark_t > 0.0

func tick_bark(dt: float) -> void:
	if _bark_t > 0.0:
		_bark_t -= dt
		if _bark_t <= 0.0:
			_label.visible = false

# ================= knocked over: the flight and the landing (the poses: chara.gd) =================
# The user, 30 Nov 2026: "Quedaría más natural si fueses sobre su cintura y botasen un poco" -- the flight turns about
# the waist and the game's npc tick (game.gd) bounces them; then down_tick takes them through lying there, rolling
# over, the push up and up.

## in the air: turning about the waist, arms up and out
func fly_tick(dt: float) -> void:
	fall_a = wrapf(fall_a + spin * dt, -PI, PI)
	tumble_pose(fall_a)
	if vis.rotation != Vector3.ZERO:
		vis.rotation = Vector3.ZERO
	_hl.position = Vector3(-_hx - 0.12, 1.12, 0.12)
	_hr.position = Vector3(_hx + 0.12, 1.12, 0.12)

## Landed and not going up again: down, face up or face down, whichever they were nearer.
func lie_down() -> void:
	state = "down"
	fall_t = 0.0
	_fall_from = wrapf(fall_a, -PI, PI)
	fall_up = _fall_from < 0.0
	spin = 0.0

## Put straight on the ground (pulled out of a car, say), and they get up from there as after a fall.
func floor_now(face_up := true) -> void:
	state = "down"
	fall_up = face_up
	fall_a = -PI / 2.0 if face_up else PI / 2.0
	_fall_from = fall_a
	fall_t = DOWN_SETTLE
	y = 0.0
	vy = 0.0
	vel = Vector2.ZERO
	spin = 0.0
	tumble_pose(fall_a)

## One step on the ground. Returns true once they are back on their feet.
func down_tick(dt: float) -> bool:
	fall_t += dt
	if fall_up and fall_t >= DOWN_LIE + DOWN_ROLL:      # rolled right over: face down the other way round
		h = wrapf(h + PI, -PI, PI)
		rotation.y = h
		reset_physics_interpolation()
		fall_up = false
		fall_t -= DOWN_ROLL
		_rise_pose(PI / 2.0)
		inner.reset_physics_interpolation()
	return fall_pose(fall_t, fall_up, _fall_from)
