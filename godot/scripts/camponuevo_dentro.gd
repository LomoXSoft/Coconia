extends "res://scripts/camponuevo.gd"
## The football ground you walk in (camponuevo.gd builds the one seen from the town's streets). The user, 28 November
## 2026: "será mejor hagamos que se pueda «entrar» y ver el «exterior» ... Porque me gustaría poner eventos aquí en el
## futuro y será más fácil si dentro del juego es un recinto aparte"; and six photographs of its inside.
##
## The same ground, built by the same script (`plano`), on one level floor far out in the fields, like the other
## places you go into by the green arrow (entradas.gd) -- but open to the sky: the sun and the night are the town's
## (nothing of it is put on the indoor render layer), and the camera is the street's own, behind you (`room_at`
## answers nothing). What this script adds to it:
##   - the floors: the ground, the five flights of steps before the stand, the seven stairs up it, the walk along its
##     top. The blocks of seats are solid: you go up by the stairs and along the top, and look down at the pitch;
##   - what shows over its walls: the earth round it, the Camino and its elms, the street on its south and the
##     Polideportivo's north end with its saw-tooth roofs (plain: a backdrop), the white sheds on the east;
##   - it is there only while you are in it (`_show`): no lattice towers in the fields for whoever looks from the
##     town's tracks, nothing to run into out there, no floor in the air.
## Nobody in it (the user decides the figures, and the events to come). Always open (no hours were asked for).
##
## What a place you go into has to give (game.gd _use_door): `door_out`, `out_spawn`, `out_h` in the street; `in_door`
## and `in_spawn` in the set; `open`. For Sistemas: `al_aire` says it is open air (rain, calls, the long camera are
## theirs to decide), and it is far bigger than entradas.gd's SET_NEAR: its far goal is 110 m from `in_door`.

const INSIDE := Vector2(-180.0, -1730.0)        # where its centre spot is: the flattest field of the map's edge (half
                                                # a metre of relief under it), no street within 170 m of it, no tree
                                                # of the map within 165 m, the other sets 950 m off or more

## the gate on the Camino, at the top of the ground: a place of its own for entradas.gd, the same set as the south gate's
class Camino extends Node:
	var set_id := "camponuevo"
	var door_out: Vector2
	var out_spawn: Vector2
	var out_h := 0.0
	var in_door: Vector2
	var in_spawn: Vector2
	var open := true
	var al_aire := true
	func room_at(_p: Vector2) -> Dictionary:        # (under the sky: the street's camera, as the set's own)
		return {}

var set_id := "camponuevo"          # (entradas.gd: the doors of one set, each a way out of it)
var door_out: Vector2
var out_spawn: Vector2
var out_h := 0.0
var in_door: Vector2
var in_spawn: Vector2
var open := true
var al_aire := true                 # open to the sky
var shown := true                   # it is there (you are in it)
var fijo := false                   # ...whether you are or not (the self-test's pictures)
var stairs := 0                     # the stairs you can climb
var saffron_spot: Vector2           # its hidden saffron, on the map (in the game's flowers, "id": "camponuevo")
var _floors: Array = []             # its floors, and what switches each on: [deck, key, its value]

func build_set(world, at_door: Vector2, out: Vector2, heading: float) -> void:
	W = world
	plano = true
	at = INSIDE
	door_out = at_door
	out_spawn = out
	out_h = heading
	var top := -1e9
	for i in range(-9, 13):
		for j in range(-11, 12):
			top = maxf(top, MapData.height(map_at(i * 6.0, j * 6.0)))
	level = top + 0.05
	transform = Transform3D(Basis(Vector3(EU.x, 0, EU.y), Vector3.UP, Vector3(EV.x, 0, EV.y)), Vector3(at.x, level, at.y))
	process_priority = 100                              # (after the game has moved you in or out, in the same frame)
	W.add_child(self)
	door = map_at(WICKET_U, GATE_V)
	in_door = map_at(WICKET_U, GATE_V - 0.2)
	in_spawn = map_at(WICKET_U, GATE_V - 5.6)             # (well in: the game's camera, behind you, is inside the gate too)
	_floors_in()
	_all()
	_outside()
	_around()
	_saffron(WEST + 0.7, ST_V0 + 1.4)
	home()
	_commit()
	_show(false)

## Its hidden saffron (the user, 28 Nov 2026: «Pon el azafrán en lo alto de la grada»): on the walk at the top of the
## stand, at its north end, against the back wall behind the last row. You have to climb the stand and walk to its
## end to come upon it. (A flower is taken by walking within 1.26 m of it on the plan, whatever the height: it is 1.6 m
## from the nearest ground you can stand on, past the stand's end wall, so it cannot be had from below.)
func _saffron(u: float, v: float) -> void:
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.22, 0), Vector3(0.025, 0.44, 0.025)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.09, 0.48, sin(k * 1.257) * 0.09), Vector3(0.085, 0.15, 0.085)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.54, 0), Vector3(0.04, 0.1, 0.04)))
	flower.position = Vector3(u, _sy + TOP, v)
	flower.scale = Vector3.ONE * 0.8
	add_child(flower)
	saffron_spot = map_at(u, v)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "camponuevo", "hidden": true})      # (hidden: Sistemas keeps count of these)

## Its other way in, the gate on the Camino at the top of the ground (the user, 28 Nov 2026: «que se pueda entrar por
## las dos entradas. Una que da a la parte de arriba del campo y otra a la de abajo»): a place of its own for
## entradas.gd, the same set; inside, either gate is a way out. You come in 5.6 m inside it, looking across the ground.
func side_door(at_door: Vector2, out: Vector2, heading: float) -> void:
	camino = Camino.new()
	camino.door_out = at_door
	camino.out_spawn = out
	camino.out_h = heading
	camino.in_door = map_at(WEST + 0.2, CAMINO_V)
	camino.in_spawn = map_at(WEST + 5.6, CAMINO_V)
	add_child(camino)

## nothing for entradas.gd's camera: under the sky the game's own goes behind you, as in the street
func room_at(_pp: Vector2) -> Dictionary:
	return {}

# ---------------- its floors ----------------
## the first that holds you wins: the steps before the stand, the stairs up it, the walk at its top, the ground
func _floors_in() -> void:
	var back := ST_FRONT - ROWS * TREAD
	for s: float in STAIRS:                             # up to the first row, through the front wall
		_ramp(Vector2(ST_FRONT + 0.635, s), 0.685, STAIR_W / 2.0, 0.0, FIRST, 1.2)
	for a: float in AISLES:                             # up the rows
		_ramp(Vector2((ST_FRONT + back) / 2.0, a), ROWS * TREAD / 2.0, 0.75, FIRST, TOP, ROWS * TREAD)
		stairs += 1
	_level([Vector2(WEST, ST_V0 - 0.2), Vector2(back + 0.02, ST_V0 - 0.2), Vector2(back + 0.02, ST_V1 + 0.2), Vector2(WEST, ST_V1 + 0.2)], TOP)
	_level([Vector2(WEST - 2.0, NORTH - 2.0), Vector2(66.0, NORTH - 2.0), Vector2(66.0, SOUTH + 2.0), Vector2(WEST - 2.0, SOUTH + 2.0)], 0.0)

## a flight of steps as a slope: its middle (u, v), half its run, half its width, from `low` at its east end to
## `high`, reached `run` along it
func _ramp(mid: Vector2, half: float, wide: float, low: float, high: float, run: float) -> void:
	var d := {"o": map_at(mid.x, mid.y), "ax": -EU, "half": half, "wide": wide, "top": level + high, "low": level + low, "ramp": run}
	MapData.decks.append(d)
	_floors.append([d, "half", half])

func _level(pts: Array, y: float) -> void:
	var d := _poly_deck(PackedVector2Array(pts), level + y)
	MapData.decks.append(d)
	_floors.append([d, "r2", d["r2"]])

# ---------------- there only while you are in it ----------------
func _show(on: bool) -> void:
	shown = on
	visible = on
	if body != null:
		body.collision_layer = 1 if on else 0
	for f in _floors:
		(f[0] as Dictionary)[f[1]] = f[2] if on else 0.0
	MapData._deck_n = -1                                # (the decks' grid is made again: it keeps each flight of steps by its reach)

func _process(delta: float) -> void:
	var game = W.get_parent() if W != null else null
	var io = game.get("inside_of") if game != null else null
	var here: bool = fijo or (game != null and game.get("indoors") == true and io != null and (io == self or io == camino))
	if here != shown:
		_show(here)
		if here and not fijo and game != null:
			_face_in(game)
	if shown:
		super(delta)

## You come in looking up the pitch, the gate behind you. (game.gd's _use_door turns whoever goes into a set to +z,
## which is how the other sets are built, and puts its camera behind them: here that was a picture of the gate you
## had just come through. The same three things it sets, set again for this set's own way in.)
func _face_in(game) -> void:
	var pl = game.get("player")
	if pl == null or game.get("cam_yaw") == null:
		return
	var h := atan2(EU.x, EU.y) if (camino != null and game.get("inside_of") == camino) else atan2(-EV.x, -EV.y)      # (by the Camino's gate: looking east across the ground)
	pl.h = h
	pl.sync()
	game.cam_yaw = h
	var p: Vector2 = pl.p
	game.cam_pos = Vector3(p.x - sin(h) * 1.6, level + 2.2, p.y - cos(h) * 1.6)

# ---------------- what shows over its walls ----------------
func _around() -> void:
	# the earth round it, as the fields' own, and a bank down to them
	var x0 := WEST - 35.0                               # (no further: a track of the map passes 75 m off its north-west corner)
	var x1 := 112.0
	var z0 := NORTH - 35.0
	var z1 := SOUTH + 61.0
	flat(PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]), -0.05, "tierra")
	var ring: Array = [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]
	for i in range(4):
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % 4]
		var n := Vector2((b - a).y, -(b - a).x).normalized()
		var t := (b - a).normalized()
		var a1 := a + (n - t) * 25.0
		var b1 := b + (n + t) * 25.0
		quad(Vector3(a.x, -0.05, a.y), Vector3(b.x, -0.05, b.y), Vector3(b1.x, -3.0, b1.y), Vector3(a1.x, -3.0, a1.y), "tierra", Vector3.UP)
	# the Camino along its west wall, the street on its south
	flat(PackedVector2Array(_rect(WEST - 12.4, z0, WEST - 4.6, z1)), -0.02, "asfalto")
	flat(PackedVector2Array(_rect(WEST - 4.6, SOUTH + 1.3, 110.0, SOUTH + 10.0)), -0.02, "asfalto")
	# the Polideportivo's north end across that street: brick walls, its four roofs of ribbed sheet (a backdrop)
	var hu0 := -21.4
	var hu1 := 12.2
	var hv0 := SOUTH + 12.3
	var hv1 := hv0 + 44.4
	box(hu0, -1.0, hv0, hu1 - hu0, 8.6, hv1 - hv0, "ladrillo")
	var prof: Array = [[0.0, 7.6], [0.12, 9.3], [0.53, 9.9], [1.0, 7.6]]
	for b in range(4):
		var v0 := hv0 + b * 11.1
		for k in range(3):
			var pa: Array = prof[k]
			var pb: Array = prof[k + 1]
			var a3 := Vector3(hu0 - 0.3, pa[1], v0 + float(pa[0]) * 11.1)
			var b3 := Vector3(hu0 - 0.3, pb[1], v0 + float(pb[0]) * 11.1)
			var w := hu1 - hu0 + 0.6
			var n := Vector3(0, b3.z - a3.z, -(b3.y - a3.y)).normalized()
			quad(a3, a3 + Vector3(w, 0, 0), b3 + Vector3(w, 0, 0), b3, "chapa", n if n.y > 0.0 else -n)
			for u in [hu0, hu1]:                       # the gables under each roof
				tri(Vector3(u, 7.6, a3.z), Vector3(u, pa[1], a3.z), Vector3(u, pb[1], b3.z), "frontis", Vector3(signf(u), 0, 0))
				tri(Vector3(u, 7.6, a3.z), Vector3(u, pb[1], b3.z), Vector3(u, 7.6, b3.z), "frontis", Vector3(signf(u), 0, 0))
	# the white sheds on its east: the workshop behind the slanting wall, another beyond the courts
	for s in [[64.2, 20.0, 104.0, 64.0, 6.8], [66.5, -52.0, 108.0, -22.0, 7.4]]:
		box(s[0], -1.0, s[1], s[2] - s[0], s[4] + 1.0, s[3] - s[1], "blanco")
		box(s[0] - 0.03, s[4] - 1.6, s[1] - 0.03, s[2] - s[0] + 0.06, 0.7, s[3] - s[1] + 0.06, 0x2f55a8)
		box(s[0] - 0.2, s[4], s[1] - 0.2, s[2] - s[0] + 0.4, 0.12, s[3] - s[1] + 0.4, "chapa")
