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
## cream tiles laid as a chessboard. `paved` 4 is the same concrete with a strip down its middle, two and a half
## metres wide, ruled into panels of a metre and a half by a metre and a quarter, some of them tinted red ochre (the
## Calle Tercia), its tiles are brown and cream and its kerbs are painted blue. Only the ground changes: they are as wide as the asphalt was,
## they keep their kerbs, cars drive and park on them and nothing new stands along them; no line is painted down
## their middle (world.gd _lane_marks).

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
const OCHRE_TINT := Color(0.66, 0.43, 0.36)
const STRIP := 1.25        # half the width of the strip of panels
const PANEL := 1.5         # how long each of its panels is
const LINE := 0.07         # how wide the pale lines that rule it are
const KERB := 0.16         # how wide its kerb is, seen from above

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
## {"streets", "metres", "panels": how many of the strip's are tinted, "kerb": metres of kerb painted blue} of the
## ones of concrete}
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
## fronts node by node as the asphalt is (world.gd _ribbon), and the strip of panels of the ones that have it.
static func _concrete(world) -> Dictionary:
	var out := {"streets": 0, "metres": 0.0, "panels": 0, "kerb": 0.0}
	var cv := PackedVector3Array()
	var ci := PackedInt32Array()
	var bv := PackedVector3Array()          # the tiles of the pavements: brown and cream beside the strip of panels...
	var bi := PackedInt32Array()
	var rv := PackedVector3Array()          # ...red and cream beside plain concrete
	var ri := PackedInt32Array()
	var lv := PackedVector3Array()
	var li := PackedInt32Array()
	var ov := PackedVector3Array()
	var oi := PackedInt32Array()
	var kv := PackedVector3Array()          # the kerbs painted blue
	var ki := PackedInt32Array()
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
			var half := minf(STRIP, minf(lane[i], lane[i + 1]) - 0.5)
			if half < 0.6:
				continue
			var count := maxi(1, int(round(length / PANEL)))
			var step := length / count
			for k in range(count):                       # the strip, panel by panel: none on the roadway of another street
				var from: Vector2 = a + u * (step * k)
				var centre: Vector2 = from + u * (step / 2.0)
				var crossed := false
				for o in others:
					if Geometry2D.get_closest_point_to_segment(centre, o.a, o.b).distance_to(centre) < MapData.fitted_hw(o) + 0.3:
						crossed = true
						break
				if crossed:
					continue
				for off: float in [-half, 0.0, half]:      # its two edges and the line down its middle...
					_quad(lv, li, from + n * off, u * step, n * LINE)
				for along: float in [0.0, step]:           # ...and the lines across, at both its ends
					_quad(lv, li, from + u * along - n * half, n * (half * 2.0 + LINE), u * LINE)
				for side: float in [-1.0, 0.0]:               # (its two panels: one in four is tinted)
					if hash(Vector3i(p[i], k, int(side))) % 4 != 0:
						continue
					_quad(ov, oi, from + n * (side * half + LINE) + u * LINE, n * (half - LINE), u * (step - LINE))
					out["panels"] = int(out["panels"]) + 1
	if ci.is_empty():
		return out
	world._flat(bv, bi, 0xffffff, world.ROAD_Y + 0.128, null, "damero_m", 0.9)       # (a little over the other tiles, where two such streets meet)
	world._flat(rv, ri, 0xffffff, world.ROAD_Y + 0.125, null, "damero_r", 0.9)
	var concrete_m := Tex.mat("granular_concrete", CONCRETE_TINT, true, 0.0)
	world._flat(cv, ci, 0xffffff, world.ROAD_Y + 0.185, null, "", 2.0, concrete_m)
	concrete_m.albedo_color = CONCRETE_TINT           # (_flat paints a material it is given in the sheet's colour)
	var ochre_m := Tex.mat("granular_concrete", OCHRE_TINT, true, 0.0)
	world._flat(ov, oi, 0xffffff, world.ROAD_Y + 0.19, null, "", 2.0, ochre_m)
	ochre_m.albedo_color = OCHRE_TINT
	world._flat(lv, li, 0xc6c0b2, world.ROAD_Y + 0.195)
	world._flat(kv, ki, 0x2f58ad, world.ROAD_Y + 0.192)
	return out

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
