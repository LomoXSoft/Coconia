extends "res://scripts/obra.gd"
## The park behind the bus station (the user, 28 Nov 2026, with a street map and a red line round the two: "la estación
## de autobuses y el parque que hay detrás"): the paved square between the Calle del Cristo, the Travesía del Cristo
## and the station's loop, laid out new between 2023 and 2024. From the IGN's orthophoto and the two Street View
## cameras that see it (November 2024: one on the Calle del Cristo by its south-west corner, one at the corner with
## the Travesía); what neither sees well is placed by the orthophoto alone and is approximate (the round table in the
## bed along the Travesía above all).
##
## What it is: grey-mauve setts with patches of red brick by the crossing; at the north-west corner an islet of white
## slabs with a palm in its bed; south of it a square of yellow earth with two lawns, a bench, a lectern and a blue
## board; young trees in round pits of pebbles with white concrete seats between them; tall grey lamps; along the
## Travesía a long bed of shrubs with a round stone table; an earth path down its east side to the loop; and along
## the loop, in an arc, the bays where cars park nose to the square.
##
## No rebake: it is laid over the map's own pedestrian ring and green patch, on the ground as the relief has it (it
## falls three and a half metres from the north-east to the south-west), cut along the relief's facets. Its edge is
## the streets as the game lays them (each stretch a capsule of MapData.fitted_hw); the houses at its north-east
## corner are the map's own. One sheet of floor: every patch is cut out of the setts, none lies on another.
## Coordinates are the map's own (x east, z south); y = 0 the ground at A.

const A := Vector2(360.0, 468.0)
const LIFT := 0.06
## the outline: the middle of the Calle del Cristo, the Travesía, down the east side of the path, the loop's middle
const PARK: Array = [Vector2(319.6, 440.3), Vector2(330.2, 441.7), Vector2(360.0, 453.4), Vector2(374.0, 458.6), Vector2(382.6, 461.6), Vector2(383.3, 464.6), Vector2(385.3, 473.2),
	Vector2(386.9, 477.0), Vector2(390.2, 489.3), Vector2(392.5, 497.0), Vector2(389.2, 502.9), Vector2(385.9, 500.7), Vector2(362.0, 485.8), Vector2(358.2, 484.4), Vector2(354.2, 484.0),
	Vector2(350.3, 484.6), Vector2(346.5, 486.1), Vector2(343.2, 488.4), Vector2(340.6, 491.4), Vector2(338.8, 495.0), Vector2(337.9, 498.9), Vector2(337.9, 502.6), Vector2(330.5, 476.3)]
## the arc the cars park against, west to east
const ARC: Array = [Vector2(338.2, 477.2), Vector2(345.5, 474.1), Vector2(352.9, 473.7), Vector2(359.7, 474.4), Vector2(366.6, 477.3), Vector2(386.0, 489.1)]
## the islet of white slabs at the north-west corner, the square of yellow earth south of it and its two lawns
const WHITE_ISLE: Array = [Vector2(334.2, 448.8), Vector2(347.3, 453.0), Vector2(343.9, 458.3), Vector2(333.3, 454.5)]
const EARTH: Array = [Vector2(334.3, 458.6), Vector2(345.6, 461.6), Vector2(344.2, 469.6), Vector2(336.2, 468.2)]
const LAWNS: Array = [[Vector2(335.2, 459.8), Vector2(339.6, 461.0), Vector2(336.9, 467.3)], [Vector2(341.2, 461.5), Vector2(344.6, 462.4), Vector2(343.4, 468.6), Vector2(338.6, 467.7)]]
## the bed of shrubs along the Travesía, down to its point by the loop
const BED: Array = [Vector2(350.9, 454.6), Vector2(379.0, 464.6), Vector2(380.4, 468.4), Vector2(383.8, 483.6), Vector2(385.4, 488.2), Vector2(382.2, 483.9), Vector2(377.2, 471.9), Vector2(350.5, 455.6)]
const ROUND := Vector2(376.3, 467.2)            # the round table in it
## the earth path down the east side
const PATH: Array = [Vector2(379.6, 462.9), Vector2(383.2, 460.6), Vector2(384.3, 464.4), Vector2(386.3, 473.0), Vector2(387.9, 476.8), Vector2(391.2, 489.1), Vector2(393.7, 497.2), Vector2(389.8, 504.2),
	Vector2(385.2, 501.3), Vector2(386.6, 490.0), Vector2(384.0, 483.4), Vector2(380.6, 468.3)]       # (a metre past the park's east edge and into the streets: a cutter must not end on an edge of what it cuts)
const TREES: Array = [Vector2(338.9, 472.6), Vector2(345.4, 471.2), Vector2(352.1, 470.2), Vector2(357.9, 470.8), Vector2(350.4, 461.1), Vector2(366.2, 474.6)]
const SEATS: Array = [[Vector2(341.9, 472.2), -0.35], [Vector2(348.8, 470.7), -0.1], [Vector2(355.0, 470.3), 0.08], [Vector2(347.9, 459.0), 1.0], [Vector2(353.7, 462.4), 0.5], [Vector2(357.2, 460.2), 0.35], [Vector2(360.4, 461.6), 0.35]]
const PEBBLE := 0xb9b4a8
const POST := 0x8f969b

var blocks: Array = []
var lamps: Array = []
var trees := 0
var seats := 0
var bays := 0
var floor_poly := PackedVector2Array()  # the park's ground, on the map
var paved := 0.0                    # square metres of floor really laid, patches and all (the triangles' own area)
var lost := 0.0                     # ...that would not be laid (a piece that would not be triangulated)
var _caps: Array = []

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"adoquin":          # the grey-mauve setts
			m = W._tmat(0xa39a9f, "pavement", 0.9)
		"rojo":             # the patches of red brick
			m = W._tmat(0xb3523f, "pavement", 0.7)
		"losa":             # the white slabs of the islet
			m = W._tmat(0xe4e1d8, "pavement", 1.4)
		"albero":           # the yellow earth
			m = W._tmat(0xd9b862, "tierra", 3.0)
		"cesped":
			m = W._tmat(0x7da04e, "leaf", 2.0)
		"mantillo":         # the beds' dark earth
			m = W._tmat(0x6f5a44, "tierra", 2.5)
		"asfalto":
			m = W._tmat(0x6f6c73, "asphalt", 3.0)
		"bordillo", "blanco":
			m = Tex.mat("granular_concrete", Color(0.9, 0.89, 0.85) if String(key) == "blanco" else Color(0.8, 0.78, 0.74))
		"hoja":
			m = W._tmat(0x5f8a3e, "leaf", 1.5)
		"arbusto":
			m = W._tmat(0x55683f, "leaf", 1.0)
		"palma":
			m = W._tmat(0x6f9a3e, "leaf", 1.0)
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

func build(world) -> void:
	W = world
	level = MapData.height(A)
	transform = Transform3D(Basis.IDENTITY, Vector3(A.x, level, A.y))
	W.add_child(self)
	_ground_plan()
	_floors()
	_islet()
	_garden()
	_trees_and_seats()
	_bed()
	_lamps()
	home()
	_commit()

# ---------------- the frame ----------------
func map_at(u: float, v: float) -> Vector2:
	return A + Vector2(u, v)

func to_uv(p: Vector2) -> Vector2:
	return p - A

## a spot of the map as a point of the frame, `lift` over the ground there
func _on(w: Vector2, lift: float) -> Vector3:
	return Vector3(w.x - A.x, MapData.height(w) - level + lift, w.y - A.y)

func _poly(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array(pts)
	if Geometry2D.is_polygon_clockwise(out):
		out.reverse()
	return out

## ...and says how many square metres it really laid (the triangles' own area, on the map)
func _lay_map(wpoly: PackedVector2Array, lift: float, key) -> float:
	var laid := 0.0
	if wpoly.size() < 3:
		return laid
	pieces += 1
	if Geometry2D.is_polygon_clockwise(wpoly):
		wpoly.reverse()
	var bx := Rect2(wpoly[0], Vector2.ZERO)
	for q in wpoly:
		bx = bx.expand(q)
	var g: float = MapData.rg
	for i in range(int(floor((bx.position.x - MapData.rx0) / g)), int(floor((bx.end.x - MapData.rx0) / g)) + 1):
		for j in range(int(floor((bx.position.y - MapData.rz0) / g)), int(floor((bx.end.y - MapData.rz0) / g)) + 1):
			var cell := Vector2(MapData.rx0 + i * g, MapData.rz0 + j * g)
			for facet in [PackedVector2Array([cell, cell + Vector2(g, 0), cell + Vector2(g, g)]), PackedVector2Array([cell, cell + Vector2(g, g), cell + Vector2(0, g)])]:
				if Geometry2D.is_polygon_clockwise(facet):
					facet.reverse()
				for piece in Geometry2D.intersect_polygons(wpoly, facet):
					if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
						continue
					var idx := Geometry2D.triangulate_polygon(piece)
					if idx.is_empty():              # (a piece it will not triangulate, pinched to no width somewhere: shrunk a hair and grown back it comes apart into sound ones)
						var got := 0.0
						var tris: Array = []            # (gathered first and laid once: the two ways never lie on each other)
						for small: PackedVector2Array in _outer(Geometry2D.offset_polygon(piece, -0.002)):
							for sound: PackedVector2Array in _outer(Geometry2D.offset_polygon(small, 0.002)):
								var idx2 := Geometry2D.triangulate_polygon(sound)
								for t in range(0, idx2.size(), 3):
									tris.append([sound[idx2[t]], sound[idx2[t + 1]], sound[idx2[t + 2]]])
									got += absf((sound[idx2[t + 1]] - sound[idx2[t]]).cross(sound[idx2[t + 2]] - sound[idx2[t]])) / 2.0
						if got < _area(piece) - 0.001:      # (nor that: its convex parts, each a fan -- the engine writes an error in the log when it cannot, so this comes last)
							var fans: Array = []
							var fanned := 0.0
							for part: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(piece):
								for t in range(1, part.size() - 1):
									fans.append([part[0], part[t], part[t + 1]])
									fanned += absf((part[t] - part[0]).cross(part[t + 1] - part[0])) / 2.0
							if fanned > got:
								tris = fans
								got = fanned
						for tr: Array in tris:
							tri(_on(tr[0], lift), _on(tr[1], lift), _on(tr[2], lift), key, Vector3.UP)
						laid += got
						lost += maxf(0.0, _area(piece) - got)
						continue
					for t in range(0, idx.size(), 3):
						tri(_on(piece[idx[t]], lift), _on(piece[idx[t + 1]], lift), _on(piece[idx[t + 2]], lift), key, Vector3.UP)
						laid += absf((piece[idx[t + 1]] - piece[idx[t]]).cross(piece[idx[t + 2]] - piece[idx[t]])) / 2.0
	return laid

## no random furniture on that ground, no car parked at random (world.sin_muebles: Rect2s): the ground itself, in
## bands two metres deep, each as wide as the ground is across its middle -- not its bounding box, which would take
## in the streets round it
func _no_furniture(ground_poly: PackedVector2Array) -> void:
	if W.get("sin_muebles") == null or ground_poly.size() < 3:
		return
	var lo := ground_poly[0]
	var hi := ground_poly[0]
	for q in ground_poly:
		lo = lo.min(q)
		hi = hi.max(q)
	var z := lo.y
	while z < hi.y:
		var mid := z + 1.0
		var x0 := INF
		var x1 := -INF
		for part: PackedVector2Array in Geometry2D.intersect_polygons(ground_poly, PackedVector2Array([Vector2(lo.x - 1.0, mid - 0.01), Vector2(hi.x + 1.0, mid - 0.01), Vector2(hi.x + 1.0, mid + 0.01), Vector2(lo.x - 1.0, mid + 0.01)])):
			for q in part:
				x0 = minf(x0, q.x)
				x1 = maxf(x1, q.x)
		if x1 - x0 > 1.0:
			W.sin_muebles.append(Rect2(Vector2(x0 + 0.3, z), Vector2(x1 - x0 - 0.6, 2.0)))
		z += 2.0

func _outer(list: Array) -> Array:
	var out: Array = []
	for p: PackedVector2Array in list:
		if p.size() >= 3 and not Geometry2D.is_polygon_clockwise(p):
			out.append(p)
	return out

func _minus(polys: Array, cutters: Array) -> Array:
	for c: PackedVector2Array in cutters:
		var kept: Array = []
		for p: PackedVector2Array in polys:
			kept.append_array(_cut(p, c))
		polys = kept
	return polys

## One piece less one cutter. A cutter lying wholly inside the piece would leave a hole (and the hole is not a piece:
## the outline would be kept whole, the cutter's patch then lying on it): the piece is split in two through the
## cutter's middle first, so that the cut reaches an edge of each half.
func _cut(p: PackedVector2Array, c: PackedVector2Array, depth := 0) -> Array:
	var res := Geometry2D.clip_polygons(p, c)
	var hole := false
	for r in res:
		if Geometry2D.is_polygon_clockwise(r):
			hole = true
	if not hole or depth > 3:
		return _outer(res)
	var lo := c[0]
	var hi := c[0]
	for q in c:
		lo = lo.min(q)
		hi = hi.max(q)
	var mx := (lo.x + hi.x) / 2.0
	var out: Array = []
	for half in [PackedVector2Array([Vector2(mx - 1e5, -1e5), Vector2(mx, -1e5), Vector2(mx, 1e5), Vector2(mx - 1e5, 1e5)]), PackedVector2Array([Vector2(mx, -1e5), Vector2(mx + 1e5, -1e5), Vector2(mx + 1e5, 1e5), Vector2(mx, 1e5)])]:
		for h: PackedVector2Array in _outer(Geometry2D.intersect_polygons(p, half)):
			out.append_array(_cut(h, c, depth + 1))
	return out

func _and(polys: Array, with: PackedVector2Array) -> Array:
	var out: Array = []
	for p: PackedVector2Array in polys:
		out.append_array(_outer(Geometry2D.intersect_polygons(p, with)))
	return out

func _area(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in range(p.size()):
		s += p[i].x * p[(i + 1) % p.size()].y - p[(i + 1) % p.size()].x * p[i].y
	return absf(s) / 2.0

func _circle(c: Vector2, r: float, n := 16) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(n):
		out.append(c + Vector2(cos(TAU * i / n), sin(TAU * i / n)) * r)
	return _poly(Array(out))

## the palm's bed on the islet: a long rounded one
func _palm_bed() -> PackedVector2Array:
	var a := Vector2(335.9, 451.3)
	var b := Vector2(341.4, 453.0)
	var d := (b - a).normalized()
	var th := atan2(d.y, d.x)
	var out := PackedVector2Array()
	for k in range(9):
		var t := th - PI / 2.0 + PI * k / 8.0
		out.append(b + Vector2(cos(t), sin(t)) * 1.35)
	for k in range(9):
		var t := th + PI / 2.0 + PI * k / 8.0
		out.append(a + Vector2(cos(t), sin(t)) * 1.35)
	return _poly(Array(out))

## The park's ground: its outline less the streets round it, as the game lays them, and less the map's houses.
func _ground_plan() -> void:
	for sg in MapData.segs:
		if int(sg.road["k"]) != 0:
			continue
		if MapData.seg_point(sg, A).distance_to(A) > 80.0:
			continue
		var d: Vector2 = sg.b - sg.a
		if d.length() < 0.01:
			continue
		var hw: float = MapData.fitted_hw(sg)
		var th := atan2(d.y, d.x)
		var poly := PackedVector2Array()
		for k in range(9):
			var t := th - PI / 2.0 + PI * k / 8.0
			poly.append(sg.b + Vector2(cos(t), sin(t)) * hw)
		for k in range(9):
			var t := th + PI / 2.0 + PI * k / 8.0
			poly.append(sg.a + Vector2(cos(t), sin(t)) * hw)
		if Geometry2D.is_polygon_clockwise(poly):
			poly.reverse()
		_caps.append(poly)
	var houses: Array = []
	var box := Rect2(Vector2(315.0, 436.0), Vector2(85.0, 72.0))
	for ring in MapData.outlines:
		var inside := false
		for q in ring:
			if box.has_point(q):
				inside = true
				break
		if inside:
			houses.append_array(Geometry2D.offset_polygon(_poly(Array(ring)), 0.05))
	for p: PackedVector2Array in _minus(_minus([_poly(PARK)], _caps), _outer(houses)):
		if Geometry2D.is_point_in_polygon(Vector2(352.0, 466.0), p):
			floor_poly = p

func _floors() -> void:
	if floor_poly.size() < 3:
		return
	_no_furniture(floor_poly)
	# where the cars park: from the arc to the loop's asphalt
	var bays_zone: Array = ARC.duplicate()
	bays_zone.append_array([Vector2(385.9, 500.7), Vector2(362.0, 485.8), Vector2(358.2, 484.4), Vector2(354.2, 484.0), Vector2(350.3, 484.6), Vector2(346.5, 486.1), Vector2(343.2, 488.4), Vector2(340.6, 491.4)])
	var zone := _poly(bays_zone)
	var reds: Array = [_poly([Vector2(335.7, 472.4), Vector2(337.6, 471.9), Vector2(338.3, 474.6), Vector2(336.4, 475.1)]), _poly([Vector2(337.0, 476.6), Vector2(338.5, 476.0), Vector2(339.5, 478.9), Vector2(337.9, 479.4)])]
	var pits: Array = []
	for t: Vector2 in TREES:
		pits.append(_circle(t, 0.85))
	# One sheet: the small patches first, each later one less all those before it (cut with the whole shapes, never
	# with what of them was laid); the setts are what is left.
	var patches: Array = [[PEBBLE, pits], ["rojo", reds], ["losa", [_circle(ROUND, 2.1, 20)]], ["mantillo", [_palm_bed()]], ["cesped", [_poly(LAWNS[0]), _poly(LAWNS[1])]],
		["losa", [_poly(WHITE_ISLE)]], ["albero", [_poly(EARTH)]], ["mantillo", [_poly(BED)]], ["albero", [_poly(PATH)]], ["asfalto", [zone]]]
	var taken: Array = []
	for patch in patches:
		for shape: PackedVector2Array in patch[1]:
			for p: PackedVector2Array in _minus(_and([floor_poly], shape), taken):
				paved += _lay_map(p, LIFT, patch[0])
		taken.append_array(patch[1])
	for p: PackedVector2Array in _minus([floor_poly], taken):
		paved += _lay_map(p, LIFT, "adoquin")
	# kerbs: round the park where it meets the asphalt (not where the bays do), along the arc, round the beds
	var grown: Array = []
	for c: PackedVector2Array in _caps:
		grown.append_array(Geometry2D.offset_polygon(c, 0.12))
	for i in range(floor_poly.size()):
		var a := floor_poly[i]
		var b := floor_poly[(i + 1) % floor_poly.size()]
		var mid := (a + b) / 2.0
		var by_road := false
		for c: PackedVector2Array in grown:
			if Geometry2D.is_point_in_polygon(mid, c):
				by_road = true
				break
		if by_road and not Geometry2D.is_point_in_polygon(mid + (Vector2(352.0, 466.0) - mid).normalized() * 0.4, zone):
			_kerb(a, b, 0.17)
	for i in range(ARC.size() - 1):
		_kerb(ARC[i], ARC[i + 1], 0.1)
	for ring in [BED, EARTH, WHITE_ISLE]:
		for i in range(ring.size()):
			_kerb(ring[i], ring[(i + 1) % ring.size()], 0.07)
	# the bays' lines, square to the arc
	var total := 0.0
	for i in range(ARC.size() - 1):
		total += (ARC[i + 1] as Vector2).distance_to(ARC[i])
	var n := int(floor(total / 2.6))
	for k in range(n + 1):
		var at := _along(k * total / n)
		var p: Vector2 = at[0]
		var out: Vector2 = at[1]
		var side := Vector2(-out.y, out.x) * 0.06
		var line := _poly([p + out * 0.15 - side, p + out * 4.9 - side, p + out * 4.9 + side, p + out * 0.15 + side])
		for piece: PackedVector2Array in _and(_and([line], zone), floor_poly):
			_lay_map(piece, LIFT + 0.012, 0xf2f0ea)
		if k < n:
			bays += 1

## a spot `s` metres along the arc, and the way out of the park there (to the loop)
func _along(s: float) -> Array:
	for i in range(ARC.size() - 1):
		var a: Vector2 = ARC[i]
		var b: Vector2 = ARC[i + 1]
		var ln := a.distance_to(b)
		if s <= ln or i == ARC.size() - 2:
			var d := (b - a) / ln
			return [a + d * minf(s, ln), Vector2(-d.y, d.x)]
		s -= ln
	return [ARC[0], Vector2(0, 1)]

func _kerb(a: Vector2, b: Vector2, half: float) -> void:
	if a.distance_to(b) < 0.02:
		return
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x) * half
	var q := _poly([a - d * 0.02 - n, b + d * 0.02 - n, b + d * 0.02 + n, a - d * 0.02 + n])
	for piece: PackedVector2Array in _and([q], floor_poly):
		_lay_map(piece, LIFT + 0.025, "bordillo")

# ---------------- what stands on it ----------------
func _g(p: Vector2) -> float:
	return MapData.height(p) - level + LIFT

func _v3(p: Vector2, up := 0.0) -> Vector3:
	return Vector3(p.x - A.x, _g(p) + up, p.y - A.y)

func _mark(p: Vector2) -> void:
	yard.append(p)

func _tree(p: Vector2, tall: float, crown: float) -> void:
	var o := _v3(p)
	drum(o - Vector3(0, 0.2, 0), 0.1, 0.07, tall * 0.55 + 0.2, 0x6b5a45, 7)
	ball(o + Vector3(0, tall * 0.72, 0), crown, "hoja", 0.85, 9, 5)
	ball(o + Vector3(crown * 0.55, tall * 0.64, -crown * 0.3), crown * 0.7, "hoja", 0.85, 8, 5)
	ball(o + Vector3(-crown * 0.5, tall * 0.62, crown * 0.35), crown * 0.68, "hoja", 0.85, 8, 5)
	solid(o + Vector3(0, 1.0, 0), Vector3(0.26, 2.2, 0.26))
	_mark(p)
	trees += 1

func _pine(p: Vector2, tall: float) -> void:
	var o := _v3(p, -LIFT)
	drum(o - Vector3(0, 0.2, 0), 0.2, 0.14, tall * 0.7, 0x5e4a38, 8)
	ball(o + Vector3(0, tall * 0.82, 0), tall * 0.34, "arbusto", 0.6, 10, 5)
	ball(o + Vector3(tall * 0.16, tall * 0.74, tall * 0.1), tall * 0.26, "arbusto", 0.6, 9, 5)
	solid(o + Vector3(0, 1.0, 0), Vector3(0.44, 2.2, 0.44))
	_mark(p)
	trees += 1

func _palm(p: Vector2, tall: float) -> void:
	var o := _v3(p, -LIFT)
	drum(o - Vector3(0, 0.2, 0), 0.42, 0.34, tall + 0.2, 0x7a6448, 10)
	var top := o + Vector3(0, tall, 0)
	for i in range(20):
		var a := TAU * i / 20.0 + 0.3
		var up := 0.35 if (i % 2 == 0) else -0.05
		var dir := Vector3(cos(a), 0, sin(a))
		var ln := 2.8
		var mid := top + dir * ln * 0.5 + Vector3(0, ln * (0.25 + up * 0.5), 0)
		bar(top, mid, 0.5, 0.06, "palma")
		bar(mid, top + dir * ln + Vector3(0, -ln * (0.35 - up), 0), 0.38, 0.05, "palma")
	ball(top, 0.5, 0x6a5a3a, 0.8, 8, 4)
	solid(o + Vector3(0, 1.2, 0), Vector3(0.9, 2.4, 0.9))
	_mark(p)
	trees += 1

## a box lying along `turn` (radians from east, to the south) with its middle over p
func _lying(p: Vector2, turn: float, long: float, wide: float, y0: float, h: float, key) -> void:
	var d := Vector2(cos(turn), sin(turn))
	var a := to_uv(p) - d * long / 2.0
	face(a, a + d * long, _g(p))
	box(0.0, y0, -wide / 2.0, long, h, wide, key)
	home()

func _seat(p: Vector2, turn: float) -> void:        # a white concrete seat
	_lying(p, turn, 2.0, 0.5, -0.1, 0.55, "blanco")
	solid(_v3(p, 0.25), Vector3(2.0, 0.6, 0.5), -turn)
	_mark(p)
	seats += 1

func _islet() -> void:
	_palm(Vector2(335.7, 451.2), 3.6)
	for q in [Vector2(338.4, 452.2), Vector2(339.8, 452.3), Vector2(341.0, 453.1), Vector2(337.2, 451.2)]:
		ball(_v3(q, 0.15), 0.42, "arbusto", 0.7, 8, 4)

func _garden() -> void:
	# the dark bench of slats on the yellow earth, looking east
	var b := Vector2(335.7, 464.0)
	var turn := 1.33
	for i in range(4):
		_lying(b + Vector2(0.11 * i - 0.17, 0.0).rotated(turn - PI / 2.0), turn, 1.7, 0.08, 0.42, 0.03, 0x3d3f42)
	_lying(b + Vector2(-0.26, 0.0).rotated(turn - PI / 2.0), turn, 1.7, 0.035, 0.5, 0.36, 0x3d3f42)
	for s in [-0.7, 0.7]:
		_lying(b + Vector2(s, 0.0).rotated(turn), turn, 0.05, 0.4, -0.1, 0.512, 0x2c2d30)
	solid(_v3(b, 0.4), Vector3(1.7, 0.9, 0.5), -turn)
	_mark(b)
	seats += 1
	# the lectern: a dark board leaning on two legs
	var l := Vector2(336.3, 467.9)
	for s in [-0.3, 0.3]:
		drum(_v3(l + Vector2(0.0, s), -0.1), 0.035, 0.035, 0.95, 0x2c2d30, 6)
	var t := Transform3D(Basis(Vector3(0, 0, 1), 0.5), _v3(l, 0.92)) * Transform3D(Basis.from_scale(Vector3(0.5, 0.03, 0.85)), Vector3.ZERO)
	tbox(t, 0x33363a)
	solid(_v3(l, 0.5), Vector3(0.5, 1.0, 0.9))
	_mark(l)
	# the blue board on its two posts
	var p := Vector2(345.9, 459.6)
	var bt := 0.26
	var d := Vector2(cos(bt), sin(bt))
	var a := to_uv(p) - d * 0.75
	face(a, a + d * 1.5, _g(p))
	box(0.0, 0.5, -0.03, 1.5, 1.5, 0.06, 0x1f5fae)
	box(0.12, 0.72, 0.02, 1.26, 0.9, 0.025, 0xe9edf0)
	box(0.12, 0.72, -0.045, 1.26, 0.9, 0.025, 0xe9edf0)
	for x in [0.06, 1.38]:
		box(x, -0.2, -0.045, 0.06, 0.7, 0.09, 0x1f5fae)
	var title := _text("MADRIDEJOS", Vector3(0.75, 1.78, 0.04), 44, 0xffffff, 0.003)
	title.double_sided = false
	home()
	solid(_v3(p, 1.0), Vector3(1.5, 2.0, 0.14), -bt)
	_mark(p)
	# the drains' grates in the setts by the crossing
	for q in [Vector2(339.4, 470.3), Vector2(340.6, 471.2)]:
		_lying(q, 0.3, 0.7, 0.4, 0.004, 0.012, 0x3a3b3e)

func _trees_and_seats() -> void:
	for i in range(TREES.size()):
		_tree(TREES[i], 3.4 + 0.3 * (i % 3) + (1.2 if i == 4 else 0.0), 1.15 + (0.6 if i == 4 else 0.0))
	for s in SEATS:
		_seat(s[0], s[1])

func _bed() -> void:
	# shrubs along it, thick, grey-green
	var k := 0
	var a := Vector2(352.6, 455.6)
	var b := Vector2(378.6, 465.3)
	for i in range(24):
		var p := a.lerp(b, i / 23.0) + Vector2(0.25, 0.5).rotated(i * 2.4) * (0.5 if i % 2 == 0 else 0.2)
		if p.distance_to(ROUND) < 2.9:
			continue
		ball(_v3(p, 0.3 - LIFT), 0.6 + 0.14 * (i % 3), "arbusto", 0.75, 8, 4)
		k += 1
	for q in [Vector2(378.9, 470.3), Vector2(379.9, 474.2), Vector2(381.0, 477.8)]:
		ball(_v3(q, 0.3 - LIFT), 0.7, "arbusto", 0.75, 8, 4)
	_pine(Vector2(382.9, 481.6), 6.5)
	_pine(Vector2(384.7, 486.4), 5.6)
	# the round table of stone and its ring of seat, open to the square
	var c := _v3(ROUND)
	drum(c, 0.28, 0.22, 0.7, "blanco", 10)
	drum(c + Vector3(0, 0.7, 0), 0.78, 0.78, 0.08, "blanco", 16)
	for i in range(12):
		var t0 := TAU * i / 12.0
		if i == 4 or i == 5:
			continue                    # (the way in, from the south-west)
		var p0 := ROUND + Vector2(cos(t0), sin(t0)) * 1.45
		var p1 := ROUND + Vector2(cos(t0 + TAU / 12.0), sin(t0 + TAU / 12.0)) * 1.45
		bar(_v3(p0, 0.2), _v3(p1, 0.2), 0.36, 0.44, "blanco")
	solid(c + Vector3(0, 0.4, 0), Vector3(1.4, 0.8, 1.4))
	_mark(ROUND)

func _lamp(p: Vector2, tall: float) -> void:
	var o := _v3(p)
	drum(o - Vector3(0, 0.2, 0), 0.075, 0.05, tall + 0.2, POST, 8)
	drum(o + Vector3(0, tall, 0), 0.34, 0.34, 0.07, 0x7d848a, 12)
	drum(o + Vector3(0, tall - 0.012, 0), 0.25, 0.25, 0.012, "foco", 12)
	solid(o + Vector3(0, 1.2, 0), Vector3(0.2, 2.4, 0.2))
	_mark(p)
	var w: Vector3 = transform * (o + Vector3(0, tall - 0.4, 0))
	W.lamp_spots.append(w)
	lamps.append(w)

func _lamps() -> void:
	var total := 0.0
	for i in range(ARC.size() - 1):
		total += (ARC[i + 1] as Vector2).distance_to(ARC[i])
	for f in [0.1, 0.36, 0.62, 0.88]:   # along the arc, on the square's side
		var at := _along(total * f)
		_lamp((at[0] as Vector2) - (at[1] as Vector2) * 0.9, 7.0)
	_lamp(Vector2(346.4, 457.6), 4.2)
	_lamp(Vector2(362.5, 464.6), 7.0)
