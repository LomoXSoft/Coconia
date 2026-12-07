extends "res://scripts/obra.gd"
## The Plaza Ramón y Cajal of Camuñas: the long square between the church of the Asunción, at its west end, and the
## Reloj Municipal, at its east end, where the Calle Cristo begins (Luis, 7 Dec 2026: the first zone made by hand;
## referencias/zona1/LEEME.md).
##
## What it is (Street View, November 2024, from its middle and from both ends): a walk of big sand-coloured flags down
## its middle, the clock's tower standing on its east end; a band of grey setts along each side of the walk, which is
## where a car goes by; and from there to the houses a floor of red brick with what stands in the square on it --
## benches of black wrought iron that look at the walk, white boxes with a tree pruned into a ball in each, and black
## lamp posts of the old kind. By the church the flags stop and the setts close round a compass rose of brick and stone.
##
## Where it is: all of it is asked of the map. Its length runs from the clock's tower (the map's `reloj`, or its place
## of kind "tower") the way HEADING says; its ground is the outline the map has of the square's paved ground
## (`plaza_ryc`, which goes on round the church) -- failing that, a strip along that line -- less every block of
## houses and every street of the map, so the floor ends where the fronts and the asphalt are, wherever a new bake
## puts them. What stands on it is set out along the two sides and kept only where the map leaves room: off the
## asphalt, off the walls, on the square's own ground. The ground slopes (a twentieth, up towards the clock): the
## floor is laid on it, cut along the relief's own triangles, never a level deck.
##
## The floors: grey setts all over it (round the church too); on them, between the two rows of houses, the brick along
## each side and the flags down the middle.
##
## Its frame is the map's own (it is not turned): `_m(a, c)` gives the spot `a` metres along its length from the
## tower (east is +) and `c` metres across (south is +).

const HEADING := 63.0               # the way its length runs, in degrees east of north: the fronts of its two sides, on the map
const WEST := 52.0                  # how far it is looked for, west of the tower (the church's apse is there)
const EAST := 12.0                  # ...and east of it (the mouth of the Calle Cristo)
const HALF := 15.0                  # ...and to each side of its middle
const WALK := 3.1                   # half the flagged walk
const WALK_FROM := -39.5            # where the flags begin (by the church) and end (past the tower)
const WALK_TO := 5.2
const SETTS := 3.0                  # the band of setts on each side of the walk
const BRICK := 47.0                 # how far west of the tower the brick by the houses goes (to the corner of the church)
const ROSE := -45.5                 # the compass rose's middle, along the square
const LIFT := 0.015                 # each floor over the one under it (and the lowest over the ground)
const IRON_BLACK := 0x1f2023
const BOX_WHITE := 0xeeeae0

var origin := Vector2.ZERO          # the tower's middle
var along := Vector2.RIGHT          # the way its length runs (east), on the map
var across := Vector2.DOWN          # ...and across it (south)
var floor_ring := PackedVector2Array()    # its ground, on the map: the piece the walk is on
var more_ground: Array = []         # ...and the other pieces of it the streets cut off (round the church), setts and nothing else
var area := 0.0                     # ...and how much of it there is, in square metres
var benches := 0
var planters := 0
var lamps := 0
var doorways: Array = []           # the doors and gates of the houses round it: nothing is stood before them (_doorways)
var things: Array = []              # [what, where (Vector2)] of all that stands on it (the self-test)
var _leaf: Material

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the red brick of the floor by the houses
			m = Tex.mat("red_brick_03", Color(1.25, 1.2, 1.2), true, 0.0)
		"adoquin":          # the grey setts
			m = Tex.mat("square_cobblestone", Color(0.98, 1.1, 1.45), true, 0.0)          # (the photograph is of yellow stone: these are grey)
		"losa":             # the big flags of the walk
			m = Tex.mat("granite_tile_04", Color(0.93, 0.84, 0.66), true, 0.0)
		"rosa_roja":
			m = Tex.mat("red_brick_03", Color(1.0, 0.8, 0.76), true, 0.0)
		"rosa_clara":
			m = Tex.mat("granite_tile_04", Color(0.96, 0.9, 0.76), true, 0.0)
		_:
			return super(key)
	if m is StandardMaterial3D:
		(m as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats[key] = m
	return m

## Where the square starts from: the clock's tower as the world has built it, else where the map has it. Vector2.INF
## in a town with neither.
static func start(world) -> Vector2:
	if world != null and world.reloj != null:
		return world.reloj.where
	var d: Dictionary = MapData.reloj
	if not d.is_empty():
		return Vector2(float(d["x"]), float(d["z"]))
	var towers: Array = MapData.pois_of("tower")
	return towers[0] if not towers.is_empty() else Vector2.INF

func _m(a: float, c: float) -> Vector2:
	return origin + along * a + across * c

func build(world) -> void:
	W = world
	origin = start(world)
	if origin == Vector2.INF:
		return
	along = Vector2(sin(deg_to_rad(HEADING)), -cos(deg_to_rad(HEADING)))
	across = Vector2(-along.y, along.x)
	level = 0.0
	W.add_child(self)
	floor_ring = _ground_ring()
	if floor_ring.size() < 3:
		return
	area = _area(floor_ring)
	_leaf = W._tmat(0x4f8f3c, "leaf", 1.4)
	_floors()
	_rose()
	_doorways()
	_furniture()
	_commit()
	# no furniture of the streets' own on it, nor a car parked at random (props.gd, game.gd): its ground, in squares
	# (the box round a square that lies aslant would take in the streets about it)
	var cell := 4.0
	for g: PackedVector2Array in [floor_ring] + more_ground:
		var bx := Rect2(g[0], Vector2.ZERO)
		for q in g:
			bx = bx.expand(q)
		var cx := bx.position.x
		while cx < bx.end.x:
			var cz := bx.position.y
			while cz < bx.end.y:
				if Geometry2D.is_point_in_polygon(Vector2(cx + cell / 2.0, cz + cell / 2.0), g):
					W.sin_muebles.append(Rect2(cx, cz, cell, cell))
				cz += cell
			cx += cell

# ---------------- its ground ----------------
static func _area(poly: PackedVector2Array) -> float:
	var s := 0.0
	for i in range(poly.size()):
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		s += p.x * q.y - q.x * p.y
	return absf(s) / 2.0

func _rect(a0: float, a1: float, c0: float, c1: float) -> PackedVector2Array:
	return PackedVector2Array([_m(a0, c0), _m(a1, c0), _m(a1, c1), _m(a0, c1)])

## `pieces` less `cut`: what is left of each. A cut that lies wholly inside a piece (the church, in the middle of its
## square) would leave a hole in it, and an outline has none: the piece is first parted in two along a line through
## the middle of the cut, and each half is left with a bite out of its side.
static func _less(parts: Array, cut: PackedVector2Array, deep := 0) -> Array:
	var out: Array = []
	for p: PackedVector2Array in parts:
		var left: Array = Geometry2D.clip_polygons(p, cut)
		var hole := false
		for q: PackedVector2Array in left:
			if Geometry2D.is_polygon_clockwise(q):
				hole = true
		if hole and deep < 2:
			var lo := cut[0]
			var hi := cut[0]
			for c in cut:
				lo = lo.min(c)
				hi = hi.max(c)
			var mid := (lo.y + hi.y) / 2.0
			var halves: Array = []
			for band: Array in [[-1e5, mid], [mid, 1e5]]:
				for h: PackedVector2Array in Geometry2D.intersect_polygons(p, PackedVector2Array([Vector2(-1e5, band[0]), Vector2(1e5, band[0]), Vector2(1e5, band[1]), Vector2(-1e5, band[1])])):
					if h.size() >= 3 and not Geometry2D.is_polygon_clockwise(h):
						halves.append(h)
			out.append_array(_less(halves, cut, deep + 1))
			continue
		for q: PackedVector2Array in left:
			if q.size() >= 3 and not Geometry2D.is_polygon_clockwise(q):
				out.append(q)
	return out

## The square's ground: the map's outline of it (or the strip along its length), less every block of the map and every
## street; of what is left, the piece the walk is on, and the rest in more_ground.
func _ground_ring() -> PackedVector2Array:
	var strip := _rect(-WEST, EAST, -HALF, HALF)
	if MapData.plaza_ryc.size() >= 3:
		strip = _ccw(MapData.plaza_ryc.duplicate())
	var box_ := Rect2(strip[0], Vector2.ZERO)
	for q in strip:
		box_ = box_.expand(q)
	var parts: Array = [strip]
	var own := PackedVector2Array()
	if W.reloj != null and W.reloj.yard.size() == 4:
		own = PackedVector2Array(W.reloj.yard)
	for o: PackedVector2Array in MapData.outlines:
		if o.size() < 3 or o == own:
			continue
		var ob := Rect2(o[0], Vector2.ZERO)
		for q in o:
			ob = ob.expand(q)
		if ob.intersects(box_):
			parts = _less(parts, o)
	var joints := {}                # node of the streets -> [how many stretches meet there, where, the widest half of them]
	for s in MapData.segs:
		if int(s.road["k"]) != 0:
			continue
		var d: Vector2 = s.b - s.a
		if d.length() < 0.01 or not box_.grow(s.hw + 1.0).intersects(Rect2(s.a, Vector2.ZERO).expand(s.b), true):
			continue
		var n: Vector2 = Vector2(-d.y, d.x).normalized() * s.hw
		parts = _less(parts, PackedVector2Array([s.a + n, s.b + n, s.b - n, s.a - n]))
		for e: Array in [[s.na, s.a], [s.nb, s.b]]:
			var j: Array = joints.get(e[0], [0, e[1], 0.0])
			joints[e[0]] = [int(j[0]) + 1, e[1], maxf(float(j[2]), s.hw)]
	for k in joints:                # (where two stretches meet at a bend the asphalt is round: a street's dead end is square)
		if int(joints[k][0]) < 2:
			continue
		var disc := PackedVector2Array()
		for i in range(16):
			disc.append((joints[k][1] as Vector2) + Vector2(cos(TAU * i / 16.0), sin(TAU * i / 16.0)) * float(joints[k][2]) * 1.02)
		parts = _less(parts, disc)
	var probe := _m(-9.0, 0.0)
	var best := PackedVector2Array()
	for p: PackedVector2Array in parts:
		if Geometry2D.is_point_in_polygon(probe, p) or (_area(p) > _area(best) and not Geometry2D.is_point_in_polygon(probe, best)):
			best = p
	for p: PackedVector2Array in parts:
		if p != best and _area(p) > 4.0:
			more_ground.append(p)
	return best

static func _ccw(poly: PackedVector2Array) -> PackedVector2Array:
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	return poly

## a piece of floor with this outline (on the map) laid on the ground, `lift` over it, cut along the relief's own
## triangles so that it lies on every slope of it (MapData.height's)
func _lay(poly: PackedVector2Array, lift: float, key) -> void:
	if poly.size() < 3:
		return
	pieces += 1
	home()
	var mp := _ccw(poly.duplicate())
	var bx := Rect2(mp[0], Vector2.ZERO)
	for q in mp:
		bx = bx.expand(q)
	var g: float = MapData.rg
	if g <= 0.0:
		var idx0 := Geometry2D.triangulate_polygon(mp)
		for t in range(0, idx0.size(), 3):
			tri(MapData.at(mp[idx0[t]], lift), MapData.at(mp[idx0[t + 1]], lift), MapData.at(mp[idx0[t + 2]], lift), key, Vector3.UP)
		return
	for i in range(int(floor((bx.position.x - MapData.rx0) / g)), int(floor((bx.end.x - MapData.rx0) / g)) + 1):
		for j in range(int(floor((bx.position.y - MapData.rz0) / g)), int(floor((bx.end.y - MapData.rz0) / g)) + 1):
			var a := Vector2(MapData.rx0 + i * g, MapData.rz0 + j * g)
			for facet: PackedVector2Array in [_ccw(PackedVector2Array([a, a + Vector2(g, 0), a + Vector2(g, g)])), _ccw(PackedVector2Array([a, a + Vector2(g, g), a + Vector2(0, g)]))]:
				for piece in Geometry2D.intersect_polygons(mp, facet):
					if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
						continue
					var idx := Geometry2D.triangulate_polygon(piece)
					for t in range(0, idx.size(), 3):
						tri(MapData.at(piece[idx[t]], lift), MapData.at(piece[idx[t + 1]], lift), MapData.at(piece[idx[t + 2]], lift), key, Vector3.UP)

## what of this outline lies on the square's ground, laid
func _lay_in(poly: PackedVector2Array, lift: float, key) -> void:
	for piece in Geometry2D.intersect_polygons(_ccw(poly), _ccw(floor_ring.duplicate())):
		if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
			_lay(piece, lift, key)

func _floors() -> void:
	_lay(floor_ring, LIFT, "adoquin")
	for g: PackedVector2Array in more_ground:
		_lay(g, LIFT, "adoquin")
		area += _area(g)
	for side: float in [-1.0, 1.0]:         # the brick, from the setts to the fronts of each row of houses
		_lay_in(_rect(-BRICK, EAST + 6.0, side * (WALK + SETTS), side * (HALF + 6.0)), 2.0 * LIFT, "ladrillo")
	_lay_in(_rect(WALK_FROM, WALK_TO, -WALK, WALK), 2.0 * LIFT, "losa")

## the compass rose in the setts by the church: a ring of brick, and in it a star of eight points, four of brick and
## four of pale stone
func _rose() -> void:
	var mid := _m(ROSE, 0.0)
	if not Geometry2D.is_point_in_polygon(mid, floor_ring) or MapData.road_edge_dist(mid) < 2.6:
		return
	var n := 24                     # (it lies on the setts, level with the brick and the flags, which do not reach it: 3 cm up, so whoever walks over it stands on it)
	for i in range(n):              # the ring
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		_lay_in(PackedVector2Array([mid + Vector2(cos(a0), sin(a0)) * 2.25, mid + Vector2(cos(a1), sin(a1)) * 2.25, mid + Vector2(cos(a1), sin(a1)) * 2.5, mid + Vector2(cos(a0), sin(a0)) * 2.5]), 2.0 * LIFT, "rosa_roja")
	var north := atan2(-1.0, 0.0)           # (the map's north: -z)
	for k in range(8):
		var a := north + TAU * k / 8.0
		var long := 2.15 if k % 2 == 0 else 1.35
		var tip := mid + Vector2(cos(a), sin(a)) * long
		for sg: float in [-1.0, 1.0]:      # each point is two halves, a dark one and a light one
			var side := mid + Vector2(cos(a + sg * TAU / 16.0), sin(a + sg * TAU / 16.0)) * 0.62
			_lay_in(PackedVector2Array([mid, side, tip]), 2.0 * LIFT, "rosa_roja" if (sg > 0.0) == (k % 2 == 0) else "rosa_clara")

# ---------------- what stands on it ----------------
## Whether something `r` across can stand at this spot: on the square's own ground, off the asphalt, off every wall,
## and clear of what already stands there.
func _free(p: Vector2, r: float) -> bool:
	if not Geometry2D.is_point_in_polygon(p, floor_ring):
		return false
	if MapData.road_edge_dist(p) < r + 0.9 or MapData.room_at(p) < r + 0.55:
		return false
	for dw: Array in doorways:          # (nothing before a door or a gate, as far out as a cart needs)
		var d: Vector2 = p - (dw[0] as Vector2)
		var away: float = d.dot(dw[1])
		if away > -0.5 and away < 4.5 and absf(d.dot(Vector2(-(dw[1] as Vector2).y, (dw[1] as Vector2).x))) < float(dw[2]) + r + 0.45:
			return false
	for t in things:
		if (t[1] as Vector2).distance_to(p) < r + 1.1:
			return false
	return true

## Where the doors and the gates of the houses built by hand are (the map knows walls, not doors): read from each
## house's own line (casas_calles.gd), on the ground floor of its front. [the middle of its foot, the way out, half its width]
func _doorways() -> void:
	doorways.clear()
	var Short = load("res://scripts/casas_calles.gd")
	for casa in W.casas:
		if casa == null or not Short.HOUSES.has(String(casa.id)):
			continue
		var floors: Array = casa._unpack(Short.HOUSES[String(casa.id)]).get("floors", [])
		if floors.is_empty():
			continue
		for op in (floors[0] as Dictionary).get("open", []):
			if String(op[0]) in ["door", "gar", "shop"]:
				doorways.append([(casa.o as Vector2) + (casa.u as Vector2) * float(op[1]) * float(casa.length), casa.out as Vector2, float(op[2]) / 2.0])

## Along each side, on the brick, from the tower to the church: a bench with its lamp, then a box with its tree, and
## again. Each is kept only where the map leaves it room.
func _furniture() -> void:
	var edge := WALK + SETTS
	var lamp_heads: Array = []
	for side: float in [-1.0, 1.0]:
		var k := 0
		var a := 3.0 - (1.6 if side > 0.0 else 0.0)        # (the two sides are not a mirror of each other)
		while a > -WEST + 3.0:
			if k % 2 == 0:                      # (each a little to one side or the other if where it goes is a door's way, a street's edge...)
				for move: float in [0.0, 1.1, -1.1, 2.0, -2.0]:
					var at := _m(a + move, side * (edge + 2.15))
					var ok := _free(at, 0.45)
					for e: float in [-0.95, 0.95]:           # (a bench is long: both its ends)
						ok = ok and _free(at + along * e, 0.3)
					if ok:
						_bench(at, side)
						break
				for move: float in [0.0, 0.9, -0.9]:
					var lp := _m(a - 2.3 + move, side * (edge + 0.75))
					if _free(lp, 0.2):
						lamp_heads.append(_lamp(lp))
						break
			else:
				for move: float in [0.0, 1.0, -1.0]:
					var bp := _m(a + move, side * (edge + 0.95))
					if _free(bp, 0.5):
						_planter(bp)
						break
			a -= 4.6
			k += 1
	for h in lamp_heads:                    # lights.gd lights them at dusk
		W.lamp_spots.append(h)

## the frame of something that stands at a spot of the map, on the ground there: +x the way `dir` says
func _stand(p: Vector2, dir: Vector2) -> void:
	_xf = Transform3D(Basis(Vector3(dir.x, 0, dir.y), Vector3.UP, Vector3(-dir.y, 0, dir.x)), MapData.at(p))

## A bench of black wrought iron: two ends of scrolled bar, a seat and a back of lattice. Whoever sits on it looks at
## the walk (`side`: which side of the square it stands on).
func _bench(p: Vector2, side: float) -> void:
	_stand(p, -along * side)            # (+z comes out of its front: towards the walk on either side)
	var long := 1.8
	var seat := 0.43
	for sx: float in [-1.0, 1.0]:
		var x := sx * (long / 2.0 - 0.04)
		bar(Vector3(x, -0.14, 0.24), Vector3(x, seat, 0.2), 0.045, 0.045, IRON_BLACK)               # front leg
		bar(Vector3(x, -0.14, -0.3), Vector3(x, seat + 0.02, -0.2), 0.045, 0.045, IRON_BLACK)       # back leg, and the back's own post
		bar(Vector3(x, seat, -0.2), Vector3(x, 0.92, -0.29), 0.045, 0.045, IRON_BLACK)
		bar(Vector3(x, seat, 0.24), Vector3(x, seat + 0.2, 0.2), 0.04, 0.04, IRON_BLACK)            # the arm
		bar(Vector3(x, seat + 0.2, 0.24), Vector3(x, seat + 0.2, -0.24), 0.05, 0.04, IRON_BLACK)
		bar(Vector3(x, 0.1, 0.22), Vector3(x, 0.1, -0.27), 0.03, 0.03, IRON_BLACK)                  # the stretcher between its feet
		ball(Vector3(x, seat + 0.22, 0.25), 0.04, IRON_BLACK, 1.0, 6, 4)
	# the seat: its two rails and the lattice between them
	bar(Vector3(-long / 2.0, seat, 0.2), Vector3(long / 2.0, seat, 0.2), 0.04, 0.04, IRON_BLACK)
	bar(Vector3(-long / 2.0, seat, -0.2), Vector3(long / 2.0, seat, -0.2), 0.04, 0.04, IRON_BLACK)
	box(-long / 2.0, seat - 0.012, -0.2, long, 0.012, 0.4, 0x2c2d31)
	var cells := 9
	for i in range(cells):
		var x0 := -long / 2.0 + long * i / cells
		var x1 := -long / 2.0 + long * (i + 1) / cells
		bar(Vector3(x0, seat + 0.006, -0.2), Vector3(x1, seat + 0.006, 0.2), 0.022, 0.014, IRON_BLACK)
		bar(Vector3(x1, seat + 0.006, -0.2), Vector3(x0, seat + 0.006, 0.2), 0.022, 0.014, IRON_BLACK)
	# the back: its top rail, bowed up in the middle, and the lattice under it
	var tops: Array = []
	for i in range(7):
		var t := float(i) / 6.0
		tops.append(Vector3(lerpf(-long / 2.0, long / 2.0, t), 0.9 + 0.08 * sin(PI * t), -0.285 - 0.01 * sin(PI * t)))
	for i in range(6):
		bar(tops[i], tops[i + 1], 0.04, 0.04, IRON_BLACK)
	bar(Vector3(-long / 2.0, seat + 0.12, -0.225), Vector3(long / 2.0, seat + 0.12, -0.225), 0.03, 0.03, IRON_BLACK)
	for i in range(cells):
		var x0 := -long / 2.0 + long * i / cells
		var x1 := -long / 2.0 + long * (i + 1) / cells
		var ya := seat + 0.12
		bar(Vector3(x0, ya, -0.225), Vector3(x1, 0.9, -0.283), 0.02, 0.014, IRON_BLACK)
		bar(Vector3(x1, ya, -0.225), Vector3(x0, 0.9, -0.283), 0.02, 0.014, IRON_BLACK)
	home()
	var g := MapData.at(p)
	solid(g + Vector3(0, 0.45, 0), Vector3(long, 0.9, 0.62), atan2(-(along * side).y, (along * side).x))
	benches += 1
	things.append(["bench", p])
	for e: float in [-0.86, 0.86]:
		yard.append(p + along * e)

## A lamp post of the old kind, black: a fat foot, a thin shaft with a collar, a small bracket, and a lantern of four
## panes under a little roof. Returns where its light is.
func _lamp(p: Vector2) -> Vector3:
	_stand(p, along)
	var o := Vector3(0, -0.12, 0)
	drum(o, 0.17, 0.13, 0.62, IRON_BLACK, 10)
	drum(o + Vector3(0, 0.62, 0), 0.1, 0.085, 0.12, IRON_BLACK, 10)
	drum(o + Vector3(0, 0.74, 0), 0.065, 0.045, 2.6, IRON_BLACK, 8)
	drum(o + Vector3(0, 2.1, 0), 0.075, 0.075, 0.06, IRON_BLACK, 8)
	bar(o + Vector3(-0.3, 3.05, 0), o + Vector3(0.3, 3.05, 0), 0.03, 0.03, IRON_BLACK)            # the little arms a ladder leant on
	drum(o + Vector3(0, 3.34, 0), 0.06, 0.15, 0.12, IRON_BLACK, 8)
	var y := 3.46
	for sx: float in [-1.0, 1.0]:           # the lantern: wider at the top than at the foot
		for sz: float in [-1.0, 1.0]:
			bar(o + Vector3(sx * 0.11, y, sz * 0.11), o + Vector3(sx * 0.17, y + 0.46, sz * 0.17), 0.025, 0.025, IRON_BLACK)
	_xf = _xf * Transform3D(Basis(Vector3.UP, PI / 4.0), Vector3.ZERO)          # (a drum of four sides has its corners on the axes: the panes go between the bars)
	drum(o + Vector3(0, y + 0.02, 0), 0.145, 0.225, 0.42, 0xfff1c4, 4)
	drum(o + Vector3(0, y + 0.46, 0), 0.3, 0.05, 0.2, IRON_BLACK, 4)
	ball(o + Vector3(0, y + 0.7, 0), 0.045, IRON_BLACK, 1.0, 6, 4)
	home()
	var g := MapData.at(p)
	solid(g + Vector3(0, 2.0, 0), Vector3(0.3, 4.0, 0.3))
	lamps += 1
	things.append(["lamp", p])
	yard.append(p)
	return g + Vector3(0, y + 0.1, 0)

## A white box with a tree pruned into a ball: a square tub with a rim, earth in it, a thin trunk and its round head.
func _planter(p: Vector2) -> void:
	_stand(p, along)
	var w := 0.95
	var h := 0.78
	box(-w / 2.0, -0.2, -w / 2.0, w, h + 0.2, w, BOX_WHITE)
	box(-w / 2.0 - 0.03, h - 0.07, -w / 2.0 - 0.03, w + 0.06, 0.07, w + 0.06, 0xf6f3ea)
	box(-w / 2.0 + 0.06, h - 0.05, -w / 2.0 + 0.06, w - 0.12, 0.06, w - 0.12, 0x4a3a2c)
	for sx: float in [-1.0, 1.0]:           # its four small feet
		for sz: float in [-1.0, 1.0]:
			box(sx * (w / 2.0 - 0.1) - 0.06, -0.2, sz * (w / 2.0 - 0.1) - 0.06, 0.12, 0.2, 0.12, 0xd9d5ca)
	drum(Vector3(0, h, 0), 0.045, 0.035, 0.75, 0x6a5137, 7)
	home()
	var g := MapData.at(p)
	for q in [[0.0, 0.0, 0.0, 1.0], [0.22, 0.1, 0.12, 0.72], [-0.2, 0.08, -0.16, 0.74], [0.04, 0.24, -0.06, 0.66], [-0.1, -0.14, 0.2, 0.7]]:
		var leaf := Parts.part("ball", 0xffffff, g + Vector3(float(q[0]) * 0.5, h + 1.18 + float(q[1]) * 0.5, float(q[2]) * 0.5), Vector3.ONE * 0.56 * float(q[3]))
		leaf.material_override = _leaf
		add_child(leaf)
	for q in [[0.3, 0.3], [-0.28, 0.22], [0.1, -0.3]]:      # a few flowers at its foot
		var fl := Parts.part("ball", 0xd9475f, g + Vector3(float(q[0]), h + 0.05, float(q[1])), Vector3.ONE * 0.07)
		add_child(fl)
	solid(g + Vector3(0, 0.9, 0), Vector3(w, 2.2, w), atan2(-along.y, along.x))
	planters += 1
	things.append(["planter", p])
	yard.append(p)
