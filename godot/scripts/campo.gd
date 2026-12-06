extends Node3D
## Olives and vines that do not all look the same. The user, 6 Dec 2026: «Veo muchos olivares y algunas viñas. Creo que
## deberíamos tener modelos de ambos. Que sean irregulares para poder poner cada uno con un poco de rotación y así aunque
## haya muchos juntos no parezcan el mismo modelo».
##  - olive_crown(): one lumpy, lopsided olive crown, pruned open in the middle as the olives here are ("en vaso"): three
##    clumps round a gap, a lower one over the trunk and a small top. Made in the frame world.gd's crown() gives its
##    "ball" (centred, about 1 across the middle): world.gd squashes it to 2 x 1.35 x 2 times the size and turns each
##    tree at random, so a grove never shows the same face twice.
##  - vine_mesh(v): three stocks "en vaso" (a short crooked trunk, a low clumpy bush of leaves), coloured per vertex.
##  - the vines themselves: about 290,000 would stand on the map's vineyards, so they are only drawn near the camera, in
##    squares of VCELL built as you come near and dropped as you go, each vineyard on its own planting grid, read off
##    the aerial photo (godot/data/campo.json, tools/campo/rejillas.py); about half the plots with grapes.
const Parts = preload("res://scripts/parts.gd")

const ROAD_Y := -0.18           # (world.gd's: the drawn ground lies this far under the physics one; the vineyard sheet +0.03)
const PLOTS := "campo.json"     # each plot's planting grid, read off the aerial photo (tools/campo/rejillas.py); in the town's data folder
const VCELL := 48.0             # the squares they are built and drawn in
const VFAR := 100.0             # drawn no further (times the draw-distance option, as Parts._range does)
const VFAR_PHONE := 60.0        # on a phone (Optimización, 6 Dec 2026: the worst spot has ~1900 stocks within 60 m, ~7500 within 120)
const BUDGET_US := 2500         # building squares: at most this much of a frame
const GRID := 32.0
const TREE_GAP := 1.8           # no stock this near a tree's foot

var world
var count := 0                  # stocks shown now
var built := 0                  # squares built so far (the self-test, --timing)
var _plots: Array = []          # the vineyards: {ring, o, b1, b2, inv, fruit} (their grids from campo.json)
var _blocks := {}               # Vector2i (GRID) -> [ring...]: the blocks of houses
var _keys := {}                 # Vector2i (VCELL) -> [index in _plots...] of the vineyards that reach it
var _cells := {}                # Vector2i (VCELL) -> [MultiMeshInstance3D...] (empty: nothing grows there)
var _trees := {}                # Vector2i (8 m) -> [Vector2...]
var _tree_n := -1
var _meshes: Array = []
var _mat: StandardMaterial3D
var _last := Vector2(INF, INF)
var _pending := false
var _set                        # the Settings autoload: no vines on Lite nor on Muy baja ("gente" 0), the olives stay
var _md                         # the MapData autoload (looked up, not named: the meshes are made outside the game too)

static func start(w) -> Node3D:
	var c = load("res://scripts/campo.gd").new()
	c.name = "Campo"
	c.world = w
	c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF     # (they never move: see matojos.gd's start)
	w.add_child(c)
	return c

func _ready() -> void:
	_md = get_node("/root/MapData")
	_set = get_node_or_null("/root/Settings")
	_meshes = [vine_mesh(0), vine_mesh(1), vine_mesh(2), vine_mesh(0, true), vine_mesh(1, true), vine_mesh(2, true)]
	_mat = StandardMaterial3D.new()
	_mat.vertex_color_use_as_albedo = true
	_mat.vertex_color_is_srgb = true            # (the colours above are the ones meant, not washed out)
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.roughness = 1.0
	var grids: Array = []                        # campo.json's vineyards, in map.json's order
	var f := FileAccess.open(MapData.data_file(PLOTS), FileAccess.READ)
	if f != null:
		for e in (JSON.parse_string(f.get_as_text()) as Dictionary).get("parcelas", []):
			if int(e["k"]) == 2:
				grids.append(e)
	else:
		push_warning("campo.gd: no %s, no vines" % PLOTS)
	var i := -1
	for a in _md.areas:
		if int(a["k"]) != 2:
			continue
		i += 1
		var ap: Array = a["p"]
		var r := PackedVector2Array()
		for j in range(0, ap.size(), 2):
			r.append(Vector2(ap[j], ap[j + 1]))
		if r.size() < 3 or i >= grids.size():
			continue
		var e: Dictionary = grids[i]
		if not Geometry2D.is_point_in_polygon(Vector2(e["c"][0], e["c"][1]), r):
			push_warning("campo.gd: vineyard %d is not the one campo.json knows (rerun tools/campo/rejillas.py)" % i)
			continue
		if str(e.get("planta", "cepa")) != "cepa":    # trees (the bake's olives) or bare ground: no vines
			continue
		var b1 := Vector2(e["b1"][0], e["b1"][1])
		var b2 := Vector2(e["b2"][0], e["b2"][1])
		var inv := Transform2D(b1, b2, Vector2.ZERO).affine_inverse()
		_plots.append({"ring": r, "o": Vector2(e["o"][0], e["o"][1]), "b1": b1, "b2": b2, "inv": inv, "fruit": int(e.get("fruto", 0)) == 1})
		var lo := r[0]
		var hi := r[0]
		for q in r:
			lo = lo.min(q)
			hi = hi.max(q)
		for cx in range(floori(lo.x / VCELL), floori(hi.x / VCELL) + 1):
			for cz in range(floori(lo.y / VCELL), floori(hi.y / VCELL) + 1):
				var k := Vector2i(cx, cz)
				if not _keys.has(k):
					_keys[k] = []
				_keys[k].append(_plots.size() - 1)
	for ring in _md.outlines:
		var r2: PackedVector2Array = ring
		if r2.size() >= 3:
			_put(_blocks, r2)

func _put(grid: Dictionary, ring: PackedVector2Array) -> void:
	var lo := ring[0]
	var hi := ring[0]
	for q in ring:
		lo = lo.min(q)
		hi = hi.max(q)
	for cx in range(floori(lo.x / GRID), floori(hi.x / GRID) + 1):
		for cz in range(floori(lo.y / GRID), floori(hi.y / GRID) + 1):
			var k := Vector2i(cx, cz)
			if not grid.has(k):
				grid[k] = []
			grid[k].append(ring)

func _index_trees() -> void:
	_trees.clear()
	var info: Array = world.tree_info if world != null and "tree_info" in world else []
	_tree_n = info.size()
	for t in info:
		var p: Vector2 = t["p"]
		var k := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
		if not _trees.has(k):
			_trees[k] = []
		_trees[k].append(p)

## how far they are drawn now (the draw-distance option, as Parts._range works it out)
func _base() -> float:
	return VFAR_PHONE if OS.has_feature("mobile") else VFAR

func _far() -> float:
	return _base() * Parts.draw * Parts.detail if Parts.draw > 0.0 else _base()

## none at all on the Lite package nor on Muy baja (the setting can change while playing)
func _off() -> bool:
	if _set == null:
		return false
	return bool(_set.lite) or int((_set.data as Dictionary).get("gente", 1)) == 0

func _drop(k: Vector2i) -> void:
	for mi in _cells[k]:
		count -= (mi as MultiMeshInstance3D).multimesh.instance_count
		mi.queue_free()
	_cells.erase(k)

func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	if _off():
		for k in _cells.keys():
			_drop(k)
		_last = Vector2(INF, INF)
		return
	var p := Vector2(cam.global_position.x, cam.global_position.z)
	if not _pending and p.distance_to(_last) < 6.0:
		return
	_last = p
	if world != null and "tree_info" in world and (world.tree_info as Array).size() != _tree_n:
		_index_trees()
	var far := _far()
	for k in _cells.keys():                     # the squares left well behind
		var c := (Vector2(k) + Vector2(0.5, 0.5)) * VCELL
		if c.distance_to(p) > far + VCELL * 1.25:
			_drop(k)
	var want: Array = []                        # the ones coming into range, nearest first
	var reach := far + VCELL * 0.75
	for cx in range(floori((p.x - reach) / VCELL), floori((p.x + reach) / VCELL) + 1):
		for cz in range(floori((p.y - reach) / VCELL), floori((p.y + reach) / VCELL) + 1):
			var k := Vector2i(cx, cz)
			if _keys.has(k) and not _cells.has(k):
				var d := ((Vector2(k) + Vector2(0.5, 0.5)) * VCELL).distance_to(p)
				if d <= reach:
					want.append([d, k])
	want.sort_custom(func(a, b): return a[0] < b[0])
	var stop := Time.get_ticks_usec() + BUDGET_US
	_pending = false
	for w in want:
		if Time.get_ticks_usec() > stop:
			_pending = true
			break
		_build(w[1])

## where a stock of the vineyard may stand: off the roads and tracks, out of the blocks and away from the trees
func _ok(p: Vector2) -> bool:
	var g := Vector2i(floori(p.x / GRID), floori(p.y / GRID))
	for r in _blocks.get(g, []):
		if Geometry2D.is_point_in_polygon(p, r):
			return false
	var list = _md._seg_grid.get(Vector2i(_md._cell(p.x), _md._cell(p.y)))
	if list != null:
		for s in list:
			if _md.seg_point(s, p).distance_to(p) - s.hw < 0.9:
				return false
	var t := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
	for cx in range(t.x - 1, t.x + 2):
		for cz in range(t.y - 1, t.y + 2):
			for q in _trees.get(Vector2i(cx, cz), []):
				if (q as Vector2).distance_to(p) < TREE_GAP:
					return false
	return true

## A square's stocks: on each vineyard's own grid (o + i·b1 + j·b2: «perfectamente perpendiculares y paralelas», the
## user), each stock in the square its foot falls in. Only its turn, size and shade change, and the odd one is missing.
## Its six meshes: three stocks, without fruit and (the plots campo.json says) with.
func _build(k: Vector2i) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(k) ^ 0x5eed
	var x0 := k.x * VCELL
	var z0 := k.y * VCELL
	var mid := Vector3((k.x + 0.5) * VCELL, 0.0, (k.y + 0.5) * VCELL)
	var bufs := [[], [], [], [], [], []]
	var phone := OS.has_feature("mobile")
	for pi in _keys.get(k, []):
		var pl: Dictionary = _plots[pi]
		var inv: Transform2D = pl["inv"]
		var o: Vector2 = pl["o"]
		var b1: Vector2 = pl["b1"]
		var b2: Vector2 = pl["b2"]
		var ring: PackedVector2Array = pl["ring"]
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for c in [Vector2(x0, z0), Vector2(x0 + VCELL, z0), Vector2(x0, z0 + VCELL), Vector2(x0 + VCELL, z0 + VCELL)]:
			var l: Vector2 = inv * (c - o)
			lo = lo.min(l)
			hi = hi.max(l)
		for i in range(floori(lo.x), ceili(hi.x) + 1):
			for j in range(floori(lo.y), ceili(hi.y) + 1):
				var p := o + b1 * i + b2 * j
				if p.x < x0 or p.x >= x0 + VCELL or p.y < z0 or p.y >= z0 + VCELL:
					continue
				var v := rng.randi() % 3 + (3 if pl["fruit"] and not phone else 0)   # (no grapes on phones: Optimización, 6 Dec)
				var turn := rng.randf() * TAU
				var sc := rng.randf_range(0.82, 1.15)
				var shade := rng.randf_range(0.86, 1.06)
				if rng.randf() < 0.03 or not Geometry2D.is_point_in_polygon(p, ring) or not _ok(p):
					continue                                 # (the odd gap where a stock died)
				var y: float = _md.height(p) + ROAD_Y + 0.01
				var b := Basis(Vector3.UP, turn).scaled(Vector3(sc * rng.randf_range(0.9, 1.1), sc, sc * rng.randf_range(0.9, 1.1)))
				var q := Vector3(p.x, y, p.y) - mid
				(bufs[v] as Array).append_array([b.x.x, b.y.x, b.z.x, q.x, b.x.y, b.y.y, b.z.y, q.y, b.x.z, b.y.z, b.z.z, q.z, shade, shade, shade, 1.0])
	var mis: Array = []
	for v in range(6):
		var buf := PackedFloat32Array(bufs[v])
		if buf.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = _meshes[v]
		mm.instance_count = buf.size() / 16
		mm.buffer = buf
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = mid
		add_child(mi)
		Parts._range(mi, _base())
		count += mm.instance_count
		mis.append(mi)
	_cells[k] = mis
	built += 1

# ---------------- the meshes ----------------
## a lumpy, squashed ball: rings bands from top to bottom, segs round, each point pushed out or in by up to lumps;
## its triangles face out (the olive's leaf material culls their backs), normals lean up for a soft leafy light
static func _blob(st: SurfaceTool, c: Vector3, r: Vector3, segs: int, rings: int, lumps: float, rng: RandomNumberGenerator, cols: Array, flat_under := false, out = null) -> void:
	var pts := []
	for i in range(rings + 1):
		var la := PI * (0.5 - float(i) / rings)
		var ring := []
		var n := 1 if i == 0 or i == rings else segs
		for j in range(n):
			var lo := TAU * (j + (0.5 if i % 2 == 1 else 0.0)) / segs + rng.randf_range(-0.15, 0.15)
			var d := Vector3(cos(la) * cos(lo), sin(la), cos(la) * sin(lo))
			var f := rng.randf_range(1.0 - lumps, 1.0 + lumps)
			if flat_under and d.y < -0.3:
				f *= 0.75                                   # (the underside drawn in, as the leaves hang off the top)
			ring.append([c + d * r * f, d])
			if out != null:
				(out as Array).append([c + d * r * f, d])
		pts.append(ring)
	for i in range(rings):
		var a: Array = pts[i]
		var b: Array = pts[i + 1]
		for j in range(segs):
			var j1 := (j + 1) % segs
			if a.size() == 1:
				_tri(st, c, a[0], b[j], b[j1], cols)
			elif b.size() == 1:
				_tri(st, c, a[j], a[j1], b[0], cols)
			else:
				_tri(st, c, a[j], a[j1], b[j1], cols)
				_tri(st, c, a[j], b[j1], b[j], cols)

static func _tri(st: SurfaceTool, c: Vector3, p0: Array, p1: Array, p2: Array, cols: Array) -> void:
	var a: Vector3 = p0[0]
	var b: Vector3 = p1[0]
	var e: Vector3 = p2[0]
	var out := (a + b + e) / 3.0 - c
	var vs := [p0, p1, p2]
	if (b - a).cross(e - a).dot(out) > 0.0:        # (Godot's front faces wind clockwise: the cross points in)
		vs = [p0, p2, p1]
	for q in vs:
		var v: Vector3 = q[0]
		var d: Vector3 = q[1]
		st.set_color((cols[0] as Color).lerp(cols[1], clampf(0.5 + d.y * 0.5, 0.0, 1.0)))
		st.set_normal((d + Vector3.UP * 0.5).normalized())
		st.add_vertex(v)

## The olive's crown (see the top). About 150 triangles, as the "ball" it takes the place of.
static func olive_crown() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_olive(st, null)
	return st.commit()

## Its olives (the user, 6 Dec 2026: «pueden ser solo puntos negros en las aceitunas»): 40 small dark points on the
## crown's outside, in the very frame of olive_crown(), so the same transform puts them on it. A piece of its own, drawn
## with its own dark material (the crown's leaf material has no vertex colour): on a tree with fruit, or not at all.
## About 160 triangles.
static func olive_fruit() -> ArrayMesh:
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts := []
	_olive(skin, pts)                                  # (the same crown, to know where its outside is)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var dark := [Color(0.1, 0.07, 0.09), Color(0.2, 0.13, 0.17)]
	var put := 0
	var tries := 0
	while put < 40 and tries < 600:
		tries += 1
		var q: Array = pts[rng.randi() % pts.size()]
		var d: Vector3 = q[1]
		if d.y < -0.25:
			continue                                   # (none on the underside)
		_dot(st, (q[0] as Vector3) - d * 0.012, 0.06 * rng.randf_range(0.85, 1.15), dark)   # (half sunk: points on the leaves, not spikes)
		put += 1
	return st.commit()

## a small closed point (four triangles) at p
static func _dot(st: SurfaceTool, p: Vector3, r: float, cols: Array) -> void:
	var a := p + Vector3(0, r, 0)
	var b := p + Vector3(r * 0.94, -r * 0.33, 0)
	var c := p + Vector3(-r * 0.47, -r * 0.33, r * 0.82)
	var e := p + Vector3(-r * 0.47, -r * 0.33, -r * 0.82)
	for f in [[a, b, c], [a, c, e], [a, e, b], [b, e, c]]:
		_tri(st, p, [f[0], (f[0] - p).normalized()], [f[1], (f[1] - p).normalized()], [f[2], (f[2] - p).normalized()], cols)

static func _olive(st: SurfaceTool, out) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1958
	var cols := [Color(0.82, 0.84, 0.8), Color.WHITE]   # (the material brings the colour: just a little darker under)
	var a0 := rng.randf() * TAU
	for i in range(3):                                   # three clumps round the open middle, none alike
		var ang := a0 + TAU * i / 3.0 + rng.randf_range(-0.45, 0.45)
		var dist := rng.randf_range(0.36, 0.5)
		var c := Vector3(cos(ang) * dist, rng.randf_range(-0.12, 0.2), sin(ang) * dist)
		var r := Vector3(rng.randf_range(0.48, 0.6), rng.randf_range(0.46, 0.56), rng.randf_range(0.46, 0.58))
		_blob(st, c, r, 6, 4, 0.14, rng, cols, true, out)
	_blob(st, Vector3(0.06, -0.38, -0.04), Vector3(0.46, 0.4, 0.44), 5, 3, 0.12, rng, cols, true, out)   # over the trunk
	_blob(st, Vector3(-0.14, 0.36, 0.12), Vector3(0.36, 0.3, 0.38), 5, 3, 0.15, rng, cols, false, out)   # a small top

## A vine stock "en vaso", variant v (0..2), in metres: low and sprawling as the Airén grows here, a short crooked
## trunk (wood) under a wide bush of leaves that nearly reaches the ground, about 0.8 m high and 1.3 m across. About
## 44 triangles. (First try, 6 Dec: they stood on a long trunk like little trees.)
static func vine_mesh(v: int, fruit := false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 700 + v * 31
	var wood := [Color(0.22, 0.15, 0.1), Color(0.34, 0.24, 0.16)]
	var lean := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.03, 0.08)
	var knee := Vector3(lean.x * 0.6 + rng.randf_range(-0.03, 0.03), rng.randf_range(0.12, 0.17), lean.y * 0.6)
	var top := Vector3(lean.x, rng.randf_range(0.26, 0.32), lean.y)
	_trunk(st, [Vector3.ZERO, knee, top], [0.07, 0.055, 0.05], wood)
	var leaf := [Color(0.2, 0.3, 0.08), Color(0.42, 0.56, 0.16)]
	var main := Vector3(top.x * 0.5, top.y + rng.randf_range(0.14, 0.2), top.z * 0.5)
	_blob(st, main, Vector3(rng.randf_range(0.55, 0.68), rng.randf_range(0.28, 0.34), rng.randf_range(0.5, 0.62)), 6, 3, 0.24, rng, leaf)
	var side := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.32, 0.42)
	_blob(st, Vector3(main.x + side.x, rng.randf_range(0.22, 0.3), main.z + side.y), Vector3(0.36, 0.22, 0.32) * rng.randf_range(0.85, 1.1), 4, 2, 0.2, rng, leaf)
	if fruit:                                         # (the same stock: its bunches drawn after, from dice of their own)
		_bunches(st, main, v)
	return st.commit()

## Three bunches of grapes hanging from under the leaves (the user, 6 Dec 2026: «ramos de puntos verdes en la uva»):
## each a hanging cluster of six flat little diamonds (two triangles each: the vines' material shows both sides) in the
## pale green of the Airén. 36 triangles more.
static func _bunches(st: SurfaceTool, main: Vector3, v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + v * 17
	var grape := [Color(0.55, 0.62, 0.22), Color(0.78, 0.84, 0.42)]
	var a0 := rng.randf() * TAU
	for b in range(3):
		var ang := a0 + TAU * b / 3.0 + rng.randf_range(-0.5, 0.5)
		var out := Vector3(cos(ang), 0.0, sin(ang))
		var top := Vector3(main.x, 0.0, main.z) + out * rng.randf_range(0.44, 0.56) + Vector3(0, rng.randf_range(0.26, 0.32), 0)
		var side := Vector3(-out.z, 0.0, out.x)
		var g := 0.055                                  # (a grape, big enough to read as a dot from a few metres)
		for q in [[-1.0, 0.0], [0.0, 0.0], [1.0, 0.0], [-0.5, -1.0], [0.5, -1.0], [0.0, -2.0]]:
			var qx: float = q[0]
			var qy: float = q[1]
			var p := top + side * qx * g * 1.6 + Vector3(0, qy * g * 1.5, 0) + out * rng.randf_range(0.0, 0.03)
			var n := (out + Vector3.UP * 0.3).normalized()
			var ps := [p + Vector3(0, g, 0), p + side * g, p - Vector3(0, g, 0), p - side * g]
			_tri(st, p - out, [ps[0], n], [ps[1], n], [ps[2], n], grape)
			_tri(st, p - out, [ps[0], n], [ps[2], n], [ps[3], n], grape)

## a crooked trunk through pts, three-sided, radius rads at each point
static func _trunk(st: SurfaceTool, pts: Array, rads: Array, cols: Array) -> void:
	for s in range(pts.size() - 1):
		var a: Vector3 = pts[s]
		var b: Vector3 = pts[s + 1]
		for j in range(3):
			var t0 := TAU * j / 3.0 + s * 0.6
			var t1 := TAU * (j + 1) / 3.0 + s * 0.6
			var d0 := Vector3(cos(t0), 0.0, sin(t0))
			var d1 := Vector3(cos(t1), 0.0, sin(t1))
			var q := [[a + d0 * rads[s], d0], [a + d1 * rads[s], d1], [b + d1 * rads[s + 1], d1], [b + d0 * rads[s + 1], d0]]
			var mid := (a + b) / 2.0
			_tri(st, mid, q[0], q[1], q[2], cols)
			_tri(st, mid, q[0], q[2], q[3], cols)
