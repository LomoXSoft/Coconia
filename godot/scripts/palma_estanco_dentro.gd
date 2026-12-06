extends "res://scripts/obra.gd"
## The inside of the tobacconist's of the Calle de la Palma (palma_estanco.gd builds its front). The user, 1 December
## 2026: "tan solo necesita la flecha y el interior, que vendan tabaco. NPC: La Estanquera, mediana edad, rubia
## rizada. [...] Foto de Tomasa Malvora tachada (prohibido su paso) en la pared, que se vea bien." A set built far out
## in the fields, like the other shops', walked into by the green arrow before its door (entradas.gd).
##
## There is no photo of the real shop's inside: the room is my own. A narrow, deep shop (deep enough that the way out by the door and the pack on the counter are not within reach of each other: estanquera.gd REACH):
##   - a floor of cream and red tiles, cream walls, a white ceiling with two lit panels;
##   - the front from inside as it is outside: the door with its bead curtain and its transom in the middle, the shop
##     window at your right as you come in, its display seen from behind;
##   - across the back, a wooden counter with the till, a little glass case and a flap at its left end; behind it,
##     shelving full of plain packs under a brown band (TABACO);
##   - on the back wall, by the shelving and facing the door, a notice: PROHIBIDO EL PASO over a photo of Tomasa
##     Malvora with a red cross through it, and her name under it (the user's; the words are theirs: "prohibido su
##     paso"). The photo is a passport photo taken once of her own look (tomasa.gd, portrait.gd), as the map's
##     markers take theirs; with no screen (the tests) it stays a plain card;
##   - on your left, a tall cabinet of cigar boxes (PUROS); on your right, a low chest of drawers under a board of
##     plain postcards (SELLOS Y SOBRES).
## The goods are plain boxes with no brand, no marks and no warnings. Nobody is modelled here: the user wants a clerk,
## "La Estanquera", and tobacco on sale, and both are Sistemas's to make, at `clerk_spot` and `sale_spot`.
##
## What a place you go into has to give (game.gd _use_door): `door_out`, `out_spawn`, `out_h` on the street; `in_door`
## and `in_spawn` in the set; `open` (the shop's hours: palma_estanco.gd set_open keeps it). For Sistemas: `clerk_spot`
## and `clerk_h` (behind the counter, looking at the room), `client_spot` and `client_h` (before it), `sale_spot` (just
## before the counter, in the world: not over it). The room: +z deeper in, the door at z = 0, in the middle of x = 0; looking in, +x is on
## your left.

const INSIDE := Vector2(-1900.0, 700.0)         # where the set is: 215 m from any street, 226 m from the map's nearest
                                                # tree, 114 m from its nearest field, 620 m from the nearest other set
const X0 := -2.35                               # its right wall as you come in (the shop window's side)...
const X1 := 1.85                                # ...and its left wall
const D := 6.6                                  # how deep it is
const TALL := 2.8
const DOOR_HALF := 0.525
const DOOR_TOP := 2.3
const HALF := 1.85                             # (for the camera inside, entradas.gd room(): half the room across, by its narrower side)
const SHOP_WIN := Rect2(-2.125, 0.55, 1.1, 1.75)  # the shop window from inside: from x, from y, how wide, how high
const COUNTER := Rect2(-2.35, 4.5, 3.3, 0.6)    # the counter: from x, from z, how long (x), how deep (z)
const C_H := 0.95
const SH_D := 0.28                              # the shelving behind the counter: how deep
const NOTICE := 0.6                             # the notice: its middle, along the back wall from the left corner
const PHOTO := Vector2(0.56, 0.69)
const WOOD := 0x8a5a34
const WOOD_D := 0x6a4226
const WOOD_L := 0xb88a50
const BAND := 0x5c2c22                          # the brown of the shop's signs
const WORDS := 0xf0e2c0
const CARD := 0xf4f0e6
const RED := 0xc8281e
const STEEL := 0xb9bbbd
const BEADS := [0xe6d8b8, 0xcdbb94]
const PACKS := [0xe8e2d4, 0x8a2f2a, 0x2f4a6a, 0xcfa23a, 0x3f6a4a, 0xd9c9a3, 0x6a3a5a, 0x2a2a2e, 0xb8b0a0, 0x9a5a2a]
const CIGARS := [0x9a6a3a, 0x7a4a26, 0xc09a5a, 0x5a3418, 0xa8703a]
const POSTCARDS := [0x6fb6c4, 0xe3b23c, 0xc9483b, 0x4f9a63, 0xe58a2e, 0x8a5aa5, 0x3f7fb5, 0xd9d2c0]

var door_out: Vector2
var out_spawn: Vector2
var out_h := 0.0
var in_door: Vector2
var in_spawn: Vector2
var open := false               # the shop's hours (palma_estanco.gd)
var clerk_spot: Vector2         # behind the counter...
var clerk_h := PI               # ...looking at the room
var client_spot: Vector2        # before it
var client_h := 0.0
var sale_spot: Vector3          # before the counter, in the world, at its top: where what is sold floats (Sistemas)
var props := 0
var goods := 0                  # how many things are on its shelves (the self-test)
var photo: MeshInstance3D       # Tomasa's photo on the notice
var photo_taken := false        # a real photo was taken (never without a screen)
var notice_at: Vector3          # the middle of the photo, in the world
var notice_words: Array = []    # what the notice says
var _n := 0                     # (for the goods: the same every time)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: StandardMaterial3D = null
	match (String(key) if key is String else ""):
		"suelo":            # cream and red tiles, chequered
			var img := Image.create(32, 32, false, Image.FORMAT_RGB8)
			for y in range(32):
				for x in range(32):
					var red := (x < 16) != (y < 16)
					var c := Color(0.66, 0.33, 0.25) if red else Color(0.9, 0.85, 0.72)
					if x % 16 == 0 or y % 16 == 0:
						c = c.darkened(0.22)
					img.set_pixel(x, y, c)
			m = StandardMaterial3D.new()
			m.albedo_texture = ImageTexture.create_from_image(img)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3(1.0 / 0.6, 1.0, 1.0 / 0.6)
			m.roughness = 0.4
			m.emission_enabled = true
			m.emission = Color(0.8, 0.7, 0.6)
			m.emission_energy_multiplier = 0.16
		"pared":            # cream
			m = _lit(Color(0.95, 0.9, 0.76), 0.3)
		"techo":
			m = _lit(Color(0.95, 0.95, 0.93), 0.32)
		"calle":            # the street's light at the door and the window
			m = _lit(Color(0.88, 0.94, 1.0), 1.4)
		"luz":              # the ceiling's lit panels
			m = _lit(Color(1.0, 0.99, 0.95), 1.8)
		"cristal":          # the glass of the case and of the cabinet
			m = StandardMaterial3D.new()
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.75, 0.88, 0.9, 0.22)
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

## its door on the street, where you come out to and which way you face there
func build(world, at: Vector2, out: Vector2, heading: float) -> void:
	W = world
	door_out = at
	out_spawn = out
	out_h = heading
	var top := -1e9
	for dx in range(int(X0) - 2, int(X1) + 3):
		for dz in range(-2, int(D) + 3):
			top = maxf(top, MapData.height(INSIDE + Vector2(dx, dz)))
	level = top + 0.03
	var edge := PackedVector2Array([INSIDE + Vector2(X0 - 0.6, -0.6), INSIDE + Vector2(X1 + 0.6, -0.6), INSIDE + Vector2(X1 + 0.6, D + 0.6), INSIDE + Vector2(X0 - 0.6, D + 0.6)])
	MapData.decks.append({"o": INSIDE + Vector2((X0 + X1) / 2.0, D / 2.0), "poly": edge, "r2": 5.0 * 5.0 + (D / 2.0 + 2.0) * (D / 2.0 + 2.0), "top": level})
	transform = Transform3D(Basis.IDENTITY, Vector3(INSIDE.x, level, INSIDE.y))
	W.add_child(self)
	in_door = INSIDE + Vector2(0.0, 0.45)
	in_spawn = INSIDE + Vector2(0.0, 1.4)
	var mid := COUNTER.position.x + 1.55
	clerk_spot = INSIDE + Vector2(mid, COUNTER.end.y + 0.62)
	client_spot = INSIDE + Vector2(mid, COUNTER.position.y - 0.7)
	# (the user, 1 December 2026: "adelanta un poco la posicion del tabaco, esta justo encima de la estanquera y clippea el
	# mostrador y su cara": the pack floats before the counter, clear of it, and to one side of whoever sells and whoever buys)
	sale_spot = Vector3(INSIDE.x + COUNTER.position.x + 0.85, level + C_H + 0.05, INSIDE.y + COUNTER.position.y - 0.3)
	_shell()
	_front()
	_counter()
	_shelving()
	_cabinet()
	_drawers()
	_notice()
	_lamps()
	home()
	_commit()
	_indoors(self)
	_take_photo()                  # (on its own: nothing waits for it)

func _indoors(n: Node) -> void:
	if n is MeshInstance3D or n is Label3D:
		(n as VisualInstance3D).layers = 1 << 10
	for c in n.get_children():
		_indoors(c)

## a plain box of goods, one of `cols`, the same every time
func _thing(x: float, y: float, z: float, w: float, h: float, d: float, cols: Array) -> void:
	_n += 1
	box(x, y, z, w, h, d, cols[(_n * 7 + (_n >> 1)) % cols.size()])
	goods += 1

# ---------------- the room ----------------
func _shell() -> void:
	home()
	quad(Vector3(X0, 0, 0), Vector3(X1, 0, 0), Vector3(X1, 0, D), Vector3(X0, 0, D), "suelo", Vector3.UP)
	quad(Vector3(X0, TALL, 0), Vector3(X1, TALL, 0), Vector3(X1, TALL, D), Vector3(X0, TALL, D), "techo", Vector3.DOWN)
	quad(Vector3(X0, 0, 0), Vector3(X0, 0, D), Vector3(X0, TALL, D), Vector3(X0, TALL, 0), "pared", Vector3(1, 0, 0))
	quad(Vector3(X1, 0, 0), Vector3(X1, 0, D), Vector3(X1, TALL, D), Vector3(X1, TALL, 0), "pared", Vector3(-1, 0, 0))
	quad(Vector3(X0, 0, D), Vector3(X1, 0, D), Vector3(X1, TALL, D), Vector3(X0, TALL, D), "pared", Vector3(0, 0, -1))
	# a skirting of dark wood round the three walls
	box(X0 - 0.015, 0.0, 0.0, 0.035, 0.12, D, WOOD_D)        # (its back a little into the wall: not on the plane of the furniture against it)
	box(X1 - 0.02, 0.0, 0.0, 0.035, 0.12, D, WOOD_D)
	box(X0, 0.0, D - 0.02, X1 - X0, 0.12, 0.035, WOOD_D)
	pieces += 8
	var wide := X1 - X0
	var cx := (X0 + X1) / 2.0
	solid(Vector3(cx, TALL / 2.0, -0.2), Vector3(wide + 0.8, TALL, 0.4))
	solid(Vector3(cx, TALL / 2.0, D + 0.2), Vector3(wide + 0.8, TALL, 0.4))
	solid(Vector3(X1 + 0.2, TALL / 2.0, D / 2.0), Vector3(0.4, TALL, D + 0.8))
	solid(Vector3(X0 - 0.2, TALL / 2.0, D / 2.0), Vector3(0.4, TALL, D + 0.8))
	solid(Vector3(cx, TALL + 0.1, D / 2.0), Vector3(wide + 0.8, 0.2, D + 0.8))

## The front from inside: the door in the middle with its frame, its transom and its bead curtain, the street bright
## beyond; at your right the shop window, its display seen from behind
func _front() -> void:
	face(Vector2(X0, 0.0), Vector2(X1, 0.0))            # (x from the right wall, z into the room)
	var dx0 := -DOOR_HALF - X0
	var dx1 := DOOR_HALF - X0
	var wx0 := SHOP_WIN.position.x - X0
	var win := Rect2(wx0, SHOP_WIN.position.y, SHOP_WIN.size.x, SHOP_WIN.size.y)
	masonry(0.0, X1 - X0, 0.0, TALL, [Rect2(dx0, 0.0, dx1 - dx0, DOOR_TOP), win], [], "pared")
	# the door
	quad(Vector3(dx0, 0, -0.3), Vector3(dx1, 0, -0.3), Vector3(dx1, DOOR_TOP, -0.3), Vector3(dx0, DOOR_TOP, -0.3), "calle", Vector3(0, 0, 1))
	box(dx0, 0.0, -0.1, 0.07, DOOR_TOP, 0.1, WOOD_L)
	box(dx1 - 0.07, 0.0, -0.1, 0.07, DOOR_TOP, 0.1, WOOD_L)
	box(dx0 + 0.07, DOOR_TOP - 0.07, -0.1, dx1 - dx0 - 0.14, 0.07, 0.1, WOOD_L)
	box(dx0 + 0.07, 2.0, -0.1, dx1 - dx0 - 0.14, 0.05, 0.1, WOOD_L)
	var n := 16                                          # the bead curtain
	var span := dx1 - dx0 - 0.18
	for i in range(n):
		box(dx0 + 0.09 + span * i / n, 0.06, -0.16, span / n - 0.012, 1.94, 0.012, BEADS[i % 2])
	box(dx0 - 0.1, 0.0, 0.25, dx1 - dx0 + 0.2, 0.014, 0.8, 0x4a3a30)      # the mat
	# the shop window: the glass bright with the street, its frame, the display's two shelves seen from behind
	quad(Vector3(win.position.x, win.position.y, -0.3), Vector3(win.end.x, win.position.y, -0.3), Vector3(win.end.x, win.end.y, -0.3), Vector3(win.position.x, win.end.y, -0.3), "calle", Vector3(0, 0, 1))
	box(win.position.x, win.position.y, -0.09, 0.06, win.size.y, 0.09, WOOD_L)
	box(win.end.x - 0.06, win.position.y, -0.09, 0.06, win.size.y, 0.09, WOOD_L)
	box(win.position.x + 0.06, win.end.y - 0.06, -0.09, win.size.x - 0.12, 0.06, 0.09, WOOD_L)
	box(win.position.x + 0.06, win.position.y, -0.09, win.size.x - 0.12, 0.06, 0.09, WOOD_L)
	for shelf in range(2):
		var sy := win.position.y + 0.2 + shelf * 0.62
		box(win.position.x + 0.08, sy - 0.03, -0.27, win.size.x - 0.16, 0.03, 0.16, WOOD_D)
		var gx := win.position.x + 0.12
		while gx < win.end.x - 0.22:
			_thing(gx, sy, -0.25, 0.11, 0.16, 0.08, PACKS)
			gx += 0.15
	home()
	pieces += 6

## The counter across the back: wood, a darker top, panels on its front, a flap at its left end; on it the till, a
## little glass case of lighters and a tray
func _counter() -> void:
	home()
	var x0 := COUNTER.position.x
	var x1 := COUNTER.end.x
	var z0 := COUNTER.position.y
	var z1 := COUNTER.end.y
	box(x0, 0.0, z0, x1 - x0, C_H - 0.04, z1 - z0, WOOD)
	box(x0, C_H - 0.04, z0 - 0.04, x1 - x0 + 0.02, 0.04, z1 - z0 + 0.08, WOOD_D)
	var px := x0 + 0.1
	while px < x1 - 0.5:                                                           # its front, in sunk panels
		box(px, 0.14, z0 - 0.014, 0.66, 0.62, 0.014, WOOD_D)
		box(px + 0.05, 0.19, z0 - 0.028, 0.56, 0.52, 0.014, WOOD)
		px += 0.78
	box(x0, 0.0, z0 - 0.02, x1 - x0, 0.1, 0.02, WOOD_D)                             # its plinth
	# the flap, down: a board from the counter's end to the left wall, and a low gate under it
	box(x1 + 0.02, C_H - 0.04, z0 + 0.05, X1 - x1 - 0.02, 0.04, z1 - z0 - 0.1, WOOD_D)
	box(x1 + 0.04, 0.12, z0 + 0.26, X1 - x1 - 0.08, 0.72, 0.03, WOOD)
	# the till, its screen towards whoever is behind
	var tx := x0 + 2.25
	box(tx - 0.22, C_H, z0 + 0.12, 0.44, 0.1, 0.4, 0x2a2a2e)
	box(tx - 0.2, C_H + 0.1, z0 + 0.2, 0.4, 0.06, 0.24, 0x3a3a3e)
	box(tx - 0.17, C_H + 0.16, z0 + 0.14, 0.34, 0.24, 0.03, 0x1a1a1c)
	box(tx - 0.15, C_H + 0.18, z0 + 0.17, 0.3, 0.2, 0.012, 0x4a7ab0)
	# a little glass case of lighters, towards you
	var gx := x0 + 0.25
	box(gx, C_H, z0 + 0.06, 0.7, 0.02, 0.36, WOOD_D)
	for i in range(8):
		_thing(gx + 0.05 + 0.08 * i, C_H + 0.02, z0 + 0.12, 0.035, 0.08, 0.02, POSTCARDS)
		_thing(gx + 0.05 + 0.08 * i, C_H + 0.02, z0 + 0.26, 0.035, 0.08, 0.02, POSTCARDS)
	box(gx, C_H + 0.02, z0 + 0.06, 0.7, 0.2, 0.012, "cristal")
	box(gx, C_H + 0.02, z0 + 0.41, 0.7, 0.2, 0.012, "cristal")
	box(gx, C_H + 0.22, z0 + 0.06, 0.7, 0.012, 0.362, "cristal")
	# the tray for the change
	box(x0 + 1.25, C_H, z0 + 0.1, 0.3, 0.014, 0.2, 0x3a3430)
	solid(Vector3((x0 + X1) / 2.0, 0.55, (z0 + z1) / 2.0), Vector3(X1 - x0, 1.1, z1 - z0 + 0.08))
	pieces += 9
	props += 3

## Behind the counter, on the back wall: cupboards below, five shelves of plain packs above, a brown band over them
## with its word. It leaves the left end of the wall free, for the notice.
func _shelving() -> void:
	face(Vector2(X1, D), Vector2(X0, D))                # (x from the left corner, z out of the wall)
	var a := 1.25
	var b := X1 - X0
	box(a, 0.0, 0.0, b - a, 0.9, SH_D + 0.06, WOOD)
	box(a, 0.9, 0.0, b - a, 0.03, SH_D + 0.08, WOOD_D)
	var cx := a + 0.04
	while cx < b - 0.3:                                 # the cupboards' doors
		box(cx, 0.08, SH_D + 0.06, 0.66, 0.76, 0.014, WOOD_D)
		box(cx + 0.57, 0.44, SH_D + 0.074, 0.03, 0.1, 0.02, STEEL)
		cx += 0.72
	box(a + 0.03, 0.93, 0.0, b - a - 0.06, 1.42, 0.02, WOOD_D)        # the back of the shelves
	box(a, 0.93, 0.0, 0.03, 1.42, SH_D, WOOD)
	box(b - 0.03, 0.93, 0.0, 0.03, 1.42, SH_D, WOOD)
	for sy: float in [0.93, 1.2, 1.47, 1.74, 2.01]:
		if sy > 0.94:
			box(a + 0.03, sy - 0.025, 0.02, b - a - 0.06, 0.025, SH_D - 0.02, WOOD)
		var x := a + 0.06
		while x < b - 0.12:
			_thing(x, sy, 0.1, 0.062, 0.1 + 0.02 * (_n % 2), 0.16, PACKS)
			x += 0.074
	box(a - 0.02, 2.35, 0.0, b - a + 0.02, 0.3, SH_D + 0.03, BAND)
	notice_words.append("TABACO")
	_text("TABACO", Vector3((a + b) / 2.0, 2.5, SH_D + 0.045), 60, WORDS, 0.004)
	home()
	pieces += 8
	props += 1

## On your left: a tall cabinet, cupboards below and glass shelves of cigar boxes above, its word over it
func _cabinet() -> void:
	face(Vector2(X1, 0.0), Vector2(X1, D))              # (x from the front wall, z out of the wall)
	var a := 0.8
	var b := 3.7
	var deep := 0.34
	box(a, 0.0, 0.0, b - a, 0.8, deep, WOOD)
	box(a + 0.04, 0.08, deep, (b - a) / 2.0 - 0.06, 0.66, 0.014, WOOD_D)
	box((a + b) / 2.0 + 0.02, 0.08, deep, (b - a) / 2.0 - 0.06, 0.66, 0.014, WOOD_D)
	box(a, 0.8, 0.0, b - a, 0.03, deep + 0.02, WOOD_D)
	box(a + 0.03, 0.83, 0.0, b - a - 0.06, 1.4, 0.02, CARD)
	box(a, 0.83, 0.0, 0.03, 1.4, deep, WOOD)
	box(b - 0.03, 0.83, 0.0, 0.03, 1.4, deep, WOOD)
	box(a, 2.23, 0.0, b - a, 0.05, deep, WOOD)
	for sy: float in [0.83, 1.18, 1.53, 1.88]:
		if sy > 0.84:
			box(a + 0.03, sy - 0.012, 0.02, b - a - 0.06, 0.012, deep - 0.04, "cristal")
		var x := a + 0.08
		while x < b - 0.3:
			_thing(x, sy, 0.06, 0.24, 0.07, 0.2, CIGARS)
			if _n % 3 != 0:
				_thing(x + 0.02, sy + 0.07, 0.07, 0.2, 0.06, 0.18, CIGARS)
			x += 0.29
	box(a, 2.28, 0.0, b - a, 0.24, 0.03, BAND)
	notice_words.append("PUROS")
	_text("PUROS", Vector3((a + b) / 2.0, 2.4, 0.045), 52, WORDS, 0.004)
	home()
	solid(Vector3(X1 - deep / 2.0, 1.15, (a + b) / 2.0), Vector3(deep, 2.3, b - a))
	pieces += 9
	props += 1

## On your right: a low chest of small drawers and, on the wall over it, a board of plain postcards with its word
func _drawers() -> void:
	face(Vector2(X0, D), Vector2(X0, 0.0))              # (x from the back wall, z out of the wall)
	var a := D - 3.75
	var b := D - 0.75
	var deep := 0.32
	box(a, 0.0, 0.0, b - a, 0.9, deep, WOOD)
	box(a - 0.02, 0.9, 0.0, b - a + 0.04, 0.03, deep + 0.02, WOOD_D)
	for row in range(4):
		for col in range(7):
			var dx := a + 0.05 + col * 0.418
			var dy := 0.08 + row * 0.2
			box(dx, dy, deep, 0.378, 0.17, 0.014, WOOD_L)
			box(dx + 0.166, dy + 0.07, deep + 0.014, 0.045, 0.025, 0.014, STEEL)
	box(a + 0.1, 1.2, 0.0, b - a - 0.2, 0.9, 0.02, 0x7a8a6a)                # the board
	for row in range(4):
		for col in range(14):
			_thing(a + 0.17 + col * 0.19, 1.25 + row * 0.2, 0.02, 0.15, 0.11, 0.012, POSTCARDS)
	box(a + 0.1, 2.14, 0.0, b - a - 0.2, 0.2, 0.03, BAND)
	notice_words.append("SELLOS Y SOBRES")
	_text("SELLOS Y SOBRES", Vector3((a + b) / 2.0, 2.24, 0.045), 36, WORDS, 0.004)
	home()
	solid(Vector3(X0 + deep / 2.0, 0.47, D - (a + b) / 2.0), Vector3(deep, 0.94, b - a))
	pieces += 5
	props += 1

## The notice on the back wall, facing the door: a white card, PROHIBIDO EL PASO in red, Tomasa Malvora's photo in a
## red frame with a red cross through it, her name under it
func _notice() -> void:
	face(Vector2(X1, D), Vector2(X0, D))                # (x from the left corner, z out of the wall)
	var cx := NOTICE
	var cy := 1.56
	box(cx - 0.47, 1.0, 0.0, 0.94, 1.36, 0.016, CARD)
	box(cx - 0.47, 1.0, 0.016, 0.94, 0.03, 0.012, RED)
	box(cx - 0.47, 2.33, 0.016, 0.94, 0.03, 0.012, RED)
	notice_words.append("PROHIBIDO EL PASO")
	_text("PROHIBIDO", Vector3(cx, 2.22, 0.03), 38, RED, 0.004)
	_text("EL PASO", Vector3(cx, 2.06, 0.03), 38, RED, 0.004)
	notice_words.append("TOMASA MALVORA")
	_text("TOMASA MALVORA", Vector3(cx, 1.11, 0.03), 24, 0x2a221c, 0.004)
	# the photo's frame, and the photo itself: a piece of its own, so that its picture can be put on it later
	var hw := PHOTO.x / 2.0
	var hh := PHOTO.y / 2.0
	box(cx - hw - 0.03, cy - hh - 0.03, 0.016, PHOTO.x + 0.06, 0.03, 0.014, RED)
	box(cx - hw - 0.03, cy + hh, 0.016, PHOTO.x + 0.06, 0.03, 0.014, RED)
	box(cx - hw - 0.03, cy - hh, 0.016, 0.03, PHOTO.y, 0.014, RED)
	box(cx + hw, cy - hh, 0.016, 0.03, PHOTO.y, 0.014, RED)
	photo = MeshInstance3D.new()
	var card := QuadMesh.new()
	card.size = PHOTO
	photo.mesh = card
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.albedo_color = Color("cdd9e6")                   # (the photo booth's blue, until the photo comes)
	photo.material_override = pm
	photo.transform = _xf * Transform3D(Basis.IDENTITY, Vector3(cx, cy, 0.03))
	photo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(photo)
	notice_at = transform * photo.transform.origin
	# the cross through it: two red bars from corner to corner, before the photo
	bar(Vector3(cx - hw, cy - hh, 0.05), Vector3(cx + hw, cy + hh, 0.05), 0.06, 0.014, RED)
	bar(Vector3(cx - hw, cy + hh, 0.066), Vector3(cx + hw, cy - hh, 0.066), 0.06, 0.014, RED)
	home()
	pieces += 4
	props += 1

## Tomasa's passport photo, taken once in a little world of its own and put on the notice (as the map's markers take
## theirs: marcas.gd). With no screen nothing is ever drawn: the card stays plain.
func _take_photo() -> void:
	if DisplayServer.get_name() == "headless" or photo == null:
		return
	var portrait = load("res://scripts/portrait.gd")        # (loaded here, not preloaded: this script is loaded with the world)
	var tomasa = load("res://scripts/tomasa.gd")
	var look: Dictionary = tomasa.TOMASA_LOOK
	var vp: SubViewport = portrait.viewport(look.duplicate(), Vector2i(256, 316))
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	W.add_child(vp)                                   # (with the world, not with the set: the set is put away while you are out of it)
	var tries := 0
	while not vp.is_inside_tree() and tries < 900:
		await RenderingServer.frame_post_draw
		tries += 1
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image() if vp.get_texture() != null else null
	vp.queue_free()
	if img == null or img.is_empty() or not is_instance_valid(photo):
		return
	var pm := photo.material_override as StandardMaterial3D
	pm.albedo_color = Color.WHITE
	pm.albedo_texture = ImageTexture.create_from_image(img)
	photo_taken = true

## Two lit panels in the ceiling, and four lamps that cast no shadows: two over the room, one behind the counter,
## one before the notice
func _lamps() -> void:
	home()
	for z: float in [1.7, 4.4]:
		box(-0.85, TALL - 0.025, z - 0.15, 1.2, 0.04, 0.3, "luz")
		box(-0.88, TALL - 0.012, z - 0.18, 1.26, 0.045, 0.36, 0xd8d6cc)
	for at in [Vector3(-0.25, 2.4, 1.6), Vector3(-0.25, 2.4, 3.6), Vector3(-0.6, 2.4, 5.5), Vector3(1.2, 2.3, 5.4)]:
		var lamp := OmniLight3D.new()
		lamp.position = at
		lamp.light_color = Color(1.0, 0.96, 0.9)
		lamp.omni_range = 5.0
		lamp.light_energy = 0.4
		lamp.shadow_enabled = false
		lamp.light_cull_mask = 1 << 10
		add_child(lamp)
