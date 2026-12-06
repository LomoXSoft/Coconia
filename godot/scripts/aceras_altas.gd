extends "res://scripts/obra.gd"
## High pavements: where the pavements of a street stand well over the road on walls of rubble, with a coping of
## concrete along the kerb and a floor of chequered tiles, and come down to the road in a few steps at their ends --
## as along the Calle del Arroyuelo Bajo (Street View, November 2024; the user, 15 November 2026: "Se podría trabajar
## en las aceras altas y ver cómo quedan"). Built the way the pavements of the old bridge are (puente.gd), whose look
## the user liked.
##
## The stretches come from the bake (tools/bake_godot.py, ACERAS_ALTAS; MapData.aceras): points along the middle of
## the street, the way out to the pavement's side, how high its floor is there, and the two nodes of the street each
## point lies between. The floor goes from the edge of the asphalt as the world draws it (world.gd's fitted ribbon:
## MapData.clr) to OUT beyond it, on under the houses as the town's own pavements do; the bake has set the houses
## along each stretch level with it. People walk on it (MapData.decks); it is solid (a body of its own).
##
## A stretch whose houses stand further back than that (the row of the veterinary clinic, off the Arroyuelo Medio:
## the user, 29 November 2026) brings a ninth number at each point: how far from the middle of the street its floor
## goes, which is the houses' fronts and half a metre under them. The steps at its ends are as wide as what shows.
## top_at() tells a place built by hand on such a pavement how high its floor is, before the pavements are built.
## A stretch may also bring 'steps': spots by its kerb where a flight comes down to the road, out from its wall.

## the chequered tiles of the high pavements (Matritellus: the old bridge's, puente.gd TILES)
const TILES := "
shader_type spatial;
render_mode cull_disabled;
varying vec3 at;
void vertex() {
	at = VERTEX;
}
void fragment() {
	vec2 g = at.xz / 0.4;
	vec2 cell = floor(g);
	vec2 f = fract(g);
	float joint = step(0.04, f.x) * step(0.04, f.y);
	float wear = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
	vec3 tile = mix(vec3(0.83, 0.78, 0.68), vec3(0.56, 0.33, 0.31), mod(cell.x + cell.y, 2.0)) * (0.88 + 0.16 * wear);
	ALBEDO = mix(vec3(0.5, 0.47, 0.43), tile, joint);
	ROUGHNESS = 1.0;
}
"

const OUT := 3.2            # how far past the edge of the asphalt the floor goes
const RISER := 0.17         # the steps at the ends
const TREAD := 0.3
const STEPS_WIDE := 2.2     # the flights that come down to the road along a stretch (the bake's 'steps')

var stretches := 0          # how many it built (for the self-test)
var flights: Array = []     # where the flights along the stretches meet their kerbs (for the self-test)
static var _areas: Array = []  # [Rect2, [PackedVector2Array, ...]] for each stretch: where its floor is (on())

## whether a spot is on one of the high pavements (props.gd stands things there on its floor, not on the road's level)
static func on(p: Vector2) -> bool:
	for ar in _areas:
		if not (ar[0] as Rect2).has_point(p):
			continue
		for poly in ar[1]:
			if Geometry2D.is_point_in_polygon(p, poly):
				return true
	return false

static func add(world) -> void:
	if MapData.aceras.is_empty():          # (a map baked without them)
		return
	var a = (load("res://scripts/aceras_altas.gd") as GDScript).new()
	a.build(world)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"rubble":           # the walls that hold the pavements up
			m = Tex.mat("stone_wall")
		"hormigon":         # the coping along the kerb, the steps
			m = Tex.mat("granular_concrete", Color(0.86, 0.84, 0.8), false)
		"tiling":           # the chequered tiles of the floor (the same as by the old bridge)
			var sh := Shader.new()
			sh.code = TILES
			var sm := ShaderMaterial.new()
			sm.shader = sh
			m = sm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	level = 0.0
	transform = Transform3D.IDENTITY
	world.add_child(self)
	_areas.clear()                          # (a new town: forget the last one's)
	for st in MapData.aceras:
		_stretch(st)
	_commit()
	MapData.decks = _decks + MapData.decks

## the edge of the asphalt at a node of the street, from its middle (as world.gd's fitted ribbon draws it)
static func _hw(node: int, w: float) -> float:
	return minf(w / 2.0, maxf(1.8, float(MapData.clr[node]) - 0.5))

## where a point's floor begins (the edge of the asphalt) and where it ends, both from the middle of the street
static func _near_edge(q: Array, w: float) -> float:
	return lerpf(_hw(int(q[5]), w), _hw(int(q[6]), w), float(q[7]))

static func _far_edge(q: Array, w: float) -> float:
	var hw := _near_edge(q, w)
	return maxf(hw + 1.0, float(q[8])) if q.size() > 8 else hw + OUT

## How high the floor of a high pavement stands at a spot, from the bake's data alone (a place built by hand on one
## asks before the pavements are built: veterinario.gd); NAN where there is none.
static func top_at(p: Vector2) -> float:
	for st in MapData.aceras:
		var pts: Array = st["pts"]
		var w: float = float(st.get("w", 7.5))
		for i in range(pts.size() - 1):
			var qa: Array = pts[i]
			var qb: Array = pts[i + 1]
			var a := Vector2(float(qa[0]), float(qa[1]))
			var d := Vector2(float(qb[0]), float(qb[1])) - a
			if d.length_squared() < 0.0001:
				continue
			var t: float = (p - a).dot(d) / d.length_squared()
			if t < 0.0 or t > 1.0:
				continue
			var off: float = (p - (a + d * t)).dot(Vector2(float(qa[2]), float(qa[3])))
			if off > lerpf(_near_edge(qa, w), _near_edge(qb, w), t) - 0.05 and off < lerpf(_far_edge(qa, w), _far_edge(qb, w), t) + 0.05:
				return lerpf(float(qa[4]), float(qb[4]), t)
	return NAN

func _stretch(st: Dictionary) -> void:
	var pts: Array = st["pts"]
	if pts.size() < 2:
		return
	var w: float = float(st.get("w", 7.5))
	var kerb: Array = []
	var outer: Array = []
	var shown: Array = []                   # where the floor is last seen: `outer`, or the houses' fronts when it goes under them
	var tops: Array = []
	for q in pts:
		var c := Vector2(float(q[0]), float(q[1]))
		var n := Vector2(float(q[2]), float(q[3]))
		var far: float = _far_edge(q, w)
		kerb.append(c + n * _near_edge(q, w))
		outer.append(c + n * far)
		shown.append(c + n * (far - 0.5) if (q as Array).size() > 8 else c + n * far)
		tops.append(float(q[4]))
	for i in range(pts.size() - 1):
		var a: Vector2 = kerb[i]
		var b: Vector2 = kerb[i + 1]
		var c: Vector2 = outer[i + 1]
		var d: Vector2 = outer[i]
		var ya: float = tops[i]
		var yb: float = tops[i + 1]
		pieces += 1
		quad(Vector3(a.x, ya, a.y), Vector3(d.x, ya, d.y), Vector3(c.x, yb, c.y), Vector3(b.x, yb, b.y), "tiling", Vector3.UP)
		var n := Vector2(float(pts[i][2]), float(pts[i][3]))
		_face(a, b, ya, yb, -n)
		if (pts[i] as Array).size() > 8 and (pts[i + 1] as Array).size() > 8:
			_back(d, c, ya, yb, n)
		var low: float = minf(MapData.height(a), MapData.height(b)) - 0.8
		_hull([Vector3(a.x, ya, a.y), Vector3(b.x, yb, b.y), Vector3(c.x, yb, c.y), Vector3(d.x, ya, d.y),
			Vector3(a.x, low, a.y), Vector3(b.x, low, b.y), Vector3(c.x, low, c.y), Vector3(d.x, low, d.y)])
		var deck := _poly_deck(PackedVector2Array([a, b, c, d]), (ya + yb) / 2.0)
		var run: float = (b - a).length()
		if run > 0.01 and absf(yb - ya) > 0.001:
			deck["grad"] = (b - a) / run * ((yb - ya) / run)
		_decks.append(deck)
		yard.append(a)
	# the steps down to the road at both ends, the whole width of the floor
	var polys: Array = []
	var box2 := Rect2(kerb[0], Vector2.ZERO)
	for i in range(pts.size() - 1):
		polys.append(PackedVector2Array([kerb[i], kerb[i + 1], outer[i + 1], outer[i]]))
		box2 = box2.expand(kerb[i + 1]).expand(outer[i]).expand(outer[i + 1])
	_areas.append([box2.grow(0.5), polys])
	var last := pts.size() - 1
	for end in [[0, 1], [last, last - 1]]:
		var k: int = end[0]
		var inward: Vector2 = (kerb[end[1]] - kerb[k]).normalized()
		var mid: Vector2 = (kerb[k] + shown[k]) / 2.0
		var y: float = tops[k]
		var drop: float = y - MapData.height(kerb[k] - inward * 1.0)
		if drop < 0.08:
			continue
		var n_steps: int = maxi(2, int(round(drop / RISER)))
		_flight(mid, y, -inward, (kerb[k] as Vector2).distance_to(shown[k]), drop, n_steps)
	# ...and those that come down to the road along it, out from its wall (the bake's 'steps': spots by the kerb)
	for sp in st.get("steps", []):
		var want := Vector2(float(sp[0]), float(sp[1]))
		var at_i := -1
		var at_t := 0.0
		var at_d := 1e9
		for i in range(pts.size() - 1):
			var ka: Vector2 = kerb[i]
			var kd: Vector2 = (kerb[i + 1] as Vector2) - ka
			if kd.length_squared() < 0.0001:
				continue
			var t: float = clampf((want - ka).dot(kd) / kd.length_squared(), 0.0, 1.0)
			var dist: float = (ka + kd * t).distance_to(want)
			if dist < at_d:
				at_d = dist
				at_i = i
				at_t = t
		if at_i < 0:
			continue
		var top_at_kerb: Vector2 = (kerb[at_i] as Vector2).lerp(kerb[at_i + 1], at_t)
		var road := -Vector2(float(pts[at_i][2]), float(pts[at_i][3]))
		var y2: float = lerpf(tops[at_i], tops[at_i + 1], at_t)
		var drop2: float = y2 - MapData.height(top_at_kerb + road * 1.2)
		if drop2 < 0.08:
			continue
		_flight(top_at_kerb + road * 0.012, y2, road, STEPS_WIDE, drop2, maxi(2, int(round(drop2 / RISER))))
		flights.append(top_at_kerb)
	stretches += 1

## a wall of rubble along the kerb from a to b, its top at ya and yb, faced on the side `out` (the road), under a coping
func _face(a: Vector2, b: Vector2, ya: float, yb: float, out: Vector2) -> void:
	var d := b - a
	if Vector2(-d.y, d.x).dot(out) < 0.0:          # (the face is drawn on the side the corners turn to)
		var t := a; a = b; b = t
		var ty := ya; ya = yb; yb = ty
	var ga: float = MapData.height(a + out * 0.3) - 0.3
	var gb: float = MapData.height(b + out * 0.3) - 0.3
	quad(Vector3(a.x, ga, a.y), Vector3(b.x, gb, b.y), Vector3(b.x, yb, b.y), Vector3(a.x, ya, a.y), "rubble", Vector3(out.x, 0, out.y))
	var inn: Vector2 = -out * 0.1
	bar(Vector3(a.x + inn.x, ya - 0.025, a.y + inn.y), Vector3(b.x + inn.x, yb - 0.025, b.y + inn.y), 0.3, 0.08, "hormigon")

## The same wall at the back of a floor that stops at the houses' fronts (the bake's 'fronts'): bare, with no coping.
## Half a metre inside the houses nobody sees it; in a gap between two of them it shuts the floor from behind.
func _back(a: Vector2, b: Vector2, ya: float, yb: float, out: Vector2) -> void:
	var d := b - a
	if Vector2(-d.y, d.x).dot(out) < 0.0:
		var t := a; a = b; b = t
		var ty := ya; ya = yb; yb = ty
	var ga: float = minf(MapData.height(a + out * 0.3) - 0.3, ya - 0.05)
	var gb: float = minf(MapData.height(b + out * 0.3) - 0.3, yb - 0.05)
	quad(Vector3(a.x, ga, a.y), Vector3(b.x, gb, b.y), Vector3(b.x, yb, b.y), Vector3(a.x, ya, a.y), "rubble", Vector3(out.x, 0, out.y))

## A flight of steps coming down from `edge` (the middle of its top edge, at height y) towards `down`: `n` risers to
## drop `drop`, `wide` across (as by the old bridge, puente.gd)
func _flight(edge: Vector2, y: float, down: Vector2, wide: float, drop: float, n: int) -> void:
	down = down.normalized()
	var rise: float = drop / n
	var keep := _xf
	_xf = Transform3D(Basis(Vector3(down.y, 0, -down.x), Vector3.UP, Vector3(down.x, 0, down.y)), Vector3(edge.x, y, edge.y))
	for k in range(1, n):
		box(-wide / 2.0, -drop - 0.4, (k - 1) * TREAD, wide, drop + 0.4 - k * rise, TREAD, "hormigon")
	_xf = keep
	var run: float = TREAD * (n - 1)
	var foot: Vector2 = edge + down * (run + 0.3)
	var side := Vector2(down.y, -down.x) * wide / 2.0
	var c0: Vector2 = edge + side
	var c1: Vector2 = edge - side
	var c2: Vector2 = foot - side
	var c3: Vector2 = foot + side
	_hull([Vector3(c0.x, y, c0.y), Vector3(c1.x, y, c1.y), Vector3(c2.x, y - drop - 0.04, c2.y), Vector3(c3.x, y - drop - 0.04, c3.y),
		Vector3(c0.x, y - drop - 0.4, c0.y), Vector3(c1.x, y - drop - 0.4, c1.y), Vector3(c2.x, y - drop - 0.4, c2.y), Vector3(c3.x, y - drop - 0.4, c3.y)])
	var mid: Vector2 = edge + down * run / 2.0
	_decks.append({"o": mid, "ax": -down, "half": run / 2.0 + 0.25, "wide": wide / 2.0, "top": y, "ramp": run, "low": y - drop})
