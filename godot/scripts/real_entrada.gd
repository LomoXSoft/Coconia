extends "res://scripts/obra.gd"
## The way into the pedestrian Calle Real from the Calle del Teniente Infante (the user, 29 November 2026: "Si, haz la
## entrada"; the second element of that stretch, after the bank's corner: real_banco.gd). Street View, November 2024,
## from the crossing:
##   - the street's own floor comes out to a kerb painted yellow that crosses its mouth: grey setts down the middle,
##     which open out like a trumpet between two curved rows of pale granite, and reddish brick to either side -- round
##     the coupon kiosk on the bank's corner, and by the corner of the beer hall;
##   - along the beer hall's front on the Teniente Infante, a pavement of white and red-brown tiles in chequers behind
##     the same yellow kerb, a row of slim iron bollards just inside it and a litter bin;
##   - the round sign that shuts the street to traffic (white, ringed in red) on its post at the beer hall's corner, a
##     guard stone at the foot of that corner, a drain grate across the setts and iron covers here and there.
## In the game the asphalt of the Teniente Infante runs from wall to wall, and its cars keep to the right, the north
## (traffic.gd: 1.25 m off the middle), so the pavement is 1.7 m wide where the real one is some 2.5; and west of the
## kiosk the kerb dies into the bank's corner, for there the asphalt passes right by the bank's front.
## Nothing here is solid: it is floor (laid on the relief, 4.5 to 8.5 cm over the ground: MapData.ups stands people on
## it, data/aceras_suelos.json) and a kerb anybody steps over. The bollards, the sign and the bin are the town's own
## street furniture (world.extra_props: props.gd), which a car knocks down.
## The beer hall itself ("La Antigua Joya", the user's name), its awning and its terrace are another element.

const Banco = preload("res://scripts/real_banco.gd")

const BAR := "tinf_11"                    # the beer hall's house on the map
const BAR_A := Vector2(-84.54, 98.31)     # its corner on the Calle Real...
const BAR_B := Vector2(-69.77, 96.06)     # ...the east end of its front on the Teniente Infante...
const BAR_C := Vector2(-84.81, 84.51)     # ...and the north end of its side on the Calle Real
const MID := Vector2(-87.4, 100.0)        # this place's own middle, on the map
const NORTH := 97.4                       # where its floor begins, over the street's own (z, on the map)
const RAMP := 0.9                         # over this far from there it comes up from JOIN to BASE
const JOIN := 0.0                         # (the street's own brick is 1.5 cm under the ground and its setts 0.5: a lip of under 2 cm, which the screen's ink does not draw)
const BASE := 0.045                       # the brick, over the ground
const STEP := 0.013                       # each layer over the one under it (the setts and the chequers 1, the pale rows and the iron 2, the kerb 3)
const WIDE := 1.7                         # the chequered pavement, from the wall to the kerb's edge
const KERB_W := 0.16
const LANE := 1.4                         # half the lane of setts down the street before the trumpet (real_cruce.gd: MINE)
const TILES_FROM := 1.2                   # the chequers begin this far along the beer hall's front; brick before
const KERB: Array = [Vector2(-94.0, 101.55), Vector2(-92.0, 101.25), Vector2(-90.6, 100.85), Vector2(-89.0, 100.5)]     # the kerb's line between the bank's corner and the beer hall's pavement (the cars' side is 0.25 to 0.6 m beyond it)
const WEST_FLARE := [98.9, 1.0, 2.1]      # the west row of pale setts: where it leaves the straight (z), how far west and how far south it goes on
const EAST_FLARE := [98.6, 0.9, 1.6]
const BOLLARDS: Array = [2.6, 4.5, 6.4, 8.3, 10.2, 12.1, 14.0]          # along the beer hall's front (the zebra crossing before them is left clear)
const BOLLARDS_WEST: Array = [Vector2(-94.3, 101.22), Vector2(-92.5, 100.98)]
const BIN := 11.15
const YELLOW := 0xd2a622
const IRON_HEX := 0x3a3a3f
const HOLE := 0x141416
const PALE := 0xb9b5ab

var kerb := PackedVector2Array()          # the yellow kerb's outer edge, on the map: from the bank's corner to the east end of the beer hall's pavement, and in to its wall
var paved := PackedVector2Array()         # all that it paves, on the map
var tiled := PackedVector2Array()         # ...of which the chequered pavement
var setts := PackedVector2Array()         # ...and the trumpet of setts
var bollards: Array = []                  # where its bollards stand, on the map
var sign_at := Vector2.ZERO
var bin_at := Vector2.ZERO
var area := 0.0
var _u := Vector2.RIGHT                   # along the beer hall's front, eastwards
var _n := Vector2.DOWN                    # out of it
var _ramp := PackedVector2Array()
var _reach := PackedVector2Array()        # `paved` and 7 cm more to the north: what lies over the brick begins that much before it, so the brick's edge does not show under theirs

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo", "adoquin":      # the Calle Real's own brick and setts (empedrado.gd), by the map's own metres: they go on with no seam
			var pm := StandardMaterial3D.new()
			pm.albedo_texture = load("res://assets/empedrado/%s.png" % key)
			pm.uv1_triplanar = true
			pm.uv1_world_triplanar = true
			pm.uv1_scale = Vector3.ONE / 2.0
			pm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			pm.roughness = 1.0
			m = pm
		"damero":                   # white and red-brown tiles of 30 cm, in chequers, their joints grey (UVs: one for every two tiles, along the kerb)
			var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
			var rng := RandomNumberGenerator.new()
			rng.seed = 2024
			for ty in range(2):
				for tx in range(2):
					var tile := Color(0.8, 0.78, 0.72) if (tx + ty) % 2 == 0 else Color(0.56, 0.38, 0.34)
					var worn := 0.92 + rng.randf() * 0.1
					for y in range(32):
						for x in range(32):
							var k := worn * (0.96 + rng.randf() * 0.08)
							var c := Color(tile.r * k, tile.g * k, tile.b * k)
							if x == 0 or y == 0:
								c = Color(0.5, 0.47, 0.43)
							img.set_pixel(tx * 32 + x, ty * 32 + y, c)
			img.generate_mipmaps()
			var dm := StandardMaterial3D.new()
			dm.albedo_texture = ImageTexture.create_from_image(img)
			dm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			dm.roughness = 1.0
			m = dm
		_:
			return super(key)
	_mats[key] = m
	return m

## false: the map has not got the beer hall's house where this expects it, or the bank's corner is not built
func build(world) -> bool:
	W = world
	var seen := 0
	for hd in MapData.houses:
		if String(hd["id"]) != BAR:
			continue
		var raw: Array = hd["pieces"][0]["ring"]
		for i in range(0, raw.size() - 1, 2):
			var q := Vector2(float(raw[i]), float(raw[i + 1]))
			if q.distance_to(BAR_A) < 0.1 or q.distance_to(BAR_B) < 0.1 or q.distance_to(BAR_C) < 0.1:
				seen += 1
	if seen != 3 or W.get("real_banco") == null:
		return false
	level = MapData.height(MID)
	transform = Transform3D(Basis.IDENTITY, Vector3(MID.x, level, MID.y))
	W.add_child(self)
	_u = (BAR_B - BAR_A).normalized()
	_n = Vector2(-_u.y, _u.x)
	_ramp = PackedVector2Array([Vector2(-94.2, NORTH - 0.5), Vector2(BAR_A.x + 0.2, NORTH - 0.5), Vector2(BAR_A.x + 0.2, NORTH + RAMP), Vector2(-94.2, NORTH + RAMP)])
	_outline()
	_floor()
	_kerb()
	_iron()
	_stone()
	_furniture()
	_no_furniture(paved)
	var long := BAR_A.distance_to(BAR_B)     # (those bands take a slanting strip badly: the chequered pavement metre by metre, wall to kerb and a little more)
	var at := 0.0
	while at < long and W.get("sin_muebles") != null:
		var box := Rect2(BAR_A + _u * at - _n * 0.2, Vector2.ZERO)
		for q: Vector2 in [BAR_A + _u * (at + 1.0) - _n * 0.2, BAR_A + _u * at + _n * (WIDE + 0.3), BAR_A + _u * (at + 1.0) + _n * (WIDE + 0.3)]:
			box = box.expand(q)
		W.sin_muebles.append(box)
		at += 1.0
	_commit()
	for c in get_children():                 # (floor: it casts no shadow, as the streets' own sheets cast none)
		if c is MeshInstance3D:
			(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return true

# ---------------- what it paves ----------------
## the kerb's line and the outline of everything inside it
func _outline() -> void:
	kerb = PackedVector2Array([Banco.PB])
	for q: Vector2 in KERB:
		kerb.append(q)
	kerb.append(BAR_A + _n * WIDE)
	kerb.append(BAR_B + _n * WIDE)
	kerb.append(BAR_B + _n * 0.02)
	var cut: Vector2 = (Banco.PC - Banco.PB).normalized()        # along the bank's cut corner, towards the Calle Real
	var into := Vector2(cut.y, -cut.x)
	if into.dot(Banco.PB - MID) < 0.0:
		into = -into                                             # (into the bank)
	var side: Vector2 = (BAR_C - BAR_A).normalized()             # up the beer hall's side
	var out := PackedVector2Array()
	out.append(Banco.PB + cut * ((NORTH - Banco.PB.y) / cut.y) + into * 0.05)       # the cut corner's wall, where the floor begins
	out.append(BAR_A + side * ((NORTH - BAR_A.y) / side.y) + Vector2(0.05, 0.0))    # the beer hall's side, there
	out.append(BAR_A + Vector2(0.05, -0.05))
	out.append(BAR_B - _n * 0.05)
	for i in range(kerb.size() - 2, 0, -1):
		out.append(kerb[i])
	out.append(Banco.PB + into * 0.05)
	_reach = out.duplicate()
	_reach[0] += Vector2(0.0, -0.07)
	_reach[1] += Vector2(0.0, -0.07)
	_reach = _ccw(_reach)
	paved = _ccw(out)
	for i in range(paved.size()):
		var b: Vector2 = paved[(i + 1) % paved.size()]
		area += (paved[i].x * b.y - b.x * paved[i].y) / 2.0
	area = absf(area)

## the middle of the Calle Real's setts and how far they reach to each side at a z of the map: the narrow lane the
## crossing's strips leave all down the street (real_cruce.gd MINE, since 2 December 2026: the photos have it so to
## the trumpet), or with `own` as empedrado.gd lays them
func _setts_at(z: float, own := false) -> Vector2:
	var s := _own_setts_at(z)
	return s if own else Vector2(s.x, minf(s.y, LANE))

func _own_setts_at(z: float) -> Vector2:
	for r in MapData.roads:
		if int(r["k"]) != 2 or String(r.get("n", "")) != "Calle Real":
			continue
		var p: PackedInt32Array = r["p"]
		for i in range(p.size() - 1):
			var a: Vector2 = MapData.nodes[p[i]]
			var b: Vector2 = MapData.nodes[p[i + 1]]
			if minf(a.y, b.y) > 96.0 or maxf(a.y, b.y) < 100.0 or absf(a.x - MID.x) > 6.0:
				continue
			var t := (z - a.y) / (b.y - a.y)
			var h0 := clampf(float(MapData.clr[p[i]]) - 1.1, 1.4, 2.3)
			var h1 := clampf(float(MapData.clr[p[i + 1]]) - 1.1, 1.4, 2.3)
			return Vector2(lerpf(a.x, b.x, t), lerpf(h0, h1, t))
	return Vector2(-87.35, 2.05)

## a row of pale setts: down the straight edge of the setts from the floor's north end, then out in a curve past the
## kerb (side: -1 the west one, 1 the east one). [the edge's own line, the same 14 cm further into the setts]
func _row(side: float, flare: Array) -> Array:
	var edge := PackedVector2Array()
	var z := NORTH - 0.3
	while z < float(flare[0]) - 0.01:
		var s := _setts_at(z)
		edge.append(Vector2(s.x + side * s.y, z))
		z += 0.3
	var s0 := _setts_at(float(flare[0]))
	var out: float = float(flare[1]) + _setts_at(float(flare[0]), true).y - s0.y     # (out to the same spot at the kerb as when the trumpet began at the street's own width)
	for k in range(9):
		var f := k / 8.0
		edge.append(Vector2(s0.x + side * (s0.y + out * f * f), float(flare[0]) + float(flare[2]) * f))
	var inner := PackedVector2Array()
	for i in range(edge.size()):
		var d: Vector2 = (edge[mini(i + 1, edge.size() - 1)] - edge[maxi(i - 1, 0)]).normalized()
		inner.append(edge[i] + Vector2(-d.y, d.x) * 0.14 * side)        # (going south, the setts are to the left of the west row)
	return [edge, inner]

func _floor() -> void:
	_put(paved, 0, "ladrillo")
	var west := _row(-1.0, WEST_FLARE)
	var east := _row(1.0, EAST_FLARE)
	var raw := PackedVector2Array()
	for q: Vector2 in west[0]:
		raw.append(q)
	for i in range(east[0].size() - 1, -1, -1):
		raw.append(east[0][i])
	for part: PackedVector2Array in _within(raw):
		if part.size() > setts.size():
			setts = part
	_put(setts, 1, "adoquin")
	for pair: Array in [[west, WEST_FLARE], [east, EAST_FLARE]]:      # the pale rows, from where each begins to curve
		var row: Array = pair[0]
		var from: float = float(pair[1][0]) - 0.31
		var band := PackedVector2Array()
		for q: Vector2 in row[0]:
			if q.y >= from:
				band.append(q)
		for i in range(row[1].size() - 1, -1, -1):
			if row[0][i].y >= from:
				band.append(row[1][i])
		for part: PackedVector2Array in _within(band):
			_put(part, 2, PALE)
	var a := BAR_A + _u * TILES_FROM
	tiled = _ccw(PackedVector2Array([a - _n * 0.05, BAR_B - _n * 0.05, BAR_B + _n * WIDE, a + _n * WIDE]))
	_put(tiled, 1, "damero")

## the kerb: a band of stone painted yellow along its line, a little proud of the floor behind it, and its two faces
func _kerb() -> void:
	var inner := PackedVector2Array()
	for i in range(kerb.size()):
		var d0: Vector2 = (kerb[i] - kerb[maxi(i - 1, 0)]).normalized() if i > 0 else (kerb[1] - kerb[0]).normalized()
		var d1: Vector2 = (kerb[mini(i + 1, kerb.size() - 1)] - kerb[i]).normalized() if i < kerb.size() - 1 else d0
		var n0 := Vector2(d0.y, -d0.x)                       # (the floor is to the left of the way the line runs)
		var n1 := Vector2(d1.y, -d1.x)
		inner.append(kerb[i] + (n0 + n1) / (1.0 + n0.dot(n1)) * KERB_W)
	var band := PackedVector2Array()
	for q: Vector2 in kerb:
		band.append(q)
	for i in range(inner.size() - 1, -1, -1):
		band.append(inner[i])
	_put(band, 3, YELLOW)
	_face(kerb, -0.06, 3, YELLOW, -1.0)
	_face(inner, 0.0, 3, YELLOW, 1.0)

## the drain grate across the setts and the iron covers
func _iron() -> void:
	var s := _setts_at(99.0)
	var g := Vector2(s.x - 0.25, 99.0)
	_put(_rect(g, Vector2.RIGHT, 0.78, 0.32), 2, IRON_HEX)
	for k in range(6):
		_put(_rect(g + Vector2(-0.3 + k * 0.12, 0.0), Vector2.RIGHT, 0.055, 0.24), 3, HOLE)
	_put(_round(Vector2(s.x + 0.95, 99.55), 0.13), 2, IRON_HEX)
	_put(_round(Vector2(s.x - 1.1, 98.2), 0.1), 2, IRON_HEX)
	var cover := BAR_A + _u * 0.55 + _n * 0.75                # the square cover in the brick by the beer hall's corner
	_put(_rect(cover, _u, 0.5, 0.5), 1, IRON_HEX)
	_put(_rect(cover, _u, 0.4, 0.4), 2, 0x47474c)
	var hole := Vector2(-91.25, 101.82)                       # the manhole in the asphalt at the kerb's corner
	_put(_round(hole, 0.36), 0, IRON_HEX, 0.013)
	_put(_round(hole, 0.27), 0, 0x47474c, 0.026)

## the guard stone at the foot of the beer hall's corner
func _stone() -> void:
	var at := BAR_A + Vector2(-0.1, 0.12)
	var q := _p3(at, 0.0)
	ball(q + Vector3(0, 0.12, 0), 0.21, PALE, 1.25, 9, 5)
	pieces += 1

## the town's own street furniture, standing where the photos have it (world.extra_props: props.gd makes it)
func _furniture() -> void:
	for s: float in BOLLARDS:
		bollards.append(BAR_A + _u * s + _n * (WIDE - 0.3))
	for q: Vector2 in BOLLARDS_WEST:
		bollards.append(q)
	for q: Vector2 in bollards:
		W.extra_props.append(["bollard", q, 0.0, 1])
	sign_at = BAR_A + Vector2(-0.3, -0.8)
	W.extra_props.append(["sign", sign_at, 0.0, 1])           # (variant 1: white, ringed in red -- no vehicles; it looks south, at the crossing)
	bin_at = BAR_A + _u * BIN + _n * (WIDE - 0.45)
	W.extra_props.append(["bin", bin_at, atan2(_n.x, _n.y), 0])

## no random furniture on that ground, no car parked at random (world.sin_muebles: Rect2s), in bands two metres deep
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
			W.sin_muebles.append(Rect2(Vector2(x0, z), Vector2(x1 - x0, 2.0)))
		z += 2.0

# ---------------- laying things on the ground ----------------
func _ccw(p: PackedVector2Array) -> PackedVector2Array:
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	return p

## how far over the ground the brick is at a spot of the map: BASE, but for the first RAMP of the mouth, where it comes
## up from JOIN so that it meets the street's own floor without a step
func _base(q: Vector2) -> float:
	if q.x > BAR_A.x + 0.2 or q.y >= NORTH + RAMP:
		return BASE
	return lerpf(JOIN, BASE, clampf((q.y - NORTH) / RAMP, 0.0, 1.0))

func _p3(q: Vector2, lift: float) -> Vector3:
	return Vector3(q.x - MID.x, MapData.height(q) - level + lift, q.y - MID.y)

## the relief's facets under a rectangle of the map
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

## what of an outline is inside the kerb (and from a hand's breadth before the brick begins)
func _within(poly: PackedVector2Array) -> Array:
	var out: Array = []
	if poly.size() < 3:
		return out
	for piece in Geometry2D.intersect_polygons(_ccw(poly), _reach):
		if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
			out.append(piece)
	return out

func _rect(mid: Vector2, way: Vector2, long: float, wide: float) -> PackedVector2Array:
	var n := Vector2(-way.y, way.x) * wide / 2.0
	var h := way * long / 2.0
	return PackedVector2Array([mid - h - n, mid + h - n, mid + h + n, mid - h + n])

func _round(mid: Vector2, r: float, sides := 14) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in range(sides):
		out.append(mid + Vector2(cos(k * TAU / sides), sin(k * TAU / sides)) * r)
	return out

## A flat piece of this outline (on the map) laid on the ground: `layer` layers over the brick (or, with `lift`, that
## far over the bare ground instead), cut along the relief's facets and where the ramp of the mouth ends, so that it
## neither floats nor sinks anywhere. The chequers get their UVs along the beer hall's front.
func _put(poly: PackedVector2Array, layer: int, key, lift := -1.0) -> void:
	if poly.size() < 3:
		return
	pieces += 1
	poly = _ccw(poly)
	var parts: Array = []
	if lift >= 0.0:
		parts.append(poly)
	else:
		for piece in Geometry2D.intersect_polygons(poly, _ramp):
			parts.append(piece)
		for piece in Geometry2D.clip_polygons(poly, _ramp):
			parts.append(piece)
	var with_uv: bool = key is String and String(key) == "damero"
	for part: PackedVector2Array in parts:
		if part.size() < 3 or Geometry2D.is_polygon_clockwise(part):
			continue
		for facet: PackedVector2Array in _facets(_box_of(part)):
			for piece in Geometry2D.intersect_polygons(part, facet):
				if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
					continue
				var idx := Geometry2D.triangulate_polygon(piece)
				for t in range(0, idx.size(), 3):
					var c: Array = [piece[idx[t]], piece[idx[t + 1]], piece[idx[t + 2]]]
					var v: Array = []
					var uvs: Array = []
					for q: Vector2 in c:
						v.append(_p3(q, lift if lift >= 0.0 else _base(q) + STEP * layer))
						uvs.append(Vector2((q - BAR_A).dot(_u), (q - BAR_A).dot(_n)) / 0.6)
					tri(v[0], v[1], v[2], key, Vector3.UP, uvs if with_uv else null)

## an upright face along a line of the map, from `layer` layers over the brick down to `foot` over the ground (below
## zero: into it) or, with foot 0, down to the brick; it looks to the right of the way the line runs (side -1) or to
## its left (1). Cut along the relief's facets as the floor is, so its top edge is the floor's own.
func _face(line: PackedVector2Array, foot: float, layer: int, key, side: float) -> void:
	pieces += 1
	for i in range(line.size() - 1):
		var d: Vector2 = (line[i + 1] - line[i]).normalized()
		var n := Vector2(d.y, -d.x) * side
		var seg := PackedVector2Array([line[i], line[i + 1]])
		for facet: PackedVector2Array in _facets(_box_of(seg)):
			for bit: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(seg, facet):
				for k in range(bit.size() - 1):
					var a: Vector2 = bit[k]
					var b: Vector2 = bit[k + 1]
					if a.distance_to(b) < 0.001:
						continue
					var fa := foot if foot < 0.0 else _base(a)
					var fb := foot if foot < 0.0 else _base(b)
					quad(_p3(a, fa), _p3(b, fb), _p3(b, _base(b) + STEP * layer), _p3(a, _base(a) + STEP * layer), key, Vector3(n.x, 0.0, n.y))
