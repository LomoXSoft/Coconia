extends "res://scripts/obra.gd"
## House 6 of the pedestrian Calle del Salvador, south side, between house 4 (salvador_4, salv_cuatro.gd) and the walled
## plot (salv_solar.gd): house salvador_6 of the map, the café-bar's house, built by hand (the user, 2 Dec 2026: «Vamos
## con 4 y 6», with photos of both fronts).
##
## Three storeys. Below, buff brick; from the east: a folding iron gate of lattice before a dark doorway; the bar's door
## deep in a doorway lined with pale travertine, three steps up to a door of green frames, posters on the doorway's
## side, an orange awning over it and over the gate; a long board over them, cream fading to salmon, «Onis Café» in green
## script (the user's name for the bar); a wide window of green frames, frosted below, in a travertine surround; a shield on
## an iron bracket square to the wall, «CAFÉ ONIS BAR»; by the gate, the little black sign of another bar, «el eslabón»; the meters' white boxes; the flats' door, a striped curtain in it, a
## marble frame and step. Out in the street: two wine barrels for tables and two high round tables of metal.
## Above, orange brick: on the west a bay coming out 0.5 m with a wide window on each floor, its roller blind most of the
## way down and a dark post in its middle; on the east a balcony on each floor with a solid parapet of brick and a coping
## of white stone (the lower one with a thin black rail over it), a balcony door behind a roller blind and the outdoor
## box of an air conditioner. The eaves on a white soffit, a range of tiles falling to the street, a chimney behind.
##
## Sources: the user's photos from Street View of March 2013 («4 C. Salvador», «6 C. Salvador»): what each thing is and
## the order they come in, their sizes against the doors. The map's line of the front (9.25 m). Mine: the hours, the
## light inside. The names are the user's (Onis; El Eslabón: «En vez El Escalón diremos El Eslabón»).
##
## Frame: origin at the front's east end (the map's hd.o), +x along it westwards, +z out of it (north, the street).

const HOUSE := "salvador_6"
const NAME := "Onis Café"                 # (the user's name for it, 2 Dec 2026: «En vez de Rollings diremos Onis»)
const SCRIPT := "res://assets/fuentes/KaushanScript-Regular.ttf"
const BOARD_TEX := "res://assets/calle_real/rotulo_salv6.png"      # (tools/calle_real/texturas_salv46.py)
const GF := 3.5                           # the first floor
const F2 := 6.4                           # the second
const TOP := 9.2                          # the eaves
const EAVE := 0.55
const PITCH := 0.3
const RANGE := 3.5
const HEAD := 2.6                         # the heads of the ground floor's doors, level
const GATE := [0.22, 1.42]                # the iron gate, along the front
const DOOR := [1.75, 3.05]                # the bar's doorway
const RECESS := 1.25                      # how deep it goes
const WINDOW := Rect2(3.95, 0.75, 2.1, 1.7)
const FLATS := [7.75, 8.65, 2.0]          # the flats' door: x0, x1, head
const BOARD := Rect2(1.55, 2.75, 3.45, 0.42)
const SHIELD_X := 6.3
const BAY := [4.7, 9.0]                   # the bay over the window and the flats' door
const BAY_OUT := 0.5
const BAL := [0.12, 4.72]                  # the balconies
const BAL_OUT := 0.95
const BAL_DOOR := [1.2, 3.4]
const BARRELS := [Vector2(1.5, 0.55), Vector2(3.4, 0.6)]
const TABLES := [Vector2(4.6, 0.65), Vector2(5.65, 0.7)]
const BAR_HOURS := [[8.0, 15.5], [18.0, 24.0]]   # every day (mine)

const GREEN := 0x1f7a3a
const GREEN_D := 0x16562a
const AWNING := 0xd8603a
const AWNING_D := 0xb84c2c
const WHITE := 0xeeede8
const STONE_W := 0xe6e2d8
const BLIND := 0xd9d0b8
const BLIND_D := 0xb8af98
const IRON_G := 0x56605a                  # the gate's iron, painted grey-green
const FROST := 0xc4ccc8
const DARK := 0x15181b
const METAL := 0x9a9c9e
const OAK := 0x8a5a34
const HOOP := 0x3a3a3c

var openings := 0
var balconies := 0
var fits := false
var out_of := Vector2.ZERO
var feet: Array = []                      # each ground-floor door's foot over the street under it
var grounds: Array = []
var terrace: Array = []                   # the barrels and the tables, on the map
var door_bar := Vector2.ZERO
var bar_open := true
var top_y := TOP
var _ln := 0.0
var _lit: Node3D
var _shut: Node3D

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"buff":             # the buff brick of the ground floor
			m = Tex.mat(Tex.pick("brick_buff") + "@1.15", Color(1.2, 1.06, 0.82))
		"naranja":          # the orange brick above
			m = Tex.mat(Tex.pick("brick_orange") + "@1.15", Color(1.22, 0.86, 0.66))
		"medianera":        # the walls on the neighbours' side and on the yard
			m = Tex.mat("painted_plaster_wall", Color(0.8, 0.78, 0.74))
		"travertino":       # the pale travertine of the doorway and round the window
			m = _glow(Tex.mat("granular_concrete", Color(0.86, 0.82, 0.74)), 0.1)
		"marmol":
			m = _glow(Tex.mat("granular_concrete", Color(0.93, 0.92, 0.9)), 0.12)
		"rotulo":
			var t: Texture2D = Parts.texture(BOARD_TEX)
			var bm := StandardMaterial3D.new()
			bm.albedo_texture = t
			bm.roughness = 1.0
			bm.metallic_specular = 0.0
			m = _glow(bm, 0.12)
		"luz":              # glass with the bar's light behind it
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(0.3, 0.3, 0.27)
			lm.emission_enabled = true
			lm.emission = Color(1.0, 0.86, 0.6)
			lm.emission_energy_multiplier = 0.35
			m = lm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var o := Vector2(hd["o"][0], hd["o"][1])
	var u := Vector2(hd["u"][0], hd["u"][1]).normalized()
	_ln = float(hd["len"])
	var pa := o
	var pb := o + u * _ln
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(pa.x, 0.0, pa.y))
	var lows := 99.0
	var highs := -99.0
	for k in range(9):
		var h := MapData.height(spot(_ln * k / 8.0, 0.45))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02
	transform.origin.y = level
	W.add_child(self)
	var lid: Array = []
	var on_front: Array = []
	var found := 0
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var q := _here(p)
		var f := false
		if p.distance_to(pa) < 0.05:
			f = true
			q = Vector2.ZERO
		elif p.distance_to(pb) < 0.05:
			f = true
			q = Vector2(_ln, 0.0)
		if f:
			found += 1
		on_front.append(f)
		lid.append(q)
	fits = found == 2
	var rn := lid.size()
	var skip: Array = []
	for i in range(rn):
		if on_front[i] and on_front[(i + 1) % rn]:
			skip.append(i)
	ring_walls(lid, -1.5, TOP, "medianera", skip)
	home()
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds.append(ground(x, 0.4))
	_bajo()
	_terraza()
	_alto()
	_tejado(lid)
	_commit()
	_lit = _node("Abierto")
	_cristales(true)
	_commit_to(_lit)
	_shut = _node("Cerrado")
	_cristales(false)
	_commit_to(_shut)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	door_bar = spot((DOOR[0] + DOOR[1]) / 2.0, 0.9)
	set_open(open_at(1, 12.0))

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _gx(x: float) -> float:
	return ground(x, 0.4)

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

func _letrero(s: String, at: Vector3, hex: int, pixel: float) -> Label3D:
	var l: Label3D = _text(s, at, 64, hex, pixel)
	var ft = load(SCRIPT) if ResourceLoader.exists(SCRIPT) else null
	if ft is Font:
		l.font = ft
	return l

# ---------------- the ground floor ----------------
func _bajo() -> void:
	var g_gate := _gx((GATE[0] + GATE[1]) / 2.0)
	var gate := Rect2(GATE[0], g_gate, GATE[1] - GATE[0], HEAD - 0.3 - g_gate)
	var g_door := _gx((DOOR[0] + DOOR[1]) / 2.0)
	var door := Rect2(DOOR[0], g_door, DOOR[1] - DOOR[0], HEAD - g_door)
	var g_fl := _gx((FLATS[0] + FLATS[1]) / 2.0)
	var flats := Rect2(FLATS[0], g_fl + 0.12, FLATS[1] - FLATS[0], FLATS[2] - g_fl - 0.12)
	masonry(0.0, _ln, -1.5, GF, [gate, door, WINDOW, flats], [], "buff", "buff")
	_verja(gate)
	_portal(door)
	_ventana(WINDOW)
	_cortina(flats)
	_toldo()
	# the board over the awning: cream to salmon, the words in green script
	sign_board(BOARD.position.x, BOARD.position.y, BOARD.size.x, BOARD.size.y, 0.0, 0.07, 0x3c342c, "rotulo", 0.02)
	_letrero(NAME, Vector3(BOARD.get_center().x, BOARD.get_center().y, 0.095), GREEN, 0.0052)
	_escudo()
	# the meters' boxes and their cables, an alarm's plate
	box(6.62, 2.58, 0.0, 0.3, 0.45, 0.14, 0xe2ded2)
	box(6.98, 2.62, 0.0, 0.3, 0.42, 0.14, 0xe2ded2)
	box(7.35, 2.7, 0.0, 0.18, 0.24, 0.1, 0x9a9a96)
	for x: float in [6.77, 7.13, 7.44]:
		bar(Vector3(x, 3.0, 0.03), Vector3(x + 0.05, 3.35, 0.03), 0.015, 0.015, 0x161618)
	box(3.3, 1.45, 0.0, 0.26, 0.34, 0.012, 0xe8e4dc)
	box(3.32, 1.67, 0.012, 0.22, 0.09, 0.008, 0xb02a2a)

## the folding gate of iron lattice before a dark doorway, a step of travertine
func _verja(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	box(a.x, a.y, -0.3, r.size.x, r.size.y, 0.02, DARK)
	box(a.x - 0.02, a.y - 0.4, -0.06, r.size.x + 0.04, 0.42, 0.1, "travertino")
	var z := -0.1
	box(a.x, b.y - 0.07, z, r.size.x, 0.07, 0.04, IRON_G)
	box(a.x, a.y + 0.02, z, r.size.x, 0.05, 0.04, IRON_G)
	var n := 9
	for i in range(n + 1):
		var x := a.x + 0.02 + (r.size.x - 0.04) * i / n
		box(x - 0.012, a.y + 0.05, z + 0.005, 0.024, r.size.y - 0.12, 0.03, IRON_G)
	for i in range(n):                         # the lattice: two bars crossing in each bay, up the gate in three tiers
		var x0 := a.x + 0.02 + (r.size.x - 0.04) * i / n
		var x1 := a.x + 0.02 + (r.size.x - 0.04) * (i + 1) / n
		for t in range(3):
			var y0 := a.y + 0.08 + (r.size.y - 0.18) * t / 3.0
			var y1 := a.y + 0.08 + (r.size.y - 0.18) * (t + 1) / 3.0
			bar(Vector3(x0, y0, z + 0.03), Vector3(x1, y1, z + 0.03), 0.014, 0.008, IRON_G)
			bar(Vector3(x1, y0, z + 0.04), Vector3(x0, y1, z + 0.04), 0.014, 0.008, IRON_G)
	box(a.x + r.size.x * 0.5 - 0.02, a.y + 1.0, z - 0.03, 0.05, 0.12, 0.03, 0x2a2a2a)
	feet.append(a.y - _gx((a.x + b.x) / 2.0))
	openings += 1

## the bar's doorway: lined with travertine, three steps up, the door of green frames at its back, posters on its side
func _portal(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var g := a.y
	# the lining: two sides and the ceiling, a little proud into the opening
	box(a.x, g - 0.4, -RECESS, 0.04, HEAD - g + 0.4, RECESS + 0.01, "travertino")
	box(b.x - 0.04, g - 0.4, -RECESS, 0.04, HEAD - g + 0.4, RECESS + 0.01, "travertino")
	box(a.x, HEAD - 0.04, -RECESS, r.size.x, 0.04, RECESS + 0.01, "travertino")
	# the steps
	var steps := [[0.17, -0.36, 0.06], [0.34, -0.68, -0.36], [0.51, -RECESS, -0.68]]
	for s in steps:
		var top: float = g + float(s[0])
		box(a.x + 0.04, g - 0.4, float(s[1]), r.size.x - 0.08, top - g + 0.4, float(s[2]) - float(s[1]), "travertino")
		box(a.x + 0.04, top - 0.03, float(s[2]) - 0.03, r.size.x - 0.08, 0.035, 0.035, 0x5a5650)
	# the door at the back: green frames, a glazed leaf (its glass in _cristales)
	var f := g + 0.51
	var zd := -RECESS + 0.02
	for q in [[a.x + 0.04, f, 0.1, HEAD - f - 0.04], [b.x - 0.14, f, 0.1, HEAD - f - 0.04], [a.x + 0.04, HEAD - 0.42, r.size.x - 0.08, 0.1], [a.x + 0.04, f, r.size.x - 0.08, 0.12], [a.x + 0.5, f, 0.08, HEAD - f - 0.4]]:
		box(q[0], q[1], zd, q[2], q[3], 0.06, GREEN)
	box(a.x + 0.42, f + 1.0, zd + 0.06, 0.03, 0.22, 0.03, 0xb8b8b4)
	# posters on the doorway's west side (facing east into it)
	var px := b.x - 0.045
	var posters := [[-0.95, 1.55, 0.3, 0.42, 0xd8d0c0], [-0.55, 1.7, 0.28, 0.36, 0x6a8ab0], [-0.85, 1.05, 0.34, 0.4, 0x3a4a8a], [-0.45, 1.15, 0.22, 0.3, 0xe0d8b0], [-0.25, 1.75, 0.18, 0.26, 0xd8b0a0]]
	for p in posters:
		box(px - 0.006, g + float(p[1]), float(p[0]), 0.006, float(p[3]), float(p[2]), int(p[4]))
	feet.append(g - _gx((a.x + b.x) / 2.0))
	openings += 1

## the window: green frames, a rail at the frosted glass's top, a travertine surround and sill
func _ventana(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var z := -0.16
	stone_frame(r, 0.12, 0.03, "travertino")
	for q in [[a.x, a.y, 0.08, r.size.y], [b.x - 0.08, a.y, 0.08, r.size.y], [a.x, a.y, r.size.x, 0.08], [a.x, b.y - 0.08, r.size.x, 0.08], [a.x, a.y + 0.95, r.size.x, 0.04]]:
		box(q[0], q[1], z, q[2], q[3], 0.07, GREEN)
	box(a.x + 0.08, a.y + 0.08, z - 0.03, r.size.x - 0.16, 0.87, 0.02, FROST)
	openings += 1

## the flats' door: a curtain of stripes in it, a marble frame, a marble step
func _cortina(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var g := _gx((a.x + b.x) / 2.0)
	door_frame(r.grow(-0.004), 0.1, 0.03, "marmol")
	box(a.x - 0.1, g - 0.4, -0.04, r.size.x + 0.2, a.y - g + 0.406, 0.3, "marmol")
	box(a.x, a.y, -0.3, r.size.x, r.size.y, 0.02, DARK)
	var cols := [0xb03a2a, 0x2a3a6a, 0xe8e0c8, 0x6a4a34, 0x3a7a4a, 0xd8a030, 0x8a2a3a, 0xe8e0c8]
	var y := a.y + 0.04
	var k := 0
	while y < b.y - 0.06:
		var hgt := 0.05 + 0.04 * float(k % 3)
		box(a.x + 0.03, y, -0.14, r.size.x - 0.06, minf(hgt, b.y - 0.06 - y), 0.015, cols[k % cols.size()])
		y += hgt
		k += 1
	box(a.x, b.y - 0.06, -0.15, r.size.x, 0.03, 0.03, 0x8a8a86)
	feet.append(a.y - g)
	openings += 1

## the orange awning over the doorway and the gate: its white box on the wall, the canvas sloping out, a scalloped hem
func _toldo() -> void:
	var x0 := 0.15
	var x1 := 3.15
	var y_wall := 2.66
	var out := 1.1
	var drop := 0.32
	box(x0, y_wall - 0.02, 0.0, x1 - x0, 0.1, 0.12, WHITE)
	var n := Vector3(0.0, out - 0.1, drop).normalized()          # (square to the canvas, upwards)
	quad(Vector3(x0, y_wall, 0.1), Vector3(x1, y_wall, 0.1), Vector3(x1, y_wall - drop, out), Vector3(x0, y_wall - drop, out), AWNING, n)
	quad(Vector3(x0, y_wall - 0.01, 0.1), Vector3(x0, y_wall - drop - 0.01, out), Vector3(x1, y_wall - drop - 0.01, out), Vector3(x1, y_wall - 0.01, 0.1), AWNING_D, -n)
	box(x0, y_wall - drop - 0.06, out - 0.03, x1 - x0, 0.07, 0.05, WHITE)                 # its front bar, white
	var m := int((x1 - x0) / 0.18)
	for i in range(m):                                                                     # the hem: a scallop each 18 cm
		var cx := x0 + (x1 - x0) * (i + 0.5) / m
		box(cx - 0.08, y_wall - drop - 0.2, out, 0.16, 0.14, 0.012, AWNING)
		box(cx - 0.05, y_wall - drop - 0.24, out, 0.1, 0.04, 0.012, AWNING)
	for x: float in [x0 + 0.1, x1 - 0.1]:                                                  # its arms
		bar(Vector3(x, y_wall - 0.35, 0.02), Vector3(x, y_wall - drop - 0.03, out - 0.05), 0.025, 0.025, METAL)
	pieces += 1

## the shield on its iron bracket, square to the wall: «CAFÉ ONIS BAR» on both faces
func _escudo() -> void:
	var x := SHIELD_X
	bar(Vector3(x, 3.05, 0.0), Vector3(x, 3.05, 0.62), 0.03, 0.03, IRON)
	bar(Vector3(x, 2.7, 0.0), Vector3(x, 3.03, 0.45), 0.02, 0.02, IRON)
	var keep := _xf
	_xf = _xf * Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(x, 0.0, 0.35))
	# the shield: a black board with an orange rim, pointed below
	box(-0.27, 2.5, -0.02, 0.54, 0.5, 0.04, 0xc8502a)
	box(-0.24, 2.53, -0.03, 0.48, 0.44, 0.06, 0x1c1c1c)
	tbox(Transform3D(Basis(Vector3(0, 0, 1), PI / 4.0).scaled_local(Vector3(0.38, 0.38, 0.036)), Vector3(0.0, 2.5, 0.0)), 0xc8502a)
	tbox(Transform3D(Basis(Vector3(0, 0, 1), PI / 4.0).scaled_local(Vector3(0.31, 0.31, 0.05)), Vector3(0.0, 2.53, 0.0)), 0x1c1c1c)
	for side in [1.0, -1.0]:
		var lb: Label3D = _text("CAFÉ", Vector3(0.0, 2.89, 0.036 * side), 64, 0xe8673a, 0.003)
		var ln: Label3D = _text("ONIS", Vector3(0.0, 2.72, 0.036 * side), 64, 0xf2ead8, 0.0044)
		var lt: Label3D = _text("BAR", Vector3(0.0, 2.52, 0.036 * side), 64, 0xe8673a, 0.003)
		for l: Label3D in [lb, ln, lt]:
			l.double_sided = false
			if side < 0.0:
				l.transform = l.transform * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	_xf = keep
	pieces += 1
	_eslabon()

## the little sign of another bar by the gate, square to the wall: black, «BAR DE COPAS», three blue dots, «el eslabón»
func _eslabon() -> void:
	var keep := _xf
	_xf = _xf * Transform3D(Basis(Vector3.UP, PI / 2.0), Vector3(0.07, 0.0, 0.25))
	box(-0.2, 2.02, -0.025, 0.4, 0.55, 0.05, 0x161616)
	box(0.19, 2.3, -0.012, 0.06, 0.03, 0.024, 0x2a2a2a)
	for k in range(3):                       # its three blue dots, through to both faces
		box(-0.09 + 0.06 * k, 2.36 - 0.06 * k, -0.031, 0.045, 0.045, 0.062, 0x5a7ad8)
	for side in [1.0, -1.0]:
		var ls: Array = [_text("BAR DE COPAS", Vector3(0.0, 2.52, 0.027 * side), 64, 0xe8e8e8, 0.0012),
			_text("el eslabón", Vector3(0.0, 2.12, 0.027 * side), 64, 0xf0f0f0, 0.0017)]
		for l: Label3D in ls:
			l.double_sided = false
			if side < 0.0:
				l.transform = l.transform * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	_xf = keep
	pieces += 1

## out in the street: two wine barrels and two high tables of metal, each a solid of its own
func _terraza() -> void:
	for p: Vector2 in BARRELS:
		var g := ground(p.x, p.y)
		var c := Vector3(p.x, g + 0.006, p.y)
		drum(c, 0.27, 0.31, 0.45, OAK, 12)
		drum(c + Vector3(0, 0.45, 0), 0.31, 0.27, 0.45, OAK, 12)
		for y: float in [0.1, 0.36, 0.56, 0.8]:
			var r := 0.3 if y > 0.3 and y < 0.6 else 0.285
			drum(c + Vector3(0, y, 0), r + 0.008, r + 0.008, 0.035, HOOP, 12)
		_solid_round(p, 0.3, g, 0.92)
		terrace.append(spot(p.x, p.y))
	for p: Vector2 in TABLES:
		var g := ground(p.x, p.y)
		var c := Vector3(p.x, g + 0.006, p.y)
		box(p.x - 0.28, g + 0.006, p.y - 0.03, 0.56, 0.03, 0.06, METAL)
		box(p.x - 0.03, g + 0.008, p.y - 0.28, 0.06, 0.03, 0.56, METAL)
		drum(c, 0.035, 0.035, 1.06, METAL, 8)
		drum(c + Vector3(0, 1.06, 0), 0.3, 0.3, 0.025, 0xb4b6b8, 16)
		_solid_round(p, 0.3, g, 1.08)
		terrace.append(spot(p.x, p.y))

func _solid_round(p: Vector2, r: float, g: float, h: float) -> void:
	var pts: Array = []
	for k in range(8):
		var a := TAU * k / 8.0
		pts.append(p + Vector2(cos(a), sin(a)) * r)
	_prism(pts, g - 0.1, g + h)

# ---------------- the floors above ----------------
func _alto() -> void:
	var holes: Array = []
	for y: float in [GF, F2]:
		holes.append(Rect2(BAL_DOOR[0], y + 0.06, BAL_DOOR[1] - BAL_DOOR[0], 2.15))
	masonry(0.0, _ln, GF, TOP, holes, [], "naranja", "naranja")
	for h: Rect2 in holes:
		_persiana(h, 0.85)
	for y: float in [GF, F2]:
		_balcon(y, y == GF)
	_mirador()
	# the air conditioners' boxes on the balconies' wall
	for y: float in [GF + 1.35, F2 + 1.35]:
		box(0.32, y, 0.0, 0.78, 0.55, 0.28, 0xe8e8e4)
		box(0.42, y + 0.1, 0.28, 0.4, 0.36, 0.01, 0x5a5c5e)
		for k in range(5):
			box(0.42, y + 0.13 + k * 0.07, 0.29, 0.4, 0.015, 0.01, 0xc8cac8)
		box(0.98, y + 0.05, 0.28, 0.08, 0.42, 0.01, 0xb8bab8)

## a balcony door behind its roller blind, down that far
func _persiana(r: Rect2, drop: float) -> void:
	var a := r.position
	var b := r.end
	box(a.x + 0.02, a.y + 0.02, -0.28, r.size.x - 0.04, r.size.y - 0.04, 0.02, DARK)
	var top := b.y - 0.22
	var d := (top - a.y) * drop
	box(a.x + 0.04, top - d, -0.2, r.size.x - 0.08, d, 0.02, BLIND)
	var y := top - d + 0.04
	while y < top - 0.02:
		box(a.x + 0.04, y, -0.182, r.size.x - 0.08, 0.01, 0.012, BLIND_D)
		y += 0.05
	box(a.x, top, -0.22, r.size.x, 0.22, 0.06, BLIND_D)
	for q in [[a.x, a.y, 0.05, top - a.y], [b.x - 0.05, a.y, 0.05, top - a.y]]:
		box(q[0], q[1], -0.22, q[2], q[3], 0.05, 0x3a3c3e)
	openings += 1

## a balcony of brick: its slab, a solid parapet with a soldier course at its foot and a coping of white stone; the
## lower one with a thin black rail over the coping
func _balcon(y: float, rail: bool) -> void:
	var x0: float = BAL[0]
	var x1: float = BAL[1]
	var w := x1 - x0
	var ph := 0.92
	var t := 0.12
	box(x0, y - 0.3, 0.0, w, 0.36, BAL_OUT, "naranja")
	box(x0 - 0.01, y - 0.305, BAL_OUT - 0.01, w + 0.02, 0.2, 0.025, 0xa8583a)            # the soldier course along the slab's edge
	box(x0, y + 0.06, BAL_OUT - t, w, ph, t, "naranja")
	box(x0, y + 0.06, 0.0, t, ph, BAL_OUT - t, "naranja")
	box(x1 - t, y + 0.06, BAY_OUT, t, ph, BAL_OUT - t - BAY_OUT, "naranja")
	box(x0 - 0.02, y + 0.06 + ph, BAL_OUT - t - 0.03, w + 0.04, 0.05, t + 0.06, STONE_W)
	box(x0 - 0.02, y + 0.06 + ph, 0.0, t + 0.04, 0.05, BAL_OUT - t, STONE_W)
	box(x1 - t - 0.02, y + 0.06 + ph, BAY_OUT, t + 0.04, 0.05, BAL_OUT - t - BAY_OUT, STONE_W)
	if rail:
		var ry := y + 0.06 + ph + 0.05
		var zf := BAL_OUT - t / 2.0
		box(x0, ry + 0.26, zf - 0.015, w, 0.03, 0.03, 0x1c1c1e)
		var n := int(w / 0.12)
		for i in range(n + 1):
			box(x0 + w * i / n - 0.008, ry, zf - 0.008, 0.016, 0.27, 0.016, 0x1c1c1e)
	balconies += 1

## the bay on the west: brick, coming out 0.5 m, a wide window on each floor (a dark post in its middle, its roller
## blind most of the way down, a sill of white stone), a band of brick on end under each
func _mirador() -> void:
	var x0: float = BAY[0]
	var x1: float = BAY[1]
	var y0 := GF - 0.12
	var y1 := TOP - 0.02
	var wins: Array = [Rect2(x0 + 0.32, GF + 0.85, x1 - x0 - 0.64, 1.75), Rect2(x0 + 0.32, F2 + 0.85, x1 - x0 - 0.64, 1.75)]
	var keep := _xf
	_xf = Transform3D(Basis(), Vector3(0.0, 0.0, BAY_OUT))
	masonry(x0, x1, y0, y1, wins, [], "naranja", "naranja")
	for r: Rect2 in wins:
		_persiana(r, 0.92)
		box((r.position.x + r.end.x) / 2.0 - 0.035, r.position.y, -0.19, 0.07, r.size.y - 0.22, 0.07, 0x3a3c3e)
		box(r.position.x - 0.06, r.position.y - 0.054, -0.02, r.size.x + 0.12, 0.06, 0.08, STONE_W)
		box(BAL[1] + 0.005, r.position.y - 0.32, 0.0, x1 - BAL[1] + 0.005, 0.24, 0.03, 0xa8583a)
	_xf = keep
	# its sides and its underside
	box(x0, y0, 0.0, 0.03, y1 - y0, BAY_OUT, "naranja")
	box(x1 - 0.03, y0, 0.0, 0.03, y1 - y0, BAY_OUT, "naranja")
	box(x0 + 0.03, y0 + 0.004, 0.0, x1 - x0 - 0.06, 0.03, BAY_OUT - 0.01, 0x9a8a7a)

# ---------------- the roof ----------------
## a range of tiles falling to the street from a ridge 3.5 m back, flat behind; a white soffit; a chimney
func _tejado(lid: Array) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(lid)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), 0x8f8a80, Vector3.UP)
	var y0 := TOP + 0.1
	var zb := -RANGE
	var yb := y0 + PITCH * (EAVE - zb)
	top_y = yb
	roof([Vector3(0.02, y0, EAVE), Vector3(_ln - 0.02, y0, EAVE), Vector3(_ln - 0.02, yb, zb), Vector3(0.02, yb, zb)])
	ridge(Vector3(0.02, yb, zb), Vector3(_ln - 0.02, yb, zb))
	var x := 0.05
	while x < _ln - 0.12:
		box(x, y0 - 0.06, EAVE - 0.06, 0.16, 0.09, 0.09, 0x9a5e44)
		x += 0.2
	box(0.0, TOP - 0.02, 0.0, _ln, 0.12, EAVE, WHITE)
	box(0.0, TOP - 0.02, zb - 0.05, _ln, yb - TOP + 0.02, 0.05, "medianera")
	for e in [[0.03, -1.0], [_ln - 0.03, 1.0]]:
		var ex: float = e[0]
		quad(Vector3(ex, TOP - 0.02, 0.0), Vector3(ex, TOP - 0.02, zb), Vector3(ex, yb, zb), Vector3(ex, y0 + PITCH * EAVE, 0.0), "medianera", Vector3(float(e[1]), 0, 0))
	# the chimney behind the ridge, near the west end
	box(_ln - 1.6, TOP - 0.02, zb - 0.75, 0.6, yb - TOP + 1.0, 0.6, "medianera")
	box(_ln - 1.66, yb + 0.98, zb - 0.81, 0.72, 0.06, 0.72, 0x8a8680)
	box(_ln - 1.5, yb + 1.04, zb - 0.65, 0.4, 0.2, 0.4, 0x6a6660)

# ---------------- open or shut ----------------
## the glass of the window's top and of the bar's door: lit when it is open, dark when it is shut
func _cristales(lit: bool) -> void:
	var pane = "luz" if lit else 0x1f262c
	var r := WINDOW
	box(r.position.x + 0.08, r.position.y + 0.99, -0.19, r.size.x - 0.16, r.size.y - 1.07, 0.02, pane)
	var g := _gx((DOOR[0] + DOOR[1]) / 2.0)
	var f := g + 0.51
	box(DOOR[0] + 0.14, f + 0.12, -RECESS + 0.035, 0.36, HEAD - f - 0.58, 0.02, pane)
	box(DOOR[0] + 0.58, f + 0.12, -RECESS + 0.035, DOOR[1] - DOOR[0] - 0.76, HEAD - f - 0.58, 0.02, pane)

## The bar's hours (mine): every day 8:00-15:30 and 18:00-24:00. Always open in Modo Golismeo.
func open_at(_day: int, hour: float) -> bool:
	if golismeo():
		return true
	for span in BAR_HOURS:
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

func set_open(on: bool) -> void:
	bar_open = on
	if _lit != null:
		_lit.visible = on
	if _shut != null:
		_shut.visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var o: bool = open_at(int(game.weekday), float(game.clock))
		if o != bar_open:
			set_open(o)
