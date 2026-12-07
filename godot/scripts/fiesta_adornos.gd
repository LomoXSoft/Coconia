extends Node3D
## What Camuñas puts up for its Pecados y Danzantes, and leaves up all day (referencias/corpus/LEEME.md, from the
## user's photographs and the book of 1985; the user, 7 Dec 2026: «la bandera en la torre del reloj»):
##   - on the clock tower, the hanging: on its middle body, on the face that looks down the square, a cloth nearly
##     square and as wide as the tower -- blue with a white edge, two white diagonals from corner to corner, and in
##     its middle a sun of gold and orange rays round a white disc that says JHS, a little green under it;
##   - strings of little paper flags of every colour from front to front, in zigzag, across the square and the
##     first houses of the Calle Cristo, and a crown of flowers with its ribbons hanging from some of them;
##   - a carpet of herbs, dark green and brown, uneven, down the middle of the square's walk;
##   - bedspreads and embroidered shawls over the balconies and from the windows of the square's houses, and on one
##     of them a black hanging with a gold chalice.
## Not the arches of flowers: nobody has a picture of Camuñas' yet. Not the altar by the church.
##
## Nothing of it is over the foot of the clock tower where a game starts, nor over its door, and nothing hangs low
## enough to be walked into. It is all a few meshes painted vertex by vertex, drawn with one material.

const Parts = preload("res://scripts/parts.gd")

const PAPER := [0xe2382e, 0xf2c230, 0x2f7fd0, 0xf4f1e8, 0x3aa655, 0xe86aa6, 0x8a4fc0, 0xf08a2a]
const CLOTHS := [0xb5202a, 0xe9e2cf, 0x2f5fb0, 0xd9a520, 0x7a2f8a, 0x2e8b57, 0xe58aa8, 0xf4f1e8]
const HERBS := [0x2f5a2a, 0x3c6b2f, 0x55662c, 0x5a4a2a, 0x6b5a34, 0x254a22]
const HIGH := Vector2(5.0, 5.8)     # how high a string is tied, at the least and at the most
const EVERY := 4.2                  # from each string's end to the next, along the square
const FLAG := Vector2(0.24, 0.3)    # a little flag: across, down
const SEEN := 260.0                 # how far off it is drawn
const CRISTO := Vector2(7.4, 4.3)    # where the Calle Cristo leaves the square, in the square's frame (it runs on east from there)

var W
var pz
var strings := 0
var flags := 0
var crowns := 0
var cloths := 0
var chalice := Vector2.INF          # where the black hanging is, on the map
var hanging := Vector2.INF          # ...and the tower's
var hanging_wide := 0.0
var hanging_tall := 0.0
var carpet := 0.0                   # how long the carpet of herbs is
var over: Array = []                # [where (on the map), how high its lowest point is] of all that hangs over the ground (the self-test)
var _st: SurfaceTool
var _rng := RandomNumberGenerator.new()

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
	_carpet()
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
## there is. Returns [the spot on the front (on the map), how high a string is tied there] or [].
func _tie(a: float, side: float, c0: float, reach: float) -> Array:
	var c := 0.0
	while c < reach:
		var p: Vector2 = pz._m(a, c0 + side * c)
		var hit := _front_at(p)
		if not hit.is_empty():
			var casa = hit[0]
			var top: float = float(casa.base) + float(casa.top)
			var ground := MapData.height(p)
			var y := ground + clampf(top - ground - 0.2, HIGH.x, HIGH.y)
			var back: float = 0.35 if top - ground - 0.2 < HIGH.x else -0.05      # (a low house: tied over its roof)
			return [p - (casa.out as Vector2) * back, y]
		c += 0.2
	return []

# ---------------- the strings of paper flags ----------------

func _strings() -> void:
	# across the square, from the church's end to short of the tower; then across the first of the Calle Cristo
	var ends: Array = []
	var a := -45.0
	var k := 0
	while a < -5.5:
		ends.append(_tie(a, -1.0 if k % 2 == 0 else 1.0, 0.0, 16.0))
		a += EVERY
		k += 1
	_zigzag(ends, true)
	var mouth := CRISTO
	ends = []
	a = mouth.x + 6.0
	k = 0
	while a < mouth.x + 30.0:
		ends.append(_tie(a, -1.0 if k % 2 == 0 else 1.0, mouth.y, 10.0))
		a += EVERY
		k += 1
	_zigzag(ends, false)

func _zigzag(ends: Array, crowned: bool) -> void:
	for i in range(ends.size() - 1):
		if (ends[i] as Array).is_empty() or (ends[i + 1] as Array).is_empty():
			continue
		var p0: Vector2 = ends[i][0]
		var p1: Vector2 = ends[i + 1][0]
		var a := Vector3(p0.x, float(ends[i][1]), p0.y)
		var b := Vector3(p1.x, float(ends[i + 1][1]), p1.y)
		var long := p0.distance_to(p1)
		if long < 3.0 or long > 34.0:
			continue
		_string(a, b, long * 0.045, crowned and strings % 3 == 1)
		strings += 1

func _string(a: Vector3, b: Vector3, sag: float, crown: bool) -> void:
	var long := a.distance_to(b)
	var n := maxi(8, int(long / 0.34))
	var dir := (b - a).normalized()
	var low := INF
	var low_at := Vector2.ZERO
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
			if mid.y - FLAG.y < low:
				low = mid.y - FLAG.y
				low_at = Vector2(mid.x, mid.z)
		before = q
	if crown:
		var at := a.lerp(b, 0.5) - Vector3(0, sag, 0)
		low = minf(low, _crown(at))
		crowns += 1
	over.append([low_at, low - MapData.height(low_at)])
	over.append([Vector2(a.x, a.z), a.y - MapData.height(Vector2(a.x, a.z))])
	over.append([Vector2(b.x, b.z), b.y - MapData.height(Vector2(b.x, b.z))])

## a crown of flowers hung from a string by three cords, its ribbons hanging: returns how low it comes
func _crown(at: Vector3) -> float:
	var r := 0.42
	var y := at.y - 0.3
	for k in range(3):
		var a := k * TAU / 3.0
		_quad(at, at + Vector3(0.012, 0, 0), Vector3(at.x + sin(a) * r + 0.012, y, at.z + cos(a) * r), Vector3(at.x + sin(a) * r, y, at.z + cos(a) * r), 0x2a2622)
	for k in range(14):                                       # the flowers: a little cross of two leaves each, round the hoop
		var a := k * TAU / 14.0
		var c := Vector3(at.x + sin(a) * r, y, at.z + cos(a) * r)
		var hex: int = [0xe2382e, 0xf4f1e8, 0xf2c230, 0xe86aa6][k % 4]
		var s := 0.085
		_quad(c + Vector3(-s, 0, -s), c + Vector3(s, 0, -s), c + Vector3(s, 0, s), c + Vector3(-s, 0, s), hex)
		_quad(c + Vector3(-s, -s, 0), c + Vector3(s, -s, 0), c + Vector3(s, s, 0), c + Vector3(-s, s, 0), hex)
		_quad(c + Vector3(0, -s, -s), c + Vector3(0, -s, s), c + Vector3(0, s, s), c + Vector3(0, s, -s), 0x3aa655 if k % 2 == 0 else hex)
		if k % 2 == 0:                                        # ...and a ribbon down from every other one
			var tang := Vector3(cos(a), 0, -sin(a)) * 0.03
			_quad(c - tang, c + tang, c + tang - Vector3(0, 0.45, 0), c - tang - Vector3(0, 0.45, 0), PAPER[(k / 2) % PAPER.size()])
	return y - 0.45

# ---------------- what hangs from the balconies and the windows ----------------

func _cloths() -> void:
	var Short = load("res://scripts/casas_calles.gd")
	var hung: Array = []                                      # [where, along the front, out of it, top, wide, long, on a balcony, a, c]
	for casa in W.casas:
		if casa == null or not Short.HOUSES.has(String(casa.id)):
			continue
		var mid: Vector2 = (casa.o as Vector2) + (casa.u as Vector2) * float(casa.length) * 0.5
		var rel := mid - (pz.origin as Vector2)
		var a: float = rel.dot(pz.along)
		var c: float = rel.dot(pz.across)
		if a < -52.0 or a > 5.0 or absf(c) < 6.5 or absf(c) > 15.0 or (casa.out as Vector2).dot(pz.across) * signf(c) > -0.6:
			continue                                          # (only the fronts that look on to the square)
		var floors: Array = casa._unpack(Short.HOUSES[String(casa.id)]).get("floors", [])
		var n := floors.size()
		if n == 0:
			continue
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
				var at_rel := at - (pz.origin as Vector2)
				hung.append([at, casa.u, casa.out, top, wide, long, kind == "bal", at_rel.dot(pz.along), at_rel.dot(pz.across), i])
	# the black one with the chalice: one only, where the dance is seen from; a balcony's sooner than a window's, on the
	# north side sooner than on the south
	var black := -1
	var best := 1e9
	for k in range(hung.size()):
		var e: Array = hung[k]
		if int(e[9]) == 0 or float(e[7]) < -42.0 or float(e[7]) > -8.0:
			continue
		var score: float = absf(float(e[7]) + 25.0) + (0.0 if e[6] else 40.0) + (0.0 if float(e[8]) < 0.0 else 15.0)
		if score < best:
			best = score
			black = k
	for k in range(hung.size()):
		var e: Array = hung[k]
		if k == black:
			chalice = e[0]
		_cloth(e[0], e[1], e[2], e[3], e[4], e[5], k == black)
		cloths += 1
		if e[6]:
			over.append([e[0], float(e[3]) - float(e[5]) - MapData.height(e[0])])   # (the ones that stand out from the wall)

## A bedspread or a shawl hung flat on a front: its top edge at `top`, `wide` across and `long` down; a band of another
## colour near its foot, a diamond embroidered in its middle, a fringe. `black`: the black one, with its gold chalice.
func _cloth(at: Vector2, u: Vector2, out: Vector2, top: float, wide: float, long: float, black: bool) -> void:
	var ux := Vector3(u.x, 0, u.y)
	var oz := Vector3(out.x, 0, out.y)
	var o := Vector3(at.x, top, at.y)
	var hex: int = 0x18181c if black else CLOTHS[_rng.randi() % CLOTHS.size()]
	var trim: int = 0xd9a520 if black else CLOTHS[_rng.randi() % CLOTHS.size()]
	if trim == hex:
		trim = 0xf4f1e8 if hex != 0xf4f1e8 else 0xb5202a
	var h := wide / 2.0
	_quad(o - ux * h, o + ux * h, o + ux * h - Vector3(0, long, 0), o - ux * h - Vector3(0, long, 0), hex)
	var l1 := oz * 0.006
	_quad(o - ux * h + l1 - Vector3(0, long - 0.16, 0), o + ux * h + l1 - Vector3(0, long - 0.16, 0), o + ux * h + l1 - Vector3(0, long - 0.07, 0), o - ux * h + l1 - Vector3(0, long - 0.07, 0), trim)
	_quad(o - ux * h + l1 - Vector3(0, 0.04, 0), o + ux * h + l1 - Vector3(0, 0.04, 0), o + ux * h + l1 - Vector3(0, 0.09, 0), o - ux * h + l1 - Vector3(0, 0.09, 0), trim)
	var m := o + l1 - Vector3(0, long * 0.47, 0)
	if black:                                                 # the chalice: its cup, its stem with a knot, its foot; and the host over it
		var gold := 0xe0b030
		_quad(m + ux * -0.17 + Vector3(0, 0.16, 0), m + ux * 0.17 + Vector3(0, 0.16, 0), m + ux * 0.09 + Vector3(0, -0.02, 0), m + ux * -0.09 + Vector3(0, -0.02, 0), gold)
		_quad(m + ux * -0.025 + Vector3(0, -0.02, 0), m + ux * 0.025 + Vector3(0, -0.02, 0), m + ux * 0.025 + Vector3(0, -0.22, 0), m + ux * -0.025 + Vector3(0, -0.22, 0), gold)
		_quad(m + ux * -0.055 + Vector3(0, -0.09, 0), m + ux * 0.055 + Vector3(0, -0.09, 0), m + ux * 0.055 + Vector3(0, -0.14, 0), m + ux * -0.055 + Vector3(0, -0.14, 0), gold)
		_tri(m + ux * -0.15 + Vector3(0, -0.28, 0), m + ux * 0.15 + Vector3(0, -0.28, 0), m + Vector3(0, -0.2, 0), gold)
		for k in range(10):
			var a0 := k * TAU / 10.0
			var a1 := (k + 1) * TAU / 10.0
			var cc := m + Vector3(0, 0.27, 0) + oz * 0.002
			_tri(cc, cc + ux * cos(a0) * 0.085 + Vector3(0, sin(a0) * 0.085, 0), cc + ux * cos(a1) * 0.085 + Vector3(0, sin(a1) * 0.085, 0), 0xf4f1e8)
	else:
		var s := minf(h * 0.55, long * 0.26)
		_quad(m - ux * s, m + Vector3(0, s, 0), m + ux * s, m - Vector3(0, s, 0), trim)
		var l2 := oz * 0.006
		_quad(m + l2 - ux * s * 0.5, m + l2 + Vector3(0, s * 0.5, 0), m + l2 + ux * s * 0.5, m + l2 - Vector3(0, s * 0.5, 0), hex)
	var teeth := maxi(4, int(wide / 0.12))                    # its fringe
	for k in range(teeth):
		var x0 := -h + wide * k / teeth
		var x1 := -h + wide * (k + 1) / teeth
		_tri(o + ux * x0 - Vector3(0, long, 0), o + ux * x1 - Vector3(0, long, 0), o + ux * (x0 + x1) / 2.0 - Vector3(0, long + 0.07, 0), trim)

# ---------------- the carpet of herbs ----------------

## how high the square's floor is drawn at a spot: its slabs lie two lifts over the ground (plaza.gd LIFT)
func _floor(p: Vector2) -> float:
	return maxf(MapData.foot(p), MapData.height(p) + 0.03)

func _carpet() -> void:
	var a0 := -40.0
	var a1 := -6.5
	var step := 0.6
	var before: Array = []
	var a := a0
	while a <= a1 + 0.001:
		var half := 0.5 + _rng.randf() * 0.4
		if a - a0 < 1.0 or a1 - a < 1.0:
			half *= 0.5
		var mid := (_rng.randf() - 0.5) * 0.3
		var row: Array = []
		for k in range(5):
			var p: Vector2 = pz._m(a + (_rng.randf() - 0.5) * 0.2, mid + (k - 2) * half / 2.0)
			row.append(Vector3(p.x, _floor(p) + 0.03, p.y))
		if not before.is_empty():
			for k in range(4):
				_quad(before[k], row[k], row[k + 1], before[k + 1], HERBS[_rng.randi() % HERBS.size()])
		for k in range(2):                                    # (sprigs thrown about its edges)
			var p2: Vector2 = pz._m(a + _rng.randf() * step, mid + (1.0 if k == 0 else -1.0) * (half + 0.1 + _rng.randf() * 0.5))
			var q := Vector3(p2.x, _floor(p2) + 0.034, p2.y)
			var turn := _rng.randf() * TAU
			var e1 := Vector3(cos(turn), 0, sin(turn)) * 0.16
			var e2 := Vector3(-sin(turn), 0, cos(turn)) * 0.05
			_quad(q - e1, q + e2, q + e1, q - e2, HERBS[_rng.randi() % 3])
		before = row
		a += step
	carpet = a1 - a0

# ---------------- the hanging on the clock tower ----------------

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
	var rect := func(u0: float, v0: float, u1: float, v1: float, lift: float, hex: int) -> void:
		_quad(at.call(u0, v0, lift), at.call(u1, v0, lift), at.call(u1, v1, lift), at.call(u0, v1, lift), hex, st)
	var blue: int = rl.BLUE
	var white := 0xf4f1e8
	var edge := 0.13
	rect.call(-half, 0.0, half, tall, 0.0, white)
	rect.call(-half + edge, edge, half - edge, tall - edge, 0.005, blue)
	for s: float in [-1.0, 1.0]:                              # the diagonals, corner to corner
		var c0 := Vector2(s * (half - edge), edge)
		var c1 := Vector2(-s * (half - edge), tall - edge)
		var n := (c1 - c0).orthogonal().normalized() * 0.05
		_quad(at.call(c0.x + n.x, c0.y + n.y, 0.01), at.call(c0.x - n.x, c0.y - n.y, 0.01), at.call(c1.x - n.x, c1.y - n.y, 0.01), at.call(c1.x + n.x, c1.y + n.y, 0.01), white, st)
	var mid := Vector2(0.0, tall / 2.0)
	for k in range(5):                                        # the green under the disc: a few leaves fanned down
		var a := PI + (k - 2) * 0.32
		var tip := mid + Vector2(sin(a), cos(a)) * 0.98
		var side := Vector2(cos(a), -sin(a)) * 0.11
		var root := mid + Vector2(sin(a), cos(a)) * 0.3
		_tri(at.call(root.x - side.x, root.y - side.y, 0.014), at.call(root.x + side.x, root.y + side.y, 0.014), at.call(tip.x, tip.y, 0.014), 0x2f7d3a if k % 2 == 0 else 0x3f9a4a, st)
	for k in range(16):                                       # the sun: sixteen rays, long ones of gold and short ones of orange
		var a := k * TAU / 16.0
		var long := 1.08 if k % 2 == 0 else 0.76
		var tip := mid + Vector2(sin(a), cos(a)) * long
		var side := Vector2(cos(a), -sin(a)) * 0.15
		var root := mid + Vector2(sin(a), cos(a)) * 0.3
		_tri(at.call(root.x - side.x, root.y - side.y, 0.018), at.call(root.x + side.x, root.y + side.y, 0.018), at.call(tip.x, tip.y, 0.018), 0xf0b61e if k % 2 == 0 else 0xe2761b, st)
	for ring: Array in [[0.5, 0xe0a51a, 0.022], [0.44, white, 0.026]]:      # the disc, rimmed in gold
		for k in range(24):
			var a0 := k * TAU / 24.0
			var a1 := (k + 1) * TAU / 24.0
			var r: float = ring[0]
			_tri(at.call(mid.x, mid.y, ring[2]), at.call(mid.x + sin(a0) * r, mid.y + cos(a0) * r, ring[2]), at.call(mid.x + sin(a1) * r, mid.y + cos(a1) * r, ring[2]), ring[1], st)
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
	var l := Label3D.new()
	l.text = "JHS"
	l.font_size = 96
	l.pixel_size = 0.0036
	l.modulate = Parts.col(0x2c2118)
	l.outline_size = 0
	l.position = at.call(0.0, mid.y, 0.034)
	l.rotation.y = PI                                         # (it reads from outside the tower, whose own front is the door's)
	holder.add_child(l)
	var c: Vector3 = holder.transform * (at.call(0.0, mid.y, 0.0) as Vector3)
	hanging = Vector2(c.x, c.z)
	hanging_wide = 2.0 * half
	hanging_tall = tall
