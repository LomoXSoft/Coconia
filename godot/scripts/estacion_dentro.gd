extends "res://scripts/obra.gd"
## The inside of the bus station (estacion.gd builds it in the town): its waiting room. The user, 28 November 2026:
## "Entrar al edificio, que haya una ventanilla con una "vendedora de tickets" como placeholder hasta que se me ocurra
## algo. Que diga que a donde quiere viajar en bus? Si los han quitado todos, o conduces o compartes coche o te
## jodes." A set built far out in the fields, like the shops', walked into by the green arrow before the station's
## glass door (entradas.gd). The ticket seller herself is Sistemas's: she stands at `clerk_spot`, behind the glass.
##
## FIRST DRAFT, from what a station of its years has (nobody has shown the real inside): a floor of terrazzo, ochre
## tiles up to the shoulder and cream above, tubes of light in the ceiling.
##   - straight ahead and at your right, the ticket office behind its partition: two windows over a stone shelf, the
##     first one serving (glass with a round grille to speak through, a slot under it), the second with its blind
##     down and "CERRADO"; "VENTA DE BILLETES" over them. Behind the glass a till, a roll of tickets, a chair, filing
##     cabinets;
##   - at the back on your left, past the office's corner, the left luggage: a bank of grey lockers, "CONSIGNA";
##   - on the wall at your left, the glass door of the bar, shut ("CAFETERÍA EL STOP": the user, the same day, "Lo
##     llamaremos El Stop"), and past it the board of departures: every coach "SUPRIMIDO" (what she tells you);
##   - on the wall at your right, a drinks machine with no make, the door of the toilets, a cork board of notices;
##   - in the middle, two blocks of orange plastic seats back to back, a clear way between them to the window.
## Nobody is modelled (the user decides figures). The hidden saffron (the user, 28 Nov 2026, asked where: "Dentro de
## la estación cuando esté terminada") is in the left luggage: the one locker left ajar, down in the bottom row.
##
## What a place you go into has to give (game.gd _use_door): `door_out`, `out_spawn`, `out_h` in the town; `in_door`
## and `in_spawn` in the set; `open` (always: the user gave no hours). For Sistemas: `clerk_spot` and `clerk_h`
## (behind the first window, looking at the room), `client_spot` and `client_h` (before it). The room: 12 m wide,
## 8.5 deep; +z deeper in, the door at z = 0; looking in, +x is on your left.

const INSIDE := Vector2(1750.0, -485.0)         # where the set is: no street within 220 m, no tree of the map within
                                                # 320 m, no field within 130 m, the other sets 415 m off or more (the MaxiPrecio's nearest)
const HALF := 6.0                               # half its width
const D := 8.5                                  # how deep it is
const TALL := 3.3
const PART := 6.0                               # the ticket office's partition (its face to the room)...
const OFFICE_X := 1.6                           # ...which runs from the wall at your right (x = -HALF) to here
const WINDOWS := [-0.9, -3.7]                   # its two windows (their middles): the first serves, the second is shut
const WIN_W := 1.3
const SILL := 1.05
const WIN_TOP := 2.15
const LOCKERS := Rect2(2.3, D - 0.5, 3.3, 0.5)  # the left luggage: from x, from z, how wide, how deep
const AJAR := 4                                 # which of its six columns has the bottom locker ajar (the saffron in it)
const BAR_DOOR := Vector2(0.9, 2.3)             # the bar's door on the left wall (z from, to)
const BOARD := Vector2(3.1, 5.7)                # the board of departures on it (z from, to)
const ROUTES := ["MADRID", "TOLEDO", "CIUDAD REAL", "CONSUEGRA", "ALCÁZAR DE S. JUAN", "CAMUÑAS"]
const SEAT := 0xe07a2a
const WOOD := 0x6a4a30
const ALU := 0xb9bdc0

var door_out: Vector2
var out_spawn: Vector2
var out_h := 0.0
var in_door: Vector2
var in_spawn: Vector2
var open := true                # (no hours)
var clerk_spot: Vector2         # behind the first window...
var clerk_h := PI               # ...looking at the room (and at the door: -z)
var client_spot: Vector2        # before it
var client_h := 0.0
var saffron_spot: Vector2       # the hidden saffron (in the game's flowers, "id": "estacion")
var props := 0
var seats := 0                  # how many seats (the self-test)
var lockers := 0                # ...lockers
var routes := 0                 # ...lines on the board

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: StandardMaterial3D = null
	match (String(key) if key is String else ""):
		"suelo":            # terrazzo: grey-beige, speckled, a brass joint every 80 cm
			var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
			for y in range(64):
				for x in range(64):
					var h := (x * 73 + y * 151 + (x * y) % 17 * 29) % 23
					var c := Color(0.69, 0.66, 0.6)
					if h < 3:
						c = Color(0.6, 0.57, 0.52)
					elif h < 6:
						c = Color(0.75, 0.73, 0.67)
					elif h == 7:
						c = Color(0.65, 0.57, 0.5)
					if x == 0 or y == 0:
						c = Color(0.52, 0.46, 0.3)
					img.set_pixel(x, y, c)
			m = StandardMaterial3D.new()
			m.albedo_texture = ImageTexture.create_from_image(img)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3(1.0 / 0.8, 1.0, 1.0 / 0.8)
			m.roughness = 0.35
			m.emission_enabled = true
			m.emission = Color(0.69, 0.66, 0.6)
			m.emission_energy_multiplier = 0.14
		"azulejo":          # the walls' ochre tiles, 15 cm
			var img2 := Image.create(16, 16, false, Image.FORMAT_RGB8)
			for y in range(16):
				for x in range(16):
					var c2 := Color(0.74, 0.58, 0.33).lightened(0.05 * sin(x * 0.7 + y * 1.3))
					if x == 0 or y == 0:
						c2 = Color(0.5, 0.42, 0.3)
					img2.set_pixel(x, y, c2)
			m = StandardMaterial3D.new()
			m.albedo_texture = ImageTexture.create_from_image(img2)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3.ONE / 0.15
			m.roughness = 0.25
			m.emission_enabled = true
			m.emission = Color(0.74, 0.58, 0.33)
			m.emission_energy_multiplier = 0.16
		"pared":
			m = _lit(Color(0.9, 0.87, 0.78), 0.26)
		"techo":
			m = _lit(Color(0.88, 0.87, 0.82), 0.28)
		"calle":            # the street's light at the door and the windows
			m = _lit(Color(0.88, 0.94, 1.0), 1.4)
		"luz":              # the tubes
			m = _lit(Color(0.96, 1.0, 0.95), 1.9)
		"bar":              # the bar's light behind its shut door
			m = _lit(Color(0.98, 0.78, 0.46), 0.75)
		"maquina":          # the drinks machine's lit front
			m = _lit(Color(0.75, 0.9, 1.0), 1.0)
		"tablon":           # the board of departures
			m = _lit(Color(0.05, 0.05, 0.06), 0.05)
		"vidrio":           # the glass of the ticket windows
			m = StandardMaterial3D.new()
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.75, 0.88, 0.9, 0.2)
			m.roughness = 0.1
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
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

## its door in the town, where you come out to and which way you face there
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
	var ring := PackedVector2Array([INSIDE + Vector2(-HALF - 0.6, -0.6), INSIDE + Vector2(HALF + 0.6, -0.6), INSIDE + Vector2(HALF + 0.6, D + 0.6), INSIDE + Vector2(-HALF - 0.6, D + 0.6)])
	MapData.decks.append({"o": INSIDE + Vector2(0.0, D / 2.0), "poly": ring, "r2": (HALF + 2.0) * (HALF + 2.0) + (D / 2.0 + 2.0) * (D / 2.0 + 2.0), "top": level})
	transform = Transform3D(Basis.IDENTITY, Vector3(INSIDE.x, level, INSIDE.y))
	W.add_child(self)
	in_door = INSIDE + Vector2(0.0, 0.45)
	in_spawn = INSIDE + Vector2(0.0, 1.4)
	clerk_spot = INSIDE + Vector2(WINDOWS[0], PART + 0.8)
	client_spot = INSIDE + Vector2(WINDOWS[0], PART - 0.75)
	_shell()
	_office()
	_left_wall()
	_right_wall()
	_seats()
	_lockers()
	_lamps()
	home()
	_commit()
	_indoors(self)

func _indoors(n: Node) -> void:
	if n is MeshInstance3D or n is Label3D:
		(n as VisualInstance3D).layers = 1 << 10
	for c in n.get_children():
		_indoors(c)

## words on a wall: `at` their middle, `facing` the way they look
func _label(s: String, at: Vector3, facing: Vector3, px: int, hex: int, pixel := 0.004) -> Label3D:
	var l := Label3D.new()
	l.text = s
	l.font_size = px
	l.pixel_size = pixel
	l.modulate = Parts.col(hex)
	l.outline_size = 0
	l.double_sided = false
	l.transform = Transform3D(Basis(Vector3.UP.cross(facing).normalized(), Vector3.UP, facing), at)
	add_child(l)
	props += 1
	return l

# ---------------- the room ----------------
func _shell() -> void:
	box(-HALF, -0.2, 0.0, 2.0 * HALF, 0.2, D, "suelo")
	box(-HALF, TALL, 0.0, 2.0 * HALF, 0.2, D, "techo")
	for sx in [-1.0, 1.0]:
		var x: float = HALF if sx > 0.0 else -HALF - 0.2
		box(x, 0.0, 0.0, 0.2, TALL, D, "pared")
		var xi: float = HALF - 0.012 if sx > 0.0 else -HALF
		box(xi, 0.0, 0.0, 0.012, 1.3, D, "azulejo")                               # (the tiles, up to the shoulder, and their dark edge)
		box(xi - (0.008 if sx > 0.0 else 0.0), 1.3, 0.0, 0.02, 0.05, D, WOOD)
	box(-HALF, 0.0, D, 2.0 * HALF, TALL, 0.2, "pared")
	box(OFFICE_X + 0.15, 0.0, D - 0.012, HALF - OFFICE_X - 0.15 - 0.012, 1.3, 0.012, "azulejo")     # (each piece stops at the next one's face: no two share a plane)
	box(OFFICE_X + 0.15, 1.3, D - 0.02, HALF - OFFICE_X - 0.15 - 0.02, 0.05, 0.02, WOOD)
	# the front from inside: the glass door in the middle, slid open while you are here; a barred window at each side;
	# the street bright beyond them
	var door := [-1.2, 1.2]
	var top := 2.45
	var wins: Array = [[-4.9, -2.4], [2.4, 4.9]]
	var cuts: Array = [[-HALF, -4.9, 0.0, TALL], [-4.9, -2.4, 0.0, 1.25], [-4.9, -2.4, 2.4, TALL], [-2.4, door[0], 0.0, TALL], [door[0], door[1], top, TALL],
		[door[1], 2.4, 0.0, TALL], [2.4, 4.9, 0.0, 1.25], [2.4, 4.9, 2.4, TALL], [4.9, HALF, 0.0, TALL]]
	for q in cuts:
		box(q[0], q[2], -0.2, q[1] - q[0], q[3] - q[2], 0.2, "pared")
	for q in [[-HALF + 0.012, door[0] - 0.08], [door[1] + 0.08, HALF - 0.012]]:
		box(q[0], 0.0, 0.0, q[1] - q[0], 1.2, 0.012, "azulejo")
	box(door[0], 0.0, -0.34, door[1] - door[0], top, 0.02, "calle")
	for x in [door[0], door[1] - 0.05]:                                             # (its frame, inside the opening)
		box(x, 0.0, -0.14, 0.05, top, 0.12, ALU)
	box(door[0] + 0.05, top - 0.05, -0.14, door[1] - door[0] - 0.1, 0.062, 0.12, ALU)
	for sx in [-1.0, 1.0]:                                                          # (its two leaves, slid aside behind the wall's ends)
		var lx: float = door[1] - 0.17 if sx > 0.0 else door[0] + 0.01
		box(lx, 0.0, -0.1, 0.16, top, 0.03, "vidrio")
		box(lx + (0.12 if sx < 0.0 else 0.0), 0.0, -0.11, 0.04, top, 0.05, ALU)
	box(door[0] - 0.2, 0.0, 0.25, door[1] - door[0] + 0.4, 0.014, 1.0, 0x3a332c)   # the mat
	for w in wins:
		box(w[0], 1.25, -0.34, w[1] - w[0], 1.15, 0.02, "calle")
		for x in [w[0], w[1] - 0.05]:
			box(x, 1.25, -0.16, 0.05, 1.15, 0.1, 0xe8e4da)
		box(w[0] - 0.03, 1.212, -0.16, w[1] - w[0] + 0.06, 0.05, 0.2, 0xe8e4da)
		box(w[0] - 0.03, 2.35, -0.16, w[1] - w[0] + 0.06, 0.062, 0.1, 0xe8e4da)
		box((w[0] + w[1]) / 2.0 - 0.025, 1.25, -0.16, 0.05, 1.15, 0.06, 0xe8e4da)
		var n := 11
		for k in range(n):                                                          # (the bars, outside the glass)
			box(w[0] + (w[1] - w[0]) * (k + 0.5) / n - 0.01, 1.25, -0.3, 0.02, 1.15, 0.02, 0x2a2c2e)
		for y in [1.55, 2.1]:
			box(w[0], y, -0.3, w[1] - w[0], 0.02, 0.02, 0x2a2c2e)
		var rx: float = (w[0] + w[1]) / 2.0 - 0.7                                   # a radiator under it
		box(rx, 0.25, 0.02, 1.4, 0.6, 0.09, 0xdcd8cc)
		for k in range(14):
			box(rx + 0.03 + k * 0.1, 0.27, 0.11, 0.05, 0.56, 0.012, 0xcfcabb)
		props += 1
	drum(Vector3(1.85, 0.0, 0.55), 0.19, 0.22, 0.62, 0x4a4f55, 10)                 # a bin by the door
	drum(Vector3(1.85, 0.62, 0.55), 0.23, 0.23, 0.03, 0x2f3236, 10)
	props += 1
	solid(Vector3(0, TALL / 2.0, -0.2), Vector3(2.0 * HALF + 0.8, TALL, 0.4))
	solid(Vector3(0, TALL / 2.0, D + 0.2), Vector3(2.0 * HALF + 0.8, TALL, 0.4))
	for sx in [-1.0, 1.0]:
		solid(Vector3(sx * (HALF + 0.2), TALL / 2.0, D / 2.0), Vector3(0.4, TALL, D + 0.8))
	solid(Vector3(0, TALL + 0.1, D / 2.0), Vector3(2.0 * HALF + 0.8, 0.2, D + 0.8))
	solid(Vector3(1.85, 0.35, 0.55), Vector3(0.44, 0.7, 0.44))

# ---------------- the ticket office ----------------
## Its partition across the room's right and middle: wood below, cream above, a stone shelf under two windows; the
## first serves (glass, a grille to speak through, a slot), the second has its blind down. What is behind the glass
## is seen, never walked: a till and a roll of tickets on the shelf, a chair, filing cabinets, box files.
func _office() -> void:
	var thick := 0.15
	var edges: Array = [-HALF - 0.05]            # (into the side wall: its end shares no plane with the tiles)
	for c in [WINDOWS[1], WINDOWS[0]]:
		edges.append(c - WIN_W / 2.0)
		edges.append(c + WIN_W / 2.0)
	edges.append(OFFICE_X)
	for i in range(0, edges.size() - 1, 2):                                         # the wall between and beside the windows
		box(edges[i], SILL, PART, edges[i + 1] - edges[i], TALL - SILL, thick, "pared")
	for c in WINDOWS:                                                               # ...and over them
		box(c - WIN_W / 2.0, WIN_TOP, PART, WIN_W, TALL - WIN_TOP, thick, "pared")
	box(-HALF - 0.05, 0.0, PART - 0.02, OFFICE_X + HALF + 0.05, SILL, thick + 0.02, WOOD)         # below: panelled in wood
	for x in range(-11, 3):
		box(x * 0.5 + 0.0, 0.08, PART - 0.03, 0.02, SILL - 0.16, 0.012, 0x4f3622)
	box(-HALF - 0.05, 0.0, PART - 0.035, OFFICE_X + HALF + 0.05, 0.08, 0.015, 0x3a2a1c)
	box(OFFICE_X, 0.0, PART, thick, TALL, D - PART, "pared")                        # its side wall, with the door of the office (shut)
	box(OFFICE_X + thick, 0.0, PART + 0.95, 0.03, 2.05, 0.85, 0x7a5a3a)
	box(OFFICE_X + thick + 0.03, 1.0, PART + 1.66, 0.04, 0.03, 0.1, ALU)
	for z in [PART + 0.89, PART + 1.8]:
		box(OFFICE_X + thick, 0.0, z, 0.045, 2.11, 0.06, 0x4f3622)
	box(OFFICE_X + thick, 2.05, PART + 0.89, 0.045, 0.06, 0.97, 0x4f3622)
	_label("PRIVADO", Vector3(OFFICE_X + thick + 0.035, 1.6, PART + 1.37), Vector3(1, 0, 0), 30, 0xf0ead8)
	# the band over the windows
	box(-HALF + 0.3, 2.38, PART - 0.03, OFFICE_X + HALF - 0.6, 0.42, 0.03, 0x1f3f6a)
	_label("VENTA DE BILLETES", Vector3((-HALF + OFFICE_X) / 2.0, 2.59, PART - 0.036), Vector3(0, 0, -1), 64, 0xf4f1e6, 0.005)
	var n := 0
	for c in WINDOWS:
		n += 1
		var x0: float = c - WIN_W / 2.0
		box(x0 - 0.12, SILL - 0.045, PART - 0.3, WIN_W + 0.24, 0.05, thick + 0.55, 0x8d877b)     # the stone shelf, through the wall
		for x in [x0, x0 + WIN_W - 0.05]:                                                       # the frame
			box(x, SILL, PART + 0.03, 0.05, WIN_TOP - SILL, 0.08, ALU)
		box(x0, WIN_TOP - 0.05, PART + 0.03, WIN_W, 0.05, 0.08, ALU)
		box(x0 + WIN_W / 2.0 - 0.09, 2.2, PART - 0.012, 0.18, 0.16, 0.012, 0xf4f1e6)             # its number
		_label(str(n), Vector3(c, 2.28, PART - 0.016), Vector3(0, 0, -1), 44, 0x1f3f6a)
		if n == 1:
			box(x0 + 0.05, SILL + 0.14, PART + 0.06, WIN_W - 0.1, WIN_TOP - SILL - 0.19, 0.012, "vidrio")
			box(x0 + 0.05, SILL + 0.12, PART + 0.055, WIN_W - 0.1, 0.02, 0.022, ALU)             # (the slot's upper lip)
			box(c - 0.09, 1.55, PART + 0.05, 0.18, 0.18, 0.03, ALU)                              # the grille to speak through
			for k in range(3):
				box(c - 0.06, 1.585 + k * 0.045, PART + 0.045, 0.12, 0.015, 0.006, 0x2a2c2e)
			# behind the glass: the till and the roll of tickets on the shelf, a lamp
			box(c + 0.22, SILL, PART + 0.3, 0.34, 0.12, 0.3, 0x2f3236)
			box(c + 0.25, SILL + 0.12, PART + 0.42, 0.28, 0.16, 0.04, 0x1a1c1e)
			box(c + 0.27, SILL + 0.14, PART + 0.415, 0.24, 0.12, 0.006, 0x4a8a5a)
			drum(Vector3(c - 0.42, SILL, PART + 0.38), 0.06, 0.06, 0.07, 0xf0e6c0, 10)
			drum(Vector3(c - 0.42, SILL, PART + 0.38), 0.02, 0.02, 0.075, 0x2f3236, 6)
		else:
			box(x0 + 0.05, SILL, PART + 0.07, WIN_W - 0.1, WIN_TOP - SILL - 0.05, 0.02, 0xd9d2bd)   # the blind, down
			for k in range(10):
				box(x0 + 0.05, SILL + 0.05 + k * 0.105, PART + 0.064, WIN_W - 0.1, 0.012, 0.008, 0xbfb79f)
			box(c - 0.24, 1.5, PART + 0.045, 0.48, 0.2, 0.012, 0xf4f1e6)
			_label("CERRADO", Vector3(c, 1.6, PART + 0.04), Vector3(0, 0, -1), 40, 0xb0281e)
		props += 2
	# the office, seen through the glass: a chair pushed back, filing cabinets, box files on a shelf, a fan
	var bz := D - 0.55
	for k in range(3):
		box(-5.7 + k * 0.5, 0.0, bz, 0.46, 1.32, 0.5, 0x7d858c)
		for d in range(4):
			box(-5.68 + k * 0.5, 0.06 + d * 0.32, bz - 0.012, 0.42, 0.28, 0.012, 0x8a9299)
			box(-5.55 + k * 0.5, 0.2 + d * 0.32, bz - 0.022, 0.16, 0.02, 0.012, ALU)
	box(-3.9, 1.45, D - 0.3, 3.4, 0.03, 0.3, WOOD)
	for k in range(15):
		box(-3.85 + k * 0.22, 1.48, D - 0.27, 0.08 + (k % 3) * 0.02, 0.3, 0.24, [0x3d5a80, 0x8a3a2a, 0x4a6a3a, 0x2f3236][k % 4])
	box(-3.2, 0.0, PART + 1.25, 0.46, 0.44, 0.46, 0x2f3236)                           # the chair (nobody on it)
	box(-3.2, 0.44, PART + 1.65, 0.46, 0.5, 0.06, 0x2f3236)
	box(0.2, 0.0, D - 0.7, 0.9, 0.74, 0.6, WOOD)                                      # a desk in its corner, a fan on it
	drum(Vector3(0.65, 0.74, D - 0.4), 0.09, 0.07, 0.04, 0xd8d4c8, 10)
	drum(Vector3(0.65, 0.78, D - 0.4), 0.015, 0.015, 0.2, 0xd8d4c8, 6)
	box(0.5, 0.96, D - 0.44, 0.3, 0.3, 0.06, 0xbfc6cb)
	props += 6
	solid(Vector3((-HALF + OFFICE_X) / 2.0, TALL / 2.0, PART + thick / 2.0), Vector3(OFFICE_X + HALF, TALL, thick + 0.04))
	solid(Vector3(OFFICE_X + thick / 2.0, TALL / 2.0, (PART + D) / 2.0), Vector3(thick + 0.04, TALL, D - PART))

# ---------------- the wall at your left: the bar's door, the board ----------------
func _left_wall() -> void:
	var x := HALF - 0.012
	# the bar's glass door, shut, its light behind
	box(x - 0.02, 0.0, BAR_DOOR.x, 0.02, 2.2, BAR_DOOR.y - BAR_DOOR.x, "bar")
	for z in [BAR_DOOR.x - 0.06, (BAR_DOOR.x + BAR_DOOR.y) / 2.0 - 0.03, BAR_DOOR.y]:
		box(x - 0.06, 0.0, z, 0.05, 2.2, 0.06, WOOD)
	box(x - 0.06, 2.2, BAR_DOOR.x - 0.06, 0.06, 0.07, BAR_DOOR.y - BAR_DOOR.x + 0.12, WOOD)
	for z in [BAR_DOOR.x, (BAR_DOOR.x + BAR_DOOR.y) / 2.0 + 0.03]:
		box(x - 0.05, 0.0, z, 0.03, 0.3, (BAR_DOOR.y - BAR_DOOR.x) / 2.0 - 0.03, WOOD)
	for z in [(BAR_DOOR.x + BAR_DOOR.y) / 2.0 - 0.16, (BAR_DOOR.x + BAR_DOOR.y) / 2.0 + 0.1]:
		box(x - 0.09, 1.0, z, 0.03, 0.3, 0.03, ALU)
	box(x - 0.03, 2.36, BAR_DOOR.x - 0.3, 0.03, 0.4, BAR_DOOR.y - BAR_DOOR.x + 0.6, 0xf4f1e6)
	_label("CAFETERÍA EL STOP", Vector3(x - 0.036, 2.56, (BAR_DOOR.x + BAR_DOOR.y) / 2.0), Vector3(-1, 0, 0), 52, 0xb0281e)
	props += 2
	# the board of departures: where to, which bay, and what has become of it
	var z0 := BOARD.x
	var z1 := BOARD.y
	box(x - 0.05, 1.5, z0, 0.05, 1.45, z1 - z0, "tablon")
	for q in [[1.5 - 0.04, 0.04], [2.95, 0.04]]:
		box(x - 0.06, q[0], z0 - 0.04, 0.06, q[1], z1 - z0 + 0.08, ALU)
	for z in [z0 - 0.04, z1]:
		box(x - 0.06, 1.5, z, 0.06, 1.45, 0.04, ALU)
	_label("SALIDAS", Vector3(x - 0.056, 2.8, (z0 + z1) / 2.0), Vector3(-1, 0, 0), 46, 0xf2c230)
	for k in range(ROUTES.size()):
		var y := 2.58 - k * 0.185
		_label(ROUTES[k], Vector3(x - 0.056, y, z0 + 0.8), Vector3(-1, 0, 0), 26, 0xf2c230)
		_label(str(k % 5 + 1), Vector3(x - 0.056, y, z0 + 1.62), Vector3(-1, 0, 0), 26, 0xf2c230)
		_label("SUPRIMIDO", Vector3(x - 0.056, y, z1 - 0.48), Vector3(-1, 0, 0), 26, 0xe2402c)
		routes += 1

# ---------------- the wall at your right: the drinks machine, the toilets, the notices ----------------
func _right_wall() -> void:
	var x := -HALF + 0.012
	# a drinks machine (no make on it)
	box(x, 0.0, 0.75, 0.78, 1.86, 0.98, 0x8a2a22)
	box(x + 0.78, 0.55, 0.83, 0.012, 1.2, 0.56, "maquina")
	for k in range(4):
		for j in range(3):
			box(x + 0.792, 0.62 + k * 0.28, 0.87 + j * 0.17, 0.006, 0.2, 0.12, [0xd83a2a, 0x2a6ad8, 0x3aa84a, 0xe8a020][(k + j) % 4])
	box(x + 0.78, 0.18, 0.9, 0.012, 0.22, 0.5, 0x1a1c1e)
	box(x + 0.78, 0.9, 1.47, 0.012, 0.5, 0.18, 0x2f3236)
	box(x + 0.792, 1.2, 1.53, 0.008, 0.08, 0.02, ALU)
	_label("REFRESCOS", Vector3(x + 0.8, 1.76, 1.24), Vector3(1, 0, 0), 30, 0xf4f1e6)
	solid(Vector3(x + 0.39, 0.93, 1.24), Vector3(0.8, 1.86, 1.0))
	# the door of the toilets, shut
	box(x, 0.0, 2.75, 0.03, 2.05, 0.85, 0x6f8a8a)
	for z in [2.69, 3.6]:
		box(x, 0.0, z, 0.045, 2.11, 0.06, 0xe8e4da)
	box(x, 2.05, 2.69, 0.045, 0.06, 0.97, 0xe8e4da)
	box(x + 0.03, 1.0, 2.84, 0.04, 0.03, 0.1, ALU)
	box(x, 2.2, 2.9, 0.012, 0.2, 0.55, 0xf4f1e6)
	_label("ASEOS", Vector3(x + 0.016, 2.3, 3.175), Vector3(1, 0, 0), 36, 0x1f3f6a)
	# the cork board of notices
	box(x, 1.35, 4.15, 0.03, 0.95, 1.4, 0xb08a58)
	for q in [[1.35 - 0.04, 0.04], [2.3, 0.04]]:
		box(x, q[0], 4.11, 0.04, q[1], 1.48, WOOD)
	for z in [4.11, 5.55]:
		box(x, 1.35, z, 0.04, 0.95, 0.04, WOOD)
	box(x + 0.03, 1.78, 4.3, 0.004, 0.42, 0.6, 0xf4f1e6)
	_label("AVISO", Vector3(x + 0.036, 2.1, 4.6), Vector3(1, 0, 0), 30, 0xb0281e)
	_label("SERVICIOS\nSUPRIMIDOS\nHASTA NUEVO\nAVISO", Vector3(x + 0.036, 1.92, 4.6), Vector3(1, 0, 0), 16, 0x2a2c2e)
	for q in [[1.45, 4.35, 0.26, 0.2, 0xe8e0a8], [1.5, 5.0, 0.3, 0.42, 0xf4f1e6], [1.98, 5.02, 0.2, 0.28, 0xd8e4ee], [1.44, 4.7, 0.2, 0.22, 0xf0d8d0]]:
		box(x + 0.03, q[0], q[1], 0.004, q[3], q[2], q[4])
	props += 6

# ---------------- the seats ----------------
## n seats on a beam from x0 along +x, at z, looking the way `turn` says (1: at the door, -1: at the back wall)
func _row(x0: float, z: float, n: int, turn: float) -> void:
	var pitch := 0.56
	box(x0, 0.3, z - 0.04, n * pitch, 0.06, 0.08, 0x33363a)
	for k in [0, n]:
		var lx: float = x0 + k * pitch - (0.05 if k > 0 else 0.0)
		box(lx, 0.0, z - 0.03, 0.05, 0.3, 0.06, 0x33363a)
		box(lx, 0.0, z - 0.22, 0.05, 0.03, 0.44, 0x33363a)
	for k in range(n):
		var sx: float = x0 + k * pitch + 0.04
		box(sx, 0.36, z - 0.23, pitch - 0.08, 0.05, 0.46, SEAT)                      # the pan
		box(sx, 0.41, z + (0.19 if turn > 0.0 else -0.24), pitch - 0.08, 0.42, 0.05, SEAT)      # the back (behind whoever sits: away from where they look)
		seats += 1

func _seats() -> void:
	for x0 in [1.55, -5.2]:
		_row(x0, 2.95, 5, 1.0)          # (they look at the door...
		_row(x0, 3.55, 5, -1.0)         # ...and these at the back wall: back to back)
		solid(Vector3(x0 + 1.4, 0.45, 3.25), Vector3(2.8, 0.9, 1.1))
	props += 4

# ---------------- the left luggage ----------------
## A bank of lockers against the back wall, past the office's corner: six columns of three, grey; the bottom one of
## column AJAR stands ajar, and the saffron is in it.
func _lockers() -> void:
	var x0 := LOCKERS.position.x
	var z0 := LOCKERS.position.y
	var wide := LOCKERS.size.x / 6.0
	var tall := 0.6
	box(x0 - 0.03, 0.0, z0, LOCKERS.size.x + 0.06, 0.1, LOCKERS.size.y - 0.014, 0x4a4f55)                 # the plinth
	box(x0 - 0.03, 0.1 + 3.0 * tall, z0, LOCKERS.size.x + 0.06, 0.04, LOCKERS.size.y, 0x5c646c)   # the top
	box(x0, 0.1, D - 0.036, LOCKERS.size.x, 3.0 * tall, 0.02, 0x4a4f55)                             # the back
	for c in range(7):
		box(x0 + c * wide - 0.015, 0.1, z0, 0.03, 3.0 * tall, LOCKERS.size.y - 0.03, 0x5c646c)
	for r in range(1, 3):
		box(x0, 0.1 + r * tall - 0.01, z0 + 0.01, LOCKERS.size.x, 0.02, LOCKERS.size.y - 0.04, 0x5c646c)
	for c in range(6):
		for r in range(3):
			lockers += 1
			var dx := x0 + c * wide + 0.025
			var dy := 0.1 + r * tall + 0.02
			if c == AJAR and r == 0:                                                # the one left ajar: its door swung out on its hinge
				_put(Vector3(dx, dy, z0), 1.15)
				box(0.0, 0.0, -0.02, wide - 0.05, tall - 0.04, 0.02, 0x7f8c99)
				box(wide - 0.14, tall / 2.0 - 0.05, -0.04, 0.04, 0.1, 0.02, ALU)
				home()
				continue
			box(dx, dy, z0 - 0.02, wide - 0.05, tall - 0.04, 0.02, 0x7f8c99 if (c + r) % 2 == 0 else 0x76838f)
			box(dx + wide - 0.14, dy + tall / 2.0 - 0.05, z0 - 0.04, 0.04, 0.1, 0.02, ALU)
			_label(str(c * 3 + (3 - r)), Vector3(dx + 0.12, dy + tall - 0.14, z0 - 0.022), Vector3(0, 0, -1), 18, 0x2a2c2e)
	box(x0 + 0.6, 2.12, D - 0.03, LOCKERS.size.x - 1.2, 0.34, 0.03, 0x1f3f6a)
	_label("CONSIGNA", Vector3(x0 + LOCKERS.size.x / 2.0, 2.29, D - 0.036), Vector3(0, 0, -1), 52, 0xf4f1e6)
	solid(Vector3(x0 + LOCKERS.size.x / 2.0, 1.0, z0 + LOCKERS.size.y / 2.0), Vector3(LOCKERS.size.x + 0.06, 2.0, LOCKERS.size.y))
	_saffron(Vector3(x0 + (AJAR + 0.5) * wide, 0.12, z0 + 0.27))

## the hidden saffron: small, down in the open locker
func _saffron(at: Vector3) -> void:
	props += 1
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.22, 0), Vector3(0.025, 0.44, 0.025)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.09, 0.48, sin(k * 1.257) * 0.09), Vector3(0.085, 0.15, 0.085)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.54, 0), Vector3(0.04, 0.1, 0.04)))
	flower.position = at
	flower.scale = Vector3.ONE * 0.6
	add_child(flower)
	saffron_spot = INSIDE + Vector2(at.x, at.z)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "estacion", "hidden": true})      # (hidden: Sistemas keeps count of these)

## where a piece stands: `at` its foot, turned `yaw` about the upright (until home())
func _put(at: Vector3, yaw := 0.0) -> void:
	_xf = Transform3D(Basis(Vector3.UP, yaw), at)
	props += 1

# ---------------- the light ----------------
func _lamps() -> void:
	for z in [1.6, 4.3, 7.3]:
		for x in [-3.6, 0.0, 3.6]:
			if z > PART and x < OFFICE_X:
				box(x - 0.6, TALL - 0.05, z - 0.4, 1.2, 0.05, 0.1, "luz")
				continue
			box(x - 0.62, TALL - 0.03, z - 0.09, 1.24, 0.03, 0.18, 0xd8d6cc)
			box(x - 0.6, TALL - 0.07, z - 0.05, 1.2, 0.04, 0.1, "luz")
	for at in [Vector3(-3.6, 2.7, 1.8), Vector3(0.0, 2.7, 2.2), Vector3(3.6, 2.7, 1.8), Vector3(-3.0, 2.7, 4.6), Vector3(2.6, 2.7, 4.8), Vector3(3.9, 2.6, 7.0), Vector3(-2.3, 2.6, 7.3)]:
		var lamp := OmniLight3D.new()
		lamp.position = at
		lamp.light_color = Color(0.95, 1.0, 0.94)
		lamp.omni_range = 5.5
		lamp.light_energy = 0.42
		lamp.shadow_enabled = false
		lamp.light_cull_mask = 1 << 10
		add_child(lamp)
