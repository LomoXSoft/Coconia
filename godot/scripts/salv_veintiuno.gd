extends "res://scripts/obra.gd"
## House 21 of the pedestrian Calle del Salvador, north side of its east arm, between house 19 and house 23 (the last
## of the pedestrian stretch on that side): house salvador_21 of the map, built by hand (the user, 2 Dec 2026:
## «Siguiente», after house 19).
##
## A 1970s-80s house: the ground floor of cream render on a foot of grey granite slabs; the floor above of orange
## facing brick standing out half a metre over the street on a band of brick on end, cables slung along it; a roof
## terrace behind a brick parapet with an iron railing, under a sloping awning of dark sheet on steel posts. Below,
## from the west: a window and a narrow door behind one iron grille, a deep porch behind an arched iron gate (the
## house door of brown wood at its back, pots by it), two wide windows behind box grilles. Above: a small window, a
## wide one of two leaves, a balcony door on a long flat balcony with an iron railing; over that end the parapet
## stands out further.
##
## Sources: Street View, November 2024 («21 C. Salvador»): what each thing is, where and in what order, their sizes
## against the doors and the storeys. The map's front (10.92 m). Mine: the sizes read by eye, the roof terrace (seen
## only from below), the backs. Left out: the house number on its plate. The lamp on an arm at the west end of the
## photos is a lantern of farola_calle.gd, as the user wants them.
##
## Frame: origin at the front's west end (the map's hd.o), +x along it eastwards, +z out of it (south, the street).

const HOUSE := "salvador_21"
const PLINTH := 1.0                       # the granite slabs
const F1 := 3.0                           # the brick floor's underside over the street
const FLY := 0.5                          # how far it stands out
const BAND := 0.22                        # the brick on end at its foot
const FL := 3.3                           # the upper floor
const TOPW := 6.0                         # the roof terrace
const CORN := 5.94                        # the brick band under the parapet
const PARA := 6.8                         # the parapet's top
const RAIL := 0.55                        # the railing over it
const AWN_F := 8.6                        # the awning, front and back
const AWN_B := 9.25
const AWN_D := 3.6
# the ground floor (x along the front)
const W0 := Rect2(0.2, 1.0, 1.25, 1.3)
const D0 := Rect2(1.6, 0.0, 0.85, 2.3)
const PORCH := Rect2(2.85, 0.0, 2.1, 2.55)
const PORCH_D := 1.2
const WA := Rect2(5.6, 1.0, 1.7, 1.3)
const WB := Rect2(7.85, 1.0, 1.75, 1.3)
# the floor above (in the brick front's own frame, FLY out)
const WL := Rect2(1.4, 4.25, 1.2, 1.25)
const WC := Rect2(3.75, 4.2, 2.05, 1.3)
const BD := Rect2(7.4, FL, 1.2, 2.2)
const BAL := [6.9, 9.75, 0.22]            # the balcony: from, to, out
const BOX := [6.6, 10.0, 0.3]             # where the parapet stands out further, and how far

const BLACK := 0x1b1c1f
const ALU := 0xeeeeea
const BLIND := 0xe6e3dc
const BLIND_D := 0xcfcbc2
const GLASS := 0x27313a
const WOOD := 0x6a4a34
const WOOD_D := 0x4e3424
const SHEET := 0x4c5054
const SHEET_D := 0x3a3e42
const STEEL := 0x6e7276
const CABLE := 0x202020
const DARK := 0x15120f
const POT := 0xa8563a
const LEAF := 0x4f7a34

var openings := 0
var balconies := 0
var fits := false
var out_of := Vector2.ZERO
var feet: Array = []
var grounds: Array = []
var top_y := 0.0
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"crema":            # the ground floor's render
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.9, 0.72)), 0.08)
		"granito":          # the grey granite slabs of the foot
			m = Tex.mat("granite_tile_04", Color(0.86, 0.86, 0.86))
		"ladrillo":         # the orange facing brick above
			m = Tex.mat(Tex.pick("brick_orange") + "@1.15", Color(1.0, 0.8, 0.66))
		"sardinel":         # the brick on end, a shade darker
			m = Tex.mat(Tex.pick("brick_orange") + "@1.15", Color(0.92, 0.7, 0.58))
		"medianera":
			m = Tex.mat("painted_plaster_wall", Color(0.84, 0.81, 0.75))
		"suelo":            # the porch's floor
			m = Tex.mat("granite_tile_04", Color(0.95, 0.9, 0.82))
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
	var lid: Array = []
	var ia := -1
	var ib := -1
	for pc in hd["pieces"]:
		var raw: Array = pc["ring"]
		var pts: Array = []
		var a := -1
		var b := -1
		for i in range(0, raw.size(), 2):
			var p := Vector2(float(raw[i]), float(raw[i + 1]))
			if p.distance_to(pa) < 0.05:
				a = pts.size()
			elif p.distance_to(pb) < 0.05:
				b = pts.size()
			pts.append(_here(p))
		if a >= 0 and b >= 0:
			lid = pts
			ia = a
			ib = b
	fits = not lid.is_empty() and hd["pieces"].size() == 1
	if lid.is_empty():
		push_warning("salv_veintiuno: the front is in none of the map's pieces")
		return
	lid[ia] = Vector2.ZERO
	lid[ib] = Vector2(_ln, 0.0)
	var skip: Array = []
	for i in range(lid.size()):
		var j := (i + 1) % lid.size()
		if (i == ia and j == ib) or (i == ib and j == ia):
			skip.append(i)
	ring_walls(lid, -1.5, TOPW, "medianera", skip)
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds.append(_gx(x))
	_bajo()
	_porche()
	_vuelo()
	_alto()
	_azotea(lid)
	_commit()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(lid)):
		var q: Array = []
		for v: Vector2 in part:
			q.append(v)
		_prism(q, -2.0, PARA)

# ---------------- the ground floor ----------------
func _bajo() -> void:
	home()
	var holes: Array = []
	var w0 := Rect2(W0.position.x, _gx(W0.get_center().x) + W0.position.y, W0.size.x, W0.size.y)
	var gd := _gx(D0.get_center().x)
	var d0 := Rect2(D0.position.x, gd, D0.size.x, D0.size.y)
	var gp := _gx(PORCH.get_center().x)
	var pr := Rect2(PORCH.position.x, gp, PORCH.size.x, PORCH.size.y)
	var wa := Rect2(WA.position.x, _gx(WA.get_center().x) + WA.position.y, WA.size.x, WA.size.y)
	var wb := Rect2(WB.position.x, _gx(WB.get_center().x) + WB.position.y, WB.size.x, WB.size.y)
	holes = [w0, d0, pr, wa, wb]
	masonry(0.0, _ln, -1.5, F1 + 0.02, holes, [], "crema", "crema")
	# the granite foot, broken by the door and the porch
	var x := 0.004
	for gap: Rect2 in [d0, pr, Rect2(_ln - 0.004, 0, 1, 1)]:
		while x < gap.position.x - 0.01:
			var nx := minf(x + 0.9, gap.position.x)
			var g := _gx((x + nx) / 2.0)
			box(x, g - 0.4, 0.0, nx - x, PLINTH + 0.4, 0.03, "granito")
			x = nx
		x = gap.end.x
	box(0.25, _gx(0.5) + 0.38, 0.03, 0.48, 0.34, 0.07, 0xe6e4dc)             # the meter box
	for vx: float in [6.15, 10.3]:                                            # air vents low in the foot
		box(vx, _gx(vx) + 0.08, 0.03, 0.45, 0.2, 0.01, 0x2a2a2a)
	# the window and the narrow door behind one grille, at the west end
	_ventana(w0, 0.75)
	grille(w0, 0.12, BLACK)
	box(d0.position.x, gd, -DEEP - 0.03, d0.size.x, d0.size.y, 0.02, DARK)
	box(d0.position.x + 0.04, gd, -0.2, d0.size.x - 0.08, d0.size.y - 0.004, 0.05, 0x2c2c2e)     # an iron door, shut
	_cancela(d0, 0.05, false)
	feet.append(gd - _gx(d0.get_center().x))
	openings += 1
	# the two wide windows behind box grilles
	for r: Rect2 in [wa, wb]:
		_ventana(r, 0.7)
		grille(r, 0.13, BLACK)
	box(-0.004, F1 - 0.04, 0.0, _ln + 0.008, 0.04, 0.02, "crema")      # (the render's top edge under the band)

## an aluminium window with its white blind `down` of the way, white sill outside
func _ventana(r: Rect2, down: float, sill := true) -> void:
	var a := r.position
	var b := r.end
	var z := -0.18
	box(a.x + 0.004, a.y, z - 0.05, r.size.x - 0.008, r.size.y, 0.02, GLASS)
	var h := (r.size.y - 0.16) * down
	box(a.x + 0.04, b.y - 0.16 - h, z + 0.045, r.size.x - 0.08, h, 0.012, BLIND)
	var y := b.y - 0.16 - h + 0.05
	while y < b.y - 0.2:
		box(a.x + 0.04, y, z + 0.057, r.size.x - 0.08, 0.008, 0.004, BLIND_D)
		y += 0.06
	box(a.x + 0.004, b.y - 0.16, z - 0.02, r.size.x - 0.008, 0.156, 0.09, ALU)       # the blind's box
	var mid := (a.x + b.x) / 2.0
	for q in [[a.x + 0.004, a.y, 0.05, r.size.y - 0.16], [b.x - 0.054, a.y, 0.05, r.size.y - 0.16], [mid - 0.03, a.y, 0.06, r.size.y - 0.16], [a.x + 0.004, a.y, r.size.x - 0.008, 0.05]]:
		box(q[0], q[1], z, q[2], q[3], 0.04, ALU)
	if sill:                                   # the sill: a few mm proud of the granite and the wall
		box(a.x - 0.04, a.y - 0.036, 0.003, r.size.x + 0.08, 0.04, 0.087, 0xd8d4cc)
	openings += 1

## an iron gate in a doorway, `z` out: square bars, flat rails, scrolls (rings of bar) along the middle rail; arched over
## the top when `arch`
func _cancela(r: Rect2, z: float, arch: bool) -> void:
	var x0 := r.position.x + 0.02
	var x1 := r.end.x - 0.02
	var y0 := r.position.y + 0.04
	var top := r.size.y - 0.08 - (0.4 if arch else 0.0)
	for px in [x0, x1 - 0.04]:
		box(px, y0, z - 0.02, 0.04, top + (0.35 if arch else 0.0), 0.04, BLACK)
	var n := int((x1 - x0) / 0.11)
	for i in range(1, n):
		var t := float(i) / n
		var bx := x0 + (x1 - x0) * t
		var hh := top + (0.38 * sin(PI * t) if arch else 0.0)
		box(bx - 0.008, y0, z - 0.008, 0.016, hh, 0.016, BLACK)
		if arch:
			ball(Vector3(bx, y0 + hh + 0.02, z), 0.022, BLACK, 1.6, 6, 4)
	for ry: float in [0.08, 0.95, top - 0.03]:
		box(x0, y0 + ry, z - 0.012, x1 - x0, 0.025, 0.024, BLACK)
	if arch:                                   # the arch over the leaves: short bars following it
		var m := 10
		for i in range(m):
			var t0 := float(i) / m
			var t1 := float(i + 1) / m
			bar(Vector3(x0 + (x1 - x0) * t0, y0 + top + 0.38 * sin(PI * t0), z), Vector3(x0 + (x1 - x0) * t1, y0 + top + 0.38 * sin(PI * t1), z), 0.025, 0.025, BLACK)
		box((x0 + x1) / 2.0 - 0.01, y0, z - 0.02, 0.02, top, 0.04, BLACK)       # where the two leaves meet
	var k := int((x1 - x0) / 0.22)
	for i in range(k):                         # the scrolls along the middle
		var cx := x0 + (x1 - x0) * (i + 0.5) / k
		_rizo(cx, y0 + 1.15, z, 0.07)
		ball(Vector3(cx, y0 + 1.15 - 0.09, z), 0.018, BLACK)

## the porch: deep, cream inside, a tiled floor, the house door at its back, pots, the arched iron gate at its mouth
func _porche() -> void:
	home()
	var g := _gx(PORCH.get_center().x)
	var x0 := PORCH.position.x
	var x1 := PORCH.end.x
	var y1 := g + PORCH.size.y
	pieces += 1
	quad(Vector3(x0, g - 0.1, -DEEP), Vector3(x0, g - 0.1, -PORCH_D), Vector3(x0, y1, -PORCH_D), Vector3(x0, y1, -DEEP), "crema", Vector3.RIGHT)
	quad(Vector3(x1, g - 0.1, -DEEP), Vector3(x1, g - 0.1, -PORCH_D), Vector3(x1, y1, -PORCH_D), Vector3(x1, y1, -DEEP), "crema", Vector3.LEFT)
	quad(Vector3(x0, y1, 0.0), Vector3(x1, y1, 0.0), Vector3(x1, y1, -PORCH_D), Vector3(x0, y1, -PORCH_D), "crema", Vector3.DOWN)
	quad(Vector3(x0, g + 0.02, 0.0), Vector3(x1, g + 0.02, 0.0), Vector3(x1, g + 0.02, -PORCH_D), Vector3(x0, g + 0.02, -PORCH_D), "suelo", Vector3.UP)
	quad(Vector3(x0, g - 0.1, -PORCH_D), Vector3(x1, g - 0.1, -PORCH_D), Vector3(x1, y1, -PORCH_D), Vector3(x0, y1, -PORCH_D), "crema", Vector3.BACK)
	# the house door at the back: brown wood, raised panels, a brass knob, a step of marble
	var dx := (x0 + x1) / 2.0 - 0.48
	box(dx - 0.08, g + 0.02, -PORCH_D, 0.08, 2.3, 0.05, 0xf2ece0)
	box(dx + 0.96, g + 0.02, -PORCH_D, 0.08, 2.3, 0.05, 0xf2ece0)
	box(dx - 0.08, g + 2.32, -PORCH_D, 1.12, 0.08, 0.05, 0xf2ece0)
	box(dx, g + 0.02, -PORCH_D + 0.004, 0.96, 2.3, 0.04, WOOD)
	for p in [[0.15, 0.95], [1.1, 2.1]]:
		for sx in [0.1, 0.52]:
			box(dx + sx, g + float(p[0]), -PORCH_D + 0.044, 0.34, float(p[1]) - float(p[0]), 0.015, WOOD_D)
	ball(Vector3(dx + 0.84, g + 1.05, -PORCH_D + 0.07), 0.028, 0xb89a50)
	box(dx - 0.1, g + 0.02, -PORCH_D + 0.01, 1.16, 0.06, 0.25, 0xe4e0d8)
	# pots on the floor by the door
	for px: float in [x0 + 0.25, x1 - 0.3]:
		drum(Vector3(px, g + 0.02, -PORCH_D + 0.35), 0.14, 0.1, 0.28, POT, 10)
		ball(Vector3(px, g + 0.42, -PORCH_D + 0.35), 0.2, LEAF, 0.8)
	# the arched gate at its mouth
	_cancela(Rect2(x0, g, x1 - x0, PORCH.size.y), -0.06, true)
	feet.append(g - _gx(PORCH.get_center().x))
	openings += 1

# ---------------- the brick floor over the street ----------------
## the band of brick on end at its foot, its underside over the street, its ends; the cables slung along it
func _vuelo() -> void:
	home()
	box(0.0, F1, FLY - 0.03, _ln, BAND, 0.06, "sardinel")
	pieces += 1
	quad(Vector3(0.0, F1, 0.0), Vector3(_ln, F1, 0.0), Vector3(_ln, F1, FLY + 0.03), Vector3(0.0, F1, FLY + 0.03), "sardinel", Vector3.DOWN)
	for e in [[0.004, Vector3.LEFT], [_ln - 0.004, Vector3.RIGHT]]:
		var ex: float = e[0]
		pieces += 1
		quad(Vector3(ex, F1, 0.0), Vector3(ex, F1, FLY), Vector3(ex, PARA, FLY), Vector3(ex, PARA, 0.0), "ladrillo", e[1])
	# the cables: slung from hook to hook along the band
	var hooks := [0.3, 2.8, 5.4, 8.1, _ln - 0.3]
	for i in range(hooks.size() - 1):
		var a: float = hooks[i]
		var b: float = hooks[i + 1]
		var seg := 6
		for k in range(seg):
			var t0 := float(k) / seg
			var t1 := float(k + 1) / seg
			var s0 := 0.18 * 4.0 * t0 * (1.0 - t0)
			var s1 := 0.18 * 4.0 * t1 * (1.0 - t1)
			bar(Vector3(lerpf(a, b, t0), F1 + 0.12 - s0, FLY + 0.05), Vector3(lerpf(a, b, t1), F1 + 0.12 - s1, FLY + 0.05), 0.025, 0.025, CABLE)

func _alto() -> void:
	face(Vector2(0.0, FLY), Vector2(_ln, FLY))
	var bd := BD
	masonry(0.0, _ln, F1 + BAND, PARA, [WL, WC, bd], [], "ladrillo", "ladrillo")
	box(0.0, CORN, 0.002, _ln, 0.18, 0.028, "sardinel")                            # the band of brick on end under the parapet
	# where the parapet stands out further, over the balcony's end
	var bx0: float = BOX[0]
	var bx1: float = BOX[1]
	var bo: float = BOX[2]
	box(bx0, TOPW, 0.004, bx1 - bx0, PARA - TOPW, bo - 0.004, "ladrillo")
	box(bx0 - 0.004, TOPW - 0.02, 0.006, bx1 - bx0 + 0.008, 0.06, bo + 0.014, "sardinel")
	box(bx0 - 0.02, PARA, -0.27, bx1 - bx0 + 0.04, 0.05, bo + 0.3, 0xd8d0c4)
	box(-0.004, PARA, -0.27, bx0 + 0.004 - 0.02, 0.05, 0.3, 0xd8d0c4)           # the coping
	box(bx1 + 0.02, PARA, -0.27, _ln - bx1 - 0.016, 0.05, 0.3, 0xd8d0c4)
	box(0.0, TOPW, -0.27, _ln, PARA - TOPW, 0.02, "ladrillo")                    # the parapet's back
	# the windows: brick sills on end under them
	for r: Rect2 in [WL, WC]:
		_ventana(r, 0.55 if r == WL else 0.4)
		box(r.position.x - 0.06, r.position.y - 0.12, 0.0, r.size.x + 0.12, 0.08, 0.05, "sardinel")
	# the balcony door, the long flat balcony, its iron railing
	_ventana(bd, 0.5, false)                  # no sill: it stands on the balcony
	var b0: float = BAL[0]
	var b1: float = BAL[1]
	var bo2: float = BAL[2]
	box(b0, FL - 0.12, 0.0, b1 - b0, 0.12, bo2, "sardinel")
	_baranda(b0, b1, FL, bo2 - 0.04, 0.95)
	balconies += 1
	# the railing over the parapet
	_baranda(0.3, _ln - 0.3, PARA + 0.05, -0.12, RAIL)
	home()

## an iron railing from x0 to x1 standing on y, `z` out, `tall`: posts, rails, bars, a row of rings near the top
func _baranda(x0: float, x1: float, y: float, z: float, tall: float) -> void:
	for px in [x0, x1 - 0.03]:
		box(px, y, z - 0.015, 0.03, tall, 0.03, BLACK)
	box(x0, y + tall - 0.03, z - 0.02, x1 - x0, 0.03, 0.04, BLACK)
	box(x0, y + 0.06, z - 0.01, x1 - x0, 0.02, 0.02, BLACK)
	box(x0, y + tall - 0.22, z - 0.01, x1 - x0, 0.016, 0.02, BLACK)
	var n := int((x1 - x0) / 0.12)
	for i in range(1, n):
		box(x0 + (x1 - x0) * i / n - 0.007, y + 0.08, z - 0.007, 0.014, tall - 0.3, 0.014, BLACK)
	var k := int((x1 - x0) / 0.24)
	for i in range(k):
		_rizo(x0 + (x1 - x0) * (i + 0.5) / k, y + tall - 0.12, z, 0.055)

# ---------------- the roof terrace and its awning ----------------
func _azotea(lid: Array) -> void:
	home()
	flat(PackedVector2Array(lid), TOPW, 0xb4aea4)
	# the awning: dark sheet on a steel frame, falling to the street, on posts behind the parapet
	var x0 := 0.9
	var x1 := _ln - 0.9
	var zf := FLY + 0.12
	var zb := -AWN_D
	for px: float in [x0, (x0 + x1) / 2.0, x1]:
		box(px - 0.04, TOPW, FLY - 0.42, 0.08, AWN_F - TOPW - 0.06, 0.08, STEEL)
		box(px - 0.04, TOPW, zb + 0.1, 0.08, AWN_B - TOPW - 0.06, 0.08, STEEL)
	bar(Vector3(x0 - 0.05, AWN_F - 0.03, FLY - 0.38), Vector3(x1 + 0.05, AWN_F - 0.03, FLY - 0.38), 0.07, 0.07, STEEL)
	bar(Vector3(x0 - 0.05, AWN_B - 0.03, zb + 0.14), Vector3(x1 + 0.05, AWN_B - 0.03, zb + 0.14), 0.07, 0.07, STEEL)
	var a := Vector3(x0 - 0.15, AWN_F, zf)
	var b := Vector3(x1 + 0.15, AWN_F, zf)
	var c := Vector3(x1 + 0.15, AWN_B, zb)
	var d := Vector3(x0 - 0.15, AWN_B, zb)
	var up := (c - b).cross(a - b).normalized()
	if up.y < 0.0:
		up = -up
	pieces += 1
	quad(a, b, c, d, SHEET, up)
	quad(a + Vector3(0, -0.006, 0), b + Vector3(0, -0.006, 0), c + Vector3(0, -0.006, 0), d + Vector3(0, -0.006, 0), SHEET_D, -up)
	var nr := int((x1 - x0 + 0.3) / 0.3)
	for i in range(nr + 1):                    # its ribs
		var t := float(i) / nr
		var px := lerpf(a.x, b.x, t)
		bar(Vector3(px, AWN_F + 0.018, zf), Vector3(px, AWN_B + 0.018, zb), 0.035, 0.03, SHEET_D)
	top_y = AWN_B

## a ring of iron bar standing in the plane z (a railing's or a gate's scroll), its middle at (cx, cy)
func _rizo(cx: float, cy: float, z: float, r: float) -> void:
	var n := 8
	for i in range(n):
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		bar(Vector3(cx + r * cos(a0), cy + r * sin(a0), z), Vector3(cx + r * cos(a1), cy + r * sin(a1), z), 0.014, 0.014, BLACK)
