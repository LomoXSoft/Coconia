extends "res://scripts/obra.gd"
## The roundabout of the bus station (the user, 29 November 2026: "Vamos ahora con la rotonda de la estación de
## autobuses"), south of the station, where the Calle del Cristo, the Paseo del Cristo, the Calle Vista Alegre and the
## Calle del Amarguillo meet. Built by hand from Street View (November 2024: cameras north, east and south-west of it).
##
## The plainest of the town's roundabouts: a round island of lawn behind a kerb painted red and white; in its middle
## the tall grey mast of its two lamps, on a square foot of concrete; four blue signs of the roundabout at its edge,
## one before each street that comes into it; two concrete covers in the grass by the south-west kerb. No tree: the
## one the map plants there is not in the street (world.gd skips it: no_tree).
##
## No rebake: the island is the inside of the ring the map has there in two stretches (roads that share both their
## ends); an apron of asphalt covers what the world drew there (a pale ring round a lawn). The island lies on the
## ground as the relief has it, cut along the relief's facets (as rotonda.gd). Frame: map metres from the island's
## middle, north up the map (-z); y = 0 the ground there.

const NEAR := Vector2(374.5, 545.8)          # where to look for the ring
const KERB := 0.15
const KERB_W := 0.24
const STEP := 0.4
const MAST_H := 10.2
const RED := 0xb8453a
const WHITE := 0xeeeeea
const SIGNS := [350.0, 110.0, 190.0, 240.0]  # the way each blue sign looks (bearings): Street View
const SIGN_R := 0.3
const Y_SIGN := 0.85                         # their middle, over the island
const COVERS := 215.0                        # the bearing of the two concrete covers in the grass

var mid := Vector2.ZERO                      # the island's middle, on the map
var R := 0.0                                 # its radius, to the outside of its kerb: where the ring's lane begins
var outline := PackedVector2Array()
var ring_r := 0.0                            # the ring road's middle line, its radius
var ring_hw := 0.0                           # ...and its half width
var things: Array = []                       # where what stands on it is, on the map (the self-test)
var decks := 0
var signs := 0
var lamps: Array = []                        # its two lamps, in the world

## the map's tree that falls on the island (the real island has none): world.gd does not plant it
static func no_tree(t) -> bool:
	return Vector2(float(t[0]), float(t[1])).distance_to(NEAR) < 7.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"asfalto":
			m = W._tmat(0x77727a, "asphalt", 3.0)
		"cesped":
			m = W._tmat(0x5c7c40, "leaf", 2.0)
		"hormigon":
			m = Tex.mat("granular_concrete", Color(0.8, 0.8, 0.78))
		"foco":
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(1.0, 0.98, 0.92)
			fm.emission_enabled = true
			fm.emission = Color(1.0, 0.96, 0.86)
			fm.emission_energy_multiplier = 1.5
			m = fm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> bool:
	W = world
	if not _ring():
		return false
	R = ring_r - ring_hw
	level = MapData.height(mid)
	transform = Transform3D(Basis.IDENTITY, Vector3(mid.x, level, mid.y))
	W.add_child(self)
	for i in range(48):
		outline.append(mid + Vector2(cos(TAU * i / 48.0), sin(TAU * i / 48.0)) * R)
	_floor()
	_kerb()
	_walkable()
	_mast()
	_covers()
	_signs()
	home()
	_commit()
	return true

## The ring of the map round NEAR: here two streets that share both their ends (the map's source draws the roundabout
## in two stretches). The island's middle is the middle of their nodes.
func _ring() -> bool:
	var pts: Array = []
	var hw := 0.0
	for r in MapData.roads:
		var p: PackedInt32Array = r["p"]
		if int(r["k"]) != 0 or p.size() < 4 or p.size() > 30:
			continue
		var a: Vector2 = MapData.nodes[p[0]]
		var b: Vector2 = MapData.nodes[p[p.size() - 1]]
		if a.distance_to(NEAR) > 16.0 or b.distance_to(NEAR) > 16.0 or a.distance_to(b) < 6.0:
			continue
		var ok := true
		for i in range(p.size()):
			if (MapData.nodes[p[i]] as Vector2).distance_to(NEAR) > 16.0:
				ok = false
		if not ok:
			continue
		for i in range(p.size() - 1):          # (each end is the other stretch's too: counted once)
			pts.append(MapData.nodes[p[i]])
		hw = float(r["w"]) / 2.0
	if pts.size() < 12:
		return false
	var c := Vector2.ZERO
	for q: Vector2 in pts:
		c += q / pts.size()
	if c.distance_to(NEAR) > 4.0:
		return false
	var rr := 0.0
	for it in range(40):                   # (a circle fitted to them: the nodes are not spread evenly round it, so their mean is off its middle)
		rr = 0.0
		for q: Vector2 in pts:
			rr += q.distance_to(c) / pts.size()
		var push := Vector2.ZERO
		for q: Vector2 in pts:
			push += (q - c).normalized() * (q.distance_to(c) - rr) / pts.size()
		c += push
	mid = c
	ring_r = rr
	ring_hw = hw
	return true

# ---------------- laying things on the ground (as rotonda.gd) ----------------
func _ccw(p: PackedVector2Array) -> PackedVector2Array:
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	return p

func _p3(q: Vector2, lift: float) -> Vector3:
	return Vector3(q.x - mid.x, MapData.height(q) - level + lift, q.y - mid.y)

func _gy(q: Vector2) -> float:
	return MapData.height(q) - level + KERB

func _facets(box: Rect2) -> Array:
	var out: Array = []
	var g: float = MapData.rg
	for i in range(int(floor((box.position.x - MapData.rx0) / g)), int(floor((box.end.x - MapData.rx0) / g)) + 1):
		for j in range(int(floor((box.position.y - MapData.rz0) / g)), int(floor((box.end.y - MapData.rz0) / g)) + 1):
			var a := Vector2(MapData.rx0 + i * g, MapData.rz0 + j * g)
			out.append(_ccw(PackedVector2Array([a, a + Vector2(g, 0), a + Vector2(g, g)])))
			out.append(_ccw(PackedVector2Array([a, a + Vector2(g, g), a + Vector2(0, g)])))
	return out

func _box_of(poly: PackedVector2Array) -> Rect2:
	var box := Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		box = box.expand(q)
	return box

## a flat piece of this outline (on the map) laid on the ground `lift` over it, cut along the relief's facets
func _lay(poly: PackedVector2Array, lift: float, key) -> void:
	if poly.size() < 3:
		return
	pieces += 1
	poly = _ccw(poly)
	for facet: PackedVector2Array in _facets(_box_of(poly)):
		for piece in Geometry2D.intersect_polygons(poly, facet):
			if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
				continue
			var idx := Geometry2D.triangulate_polygon(piece)
			for t in range(0, idx.size(), 3):
				tri(_p3(piece[idx[t]], lift), _p3(piece[idx[t + 1]], lift), _p3(piece[idx[t + 2]], lift), key, Vector3.UP)

## a piece of a ring round the middle: from radius r0 to r1, from angle a0 to a1 (radians, map angles)
func _band(r0: float, r1: float, a0: float, a1: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := maxi(2, int(ceil((a1 - a0) / 0.12)))
	for i in range(n + 1):
		var a: float = lerpf(a0, a1, float(i) / n)
		pts.append(mid + Vector2(cos(a), sin(a)) * r1)
	for i in range(n, -1, -1):
		var a: float = lerpf(a0, a1, float(i) / n)
		pts.append(mid + Vector2(cos(a), sin(a)) * r0)
	return pts

func _dir(bearing: float) -> Vector2:
	var b := deg_to_rad(bearing)
	return Vector2(sin(b), -cos(b))

# ---------------- the island ----------------
## the apron of asphalt round it (over the pale ring the world drew there), the lawn
func _floor() -> void:
	for k in range(12):
		_lay(_band(R - 0.1, R + 2.6, TAU * k / 12.0, TAU * (k + 1) / 12.0), 0.006, "asfalto")
	var inner := PackedVector2Array()
	for i in range(48):
		inner.append(mid + Vector2(cos(TAU * i / 48.0), sin(TAU * i / 48.0)) * (R - KERB_W + 0.02))
	_lay(inner, KERB - 0.012, "cesped")

## the kerb: its top and its face painted in turns of red and white, following the ground; and what stops a car, with
## a chamfer so that it rides up on to it rather than into it
func _kerb() -> void:
	var n := 46
	for k in range(n):
		var a0: float = TAU * k / n
		var a1: float = TAU * (k + 1) / n
		var key = RED if k % 2 == 0 else WHITE
		_lay(_band(R - KERB_W, R, a0, a1), KERB + 0.002, key)
		var p := mid + Vector2(cos(a0), sin(a0)) * R
		var q := mid + Vector2(cos(a1), sin(a1)) * R
		var out := Vector3(cos((a0 + a1) / 2.0), 0, sin((a0 + a1) / 2.0))
		quad(_p3(p, -0.12), _p3(q, -0.12), _p3(q, KERB), _p3(p, KERB), key, out)
	var pts: Array = []
	for q in outline:
		pts.append(_p3(q, KERB))
		pts.append(_p3(q, -1.0))
	for i in range(48):
		var q := mid + Vector2(cos(TAU * i / 48.0), sin(TAU * i / 48.0)) * (R + 0.3)
		pts.append(_p3(q, 0.0))
		pts.append(_p3(q, -1.0))
	_hull(pts)

## whoever walks on it stands on its floor: one sloping deck for each facet of the relief under it
func _walkable() -> void:
	var wide := PackedVector2Array()
	for i in range(48):
		wide.append(mid + Vector2(cos(TAU * i / 48.0), sin(TAU * i / 48.0)) * (R + STEP))
	wide = _ccw(wide)
	for facet: PackedVector2Array in _facets(_box_of(wide)):
		var pa: Vector2 = facet[0] * 0.98 + (facet[1] + facet[2]) * 0.01
		var pb: Vector2 = facet[1] * 0.98 + (facet[0] + facet[2]) * 0.01
		var pc: Vector2 = facet[2] * 0.98 + (facet[0] + facet[1]) * 0.01
		var ha: float = MapData.height(pa)
		var v1: Vector2 = pb - pa
		var v2: Vector2 = pc - pa
		var hb: float = MapData.height(pb) - ha
		var hc: float = MapData.height(pc) - ha
		var det: float = v1.x * v2.y - v1.y * v2.x
		var grad := Vector2((hb * v2.y - hc * v1.y) / det, (v1.x * hc - v2.x * hb) / det)
		for piece in Geometry2D.intersect_polygons(wide, facet):
			if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
				continue
			var o := Vector2.ZERO
			for q in piece:
				o += q / piece.size()
			var r2 := 0.0
			for q in piece:
				r2 = maxf(r2, o.distance_squared_to(q))
			MapData.decks.append({"o": o, "poly": piece, "r2": r2 + 1.0, "top": ha + grad.dot(o - pa) + KERB, "grad": grad})
			decks += 1

func _stand(at: Vector2) -> Vector3:
	things.append(at)
	yard.append(at)
	return Vector3(at.x - mid.x, _gy(at), at.y - mid.y)

# ---------------- what stands on it ----------------
## the mast of galvanised steel in the middle, on its square foot of concrete, its two lamps on short arms at the top,
## one to the north and one to the south (lights.gd lights them at dusk)
func _mast() -> void:
	var o := _stand(mid)
	box(o.x - 0.35, o.y - 0.1, o.z - 0.35, 0.7, 0.22, 0.7, "hormigon")
	drum(o + Vector3(0, 0.1, 0), 0.16, 0.16, 0.07, 0x8a8d90, 10)
	drum(o + Vector3(0, 0.08, 0), 0.11, 0.065, MAST_H + 0.04, 0x9aa0a4, 10)
	for s in [-1.0, 1.0]:
		var tip := o + Vector3(0.12 * s, MAST_H + 0.35, -0.75 * s)
		bar(o + Vector3(0, MAST_H, 0), tip, 0.06, 0.06, 0x9aa0a4)
		var head := Transform3D(Basis(Vector3.UP, atan2(0.12 * s, -0.75 * s)).rotated(Vector3(-s * 0.98, 0, 0.16).normalized(), 0.2), tip)
		tbox(head * Transform3D(Basis.from_scale(Vector3(0.36, 0.08, 0.62)), Vector3(0, 0, 0.2)), 0x6a6d70)
		tbox(head * Transform3D(Basis.from_scale(Vector3(0.3, 0.02, 0.52)), Vector3(0, -0.05, 0.2)), "foco")
		var w: Vector3 = transform * (head * Vector3(0, -0.1, 0.2))
		W.lamp_spots.append(w)
		lamps.append(w)
	solid(o + Vector3(0, 2.0, 0), Vector3(0.5, 4.0, 0.5))

## the two concrete covers lying in the grass by the south-west kerb
func _covers() -> void:
	var d := _dir(COVERS)
	var side := Vector2(-d.y, d.x)
	for k in [-0.34, 0.34]:
		var c: Vector2 = mid + d * (R - 1.5) + side * k
		var poly := PackedVector2Array()
		for e in [[-0.28, -0.24], [0.28, -0.24], [0.28, 0.24], [-0.28, 0.24]]:
			poly.append(c + side * float(e[0]) + d * float(e[1]))
		_lay(poly, KERB + 0.004, "hormigon")

## a blue sign of the roundabout before each street that comes into it: a white ring of arrows on a blue disc, on a
## short grey post just inside the kerb
func _signs() -> void:
	for bearing in SIGNS:
		var dir := _dir(bearing)
		var at: Vector2 = mid + dir * (R - 0.7)
		var o := _stand(at)
		var keep := _xf
		_xf = Transform3D(Basis(Vector3(dir.y, 0, -dir.x), Vector3.UP, Vector3(dir.x, 0, dir.y)), o)
		box(-0.03, -0.03, -0.03, 0.06, Y_SIGN - 0.05, 0.06, 0x9a9da0)
		slab(oval(0.0, Y_SIGN, SIGN_R, SIGN_R, 20), 0.04, 0.015, 0x1f5fb0)
		slab(oval(0.0, Y_SIGN, SIGN_R - 0.025, SIGN_R - 0.025, 20), 0.056, 0.0, 0x2a6ec8)
		var ar := SIGN_R * 0.55
		for k in range(3):                         # its three white arrows chasing round
			var a0: float = TAU * k / 3.0
			for m in range(4):
				var u0: float = a0 + m * 0.32
				var u1: float = u0 + 0.32
				bar(Vector3(cos(u0) * ar, Y_SIGN + sin(u0) * ar, 0.07), Vector3(cos(u1) * ar, Y_SIGN + sin(u1) * ar, 0.07), 0.038, 0.01, 0xfdfcf8)
			var tip := Vector3(cos(a0 + 1.28) * ar, Y_SIGN + sin(a0 + 1.28) * ar, 0.07)
			bar(tip, tip + Vector3(cos(a0 + 1.28 - 2.4) * 0.075, sin(a0 + 1.28 - 2.4) * 0.075, 0), 0.034, 0.01, 0xfdfcf8)
			bar(tip, tip + Vector3(cos(a0 + 1.28 + 2.2) * 0.075, sin(a0 + 1.28 + 2.2) * 0.075, 0), 0.034, 0.01, 0xfdfcf8)
		_xf = _xf * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)       # its back, grey
		slab(oval(0.0, Y_SIGN, SIGN_R, SIGN_R, 20), -0.035, 0.0, 0x9a9da0)
		_xf = keep
		solid(o + Vector3(0, 0.6, 0), Vector3(0.2, 1.2, 0.2))
		signs += 1
