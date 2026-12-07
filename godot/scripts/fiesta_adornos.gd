extends Node3D
## What Camuñas puts up for its Pecados y Danzantes, and leaves up all day (referencias/corpus/LEEME.md, from the
## user's photographs and the book of 1985; the user, 7 Dec 2026: «Necesitamos los arcos de flores, la bandera en la
## torre del reloj», «Estandartes de la torre y de fachada durante los pecados»):
##   - on the clock tower, the standard: on its lower body between the two blue bands, on the face that looks down
##     the square, as wide as the tower and nearly as tall -- white, with four blue arms from its middle out to its
##     corners, a yellow diamond behind its middle with flames of orange and red, a big white disc ringed in blue
##     that says JHS, and a dark scroll curved under it;
##   - the garlands of flowers, which are the «arcos» (the user: «No son exactamente arcos. Están colgados»): thick
##     ropes of flowers of every colour among green leaves from front to front, each falling in a curve and one
##     after another down the street, and from the middle of some a round bunch of flowers with its ribbons;
##   - between them, strings of little paper flags of every colour, and a crown of flowers hanging from some;
##   - on the fronts, at the height of the first floor, the standards: upright cloths, one turquoise with white
##     scrolls in its corners and a gold chalice with its white host, one black edged in gold with the same chalice,
##     one red and embroidered, by turns; and bedspreads and shawls over the balconies and from the windows;
##   - a carpet of herbs, dark green and brown, uneven, down the middle of the square's walk, and loose petals
##     scattered either side of it.
## Not the altar by the church.
##
## Nothing of it is over the foot of the clock tower where a game starts, nor over its door, and nothing hangs low
## enough to touch whoever walks or drives under it (CLEAR). It is all two meshes painted vertex by vertex, drawn
## with one material.

const Parts = preload("res://scripts/parts.gd")

const PAPER := [0xe2382e, 0xf2c230, 0x2f7fd0, 0xf4f1e8, 0x3aa655, 0xe86aa6, 0x8a4fc0, 0xf08a2a]
const CLOTHS := [0xb5202a, 0xe9e2cf, 0x2f5fb0, 0xd9a520, 0x7a2f8a, 0x2e8b57, 0xe58aa8, 0xf4f1e8]
const HERBS := [0x2f5a2a, 0x3c6b2f, 0x55662c, 0x5a4a2a, 0x6b5a34, 0x254a22]
const FLOWERS := [0xe2382e, 0xe86aa6, 0xf2c230, 0x8a4fc0, 0xf4f1e8, 0xd8321e, 0xf29ac0]
const LEAVES := [0x2e7d32, 0x3c8f3a, 0x256b2a]
const GOLD := 0xe0b030
const WHITE := 0xf4f1e8
const HIGH := Vector2(5.3, 5.9)     # how high a string of flags is tied, at the least and at the most
const HIGH_G := Vector2(5.4, 6.0)   # ...and a garland
const CLEAR := 3.6                  # nothing comes lower than this over the ground (the tallest tractor's pipe: 3.4 m)
const EVERY := 3.5                  # from each string's end to the next, along the square
const FLAG := Vector2(0.24, 0.3)    # a little flag: across, down
const SEEN := 260.0                 # how far off it is drawn
const CRISTO := Vector2(7.4, 4.3)    # where the Calle Cristo leaves the square, in the square's frame (it runs on east from there)
const STANDARDS := ["turquesa", "negro", "rojo"]

var W
var pz
var strings := 0
var flags := 0
var crowns := 0
var garlands := 0
var bunches := 0
var cloths := 0
var standards := {}                 # kind -> how many
var standard_at: Array = []         # [where (on the map), kind]
var petals := 0
var chalice := Vector2.INF          # where the black standard with the chalice is, on the map
var hanging := Vector2.INF          # ...and the tower's
var hanging_wide := 0.0
var hanging_tall := 0.0
var carpet := 0.0                   # how long the carpet of herbs is
var over: Array = []                # [where (on the map), how high its lowest point is] of all that hangs over the ground (the self-test)
var tris := 0                       # triangles in all of it
var _st: SurfaceTool
var _rng := RandomNumberGenerator.new()
var _ico := PackedVector3Array()    # a ball of twenty faces: its corners...
const ICO_FACES := [0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
	3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1]      # ...and its faces

func build(world, plaza) -> void:
	W = world
	pz = plaza
	if pz == null or W == null or W.reloj == null:
		return
	_rng.seed = 20261207
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_strings()
	_cloths()
	_standards()
	_carpet()
	_petals()
	_st.index()
	var mi := MeshInstance3D.new()
	mi.mesh = _st.commit()
	mi.material_override = _paint()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = SEEN
	add_child(mi)
	_hanging()

func _paint() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED        # (paper and cloth: seen from both sides)
	return m

func _tri(a: Vector3, b: Vector3, c: Vector3, hex: int, st: SurfaceTool = null) -> void:
	var s := _st if st == null else st
	var n := (c - a).cross(b - a).normalized()
	s.set_color(Parts.col(hex))
	for v: Vector3 in [a, b, c]:
		s.set_normal(n)
		s.add_vertex(v)
	tris += 1

func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, hex: int, st: SurfaceTool = null) -> void:
	_tri(a, b, c, hex, st)
	_tri(a, c, d, hex, st)

# ---------------- the fronts ----------------

## the house whose front this spot of the map is at, and how far along it: [house, metres from its left end], or []
func _front_at(p: Vector2) -> Array:
	for casa in W.casas:
		if casa == null:
			continue
		var rel: Vector2 = p - (casa.o as Vector2)
		var x: float = rel.dot(casa.u)
		if x > 0.25 and x < float(casa.length) - 0.25 and absf(rel.dot(casa.out)) < 0.3:
			return [casa, x]
	return []

## Out from the square's middle line at `a` to one side (`side` -1 north, 1 south), from `c0` off it: the first front
## there is. Returns [the spot on the front (on the map), which way the front looks, the ground there, how high its
## walls go over it] or [].
func _tie(a: float, side: float, c0: float, reach: float) -> Array:
	var c := 0.0
	while c < reach:
		var p: Vector2 = pz._m(a, c0 + side * c)
		var hit := _front_at(p)
		if not hit.is_empty():
			var casa = hit[0]
			var ground := MapData.height(p)
			return [p, casa.out, ground, float(casa.base) + float(casa.top) - ground - 0.2]
		c += 0.2
	return []

## where something tied to a front at `e` (of _tie) is tied, no lower than high.x nor higher than high.y
func _end(e: Array, high: Vector2) -> Vector3:
	var back: float = 0.35 if float(e[3]) < high.x else -0.05      # (a low house: tied over its roof)
	var p: Vector2 = (e[0] as Vector2) - (e[1] as Vector2) * back
	return Vector3(p.x, float(e[2]) + clampf(float(e[3]), high.x, high.y), p.y)

## how far something tied at `a` and `b` may fall in its middle with `drop` hanging under it and still clear the ground
func _room(a: Vector3, b: Vector3, drop: float) -> float:
	var mid := (a + b) / 2.0
	var ground := maxf(MapData.height(Vector2(mid.x, mid.z)), maxf(MapData.height(Vector2(a.x, a.z)), MapData.height(Vector2(b.x, b.z))))
	return minf(a.y, b.y) - ground - CLEAR - drop

# ---------------- the garlands and the strings of paper flags ----------------

func _strings() -> void:
	# across the square, from the church's end to short of the tower: two garlands, a string, two garlands...; then
	# across the first of the Calle Cristo, where the street is narrow as in the photograph: three to each string.
	# The garlands lead; the paper flags are between them
	var ends: Array = []
	var a := -45.0
	var k := 0
	while a < -5.5:
		ends.append(_tie(a, -1.0 if k % 2 == 0 else 1.0, 0.0, 16.0))
		a += EVERY
		k += 1
	_zigzag(ends, "ggf")
	var mouth := CRISTO
	ends = []
	a = mouth.x + 6.0
	k = 0
	while a < mouth.x + 30.0:
		ends.append(_tie(a, -1.0 if k % 2 == 0 else 1.0, mouth.y, 10.0))
		a += EVERY
		k += 1
	_zigzag(ends, "gggf")

## from each end to the next, what `pattern` says by turns: "g" a garland, "f" a string of flags
func _zigzag(ends: Array, pattern: String) -> void:
	var done := 0
	for i in range(ends.size() - 1):
		if (ends[i] as Array).is_empty() or (ends[i + 1] as Array).is_empty():
			continue
		var long := (ends[i][0] as Vector2).distance_to(ends[i + 1][0])
		if long < 3.0 or long > 34.0:
			continue
		if pattern[done % pattern.length()] == "g":
			_garland(_end(ends[i], HIGH_G), _end(ends[i + 1], HIGH_G), garlands % 2 == 0)
		else:
			_string(_end(ends[i], HIGH), _end(ends[i + 1], HIGH), strings % 2 == 0)
		done += 1

func _note(a: Vector3, b: Vector3, low_at: Vector3) -> void:
	for v: Vector3 in [a, b, low_at]:
		over.append([Vector2(v.x, v.z), v.y - MapData.height(Vector2(v.x, v.z))])

func _string(a: Vector3, b: Vector3, crown: bool) -> void:
	var long := a.distance_to(b)
	if crown and _room(a, b, FLAG.y + 0.78) < 0.3:
		crown = false
	var sag := clampf(_room(a, b, FLAG.y + (0.78 if crown else 0.0)), 0.05, long * 0.045)
	var n := maxi(8, int(long / 0.34))
	var dir := (b - a).normalized()
	var low := a.lerp(b, 0.5) - Vector3(0, sag + FLAG.y, 0)
	var before := a
	for i in range(1, n + 1):
		var t := float(i) / n
		var q := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		_quad(before, q, q - Vector3(0, 0.014, 0), before - Vector3(0, 0.014, 0), 0x2a2622)       # the string itself
		if i < n:                                             # a flag hangs between each two knots
			var hex: int = PAPER[_rng.randi() % PAPER.size()]
			var mid := (before + q) / 2.0
			var half := dir * FLAG.x / 2.0
			if _rng.randf() < 0.3:                            # (some square, most in a point)
				_quad(mid - half, mid + half, mid + half - Vector3(0, FLAG.y * 0.8, 0), mid - half - Vector3(0, FLAG.y * 0.8, 0), hex)
			else:
				_tri(mid - half, mid + half, mid - Vector3(0, FLAG.y, 0), hex)
			flags += 1
		before = q
	if crown:
		var at := a.lerp(b, 0.5) - Vector3(0, sag, 0)
		low.y = _crown(at)
		crowns += 1
	strings += 1
	_note(a, b, low)

## a crown of flowers hung from a string by three cords, its ribbons hanging: returns how low it comes
func _crown(at: Vector3) -> float:
	var r := 0.42
	var y := at.y - 0.3
	for k in range(3):
		var a := k * TAU / 3.0
		_quad(at, at + Vector3(0.012, 0, 0), Vector3(at.x + sin(a) * r + 0.012, y, at.z + cos(a) * r), Vector3(at.x + sin(a) * r, y, at.z + cos(a) * r), 0x2a2622)
	for k in range(14):                                       # the flowers, round the hoop, a leaf out from each
		var a := k * TAU / 14.0
		var c := Vector3(at.x + sin(a) * r, y, at.z + cos(a) * r)
		var hex: int = [0xe2382e, 0xf4f1e8, 0xf2c230, 0xe86aa6][k % 4]
		_ball(c, 0.085, hex)
		_tri(c + Vector3(0, 0.03, 0), c + Vector3(sin(a) * 0.17, 0.05, cos(a) * 0.17), c - Vector3(0, 0.03, 0), 0x3aa655)
		if k % 2 == 0:                                        # ...and a ribbon down from every other one
			var tang := Vector3(cos(a), 0, -sin(a)) * 0.03
			_quad(c - tang, c + tang, c + tang - Vector3(0, 0.45, 0), c - tang - Vector3(0, 0.45, 0), PAPER[(k / 2) % PAPER.size()])
	return y - 0.45

## A flower: a little round ball of one colour (twenty faces, lit as if it were round).
func _ball(c: Vector3, r: float, hex: int) -> void:
	if _ico.is_empty():
		var f := (1.0 + sqrt(5.0)) / 2.0
		for v: Vector3 in [Vector3(-1, f, 0), Vector3(1, f, 0), Vector3(-1, -f, 0), Vector3(1, -f, 0), Vector3(0, -1, f), Vector3(0, 1, f),
				Vector3(0, -1, -f), Vector3(0, 1, -f), Vector3(f, 0, -1), Vector3(f, 0, 1), Vector3(-f, 0, -1), Vector3(-f, 0, 1)]:
			_ico.append(v.normalized())
	var col := Parts.col(hex)
	for i in ICO_FACES:
		var n: Vector3 = _ico[i]
		_st.set_color(col)
		_st.set_normal(n)
		_st.add_vertex(c + n * r)
	tris += 20

## A garland: a rope of leaves from `a` to `b`, falling in a curve, and all along it, packed close, round flowers of
## every colour with a leaf out between each two; `bunch`: from its middle hangs a round bunch of the same flowers
## with its ribbons (if there is room for it).
func _garland(a: Vector3, b: Vector3, bunch: bool) -> void:
	var long := a.distance_to(b)
	var hangs := 1.05                                         # how far the bunch's ribbons come under the rope
	if bunch and _room(a, b, hangs) < 0.6:
		bunch = false
	var sag := clampf(_room(a, b, hangs if bunch else 0.24), 0.1, minf(long * 0.075, 1.3))
	var n := maxi(10, int(long / 0.26))
	var flat := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	var side := Vector3(-flat.z, 0, flat.x)
	var last := -1
	var before := a
	for i in range(1, n + 1):
		var t := float(i) / n
		var q := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		var dir := (q - before).normalized()
		var up := side.cross(dir).normalized()
		if up.y < 0.0:
			up = -up
		for k in range(2):                                    # the rope of leaves under the flowers
			var o := (up if k == 0 else side) * 0.075
			_quad(before - o, before + o, q + o, q - o, LEAVES[(i + k) % LEAVES.size()])
		var w := _rng.randf() * TAU                             # a flower, a little to one side of the rope or another
		var hue := _rng.randi() % FLOWERS.size()
		if hue == last:
			hue = (hue + 1) % FLOWERS.size()
		last = hue
		_ball(before.lerp(q, 0.5) + (up * cos(w) + side * sin(w)) * 0.05, 0.135 + _rng.randf() * 0.035, FLOWERS[hue])
		var w2 := _rng.randf() * TAU                            # ...and a leaf out between it and the next
		var out := up * cos(w2) + side * sin(w2)
		_tri(q - dir * 0.07 + out * 0.05, q + dir * 0.07 + out * 0.05, q + out * 0.27, LEAVES[i % LEAVES.size()])
		before = q
	var low := a.lerp(b, 0.5) - Vector3(0, sag + 0.24, 0)
	if bunch:
		low.y = _bunch(a.lerp(b, 0.5) - Vector3(0, sag, 0))
		bunches += 1
	garlands += 1
	_note(a, b, low)

## a round bunch of flowers hung under a garland by a cord, ribbons down from it: returns how low it comes
func _bunch(at: Vector3) -> float:
	var r := 0.2
	var c := at - Vector3(0, 0.44, 0)
	_quad(at - Vector3(0.008, 0, 0), at + Vector3(0.008, 0, 0), c + Vector3(0.008, 0, 0), c - Vector3(0.008, 0, 0), 0x2a2622)
	_ball(c, r, LEAVES[0])                                    # its heart of leaves, and the flowers all round it
	for k in range(12):
		_ball(c + _ico[k] * (r + 0.02), 0.115, FLOWERS[(k * 3 + bunches) % FLOWERS.size()])
	for k in range(6):                                        # the ribbons
		var w := k * TAU / 6.0
		var p := c + Vector3(sin(w) * 0.12, -r * 0.9, cos(w) * 0.12)
		var tang := Vector3(cos(w), 0, -sin(w)) * 0.03
		_quad(p - tang, p + tang, p + tang - Vector3(0, 0.4, 0), p - tang - Vector3(0, 0.4, 0), PAPER[(k + bunches * 3) % PAPER.size()])
	return c.y - r * 0.9 - 0.4

# ---------------- what hangs on the fronts ----------------

## The houses whose fronts look on to a street's middle line, which runs along the square's own from a0 to a1, `c0`
## off it; between `near` and `far` from that line. Each: [house, its floors, a, c - c0], from west to east.
func _houses(a0: float, a1: float, c0: float, near: float, far: float) -> Array:
	var Short = load("res://scripts/casas_calles.gd")
	var out: Array = []
	for casa in W.casas:
		if casa == null or not Short.HOUSES.has(String(casa.id)):
			continue
		var mid: Vector2 = (casa.o as Vector2) + (casa.u as Vector2) * float(casa.length) * 0.5
		var rel := mid - (pz.origin as Vector2)
		var a: float = rel.dot(pz.along)
		var c: float = rel.dot(pz.across) - c0
		if a < a0 or a > a1 or absf(c) < near or absf(c) > far or (casa.out as Vector2).dot(pz.across) * signf(c) > -0.6:
			continue                                          # (only the fronts that look on to it)
		var floors: Array = casa._unpack(Short.HOUSES[String(casa.id)]).get("floors", [])
		if not floors.is_empty():
			out.append([casa, floors, a, c])
	out.sort_custom(func(x, y): return float(x[2]) < float(y[2]))
	return out

## the bedspreads and the shawls: over the balconies' rails and from the windows of the square's houses
func _cloths() -> void:
	for h: Array in _houses(-52.0, 5.0, 0.0, 6.5, 15.0):
		var casa = h[0]
		var floors: Array = h[1]
		var n := floors.size()
		var gh: float = float(casa.top) if n == 1 else float((floors[0] as Dictionary).get("h", 3.0))
		var fly := 0.0
		for i in range(n):
			var f: Dictionary = floors[i]
			fly = float(f.get("fly", fly))
			if i == 0 and n > 1:
				continue                                      # (nothing at the height of whoever walks past)
			var y0: float = float(casa.base) + (0.0 if i == 0 else gh + (i - 1) * (float(casa.top) - gh) / float(n - 1))
			for op in f.get("open", []):
				var kind := String(op[0])
				if kind != "bal" and kind != "win":
					continue
				var more: Dictionary = op[op.size() - 1] if op[op.size() - 1] is Dictionary else {}
				if kind == "bal" and more.has("nb"):
					kind = "win0"
				if i == 0 and (kind != "win" or float(op[3]) < 0.75):
					continue                                  # (a house of one floor: its windows only, never its doors)
				if _rng.randf() < 0.22:
					continue                                  # (not every window)
				var w: float = float(op[2])
				var top := y0 + 0.97
				var zo := fly + 0.41
				var wide := minf(float(more.get("bw", w + 0.5)), 1.9) - 0.16
				if kind != "bal":
					top = y0 + (float(op[3]) if kind == "win" else 0.0) + 0.03
					zo = fly + (0.17 if more.has("g") else 0.07)
					wide = w + 0.12
				var at: Vector2 = (casa.o as Vector2) + (casa.u as Vector2) * float(op[1]) * float(casa.length) + (casa.out as Vector2) * zo
				var long := 0.92 if i > 0 else clampf(float(op[3]) - 0.3, 0.45, 0.92)
				_cloth(at, casa.u, casa.out, top, wide, long)
				cloths += 1                                   # (flat on the front, no further out than its own balcony: not in `over`)

## A bedspread or a shawl hung flat on a front: its top edge at `top`, `wide` across and `long` down; a band of another
## colour near its foot, a diamond embroidered in its middle, a fringe.
func _cloth(at: Vector2, u: Vector2, out: Vector2, top: float, wide: float, long: float) -> void:
	var ux := Vector3(u.x, 0, u.y)
	var oz := Vector3(out.x, 0, out.y)
	var o := Vector3(at.x, top, at.y)
	var hex: int = CLOTHS[_rng.randi() % CLOTHS.size()]
	var trim: int = CLOTHS[_rng.randi() % CLOTHS.size()]
	if trim == hex:
		trim = WHITE if hex != WHITE else 0xb5202a
	var h := wide / 2.0
	_quad(o - ux * h, o + ux * h, o + ux * h - Vector3(0, long, 0), o - ux * h - Vector3(0, long, 0), hex)
	var l1 := oz * 0.006
	_quad(o - ux * h + l1 - Vector3(0, long - 0.16, 0), o + ux * h + l1 - Vector3(0, long - 0.16, 0), o + ux * h + l1 - Vector3(0, long - 0.07, 0), o - ux * h + l1 - Vector3(0, long - 0.07, 0), trim)
	_quad(o - ux * h + l1 - Vector3(0, 0.04, 0), o + ux * h + l1 - Vector3(0, 0.04, 0), o + ux * h + l1 - Vector3(0, 0.09, 0), o - ux * h + l1 - Vector3(0, 0.09, 0), trim)
	var m := o + l1 - Vector3(0, long * 0.47, 0)
	var s := minf(h * 0.55, long * 0.26)
	_quad(m - ux * s, m + Vector3(0, s, 0), m + ux * s, m - Vector3(0, s, 0), trim)
	var l2 := oz * 0.006
	_quad(m + l2 - ux * s * 0.5, m + l2 + Vector3(0, s * 0.5, 0), m + l2 + ux * s * 0.5, m + l2 - Vector3(0, s * 0.5, 0), hex)
	_fringe(o, ux, h, long, trim)

func _fringe(o: Vector3, ux: Vector3, h: float, long: float, hex: int) -> void:
	var teeth := maxi(4, int(2.0 * h / 0.12))
	for k in range(teeth):
		var x0 := -h + 2.0 * h * k / teeth
		var x1 := -h + 2.0 * h * (k + 1) / teeth
		_tri(o + ux * x0 - Vector3(0, long, 0), o + ux * x1 - Vector3(0, long, 0), o + ux * (x0 + x1) / 2.0 - Vector3(0, long + 0.07, 0), hex)

## The standards: one on every front that has a stretch of bare wall for it, on the square and on the first houses of
## the Calle Cristo; turquoise, black, red by turns down each side.
func _standards() -> void:
	var turn := [0, 1]                                        # (the north side starts on the turquoise one, the south on the black)
	for street: Array in [[-52.0, 5.0, 0.0, 6.5, 15.0], [CRISTO.x + 3.0, CRISTO.x + 32.0, CRISTO.y, 2.0, 9.0]]:
		for h: Array in _houses(street[0], street[1], street[2], street[3], street[4]):
			var casa = h[0]
			var floors: Array = h[1]
			var n := floors.size()
			var long: float = casa.length
			var gh: float = float(casa.top) if n == 1 else float((floors[0] as Dictionary).get("h", 3.0))
			var fi := 0 if n == 1 else 1
			var fly := 0.0
			for i in range(fi + 1):
				fly = float((floors[i] as Dictionary).get("fly", fly))
			# the widest stretch of that floor's wall with nothing in it
			var taken: Array = [[-1.0, 0.35], [long - 0.35, long + 1.0]]
			for op in (floors[fi] as Dictionary).get("open", []):
				if not (op is Array) or op.size() < 3 or not (op[1] is float or op[1] is int) or not (op[2] is float or op[2] is int):
					continue
				var more: Dictionary = op[op.size() - 1] if op[op.size() - 1] is Dictionary else {}
				var w := maxf(float(op[2]), float(more.get("bw", 0.0))) / 2.0 + 0.28
				taken.append([float(op[1]) * long - w, float(op[1]) * long + w])
			taken.sort_custom(func(x, y): return float(x[0]) < float(y[0]))
			var best := 0.0
			var best_x := 0.0
			var reach := float(taken[0][1])
			for k in range(1, taken.size()):
				var gap := float(taken[k][0]) - reach
				if gap > best:
					best = gap
					best_x = reach + gap / 2.0
				reach = maxf(reach, float(taken[k][1]))
			if best < 1.05:
				continue
			var wide := minf(1.15, best - 0.25)
			var tall := wide * 1.45
			var top: float = float(casa.top) - 0.22
			if n > 1:
				top = gh + minf((float(casa.top) - gh) / float(n - 1) - 0.25, 2.35)
			else:
				tall = minf(tall, top - 2.15)                 # (over the heads of whoever walks past)
				wide = minf(wide, tall / 1.2)
			if tall < 0.95:
				continue
			var side := 0 if float(h[3]) < 0.0 else 1
			var kind: String = STANDARDS[int(turn[side]) % STANDARDS.size()]
			turn[side] = int(turn[side]) + 1
			var at: Vector2 = (casa.o as Vector2) + (casa.u as Vector2) * best_x + (casa.out as Vector2) * (fly + 0.05)
			_standard(at, casa.u, casa.out, float(casa.base) + top, wide, tall, kind)
			standards[kind] = int(standards.get(kind, 0)) + 1
			standard_at.append([at, kind])
			if kind == "negro" and chalice == Vector2.INF:
				chalice = at

## an upright cloth hung flat on a wall from a rod: its top at `top`, `wide` across and `tall` down
func _standard(at: Vector2, u: Vector2, out: Vector2, top: float, wide: float, tall: float, kind: String) -> void:
	var ux := Vector3(u.x, 0, u.y)
	var oz := Vector3(out.x, 0, out.y)
	var o := Vector3(at.x, top, at.y)
	var h := wide / 2.0
	var l1 := oz * 0.006
	var l2 := oz * 0.012
	# a spot of it: `x` across from its middle, `y` down from its top
	var sp := func(x: float, y: float, lift: Vector3) -> Vector3:
		return o + ux * x - Vector3(0, y, 0) + lift
	var bar := func(x0: float, y0: float, x1: float, y1: float, lift: Vector3, hex: int) -> void:
		_quad(sp.call(x0, y0, lift), sp.call(x1, y0, lift), sp.call(x1, y1, lift), sp.call(x0, y1, lift), hex)
	var lozenge := func(x: float, y: float, rx: float, ry: float, lift: Vector3, hex: int) -> void:
		_quad(sp.call(x - rx, y, lift), sp.call(x, y - ry, lift), sp.call(x + rx, y, lift), sp.call(x, y + ry, lift), hex)
	var ground: int = {"turquesa": 0x1b9db0, "negro": 0x141a16, "rojo": 0xa31d22}[kind]
	var trim: int = WHITE if kind == "turquesa" else GOLD
	bar.call(-h - 0.06, -0.035, h + 0.06, 0.012, l1, 0x3a2a1c)                 # the rod
	bar.call(-h, 0.0, h, tall, Vector3.ZERO, ground)
	var mid := tall * 0.48
	match kind:
		"turquesa":                                           # white scrolls in its corners, and between them
			for sx: float in [-1.0, 1.0]:
				for sy: float in [-1.0, 1.0]:
					var cx := sx * (h - 0.1)
					var cy := mid + sy * (tall * 0.48 - 0.1)
					var inx := -sx
					var iny := -sy
					bar.call(cx, cy - 0.018, cx + inx * 0.24, cy + 0.018, l1, WHITE)
					bar.call(cx - 0.018, cy, cx + 0.018, cy + iny * 0.24, l1, WHITE)
					lozenge.call(cx + inx * 0.27, cy + iny * 0.07, 0.05, 0.05, l1, WHITE)
					lozenge.call(cx + inx * 0.07, cy + iny * 0.27, 0.05, 0.05, l1, WHITE)
					lozenge.call(cx + inx * 0.15, cy + iny * 0.15, 0.065, 0.065, l1, WHITE)
				lozenge.call(sx * (h - 0.11), mid, 0.04, 0.09, l1, WHITE)
			for sy: float in [-1.0, 1.0]:
				lozenge.call(0.0, mid + sy * (tall * 0.48 - 0.11), 0.09, 0.04, l1, WHITE)
		"negro":                                              # a thin edge of gold
			var e := 0.07
			for y: float in [e, tall - e - 0.02]:
				bar.call(-h + e, y, h - e, y + 0.02, l1, GOLD)
			for x: float in [-h + e, h - e - 0.02]:
				bar.call(x, e, x + 0.02, tall - e, l1, GOLD)
		"rojo":                                               # embroidered: bands, a border, rows of little lozenges
			var e2 := 0.06
			for y: float in [e2, tall - e2 - 0.03]:
				bar.call(-h + e2, y, h - e2, y + 0.03, l1, GOLD)
			for x: float in [-h + e2, h - e2 - 0.03]:
				bar.call(x, e2, x + 0.03, tall - e2, l1, GOLD)
			for y: float in [tall * 0.2, tall * 0.76]:
				bar.call(-h + e2, y, h - e2, y + 0.07, l1, 0x6e1014)
				for k in range(5):
					lozenge.call((k - 2) * (h - 0.14) / 2.0, y + 0.035, 0.035, 0.03, l2, GOLD)
			lozenge.call(0.0, mid, h * 0.62, tall * 0.2, l1, GOLD)
			lozenge.call(0.0, mid, h * 0.5, tall * 0.16, l2, 0x6e1014)
			lozenge.call(0.0, mid, h * 0.2, tall * 0.065, oz * 0.018, 0xf2d27a)
	if kind != "rojo":
		_chalice(o - Vector3(0, mid, 0) + l1, ux, oz, wide / 0.8)
	_fringe(o, ux, h, tall, trim)

## a gold chalice, its cup, its stem with a knot and its foot, and the white host over it: about `m`, flat on a cloth
func _chalice(m: Vector3, ux: Vector3, oz: Vector3, s: float) -> void:
	var up := Vector3(0, s, 0)
	var x := ux * s
	_quad(m - x * 0.17 + up * 0.16, m + x * 0.17 + up * 0.16, m + x * 0.09 - up * 0.02, m - x * 0.09 - up * 0.02, GOLD)
	_quad(m - x * 0.025 - up * 0.02, m + x * 0.025 - up * 0.02, m + x * 0.025 - up * 0.22, m - x * 0.025 - up * 0.22, GOLD)
	_quad(m - x * 0.055 - up * 0.09, m + x * 0.055 - up * 0.09, m + x * 0.055 - up * 0.14, m - x * 0.055 - up * 0.14, GOLD)
	_tri(m - x * 0.15 - up * 0.28, m + x * 0.15 - up * 0.28, m - up * 0.2, GOLD)
	var cc := m + up * 0.27 + oz * 0.002
	for k in range(10):
		var a0 := k * TAU / 10.0
		var a1 := (k + 1) * TAU / 10.0
		_tri(cc, cc + x * cos(a0) * 0.085 + up * sin(a0) * 0.085, cc + x * cos(a1) * 0.085 + up * sin(a1) * 0.085, WHITE)

# ---------------- the carpet of herbs and the petals ----------------

## how high the square's floor is drawn at a spot: its slabs lie two lifts over the ground (plaza.gd LIFT)
func _floor(p: Vector2) -> float:
	return maxf(MapData.foot(p), MapData.height(p) + 0.03)

## The carpet: a ragged strip of rosemary and thyme thrown down the middle of the walk -- a fine mottle of dark greens
## and browns, wider here and narrower there, and loose sprigs on it and about its edges.
func _carpet() -> void:
	var a0 := -40.0
	var a1 := -6.5
	var step := 0.25
	var cols := 6
	var before: Array = []
	var half := 0.7
	var mid := 0.0
	var a := a0
	while a <= a1 + 0.001:
		half = clampf(half + (_rng.randf() - 0.5) * 0.16, 0.45, 0.95)
		mid = clampf(mid + (_rng.randf() - 0.5) * 0.08, -0.25, 0.25)
		var wide := half * minf(1.0, minf(a - a0, a1 - a) / 1.5 + 0.25)       # (it thins out at its ends)
		var row: Array = []
		for k in range(cols + 1):
			var edge := k == 0 or k == cols
			var p: Vector2 = pz._m(a + (_rng.randf() - 0.5) * 0.14, mid + (float(k) / cols * 2.0 - 1.0) * wide + (_rng.randf() - 0.5) * (0.26 if edge else 0.1))
			row.append(Vector3(p.x, _floor(p) + 0.03, p.y))
		if not before.is_empty():
			for k in range(cols):
				_tri(before[k], row[k], row[k + 1], HERBS[_rng.randi() % HERBS.size()])
				_tri(before[k], row[k + 1], before[k + 1], HERBS[_rng.randi() % HERBS.size()])
		for k in range(4):                                    # sprigs: on it, and thrown about its edges
			var off := (_rng.randf() * 2.0 - 1.0) * wide if k < 2 else (1.0 if k == 2 else -1.0) * (wide + _rng.randf() * _rng.randf() * 0.9)
			var p2: Vector2 = pz._m(a + _rng.randf() * step, mid + off)
			var q := Vector3(p2.x, _floor(p2) + 0.036, p2.y)
			var turn := _rng.randf() * TAU
			var e1 := Vector3(cos(turn), 0, sin(turn)) * (0.09 + _rng.randf() * 0.07)
			var e2 := Vector3(-sin(turn), 0, cos(turn)) * 0.028
			_tri(q - e1 - e2, q - e1 + e2, q + e1, HERBS[_rng.randi() % HERBS.size()])
		before = row
		a += step
	carpet = a1 - a0

## loose petals on the walk's stones, either side of the carpet: more of them near it
func _petals() -> void:
	for k in range(300):
		var a := -41.0 + _rng.randf() * 35.5
		var c := (1.15 + pow(_rng.randf(), 1.7) * 3.6) * (1.0 if k % 2 == 0 else -1.0)
		var p: Vector2 = pz._m(a, c)
		var q := Vector3(p.x, _floor(p) + 0.036, p.y)
		var turn := _rng.randf() * TAU
		var e1 := Vector3(cos(turn), 0, sin(turn)) * 0.055
		var e2 := Vector3(-sin(turn), 0, cos(turn)) * 0.035
		_quad(q - e1, q + e2, q + e1, q - e2, FLOWERS[_rng.randi() % FLOWERS.size()])
		petals += 1

# ---------------- the standard on the clock tower ----------------

func _hanging() -> void:
	var rl = W.reloj
	var y0: float = float(rl.BANDS[0]) + float(rl.BAND_H) + 0.12
	var y1: float = float(rl.BANDS[1]) - 0.1
	var tall := y1 - y0
	var half: float = float(rl._half(y1)) - 0.05
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# a spot of the cloth: `u` across it from its middle (to the right as it is looked at), `v` up from its foot,
	# `lift` off the wall; in the tower's own frame, on its face away from the door (the wall leans in as it rises)
	var at := func(u: float, v: float, lift: float) -> Vector3:
		return Vector3(-u, y0 + v, -(float(rl._half(y0 + v)) + 0.05 + lift))
	var blue: int = rl.BLUE
	var mid := Vector2(0.0, tall / 2.0)
	var hw := half - 0.05
	var hh := tall / 2.0 - 0.05
	var tri := func(a: Vector2, b: Vector2, c: Vector2, lift: float, hex: int) -> void:
		_tri(at.call(mid.x + a.x, mid.y + a.y, lift), at.call(mid.x + b.x, mid.y + b.y, lift), at.call(mid.x + c.x, mid.y + c.y, lift), hex, st)
	_quad(at.call(-half, 0.0, 0.0), at.call(half, 0.0, 0.0), at.call(half, tall, 0.0), at.call(-half, tall, 0.0), WHITE, st)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			# a blue arm, from the middle out to this corner: it widens as it goes, and leaves the white between it
			# and the next as a wedge with its foot on the cloth's edge
			var corner := Vector2(sx * hw, sy * hh)
			tri.call(Vector2.ZERO, Vector2(sx * hw * 0.5, sy * hh), corner, 0.005, blue)
			tri.call(Vector2.ZERO, corner, Vector2(sx * hw, sy * hh * 0.5), 0.005, blue)
			# the flames, out from behind the diamond towards the corner: a red one between two orange ones
			var d := corner.normalized()
			var n := Vector2(-d.y, d.x)
			for k in range(3):
				var lean := (k - 1) * 0.3
				var dir := (d + n * lean).normalized()
				var long: float = hw * (0.9 if k == 1 else 0.78)
				var root := dir * hw * 0.36
				var wide := Vector2(-dir.y, dir.x) * hw * 0.085
				tri.call(root - wide, root + wide, dir * long, 0.012 if k == 1 else 0.009, 0xd8321e if k == 1 else 0xf08a1e)
	var dd := hw * 0.72                                       # the yellow diamond, on a point
	tri.call(Vector2(-dd, 0), Vector2(0, dd), Vector2(dd, 0), 0.016, 0xf2cf2a)
	tri.call(Vector2(-dd, 0), Vector2(dd, 0), Vector2(0, -dd), 0.016, 0xf2cf2a)
	var rd := hw * 0.42
	for v: float in [0.0, tall - 0.16]:                       # the blue bands it is painted between
		_quad(at.call(-half, v, 0.006), at.call(half, v, 0.006), at.call(half, v + 0.16, 0.006), at.call(-half, v + 0.16, 0.006), blue, st)
	var sc := Vector2(0.0, rd * 0.5)                          # the scroll: a dark band curved under the disc
	for k in range(10):
		var a0 := PI + (k - 5) * 0.15
		var a1 := PI + (k - 4) * 0.15
		var r0 := rd * 1.62
		var r1 := rd * 1.84
		var p0 := sc + Vector2(sin(a0), cos(a0)) * r0
		var p1 := sc + Vector2(sin(a1), cos(a1)) * r0
		var q0 := sc + Vector2(sin(a0), cos(a0)) * r1
		var q1 := sc + Vector2(sin(a1), cos(a1)) * r1
		tri.call(p0, p1, q1, 0.02, 0x232a3a)
		tri.call(p0, q1, q0, 0.02, 0x232a3a)
	for ring: Array in [[1.0, WHITE, 0.024], [0.9, blue, 0.028], [0.86, WHITE, 0.032]]:      # the disc, with its thin blue ring
		for k in range(28):
			var a0 := k * TAU / 28.0
			var a1 := (k + 1) * TAU / 28.0
			var r: float = rd * float(ring[0])
			tri.call(Vector2.ZERO, Vector2(sin(a0), cos(a0)) * r, Vector2(sin(a1), cos(a1)) * r, ring[2], ring[1])
	# JHS, in strokes (the game's own letters have a J that reads as an I)
	var lh := rd * 0.62
	var lw := rd * 0.34
	var sw := rd * 0.085
	var gap := rd * 0.13
	var x0 := -(3.0 * lw + 2.0 * gap) / 2.0
	var stroke := func(xa: float, ya: float, xb: float, yb: float) -> void:
		tri.call(Vector2(xa, ya), Vector2(xb, ya), Vector2(xb, yb), 0.036, 0x4a4a52)
		tri.call(Vector2(xa, ya), Vector2(xb, yb), Vector2(xa, yb), 0.036, 0x4a4a52)
	stroke.call(x0 + lw - sw, -lh / 2.0, x0 + lw, lh / 2.0)                          # J
	stroke.call(x0 + lw * 0.3, lh / 2.0 - sw, x0 + lw, lh / 2.0)
	stroke.call(x0, -lh / 2.0, x0 + lw, -lh / 2.0 + sw)
	stroke.call(x0, -lh / 2.0, x0 + sw, -lh / 2.0 + lh * 0.32)
	x0 += lw + gap
	stroke.call(x0, -lh / 2.0, x0 + sw, lh / 2.0)                                    # H
	stroke.call(x0 + lw - sw, -lh / 2.0, x0 + lw, lh / 2.0)
	stroke.call(x0, -sw / 2.0, x0 + lw, sw / 2.0)
	x0 += lw + gap
	stroke.call(x0, lh / 2.0 - sw, x0 + lw, lh / 2.0)                                # S
	stroke.call(x0, -sw / 2.0, x0 + sw, lh / 2.0)
	stroke.call(x0, -sw / 2.0, x0 + lw, sw / 2.0)
	stroke.call(x0 + lw - sw, -lh / 2.0, x0 + lw, sw / 2.0)
	stroke.call(x0, -lh / 2.0, x0 + lw, -lh / 2.0 + sw)
	st.index()
	var holder := Node3D.new()
	holder.transform = rl.transform
	add_child(holder)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _paint()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 900.0
	holder.add_child(mi)
	var c: Vector3 = holder.transform * (at.call(0.0, mid.y, 0.0) as Vector3)
	hanging = Vector2(c.x, c.z)
	hanging_wide = 2.0 * half
	hanging_tall = tall
