extends "res://scripts/obra.gd"
## The big old house on the north-east corner of the pedestrian Calle Real with the Calle del Salvador (house real_14 of
## the map, Catastro 4292708VJ5649S; the user, 1 December 2026: «Sí, sigue», after the sweet shop's corner). Element 22
## of the street. Three tall floors of white render on a foot of grey stone, everything in wrought iron: its long front
## looks west on to the Calle Real (13.4 m), a chamfer (2.6 m) and its other front south on to the Salvador (10.5 m).
##
## On the Calle Real, from its north end: the house's tall door of two wooden leaves; two big windows behind grilles
## that stand out with a crest of scrolls; above, three balconies on the first floor, a small one and a long one with
## two French windows on the second. On the chamfer: a big window behind its crested grille; on the first floor a
## balcony closed in glass behind its iron rail; on the second a closed bay of cream panels under a striped awning,
## both turning the corner a little on to each front. On the Salvador: two narrow barred windows, a balcony over each,
## a long balcony over both on the second floor. A string course over the ground floor with the town's cables along
## it, a cornice, a range of tiles that turns the corner with hips at both ends. Over the low house of the east the
## party wall shows its brick where the render fell (dirty stays dirty).
##
## Sources: the Catastro's photo (tools/casas/4292708VJ5649S/fachada.jpg, the Calle Real front), the photospheres of
## February 2020 from the crossing (the chamfer and the Salvador), March 2019 from the north (the grilles' scrolls),
## Street View of November 2024 from the Salvador's east (that front and the party wall). The street lamp before the
## middle of the Calle Real front (farola_calle.gd, 6.5 m from its north end) fixes the openings there. Heights read
## from the chamfer's window (2.0 m tall): the first floor at 4.0, the second at 6.95, the eaves at 9.5. Mine: how far
## each blind is down, the scrolls' drawing. A dwelling: no business, no hours.
##
## Frame: origin at the north end of the Calle Real front, +x along it southwards, +z out of it (west, into the street).
## y = 0 the street before the chamfer. The chamfer and the Salvador are built in frames of their own.

const HOUSE := "real_14"
const P_N := Vector2(-74.11, -18.59)      # the Calle Real front: its north end...
const P_C1 := Vector2(-77.3, -5.56)       # ...where the chamfer begins...
const P_C2 := Vector2(-76.22, -3.22)      # ...where it ends and the Salvador front begins...
const P_E := Vector2(-65.97, -0.78)       # ...and where that ends, at the low house of the east
const PLINTH := 0.9                       # the top of the grey stone foot
const F1 := 4.0                           # the first floor
const F2 := 6.95                          # the second
const TOP := 9.5                          # the wall's top, under the cornice's last step
const EAVE := 0.45
const RH := 2.4                           # half the depth of the range of tiles
const PITCH := 0.34
const SILL := 1.0                        # the ground-floor windows: their sill and head over the street
const HEAD := 3.05
const BAL_OUT := 0.5
const BAY_ON := 0.55                      # the corner bays turn on to each front this far...
const BAY_OUT := 0.55                     # ...and stand out this far from the chamfer
## the Calle Real, from its north end
const DOOR := [0.85, 1.95]                # the house's door (head 3.0)
const R_WINS := [[3.95, 5.25], [9.25, 10.55]]
const R_UP1 := [1.4, 4.6, 9.9]            # the first floor's French windows (middles), a balcony each
const R_UP2_SMALL := 1.4                  # the second floor: a small balcony...
const R_UP2_LONG := [3.85, 10.65]         # ...and a long one with two French windows
const R_UP2 := [4.6, 9.9]
## the chamfer: its big window, from its south end along it
const C_WIN := [0.5, 2.08]
## the Salvador, from the chamfer's end eastwards
const S_WINS := [[5.2, 6.05], [8.65, 9.5]]
const S_UP2_LONG := [4.75, 9.95]

const LOSA := 0xe6e2d8                    # the slabs and the mouldings
const NEGRO := 0x1f2022                   # the wrought iron
const WOOD := 0x5a3a24
const WOOD_D := 0x3a2618
const GLASS := 0x1f2a33
const BLIND := 0x7a5636                   # the wooden blinds
const BLIND_D := 0x5a3e26
const LACE := 0xece8de                    # the lace curtains behind the glass
const ALU_D := 0x3a3b3d                   # the dark frames of the glazed balcony
const CREAM := 0xe0d2ac                   # the closed bay's panels
const BEIGE := 0xcdb88a                   # its blinds
const GREEN := 0x2f7a4a                   # its awning's stripes
const CABLE := 0x26272a
const FLAT := 0x8f8a80

var openings := 0                         # the windows and doors of its fronts
var balconies := 0
var grilles := 0
var bays := 0
var fits := false
var out_of := Vector2.ZERO
var grounds: Array = []
var feet: Array = []
var ridge_y := 0.0
var kC1: Vector2                          # the corners of the fronts in this frame
var kC2: Vector2
var kE: Vector2
var fl: Array = []                        # the line of the fronts: north end, chamfer, east end
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"cal":              # the white render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.95, 0.95, 0.91)), 0.08)
		"piedra":           # the grey stone of its foot
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.6, 0.59, 0.56)), 0.1)
		"ladrillo":         # the brick of the party wall where the render fell
			m = _glow(Tex.mat("red_brick_03@0.9", Color(0.95, 0.82, 0.72)), 0.04)
		"vidrio":           # the glazed balcony: glass with the curtains behind it, pale
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.62, 0.66, 0.68)
			gm.roughness = 0.12
			gm.metallic_specular = 0.7
			m = gm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (P_C1 - P_N).normalized()
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(P_N.x, 0.0, P_N.y))
	_ln = P_N.distance_to(P_C1)
	kC1 = Vector2(_ln, 0.0)
	kC2 = _here(P_C2)
	kE = _here(P_E)
	var dc := (kC2 - kC1).normalized()
	var before := (kC1 + kC2) / 2.0 + Vector2(-dc.y, dc.x) * 0.45
	level = MapData.height(spot(before.x, before.y)) + 0.02      # the floor: the street before the chamfer
	transform.origin.y = level
	W.add_child(self)
	fl = [Vector2.ZERO, kC1, kC2, kE]
	var outline: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var on_street: Array = []
	var found := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var hit := false
		for s: Vector2 in [P_N, P_C1, P_C2, P_E]:
			if p.distance_to(s) < 0.05:
				hit = true
		if hit:
			found += 1
		on_street.append(hit)
		outline.append(_here(p))
	fits = found == 4
	var rn := outline.size()
	var skip: Array = []
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
	ring_walls(outline, -1.5, TOP + 0.03, "cal", skip)
	home()
	for q: Vector2 in [Vector2(0.6, 0.4), Vector2(_ln * 0.5, 0.4), Vector2(_ln - 0.4, 0.4), before]:
		grounds.append(ground(q.x, q.y))
	var sd := (kE - kC2).normalized()
	for t: float in [0.3, 0.7]:
		var q: Vector2 = kC2.lerp(kE, t) + Vector2(-sd.y, sd.x) * 0.4
		grounds.append(ground(q.x, q.y))
	_calle_real()
	_chaflan()
	_salvador()
	_molduras()
	_cierre()
	_mirador()
	_medianera(outline)
	_tejado(outline)
	_commit()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(outline)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

## how high the town's ground is under a spot of the front being built (its own frame)
func _g(x: float, z: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return ground(p.x, p.z)

# ---------------- pieces ----------------
## a frame of render round an opening, standing out of the wall a little; `top` a lintel a little wider
func _recercado(r: Rect2, top := true) -> void:
	box(r.position.x - 0.13, r.position.y, 0.0, 0.13, r.size.y, 0.03, LOSA)
	box(r.end.x, r.position.y, 0.0, 0.13, r.size.y, 0.03, LOSA)
	if top:
		box(r.position.x - 0.18, r.end.y, 0.0, r.size.x + 0.36, 0.16, 0.045, LOSA)
		box(r.position.x - 0.21, r.end.y + 0.16, 0.0, r.size.x + 0.42, 0.04, 0.07, LOSA)

## a roller blind of wood part way down inside an opening (`drop` of its height), lace behind the glass below it
func _persiana(r: Rect2, drop: float) -> void:
	box(r.position.x, r.end.y - 0.18, -0.23, r.size.x, 0.177, 0.05, BLIND_D)
	var top := r.end.y - 0.18
	var d := (top - r.position.y) * drop
	if d > 0.01:
		box(r.position.x, top - d, -0.23, r.size.x, d, 0.02, BLIND)
		var y := top - d + 0.04
		while y < top - 0.03:
			box(r.position.x, y, -0.21, r.size.x, 0.014, 0.01, BLIND_D)
			y += 0.08
	if top - d > r.position.y + 0.3:
		box(r.position.x + 0.08, r.position.y + 0.08, -0.255, r.size.x - 0.16, top - d - r.position.y - 0.1, 0.006, LACE)

## a window or a French window of brown wood in its hole, its blind, its lace
func _hueco(r: Rect2, drop: float) -> void:
	window(r, WOOD_D, GLASS, 1)
	_persiana(r, drop)
	openings += 1

## a scroll of flat iron: three quarters of a ring round the point `s` along the run (p, dir) and `yc` up, opening
## `turn`, drawn in the run's own upright plane
func _voluta(p: Vector3, dir: Vector3, s: float, yc: float, r: float, turn: float) -> void:
	var n := 7
	for k in range(n):
		var a0 := turn + 1.5 * PI * k / n
		var a1 := turn + 1.5 * PI * (k + 1) / n
		var r0 := r * (1.0 - 0.28 * k / n)
		var r1 := r * (1.0 - 0.28 * (k + 1) / n)
		bar(p + dir * (s + cos(a0) * r0) + Vector3(0, yc + sin(a0) * r0, 0), p + dir * (s + cos(a1) * r1) + Vector3(0, yc + sin(a1) * r1, 0), 0.016, 0.012, NEGRO)

## A run of wrought-iron rail from p to e (feet at y): a flat top rail, a foot rail, upright bars, and near its foot a
## band of scrolls back to back between two flat bars (the photos' balconies)
func _baranda(p: Vector3, e: Vector3, y: float, h := 0.95) -> void:
	var dir := (e - p).normalized()
	var run := p.distance_to(e)
	bar(p + Vector3(0, y + h, 0), e + Vector3(0, y + h, 0), 0.045, 0.02, NEGRO)
	bar(p + Vector3(0, y + 0.04, 0), e + Vector3(0, y + 0.04, 0), 0.02, 0.02, NEGRO)
	for yy: float in [y + 0.08, y + 0.36]:
		bar(p + Vector3(0, yy, 0), e + Vector3(0, yy, 0), 0.014, 0.012, NEGRO)
	var n := maxi(1, int(round(run / 0.11)))
	for i in range(n + 1):
		var c := p.lerp(e, float(i) / n)
		box(c.x - 0.007, y + 0.36, c.z - 0.007, 0.014, h - 0.36, 0.014, NEGRO)
	var m := maxi(1, int(round(run / 0.32)))
	var w := run / m
	for i in range(m):
		var s := (i + 0.5) * w
		_voluta(p, dir, s - w * 0.24, y + 0.22, 0.075, 0.0)
		_voluta(p, dir, s + w * 0.24, y + 0.22, 0.075, PI)

## a balcony on the front being built: a slab with a moulded edge from x0 to x1 at the floor y, its rail on three sides
func _balcon(x0: float, x1: float, y: float) -> void:
	box(x0, y - 0.124, -0.03, x1 - x0, 0.12, BAL_OUT + 0.03, LOSA)
	box(x0 - 0.02, y - 0.17, BAL_OUT - 0.07, x1 - x0 + 0.04, 0.05, 0.09, LOSA)
	var z := BAL_OUT - 0.04
	for q in [[Vector3(x0 + 0.03, 0, 0.02), Vector3(x0 + 0.03, 0, z)], [Vector3(x0 + 0.03, 0, z), Vector3(x1 - 0.03, 0, z)], [Vector3(x1 - 0.03, 0, z), Vector3(x1 - 0.03, 0, 0.02)]]:
		_baranda(q[0], q[1], y)
	balconies += 1

## The grille before a ground-floor window: a cage of square bars standing out from the wall, flat bars across, a
## band of hearts of scrolls at mid height, and on top a crest of scrolls round a little spike
func _reja(r: Rect2) -> void:
	var a := r.position.x - 0.12
	var b := r.end.x + 0.12
	var lo := r.position.y - 0.08
	var hi := r.end.y + 0.08
	var z := 0.16
	var n := maxi(4, int(round((b - a) / 0.13)))
	for k in range(n + 1):
		var x := lerpf(a, b, float(k) / n)
		box(x - 0.009, lo, z - 0.009, 0.018, hi - lo, 0.018, NEGRO)
	var mid := lerpf(lo, hi, 0.55)
	for y: float in [lo, mid - 0.12, mid + 0.12, hi]:
		box(a - 0.01, y - 0.012, z - 0.012, b - a + 0.02, 0.024, 0.024, NEGRO)
	for x: float in [a, b]:
		for y: float in [lo, hi]:
			box(x - 0.012, y - 0.012, 0.0, 0.024, 0.024, z, NEGRO)
	var p := Vector3(a, 0.0, z)
	var dir := Vector3(1, 0, 0)
	for k in range(n):                                    # (the hearts: two scrolls in each space between the bars)
		var s := (k + 0.5) * (b - a) / n
		_voluta(p, dir, s - 0.03, mid + 0.02, 0.05, 0.0)
		_voluta(p, dir, s + 0.03, mid + 0.02, 0.05, PI * 0.5)
	var m := (a + b) / 2.0 - a
	var w := b - a
	_voluta(p, dir, m - 0.14, hi + 0.14, 0.12, -PI / 2.0)
	_voluta(p, dir, m + 0.14, hi + 0.14, 0.12, PI)
	_voluta(p, dir, m - w * 0.34, hi + 0.08, 0.075, -PI / 2.0)
	_voluta(p, dir, m + w * 0.34, hi + 0.08, 0.075, PI)
	box(a + m - 0.01, hi, z - 0.01, 0.02, 0.38, 0.02, NEGRO)
	drum(Vector3(a + m, hi + 0.38, z), 0.03, 0.0, 0.09, NEGRO, 4)
	grilles += 1

## a ground-floor window: its hole in render, wood and glass, blind, lace, a sill of stone, its grille
func _ventana_baja(r: Rect2, drop: float) -> void:
	_hueco(r, drop)
	_recercado(r)
	box(r.position.x - 0.16, r.position.y - 0.06, 0.0, r.size.x + 0.32, 0.06, 0.1, LOSA)
	_reja(r)
	box(r.get_center().x - 0.22, 0.12 + _g(r.get_center().x, 0.4), 0.041, 0.44, 0.22, 0.012, 0x2a2b2d)   # (the cellar's vent below it)

## a French window of the floors above with its frame of render
func _balconera(cx: float, y: float, w: float, h: float, drop: float) -> Rect2:
	var r := Rect2(cx - w / 2.0, y, w, h)
	_hueco(r, drop)
	_recercado(r)
	return r

## the grey stone foot along a front, broken by the openings that come down to the street
func _zocalo(x0: float, x1: float, cuts: Array) -> void:
	var x := x0
	var runs: Array = []
	for c: Vector2 in cuts:
		if c.x > x + 0.01:
			runs.append(Vector2(x, c.x))
		x = maxf(x, c.y)
	if x < x1 - 0.01:
		runs.append(Vector2(x, x1))
	for q: Vector2 in runs:
		var g := _g((q.x + q.y) / 2.0, 0.4)
		box(q.x, -1.5, 0.0, q.y - q.x, 1.5 + PLINTH + g, 0.04, "piedra")
		box(q.x, PLINTH + g, 0.0, q.y - q.x, 0.05, 0.06, "piedra")

## the town's cables along a front, sagging a little between their clamps
func _cables(x0: float, x1: float, y: float) -> void:
	var n := maxi(1, int(round((x1 - x0) / 2.5)))
	for i in range(n):
		var a := lerpf(x0, x1, float(i) / n)
		var b := lerpf(x0, x1, float(i + 1) / n)
		var m := (a + b) / 2.0
		for k in range(2):
			var dz := 0.05 + k * 0.035
			bar(Vector3(a, y + k * 0.03, dz), Vector3(m, y - 0.06 + k * 0.03, dz), 0.022, 0.022, CABLE)
			bar(Vector3(m, y - 0.06 + k * 0.03, dz), Vector3(b, y + k * 0.03, dz), 0.022, 0.022, CABLE)
		box(a - 0.02, y - 0.03, 0.0, 0.04, 0.1, 0.1, CABLE)

# ---------------- the Calle Real ----------------
func _calle_real() -> void:
	var ln := face(Vector2.ZERO, kC1)
	var dg := _g((DOOR[0] + DOOR[1]) / 2.0, 0.4)
	var door := Rect2(DOOR[0], dg + 0.03, DOOR[1] - DOOR[0], 3.0 - 0.03)
	feet.append(door.position.y - dg)
	var holes: Array = [door]
	var wins: Array = []
	for q in R_WINS:
		var g := _g((q[0] + q[1]) / 2.0, 0.4)
		wins.append(Rect2(q[0], SILL + g, q[1] - q[0], HEAD - SILL))
	holes.append_array(wins)
	var ups: Array = []
	for c: float in R_UP1:
		ups.append(Rect2(c - 0.5, F1, 1.0, 2.35))
	ups.append(Rect2(R_UP2_SMALL - 0.45, F2, 0.9, 2.2))
	for c: float in R_UP2:
		ups.append(Rect2(c - 0.5, F2, 1.0, 2.2))
	holes.append_array(ups)
	masonry(0.0, ln, -1.5, TOP, holes, [], "cal", "cal")
	_zocalo(0.0, ln - BAY_ON, [Vector2(door.position.x - 0.14, door.end.x + 0.14)])
	_zocalo(ln - BAY_ON, ln, [])
	# the house's door: two tall leaves of brown wood with panels, a step of stone, a knocker
	var w := door.size.x / 2.0
	for k in range(2):
		var a := door.position.x + k * w
		box(a + 0.01, door.position.y, -DEEP + 0.02, w - 0.02, door.size.y - 0.02, 0.05, WOOD)
		for j in range(3):
			box(a + 0.09, door.position.y + 0.25 + j * 0.9, -DEEP + 0.07, w - 0.18, 0.72, 0.02, 0x6a4630)
	box(door.position.x + w - 0.01, door.position.y, -DEEP + 0.07, 0.02, door.size.y - 0.02, 0.02, WOOD_D)
	box(door.position.x + w - 0.13, door.position.y + 1.25, -DEEP + 0.09, 0.05, 0.1, 0.03, 0xc9a24a)
	box(door.position.x - 0.1, -1.5, 0.0, door.size.x + 0.2, 1.5 + door.position.y - 0.005, 0.14, "piedra")
	_recercado(door)
	openings += 1
	var drops := [0.55, 0.35, 0.8, 0.2, 0.6, 1.0, 0.45]
	for i in range(wins.size()):
		_ventana_baja(wins[i], float(drops[i]))
	# the first floor: a French window and a balcony over each opening below
	for i in range(R_UP1.size()):
		var c: float = R_UP1[i]
		_balconera(c, F1, 1.0, 2.35, float(drops[(i + 2) % drops.size()]))
		_balcon(c - 0.85, c + 0.85, F1)
	# the second: a small balcony over the door, a long one over the two windows
	_balconera(R_UP2_SMALL, F2, 0.9, 2.2, 0.5)
	_balcon(R_UP2_SMALL - 0.7, R_UP2_SMALL + 0.7, F2)
	for i in range(R_UP2.size()):
		_balconera(R_UP2[i], F2, 1.0, 2.2, float(drops[(i + 5) % drops.size()]))
	_balcon(R_UP2_LONG[0], R_UP2_LONG[1], F2)
	_cables(0.0, ln - BAY_ON - 0.05, F1 - 0.5)
	home()

# ---------------- the chamfer ----------------
func _chaflan() -> void:
	var ln := face(kC1, kC2)
	var g := _g((C_WIN[0] + C_WIN[1]) / 2.0, 0.4)
	var r := Rect2(C_WIN[0], SILL + g, C_WIN[1] - C_WIN[0], HEAD - SILL)
	masonry(0.0, ln, -1.5, TOP, [r], [], "cal", "cal")
	_zocalo(0.0, ln, [])
	_ventana_baja(r, 0.5)
	home()

# ---------------- the Salvador ----------------
func _salvador() -> void:
	var ln := face(kC2, kE)
	var holes: Array = []
	var wins: Array = []
	for q in S_WINS:
		var g := _g((q[0] + q[1]) / 2.0, 0.4)
		wins.append(Rect2(q[0], SILL + g, q[1] - q[0], HEAD + 0.05 - SILL))
	holes.append_array(wins)
	var ups: Array = []
	for q in S_WINS:
		var c: float = (q[0] + q[1]) / 2.0
		ups.append(Rect2(c - 0.45, F1, 0.9, 2.3))
		ups.append(Rect2(c - 0.45, F2, 0.9, 2.2))
	ups.append(Rect2(1.6, F1 + 0.95, 0.8, 1.2))          # (a small window on each floor past the corner bays)
	ups.append(Rect2(1.6, F2 + 0.9, 0.8, 1.2))
	holes.append_array(ups)
	masonry(0.0, ln, -1.5, TOP, holes, [], "cal", "cal")
	_zocalo(0.0, ln, [])
	var drops := [0.7, 0.3, 0.9, 0.15, 0.5, 0.65]
	for i in range(wins.size()):
		_ventana_baja(wins[i], float(drops[i]))
	for i in range(S_WINS.size()):
		var q: Array = S_WINS[i]
		var c: float = (q[0] + q[1]) / 2.0
		_balconera(c, F1, 0.9, 2.3, float(drops[(i + 2) % drops.size()]))
		_balcon(c - 0.75, c + 0.75, F1)
		_balconera(c, F2, 0.9, 2.2, float(drops[(i + 4) % drops.size()]))
	_balcon(S_UP2_LONG[0], S_UP2_LONG[1], F2)
	for y: float in [F1 + 0.95, F2 + 0.9]:
		var r := Rect2(1.6, y, 0.8, 1.2)
		_hueco(r, 0.6)
		_recercado(r)
		box(r.position.x - 0.1, r.position.y - 0.05, 0.0, r.size.x + 0.2, 0.05, 0.08, LOSA)
	box(ln - 0.75, 0.28 + _g(ln - 0.6, 0.4), 0.041, 0.3, 0.22, 0.012, 0x2a2b2d)      # (a vent near the east end)
	_cables(BAY_ON + 0.05, ln, F1 - 0.5)
	home()

# ---------------- what runs round the three fronts ----------------
## a body standing out of the walls along the line `outer` from y0 to y1, with its lids (1: below, 2: above), closed
## along the wall through `back`
func _cuerpo(outer: Array, back: Array, y0: float, y1: float, key, lids := 3) -> void:
	for i in range(outer.size() - 1):
		var a: Vector2 = outer[i]
		var b: Vector2 = outer[i + 1]
		if a.distance_to(b) < 0.002:
			continue
		var d := (b - a).normalized()
		quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), key, Vector3(-d.y, 0.0, d.x))
	if lids == 0:
		return
	var poly := PackedVector2Array()
	for q: Vector2 in outer:
		poly.append(q)
	for q: Vector2 in back:
		poly.append(q)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		if lids & 1:
			tri(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(c.x, y0, c.y), key, Vector3.DOWN)
		if lids & 2:
			tri(Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3(c.x, y1, c.y), key, Vector3.UP)

## A line of points moved `off` to the left of its way (where a front looks), its corners mitred; the ends move
## squarely.
func _paralela(p: Array, off: float) -> Array:
	var n := p.size()
	var from: Array = []
	var dirs: Array = []
	for i in range(n - 1):
		var d: Vector2 = ((p[i + 1] as Vector2) - (p[i] as Vector2)).normalized()
		dirs.append(d)
		from.append((p[i] as Vector2) + Vector2(-d.y, d.x) * off)
	var res: Array = []
	for i in range(n):
		var q: Vector2 = from[mini(i, n - 2)]
		if i == n - 1:
			q = (from[n - 2] as Vector2) + (dirs[n - 2] as Vector2) * (p[n - 1] as Vector2).distance_to(p[n - 2])
		elif i > 0:
			var hit = Geometry2D.line_intersects_line(from[i - 1], dirs[i - 1], from[i], dirs[i])
			if hit != null:
				q = hit
		res.append(q)
	return res

## the line of the fronts moved `off` out, closed back to the wall at both ends (for _cuerpo), and the wall behind it
func _banda(off: float) -> Array:
	var o: Array = [fl[0]]
	o.append_array(_paralela(fl, off))
	o.append(fl[3])
	return o

func _back() -> Array:
	return [fl[3], fl[2], fl[1], fl[0]]

## the string course over the ground floor and the cornice under the eaves, round the three fronts
func _molduras() -> void:
	home()
	_cuerpo(_banda(0.06), _back(), F1 - 0.34, F1 - 0.2, LOSA, 3)
	_cuerpo(_banda(0.035), _back(), F1 - 0.2, F1 - 0.17, LOSA, 2)
	_cuerpo(_banda(0.07), _back(), TOP - 0.32, TOP - 0.2, LOSA, 1)          # (each step of the cornice wider than the one below: its bottom shows, the top of the lower one is hidden)
	_cuerpo(_banda(0.14), _back(), TOP - 0.2, TOP - 0.08, LOSA, 1)
	_cuerpo(_banda(0.22), _back(), TOP - 0.08, TOP - 0.02, LOSA, 1)

# ---------------- the corner bays ----------------
## the plan of a corner bay: from a point BAY_ON along the Calle Real before the corner, out `off` round the chamfer,
## back to a point BAY_ON along the Salvador; and the wall behind it
func _planta(off: float) -> Array:
	var a: Vector2 = kC1 - Vector2(BAY_ON, 0.0)
	var b: Vector2 = kC2 + (kE - kC2).normalized() * BAY_ON
	var o: Array = [a]
	o.append_array(_paralela([a, kC1, kC2, b], off))
	o.append(b)
	return o

func _planta_back() -> Array:
	var a: Vector2 = kC1 - Vector2(BAY_ON, 0.0)
	var b: Vector2 = kC2 + (kE - kC2).normalized() * BAY_ON
	return [b, kC2, kC1, a]

## the iron rail round a bay's line `off` out, feet at y (its runs, the returns to the wall included)
func _baranda_planta(off: float, y: float) -> void:
	var o: Array = _planta(off)
	for i in range(o.size() - 1):
		var a: Vector2 = o[i]
		var b: Vector2 = o[i + 1]
		if a.distance_to(b) > 0.05:
			_baranda(_v(a, 0.0), _v(b, 0.0), y)

## The first floor round the chamfer: a balcony closed in glass (dark frames, pale glass with the curtains behind
## it) standing behind its iron rail on a moulded slab
func _cierre() -> void:
	home()
	var back := _planta_back()
	_cuerpo(_planta(BAY_OUT + 0.05), back, F1 - 0.15, F1, LOSA, 2)
	_cuerpo(_planta(BAY_OUT + 0.08), back, F1 - 0.22, F1 - 0.15, LOSA, 3)
	_baranda_planta(BAY_OUT, F1)
	var g: Array = _planta(BAY_OUT - 0.12)
	_cuerpo(g, back, F1 + 0.02, F1 + 2.45, "vidrio", 0)
	_cuerpo(_planta(BAY_OUT - 0.1), back, F1 + 2.45, F1 + 2.56, ALU_D, 3)
	for i in range(1, g.size() - 1):                      # its posts at each corner of the glass
		var v: Vector2 = g[i]
		box(v.x - 0.03, F1 + 0.02, v.y - 0.03, 0.06, 2.43, 0.06, ALU_D)
	for i in range(1, g.size() - 2):                      # a middle post and a rail across each long pane
		var a: Vector2 = g[i]
		var b: Vector2 = g[i + 1]
		if a.distance_to(b) > 1.2:
			var m := (a + b) / 2.0
			box(m.x - 0.02, F1 + 0.02, m.y - 0.02, 0.04, 2.43, 0.04, ALU_D)
		bar(_v(a, F1 + 1.05), _v(b, F1 + 1.05), 0.035, 0.035, ALU_D)
	bays += 1

## The second floor round the chamfer: a closed bay on its slab, a foot of cream panels, a band of beige blinds in
## their frames, a cap, and a striped awning of green and white sloping out over it under the eaves
func _mirador() -> void:
	home()
	var back := _planta_back()
	_cuerpo(_planta(BAY_OUT + 0.05), back, F2 - 0.15, F2, LOSA, 2)
	_cuerpo(_planta(BAY_OUT + 0.08), back, F2 - 0.22, F2 - 0.15, LOSA, 3)
	_cuerpo(_planta(BAY_OUT - 0.05), back, F2, F2 + 0.85, CREAM, 0)
	_cuerpo(_planta(BAY_OUT - 0.02), back, F2 + 0.85, F2 + 0.9, LOSA, 0)
	_cuerpo(_planta(BAY_OUT - 0.08), back, F2 + 0.9, F2 + 1.95, BEIGE, 0)
	_cuerpo(_planta(BAY_OUT), back, F2 + 1.95, F2 + 2.05, LOSA, 3)
	var g: Array = _planta(BAY_OUT - 0.06)
	for i in range(1, g.size() - 1):
		var v: Vector2 = g[i]
		box(v.x - 0.035, F2 + 0.9, v.y - 0.035, 0.07, 1.05, 0.07, WOOD)
	for i in range(1, g.size() - 2):                      # the slats of the blinds, pane by pane
		var a: Vector2 = g[i]
		var b: Vector2 = g[i + 1]
		var y := F2 + 0.98
		while y < F2 + 1.9:
			bar(_v(a, y), _v(b, y), 0.012, 0.012, 0xb09a6e)
			y += 0.09
	# the awning: from the wall high up out over the bay, in stripes; its valance at the front
	var hi := F2 + 2.42
	var lo := F2 + 2.12
	var inner: Array = _planta(0.0)
	var outer: Array = _planta(BAY_OUT + 0.2)
	for i in range(1, outer.size() - 2):
		var a0: Vector2 = inner[i]
		var b0: Vector2 = inner[i + 1]
		var a1: Vector2 = outer[i]
		var b1: Vector2 = outer[i + 1]
		var n := maxi(2, int(round(a1.distance_to(b1) / 0.25)))
		for k in range(n):
			var t0 := float(k) / n
			var t1 := float(k + 1) / n
			var col: int = GREEN if k % 2 == 0 else 0xeeeae0
			var p00 := _v(a0.lerp(b0, t0), hi)
			var p01 := _v(a0.lerp(b0, t1), hi)
			var p10 := _v(a1.lerp(b1, t0), lo)
			var p11 := _v(a1.lerp(b1, t1), lo)
			var nrm := (p01 - p00).cross(p10 - p00).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			quad(p00, p01, p11, p10, col, nrm)
			quad(p00, p10, p11, p01, col, -nrm)
			var d := (b1 - a1).normalized()
			quad(_v(a1.lerp(b1, t0), lo), _v(a1.lerp(b1, t1), lo), _v(a1.lerp(b1, t1), lo - 0.2), _v(a1.lerp(b1, t0), lo - 0.2), col, Vector3(-d.y, 0.0, d.x))
	bays += 1

# ---------------- the party wall over the low house of the east ----------------
## where the render fell off its front corner: the brick shows in a strip up to the eaves, and a patch higher up
func _medianera(outline: Array) -> void:
	var nxt: Vector2 = Vector2.ZERO
	var found := false
	for i in range(outline.size()):
		var p: Vector2 = outline[i]
		var q: Vector2 = outline[(i + outline.size() - 1) % outline.size()]
		if p.distance_to(kE) < 0.05 and q.distance_to(kE) > 1.0:
			nxt = q
			found = true
	if not found:
		return
	face(kE, nxt)
	box(0.0, 3.8, -0.02, 0.45, TOP - 0.35 - 3.8, 0.02, "ladrillo")
	box(1.2, 6.2, -0.02, 1.6, 1.1, 0.02, "ladrillo")
	home()

# ---------------- the roof ----------------
## The flat behind, the eaves' board round the three fronts, and one range of tiles along both fronts that turns the
## corner: a facet over the chamfer, a hip at each end (no gables). Its ridge and its back are drawn from the two
## fronts' lines meeting at their corner (a deep line along the chamfer would turn inside out).
func _tejado(outline: Array) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(outline)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.03, a.y), Vector3(b.x, TOP - 0.03, b.y), Vector3(c.x, TOP - 0.03, c.y), FLAT, Vector3.UP)
	_cuerpo(_banda(EAVE), _back(), TOP - 0.02, TOP + 0.05, LOSA, 3)
	var e: Array = _paralela(fl, EAVE)
	var ds := (kE - kC2).normalized()
	var corner = Geometry2D.line_intersects_line(Vector2.ZERO, Vector2(1, 0), kC2, ds)
	var X: Vector2 = corner if corner != null else kC1
	var line3: Array = [Vector2.ZERO, X, kE]
	var r: Array = _paralela(line3, EAVE - RH)
	var bk: Array = _paralela(line3, EAVE - 2.0 * RH)
	var y0 := TOP + 0.06
	var yr := y0 + PITCH * RH
	ridge_y = yr
	var e0: Vector2 = e[0]
	var e1: Vector2 = e[1]
	var e2: Vector2 = e[2]
	var e3: Vector2 = e[3]
	var r0: Vector2 = (r[0] as Vector2) + Vector2(RH, 0.0)
	var rx: Vector2 = r[1]
	var r3: Vector2 = (r[2] as Vector2) - ds * RH
	var b0: Vector2 = bk[0]
	var bx: Vector2 = bk[1]
	var b3: Vector2 = bk[2]
	roof([_v(e0, y0), _v(e1, y0), _v(rx, yr), _v(r0, yr)])
	roof([_v(e1, y0), _v(e2, y0), _v(rx, yr)])
	roof([_v(e2, y0), _v(e3, y0), _v(r3, yr), _v(rx, yr)])
	roof([_v(r0, yr), _v(rx, yr), _v(bx, y0), _v(b0, y0)])
	roof([_v(rx, yr), _v(r3, yr), _v(b3, y0), _v(bx, y0)])
	roof([_v(b0, y0), _v(e0, y0), _v(r0, yr)])
	roof([_v(e3, y0), _v(b3, y0), _v(r3, yr)])
	ridge(_v(r0, yr), _v(rx, yr))
	ridge(_v(rx, yr), _v(r3, yr))
	for q in [[e0, r0], [b0, r0], [e3, r3], [b3, r3], [e1, rx], [e2, rx]]:
		ridge(_v(q[0], y0), _v(q[1], yr))
