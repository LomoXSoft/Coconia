extends "res://scripts/obra.gd"
## House 19 of the pedestrian Calle del Salvador, north side of its east arm, between house 17 and house 21: house
## salvador_19 of the map, built by hand (the user, 2 Dec 2026: «Siguiente», after house 17). Its plot runs through
## to the Calle de Colón, where the map gives it a second piece: the old house on that street is the same property
## (the same for-sale boards on both), and it is built here too, on its own ground.
##
## The Salvador: two storeys of warm off-white render, old and peeling, a damp-stained foot; under the eaves two
## rows of old tiles corbelled out, the tiled roof falling to the street. Below, the house door with a grey striped
## curtain hung in it, and a window behind a close iron grille by the downpipe at the east end; a no-entry sign on a
## bracket over it, facing the traffic that comes up the street from the east. Above, two tall windows set deep in
## plain raised surrounds, their green slatted blinds right down, a low iron rail across each with a "SE VENDE" board
## hung on it. Cables along the front.
## The Calle de Colón: an older and lower house, its render peeling off in patches over a dark cement foot, an old
## plank door, a window with a grille (a board on it), two windows above with white blinds and low rails (a board on
## the west one), a plain tiled eave.
##
## Sources: Street View, November 2024 («17 C. Salvador», «21 C. Salvador», «12 C. Colón»): what each thing is, where
## and in what order, their sizes against the doors and the storeys; the satellite view (a tiled front range on the
## Salvador, the rest lower behind). The map's pieces (6.29 m to the Salvador, 7.38 m to the Colón). Mine: the sizes
## read by eye, how deep the tiled range goes, the flat roofs behind, the backs. Left out: the house numbers, the
## agency's name and its telephone on the boards ("TEL." and a scribble, as casas.gd's boards).
##
## Frame: origin at the Salvador front's west end (the map's hd.o), +x along it eastwards, +z out of it (south).

const HOUSE := "salvador_19"
# the Calle del Salvador
const PLINTH := 0.85                      # the damp-stained foot
const F1 := 3.0                           # the upper floor
const EAVE := 5.8                         # the top of the front wall
const DEPTH := 4.5                        # how deep the tiled range goes
const ROOF0 := EAVE + 0.22                # the tiles' height over the front wall's line...
const RIDGE := 6.95                       # ...and at the back of the range
const OVER := 0.32                        # the eaves out over the street
const BACK_Y := 3.4                       # the flat roofs behind
const DOOR := Rect2(1.4, 0.0, 1.0, 2.2)   # (y: over the ground there)
const G_WIN := Rect2(4.85, 0.9, 0.9, 1.25)
const UP_WINS := [1.9, 4.75]
const UP_W := 0.95
const UP_SILL := 0.72                     # over F1
const UP_H := 1.48
const SIGN_X := 4.45                      # the no-entry sign's bracket
const SIGN_Y := 2.65
# the Calle de Colón (x from its east end, as seen from the street)
const C_PLINTH := 0.9
const C_F1 := 2.85
const C_EAVE := 5.35
const C_PITCH := 0.3
const C_DOOR := Rect2(3.38, 0.0, 1.05, 2.15)
const C_WIN := Rect2(0.85, 0.95, 0.95, 1.15)
const C_UP := [1.3, 4.6]
const C_UP_W := 0.9
const C_UP_SILL := 0.85
const C_UP_H := 1.05

const BLACK := 0x1b1c1f
const GREEN := 0x5a7a4a
const GREEN_D := 0x46623a
const BLIND_W := 0xe8e6e0
const BLIND_WD := 0xcfccc4
const STAIN := 0xb0a28c                   # the damp
const STAIN_D := 0x9c8c76
const PEEL := 0xc4b9a6                    # the older render where the paint has come off (the Colón's)
const OLD_TILE := 0xa88468                # the corbelled tiles of the eaves
const WOOD_OLD := 0x8a6c4c
const WOOD_OLD_D := 0x6a503a
const CABLE := 0x202020
const PIPE := 0x9a9a94
const DARK := 0x15120f

var openings := 0
var boards := 0
var fits := false
var colon := false                        # the Colón piece built
var ridge_y := 0.0
var out_of := Vector2.ZERO
var feet: Array = []
var grounds: Array = []
var c_len := 0.0
var c_drop := 0.0                         # how much lower the Colón's ground is than the Salvador's (here)
var _ln := 0.0
var paved := 0.0                          # metres of the Colón's pavement laid here
var calle: Array = []                     # [s, how far the drawn asphalt is from the wall] along the Colón front (the self-test)
var _ca := Vector2.ZERO                   # the Colón front's ends (east, west) and its way out
var _cb := Vector2.ZERO
var _cn := Vector2.ZERO

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"revoco":           # the Salvador front: warm off-white
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.86, 0.76)), 0.1)
		"zocalo":           # its foot, greyer
			m = Tex.mat("painted_plaster_wall", Color(0.8, 0.76, 0.7))
		"viejo":            # the Colón front
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.9, 0.74)), 0.14)
		"cemento":          # the Colón's dark foot
			m = Tex.mat("granular_concrete", Color(0.62, 0.6, 0.57))
		"medianera":
			m = Tex.mat("painted_plaster_wall", Color(0.84, 0.81, 0.75))
		"baldosa":          # the Colón's pavement, of pale tiles as casas.gd lays them
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		_:
			return super(key)
	_mats[key] = m
	return m

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _gx(x: float) -> float:
	return ground(x, 0.4)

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
	# the pieces: the one with the Salvador front in it, and the Colón's
	var lid: Array = []
	var other: Array = []
	for pc in hd["pieces"]:
		var raw: Array = pc["ring"]
		var pts: Array = []
		var ia := -1
		var ib := -1
		for i in range(0, raw.size(), 2):
			var p := Vector2(float(raw[i]), float(raw[i + 1]))
			if p.distance_to(pa) < 0.05:
				ia = pts.size()
			elif p.distance_to(pb) < 0.05:
				ib = pts.size()
			pts.append(_here(p))
		if ia >= 0 and ib >= 0 and lid.is_empty():
			pts[ia] = Vector2.ZERO
			pts[ib] = Vector2(_ln, 0.0)
			lid = pts
			fits = true
		else:
			other.append(pts)
	if lid.is_empty():
		push_warning("salv_diecinueve: the Salvador front is in none of the map's pieces")
		return
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds.append(_gx(x))
	_cuerpo(lid)
	_salvador()
	_alero(0.0, _ln, EAVE, 0.3, "revoco")
	for pts: Array in other:
		if pts.size() == 4:
			_colon(pts)
	_commit()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(lid)):
		var q: Array = []
		for v: Vector2 in part:
			q.append(v)
		_prism(q, -2.0, EAVE)

# ---------------- walls and roofs ----------------
## the tiled range's height over a spot of the plan (it falls to the street)
func _slope(p: Vector2) -> float:
	return ROOF0 + (RIDGE - ROOF0) * (-p.y / DEPTH)

## the main piece: its walls up to the roofs (the front is _salvador's), the tiled range, its back wall, the flat roof behind
func _cuerpo(lid: Array) -> void:
	var n := lid.size()
	var area2 := 0.0
	for i in range(n):
		var p: Vector2 = lid[i]
		var q: Vector2 = lid[(i + 1) % n]
		area2 += p.x * q.y - q.x * p.y
	var xa := 99.0                         # where the tiled range's back crosses the ring
	var xb := -99.0
	for i in range(n):
		var p: Vector2 = lid[i]
		var q: Vector2 = lid[(i + 1) % n]
		if (p.is_zero_approx() and q.is_equal_approx(Vector2(_ln, 0.0))) or (q.is_zero_approx() and p.is_equal_approx(Vector2(_ln, 0.0))):
			continue
		var a: Vector2 = p if area2 < 0.0 else q
		var b: Vector2 = q if area2 < 0.0 else p
		var d := (b - a).normalized()
		var inward := Vector2(d.y, -d.x)
		a += inward * 0.025
		b += inward * 0.025
		var cuts: Array = [a]
		if (a.y + DEPTH) * (b.y + DEPTH) < 0.0:
			var t := (-DEPTH - a.y) / (b.y - a.y)
			var c := a.lerp(b, t)
			cuts.append(c)
			xa = minf(xa, c.x)
			xb = maxf(xb, c.x)
		cuts.append(b)
		for k in range(cuts.size() - 1):
			var s0: Vector2 = cuts[k]
			var s1: Vector2 = cuts[k + 1]
			var mid := (s0 + s1) / 2.0
			var t0 := _slope(s0) if mid.y > -DEPTH else BACK_Y
			var t1 := _slope(s1) if mid.y > -DEPTH else BACK_Y
			var y0 := minf(ground(s0.x, s0.y), ground(s1.x, s1.y)) - 1.5
			pieces += 1
			quad(Vector3(s0.x, y0, s0.y), Vector3(s1.x, y0, s1.y), Vector3(s1.x, t1, s1.y), Vector3(s0.x, t0, s0.y), "medianera", Vector3(-inward.x, 0, -inward.y))
	# the tiled range: down to the eaves over the street, its sides kept in from the neighbours' walls
	var front_y := ROOF0 - (RIDGE - ROOF0) * (OVER / DEPTH)
	var strip := PackedVector2Array([Vector2(0.03, OVER), Vector2(_ln - 0.03, OVER), Vector2(xb - 0.03, -DEPTH), Vector2(xa + 0.03, -DEPTH)])
	var idx := Geometry2D.triangulate_polygon(strip)
	for t in range(0, idx.size(), 3):
		var tr: Array = []
		for k in range(3):
			var v: Vector2 = strip[idx[t + k]]
			tr.append(Vector3(v.x, _slope(v), v.y))
		roof(tr)
	ridge(Vector3(xa + 0.05, RIDGE, -DEPTH + 0.1), Vector3(xb - 0.05, RIDGE, -DEPTH + 0.1))
	ridge_y = RIDGE
	# the tiles' edge seen from the street
	box(0.03, front_y - 0.06, OVER - 0.02, _ln - 0.06, 0.06, 0.04, OLD_TILE)
	# the back of the range, over the flat roof
	pieces += 1
	quad(Vector3(xa, BACK_Y - 0.02, -DEPTH), Vector3(xb, BACK_Y - 0.02, -DEPTH), Vector3(xb, RIDGE, -DEPTH), Vector3(xa, RIDGE, -DEPTH), "medianera", Vector3(0, 0, -1))
	# the flat roofs behind
	var front := PackedVector2Array([Vector2(-50, 1.0), Vector2(50, 1.0), Vector2(50, -DEPTH), Vector2(-50, -DEPTH)])
	for poly in Geometry2D.clip_polygons(PackedVector2Array(lid), front):
		flat(poly, BACK_Y, 0x9a948a)

## two rows of old tiles corbelled out under the eaves, along x0..x1 of the frame being built, the wall's top at y
func _alero(x0: float, x1: float, y: float, out: float, wall) -> void:
	box(x0 + 0.004, y - 0.3, 0.0, x1 - x0 - 0.008, 0.12, 0.05, wall)            # a plain band under them (the wall goes up behind)
	var n := int((x1 - x0 - 0.1) / 0.2)
	for i in range(n):
		var x := x0 + 0.08 + (x1 - x0 - 0.16) * (i + 0.5) / n
		box(x - 0.06, y - 0.18, 0.0, 0.12, 0.07, out * 0.55, OLD_TILE)          # the lower row's noses
	box(x0 + 0.004, y - 0.11, 0.0, x1 - x0 - 0.008, 0.05, out * 0.7, OLD_TILE)  # a flat course over them
	for i in range(n + 1):
		var x := x0 + 0.04 + (x1 - x0 - 0.08) * i / n
		box(x - 0.065, y - 0.06, 0.0, 0.13, 0.07, out, OLD_TILE)                 # the upper row's noses
	box(x0 + 0.004, y + 0.01, 0.0, x1 - x0 - 0.008, 0.12, out * 0.9, OLD_TILE)  # the tiles' bed up to the roof

# ---------------- the Calle del Salvador ----------------
func _salvador() -> void:
	home()
	var gd := _gx(DOOR.get_center().x)
	var dr := Rect2(DOOR.position.x, gd, DOOR.size.x, DOOR.size.y)
	var gw := _gx(G_WIN.get_center().x)
	var gwin := Rect2(G_WIN.position.x, gw + G_WIN.position.y, G_WIN.size.x, G_WIN.size.y)
	var ups: Array = []
	for cx: float in UP_WINS:
		ups.append(Rect2(cx - UP_W / 2.0, F1 + UP_SILL, UP_W, UP_H))
	masonry(0.0, _ln, -1.5, EAVE + 0.1, [dr, gwin] + ups, [], "revoco", "revoco")
	# the foot: a band of greyer render, stained with damp, broken by the door
	for seg in [[0.0, dr.position.x], [dr.end.x, _ln]]:
		var x0: float = seg[0] + 0.004
		var x1: float = seg[1] - 0.004
		var x := x0
		while x < x1 - 0.01:
			var nx := minf(x + 1.0, x1)
			var g := _gx((x + nx) / 2.0)
			box(x, g - 0.4, 0.0, nx - x, PLINTH + 0.4, 0.025, "zocalo")
			x = nx
	for st in [[0.25, 0.75, 0.55, STAIN], [2.6, 0.55, 0.8, STAIN_D], [3.3, 0.9, 0.62, STAIN], [4.4, 0.35, 0.9, STAIN_D]]:
		var sx: float = st[0]
		var g := _gx(sx + float(st[1]) / 2.0)
		box(sx, g + 0.05, 0.025, st[1], st[2], 0.003, st[3])
	# the door: a step, the dark inside, the grey striped curtain hung in it
	box(dr.position.x - 0.05, gd - 0.3, -0.25, dr.size.x + 0.1, 0.3 + 0.004, 0.42, 0xa8a6a0)
	box(dr.position.x, gd, -DEEP - 0.03, dr.size.x, dr.size.y, 0.02, DARK)
	var strips := 10
	for i in range(strips):
		var sw := dr.size.x / strips
		var zc := -0.16 + (0.012 if i % 2 == 0 else 0.0)
		box(dr.position.x + sw * i, gd + 0.06, zc, sw, dr.size.y - 0.1, 0.008, 0x8a8c88 if i % 2 == 0 else 0xe8e8e4)
	box(dr.position.x, dr.end.y - 0.05, -0.17, dr.size.x, 0.03, 0.03, 0x6a6a68)       # its rod
	feet.append(gd - _gx(dr.get_center().x))
	openings += 1
	# the window behind its close grille
	window(gwin, 0x5a4a3a)
	grille(gwin, 0.1, BLACK)
	box(gwin.position.x - 0.05, gwin.position.y - 0.05, 0.0, gwin.size.x + 0.1, 0.05, 0.11, 0xb8b4ac)     # its sill
	openings += 1
	# above: the deep windows in their raised surrounds, the green blinds right down, the rails, the boards
	for r: Rect2 in ups:
		_recerco(r)
		_persiana(r, GREEN, GREEN_D, 0.96)
		_baranda(r, 0.36)
		_cartel(r.get_center().x + (0.12 if r.position.x > 3.0 else 0.0), r.position.y + 0.14, 0.11)
		openings += 1
	# the downpipe at the east end, the cables along the front
	drum(Vector3(_ln - 0.11, _gx(_ln - 0.11), 0.07), 0.045, 0.045, EAVE - 0.1 - _gx(_ln - 0.11), PIPE, 10)
	box(0.004, F1 - 0.08, 0.02, _ln - 0.008, 0.025, 0.025, CABLE)
	box(0.004, F1 - 0.15, 0.025, _ln - 0.008, 0.018, 0.018, CABLE)
	box(_ln - 0.3, F1 - 0.15, 0.025, 0.018, EAVE - 0.5 - F1 + 0.15, 0.018, CABLE)
	# the no-entry sign on its bracket, facing the traffic from the east
	box(SIGN_X - 0.02, SIGN_Y - 0.02, 0.0, 0.04, 0.04, 0.4, 0x7a7c80)
	box(SIGN_X - 0.05, SIGN_Y - 0.08, 0.0, 0.1, 0.16, 0.01, 0x7a7c80)
	var sg := Node3D.new()
	sg.transform = _xf * Transform3D(Basis(), Vector3(SIGN_X + 0.03, SIGN_Y, 0.4))
	add_child(sg)
	for layer in [[0x9aa0a6, 0.3, 0.0], [0xf4f4f0, 0.3, 0.012], [0xd23b2e, 0.27, 0.016]]:
		var disc := Parts.part("cyl", layer[0], Vector3(layer[2], 0, 0), Vector3(layer[1], 0.012, layer[1]))
		disc.rotation.z = PI / 2.0
		sg.add_child(disc)
	sg.add_child(Parts.part("box", 0xf4f4f0, Vector3(0.026, 0, 0), Vector3(0.008, 0.09, 0.4)))
	pieces += 1

## a window's raised surround of the same render, plain
func _recerco(r: Rect2) -> void:
	var s := 0.13
	box(r.position.x - s, r.position.y - 0.08, 0.0, s, r.size.y + 0.08 + s, 0.035, "revoco")
	box(r.end.x, r.position.y - 0.08, 0.0, s, r.size.y + 0.08 + s, 0.035, "revoco")
	box(r.position.x, r.end.y, 0.0, r.size.x, s, 0.035, "revoco")
	box(r.position.x - s - 0.004, r.position.y - 0.08, 0.0, r.size.x + 2.0 * s + 0.008, 0.08, 0.06, "revoco")

## a slatted blind let `down` of the way, deep in the opening, the dark glass under it
func _persiana(r: Rect2, hex: int, line: int, down: float) -> void:
	var z := -0.24
	box(r.position.x, r.position.y, z - 0.08, r.size.x, r.size.y, 0.02, DARK)
	var bot := r.end.y - r.size.y * down
	box(r.position.x + 0.004, bot, z, r.size.x - 0.008, r.end.y - bot, 0.015, hex)
	var y := bot + 0.06
	while y < r.end.y - 0.05:
		box(r.position.x + 0.006, y, z + 0.015, r.size.x - 0.012, 0.012, 0.004, line)
		y += 0.075
	box(r.position.x + 0.004, bot - 0.02, z - 0.005, r.size.x - 0.008, 0.025, 0.03, line)       # its bottom bar

## a low iron rail across the foot of a window, `tall`
func _baranda(r: Rect2, tall: float) -> void:
	var y0 := r.position.y
	var z := 0.075
	var x0 := r.position.x - 0.04
	var x1 := r.end.x + 0.04
	for px in [x0, x1 - 0.025]:
		box(px, y0, 0.003, 0.025, tall, z + 0.0095, BLACK)
	box(x0, y0 + tall - 0.025, z - 0.0125, x1 - x0, 0.025, 0.025, BLACK)
	box(x0, y0 + 0.04, z - 0.01, x1 - x0, 0.02, 0.02, BLACK)
	var n := int((x1 - x0) / 0.1)
	for i in range(1, n):
		box(x0 + (x1 - x0) * i / n - 0.007, y0 + 0.06, z - 0.007, 0.014, tall - 0.085, 0.014, BLACK)

## a printed "SE VENDE" board tied on a rail or a grille, its middle at (x, y), `z` out: the red band with the words,
## "TEL." and a scribble where the number goes (no number, no agency)
func _cartel(x: float, y: float, z: float) -> void:
	box(x - 0.3, y - 0.21, z, 0.6, 0.42, 0.008, 0xf4f2ec)
	box(x - 0.28, y + 0.0, z + 0.008, 0.56, 0.17, 0.003, 0xc8202a)
	var l := _text("SE VENDE", Vector3(x, y + 0.085, z + 0.0125), 64, 0xffffff, 0.0018)
	l.double_sided = false
	var t := _text("TEL.", Vector3(x - 0.19, y - 0.1, z + 0.0095), 40, 0x1c1c1e, 0.0016)
	t.double_sided = false
	for k in range(4):                       # the scribble
		box(x - 0.08 + k * 0.085, y - 0.115 + (0.012 if k % 2 == 0 else -0.006), z + 0.008, 0.07, 0.014, 0.002, 0x1c1c1e)
	for sx in [-0.26, 0.26]:                 # the wires it hangs by
		box(x + sx - 0.004, y + 0.2, z - 0.004, 0.008, 0.09, 0.008, 0x6a6a6a)
	boards += 1

# ---------------- the Calle de Colón ----------------
## the piece on the Calle de Colón: its front (the edge nearest that street), its walls, its roof falling to the street
func _colon(pts: Array) -> void:
	# its front: the edge with the Colón road out of it
	var best := -1
	var bd := 99.0
	for i in range(4):
		var p: Vector2 = pts[i]
		var q: Vector2 = pts[(i + 1) % 4]
		var mid := spot((p.x + q.x) / 2.0, (p.y + q.y) / 2.0)
		var d := MapData.road_edge_dist(mid)
		var r = MapData.road_hit
		if r != null and String(r.road.get("n", "")).contains("Col") and d < bd:
			bd = d
			best = i
	if best < 0:
		return
	var cen := Vector2.ZERO
	for p: Vector2 in pts:
		cen += p / 4.0
	var a: Vector2 = pts[best]
	var b: Vector2 = pts[(best + 1) % 4]
	var dd := (b - a).normalized()
	if Vector2(-dd.y, dd.x).dot((a + b) / 2.0 - cen) < 0.0:
		var t := a
		a = b
		b = t
		dd = -dd
	var outn := Vector2(-dd.y, dd.x)
	c_len = a.distance_to(b)
	_ca = a
	_cb = b
	_cn = outn
	var mid := (a + b) / 2.0 + outn * 0.4
	var gc := ground(mid.x, mid.y)
	c_drop = -gc
	# walls and roof in the house's frame: the roof a plane falling to the street
	var depth := 0.0
	for p: Vector2 in pts:
		depth = maxf(depth, (a - p).dot(outn))
	var y_at := func(p: Vector2) -> float:
		return gc + C_EAVE + 0.2 + C_PITCH * (a - p).dot(outn)
	var area2 := 0.0
	for i in range(4):
		var p: Vector2 = pts[i]
		var q: Vector2 = pts[(i + 1) % 4]
		area2 += p.x * q.y - q.x * p.y
	for i in range(4):
		if i == best:
			continue
		var p: Vector2 = pts[i]
		var q: Vector2 = pts[(i + 1) % 4]
		var e0: Vector2 = p if area2 < 0.0 else q
		var e1: Vector2 = q if area2 < 0.0 else p
		var d := (e1 - e0).normalized()
		var inward := Vector2(d.y, -d.x)
		e0 += inward * 0.025
		e1 += inward * 0.025
		var y0 := minf(ground(e0.x, e0.y), ground(e1.x, e1.y)) - 1.5
		pieces += 1
		quad(Vector3(e0.x, y0, e0.y), Vector3(e1.x, y0, e1.y), Vector3(e1.x, y_at.call(e1), e1.y), Vector3(e0.x, y_at.call(e0), e0.y), "medianera", Vector3(-inward.x, 0, -inward.y))
	var rp: Array = []
	for p: Vector2 in pts:
		var q := p
		if p.is_equal_approx(a) or p.is_equal_approx(b):
			q = p + outn * 0.3
		q += (cen - q).normalized() * 0.03 if not (p.is_equal_approx(a) or p.is_equal_approx(b)) else Vector2.ZERO
		rp.append(Vector3(q.x, y_at.call(q), q.y))
	roof(rp)
	# the front itself
	face(a, b, gc)
	_fachada_colon()
	home()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(pts)):
		var q: Array = []
		for v: Vector2 in part:
			q.append(v)
		_prism(q, gc - 2.0, gc + C_EAVE)
	colon = true
	_acera_colon()

## the ground before the Colón front, x along it, over its own floor (in that front's frame)
func _gc(x: float) -> float:
	var p := _xf * Vector3(x, 0.0, 0.4)
	return ground(p.x, p.z) - _xf.origin.y

func _fachada_colon() -> void:
	var gd := _gc(C_DOOR.get_center().x)
	var dr := Rect2(C_DOOR.position.x, gd, C_DOOR.size.x, C_DOOR.size.y)
	var gw := _gc(C_WIN.get_center().x)
	var win := Rect2(C_WIN.position.x, gw + C_WIN.position.y, C_WIN.size.x, C_WIN.size.y)
	var ups: Array = []
	for cx: float in C_UP:
		ups.append(Rect2(cx - C_UP_W / 2.0, C_F1 + C_UP_SILL, C_UP_W, C_UP_H))
	masonry(0.0, c_len, -1.5, C_EAVE + 0.1, [dr, win] + ups, [], "viejo", "viejo")
	_alero(0.0, c_len, C_EAVE, 0.24, "viejo")
	# the dark cement foot, broken by the door, and the render peeling off in patches
	for seg in [[0.0, dr.position.x], [dr.end.x, c_len]]:
		var x0: float = seg[0] + 0.004
		var x1: float = seg[1] - 0.004
		var x := x0
		while x < x1 - 0.01:
			var nx := minf(x + 1.2, x1)
			var g := _gc((x + nx) / 2.0)
			box(x, g - 0.4, 0.0, nx - x, C_PLINTH + 0.4, 0.03, "cemento")
			x = nx
	for pe in [[2.35, 1.05, 0.55, 0.4], [5.7, 1.3, 0.6, 0.45], [6.4, 3.5, 0.4, 0.35]]:
		box(pe[0], pe[1], 0.0, pe[2], pe[3], 0.003, PEEL)
	for st in [[1.95, 0.95, 0.5, STAIN_D], [4.6, 0.95, 0.4, STAIN]]:            # damp over the foot (in front of the peeling)
		box(st[0], _gc(st[0] + float(st[1]) / 2.0) + C_PLINTH + 0.06, 0.004, st[1], st[2], 0.003, st[3])
	# the old plank door, a worn step
	box(dr.position.x - 0.04, gd - 0.3, -0.2, dr.size.x + 0.08, 0.3 + 0.004, 0.3, 0x9a968e)
	var planks := 7
	for i in range(planks):
		var pw := dr.size.x / planks
		box(dr.position.x + pw * i + 0.004, gd, -0.14, pw - 0.008, dr.size.y - 0.004, 0.04, WOOD_OLD if i % 3 != 1 else WOOD_OLD_D)
	box(dr.position.x + dr.size.x / 2.0 - 0.01, gd, -0.1, 0.02, dr.size.y - 0.004, 0.006, 0x3a2c20)    # where the two leaves meet
	box(dr.position.x + 0.03, gd + 0.95, -0.1, dr.size.x - 0.06, 0.08, 0.012, WOOD_OLD_D)          # a ledge across
	ball(Vector3(dr.position.x + dr.size.x / 2.0 + 0.1, gd + 1.05, -0.08), 0.025, 0x3a3a38)
	feet.append(gd - _gc(dr.get_center().x))
	openings += 1
	# the window below behind its grille, a board on it
	window(win, 0x5a4a3a)
	grille(win, 0.1, BLACK)
	_cartel(win.get_center().x, win.position.y + 0.5, 0.115)
	openings += 1
	# the windows above: white blinds, low rails, a board on the west one
	for i in range(ups.size()):
		var r: Rect2 = ups[i]
		_persiana(r, BLIND_W, BLIND_WD, 0.85)
		box(r.position.x - 0.05, r.position.y - 0.05, 0.0, r.size.x + 0.1, 0.05, 0.08, 0xc8c4bc)      # its sill
		_baranda(r, 0.32)
		if i == 1:
			_cartel(r.get_center().x, r.position.y + 0.12, 0.11)
		openings += 1

## the Colón's pavement along the front, laid by hand where the drawn asphalt leaves room for it (casas.gd draws nothing
## of a house built by hand; the street keeps its width: the gap is measured to the drawn road, as house 11's)
func _acera_colon() -> void:
	home()
	var pts: Array = []
	var n := maxi(2, int(ceil(c_len)))
	for i in range(n + 1):
		pts.append(_ca.lerp(_cb, float(i) / n))
	var deep: Array = []
	for p: Vector2 in pts:
		var q: Vector2 = p + _cn * 0.3
		var d: float = MapData.road_edge_dist(spot(q.x, q.y))
		var r = MapData.road_hit
		if r == null or int(r.road["k"]) == 1:
			deep.append(0.0)
			calle.append([p.distance_to(_ca), -1.0])
			continue
		d += r.hw - MapData.fitted_hw(r) + 0.3
		calle.append([p.distance_to(_ca), d])
		deep.append(clampf(maxf(d, 0.55), 0.0, 1.5) if d > 0.3 else 0.0)     # (the gap is narrow all along here: one even strip, as house 17's)
	for i in range(pts.size() - 1):
		var w0: float = deep[i]
		var w1: float = deep[i + 1]
		if w0 <= 0.0 or w1 <= 0.0:
			continue
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		quad(_on(a - _cn * 0.02, 0.03), _on(b - _cn * 0.02, 0.03), _on(b + _cn * (w1 - 0.2), 0.03), _on(a + _cn * (w0 - 0.2), 0.03), "baldosa", Vector3.UP)
		quad(_on(a + _cn * (w0 - 0.2), 0.05), _on(b + _cn * (w1 - 0.2), 0.05), _on(b + _cn * (w1 + 0.02), 0.05), _on(a + _cn * (w0 + 0.02), 0.05), 0xb9b4a8, Vector3.UP)    # the kerb
		paved += a.distance_to(b)
	pieces += 1

func _on(p: Vector2, lift: float) -> Vector3:
	return Vector3(p.x, ground(p.x, p.y) + lift, p.y)
