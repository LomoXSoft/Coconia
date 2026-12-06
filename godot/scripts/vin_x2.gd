extends "res://scripts/obra.gd"
## The block of flats on the corner of the Calle de las Viñas and the Calle de Don Jesús Requejo (the map's house
## vin_x2), built by hand. Texturas handed it over (the user, 5 Dec 2026, on Texturas's sheet vin_17: «Visto bueno a
## todo menos al bloque de pisos, creo que es bastante complejo y debería tratarlo Pretil»). From Street View (Nov 2024)
## and the Catastro (3890411VJ5639S):
##   - an L of three storeys of pale facing brick, the south wing along the Viñas and the west wing along the Requejo,
##     meeting at 113 degrees. Its wall line is the Catastro's (part 18's outer edge on the streets, part 14's on the
##     yard behind): the map's ring brings the west front's bays down to the ground and leaves out the south ones.
##   - closed bays (cuerpos volados) 0.7 m out on the two upper floors, where the Catastro has them, on the streets and
##     on the yard behind; white-framed windows with white roll blinds, white grilles on the ground floor
##   - before every flat of the ground floor a little yard: its brick wall on the pavement with a fence on top (a brown
##     lattice on the Viñas, a green one on the Requejo, black bars at the south-east end), brick piers between the
##     yards, each yard at its own height over its stretch of street, a flight of steps along the front up to the
##     flat's glass door
##   - four doorways (portales) sunk in the front, their sills on their piece's floor: a flight of steps from the
##     pavement up into the recess, between two brick cheeks, a white meters' cabinet beside each
##   - a hipped roof of tiles over the L: a hip at the outer corner, a valley at the inner one, the south-east end
##     hipped along its two slanting walls; a white moulding along the eaves; brick chimneys
##   - stepped in four pieces (the user, 6 Dec 2026: «Escalona»; the real block has one eave line, but the game's relief
##     is the real one x2.5): the north part of the Requejo's wing 0.6 m up, the corner at the map's base, the middle
##     of the Viñas 0.9 m down, its east end 1.8 m down. The cuts run along joints between stretches, from the front
##     to the yard behind; the walls, the yards, the doorways and the roof of each piece stand on its own floor, and a
##     strip of brick closes each step of the roof
##   - its own pavement, from the yards' walls (or the front, at the doorways) to the kerb: casas.gd lays none for a
##     house built by hand

const HOUSE := "vin_x2"

# the wall line, going round: the south front (A -> SE1), the slanting south-east end (SE1 -> SE2), the east end with
# its doorway (SE2 -> Q1), the rest of the east end, the yard behind (CE -> CI -> WN), the north end (party walls and
# the wing that runs north behind the Requejo's houses), the west front (NW -> A)
const A := Vector2(-406.03, 224.89)
const SE1 := Vector2(-360.7, 250.86)
const SE2 := Vector2(-355.57, 249.08)
const Q1 := Vector2(-353.9, 244.3)
const CE := Vector2(-349.56, 231.05)
const CI := Vector2(-382.14, 212.4)
const WN := Vector2(-379.55, 191.72)
const NW := Vector2(-402.24, 193.81)
const FOOT := [A, SE1, SE2, Q1, Vector2(-352.63, 240.42), CE, CI, WN, Vector2(-378.93, 188.7), Vector2(-383.15, 187.73),
	Vector2(-382.12, 184.24), Vector2(-389.99, 181.94), Vector2(-390.63, 185.07), Vector2(-386.71, 185.85),
	Vector2(-387.5, 189.75), Vector2(-391.42, 188.97), Vector2(-392.95, 196.5), Vector2(-397.16, 195.81),
	Vector2(-396.98, 194.76), NW]
const MADE := [0, 1, 2, 5, 6, 19]        # (the edges of FOOT with openings: built face by face, not by ring_walls)
# the cuts between the pieces, each from the front to the yard behind: the west front 15.55 m from NW to the yard 0.48 m
# from CI; the south front 18.0 m from A to the yard 33.87 m from CE; the south front 37.9 m from A to the yard 14.0 m
# from CE. Each piece's floor over the level (the map's base)
const KN := [Vector2(-404.1223, 209.2457), Vector2(-382.0803, 211.9237)]
const K1 := [Vector2(-390.4116, 233.8379), Vector2(-378.9546, 214.2234)]
const K2 := [Vector2(-373.1446, 243.7304), Vector2(-361.7101, 224.0948)]
const UP_N := 0.6                        # the north part of the Requejo's wing
const DOWN_C := -0.9                     # the middle of the Viñas
const DOWN_E := -1.8                     # the east end of the Viñas, the slanting end and the east end
const ANCHORS := [Vector2(-366.1, 247.76), Vector2(-349.34, 230.37), Vector2(-403.12, 193.65), Vector2(-389.99, 181.94)]   # (points of the map's own ring: the map it was measured on)

# the stretches of each face, x along it from its left end seen from outside: [x0, x1, what, (the bay's x0, x1)]
#   "vol": a bay over it (a yard, a glass door and a grilled window below); "flat": no bay (a yard, two grilled windows
#   below, a window and a small one above); "portal": the doorway; "patio"/"pvol"/"pvol1": the yard behind, no bay /
#   a bay of two floors / of one
const S_MODS := [[0.0, 5.16, "flat"], [5.16, 12.76, "vol"], [12.76, 18.0, "flat"], [18.0, 25.4, "vol"], [25.4, 30.5, "portal"], [30.5, 37.9, "vol"], [37.9, 45.4, "flat"], [45.4, 52.24, "vol"]]
const W_MODS := [[0.0, 3.91, "vol"], [3.91, 8.21, "portal"], [8.21, 15.55, "vol"], [15.55, 21.8, "portal"], [21.8, 31.31, "vol"]]
const SE_MODS := [[0.0, 5.43, "vol", 0.0, 4.75]]
const E_MODS := [[0.0, 5.06, "portal"]]
const CS_MODS := [[0.0, 7.01, "pvol"], [7.01, 14.0, "patio"], [14.0, 21.38, "pvol"], [21.38, 26.47, "patio"], [26.47, 33.87, "pvol"], [33.87, 37.54, "patio"]]
const CW_MODS := [[0.0, 0.48, "patio"], [0.48, 7.86, "pvol1"], [7.86, 13.77, "patio"], [13.77, 20.84, "pvol"]]

const STOREY := 2.85
const F1 := 2.85                         # the first floor, over the ground floor (the level: the map's base)
const F2 := 5.7
const EAVE := 8.6                        # the walls' top
const RISE := 3.0                        # the ridges over the eaves (both wings: the hip and the valley meet exactly)
const OVER := 0.35                       # the eaves out beyond the walls
const VD := 0.7                          # the bays out of the front (Catastro)
const YD := 1.45                         # the yards' depth, front to the outer face of their wall
const RD := 1.25                         # how deep the doorways are sunk
const SILL := 0.95
const WIN_H := 1.25
const FENCE_H := 1.0

const BLANCO := 0xf1efe9                 # frames, sills, mouldings, grilles
const CRISTAL := 0x25303a
const PERSIANA := 0xe9e8e2
const BAJO := 0xd8c4a6                   # the bays' undersides
const SUELO := 0xb4aea3                  # the yards' floors
const PELDANO := 0xc8c0b3
const PUERTA := 0x5a3b28                 # the doorways' doors
const ALBARDILLA := 0xe2d8c6             # the copings
const BORDILLO := 0xb9b4a8               # the kerb (casas.gd's)
const BARANDA := 0x3a332e
const CELOSIA_PARDA := 0x6b4c34
const CELOSIA_VERDE := 0x4f6b47
const BARROTES := 0x262626

var fits := false
var openings := 0
var volados := 0
var portals := 0
var yards: Array = []                    # {quad (map), yf, wt, glo, ghi} for each yard (the corners' too)
var stairs := 0
var piers := 0
var chimneys := 0
var paved := 0.0
var pave_min := 99.0                     # the narrowest pavement left before a yard (m)
var pave_min_at := Vector2.ZERO          # (where)
var portal_feet: Array = []              # [the step's foot on the map, the door's sill, the ground there] (over the level)
var roof_faces := 0
var ridges := 0
var steps_roof := 0                      # the strips of brick closing the steps of the roof
var floor_lo := 99.0                     # the ground floor over the street before it, at the lowest and the highest
var floor_hi := -99.0
var _off := 0.0                          # the floor of the piece being built, over the level: face() and home() stand on it

var _fa := Vector2.ZERO                  # the face being built: its left end, along, out
var _fd := Vector2.RIGHT
var _fo := Vector2.DOWN
var _bands: Array = []                   # the roof's pieces: [outline, its slopes ({p, m, k})]

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the pale facing brick (the town's brick, in the colour of its pinker blocks)
			m = Tex.mat("brick_wall_003@1.15", Color(1.1, 1.36, 1.6))
		"acera":
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		_:
			return super(key)
	_mats[key] = m
	return m

## the frames of the piece being built stand on its floor
func face(a: Vector2, b: Vector2, y := 0.0) -> float:
	return super(a, b, y + _off)

func home() -> void:
	_xf = Transform3D(Basis(), Vector3(0.0, _off, 0.0))

func _side(k: Array, q: Vector2) -> float:
	return ((k[1] as Vector2) - (k[0] as Vector2)).cross(q - (k[0] as Vector2))

## the floor of the piece a point of the map falls in, over the level
func floor_at(q: Vector2) -> float:
	if _side(KN, q) * _side(KN, NW) > 0.0:
		return UP_N
	if _side(K2, q) * _side(K2, SE1) > 0.0:
		return DOWN_E
	if _side(K1, q) * _side(K1, SE1) > 0.0:
		return DOWN_C
	return 0.0

## the edges of FOOT but these
func _all_but(keep: Array) -> Array:
	var out: Array = []
	for i in range(FOOT.size()):
		if not i in keep:
			out.append(i)
	return out

## the stretches x_from..x_to of a face (from a to b) as a face of their own
func _tramo(a: Vector2, b: Vector2, mods: Array, x_from: float, x_to: float, street: bool, fence: int, bars: bool) -> Array:
	var d := (b - a).normalized()
	var x1 := minf(x_to, a.distance_to(b))
	var sub: Array = []
	for md: Array in mods:
		if float(md[0]) >= x_from - 0.01 and float(md[1]) <= x1 + 0.01:
			var m2: Array = md.duplicate()
			for k in [0, 1, 3, 4]:
				if k < m2.size():
					m2[k] = float(md[k]) - x_from
			sub.append(m2)
	return _frente(a + d * x_from, a + d * x1, sub, street, fence, bars)

func build(world, hd: Dictionary) -> void:
	W = world
	var raw: Array = hd["pieces"][0]["ring"]
	var ring := PackedVector2Array()
	for i in range(0, raw.size(), 2):
		ring.append(Vector2(float(raw[i]), float(raw[i + 1])))
	var found := 0
	for q: Vector2 in ANCHORS:
		for r in ring:
			if r.distance_to(q) < 0.05:
				found += 1
				break
	fits = found == ANCHORS.size()
	if not fits:
		push_warning("vin_x2.gd: the map's ring of %s is not the expected one" % HOUSE)
		return
	level = float(hd["base"])
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	var low := 99.0
	for q: Vector2 in FOOT:
		low = minf(low, _g(q))
	# the plain walls: the north end (the north piece) and the rest of the east end (the east piece)
	_off = UP_N
	ring_walls(FOOT, low - 0.6 - _off, EAVE, "ladrillo", _all_but(range(7, 19)))
	_off = DOWN_E
	ring_walls(FOOT, low - 0.6 - _off, EAVE, "ladrillo", _all_but([3, 4]))
	# the faces with openings, piece by piece
	var ds: Array = []
	var dw: Array = []
	_off = 0.0
	ds.append_array(_tramo(A, SE1, S_MODS, 0.0, 18.0, true, CELOSIA_PARDA, false))
	dw = _tramo(NW, A, W_MODS, 15.55, 99.0, true, CELOSIA_VERDE, false)
	_tramo(CE, CI, CS_MODS, 33.87, 99.0, false, 0, false)
	_tramo(CI, WN, CW_MODS, 0.0, 0.48, false, 0, false)
	_esquina(NW, A, SE1, float(dw[dw.size() - 1]), float(ds[0]), CELOSIA_PARDA)
	_off = UP_N
	_tramo(NW, A, W_MODS, 0.0, 15.55, true, CELOSIA_VERDE, false)
	_tramo(CI, WN, CW_MODS, 0.48, 99.0, false, 0, false)
	_off = DOWN_C
	ds.append_array(_tramo(A, SE1, S_MODS, 18.0, 37.9, true, CELOSIA_PARDA, false))
	_tramo(CE, CI, CS_MODS, 14.0, 33.87, false, 0, false)
	_off = DOWN_E
	ds.append_array(_tramo(A, SE1, S_MODS, 37.9, 99.0, true, CELOSIA_PARDA, false))
	_tramo(CE, CI, CS_MODS, 0.0, 14.0, false, 0, false)
	var dse := _frente(SE1, SE2, SE_MODS, true, BARROTES, true)
	var de := _frente(SE2, Q1, E_MODS, true, 0, false)
	_esquina(A, SE1, SE2, float(ds[ds.size() - 1]), float(dse[0]), BARROTES)
	_esquina(SE1, SE2, Q1, float(dse[dse.size() - 1]), float(de[0]), 0)
	_off = 0.0
	_tejado()
	_off = 0.0
	home()
	_commit()
	# the body's solids, up to the eaves
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(FOOT)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, low - 0.6, EAVE)

# ---------------- the faces ----------------

## the ground at a point of the map, over the floor of the piece being built
func _g(p: Vector2) -> float:
	return MapData.height(p) - level - _off

## a point of the face being built: x along it, z out of it
func _on(x: float, z: float) -> Vector2:
	return _fa + _fd * x + _fo * z

## a little number from 0 to 1 that is always the same for the same spot (how far each blind is down)
func _hash(x: float, y: float) -> float:
	return fposmod(sin(x * 12.9898 + y * 78.233) * 43758.5453, 1.0)

func _set_face(a: Vector2, b: Vector2) -> float:
	_fa = a
	_fd = (b - a).normalized()
	_fo = Vector2(-_fd.y, _fd.x)
	return a.distance_to(b)

## One face: its wall with all its openings, its windows, its bays, its doorways, its yards and its pavement. `street`:
## on a street (grilles, yards, the white moulding, the pavement); `fence`: the yards' fence (0: none); `bars`: black
## upright bars instead of a lattice.
func _frente(a: Vector2, b: Vector2, mods: Array, street: bool, fence: int, bars: bool) -> Array:
	var L := _set_face(a, b)
	# each stretch's yard as deep as its pavement lets it be (YD at most, 0.9 m of pavement left; none under 0.9 m)
	var deeps: Array = []
	for md: Array in mods:
		var room := 99.0
		if street and String(md[2]) != "portal":
			for i in range(9):
				room = minf(room, MapData.road_edge_dist(_on(lerpf(float(md[0]), float(md[1]), i / 8.0), 0.3)) + 0.3)
			var dp := minf(YD, room - 0.9)
			deeps.append(dp if dp >= 0.9 else 0.0)
		else:
			deeps.append(0.0)
	var holes: Array = []
	var wins: Array = []                 # [rect, grille, blind down]
	var doors: Array = []                # [the doorway's middle, the ground there]
	var bays: Array = []                 # [x0, x1, floors]
	if street:
		for md: Array in mods:
			for f in [0.1, 0.5, 0.9]:
				var over := -_g(_on(lerpf(float(md[0]), float(md[1]), float(f)), 0.3))
				floor_lo = minf(floor_lo, over)
				floor_hi = maxf(floor_hi, over)
	var low := 99.0
	for i in range(13):
		low = minf(low, _g(_on(L * i / 12.0, 0.3)))
		low = minf(low, _g(_on(L * i / 12.0, YD + 0.3)))
	for mi in range(mods.size()):
		var md: Array = mods[mi]
		var x0: float = md[0]
		var x1: float = md[1]
		var what: String = md[2]
		var w := x1 - x0
		match what:
			"vol":
				var v0: float = md[3] if md.size() > 3 else x0
				var v1: float = md[4] if md.size() > 4 else x1
				bays.append([v0, v1, 2])
				var bx: float = x0 + w * 0.53 if w >= 6.0 else x1 - 1.8
				var door := Rect2(bx, 0.0, 1.3, 2.15)
				if float(deeps[mi]) <= 0.0 and street:       # (no yard before it: a grilled window instead of the glass door)
					door = Rect2(bx + 0.1, SILL, 1.1, 1.2)
				holes.append(door)
				wins.append([door, door.position.y > 0.5, 0.1 + 0.4 * _hash(bx, 0.0)])
				if w >= 6.0:
					var gr := Rect2(x0 + w * 0.8, SILL, 1.1, 1.2)
					holes.append(gr)
					wins.append([gr, true, 0.2 + 0.6 * _hash(gr.position.x, SILL)])
			"flat":
				var gs: Array = [x0 + w * 0.3 - 0.55, x0 + w * 0.7 - 0.55] if w >= 4.5 else [x0 + w * 0.5 - 0.55]
				for gx in gs:
					var gr := Rect2(float(gx), SILL, 1.1, 1.2)
					holes.append(gr)
					wins.append([gr, true, 0.2 + 0.6 * _hash(float(gx), SILL)])
				for fy in [F1, F2]:
					var r := Rect2(x0 + w * 0.38 - 0.65, float(fy) + SILL, 1.3, WIN_H)
					holes.append(r)
					wins.append([r, false, 0.15 + 0.6 * _hash(r.position.x, float(fy))])
					if w >= 4.5:
						var s := Rect2(x0 + w * 0.8 - 0.3, float(fy) + 1.3, 0.6, 0.9)
						holes.append(s)
						wins.append([s, false, 0.1 + 0.5 * _hash(s.position.x, float(fy))])
			"portal":
				var xc := (x0 + x1) / 2.0
				var gp := _g(_on(xc, 0.3))
				var sill := maxf(0.0, gp + 0.15)
				holes.append(Rect2(xc - 1.0, gp - 0.02, 2.0, sill + 2.5 - gp + 0.02))
				var room := MapData.road_edge_dist(_on(xc, 0.3)) + 0.3 if street else 99.0
				doors.append([xc, gp, room])
				for fy in [F1, F2]:
					var r := Rect2(xc - 0.55, float(fy) + SILL, 1.1, WIN_H)
					holes.append(r)
					wins.append([r, false, 0.1 + 0.5 * _hash(xc, float(fy))])
			_:                               # the yard behind: windows every 3 m or so, the upper ones where no bay is
				var fl := 0
				if what == "pvol":
					fl = 2
				elif what == "pvol1":
					fl = 1
				if fl > 0:
					bays.append([x0, x1, fl])
				var n := maxi(1, int(round(w / 3.2)))
				if w < 1.6:
					n = 0
				for k in range(n):
					var cx := x0 + w * (k + 0.5) / n
					for f in range(3):
						if f >= 1 and f <= fl:
							continue
						var fy := f * STOREY
						if f == 0 and _g(_on(cx, 0.3)) + 0.3 > SILL:      # (under the ground of the yard: none)
							continue
						var r := Rect2(cx - 0.6, fy + SILL, 1.2, WIN_H)
						holes.append(r)
						wins.append([r, false, 0.1 + 0.6 * _hash(cx, fy)])
	face(a, b)
	masonry(0.0, L, low - 0.6, EAVE, holes, [], "ladrillo")
	for wn: Array in wins:
		_ventana(wn[0], wn[1], wn[2])
	for dr: Array in doors:
		_portal(float(dr[0]), float(dr[1]), float(dr[2]))
	_cornisa(L, street)
	home()
	for by: Array in bays:
		_volado(float(by[0]), float(by[1]), int(by[2]))
	if street:
		var inner: Array = []             # [x0, x1, how far out the pavement starts]
		for i in range(mods.size()):
			var md: Array = mods[i]
			var x0: float = md[0]
			var x1: float = md[1]
			var dp: float = deeps[i]
			inner.append([x0, x1, dp])
			if dp <= 0.0:
				continue
			var prev_yard := i > 0 and float(deeps[i - 1]) > 0.0
			_patio(x0, x1, dp, fence, bars, not prev_yard or absf(float(deeps[i - 1]) - dp) > 0.01, String(md[2]) == "vol")
		_acera(L, inner)
	home()
	return deeps

## a window in its hole: white frame, sill, the roll blind `down` of the way down, the white grille on the ground floor
func _ventana(r: Rect2, reja: bool, down: float) -> void:
	openings += 1
	window(r, BLANCO, CRISTAL, 0)
	if r.position.y < 0.01:              # (a glass door: a threshold)
		box(r.position.x - 0.03, -0.02, -0.06, r.size.x + 0.06, 0.035, 0.1, ALBARDILLA)
	else:
		box(r.position.x - 0.05, r.position.y - 0.05, -0.06, r.size.x + 0.1, 0.065, 0.13, BLANCO)
	if down > 0.02:
		var hh := down * r.size.y
		box(r.position.x + 0.01, r.end.y - hh, -0.236, r.size.x - 0.02, hh - 0.006, 0.018, PERSIANA)
	if reja:
		grille(r, 0.12, BLANCO)

## the white moulding under the eaves (on the streets), the eaves' white underside and their edge
func _cornisa(L: float, street: bool) -> void:
	if street:
		box(0.0, EAVE - 0.24, 0.0, L, 0.205, 0.13, BLANCO)
	quad(Vector3(0.0, EAVE - 0.02, 0.0), Vector3(0.0, EAVE - 0.02, OVER), Vector3(L, EAVE - 0.02, OVER), Vector3(L, EAVE - 0.02, 0.0), 0xe9e5dc, Vector3.DOWN)
	quad(Vector3(0.0, EAVE - 0.13, OVER), Vector3(L, EAVE - 0.13, OVER), Vector3(L, EAVE + 0.005, OVER), Vector3(0.0, EAVE + 0.005, OVER), BLANCO, Vector3(0, 0, 1))

## a closed bay of the face being built, from x0 to x1, over `floors` floors from the first: its front of brick with its
## windows, its sides, its underside and its white cap
func _volado(x0: float, x1: float, floors: int) -> void:
	volados += 1
	var L := x1 - x0
	var y0 := F1 - 0.22
	var y1 := (F2 if floors == 2 else F1) + 2.55
	var holes: Array = []
	var nw := 1 if L < 6.0 else 2
	var ww := 1.6 if nw == 1 else 2.0
	for f in range(floors):
		var fy := F1 + f * STOREY
		for k in range(nw):
			var cx := L * (k + 0.5) / nw
			holes.append(Rect2(cx - ww / 2.0, fy + SILL, ww, WIN_H))
	face(_on(x0, VD), _on(x1, VD))
	masonry(0.0, L, y0, y1, holes, [], "ladrillo")
	for r: Rect2 in holes:
		_ventana(r, false, 0.1 + 0.6 * _hash(x0 + r.position.x, r.position.y))
	face(_on(x0, 0.0), _on(x1, 0.0))
	quad(Vector3(0, y0, 0), Vector3(0, y0, VD), Vector3(0, y1, VD), Vector3(0, y1, 0), "ladrillo", Vector3(-1, 0, 0))
	quad(Vector3(L, y0, VD), Vector3(L, y0, 0), Vector3(L, y1, 0), Vector3(L, y1, VD), "ladrillo", Vector3(1, 0, 0))
	quad(Vector3(0, y0, 0), Vector3(L, y0, 0), Vector3(L, y0, VD), Vector3(0, y0, VD), BAJO, Vector3.DOWN)
	box(-0.04, y1, -0.02, L + 0.08, 0.07, VD + 0.06, BLANCO)
	home()

## a doorway sunk RD into the face being built (its frame), its middle at xc, the ground before it gp: its sill on the
## piece's floor, a flight of steps from the pavement up into the recess (out of the front as far as the yards beside it,
## `room`: the pavement there), the brown door and its side light at the back, a white meters' cabinet beside it
func _portal(xc: float, gp: float, room: float) -> void:
	portals += 1
	var sill := maxf(0.0, gp + 0.15)
	var n := maxi(1, int(round((sill - gp) / 0.16)))
	var rise := (sill - gp) / n
	var top := sill + 2.5
	var x0 := xc - 1.0
	var x1 := xc + 1.0
	var bot := gp - 0.02
	quad(Vector3(x0, bot, -DEEP), Vector3(x0, bot, -RD), Vector3(x0, top, -RD), Vector3(x0, top, -DEEP), "ladrillo", Vector3(1, 0, 0))
	quad(Vector3(x1, bot, -RD), Vector3(x1, bot, -DEEP), Vector3(x1, top, -DEEP), Vector3(x1, top, -RD), "ladrillo", Vector3(-1, 0, 0))
	quad(Vector3(x0, top, -DEEP), Vector3(x1, top, -DEEP), Vector3(x1, top, -RD), Vector3(x0, top, -RD), 0xe9e5dc, Vector3.DOWN)
	quad(Vector3(x0, bot, -RD), Vector3(x1, bot, -RD), Vector3(x1, top, -RD), Vector3(x0, top, -RD), "ladrillo", Vector3(0, 0, 1))
	# the door and the side light, in their white frame
	box(xc - 0.8, sill, -RD, 1.6, 2.36, 0.03, BLANCO)
	box(xc - 0.74, sill, -RD + 0.03, 1.02, 2.3, 0.04, PUERTA)
	box(xc - 0.6, sill + 1.05, -RD + 0.07, 0.74, 1.0, 0.012, CRISTAL)
	box(xc + 0.34, sill + 0.06, -RD + 0.03, 0.4, 2.24, 0.012, CRISTAL)
	box(xc + 0.2, sill + 1.0, -RD + 0.07, 0.04, 0.22, 0.04, 0xb8b8b4)       # (the handle)
	# the landing and the flight: n risers, the last onto the pavement
	var zl := -RD + 0.35
	box(x0 + 0.01, gp - 0.3, -RD, 1.98, sill - gp + 0.3, 0.35, PELDANO)
	var reach := clampf(room - 0.9, 0.3, YD)             # (how far out of the front the flight may come)
	var run := clampf((reach - zl) / maxf(1.0, float(n - 1)), 0.22, 0.3)
	var z_end := zl + (n - 1) * run
	if absf(z_end) < 0.015:
		z_end = 0.02
	var zs: Array = [zl]                              # (the steps' fronts, none in the plane of the wall)
	for j in range(1, n):
		var zj := z_end if j == n - 1 else zl + j * run
		if absf(zj) < 0.015:
			zj = 0.015
		zs.append(zj)
	for j in range(1, n):
		var z0: float = zs[j - 1]
		var z1: float = zs[j]
		box(x0 + 0.01, gp - 0.3, z0, 1.98, sill - j * rise - gp + 0.3, z1 - z0, PELDANO)
	if n > 1:
		stairs += 1
	# its brick cheeks, out of the front
	if z_end > 0.05:
		for xa in [x0 - 0.12, x1]:
			box(float(xa), gp - 0.3, 0.0, 0.12, sill + 0.12 - gp + 0.3, z_end + 0.02, "ladrillo")
			box(float(xa) - 0.015, sill + 0.12, -0.01, 0.15, 0.04, z_end + 0.05, ALBARDILLA)
		var fp := PackedVector2Array([_on(x0 - 0.12, -0.05), _on(x1 + 0.12, -0.05), _on(x1 + 0.12, z_end + 0.05), _on(x0 - 0.12, z_end + 0.05)])
		var hull: Array = []
		for k in range(4):
			var yk: float = gp - 0.3
			hull.append(Vector3(fp[k].x, yk + _off, fp[k].y))
		for k in [0, 1]:
			hull.append(Vector3(fp[k].x, sill + _off, fp[k].y))
		for k in [2, 3]:
			hull.append(Vector3(fp[k].x, gp + rise + _off, fp[k].y))
		_hull(hull)
		MapData.keep_walk_clear(fp)
	if room < 50.0 and room - maxf(z_end, 0.0) < pave_min:
		pave_min = room - maxf(z_end, 0.0)
		pave_min_at = _on(xc, maxf(z_end, 0.0))
	# the meters' cabinet
	box(xc + 1.14, gp + 0.35, 0.0, 0.55, 1.1, 0.22, BLANCO)
	box(xc + 1.16, gp + 0.37, 0.22, 0.51, 1.06, 0.006, 0xd9d7d0)
	portal_feet.append([_on(xc, maxf(z_end, 0.0) + 0.15), sill + _off, gp + _off, n, rise])

# ---------------- the yards ----------------

## The yard before the stretch x0..x1 of the face being built: its floor at its own height over its street, its wall
## on the pavement with the fence on top, the brick piers at its ends (`first`: at x0 too), the steps up to the glass
## door of a bay's stretch (`with_door`).
func _patio(x0: float, x1: float, yd: float, fence: int, bars: bool, first: bool, with_door: bool) -> void:
	var glo := 99.0
	var ghi := -99.0
	for i in range(9):
		var gg := _g(_on(lerpf(x0, x1, i / 8.0), yd + 0.15))
		glo = minf(glo, gg)
		ghi = maxf(ghi, gg)
	var yf := minf(ghi + 0.85, -0.22)
	var wt := maxf(yf + 0.45, ghi + 0.5)
	var y0 := glo - 0.45
	yards.append({"quad": PackedVector2Array([_on(x0, 0.0), _on(x1, 0.0), _on(x1, yd), _on(x0, yd)]), "yf": yf, "wt": wt, "glo": glo, "ghi": ghi})
	face(_fa, _fa + _fd)
	# the floor and the wall
	quad(Vector3(x0, yf, 0.0), Vector3(x1, yf, 0.0), Vector3(x1, yf, yd - 0.2), Vector3(x0, yf, yd - 0.2), SUELO, Vector3.UP)
	box(x0, y0, yd - 0.2, x1 - x0, wt - y0, 0.2, "ladrillo")
	box(x0 + 0.004, wt, yd - 0.23, x1 - x0 - 0.008, 0.045, 0.26, ALBARDILLA)      # (its ends inside the piers)
	_valla(x0 + 0.08, x1 - 0.08, wt + 0.045, yd - 0.1, fence, bars)
	# the piers between the yards
	var ends: Array = [x1]
	if first:
		ends.append(x0)
	for xe in ends:
		piers += 1
		var xa := clampf(float(xe) - 0.07, x0, x1 - 0.14)
		box(xa, y0, 0.0, 0.14, wt + FENCE_H + 0.06 - y0, yd + 0.02, "ladrillo")
		box(xa - 0.02, wt + FENCE_H + 0.06, 0.0, 0.18, 0.05, yd + 0.06, ALBARDILLA)
	# the steps along the front up to the glass door
	if with_door:
		var door_x: float = x0 + (x1 - x0) * 0.53 if x1 - x0 >= 6.0 else x1 - 1.8
		var xs := door_x - 0.08
		var sd := minf(0.95, yd - 0.22)          # (the steps' depth, inside the yard's wall)
		box(xs, yf, 0.006, 1.46, -0.02 - yf, sd - 0.006, PELDANO)
		var total := -0.02 - yf
		var n := maxi(1, int(ceil(total / 0.18)))
		if n > 1:
			stairs += 1
			var run := minf(0.27, (xs - x0 - 0.2) / (n - 1))
			for i in range(1, n):
				var top := yf + i * total / n
				var sx := xs - (n - i) * run
				box(sx, yf, 0.006, run, top - yf, sd - 0.006, PELDANO)
			var foot := xs - (n - 1) * run
			bar(Vector3(foot + 0.05, yf + 0.9, sd - 0.05), Vector3(xs, -0.02 + 0.9, sd - 0.05), 0.04, 0.04, BARANDA)
			for px in [foot + 0.05, xs]:
				var yb: float = yf + 0.02 if px < xs else -0.02
				box(float(px) - 0.02, yb, sd - 0.07, 0.04, 0.9, 0.04, BARANDA)
	home()
	var poly := PackedVector2Array([_on(x0, -0.05), _on(x1, -0.05), _on(x1, yd + 0.03), _on(x0, yd + 0.03)])
	_prism([poly[0], poly[1], poly[2], poly[3]], y0 + _off, wt + FENCE_H + _off)
	MapData.keep_walk_clear(poly)

## the fence on a yard's wall, from x0 to x1 at y (the wall's top) and z (its middle), in the face's frame: a lattice of
## square bars, or black upright bars
func _valla(x0: float, x1: float, y: float, z: float, fence: int, bars: bool) -> void:
	if fence == 0 or x1 - x0 < 0.2:
		return
	var np := maxi(1, int(ceil((x1 - x0) / 1.9)))
	for i in range(np + 1):
		box(x0 + (x1 - x0) * i / np - 0.035, y, z - 0.035, 0.07, FENCE_H, 0.07, fence)
	if bars:
		var nb := int((x1 - x0) / 0.12)
		for i in range(1, nb):
			box(x0 + (x1 - x0) * i / nb - 0.01, y, z - 0.01, 0.02, FENCE_H - 0.04, 0.02, fence)
		for yy in [y + 0.08, y + FENCE_H - 0.04]:
			box(x0, float(yy), z - 0.02, x1 - x0, 0.04, 0.04, fence)
		return
	var nv := int((x1 - x0) / 0.18)
	for i in range(1, nv):
		box(x0 + (x1 - x0) * i / nv - 0.012, y + 0.02, z - 0.012, 0.024, FENCE_H - 0.04, 0.024, fence)
	for j in range(6):
		box(x0, y + 0.04 + j * (FENCE_H - 0.08) / 5.0, z - 0.016, x1 - x0, 0.024, 0.032, fence)

## A convex corner P of the walls, between the face from `pa` to P and the one from P to `pb`: the yard's wedge if both
## faces have a yard there (`yard_in`, `yard_out`), its wall on the chord, and the pavement round it.
func _esquina(pa: Vector2, p: Vector2, pb: Vector2, r1: float, r2: float, fence: int) -> void:
	var d1 := (p - pa).normalized()
	var o1 := Vector2(-d1.y, d1.x)
	var d2 := (pb - p).normalized()
	var o2 := Vector2(-d2.y, d2.x)
	var c1 := p + o1 * r1
	var c2 := p + o2 * r2
	if r1 > 0.0 and r2 > 0.0:
		var glo := minf(_g(c1), _g(c2))
		var ghi := maxf(_g(c1), _g(c2))
		var yf := minf(ghi + 0.85, -0.22)
		var wt := maxf(yf + 0.45, ghi + 0.5) + 0.012
		var y0 := glo - 0.45
		yards.append({"quad": PackedVector2Array([p, c1, c2]), "yf": yf, "wt": wt, "glo": glo, "ghi": ghi})
		home()
		tri(Vector3(p.x, yf, p.y), Vector3(c1.x, yf, c1.y), Vector3(c2.x, yf, c2.y), SUELO, Vector3.UP)
		var ln := face(c1, c2)
		box(0.0, y0, -0.2, ln, wt - y0, 0.2, "ladrillo")
		box(-0.02, wt, -0.23, ln + 0.04, 0.045, 0.26, ALBARDILLA)
		_valla(0.05, ln - 0.05, wt + 0.045, -0.1, fence, fence == BARROTES)
		home()
		_prism([p, c1, c2], y0 + _off, wt + FENCE_H + _off)
		MapData.keep_walk_clear(PackedVector2Array([p, c1 + o1 * 0.03, c2 + o2 * 0.03]))
	# the pavement round the corner: a fan from the chord out to the kerb
	home()
	var n := 5
	var inn: Array = []
	var out: Array = []
	for i in range(n + 1):
		var t := float(i) / n
		var dir := o1.slerp(o2, t).normalized()
		var q: Vector2 = c1.lerp(c2, t)
		var dd := MapData.road_edge_dist(p + dir * 0.3) + 0.3
		inn.append(q)
		out.append(p + dir * dd)
	for i in range(n):
		var q0: Vector2 = inn[i]
		var q1: Vector2 = inn[i + 1]
		var e0: Vector2 = out[i]
		var e1: Vector2 = out[i + 1]
		var d0 := e0.distance_to(p)
		var dz1 := e1.distance_to(p)
		if d0 > 11.0 or dz1 > 11.0 or d0 < q0.distance_to(p) + 0.5 or dz1 < q1.distance_to(p) + 0.5:
			continue
		var k0 := q0 + (e0 - q0).normalized() * (q0.distance_to(e0) - 0.2)
		var k1 := q1 + (e1 - q1).normalized() * (q1.distance_to(e1) - 0.2)
		_pave(q0, q1, k1, k0, 0.03, "acera")
		_pave(k0, k1, e1 + (e1 - p).normalized() * 0.02, e0 + (e0 - p).normalized() * 0.02, 0.05, BORDILLO)

## a piece of pavement on the ground, its four corners on the map, `lift` over the ground
func _pave(a: Vector2, b: Vector2, c: Vector2, d: Vector2, lift: float, key) -> void:
	quad(Vector3(a.x, _g(a) + lift, a.y), Vector3(b.x, _g(b) + lift, b.y), Vector3(c.x, _g(c) + lift, c.y), Vector3(d.x, _g(d) + lift, d.y), key, Vector3.UP)
	if key is String and key == "acera":
		paved += absf((b - a).cross(d - a)) / 2.0 + absf((c - b).cross(d - b)) / 2.0

## the pavement along the face being built, from where it starts (`inner`: [x0, x1, how far out]) to the kerb, as
## casas.gd lays it: 3 cm over the ground, the kerb 5 cm, 22 cm wide
func _acera(L: float, inner: Array) -> void:
	home()
	for st: Array in inner:
		var x0: float = st[0]
		var x1: float = st[1]
		var zin: float = st[2]
		var n := maxi(1, int(ceil((x1 - x0) / 2.0)))
		var xs: Array = []
		var deep: Array = []
		for i in range(n + 1):
			var x := lerpf(x0, x1, float(i) / n)
			var dd := MapData.road_edge_dist(_on(x, 0.3)) + 0.3
			xs.append(x)
			deep.append(dd if dd > zin + 0.5 and dd < 11.0 else 0.0)
			if dd < 11.0 and zin > 0.0 and dd - zin < pave_min:
				pave_min = dd - zin
				pave_min_at = _on(x, zin)
		for i in range(n):
			if float(deep[i]) <= 0.0 or float(deep[i + 1]) <= 0.0:
				continue
			var xa: float = xs[i]
			var xb: float = xs[i + 1]
			var da: float = deep[i]
			var db: float = deep[i + 1]
			_pave(_on(xa, zin), _on(xb, zin), _on(xb, db - 0.2), _on(xa, da - 0.2), 0.03, "acera")
			_pave(_on(xa, da - 0.2), _on(xb, db - 0.2), _on(xb, db + 0.02), _on(xa, da + 0.02), 0.05, BORDILLO)

# ---------------- the roof ----------------

## a slope of the roof: it rises from the line through `p` (its eave) inwards along `m` at `k` metres a metre
func _plane(p: Vector2, m: Vector2, k: float) -> Dictionary:
	return {"p": p, "m": m.normalized(), "k": k}

func _h(pl: Dictionary, q: Vector2) -> float:
	return EAVE + float(pl["k"]) * (q - (pl["p"] as Vector2)).dot(pl["m"])

## where two lines meet: through p with direction d, through q with direction e
func _meet(p: Vector2, d: Vector2, q: Vector2, e: Vector2) -> Vector2:
	var den := d.cross(e)
	if absf(den) < 1e-9:
		return p
	return p + d * ((q - p).cross(e) / den)

## what is left of a polygon on the side of a line where a . q + c <= 0
func _cut(poly: PackedVector2Array, a: Vector2, c: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := poly.size()
	for i in range(n):
		var p: Vector2 = poly[i]
		var q: Vector2 = poly[(i + 1) % n]
		var fp := a.dot(p) + c
		var fq := a.dot(q) + c
		if fp <= 0.0:
			out.append(p)
		if (fp < 0.0 and fq > 0.0) or (fp > 0.0 and fq < 0.0):
			out.append(p + (q - p) * (fp / (fp - fq)))
	var clean := PackedVector2Array()
	for p in out:
		if clean.is_empty() or clean[clean.size() - 1].distance_to(p) > 0.005:
			clean.append(p)
	if clean.size() > 1 and clean[0].distance_to(clean[clean.size() - 1]) < 0.005:
		clean.remove_at(clean.size() - 1)
	return clean

## The slopes over one convex piece of the roof's outline: each slope covers where it is the lowest of them (a hipped
## roof is the lowest of its slopes); tiles on every piece, a line of ridge tiles where two slopes meet inside it.
func _band(outline: PackedVector2Array, planes: Array) -> void:
	var seen := {}
	for i in range(planes.size()):
		var sl: Dictionary = planes[i]
		var poly := outline
		for j in range(planes.size()):
			if j == i:
				continue
			var pj: Dictionary = planes[j]
			var av: Vector2 = (sl["m"] as Vector2) * float(sl["k"]) - (pj["m"] as Vector2) * float(pj["k"])
			var cc: float = -(float(sl["k"]) * (sl["p"] as Vector2).dot(sl["m"]) - float(pj["k"]) * (pj["p"] as Vector2).dot(pj["m"]))
			poly = _cut(poly, av, cc)
			if poly.size() < 3:
				break
		if poly.size() < 3:
			continue
		var area := 0.0
		for k in range(poly.size()):
			area += poly[k].cross(poly[(k + 1) % poly.size()])
		if absf(area) < 0.02:
			continue
		roof_faces += 1
		var idx := Geometry2D.triangulate_polygon(poly)
		for t in range(0, idx.size(), 3):
			var p0: Vector2 = poly[idx[t]]
			var p1: Vector2 = poly[idx[t + 1]]
			var p2: Vector2 = poly[idx[t + 2]]
			roof([Vector3(p0.x, _h(sl, p0), p0.y), Vector3(p1.x, _h(sl, p1), p1.y), Vector3(p2.x, _h(sl, p2), p2.y)])
		# the edges inside the outline: where this slope meets another -- the ridge and the hips
		for k in range(poly.size()):
			var e0: Vector2 = poly[k]
			var e1: Vector2 = poly[(k + 1) % poly.size()]
			if e0.distance_to(e1) < 0.2:
				continue
			var mid := (e0 + e1) / 2.0
			var on_rim := false
			for r in range(outline.size()):
				var ra: Vector2 = outline[r]
				var rb: Vector2 = outline[(r + 1) % outline.size()]
				if Geometry2D.get_closest_point_to_segment(mid, ra, rb).distance_to(mid) < 0.05:
					on_rim = true
					break
			if on_rim:
				continue
			var key := Vector2i(int(round(mid.x * 10.0)), int(round(mid.y * 10.0)))
			if seen.has(key):
				continue
			seen[key] = true
			ridges += 1
			var ra3 := e0
			var rb3 := e1
			if _on_rim(e0, outline):
				ra3 = e0 + (e1 - e0).normalized() * 0.04
			if _on_rim(e1, outline):
				rb3 = e1 + (e0 - e1).normalized() * 0.04
			ridge(Vector3(ra3.x, _h(sl, ra3), ra3.y), Vector3(rb3.x, _h(sl, rb3), rb3.y))

func _on_rim(q: Vector2, outline: PackedVector2Array) -> bool:
	for r in range(outline.size()):
		if Geometry2D.get_closest_point_to_segment(q, outline[r], outline[(r + 1) % outline.size()]).distance_to(q) < 0.05:
			return true
	return false

## the part of a polygon on the side of the cut k where `toward` is (`keep`), or on the other
func _half(poly: PackedVector2Array, k: Array, toward: Vector2, keep: bool) -> PackedVector2Array:
	var k0: Vector2 = k[0]
	var dk: Vector2 = (k[1] as Vector2) - k0
	var a := Vector2(-dk.y, dk.x)
	var c := -a.dot(k0)
	var toward_neg := a.dot(toward) + c < 0.0
	if toward_neg != keep:
		a = -a
		c = -c
	return _cut(poly, a, c)

## the lowest of some slopes at a point
func _env(planes: Array, q: Vector2) -> float:
	var y := 99.0
	for pl: Dictionary in planes:
		y = minf(y, _h(pl, q))
	return y

## The strip of brick closing a step of the roof along the cut k across a piece of the roof (its outline before the
## cut, its slopes): from the lower roof up to the higher, from eave to eave. off_a: the floor on the side away from
## `toward`, off_b: on its side.
func _escalon(outline: PackedVector2Array, planes: Array, k: Array, toward: Vector2, off_a: float, off_b: float) -> void:
	var k0: Vector2 = k[0]
	var dk: Vector2 = ((k[1] as Vector2) - k0).normalized()
	var hits: Array = []
	for i in range(outline.size()):
		var p: Vector2 = outline[i]
		var q: Vector2 = outline[(i + 1) % outline.size()]
		var fp := dk.cross(p - k0)
		var fq := dk.cross(q - k0)
		if (fp < 0.0) != (fq < 0.0):
			hits.append((p + (q - p) * (fp / (fp - fq)) - k0).dot(dk))
	if hits.size() < 2:
		return
	hits.sort()
	var s0: float = hits[0]
	var s1: float = hits[hits.size() - 1]
	var cuts: Array = [s0, s1]
	for i in range(planes.size()):
		for j in range(i + 1, planes.size()):
			var f0: float = _h(planes[i], k0 + dk * s0) - _h(planes[j], k0 + dk * s0)
			var f1: float = _h(planes[i], k0 + dk * s1) - _h(planes[j], k0 + dk * s1)
			if (f0 < 0.0) != (f1 < 0.0):
				cuts.append(s0 + (s1 - s0) * f0 / (f0 - f1))
	cuts.sort()
	var lo := minf(off_a, off_b)
	var hi := maxf(off_a, off_b)
	var side := Vector2(-dk.y, dk.x)
	if (side.dot(toward - k0) > 0.0) != (off_b < off_a):
		side = -side
	_off = 0.0
	home()
	steps_roof += 1
	for c in range(cuts.size() - 1):
		var sa: float = cuts[c]
		var sb: float = cuts[c + 1]
		if sb - sa < 0.01:
			continue
		var qa := k0 + dk * sa + side * 0.004              # (4 mm off the cut, before the higher piece's mouldings)
		var qb := k0 + dk * sb + side * 0.004
		var ya := _env(planes, qa)
		var yb := _env(planes, qb)
		quad(Vector3(qa.x, ya + lo, qa.y), Vector3(qb.x, yb + lo, qb.y), Vector3(qb.x, yb + hi, qb.y), Vector3(qa.x, ya + hi, qa.y), "ladrillo", Vector3(side.x, 0.0, side.y))

## The roof: the south wing and the west wing, each hipped where it ends, the two meeting along the hip from the
## outer corner and the valley from the inner one (both ridges at the same height, so the hip and the valley are
## straight); the wing that runs north behind the Requejo's houses with a lower one of its own; the chimneys.
func _tejado() -> void:
	home()
	var u := (SE1 - A).normalized()                  # the south wing: along, out (south)
	var n := Vector2(-u.y, u.x)
	var dw := (A - NW).normalized()                  # the west wing: along its front from NW, out (west)
	var ow := Vector2(-dw.y, dw.x)
	var deep_s := -(CI - A).dot(n)                   # (22.7 m)
	var deep_w := -(CI - A).dot(ow)                  # (22.2 m)
	var ks := RISE / ((deep_s + 2.0 * OVER) / 2.0)
	var kw := RISE / ((deep_w + 2.0 * OVER) / 2.0)
	# the eave lines
	var s_front := A + n * OVER
	var s_back := CI - n * OVER
	var w_front := A + ow * OVER
	var w_back := CI - ow * OVER
	var dob := (SE2 - SE1).normalized()
	var oob := Vector2(-dob.y, dob.x)
	var ob := SE1 + oob * OVER                       # the slanting south-east end
	var de := (CE - SE2).normalized()
	var oe := Vector2(-de.y, de.x)
	var ee := SE2 + oe * OVER                        # the east end
	var t_n := (NW - A).dot(-dw) + OVER               # the west wing's north end, across it
	var nn := A - dw * t_n
	# the corners of the outline
	var c_sw := _meet(s_front, u, w_front, dw)
	var c_so := _meet(s_front, u, ob, dob)
	var c_oe := _meet(ob, dob, ee, de)
	var c_eb := _meet(ee, de, s_back, u)
	var c_in := _meet(s_back, u, w_back, dw)
	var c_nw := _meet(w_front, dw, nn, ow)
	var c_ne := _meet(w_back, dw, nn, ow)
	var r0 := _meet(A - n * (deep_s / 2.0), u, A - ow * (deep_w / 2.0), dw)    # where the two ridges meet
	var south: Array = [_plane(s_front, -n, ks), _plane(ob, -oob, ks), _plane(ee, -oe, ks), _plane(s_back, n, ks)]
	var west: Array = [_plane(w_front, -ow, kw), _plane(w_back, ow, kw), _plane(nn, dw, kw)]
	var south_o := PackedVector2Array([c_sw, c_so, c_oe, c_eb, c_in, r0])
	var west_o := PackedVector2Array([c_sw, r0, c_in, c_ne, c_nw])
	_bands = [[_half(south_o, K1, SE1, false), south, 0.0], [_half(_half(south_o, K1, SE1, true), K2, SE1, false), south, DOWN_C],
		[_half(south_o, K2, SE1, true), south, DOWN_E], [_half(west_o, KN, NW, false), west, 0.0], [_half(west_o, KN, NW, true), west, UP_N]]
	for bd: Array in _bands:
		_off = float(bd[2])
		home()
		_band(bd[0], bd[1])
	_off = 0.0
	home()
	ridges += 1
	ridge(Vector3(c_sw.x, EAVE, c_sw.y), Vector3(r0.x, EAVE + RISE, r0.y))        # the hip at the outer corner
	# the steps of the roof
	_escalon(south_o, south, K1, SE1, 0.0, DOWN_C)
	_escalon(south_o, south, K2, SE1, DOWN_C, DOWN_E)
	_escalon(west_o, west, KN, NW, 0.0, UP_N)
	# the wing to the north, behind the Requejo's houses: from inside the west wing's roof to its own north end
	var e_w := 9.17                                  # (its west wall 9.5 m in from the front, its east one 22.5)
	var e_e := 22.85
	var t_s := 29.6
	var t_far := 44.94
	var q0 := A - dw * t_s - ow * e_w
	var q1 := A - dw * t_far - ow * e_w
	var q2 := A - dw * t_far - ow * e_e
	var q3 := A - dw * t_s - ow * e_e
	var north: Array = [_plane(q0, -ow, kw), _plane(q3, ow, kw), _plane(q1, dw, kw), _plane(q0, -dw, kw)]
	_off = UP_N
	home()
	_band(PackedVector2Array([q0, q1, q2, q3]), north)
	_bands.append([PackedVector2Array([q0, q1, q2, q3]), north, UP_N])
	# the chimneys, on the back slopes near the ridges
	var s0 := (r0 - A).dot(u)
	var s1 := (c_oe - A).dot(u) - deep_s / 2.0
	var w0 := (r0 - A).dot(-dw)
	var w1 := t_n - deep_w / 2.0
	for at: Array in [[0.3, "s"], [0.55, "s"], [0.8, "s"], [0.45, "w"], [0.8, "w"]]:
		var f: float = at[0]
		var q: Vector2
		var along: Vector2
		var pls: Array
		if String(at[1]) == "s":
			q = A + u * lerpf(s0, s1, f) - n * (deep_s / 2.0 + 0.9)
			along = u
			pls = south
		else:
			q = A - dw * lerpf(w0, w1, f) - ow * (deep_w / 2.0 + 0.9)
			along = dw
			pls = west
		var y := _env(pls, q)
		_off = floor_at(q)
		face(q, q + along)
		box(-0.35, y - 0.4, -0.35, 0.7, EAVE + RISE + 0.75 - (y - 0.4), 0.7, "ladrillo")
		box(-0.42, EAVE + RISE + 0.75, -0.42, 0.84, 0.08, 0.84, ALBARDILLA)
		box(-0.25, EAVE + RISE + 0.83, -0.25, 0.5, 0.22, 0.5, 0x8a7f74)
		chimneys += 1
	_off = 0.0
	home()

## the roof's height over the level at a point of the map (the highest of the pieces over it, each the lowest of its
## slopes; -99 where there is no roof): for the self-test
func roof_at(q: Vector2) -> float:
	var best := -99.0
	for bd: Array in _bands:
		if not Geometry2D.is_point_in_polygon(q, bd[0]):
			continue
		best = maxf(best, _env(bd[1], q) + float(bd[2]))
	return best
