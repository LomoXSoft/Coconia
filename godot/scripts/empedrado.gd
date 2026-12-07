extends RefCounted
## Streets paved in grey setts with red brick along the houses, all at one level: a town's old centre, where cars go at
## a walk between two rows of black bollards (the user, 7 Dec 2026: "toda la zona del reloj y la iglesia es peatonal
## empedrada"). Which streets: the ones the map marks `paved` 3 (the bake's PAVED_STREETS). In Camuñas, the Calle
## Imperial, as Street View of Nov 2024 has it from the Reloj to the Plaza de Pecados y Danzantes: setts where the asphalt would be, brick from there to the fronts, a
## bollard with a ball on top every three metres along each edge of the setts.
##
## The brick is as wide as the pavements' ribbon (MapData.PAVEMENT_OUT: nobody is sunk on it, map_data.gd
## _sunk_index) and covers the asphalt the world lays for every street; the setts are the lane cars keep to, four
## metres where the fronts leave room (MapData.paved_lane: the traffic, the strollers and the crossings ask
## fitted_hw, which gives it), and wider where the street ends at a crossing, which is paved across. No car is
## parked on such a street at random, the streets' own furniture keeps off it (world.sin_muebles) and the
## neighbours' cars keep out of it (traffic.gd quiet): whoever plays can still drive along it, between the bollards.
##
## And the streets of concrete (the user, 7 Dec 2026, of the ones round the church: "Es de hormigón, pero tiene un
## dibujo... la del dibujo es Tercia"; Street View, Dec 2013 and Nov 2024). The map's `paved` 5 is plain concrete, pale
## and grey where the asphalt would be (the Cuesta de la Iglesia, the Calle Salitrera), between pavements of red and
## cream tiles laid as a chessboard. `paved` 4 is the same concrete, painted (the Calle Tercia; the user, 7 Dec 2026,
## with a photograph taken down it: "El dibujo de la calle Tercia se parece más al de esta foto"): a strip of white
## down its middle, not quite two metres wide and worn, a straight line of pale blue along each edge of the strip
## and, outside each, a thin white line that wanders in and out as far as half a metre, with a faint wash of
## blue-green here and there under it. Its tiles are brown and cream and its kerbs are painted blue. Only the ground
## changes: they are as wide as the asphalt was, they keep their kerbs, cars drive and park on them and nothing new
## stands along them; no line is painted down their middle (world.gd _lane_marks).

const Tex = preload("res://scripts/texturas.gd")
const Parts = preload("res://scripts/parts.gd")

const GAP := 3.2          # from one bollard to the next
const OFF := 0.2          # how far outside the setts they stand
const BEHIND := 1.3       # the pavement there must be behind one, and whoever strolls must go 0.6 m behind it or more
const MOUTH := 1.5        # ...and how far it keeps from the roadway of every other street
const POST_H := 0.92
const SETTS_TINT := Color(0.98, 1.1, 1.45)        # (plaza.gd's: the photograph is of yellow stone, these are grey)
const BRICK_TINT := Color(1.25, 1.2, 1.2)
const CONCRETE_TINT := Color(0.71, 0.69, 0.65)    # (the photograph is nearly white: pale grey, well off the asphalt's)
const WASH_TINT := Color(0.76, 0.84, 0.81)        # the faint wash of blue-green under the lines that wander
const KERB := 0.16         # how wide the kerb painted blue is, seen from above
const KERB_BLUE := 0x2f58ad
# The paint of the Calle Tercia, measured on the user's photograph (the strip is 1.9 m there if the roadway is the map's):
const STRIP := 0.95        # half the width of the strip painted white
const WHITE := 0xf2f1ec
const BLUE := 0x86bdeb     # (paler than the kerbs': in the photograph it is sky blue beside the white)
const BLUE_W := 0.12       # how wide the blue line along each edge of the strip is
const ZIG_W := 0.08        # how wide the white line outside each blue one is
const ZIG_NEAR := 0.05     # how near the blue line it comes...
const ZIG_FAR := 0.42      # ...and how far from it it goes
const ZIG_RUN := Vector2(0.1, 0.6)        # how long it keeps to one distance, from and to...
const ZIG_JOG := Vector2(0.12, 0.3)       # ...and how long it takes to slant to the next
const ZIG_TURN := 0.12     # the least it moves in or out at each turn
const WASH_OUT := 0.16     # how far past the wandering line the wash shows
const WASH_RUN := 2.5      # the wash comes and goes in patches this long, two in five of them
const KEEP := 0.3          # how far from the kerb all the paint stays
const STEP := 0.5          # the strip is laid in pieces this long (and cut where it meets another street)
const BEND := 2.0          # how far from a bend of the street its lines begin to turn with it

## is this road one of them?
static func is_paved(r: Dictionary) -> bool:
	return int(r["k"]) == 0 and int(r.get("paved", 0)) == 3

## ...or a street of concrete? (`paved` 4: with the strip of panels; 5: plain)
static func is_concrete(r: Dictionary) -> bool:
	var kind := int(r.get("paved", 0))
	return int(r["k"]) == 0 and (kind == 4 or kind == 5)

## half the width of the setts at node `i` of road `r`: the lane cars keep to (MapData.paved_lane), as narrow as the
## narrower of the two stretches that meet there (MapData.fitted_hw's, which the strollers' way is measured from)
static func _half(r: Dictionary, i: int) -> float:
	var p: PackedInt32Array = r["p"]
	var room := float(MapData.clr[p[i]])
	for k: int in [i - 1, i + 1]:
		if k >= 0 and k < p.size():
			room = minf(room, float(MapData.clr[p[k]]))
	return MapData.paved_lane(room)

## half the width of the setts beside the spot `q` of the stretch `s` of such a street
static func half_at(s, q: Vector2) -> float:
	var p: PackedInt32Array = s.road["p"]
	var i := p.find(s.na)
	var j := p.find(s.nb)
	if i < 0 or j < 0:
		return MapData.fitted_hw(s)
	var d: Vector2 = s.b - s.a
	return lerpf(_half(s.road, i), _half(s.road, j), clampf((q - (s.a as Vector2)).dot(d) / maxf(d.length_squared(), 0.0001), 0.0, 1.0))

## Lays them all. What it did, for the self-test: {"streets", "metres", "bollards": where each stands, "concrete":
## {"streets", "metres", "strip": metres of the strip painted down a street, "pieces": in how many pieces (it is cut
## where another street meets it), "turns": how many times the lines beside it move in or out, "kerb": metres of kerb
## painted blue} of the ones of concrete}
static func add(world) -> Dictionary:
	var out := {"streets": 0, "metres": 0.0, "bollards": PackedVector2Array(), "concrete": _concrete(world)}
	var paved: Array = []
	for r in MapData.roads:
		if is_paved(r):
			paved.append(r)
	if paved.is_empty():
		return out
	out["streets"] = paved.size()
	var bv := PackedVector3Array()
	var bi := PackedInt32Array()
	var sv := PackedVector3Array()
	var si := PackedInt32Array()
	for r: Dictionary in paved:
		var p: PackedInt32Array = r["p"]
		var wide: float = (float(r["w"]) + MapData.PAVEMENT_OUT) / 2.0
		var brick := PackedFloat32Array()
		var setts := PackedFloat32Array()
		var discs := PackedFloat32Array()
		for i in range(p.size()):
			brick.append(wide)
			setts.append(_half(r, i))
			discs.append(setts[i])
		for e: int in [0, p.size() - 1]:           # (a crossing at its end: setts right across it, as far as the corners)
			if MapData.degree(p[e]) >= 3:
				discs[e] = clampf(float(MapData.clr[p[e]]), setts[e], setts[e] + 2.5)
		_strip(bv, bi, p, brick, brick, false)
		_strip(sv, si, p, setts, discs, true)
		for i in range(p.size() - 1):
			out["metres"] = float(out["metres"]) + (MapData.nodes[p[i]] as Vector2).distance_to(MapData.nodes[p[i + 1]])
	var brick_m := Tex.mat("red_brick_03", BRICK_TINT, true, 0.0)
	world._flat(bv, bi, 0xffffff, world.ROAD_Y + 0.185, null, "", 2.0, brick_m)
	brick_m.albedo_color = BRICK_TINT              # (_flat paints a material it is given in the sheet's colour)
	var setts_m := Tex.mat("square_cobblestone", SETTS_TINT, true, 0.0)
	world._flat(sv, si, 0xffffff, world.ROAD_Y + 0.19, null, "", 2.0, setts_m)
	setts_m.albedo_color = SETTS_TINT
	out["bollards"] = _bollards(world, paved)
	for s in MapData.segs:                         # nothing of the streets' own on it, nor a car parked at random
		if not is_paved(s.road):
			continue
		var wide: float = s.hw + MapData.PAVEMENT_OUT / 2.0
		var n := maxi(1, int(ceil(s.a.distance_to(s.b) / 5.0)))
		for k in range(n + 1):
			var c: Vector2 = s.a.lerp(s.b, float(k) / n)
			world.sin_muebles.append(Rect2(c - Vector2(wide, wide), Vector2(wide, wide) * 2.0))
	return out

## The streets of concrete: the tiles over the pavements' ribbon, the concrete over the asphalt, fitted between the
## fronts node by node as the asphalt is (world.gd _ribbon), and the paint of the ones that have it.
static func _concrete(world) -> Dictionary:
	var out := {"streets": 0, "metres": 0.0, "strip": 0.0, "pieces": 0, "turns": 0, "kerb": 0.0}
	var cv := PackedVector3Array()
	var ci := PackedInt32Array()
	var bv := PackedVector3Array()          # the tiles of the pavements: brown and cream beside the painted concrete...
	var bi := PackedInt32Array()
	var rv := PackedVector3Array()          # ...red and cream beside plain concrete
	var ri := PackedInt32Array()
	var kv := PackedVector3Array()          # the kerbs painted blue
	var ki := PackedInt32Array()
	var wv := PackedVector3Array()          # the paint down the middle (_painted): the strip of white...
	var wi := PackedInt32Array()
	var lv := PackedVector3Array()          # ...the blue lines along it...
	var li := PackedInt32Array()
	var zv := PackedVector3Array()          # ...the white lines that wander...
	var zi := PackedInt32Array()
	var gv := PackedVector3Array()          # ...and the wash under them
	var gi := PackedInt32Array()
	for r: Dictionary in MapData.roads:
		if not is_concrete(r):
			continue
		var kind := int(r["paved"])
		var p: PackedInt32Array = r["p"]
		var walk := PackedFloat32Array()
		var lane := PackedFloat32Array()
		for i in range(p.size()):
			walk.append((float(r["w"]) + MapData.PAVEMENT_OUT) / 2.0)
			lane.append(minf(float(r["w"]) / 2.0, maxf(1.8, float(MapData.clr[p[i]]) - 0.5)))
		if kind == 4:
			_strip(bv, bi, p, walk, walk, false)
		else:
			_strip(rv, ri, p, walk, walk, false)
		_strip(cv, ci, p, lane, lane, true)
		out["streets"] = int(out["streets"]) + 1
		if kind == 4:
			_painted(r, lane, out, wv, wi, lv, li, zv, zi, gv, gi)
		for i in range(p.size() - 1):
			var a: Vector2 = MapData.nodes[p[i]]
			var d: Vector2 = (MapData.nodes[p[i + 1]] as Vector2) - a
			var length := d.length()
			out["metres"] = float(out["metres"]) + length
			if kind != 4 or length < 0.5:
				continue
			var u := d / length
			var n := Vector2(-u.y, u.x)
			var others: Array = []                       # its kerbs, painted blue: metre by metre along both edges, but not across the mouth of another street
			for o in MapData.segs:
				if int(o.road["k"]) == 0 and not is_same(o.road, r) and Rect2(o.a, Vector2.ZERO).expand(o.b).grow(o.hw + 3.0).intersects(Rect2(a, Vector2.ZERO).expand(a + d).grow(float(r["w"]))):
					others.append(o)
			var pieces := maxi(1, int(ceil(length)))
			for k in range(pieces):
				var edge := lerpf(lane[i], lane[i + 1], (float(k) + 0.5) / pieces)
				for side: float in [-1.0, 1.0]:
					var mid: Vector2 = a + u * (length * (float(k) + 0.5) / pieces) + n * side * edge
					var clear := true
					for o in others:
						if Geometry2D.get_closest_point_to_segment(mid, o.a, o.b).distance_to(mid) < MapData.fitted_hw(o) + 0.5:
							clear = false
							break
					if clear:
						var e0 := lerpf(lane[i], lane[i + 1], float(k) / pieces)
						var e1 := lerpf(lane[i], lane[i + 1], float(k + 1) / pieces)
						_quad(kv, ki, a + u * (length * k / pieces) + n * side * e0, u * (length / pieces) + n * side * (e1 - e0), n * side * KERB)
						out["kerb"] = float(out["kerb"]) + length / pieces
	if ci.is_empty():
		return out
	world._flat(bv, bi, 0xffffff, world.ROAD_Y + 0.128, null, "damero_m", 0.9)       # (a little over the other tiles, where two such streets meet)
	world._flat(rv, ri, 0xffffff, world.ROAD_Y + 0.125, null, "damero_r", 0.9)
	var concrete_m := Tex.mat("granular_concrete", CONCRETE_TINT, true, 0.0)
	world._flat(cv, ci, 0xffffff, world.ROAD_Y + 0.185, null, "", 2.0, concrete_m)
	concrete_m.albedo_color = CONCRETE_TINT           # (_flat paints a material it is given in the sheet's colour)
	var wash_m := Tex.mat("granular_concrete", WASH_TINT, true, 0.0)
	world._flat(gv, gi, 0xffffff, world.ROAD_Y + 0.188, null, "", 2.0, wash_m)
	wash_m.albedo_color = WASH_TINT
	world._flat(wv, wi, WHITE, world.ROAD_Y + 0.19, null, "pintura", 3.0)
	world._flat(lv, li, BLUE, world.ROAD_Y + 0.19)
	world._flat(zv, zi, WHITE, world.ROAD_Y + 0.195)
	world._flat(kv, ki, KERB_BLUE, world.ROAD_Y + 0.192)
	return out

## The paint of a street of concrete that has it, along the whole of it and turning with its bends: the strip of white
## down its middle, a blue line along each edge of the strip and, outside each, a white line that wanders in and out
## with a wash of blue-green under it in patches. None of it on the roadway of another street, nor near the kerb.
## Always the same: the wandering comes from the street's own name.
static func _painted(r: Dictionary, lane: PackedFloat32Array, out: Dictionary, wv: PackedVector3Array, wi: PackedInt32Array, lv: PackedVector3Array, li: PackedInt32Array, zv: PackedVector3Array, zi: PackedInt32Array, gv: PackedVector3Array, gi: PackedInt32Array) -> void:
	var p: PackedInt32Array = r["p"]
	var cum := PackedFloat32Array([0.0])
	var narrow := lane[0]
	var box := Rect2(MapData.nodes[p[0]], Vector2.ZERO)
	for i in range(1, p.size()):
		cum.append(cum[i - 1] + (MapData.nodes[p[i]] as Vector2).distance_to(MapData.nodes[p[i - 1]]))
		narrow = minf(narrow, lane[i])
		box = box.expand(MapData.nodes[p[i]])
	var total := cum[cum.size() - 1]
	var half := minf(STRIP, narrow - KEEP - BLUE_W - ZIG_W - ZIG_NEAR - ZIG_TURN)
	if half < 0.5 or total < 2.0:
		return
	var others: Array = []
	for o in MapData.segs:
		if int(o.road["k"]) == 0 and not is_same(o.road, r) and Rect2(o.a, Vector2.ZERO).expand(o.b).grow(o.hw + 3.0).intersects(box.grow(float(r["w"]))):
			others.append(o)
	var count := maxi(1, int(ceil(total / STEP)))
	var first := -1                               # piece by piece: where a run of them clear of every other street begins
	for k in range(count + 1):
		var clear := false
		if k < count:
			var c := _spot(p, cum, total * (float(k) + 0.5) / count, 0.0)
			clear = true
			for o in others:
				if Geometry2D.get_closest_point_to_segment(c, o.a, o.b).distance_to(c) < MapData.fitted_hw(o) + 0.3:
					clear = false
					break
		if clear and first < 0:
			first = k
		elif not clear and first >= 0:
			var s0 := total * first / count
			var s1 := total * k / count
			for j in range(first, k):
				var sa := total * j / count
				var sb := total * (j + 1) / count
				_four(wv, wi, _spot(p, cum, sa, -half), _spot(p, cum, sb, -half), _spot(p, cum, sb, half), _spot(p, cum, sa, half))
				for side: float in [-1.0, 1.0]:
					_four(lv, li, _spot(p, cum, sa, side * half), _spot(p, cum, sb, side * half), _spot(p, cum, sb, side * (half + BLUE_W)), _spot(p, cum, sa, side * (half + BLUE_W)))
			for side: float in [-1.0, 1.0]:
				out["turns"] = int(out["turns"]) + _wander(r, p, cum, lane, half, side, s0, s1, zv, zi, gv, gi)
			out["strip"] = float(out["strip"]) + s1 - s0
			out["pieces"] = int(out["pieces"]) + 1
			first = -1

## ...the line that wanders along one side of the strip, from `s0` to `s1` metres along the street, and its wash.
## How many times it turned.
static func _wander(r: Dictionary, p: PackedInt32Array, cum: PackedFloat32Array, lane: PackedFloat32Array, half: float, side: float, s0: float, s1: float, zv: PackedVector3Array, zi: PackedInt32Array, gv: PackedVector3Array, gi: PackedInt32Array) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([str(r.get("n", "")), int(side), int(round(s0 * 10.0))])
	var at: Array = []                           # [metres along, how far from the blue line] at each of its corners
	var s := s0
	var off := rng.randf_range(ZIG_NEAR, ZIG_FAR)
	var turns := 0
	at.append([s, off])
	while s < s1 - 0.01:
		s = minf(s1, s + rng.randf_range(ZIG_RUN.x, ZIG_RUN.y))
		at.append([s, off])
		if s >= s1 - 0.01:
			break
		var nxt := rng.randf_range(ZIG_NEAR, ZIG_FAR)
		if absf(nxt - off) < ZIG_TURN:
			nxt = off + ZIG_TURN * 1.5 if off < (ZIG_NEAR + ZIG_FAR) / 2.0 else off - ZIG_TURN * 1.5
		s = minf(s1, s + rng.randf_range(ZIG_JOG.x, ZIG_JOG.y))
		off = nxt
		at.append([s, off])
		turns += 1
	var inner := side * (half + BLUE_W)
	var pts := PackedVector2Array()
	for c: Array in at:
		var i := 0
		while i + 2 < p.size() and cum[i + 1] <= float(c[0]):
			i += 1
		var room := lerpf(lane[i], lane[i + 1], clampf((float(c[0]) - cum[i]) / maxf(cum[i + 1] - cum[i], 0.01), 0.0, 1.0)) - KEEP - half - BLUE_W - ZIG_W
		c[1] = minf(float(c[1]), room)
		pts.append(_spot(p, cum, c[0], inner + side * (float(c[1]) + ZIG_W / 2.0)))
	_line(zv, zi, pts, ZIG_W)
	for k in range(at.size() - 1):
		if hash([str(r.get("n", "")), int(side), int(floor(float(at[k][0]) / WASH_RUN))]) % 5 >= 2:
			continue
		_four(gv, gi, _spot(p, cum, at[k][0], inner), _spot(p, cum, at[k + 1][0], inner),
			_spot(p, cum, at[k + 1][0], inner + side * (float(at[k + 1][1]) + WASH_OUT)), _spot(p, cum, at[k][0], inner + side * (float(at[k][1]) + WASH_OUT)))
	return turns

## the spot `s` metres along the nodes `p` (cum: how far along each is) and `lat` to its left; near a bend what runs
## beside the street turns with it, not across it
static func _spot(p: PackedInt32Array, cum: PackedFloat32Array, s: float, lat: float) -> Vector2:
	var i := 0
	while i + 2 < p.size() and cum[i + 1] <= s:
		i += 1
	var a: Vector2 = MapData.nodes[p[i]]
	var u := ((MapData.nodes[p[i + 1]] as Vector2) - a).normalized()
	var n := Vector2(-u.y, u.x)
	for e: int in [i, i + 1]:
		var near := 1.0 - absf(s - cum[e]) / BEND
		if near <= 0.0 or e == 0 or e + 1 == p.size():
			continue
		var t := (((MapData.nodes[p[e]] as Vector2) - (MapData.nodes[p[e - 1]] as Vector2)).normalized() + ((MapData.nodes[p[e + 1]] as Vector2) - (MapData.nodes[p[e]] as Vector2)).normalized()).normalized()
		n = n.lerp(Vector2(-t.y, t.x) / maxf(0.5, t.dot(u)), near)
	return a + u * (s - cum[i]) + n * lat

## a flat piece with these four corners, in order round it
static func _four(v: PackedVector3Array, idx: PackedInt32Array, a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> void:
	var q := v.size()
	for corner: Vector2 in [a, b, c, d]:
		v.append(Vector3(corner.x, 0, corner.y))
	for k in [0, 1, 2, 0, 2, 3]:
		idx.append(q + k)

## a painted line `width` wide through `pts`, as wide at its corners as along its runs
static func _line(v: PackedVector3Array, idx: PackedInt32Array, pts: PackedVector2Array, width: float) -> void:
	if pts.size() < 2:
		return
	var q := v.size()
	for i in range(pts.size()):
		var d0: Vector2 = (pts[i] - pts[i - 1]).normalized() if i > 0 else Vector2.ZERO
		var d1: Vector2 = (pts[i + 1] - pts[i]).normalized() if i + 1 < pts.size() else Vector2.ZERO
		if d0 == Vector2.ZERO:
			d0 = d1
		if d1 == Vector2.ZERO:
			d1 = d0
		var t := (d0 + d1).normalized()
		if t == Vector2.ZERO:
			t = d0
		var m := Vector2(-t.y, t.x) * (width / 2.0 / maxf(0.5, t.dot(d0)))
		v.append(Vector3(pts[i].x + m.x, 0, pts[i].y + m.y))
		v.append(Vector3(pts[i].x - m.x, 0, pts[i].y - m.y))
	for i in range(pts.size() - 1):
		for k in [0, 1, 3, 0, 3, 2]:
			idx.append(q + i * 2 + k)

## a flat four-sided piece: from `o`, `along` one way and `across` the other
static func _quad(v: PackedVector3Array, idx: PackedInt32Array, o: Vector2, along: Vector2, across: Vector2) -> void:
	var q := v.size()
	for c: Vector2 in [o, o + along, o + along + across, o + across]:
		v.append(Vector3(c.x, 0, c.y))
	for k in [0, 1, 2, 0, 2, 3]:
		idx.append(q + k)

## a strip along the nodes `p`, half[i] wide to each side of node i, with a round patch disc[i] wide at every node so
## that the bends close up (ends: false leaves the first and the last node without one: cut square there)
static func _strip(v: PackedVector3Array, idx: PackedInt32Array, p: PackedInt32Array, half: PackedFloat32Array, disc: PackedFloat32Array, ends: bool) -> void:
	for i in range(p.size()):
		var a: Vector2 = MapData.nodes[p[i]]
		if ends or (i > 0 and i + 1 < p.size()):
			var b0 := v.size()
			v.append(Vector3(a.x, 0, a.y))
			for k in range(16):
				var ang := k * TAU / 16.0
				v.append(Vector3(a.x + cos(ang) * disc[i], 0, a.y + sin(ang) * disc[i]))
			for k in range(16):
				idx.append(b0); idx.append(b0 + 1 + k); idx.append(b0 + 1 + (k + 1) % 16)
		if i + 1 == p.size():
			break
		var b: Vector2 = MapData.nodes[p[i + 1]]
		var d := b - a
		if d.length() < 0.01:
			continue
		var n := Vector2(-d.y, d.x).normalized()
		var q := v.size()
		v.append(Vector3(a.x + n.x * half[i], 0, a.y + n.y * half[i])); v.append(Vector3(a.x - n.x * half[i], 0, a.y - n.y * half[i]))
		v.append(Vector3(b.x - n.x * half[i + 1], 0, b.y - n.y * half[i + 1])); v.append(Vector3(b.x + n.x * half[i + 1], 0, b.y + n.y * half[i + 1]))
		for o in [0, 1, 2, 0, 2, 3]:
			idx.append(q + o)

## The bollards: along both edges of the setts, where there is pavement behind them and no other street's roadway.
## Drawn in two sheets of copies (the post, the ball); each a post of the world's own body.
static func _bollards(world, paved: Array) -> PackedVector2Array:
	var spots := PackedVector2Array()
	var clock := Vector2.INF        # (the clock's tower opens on such a street: none against its door, where a new game begins)
	var clock_keep := 0.0
	if MapData.reloj.has("x"):
		clock = Vector2(float(MapData.reloj["x"]), float(MapData.reloj["z"]))
		clock_keep = float(MapData.reloj.get("side", 4.4)) / 2.0 + 4.6
	for r: Dictionary in paved:
		var p: PackedInt32Array = r["p"]
		for i in range(p.size() - 1):
			var s = MapData.seg_between(p[i], p[i + 1])
			if s == null:
				continue
			var a: Vector2 = MapData.nodes[p[i]]
			var d: Vector2 = (MapData.nodes[p[i + 1]] as Vector2) - a
			var length := d.length()
			if length < 0.5:
				continue
			var u := d / length
			var n := Vector2(-u.y, u.x)
			var h0 := _half(r, i)
			var h1 := _half(r, i + 1)
			var others: Array = []
			for o in MapData.segs:
				if o != s and int(o.road["k"]) == 0 and Rect2(o.a, Vector2.ZERO).expand(o.b).grow(o.hw + 3.0).intersects(Rect2(s.a, Vector2.ZERO).expand(s.b).grow(s.hw + 3.0)):
					others.append(o)
			var room: float = minf(float(MapData.clr[s.na]), float(MapData.clr[s.nb]))
			var stroll: float = clampf(MapData.fitted_hw(s) + 0.9, 0.9, maxf(0.9, room - 0.55))      # where whoever strolls along this stretch goes (game.gd, perros.gd)
			var count := maxi(1, int(round(length / GAP)))
			for k in range(count):
				var t := (float(k) + 0.5) / count
				for side: float in [-1.0, 1.0]:
					var at: Vector2 = a + d * t + n * side * (lerpf(h0, h1, t) + OFF)
					if MapData.room_at(at) < BEHIND or at.distance_to(clock) < clock_keep or stroll < lerpf(h0, h1, t) + OFF + 0.6:
						continue
					var free := true
					for o in others:
						var keep: float = MapData.fitted_hw(o) + (OFF - 0.05 if is_paved(o.road) else MOUTH)
						if Geometry2D.get_closest_point_to_segment(at, o.a, o.b).distance_to(at) < keep:
							free = false
							break
					for q in spots:
						if free and q.distance_to(at) < 1.2:
							free = false
					if free:
						spots.append(at)
	if spots.is_empty():
		return spots
	var post := CylinderMesh.new()
	post.top_radius = 0.06
	post.bottom_radius = 0.075
	post.height = POST_H
	post.radial_segments = 8
	post.rings = 1
	var ball := SphereMesh.new()
	ball.radius = 0.095
	ball.height = 0.19
	ball.radial_segments = 8
	ball.rings = 4
	var shape := CylinderShape3D.new()
	shape.radius = 0.1
	shape.height = POST_H + 0.15
	var iron := Parts.mat(0x1f2023)
	for part: Array in [[post, POST_H / 2.0], [ball, POST_H + 0.06]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = part[0]
		mm.instance_count = spots.size()
		for k in range(spots.size()):
			mm.set_instance_transform(k, Transform3D(Basis.IDENTITY, Vector3(spots[k].x, MapData.height(spots[k]) + float(part[1]), spots[k].y)))
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = iron
		if part[0] == ball:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		world.add_child(mi)
	for q in spots:
		world._shape(shape, Vector3(q.x, MapData.height(q) + (POST_H + 0.15) / 2.0, q.y))
	return spots
