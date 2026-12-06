extends "res://scripts/obra.gd"
## The water tower south-west of the town, "la torre del depósito del agua" in the game (the user, 29 November 2026, with
## a photograph of it from the south-west: «La torre ortogonal (que llamaremos la torre del depósito del agua)»;
## referencias/torre_agua/).
##
## Where it stands is Catastro's (parcel 45088A08300089, part 1: a ring 6.5 m across centred here), by the road to the
## hermitage of Valdehierro: 111 m past the map's south edge. As the Osborne bull (toro.gd), it is seen from the town
## and nobody walks up to it in a normal game; it is built whole and solid all the same, so that a zone there one day
## (zonas.gd) would need nothing redone.
##
## What it is (the user's photograph for its south-west side and its proportions; Street View, November 2024, from the
## road east, north-east and south-south-west of it for the rest): an eight-sided white tower, 6 m across its flats,
## a band of terracotta paint down each of its eight edges and round it at each floor; four floors of windows in
## terracotta frames, on alternate faces floor by floor (the faces that look north, east, south and west have theirs on
## the first and third, the other four on the second and fourth); a blue door on the face that looks north-east; then
## it widens to the tank, 7.9 m across, a round light in a lobed frame on each face, under a low eight-sided roof of
## tiles with a lightning rod. Dishes and aerials hang by some windows, as they do.
##
## The water company: the real one's name and mark are a real brand and are not there. In the game it is called
## "Aguagestión" (the user, 29 November 2026: «En vez de gestagua que la empresa se llame aguagestión»): that name over
## an emblem of ours, three bands of water, on the two faces of the tank where the real one shows its own, and on the
## notice on the gate. Not there either: the tall guyed mast west of it and the pylon (not placed: seen once).
## Beside it, kept plain: the round covered tank of concrete north of it, the white shed with the blue door south-east
## of it (Catastro's part 3) and, south-west of it, the big covered reservoir from whose roof the user's photograph is
## taken (19 m in radius, sunk in the slope: its roof is hardly over the ground by the tower and two metres over it on
## its west side), with the valve house on its rim.
##
## Its enclosure (the user, the same day, on seeing the tower alone: «falta el muro de alrededor»): a low wall of
## brick with green posts, their heads bent out, and wire mesh; a blue gate of bars between two brick pillars, facing
## the road east of the tower. The side along the road is Street View's (November 2024); its west and south-west sides
## are traced from the line that shows in the aerial photograph (PNOA, tools/ign/torre_agua.jpg) and its north side,
## which closes on the round tank, is a guess: the same make all round. The two round tanks' places and sizes are the
## aerial photograph's too (Catastro has neither). Left out: two huts west of the round tank.

const WHERE := Vector2(-974.0, 2011.05)   # its middle, on the map (x east, z south)
const TURN := 6.0                   # degrees east of north that its "north" face looks (Street View: square to the road east of it at 96)
const A := 3.0                      # from its middle to the middle of a face: the shaft...
const A_TANK := 3.95                # ...and the tank
const BANDS := [3.9, 9.0, 13.9]     # the bands round it, floor by floor
const FLARE := 17.4                 # where it begins to widen
const TANK := 19.6                  # the tank's foot
const EAVES := 24.2
const APEX := 25.5
const ROD := 2.4                    # the lightning rod over that
const PROUD := 0.03                 # how far the painted bands stand out of the wall
const EDGE := 0.2                   # the band down each edge, on each of the two faces that meet there
const MITRE := 0.0124               # (PROUD * tan 22.5: what two bands need to meet at an edge)
const DOWN := -1.0                  # how far under the ground everything starts
const TEJA := 0xa8553a
const DOOR_BLUE := 0x2f5fa8
const DISH := 0xe6e6e2
const IRON_GREY := 0x5a5d61
const TANK_AT := Vector2(2.0, -20.65)   # the round tank's middle, from the tower's
const TANK_R := 10.0
const TANK_H := 3.9
const SHED := [Vector2(9.14, 8.34), Vector2(13.62, 11.5), Vector2(7.26, 20.45), Vector2(2.79, 17.28)]      # Catastro's part 3, from the tower's middle
const BIG_AT := Vector2(-21.3, 16.45)   # the big reservoir's middle, from the tower's
const BIG_R := 19.3
const BIG_TOP := 0.8                # its wall's top, over the tower's foot (the land falls west: two metres of wall there)
const PUMP := [Vector2(-17.83, 31.61), Vector2(-12.61, 30.23), Vector2(-10.77, 37.19), Vector2(-15.99, 38.57)]     # the valve house on its rim
const PUMP_TOP := 4.0
const POST_GREEN := 0x3d7a4c
const PLATE := 0xe9e9e4
const COMPANY := "AGUAGESTIÓN"      # the water company, in the game (the user's name for it)
const COMPANY_BLUE := 0x1f4f86
const GATE := [Vector2(21.0, 3.25), Vector2(19.8, 6.65)]      # the gate's two pillars: the north one, the south one
## the enclosure, in two runs: from the gate's north pillar to the round tank, and from the round tank's far side round
## the west and the south and back up the road to the gate's south pillar
const RUN_N := [Vector2(21.0, 3.25), Vector2(16.5, -7.05), Vector2(9.0, -13.65)]
const RUN_W := [Vector2(-2.95, -29.22), Vector2(-19.5, -29.55), Vector2(-30.0, -16.05), Vector2(-37.4, -2.95), Vector2(-45.5, 5.2), Vector2(-49.9, 14.55), Vector2(-47.4, 21.45), Vector2(-44.25, 28.95), Vector2(-39.9, 34.55), Vector2(-33.0, 41.45), Vector2(-27.4, 46.45), Vector2(-19.0, 53.45), Vector2(19.5, 9.95), Vector2(19.8, 6.65)]
const INSIDE := Vector2(-15.0, 8.0)  # a spot inside it that every stretch of it looks away from
const WALL_H := 0.5                 # the low wall
const WALL_T := 0.24
const FENCE_H := 2.0                # the mesh's top
const POST_GAP := 3.0
const TRIM := 0.16                  # how far short of a corner each stretch of wall stops: a brick pier stands there
const PILLAR := 2.3                 # the gate's pillars

var top := 0.0                      # how high over its foot its roof comes to (the self-test)
var fence := 0.0                    # how many metres of enclosure there are (the self-test)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"blanco":           # its white paint, and the shed's (the kit's own white lights itself a little: out on the dark plain that shone like a lamp at night)
			m = Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.95))
		"teja":             # the terracotta paint of its bands and frames
			m = Tex.mat("painted_plaster_wall", Color(0.6, 0.35, 0.26))
		"hormigon":         # the round tank: bare concrete gone beige
			m = Tex.mat("granular_concrete", Color(0.8, 0.76, 0.66))
		"betun":            # the reservoir's roof: sheets of bitumen
			m = Tex.mat("granular_concrete", Color(0.21, 0.22, 0.24))
		"malla":            # wire mesh
			var tm := StandardMaterial3D.new()
			tm.albedo_color = Color(0.5, 0.55, 0.5, 0.42)
			tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			tm.cull_mode = BaseMaterial3D.CULL_DISABLED
			tm.roughness = 0.9
			m = tm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	level = MapData.height(WHERE)
	transform = Transform3D(Basis.IDENTITY, Vector3(WHERE.x, level, WHERE.y))
	W.add_child(self)
	top = APEX
	for k in range(8):
		_shaft(k)
		_flare(k)
		_tank(k)
		_roof(k)
	home()
	bar(Vector3(0, APEX - 0.15, 0), Vector3(0, APEX + ROD, 0), 0.05, 0.05, IRON_GREY)
	_extras()
	_round_tank()
	_shed()
	_big_tank()
	_pump_house()
	_fence_run(RUN_N, false, false)
	_fence_run(RUN_W, false, false)
	_gate()
	home()
	_commit()
	_solid_things()

# ---------------- its eight faces ----------------
## which way face k looks, on the plan (0 north, 1 north-east ... 7 north-west)
func _n(k: int) -> Vector2:
	var b := deg_to_rad(TURN + 45.0 * k)
	return Vector2(sin(b), -cos(b))

## the frame of face k at this distance from the middle (x along it from its left end seen from outside, z out of it);
## how wide it is there
func _side(k: int, a: float) -> float:
	var n := _n(k)
	var d := Vector2(n.y, -n.x)
	var hw: float = a * tan(PI / 8.0)
	return face(n * a - d * hw, n * a + d * hw)

## the edge between face k and face k + 1, at this distance of the faces from the middle and this height
func _corner(k: int, a: float, y: float) -> Vector3:
	var b := deg_to_rad(TURN + 45.0 * k + 22.5)
	var r: float = a / cos(PI / 8.0)
	return Vector3(sin(b) * r, y, -cos(b) * r)

## the openings of face k of the shaft: [windows, ground window or null, door or null]
func _openings(k: int, w: float) -> Array:
	var mid: float = w / 2.0
	if k % 2 == 0:
		return [[Rect2(mid - 0.525, 10.0, 1.05, 1.5)], Rect2(mid - 0.75, 1.12, 1.5, 1.25), null]
	return [[Rect2(mid - 0.525, 5.2, 1.05, 1.4), Rect2(mid - 0.525, 15.5, 1.05, 1.5)], null, Rect2(mid - 0.475, 0.0, 0.95, 2.05) if k == 1 else null]

func _shaft(k: int) -> void:
	var w: float = _side(k, A)
	var op: Array = _openings(k, w)
	var holes: Array = []
	for r: Rect2 in op[0]:
		holes.append(r)
	if op[1] != null:
		holes.append(op[1])
	if op[2] != null:
		holes.append(op[2])
	masonry(0.0, w, DOWN, FLARE, holes, [], "blanco")
	# the bands: down each edge, round it at each floor, and the dado at its foot
	box(-MITRE, DOWN, 0.0, EDGE + MITRE, FLARE - DOWN, PROUD, "teja")
	box(w - EDGE, DOWN, 0.0, EDGE + MITRE, FLARE - DOWN, PROUD, "teja")
	for y: float in BANDS:
		box(EDGE, y - 0.15, 0.0, w - 2.0 * EDGE, 0.3, PROUD, "teja")
	if op[2] == null:
		box(EDGE, DOWN, 0.0, w - 2.0 * EDGE, 0.9 - DOWN, PROUD, "teja")
	else:
		var dr: Rect2 = op[2]
		box(EDGE, DOWN, 0.0, dr.position.x - 0.16 - EDGE, 0.9 - DOWN, PROUD, "teja")
		box(dr.end.x + 0.16, DOWN, 0.0, w - EDGE - dr.end.x - 0.16, 0.9 - DOWN, PROUD, "teja")
		door_frame(dr, 0.14, 0.045, "teja", 0.0)
		box(dr.position.x, dr.position.y, -DEEP, dr.size.x, dr.size.y, 0.05, DOOR_BLUE)
		box(dr.position.x + 0.3, 1.45, -DEEP + 0.05, 0.35, 0.3, 0.015, 0xe9ecef)      # (its small notice)
	for r: Rect2 in op[0]:
		stone_frame(r, 0.13, 0.045, "teja")
		window(r, 0x5a3c28, 0x1c2228, 1)
	if op[1] != null:
		var gr: Rect2 = op[1]
		stone_frame(gr, 0.13, 0.045, "teja")
		window(gr, 0x5a3c28, 0x1c2228, 1)
		grille(gr, 0.12)

## where it widens to the tank: a face leaning out, the bands of its two edges on it
func _flare(k: int) -> void:
	home()
	var n := _n(k)
	var l0 := _corner(k, A, FLARE)
	var r0 := _corner(k - 1, A, FLARE)
	var l1 := _corner(k, A_TANK, TANK)
	var r1 := _corner(k - 1, A_TANK, TANK)
	var nn := Vector3(n.x * (TANK - FLARE), -(A_TANK - A), n.y * (TANK - FLARE)).normalized()
	pieces += 1
	quad(l0, r0, r1, l1, "blanco", nn)
	var s := (r0 - l0).normalized()
	var lift := nn * PROUD
	quad(l0 - s * MITRE + lift, l0 + s * EDGE + lift, l1 + s * EDGE + lift, l1 - s * MITRE + lift, "teja", nn)
	quad(r0 - s * EDGE + lift, r0 + s * MITRE + lift, r1 + s * MITRE + lift, r1 - s * EDGE + lift, "teja", nn)

func _tank(k: int) -> void:
	var w: float = _side(k, A_TANK)
	masonry(0.0, w, TANK, EAVES, [], [], "blanco")
	box(-MITRE, TANK, 0.0, EDGE + MITRE, EAVES - 0.12 - TANK, PROUD, "teja")
	box(w - EDGE, TANK, 0.0, EDGE + MITRE, EAVES - 0.12 - TANK, PROUD, "teja")
	box(EDGE, TANK, 0.0, w - 2.0 * EDGE, 0.3, PROUD, "teja")
	# the cornice: a course standing out under the eaves, a row of teeth under it
	box(-0.05, EAVES - 0.12, 0.0, w + 0.1, 0.12, 0.12, "teja")
	var teeth := 9
	for i in range(teeth):
		box(EDGE + 0.06 + (w - 2.0 * EDGE - 0.26) * i / (teeth - 1.0), EAVES - 0.28, 0.0, 0.14, 0.16, 0.09, "teja")
	# its round light in a lobed frame
	var cx: float = w / 2.0
	var cy: float = TANK + 3.05
	slab(oval(cx, cy, 0.5, 0.5, 14), 0.04, 0.04, "teja")
	for q in [[0.0, 0.5], [0.0, -0.5], [0.5, 0.0], [-0.5, 0.0]]:
		box(cx + float(q[0]) - 0.1, cy + float(q[1]) - 0.1, 0.0, 0.2, 0.2, 0.055, "teja")
	slab(oval(cx, cy, 0.33, 0.33, 14), 0.07, 0.03, 0x15181c)
	if k == 3 or k == 5:        # the water company's board where the real one carries its own: the game's name for it over an emblem of ours, three bands of water
		box(cx - 0.55, TANK + 0.95, 0.0, 1.1, 0.95, 0.02, 0xeef1ee)
		var cols := [0x2f6fb0, 0x3a9a8a, 0x6aa84f]
		for i in range(3):
			box(cx - 0.42 + 0.1 * i, TANK + 1.02 + 0.2 * i, 0.02, 0.84 - 0.2 * i, 0.13, 0.015, cols[i])
		_text(COMPANY, Vector3(cx, TANK + 1.75, 0.034), 44, COMPANY_BLUE, 0.003)

## the eaves and the roof of tiles over face k
func _roof(k: int) -> void:
	home()
	var n := _n(k)
	var ae := A_TANK + 0.45
	var up := EAVES + 0.07
	pieces += 2
	quad(_corner(k, A_TANK + 0.12, EAVES), _corner(k - 1, A_TANK + 0.12, EAVES), _corner(k - 1, ae, EAVES), _corner(k, ae, EAVES), "teja", Vector3.DOWN)
	quad(_corner(k, ae, EAVES), _corner(k - 1, ae, EAVES), _corner(k - 1, ae, up), _corner(k, ae, up), "teja", Vector3(n.x, 0, n.y))
	roof([_corner(k, ae, up), _corner(k - 1, ae, up), Vector3(0, APEX, 0)])
	ridge(_corner(k, ae, up), Vector3(0, APEX, 0))

# ---------------- what hangs on it ----------------
## a dish before the wall being built, on its arm
func _dish(cx: float, cy: float, r: float) -> void:
	box(cx - 0.03, cy - 0.03, -DEEP + 0.1, 0.06, 0.06, 0.34 + DEEP - 0.1, IRON_GREY)      # (from the window it hangs before)
	var keep := _xf
	_xf = _xf * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(cx, cy, 0.34))
	drum(Vector3.ZERO, r, r * 0.86, 0.07, DISH, 12)
	_xf = keep

func _extras() -> void:
	# the dishes by the third-floor windows of the faces that look south and west, and by the fourth-floor one that looks south-west
	var w: float = _side(4, A)
	_dish(w / 2.0 + 0.35, 10.6, 0.42)
	w = _side(6, A)
	_dish(w / 2.0 - 0.35, 10.65, 0.4)
	w = _side(5, A)
	_dish(w / 2.0 - 0.38, 16.1, 0.38)
	for i in range(2):          # ...and two small panel aerials on a bracket beside it
		box(0.26 + 0.18 * i, 15.6, 0.1, 0.1, 0.62, 0.07, DISH)
	box(0.22, 15.86, 0.0, 0.34, 0.04, 0.12, IRON_GREY)      # (clear of the band down the edge and of the window's frame)
	# three panel aerials by the fourth-floor window that looks north-east
	w = _side(1, A)
	for i in range(3):
		box(w / 2.0 + 0.62 + 0.14 * i, 15.75, 0.1, 0.09, 0.7, 0.06, DISH)
	box(w / 2.0 + 0.67, 16.05, 0.0, 0.36, 0.04, 0.12, IRON_GREY)
	# the whip on its arm, out of the face that looks south
	w = _side(4, A)
	bar(Vector3(w - 0.45, 15.3, 0.0), Vector3(w - 0.45, 15.3, 1.1), 0.04, 0.04, IRON_GREY)
	bar(Vector3(w - 0.45, 15.3, 1.1), Vector3(w - 0.45, 18.6, 1.1), 0.03, 0.03, IRON_GREY)
	home()

# ---------------- beside it ----------------
## the round covered tank north of it: bare concrete, its lid a little wider, a ladder up its west side
func _round_tank() -> void:
	home()
	var g: float = ground(TANK_AT.x, TANK_AT.y)
	var foot := Vector3(TANK_AT.x, g + DOWN, TANK_AT.y)
	drum(foot, TANK_R, TANK_R, TANK_H - DOWN, "hormigon", 32)
	drum(foot + Vector3(0, TANK_H - DOWN - 0.08, 0), TANK_R + 0.12, TANK_R + 0.12, 0.2, "hormigon", 32)
	var lx: float = TANK_AT.x - TANK_R - 0.2
	for s in [-0.25, 0.25]:
		bar(Vector3(lx, g, TANK_AT.y + s), Vector3(lx, g + TANK_H + 1.1, TANK_AT.y + s), 0.04, 0.04, IRON_GREY)
	for i in range(13):
		bar(Vector3(lx, g + 0.35 + 0.3 * i, TANK_AT.y - 0.25), Vector3(lx, g + 0.35 + 0.3 * i, TANK_AT.y + 0.25), 0.025, 0.025, IRON_GREY)
	for s in [-0.25, 0.25]:     # ...its handrails on to the lid
		bar(Vector3(lx, g + TANK_H + 1.1, TANK_AT.y + s), Vector3(lx + 1.0, g + TANK_H + 1.1, TANK_AT.y + s), 0.04, 0.04, IRON_GREY)
		bar(Vector3(lx + 1.0, g + TANK_H + 0.1, TANK_AT.y + s), Vector3(lx + 1.0, g + TANK_H + 1.1, TANK_AT.y + s), 0.04, 0.04, IRON_GREY)

## the white shed south-east of it: four walls, a roof of tiles with its ridge along it, a blue sheet door in the end that looks at the road
func _shed() -> void:
	home()
	var mid := Vector2.ZERO
	for q: Vector2 in SHED:
		mid += q / SHED.size()
	var g: float = ground(mid.x, mid.y)
	var eave: float = g + 3.0
	var rise := 1.1
	ring_walls(SHED, g + DOWN, eave, "blanco")
	var e0: Vector2 = (SHED[0] + SHED[1]) / 2.0
	var e1: Vector2 = (SHED[2] + SHED[3]) / 2.0
	var r0 := Vector3(e0.x, eave + rise, e0.y)
	var r1 := Vector3(e1.x, eave + rise, e1.y)
	var c: Array = []
	for q: Vector2 in SHED:
		c.append(Vector3(q.x, eave, q.y))
	roof([c[1], c[2], r1, r0])
	roof([c[3], c[0], r0, r1])
	var along := (r1 - r0).normalized() * 0.03       # (a little past each gable: its ends are not in the gables' planes)
	ridge(r0 - along, r1 + along)
	var out0 := Vector3(e0.x - mid.x, 0, e0.y - mid.y).normalized()
	tri(c[0], c[1], r0, "blanco", out0)
	tri(c[2], c[3], r1, "blanco", -out0)
	face(SHED[1], SHED[0], g)
	var len0: float = (SHED[0] as Vector2).distance_to(SHED[1])
	box(len0 / 2.0 - 1.35, 0.0, 0.0, 2.7, 2.6, 0.04, DOOR_BLUE)
	home()

## the big covered reservoir south-west of it: a white wall with a terracotta line under its top, its roof of bitumen
## inside a white rim (the user's photograph is taken from that roof)
func _big_tank() -> void:
	home()
	var low: float = ground(BIG_AT.x - BIG_R, BIG_AT.y) - 1.0
	var mid := Vector3(BIG_AT.x, 0.0, BIG_AT.y)
	drum(mid + Vector3(0, low, 0), BIG_R, BIG_R, BIG_TOP - low, "blanco", 48)
	drum(mid + Vector3(0, BIG_TOP - 0.34, 0), BIG_R + PROUD, BIG_R + PROUD, 0.22, "teja", 48)
	drum(mid + Vector3(0, BIG_TOP - 0.2, 0), BIG_R - 0.28, BIG_R - 0.28, 0.24, "betun", 48)

## the valve house on the reservoir's rim: white, a terracotta band down each corner and round its top as the tower's,
## a flat roof, a window to the south and a blue door on to the reservoir's roof
func _pump_house() -> void:
	home()
	var low: float = ground(PUMP[3].x, PUMP[3].y) - 1.0
	ring_walls(PUMP, low, PUMP_TOP, "blanco", [], 0.0)
	var c: Array = []
	for p: Vector2 in PUMP:
		c.append(Vector3(p.x, PUMP_TOP, p.y))
	quad(c[0], c[1], c[2], c[3], "betun", Vector3.UP)
	for i in range(4):
		var w: float = face(PUMP[(i + 1) % 4], PUMP[i], 0.0)
		box(0.0, PUMP_TOP - 0.3, 0.0, w, 0.3, PROUD, "teja")
		for x in [0.0, w - 0.22]:
			box(x, low, 0.0, 0.22, PUMP_TOP - 0.3 - low, PROUD, "teja")
		if i == 2:      # (its south side)
			stone_frame(Rect2(w / 2.0 - 0.45, 1.95, 0.9, 1.1), 0.12, PROUD, "teja")
			box(w / 2.0 - 0.45, 1.95, 0.0, 0.9, 1.1, 0.012, 0x2b3036)
		elif i == 0:    # (its north side, on the roof)
			box(w / 2.0 - 0.45, BIG_TOP + 0.04, 0.0, 0.9, 2.0, 0.03, DOOR_BLUE)
	home()

# ---------------- its enclosure ----------------
## One run of the enclosure, from point to point: a low wall of brick that steps with the land, a brick pier where it
## turns, a green post every three metres with its head bent out, wire mesh from the wall up to the posts' elbows.
## (`pier_first`, `pier_last`: whether a pier stands at its two ends; not where it ends in a gate pillar or in a tank.)
func _fence_run(pts: Array, pier_first: bool, pier_last: bool) -> void:
	var last: int = pts.size() - 1
	for i in range(last):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var ln: float = a.distance_to(b)
		var d: Vector2 = (b - a) / ln
		var out := Vector2(-d.y, d.x)
		if out.dot((a + b) / 2.0 - INSIDE) < 0.0:
			out = -out
		fence += ln
		var n: int = maxi(1, int(round(ln / POST_GAP)))
		for j in range(n):
			var t0: float = ln * j / n
			var t1: float = ln * (j + 1) / n
			var p: Vector2 = a + d * t0
			var r: Vector2 = a + d * t1
			home()
			var gp: float = ground(p.x, p.y)
			var gr: float = ground(r.x, r.y)
			# the mesh, and the post at this stretch's far end (none at the run's two ends: a pillar or a tank is there)
			quad(Vector3(p.x, gp + WALL_H, p.y), Vector3(r.x, gr + WALL_H, r.y), Vector3(r.x, gr + FENCE_H, r.y), Vector3(p.x, gp + FENCE_H, p.y), "malla", Vector3(out.x, 0, out.y))
			if j < n - 1 or i < last - 1:
				_post(r, gr, out)
			# the wall under it, short of the corners
			var w0: float = t0 + (TRIM if (j == 0 and (i > 0 or pier_first)) else 0.0)
			var w1: float = t1 - (TRIM if (j == n - 1 and (i < last - 1 or pier_last)) else 0.0)
			var foot: float = minf(gp, gr) - 1.0
			face(a + d * w0, a + d * w1, 0.0)
			box(0.0, foot, -WALL_T / 2.0, w1 - w0, (gp + gr) / 2.0 + WALL_H - foot, WALL_T, "brick")
		home()
		if i < last - 1 or pier_last:
			var gb: float = ground(b.x, b.y)
			box(b.x - 0.25, gb - 1.0, b.y - 0.25, 0.5, WALL_H + 0.12 + 1.0, 0.5, "brick")
		if i == 0 and pier_first:
			var ga: float = ground(a.x, a.y)
			box(a.x - 0.25, ga - 1.0, a.y - 0.25, 0.5, WALL_H + 0.12 + 1.0, 0.5, "brick")
		# what stops you: one thin wall for each stretch from corner to corner
		var gm: float = ground((a.x + b.x) / 2.0, (a.y + b.y) / 2.0)
		solid(Vector3((a.x + b.x) / 2.0, gm + 0.8, (a.y + b.y) / 2.0), Vector3(ln, 3.2, WALL_T), atan2(-d.y, d.x))
	home()

## a green post of the mesh: up from the wall, its head bent out
func _post(at: Vector2, g: float, out: Vector2) -> void:
	var elbow := Vector3(at.x, g + FENCE_H, at.y)
	bar(Vector3(at.x, g + WALL_H - 0.1, at.y), elbow, 0.05, 0.05, POST_GREEN)
	bar(elbow - Vector3(0, 0.02, 0), elbow + Vector3(out.x * 0.3, 0.3, out.y * 0.3), 0.05, 0.05, POST_GREEN)

## The gate, facing the road: two pillars of brick and two leaves of blue iron, shut: sheet below, bars above, their
## tips over the top rail. Two notices on it: a blank one and the water company's, with the game's name for it.
func _gate() -> void:
	home()
	var mid: Vector2 = (GATE[0] + GATE[1]) / 2.0
	var g: float = ground(mid.x, mid.y)
	var span: float = face(GATE[1], GATE[0], g)
	for x in [0.0, span]:
		box(x - 0.24, -1.0, -0.24, 0.48, PILLAR + 1.0, 0.48, "brick")
		box(x - 0.28, PILLAR, -0.28, 0.56, 0.07, 0.56, "hormigon")
	var x0: float = 0.24 + 0.012
	var x1: float = span - 0.24 - 0.012
	var leaf: float = (x1 - x0 - 0.016) / 2.0
	for k in range(2):
		var l: float = x0 + (leaf + 0.016) * k
		for x in [l, l + leaf - 0.05]:
			box(x, 0.08, -0.025, 0.05, 1.87, 0.05, DOOR_BLUE)
		for y in [0.08, 0.62, 1.86]:
			box(l + 0.04, y, -0.02, leaf - 0.08, 0.05, 0.04, DOOR_BLUE)
		box(l + 0.04, 0.1, -0.01, leaf - 0.08, 0.54, 0.02, DOOR_BLUE)
		var bars: int = int((leaf - 0.1) / 0.115)
		for i in range(1, bars):
			box(l + 0.05 + (leaf - 0.1) * i / bars - 0.011, 0.64, -0.011, 0.022, 1.42, 0.022, DOOR_BLUE)
	box(x0 + 0.3, 1.25, 0.03, 0.26, 0.36, 0.008, PLATE)
	box(x0 + 0.66, 1.2, 0.03, 0.48, 0.32, 0.008, PLATE)
	_text(COMPANY, Vector3(x0 + 0.9, 1.45, 0.052), 20, COMPANY_BLUE, 0.0028)
	for i in range(3):
		box(x0 + 0.75 + 0.03 * i, 1.24 + 0.045 * i, 0.038, 0.3 - 0.06 * i, 0.028, 0.012, [0x2f6fb0, 0x3a9a8a, 0x6aa84f][i])
	home()
	var d: Vector2 = (GATE[0] - GATE[1]).normalized()
	solid(Vector3(mid.x, g + 1.15, mid.y), Vector3(span + 0.48, 2.3, 0.3), atan2(-d.y, d.x))

# ---------------- what stops you ----------------
func _solid_things() -> void:
	var ring: Array = []
	for k in range(8):
		var p := _corner(k, A + PROUD, 0.0)
		ring.append(Vector2(p.x, p.z))
	_prism(ring, DOWN, 8.0)
	var round_one: Array = []
	for i in range(16):
		round_one.append(TANK_AT + Vector2(cos(TAU * i / 16.0), sin(TAU * i / 16.0)) * (TANK_R + 0.1))
	_prism(round_one, DOWN, TANK_H + 0.2)
	_prism(SHED, DOWN, 3.2)
	var big_one: Array = []
	for i in range(24):
		big_one.append(BIG_AT + Vector2(cos(TAU * i / 24.0), sin(TAU * i / 24.0)) * BIG_R)
	_prism(big_one, ground(BIG_AT.x - BIG_R, BIG_AT.y) - 1.0, BIG_TOP + 0.04)
	_prism(PUMP, ground(PUMP[3].x, PUMP[3].y) - 1.0, PUMP_TOP)
