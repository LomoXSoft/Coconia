extends "res://scripts/obra.gd"
## The walled plot of the Calle del Teniente Infante, south side, between the casino (tinf_14, tinf_catorce.gd) and the
## tall corner house of the Calle de San Francisco (sfran_b001b): a yard with no house of the map, shut to the street by
## a wall of bare red brick with an old sheet-metal door in it, trees and weeds behind; the house beside it shows the
## yard a tall whitewashed party wall, peeling, with the grey outlines of the houses that once leant on it (the user,
## 3 December 2026, of the gap: «Nos hemos dejado aquí algo? Está vacío»).
##
## Sources: Street View, November 2024 («14 C. Teniente Infante», two places): the wall's height against the casino's
## windows, the door's place and size, the trees over the wall, the party wall's whitewash and its grey marks. The map:
## the plot's outline between the two houses' rings. Mine: the yard's floor and weeds, the back wall, which marks are
## where, the papers on the door (no words on them: the posters are left out).
##
## Frame: origin at the casino's west corner, +x along the street westwards, +z out of it (north, the street).

const A := Vector2(-62.0, 104.56)          # the casino's west corner (tinf_14's ring)...
const B := Vector2(-75.16, 105.34)         # ...and the corner house's east one (sfran_b001b's)
const DEPTH := 0.24                        # the wall's thickness
const TOP := 2.35                          # the wall's top over the street
const DOOR := [4.6, 5.55]                  # the sheet-metal door...
const DOOR_H := 2.05                       # ...and its height
const YARD := [Vector2(-62.0, 104.56), Vector2(-61.13, 112.54), Vector2(-62.43, 121.19), Vector2(-61.89, 127.98), Vector2(-71.2, 130.03), Vector2(-71.39, 125.14), Vector2(-69.43, 125.08), Vector2(-69.7, 121.68), Vector2(-68.68, 121.72), Vector2(-69.19, 116.7), Vector2(-71.37, 116.91), Vector2(-72.17, 109.34), Vector2(-74.73, 109.55), Vector2(-75.16, 105.34)]
const SKIN := [4, 5, 6, 7, 8, 9, 10, 11, 12]   # the corner house's walls the yard sees: the edges from YARD[i]
const BACK := 3                            # the yard's back edge (YARD[3] -> YARD[4]): a wall of its own
const HOUSE_H := 9.3                       # the corner house's height (the map's)
# its trees, and how big each is (the user, 3 Dec 2026: «Podemos poner arboles dentro, para que no quede tan feo»)
const TREES := [[Vector2(-66.2, 117.6), 1.15], [Vector2(-65.0, 108.9), 1.0], [Vector2(-70.6, 107.7), 0.85], [Vector2(-63.9, 113.4), 0.8], [Vector2(-65.6, 124.4), 1.1], [Vector2(-68.9, 128.0), 0.9]]
const MOSS_UP := 0.05
const MOSS_STEP := 0.7
const WEEDS := 52
const SEED := 20261203
const MOSS := 0x6b6e3e
const WEED_COLS := [0x56692c, 0x6f8034, 0x4a5a26, 0x8c8a4a, 0xa49a5c]
const BARK := 0x5a4c40
const BARK_D := 0x473b31
const METAL := 0xd6d4cc
const METAL_D := 0x9c9a94

var fits := false
var ln := 0.0
var out_of := Vector2.ZERO
var skins := 0
var marks := 0
var trees := 0
var weeds := 0
var moss_tris := 0
var back_wall := false
var _ring := PackedVector2Array()           # the yard, in this frame

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the bare red brick
			var pk: String = Tex.pick("brick_orange")
			if pk != "":
				m = Tex.mat(pk, Color(0.86, 0.56, 0.46))
			else:
				var tm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				tm.albedo_color = Color(0.72, 0.38, 0.28)
				m = tm
		"encalado":         # the party wall's whitewash
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.96, 0.93)), 0.14)
		"revoque":          # the grey render the old houses left on it
			m = Tex.mat("painted_plaster_wall", Color(0.74, 0.72, 0.68))
		"musgo":            # the yard's floor, dull green
			var mm: StandardMaterial3D = W._tmat(MOSS, "grass", 1.4)
			mm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = mm
		"hoja":
			m = W._tmat(0x7e9258, "leaf", 1.6)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	var d := (B - A)
	ln = d.length()
	var u := d / ln
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(A.x, 0.0, A.y))
	var lows := 99.0
	var highs := -99.0
	for k in range(9):
		var h := MapData.height(spot(ln * k / 8.0, 0.4))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02
	transform.origin.y = level
	W.add_child(self)
	var found := 0
	for hd in MapData.houses:
		var id := String(hd["id"])
		if id == "tinf_14" or id == "sfran_b001b":
			var raw: Array = hd["pieces"][0]["ring"]
			for i in range(0, raw.size(), 2):
				var p := Vector2(float(raw[i]), float(raw[i + 1]))
				if p.distance_to(A) < 0.05 or p.distance_to(B) < 0.05:
					found += 1
	fits = found == 2
	var inv := transform.affine_inverse()
	for p: Vector2 in YARD:
		var q: Vector3 = inv * Vector3(p.x, level, p.y)
		_ring.append(Vector2(q.x, q.z))
	_tapia()
	_puerta()
	_fondo()
	_medianeras()
	_suelo()
	_commit()
	_prism([Vector2(-0.02, 0.02), Vector2(ln + 0.02, 0.02), Vector2(ln + 0.02, -DEPTH - 0.02), Vector2(-0.02, -DEPTH - 0.02)], -2.0, TOP)
	# the walkers' line keeps off the wall (the map has no house here: Sistemas, 3 Dec)
	MapData.keep_walk_clear(PackedVector2Array([spot(-0.02, 0.02), spot(ln + 0.02, 0.02), spot(ln + 0.02, -DEPTH - 0.02), spot(-0.02, -DEPTH - 0.02)]))

func _gx(x: float) -> float:
	return ground(x, 0.4)

# ---------------- the wall to the street ----------------
func _tapia() -> void:
	var gd := _gx((DOOR[0] + DOOR[1]) / 2.0)
	var hole := Rect2(DOOR[0], gd - 0.02, DOOR[1] - DOOR[0], DOOR_H + 0.02)
	masonry(0.0, ln, -1.5, TOP, [hole], [], "ladrillo", "ladrillo")
	quad(Vector3(ln, TOP, -DEPTH), Vector3(0.0, TOP, -DEPTH), Vector3(0.0, -1.5, -DEPTH), Vector3(ln, -1.5, -DEPTH), "ladrillo", Vector3(0, 0, -1))
	# its coping: a course of bricks on edge, a little proud both sides
	box(0.0, TOP, -DEPTH - 0.02, ln, 0.11, DEPTH + 0.04, "ladrillo")
	# the end by the casino, a pier of brick a little thicker
	box(0.02, -1.5, -DEPTH - 0.02, 0.36, TOP + 1.5 + 0.14, DEPTH + 0.06, "ladrillo")
	# the hole's lintel inside, the wall's back face round the hole
	quad(Vector3(DOOR[1], gd + DOOR_H, -DEPTH), Vector3(DOOR[0], gd + DOOR_H, -DEPTH), Vector3(DOOR[0], gd + DOOR_H, 0.0), Vector3(DOOR[1], gd + DOOR_H, 0.0), "ladrillo", Vector3(0, -1, 0))

## the old door: a sheet of off-white metal on a grey frame, papers stuck on it and half torn off, rust at its foot
func _puerta() -> void:
	var gd := _gx((DOOR[0] + DOOR[1]) / 2.0)
	var x0: float = DOOR[0]
	var x1: float = DOOR[1]
	var z := -0.1
	box(x0, gd - 0.01, z - 0.02, x1 - x0, DOOR_H, 0.02, METAL_D)
	box(x0 + 0.04, gd + 0.02, z, x1 - x0 - 0.08, DOOR_H - 0.06, 0.025, METAL)
	for y: float in [gd + 0.45, gd + 1.45]:                      # its two stiffening ribs
		box(x0 + 0.06, y, z + 0.025, x1 - x0 - 0.12, 0.03, 0.01, 0xc6c4bc)
	box(x0 + 0.04, gd + 0.02, z + 0.025, x1 - x0 - 0.08, 0.16, 0.004, 0x8a5a3a)      # rust along its foot
	box(x1 - 0.16, gd + 1.0, z + 0.03, 0.05, 0.08, 0.02, 0x5a5a58)                   # the lock
	var papers := [[x0 + 0.12, gd + 1.15, 0.42, 0.55, 0xd8c070], [x0 + 0.2, gd + 0.75, 0.38, 0.32, 0x7aa0c8], [x0 + 0.5, gd + 1.32, 0.3, 0.4, 0xe8e2d4], [x0 + 0.1, gd + 0.4, 0.25, 0.22, 0xc87a7a]]
	for k in range(papers.size()):                               # (each a hair over the one before)
		var p: Array = papers[k]
		box(p[0], p[1], z + 0.026 + 0.002 * k, p[2], p[3], 0.002, p[4])
	box(x0 - 0.02, gd - 0.3, -DEPTH - 0.02, x1 - x0 + 0.04, 0.31, DEPTH + 0.06, 0x8e8e8a)   # its sill

# ---------------- the back wall ----------------
## The yard's back edge has no house of the map on it: a wall of whitewashed brick, three metres over the yard
func _fondo() -> void:
	var p: Vector2 = _ring[BACK]
	var q: Vector2 = _ring[BACK + 1]
	var d := (q - p).normalized()
	var n := Vector2(-d.y, d.x)
	var mid := Vector2.ZERO
	for c: Vector2 in _ring:
		mid += c / _ring.size()
	if n.dot(mid - p) < 0.0:
		n = -n
	var g := maxf(ground(p.x, p.y), ground(q.x, q.y))
	_xf = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(n.x, 0, n.y)), Vector3(p.x, 0.0, p.y))
	box(0.0, -1.5, 0.03, p.distance_to(q), g + 4.5, 0.22, "encalado")
	home()
	_prism([p + n * 0.03, q + n * 0.03, q + n * 0.25, p + n * 0.25], -2.0, g + 3.0)
	back_wall = true

# ---------------- the party walls the yard sees ----------------
## The corner house's walls round the yard, whitewashed and peeling: a skin of whitewash just off them, the grey render
## of an old house's outline on the longest (a pitched roof's line), patches of bare brick at their feet
func _medianeras() -> void:
	var house := PackedVector2Array()
	for hd in MapData.houses:
		if String(hd["id"]) == "sfran_b001b":
			var raw: Array = hd["pieces"][0]["ring"]
			var inv := transform.affine_inverse()
			for i in range(0, raw.size(), 2):
				var q: Vector3 = inv * Vector3(float(raw[i]), level, float(raw[i + 1]))
				house.append(Vector2(q.x, q.z))
	if house.size() < 3:
		return
	var foot := ground(ln, 0.4)
	var top := foot + HOUSE_H - 0.35
	for i in SKIN:
		var p: Vector2 = _ring[i]
		var q: Vector2 = _ring[(i + 1) % _ring.size()]
		var len_e := p.distance_to(q)
		if len_e < 0.3:
			continue
		var d := (q - p) / len_e
		var n := Vector2(-d.y, d.x)
		if Geometry2D.is_point_in_polygon((p + q) / 2.0 + n * 0.4, house):
			n = -n
		var e0 := p
		var e1 := q
		var a := d
		if n != Vector2(-d.y, d.x):              # (built facing n: walk the edge the other way)
			e0 = q
			e1 = p
			a = -d
		_xf = Transform3D(Basis(Vector3(a.x, 0, a.y), Vector3.UP, Vector3(n.x, 0, n.y)), Vector3(e0.x, 0.0, e0.y))
		var g0 := minf(ground(e0.x, e0.y), ground(e1.x, e1.y))
		var h := top - g0
		quad(Vector3(0.0, g0 - 1.0, 0.03), Vector3(len_e, g0 - 1.0, 0.03), Vector3(len_e, g0 + h, 0.03), Vector3(0.0, g0 + h, 0.03), "encalado", Vector3(0, 0, 1))
		skins += 1
		# bare brick showing at the foot here and there
		var rng := RandomNumberGenerator.new()
		rng.seed = SEED + i
		var x := rng.randf_range(0.2, 1.2)
		while x < len_e - 0.6:
			var w := rng.randf_range(0.5, 1.4)
			box(x, g0 - 0.5, 0.03, minf(w, len_e - 0.2 - x), 0.5 + rng.randf_range(0.4, 1.1), 0.014, "ladrillo")
			x += w + rng.randf_range(1.2, 3.0)
		# the grey outline of an old house on the long walls: its walls' render and its pitched roof's line
		if len_e > 4.0:
			var eave := g0 + (5.2 if len_e > 6.0 else 3.6)
			var ridge := eave + 1.1
			var ins := 0.25
			slab(PackedVector2Array([Vector2(ins, g0 + 1.3), Vector2(len_e - ins, g0 + 1.3), Vector2(len_e - ins, eave), Vector2(len_e * 0.5, ridge), Vector2(ins, eave)]), 0.04, 0.0, "revoque")
			marks += 1
		home()

# ---------------- the yard inside: dull green, weeds, two trees ----------------
func _suelo() -> void:
	var inner: Array = Geometry2D.offset_polygon(_ring, -0.12)
	if inner.is_empty():
		return
	var ring: PackedVector2Array = inner[0]
	var pts := PackedVector2Array()
	for i in range(ring.size()):
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % ring.size()]
		var n := maxi(1, int(ceil(a.distance_to(b) / MOSS_STEP)))
		for k in range(n):
			pts.append(a.lerp(b, float(k) / n))
	var lo := Vector2(1e9, 1e9)
	var hi := Vector2(-1e9, -1e9)
	for q in ring:
		lo = lo.min(q)
		hi = hi.max(q)
	var y := lo.y + MOSS_STEP * 0.5
	while y < hi.y:
		var x := lo.x + MOSS_STEP * 0.5
		while x < hi.x:
			var c := Vector2(x, y)
			if Geometry2D.is_point_in_polygon(c, ring) and _off_ring(c, ring) > MOSS_STEP * 0.4:
				pts.append(c)
			x += MOSS_STEP
		y += MOSS_STEP
	var idx := Geometry2D.triangulate_delaunay(pts)
	for t in range(0, idx.size(), 3):
		var p0: Vector2 = pts[idx[t]]
		var p1: Vector2 = pts[idx[t + 1]]
		var p2: Vector2 = pts[idx[t + 2]]
		if not Geometry2D.is_point_in_polygon((p0 + p1 + p2) / 3.0, ring):
			continue
		var v0 := Vector3(p0.x, ground(p0.x, p0.y) + MOSS_UP, p0.y)
		var v1 := Vector3(p1.x, ground(p1.x, p1.y) + MOSS_UP, p1.y)
		var v2 := Vector3(p2.x, ground(p2.x, p2.y) + MOSS_UP, p2.y)
		if (v1 - v0).cross(v2 - v0).y < 0.0:
			var sw := v1
			v1 = v2
			v2 = sw
		tri(v0, v1, v2, "musgo", Vector3.UP)
		moss_tris += 1
	pieces += 1
	var inv := transform.affine_inverse()
	var keep: Array = []
	for tr in TREES:
		var t: Vector2 = tr[0]
		var tq: Vector3 = inv * Vector3(t.x, level, t.y)
		_arbol(Vector2(tq.x, tq.z), float(tr[1]))
		keep.append(Vector2(tq.x, tq.z))
		trees += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var tries := 0
	while weeds < WEEDS and tries < WEEDS * 40:
		tries += 1
		var c := Vector2(rng.randf_range(lo.x, hi.x), rng.randf_range(lo.y, hi.y))
		if not Geometry2D.is_point_in_polygon(c, ring) or c.y > -DEPTH - 0.2:
			continue
		if _off_ring(c, ring) > 1.2 and rng.randf() < 0.5:
			continue
		if keep.any(func(k): return (k as Vector2).distance_to(c) < 0.9):
			continue
		_mata(c, rng)
		weeds += 1

## how far a point is from the nearest side of a ring
func _off_ring(c: Vector2, ring: PackedVector2Array) -> float:
	var best := 1e9
	for i in range(ring.size()):
		var p := Geometry2D.get_closest_point_to_segment(c, ring[i], ring[(i + 1) % ring.size()])
		best = minf(best, p.distance_to(c))
	return best

## a tuft of weeds: blades leaning out from a foot, now and then a dry thistle standing up out of it
func _mata(c: Vector2, rng: RandomNumberGenerator) -> void:
	var g := ground(c.x, c.y) + MOSS_UP - 0.02
	var col: int = WEED_COLS[rng.randi() % WEED_COLS.size()]
	var tall := rng.randf_range(0.25, 0.7)
	var n := rng.randi_range(5, 8)
	for k in range(n):
		var a := TAU * k / n + rng.randf_range(-0.3, 0.3)
		var lean := rng.randf_range(0.08, 0.28)
		var h := tall * rng.randf_range(0.7, 1.15)
		bar(Vector3(c.x, g, c.y), Vector3(c.x + cos(a) * lean, g + h, c.y + sin(a) * lean), 0.035, 0.012, col, a)
	ball(Vector3(c.x, g + 0.04, c.y), 0.14, col, 0.45, 7, 3)
	if rng.randf() < 0.25:
		var hh := rng.randf_range(0.8, 1.3)
		var tip := Vector3(c.x + rng.randf_range(-0.08, 0.08), g + hh, c.y + rng.randf_range(-0.08, 0.08))
		bar(Vector3(c.x, g, c.y), tip, 0.025, 0.025, 0xa89a62)
		ball(tip, 0.06, 0x9a8a58, 1.0, 7, 4)

## a tree gone wild in the yard: a crooked trunk, three limbs, a crown of clumps that shows over the wall; `k` how big
## it is, each turned its own way
func _arbol(f: Vector2, k := 1.0) -> void:
	var g := ground(f.x, f.y)
	var turn := Basis(Vector3.UP, fposmod(f.x * 1.7 + f.y * 0.9, TAU))
	var segs: Array = [[Vector2(0, 0), 0.0, 0.26, 0.22], [Vector2(0.08, 0.05), 0.7, 0.22, 0.19], [Vector2(-0.04, 0.12), 1.35, 0.19, 0.17]]
	for s in segs:
		var o: Vector2 = s[0]
		drum(Vector3(f.x + o.x * k, g + (float(s[1]) - 0.3 * float(s[1] == 0.0)) * k, f.y + o.y * k), float(s[2]) * k, float(s[3]) * k, (0.75 + 0.3 * float(s[1] == 0.0)) * k, BARK if s != segs[1] else BARK_D, 9)
	var fork := Vector3(f.x - 0.04 * k, g + 1.95 * k, f.y + 0.12 * k)
	var limbs: Array = [Vector3(1.2, 1.9, 0.4), Vector3(-1.0, 2.1, 0.6), Vector3(0.2, 2.0, -1.1)]
	var tops: Array = []
	for l: Vector3 in limbs:
		var lt: Vector3 = turn * l * k
		var mid := fork + lt * 0.5 + turn * Vector3(0.15, 0.0, -0.1) * k
		var tip := fork + lt
		bar(fork, mid, 0.14 * k, 0.14 * k, BARK)
		bar(mid, tip, 0.1 * k, 0.1 * k, BARK_D)
		tops.append(tip)
	var clumps: Array = [[tops[0], 1.2], [tops[1], 1.3], [tops[2], 1.15], [fork + Vector3(0.1, 2.6, 0.0) * k, 1.4],
		[(tops[0] + tops[2]) / 2.0 + Vector3(0, 0.5, 0) * k, 1.05], [(tops[1] + tops[2]) / 2.0 + Vector3(0, 0.45, 0) * k, 1.0]]
	for c in clumps:
		var at: Vector3 = c[0]
		ball(at + Vector3(0, 0.25, 0) * k, float(c[1]) * k, "hoja", 0.72, 12, 7)
	var oct: Array = []
	for q in range(8):
		oct.append(f + Vector2(cos(TAU * q / 8.0), sin(TAU * q / 8.0)) * 0.26 * k)
	_prism(oct, -1.0, 2.2)
