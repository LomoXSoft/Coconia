extends "res://scripts/obra.gd"
## House 11 of the pedestrian Calle del Salvador, north side of its east arm, between the old low house on the west and
## the white house 13 (salvador_13): house salvador_11 of the map, the house of the «SUPER BAZAR», built by hand (the
## user, 2 Dec 2026: «Siguiente», after the corner house of the Zaragoza). The map's plot reaches back to the Calle de
## Colón: there the same bazaar has its back door in a second building of the same make, round at its corner with the
## Callejón del Parto. Both are here.
##
## On the Salvador: three storeys rendered in terracotta over a ground floor of sandstone. Below, fluted pilasters with
## their capitals under an entablature that runs the whole front; from the west: the flats' doorway under a segmental
## arch with its keystone, a hall behind lined in marble, its two iron gates open against its sides, the letterboxes, a
## wooden door at its back; the bazaar's first window under an orange board; the bazaar's own arch: the door wide open on
## the goods, a fluted pier, a narrow window, a fanlight of glass in the arch; the long window under the long board, a
## black plate with «PAPELERÍA · CALZADOS» and «SUPER BAZAR» in big letters. Above, five bays on each floor, balcony,
## window, balcony, window, balcony: the doors and windows in frames of sandstone with their ears, the windows on sills
## with two corbels, the balconies on moulded slabs with black iron railings; white aluminium, white blinds part way
## down; a string course under the second floor; a stone cornice; a range of tiles to the street. A wooden telegraph pole
## at the west end with its cables, a white box on the front and a bundle of cables along it; a bench and a bin in the
## street at the east end.
##
## On the Colón: the same terracotta, a band of sandstone over the ground floor and another under the second; from the
## round corner: the corner's own door, the bazaar's back window behind a grey shutter with its faded letters, a grey
## door, the back door of glass under an arch on two pilasters, two more windows in stone; above, the round corner's
## balconies wrapping it on both floors (two doors on each), two windows and a balcony on each floor along the Colón,
## a window on the Parto over a white garage door; wide eaves on a dark wooden soffit all round its fronts.
##
## Sources: Street View, November 2024 («11 C. Salvador», «13 C. Salvador», «11 C. Colón», «12 C. Colón»): what each
## thing is and the order they come in, their sizes against the doors and the floors. The map's plot. Mine: the depths,
## the goods in the windows, how far down each blind is, the hall inside, the building on the Colón's floors' heights,
## the small block in the middle of the plot (low: it cannot be seen from any street).
##
## Frame: origin at the Salvador front's west end (the map's hd.o), +x along it eastwards, +z out of it (south, the
## street). The Colón building's fronts each have a frame of their own (face()), from the plot's points.

const HOUSE := "salvador_11"
# the plot's points of the building on the Calle de Colón (the map, in the town)
const C_W := Vector2(-32.19, -32.05)      # the Colón front's west end
const C_A := Vector2(-19.57, -24.34)      # the chamfer of the corner, on the Colón side
const C_B := Vector2(-17.9, -22.49)       # the chamfer on the Callejón del Parto side
const C_S := Vector2(-18.02, -18.44)      # the Parto front's south end

# ---- the Salvador front (x from its west end, eastwards)
const GF := 3.75                          # the first floor (the entablature's top)
const F2 := 6.6                           # the second floor
const EAVE_Y := 9.45                      # the cornice's top
const RANGE := 4.0                        # the tiles' range back from the front
const PITCH := 0.3
const ENT := 3.22                         # the entablature's foot, over the capitals
const PILS := [[0.12, 0.62], [2.9, 3.4], [5.98, 6.48], [9.98, 10.48], [17.46, 17.92]]
const FLATS := [0.72, 2.8, 2.45, 3.02]    # the flats' arch: x0, x1, its spring, its crown
const VEST := 1.15                        # how deep their hall goes
const SHOP1 := Rect2(3.5, 0.5, 2.38, 2.5)
const BAZ := [6.58, 9.88, 2.55, 3.1]      # the bazaar's arch
const BAZ_PIER := [8.38, 8.73]            # the fluted pier between its door and its little window
const BAZ_SET := -0.24                    # how far back its door and window stand
const LONG := Rect2(10.58, 0.5, 6.8, 2.5)
const PLATE_X := 11.95                    # where the black plate ends and the orange board begins
const BAYS := [[1.76, true], [4.69, false], [8.23, true], [12.0, false], [15.7, true]]   # [middle, a balcony]
const BAL_W := 1.0
const BAL_H := 2.12
const WIN_W := 1.04
const WIN_SILL := 0.95
const WIN_H := 1.3
const BAL_OUT := 0.55
const SLAB := 0.16
const DROPS := [0.35, 0.55, 0.25, 0.6, 0.4, 0.3, 0.5, 0.65, 0.2, 0.45]
const POLE := Vector2(0.38, 0.55)
const BENCH := Vector2(15.9, 0.85)
const BIN := Vector2(17.3, 0.45)
const LOW_TOP := 3.5                      # the small block in the middle of the plot
# the bazaar's hours (mine; the user, 2 Dec 2026: «Ponle modo abierto/cerrado al super bazar en horario comercial»):
# the day (0 Monday ... 6 Sunday) and from when to when. Shut, grey shutters come down on the Salvador.
const HOURS := {0: [Vector2(9.5, 14.0), Vector2(17.0, 21.0)], 1: [Vector2(9.5, 14.0), Vector2(17.0, 21.0)],
	2: [Vector2(9.5, 14.0), Vector2(17.0, 21.0)], 3: [Vector2(9.5, 14.0), Vector2(17.0, 21.0)],
	4: [Vector2(9.5, 14.0), Vector2(17.0, 21.0)], 5: [Vector2(9.5, 14.0), Vector2(17.0, 21.0)],
	6: [Vector2(10.0, 14.0)]}

# ---- the building on the Colón
const C_GF := 3.6
const C_F2 := 6.45
const C_EAVE := 9.1
const C_OUT := 0.65                       # its eaves, out
const C_BACK := 2.6                       # its range of tiles, back
const EXTRA := 0.05                       # the round corner begins this much past the chamfer on its longer side (the map's chamfer is lopsided)
const ARC_N := 6
# along the Colón (t from the chamfer's point on it, westwards)
const C_SB := Rect2(1.3, 0.5, 1.9, 2.25)
const C_GREY := [3.5, 4.4, 2.4]
const C_PILS := [[4.6, 5.05], [7.95, 8.4]]
const C_ARCH := [5.05, 7.95, 2.45, 2.95]
const C_HIPER := Rect2(8.75, 0.5, 1.8, 2.25)          # the bazaar's other window, «HIPER BAZAR» faded on its shutter
const C_WIN := Rect2(10.85, 0.5, 1.15, 2.25)
const C_GAR := [12.25, 14.5, 2.5]                     # the brown garage door at the west end, under the balcony
const C_BAYS := [[3.95, false], [7.2, false], [10.45, false], [13.4, true]]
# along the Parto (t from its south end, northwards)
const P_GAR := [0.25, 2.45, 2.4]
const P_WIN := 1.45

const ORANGE := 0xd65a2a
const NAVY := 0x1d2552
const WHITE_AL := 0xeeeeea
const GLASS := 0x27313a
const BLIND := 0xf0eee6
const BLIND_D := 0xd2cfc6
const DARK := 0x15181b
const WOOD_D := 0x4a2e1c
const SOFFIT := 0x4a3424
const GROOVE := 0xb0926c
const POLE_WOOD := 0x6a5644
const CABLE := 0x111214
const METAL := 0x9a9c9e

var openings := 0
var balconies := 0
var fits := false
var colon_fits := false
var out_of := Vector2.ZERO
var feet: Array = []                      # each door's foot over the street under it
var grounds: Array = []
var parts := 0
var top_y := EAVE_Y
var colon_y := 0.0                        # the Colón's street under its building, from this floor
var colon_probe := Vector2.ZERO           # (this frame) 2.5 m out from the middle of the Colón front, and 1.5 m in
var colon_inside := Vector2.ZERO
var _ln := 0.0
var _rng := RandomNumberGenerator.new()
var _cA := Vector2.ZERO
var _cB := Vector2.ZERO
var _cS := Vector2.ZERO
var _cW := Vector2.ZERO
var _cd := Vector2.ZERO                   # along the Colón front, westwards; out of it
var _co := Vector2.ZERO
var _pd := Vector2.ZERO                   # along the Parto front, northwards; out of it
var _po := Vector2.ZERO
var _tc0 := 0.0                           # where the Colón front's straight part begins (t from _cA)
var _tp1 := 0.0                           # where the Parto front's straight part ends (t from _cS)
var _tc := Vector2.ZERO                   # the round corner's ends on the Colón and on the Parto
var _tp := Vector2.ZERO
var _arc_c := Vector2.ZERO
var _arc_r := 0.0
var _arc_a := 0.0                         # its angle at the Parto end, and how far it turns
var _arc_da := 0.0
var _arc: Array = []                      # its points, from the Parto end to the Colón end
var _sw_s := Vector2.ZERO                 # the building's side walls from the fronts' far ends (the plot's next edges)
var _sw_w := Vector2.ZERO
var _w_side := -1                         # the plot's edge of its west side (render: it shows over the yard wall)
var paved := 0.0                          # metres of the Colón building's fronts with a pavement before them
var shop_open := true
var shutters := 0                         # the grey shutters that come down when it shuts
var _shut: Node3D

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"revoco":           # the terracotta render
			m = Tex.mat("painted_plaster_wall", Color(0.9, 0.5, 0.4))
		"arenisca":         # the sandstone of the ground floor, the frames, the bands and the slabs
			m = _glow(Tex.mat("granular_concrete", Color(0.95, 0.8, 0.6)), 0.08)
		"medianera":        # the walls on the neighbours' side and on the yards
			m = Tex.mat("painted_plaster_wall", Color(0.84, 0.81, 0.75))
		"baldosa":          # the Colón building's pavement, of pale tiles as casas.gd lays them
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		"marmol":
			m = _glow(Tex.mat("granular_concrete", Color(0.93, 0.92, 0.9)), 0.12)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var o := Vector2(hd["o"][0], hd["o"][1])
	var u := Vector2(hd["u"][0], hd["u"][1]).normalized()
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(o.x, 0.0, o.y))
	# the plot's pieces: the one with the Salvador front, the one on the Colón, and the rest
	var front := PackedVector2Array()
	var colon := PackedVector2Array()
	var colon_w: Array = []
	var rest: Array = []
	for pc in hd["pieces"]:
		var raw: Array = pc["ring"]
		var q := PackedVector2Array()
		var w: Array = []
		var has_o := false
		var has_c := false
		for i in range(0, raw.size(), 2):
			var p := Vector2(float(raw[i]), float(raw[i + 1]))
			has_o = has_o or p.distance_to(o) < 0.05
			has_c = has_c or p.distance_to(C_W) < 0.1
			w.append(p)
			q.append(_here(p))
		if has_o:
			front = q
		elif has_c:
			colon = q
			colon_w = w
		else:
			rest.append(q)
	if front.is_empty():
		push_warning("salv_bazar: the Salvador front is not on the plot")
		return
	# the front's east end is the plot's corner on the line (the map's len stops 24 cm short of it: house 13's o)
	var east := 0.0
	var west := false
	for p in front:
		if p.length() < 0.05:
			west = true
		if absf(p.y) < 0.1 and p.x > east:
			east = p.x
	_ln = east
	fits = west and _ln > 17.0 and _ln < 19.0
	if not fits:
		_ln = float(hd["len"])
	var lows := 99.0
	var highs := -99.0
	for k in range(9):
		var h := MapData.height(spot(_ln * k / 8.0, 0.45))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02
	transform.origin.y = level
	W.add_child(self)
	_rng.seed = 1111
	# the walls round the pieces
	var skip: Array = []
	for i in range(front.size()):
		var a: Vector2 = front[i]
		var b: Vector2 = front[(i + 1) % front.size()]
		if absf(a.y) < 0.1 and absf(b.y) < 0.1:
			skip.append(i)
	ring_walls(Array(front), -1.5, EAVE_Y, "medianera", skip)
	if not colon.is_empty():
		colon_fits = _colon_setup(colon, colon_w)
	if not colon.is_empty():
		var cskip: Array = []
		for i in range(colon.size()):
			var a: Vector2 = colon_w[i]
			var b: Vector2 = colon_w[(i + 1) % colon.size()]
			if colon_fits and _is_front_point(a) and _is_front_point(b):
				cskip.append(i)
		var others: Array = []
		for i in range(colon.size()):
			if i != _w_side and not cskip.has(i):
				others.append(i)
		ring_walls(Array(colon), colon_y - 1.5, colon_y + C_EAVE, "medianera", cskip + ([_w_side] if _w_side >= 0 else []))
		if _w_side >= 0:
			ring_walls(Array(colon), colon_y - 1.5, colon_y + C_EAVE, "revoco", cskip + others)
	var rest_y: Array = []
	for q: PackedVector2Array in rest:
		var mid := Vector2.ZERO
		for p in q:
			mid += p / q.size()
		var gy := ground(mid.x, mid.y)
		rest_y.append(gy)
		ring_walls(Array(q), gy - 1.5, gy + LOW_TOP, "medianera", [])
	home()
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds.append(ground(x, 0.4))
	_bajo()
	_alto()
	_tejado(front)
	_poste()
	_cables()
	if colon_fits:
		_colon()
		_flat_lid(colon, colon_y + C_EAVE - 0.02)
	elif not colon.is_empty():
		_flat_lid(colon, colon_y + C_EAVE - 0.02)
	for i in range(rest.size()):
		_flat_lid(rest[i], float(rest_y[i]) + LOW_TOP)
	_commit()
	_shut = _node("Cerrado")
	_cierres()
	_commit_to(_shut)
	_shut.visible = false
	# the solids
	_solid_poly(front, EAVE_Y)
	parts = 1
	if not colon.is_empty():
		_solid_poly(colon, colon_y + C_EAVE, colon_y - 2.0)
		parts += 1
	for i in range(rest.size()):
		_solid_poly(rest[i], float(rest_y[i]) + LOW_TOP, float(rest_y[i]) - 2.0)
		parts += 1
	var gp := ground(POLE.x, POLE.y)
	solid(Vector3(POLE.x, gp + 4.0, POLE.y), Vector3(0.26, 8.0, 0.26))
	# the bench and the bin at the east end (props.gd stands them: a car knocks them over like the rest)
	if W.get("extra_props") != null:
		W.extra_props.append(["bench", spot(BENCH.x, BENCH.y), atan2(out.x, out.y), 0])
		W.extra_props.append(["bin", spot(BIN.x, BIN.y), 0.0, 0])

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _gx(x: float) -> float:
	return ground(x, 0.4)

func _is_front_point(p: Vector2) -> bool:
	for c: Vector2 in [C_W, C_A, C_B, C_S]:
		if p.distance_to(c) < 0.1:
			return true
	return false

## the plot's pieces' solids: a prism on each triangle (the front piece has its light well, the Colón one its chamfer)
func _solid_poly(p: PackedVector2Array, top: float, foot := -2.0) -> void:
	var idx := Geometry2D.triangulate_polygon(p)
	for k in range(0, idx.size(), 3):
		_prism([p[idx[k]], p[idx[k + 1]], p[idx[k + 2]]], foot, top)

func _flat_lid(p: PackedVector2Array, y: float) -> void:
	home()
	pieces += 1
	var idx := Geometry2D.triangulate_polygon(p)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = p[idx[k]]
		var b: Vector2 = p[idx[k + 1]]
		var c: Vector2 = p[idx[k + 2]]
		tri(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), 0x8f8a80, Vector3.UP)

# ---------------- the ground floor on the Salvador ----------------
func _bajo() -> void:
	home()
	var g_fl := _gx((FLATS[0] + FLATS[1]) / 2.0)
	var g_bz := _gx((BAZ[0] + BAZ_PIER[0]) / 2.0)
	var holes := [Rect2(FLATS[0], g_fl, FLATS[1] - FLATS[0], FLATS[3] - g_fl), SHOP1,
		Rect2(BAZ[0], g_bz, BAZ[1] - BAZ[0], BAZ[3] - g_bz), LONG]
	masonry(0.0, _ln, -1.5, GF, holes, [], "arenisca", "arenisca")
	for p in PILS:
		_pilastra(float(p[0]), float(p[1]), _gx((float(p[0]) + float(p[1])) / 2.0), ENT)
	# the entablature: architrave, frieze, cornice
	box(0.0, ENT, 0.0, _ln, 0.14, 0.19, "arenisca")
	box(0.0, ENT + 0.14, 0.0, _ln, GF - 0.16 - ENT - 0.14, 0.14, "arenisca")
	box(0.0, GF - 0.16, 0.0, _ln, 0.1, 0.24, "arenisca")
	box(0.0, GF - 0.06, 0.0, _ln, 0.06, 0.3, "arenisca")
	_arco(FLATS[0], FLATS[1], FLATS[2], FLATS[3], "arenisca")
	_arco(BAZ[0], BAZ[1], BAZ[2], BAZ[3], "arenisca")
	_portal(g_fl)
	_bazar(g_bz)
	_escaparate(SHOP1, false)
	_escaparate(LONG, true)
	# the boards: the first window's, and the long one's black plate and orange board
	var b1 := Rect2(SHOP1.position.x, SHOP1.end.y - 0.52, SHOP1.size.x, 0.5)
	box(b1.position.x + 0.006, b1.position.y, -0.18, b1.size.x - 0.012, b1.size.y, 0.08, ORANGE)
	_text("SUPER BAZAR", Vector3(b1.get_center().x, b1.get_center().y, -0.095), 64, NAVY, 0.0046)
	var b2y := LONG.end.y - 0.54
	box(LONG.position.x + 0.006, b2y, -0.18, PLATE_X - LONG.position.x - 0.006, 0.52, 0.08, 0x141414)
	_text("PAPELERÍA", Vector3((LONG.position.x + PLATE_X) / 2.0, b2y + 0.36, -0.095), 64, 0xf2f0ea, 0.0026)
	_text("CALZADOS", Vector3((LONG.position.x + PLATE_X) / 2.0, b2y + 0.16, -0.095), 64, 0xf2f0ea, 0.0026)
	box(PLATE_X, b2y, -0.18, LONG.end.x - PLATE_X - 0.006, 0.52, 0.08, ORANGE)
	_text("SUPER BAZAR", Vector3((PLATE_X + LONG.end.x) / 2.0, b2y + 0.26, -0.095), 64, NAVY, 0.0072)

## a fluted pilaster of sandstone from the street to `top`: its base, its shaft with four flutes, its capital
func _pilastra(x0: float, x1: float, g: float, top: float) -> void:
	var w := x1 - x0
	box(x0 - 0.03, g - 0.3, 0.0, w + 0.06, 0.75, 0.16, "arenisca")
	box(x0, g + 0.45, 0.0, w, top - 0.22 - g - 0.45, 0.12, "arenisca")
	for i in range(4):
		var fx := x0 + w * (i + 0.5) / 4.0 - 0.02
		box(fx, g + 0.6, 0.12, 0.04, top - 0.22 - g - 0.75, 0.006, GROOVE)
	box(x0 - 0.02, top - 0.22, 0.0, w + 0.04, 0.1, 0.15, "arenisca")
	box(x0 - 0.05, top - 0.12, 0.0, w + 0.1, 0.12, 0.19, "arenisca")

## the points of a segmental arch's inside, from x0 to x1
func _arc_pts(x0: float, x1: float, spring: float, crown: float, n := 12) -> PackedVector2Array:
	var a := (x1 - x0) / 2.0
	var f := crown - spring
	var r := (a * a + f * f) / (2.0 * f)
	var cx := (x0 + x1) / 2.0
	var cy := crown - r
	var th := asin(clampf(a / r, -1.0, 1.0))
	var pts := PackedVector2Array()
	for i in range(n + 1):
		var ph := -th + 2.0 * th * i / n
		pts.append(Vector2(cx + r * sin(ph), cy + r * cos(ph)))
	return pts

## a segmental arch let into a square hole (x0..x1, up to crown): the two corners filled, its inside going DEEP back,
## its moulded ring in front and its keystone
func _arco(x0: float, x1: float, spring: float, crown: float, key) -> void:
	var n := 12
	var pts := _arc_pts(x0, x1, spring, crown, n)
	pieces += 1
	var half := n / 2
	for i in range(half):
		tri(Vector3(x0, crown, 0.0), Vector3(pts[i].x, pts[i].y, 0.0), Vector3(pts[i + 1].x, pts[i + 1].y, 0.0), key, Vector3(0, 0, 1))
		var j := n - i
		tri(Vector3(x1, crown, 0.0), Vector3(pts[j].x, pts[j].y, 0.0), Vector3(pts[j - 1].x, pts[j - 1].y, 0.0), key, Vector3(0, 0, 1))
	var ha := (x1 - x0) / 2.0
	var rise := crown - spring
	var mid := Vector2((x0 + x1) / 2.0, crown - (ha * ha + rise * rise) / (2.0 * rise))     # its centre
	for i in range(n):
		var p0 := pts[i]
		var p1 := pts[i + 1]
		var nn := (mid - (p0 + p1) / 2.0).normalized()
		quad(Vector3(p0.x, p0.y, -DEEP), Vector3(p0.x, p0.y, 0.0), Vector3(p1.x, p1.y, 0.0), Vector3(p1.x, p1.y, -DEEP), key, Vector3(nn.x, nn.y, 0.0))
	# the ring: a band 0.16 wide over the inside, 4 cm proud, and the keystone
	for i in range(n):
		var p0 := pts[i]
		var p1 := pts[i + 1]
		var c0 := (p0 - mid).normalized()
		var c1 := (p1 - mid).normalized()
		var z := 0.04
		quad(Vector3(p0.x, p0.y, z), Vector3(p0.x + c0.x * 0.16, p0.y + c0.y * 0.16, z), Vector3(p1.x + c1.x * 0.16, p1.y + c1.y * 0.16, z), Vector3(p1.x, p1.y, z), key, Vector3(0, 0, 1))
		quad(Vector3(p0.x, p0.y, 0.0), Vector3(p0.x, p0.y, z), Vector3(p1.x, p1.y, z), Vector3(p1.x, p1.y, 0.0), key, Vector3(-c0.x, -c0.y, 0.0))
		quad(Vector3(p0.x + c0.x * 0.16, p0.y + c0.y * 0.16, z), Vector3(p0.x + c0.x * 0.16, p0.y + c0.y * 0.16, 0.0), Vector3(p1.x + c1.x * 0.16, p1.y + c1.y * 0.16, 0.0), Vector3(p1.x + c1.x * 0.16, p1.y + c1.y * 0.16, z), key, Vector3(c0.x, c0.y, 0.0))
	var cx := (x0 + x1) / 2.0
	box(cx - 0.13, crown - 0.04, 0.0, 0.26, 0.3, 0.08, key)
	box(cx - 0.08, crown + 0.04, 0.08, 0.16, 0.18, 0.012, GROOVE)

## the flats' hall: lined in marble, its floor, the wooden door at its back, the letterboxes, the two iron gates open
## against its sides
func _portal(g: float) -> void:
	var x0: float = FLATS[0]
	var x1: float = FLATS[1]
	var top := 3.0
	var f := g + 0.04
	box(x0, g - 0.1, -VEST, x1 - x0, 0.14, VEST + 0.04, "marmol")              # its floor and the step
	box(x0, f, -VEST, 0.03, top - f, VEST - 0.01, "marmol")
	box(x1 - 0.03, f, -VEST, 0.03, top - f, VEST - 0.01, "marmol")
	box(x0, top, -VEST, x1 - x0, 0.02, VEST - DEEP + 0.01, 0xe8e4dc)              # its ceiling, behind the arch
	box(x0 + 0.03, f, -VEST - 0.02, x1 - x0 - 0.06, top - f, 0.02, "marmol")      # its back wall
	var dw := 1.1
	var dx := (x0 + x1) / 2.0 - dw / 2.0
	box(dx - 0.08, f, -VEST, dw + 0.16, 2.43, 0.03, 0xc8c0b0)
	box(dx, f + 0.005, -VEST + 0.01, dw, 2.345, 0.04, WOOD_D)
	box(dx + 0.12, f + 1.2, -VEST + 0.05, dw - 0.24, 0.95, 0.01, GLASS)
	for k in range(3):
		box(dx + 0.12, f + 1.2 + k * 0.32, -VEST + 0.06, dw - 0.24, 0.025, 0.01, 0x3a2416)
	box(dx + dw - 0.16, f + 1.05, -VEST + 0.05, 0.03, 0.12, 0.04, 0xc8b070)
	# the letterboxes on the east side, facing in
	box(x1 - 0.07, f + 1.15, -0.95, 0.04, 0.62, 0.72, METAL)
	for r in range(3):
		for c in range(4):
			box(x1 - 0.075, f + 1.2 + r * 0.2, -0.93 + c * 0.175, 0.005, 0.14, 0.15, 0x7a7c7e)
	# the gates: two leaves of iron bars, folded flat against the hall's sides
	for side in [[x0 + 0.035, 1.0], [x1 - 0.065, -1.0]]:
		var gx: float = side[0]
		var zl := -0.08
		var zr := -1.06
		box(gx, f + 0.05, zr, 0.03, 0.04, zl - zr, IRON)
		box(gx, f + 1.9, zr, 0.03, 0.04, zl - zr, IRON)
		box(gx, f + 2.15, zr, 0.03, 0.04, zl - zr, IRON)
		var z := zr
		while z <= zl + 0.001:
			box(gx + 0.005, f + 0.05, z - 0.008, 0.02, 2.14, 0.016, IRON)
			z += 0.12
		for k in range(8):                    # the curls in the band at the top
			var zc := zr + 0.06 + k * 0.12
			box(gx + 0.005, f + 1.98, zc, 0.02, 0.12, 0.04, IRON)
	feet.append(f - _gx((x0 + x1) / 2.0))
	openings += 1

## the bazaar's arch: the door open on the goods, the fluted pier, the little window, the fanlight
func _bazar(g: float) -> void:
	var x0: float = BAZ[0]
	var x1: float = BAZ[1]
	var px0: float = BAZ_PIER[0]
	var px1: float = BAZ_PIER[1]
	var sp: float = BAZ[2]
	var z := BAZ_SET
	var back := -1.6
	# the shop inside the door: its floor, walls, ceiling, shelves and goods
	box(x0 + 0.02, g - 0.1, back, px0 - x0 - 0.04, 0.12, -back + 0.02, "marmol")
	box(x0, g, back - 0.02, px0 - x0, sp - g, 0.02, 0x6a5e50)
	box(x0, g, back, 0.02, sp - g, -back - DEEP, 0x7a6e60)
	box(px0 - 0.02, g, back, 0.02, sp - g, -back + z - 0.05, 0x7a6e60)
	box(x0, sp, back, px0 - x0, 0.02, -back + z, 0x5a5048)
	for k in range(4):
		var sy := g + 0.35 + k * 0.5
		box(x0 + 0.05, sy, back, px0 - x0 - 0.1, 0.025, 0.4, 0x9a8a72)
		var x := x0 + 0.1
		while x < px0 - 0.2:
			var w := _rng.randf_range(0.1, 0.24)
			var h := _rng.randf_range(0.12, 0.36)
			box(x, sy + 0.025, back + 0.05, w, h, _rng.randf_range(0.15, 0.3), _goods())
			x += w + _rng.randf_range(0.02, 0.08)
	for k in range(5):                         # boxes stacked on the floor by the door, bags hanging on the side
		box(x0 + 0.15 + k * 0.28, g + 0.02, -0.9 + 0.1 * float(k % 2), 0.26, 0.2 + 0.1 * float(k % 3), 0.32, [0xb89868, 0xe0d8c0, 0x6a8aa8][k % 3])
	for k in range(4):
		box(x0 + 0.03, g + 1.2 + 0.25 * float(k % 2), -1.4 + k * 0.28, 0.03, 0.4, 0.22, _goods())
	# the door's frame of white aluminium, wide open
	box(x0, g, z - 0.04, 0.05, sp - g, 0.05, WHITE_AL)
	box(px0 - 0.05, g, z - 0.04, 0.05, sp - g, 0.05, WHITE_AL)
	box(x0 + 0.03, g - 0.01, z - 0.06, px0 - x0 - 0.06, 0.04, 0.1, 0x9a9690)          # its sill
	feet.append(g - _gx((x0 + px0) / 2.0))
	openings += 1
	# the pier between the door and the little window: sandstone, fluted
	box(px0, g, z, px1 - px0, sp - g, -z, "arenisca")
	for i in range(3):
		box(px0 + (px1 - px0) * (i + 0.5) / 3.0 - 0.015, g + 0.2, 0.0, 0.03, sp - g - 0.4, 0.006, GROOVE)
	# the little window: a sandstone stall, the glass, the goods in it
	box(px1, g - 0.1, z, x1 - px1, 0.6, -z, "arenisca")
	var wr := Rect2(px1, g + 0.5, x1 - px1, sp - g - 0.5)
	box(wr.position.x, wr.position.y, z - 0.04, wr.size.x, wr.size.y, 0.02, GLASS)
	_genero(wr, z - 0.02)
	for q in [[wr.position.x, wr.position.y, 0.05, wr.size.y], [wr.end.x - 0.05, wr.position.y, 0.05, wr.size.y], [wr.position.x, wr.position.y, wr.size.x, 0.05]]:
		box(q[0], q[1], z + 0.02, q[2], q[3], 0.05, WHITE_AL)
	openings += 1
	# the fanlight in the arch, over a white transom
	box(x0, sp, z, x1 - x0, 0.07, 0.07, WHITE_AL)
	var pts := _arc_pts(x0, x1, sp, BAZ[3], 12)
	var fan := PackedVector2Array()
	for p in pts:
		fan.append(p)
	slab(fan, z + 0.01, 0.0, GLASS)
	for k in range(1, 4):                      # its bars
		var bx := lerpf(x0, x1, k / 4.0)
		box(bx - 0.02, sp + 0.07, z + 0.01, 0.04, BAZ[3] - sp - 0.1, 0.04, WHITE_AL)

## colourful goods
func _goods() -> int:
	return [0xc83a3a, 0x3a6ac8, 0xe8c83a, 0x3aa85a, 0xe88a3a, 0xa85ac8, 0xf0ece0, 0x5ac8c8, 0xd86a9a][_rng.randi_range(0, 8)]

## goods standing in a window, just in front of its glass (at z): shelves of things, flowers, toys
func _genero(r: Rect2, z: float) -> void:
	var y := r.position.y + 0.06
	while y < r.end.y - 0.3:
		box(r.position.x + 0.06, y, z, r.size.x - 0.12, 0.02, 0.06, 0xe8e4da)
		var x := r.position.x + 0.1
		while x < r.end.x - 0.16:
			var w := _rng.randf_range(0.06, 0.2)
			var h := _rng.randf_range(0.08, 0.3)
			if _rng.randf() < 0.3:              # a pot of plastic flowers
				box(x, y + 0.02, z + 0.005, 0.1, 0.09, 0.05, 0xb0603a)
				ball(Vector3(x + 0.05, y + 0.2, z + 0.03), 0.09, [0x3a8a3a, 0x5aa84a, 0xd8486a, 0xe8d84a][_rng.randi_range(0, 3)], 1.0, 8, 5)
				w = 0.14
			else:
				box(x, y + 0.02, z + 0.005, w, h, 0.045, _goods())
			x += w + _rng.randf_range(0.03, 0.1)
		y += _rng.randf_range(0.42, 0.55)

## a shop window between pilasters: its glass, the goods before it, white aluminium frames, the board's place left at
## its top (the board is drawn apart)
func _escaparate(r: Rect2, long: bool) -> void:
	var a := r.position
	var b := r.end
	var top := b.y - 0.52
	var z := -0.3
	box(a.x, a.y, z - 0.02, r.size.x, top - a.y, 0.02, GLASS)
	box(a.x, top, z - 0.02, r.size.x, b.y - top, 0.02, 0x222222)
	var g := Rect2(a.x + 0.06, a.y + 0.06, r.size.x - 0.12, top - a.y - 0.12)
	if long:
		_genero(g, z)
		var x := g.position.x + 0.15                     # green plants along the stall
		while x < g.end.x - 0.2:
			ball(Vector3(x, g.position.y + 0.18, z + 0.06), 0.16 + 0.05 * float(int(x * 3.0) % 2), [0x3a7a3a, 0x4a8a3a, 0x5a9a4a][int(x * 7.0) % 3], 1.0, 8, 5)
			x += 0.5
	else:
		var x := g.position.x + 0.05                     # white drapes hanging, flowers below
		while x < g.end.x - 0.15:
			box(x, g.position.y + 0.5, z + 0.005, 0.24, g.size.y - 0.5, 0.03, 0xe8e2d4 if int(x * 10.0) % 2 == 0 else 0xdcd4c2)
			x += 0.26
		_genero(Rect2(g.position.x, g.position.y, g.size.x, 0.45), z + 0.04)
	var panes := maxi(1, int(round(r.size.x / 1.7)))
	var pw := r.size.x / panes
	for q in [[a.x, a.y, 0.06, r.size.y], [b.x - 0.06, a.y, 0.06, r.size.y], [a.x, a.y, r.size.x, 0.06], [a.x, top - 0.06, r.size.x, 0.06]]:
		box(q[0], q[1], z + 0.08, q[2], q[3], 0.06, WHITE_AL)
	for i in range(1, panes):
		box(a.x + i * pw - 0.03, a.y + 0.06, z + 0.08, 0.06, top - a.y - 0.12, 0.06, WHITE_AL)
	openings += 1

# ---------------- open and shut ----------------
## The bazaar's hours (HOURS). Always open in Modo Golismeo.
func open_at(day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	var d := posmod(day, 7)
	if not HOURS.has(d):
		return false
	for h: Vector2 in HOURS[d]:
		if hour >= h.x and hour < h.y:
			return true
	return false

func set_open(on: bool) -> void:
	shop_open = on
	if _shut != null:
		_shut.visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var o: bool = open_at(int(game.weekday), float(game.clock))
		if o != shop_open:
			set_open(o)

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

## shut: grey shutters down on the bazaar's door, its little window and its two shop windows (under their boards)
func _cierres() -> void:
	home()
	var g := _gx((BAZ[0] + BAZ_PIER[0]) / 2.0)
	var sp: float = BAZ[2]
	_cierre(BAZ[0], BAZ_PIER[0], g, sp, -0.1)                 # (in front of the flowers in the little window)
	_cierre(BAZ_PIER[1], BAZ[1], g + 0.5, sp, -0.1)
	for r: Rect2 in [SHOP1, LONG]:                            # (in front of the plants on the long window's stall)
		_cierre(r.position.x, r.end.x, r.position.y, r.end.y - 0.52, -0.015)

## a grey roller shutter from y0 to y1 between x0 and x1, at z: its slats and its box at the top
func _cierre(x0: float, x1: float, y0: float, y1: float, z: float) -> void:
	var a := x0 + 0.003
	var w := x1 - x0 - 0.006
	box(a, y0, z, w, y1 - y0 - 0.2, 0.02, 0x8a8c8e)
	var y := y0 + 0.08
	while y < y1 - 0.25:
		box(a, y, z + 0.02, w, 0.01, 0.006, 0x6e7072)
		y += 0.08
	box(a, y1 - 0.2, z, w, 0.197, 0.06, 0x7a7c7e)
	shutters += 1

# ---------------- the floors above, on the Salvador ----------------
func _alto() -> void:
	home()
	var holes: Array = []
	for f: float in [GF, F2]:
		for bay in BAYS:
			holes.append(_bay_rect(float(bay[0]), f, bool(bay[1])))
	masonry(0.0, _ln, GF, EAVE_Y, holes, [], "revoco", "revoco")
	box(0.0, F2 - 0.12, 0.0, _ln, 0.16, 0.05, "arenisca")                    # the string course
	var k := 0
	for f: float in [GF, F2]:
		for bay in BAYS:
			_bay(float(bay[0]), f, bool(bay[1]), k)
			k += 1
	# the cornice
	box(0.0, EAVE_Y - 0.35, 0.0, _ln, 0.1, 0.08, "arenisca")
	box(0.0, EAVE_Y - 0.25, 0.0, _ln, 0.12, 0.18, "arenisca")
	box(0.0, EAVE_Y - 0.13, 0.0, _ln, 0.13, 0.32, "arenisca")
	# the white box on the front
	box(5.32, 4.1, 0.0, 0.3, 0.44, 0.13, 0xe6e4de)
	box(5.36, 4.16, 0.13, 0.22, 0.02, 0.005, 0xb8b6b0)

func _bay_rect(cx: float, f: float, bal: bool) -> Rect2:
	if bal:
		return Rect2(cx - BAL_W / 2.0, f + SLAB, BAL_W, BAL_H)
	return Rect2(cx - WIN_W / 2.0, f + WIN_SILL, WIN_W, WIN_H)

## one bay of a floor: its stone frame, its aluminium and its blind, and the balcony
func _bay(cx: float, f: float, bal: bool, k: int, first := GF) -> void:
	var r := _bay_rect(cx, f, bal)
	_marco(r, not bal)
	_carpinteria(r, bal, float(DROPS[k % DROPS.size()]))
	if bal:
		_balcon(cx, f, BAL_W + 0.9, f > first + 0.1)

## a frame of sandstone with its ears at the top, a lintel with its cap; a window's sill on two corbels
func _marco(r: Rect2, sill: bool) -> void:
	var a := r.position
	var b := r.end
	box(a.x - 0.12, a.y, 0.0, 0.12, r.size.y, 0.04, "arenisca")
	box(b.x, a.y, 0.0, 0.12, r.size.y, 0.04, "arenisca")
	box(a.x - 0.2, b.y, 0.0, r.size.x + 0.4, 0.15, 0.05, "arenisca")
	box(a.x - 0.24, b.y + 0.15, 0.0, r.size.x + 0.48, 0.05, 0.08, "arenisca")
	box(a.x - 0.2, b.y - 0.1, 0.0, 0.08, 0.1, 0.05, "arenisca")
	box(b.x + 0.12, b.y - 0.1, 0.0, 0.08, 0.1, 0.05, "arenisca")
	if sill:
		box(a.x - 0.18, a.y - 0.08, 0.0, r.size.x + 0.36, 0.08, 0.1, "arenisca")
		box(a.x - 0.1, a.y - 0.24, 0.0, 0.1, 0.16, 0.08, "arenisca")
		box(b.x, a.y - 0.24, 0.0, 0.1, 0.16, 0.08, "arenisca")

## white aluminium with dark glass, the roller blind down part of the way and its box at the top
func _carpinteria(r: Rect2, door: bool, drop: float) -> void:
	var a := r.position
	var b := r.end
	box(a.x, a.y, -DEEP + 0.02, r.size.x, r.size.y, 0.02, GLASS)
	var top := b.y - 0.18
	box(a.x, top, -0.22, r.size.x, 0.18, 0.06, BLIND_D)
	var d := (top - a.y) * drop
	box(a.x + 0.04, top - d, -0.2, r.size.x - 0.08, d, 0.015, BLIND)
	var y := top - d + 0.05
	while y < top - 0.02:
		box(a.x + 0.04, y, -0.185, r.size.x - 0.08, 0.008, 0.006, BLIND_D)
		y += 0.06
	for q in [[a.x, a.y, 0.05, top - a.y], [b.x - 0.05, a.y, 0.05, top - a.y], [(a.x + b.x) / 2.0 - 0.025, a.y, 0.05, top - a.y], [a.x, a.y, r.size.x, 0.05]]:
		box(q[0], q[1], -0.27, q[2], q[3], 0.05, WHITE_AL)
	if door:
		box(a.x + 0.05, a.y + 0.95, -0.26, r.size.x - 0.1, 0.04, 0.03, WHITE_AL)
	openings += 1

## a balcony: a slab of sandstone (moulded under it, but on the first floor, which stands on the entablature) and a
## railing of black iron bars between a foot rail, a band near the top and the handrail, returning to the wall
func _balcon(cx: float, f: float, w: float, mould: bool) -> void:
	var x0 := cx - w / 2.0
	var x1 := cx + w / 2.0
	box(x0, f, 0.0, w, SLAB, BAL_OUT, "arenisca")
	if mould:
		box(x0 + 0.06, f - 0.1, 0.0, w - 0.12, 0.1, BAL_OUT - 0.08, "arenisca")
		box(x0 + 0.12, f - 0.17, 0.0, w - 0.24, 0.07, BAL_OUT - 0.16, "arenisca")
	var y0 := f + SLAB
	var zf := BAL_OUT - 0.06
	for ry: float in [0.06, 0.8, 0.98]:
		box(x0 + 0.03, y0 + ry, zf - 0.02, w - 0.06, 0.04, 0.04, IRON)
		box(x0 + 0.03, y0 + ry, 0.0, 0.04, 0.04, zf - 0.02, IRON)
		box(x1 - 0.07, y0 + ry, 0.0, 0.04, 0.04, zf - 0.02, IRON)
	var n := int((w - 0.06) / 0.1)
	for i in range(n + 1):
		var x := x0 + 0.05 + (w - 0.1) * i / n
		box(x - 0.008, y0, zf - 0.008, 0.016, 1.0, 0.016, IRON)
	for side: float in [x0 + 0.042, x1 - 0.058]:
		var z := 0.08
		while z < zf - 0.05:
			box(side, y0, z, 0.016, 1.0, 0.016, IRON)
			z += 0.1
	for i in range(n):                          # the little rings in the band
		var x := x0 + 0.05 + (w - 0.1) * (i + 0.5) / n
		box(x - 0.03, y0 + 0.86, zf - 0.006, 0.06, 0.012, 0.012, IRON)
	balconies += 1

# ---------------- the roof on the Salvador ----------------
func _tejado(front: PackedVector2Array) -> void:
	_flat_lid(front, EAVE_Y - 0.02)
	home()
	var y0 := EAVE_Y + 0.02
	var ze := 0.36
	var zb := -RANGE
	var yb := y0 + PITCH * (ze - zb)
	top_y = yb
	roof([Vector3(0.02, y0, ze), Vector3(_ln - 0.02, y0, ze), Vector3(_ln - 0.02, yb, zb), Vector3(0.02, yb, zb)])
	ridge(Vector3(0.02, yb, zb), Vector3(_ln - 0.02, yb, zb))
	var x := 0.05
	while x < _ln - 0.12:
		box(x, y0 - 0.05, ze - 0.06, 0.16, 0.09, 0.09, 0x9a5e44)
		x += 0.2
	box(0.0, EAVE_Y - 0.02, zb - 0.05, _ln, yb - EAVE_Y + 0.02, 0.05, "medianera")
	for e in [[0.03, -1.0], [_ln - 0.03, 1.0]]:
		var ex: float = e[0]
		quad(Vector3(ex, EAVE_Y - 0.02, 0.0), Vector3(ex, EAVE_Y - 0.02, zb), Vector3(ex, yb, zb), Vector3(ex, y0 + PITCH * ze, 0.0), "medianera", Vector3(float(e[1]), 0, 0))

# ---------------- the pole and the cables ----------------
## the wooden telegraph pole at the west end, its box, its cross-arm and its cables
func _poste() -> void:
	home()
	var g := ground(POLE.x, POLE.y)
	var top := g + 8.2
	drum(Vector3(POLE.x, g - 0.2, POLE.y), 0.12, 0.085, 8.4, POLE_WOOD, 10)
	box(POLE.x - 0.13, g + 2.7, POLE.y + 0.1, 0.26, 0.36, 0.14, 0xb8bab4)
	bar(Vector3(POLE.x - 0.5, top - 0.3, POLE.y), Vector3(POLE.x + 0.5, top - 0.3, POLE.y), 0.08, 0.08, POLE_WOOD)
	for ex: float in [-0.42, 0.0, 0.42]:
		drum(Vector3(POLE.x + ex, top - 0.26, POLE.y), 0.03, 0.03, 0.1, 0xe8e6e0, 6)
	var ends := [Vector3(2.2, 7.3, 0.02), Vector3(4.2, GF + 0.1, 0.05), Vector3(6.2, GF + 0.1, 0.05), Vector3(-5.0, 7.0, 0.5), Vector3(-0.5, 7.6, 6.5), Vector3(9.0, 7.9, 0.3)]
	for i in range(ends.size()):
		var a := Vector3(POLE.x + [-0.42, 0.0, 0.42][i % 3], top - 0.2, POLE.y)
		var b: Vector3 = ends[i]
		var m := (a + b) / 2.0 - Vector3(0, 0.25, 0)
		bar(a, m, 0.014, 0.014, CABLE)
		bar(m, b, 0.014, 0.014, CABLE)
	bar(Vector3(POLE.x, g + 3.06, POLE.y + 0.16), Vector3(POLE.x, top - 0.2, POLE.y + 0.1), 0.03, 0.03, CABLE)

## the bundle of cables along the front over the entablature, to the white box
func _cables() -> void:
	home()
	for k in range(3):
		var y := GF + 0.03 + k * 0.035                       # (low, just over the entablature: under the balconies' doors)
		bar(Vector3(0.0, y, 0.03 + k * 0.01), Vector3(10.0, y + 0.01, 0.03 + k * 0.01), 0.014, 0.014, CABLE)
	bar(Vector3(5.47, 4.1, 0.06), Vector3(5.47, GF + 0.08, 0.05), 0.016, 0.016, CABLE)

# ---------------- the building on the Calle de Colón ----------------
## its fronts from the plot: the chamfer becomes a round corner, tangent to both fronts EXTRA further along them
func _colon_setup(colon: PackedVector2Array, colon_w: Array) -> bool:
	var found := {}
	for i in range(colon_w.size()):
		var p: Vector2 = colon_w[i]
		for nm in ["W", "A", "B", "S"]:
			var c: Vector2 = {"W": C_W, "A": C_A, "B": C_B, "S": C_S}[nm]
			if p.distance_to(c) < 0.1:
				found[nm] = colon[i]
	if found.size() != 4:
		push_warning("salv_bazar: the Colón building's corners are not on the plot")
		return false
	_cA = found["A"]
	_cB = found["B"]
	_cS = found["S"]
	_cW = found["W"]
	_cd = (_cW - _cA).normalized()
	_co = Vector2(-_cd.y, _cd.x)
	_pd = (_cB - _cS).normalized()
	_po = Vector2(-_pd.y, _pd.x)
	var mid := Vector2.ZERO
	for p in colon:
		mid += p / colon.size()
	if (_cA - mid).dot(_co) <= 0.0 or (_cB - mid).dot(_po) <= 0.0:
		push_warning("salv_bazar: the Colón building's fronts face the wrong way")
		return false
	# where the two fronts' lines meet, and the round corner tangent to both
	var den := _cd.cross(_pd)
	if absf(den) < 0.1:
		return false
	var s := (_cB - _cA).cross(_pd) / den
	var x := _cA + _cd * s
	var l1 := _cA.distance_to(x)
	var l2 := _cB.distance_to(x)
	var lt := maxf(l1, l2) + EXTRA
	_tc = x + _cd * lt
	_tp = x - _pd * lt
	var alpha := acos(clampf(_cd.dot(-_pd), -1.0, 1.0))
	_arc_r = lt * tan(alpha / 2.0)
	_arc_c = _tc - _co * _arc_r
	var cp := _tp - _po * _arc_r
	if cp.distance_to(_arc_c) > 0.05:
		push_warning("salv_bazar: the round corner does not close")
		return false
	_arc_a = (_tp - _arc_c).angle()
	_arc_da = wrapf((_tc - _arc_c).angle() - _arc_a, -PI, PI)
	_arc.clear()
	for i in range(ARC_N + 1):
		_arc.append(_ap(float(i) / ARC_N, _arc_r))
	_tc0 = _cA.distance_to(_tc)
	for i in range(colon_w.size()):              # the side walls from the far ends, and the west one's edge
		var w: Vector2 = colon_w[i]
		if w.distance_to(C_S) < 0.1 or w.distance_to(C_W) < 0.1:
			for j in [(i - 1 + colon.size()) % colon.size(), (i + 1) % colon.size()]:
				if not _is_front_point(colon_w[j]):
					var sw: Vector2 = (colon[j] - colon[i]).normalized()
					if w.distance_to(C_S) < 0.1:
						_sw_s = sw
					else:
						_sw_w = sw
						_w_side = i if j == (i + 1) % colon.size() else j
	_tp1 = _cS.distance_to(_tp)
	var lc := _cA.distance_to(_cW)
	# its street: the middle of its heights along the Colón
	var lows := 99.0
	var highs := -99.0
	for k in range(7):
		var p := _tc + _cd * (lc - _tc0) * k / 6.0 + _co * 0.45
		var h := MapData.height(spot(p.x, p.y))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	colon_y = (lows + highs) / 2.0 + 0.02 - level
	var m := _tc + _cd * (lc - _tc0) / 2.0
	colon_probe = m + _co * 2.5
	colon_inside = m - _co * 1.5
	return _tc0 > 0.0 and _tc0 < 2.5 and _tp1 > 2.6

## a point of the round corner, u from its Parto end (0) to its Colón end (1), at radius r
func _ap(u: float, r: float) -> Vector2:
	var a := _arc_a + _arc_da * u
	return _arc_c + Vector2(cos(a), sin(a)) * r

## how high the street is under a spot `along` a front from a to b, from the Colón building's floor
func _fg(a: Vector2, b: Vector2, along: float) -> float:
	var d := (b - a).normalized()
	var p := a + d * along + Vector2(-d.y, d.x) * 0.4
	return ground(p.x, p.y) - colon_y

func _colon() -> void:
	var lc := _cA.distance_to(_cW)
	var len_c := lc - _tc0
	# --- the Colón's straight front
	face(_tc, _cW, colon_y)
	var t0 := _tc0
	var g_sb := _fg(_tc, _cW, C_SB.get_center().x - t0)
	var g_grey := _fg(_tc, _cW, (C_GREY[0] + C_GREY[1]) / 2.0 - t0)
	var g_arch := _fg(_tc, _cW, (C_ARCH[0] + C_ARCH[1]) / 2.0 - t0)
	var sb := Rect2(C_SB.position.x - t0, C_SB.position.y, C_SB.size.x, C_SB.size.y)
	var grey := Rect2(float(C_GREY[0]) - t0, g_grey, float(C_GREY[1]) - float(C_GREY[0]), float(C_GREY[2]) - g_grey)
	var arch := Rect2(float(C_ARCH[0]) - t0, g_arch, float(C_ARCH[1]) - float(C_ARCH[0]), float(C_ARCH[3]) - g_arch)
	var hiper := Rect2(C_HIPER.position.x - t0, C_HIPER.position.y, C_HIPER.size.x, C_HIPER.size.y)
	var win := Rect2(C_WIN.position.x - t0, C_WIN.position.y, C_WIN.size.x, C_WIN.size.y)
	var g_cg := _fg(_tc, _cW, (float(C_GAR[0]) + float(C_GAR[1])) / 2.0 - t0)
	var cgar := Rect2(float(C_GAR[0]) - t0, g_cg, float(C_GAR[1]) - float(C_GAR[0]), float(C_GAR[2]) - g_cg)
	masonry(0.0, len_c, -1.5, C_GF, [sb, grey, arch, hiper, win, cgar], [], "revoco", "revoco")
	_persiana_gris(sb, "SUPER BAZAR")
	_persiana_gris(hiper, "HIPER BAZAR")
	_puerta_gris(grey)
	_ventana_baja(win)
	_cochera(cgar, 0x7a5236, 0x5e3e28)
	for p in C_PILS:
		var x0 := float(p[0]) - t0
		var x1 := float(p[1]) - t0
		_pilastra(x0, x1, _fg(_tc, _cW, (x0 + x1) / 2.0), C_GF - 0.18)
	_arco(arch.position.x, arch.end.x, float(C_ARCH[2]), float(C_ARCH[3]), "arenisca")
	_puerta_cristal(arch, float(C_ARCH[2]), float(C_ARCH[3]))
	var holes: Array = []
	for f: float in [C_GF, C_F2]:
		for bay in C_BAYS:
			holes.append(_bay_rect(float(bay[0]) - t0, f, bool(bay[1])))
	masonry(0.0, len_c, C_GF, C_EAVE, holes, [], "revoco", "revoco")
	var k := 3
	for f: float in [C_GF, C_F2]:
		for bay in C_BAYS:
			_bay(float(bay[0]) - t0, f, bool(bay[1]), k, C_GF)
			k += 1
	# --- the Parto's straight front
	face(_cS, _tp, colon_y)
	var g_gar := _fg(_cS, _tp, (P_GAR[0] + P_GAR[1]) / 2.0)
	var gar := Rect2(float(P_GAR[0]), g_gar, float(P_GAR[1]) - float(P_GAR[0]), float(P_GAR[2]) - g_gar)
	masonry(0.0, _tp1, -1.5, C_GF, [gar], [], "revoco", "revoco")
	_cochera(gar, 0xeeeeea, 0xc8c8c4)
	var ph: Array = []
	for f: float in [C_GF, C_F2]:
		ph.append(_bay_rect(P_WIN, f, false))
	masonry(0.0, _tp1, C_GF, C_EAVE, ph, [], "revoco", "revoco")
	for f: float in [C_GF, C_F2]:
		_bay(P_WIN, f, false, k)
		k += 1
	# --- the round corner: its walls in chords (a door in the middle below; two balcony doors on each floor above)
	_esquina(k)
	# --- the bands, the balconies round the corner, the eaves
	_bandas()
	for f: float in [C_GF, C_F2]:
		_balcon_redondo(f, f > C_GF + 0.1)
	_alero()
	_acera_colon()

## the corner's walls: below, chords 0-1, 1-2, the door's 2-4, 4-5, 5-6; above, the doors' 0-2 and 4-6 and 2-3, 3-4
func _esquina(k0: int) -> void:
	var k := k0
	for c in [[0, 1], [1, 2], [2, 4], [4, 5], [5, 6]]:
		var a: Vector2 = _arc[c[0]]
		var b: Vector2 = _arc[c[1]]
		var ch := face(a, b, colon_y)
		if int(c[1]) - int(c[0]) == 2:
			var g := _fg(a, b, ch / 2.0)
			var d := Rect2(ch / 2.0 - 0.42, g + 0.04, 0.84, 2.32 - g)
			masonry(0.0, ch, -1.5, C_GF, [d], [], "revoco", "revoco")
			_puerta_esquina(d)
			feet.append(d.position.y - g)
		else:
			masonry(0.0, ch, -1.5, C_GF, [], [], "revoco", "revoco")
	for c in [[0, 2], [2, 3], [3, 4], [4, 6]]:
		var a: Vector2 = _arc[c[0]]
		var b: Vector2 = _arc[c[1]]
		var ch := face(a, b, colon_y)
		if int(c[1]) - int(c[0]) == 2:
			var holes: Array = []
			for f: float in [C_GF, C_F2]:
				holes.append(Rect2(ch / 2.0 - 0.39, f + SLAB, 0.78, BAL_H))
			masonry(0.0, ch, C_GF, C_EAVE, holes, [], "revoco", "revoco")
			for r: Rect2 in holes:
				_marco(r, false)
				_carpinteria(r, true, float(DROPS[k % DROPS.size()]))
				k += 1
		else:
			masonry(0.0, ch, C_GF, C_EAVE, [], [], "revoco", "revoco")

## the line of the Colón building's fronts, from the Parto's south end round the corner to the Colón's west end
func _linea(n_arc: int) -> Array:
	var pts: Array = [_cS]
	for i in range(n_arc + 1):
		pts.append(_ap(float(i) / n_arc, _arc_r))
	pts.append(_cW)
	return pts

## the bands of sandstone over the ground floor and under the second floor, all along the fronts
func _bandas() -> void:
	var line := _linea(12)
	for i in range(line.size() - 1):
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		var l := face(a, b, colon_y)
		box(-0.01, C_GF - 0.18, 0.0, l + 0.02, 0.18, 0.12, "arenisca")
		box(-0.01, C_F2 - 0.12, 0.0, l + 0.02, 0.16, 0.05, "arenisca")
	home()

## a balcony round the corner: its slab on the arc (moulded under it on the second floor) and its railing
func _balcon_redondo(f: float, mould: bool) -> void:
	home()
	var n := 12
	var y0 := colon_y + f
	var y1 := y0 + SLAB + 0.004             # (4 mm over the balcony doors' sills: the slab runs into the wall's chords)
	var r_in := _arc_r - 0.1
	var r_out := _arc_r + BAL_OUT + 0.05
	_ring_slab(r_in, r_out, y0, y1, n, "arenisca")
	if mould:
		_ring_slab(r_in, r_out - 0.08, y0 - 0.1, y0, n, "arenisca")
		_ring_slab(r_in, r_out - 0.16, y0 - 0.17, y0 - 0.1, n, "arenisca")
	var rr := r_out - 0.06
	for ry: float in [0.06, 0.8, 0.98]:
		for i in range(n):
			var p0 := _ap(float(i) / n, rr)
			var p1 := _ap(float(i + 1) / n, rr)
			bar(Vector3(p0.x, y1 + ry + 0.02, p0.y), Vector3(p1.x, y1 + ry + 0.02, p1.y), 0.04, 0.04, IRON)
		for u: float in [0.0, 1.0]:
			var p0 := _ap(u, rr)
			var p1 := _ap(u, _arc_r + 0.02)
			bar(Vector3(p0.x, y1 + ry + 0.02, p0.y), Vector3(p1.x, y1 + ry + 0.02, p1.y), 0.04, 0.04, IRON)
	var lb := rr * absf(_arc_da)
	var nb := int(lb / 0.1)
	for i in range(nb + 1):
		var p := _ap(float(i) / nb, rr)
		bar(Vector3(p.x, y1, p.y), Vector3(p.x, y1 + 1.0, p.y), 0.016, 0.016, IRON)
	balconies += 1

## a ring of slab between two radii of the round corner, from y0 to y1
func _ring_slab(r0: float, r1: float, y0: float, y1: float, n: int, key) -> void:
	pieces += 1
	for i in range(n):
		var u0 := float(i) / n
		var u1 := float(i + 1) / n
		var a0 := _ap(u0, r0)
		var a1 := _ap(u1, r0)
		var b0 := _ap(u0, r1)
		var b1 := _ap(u1, r1)
		quad(Vector3(a0.x, y1, a0.y), Vector3(b0.x, y1, b0.y), Vector3(b1.x, y1, b1.y), Vector3(a1.x, y1, a1.y), key, Vector3.UP)
		quad(Vector3(a0.x, y0, a0.y), Vector3(a1.x, y0, a1.y), Vector3(b1.x, y0, b1.y), Vector3(b0.x, y0, b0.y), key, Vector3.DOWN)
		var nm := ((b0 + b1) / 2.0 - _arc_c).normalized()
		quad(Vector3(b0.x, y0, b0.y), Vector3(b1.x, y0, b1.y), Vector3(b1.x, y1, b1.y), Vector3(b0.x, y1, b0.y), key, Vector3(nm.x, 0, nm.y))
	for u: float in [0.0, 1.0]:
		var a := _ap(u, r0)
		var b := _ap(u, r1)
		var t := Vector2(-sin(_arc_a + _arc_da * u), cos(_arc_a + _arc_da * u)) * (-1.0 if u == 0.0 else 1.0) * signf(_arc_da)
		quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), key, Vector3(t.x, 0, t.y))

## the wide eaves all along the fronts: a range of tiles on a dark wooden soffit, a fascia, the ends shut
func _alero() -> void:
	home()
	var line := _linea(12)
	var n := line.size()
	var normals: Array = []
	for i in range(n - 1):
		var d: Vector2 = ((line[i + 1] as Vector2) - (line[i] as Vector2)).normalized()
		normals.append(Vector2(-d.y, d.x))
	var miters: Array = []
	for i in range(n):
		var m: Vector2
		if i == 0:
			m = normals[0]
		elif i == n - 1:
			m = normals[n - 2]
		else:
			var s: Vector2 = (normals[i - 1] as Vector2) + (normals[i] as Vector2)
			m = s.normalized() / maxf(0.5, s.normalized().dot(normals[i]))
		miters.append(m)
	var ye := colon_y + C_EAVE
	var y0 := ye + 0.06
	var y1 := y0 + PITCH * (C_OUT + C_BACK)
	var q_s := _end_in(line[0], miters[0], _sw_s)
	var q_w := _end_in(line[n - 1], miters[n - 1], _sw_w)
	for i in range(n - 1):
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		var ma: Vector2 = miters[i]
		var mb: Vector2 = miters[i + 1]
		var oa := a + ma * C_OUT
		var ob := b + mb * C_OUT
		var ia := q_s if i == 0 else a - ma * C_BACK
		var ib := q_w if i == n - 2 else b - mb * C_BACK
		roof([Vector3(oa.x, y0, oa.y), Vector3(ob.x, y0, ob.y), Vector3(ib.x, y1, ib.y), Vector3(ia.x, y1, ia.y)])
		var nn: Vector2 = normals[i]
		quad(Vector3(a.x, ye - 0.01, a.y), Vector3(b.x, ye - 0.01, b.y), Vector3(ob.x, ye - 0.01, ob.y), Vector3(oa.x, ye - 0.01, oa.y), SOFFIT, Vector3.DOWN)
		quad(Vector3(oa.x, ye - 0.01, oa.y), Vector3(ob.x, ye - 0.01, ob.y), Vector3(ob.x, y0 + 0.03, ob.y), Vector3(oa.x, y0 + 0.03, oa.y), SOFFIT, Vector3(nn.x, 0, nn.y))
		quad(Vector3(ia.x, ye - 0.02, ia.y), Vector3(ib.x, ye - 0.02, ib.y), Vector3(ib.x, y1, ib.y), Vector3(ia.x, y1, ia.y), "medianera", Vector3(-nn.x, 0, -nn.y))
		var ra := ia + (ib - ia).normalized() * (0.03 if i == 0 else 0.0)          # (kept off the shut ends)
		var rb := ib - (ib - ia).normalized() * (0.03 if i == n - 2 else 0.0)
		ridge(Vector3(ra.x, y1, ra.y), Vector3(rb.x, y1, rb.y))
	for e in [[0, 1.0], [n - 1, -1.0]]:
		var i: int = e[0]
		var p: Vector2 = line[i]
		var m: Vector2 = miters[i]
		var d: Vector2
		if i == 0:
			d = -((line[1] as Vector2) - p).normalized()
		else:
			d = (p - (line[n - 2] as Vector2)).normalized()
		var o := p + m * C_OUT
		var q: Vector2 = q_s if i == 0 else q_w
		var nrm := Vector2(-(q - o).y, (q - o).x).normalized()
		if nrm.dot(d) < 0.0:
			nrm = -nrm
		quad(Vector3(o.x, ye - 0.01, o.y), Vector3(q.x, ye - 0.02, q.y), Vector3(q.x, y1, q.y), Vector3(o.x, y0, o.y), "medianera", Vector3(nrm.x, 0, nrm.y))

## the pavement before the Colón building, round its corner and up the Parto (casas.gd lays none there: the map's Colón
## is 7.5 m wide, but the asphalt is drawn narrower -- MapData.fitted_hw --, and that leaves about a metre to the wall)
func _acera_colon() -> void:
	home()
	var pts: Array = []                       # the walls' foot, Parto end to the Colón's west end, each with its way out
	var n := maxi(1, int(ceil(_tp1)))
	for i in range(n):
		pts.append([_cS + _pd * (_tp1 * i / n), _po])
	for i in range(_arc.size()):
		var q: Vector2 = _arc[i]
		pts.append([q, (q - _arc_c).normalized()])
	var lc := _cA.distance_to(_cW) - _tc0
	n = maxi(1, int(ceil(lc)))
	for i in range(1, n + 1):
		pts.append([_tc + _cd * (lc * i / n), _co])
	var deep: Array = []
	for e in pts:
		var q: Vector2 = e[0] + e[1] * 0.3
		var d: float = MapData.road_edge_dist(spot(q.x, q.y))
		var r = MapData.road_hit
		if r == null or int(r.road["k"]) == 1:
			deep.append(0.0)
			continue
		d += r.hw - MapData.fitted_hw(r) + 0.3
		deep.append(clampf(d, 0.0, 1.5) if d > 0.5 else 0.0)
	for i in range(pts.size() - 1):
		var w0: float = deep[i]
		var w1: float = deep[i + 1]
		if w0 <= 0.0 or w1 <= 0.0:
			continue
		var a: Vector2 = pts[i][0]
		var b: Vector2 = pts[i + 1][0]
		var na: Vector2 = pts[i][1]
		var nb: Vector2 = pts[i + 1][1]
		quad(_on(a - na * 0.02, 0.03), _on(b - nb * 0.02, 0.03), _on(b + nb * (w1 - 0.2), 0.03), _on(a + na * (w0 - 0.2), 0.03), "baldosa", Vector3.UP)
		quad(_on(a + na * (w0 - 0.2), 0.05), _on(b + nb * (w1 - 0.2), 0.05), _on(b + nb * (w1 + 0.02), 0.05), _on(a + na * (w0 + 0.02), 0.05), 0xb9b4a8, Vector3.UP)    # the kerb
		paved += a.distance_to(b)
	pieces += 1

func _on(p: Vector2, lift: float) -> Vector3:
	return Vector3(p.x, ground(p.x, p.y) + lift, p.y)

## where the eaves' back line meets the side wall at a front's far end (not square to it: the range is cut along the wall)
func _end_in(p: Vector2, m: Vector2, sw: Vector2) -> Vector2:
	var dd := sw.dot(m)
	if dd > -0.3:
		return p - m * C_BACK
	return p + sw * minf(-C_BACK / dd, 2.0 * C_BACK)

## the bazaar's back window on the Colón: a frame of sandstone, a grey shutter down, faded orange letters at its top
func _persiana_gris(r: Rect2, words: String) -> void:
	stone_frame(r, 0.2, 0.04, "arenisca")
	box(r.position.x, r.position.y, -0.2, r.size.x, r.size.y - 0.2, 0.02, 0x8a8c8e)
	var y := r.position.y + 0.08
	while y < r.end.y - 0.05:
		box(r.position.x, y, -0.18, r.size.x, 0.01, 0.006, 0x6e7072)
		y += 0.08
	box(r.position.x, r.end.y - 0.2, -0.2, r.size.x, 0.2, 0.06, 0x7a7c7e)
	_text(words, Vector3(r.get_center().x, r.end.y - 0.38, -0.172), 64, 0xc8784a, minf(0.0036, r.size.x * 0.8 / (11.0 * 0.6 * 64.0)))
	openings += 1

## a grey metal door in a frame of sandstone, a step
func _puerta_gris(r: Rect2) -> void:
	door_frame(r, 0.16, 0.04, "arenisca", 0.0)
	box(r.position.x, r.position.y, -0.2, r.size.x, r.size.y, 0.04, 0x7e8286)
	for k in range(4):
		box(r.position.x + 0.08, r.position.y + 0.2 + k * 0.5, -0.158, r.size.x - 0.16, 0.012, 0.006, 0x6a6e72)
	box(r.end.x - 0.14, r.position.y + 1.0, -0.16, 0.04, 0.14, 0.04, 0xc0c0c0)
	box(r.position.x - 0.04, r.position.y - 0.12, -0.06, r.size.x + 0.08, 0.124, 0.12, "marmol")
	openings += 1

## a window of the ground floor in sandstone: a frame, dark glass, a pale curtain behind
func _ventana_baja(r: Rect2) -> void:
	stone_frame(r, 0.2, 0.04, "arenisca")
	box(r.position.x, r.position.y, -0.26, r.size.x, r.size.y, 0.02, GLASS)
	box(r.position.x + 0.08, r.position.y + 0.1, -0.24, r.size.x - 0.16, r.size.y - 0.2, 0.01, 0xd0c8b8)
	for q in [[r.position.x, r.position.y, 0.05, r.size.y], [r.end.x - 0.05, r.position.y, 0.05, r.size.y], [r.position.x, r.position.y, r.size.x, 0.05], [r.position.x, r.end.y - 0.05, r.size.x, 0.05], [r.get_center().x - 0.025, r.position.y, 0.05, r.size.y]]:
		box(q[0], q[1], -0.22, q[2], q[3], 0.05, WHITE_AL)
	openings += 1

## the back door of glass under the arch: white aluminium, two leaves and a fixed one, curtains behind, a fanlight
func _puerta_cristal(r: Rect2, spring: float, crown: float) -> void:
	var z := -0.22
	var g := r.position.y
	box(r.position.x, g, z - 0.04, r.size.x, spring - g, 0.02, GLASS)
	box(r.position.x + 0.1, g + 0.1, z - 0.02, r.size.x - 0.2, spring - g - 0.2, 0.01, 0xd8d0c0)
	for xx: float in [0.0, r.size.x / 3.0, r.size.x * 2.0 / 3.0, r.size.x]:
		box(r.position.x + xx - (0.0 if xx == 0.0 else 0.05), g, z, 0.05, spring - g, 0.05, WHITE_AL)
	box(r.position.x, spring - 0.07, z, r.size.x, 0.07, 0.05, WHITE_AL)
	box(r.position.x, g, z, r.size.x, 0.05, 0.05, WHITE_AL)
	var pts := _arc_pts(r.position.x, r.end.x, spring, crown, 12)
	slab(pts, z - 0.02, 0.0, GLASS)
	box(r.position.x - 0.04, g - 0.12, -0.06, r.size.x + 0.08, 0.124, 0.12, "marmol")
	openings += 1

## a sectional garage door in its frame of sandstone (white on the Parto, a few stickers; brown on the Colón)
func _cochera(r: Rect2, hex: int, line: int) -> void:
	door_frame(r, 0.18, 0.04, "arenisca", 0.0)
	box(r.position.x, r.position.y, -0.2, r.size.x, r.size.y, 0.04, hex)
	var y := r.position.y + 0.5
	while y < r.end.y - 0.1:
		box(r.position.x, y, -0.16, r.size.x, 0.02, 0.008, line)
		y += 0.5
	if hex != 0xeeeeea:
		box(r.position.x + 0.15, r.position.y + 1.5, -0.152, 0.16, 0.22, 0.004, 0xf2f2ee)      # its little no-parking plate
		openings += 1
		return
	for s in [[0.4, 1.3, 0.2, 0.28, 0xe8c83a], [0.75, 1.1, 0.16, 0.2, 0x3a6ac8], [0.55, 0.7, 0.22, 0.14, 0xc83a3a]]:
		box(r.position.x + float(s[0]), r.position.y + float(s[1]), -0.148, float(s[2]), float(s[3]), 0.004, int(s[4]))
	openings += 1

## the corner's own door: glass in white aluminium with a pale curtain, a frame of sandstone, a step of marble
func _puerta_esquina(r: Rect2) -> void:
	door_frame(r, 0.16, 0.04, "arenisca", 0.0)
	box(r.position.x, r.position.y, -0.24, r.size.x, r.size.y, 0.02, GLASS)
	box(r.position.x + 0.1, r.position.y + 0.15, -0.22, r.size.x - 0.2, r.size.y - 0.3, 0.01, 0xd8d0c0)
	for q in [[r.position.x, r.position.y, 0.06, r.size.y], [r.end.x - 0.06, r.position.y, 0.06, r.size.y], [r.position.x, r.end.y - 0.06, r.size.x, 0.06], [r.position.x, r.position.y, r.size.x, 0.12]]:
		box(q[0], q[1], -0.2, q[2], q[3], 0.05, WHITE_AL)
	box(r.position.x - 0.04, r.position.y - 0.16, -0.06, r.size.x + 0.08, 0.164, 0.14, "marmol")
	openings += 1
