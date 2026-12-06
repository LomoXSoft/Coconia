extends "res://scripts/obra.gd"
## The ochre house of the brown frames on the pedestrian Calle Real, east side, north of the yard walls of 14 A and
## 14 B (house real_16 of the map, Catastro 4292703VJ5649S, a house of 1900; the user, 1 December 2026: «Sí, sigue»).
## Element 24 of the street.
##
## Two floors of ochre render on a foot of chocolate brown that has fallen in patches down to the grey mortar (dirty
## stays dirty), every opening framed in a band of brown paint whose head rises to a shallow point. Below, from the
## north: a window behind a grille of bars with a band of rings, a vent, the green letter box, the house's door of two
## dark panelled leaves on a marble step, a second barred window, a patch of newer render, the meter's plate, and at the
## south end a pale door of metal and glass behind bars, set deep on its own step. Above: a wide window with a low rail
## of rings, a balcony on a thin slab with its railing, another wide window with its low rail; grey blinds half down.
## A brown band under the eaves, a range of old tiles that hips down to the yard at its south end; the cables come up
## from the yard wall at the south end and run north under the eaves.
##
## Sources: Street View of November 2024 from straight in front (a plane square to the view: one scale, 63.7 px to
## the metre, the openings to ±0.1 m), the same tilted up (the eaves), the Catastro's photo (the same front, older:
## the planter before the second window) and the user's captures of the yard wall (its south end). A dwelling: no
## business, no hours. Mine: how far each blind is down, the rings' count, the patches' outlines.
##
## Frame: origin at the north end of the front (the map's hd.o), +x along it southwards, +z out of it (west).

const HOUSE := "real_16"
const PLINTH := 1.05                       # the top of the brown foot
const F1 := 3.0                            # the first floor (the balcony's slab)
const TOP := 5.95                          # the wall's top, under the brown band and the eaves
const EAVE := 0.34
const RH := 2.3                            # half the depth of the range of tiles
const PITCH := 0.36
## below, from the north: [x0, x1, sill, head, kind]
const BELOW := [[0.53, 1.92, 0.58, 2.2, "ventana"], [3.56, 4.9, 0.0, 2.42, "puerta"], [6.36, 7.57, 0.63, 2.2, "ventana"], [9.14, 10.24, 0.0, 2.2, "metal"]]
## above: [x0, x1, sill over F1 (0: the balcony's door)]
const ABOVE := [[1.26, 2.98, 0.64], [4.95, 6.34, 0.0], [8.23, 9.89, 0.64]]
const HEAD2 := 4.98                        # the heads of the upper openings
const BALC := [4.3, 6.81]
const BAL_OUT := 0.5
const RAIL := 1.0
const POT := Vector2(7.0, 0.85)            # the planter before the second window (props.gd "maceton")
const FRAME_W := 0.18                      # the brown frames' bands

const OCRE := 0xd6c29a
const MARRON := 0x8c5a3a                   # the brown paint of the frames, the foot and the band under the eaves
const MARRON_D := 0x6e4430
const NEGRO := 0x1f2022
const ALU := 0xf0efe9                      # the white aluminium of the windows
const GLASS := 0x1f2a33
const BLIND := 0xa9a69e                    # the grey blinds
const BLIND_D := 0x8a877f
const DOOR := 0x3a2a22                     # the house's door, dark brown
const DOOR_L := 0x4a362b
const PALE := 0xbdb9ad                     # the south door's pale metal
const LOSA := 0xcdc8bc                     # the marble of the steps and the slab
const CABLE := 0x26272a
const FLAT := 0x8f8a80

var openings := 0
var balconies := 0
var grilles := 0
var rails := 0
var fits := false
var out_of := Vector2.ZERO
var grounds: Array = []
var feet: Array = []
var ridge_y := 0.0
var pot_at := Vector2.ZERO
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ocre":             # the ochre render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.82, 0.55)), 0.07)
		"parche":           # the newer render of the patch, a shade paler
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.87, 0.63)), 0.07)
		"mortero":          # the grey mortar where the brown foot fell
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.66, 0.64, 0.6)), 0.08)
		"zocalo":           # the brown foot, painted render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.58, 0.38, 0.25)), 0.06)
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
	for k in range(7):
		var h := MapData.height(spot(_ln * k / 6.0, 0.45))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02
	transform.origin.y = level
	W.add_child(self)
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds.append(ground(x, 0.4))
	var lid: Array = []
	var on_street: Array = []
	var found := 0
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var q := _here(p)
		var hit := false
		if p.distance_to(pa) < 0.05:
			hit = true
			q = Vector2.ZERO
		elif p.distance_to(pb) < 0.05:
			hit = true
			q = Vector2(_ln, 0.0)
		if hit:
			found += 1
		on_street.append(hit)
		lid.append(q)
	fits = found == 2
	var rn := lid.size()
	var skip: Array = []
	var south_back := Vector2(_ln, -4.0)          # the next corner of its south side, inwards
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
		if on_street[i] and (lid[i] as Vector2).x > _ln / 2.0:
			var nx: Vector2 = lid[(i + 1) % rn]
			if nx.distance_to(Vector2.ZERO) < 0.01:
				nx = lid[(i + rn - 1) % rn]
			south_back = nx
	ring_walls(lid, -1.5, TOP + 0.03, "ocre", skip)
	home()
	_frente()
	_alto()
	_tejado(lid, south_back)
	_cables()
	_esquina()
	home()
	_commit()
	pot_at = spot(POT.x, POT.y)
	var near := 99.0
	for e in W.extra_props:
		near = minf(near, pot_at.distance_to(e[1]))
	if near > 1.2:
		W.extra_props.append(["maceton", pot_at, 0.0, 1])      # (street furniture: props.gd, a car knocks it over)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

# ---------------- pieces ----------------
## the brown band round an opening: two jambs, a sill band (`sill`), a head whose top rises to a shallow point
func _marco(x0: float, x1: float, y0: float, y1: float, sill := true) -> void:
	var w := FRAME_W
	box(x0 - w, y0, 0.0, w, y1 - y0, 0.02, MARRON)
	box(x1, y0, 0.0, w, y1 - y0, 0.02, MARRON)
	if sill:
		box(x0 - w, y0 - 0.17, 0.0, x1 - x0 + 2.0 * w, 0.12, 0.025, MARRON)
	var a := x0 - w
	var b := x1 + w
	var m := (a + b) / 2.0
	var ht := 0.2
	box(a, y1, 0.0, b - a, ht, 0.02, MARRON)
	# its point: a flat triangle over the head, in the same paint
	var p0 := Vector3(a, y1 + ht, 0.02)
	var p1 := Vector3(b, y1 + ht, 0.02)
	var p2 := Vector3(m, y1 + ht + 0.07, 0.02)
	tri(p0, p1, p2, MARRON, Vector3(0, 0, 1))
	var q0 := Vector3(a, y1 + ht, 0.0)
	var q1 := Vector3(b, y1 + ht, 0.0)
	var q2 := Vector3(m, y1 + ht + 0.07, 0.0)
	quad(q0, q2, p2, p0, MARRON, Vector3(-0.07, b - m, 0).normalized())
	quad(q2, q1, p1, p2, MARRON, Vector3(0.07, b - m, 0).normalized())

## a window of white aluminium, two leaves, a grey roller blind `drop` of the way down
func _ventana(x0: float, x1: float, y0: float, y1: float, drop: float) -> void:
	window(Rect2(x0, y0, x1 - x0, y1 - y0), ALU, GLASS, 0)
	box(x0, y1 - 0.2, -0.23, x1 - x0, 0.197, 0.05, BLIND_D)           # the blind's box
	if drop > 0.01:
		var top := y1 - 0.2
		var d := (top - y0) * drop
		box(x0 + 0.01, top - d, -0.22, x1 - x0 - 0.02, d, 0.02, BLIND)
		var y := top - d + 0.05
		while y < top - 0.03:
			box(x0 + 0.01, y, -0.2, x1 - x0 - 0.02, 0.012, 0.008, BLIND_D)
			y += 0.07

## a ring of flat iron in the plane z, round (cx, cy)
func _anillo(c: Vector3, side: Vector3, r: float) -> void:
	for k in range(8):
		var a0 := TAU * k / 8.0
		var a1 := TAU * (k + 1) / 8.0
		bar(c + side * cos(a0) * r + Vector3(0, sin(a0) * r, 0), c + side * cos(a1) * r + Vector3(0, sin(a1) * r, 0), 0.012, 0.012, NEGRO)

## the grille of a ground-floor window, inside its frame: upright bars, flat bars across, a band of rings
func _reja(x0: float, x1: float, y0: float, y1: float) -> void:
	var z := 0.05
	var n := maxi(4, int(round((x1 - x0) / 0.11)))
	for k in range(n + 1):
		var x := lerpf(x0 + 0.02, x1 - 0.02, float(k) / n)
		box(x - 0.009, y0, z - 0.009, 0.018, y1 - y0, 0.018, NEGRO)
	var yr := lerpf(y0, y1, 0.48)
	for y: float in [y0 + 0.03, yr - 0.09, yr + 0.09, y1 - 0.03]:
		box(x0, y - 0.01, z - 0.012, x1 - x0, 0.02, 0.024, NEGRO)
	var m := maxi(2, int(round((x1 - x0) / 0.17)))
	for i in range(m):
		_anillo(Vector3(lerpf(x0, x1, (i + 0.5) / m), yr, z + 0.012), Vector3.RIGHT, 0.075)
	for x: float in [x0, x1]:                     # its ends into the jambs
		for y: float in [y0 + 0.03, y1 - 0.03]:
			box(x - 0.03, y - 0.012, -0.05, 0.03, 0.024, 0.1, NEGRO)
	grilles += 1

## the low rail of rings across an upper window, on its sill
func _antepecho(x0: float, x1: float, y0: float) -> void:
	var z := 0.09
	var h := 0.36
	for y: float in [y0 + 0.02, y0 + h]:
		box(x0 - 0.03, y - 0.012, z - 0.012, x1 - x0 + 0.06, 0.024, 0.024, NEGRO)
	var m := maxi(3, int(round((x1 - x0) / 0.15)))
	for i in range(m):
		_anillo(Vector3(lerpf(x0, x1, (i + 0.5) / m), y0 + 0.02 + (h - 0.02) / 2.0, z), Vector3.RIGHT, 0.075)
	for x: float in [x0 - 0.02, x1 + 0.02]:
		box(x - 0.012, y0, z - 0.012, 0.024, h + 0.012, 0.024, NEGRO)
		for y: float in [y0 + 0.02, y0 + h]:
			box(x - 0.012, y - 0.012, -0.02, 0.024, 0.024, z, NEGRO)
	rails += 1

# ---------------- the ground floor ----------------
func _frente() -> void:
	home()
	var holes: Array = []
	for q in BELOW:
		holes.append(Rect2(float(q[0]), float(q[2]), float(q[1]) - float(q[0]), float(q[3]) - float(q[2])))
	for q in ABOVE:
		holes.append(Rect2(float(q[0]), F1 + float(q[2]), float(q[1]) - float(q[0]), HEAD2 - F1 - float(q[2])))
	masonry(0.0, _ln, -1.5, TOP, holes, [], "ocre", "ocre")
	# the brown foot, broken by the two doors, and the grey where it fell
	var cuts: Array = []                          # (the windows come down into the foot as the doors do)
	for q in BELOW:
		cuts.append([float(q[0]) - 0.02, float(q[1]) + 0.02])
	var x := 0.0
	for c in cuts:
		_zocalo(x, c[0])
		x = c[1]
	_zocalo(x, _ln)
	for q in [[5.15, 6.2, 0.0, 0.55], [6.2, 8.0, 0.0, 0.42], [8.0, 9.0, 0.0, 0.85], [10.3, 11.3, 0.0, 0.5], [2.6, 3.1, 0.0, 0.3]]:
		var g := ground((q[0] + q[1]) / 2.0, 0.4)
		box(q[0], -1.5, 0.035, q[1] - q[0], 1.5 + g + q[3], 0.008, "mortero")
		# a ragged top: two steps down to each end
		box(q[0] + 0.1, g + q[3] - 0.01, 0.036, q[1] - q[0] - 0.2, 0.09, 0.008, "mortero")
	box(8.0, 1.3, 0.0, 1.0, 1.0, 0.006, "parche")                         # the patch of newer render
	box(8.2, ground(8.35, 0.4) + 0.19, 0.043, 0.32, 0.3, 0.02, 0x9a9890)  # the meter's plate
	box(2.04, ground(2.2, 0.4) + 0.11, 0.035, 0.31, 0.31, 0.01, 0x2a2826)  # the vent's grating, dark, on the foot
	for k in range(4):
		box(2.06 + k * 0.075, ground(2.2, 0.4) + 0.13, 0.045, 0.02, 0.27, 0.012, 0x5a5650)
	box(3.33, 1.68, 0.0, 0.31, 0.36, 0.12, 0x2f7a3a)                  # the green letter box
	box(3.36, 1.92, 0.12, 0.25, 0.025, 0.006, 0x1f4a26)
	var drops := [1.0, 0.0, 1.0, 0.0]
	for i in range(BELOW.size()):
		var q: Array = BELOW[i]
		var x0: float = q[0]
		var x1: float = q[1]
		var y0: float = q[2]
		var y1: float = q[3]
		var kind := String(q[4])
		if kind == "ventana":
			_marco(x0, x1, y0, y1, false)
			_ventana(x0, x1, y0, y1, float(drops[i]))
			box(x0 - 0.04, y0 - 0.06, 0.0, x1 - x0 + 0.08, 0.06, 0.07, LOSA)       # its sill
			_reja(x0, x1, y0, y1)
		elif kind == "puerta":
			_puerta(x0, x1, y1)
		else:
			_metal(x0, x1, y1)
		openings += 1

func _zocalo(x0: float, x1: float) -> void:
	if x1 - x0 < 0.02:
		return
	var g := ground((x0 + x1) / 2.0, 0.4)
	box(x0, -1.5, 0.0, x1 - x0, 1.5 + PLINTH + g, 0.035, "zocalo")

## the house's door: two leaves of dark wood with raised panels, on a step of marble
func _puerta(x0: float, x1: float, y1: float) -> void:
	var g := ground((x0 + x1) / 2.0, 0.4)
	var y0 := g + 0.12
	feet.append(y0 - g)
	var w := (x1 - x0) / 2.0
	for k in range(2):
		var a := x0 + k * w
		box(a + 0.01, y0, -DEEP + 0.04, w - 0.02, y1 - y0 - 0.005, 0.05, DOOR)
		for j in range(4):
			var py := y0 + 0.12 + j * (y1 - y0 - 0.2) / 4.0
			var ph := (y1 - y0 - 0.2) / 4.0 - 0.1
			box(a + 0.1, py, -DEEP + 0.09, w - 0.2, ph, 0.025, DOOR_L)
			box(a + 0.16, py + 0.06, -DEEP + 0.115, w - 0.32, ph - 0.12, 0.012, DOOR)
	box(x0 + w - 0.012, y0, -DEEP + 0.09, 0.024, y1 - y0 - 0.005, 0.03, NEGRO)
	for k in range(2):                                                   # two brass knobs
		drum(Vector3(x0 + w + (-0.12 if k == 0 else 0.12), y0 + 1.0, -DEEP + 0.09), 0.025, 0.025, 0.04, 0xc9a24a, 8)
	box(x0 - 0.39, -1.0, -DEEP, x1 - x0 + 0.42, 1.0 + y0 - 0.002, DEEP + 0.25, LOSA)   # the step, wider to the north

## the south door: two leaves of pale metal, glass behind upright bars above, panels below, set deep on a step
func _metal(x0: float, x1: float, y1: float) -> void:
	var g := ground((x0 + x1) / 2.0, 0.4)
	var y0 := g + 0.15
	feet.append(y0 - g)
	var z := -DEEP + 0.03
	var mid := 9.65
	for k in range(2):
		var a: float = x0 if k == 0 else mid
		var b: float = mid if k == 0 else x1
		var gl0 := y0 + 0.85
		var gl1 := y1 - 0.1
		box(a + 0.01, y0, z - 0.04, b - a - 0.02, gl0 - y0, 0.04, PALE)                 # its solid foot
		box(a + 0.01, gl1, z - 0.04, b - a - 0.02, y1 - 0.005 - gl1, 0.04, PALE)
		box(a + 0.01, gl0, z - 0.04, 0.06, gl1 - gl0, 0.04, PALE)
		box(b - 0.07, gl0, z - 0.04, 0.06, gl1 - gl0, 0.04, PALE)
		box(a + 0.07, gl0, z - 0.03, b - a - 0.14, gl1 - gl0, 0.01, GLASS)
		box(a + 0.06, gl0 - 0.04, z, b - a - 0.12, 0.04, 0.02, PALE)
		box(a + 0.06, gl1, z, b - a - 0.12, 0.04, 0.02, PALE)
		box(a + 0.06, gl0, z, 0.03, gl1 - gl0, 0.02, PALE)
		box(b - 0.09, gl0, z, 0.03, gl1 - gl0, 0.02, PALE)
		var n := maxi(2, int(round((b - a - 0.12) / 0.07)))
		for i in range(1, n):
			var x := lerpf(a + 0.08, b - 0.08, float(i) / n)
			box(x - 0.008, gl0, z + 0.005, 0.016, gl1 - gl0, 0.016, PALE)
		box(a + 0.1, y0 + 0.12, z, b - a - 0.2, 0.6, 0.012, 0xc9c6bc)    # the panel below
	box(mid - 0.01, y0, z, 0.02, y1 - y0 - 0.005, 0.03, 0xa9a69e)
	box(mid + 0.05, y0 + 1.0, z + 0.02, 0.04, 0.12, 0.02, 0x8a877f)    # the handle
	box(x0 - 0.06, -1.0, -DEEP, x1 - x0 + 0.5, 1.0 + y0 - 0.002, DEEP + 0.18, LOSA)   # its step, longer to the south

# ---------------- the first floor ----------------
func _alto() -> void:
	home()
	var drops := [0.55, 0.45, 0.5]
	for i in range(ABOVE.size()):
		var q: Array = ABOVE[i]
		var x0: float = q[0]
		var x1: float = q[1]
		var y0: float = F1 + float(q[2])
		_ventana(x0, x1, y0, HEAD2, float(drops[i]))
		if float(q[2]) > 0.0:
			_marco(x0, x1, y0, HEAD2, true)
			box(x0 - 0.03, y0 - 0.05, 0.0, x1 - x0 + 0.06, 0.05, 0.08, LOSA)
			_antepecho(x0, x1, y0)
		else:
			_marco(x0, x1, y0, HEAD2, false)
			_balcon(float(BALC[0]), float(BALC[1]))
		openings += 1

## the balcony: a thin slab with a moulded edge, its railing of bars with a band of rings
func _balcon(x0: float, x1: float) -> void:
	box(x0, F1 - 0.14 + 0.004, -0.03, x1 - x0, 0.14, BAL_OUT + 0.03, LOSA)
	box(x0 - 0.02, F1 - 0.18, BAL_OUT - 0.06, x1 - x0 + 0.04, 0.05, 0.08, LOSA)
	var z := BAL_OUT - 0.04
	var y_top := F1 + RAIL
	var runs := [[Vector3(x0 + 0.03, 0, 0.02), Vector3(x0 + 0.03, 0, z)], [Vector3(x0 + 0.03, 0, z), Vector3(x1 - 0.03, 0, z)],
		[Vector3(x1 - 0.03, 0, z), Vector3(x1 - 0.03, 0, 0.02)]]
	var yr := F1 + 0.62
	for q in runs:
		var p: Vector3 = q[0]
		var e: Vector3 = q[1]
		bar(p + Vector3(0, y_top, 0), e + Vector3(0, y_top, 0), 0.04, 0.02, NEGRO)
		bar(p + Vector3(0, F1 + 0.04, 0), e + Vector3(0, F1 + 0.04, 0), 0.02, 0.02, NEGRO)
		for y: float in [yr - 0.09, yr + 0.09]:
			bar(p + Vector3(0, y, 0), e + Vector3(0, y, 0), 0.014, 0.014, NEGRO)
		var run := p.distance_to(e)
		var n := maxi(1, int(round(run / 0.11)))
		for i in range(n + 1):
			var c := p.lerp(e, float(i) / n)
			box(c.x - 0.007, F1 + 0.04, c.z - 0.007, 0.014, RAIL - 0.04, 0.014, NEGRO)
		var m := maxi(1, int(round(run / 0.17)))
		for i in range(m):
			var c2 := p.lerp(e, (i + 0.5) / m)
			_anillo(c2 + Vector3(0, yr, 0), (e - p).normalized(), 0.075)
	balconies += 1

# ---------------- the eaves, the roof, the cables ----------------
func _at(a: Vector2, b: Vector2, z: float) -> Vector2:
	if absf(b.y - a.y) < 0.001:
		return Vector2(a.x, z)
	return Vector2(lerpf(a.x, b.x, (z - a.y) / (b.y - a.y)), z)

## The flat behind, the brown band under the eaves, a range of tiles along the front: its north end against the
## white house, its south end hipped down over the yard wall (no gable: the user's rule), eaves along that side too
func _tejado(lid: Array, south_back: Vector2) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(lid)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), FLAT, Vector3.UP)
	# the brown band under the eaves, a little proud, with a lip
	box(0.0, TOP - 0.22, 0.0, _ln, 0.22, 0.05, MARRON)
	box(0.0, TOP - 0.02, 0.0, _ln + 0.0, 0.05, 0.1, MARRON_D)
	var ze := EAVE
	var y0 := TOP + 0.03
	var yr := y0 + PITCH * RH
	ridge_y = yr
	var zr := ze - RH
	var zi := ze - 2.0 * RH
	var xs := _ln + EAVE                          # the eave's end over the yard
	var xr := xs - RH                             # where the hip meets the ridge
	var e0 := Vector2(0.0, ze)
	var e1 := Vector2(xs, ze)
	var t0 := Vector2(0.0, zr)
	var t1 := Vector2(xr, zr)
	var b0 := Vector2(0.0, zi)
	var b1 := Vector2(xs, zi)
	roof([_v(e0, y0), _v(e1, y0), _v(t1, yr), _v(t0, yr)])
	roof([_v(t0, yr), _v(t1, yr), _v(b1, y0), _v(b0, y0)])
	roof([_v(e1, y0), _v(b1, y0), _v(t1, yr)])               # the hip over the yard
	ridge(_v(t0, yr), _v(t1, yr))
	ridge(_v(e1, y0), _v(t1, yr))
	ridge(_v(b1, y0), _v(t1, yr))
	# the tiles' noses along the street and over the yard
	var x := 0.03
	while x < xs - 0.1:
		box(x, y0 - 0.06, ze - 0.06, 0.16, 0.09, 0.09, 0x9a6a4e)
		x += 0.2
	var z := ze - 0.1
	while z > zi + 0.1:
		box(xs - 0.06, y0 - 0.06, z - 0.16, 0.09, 0.09, 0.16, 0x9a6a4e)
		z -= 0.2
	# the eaves' undersides, white, along the front and over the yard; the south side's own brown band
	box(0.0, y0 - 0.04, 0.0, xs, 0.03, ze, LOSA)
	box(_ln, y0 - 0.04, zi, EAVE, 0.03, -zi, LOSA)
	face(Vector2(_ln, 0.0), south_back)
	var ls := Vector2(_ln, 0.0).distance_to(south_back)
	box(-0.05, TOP - 0.22, 0.0, minf(ls, 2.0 * RH) + 0.05, 0.22, 0.05, MARRON)
	home()

## the town's cables: up from the yard wall's at the south end, then north under the brown band
func _cables() -> void:
	home()
	var y := TOP - 0.3
	var low := 3.3
	var cz := -0.35
	var rk = W.get("real_corral")
	if rk != null:
		low = float(rk.TOPW) - 0.2 + (float(rk.level) - level)
	var xd := _ln - 0.32
	for k in range(2):
		var dz := 0.05 + k * 0.035
		bar(Vector3(_ln + 0.1, low + k * 0.03, cz + dz), Vector3(_ln + 0.1, low + k * 0.03, dz), 0.022, 0.022, CABLE)
		bar(Vector3(_ln + 0.1, low + k * 0.03, dz), Vector3(xd + k * 0.035, low + 0.15, dz), 0.022, 0.022, CABLE)
		bar(Vector3(xd + k * 0.035, low + 0.15, dz), Vector3(xd + k * 0.035, y, dz), 0.022, 0.022, CABLE)
		var n := maxi(1, int(round(xd / 2.5)))
		for i in range(n):
			var a := lerpf(xd, 0.0, float(i) / n)
			var b := lerpf(xd, 0.0, float(i + 1) / n)
			var m := (a + b) / 2.0
			bar(Vector3(a, y + k * 0.03, dz), Vector3(m, y - 0.06 + k * 0.03, dz), 0.022, 0.022, CABLE)
			bar(Vector3(m, y - 0.06 + k * 0.03, dz), Vector3(b, y + k * 0.03, dz), 0.022, 0.022, CABLE)
		for i in range(n + 1):
			box(lerpf(xd, 0.0, float(i) / n) - 0.02, y - 0.03, 0.0, 0.04, 0.1, 0.1, CABLE)
	for yy: float in [low + 0.5, (low + y) / 2.0, y - 0.3]:
		box(xd - 0.03, yy, 0.0, 0.1, 0.05, 0.1, CABLE)

## the brown foot turns the south corner on to the strip of its side the yard wall leaves bare
func _esquina() -> void:
	home()
	var g := ground(_ln - 0.1, -0.2)
	box(_ln - 0.02, -1.5, -0.36, 0.05, 1.5 + PLINTH + g, 0.359, "zocalo")
