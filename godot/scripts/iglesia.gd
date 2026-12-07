extends "res://scripts/obra.gd"
## The church of Nuestra Señora de la Asunción of Camuñas, with its own name (Luis, 7 Dec 2026), at the west end of the
## Plaza Ramón y Cajal: built by hand over its plot in the Catastro (0745106VJ6604N), from the outside only -- it has
## no inside yet (referencias/zona1/LEEME.md).
##
## What it is (Street View: from the square, November 2024; from the Calle Esperanza, the Calle Tercia and the Cuesta
## de la Iglesia, December 2013): walls of ochre rubble laid in boxes between courses and corners of brick, on a foot
## of stone, under a moulded cornice of brick. A nave with a lower aisle on each side under roofs of old tile; across
## its east end a taller transept and chancel roofed in slate, each arm ending in a gable with an arched window, and
## over the crossing a square tower with a pointed slate roof, its cross and its vane. The chancel's gable looks at
## the square, a low chapel with a hipped roof of tile at its north corner. The west front is a gable of brick with a
## twin window in it, a lower wing to its north and, to its south, the bell tower: square, of rubble boxes, a band
## under its belfry, an arched opening with its bell on each face, a stork's nest on top. Three doors alike, west,
## north and south: a moulded frame of stone, two leaves of studded wood with a white cross of eight points in a green
## ring at the head of each. The ground falls to the west and the church stands a metre and a half over the Cuesta
## de la Iglesia, which runs past behind it (Luis, 7 Dec 2026, with four pictures from the terrace): a terrace of
## flagstones level with its floor, west of the front, round the bell tower and along the south side, on a wall of
## rubble with a low parapet and an iron railing; steps of setts between two walls down to the corner of the Calle
## Tercia, by the tower; a lamp post by the railing.
##
## Where it is: the map's `church` frame (the rectangle that holds its plot: o, u, v, len, wid) and the Catastro's
## three parts in it -- the smallest is the bell tower, the one of two storeys the crossing and the chancel. The map
## raises no wall and no roof of it and keeps its plot as a block, so it is solid whatever stands here.
##
## Its own frame: the origin is the plot's north-west corner at the floor's height, +x runs east along the nave
## (towards the square), +z south. The floor is level with the ground at the north door.
##
## No figure of anybody and nothing written on it.

const DOWN := -2.8                  # how far under the floor its walls start (the ground falls a metre to the west and rises one to the east)
const ZOC := 0.85                   # the foot of stone
const AISLE_H := 6.2                # the aisles' walls
const AISLE_TOP := 7.5              # ...and where their roofs meet the nave
const NAVE_H := 8.0
const NAVE_RIDGE := 10.4
const HIGH_H := 9.2                 # the transept's and the chancel's walls
const HIGH_RIDGE := 12.3
const CIMB_H := 14.0                # the tower over the crossing
const CIMB_TOP := 17.0
const CHAPEL_H := 5.2
const SACR_H := 5.6
const BELL_BAND := 11.6             # the bell tower: the band under its belfry, its cornice
const BELL_H := 15.8
const DOOR_W := 1.9
const DOOR_H := 3.2
const EAVE := 0.38                  # how far the roofs come out over the walls
const IRON_BLACK := 0x1f2023
const GLASS := 0x1b2430

var L := 38.7                       # the plot's rectangle
var D := 20.0
var step := 15.7                    # how far east the side walls of the west part go before they step out
var n_in := 0.85                    # ...and how far in they stand of the rectangle's sides there
var s_in := 1.4
var tw := Rect2(0.1, 12.8, 5.85, 5.6)       # the bell tower, on the plan (x, z)
var hi := Rect2(21.9, 4.5, 15.4, 11.0)      # the Catastro's part of two storeys
var nz0 := 4.5                      # the nave, the crossing and the chancel: from this z to nz1
var nz1 := 12.8
var tx0 := 22.0                     # the transept: from this x to tx1
var tx1 := 31.9
var chx := 37.3                     # the chancel's east wall
var top := 0.0                      # how high over the floor the crossing's cross comes to (the self-test)
var bell_top := 0.0                 # ...and the bell tower's roof
var doors: Array = []               # where its three doors are, a metre out of each, on the map (the self-test)
var terrace := 0.0                  # how far west of the front the terrace goes, before the west door (0: the street leaves it no room)
var lamps: Array = []               # where the terrace's lamp posts stand, on the map (the self-test)
var stair: Array = []               # the head and the foot of the steps down to the street, on the map (the self-test)
var _streets: Array = []            # the stretches of street round it
var _edge: Array = []               # the terrace's west edge from north to south, on the plan: Vector2(x, z)
var _zs := 0.0                      # ...its south edge
var _zr0 := 0.0                     # ...and the mouth of the steps in the west edge: from this z to _zr1
var _zr1 := 0.0
const T_KEEP := 1.4                 # how far off the drawn asphalt the terrace keeps (whoever strolls along a street goes 0.9 m off it)
const T_DEEP := 5.5                 # how far west of the front it goes at most
const WALL := 0.34                  # its wall: how thick, and how high its parapet stands over the floor
const PARAPET := 0.26

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # old brick, gone the colour of the earth: a pale buff next to the rubble's ochre, told from it by its courses (referencias/zona1/streetview/plaza_SO_iglesia_3_4.jpg)
			m = Tex.mat("brick_wall_003@1.15", Color(1.0, 1.17, 1.24))
		"rubble":           # the boxes of ochre rubble
			m = Tex.mat("stone_wall", Color(1.2, 1.1, 0.93))
		"zocalo":           # the foot of bigger, greyer stone
			m = Tex.mat("stone_wall@2.6", Color(1.12, 1.04, 0.9))
		"piedra":           # the pale stone of the doors' frames and of the mouldings
			m = _glow(Tex.mat("granular_concrete", Color(1.02, 0.96, 0.84), false), 0.1)
		"pizarra":          # slate (its UVs are in units of 1.6 m, like the tiles')
			var sm: StandardMaterial3D = Tex.mat("granite_tile_03", Color(0.34, 0.37, 0.43), true, 1.6)
			sm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = sm
		"losa":             # the terrace's flagstones, of all shapes
			m = Tex.mat("stone_wall@3.4", Color(0.74, 0.8, 0.95), true, 0.0)
		"adoquin":          # the setts of the terrace (the square's own: plaza.gd)
			m = Tex.mat("square_cobblestone", Color(0.98, 1.1, 1.45), true, 0.0)
		_:
			return super(key)
	_mats[key] = m
	return m

## the box that holds a ring of the map, in the church's own frame
func _in_frame(ring: Array, o: Vector2, u: Vector2, v: Vector2) -> Rect2:
	var r := Rect2()
	for i in range(0, ring.size() - 1, 2):
		var d := Vector2(float(ring[i]), float(ring[i + 1])) - o
		var q := Vector2(d.dot(u), d.dot(v))
		r = Rect2(q, Vector2.ZERO) if i == 0 else r.expand(q)
	return r

func build(world) -> void:
	W = world
	var c: Dictionary = MapData.church
	if c.is_empty() or not c.has("o"):
		return
	var o := Vector2(float(c["o"][0]), float(c["o"][1]))
	var u := Vector2(float(c["u"][0]), float(c["u"][1])).normalized()
	var v := Vector2(float(c["v"][0]), float(c["v"][1])).normalized()
	L = float(c["len"])
	D = float(c["wid"])
	var least := INF
	var named := false
	for part in c.get("parts", []):         # (the map names them: "tower" the bell tower, "crossing" the crossing and the chancel)
		if String(part.get("name", "")) == "tower":
			tw = _in_frame(part["ring"], o, u, v)
			named = true
		elif String(part.get("name", "")) == "crossing":
			hi = _in_frame(part["ring"], o, u, v)
	for part in ([] if named else c.get("parts", [])):      # (a map that does not: the smallest part is the tower, the one of two storeys the crossing)
		var r := _in_frame(part["ring"], o, u, v)
		if int(part.get("floors", 1)) >= 2:
			hi = r
		elif r.get_area() < least:
			least = r.get_area()
			tw = r
	nz0 = hi.position.y
	nz1 = tw.position.y
	tx0 = hi.position.x + 0.1
	tx1 = minf(tx0 + 9.9, L - 5.0)
	chx = hi.end.x
	step = minf(step, tx0 - 3.0)
	level = MapData.height(o + u * 13.0 + v * n_in)        # (the floor: the ground at the north door)
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(v.x, 0, v.y)), Vector3(o.x, level, o.y))
	W.add_child(self)
	var mid := spot(L / 2.0, D / 2.0)
	for s in MapData.segs:
		if s.a.distance_to(mid) < 90.0 or s.b.distance_to(mid) < 90.0:
			_streets.append(s)
	_plan_terrace()
	_west_part()
	_bell_tower()
	_high_part()
	_chapel_and_sacristy()
	_roofs()
	_terrace()
	home()
	_commit()
	# solid: the map keeps its plot as a block; these are for what stands over the block's edge and for the cars
	solid(Vector3(tx0 / 2.0, 3.0, (n_in + D - s_in) / 2.0), Vector3(tx0, 11.0, D - s_in - n_in))
	solid(Vector3((tx0 + tx1) / 2.0, 4.0, D / 2.0), Vector3(tx1 - tx0, 13.0, D))
	solid(Vector3((tx1 + L) / 2.0, 3.0, hi.end.y / 2.0), Vector3(L - tx1, 11.0, hi.end.y))
	solid(Vector3(tw.get_center().x, 6.0, tw.get_center().y), Vector3(tw.size.x, 17.0, tw.size.y))

# ---------------- its walls ----------------
## A wall of its masonry from a to b on the plan (its left end and its right one, from outside), y0 up to y1: brick,
## with boxes of rubble in rows between courses, bay by bay; a foot of stone where it stands on the ground; its
## cornice on top if `eave`. `holes` (Rect2 in the wall's own frame) are left open. Leaves the wall's frame set.
func _w(a: Vector2, b: Vector2, y0: float, y1: float, eave := true, holes: Array = []) -> float:
	var ln := face(a, b)
	var rows := _rows(maxf(y0, ZOC) + 0.3, y1 - (0.7 if eave else 0.25))
	var panels: Array = []
	if ln > 1.8:
		var bays := maxi(1, int(round(ln / 4.4)))
		for i in range(bays):
			panels.append_array(_panels(ln * i / bays + 0.38, ln * (i + 1) / bays - 0.38, rows))
	var over: Array = []
	for h: Rect2 in holes:
		over.append(h.grow(0.45))
	masonry(0.0, ln, y0, y1, holes, panels, "ladrillo", "rubble", over)
	if y0 < ZOC - 0.1:                  # (its foot of stone follows the ground, which rises towards the square)
		var t0 := ZOC + clampf(ground(a.x, a.y), 0.0, 1.6)
		var t1 := ZOC + clampf(ground(b.x, b.y), 0.0, 1.6)
		var cuts: Array = [0.0]             # (...and stops at a door: it was drawn across the three of them, over the foot of their leaves)
		for h: Rect2 in holes:
			if h.position.y < maxf(t0, t1):
				cuts.append(h.position.x)
				cuts.append(h.end.x)
		cuts.append(ln)
		for i in range(0, cuts.size(), 2):
			plinth(float(cuts[i]), float(cuts[i + 1]), lerpf(t0, t1, float(cuts[i]) / ln), lerpf(t0, t1, float(cuts[i + 1]) / ln), "zocalo", 0.05, y0)
	if eave:
		cornice(0.0, ln, y1, true, "ladrillo")
	return ln

## the gable over the wall just built (its frame still set): `ln` long, from y1 up to `apex`; rubble in a border of
## brick, a moulding of stone up each slope
func _gable(ln: float, y1: float, apex: float) -> void:
	pieces += 1
	tri(Vector3(0, y1, 0), Vector3(ln, y1, 0), Vector3(ln / 2.0, apex, 0), "ladrillo", Vector3(0, 0, 1))
	var k := 0.62                           # (the border, measured along the foot)
	var rise := (apex - y1) / (ln / 2.0)
	tri(Vector3(k * 1.6, y1 + 0.3, 0.012), Vector3(ln - k * 1.6, y1 + 0.3, 0.012), Vector3(ln / 2.0, apex - k * 1.2 * maxf(rise, 0.3) - 0.2, 0.012), "rubble", Vector3(0, 0, 1))
	for sg: float in [-1.0, 1.0]:
		var foot := Vector3(ln / 2.0 + sg * (ln / 2.0 + 0.25), y1 - 0.25 * rise + 0.04, 0.1)
		bar(foot, Vector3(ln / 2.0, apex + 0.08, 0.1), 0.34, 0.2, "piedra")
	box(-0.2, y1 - 0.02, 0.0, ln + 0.4, 0.14, 0.2, "piedra")

## an arched window drawn on the wall being built: its glass dark, a ring of stone round its head, a sill
func _arched_window(cx: float, sill: float, spring: float, r: float) -> void:
	arched(cx, sill, spring, r, 0.02, GLASS)
	ring(cx, spring, r, r + 0.16, 0.035, 0.0, "piedra")
	box(cx - r - 0.16, sill, 0.0, 0.16, spring - sill, 0.035, "piedra")
	box(cx + r, sill, 0.0, 0.16, spring - sill, 0.035, "piedra")
	box(cx - r - 0.22, sill - 0.12, 0.0, 2.0 * r + 0.44, 0.12, 0.09, "piedra")

## One of its three doors, in the hole left for it in the wall being built (cx: its middle): the frame of stone with
## its moulding, the two leaves of old wood with their studs, and at the head of each a white cross of eight points
## in a green ring.
func _door(cx: float) -> void:
	var hw := DOOR_W / 2.0
	var r := Rect2(cx - hw, 0.0, DOOR_W, DOOR_H)
	door_frame(r, 0.3, 0.07, "piedra")
	box(cx - hw - 0.38, DOOR_H + 0.3, 0.0, DOOR_W + 0.76, 0.1, 0.13, "piedra")          # the moulding over its lintel
	box(cx - hw - 0.3, DOWN, 0.0, DOOR_W + 0.6, 0.02 - DOWN, 0.3, "piedra")               # its step
	var back := -DEEP + 0.06
	box(cx - hw, 0.0, back - 0.06, DOOR_W, DOOR_H, 0.06, 0x6b4a2c)
	box(cx - 0.015, 0.0, back, 0.03, DOOR_H, 0.012, 0x3d2a18)
	for sg: float in [-1.0, 1.0]:
		var x0 := cx + (0.06 if sg > 0.0 else -hw + 0.07)
		var w := hw - 0.13
		for row: Array in [[0.12, 0.95], [1.2, 1.05]]:              # the two panels of each leaf, studded
			box(x0, float(row[0]), back, w, float(row[1]), 0.02, 0x7a5633)
			studs(x0 + 0.06, x0 + w - 0.06, float(row[0]) + 0.1, float(row[0]) + float(row[1]) - 0.1, back + 0.02, 4, 3, 0x2e2a26)
		var mid := Vector2(x0 + w / 2.0, 2.72)                      # the head: the cross in its ring
		box(x0, 2.38, back, w, 0.7, 0.02, 0x7a5633)
		slab(oval(mid.x, mid.y, 0.3, 0.3, 20), back + 0.032, 0.012, 0x2f6b4f)
		slab(oval(mid.x, mid.y, 0.235, 0.235, 20), back + 0.036, 0.0, 0x7a5633)
		var star := PackedVector2Array()
		for i in range(16):
			var ang := TAU * i / 16.0
			var rr := 0.2 if i % 2 == 0 else 0.07
			star.append(mid + Vector2(sin(ang), cos(ang)) * rr)
		slab(star, back + 0.04, 0.0, 0xf2efe6)

## A door's place on the plan and the way out of it: noted for the self-test, and, where the ground before it lies
## under the floor, the steps down to it (drawn in the wall's frame, the door's middle at cx) with the slope whoever
## walks takes them by -- if the map leaves them room.
func _note_door(cx: float, x: float, z: float, out: Vector2, steps := true) -> void:
	doors.append(spot(x + out.x, z + out.y))
	if not steps:
		return
	var drop := -ground(x + out.x * 1.6, z + out.y * 1.6)
	var n := clampi(int(ceil((drop - 0.04) / 0.17)) - 1, 0, 8)
	var run := 0.3 * (n + 1)
	if n < 1 or _room(x, z, out, run + 1.0, 0.4) < run + 0.5:
		return
	var rise := drop / (n + 1)
	for k in range(1, n + 1):
		box(cx - DOOR_W / 2.0 - 0.3, DOWN, 0.3 * k, DOOR_W + 0.6, 0.02 - k * rise - DOWN, 0.3, "piedra")
	var uphill := (spot(x, z) - spot(x + out.x, z + out.y)).normalized()
	MapData.decks.append({"o": spot(x + out.x * run / 2.0, z + out.y * run / 2.0), "ax": uphill, "half": run / 2.0 + 0.2, "wide": DOOR_W / 2.0 + 0.3, "top": level, "ramp": run, "low": level - drop})
	yard.append(spot(x + out.x * run, z + out.y * run))

## The west part: the nave between its two aisles, and the west front.
func _west_part() -> void:
	var door_x := step - 3.1            # the north and south doors, along the nave
	# the north aisle: its west end, its long wall with the north door, the step where the east part comes out
	_w(Vector2(0, n_in), Vector2(0, nz0), DOWN, AISLE_H)
	var ln := _w(Vector2(step, n_in), Vector2(0, n_in), DOWN, AISLE_H, true, [Rect2(step - door_x - DOOR_W / 2.0, 0.0, DOOR_W, DOOR_H)])
	_door(step - door_x)
	_note_door(step - door_x, door_x, n_in, Vector2(0, -1))
	box(ln - 9.4, 3.9, 0.0, 0.5, 0.9, 0.02, GLASS)      # (a small window towards its west end)
	stone_frame(Rect2(ln - 9.4, 3.9, 0.5, 0.9), 0.1, 0.04, "piedra")
	_w(Vector2(step, 0), Vector2(step, n_in), DOWN, AISLE_H)
	_w(Vector2(tx0, 0), Vector2(step, 0), DOWN, AISLE_H)
	# the south aisle, from the bell tower east: its wall with the south door, its step
	_w(Vector2(tw.end.x, D - s_in), Vector2(step, D - s_in), DOWN, AISLE_H, true, [Rect2(door_x - tw.end.x - DOOR_W / 2.0, 0.0, DOOR_W, DOOR_H)])
	_door(door_x - tw.end.x)
	_note_door(door_x - tw.end.x, door_x, D - s_in, Vector2(0, 1), terrace <= 0.0)
	_w(Vector2(step, D - s_in), Vector2(step, D), DOWN, AISLE_H)
	_w(Vector2(step, D), Vector2(tx0, D), DOWN, AISLE_H)
	# the nave over the aisles' roofs
	_w(Vector2(tx0, nz0), Vector2(0, nz0), AISLE_TOP - 0.1, NAVE_H)
	_w(Vector2(tw.end.x, nz1), Vector2(tx0, nz1), AISLE_TOP - 0.1, NAVE_H)
	# the west front: the door, the twin window in its gable
	var front := nz1 - nz0
	_w(Vector2(0, nz0), Vector2(0, nz1), DOWN, NAVE_H, false, [Rect2(front / 2.0 - DOOR_W / 2.0, 0.0, DOOR_W, DOOR_H)])
	_door(front / 2.0)
	_note_door(front / 2.0, 0.0, (nz0 + nz1) / 2.0, Vector2(-1, 0), terrace <= 0.0)
	_gable(front, NAVE_H, NAVE_RIDGE)
	for sg: float in [-1.0, 1.0]:
		_arched_window(front / 2.0 + sg * 0.34, NAVE_H + 0.5, NAVE_H + 0.95, 0.24)
	for sx: float in [0.0, front - 0.6]:      # the brick piers at its two ends
		box(sx, DOWN, 0.0, 0.6, NAVE_H - DOWN, 0.07, "ladrillo")

## The bell tower, at the south end of the west front.
func _bell_tower() -> void:
	var c := [Vector2(tw.position.x, tw.position.y), Vector2(tw.position.x, tw.end.y), Vector2(tw.end.x, tw.end.y), Vector2(tw.end.x, tw.position.y)]
	for k in range(4):                  # west, south, east, north
		var a: Vector2 = c[k]
		var b: Vector2 = c[(k + 1) % 4]
		var from := DOWN if k < 2 else AISLE_H - 0.3
		var ln := _w(a, b, from, BELL_BAND, false)
		box(-0.08, BELL_BAND, 0.0, ln + 0.16, 0.22, 0.1, "piedra")                  # the band under the belfry
		var hole := Rect2(ln / 2.0 - 0.6, BELL_BAND + 1.0, 1.2, 1.6)
		masonry(0.0, ln, BELL_BAND + 0.22, BELL_H, [hole], [Rect2(0.45, BELL_BAND + 0.6, ln - 0.9, 0.3)], "ladrillo", "rubble", [hole.grow(0.5)])
		cornice(0.0, ln, BELL_H, true, "ladrillo")
		box(hole.position.x, hole.position.y, -DEEP - 0.02, hole.size.x, hole.size.y, 0.02, 0x15171b)      # the dark of the belfry
		box(hole.position.x - 0.1, hole.position.y - 0.1, 0.0, hole.size.x + 0.2, 0.1, 0.08, "piedra")
		for sg: float in [-1.0, 1.0]:       # the head of the opening: its two shoulders make it an arch
			tri(Vector3(ln / 2.0 + sg * 0.6, hole.end.y, 0.004), Vector3(ln / 2.0 + sg * 0.6, hole.end.y - 0.5, 0.004), Vector3(ln / 2.0 + sg * 0.22, hole.end.y, 0.004), "ladrillo", Vector3(0, 0, 1))
		drum(Vector3(ln / 2.0, hole.position.y + 0.42, -0.2), 0.3, 0.16, 0.42, 0x6a5836, 10)         # its bell, under its yoke
		drum(Vector3(ln / 2.0, hole.position.y + 0.84, -0.2), 0.16, 0.08, 0.12, 0x6a5836, 10)
		box(ln / 2.0 - 0.5, hole.position.y + 0.96, -0.26, 1.0, 0.14, 0.12, 0x3d2a18)
		if k == 0:
			box(ln / 2.0 - 0.1, 6.2, 0.0, 0.2, 0.7, 0.02, GLASS)            # (the slit that lights its stair)
	home()
	var apex := _hip(tw.position.x, tw.end.x, tw.position.y, tw.end.y, BELL_H, 1.25, EAVE)
	bell_top = apex.y
	drum(apex + Vector3(0.3, -0.12, -0.2), 0.75, 0.62, 0.3, 0x6b5a3e, 9)        # the storks' nest
	drum(apex + Vector3(0.3, 0.18, -0.2), 0.58, 0.66, 0.12, 0x80704f, 9)

## The transept, the tower over the crossing, and the chancel with its gable to the square.
func _high_part() -> void:
	var arm := tx1 - tx0
	# the north arm: its gable and window; its sides over the aisle's roof and the chapel's
	_w(Vector2(tx1, 0), Vector2(tx0, 0), DOWN, HIGH_H)
	_gable(arm, HIGH_H, HIGH_RIDGE)
	_arched_window(arm / 2.0, 5.2, 6.9, 0.55)
	_w(Vector2(tx0, 0), Vector2(tx0, nz0), AISLE_H - 0.3, HIGH_H)
	_w(Vector2(tx0, nz0), Vector2(tx0, nz1), NAVE_H - 0.2, HIGH_H)        # (what shows of it over the nave's roof)
	_w(Vector2(tx1, nz0), Vector2(tx1, 0), CHAPEL_H - 0.3, HIGH_H)
	# the south arm
	_w(Vector2(tx0, D), Vector2(tx1, D), DOWN, HIGH_H)
	_gable(arm, HIGH_H, HIGH_RIDGE)
	_arched_window(arm / 2.0, 5.2, 6.9, 0.55)
	_w(Vector2(tx0, nz1), Vector2(tx0, D), AISLE_H - 0.3, HIGH_H)
	_w(Vector2(tx1, D), Vector2(tx1, hi.end.y), DOWN, HIGH_H)
	_w(Vector2(tx1, hi.end.y), Vector2(tx1, nz1), SACR_H - 0.3, HIGH_H)
	# the chancel: its sides over the chapel and the sacristy, and its gable to the square with its small white plaque
	_w(Vector2(chx, nz0), Vector2(tx1, nz0), CHAPEL_H - 0.3, HIGH_H)
	_w(Vector2(tx1, nz1), Vector2(chx, nz1), SACR_H - 0.3, HIGH_H)
	var end := _w(Vector2(chx, nz1), Vector2(chx, nz0), DOWN, HIGH_H)
	_gable(end, HIGH_H, HIGH_RIDGE)
	box(end / 2.0 - 0.3, 4.9, 0.0, 0.6, 0.75, 0.03, 0xe8e4d8)
	# the tower over the crossing: square, on the nave's own width
	var side := nz1 - nz0
	var mx := (tx0 + tx1) / 2.0
	var c := [Vector2(mx - side / 2.0, nz0), Vector2(mx - side / 2.0, nz1), Vector2(mx + side / 2.0, nz1), Vector2(mx + side / 2.0, nz0)]
	for k in range(4):
		_w(c[k], c[(k + 1) % 4], HIGH_H + 0.6, CIMB_H)
	home()
	ridge_hex = 0x3c4048
	var apex := _hip(mx - side / 2.0, mx + side / 2.0, nz0, nz1, CIMB_H, CIMB_TOP - CIMB_H, EAVE, 0.0, "pizarra")
	ball(apex + Vector3(0, 0.1, 0), 0.16, 0x3c4048, 1.0, 8, 5)
	bar(apex, apex + Vector3(0, 1.75, 0), 0.05, 0.05, IRON_BLACK)               # the cross, and its vane under it
	bar(apex + Vector3(-0.32, 1.35, 0), apex + Vector3(0.32, 1.35, 0), 0.05, 0.05, IRON_BLACK)
	bar(apex + Vector3(0, 0.7, -0.3), apex + Vector3(0, 0.7, 0.36), 0.03, 0.03, IRON_BLACK)
	tri(apex + Vector3(0, 0.62, 0.36), apex + Vector3(0, 0.78, 0.36), apex + Vector3(0, 0.7, 0.52), IRON_BLACK, Vector3(1, 0, 0))
	tri(apex + Vector3(0, 0.62, 0.36), apex + Vector3(0, 0.7, 0.52), apex + Vector3(0, 0.78, 0.36), IRON_BLACK, Vector3(-1, 0, 0))
	top = apex.y + 1.75

## The low chapel at the chancel's north corner, and the sacristy on its south side.
func _chapel_and_sacristy() -> void:
	var cz := minf(nz0 + 1.65, D)       # how far south the chapel comes: a little across the chancel's gable
	_w(Vector2(L, 0), Vector2(tx1, 0), DOWN, CHAPEL_H)
	var east := _w(Vector2(L, cz), Vector2(L, 0), DOWN, CHAPEL_H)
	var sill := 1.5 + clampf(ground(L + 0.5, cz / 2.0), 0.0, 1.2)       # (the ground is higher at this end than the floor)
	box(east / 2.0 - 0.4, sill, 0.0, 0.8, 1.1, 0.02, GLASS)             # its barred window
	stone_frame(Rect2(east / 2.0 - 0.4, sill, 0.8, 1.1), 0.1, 0.04, "piedra")
	grille(Rect2(east / 2.0 - 0.4, sill, 0.8, 1.1), 0.1, IRON_BLACK)
	_w(Vector2(chx, cz), Vector2(L, cz), DOWN, CHAPEL_H)
	_w(Vector2(tx1, hi.end.y), Vector2(chx, hi.end.y), DOWN, SACR_H)
	_w(Vector2(chx, hi.end.y), Vector2(chx, nz1), DOWN, SACR_H)
	home()

# ---------------- its roofs ----------------
func _roofs() -> void:
	home()
	ridge_hex = 0xa8623f
	var mid := (nz0 + nz1) / 2.0
	# the nave: two slopes of tile from the west gable to the transept
	var in_x := tx0 + 2.2               # (they run on under the transept's roof, which is higher)
	roof([Vector3(-0.12, NAVE_H, nz0 - EAVE), Vector3(in_x, NAVE_H, nz0 - EAVE), Vector3(in_x, NAVE_RIDGE, mid), Vector3(-0.12, NAVE_RIDGE, mid)])
	roof([Vector3(-0.12, NAVE_H, nz1 + EAVE), Vector3(in_x, NAVE_H, nz1 + EAVE), Vector3(in_x, NAVE_RIDGE, mid), Vector3(-0.12, NAVE_RIDGE, mid)])
	ridge(Vector3(0, NAVE_RIDGE, mid), Vector3(in_x, NAVE_RIDGE, mid))
	# the aisles: each a slope up to the nave's wall, wider where the east part steps out
	roof([Vector3(-EAVE, AISLE_H, n_in - EAVE), Vector3(step, AISLE_H, n_in - EAVE), Vector3(step, AISLE_TOP, nz0), Vector3(-EAVE, AISLE_TOP, nz0)])
	roof([Vector3(step - EAVE, AISLE_H, -EAVE), Vector3(tx0, AISLE_H, -EAVE), Vector3(tx0, AISLE_TOP, nz0), Vector3(step - EAVE, AISLE_TOP, nz0)])
	roof([Vector3(tw.end.x, AISLE_H, D - s_in + EAVE), Vector3(step, AISLE_H, D - s_in + EAVE), Vector3(step, AISLE_TOP, nz1), Vector3(tw.end.x, AISLE_TOP, nz1)])
	roof([Vector3(step - EAVE, AISLE_H, D + EAVE), Vector3(tx0, AISLE_H, D + EAVE), Vector3(tx0, AISLE_TOP, nz1), Vector3(step - EAVE, AISLE_TOP, nz1)])
	# the transept, from gable to gable, and the chancel: slate
	var mx := (tx0 + tx1) / 2.0
	roof([Vector3(tx0 - EAVE, HIGH_H, -0.12), Vector3(tx0 - EAVE, HIGH_H, D + 0.12), Vector3(mx, HIGH_RIDGE, D + 0.12), Vector3(mx, HIGH_RIDGE, -0.12)], "pizarra")
	roof([Vector3(tx1 + EAVE, HIGH_H, -0.12), Vector3(tx1 + EAVE, HIGH_H, D + 0.12), Vector3(mx, HIGH_RIDGE, D + 0.12), Vector3(mx, HIGH_RIDGE, -0.12)], "pizarra")
	roof([Vector3(tx1, HIGH_H, nz0 - EAVE), Vector3(chx + 0.12, HIGH_H, nz0 - EAVE), Vector3(chx + 0.12, HIGH_RIDGE, mid), Vector3(tx1, HIGH_RIDGE, mid)], "pizarra")
	roof([Vector3(tx1, HIGH_H, nz1 + EAVE), Vector3(chx + 0.12, HIGH_H, nz1 + EAVE), Vector3(chx + 0.12, HIGH_RIDGE, mid), Vector3(tx1, HIGH_RIDGE, mid)], "pizarra")
	for q: Array in [[Vector3(mx, HIGH_RIDGE, 0), Vector3(mx, HIGH_RIDGE, D)], [Vector3(tx1, HIGH_RIDGE, mid), Vector3(chx, HIGH_RIDGE, mid)]]:
		bar(q[0] + Vector3(0, 0.03, 0), q[1] + Vector3(0, 0.03, 0), 0.26, 0.1, 0x3c4048)
	# the chapel: three slopes of tile against the chancel and the transept; the sacristy: one, against the chancel
	var cz := minf(nz0 + 1.65, D)
	var cm := Vector3(tx1 + 0.2, CHAPEL_H + 1.7, nz0)
	roof([Vector3(tx1, CHAPEL_H, -EAVE), Vector3(L + EAVE, CHAPEL_H, -EAVE), Vector3(chx, cm.y, nz0), cm])
	roof([Vector3(L + EAVE, CHAPEL_H, -EAVE), Vector3(L + EAVE, CHAPEL_H, cz + EAVE), Vector3(chx, cm.y, nz0)])
	roof([Vector3(L + EAVE, CHAPEL_H, cz + EAVE), Vector3(chx, CHAPEL_H, cz + EAVE), Vector3(chx, cm.y, nz0)])
	ridge(Vector3(L + EAVE, CHAPEL_H, -EAVE), Vector3(chx, cm.y, nz0))
	ridge(Vector3(L + EAVE, CHAPEL_H, cz + EAVE), Vector3(chx, cm.y, nz0))
	roof([Vector3(tx1, SACR_H, hi.end.y + EAVE), Vector3(chx + EAVE, SACR_H, hi.end.y + EAVE), Vector3(chx + EAVE, SACR_H + 1.2, nz1), Vector3(tx1, SACR_H + 1.2, nz1)])

# ---------------- the terrace it stands on ----------------
## how far a spot (in its own frame) is from the asphalt of the nearest street as it is drawn (narrower than the
## street's nominal width where the fronts close in)
func _asphalt(x: float, z: float) -> float:
	var p := spot(x, z)
	var best := 99.0
	for s in _streets:
		best = minf(best, MapData.seg_point(s, p).distance_to(p) - MapData.fitted_hw(s))
	return best

## how far from (x, z) the way `dir` goes before it comes within `keep` of a street's asphalt, up to `most`
func _room(x: float, z: float, dir: Vector2, most: float, keep: float) -> float:
	var d := 0.0
	while d < most:
		if _asphalt(x + dir.x * (d + 0.1), z + dir.y * (d + 0.1)) < keep:
			break
		d += 0.1
	return d

## Where the terrace goes: west of the front as far as T_DEEP, keeping T_KEEP off the asphalt of the Cuesta de la
## Iglesia, which runs past under it; round the bell tower; along the south side as far as the aisle's wall goes.
## `_edge` is its west edge from north to south, the mouth of the steps in it from _zr0 to _zr1, by the tower. None
## (terrace = 0) where the streets leave it no room.
func _plan_terrace() -> void:
	terrace = 0.0
	_edge.clear()
	_zs = D + 2.5
	_zr0 = tw.end.y - 4.4               # (five metres wide, before the bell tower)
	_zr1 = tw.end.y + 0.6
	for x: float in [-2.0, 2.0, 6.0, 10.0, 14.0, step + 1.5]:
		if _asphalt(x, _zs) < T_KEEP:
			return
	var zz: Array = []
	var n := int(ceil((_zr0 - n_in) / 2.5))
	for i in range(n + 1):
		zz.append(lerpf(n_in, _zr0, float(i) / n))
	zz.append(_zr1)
	zz.append(_zs)
	for z: float in zz:
		var deep := _room(0.0, z, Vector2(-1, 0), T_DEEP, T_KEEP)
		if deep < 1.6:
			_edge.clear()
			return
		_edge.append(Vector2(-deep, z))
	var mouth := minf(-_edge[n].x, -_edge[n + 1].x)        # (the mouth of the steps is square to the front)
	_edge[n] = Vector2(-mouth, _zr0)
	_edge[n + 1] = Vector2(-mouth, _zr1)
	terrace = _room(0.0, (nz0 + nz1) / 2.0, Vector2(-1, 0), T_DEEP, T_KEEP)
	if terrace < 2.4 or mouth < 3.6:
		terrace = 0.0
		_edge.clear()

## an iron railing along the edge from a to b (on the plan), its foot at y0
func _railing(a: Vector2, b: Vector2, y0 := 0.0) -> void:
	var ln := a.distance_to(b)
	if ln < 0.4:
		return
	var n := maxi(1, int(round(ln / 1.9)))
	for i in range(n + 1):
		var p := a.lerp(b, float(i) / n)
		bar(Vector3(p.x, y0, p.y), Vector3(p.x, y0 + 1.02, p.y), 0.05, 0.05, IRON_BLACK)
		yard.append(spot(p.x, p.y))
	for y: float in [0.1, 0.9]:
		bar(Vector3(a.x, y0 + y, a.y), Vector3(b.x, y0 + y, b.y), 0.035, 0.035, IRON_BLACK)
	var bars := int(ln / 0.14)
	for i in range(1, bars):
		var p := a.lerp(b, float(i) / bars)
		bar(Vector3(p.x, y0 + 0.1, p.y), Vector3(p.x, y0 + 0.98, p.y), 0.016, 0.016, IRON_BLACK)
	var mid := (a + b) / 2.0
	var d := (b - a).normalized()
	solid(Vector3(mid.x, y0 + 0.5, mid.y), Vector3(ln, 1.0, 0.12), atan2(-d.y, d.x))

## A flight of steps of setts, each with its edge of `nose` (stone, or painted), from the edge a-b of the floor (a: its
## left end from below) down and out to the ground `fall` under it, in `n` risers; whoever walks takes it as a slope.
## Returns how far out it runs.
func _flight(a: Vector2, b: Vector2, n: int, tread: float, fall: float, foot: float, nose = "piedra") -> float:
	var wide := face(a, b)
	var rise := fall / n
	for k in range(n):
		if k > 0:
			box(0.0, foot, (k - 1) * tread, wide, -k * rise - foot, tread, "adoquin")
		box(-0.004, -k * rise - 0.09, k * tread - 0.12, wide + 0.008, 0.094, 0.124, nose)
	home()
	var out := Vector2(-(b - a).normalized().y, (b - a).normalized().x)
	var run := tread * (n - 1)
	var a1 := a + out * run
	var b1 := b + out * run             # (solid a hand under its steps: for the cars, and nobody's feet catch on it)
	_hull([Vector3(a.x, -0.25, a.y), Vector3(b.x, -0.25, b.y), Vector3(a1.x, -fall - 0.25, a1.y), Vector3(b1.x, -fall - 0.25, b1.y),
		Vector3(a.x, foot, a.y), Vector3(b.x, foot, b.y), Vector3(a1.x, foot, a1.y), Vector3(b1.x, foot, b1.y)])
	var mid := (a + b) / 2.0
	var head := spot(mid.x, mid.y)
	var tail := spot(mid.x + out.x * run, mid.y + out.y * run)
	MapData.decks.append({"o": (head + tail) / 2.0, "ax": (head - tail).normalized(), "half": run / 2.0 + 0.2, "wide": wide / 2.0, "top": level, "ramp": run, "low": level - fall})
	yard.append(spot(mid.x + out.x * (run + 0.2), mid.y + out.y * (run + 0.2)))
	return run

## a lamp post of the terrace: a column of iron, its lantern of four panes
func _lamp(x: float, z: float) -> void:
	var lamp := Vector3(x, 0.0, z)
	drum(lamp, 0.16, 0.12, 0.55, IRON_BLACK, 10)
	drum(lamp + Vector3(0, 0.55, 0), 0.06, 0.045, 2.75, IRON_BLACK, 8)
	drum(lamp + Vector3(0, 3.3, 0), 0.06, 0.14, 0.12, IRON_BLACK, 8)
	cbox(lamp + Vector3(0, 3.66, 0), Vector3(0.26, 0.46, 0.26), 0xfff1c4)
	drum(lamp + Vector3(0, 3.89, 0), 0.26, 0.04, 0.2, IRON_BLACK, 8)
	solid(lamp + Vector3(0, 2.0, 0), Vector3(0.3, 4.0, 0.3))
	yard.append(spot(x, z))
	lamps.append(spot(x, z))
	W.lamp_spots.append(transform * (lamp + Vector3(0, 3.66, 0)))

## The church stands over the falling ground on its terrace: a floor of flagstones level with its own -- a band of
## setts along its west edge --, west of the front, round the bell tower and along the south side, on a wall of rubble
## that comes up into a low parapet with a coping of stone and an iron railing on it. In a mouth of the wall before
## the tower, between two walls, the steps down to the street at the corner of the Calle Tercia; at the east end of the
## south side, a step or two down to the ground. A lamp post by the railing north of the steps and another at the
## terrace's north end.
func _terrace() -> void:
	home()
	if terrace <= 0.0:
		return
	var n := _edge.size() - 3           # (the edge's point at the north side of the steps' mouth)
	var mouth: float = -_edge[n].x
	var low := 0.0                      # how far under the floor the ground is, at its lowest round the terrace
	for e: Vector2 in _edge:
		low = minf(low, ground(e.x - 0.5, e.y))
	low = minf(low, ground(_edge[-1].x, _zs + 0.5))
	var foot := low - 0.6
	# the steps in their mouth: as many as the fall there asks for, their head as far in as they run
	var fall := -ground(-mouth - 0.3, (_zr0 + _zr1) / 2.0)
	var risers := clampi(int(ceil(fall / 0.19)), 2, 14)             # (wide and easy, of deep treads, the edge of each painted blue: from the Calle Tercia, Dec 2013)
	var tread := clampf((mouth - 2.0) / (risers - 1), 0.3, 0.65)
	var head := -mouth + tread * (risers - 1)
	_flight(Vector2(head, _zr0), Vector2(head, _zr1), risers, tread, fall, foot, 0x4a6fae)
	stair = [spot(head + 0.4, (_zr0 + _zr1) / 2.0), spot(-mouth - 0.4, (_zr0 + _zr1) / 2.0)]
	# ...and the step or two at the east end of the south side
	var east := -ground(step + 0.6, (D + _zs) / 2.0)
	var down := clampi(int(ceil(east / 0.17)), 1, 6)
	if down >= 2:
		_flight(Vector2(step, _zs - WALL), Vector2(step, D), down, 0.32, east, foot)
	# the floor, in pieces with no dent in them: flags, and a band of setts along the west edge
	var parts: Array = []
	for i in range(_edge.size() - 1):
		var a: Vector2 = _edge[i]
		var b: Vector2 = _edge[i + 1]
		if i == n:
			parts.append(PackedVector2Array([Vector2(head, a.y), Vector2(0.12, a.y), Vector2(0.12, b.y), Vector2(head, b.y)]))
			flat(parts[-1], 0.0, "losa")
		else:
			parts.append(PackedVector2Array([a, Vector2(0.12, a.y), Vector2(0.12, b.y), b]))
			flat(PackedVector2Array([a, a + Vector2(1.0, 0), b + Vector2(1.0, 0), b]), 0.0, "adoquin")
			flat(PackedVector2Array([a + Vector2(1.0, 0), Vector2(0.12, a.y), Vector2(0.12, b.y), b + Vector2(1.0, 0)]), 0.0, "losa")
	parts.append(PackedVector2Array([Vector2(0.12, tw.end.y), Vector2(tw.end.x, tw.end.y), Vector2(tw.end.x, _zs), Vector2(0.12, _zs)]))
	flat(parts[-1], 0.0, "losa")
	parts.append(PackedVector2Array([Vector2(tw.end.x, D - s_in), Vector2(step, D - s_in), Vector2(step, _zs), Vector2(tw.end.x, _zs)]))
	flat(parts[-1], 0.0, "losa")
	for part: PackedVector2Array in parts:
		var hull: Array = []            # (solid under its floor: nobody walks in under it, no car drives in)
		for q in part:
			hull.append(Vector3(q.x, -0.06, q.y))
			hull.append(Vector3(q.x, foot, q.y))
		_hull(hull)
		MapData.decks.append(_poly_deck(part, level))
	# the wall that holds it, up into its parapet, with its coping and its railing: the north end, the west edge on
	# both sides of the steps' mouth, the two sides of the mouth, the south edge
	var walls: Array = [[Vector2(0.0, n_in), _edge[0]]]
	for i in range(_edge.size() - 1):
		if i != n:
			walls.append([_edge[i], _edge[i + 1]])
	walls.append([Vector2(-mouth, _zr0), Vector2(head, _zr0)])
	walls.append([Vector2(head, _zr1), Vector2(-mouth, _zr1)])
	walls.append([_edge[-1], Vector2(step, _zs)])
	for w: Array in walls:
		var ln := face(w[0], w[1])
		box(0.0, foot, -WALL, ln, PARAPET - foot, WALL, "zocalo")
		box(-0.04, PARAPET, -WALL - 0.04, ln + 0.08, 0.07, WALL + 0.08, "piedra")
	home()
	for w: Array in walls:
		var d: Vector2 = ((w[1] as Vector2) - (w[0] as Vector2)).normalized()
		var inn := Vector2(d.y, -d.x) * (WALL / 2.0)
		_railing((w[0] as Vector2) + inn, (w[1] as Vector2) + inn, PARAPET + 0.07)
	# its two lamp posts
	_lamp(-mouth + WALL + 0.5, _zr0 - 1.0)
	_lamp((_edge[0] as Vector2).x + WALL + 0.5, n_in + WALL + 0.7)
