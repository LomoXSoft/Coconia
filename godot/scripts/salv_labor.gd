extends "res://scripts/obra.gd"
## The block of house cervantes_1 of the map, on the south side of the pedestrian Calle del Salvador, between the
## mouth of the Calle de Cervantes and the passage by the church: an old farmhouse ("casa de labor") built by hand
## (the user, 3 Dec 2026: «Si», go on with the pedestrian stretch; its fronts on the Salvador were the ones left).
##
## What it is (Street View, November 2024: «21», «19», «17», «15» and «13 C. Salvador», «6» and «8 C. Cervantes»):
## - a two-storey house of "aparejo toledano" -- buff brick with panels of white rubble in white lime, a pale band at
##   the upper floor, a foot of rubble -- in a U: a short wing on the Salvador at the passage's corner, a long one on
##   the passage by the church, a long one on the Calle de Cervantes (balconies, a brown garage door, barred windows);
##   tiled roofs with a brick cornice;
## - between them a yard; on the Salvador a tall cream wall with a red foot and a tiled top: the back of a lean-to
##   that falls into the yard;
## - the corner of the Salvador with the Cervantes: low cream walls with tiled tops, a small cream shed whose gable
##   rises over the wall on the Cervantes.
## The map's outline has a notch at that corner; the photos show a straight wall there, so the wall runs straight and
## the notch is inside the yard.
##
## Mine: the sizes by eye (against the doors and the storeys), the wings' depth, the roofs (the satellite only shows
## an L of tiles round a yard), how many openings on the passage, the yard. Left out: the house numbers, the
## convex mirror and the signs on the Cervantes corner.
##
## Frame: origin at the corner of the Salvador and the corner walls (the ring's point P3), the map's axes (x east, z
## south); `level` the middle of the ground under the outline.

const HOUSE := "cervantes_1"
const EAVE := 6.3                         # the eaves of the brick house
const RIDGE := 7.95
const WING := 6.0                         # how deep each wing is
const F1 := 3.05                          # the upper floor over the ground at the face's middle
const OVER := 0.32                        # the eaves' overhang
const NORTH_LEN := 9.6                    # the brick house's front on the Salvador
const CERV_FROM := 7.0                    # where it begins on the Cervantes
const TAPIA := 4.1                        # the lean-to's tall wall on the Salvador
const LEAN := 4.5                         # its depth
const LEAN_LOW := 3.0
const LOW := 3.0                          # the corner's low walls
const SHED := [1.4, 6.4, 5.0, 4.9]        # the shed on the Cervantes: from, to (along it), depth, its gable's peak
const CW := 0.74                          # the rubble panels: wide, tall, the brick between them
const CH := 0.5
const CB := 0.2
const CR := 0.16

const WOOD := 0x5a3c26
const WOOD_D := 0x46301e
const BLIND := 0x7a5434
const GLASS := 0x232c34
const IRON_D := 0x1d1d20
const GARAGE := 0x8a6438
const METER := 0xe8e6e0

var openings := 0
var balconies := 0
var fits := false
var grounds: Array = []                   # the ground at each of the ring's corners, from `level`
var faces := {}                           # each street face's middle and its way out (for the self-test)
var P := {}                               # the ring's corners in this frame
var yard_pts: Array = []
var outline := PackedVector2Array()       # the whole plot on the map, the notch closed (told to MapData)
var _fa := Vector2.ZERO                   # the face being built: its left end and its way along
var _fd := Vector2.RIGHT
var _fo := Vector2.DOWN

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the buff brick of the aparejo
			m = Tex.mat(Tex.pick("brick_buff"), Color(1.12, 1.26, 1.42))
		"mamposteria":      # its panels: white rubble in white lime
			m = _glow(Tex.mat("stone_wall", Color(1.78, 1.76, 1.7)), 0.12)
		"banda":            # the pale band at the upper floor, the sills
			m = Tex.mat("white_plaster_02", Color(0.94, 0.92, 0.88))
		"crema":            # the cream render of the walls
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.89, 0.72)), 0.06)
		"rojo":             # their red foot
			m = Tex.mat("painted_plaster_wall", Color(0.8, 0.38, 0.22))
		"medianera":
			m = Tex.mat("painted_plaster_wall", Color(0.84, 0.81, 0.75))
		"patio":            # the yard's floor of old concrete
			m = Tex.mat("painted_plaster_wall", Color(0.66, 0.63, 0.58))
		_:
			return super(key)
	_mats[key] = m
	return m

## where two lines cross (each a point and a way)
func _cross(p: Vector2, d: Vector2, q: Vector2, e: Vector2) -> Vector2:
	var den := d.x * e.y - d.y * e.x
	if absf(den) < 0.00001:
		return p
	var t := ((q.x - p.x) * e.y - (q.y - p.y) * e.x) / den
	return p + d * t

## a face from a to b seen from outside (a its left end): its frame, and where its ground is
func _cara(a: Vector2, b: Vector2) -> float:
	_fa = a
	_fd = (b - a).normalized()
	_fo = Vector2(-_fd.y, _fd.x)
	return face(a, b)

## the ground under a spot of the face being built, half a metre out of it
func _g(x: float) -> float:
	var p := _fa + _fd * x + _fo * 0.5
	return ground(p.x, p.y)

func build(world, hd: Dictionary) -> void:
	W = world
	var raw: Array = hd["pieces"][0]["ring"]
	var ring: Array = []
	for i in range(0, raw.size(), 2):
		ring.append(Vector2(float(raw[i]), float(raw[i + 1])))
	# the ring's corners, by where they should be (the bake may move them a little)
	var want := {"P0": Vector2(-25.54, 24.63), "P2": Vector2(-27.14, 19.21), "P3": Vector2(-25.9, 14.47),
		"P4": Vector2(0.06, 21.21), "P5": Vector2(2.11, 44.64), "P6": Vector2(-10.78, 48.71)}
	var wp := {}
	fits = hd["pieces"].size() == 1 and ring.size() == 7
	for k in want:
		var best: Vector2 = want[k]
		var bd := 99.0
		for p: Vector2 in ring:
			if p.distance_to(want[k]) < bd:
				bd = p.distance_to(want[k])
				best = p
		if bd > 1.0:
			fits = false
		wp[k] = best
	var o: Vector2 = wp["P3"]
	transform = Transform3D(Basis.IDENTITY, Vector3(o.x, 0.0, o.y))
	for k in wp:
		P[k] = (wp[k] as Vector2) - o
	var lows := 99.0
	var highs := -99.0
	for k in ["P0", "P2", "P3", "P4", "P5", "P6"]:
		var h := MapData.height(wp[k])
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0
	transform.origin.y = level
	W.add_child(self)
	for k in ["P0", "P2", "P3", "P4", "P5", "P6"]:
		grounds.append(ground(P[k].x, P[k].y))
	_casa()
	_tapia()
	_esquina()
	_patio()
	_commit()
	var poly := PackedVector2Array([P["P3"], P["P4"], P["P5"], P["P6"], P["P0"], P["P2"]])
	for part in Geometry2D.decompose_polygon_in_convex(poly):
		var q: Array = []
		for v: Vector2 in part:
			q.append(v)
		_prism(q, -2.0, EAVE)
	for v: Vector2 in poly:
		outline.append(v + o)
	_tell_map()

## the map's own outline of the house leaves the corner's notch outside; tell it the whole plot is shut, so nothing
## (dog muck, the walkers' route, the public saffron) is laid behind the wall (as bancosancho.gd does)
func _tell_map() -> void:
	MapData.outlines.append(outline)
	if not MapData._wall_grid.is_empty():
		for i in range(outline.size()):
			var a: Vector2 = outline[i]
			var c: Vector2 = outline[(i + 1) % outline.size()]
			MapData._grid_add(MapData._wall_grid, a.min(c), a.max(c), [a, c])

# ---------------- the brick house: three wings round the yard ----------------
func _casa() -> void:
	var p0: Vector2 = P["P0"]
	var p3: Vector2 = P["P3"]
	var p4: Vector2 = P["P4"]
	var p5: Vector2 = P["P5"]
	var p6: Vector2 = P["P6"]
	var dS := (p3 - p4).normalized()          # along the Salvador, westwards
	var inS := Vector2(dS.y, -dS.x)          # into the block from it
	var dP := (p4 - p5).normalized()          # along the passage, northwards
	var inP := Vector2(dP.y, -dP.x)
	var dC := (p6 - p0).normalized()          # along the Cervantes, southwards
	var inC := Vector2(dC.y, -dC.x)
	var dSo := (p5 - p6).normalized()         # the south edge, eastwards
	var t := (RIDGE - EAVE) / (WING / 2.0)
	# the north wing: from the corner along the Salvador; it meets the passage's wing on the corner's mitre
	var n1 := p4 + dS * NORTH_LEN
	var q4 := _cross(p4 + inS * WING, dS, p4 + inP * WING, dP)
	var n1i := n1 + inS * WING
	var corner_out := _cross(p4 - inS * OVER, dS, p4 - inP * OVER, dP)
	_ala(n1, p4, n1i, q4, n1 - inS * OVER, corner_out, t)
	# the passage's wing: from that mitre to the south edge
	var e_s := _cross(p4 + inP * WING, dP, p6, dSo)
	_ala(p4, p5, q4, e_s, corner_out, p5 - inP * OVER, t)
	# the Cervantes's wing: from where the brick begins to the south edge
	var c1 := p0 + dC * CERV_FROM
	var c1i := c1 + inC * WING
	var c_s := _cross(c1i, dC, p6, dSo)
	_ala(c1, p6, c1i, c_s, c1 - inC * OVER, p6 - inC * OVER, t)
	# the gables: over the lean-to on the Salvador, over the corner's walls on the Cervantes, on the neighbour's side
	_gable(n1, n1i, "ladrillo", true)
	_gable(c1i, c1, "ladrillo", true)
	_gable(e_s, p5, "medianera")
	_gable(p6, c_s, "medianera")
	# the walls on the yard
	for w in [[n1i, q4], [q4, e_s], [c_s, c1i]]:
		_cara(w[0], w[1])
		pieces += 1
		var ln: float = (w[0] as Vector2).distance_to(w[1])
		quad(Vector3(0, -1.5, 0), Vector3(ln, -1.5, 0), Vector3(ln, EAVE, 0), Vector3(0, EAVE, 0), "crema", Vector3(0, 0, 1))
	_cara(p6, p5)                             # the neighbour's side, under the gables
	pieces += 1
	var sl := p6.distance_to(p5)
	quad(Vector3(0, -1.5, 0), Vector3(sl, -1.5, 0), Vector3(sl, EAVE, 0), Vector3(0, EAVE, 0), "medianera", Vector3(0, 0, 1))
	home()
	yard_pts = [n1i, q4, e_s, c_s, c1i]
	# the three street fronts
	_salvador(p4, n1)
	_pasaje(p5, p4)
	_cervantes(c1, p6)

## one wing's roof: the outer wall from o0 to o1, the yard's from i0 to i1 (the same ends), the outer eaves at e0, e1
func _ala(o0: Vector2, o1: Vector2, i0: Vector2, i1: Vector2, e0: Vector2, e1: Vector2, t: float) -> void:
	home()
	var m0 := (o0 + i0) / 2.0
	var m1 := (o1 + i1) / 2.0
	var ey := EAVE - OVER * t
	roof([Vector3(e0.x, ey, e0.y), Vector3(e1.x, ey, e1.y), Vector3(m1.x, RIDGE, m1.y), Vector3(m0.x, RIDGE, m0.y)])
	roof([Vector3(i0.x, EAVE, i0.y), Vector3(i1.x, EAVE, i1.y), Vector3(m1.x, RIDGE, m1.y), Vector3(m0.x, RIDGE, m0.y)])
	var rd := (m1 - m0).normalized() * 0.03      # (a little past the gables)
	ridge(Vector3(m0.x - rd.x, RIDGE, m0.y - rd.y), Vector3(m1.x + rd.x, RIDGE, m1.y + rd.y))

## a gable from a to b (a its left end seen from outside), up to the ridge over its middle
func _gable(a: Vector2, b: Vector2, key, wall := false) -> void:
	var ln := _cara(a, b)
	pieces += 1
	tri(Vector3(0, EAVE, 0), Vector3(ln, EAVE, 0), Vector3(ln / 2.0, RIDGE, 0), key, Vector3(0, 0, 1))
	if wall:
		quad(Vector3(0, -1.5, 0), Vector3(ln, -1.5, 0), Vector3(ln, EAVE, 0), Vector3(0, EAVE, 0), key, Vector3(0, 0, 1))
	home()

## the rubble panels of a stretch of wall: a grid of them, columns in line, clear of the holes
func _cajas(x0: float, x1: float, y0: float, y1: float, holes: Array) -> Array:
	var res: Array = []
	var y := y0 + CR
	while y + CH <= y1 - CR * 0.5:
		# what the openings take of this row (with a frame of brick round each), and the stretches left free
		var cuts: Array = []
		for h: Rect2 in holes:
			var hg := h.grow(0.14)
			if hg.position.y < y + CH and hg.end.y > y:
				cuts.append(Vector2(hg.position.x, hg.end.x))
		cuts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		var free: Array = []
		var at := x0 + CB
		for c: Vector2 in cuts:
			if c.x > at:
				free.append(Vector2(at, minf(c.x, x1 - CB)))
			at = maxf(at, c.y)
		if at < x1 - CB:
			free.append(Vector2(at, x1 - CB))
		for f: Vector2 in free:
			var ln := f.y - f.x
			if ln < 0.4:
				continue
			var n := maxi(1, int(round((ln + CB) / (CW + CB))))
			var cw := (ln - (n - 1) * CB) / n
			for k in range(n):
				res.append(Rect2(f.x + k * (cw + CB), y, cw, CH))
		y += CH + CR
	return res

## a front of aparejo from x0 to x1 of the face being built, with these holes: brick, panels, rubble foot, the pale
## band, the cornice under the eaves
func _aparejo(x0: float, x1: float, holes: Array, g0: float) -> void:
	var foot := g0 + 0.55
	var f1 := g0 + F1
	var panels: Array = [Rect2(x0, -2.5, x1 - x0, foot + 2.5)]
	panels.append_array(_cajas(x0, x1, foot, f1 - 0.02, holes))
	panels.append_array(_cajas(x0, x1, f1 + 0.14, EAVE - 0.5, holes))
	masonry(x0, x1, -2.5, EAVE, holes, panels, "ladrillo", "mamposteria")
	box(x0, f1 - 0.02, 0.002, x1 - x0, 0.14, 0.03, "banda")
	cornice(x0, x1, EAVE + 0.02, true, "ladrillo", 0.8)

## a barred window of the ground floor (r its hole): dark wood, glass, the iron in front, a pale sill
func _reja(r: Rect2, bulge := false) -> void:
	window(r, WOOD)
	grille(r, 0.2 if bulge else 0.12, IRON_D)
	if bulge:                                  # the bellied bars of the Cervantes: rails bent out at the middle
		for k in range(1, 6):
			var x := r.position.x + r.size.x * k / 6.0
			bar(Vector3(x, r.position.y - 0.05, 0.12), Vector3(x, r.get_center().y, 0.3), 0.024, 0.024, IRON_D)
			bar(Vector3(x, r.get_center().y, 0.3), Vector3(x, r.end.y + 0.05, 0.12), 0.024, 0.024, IRON_D)
	box(r.position.x - 0.06, r.position.y - 0.05, 0.004, r.size.x + 0.12, 0.05, 0.1, "banda")
	openings += 1

## a window of the upper floor: dark wood, a brown blind part way down, a pale sill
func _ventana(r: Rect2, down := 0.45) -> void:
	window(r, WOOD)
	var h := (r.size.y - 0.1) * down
	box(r.position.x + 0.03, r.end.y - 0.1 - h, -DEEP + 0.1, r.size.x - 0.06, h, 0.015, BLIND)
	box(r.position.x + 0.01, r.end.y - 0.124, -DEEP + 0.07, r.size.x - 0.02, 0.116, 0.08, WOOD_D)
	box(r.position.x - 0.06, r.position.y - 0.05, 0.004, r.size.x + 0.12, 0.05, 0.1, "banda")
	openings += 1

## a wooden door of two leaves in its hole; `gate`: a wrought iron gate in front of it (the Salvador's door)
func _puerta(r: Rect2, gate := false) -> void:
	var z := -DEEP + 0.06
	box(r.position.x, r.position.y, z, r.size.x, r.size.y, 0.05, WOOD)
	box(r.get_center().x - 0.015, r.position.y, z + 0.05, 0.03, r.size.y, 0.015, WOOD_D)
	for row in [[0.2, 0.95], [1.15, r.size.y - 0.2]]:
		for sx in [0.08, r.size.x / 2.0 + 0.05]:
			box(r.position.x + sx, r.position.y + float(row[0]), z + 0.05, r.size.x / 2.0 - 0.13, float(row[1]) - float(row[0]), 0.015, WOOD_D)
	box(r.position.x - 0.05, r.position.y, 0.004, r.size.x + 0.1, 0.06, 0.12, "banda")   # its step
	if gate:
		var gz := -0.05
		var n := int(r.size.x / 0.1)
		for i in range(n + 1):
			var x := r.position.x + 0.03 + (r.size.x - 0.06) * i / n
			box(x - 0.01, r.position.y + 0.06, gz, 0.02, r.size.y - 0.1, 0.02, IRON_D)
		for y: float in [0.12, 0.9, 1.5, r.size.y - 0.08]:
			box(r.position.x, r.position.y + y, gz - 0.005, r.size.x, 0.03, 0.03, IRON_D)
		for cy: float in [1.2, 1.85]:          # the scrolls
			for k in range(2):
				var cx := r.position.x + r.size.x * (0.27 + 0.46 * k)
				_rizo(cx, r.position.y + cy, gz + 0.012, 0.1)
	openings += 1

## a scroll of iron: a ring of short bars
func _rizo(cx: float, cy: float, z: float, rr: float) -> void:
	for k in range(8):
		var a0 := TAU * k / 8.0
		var a1 := TAU * (k + 1) / 8.0
		bar(Vector3(cx + cos(a0) * rr, cy + sin(a0) * rr, z), Vector3(cx + cos(a1) * rr, cy + sin(a1) * rr, z), 0.018, 0.018, IRON_D)

## a balcony: the door (r its hole), a slab on brackets, an iron railing
func _balcon(r: Rect2) -> void:
	_puerta_vidriera(r)
	var x0 := r.position.x - 0.25
	var x1 := r.end.x + 0.25
	var y := r.position.y
	var out := 0.5
	box(x0, y - 0.12, 0.0, x1 - x0, 0.12, out, "banda")
	for bx: float in [x0 + 0.12, x1 - 0.18]:
		box(bx, y - 0.32, 0.0, 0.06, 0.2, out * 0.6, "banda")
	var top := y + 0.95
	for bx: float in [x0 + 0.02, x1 - 0.04]:
		box(bx, y, out - 0.06, 0.02, 0.95, 0.02, IRON_D)
	box(x0 + 0.02, top - 0.03, 0.02, 0.02, 0.03, out - 0.06, IRON_D)
	box(x1 - 0.04, top - 0.03, 0.02, 0.02, 0.03, out - 0.06, IRON_D)
	box(x0, top - 0.03, out - 0.07, x1 - x0, 0.035, 0.04, IRON_D)
	box(x0, y + 0.1, out - 0.065, x1 - x0, 0.02, 0.03, IRON_D)
	var n := int((x1 - x0) / 0.11)
	for i in range(1, n):
		var bx := x0 + (x1 - x0) * i / n
		box(bx - 0.008, y + 0.02, out - 0.058, 0.016, 0.92, 0.016, IRON_D)
	for k in range(2):                          # its two side returns
		var sx: float = [x0 + 0.02, x1 - 0.04][k]
		for j in range(1, 4):
			box(sx, y + 0.02, out * j / 4.0 - 0.008, 0.016, 0.92, 0.016, IRON_D)
	balconies += 1
	openings += 1

## a balcony door: two glazed leaves of dark wood, a brown blind part way down
func _puerta_vidriera(r: Rect2) -> void:
	window(r, WOOD, GLASS, 3)
	var h := (r.size.y - 0.1) * 0.35
	box(r.position.x + 0.03, r.end.y - 0.1 - h, -DEEP + 0.1, r.size.x - 0.06, h, 0.015, BLIND)
	box(r.position.x + 0.01, r.end.y - 0.124, -DEEP + 0.07, r.size.x - 0.02, 0.116, 0.08, WOOD_D)

# ---------------- the fronts ----------------
## on the Salvador: from the passage's corner westwards; two barred windows, the door behind its wrought gate, a
## barred window; four windows above
func _salvador(a: Vector2, b: Vector2) -> void:
	var ln := _cara(a, b)
	var g0 := _g(ln / 2.0)
	faces["salvador"] = [a.lerp(b, 0.5), _fo]
	var gr: Array = [Rect2(0.85, g0 + 1.0, 1.0, 1.35), Rect2(3.0, g0 + 1.0, 1.0, 1.35), Rect2(7.45, g0 + 1.0, 1.0, 1.35)]
	var door := Rect2(5.1, g0, 1.1, 2.3)
	var up: Array = []
	for x: float in [0.87, 3.02, 5.17, 7.47]:
		up.append(Rect2(x, g0 + F1 + 0.75, 0.96, 1.25))
	var holes: Array = gr + [door] + up
	_aparejo(0.0, ln, holes, g0)
	for r: Rect2 in gr:
		_reja(r)
	_puerta(door, true)
	for r: Rect2 in up:
		_ventana(r)
	home()

## on the passage by the church: from the south edge northwards; barred windows and a door below, windows above
func _pasaje(a: Vector2, b: Vector2) -> void:
	var ln := _cara(a, b)
	var g0 := _g(ln / 2.0)
	faces["pasaje"] = [a.lerp(b, 0.5), _fo]
	var gr: Array = []
	var up: Array = []
	var door := Rect2(10.75, g0, 1.1, 2.3)
	for x: float in [1.4, 4.4, 7.4, 14.2, 17.2, 20.2]:
		gr.append(Rect2(x, g0 + 1.0, 1.0, 1.35))
	for x: float in [1.42, 4.42, 7.42, 10.82, 14.22, 17.22, 20.22]:
		up.append(Rect2(x, g0 + F1 + 0.75, 0.96, 1.25))
	_aparejo(0.0, ln, gr + [door] + up, g0)
	for r: Rect2 in gr:
		_reja(r)
	_puerta(door)
	for r: Rect2 in up:
		_ventana(r, 0.3 + 0.1 * (int(r.position.x) % 3))
	home()

## on the Cervantes: from where the brick begins southwards; the brown garage door, a meter box, barred windows with
## bellied bars, two doors; above, a window over the garage and six balconies
func _cervantes(a: Vector2, b: Vector2) -> void:
	var ln := _cara(a, b)
	var g0 := _g(ln / 2.0)
	faces["cervantes"] = [a.lerp(b, 0.5), _fo]
	var gar := Rect2(0.7, g0, 2.6, 2.7)
	var doors: Array = [Rect2(7.1, g0, 1.1, 2.35), Rect2(14.9, g0, 1.1, 2.35)]
	var gr: Array = []
	for x: float in [4.4, 9.9, 12.4, 17.6, 19.6]:
		gr.append(Rect2(x, g0 + 0.95, 1.05, 1.4))
	var up: Array = [Rect2(1.55, g0 + F1 + 0.75, 0.96, 1.25)]
	var bals: Array = []
	for x: float in [4.43, 7.15, 9.93, 12.43, 14.95, 17.63]:
		bals.append(Rect2(x, g0 + F1 + 0.14, 1.0, 2.1))
	up.append(Rect2(19.65, g0 + F1 + 0.75, 0.96, 1.25))
	_aparejo(0.0, ln, [gar] + doors + gr + up + bals, g0)
	# the garage: two brown leaves of sheet with a small door in one, studs in rows
	var z := -DEEP + 0.08
	box(gar.position.x, gar.position.y, z, gar.size.x, gar.size.y, 0.04, GARAGE)
	box(gar.get_center().x - 0.01, gar.position.y, z + 0.04, 0.02, gar.size.y, 0.012, 0x6e4e2a)
	box(gar.get_center().x + 0.2, gar.position.y + 0.05, z + 0.04, 0.012, 1.95, 0.012, 0x6e4e2a)
	box(gar.get_center().x + 0.2, gar.position.y + 2.0, z + 0.04, gar.size.x / 2.0 - 0.45, 0.012, 0.012, 0x6e4e2a)
	box(gar.end.x - 0.25, gar.position.y + 0.05, z + 0.04, 0.012, 1.95, 0.012, 0x6e4e2a)
	box(gar.position.x - 0.05, gar.position.y, 0.004, gar.size.x + 0.1, 0.05, 0.12, "banda")
	openings += 1
	box(3.55, g0 + 0.55, 0.004, 0.55, 0.5, 0.08, METER)        # the meter box
	_puerta(doors[0])
	_puerta(doors[1])
	for r: Rect2 in gr:
		_reja(r, true)
	for r: Rect2 in up:
		_ventana(r)
	for r: Rect2 in bals:
		_balcon(r)
	home()

# ---------------- the lean-to on the Salvador ----------------
func _tapia() -> void:
	var p3: Vector2 = P["P3"]
	var p4: Vector2 = P["P4"]
	var p2: Vector2 = P["P2"]
	var dS := (p3 - p4).normalized()
	var inS := Vector2(dS.y, -dS.x)
	var n1 := p4 + dS * NORTH_LEN
	var west_in := _cross(n1 + inS * LEAN, dS, p3, (p2 - p3).normalized())
	_muro(n1, p3, TAPIA, true)
	# its roof, falling from the wall's top into the yard
	home()
	var o0 := n1 - inS * 0.15
	var o1 := p3 - inS * 0.15
	var i0 := n1 + inS * LEAN
	roof([Vector3(o0.x, TAPIA + 0.1, o0.y), Vector3(o1.x, TAPIA + 0.1, o1.y), Vector3(west_in.x, LEAN_LOW, west_in.y), Vector3(i0.x, LEAN_LOW, i0.y)])
	# the wall it rests on in the yard, open in two places (a cart's doorway, a door)
	var ln := _cara(west_in, i0)
	pieces += 1
	var gy := _g(ln / 2.0)
	masonry(0.0, ln, -1.5, LEAN_LOW, [Rect2(3.0, gy, 2.6, 2.5), Rect2(10.0, gy, 1.0, 2.1)], [], "crema", "crema")
	home()

## a cream wall from a to b (a its left end from the street), `top` high, with its red foot and a tiled top; `lean`:
## the top is the lean-to's roof, so no coping of its own
func _muro(a: Vector2, b: Vector2, top: float, lean := false) -> float:
	var ln := _cara(a, b)
	pieces += 1
	quad(Vector3(0, -2.5, 0), Vector3(ln, -2.5, 0), Vector3(ln, top, 0), Vector3(0, top, 0), "crema", Vector3(0, 0, 1))
	quad(Vector3(ln, -2.5, -0.3), Vector3(0, -2.5, -0.3), Vector3(0, top, -0.3), Vector3(ln, top, -0.3), "crema", Vector3(0, 0, -1))
	var ga := _g(0.0)
	var gb := _g(ln)
	pieces += 1
	quad(Vector3(0, -2.5, 0.012), Vector3(ln, -2.5, 0.012), Vector3(ln, gb + 0.62, 0.012), Vector3(0, ga + 0.62, 0.012), "rojo", Vector3(0, 0, 1))
	quad(Vector3(0, ga + 0.62, 0.0), Vector3(ln, gb + 0.62, 0.0), Vector3(ln, gb + 0.62, 0.012), Vector3(0, ga + 0.62, 0.012), "rojo", Vector3(0, 1, 0))
	if not lean:                               # the tiled top, falling both ways
		roof([Vector3(-0.02, top - 0.02, 0.14), Vector3(ln + 0.02, top - 0.02, 0.14), Vector3(ln + 0.02, top + 0.16, -0.15), Vector3(-0.02, top + 0.16, -0.15)])
		roof([Vector3(-0.02, top - 0.02, -0.44), Vector3(ln + 0.02, top - 0.02, -0.44), Vector3(ln + 0.02, top + 0.16, -0.15), Vector3(-0.02, top + 0.16, -0.15)])
		ridge(Vector3(-0.02, top + 0.16, -0.14), Vector3(ln + 0.02, top + 0.16, -0.14))
		pieces += 1
		quad(Vector3(0, top - 0.02, 0.0), Vector3(ln, top - 0.02, 0.0), Vector3(ln, top - 0.02, -0.3), Vector3(0, top - 0.02, -0.3), "crema", Vector3(0, -1, 0))
	else:
		pieces += 1
		quad(Vector3(0, top, 0.0), Vector3(ln, top, 0.0), Vector3(ln, top, -0.3), Vector3(0, top, -0.3), "crema", Vector3(0, 1, 0))
	home()
	return ln

# ---------------- the corner of the Salvador and the Cervantes ----------------
func _esquina() -> void:
	var p0: Vector2 = P["P0"]
	var p2: Vector2 = P["P2"]
	var p3: Vector2 = P["P3"]
	var p6: Vector2 = P["P6"]
	var dC := (p6 - p0).normalized()
	var inC := Vector2(dC.y, -dC.x)
	faces["esquina"] = [p3.lerp(p2, 0.5), Vector2(-(p2 - p3).normalized().y, (p2 - p3).normalized().x)]
	_muro(p3, p2, TAPIA)
	_muro(p2, p0, LOW)
	faces["muesca"] = [p2.lerp(p0, 0.5), _fo]   # where the map's outline has its notch
	var sh0: float = SHED[0]
	var sh1: float = SHED[1]
	var sd: float = SHED[2]
	var peak: float = SHED[3]
	var c1 := p0 + dC * CERV_FROM
	_muro(p0, p0 + dC * sh0, LOW)
	_muro(p0 + dC * sh1, c1, LOW)
	# the shed: its gable is the street's wall
	var a := p0 + dC * sh0
	var b := p0 + dC * sh1
	var ln := _muro(a, b, LOW, true)
	_cara(a, b)
	pieces += 1
	tri(Vector3(0, LOW, 0), Vector3(ln, LOW, 0), Vector3(ln / 2.0, peak, 0), "crema", Vector3(0, 0, 1))
	home()
	var am := a.lerp(b, 0.5)
	var ab := a + inC * sd
	var bb := b + inC * sd
	var mb := am + inC * sd
	var vo := -inC * 0.18                     # the verge over the street
	roof([Vector3(a.x + vo.x, LOW - 0.08, a.y + vo.y), Vector3(ab.x, LOW - 0.08, ab.y), Vector3(mb.x, peak + 0.04, mb.y), Vector3(am.x + vo.x, peak + 0.04, am.y + vo.y)])
	roof([Vector3(b.x + vo.x, LOW - 0.08, b.y + vo.y), Vector3(bb.x, LOW - 0.08, bb.y), Vector3(mb.x, peak + 0.04, mb.y), Vector3(am.x + vo.x, peak + 0.04, am.y + vo.y)])
	ridge(Vector3(am.x + vo.x, peak + 0.04, am.y + vo.y), Vector3(mb.x, peak + 0.04, mb.y))
	# its other walls, in the yard
	for w in [[ab, a], [b, bb]]:
		var l2 := _cara(w[0], w[1])
		pieces += 1
		quad(Vector3(0, -1.5, 0), Vector3(l2, -1.5, 0), Vector3(l2, LOW, 0), Vector3(0, LOW, 0), "crema", Vector3(0, 0, 1))
	var l3 := _cara(bb, ab)
	pieces += 1
	quad(Vector3(0, -1.5, 0), Vector3(l3, -1.5, 0), Vector3(l3, LOW, 0), Vector3(0, LOW, 0), "crema", Vector3(0, 0, 1))
	tri(Vector3(0, LOW, 0), Vector3(l3, LOW, 0), Vector3(l3 / 2.0, peak, 0), "crema", Vector3(0, 0, 1))
	box(l3 * 0.5 - 0.5, _g(l3 * 0.5), 0.004, 1.0, 2.0, 0.03, WOOD)          # its door on the yard
	home()

## the yard's floor, under everything
func _patio() -> void:
	home()
	var poly := PackedVector2Array([P["P3"], P["P4"], P["P5"], P["P6"], P["P0"], P["P2"]])
	var mid := Vector2.ZERO
	for v: Vector2 in yard_pts:
		mid += v / yard_pts.size()
	flat(poly, ground(mid.x, mid.y) + 0.02, "patio")
