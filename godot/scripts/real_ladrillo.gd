extends "res://scripts/obra.gd"
## The brick house of the pedestrian Calle Real, west side, next after the white corner going north (the user, 29
## November 2026: "Vamos a ponernos con el tramo peatonal de la calle real ... Iremos elemento por elemento, uno a
## uno, y con atención al detalle"; 30 November: "Vamos a terminar este lado de la calle"). Element 13.
## Texturas's house real_13 (Catastro 4192009VJ5649S, parts 2-3: the same plot as the white corner), handed over to
## be built by hand.
##
## Two floors of tan facing brick down to the ground, as Street View of November 2024 has it. Below, three grey
## roller shutters in dark frames, all down, wide and lower than they are wide, each wider than the one before going
## north, with narrow piers of brick between them (one brick, a brick and a half, two). Above, over
## each shutter, a wide window with dark joinery and its dark blind most of the way down; the wall between the
## windows is painted brown, so the three read as one band. A slab of pale concrete for eaves, tiles on top: the
## roof dies into the white corner's taller wall on the south and is hipped on the north (no gables: the user, 30
## November 2026). The front is in line with the white corner's and with the next house's, as the Catastro draws
## it (the map of the stand-in had it 30 cm forward: the bake had grown its plot to the stand-in's line).
##
## No sign, no door of a house, nothing open in any photo: three shut premises. So no business, no name and no hours
## (the user, 30 November 2026: "Está cerrado"). Nothing is entered. No characters. No lamps. No saffron ("Sin
## azafrán").
## APPROVED by the user on 30 November 2026: "Visto bueno. Está cerrado. Sin azafrán."
##
## Frame: origin at the south end of the front (PA), +x along it northwards, +z out of it (east, into the street).
## y = 0 the street before the middle of the front. Each shutter starts from its own ground.
## Measured: referencias/calle_real/LEEME.md.

const HOUSE := "real_13"
const PA := Vector2(-78.37, -23.57)       # the south end of the front, by the white corner...
const PB := Vector2(-76.22, -32.89)       # ...and its north end
const SHUTTERS := [[0.24, 2.6], [3.01, 5.57], [6.05, 9.13]]     # each shutter along the front: from, to (piers 0.24, 0.41, 0.48, 0.44)
const WINDOWS := [[0.44, 2.53], [3.08, 5.5], [6.12, 9.08]]      # the window over each: from, to (brown between them)
const SH_TOP := 2.32                      # their heads, level
const SILL_Y := 4.28                      # the windows above: their sills...
const HEAD_Y := 5.45                      # ...their heads...
const DROPS := [0.55, 0.75, 0.88]         # how far down each one's blind is
const TOP := 6.55
const EAVE := 0.5
const SLAB := 0.12                        # the slab of the eaves
const RH := 3.4                           # half the depth of the range of tiles
const PITCH := 0.36
const BACK := 0.45                        # how far back each end's return of brick goes
const BROWN := 0x785a4b                   # the painted wall between the windows
const SILL_C := 0xcfc8b8
const CORNISA := 0xd8d2c4
const FRAME := 0x3c2c22                   # the shutters' frames, the windows' joinery
const GLASS := 0x1f262c
const BLIND := 0x4d443c
const BLIND_D := 0x3a332d
const SHUT := 0x9a9c9e
const SHUT_D := 0x7c7e82
const LOCK := 0x55575a
const STEP := 0x9a968c
const FLAT := 0x8f8a80

var shutters := 0
var windows := 0
var posts := 0                            # the slim posts that close the inside corners of its back
var feet: Array = []                      # how far each shutter's foot is from the ground before it
var grounds: Array = []                   # how high the street is along its front, over its floor (for the self-test to tell)
var fits := false                         # the map's outline still has the two ends of its front
var out_of := Vector2.ZERO                # which way is out of its front, on the map
var ridge_y := 0.0                        # how high its ridge is, over its floor
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"caravista":        # the tan facing brick
			m = _glow(Tex.mat("brick_wall_003@1.15", Color(1.18, 1.25, 1.33)), 0.06)      # (pushing up the blue takes the orange out)
		"medianera":        # the plain render of the walls nobody looks at
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.86, 0.83, 0.77)), 0.2)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (PB - PA).normalized()
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(PA.x, 0.0, PA.y))
	_ln = PA.distance_to(PB)
	level = MapData.height(spot(_ln / 2.0, 0.45)) + 0.02       # the floor: the street before the middle of the front
	transform.origin.y = level
	W.add_child(self)
	var outline: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var on_street: Array = []
	var found := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var hit := p.distance_to(PA) < 0.05 or p.distance_to(PB) < 0.05
		if hit:
			found += 1
		on_street.append(hit)
		outline.append(_here(p))
	fits = found == 2
	var rn := outline.size()
	var skip: Array = []                                 # the front is built apart; the rest are plain walls
	var ia := -1                                         # (where the front's two ends are in the outline)
	var ib := -1
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
		if on_street[i]:
			if (outline[i] as Vector2).x < _ln / 2.0:
				ia = i
			else:
				ib = i
	ring_walls(outline, -1.5, TOP + 0.03, "medianera", skip)
	home()
	# (ring_walls sets each wall 2.5 cm inside its line: where two of them meet at an inside corner that leaves a slit
	# one sees through -- a slim post in each such corner)
	var area2 := 0.0
	for i in range(rn):
		area2 += (outline[i] as Vector2).cross(outline[(i + 1) % rn] as Vector2)
	for i in range(rn):
		var prev := (i + rn - 1) % rn
		if i in skip or prev in skip:
			continue
		var v: Vector2 = outline[i]
		if (v - (outline[prev] as Vector2)).cross((outline[(i + 1) % rn] as Vector2) - v) * area2 < 0.0:
			box(v.x - 0.03, -1.5, v.y - 0.03, 0.06, TOP + 1.51, 0.06, "medianera")
			posts += 1
	for x: float in [0.4, 2.5, 4.8, 7.0, 9.2]:
		grounds.append(ground(x, 0.4))
	_frente()
	# where each party wall goes from the front's end: the roof follows them
	var south := Vector2(0.0, -8.0)
	var north := Vector2(_ln, -8.0)
	if fits and ia >= 0 and ib >= 0:
		var na: Vector2 = outline[(ia + 1) % rn]
		if na.distance_to(outline[ib]) < 0.01:
			na = outline[(ia + rn - 1) % rn]
		var nb: Vector2 = outline[(ib + 1) % rn]
		if nb.distance_to(outline[ia]) < 0.01:
			nb = outline[(ib + rn - 1) % rn]
		if na.y < -1.0:
			south = na
		if nb.y < -1.0:
			north = nb
	_tejado(outline, south, north)
	_commit()
	home()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(outline)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

# ---------------- the front ----------------
func _frente() -> void:
	home()
	var holes: Array = []
	var wins: Array = []
	var starts: Array = []
	for s: Array in SHUTTERS:
		var x0: float = s[0]
		var x1: float = s[1]
		var here := ground((x0 + x1) / 2.0, 0.4)
		var foot := here + 0.03
		feet.append(foot - here)
		holes.append(Rect2(x0, -1.5, x1 - x0, SH_TOP + 1.5))       # (down to the wall's own foot: a block of concrete fills it up to the street)
		starts.append(foot)
	for q: Array in WINDOWS:
		var w0: float = q[0]
		var w1: float = q[1]
		wins.append(Rect2(w0, SILL_Y, w1 - w0, HEAD_Y - SILL_Y))
	var first: Rect2 = wins[0]
	var last: Rect2 = wins[wins.size() - 1]
	var band := HEAD_Y - SILL_Y
	# brick up to the sills; the band of the windows, brown between them and brick at its two ends; brick over it
	masonry(0.0, _ln, -1.5, SILL_Y, holes, [], "caravista", "caravista")
	masonry(0.0, _ln, SILL_Y, HEAD_Y, wins, [Rect2(0.0, SILL_Y, first.position.x, band), Rect2(last.end.x, SILL_Y, _ln - last.end.x, band)], BROWN, "caravista")
	masonry(0.0, _ln, HEAD_Y, TOP - 0.02, [], [], "caravista", "caravista")
	# a return of brick at each end, for what shows over a lower neighbour
	quad(Vector3(0.0, -1.5, -BACK), Vector3(0.0, -1.5, 0.0), Vector3(0.0, TOP - 0.02, 0.0), Vector3(0.0, TOP - 0.02, -BACK), "caravista", Vector3(-1, 0, 0))
	quad(Vector3(_ln, -1.5, -BACK), Vector3(_ln, -1.5, 0.0), Vector3(_ln, TOP - 0.02, 0.0), Vector3(_ln, TOP - 0.02, -BACK), "caravista", Vector3(1, 0, 0))
	pieces += 2
	for i in range(holes.size()):
		_cierre(holes[i], starts[i])
	for i in range(wins.size()):
		_ventana(wins[i], DROPS[i % DROPS.size()])

## A roller shutter down in its opening (`r`, which goes down to the wall's own foot; `foot`: where the street is):
## a block of concrete up to the street for threshold, a dark frame, the grey slats and their lock
func _cierre(r: Rect2, foot: float) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := foot
	var h := r.end.y - foot - 0.012
	box(x0, -1.5, -DEEP, w, 1.5 + foot, DEEP + 0.04, STEP)
	box(x0, y0, -0.2, 0.05, h, 0.18, FRAME)
	box(x0 + w - 0.05, y0, -0.2, 0.05, h, 0.18, FRAME)
	box(x0 + 0.05, y0 + h - 0.06, -0.2, w - 0.1, 0.06, 0.18, FRAME)
	box(x0 + 0.05, y0, -0.17, w - 0.1, h - 0.06, 0.02, SHUT)
	var y := y0 + 0.16
	while y < y0 + h - 0.11:
		box(x0 + 0.05, y, -0.15, w - 0.1, 0.014, 0.012, SHUT_D)
		y += 0.09
	box(x0 + 0.05, y0, -0.15, w - 0.1, 0.07, 0.02, SHUT_D)                  # its bottom bar...
	box(x0 + w / 2.0 - 0.07, y0 + 0.018, -0.13, 0.14, 0.035, 0.014, LOCK)    # ...and the lock on it
	shutters += 1

## A wide window of the upper floor in its hole: a sill of pale concrete, dark joinery in three leaves, its dark blind
## `drop` of the way down
func _ventana(r: Rect2, drop: float) -> void:
	box(r.position.x - 0.06, r.position.y - 0.07, -DEEP, r.size.x + 0.12, 0.07, DEEP + 0.07, SILL_C)
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y + 0.012
	var h := r.size.y - 0.024
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + w / 3.0 - 0.035, y0 + 0.06, 0.07, h - 0.12], [x0 + w * 2.0 / 3.0 - 0.035, y0 + 0.06, 0.07, h - 0.12]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, FRAME)
	if drop > 0.01:
		var d := maxf(0.12, h * drop)
		box(x0, y0 + h - d, -0.2, w, d, 0.02, BLIND)
		var y := y0 + h - d + 0.04
		while y < y0 + h - 0.03:
			box(x0, y, -0.18, w, 0.014, 0.012, BLIND_D)
			y += 0.09
	windows += 1

# ---------------- the eaves and the roof ----------------
## where the line from `a` to `b` is at the depth z
func _at(a: Vector2, b: Vector2, z: float) -> Vector2:
	if absf(b.y - a.y) < 0.001:
		return Vector2(a.x, z)
	return Vector2(lerpf(a.x, b.x, (z - a.y) / (b.y - a.y)), z)

## The flat behind, the slab of the eaves over the street, and a range of tiles along the front: it dies into the
## white corner's wall on the south (`south`: where that party wall goes from the front's end) and is hipped on the
## north (`north`: the same, of the other party wall).
func _tejado(outline: Array, south: Vector2, north: Vector2) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(outline)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), FLAT, Vector3.UP)
	# the slab of the eaves
	var y_lo := TOP - 0.02
	var y_hi := TOP - 0.02 + SLAB
	box(0.0, y_lo, 0.0, _ln, SLAB, EAVE, CORNISA)
	# the tiles
	var y0 := y_hi + 0.02
	var yr := y0 + PITCH * RH
	ridge_y = yr
	var ka := Vector2.ZERO
	var kb := Vector2(_ln, 0.0)
	var zr := EAVE - RH
	var zi := EAVE - 2.0 * RH
	var es := Vector2(0.0, EAVE)
	var en := Vector2(_ln, EAVE)
	var ts := _at(ka, south, zr)
	var back_s := _at(ka, south, zi)
	var back_n := _at(kb, north, zi)
	var tn := Vector2(_ln - RH, zr)
	roof([_v(es, y0), _v(en, y0), _v(tn, yr), _v(ts, yr)])
	roof([_v(back_s, y0), _v(ts, yr), _v(tn, yr), _v(back_n, y0)])
	roof([_v(en, y0), _v(back_n, y0), _v(tn, yr)])
	for q in [[en, tn], [back_n, tn]]:                  # (the hips' tiles stop short of the eaves' corners)
		ridge(_v(q[0], y0).lerp(_v(q[1], yr), 0.08), _v(q[1], yr))
	ridge(_v(ts, yr), _v(tn, yr))
	# under the tiles' south end, out of the white corner's front: a cheek of brick, so nobody sees under them
	var zc := -BACK
	var y_wall := y0 + PITCH * EAVE                  # (how high the tiles are over the wall line...)
	var y_back := y0 + PITCH * (EAVE - zc)           # (...and at the back of the cheek)
	quad(Vector3(0.0, y_lo, zc), Vector3(0.0, y_lo, 0.0), Vector3(0.0, y_wall, 0.0), Vector3(0.0, y_back, zc), "caravista", Vector3(-1, 0, 0))
	quad(Vector3(0.0, y_hi, 0.0), Vector3(0.0, y_hi, EAVE), Vector3(0.0, y0, EAVE), Vector3(0.0, y_wall, 0.0), CORNISA, Vector3(-1, 0, 0))
