extends "res://scripts/obra.gd"
## The white house of the pedestrian Calle Real, east side, between the corner house of the Salvador and the long new
## block (house real_10 of the map; the user, 1 December 2026: «La casa blanca»). Element 20 of the street.
##
## A house of 1992 in the old manner: two floors of white render on a foot of red brick, wooden eaves on rafters under
## a range of tiles. Below, from the north: a window behind an iron grille with a crest of scrolls, the house's wooden
## door, a bigger window behind a bigger grille. Above, over each of them, a balcony door framed in brown wood, a thin
## slab and a railing of wrought iron with a band of rings near its foot; the south balcony the widest.
##
## Sources: Street View of March 2013 (one oblique view of the whole front, one frontal of its south end), the
## photosphere of December 2020 from the crossing, the cadastre's front photo (tools/casas/4291703VJ5649S/fachada.jpg).
## Measured from the oblique view (the camera about 3.7 m off the wall): the openings to about ±0.2 m. A dwelling:
## no business, no hours. Mine: the crests' drawing, how far down each blind is.

const HOUSE := "real_10"
const PLINTH := 0.85                      # the top of the brick foot
const F1 := 3.25                          # the balconies' floor
const TOP := 6.3                          # the wall's top, under the eaves
const EAVE := 0.62                        # how far the eaves stand out
const RH := 2.4                           # half the depth of the range of tiles
const PITCH := 0.34
## the ground floor's openings, from the north end: [from, to, foot, head, what]
const BELOW := [[4.1, 5.1, 0.95, 2.35, "ventana"], [6.72, 7.78, 0.0, 2.35, "puerta"], [9.85, 11.05, 0.95, 2.4, "ventana"]]
## the first floor's balcony doors [from, to, head] and the balconies before them [from, to]
const ABOVE := [[4.1, 5.05, 2.15], [6.75, 7.75, 2.15], [9.95, 11.1, 2.3]]
const BALC := [[3.8, 5.35], [6.45, 8.05], [9.5, 11.55]]
const BAL_OUT := 0.45
const RAIL := 0.95
const BENCH := Vector2(4.4, 1.0)          # the bench before the north window, facing the street (Street View, 2013)
const BIN := Vector2(8.2, 1.2)            # the litter bin past the door

const WOOD := 0x6e4429                    # the frames and the lintels' brown wood
const WOOD_D := 0x4a2c1a
const DOOR := 0x7a3f24                    # the door's reddish brown
const NEGRO := 0x1f2022                   # the wrought iron
const GLASS := 0x1f2a33
const BLIND := 0x8a6440
const BLIND_D := 0x6a4a2e
const LOSA := 0xd9d4c8                    # the balconies' slabs
const RUST := 0x6e3a2a                    # the downpipe
const FLAT := 0x8f8a80

var openings := 0
var balconies := 0
var grilles := 0
var fits := false
var out_of := Vector2.ZERO
var grounds: Array = []
var ridge_y := 0.0
var props_near: Array = []                # how far the nearest other street furniture stands from the bench and the bin
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"cal":              # the white render, a little warm
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.96, 0.92)), 0.06)
		"ladrillo":         # the red brick of its foot
			m = _glow(Tex.mat("red_brick_03@0.9", Color(1.0, 0.92, 0.86)), 0.04)
		"medianera":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.86, 0.83, 0.77)), 0.2)
		"madera":           # the eaves' boards
			m = _glow(Tex.mat("brown_planks_03", Color(0.62, 0.44, 0.3)), 0.08)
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
	for x: float in [0.3, 6.4, 12.6]:
		grounds.append(ground(x, 0.4))
	var lid: Array = []
	var on_street: Array = []
	var found := 0
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var q := _here(p)
		var hit := false
		if p.distance_to(pa) < 0.35:
			hit = true
			q = Vector2.ZERO
		elif p.distance_to(pb) < 0.35:
			hit = true
			q = Vector2(_ln, 0.0)
		if hit:
			found += 1
		on_street.append(hit)
		lid.append(q)
	fits = found == 2
	var rn := lid.size()
	var skip: Array = []
	var ia := -1
	var ib := -1
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
		if on_street[i]:
			if (lid[i] as Vector2).x < _ln / 2.0:
				ia = i
			else:
				ib = i
	ring_walls(lid, -1.5, TOP + 0.03, "medianera", skip)
	home()
	_frente()
	_alto()
	var first := Vector2(0.0, -8.0)
	var last := Vector2(_ln, -8.0)
	if fits and ia >= 0 and ib >= 0:
		var na: Vector2 = lid[(ia + 1) % rn]
		if na.distance_to(lid[ib]) < 0.01:
			na = lid[(ia + rn - 1) % rn]
		var nb: Vector2 = lid[(ib + 1) % rn]
		if nb.distance_to(lid[ia]) < 0.01:
			nb = lid[(ib + rn - 1) % rn]
		if na.y < -1.0:
			first = na
		if nb.y < -1.0:
			last = nb
	_tejado(lid, first, last)
	home()
	_commit()
	# the bench and the bin of the street (props.gd: a car knocks them over); the bin only if none stands near
	var bench_at := spot(BENCH.x, BENCH.y)
	var bin_at := spot(BIN.x, BIN.y)
	var near_bench := 99.0
	var near_bin := 99.0
	for e in W.extra_props:
		near_bench = minf(near_bench, bench_at.distance_to(e[1]))
		near_bin = minf(near_bin, bin_at.distance_to(e[1]))
	props_near = [near_bench, near_bin]
	if near_bench > 1.5:
		W.extra_props.append(["bench", bench_at, atan2(out.x, out.y), 0])
	if near_bin > 1.5:
		W.extra_props.append(["bin", bin_at, atan2(out.x, out.y), 0])
	# what stops you: the whole house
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

## a frame of brown wood round an opening: two jambs and a lintel that runs a little past them
func _marco_madera(x0: float, x1: float, y0: float, y1: float) -> void:
	box(x0 - 0.1, y0, 0.0, 0.1, y1 - y0, 0.04, WOOD)
	box(x1, y0, 0.0, 0.1, y1 - y0, 0.04, WOOD)
	box(x0 - 0.18, y1, 0.0, x1 - x0 + 0.36, 0.17, 0.06, WOOD)
	box(x0 - 0.2, y1 + 0.17, 0.0, x1 - x0 + 0.4, 0.03, 0.08, WOOD_D)

## a roller blind part way down inside an opening (`drop` of its height)
func _persiana(x0: float, x1: float, y0: float, y1: float, drop: float) -> void:
	box(x0, y1 - 0.18, -0.23, x1 - x0, 0.177, 0.05, BLIND_D)
	if drop <= 0.01:
		return
	var top := y1 - 0.18
	var d := (top - y0) * drop
	box(x0, top - d, -0.23, x1 - x0, d, 0.02, BLIND)
	var y := top - d + 0.04
	while y < top - 0.03:
		box(x0, y, -0.21, x1 - x0, 0.014, 0.01, BLIND_D)
		y += 0.08

## a scroll of flat iron in the plane z: three quarters of a ring round (cx, cy), opening `turn`
func _voluta(cx: float, cy: float, r: float, z: float, turn: float) -> void:
	var n := 7
	for k in range(n):
		var a0 := turn + 1.5 * PI * k / n
		var a1 := turn + 1.5 * PI * (k + 1) / n
		var rr0 := r * (1.0 - 0.25 * k / n)
		var rr1 := r * (1.0 - 0.25 * (k + 1) / n)
		bar(Vector3(cx + cos(a0) * rr0, cy + sin(a0) * rr0, z), Vector3(cx + cos(a1) * rr1, cy + sin(a1) * rr1, z), 0.016, 0.012, NEGRO)

## The grille before a ground-floor window: a cage of square bars standing out from the wall, flat bars across, and
## on top a crest of scrolls round a little spike (Street View: both windows have one; the south one is the bigger).
func _reja(x0: float, x1: float, y0: float, y1: float) -> void:
	var a := x0 - 0.12
	var b := x1 + 0.12
	var lo := y0 - 0.08
	var hi := y1 + 0.08
	var z := 0.16
	var n := maxi(4, int(round((b - a) / 0.12)))
	for k in range(n + 1):
		var x := lerpf(a, b, float(k) / n)
		box(x - 0.009, lo, z - 0.009, 0.018, hi - lo, 0.018, NEGRO)
	for y: float in [lo, lerpf(lo, hi, 0.33), lerpf(lo, hi, 0.66), hi]:
		box(a - 0.01, y - 0.012, z - 0.012, b - a + 0.02, 0.024, 0.024, NEGRO)
	for x: float in [a, b]:                       # its two sides back to the wall
		for y: float in [lo, hi]:
			box(x - 0.012, y - 0.012, 0.0, 0.024, 0.024, z, NEGRO)
	# the crest: a pair of scrolls each side of the middle, a smaller pair outside, a spike between
	var m := (a + b) / 2.0
	var w := b - a
	_voluta(m - 0.13, hi + 0.13, 0.11, z, -PI / 2.0)
	_voluta(m + 0.13, hi + 0.13, 0.11, z, PI)
	_voluta(m - w * 0.33, hi + 0.08, 0.07, z, -PI / 2.0)
	_voluta(m + w * 0.33, hi + 0.08, 0.07, z, PI)
	bar(Vector3(a + 0.05, hi, z), Vector3(b - 0.05, hi, z), 0.02, 0.02, NEGRO)
	box(m - 0.01, hi, z - 0.01, 0.02, 0.36, 0.02, NEGRO)
	drum(Vector3(m, hi + 0.36, z), 0.03, 0.0, 0.09, NEGRO, 4)
	grilles += 1

# ---------------- the ground floor ----------------
func _frente() -> void:
	home()
	var holes: Array = []
	for q in BELOW:
		holes.append(Rect2(float(q[0]), float(q[2]), float(q[1]) - float(q[0]), float(q[3]) - float(q[2])))
	for q in ABOVE:
		holes.append(Rect2(float(q[0]), F1, float(q[1]) - float(q[0]), float(q[2])))
	masonry(0.0, _ln, -1.5, TOP, holes, [], "cal", "cal")
	# the brick foot, broken by the door, and its top course
	var d0: float = BELOW[1][0]
	var d1: float = BELOW[1][1]
	for q in [[0.0, d0 - 0.1], [d1 + 0.1, _ln]]:
		box(q[0], -1.5, 0.0, q[1] - q[0], 1.5 + PLINTH, 0.035, "ladrillo")
		box(q[0], PLINTH, 0.0, q[1] - q[0], 0.06, 0.06, "ladrillo")
	var drops := [0.75, 0.0, 0.55]
	for i in range(BELOW.size()):
		var q: Array = BELOW[i]
		var x0: float = q[0]
		var x1: float = q[1]
		var y0: float = q[2]
		var y1: float = q[3]
		_marco_madera(x0, x1, maxf(y0, 0.0), y1)
		if String(q[4]) == "puerta":
			_puerta(x0, x1, y1)
		else:
			window(Rect2(x0, y0, x1 - x0, y1 - y0), WOOD_D, GLASS, 1)
			_persiana(x0, x1, y0, y1, float(drops[i]))
			box(x0 - 0.06, y0 - 0.05, 0.0, x1 - x0 + 0.12, 0.05, 0.08, WOOD)       # its sill
			_reja(x0, x1, y0, y1)
		openings += 1
	drum(Vector3(_ln - 0.08, -0.3, 0.07), 0.045, 0.045, TOP + 0.3, RUST, 8)      # the downpipe at the south end

## the house's door: two leaves of reddish wood with raised panels, a step of stone, a knocker
func _puerta(x0: float, x1: float, y1: float) -> void:
	var w := (x1 - x0) / 2.0
	for k in range(2):
		var a := x0 + k * w
		box(a + 0.01, 0.02, -DEEP + 0.02, w - 0.02, y1 - 0.04, 0.05, DOOR)
		for j in range(3):
			var py := 0.25 + j * 0.68
			box(a + 0.09, py, -DEEP + 0.07, w - 0.18, 0.55, 0.02, 0x8a4a2c)
	box(x0 + w - 0.01, 0.02, -DEEP + 0.07, 0.02, y1 - 0.04, 0.02, WOOD_D)
	box(x0 + w - 0.12, 1.15, -DEEP + 0.09, 0.05, 0.1, 0.03, 0xc9a24a)
	box(x0 - 0.1, -0.3, 0.0, x1 - x0 + 0.2, 0.33, 0.12, 0xb9b4a8)              # the step

# ---------------- the first floor ----------------
func _alto() -> void:
	home()
	var drops := [0.4, 1.0, 0.25]
	for i in range(ABOVE.size()):
		var q: Array = ABOVE[i]
		var x0: float = q[0]
		var x1: float = q[1]
		var hh: float = q[2]
		window(Rect2(x0, F1, x1 - x0, hh), WOOD_D, GLASS, 1)
		_persiana(x0, x1, F1, F1 + hh, float(drops[i]))
		_marco_madera(x0, x1, F1, F1 + hh)
		_balcon(float(BALC[i][0]), float(BALC[i][1]))
		openings += 1

## a balcony: a thin slab with a moulded edge, and a railing of wrought iron: bars between a top rail and a foot
## rail, a band of little rings between two flat bars near its foot
func _balcon(x0: float, x1: float) -> void:
	box(x0, F1 - 0.1 + 0.004, -0.03, x1 - x0, 0.1, BAL_OUT + 0.03, LOSA)
	box(x0 - 0.02, F1 - 0.14, BAL_OUT - 0.06, x1 - x0 + 0.04, 0.05, 0.08, LOSA)
	var z := BAL_OUT - 0.04
	var y_top := F1 + RAIL
	var runs := [[Vector3(x0 + 0.03, 0, 0.02), Vector3(x0 + 0.03, 0, z)], [Vector3(x0 + 0.03, 0, z), Vector3(x1 - 0.03, 0, z)],
		[Vector3(x1 - 0.03, 0, z), Vector3(x1 - 0.03, 0, 0.02)]]
	for q in runs:
		var p: Vector3 = q[0]
		var e: Vector3 = q[1]
		bar(p + Vector3(0, y_top, 0), e + Vector3(0, y_top, 0), 0.04, 0.02, NEGRO)
		bar(p + Vector3(0, F1 + 0.04, 0), e + Vector3(0, F1 + 0.04, 0), 0.02, 0.02, NEGRO)
		for y: float in [F1 + 0.14, F1 + 0.34]:
			bar(p + Vector3(0, y, 0), e + Vector3(0, y, 0), 0.014, 0.014, NEGRO)
		var run := p.distance_to(e)
		var n := maxi(1, int(round(run / 0.12)))
		for i in range(n + 1):
			var c := p.lerp(e, float(i) / n)
			box(c.x - 0.007, F1 + 0.34, c.z - 0.007, 0.014, RAIL - 0.34, 0.014, NEGRO)
		var m := maxi(1, int(round(run / 0.2)))           # the rings between the two flat bars
		for i in range(m):
			var c2 := p.lerp(e, (i + 0.5) / m)
			var side := (e - p).normalized()
			for k in range(8):
				var a0 := TAU * k / 8.0
				var a1 := TAU * (k + 1) / 8.0
				var r := 0.085
				bar(c2 + side * cos(a0) * r + Vector3(0, F1 + 0.24 + sin(a0) * r, 0), c2 + side * cos(a1) * r + Vector3(0, F1 + 0.24 + sin(a1) * r, 0), 0.012, 0.012, NEGRO)
	balconies += 1

# ---------------- the eaves and the roof ----------------
func _at(a: Vector2, b: Vector2, z: float) -> Vector2:
	if absf(b.y - a.y) < 0.001:
		return Vector2(a.x, z)
	return Vector2(lerpf(a.x, b.x, (z - a.y) / (b.y - a.y)), z)

## The flat behind, the wooden eaves on their rafters over the street, a range of tiles along the front: its two ends
## stop at the party walls (both neighbours are taller: nothing of its ends shows)
func _tejado(lid: Array, north: Vector2, south: Vector2) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(lid)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), FLAT, Vector3.UP)
	box(0.0, TOP, -0.05, _ln, 0.05, EAVE + 0.05, "madera")                         # the boards over the rafters
	var n := int(round(_ln / 0.42))
	for k in range(n + 1):
		var x := lerpf(0.06, _ln - 0.06, float(k) / n)
		box(x - 0.04, TOP - 0.12, 0.0, 0.08, 0.12, EAVE - 0.04, WOOD_D)              # the rafters' ends
	box(0.01, TOP - 0.04, EAVE - 0.03, _ln - 0.02, 0.11, 0.06, WOOD)                      # the fascia
	var ze := EAVE + 0.03
	var y0 := TOP + 0.08
	var yr := y0 + PITCH * RH
	ridge_y = yr
	var ka := Vector2.ZERO
	var kb := Vector2(_ln, 0.0)
	var zr := ze - RH
	var zi := ze - 2.0 * RH
	var e0 := Vector2(0.0, ze)
	var e1 := Vector2(_ln, ze)
	var t0 := _at(ka, north, zr)
	var t1 := _at(kb, south, zr)
	var b0 := _at(ka, north, zi)
	var b1 := _at(kb, south, zi)
	roof([_v(e0, y0), _v(e1, y0), _v(t1, yr), _v(t0, yr)])
	roof([_v(t0, yr), _v(t1, yr), _v(b1, y0), _v(b0, y0)])
	ridge(_v(t0, yr), _v(t1, yr))
