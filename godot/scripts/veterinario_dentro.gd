extends "res://scripts/obra.gd"
## The inside of the Clínica Veterinaria Matritellus (veterinario.gd builds its front). The user, 29 November 2026, with
## a picture of the real shop taken from inside and another of a dog at its counter: "Haz el interior de la clínica,
## tenemos una foto en la que se ve la puerta de entrada y el mostrador. Después solo había una pequeña sala de espera
## con sillas y dos puertas paralelas (cerradas). Que aparezcan las galletas para perro dentro y que en el mostrador te
## reciba un cocker spaniel adulto apoyado en el mostrador como si trabajase allí".
## A set built far out in the fields, like the roast chicken shop's (asador_dentro.gd), walked into by the green arrow
## at the clinic's door (entradas.gd).
##
## From his picture: white tiles on every wall, a floor of beige tiles; the way in at one end of the front wall, a
## double door of white aluminium and glass under a round fanlight with a lattice; the shop's window beside it, behind
## the counter; the counter an L of grey granite on a front of white tiles, one arm coming in from the front wall
## beside the door (an old monitor on it), the other across to the side wall (on it the biscuits in their bins on a
## red wire stand, a card behind them, magazines); shelves of sacks on a red base on the wall opposite, leads and
## collars hanging by the counter's end, little bags on a wire rack by the door, an umbrella bin, a mat.
## Past the counter, through a wide opening: the waiting room, chairs along its walls, a low table, and two doors side
## by side in its back wall, shut (the consulting rooms).
## No brand of the picture is here (the words printed over it, "TIENDA ESPECIALIZADA", are the photograph's, not the
## shop's). Nobody is modelled: the only one in the shop is the dog. No saffron (the user: "Sin azafrán").
##
## The cocker: assets/veterinario/cocker.glb (tools/make_cocker.py: the project's own CC0 dog made a cocker, reared up
## with its forelegs on a counter, its head tilting and its tail wagging in a loop). It stands on a stool behind the
## arm of the counter by the door, looking at whoever comes in. It is a piece of this set, not one of perros.gd's dogs.
##
## What a place you go into has to give (game.gd _use_door): `door_out`, `out_spawn`, `out_h` on the street; `in_door`
## and `in_spawn` in the set; `open` (the clinic's hours: veterinario.gd set_open keeps it). The way in is not in the
## middle of its wall, so the set says what its room is itself (`room_at`, for the camera of entradas.gd): the shop, or
## the waiting room once you are in it.
## For Sistemas: `galletas` (where the dog biscuits are bought, before their stand on the counter), `cocker_spot` and
## `cocker_h` (where the dog is and which way it looks), `counter_front`.
## The room: 4.6 m wide, 7.9 deep; +z deeper in, the front wall at z = 0; -x is your right as you come in.

const INSIDE := Vector2(-1050.0, 1500.0)        # where the set is: no street within 225 m, no tree of the map within
                                                # 100 m, no field under it, the other sets 500 m off or more
const HALF := 2.3                               # half its width
const D := 7.9                                  # how deep it is
const TALL := 3.0
const PART := 4.7                               # the wall between the shop and the waiting room (its face to the shop)...
const PART_T := 0.14                            # ...how thick...
const GAP := 1.3                                # ...and half the opening in it
const GAP_TOP := 2.3
const DOOR := [0.6, 1.9]                        # the way in, on the front wall
const SPRING := 2.1                             # where its fanlight's arch begins
const ARCH := 0.65                              # ...and its radius
const WIN := [-2.05, -0.15]                     # the shop's window, behind the counter
const WIN_Y := [0.75, 2.15]
const TOP := 0.95                               # the counter's top
const A_X := [-0.2, 0.4]                        # the arm that comes in from the front wall (across)...
const A_Z := 0.6                                # ...from here (a flap closes the gap to the wall)...
const B_Z := [2.6, 3.22]                        # ...to the arm that goes across to the wall at your right (deep)
const DOG_Z := 1.9                              # where along the first arm the dog leans
const DOG_K := 0.26                             # metres to one of the model's units (a cocker a little bigger than life, as the game's people are)
const DOG_COUNTER := 2.56                       # the counter's top over its hind feet, in the model's units (tools/make_cocker.py COUNTER_TOP)
const BINS_X := -0.95                           # the biscuits' stand, along the second arm
const COCKER := "res://assets/veterinario/cocker.glb"
const WHITE := 0xf2f2ee
const STEEL := 0xb8bcc0
const RED := 0xc8302a
const GREEN := 0x2f7a4a
const SACKS := [0xd8a23a, 0x3f7fb8, 0xc8453a, 0x4d9a5a, 0x8a5aa8, 0xe07a2a]

var door_out: Vector2
var out_spawn: Vector2
var out_h := 0.0
var in_door: Vector2
var in_spawn: Vector2
var open := false               # the clinic's hours (veterinario.gd)
var galletas: Vector2           # where the dog biscuits are bought: before their stand on the counter (perros.gd, Sistemas)
var cocker_spot: Vector2        # where the dog is...
var cocker_h := PI / 2.0        # ...and which way it looks (at whoever comes in)
var counter_front: Vector2      # before the counter, by the dog
var props := 0
var seats := 0                  # how many chairs in the waiting room (the self-test)
var doors := 0                  # ...and shut doors at its back
var dog: Node3D = null          # the cocker
var dog_anim := ""              # ...and the animation it plays
var signs: Array = []           # the words on its walls

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: StandardMaterial3D = null
	match (String(key) if key is String else ""):
		"suelo":            # beige tiles, a third of a metre, one a shade darker here and there
			var img := Image.create(24, 24, false, Image.FORMAT_RGB8)
			for y in range(24):
				for x in range(24):
					var t := (x / 8) * 3 + (y / 8)
					var c := Color(0.84, 0.79, 0.67) if t % 4 != 1 else Color(0.8, 0.75, 0.63)
					if x % 8 == 0 or y % 8 == 0:
						c = Color(0.68, 0.64, 0.55)
					img.set_pixel(x, y, c)
			m = _tiled(img, 1.0, 0.45, 0.16)
		"azulejo":          # white tiles, twenty centimetres, their joints grey
			var img2 := Image.create(8, 8, false, Image.FORMAT_RGB8)
			for y in range(8):
				for x in range(8):
					img2.set_pixel(x, y, Color(0.78, 0.78, 0.76) if (x == 0 or y == 0) else Color(0.95, 0.95, 0.93))
			m = _tiled(img2, 0.2, 0.25, 0.2)
		"granito":          # the counter's top: grey granite, speckled black and white
			var img3 := Image.create(32, 32, false, Image.FORMAT_RGB8)
			for y in range(32):
				for x in range(32):
					var h := (x * 73 + y * 151 + ((x * y) % 13) * 37 + (x * x) % 7 * 11) % 19
					var c3 := Color(0.7, 0.69, 0.68)
					if h < 4:
						c3 = Color(0.28, 0.27, 0.27)
					elif h < 8:
						c3 = Color(0.9, 0.89, 0.87)
					elif h < 10:
						c3 = Color(0.58, 0.55, 0.54)
					img3.set_pixel(x, y, c3)
			m = _tiled(img3, 0.32, 0.2, 0.18)
		"techo":
			m = _lit(Color(0.93, 0.93, 0.9), 0.3)
		"calle":            # the street's light at the door and the window
			m = _lit(Color(0.88, 0.94, 1.0), 1.4)
		"luz":              # the tubes, the lit sign
			m = _lit(Color(0.97, 1.0, 0.96), 1.9)
		"cristal":          # the glass of the door, the window and the bins
			m = StandardMaterial3D.new()
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.8, 0.9, 0.93, 0.22)
			m.roughness = 0.1
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"pantalla":         # the old monitor's glass
			m = _lit(Color(0.16, 0.22, 0.2), 0.5)
		_:
			var pm := Parts.mat(int(key)).duplicate() as StandardMaterial3D      # (plain colours, with a little light of their own: it is a set, lit by its lamps alone)
			pm.emission_enabled = true
			pm.emission = pm.albedo_color
			pm.emission_energy_multiplier = 0.25
			_mats[key] = pm
			return pm
	_mats[key] = m
	return m

func _lit(c: Color, how: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = how
	return m

## a material of little tiles drawn dot by dot: the picture covers `metres` of wall or floor
func _tiled(img: Image, metres: float, rough: float, glow: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * 2.0 / metres     # (measured in the set's pictures: at 1 / metres the tiles came out twice the size)
	m.roughness = rough
	m.emission_enabled = true
	m.emission_texture = m.albedo_texture
	m.emission = Color.WHITE
	m.emission_energy_multiplier = glow
	return m

## its door on the street, where you come out to and which way you face there
func build(world, at: Vector2, out: Vector2, heading: float) -> void:
	W = world
	door_out = at
	out_spawn = out
	out_h = heading
	var top := -1e9
	for dx in range(-int(HALF) - 2, int(HALF) + 3):
		for dz in range(-2, int(D) + 3):
			top = maxf(top, MapData.height(INSIDE + Vector2(dx, dz)))
	level = top + 0.03
	var ring_pts := PackedVector2Array([INSIDE + Vector2(-HALF - 0.6, -0.6), INSIDE + Vector2(HALF + 0.6, -0.6), INSIDE + Vector2(HALF + 0.6, D + 0.6), INSIDE + Vector2(-HALF - 0.6, D + 0.6)])
	MapData.decks.append({"o": INSIDE + Vector2(0.0, D / 2.0), "poly": ring_pts, "r2": (HALF + 2.0) * (HALF + 2.0) + (D / 2.0 + 2.0) * (D / 2.0 + 2.0), "top": level})
	transform = Transform3D(Basis.IDENTITY, Vector3(INSIDE.x, level, INSIDE.y))
	W.add_child(self)
	var cx: float = (DOOR[0] + DOOR[1]) / 2.0
	in_door = INSIDE + Vector2(cx, 0.45)
	in_spawn = INSIDE + Vector2(cx, 1.4)
	galletas = INSIDE + Vector2(BINS_X, B_Z[1] + 0.6)
	cocker_spot = INSIDE + Vector2(A_X[0] - 0.3, DOG_Z)
	counter_front = INSIDE + Vector2(A_X[1] + 0.6, DOG_Z)
	_shell()
	_front()
	_partition()
	_counter()
	_on_counter()
	_staff_side()
	_shop_side()
	_waiting()
	_lamps()
	home()
	_commit()
	_cocker()
	_indoors(self)

func _indoors(n: Node) -> void:
	if n is MeshInstance3D or n is Label3D:
		(n as VisualInstance3D).layers = 1 << 10
	for c in n.get_children():
		_indoors(c)

## The room you are in, for the camera (entradas.gd): the shop, or the waiting room once you are in it.
## Both are seen from the wall at your left as you come in, looking across: the way in is at that end of the front
## wall, and a camera in the front wall's corner hangs right over your head as you come in; from the side it has you,
## the door, the counter and the dog's face in the picture, much as the user's photograph has them. The waiting room
## is seen the same way, so that forward on the stick does not turn as you walk from one to the other.
func room_at(pp: Vector2) -> Dictionary:
	var across := Vector2(-1.0, 0.0)
	var side := Vector2(-across.y, across.x)
	if (pp - INSIDE).y > PART + PART_T:
		var deep_w: float = D - PART - PART_T
		return {"o": INSIDE + Vector2(HALF, PART + PART_T + deep_w / 2.0), "fwd": across, "side": side, "half": deep_w / 2.0, "deep": 2.0 * HALF, "tall": TALL}
	return {"o": INSIDE + Vector2(HALF, PART / 2.0), "fwd": across, "side": side, "half": PART / 2.0, "deep": 2.0 * HALF, "tall": TALL}

## where a piece stands: `at` its foot, turned `yaw` about the upright (until home())
func _put(at: Vector3, yaw := 0.0) -> void:
	_xf = Transform3D(Basis(Vector3.UP, yaw), at)
	props += 1

## a wall's own frame: x along it from left to right as you look at it from the room, +z out of it into the room.
## "front" (x as the room's), "back" (x = -the room's), "left" (the wall at -x: x = D - z), "right" (at +x: x = z)
func _wall(which: String) -> void:
	match which:
		"front":
			_xf = Transform3D(Basis.IDENTITY, Vector3.ZERO)
		"back":
			_xf = Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 0.0, D))
		"left":
			_xf = Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(-HALF, 0.0, D))
		_:
			_xf = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(HALF, 0.0, 0.0))

## words on whatever is being built (facing +z of its frame)
func _words(s: String, at: Vector3, px: int, hex: int, pixel := 0.004) -> void:
	var l := _text(s, at, px, hex, pixel)
	l.double_sided = false
	signs.append(s)

## a dog's paw print, flat on the plane z of the frame being built: `r` its size
func _paw(cx: float, cy: float, z: float, r: float, key) -> void:
	slab(oval(cx, cy - r * 0.25, r * 0.55, r * 0.45, 12), z, 0.0, key)
	for t in [[-0.62, 0.2, 0.2], [-0.24, 0.62, 0.22], [0.24, 0.62, 0.22], [0.62, 0.2, 0.2]]:
		slab(oval(cx + r * t[0], cy + r * t[1], r * t[2], r * t[2] * 1.2, 8), z, 0.0, key)

# ---------------- the room ----------------
func _shell() -> void:
	quad(Vector3(-HALF, 0, 0), Vector3(HALF, 0, 0), Vector3(HALF, 0, D), Vector3(-HALF, 0, D), "suelo", Vector3.UP)
	quad(Vector3(-HALF, TALL, 0), Vector3(HALF, TALL, 0), Vector3(HALF, TALL, D), Vector3(-HALF, TALL, D), "techo", Vector3.DOWN)
	for sx in [-1.0, 1.0]:
		var x: float = sx * HALF
		quad(Vector3(x, 0, 0), Vector3(x, 0, D), Vector3(x, TALL, D), Vector3(x, TALL, 0), "azulejo", Vector3(-sx, 0, 0))
	quad(Vector3(-HALF, 0, D), Vector3(HALF, 0, D), Vector3(HALF, TALL, D), Vector3(-HALF, TALL, D), "azulejo", Vector3(0, 0, -1))
	solid(Vector3(0, TALL / 2.0, -0.2), Vector3(2.0 * HALF + 0.8, TALL, 0.4))
	solid(Vector3(0, TALL / 2.0, D + 0.2), Vector3(2.0 * HALF + 0.8, TALL, 0.4))
	for sx in [-1.0, 1.0]:
		solid(Vector3(sx * (HALF + 0.2), TALL / 2.0, D / 2.0), Vector3(0.4, TALL, D + 0.8))
	solid(Vector3(0, TALL + 0.1, D / 2.0), Vector3(2.0 * HALF + 0.8, 0.2, D + 0.8))

## The front wall from inside, as in the user's picture: the double door of white aluminium at one end, under its round
## fanlight with a lattice; the shop's window beside it; the street bright beyond both.
func _front() -> void:
	var cx: float = (DOOR[0] + DOOR[1]) / 2.0
	var cuts: Array = [[-HALF, WIN[0], 0.0, TALL], [WIN[0], WIN[1], 0.0, WIN_Y[0]], [WIN[0], WIN[1], WIN_Y[1], TALL], [WIN[1], DOOR[0], 0.0, TALL], [DOOR[1], HALF, 0.0, TALL],
		[DOOR[0], DOOR[1], SPRING + ARCH, TALL]]
	for q in cuts:
		quad(Vector3(q[0], q[2], 0), Vector3(q[1], q[2], 0), Vector3(q[1], q[3], 0), Vector3(q[0], q[3], 0), "azulejo", Vector3(0, 0, 1))
	spandrels(cx, SPRING, ARCH, 0.0, "azulejo")
	arched(cx, 0.0, SPRING, ARCH, -0.16, "calle")                                # the street beyond the door and its fanlight
	quad(Vector3(WIN[0], WIN_Y[0], -0.32), Vector3(WIN[1], WIN_Y[0], -0.32), Vector3(WIN[1], WIN_Y[1], -0.32), Vector3(WIN[0], WIN_Y[1], -0.32), "calle", Vector3(0, 0, 1))
	# the door: two leaves, each a pane over a rail and a lower pane over a kick panel; a transom under the fanlight
	var w: float = DOOR[1] - DOOR[0]
	for x in [DOOR[0], DOOR[1] - 0.05]:
		box(x, 0.0, -0.165, 0.05, SPRING, 0.16, WHITE)
	box(DOOR[0] + 0.05, SPRING - 0.06, -0.165, w - 0.1, 0.06, 0.16, WHITE)
	box(DOOR[0] + 0.05, -0.03, -0.165, w - 0.1, 0.03, 0.16, STEEL)                # the threshold
	for k in [0, 1]:
		var x0: float = DOOR[0] + 0.055 + k * (w / 2.0 - 0.05)
		var lw: float = w / 2.0 - 0.06
		for x in [x0, x0 + lw - 0.055]:
			box(x, 0.0, -0.09, 0.055, SPRING - 0.065, 0.05, WHITE)
		box(x0 + 0.055, 0.0, -0.085, lw - 0.11, 0.3, 0.04, WHITE)                # the kick panel
		for y in [1.02, SPRING - 0.12]:
			box(x0 + 0.055, y, -0.085, lw - 0.11, 0.055, 0.04, WHITE)
		quad(Vector3(x0 + 0.055, 0.3, -0.065), Vector3(x0 + lw - 0.055, 0.3, -0.065), Vector3(x0 + lw - 0.055, SPRING - 0.12, -0.065), Vector3(x0 + 0.055, SPRING - 0.12, -0.065),
			"cristal", Vector3(0, 0, 1))
	box(cx + 0.03, 0.95, -0.04, 0.03, 0.26, 0.035, STEEL)                        # its handle
	for y in [1.35, 1.6]:                                                        # a notice and a sticker on its glass (blank)
		box(DOOR[0] + 0.16, y, -0.062, 0.2, 0.16, 0.012, WHITE if y > 1.5 else 0xe9e2c4)
	box(cx + 0.2, 1.42, -0.062, 0.3, 0.07, 0.012, 0xc8457a)
	# the fanlight: its ring of white aluminium and the lattice behind its glass
	ring(cx, SPRING, ARCH - 0.05, ARCH, 0.0, 0.165, WHITE)
	var r: float = ARCH - 0.05
	var c := -r * 1.3
	while c < r * 1.31:
		var disc: float = 2.0 * r * r - c * c
		if disc > 0.0:
			var lo: float = maxf(0.0, (-c - sqrt(disc)) / 2.0)
			var hi: float = (-c + sqrt(disc)) / 2.0
			if hi - lo > 0.04:
				for sgn in [1.0, -1.0]:
					bar(Vector3(cx + sgn * (lo + c), SPRING + lo, -0.07), Vector3(cx + sgn * (hi + c), SPRING + hi, -0.07), 0.012, 0.012, 0x8a8f94)
		c += 0.16
	# the window: its frame of white aluminium, a mullion, the glass; the display's back seen from here
	for x in [WIN[0], (WIN[0] + WIN[1]) / 2.0 - 0.025, WIN[1] - 0.05]:
		box(x, WIN_Y[0], -0.1, 0.05, WIN_Y[1] - WIN_Y[0], 0.09, WHITE)
	for y in [WIN_Y[0], WIN_Y[1] - 0.05]:
		box(WIN[0] + 0.05, y, -0.095, WIN[1] - WIN[0] - 0.1, 0.05, 0.08, WHITE)
	quad(Vector3(WIN[0], WIN_Y[0], -0.06), Vector3(WIN[1], WIN_Y[0], -0.06), Vector3(WIN[1], WIN_Y[1], -0.06), Vector3(WIN[0], WIN_Y[1], -0.06), "cristal", Vector3(0, 0, 1))
	var ww: float = WIN[1] - WIN[0]
	box(WIN[0] - 0.03, WIN_Y[0] - 0.03, -0.325, ww + 0.06, 0.03, 0.305, WHITE)   # the hole's lining: sill, head, sides
	box(WIN[0] - 0.03, WIN_Y[1], -0.325, ww + 0.06, 0.03, 0.305, WHITE)
	for x in [WIN[0] - 0.03, WIN[1]]:
		box(x, WIN_Y[0], -0.325, 0.03, WIN_Y[1] - WIN_Y[0], 0.305, WHITE)
	for i in range(4):                                                           # the sacks of the display, from behind
		var sx: float = WIN[0] + 0.14 + i * 0.44
		box(sx, WIN_Y[0], -0.3, 0.3, 0.42 + 0.1 * (i % 2), 0.14, SACKS[(i + 2) % SACKS.size()])
	# the mat, the umbrella bin by the door
	box(DOOR[0] - 0.05, 0.0, 0.2, w + 0.1, 0.014, 0.8, 0x6f7376)
	drum(Vector3(DOOR[1] + 0.2, 0.0, 0.3), 0.13, 0.13, 0.5, STEEL, 12)
	drum(Vector3(DOOR[1] + 0.2, 0.5, 0.3), 0.135, 0.135, 0.03, 0x2a2c30, 12)
	bar(Vector3(DOOR[1] + 0.2, 0.1, 0.3), Vector3(DOOR[1] + 0.24, 0.92, 0.27), 0.035, 0.035, 0x1e2024)
	bar(Vector3(DOOR[1] + 0.24, 0.92, 0.27), Vector3(DOOR[1] + 0.3, 0.9, 0.27), 0.022, 0.022, 0x6a4a30)
	solid(Vector3(DOOR[1] + 0.2, 0.3, 0.3), Vector3(0.3, 0.6, 0.3))
	# a lit sign over the window: the clinic's paw and its name
	box(WIN[0] + 0.4, WIN_Y[1] + 0.22, -0.05, 1.1, 0.36, 0.13, WHITE)
	quad(Vector3(WIN[0] + 0.42, WIN_Y[1] + 0.24, 0.094), Vector3(WIN[0] + 1.48, WIN_Y[1] + 0.24, 0.094), Vector3(WIN[0] + 1.48, WIN_Y[1] + 0.56, 0.094), Vector3(WIN[0] + 0.42, WIN_Y[1] + 0.56, 0.094),
		"luz", Vector3(0, 0, 1))
	_paw(WIN[0] + 0.55, WIN_Y[1] + 0.4, 0.108, 0.08, GREEN)
	_words("MATRITELLUS", Vector3(WIN[0] + 1.07, WIN_Y[1] + 0.4, 0.11), 28, GREEN)
	# little bags on a wire rack between the window and the door
	var rx: float = (WIN[1] + DOOR[0]) / 2.0
	box(rx - 0.02, 1.25, -0.05, 0.04, 1.05, 0.08, 0x8a8f94)
	for row in range(3):
		var y: float = 2.02 - row * 0.34
		box(rx - 0.26, y + 0.24, 0.03, 0.52, 0.012, 0.012, 0x8a8f94)
		for col in range(2):
			box(rx - 0.25 + col * 0.26, y, 0.035, 0.22, 0.25, 0.07, [0x4d9a5a, 0xc8453a, 0xe6e2d6][(row + col) % 3])

## The wall between the shop and the waiting room: a wide opening in its middle, its name over it.
func _partition() -> void:
	for sx in [-1.0, 1.0]:
		var x0: float = -HALF if sx < 0.0 else GAP
		box(x0, 0.0, PART, HALF - GAP, TALL, PART_T, "azulejo")
		solid(Vector3(sx * (HALF + GAP) / 2.0, TALL / 2.0, PART + PART_T / 2.0), Vector3(HALF - GAP, TALL, PART_T))
	box(-GAP, GAP_TOP, PART + 0.005, 2.0 * GAP, TALL - GAP_TOP, PART_T - 0.01, "azulejo")
	for sx in [-1.0, 1.0]:                                                       # the opening's lining of white wood
		box(sx * GAP - (0.03 if sx > 0.0 else 0.0), 0.0, PART - 0.012, 0.03, GAP_TOP, PART_T + 0.024, WHITE)
	box(-GAP + 0.03, GAP_TOP - 0.03, PART - 0.012, 2.0 * GAP - 0.06, 0.03, PART_T + 0.024, WHITE)
	_put(Vector3(0.0, 0.0, PART), PI)
	box(-0.75, GAP_TOP + 0.18, -0.05, 1.5, 0.3, 0.065, WHITE)
	_words("SALA DE ESPERA", Vector3(0.0, GAP_TOP + 0.33, 0.03), 44, GREEN)
	home()

# ---------------- the counter, as in the user's pictures ----------------
func _counter() -> void:
	# an L: one arm in from the front wall beside the door, the other across to the wall at your right
	var outline_pts: Array = [Vector2(A_X[0], A_Z), Vector2(A_X[1], A_Z), Vector2(A_X[1], B_Z[1]), Vector2(-HALF - 0.05, B_Z[1]), Vector2(-HALF - 0.05, B_Z[0]), Vector2(A_X[0], B_Z[0])]
	ring_walls(outline_pts, 0.0, TOP - 0.04, "azulejo", [], 0.03)
	var lip := PackedVector2Array([Vector2(A_X[0], A_Z), Vector2(A_X[1] + 0.03, A_Z), Vector2(A_X[1] + 0.03, B_Z[1] + 0.03), Vector2(-HALF, B_Z[1] + 0.03), Vector2(-HALF, B_Z[0]), Vector2(A_X[0], B_Z[0])])
	flat(lip, TOP, "granito")
	var edge: Array = []
	for p in lip:
		edge.append(p)
	ring_walls(edge, TOP - 0.04, TOP, "granito", [], 0.0)
	# the flap that closes the way behind it, by the front wall, and the little gate under the flap
	box(A_X[0] + 0.01, TOP - 0.045, 0.0, A_X[1] - A_X[0] + 0.01, 0.035, A_Z - 0.006, "granito")
	box(A_X[1] - 0.05, 0.08, 0.02, 0.035, TOP - 0.2, A_Z - 0.05, WHITE)
	solid(Vector3((A_X[0] + A_X[1]) / 2.0, 0.55, B_Z[1] / 2.0), Vector3(A_X[1] - A_X[0] + 0.06, 1.1, B_Z[1]))
	solid(Vector3((-HALF + A_X[0]) / 2.0, 0.55, (B_Z[0] + B_Z[1]) / 2.0 + 0.015), Vector3(HALF + A_X[0], 1.1, B_Z[1] - B_Z[0] + 0.03))

func _on_counter() -> void:
	var cz: float = (B_Z[0] + B_Z[1]) / 2.0
	# the old monitor on the first arm, its back to the door, its keyboard; a pot of pens
	_put(Vector3(0.1, TOP, 1.05), -PI / 2.0)
	box(-0.19, 0.0, -0.14, 0.38, 0.05, 0.3, 0xd9d4c2)
	box(-0.2, 0.05, -0.2, 0.4, 0.34, 0.4, 0xd9d4c2)
	quad(Vector3(-0.15, 0.1, 0.213), Vector3(0.15, 0.1, 0.213), Vector3(0.15, 0.34, 0.213), Vector3(-0.15, 0.34, 0.213), "pantalla", Vector3(0, 0, 1))
	home()
	box(A_X[0] + 0.03, TOP, 1.35, 0.16, 0.025, 0.4, 0xcfcaba)
	drum(Vector3(0.22, TOP, 1.5), 0.04, 0.04, 0.1, 0x3a3c40, 8)
	# the biscuits: six clear bins on a stand of red wire, three high and two across, each sloping to its mouth
	var bx: float = BINS_X
	for sx in [-0.23, 0.23 - 0.012]:
		for z in [cz - 0.15, cz + 0.15 - 0.012]:
			box(bx + sx, TOP, z, 0.012, 0.66, 0.012, RED)
	for row in range(4):
		var y: float = TOP + 0.02 + row * 0.2
		box(bx - 0.23, y, cz - 0.15, 0.46, 0.012, 0.012, RED)
		box(bx - 0.23, y, cz + 0.138, 0.46, 0.012, 0.012, RED)
	bar(Vector3(bx - 0.224, TOP + 0.66, cz), Vector3(bx, TOP + 0.8, cz), 0.012, 0.012, RED)
	bar(Vector3(bx + 0.224, TOP + 0.66, cz), Vector3(bx, TOP + 0.8, cz), 0.012, 0.012, RED)
	for row in range(3):
		for col in range(2):
			var x0: float = bx - 0.21 + col * 0.215
			var y0: float = TOP + 0.04 + row * 0.2
			box(x0, y0, cz - 0.13, 0.2, 0.1 + 0.02 * ((row + col) % 2), 0.2, [0xb07a3c, 0x8a5a2c, 0xd2a45a, 0x9a6a34][(row * 2 + col) % 4])      # the biscuits in it
			for face_z in [cz - 0.134, cz + 0.13]:
				quad(Vector3(x0 - 0.004, y0 - 0.01, face_z), Vector3(x0 + 0.204, y0 - 0.01, face_z), Vector3(x0 + 0.204, y0 + 0.17, face_z), Vector3(x0 - 0.004, y0 + 0.17, face_z),
					"cristal", Vector3(0, 0, 1))
	# their card beside the stand, facing whoever buys; a box of treats, magazines, leaflets in a stand of clear plastic
	_put(Vector3(bx - 0.62, TOP, cz - 0.16), 0.0)
	box(-0.23, 0.0, -0.012, 0.46, 0.52, 0.012, 0xf1c9d4)
	box(-0.23, 0.36, 0.0, 0.46, 0.16, 0.012, 0xe8b23a)
	_paw(0.0, 0.17, 0.013, 0.1, 0x8a5a2c)
	_words("GALLETAS", Vector3(0.0, 0.47, 0.022), 22, 0x7a2a2a, 0.003)
	_words("PARA PERROS", Vector3(0.0, 0.405, 0.022), 15, 0x7a2a2a, 0.003)
	home()
	box(bx + 0.42, TOP, cz + 0.02, 0.2, 0.12, 0.16, 0xe8c63a)
	box(bx + 0.43, TOP + 0.12, cz + 0.03, 0.18, 0.012, 0.14, 0x2f5fa8)
	for i in range(4):
		box(A_X[0] + 0.02 + 0.006 * i, TOP + 0.012 * i, cz - 0.18 + 0.008 * i, 0.3, 0.012, 0.22, [0xe6e2d6, 0xd9c23a, 0x4d6a8a, 0xe6e2d6][i])
	box(-1.95, TOP, cz - 0.06, 0.16, 0.2, 0.012, 0xdfe9ec)
	box(-1.94, TOP, cz - 0.045, 0.14, 0.17, 0.008, 0x4d9a5a)

## Behind the counter: shelves of little boxes on the wall at your right, the stool the dog stands on.
func _staff_side() -> void:
	_wall("left")
	var x0: float = D - 2.4                         # (the wall's own x: from here, 2.2 m towards the front wall)
	for y in [0.0, 0.5, 0.95, 1.4, 1.85]:
		box(x0, y + (0.08 if y < 0.01 else 0.0), -0.05, 2.2, 0.03, 0.33, WHITE)
	for x in [x0, x0 + 1.1 - 0.015, x0 + 2.2 - 0.03]:
		box(x, 0.0, -0.05, 0.03, 2.2, 0.33, WHITE)
	box(x0, 2.2, -0.05, 2.2, 0.03, 0.33, WHITE)
	for row in range(4):
		var y: float = [0.11, 0.53, 0.98, 1.43][row]
		for i in range(9):
			if (i * 5 + row * 3) % 7 == 0:
				continue
			var bw: float = 0.16 + 0.03 * ((i + row) % 3)
			var px: float = x0 + 0.05 + i * 0.235 + (0.03 if i > 4 else 0.0)
			box(px, y, 0.02, bw, 0.2 + 0.05 * ((i * 3 + row) % 3), 0.2, [0xe6e2d6, 0x3f7fb8, 0x4d9a5a, 0xe07a2a, 0xdfe9ec][(i + row * 2) % 5])
	home()
	# the stool
	var top: float = TOP - DOG_COUNTER * DOG_K
	box(A_X[0] - 0.72, top - 0.04, DOG_Z - 0.24, 0.56, 0.04, 0.48, 0x3f6f9a)
	for sx in [A_X[0] - 0.7, A_X[0] - 0.2]:
		for z in [DOG_Z - 0.22, DOG_Z + 0.18]:
			box(sx, 0.0, z, 0.04, top - 0.04, 0.04, STEEL)

## Your side of the shop: shelves of sacks on a red base on the wall at your left, a picture over them; leads and
## collars hanging by the counter's end.
func _shop_side() -> void:
	_wall("right")
	var x0 := 1.15
	var w := 2.6
	box(x0, 0.0, -0.05, w, 0.26, 0.47, RED)
	for y in [0.26, 0.9, 1.45]:
		box(x0, y, -0.05, w, 0.03, 0.42, WHITE)
	for x in [x0, x0 + w - 0.03]:
		box(x, 0.26, -0.05, 0.03, 1.72, 0.42, WHITE)
	for i in range(5):
		box(x0 + 0.08 + i * 0.5, 0.29, 0.04, 0.42, 0.5 + 0.06 * (i % 2), 0.3, SACKS[i % SACKS.size()])
		box(x0 + 0.08 + i * 0.5, 0.52, 0.335, 0.42, 0.14, 0.02, WHITE)
	for i in range(6):
		box(x0 + 0.07 + i * 0.42, 0.93, 0.05, 0.34, 0.4 + 0.05 * ((i + 1) % 2), 0.26, SACKS[(i + 3) % SACKS.size()])
		box(x0 + 0.07 + i * 0.42, 1.08, 0.305, 0.34, 0.1, 0.02, 0xe6e2d6)
	for i in range(8):
		box(x0 + 0.07 + i * 0.31, 1.48, 0.06, 0.24, 0.26, 0.18, SACKS[(i * 2 + 1) % SACKS.size()])
	solid(Vector3(HALF - 0.21, 1.0, x0 + w / 2.0), Vector3(0.42, 2.0, w))
	box(x0 + 0.7, 2.1, -0.05, 0.9, 0.6, 0.07, 0x3a3c40)                          # a framed picture: a paw on green
	quad(Vector3(x0 + 0.73, 2.13, 0.034), Vector3(x0 + 1.57, 2.13, 0.034), Vector3(x0 + 1.57, 2.67, 0.034), Vector3(x0 + 0.73, 2.67, 0.034), 0xdfeadb, Vector3(0, 0, 1))
	_paw(x0 + 1.15, 2.42, 0.048, 0.17, GREEN)
	home()
	# the leads, by the counter's end on the wall at your right
	_wall("left")
	var lx: float = D - PART + 0.15                 # (from the partition towards the counter)
	box(lx, 1.95, -0.05, 1.1, 0.04, 0.09, STEEL)
	for i in range(8):
		var hx: float = lx + 0.06 + i * 0.135
		var col: int = [RED, 0x2f5fa8, 0x1e2024, 0x2f7a4a, RED, 0xe07a2a, 0x1e2024, 0x8a5aa8][i]
		box(hx, 1.0 + 0.12 * (i % 3), 0.045, 0.025, 0.95 - 0.12 * (i % 3), 0.012, col)
		box(hx - 0.012, 0.92 + 0.12 * (i % 3), 0.04, 0.05, 0.08, 0.02, STEEL)
	home()

## The waiting room: chairs along its two walls, a low table with magazines, the scales for the animals, a plant; in
## its back wall the two doors of the consulting rooms, side by side, shut.
func _waiting() -> void:
	for side in [-1.0, 1.0]:
		for i in range(3):
			_put(Vector3(side * (HALF - 0.3), 0.0, PART + 0.75 + i * 0.6), PI / 2.0 if side < 0.0 else -PI / 2.0)
			for lx in [-0.21, 0.18]:
				for lz in [-0.2, 0.17]:
					box(lx, 0.0, lz, 0.03, 0.42, 0.03, STEEL)
			box(-0.23, 0.42, -0.22, 0.46, 0.04, 0.44, 0x3f7fb8)
			box(-0.23, 0.46, -0.22, 0.46, 0.4, 0.04, 0x3f7fb8)
			home()
			seats += 1
		solid(Vector3(side * (HALF - 0.3), 0.45, PART + 1.35), Vector3(0.5, 0.9, 1.75))
	# the low table and its magazines
	box(-0.4, 0.36, PART + 1.05, 0.8, 0.04, 0.5, 0x8a6a48)
	for lx in [-0.37, 0.33]:
		for lz in [PART + 1.08, PART + 1.48]:
			box(lx, 0.0, lz, 0.04, 0.36, 0.04, 0x6a4a30)
	for i in range(3):
		box(-0.3 + 0.012 * i, 0.4 + 0.012 * i, PART + 1.15 + 0.01 * i, 0.22, 0.012, 0.3, [0xe6e2d6, 0xc8453a, 0x4d6a8a][i])
	box(0.08, 0.4, PART + 1.2, 0.22, 0.012, 0.3, 0xd9c23a)
	solid(Vector3(0.0, 0.2, PART + 1.3), Vector3(0.8, 0.4, 0.5))
	# the scales: a steel plate on the floor by the wall, its reading on the wall over it
	box(HALF - 0.66, 0.0, D - 0.95, 0.6, 0.02, 0.8, 0x2a2c30)
	box(HALF - 0.64, 0.02, D - 0.93, 0.56, 0.012, 0.76, STEEL)
	_wall("right")
	box(D - 0.66, 1.15, -0.05, 0.22, 0.13, 0.09, 0xd9d4c2)
	quad(Vector3(D - 0.64, 1.18, 0.054), Vector3(D - 0.46, 1.18, 0.054), Vector3(D - 0.46, 1.25, 0.054), Vector3(D - 0.64, 1.25, 0.054), "pantalla", Vector3(0, 0, 1))
	# a cork board over the chairs, a few papers on it (blank)
	box(PART + 0.7, 1.35, -0.05, 1.3, 0.8, 0.07, 0x8a6a48)
	quad(Vector3(PART + 0.74, 1.39, 0.034), Vector3(PART + 1.96, 1.39, 0.034), Vector3(PART + 1.96, 2.11, 0.034), Vector3(PART + 0.74, 2.11, 0.034), 0xc9a26a, Vector3(0, 0, 1))
	for i in range(5):
		box(PART + 0.82 + i * 0.23, 1.5 + 0.22 * (i % 2), 0.034, 0.18, 0.25, 0.014, [WHITE, 0xf1e9a8, WHITE, 0xcfe4f1, WHITE][i])
	home()
	_wall("left")
	box(1.2, 1.45, -0.05, 0.62, 0.84, 0.07, 0x3a3c40)                            # a framed picture on the other wall: a paw on cream
	quad(Vector3(1.23, 1.48, 0.034), Vector3(1.79, 1.48, 0.034), Vector3(1.79, 2.26, 0.034), Vector3(1.23, 2.26, 0.034), 0xf1ead6, Vector3(0, 0, 1))
	_paw(1.51, 1.9, 0.048, 0.16, 0x8a5a2c)
	home()
	# a plant in the corner
	drum(Vector3(-HALF + 0.3, 0.0, D - 0.3), 0.14, 0.18, 0.34, 0xb4623c, 10)
	drum(Vector3(-HALF + 0.3, 0.34, D - 0.3), 0.02, 0.02, 0.45, 0x6a4a30, 6)
	for t in [[0.0, 0.95, 0.0, 0.26], [0.14, 0.78, 0.06, 0.2], [-0.1, 0.72, 0.1, 0.19], [0.02, 0.7, -0.12, 0.18]]:
		ball(Vector3(-HALF + 0.3 + t[0], t[1], D - 0.3 + t[2]), t[3], 0x3f8a48, 0.9, 8, 5)
	solid(Vector3(-HALF + 0.3, 0.6, D - 0.3), Vector3(0.4, 1.2, 0.4))
	# the two doors, shut: white, each with its number on a little plate; a clock between them
	_wall("back")
	for k in [0, 1]:
		var cx: float = -1.05 + k * 2.1
		for x in [cx - 0.47, cx + 0.41]:
			box(x, 0.0, -0.05, 0.06, 2.1, 0.1, WHITE)
		box(cx - 0.41, 2.04, -0.05, 0.82, 0.06, 0.1, WHITE)
		box(cx - 0.41, 0.0, -0.05, 0.82, 2.04, 0.085, 0xe9e7e0)
		for p in [[0.5, 0.45], [1.15, 0.7]]:                                      # its two sunk panels
			box(cx - 0.29, p[0] - 0.3, 0.035, 0.58, p[1], 0.014, 0xdedcd4)
		box(cx + 0.27, 1.0, 0.035, 0.1, 0.03, 0.05, STEEL)
		box(cx - 0.26, 1.58, 0.035, 0.52, 0.14, 0.012, WHITE)
		_words("CONSULTA %d" % (k + 1), Vector3(cx, 1.65, 0.052), 30, GREEN, 0.003)
		doors += 1
	slab(oval(0.0, 2.3, 0.17, 0.17, 20), 0.02, 0.07, 0x3a3c40)
	slab(oval(0.0, 2.3, 0.15, 0.15, 20), 0.034, 0.0, WHITE)
	bar(Vector3(0.0, 2.3, 0.05), Vector3(-0.06, 2.37, 0.05), 0.006, 0.016, 0x1e2024)   # (ten past ten)
	bar(Vector3(0.0, 2.3, 0.05), Vector3(0.1, 2.36, 0.05), 0.006, 0.011, 0x1e2024)
	home()

# ---------------- the dog ----------------
## The cocker, reared up on its stool behind the counter, its forelegs on the granite, looking at whoever comes in.
func _cocker() -> void:
	if not ResourceLoader.exists(COCKER):
		return
	var sc := load(COCKER) as PackedScene
	if sc == null:
		return
	dog = sc.instantiate() as Node3D
	dog.name = "Cocker"
	dog.scale = Vector3.ONE * DOG_K
	dog.rotation.y = cocker_h
	dog.position = Vector3(A_X[0] - 0.45 * DOG_K, TOP - DOG_COUNTER * DOG_K, DOG_Z)
	add_child(dog)
	var ap := _player_of(dog)
	if ap != null:
		for n in ap.get_animation_list():
			if dog_anim == "" or "Mostrador" in String(n):
				dog_anim = String(n)
		if dog_anim != "":
			ap.get_animation(dog_anim).loop_mode = Animation.LOOP_LINEAR
			ap.play(dog_anim)
	props += 1

func _player_of(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c in n.get_children():
		var got := _player_of(c)
		if got != null:
			return got
	return null

# ---------------- the light ----------------
func _lamps() -> void:
	for at in [Vector2(0.9, 1.5), Vector2(-1.2, 1.6), Vector2(0.0, 3.9), Vector2(0.0, PART + 1.6)]:
		box(at.x - 0.62, TALL - 0.03, at.y - 0.09, 1.24, 0.03, 0.18, 0xd8d6cc)
		box(at.x - 0.6, TALL - 0.07, at.y - 0.05, 1.2, 0.04, 0.1, "luz")
	for at in [Vector3(0.9, 2.5, 1.5), Vector3(-1.2, 2.5, 1.6), Vector3(0.0, 2.5, 3.9), Vector3(0.0, 2.5, PART + 1.6), Vector3(0.0, 2.4, D - 0.9)]:
		var lamp := OmniLight3D.new()
		lamp.position = at
		lamp.light_color = Color(0.97, 1.0, 0.96)
		lamp.omni_range = 5.0
		lamp.light_energy = 0.4
		lamp.shadow_enabled = false
		lamp.light_cull_mask = 1 << 10
		add_child(lamp)
