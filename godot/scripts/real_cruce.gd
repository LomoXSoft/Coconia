extends "res://scripts/obra.gd"
## The crossing of the pedestrian Calle Real with the Calle del Salvador (the user, 30 November 2026: "Si, primero
## cruce"; the twelfth element of that stretch, between the bank's corner, real_esquina.gd, and the white corner,
## real_parroquia.gd). A photosphere of February 2020 taken in the middle of the crossing:
##   - the four streets that meet here are grey setts down the middle and reddish brick along the houses, all at one
##     level; a row of pale granite setts runs between the two, and at each of the four corners it CURVES round, so
##     the brick of every corner is rounded (a wide sweep at the north-east one, tighter at the others);
##   - a round manhole in the middle of the setts, ringed by setts laid round it; a drain grate in the setts of the
##     Salvador's east arm; iron covers in the brick of the north-west corner (a big one and a small one on either
##     street) and of the north-east one (two big, one small); a grate and a small cover at the south-east kerb;
##   - a litter bin and a tall dark post at the kerb of the Salvador's north pavement, before the parish house; a
##     litter bin on the east pavement of the Calle Real, south of the corner past the sweet shop's window.
## In the game the streets' own floor (empedrado.gd) is brick from wall to wall and setts in the middle as wide as the
## map's clearance allows, which at a crossing is nearly the whole street: the setts reached the houses' corners,
## square. This lays brick OVER those setts, 1.3 cm above them, wherever the real street has pavement: the four
## rounded corners and, out along each street, a strip from the houses to a lane of setts 2.8 m wide, as far as the
## street's own setts are no wider than that (the Calle Real to its next node north, the Salvador west to the bank's
## end, the Calle Real south to its first bend). The Salvador's east arm is wide all its length, so there the lane
## only opens from 3.2 m at the crossing to the street's own width 13 m on. Each strip ends by sinking, over its last
## metre, to just over the street's own brick (the same brick by the same metres of the map: no seam).
## The pale rows are laid only round the corners, as at the street's mouth on the Teniente Infante (real_entrada.gd).
## Everything is read from the map when it is built: the node, the four streets, how wide their setts are, the houses.
## Nothing here is solid and nothing casts a shadow: it is floor. The bins and the post are the town's own street
## furniture (world.extra_props: props.gd), which a car knocks down. No saffron is hidden here.
## APPROVED by the user on 30 November 2026 ("Visto bueno"), as shown: with its strips of pavement along the streets.
## The strips run on to the ends of the pedestrian streets (the user, 2 December 2026: «Alarga las tiras de acera
## hasta donde salga en las fotos de maps»): Street View of November 2024 and March 2013 has the same narrow lane of
## grey setts between the two pavements of brick all the way -- the Calle Real north to its crossroads with Colón and
## La Palma, south to the mouth on the Teniente Infante (where real_entrada.gd's floor takes over), the Salvador west
## to where the street goes on as asphalt, east past the mouth of the Calle de Cervantes to the end of the paving. So
## the lane is MINE wide from the crossing to the ends (the east arm narrows from MOUTH to it over its first SHORT
## metres), the strips stop where the asphalt of a street cars drive begins (world.gd lays it at the ground, under
## this), and each one sinks at its far end as before.

const Entrada = preload("res://scripts/real_entrada.gd")

const AT := Vector2(-81.0, -1.7)          # the crossing's node on the map
const NAMES: Array = ["N", "E", "S", "W"]
const MINE := 1.4                         # half the lane of setts this leaves (the least the streets' own floor ever lays)
const MOUTH := 1.6                        # ...and at the crossing, on a street whose own setts never come down to that
const REACH := 40.0                       # how far out a street is followed for the node where its own setts come down to MINE
const SHORT := 13.0                       # how far out a street that has none narrows its lane from MOUTH to MINE
const EDGE := 0.3                         # a side street's asphalt shows from this far past the line of our houses on its side (its mouth's node's clearance)
const SHY := 0.5                         # how far short of the floor of the Calle Real's mouth (real_entrada.gd) its strips end, so that they sink under that floor's ramp
const CAP := 1.0                          # over this far past its end a strip sinks from TOP to LOW
const BEND := 1.2                         # ...which begins this much further on at most, where the street bends at that end (the two are cut along the bend)
const FAR := 5.3                          # how far to each side of a street's middle its strips reach where no house stops them: 5 cm short of the edge of the street's own brick (empedrado.gd: 5.35), so that no edge of this shows in the middle of a pavement
const TUCK := 0.05                        # how far under the houses' walls the brick goes
const TOP := 0.008                        # the brick and the pale rows, over the ground (the street's own setts are 0.5 cm under it, its brick 1.5)
const LOW := -0.01
const STEP := 0.013                       # each layer over the one under it (iron on the brick 1, its panels and slots 2)
const ROW := 0.14                         # a row of pale setts
const RADII := {"NE": 2.4, "ES": 1.5, "SW": 1.5, "WN": 1.5}     # how round each corner is (its kerb's radius)
const PALE := 0xb9b5ab
const IRON_HEX := 0x3a3a3f
const PANEL := 0x47474c
const HOLE := 0x141416
const SETT_A := 0x62605d
const SETT_B := 0x6e6c69

var arms: Array = []                      # the four streets from the crossing outwards, north first and round by the east: {name, pts, half, main, long, clean, own}
var corners: Array = []                   # NE, ES, SW, WN: {name, meet, da, db, ta, tb, centre, r, arc, la, lb}
var lane := PackedVector2Array()          # the setts this leaves showing, on the map
var bricks: Array = []                    # every piece of brick it lays, on the map (its sinking ends apart, in `ends`)
var ends: Array = []
var rows := 0                             # curved rows of pale setts
var covers: Array = []                    # where its iron covers lie in the brick, on the map
var grates: Array = []                    # ...its drain grates
var manhole := Vector2.ZERO
var furniture: Array = []                 # [kind, where] of what stands on it
var rooms: Array = []                     # at each corner, the least room between its pale row and a wall
var slack := 99.0                         # the least by which its lane is narrower than the street's own setts (never under zero: no brick is missing)
var area := 0.0
var _walls: Array = []                    # the outlines of the houses round it, TUCK in from their walls
var _asphalt: Array = []                  # ...and of the asphalt of the streets cars drive that meet its streets (world.gd's own shape)
var cut_by_asphalt := 0                   # how many of those outlines took something off its brick
var _mouths: Array = []                   # ...but for the asphalt of a side street's mouth in the middle of ours, which this covers
var mouth_setts := 0.0                    # m2 of setts it lays over such a mouth

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	if key is String and (String(key) == "ladrillo" or String(key) == "adoquin"):      # the streets' own brick and setts (empedrado.gd), by the map's own metres: they go on with no seam
		var pm := StandardMaterial3D.new()
		pm.albedo_texture = load("res://assets/empedrado/%s.png" % String(key))
		pm.uv1_triplanar = true
		pm.uv1_world_triplanar = true
		pm.uv1_scale = Vector3.ONE / 2.0
		pm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		pm.roughness = 1.0
		_mats[key] = pm
		return pm
	return super(key)

## false: the map has not got the crossing where this expects it, with its four streets
func build(world) -> bool:
	W = world
	if not _read_arms():
		return false
	for k in range(4):
		var tag: String = String(arms[k]["name"]) + String(arms[(k + 1) % 4]["name"])
		var c := _corner(arms[k], arms[(k + 1) % 4], float(RADII.get(tag, 1.5)))
		if c.is_empty():
			return false
		c["name"] = tag
		corners.append(c)
	level = MapData.height(AT)
	transform = Transform3D(Basis.IDENTITY, Vector3(AT.x, level, AT.y))
	W.add_child(self)
	_read_walls()
	_read_asphalt()
	_lane()
	_brick()
	_mouth_setts()
	_pale_rows()
	_iron()
	_furniture()
	var near := PackedVector2Array([AT + Vector2(-11, -11), AT + Vector2(11, -11), AT + Vector2(11, 11), AT + Vector2(-11, 11)])
	for piece: PackedVector2Array in bricks:          # (no random furniture on the corners themselves)
		for part in Geometry2D.intersect_polygons(piece, near):
			_no_furniture(part)
	_commit()
	for c in get_children():                          # (floor: it casts no shadow, as the streets' own sheets cast none)
		if c is MeshInstance3D:
			(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return true

# ---------------- the streets, from the map ----------------
## the four streets that leave the crossing, each as the run of its nodes outwards: [where, half its own setts]
func _read_arms() -> bool:
	var by_name := {}
	for r in MapData.roads:
		if int(r["k"]) != 2 or float(r["w"]) < 7.0 or int(r.get("paved", 0)) != 1:      # (the streets empedrado.gd floors like the Calle Real)
			continue
		var p: PackedInt32Array = r["p"]
		for i in range(p.size()):
			var here: Vector2 = MapData.nodes[p[i]]
			if here.distance_to(AT) > 0.3:
				continue
			for way: int in [-1, 1]:
				if i + way < 0 or i + way >= p.size():
					continue
				var chain: Array = []
				var j := i
				while j >= 0 and j < p.size():
					var q: Vector2 = MapData.nodes[p[j]]
					chain.append([q, clampf(float(MapData.clr[p[j]]) - 1.1, 1.4, 2.3)])      # (empedrado.gd's own rule for the setts)
					j += way
				var was: Dictionary = r                   # (on into the next stretch of the same pedestrian street, if the map cuts it at a node: the Salvador at the mouth of the Cervantes)
				for _k in range(6):
					var on_road: Array = _next_road(was, chain[chain.size() - 1][0])
					if on_road.is_empty():
						break
					var r2: Dictionary = on_road[0]
					var p2: PackedInt32Array = r2["p"]
					var j2: int = int(on_road[1]) + int(on_road[2])
					while j2 >= 0 and j2 < p2.size():
						chain.append([MapData.nodes[p2[j2]], clampf(float(MapData.clr[p2[j2]]) - 1.1, 1.4, 2.3)])
						j2 += int(on_road[2])
					was = r2
				var d: Vector2 = ((chain[1][0] as Vector2) - (chain[0][0] as Vector2)).normalized()
				var tag: String = ("N" if d.y < 0.0 else "S") if absf(d.y) > absf(d.x) else ("E" if d.x > 0.0 else "W")
				if by_name.has(tag):
					return false
				by_name[tag] = chain
	for tag: String in NAMES:
		if not by_name.has(tag):
			return false
		arms.append(_arm(tag, by_name[tag]))
	return true

## another stretch of a pedestrian street that begins or ends where `road` does, at `at`: [it, the index of that end,
## which way its nodes go on from there], or [] if there is none
func _next_road(road: Dictionary, at: Vector2) -> Array:
	for r in MapData.roads:
		if is_same(r, road) or int(r["k"]) != 2 or float(r["w"]) < 7.0 or int(r.get("paved", 0)) != 1:
			continue
		var p: PackedInt32Array = r["p"]
		if p.size() < 2:
			continue
		if (MapData.nodes[p[0]] as Vector2).distance_to(at) < 0.3:
			return [r, 0, 1]
		if (MapData.nodes[p[p.size() - 1]] as Vector2).distance_to(at) < 0.3:
			return [r, p.size() - 1, -1]
	return []

## along a run of nodes: [where, which way, half the street's own setts] at `d` metres from the crossing
func _along(chain: Array, d: float) -> Array:
	var run := 0.0
	for i in range(chain.size() - 1):
		var a: Vector2 = chain[i][0]
		var b: Vector2 = chain[i + 1][0]
		var l := a.distance_to(b)
		if d <= run + l or i == chain.size() - 2:
			var t := (d - run) / l
			return [a.lerp(b, t), (b - a) / l, lerpf(float(chain[i][1]), float(chain[i + 1][1]), clampf(t, 0.0, 1.0))]
		run += l
	return [chain[0][0], Vector2.RIGHT, float(chain[0][1])]

## One street out of the crossing: its middle line as far as this paves it (`main`: the index of that end), a metre
## more for the sinking end and a little beyond; `half`: half the lane of setts left at each of those points; `own`:
## half the street's own setts there.
## Since 2 December 2026 every street runs to its end (or to SHY short of the Calle Real's mouth); `clean`: its own
## setts come down to MINE within REACH of the crossing (its lane is MINE from the crossing on), or not (MOUTH there,
## narrowing to MINE over SHORT metres: the Salvador east).
func _arm(tag: String, chain: Array) -> Dictionary:
	var run := 0.0
	var stops: Array = []
	var clean := false
	for i in range(1, chain.size()):
		run += (chain[i][0] as Vector2).distance_to(chain[i - 1][0])
		stops.append(run)
		if run <= REACH and float(chain[i][1]) <= MINE + 0.02:
			clean = true
	var long := run
	var mouth := _short_of_mouth(chain)
	if mouth > 0.0:
		long = minf(long, mouth)
	var ds: Array = [0.0]
	if not clean:
		ds.append(SHORT)
	for s: float in stops:
		if s > float(ds[ds.size() - 1]) + 0.05 and s < long - 0.05:
			ds.append(s)
	ds.append(long)
	ds.append(long + CAP + BEND)
	ds.append(long + CAP + BEND + 0.6)
	var pts := PackedVector2Array()
	var half: Array = []
	var own: Array = []
	for d: float in ds:
		var here: Array = _along(chain, d)
		pts.append(here[0])
		var theirs: float = here[2]
		var h: float = MINE if clean else lerpf(MOUTH, MINE, clampf(d / SHORT, 0.0, 1.0))      # (its sinking end too: the lane goes on as narrow as the photos have it)
		h = minf(h, theirs)
		half.append(h)
		own.append(theirs)
		slack = minf(slack, theirs - h)
	return {"name": tag, "pts": pts, "half": half, "own": own, "main": ds.size() - 3, "long": long, "clean": clean}

## how far along a run of nodes it comes to SHY short of the floor of the Calle Real's mouth on the Teniente Infante
## (real_entrada.gd, from its z NORTH southwards), or -1 if the run does not end there or that place is not built
func _short_of_mouth(chain: Array) -> float:
	if W == null or W.get("real_entrada") == null:
		return -1.0
	if (chain[chain.size() - 1][0] as Vector2).distance_to(Entrada.MID) > 8.0:
		return -1.0
	var z := Entrada.NORTH - SHY
	var run := 0.0
	for i in range(chain.size() - 1):
		var a: Vector2 = chain[i][0]
		var b: Vector2 = chain[i + 1][0]
		if (a.y - z) * (b.y - z) <= 0.0 and absf(b.y - a.y) > 0.001:
			return run + a.distance_to(b) * (z - a.y) / (b.y - a.y)
		run += a.distance_to(b)
	return -1.0

## the line `off` to one side of a run of points (side 1: to the right of the way they go, seen on the map; -1: to
## the left), mitred at its bends; `off`: one number, or one for each point
func _side(pts: PackedVector2Array, off, side: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(pts.size()):
		var d0: Vector2 = (pts[i] - pts[i - 1]).normalized() if i > 0 else (pts[1] - pts[0]).normalized()
		var d1: Vector2 = (pts[i + 1] - pts[i]).normalized() if i < pts.size() - 1 else d0
		var n0 := Vector2(-d0.y, d0.x) * side
		var n1 := Vector2(-d1.y, d1.x) * side
		var o: float = float(off[i]) if off is Array else float(off)
		out.append(pts[i] + (n0 + n1) / (1.0 + n0.dot(n1)) * o)
	return out

## The corner between a street (the right edge of its lane, going out) and the next one round (the left edge of
## its): where the two edges would meet, and the round kerb that cuts that point off -- its two tangent points, its
## centre (in the pavement), its arc from the one to the other. The radius gives way if a street bends too soon.
func _corner(a: Dictionary, b: Dictionary, r: float) -> Dictionary:
	var la := _side(a["pts"], a["half"], 1.0)
	var lb := _side(b["pts"], b["half"], -1.0)
	var da: Vector2 = (la[1] - la[0]).normalized()
	var db: Vector2 = (lb[1] - lb[0]).normalized()
	var hit = Geometry2D.line_intersects_line(la[0], da, lb[0], db)
	if hit == null:
		return {}
	var meet: Vector2 = hit
	var room := minf((la[1] - meet).dot(da), (lb[1] - meet).dot(db)) - 0.2
	var turn := acos(clampf(da.dot(db), -1.0, 1.0))
	if room < 0.3 or turn < 0.3 or turn > PI - 0.3:
		return {}
	var t := minf(r / tan(turn / 2.0), room)
	r = t * tan(turn / 2.0)
	var centre: Vector2 = meet + (da + db).normalized() * (r / sin(turn / 2.0))
	var ta: Vector2 = meet + da * t
	var tb: Vector2 = meet + db * t
	return {"meet": meet, "da": da, "db": db, "ta": ta, "tb": tb, "centre": centre, "r": r, "la": la, "lb": lb, "arc": _arc(centre, ta, tb, r)}

## the arc round a centre from the way of one point to the way of another, the short way, at a radius
func _arc(centre: Vector2, from: Vector2, to: Vector2, r: float) -> PackedVector2Array:
	var a0 := (from - centre).angle()
	var sweep := wrapf((to - centre).angle() - a0, -PI, PI)
	var n := maxi(6, int(ceil(absf(sweep) * r / 0.22)))
	var out := PackedVector2Array()
	for k in range(n + 1):
		out.append(centre + Vector2.from_angle(a0 + sweep * k / n) * r)
	return out

## the setts this leaves showing: the four lanes and the rounded corners between them, in one outline
func _lane() -> void:
	var out := PackedVector2Array()
	for k in range(4):
		var before: Dictionary = corners[(k + 3) % 4]
		var after: Dictionary = corners[k]
		out.append(before["tb"])                          # this street's left edge, out from the corner before it...
		var lb: PackedVector2Array = before["lb"]
		for i in range(1, lb.size()):
			out.append(lb[i])
		var la: PackedVector2Array = after["la"]          # ...its right edge, back in to the corner after it...
		for i in range(la.size() - 1, 0, -1):
			out.append(la[i])
		var arc: PackedVector2Array = after["arc"]        # ...and round that corner
		for i in range(arc.size() - 1):
			out.append(arc[i])
	lane = _ccw(out)

# ---------------- what it lays ----------------
func _read_walls() -> void:
	for hd in MapData.houses:
		for pc in hd["pieces"]:
			var raw: Array = pc["ring"]
			if raw.size() < 6 or Vector2(float(raw[0]), float(raw[1])).distance_to(AT) > 190.0:
				continue
			var ring := PackedVector2Array()
			var near := false
			for i in range(0, raw.size() - 1, 2):
				var q := Vector2(float(raw[i]), float(raw[i + 1]))
				ring.append(q)
				near = near or q.distance_to(AT) < REACH + 8.0 or _by_arms(q, FAR + 3.0)
			if not near:
				continue
			if ring[0].distance_to(ring[ring.size() - 1]) < 0.01:
				ring.remove_at(ring.size() - 1)
			if ring.size() < 3:
				continue
			ring = _ccw(ring)
			var whole := _area(ring)
			var kept := false
			for delta: float in [-TUCK, TUCK]:            # (whichever way this build of the engine shrinks an outline)
				if kept:
					break
				for inner: PackedVector2Array in Geometry2D.offset_polygon(ring, delta):
					if inner.size() >= 3 and _area(inner) < whole and _area(inner) > whole * 0.5:
						_walls.append(_ccw(inner))
						kept = true
			if not kept:
				_walls.append(ring)

## is a spot of the map within `m` of the middle line of any of its four streets, as far as they are laid?
func _by_arms(q: Vector2, m: float) -> bool:
	for arm: Dictionary in arms:
		var pts: PackedVector2Array = arm["pts"]
		for i in range(pts.size() - 1):
			if q.distance_to(Geometry2D.get_closest_point_to_segment(q, pts[i], pts[i + 1])) < m:
				return true
	return false

## The asphalt of every street cars drive that comes near its streets, as world.gd lays it (_ribbon, fitted between
## the facades: an octagon at each node and a band between them), at the ground, under this: so its brick stops at
## the asphalt's edge, where the photos have a crossing or the street going on for cars.
func _read_asphalt() -> void:
	for r in MapData.roads:
		if int(r["k"]) != 0:
			continue
		var p: PackedInt32Array = r["p"]
		var hws: Array = []
		var near := false
		for i in range(p.size()):
			hws.append(minf(float(r["w"]) / 2.0, maxf(1.8, float(MapData.clr[p[i]]) - 0.5)))
			if i + 1 < p.size():
				var a: Vector2 = MapData.nodes[p[i]]
				var b: Vector2 = MapData.nodes[p[i + 1]]
				for arm: Dictionary in arms:
					var pts: PackedVector2Array = arm["pts"]
					for j in range(pts.size() - 1):
						var cc: PackedVector2Array = Geometry2D.get_closest_points_between_segments(a, b, pts[j], pts[j + 1])
						near = near or cc[0].distance_to(cc[1]) < FAR + 4.5
		if not near:
			continue
		var mouth: Array = []                         # (the nodes of this street that lie in the middle of one of ours, short of its end: the mouth of a side street)
		var beyond := PackedVector2Array()            # ...and past the line of our street's houses on its side, where its asphalt is left to show
		for i in range(p.size()):
			var q: Vector2 = MapData.nodes[p[i]]
			var at_mouth := _mid_street(q)
			mouth.append(at_mouth)
			if at_mouth:
				var nb: Vector2 = MapData.nodes[p[i + 1 if i + 1 < p.size() else i - 1]]
				var u := _way_at(q)
				var n := Vector2(-u.y, u.x)
				if n.dot(nb - q) < 0.0:
					n = -n
				var e := float(MapData.clr[p[i]]) + EDGE
				beyond = _ccw(PackedVector2Array([q + n * e - u * 14.0, q + n * e + u * 14.0, q + n * (e + 30.0) + u * 14.0, q + n * (e + 30.0) - u * 14.0]))
		var whole_road: Array = []
		for i in range(p.size()):
			var a: Vector2 = MapData.nodes[p[i]]
			var h0: float = hws[i]
			var oct := PackedVector2Array()
			for k in range(8):
				oct.append(a + Vector2(cos(k * PI / 4.0), sin(k * PI / 4.0)) * h0)
			whole_road.append(_ccw(oct))
			if i + 1 == p.size():
				break
			var b: Vector2 = MapData.nodes[p[i + 1]]
			if a.distance_to(b) < 0.01:
				continue
			var n := Vector2(-(b - a).y, (b - a).x).normalized()
			var h1: float = hws[i + 1]
			whole_road.append(_ccw(PackedVector2Array([a + n * h0, a - n * h0, b - n * h1, b + n * h1])))
		if int(r.get("paved", 0)) != 0:                   # a street cars drive that empedrado.gd paves like ours (the bake's PAVED_STREETS: the Calle de Cervantes since 2 December 2026): its own brick and setts go over its asphalt, so nothing of it stops ours; at its mouth in our street, our lane's setts go over its asphalt and its brick, and its own lane (1 cm up) runs into ours
			if beyond.is_empty():
				continue
			for i in range(p.size() - 1):
				var a: Vector2 = MapData.nodes[p[i]]
				var b: Vector2 = MapData.nodes[p[i + 1]]
				if a.distance_to(b) < 0.01:
					continue
				var n := Vector2(-(b - a).y, (b - a).x).normalized()
				var wide := (float(r["w"]) + 3.2) / 2.0
				whole_road.append(_ccw(PackedVector2Array([a + n * wide, a - n * wide, b - n * wide, b + n * wide])))
			for poly: PackedVector2Array in whole_road:
				if _box_of(poly).intersects(_box_of(beyond).grow(16.0)):
					_mouths.append(poly)
			continue
		if beyond.is_empty():
			_asphalt.append_array(whole_road)
			continue
		for poly: PackedVector2Array in whole_road:       # a side street with its mouth on ours: ours goes on over its asphalt as far as our houses' line
			if not _box_of(poly).intersects(_box_of(beyond).grow(16.0)):
				_asphalt.append(poly)
				continue
			_mouths.append(poly)
			for part: PackedVector2Array in Geometry2D.intersect_polygons(poly, beyond):
				if part.size() >= 3 and not Geometry2D.is_polygon_clockwise(part):
					_asphalt.append(part)

## which way the middle line of its street nearest a spot goes there
func _way_at(q: Vector2) -> Vector2:
	var best := INF
	var way := Vector2.RIGHT
	for arm: Dictionary in arms:
		var pts: PackedVector2Array = arm["pts"]
		for i in range(pts.size() - 1):
			var c := Geometry2D.get_closest_point_to_segment(q, pts[i], pts[i + 1])
			if q.distance_to(c) < best and pts[i].distance_to(pts[i + 1]) > 0.01:
				best = q.distance_to(c)
				way = (pts[i + 1] - pts[i]).normalized()
	return way

## does a spot lie on the middle line of one of its streets (within 0.3 m), short of the end where the street stops?
## There world.gd starts a side street's asphalt in the middle of ours (the Calle de Cervantes on the Salvador): the
## photos have our setts and brick going on across its mouth, and its asphalt only beyond.
func _mid_street(q: Vector2) -> bool:
	for arm: Dictionary in arms:
		var pts: PackedVector2Array = arm["pts"]
		var run := 0.0
		for i in range(pts.size() - 1):
			var c := Geometry2D.get_closest_point_to_segment(q, pts[i], pts[i + 1])
			if q.distance_to(c) < 0.3:
				var d := run + pts[i].distance_to(c)
				return d > 2.0 and d < float(arm["long"]) - 2.0
			run += pts[i].distance_to(pts[i + 1])
	return false

## Over the asphalt of a side street's mouth: the lane's own setts where the lane crosses it (the brick beside them is
## laid with the rest), at the brick's height, by the same metres of the map as the street's own (no seam).
func _mouth_setts() -> void:
	var done: Array = []
	for poly: PackedVector2Array in _mouths:
		var parts: Array = [poly]
		for prev: PackedVector2Array in done:             # (each spot once: the octagon and the band overlap)
			var next: Array = []
			for part: PackedVector2Array in parts:
				for c: PackedVector2Array in Geometry2D.clip_polygons(part, prev):
					if c.size() >= 3 and not Geometry2D.is_polygon_clockwise(c):
						next.append(c)
			parts = next
		done.append(poly)
		for part: PackedVector2Array in parts:
			_lay_mouth(part)

func _lay_mouth(part: PackedVector2Array) -> void:
	if true:
		for piece: PackedVector2Array in Geometry2D.intersect_polygons(part, lane):
			if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece) or _area(piece) < 0.02:
				continue
			_put(piece, "adoquin", TOP)
			mouth_setts += _area(piece)

func _area(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in range(p.size()):
		var b: Vector2 = p[(i + 1) % p.size()]
		a += (p[i].x * b.y - b.x * p[i].y) / 2.0
	return absf(a)

## what of an outline is not under a house, nor on the asphalt of a street cars drive
func _outside(poly: PackedVector2Array) -> Array:
	var parts: Array = [_ccw(poly)]
	var box := _box_of(poly).grow(0.5)
	for ring: PackedVector2Array in _walls + _asphalt:
		if not box.intersects(_box_of(ring)):
			continue
		var next: Array = []
		var had := 0.0
		var kept := 0.0
		for part: PackedVector2Array in parts:
			had += _area(part)
			for piece: PackedVector2Array in Geometry2D.clip_polygons(part, ring):
				if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece) and _area(piece) > 0.02:
					next.append(piece)
					kept += _area(piece)
		parts = next
		if had - kept > 0.05 and _asphalt.has(ring):
			cut_by_asphalt += 1
	return parts

## the strip between two lines, from one of their points to another
func _strip(left: PackedVector2Array, right: PackedVector2Array, from: int, to: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(from, to + 1):
		out.append(left[i])
	for i in range(to, from - 1, -1):
		out.append(right[i])
	return _ccw(out)

## The brick: all that lies within FAR of the four streets as far as each is paved, less the lane of setts and less
## the houses; and past the end of each street, the stretch over which it sinks to the street's own brick (the two
## are cut along the street's bend there, if it bends).
func _brick() -> void:
	var whole := PackedVector2Array()
	var tails: Array = []                     # [outline, where its street's strip ends, which way it goes on, how far on the sinking begins]
	for arm: Dictionary in arms:
		var pts: PackedVector2Array = arm["pts"]
		var m: int = arm["main"]
		var spine := PackedVector2Array([pts[0] - (pts[1] - pts[0]).normalized() * 4.0])
		for i in range(m + 2):
			spine.append(pts[i])
		var left := _side(spine, FAR, -1.0)
		var right := _side(spine, FAR, 1.0)
		var way: Vector2 = (pts[m + 1] - pts[m]).normalized()
		var begins := maxf(0.0, maxf((left[m + 1] - pts[m]).dot(way), (right[m + 1] - pts[m]).dot(way)))
		tails.append([_strip(left, right, m + 1, m + 2), pts[m], way, begins])
		var strip := _strip(left, right, 0, m + 1)
		if whole.is_empty():
			whole = strip
			continue
		var best := PackedVector2Array()
		for piece: PackedVector2Array in Geometry2D.merge_polygons(whole, strip):
			if not Geometry2D.is_polygon_clockwise(piece) and _area(piece) > _area(best):
				best = piece
		whole = best
	for piece: PackedVector2Array in Geometry2D.clip_polygons(whole, lane):
		if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece) or _area(piece) < 0.2:
			continue
		for part: PackedVector2Array in _outside(piece):
			bricks.append(part)
			area += _area(part)
			_put(part, "ladrillo", TOP)
	for tail: Array in tails:
		for piece: PackedVector2Array in Geometry2D.clip_polygons(tail[0], lane):
			if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece) or _area(piece) < 0.05:
				continue
			for part: PackedVector2Array in _outside(piece):
				ends.append(part)
				_put(part, "ladrillo", TOP, [tail[1], tail[2], tail[3]])

## the rows of pale setts: round each corner, on the setts' side of the kerb, at the brick's own height beside it
func _pale_rows() -> void:
	for c: Dictionary in corners:
		var band: PackedVector2Array = (c["arc"] as PackedVector2Array).duplicate()
		var outer := _arc(c["centre"], c["ta"], c["tb"], float(c["r"]) + ROW)
		for i in range(outer.size() - 1, -1, -1):
			band.append(outer[i])
		_put(band, PALE, TOP)
		rows += 1
		var least := 99.0                                 # (the room this corner leaves between its row and the walls)
		for q: Vector2 in c["arc"]:
			for ring: PackedVector2Array in _walls:
				for i in range(ring.size()):
					least = minf(least, q.distance_to(Geometry2D.get_closest_point_to_segment(q, ring[i], ring[(i + 1) % ring.size()])))
		rooms.append(least - TUCK)

## a spot in a corner: `a` metres out along its first street from where its kerbs would meet, `b` along its second
func _in(c: Dictionary, a: float, b: float) -> Vector2:
	return (c["meet"] as Vector2) + (c["da"] as Vector2) * a + (c["db"] as Vector2) * b

## a spot by a kerb: `along` metres from where a corner's kerbs would meet, out along its first street's kerb or its
## second's, `inset` metres into the pavement. [where, the way out of the pavement towards the setts]
func _by_kerb(c: Dictionary, second: bool, along: float, inset: float) -> Array:
	var line: PackedVector2Array = c["lb"] if second else c["la"]
	var at: Vector2 = c["meet"]
	var left := along
	for i in range(1, line.size()):
		var seg: Vector2 = line[i] - at
		if seg.length() >= left or i == line.size() - 1:
			var d := seg.normalized()
			var n := Vector2(-d.y, d.x) * (-1.0 if second else 1.0)
			return [at + d * left + n * inset, -n]
		left -= seg.length()
		at = line[i]
	return [at, Vector2.RIGHT]

## an iron cover in the brick: its frame and, over it, its panel
func _cover(mid: Vector2, way: Vector2, long: float, wide: float) -> void:
	_put(_rect(mid, way, long, wide), IRON_HEX, TOP + STEP)
	_put(_rect(mid, way, long - 0.1, wide - 0.1), PANEL, TOP + STEP * 2.0)
	covers.append(mid)

## a drain grate: its frame `on` over the ground and its slots over it
func _grate(mid: Vector2, way: Vector2, long: float, wide: float, on: float) -> void:
	_put(_rect(mid, way, long, wide), IRON_HEX, on)
	var n := int(floor((long - 0.08) / 0.11))
	for k in range(n):
		_put(_rect(mid + way * ((k - (n - 1) / 2.0) * 0.11), way, 0.05, wide - 0.1), HOLE, on + STEP)
	grates.append(mid)

func _iron() -> void:
	var north: Vector2 = (arms[0]["pts"][1] - arms[0]["pts"][0]).normalized()
	var east: Vector2 = (arms[1]["pts"][1] - arms[1]["pts"][0]).normalized()
	# the manhole in the middle of the setts, and the setts laid round it
	manhole = AT + east * 0.45 - north * 0.4
	for k in range(16):
		var a0 := k * TAU / 16.0 + 0.03
		var a1 := (k + 1) * TAU / 16.0 - 0.03
		_put(PackedVector2Array([manhole + Vector2.from_angle(a0) * 0.37, manhole + Vector2.from_angle(a1) * 0.37, manhole + Vector2.from_angle(a1) * 0.63, manhole + Vector2.from_angle(a0) * 0.63]), SETT_A if k % 2 == 0 else SETT_B, TOP)
	_put(_round(manhole, 0.34, 18), IRON_HEX, TOP)
	_put(_round(manhole, 0.26, 18), PANEL, TOP + STEP)
	# the drain grate in the setts of the Salvador east arm, a little south of its middle
	_grate(AT + east * 3.4 + Vector2(-east.y, east.x) * 0.55, east, 0.7, 0.34, TOP)
	# the north-west corner (the parish house): on the Salvador, a big cover and a small square one...
	var wn: Dictionary = corners[3]
	_cover(_in(wn, 1.75, 0.85), wn["da"], 0.95, 0.6)
	_cover(_in(wn, 3.05, 0.9), wn["da"], 0.3, 0.3)
	# ...and on the Calle Real a big one and a small round one
	_cover(_in(wn, 0.6, 3.4), wn["db"], 0.9, 0.6)
	var small: Vector2 = _in(wn, 0.7, 2.3)
	_put(_round(small, 0.11), IRON_HEX, TOP + STEP)
	covers.append(small)
	# the north-east corner: two big covers and a small one in its sweep of brick
	var ne: Dictionary = corners[0]
	_cover(_in(ne, 1.3, 1.3), ne["db"], 0.8, 0.55)
	_cover(_in(ne, 2.25, 0.62), ne["da"], 0.8, 0.5)
	_cover(_in(ne, 3.2, 0.65), ne["da"], 0.26, 0.26)
	# the south-east corner: a grate at the kerb, where it is roundest, and a small cover behind it
	var es: Dictionary = corners[1]
	var mid: Vector2 = ((es["da"] as Vector2) + (es["db"] as Vector2)).normalized()
	var apex: Vector2 = (es["centre"] as Vector2) - mid * float(es["r"])
	_grate(apex + mid * 0.24, Vector2(-mid.y, mid.x), 0.6, 0.3, TOP + STEP)
	_cover(apex + mid * 0.68, mid, 0.22, 0.22)

## the town's own street furniture, standing where the photos have it (world.extra_props: props.gd makes it)
func _furniture() -> void:
	var wn: Dictionary = corners[3]
	var bin_w := _by_kerb(wn, false, 4.4, 0.3)            # the Salvador's north pavement, before the parish house: a bin...
	_stand("bin", bin_w[0], bin_w[1], 0)
	var post := _by_kerb(wn, false, 6.9, 0.28)            # ...and a tall dark post
	_stand("bollard", post[0], post[1], 1)
	var es: Dictionary = corners[1]
	var bin_s := _by_kerb(es, true, 8.9, 0.3)             # the Calle Real's east pavement, past the sweet shop's window and the lamp (moved from 5.6 m on 1 Dec: the user wants a gumball machine before that window)
	_stand("bin", bin_s[0], bin_s[1], 0)

## is a spot of the map pavement here: neither in the lane of setts nor under a house?
func on_pavement(q: Vector2) -> bool:
	if Geometry2D.is_point_in_polygon(q, lane):
		return false
	for ring: PackedVector2Array in _walls:
		if Geometry2D.is_point_in_polygon(q, ring):
			return false
	return true

func _stand(kind: String, where: Vector2, out: Vector2, variant: int) -> void:
	W.extra_props.append([kind, where, atan2(out.x, out.y), variant])
	furniture.append([kind, where])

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
		if x1 - x0 > 0.5:
			W.sin_muebles.append(Rect2(Vector2(x0, z), Vector2(x1 - x0, 2.0)))
		z += 2.0

# ---------------- laying things on the ground ----------------
func _ccw(p: PackedVector2Array) -> PackedVector2Array:
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	return p

func _p3(q: Vector2, lift: float) -> Vector3:
	return Vector3(q.x - AT.x, MapData.height(q) - level + lift, q.y - AT.y)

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

func _rect(mid: Vector2, way: Vector2, long: float, wide: float) -> PackedVector2Array:
	var n := Vector2(-way.y, way.x) * wide / 2.0
	var h := way * long / 2.0
	return PackedVector2Array([mid - h - n, mid + h - n, mid + h + n, mid - h + n])

func _round(mid: Vector2, r: float, sides := 14) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in range(sides):
		out.append(mid + Vector2(cos(k * TAU / sides), sin(k * TAU / sides)) * r)
	return out

## A flat piece of this outline (on the map) laid on the ground, `lift` over it, cut along the relief's facets so
## that it neither floats nor sinks anywhere. `sink`: [where, which way, how far on] -- from that far on that way
## it comes down from `lift` to LOW over CAP metres (the end of a strip of brick).
func _put(poly: PackedVector2Array, key, lift: float, sink: Array = []) -> void:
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
				var v: Array = []
				for k in range(3):
					var q: Vector2 = piece[idx[t + k]]
					var up := lift
					if sink.size() == 3:
						up = lerpf(lift, LOW, clampf(((q - (sink[0] as Vector2)).dot(sink[1] as Vector2) - float(sink[2])) / CAP, 0.0, 1.0))
					v.append(_p3(q, up))
				tri(v[0], v[1], v[2], key, Vector3.UP)
