extends "res://scripts/obra.gd"
## The old empty house of the Calle del Salvador, north side, between the house on the corner of the Cajal
## (salvador_1) and the optician's (salvador_5, optica.gd): house salvador_3 of the map, the street's front bay only (no
## Catastro building: its yard behind has gone to weeds). The first element of the Calle del Salvador's pedestrian
## stretch (the user, 2 December 2026: «volver al cruce que tiene con calle Salvador y hacer su parte peatonal también,
## para que quede todo el tramo hecho a mano»).
##
## Two storeys. Below, whitewash over a dirty grey foot; from the west: a wide opening shut by a red roller shutter, the
## old wooden door of two leaves, studded, in a frame of pale stone, a door walled up in red brick, a glazed door of
## brown wood up a step and a garage door of brown planks. Above, worn beige render fallen away in big patches down to
## the whitewashed brick; five balcony doors over the five openings below, each on a thin slab with an iron railing,
## four behind brown wooden roll-up blinds and the fourth glazed; two black cables along the wall. A brick cornice with
## its saw-tooth row under the eaves, a range of tiles falling to the street.
## In the street: a lantern lamp before it (farola_calle.gd; in the photos a pole with a round lamp: the user wants
## lanterns) and a dark planter by the walled-up door (props.gd "maceton").
##
## Sources: Street View of March 2013 (the only one there is of this front): «3 C. Salvador» and «6 C. Salvador»,
## square to the front and turned along it; what each opening is and the order they come in. Where they stand: one
## under each balcony, the five spread evenly along the map's 19.43 m (Texturas's reading of the same front). Heights
## from the «6 C. Salvador» panorama tilted up: the shutter's head 2.45 m, the balconies' slabs 3.6 m, the eaves 7.7 m.
## Mine: the patches, how far each blind is down, the studs, the glass.
##
## Frame: origin at the front's west end (the map's hd.o), +x along it eastwards, +z out of it (south, the street).

const HOUSE := "salvador_3"
const EAVE_Y := 7.7                        # the eaves over this floor
const EAVE := 0.42                         # how far the tiles come out
const PITCH := 0.3
const UP := 3.42                           # where the whitewash below ends and the beige render above begins (over the garage
                                           # door: the street climbs 1.7 m along the front, east up)
const FOOT := 0.45                         # the dirty grey foot
const STEP_ROW := 3.885                    # the five bays
const BAY0 := 1.94
# the openings below: x0, x1, head over the street under them
const SHUTTER := [0.3, 2.4, 2.45]
const STUDDED := [5.27, 6.41, 2.42]
const WALLED := [8.62, 10.72, 2.5]
const GLAZED := [12.93, 14.27, 2.45]
const GARAGE := [16.2, 18.8, 2.62]
const BAL_W := 1.06                        # the balcony doors: width...
const BAL_SILL := 3.62                     # ...their slab (over this floor)...
const BAL_HEAD := 5.82                     # ...their head
const DROPS := [0.95, 0.95, 0.55, 0.0, 0.9]   # how far down each blind is (the fourth: none, glazed)
const CABLES := [3.36, 3.46]
const LAMP_X := 3.9                        # (farola_calle.gd's SPOTS row for this house)
const PLANTER := Vector2(11.3, 0.9)

const RED := 0xb8392f
const RED_D := 0x8e2a23
const WOOD := 0x5e4030
const WOOD_D := 0x46301f
const OLD_WOOD := 0x6f5a44                 # the studded door, grey with age
const OLD_WOOD_D := 0x534332
const BLIND := 0x8a6a4a
const BLIND_D := 0x6a5038
const GLASS := 0x1f2a33
const HIERRO := 0x232325
const STEP_K := 0xb9b4aa
const NOSE := 0x9a6a4e
const DARK := 0x15181b

var openings := 0
var balconies := 0
var fits := false
var out_of := Vector2.ZERO
var feet: Array = []                       # every door's foot over the street under it
var grounds: Array = []
var planter := Vector2.ZERO
var top_y := EAVE_Y
var ridge_y := 0.0
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"cal":              # the whitewash of the ground floor (and the bare whitewashed brick above)
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.96, 0.93)), 0.15)
		"beis":             # the worn beige render of the upper floor
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.86, 0.8, 0.68)), 0.1)
		"encalado":         # the brick where the render has fallen: whitewashed, the courses showing through
			var pw: String = Tex.pick("brick_pale")       # (the brick's own relief and shading, its colour left out: lime over it)
			if pw != "":
				var wm: StandardMaterial3D = Tex.mat(pw, Color(0.95, 0.94, 0.91))
				wm.albedo_texture = null
				if wm.ao_enabled:
					wm.ao_light_affect = 0.7
				m = _glow(wm, 0.12)
			else:
				m = _glow(W._tmat(0xe9e5dc, "brick", 1.15), 0.12)
		"tapiado":          # the red brick that walls the old door up
			var pk: String = Tex.pick("brick_orange")
			if pk != "":
				m = Tex.mat(pk, Color(0.86, 0.56, 0.46))
			else:
				var tm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				tm.albedo_color = Color(0.72, 0.38, 0.28)
				m = tm
		"zocalo":           # the dirty grey foot
			m = Tex.mat("granular_concrete", Color(0.72, 0.71, 0.68))
		"piedra":           # the pale stone round the old door
			m = Tex.mat("granular_concrete", Color(0.86, 0.83, 0.77))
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
	# the outline: its two street corners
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
	ring_walls(lid, -1.5, EAVE_Y, "cal", skip)
	home()
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds.append(ground(x, 0.4))
	_fachada()
	_tejado(lid)
	_commit()
	planter = spot(PLANTER.x, PLANTER.y)
	var near := 99.0
	for e in W.extra_props:
		near = minf(near, planter.distance_to(e[1]))
	if near > 0.6:
		W.extra_props.append(["maceton", planter, 0.0, 0])
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, EAVE_Y)

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _gx(x: float) -> float:
	return ground(x, 0.4)

# ---------------- the front ----------------
func _fachada() -> void:
	var holes: Array = []                  # the openings of the ground floor
	var below: Array = [SHUTTER, STUDDED, GLAZED, GARAGE]
	for o in below:
		var g := _gx((o[0] + o[1]) / 2.0)
		var foot := g + (0.16 if o == GLAZED else 0.0)
		holes.append(Rect2(o[0], foot, o[1] - o[0], g + o[2] - foot))
	var ups: Array = []
	for k in range(5):
		var cx := BAY0 + STEP_ROW * k
		var r := Rect2(cx - BAL_W / 2.0, BAL_SILL, BAL_W, BAL_HEAD - BAL_SILL)
		ups.append(r)
	var gw := _gx((WALLED[0] + WALLED[1]) / 2.0)
	var walled := Rect2(WALLED[0], gw - 0.3, WALLED[1] - WALLED[0], WALLED[2] + 0.3)
	# below: whitewash, the walled-up door in red brick
	masonry(0.0, _ln, -1.5, UP, holes, [walled], "cal", "tapiado")
	# above: beige render with patches of whitewashed brick where it has fallen
	var bare: Array = [Rect2(0.15, 6.05, 1.2, 1.25), Rect2(2.7, 4.1, 1.55, 3.2), Rect2(6.55, 5.95, 1.1, 1.5),
		Rect2(7.35, 3.85, 1.05, 1.6), Rect2(10.7, 4.3, 1.9, 3.0), Rect2(14.75, 3.6, 1.15, 2.1), Rect2(15.1, 6.1, 1.6, 1.25),
		Rect2(18.35, 4.0, 0.9, 3.1)]
	masonry(0.0, _ln, UP, EAVE_Y, ups, bare, "beis", "encalado")
	# the dirty grey foot, broken by the doors
	var cuts: Array = [[0.0, SHUTTER[0]], [SHUTTER[1], STUDDED[0] - 0.15], [STUDDED[1] + 0.15, WALLED[0]], [WALLED[1], GLAZED[0]], [GLAZED[1], GARAGE[0]], [GARAGE[1], _ln]]
	for c in cuts:
		var x0: float = c[0]
		var x1: float = c[1]
		if x1 - x0 < 0.05:
			continue
		plinth(x0, x1, _gx(x0) + FOOT, _gx(x1) + FOOT, "zocalo", 0.015)
	_persiana_roja(holes[0])
	_puerta_vieja(holes[1])
	_puerta_cristal(holes[2])
	_cochera(holes[3])
	for k in range(5):
		_balcon(ups[k], DROPS[k])
	# the two black cables along the wall, sagging a little between the balconies
	for y: float in CABLES:
		bar(Vector3(0.05, y, 0.03), Vector3(_ln - 0.05, y - 0.04, 0.03), 0.02, 0.02, 0x161618)
	# the brick cornice under the eaves, whitewashed
	cornice(0.0, _ln, EAVE_Y, true, "cal", 0.9)

## the wide opening shut by a red roller shutter, its box over it
func _persiana_roja(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	box(a.x, b.y - 0.28, -0.12, r.size.x, 0.28, 0.06, RED_D)
	box(a.x + 0.01, a.y, -0.1, r.size.x - 0.02, r.size.y - 0.28, 0.02, RED)
	var y := a.y + 0.08
	while y < b.y - 0.32:
		box(a.x + 0.05, y, -0.082, r.size.x - 0.1, 0.012, 0.014, RED_D)
		y += 0.075
	box(a.x + r.size.x / 2.0 - 0.1, a.y + 0.04, -0.06, 0.2, 0.05, 0.03, 0x9a9a96)
	for x: float in [a.x, b.x - 0.05]:
		box(x, a.y, -0.12, 0.05, r.size.y - 0.28, 0.05, 0x8a8a86)
	feet.append(a.y - _gx((a.x + b.x) / 2.0) + 0.05)
	openings += 1

## the old door: two leaves of boards, grey with age, studded, in a frame of pale stone with its lintel
func _puerta_vieja(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	door_frame(r, 0.15, 0.04, "piedra", 0.0)
	box(a.x - 0.2, b.y + 0.14, 0.0, r.size.x + 0.4, 0.1, 0.06, "piedra")
	box(a.x - 0.04, a.y - 0.3, -0.26, r.size.x + 0.08, 0.3 + 0.1, 0.32, STEP_K)
	var gs := a.y + 0.1
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.03, mid - 0.01], [mid + 0.01, b.x - 0.03]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, gs, -0.24, x1 - x0, b.y - 0.03 - gs, 0.05, OLD_WOOD)
		var n := 4
		for k in range(n):
			var y0 := lerpf(gs + 0.12, b.y - 0.15, float(k) / n)
			var y1 := lerpf(gs + 0.12, b.y - 0.15, float(k + 1) / n) - 0.1
			box(x0 + 0.08, y0, -0.19, x1 - x0 - 0.16, y1 - y0, 0.015, OLD_WOOD_D)
		studs(x0 + 0.06, x1 - 0.06, gs + 0.1, b.y - 0.12, -0.186, 3, 7, 0x2a2a28)
	box(mid - 0.12, gs + 1.0, -0.17, 0.05, 0.14, 0.04, 0x2a2a28)
	box(a.x + 0.03, b.y - 0.03, -0.25, r.size.x - 0.06, 0.03, 0.06, OLD_WOOD_D)
	feet.append(gs - _gx(mid))
	openings += 1

## the glazed door of brown wood: two leaves, glass over a panel, its step
func _puerta_cristal(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var g := _gx((a.x + b.x) / 2.0)
	box(a.x, g - 0.3, -0.05, r.size.x, a.y - g + 0.28, 0.3, STEP_K)
	var z := -0.2
	for q in [[a.x, a.y, 0.08, r.size.y], [b.x - 0.08, a.y, 0.08, r.size.y], [a.x, b.y - 0.1, r.size.x, 0.1]]:
		box(q[0], q[1], z, q[2], q[3], 0.06, WOOD)
	var mid := (a.x + b.x) / 2.0
	box(mid - 0.04, a.y, z, 0.08, r.size.y - 0.1, 0.06, WOOD)
	for leaf in [[a.x + 0.08, mid - 0.04], [mid + 0.04, b.x - 0.08]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, a.y, z + 0.005, x1 - x0, 0.75, 0.05, WOOD_D)
		box(x0, a.y + 0.75, z + 0.005, x1 - x0, 0.06, 0.05, WOOD)
		box(x0, a.y + 0.81, z - 0.02, x1 - x0, b.y - 0.1 - a.y - 0.81, 0.02, GLASS)
	box(mid + 0.08, a.y + 1.0, z + 0.06, 0.12, 0.03, 0.03, 0xb8a46a)
	feet.append(a.y - g)
	openings += 1

## the garage door of brown planks, upright, a little gappy
func _cochera(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	box(a.x, a.y, -0.22, r.size.x, r.size.y, 0.02, DARK)
	var n := int(r.size.x / 0.15)
	var w := r.size.x / n
	for i in range(n):
		var hx := a.x + i * w
		box(hx + 0.008, a.y + 0.02, -0.2, w - 0.016, r.size.y - 0.04, 0.035, WOOD if i % 3 != 1 else WOOD_D)
	for y: float in [a.y + 0.35, b.y - 0.45]:
		box(a.x + 0.05, y, -0.165, r.size.x - 0.1, 0.12, 0.03, WOOD_D)
	box(a.x + r.size.x / 2.0 - 0.02, a.y + 0.2, -0.15, 0.04, r.size.y - 0.4, 0.03, 0x2a2a28)
	feet.append(0.1)
	openings += 1

## a balcony door: its glass door or its brown roll-up blind, the thin slab and the iron railing with curls
func _balcon(r: Rect2, drop: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.22
	box(a.x + 0.02, a.y + 0.02, z - 0.06, r.size.x - 0.04, r.size.y - 0.04, 0.02, DARK)
	for q in [[a.x, a.y, 0.07, r.size.y], [b.x - 0.07, a.y, 0.07, r.size.y], [a.x, b.y - 0.07, r.size.x, 0.07]]:
		box(q[0], q[1], z - 0.02, q[2], q[3], 0.05, WOOD)
	if drop < 0.01:                                # glazed, its leaves of little panes
		var mid := (a.x + b.x) / 2.0
		box(mid - 0.03, a.y, z - 0.02, 0.06, r.size.y - 0.07, 0.05, WOOD)
		for x: float in [a.x + 0.07, mid + 0.03]:
			var lw := mid - 0.03 - a.x - 0.07
			box(x, a.y, z - 0.015, lw, 0.5, 0.04, WOOD_D)
			box(x, a.y + 0.5, z - 0.035, lw, r.size.y - 0.57, 0.015, GLASS)
			for k in range(1, 4):
				box(x, a.y + 0.5 + (r.size.y - 0.57) * k / 4.0 - 0.015, z - 0.02, lw, 0.03, 0.03, WOOD)
	else:                                          # the blind of wooden slats, rolled down that far
		var top := b.y - 0.07
		var d := (top - a.y) * drop
		box(a.x + 0.07, top - d, -0.17, r.size.x - 0.14, d, 0.02, BLIND)
		var y := top - d + 0.035
		while y < top - 0.02:
			box(a.x + 0.07, y, -0.152, r.size.x - 0.14, 0.008, 0.012, BLIND_D)
			y += 0.045
		box(a.x + r.size.x / 2.0 - 0.01, top - d - 0.25, -0.15, 0.02, 0.25, 0.01, 0xd8d0c0)
	# the slab and the railing
	var bw := r.size.x + 0.36
	var x0 := a.x - 0.18
	var out := 0.36
	box(x0, a.y - 0.09, 0.0, bw, 0.09, out, 0x9a958c)
	var rail := 0.95
	var x1 := x0 + bw
	bar(Vector3(x0 + 0.02, a.y + rail, 0.02), Vector3(x0 + 0.02, a.y + rail, out - 0.03), 0.025, 0.02, HIERRO)
	bar(Vector3(x0 + 0.02, a.y + rail, out - 0.03), Vector3(x1 - 0.02, a.y + rail, out - 0.03), 0.03, 0.02, HIERRO)
	bar(Vector3(x1 - 0.02, a.y + rail, out - 0.03), Vector3(x1 - 0.02, a.y + rail, 0.02), 0.025, 0.02, HIERRO)
	bar(Vector3(x0 + 0.02, a.y + 0.06, out - 0.03), Vector3(x1 - 0.02, a.y + 0.06, out - 0.03), 0.02, 0.02, HIERRO)
	bar(Vector3(x0 + 0.02, a.y + rail - 0.18, out - 0.03), Vector3(x1 - 0.02, a.y + rail - 0.18, out - 0.03), 0.015, 0.015, HIERRO)
	var n := maxi(6, int(bw / 0.11))
	for i in range(n + 1):
		box(lerpf(x0 + 0.02, x1 - 0.02, float(i) / n) - 0.007, a.y, out - 0.037, 0.014, rail - 0.18, 0.014, HIERRO)
	for i in range(n):                             # the curls in the band under the rail
		var cx := lerpf(x0 + 0.02, x1 - 0.02, (i + 0.5) / n)
		ring(cx, a.y + rail - 0.09, 0.03, 0.042, out - 0.03, 0.01, HIERRO, 8)
	for x: float in [x0 + 0.02, x1 - 0.02]:
		for zz: float in [0.12, out - 0.12]:
			box(x - 0.007, a.y, zz - 0.007, 0.014, rail, 0.014, HIERRO)
	balconies += 1
	openings += 1

# ---------------- the roof ----------------
## a range of tiles falling to the street from a back wall over the yard, the tiles' noses along the front
func _tejado(lid: Array) -> void:
	home()
	var depth := 0.0
	for q: Vector2 in lid:
		depth = maxf(depth, -q.y)
	var y0 := EAVE_Y + 0.02
	var zb := -depth + 0.03
	var yb := y0 + PITCH * (EAVE - zb)
	ridge_y = yb
	top_y = yb
	roof([Vector3(-0.02, y0, EAVE), Vector3(_ln + 0.02, y0, EAVE), Vector3(_ln + 0.02, yb, zb), Vector3(-0.02, yb, zb)])
	ridge(Vector3(-0.02, yb, zb), Vector3(_ln + 0.02, yb, zb))
	var x := 0.03
	while x < _ln - 0.1:
		box(x, y0 - 0.06, EAVE - 0.06, 0.16, 0.09, 0.09, NOSE)
		x += 0.2
	box(0.0, EAVE_Y, 0.0, _ln, 0.015, EAVE, 0xe8e6e0)
	# the back wall up under the tiles and the two ends, over the yard and the neighbours (whitewashed)
	var zw := -depth + 0.025
	var yw := y0 + PITCH * (EAVE - zw)
	quad(Vector3(0.0, EAVE_Y, zw), Vector3(_ln, EAVE_Y, zw), Vector3(_ln, yw, zw), Vector3(0.0, yw, zw), "cal", Vector3(0, 0, -1))
	var yf := y0 + PITCH * EAVE                   # under the tiles over the front wall
	for e in [[0.025, -1.0], [_ln - 0.025, 1.0]]:
		var ex: float = e[0]
		quad(Vector3(ex, EAVE_Y, 0.0), Vector3(ex, EAVE_Y, zw), Vector3(ex, yw, zw), Vector3(ex, yf, 0.0), "cal", Vector3(float(e[1]), 0, 0))
	pieces += 1
