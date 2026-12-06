extends "res://scripts/obra.gd"
## House 15 of the pedestrian Calle del Salvador, north side of its east arm, on the corner of the Callejón del Parto:
## house salvador_15 of the map, built by hand (the user, 2 Dec 2026: «Sigue con la 15»).
##
## Three storeys on the corner. The ground floor in a cream rough render on a foot of rubble stone; the two floors over
## it of orange facing brick, standing a little out over both streets on a course of bricks set on end. On the Calle del
## Salvador, from the west: the house door in a bay of brick (black, its glazed top behind iron), two windows behind iron
## grilles with their brown blinds let down, the street's name plate by the corner. Upstairs, a long balcony on each
## floor over the west two thirds, white aluminium rails, a brick lattice closing its east end; behind them white doors
## with their blinds; a striped awning out over the first one; east of them a window (first floor) and a narrow balcony
## (second floor). Down the Callejón del Parto: three grilled windows below; four windows on each floor above, the top
## ones in white surrounds. A flat roof behind a brick parapet with a white coping, a box over the stairs and solar
## panels on it (satellite). The alley's pavement along the wall where the drawn asphalt comes up to it (as the Colón's
## by house 11: the street is not narrowed).
##
## Sources: Street View, November 2024 («15 C. Salvador», «17 C. Salvador», «2» and «4 Cjón. Parto»): what each thing is
## and where, their sizes against the door and the storeys, the overhang (from under it, in the alley). The map's fronts
## (8.65 m to the Salvador, 16 m to the alley). The roof: the satellite view. Mine: the sizes read by eye, the balconies'
## doors (dark behind the railings in the photos), how far each blind is down. Left out: the house number. The lamp
## on the corner (on an arm in the photos) is a lantern of farola_calle.gd, as the user wants them.
##
## Frame: origin at the Salvador front's west end (the map's hd.o), +x along it eastwards, +z out of it (south, the street).

const HOUSE := "salvador_15"
const BRICK_TOP := 3.0                    # where the render ends and the brick stands out over the street
const VUELO := 0.22                       # how far the brick floors stand out over the render
const BAND := 0.2                         # the course of bricks on end at their foot
const F1 := 3.3                           # the first floor
const F2 := 6.2                           # the second floor
const ROOF_Y := 8.95                      # the flat roof
const TOP := 9.3                          # the parapet's top
const PLINTH := 0.55                      # the rubble foot over the street
# the Calle del Salvador
const DOOR := [0.32, 1.42, 2.45]          # the house door's hole: x0, x1, head
const DOOR_BAY := 1.78                    # the bay of brick round it (from the west end)
const WINS_S := [3.6, 6.7]                # the ground floor's windows (middles)
const WIN_W := 1.25
const WIN_SILL := 0.85
const WIN_H := 1.35
const BAL_X := [0.06, 5.5]                # the long balconies over the west two thirds
const BAL_OUT := 0.75                     # how far they come out of the brick
const BAL_DOORS := [[0.55, 1.95], [3.15, 4.75]]   # the white doors on to them
const EAST_WIN := [6.35, 7.75]            # east of them: a window (first floor), a narrow balcony (second)
const PLATE := Rect2(-0.62, 2.48, 0.42, 0.28)      # the street's name plate (x from the corner)
# the Callejón del Parto (s: from the corner northwards)
const PARTO_GF := [2.6, 7.4, 12.2]
const PARTO_UP := [2.2, 6.0, 9.8, 13.6]
const PW := 1.0
const PW_SILL := 0.95
const PW_H := 1.25

const BLACK := 0x15171a
const BLIND := 0x8a5a36
const BLIND_D := 0x6e4528
const ALU := 0xeeeeea
const GLASS := 0x27313a
const IRON_D := 0x1e1f22
const CABLE := 0x111214

var openings := 0
var balconies := 0
var celosias := 0
var fits := false
var out_of := Vector2.ZERO
var feet: Array = []                      # the door's foot over the street before it
var grounds: Array = []
var top_y := TOP
var paved := 0.0                          # metres of the alley's pavement laid here
var alley: Array = []                     # [s, how far the drawn asphalt is from the wall, the ground] along the alley (the self-test)
var placas := 0
var plen := 0.0                           # the front to the Callejón del Parto
var _ln := 0.0
var _pb := Vector2.ZERO                   # the corner, the alley front's north end, its way and its outside (frame)
var _pn := Vector2.ZERO
var _dp := Vector2.ZERO
var _np := Vector2.ZERO
var _k := Vector2.ZERO                    # the brick floors' corner, out over both streets

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the orange facing brick (a little browner than casas.gd's tint: the photos)
			m = Tex.mat(Tex.pick("brick_orange") + "@1.15", Color(0.98, 0.76, 0.62))
		"sardinel":         # the course on end at its foot, a shade darker
			m = Tex.mat(Tex.pick("brick_orange") + "@1.15", Color(0.9, 0.68, 0.56))
		"enfoscado":        # the cream rough render of the ground floor
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.93, 0.78)), 0.1)
		"piedra":           # the rubble foot
			m = Tex.mat("stone_wall_02", Color(1.05, 1.0, 0.92))
		"medianera":
			m = Tex.mat("painted_plaster_wall", Color(0.84, 0.81, 0.75))
		"marmol":
			m = _glow(Tex.mat("granular_concrete", Color(0.93, 0.92, 0.9)), 0.12)
		"baldosa":          # the alley's pavement, of pale tiles as casas.gd lays them
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		"blanco":           # the parapet's coping and the top windows' surrounds
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.95)), 0.12)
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
	# the ring: which corner is which (the alley front runs from the Salvador's east end to the next corner of the ring)
	var lid: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var ia := -1
	var ib := -1
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		if p.distance_to(pa) < 0.05:
			ia = lid.size()
		elif p.distance_to(pb) < 0.05:
			ib = lid.size()
		lid.append(p)
	fits = ia >= 0 and ib >= 0
	var rn := lid.size()
	var inn := (ib - 1 + rn) % rn if (ib + 1) % rn == ia else (ib + 1) % rn       # the alley front's far end
	level = 0.0
	var lows := 99.0
	var highs := -99.0
	for k in range(9):
		var h := MapData.height(spot(_ln * k / 8.0, 0.45))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02
	transform.origin.y = level
	W.add_child(self)
	for i in range(rn):
		lid[i] = _here(lid[i])
	lid[ia] = Vector2.ZERO
	lid[ib] = Vector2(_ln, 0.0)
	_pb = lid[ib]
	_pn = lid[inn]
	plen = _pb.distance_to(_pn)
	_dp = (_pn - _pb) / plen
	_np = Vector2(-_dp.y, _dp.x)
	if _np.x < 0.0:
		_np = -_np
	# where the two brick fronts meet, out over both streets
	var q0 := _pb + _np * VUELO
	var t := (VUELO - q0.y) / _dp.y
	_k = q0 + _dp * t
	var skip: Array = []
	for i in range(rn):
		var j := (i + 1) % rn
		if (i == ia and j == ib) or (i == ib and j == ia) or (i == ib and j == inn) or (i == inn and j == ib):
			skip.append(i)
	ring_walls(lid, -1.5, TOP, "medianera", skip)
	home()
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds.append(ground(x, 0.4))
	_bajo_salvador()
	_bajo_parto()
	_acera_parto()
	_alto_salvador()
	_alto_parto()
	_tejado(lid, ia, ib, inn)
	_commit()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _gx(x: float) -> float:
	return ground(x, 0.4)

## the ground before the alley front, `s` along it from the corner
func _gs(s: float) -> float:
	var p := _pb + _dp * s + _np * 0.4
	return ground(p.x, p.y)

## the frame of the alley front (ground floor: on the ring's line; floors above: out over the alley)
func _cara_parto(up: bool) -> float:
	if up:
		return face(_k, _pn + _np * VUELO)
	return face(_pb, _pn)

# ---------------- the ground floor ----------------
func _bajo_salvador() -> void:
	home()
	var gd := _gx((DOOR[0] + DOOR[1]) / 2.0)
	var dr := Rect2(DOOR[0], gd + 0.12, DOOR[1] - DOOR[0], DOOR[2] - gd - 0.12)
	masonry(0.0, DOOR_BAY, -1.5, BRICK_TOP, [dr], [], "ladrillo", "ladrillo")
	var holes: Array = []
	for cx: float in WINS_S:
		var g := _gx(cx)
		holes.append(Rect2(cx - WIN_W / 2.0, g + WIN_SILL, WIN_W, WIN_H))
	masonry(DOOR_BAY, _ln, -1.5, BRICK_TOP, holes, [], "enfoscado", "enfoscado")
	_zocalo(DOOR_BAY, _ln + 0.04, true)
	for r: Rect2 in holes:
		_ventana_reja(r)
	_portal(dr)
	# the street's name plate by the corner: white enamel, dark letters
	var px := _ln + PLATE.position.x
	var gp := _gx(px)
	box(px, gp + PLATE.position.y, 0.0, PLATE.size.x, PLATE.size.y, 0.015, 0xf4f2ec)
	box(px + 0.015, gp + PLATE.position.y + 0.015, 0.015, PLATE.size.x - 0.03, PLATE.size.y - 0.03, 0.003, 0x2a2d33)
	box(px + 0.025, gp + PLATE.position.y + 0.025, 0.018, PLATE.size.x - 0.05, PLATE.size.y - 0.05, 0.003, 0xf4f2ec)
	var mid := Vector3(px + PLATE.size.x / 2.0, gp + PLATE.position.y + PLATE.size.y / 2.0, 0.024)
	_text("Calle", mid + Vector3(0, 0.05, 0), 32, 0x22252b, 0.0016)
	_text("Salvador", mid + Vector3(0, -0.04, 0), 32, 0x22252b, 0.0016)
	_cables(0.0, _ln)

func _bajo_parto() -> void:
	_cara_parto(false)
	var holes: Array = []
	for s: float in PARTO_GF:
		holes.append(Rect2(s - PW / 2.0 - 0.05, _gs(s) + WIN_SILL, PW + 0.1, PW_H + 0.05))
	masonry(0.0, plen, -1.5, BRICK_TOP, holes, [], "enfoscado", "enfoscado")
	_zocalo(0.0, plen, false)
	for r: Rect2 in holes:
		_ventana_reja(r)
	_cables(0.0, plen)
	home()

## the rubble foot along a front of the current frame, stepping with the street
func _zocalo(x0: float, x1: float, salvador: bool) -> void:
	var x := x0
	while x < x1 - 0.01:
		var nx := minf(x + 1.0, x1)
		var g := _gx((x + nx) / 2.0) if salvador else _gs((x + nx) / 2.0)
		box(x, g - 0.4, 0.0, nx - x, PLINTH + 0.4, 0.045, "piedra")
		x = nx

## the cables along the top of the render, under the brick
func _cables(x0: float, x1: float) -> void:
	for k in range(2):
		var y := BRICK_TOP - 0.12 - k * 0.04
		bar(Vector3(x0, y, 0.025 + k * 0.012), Vector3(x1, y + 0.03, 0.025 + k * 0.012), 0.016, 0.016, CABLE)

## a ground-floor window: its brown blind let down behind white aluminium, a black iron grille before it, a stone sill
func _ventana_reja(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var z := -0.16
	box(a.x + 0.004, a.y, z - 0.04, r.size.x - 0.008, r.size.y, 0.02, BLIND)
	var y := a.y + 0.05
	while y < b.y - 0.05:
		box(a.x + 0.05, y, z - 0.02, r.size.x - 0.1, 0.008, 0.005, BLIND_D)
		y += 0.055
	for q in [[a.x + 0.004, a.y, 0.05, r.size.y], [b.x - 0.054, a.y, 0.05, r.size.y], [a.x + 0.004, b.y - 0.05, r.size.x - 0.008, 0.046]]:
		box(q[0], q[1], z - 0.015, q[2], q[3], 0.04, ALU)
	box(a.x - 0.04, a.y - 0.06, 0.0, r.size.x + 0.08, 0.06, 0.07, "marmol")
	grille(r, 0.12, IRON_D)
	openings += 1

## the house door: a step of marble, a black door, its top glazed behind black iron, a dark fanlight
func _portal(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var z := -0.2
	box(a.x - 0.05, a.y - 0.3, z, r.size.x + 0.1, 0.304, 0.42, "marmol")            # the step (a hair over the reveal's floor)
	var f := a.y
	var top := f + 2.12
	box(a.x + 0.004, f, z - 0.02, r.size.x - 0.008, top - f, 0.05, BLACK)
	box(a.x + 0.12, f + 0.15, z + 0.03, r.size.x - 0.24, 0.62, 0.02, 0x23262b)          # its lower panel
	box(a.x + 0.12, f + 0.95, z + 0.028, r.size.x - 0.24, 1.0, 0.004, GLASS)          # the glazed top...
	var n := 5
	for i in range(n + 1):
		var x := a.x + 0.12 + (r.size.x - 0.24) * i / n
		box(x - 0.008, f + 0.95, z + 0.034, 0.016, 1.0, 0.016, BLACK)                 # ...behind iron
	for yy: float in [f + 1.2, f + 1.6]:
		box(a.x + 0.12, yy, z + 0.034, r.size.x - 0.24, 0.016, 0.016, BLACK)
	bar(Vector3(b.x - 0.2, f + 0.95, z + 0.06), Vector3(b.x - 0.2, f + 1.2, z + 0.06), 0.025, 0.025, 0xb0a070)
	box(a.x + 0.004, top, z - 0.02, r.size.x - 0.008, 0.05, 0.05, BLACK)               # the fanlight
	box(a.x + 0.004, top + 0.05, z - 0.01, r.size.x - 0.008, b.y - top - 0.05, 0.004, GLASS)
	feet.append(f - _gx((a.x + b.x) / 2.0))
	openings += 1

# ---------------- the floors above ----------------
func _alto_salvador() -> void:
	face(Vector2(0.0, VUELO), _k)
	var kx := _k.x
	var holes: Array = []
	for fl: float in [F1, F2]:
		for d in BAL_DOORS:
			holes.append(Rect2(d[0], fl, d[1] - d[0], 2.2))
		if fl == F1:
			holes.append(Rect2(EAST_WIN[0], fl + 0.9, EAST_WIN[1] - EAST_WIN[0], 1.3))
		else:
			holes.append(Rect2(EAST_WIN[0], fl, EAST_WIN[1] - EAST_WIN[0], 2.2))
	masonry(0.0, kx, BRICK_TOP, TOP, holes, [], "ladrillo", "ladrillo")
	_vuelo(0.0, kx)
	box(0.0, BRICK_TOP + 0.004, -VUELO, 0.02, TOP - BRICK_TOP - 0.004, VUELO, "ladrillo")   # the west end of the overhang (over its underside)
	for fl: float in [F1, F2]:
		for d in BAL_DOORS:
			_balconera(Rect2(d[0], fl, d[1] - d[0], 2.2), 0.35 if fl == F1 else 0.6)
		_balcon(BAL_X[0], BAL_X[1], fl, BAL_OUT, true)
		_celosia(BAL_X[1], fl, (F2 - 0.215) if fl == F1 else (ROOF_Y - 0.2), BAL_OUT)
	_ventana_alu(Rect2(EAST_WIN[0], F1 + 0.9, EAST_WIN[1] - EAST_WIN[0], 1.3), 0.45)
	_balconera(Rect2(EAST_WIN[0], F2, EAST_WIN[1] - EAST_WIN[0], 2.2), 0.5)
	_balcon(EAST_WIN[0] - 0.15, EAST_WIN[1] + 0.15, F2, 0.32, false)
	_toldo(BAL_X[0] + 0.15, BAL_X[1] - 0.15, F1)
	_toldo_recogido(BAL_X[0] + 0.15, BAL_X[1] - 0.15, F2)
	_peto(kx)
	home()

func _alto_parto() -> void:
	var pl := _cara_parto(true)
	var holes: Array = []
	for s: float in PARTO_UP:
		holes.append(Rect2(s - PW / 2.0, F1 + PW_SILL, PW, PW_H))
		holes.append(Rect2(s - PW / 2.0, F2 + PW_SILL, PW, PW_H))
	masonry(0.0, pl, BRICK_TOP, TOP, holes, [], "ladrillo", "ladrillo")
	_vuelo(0.0, pl)
	box(pl - 0.02, BRICK_TOP + 0.004, -VUELO, 0.02, TOP - BRICK_TOP - 0.004, VUELO, "ladrillo")   # the north end of the overhang
	for s: float in PARTO_UP:
		_ventana_alu(Rect2(s - PW / 2.0, F1 + PW_SILL, PW, PW_H), 0.7)
		var r := Rect2(s - PW / 2.0, F2 + PW_SILL, PW, PW_H)
		_ventana_alu(r, 0.55)
		_recercado(r)
	_peto(pl)
	home()

## under the overhang: the course of bricks on end at its foot, and its underside
func _vuelo(x0: float, x1: float) -> void:
	box(x0, BRICK_TOP, 0.0, x1 - x0, BAND, 0.03, "sardinel")
	pieces += 1
	quad(Vector3(x0, BRICK_TOP, 0.0), Vector3(x0, BRICK_TOP, -VUELO - 0.03), Vector3(x1, BRICK_TOP, -VUELO - 0.03), Vector3(x1, BRICK_TOP, 0.0), "sardinel", Vector3.DOWN)

## the parapet's back (towards the roof) and its white coping
func _peto(x1: float) -> void:
	box(0.0, ROOF_Y, -0.26, x1, TOP - ROOF_Y, 0.02, "ladrillo")
	box(-0.004, TOP, -0.27, x1 + 0.008, 0.05, 0.31, "blanco")

## a white aluminium door on to a balcony, two leaves, its brown blind `down` of the way
func _balconera(r: Rect2, down: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.16
	box(a.x + 0.004, a.y, z - 0.05, r.size.x - 0.008, r.size.y, 0.02, 0x1d2328)
	var h := (r.size.y - 0.18) * down
	box(a.x + 0.05, b.y - 0.18 - h, z + 0.045, r.size.x - 0.1, h, 0.012, BLIND)
	var y := b.y - 0.18 - h + 0.05
	while y < b.y - 0.2:
		box(a.x + 0.05, y, z + 0.057, r.size.x - 0.1, 0.008, 0.004, BLIND_D)
		y += 0.055
	box(a.x + 0.004, b.y - 0.18, z - 0.02, r.size.x - 0.008, 0.176, 0.1, ALU)          # the blind's box
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.004, mid], [mid, b.x - 0.004]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		for q in [[x0, a.y, 0.05, r.size.y - 0.18], [x1 - 0.05, a.y, 0.05, r.size.y - 0.18], [x0, a.y, x1 - x0, 0.06], [x0, b.y - 0.24, x1 - x0, 0.06]]:
			box(q[0], q[1], z, q[2], q[3], 0.04, ALU)
		box(x0 + 0.05, a.y + 0.06, z + 0.015, x1 - x0 - 0.1, r.size.y - 0.3, 0.004, GLASS)
	openings += 1

## a white aluminium window, its blind `down` of the way, a sill of brick on end
func _ventana_alu(r: Rect2, down: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.16
	box(a.x + 0.004, a.y, z - 0.05, r.size.x - 0.008, r.size.y, 0.02, 0x1d2328)
	var h := (r.size.y - 0.16) * down
	box(a.x + 0.05, b.y - 0.16 - h, z + 0.045, r.size.x - 0.1, h, 0.012, BLIND)
	var y := b.y - 0.16 - h + 0.05
	while y < b.y - 0.18:
		box(a.x + 0.05, y, z + 0.057, r.size.x - 0.1, 0.008, 0.004, BLIND_D)
		y += 0.055
	box(a.x + 0.004, b.y - 0.16, z - 0.02, r.size.x - 0.008, 0.156, 0.1, ALU)
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.004, mid], [mid, b.x - 0.004]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		for q in [[x0, a.y, 0.05, r.size.y - 0.16], [x1 - 0.05, a.y, 0.05, r.size.y - 0.16], [x0, a.y, x1 - x0, 0.05], [x0, b.y - 0.21, x1 - x0, 0.05]]:
			box(q[0], q[1], z, q[2], q[3], 0.04, ALU)
		box(x0 + 0.05, a.y + 0.05, z + 0.015, x1 - x0 - 0.1, r.size.y - 0.26, 0.004, GLASS)
	box(a.x - 0.05, a.y - 0.07, 0.0, r.size.x + 0.1, 0.07, 0.09, "sardinel")
	openings += 1

## the white surround of a top window on the alley
func _recercado(r: Rect2) -> void:
	box(r.position.x - 0.1, r.position.y, 0.0, 0.1, r.size.y, 0.025, "blanco")
	box(r.end.x, r.position.y, 0.0, 0.1, r.size.y, 0.025, "blanco")
	box(r.position.x - 0.1, r.end.y, 0.0, r.size.x + 0.2, 0.12, 0.03, "blanco")
	box(r.get_center().x - 0.08, r.end.y + 0.03, 0.0, 0.16, 0.16, 0.045, "blanco")     # its keystone
	box(r.position.x - 0.13, r.position.y - 0.08, 0.091, r.size.x + 0.26, 0.04, 0.02, "blanco")   # (over the sill's nose)

## a balcony: a slab of the same brick, a white aluminium rail along the front and the west side (`west`), or both sides
func _balcon(x0: float, x1: float, fl: float, out: float, long: bool) -> void:
	box(x0, fl - 0.2, 0.0, x1 - x0, 0.2, out, "sardinel")
	box(x0 + 0.03, fl - 0.21, 0.01, x1 - x0 - 0.06, 0.01, out - 0.04, 0xd8d2c6)    # its white underside
	var y0 := fl
	var top := 1.0
	var zf := out - 0.05
	var sides: Array = [x0 + 0.03] if long else [x0 + 0.03, x1 - 0.03]
	box(x0 + 0.03, y0 + top - 0.04, zf - 0.025, x1 - x0 - 0.06, 0.045, 0.05, ALU)         # the handrail
	box(x0 + 0.03, y0 + 0.08, zf - 0.015, x1 - x0 - 0.06, 0.03, 0.03, ALU)
	var n := int((x1 - x0 - 0.06) / 0.11)
	for i in range(n + 1):
		var x := x0 + 0.03 + (x1 - x0 - 0.06) * i / n
		box(x - 0.008, y0 + 0.11, zf - 0.008, 0.016, top - 0.15, 0.016, ALU)
	for sx: float in sides:
		box(sx - 0.02, y0 + top - 0.04, 0.0, 0.04, 0.045, zf, ALU)
		box(sx - 0.015, y0 + 0.08, 0.0, 0.03, 0.03, zf, ALU)
		var m := maxi(2, int(zf / 0.11))
		for k in range(m):
			var z := zf * k / m
			box(sx - 0.008, y0 + 0.11, z - 0.008, 0.016, top - 0.15, 0.016, ALU)
	balconies += 1

## the brick lattice closing a long balcony's east end, from its slab to the one over it
func _celosia(x: float, y0: float, y1: float, out: float) -> void:
	var t := 0.11
	box(x - t, y0, out - 0.12, t, y1 - y0, 0.12, "ladrillo")                        # its front post
	box(x - t, y0, 0.0, t, y1 - y0, 0.02, "ladrillo")                               # (against the wall)
	box(x - t, y1 - 0.08, 0.0, t, 0.08, out, "ladrillo")                             # its head
	var y := y0
	var row := 0
	while y < y1 - 0.15:
		var z := 0.02 + (0.09 if row % 2 == 1 else 0.0)
		while z < out - 0.14:
			var w := minf(0.18, out - 0.12 - z)
			if w > 0.04:
				box(x - t + 0.005, y, z, t - 0.01, 0.065, w, "ladrillo")
			z += 0.26
		y += 0.13
		row += 1
	celosias += 1

## a striped awning let out over the first-floor balcony: its box at the wall, the cloth falling to a valance, two arms
func _toldo(x0: float, x1: float, fl: float) -> void:
	var yb := fl + 2.5
	var yf := fl + 2.1
	var zf := BAL_OUT - 0.05
	box(x0, yb, 0.005, x1 - x0, 0.16, 0.16, ALU)
	pieces += 1
	quad(Vector3(x0, yb, 0.14), Vector3(x0, yf, zf), Vector3(x1, yf, zf), Vector3(x1, yb, 0.14), 0xf0ece0, Vector3(0, 0.7, 0.7))
	quad(Vector3(x1, yb, 0.14), Vector3(x1, yf, zf), Vector3(x0, yf, zf), Vector3(x0, yb, 0.14), 0xe2ddd0, Vector3(0, -0.7, -0.7))
	var n := int((x1 - x0) / 0.25)
	for i in range(n):
		var c := 0x2f5fa8 if i % 2 == 0 else 0xf0ece0
		box(x0 + (x1 - x0) * i / n, yf - 0.22, zf, (x1 - x0) / n, 0.22, 0.012, c)
	for ax: float in [x0 + 0.2, x1 - 0.2]:
		bar(Vector3(ax, yb - 0.4, 0.03), Vector3(ax, yf, zf - 0.02), 0.025, 0.025, ALU)

## the second floor's awning, rolled up in its box
func _toldo_recogido(x0: float, x1: float, fl: float) -> void:
	box(x0, fl + 2.45, 0.0, x1 - x0, 0.18, 0.2, ALU)
	box(x0, fl + 2.42, 0.17, x1 - x0, 0.06, 0.04, 0x2f5fa8)

# ---------------- the roof ----------------
## flat, behind the parapets: over the ring and the overhangs
func _tejado(lid: Array, ia: int, ib: int, inn: int) -> void:
	home()
	var pts := PackedVector2Array()
	var rn := lid.size()
	for i in range(rn):
		if i == ia:
			pts.append(Vector2(0.0, VUELO))
		elif i == ib:
			pts.append(_k)
		elif i == inn:
			pts.append(_pn + _np * VUELO)
		else:
			pts.append(lid[i])
	flat(pts, ROOF_Y, 0x9a948a)
	_caseton()
	_placas()
	# a downpipe from the roof down the alley front's north end
	var s := plen - 0.25
	var p := _pb + _dp * s
	var g := ground(p.x, p.y)
	var pu := p + _np * (VUELO + 0.07)
	drum(Vector3(pu.x, BRICK_TOP + 0.2, pu.y), 0.045, 0.045, TOP - BRICK_TOP - 0.25, 0x8a8c8e, 10)
	bar(Vector3(pu.x, BRICK_TOP + 0.22, pu.y), Vector3(p.x + _np.x * 0.07, BRICK_TOP - 0.3, p.y + _np.y * 0.07), 0.07, 0.07, 0x8a8c8e)
	var pd := p + _np * 0.07
	drum(Vector3(pd.x, g - 0.05, pd.y), 0.045, 0.045, BRICK_TOP - 0.3 - g + 0.05, 0x8a8c8e, 10)

## the pavement along the alley front, laid by hand where the drawn asphalt comes up to the wall (the street keeps its
## width: the drawn road is narrower than the map's, so the gap is measured to it -- house 11's Colón, salv_bazar.gd)
func _acera_parto() -> void:
	home()
	var pts: Array = []
	var n := maxi(2, int(ceil(plen)))
	for i in range(n + 1):
		pts.append(_pb + _dp * (plen * i / n))
	var deep: Array = []
	for p: Vector2 in pts:
		var q: Vector2 = p + _np * 0.3
		var d: float = MapData.road_edge_dist(spot(q.x, q.y))
		var r = MapData.road_hit
		var s := p.distance_to(_pb)
		if r == null or int(r.road["k"]) == 1:
			deep.append(0.0)
			alley.append([s, -1.0, ground(p.x, p.y)])
			continue
		d += r.hw - MapData.fitted_hw(r) + 0.3
		alley.append([s, d, ground(p.x, p.y)])
		deep.append(clampf(d, 0.0, 1.5) if d > 0.5 else 0.0)
	for i in range(pts.size() - 1):
		var w0: float = deep[i]
		var w1: float = deep[i + 1]
		if w0 <= 0.0 or w1 <= 0.0:
			continue
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		quad(_on(a - _np * 0.02, 0.03), _on(b - _np * 0.02, 0.03), _on(b + _np * (w1 - 0.2), 0.03), _on(a + _np * (w0 - 0.2), 0.03), "baldosa", Vector3.UP)
		quad(_on(a + _np * (w0 - 0.2), 0.05), _on(b + _np * (w1 - 0.2), 0.05), _on(b + _np * (w1 + 0.02), 0.05), _on(a + _np * (w0 + 0.02), 0.05), 0xb9b4a8, Vector3.UP)    # the kerb
		paved += a.distance_to(b)
	pieces += 1

func _on(p: Vector2, lift: float) -> Vector3:
	return Vector3(p.x, ground(p.x, p.y) + lift, p.y)

## the box over the stairs on the roof: whitewashed, a flat lid, a grey door to the roof
func _caseton() -> void:
	var x0 := 4.0                       # (east of the neighbour's yard cut into the ring's west side)
	var x1 := 7.0
	var z0 := -10.6
	var z1 := -7.6
	var h := 2.3
	box(x0, ROOF_Y - 0.02, z0, x1 - x0, h, z1 - z0, "blanco")
	box(x0 - 0.06, ROOF_Y + h - 0.02, z0 - 0.06, x1 - x0 + 0.12, 0.1, z1 - z0 + 0.12, 0xd6d2c8)
	box(x0 + 1.2, ROOF_Y, z1, 0.85, 2.0, 0.03, 0x7c8084)
	box(x0 + 1.9, ROOF_Y + 1.0, z1 + 0.03, 0.08, 0.03, 0.04, 0x3a3a3a)

## the solar panels on the roof: two rows of four, tilted to the south on their racks
func _placas() -> void:
	var w := 1.0
	var l := 1.65
	var tilt := deg_to_rad(18.0)
	for row in range(2):
		var zf := -1.4 - row * 2.2          # each row's low (south) edge
		var y0 := ROOF_Y + 0.25
		var dy := sin(tilt) * l
		var dz := cos(tilt) * l
		for i in range(4):
			var x := 0.7 + i * (w + 0.04)
			pieces += 1
			var a := Vector3(x, y0, zf)
			var b := Vector3(x + w, y0, zf)
			var c := Vector3(x + w, y0 + dy, zf - dz)
			var d := Vector3(x, y0 + dy, zf - dz)
			quad(a, b, c, d, 0x1c2433, Vector3(0, cos(tilt), sin(tilt)))
			quad(b, a, d, c, 0x8a8c8e, Vector3(0, -cos(tilt), -sin(tilt)))
			for e in [[x + 0.1, zf - 0.05, 0.25], [x + w - 0.14, zf - 0.05, 0.25], [x + 0.1, zf - dz + 0.05, 0.25 + dy], [x + w - 0.14, zf - dz + 0.05, 0.25 + dy]]:
				box(e[0], ROOF_Y, e[1] - 0.02, 0.04, float(e[2]) - 0.01, 0.04, 0xa0a2a4)
			placas += 1
