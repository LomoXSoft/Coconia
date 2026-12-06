extends "res://scripts/obra.gd"
## The inside of the drugstore "Garra" of the pedestrian Calle Real (real_garra.gd builds its front). The user, 30
## November 2026: "Que se pueda entrar. Tiene foto 360 del interior". A set built far out in the fields, like the
## other shops', walked into by the green arrow before its mouth (entradas.gd).
##
## From the 360 photo of the real shop's inside (blurred as the browser shows it: good for the layout, not for the
## detail); approved by the user on 30 November 2026, the counter's place and the cards' words too. A self-service
## shop, much bigger than its front:
##   - a floor of pale grey tiles, pale yellow walls, a white ceiling with long lit panels;
##   - all round the walls, cream shelving full of goods under a band of dark green, with stock on top of it;
##   - in the middle, low gondolas in rows, with piles of tubs and jugs at their heads;
##   - a lantern in the ceiling (a well with a band of windows round its top) with two hanging lamps, and two round
##     columns clad in small stone at one side of it;
##   - yellow cards hanging from the ceiling (each names its section, as the real ones do: "PRODUCTOS LIMPIEZA"; the other three words are mine);
##   - by the door, at your right as you come in, the counter with the till and behind it, on the front wall, the
##     perfumery's lit cabinet (the counter's place is my reading: the photo does not show it).
## Nobody is modelled here: the user wants a clerk, "Lucía Garra" (glasses, a white coat, who sells you the
## drugstore's utensils as if she were the military clerk of a gun shop), and she is Sistemas's to make, at
## `clerk_spot`. The goods are plain boxes and bottles with no brand. A saffron flower is hidden on top of the green
## band, among the stock at the back corner on your left (the user's yes, 30 November 2026).
##
## What a place you go into has to give (game.gd _use_door): `door_out`, `out_spawn`, `out_h` on the street; `in_door`
## and `in_spawn` in the set; `open` (the shop's hours: real_garra.gd set_open keeps it). For Sistemas: `clerk_spot`
## and `clerk_h` (behind the counter, looking at the room), `client_spot` and `client_h` (before it). The room: 12 m
## wide, 13 deep; +z deeper in, the door at z = 0; looking in, +x is on your left.

const INSIDE := Vector2(2150.0, 200.0)          # where the set is: no street within 200 m, no tree of the map within
                                                # 380 m, no field within 200 m, the other sets 450 m off (the optician's)
const HALF := 6.0                               # half its width
const D := 13.0                                 # how deep it is
const TALL := 3.0
const WELL := Rect2(-2.0, 5.0, 4.0, 4.0)        # the lantern in the ceiling: from x, from z, how wide, how long
const WELL_H := 1.9                             # how far up it goes
const DOORS := 1.6                              # half the width of the four glass doors
const DOOR_TOP := 2.3
const SH_D := 0.42                              # the wall shelving: how deep...
const SH_H := 2.0                               # ...how high...
const FASCIA := 0.4                             # ...and the green band over it
const SH_YS := [0.14, 0.52, 0.9, 1.28, 1.64]    # its shelves
const G_D := 0.38                               # a gondola's side: how deep...
const G_H := 1.45                               # ...how high
const G_YS := [0.14, 0.5, 0.84, 1.16]
const COUNTER := Rect2(-5.0, 1.7, 2.4, 0.7)     # the counter: from x, from z, how long (x), how deep (z)
const COLUMNS := [Vector2(2.0, 5.0), Vector2(2.0, 9.0)]
const GREEN := 0x1f5a45
const GREEN_D := 0x17402f
const CREAM := 0xe9e3d3
const SHELF := 0xdedad0
const STRIP := 0xf4f2ec
const TAGS := 0xe9dc7a                          # the strips for the prices
const WHITE := 0xf0efea
const YELLOW := 0xf2d21f
const GOODS := [0x3f7fb5, 0xf0ede4, 0xc9483b, 0xe3b23c, 0x4f9a63, 0x8a5aa5, 0xe07a9a, 0x2d5d7c, 0xd9d2c0, 0x6fb6c4, 0xe58a2e, 0x2f8f8a, 0xb8d04a, 0x1f3f8a]
const SMALL := [0xd8b84a, 0x1f1f22, 0xe8a0b0, 0xf2f0ea, 0x7a2a4a, 0x58b8c8, 0xc0a060, 0x9a2a3a]      # the perfumery's little boxes

var door_out: Vector2
var out_spawn: Vector2
var out_h := 0.0
var in_door: Vector2
var in_spawn: Vector2
var open := false               # the shop's hours (real_garra.gd)
var clerk_spot: Vector2         # behind the counter...
var clerk_h := 0.0              # ...looking at the room
var client_spot: Vector2        # before it
var client_h := PI
var saffron_spot: Vector2       # the hidden saffron (in the game's flowers, "id": "garra")
var props := 0
var goods := 0                  # how many things are on its shelves (the self-test)
var runs := 0                   # how many lengths of shelving
var _n := 0                     # (for the goods: the same every time)
var _keep := 0.0                # (how much of the far end of a band's top is kept clear of stock)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: StandardMaterial3D = null
	match (String(key) if key is String else ""):
		"suelo":            # grey tiles
			var img := Image.create(32, 32, false, Image.FORMAT_RGB8)
			for y in range(32):
				for x in range(32):
					var c := Color(0.8, 0.79, 0.76).lightened(0.03 * sin(x * 0.7 + y * 0.5))
					if x == 0 or y == 0:
						c = Color(0.63, 0.62, 0.6)
					img.set_pixel(x, y, c)
			m = StandardMaterial3D.new()
			m.albedo_texture = ImageTexture.create_from_image(img)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3(1.0 / 0.45, 1.0, 1.0 / 0.45)
			m.roughness = 0.35
			m.emission_enabled = true
			m.emission = Color(0.8, 0.79, 0.76)
			m.emission_energy_multiplier = 0.2
		"pared":            # pale yellow
			m = _lit(Color(0.93, 0.87, 0.6), 0.3)
		"techo":
			m = _lit(Color(0.95, 0.95, 0.93), 0.32)
		"calle":            # the street's light at the doors, the sky's at the lantern's windows
			m = _lit(Color(0.88, 0.94, 1.0), 1.4)
		"luz":              # the ceiling's lit panels
			m = _lit(Color(1.0, 0.99, 0.95), 1.8)
		"pantalla":         # the hanging lamps' shades
			m = _lit(Color(1.0, 0.98, 0.92), 1.1)
		"panel":            # the lit back of the perfumery's cabinet
			m = _lit(Color(0.98, 0.98, 0.96), 0.7)
		"piedra":           # the columns' small stone
			m = _lit(Color(0.7, 0.68, 0.62), 0.22)
		"cristal":          # the cabinet's glass shelves
			m = StandardMaterial3D.new()
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.75, 0.88, 0.9, 0.25)
			m.roughness = 0.1
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_:
			var pm := Parts.mat(int(key)).duplicate() as StandardMaterial3D      # (plain colours, with a little light of their own: it is a set, lit by its lamps alone)
			pm.emission_enabled = true
			pm.emission = pm.albedo_color
			pm.emission_energy_multiplier = 0.25
			_mats[key] = pm
			return pm
	_mats[key] = m
	return m

func _lit(c: Color, how: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 1.0
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = how
	return m

## its door on the street, where you come out to and which way you face there
func build(world, at: Vector2, out: Vector2, heading: float) -> void:
	W = world
	door_out = at
	out_spawn = out
	out_h = heading
	var top := -1e9
	for dx in range(-int(HALF) - 2, int(HALF) + 3):
		for dz in range(-2, int(D) + 3):
			top = maxf(top, MapData.height(INSIDE + Vector2(dx, dz)))
	level = top + 0.03
	var ring := PackedVector2Array([INSIDE + Vector2(-HALF - 0.6, -0.6), INSIDE + Vector2(HALF + 0.6, -0.6), INSIDE + Vector2(HALF + 0.6, D + 0.6), INSIDE + Vector2(-HALF - 0.6, D + 0.6)])
	MapData.decks.append({"o": INSIDE + Vector2(0.0, D / 2.0), "poly": ring, "r2": (HALF + 2.0) * (HALF + 2.0) + (D / 2.0 + 2.0) * (D / 2.0 + 2.0), "top": level})
	transform = Transform3D(Basis.IDENTITY, Vector3(INSIDE.x, level, INSIDE.y))
	W.add_child(self)
	in_door = INSIDE + Vector2(0.0, 0.45)
	in_spawn = INSIDE + Vector2(0.0, 1.4)
	clerk_spot = INSIDE + Vector2(COUNTER.position.x + COUNTER.size.x / 2.0, COUNTER.position.y - 0.6)
	clerk_h = 0.0                                   # (looking over the counter, at the room: +z)
	client_spot = INSIDE + Vector2(COUNTER.position.x + COUNTER.size.x / 2.0, COUNTER.end.y + 0.8)
	client_h = PI
	_shell()
	_lantern()
	_walls_shelving()
	_gondolas()
	_counter()
	_perfumery()
	_cards()
	_lamps()
	home()
	_commit()
	_indoors(self)

func _indoors(n: Node) -> void:
	if n is MeshInstance3D or n is Label3D:
		(n as VisualInstance3D).layers = 1 << 10
	for c in n.get_children():
		_indoors(c)

## where a piece stands: `at` its foot, turned `yaw` about the upright (until home())
func _put(at: Vector3, yaw := 0.0) -> void:
	_xf = Transform3D(Basis(Vector3.UP, yaw), at)
	props += 1

# ---------------- the room ----------------
func _shell() -> void:
	home()
	quad(Vector3(-HALF, 0, 0), Vector3(HALF, 0, 0), Vector3(HALF, 0, D), Vector3(-HALF, 0, D), "suelo", Vector3.UP)
	# the ceiling, round the lantern's well
	var wx0 := WELL.position.x
	var wx1 := WELL.end.x
	var wz0 := WELL.position.y
	var wz1 := WELL.end.y
	for r in [[-HALF, HALF, 0.0, wz0], [-HALF, HALF, wz1, D], [-HALF, wx0, wz0, wz1], [wx1, HALF, wz0, wz1]]:
		quad(Vector3(r[0], TALL, r[2]), Vector3(r[1], TALL, r[2]), Vector3(r[1], TALL, r[3]), Vector3(r[0], TALL, r[3]), "techo", Vector3.DOWN)
	for sx in [-1.0, 1.0]:
		var x: float = sx * HALF
		quad(Vector3(x, 0, 0), Vector3(x, 0, D), Vector3(x, TALL, D), Vector3(x, TALL, 0), "pared", Vector3(-sx, 0, 0))
	quad(Vector3(-HALF, 0, D), Vector3(HALF, 0, D), Vector3(HALF, TALL, D), Vector3(-HALF, TALL, D), "pared", Vector3(0, 0, -1))
	# the front from inside: the four glass doors in the middle, the street bright beyond them, a fixed light over them
	var cuts: Array = [[-HALF, -DOORS, 0.0, TALL], [DOORS, HALF, 0.0, TALL], [-DOORS, DOORS, DOOR_TOP + 0.25, TALL]]
	for q in cuts:
		quad(Vector3(q[0], q[2], 0), Vector3(q[1], q[2], 0), Vector3(q[1], q[3], 0), Vector3(q[0], q[3], 0), "pared", Vector3(0, 0, 1))
	quad(Vector3(-DOORS, 0, -0.15), Vector3(DOORS, 0, -0.15), Vector3(DOORS, DOOR_TOP + 0.25, -0.15), Vector3(-DOORS, DOOR_TOP + 0.25, -0.15), "calle", Vector3(0, 0, 1))
	var lw := DOORS / 2.0
	for i in range(5):                                                   # the posts between the leaves
		box(-DOORS + i * lw - 0.035, 0.0, -0.09, 0.07, DOOR_TOP + 0.25, 0.1, WHITE)
	box(-DOORS, DOOR_TOP, -0.085, 2.0 * DOORS, 0.07, 0.09, WHITE)        # the transom
	box(-DOORS, DOOR_TOP + 0.25, -0.09, 2.0 * DOORS, 0.06, 0.1, WHITE)   # the head
	for i in range(4):                                                   # each leaf's rails, a handle on the middle two
		var a := -DOORS + i * lw + 0.035
		box(a, 0.0, -0.07, lw - 0.07, 0.1, 0.05, WHITE)
		box(a, DOOR_TOP - 0.06, -0.07, lw - 0.07, 0.06, 0.05, WHITE)
		if i == 1 or i == 2:
			box((a + lw - 0.17) if i == 1 else (a + 0.07), 0.9, -0.03, 0.03, 0.5, 0.03, 0xb9bbbd)
	box(-1.1, 0.0, 0.25, 2.2, 0.014, 0.9, 0x3a3f3c)                      # the mat
	# the backs of the two display windows, at each side of the doors
	for sx in [-1.0, 1.0]:
		var x0: float = (DOORS + 0.06) if sx > 0.0 else (-DOORS - 0.06 - 0.9)
		box(x0, 0.0, 0.012, 0.9, 0.5, 0.05, CREAM)
		box(x0, 0.5, 0.012, 0.9, 1.9, 0.03, STRIP)
	pieces += 12
	solid(Vector3(0, TALL / 2.0, -0.2), Vector3(2.0 * HALF + 0.8, TALL, 0.4))
	solid(Vector3(0, TALL / 2.0, D + 0.2 - SH_D), Vector3(2.0 * HALF + 0.8, TALL, 0.4))
	solid(Vector3(HALF + 0.2 - SH_D, TALL / 2.0, D / 2.0), Vector3(0.4, TALL, D + 0.8))
	solid(Vector3(-HALF - 0.2, TALL / 2.0, D / 2.0), Vector3(0.4, TALL, D + 0.8))
	solid(Vector3(0, TALL + WELL_H + 0.1, D / 2.0), Vector3(2.0 * HALF + 0.8, 0.2, D + 0.8))

## The lantern: a well in the ceiling with a band of windows round its top, two lamps hanging in it; and the two
## round columns clad in small stone that stand at one side of it.
func _lantern() -> void:
	home()
	var x0 := WELL.position.x
	var x1 := WELL.end.x
	var z0 := WELL.position.y
	var z1 := WELL.end.y
	var y0 := TALL
	var y1 := TALL + WELL_H
	var ws := y1 - 0.95                              # the windows: from here...
	var we := y1 - 0.2                               # ...to here
	quad(Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), "techo", Vector3.DOWN)
	var sides: Array = [[Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(0, 0, 1)], [Vector3(x1, 0, z1), Vector3(x0, 0, z1), Vector3(0, 0, -1)],
		[Vector3(x0, 0, z1), Vector3(x0, 0, z0), Vector3(1, 0, 0)], [Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3(-1, 0, 0)]]
	var frame := 0x8a5a36
	for s in sides:
		var a: Vector3 = s[0]
		var b: Vector3 = s[1]
		var n: Vector3 = s[2]
		var up := Vector3.UP
		quad(a + up * y0, b + up * y0, b + up * ws, a + up * ws, "pared", n)
		quad(a + up * we, b + up * we, b + up * y1, a + up * we + up * (y1 - we), "pared", n)
		quad(a + up * ws, b + up * ws, b + up * we, a + up * we, "calle", n)
		bar(a + up * (ws + 0.02) + n * 0.02, b + up * (ws + 0.02) + n * 0.02, 0.1, 0.05, frame)      # the windows' sill and head...
		bar(a + up * (we - 0.02) + n * 0.02, b + up * (we - 0.02) + n * 0.02, 0.1, 0.05, frame)
		var count := 4
		for i in range(count + 1):                   # ...and their mullions
			var p := a.lerp(b, clampf(float(i) / count, 0.02, 0.98))
			bar(p + up * ws + n * 0.03, p + up * we + n * 0.03, 0.06, 0.08, frame)
	# the two hanging lamps: a white bell on a long cord
	for z in [z0 + 1.1, z1 - 1.1]:
		box(-0.006, 3.22, z - 0.006, 0.012, y1 - 3.22, 0.012, 0x2a2a2c)
		drum(Vector3(0.0, 2.92, z), 0.3, 0.07, 0.3, "pantalla", 14)
		drum(Vector3(0.0, 2.9, z), 0.31, 0.31, 0.02, 0xd8d6cc, 14)
	# the columns: small stone in courses
	for c: Vector2 in COLUMNS:
		drum(Vector3(c.x, 0.0, c.y), 0.24, 0.24, TALL, "piedra", 16)
		var y := 0.2
		while y < TALL - 0.05:
			drum(Vector3(c.x, y, c.y), 0.245, 0.245, 0.012, 0x8f8a80, 16)
			y += 0.2
		solid(Vector3(c.x, TALL / 2.0, c.y), Vector3(0.44, TALL, 0.44))
	pieces += 8

# ---------------- the shelving ----------------
## A length of shelving in the frame set by _put: its back along +x from the origin, its front `deep` out (+z);
## `ys` its shelves; full of goods; `band`: the green band over it, with stock on top.
func _estante(ln: float, tall: float, deep: float, ys: Array, band: bool) -> void:
	runs += 1
	box(0.01, 0.0, 0.012, ln - 0.02, tall, 0.03, CREAM)                              # its back
	box(0.02, 0.0, 0.03, ln - 0.04, 0.13, deep - 0.06, GREEN_D)                      # its foot
	var bays := maxi(1, int(round(ln / 1.0)))
	var bw := ln / bays
	for i in range(bays + 1):                                                        # its uprights
		box(clampf(i * bw - 0.015, 0.0, ln - 0.03), 0.0, 0.02, 0.03, tall, deep - 0.02, CREAM)
	for k in range(ys.size()):
		var y: float = ys[k]
		var room: float = (float(ys[k + 1]) if k + 1 < ys.size() else tall) - y - 0.025
		box(0.02, y, 0.03, ln - 0.04, 0.025, deep - 0.035, SHELF)
		box(0.02, y - 0.03, deep - 0.01, ln - 0.04, 0.07, 0.022, TAGS)              # (the strip for the prices)
		for b in range(bays):
			_fill(b * bw + 0.045, (b + 1) * bw - 0.045, y + 0.025, room, deep)
	if band:
		box(0.0, tall, 0.012, ln, FASCIA, deep + 0.04, GREEN)
		var x := 0.5
		while x < ln - 0.5:                          # stock on top of it
			_n += 1
			var w := 0.26 + 0.06 * (_n % 3)
			if x + w <= ln - _keep:
				box(x, tall + FASCIA, 0.06, w, 0.2 + 0.05 * (_n % 2), 0.28, GOODS[(_n * 3) % GOODS.size()])
			x += w + 0.5 + 0.35 * (_n % 4)

## The hidden saffron (the user's yes, 30 November 2026): a small flower standing on top of the green band at the back
## corner on your left, between two boxes of stock, a little of its purple peeping out over them. The flower is the
## game's to take away (just walking by under it: game.gd takes it within 1.26 m). `at` in the set's own frame.
func _saffron(at: Vector3) -> void:
	props += 1
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.22, 0), Vector3(0.025, 0.44, 0.025)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.09, 0.48, sin(k * 1.257) * 0.09), Vector3(0.085, 0.15, 0.085)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.54, 0), Vector3(0.04, 0.1, 0.04)))
	flower.position = at
	flower.scale = Vector3.ONE * 0.55                   # (small: it stands between two boxes)
	add_child(flower)
	saffron_spot = INSIDE + Vector2(at.x, at.z)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "garra", "hidden": true})      # (hidden: Sistemas keeps count of these)

## what stands on a shelf between two uprights: runs of the same thing, bottles (with a cap) and boxes, no brand
func _fill(x0: float, x1: float, y: float, room: float, deep: float) -> void:
	var x := x0
	while x < x1 - 0.07:
		_n += 1
		var kind := (_n * 7 + _n / 3) % 5
		var w: float = [0.09, 0.13, 0.16, 0.07, 0.2][kind]
		var h: float = minf(room - 0.05, [0.27, 0.2, 0.3, 0.17, 0.23][kind])
		var dw := minf(w, 0.12)
		var col: int = GOODS[(_n * 5 + kind) % GOODS.size()]
		var cap: int = GOODS[(_n * 3 + 2) % GOODS.size()]
		var bottle := kind == 0 or kind == 2 or kind == 3
		if bottle:
			h -= 0.035
		for i in range(2 + (_n % 3)):
			if x + w > x1:
				break
			box(x, y, deep - 0.06 - dw, w, h, dw, col)
			if bottle:
				box(x + w * 0.3, y + h, deep - 0.06 - dw * 0.7, w * 0.4, 0.035, dw * 0.4, cap)
			goods += 1
			x += w + 0.016
		x += 0.03

## All round the walls: at your left, at the back, at your right past the counter, and on the front wall at the left
## of the doors
func _walls_shelving() -> void:
	_put(Vector3(HALF, 0.0, 0.5), -PI / 2.0)                         # the left wall (it runs deeper in)
	_keep = 0.55                                                     # (its far end: the hidden saffron's corner)
	_estante(D - 0.52, SH_H, SH_D, SH_YS, true)
	_keep = 0.0
	var le := D - 0.52
	box(le - 0.5, SH_H + FASCIA, 0.06, 0.22, 0.22, 0.28, GOODS[2 % GOODS.size()])     # two boxes of stock at that corner...
	box(le - 0.12, SH_H + FASCIA, 0.06, 0.1, 0.18, 0.28, GOODS[5 % GOODS.size()])
	_saffron(_xf * Vector3(le - 0.2, SH_H + FASCIA, 0.22))                             # ...and the flower between them
	_put(Vector3(HALF - SH_D - 0.08, 0.0, D), PI)                    # the back wall
	_estante(2.0 * HALF - 2.0 * SH_D - 0.16, SH_H, SH_D, SH_YS, true)
	_put(Vector3(-HALF, 0.0, D - 0.02), PI / 2.0)                    # the right wall, down to the counter's end
	_estante(D - 3.3, SH_H, SH_D, SH_YS, true)
	_put(Vector3(2.7, 0.0, 0.0), 0.0)                                # the front wall, at the left of the doors
	_estante(HALF - SH_D - 0.08 - 2.7, SH_H, SH_D, SH_YS, true)
	home()
	solid(Vector3((2.7 + HALF) / 2.0, SH_H / 2.0, SH_D / 2.0), Vector3(HALF - 2.7, SH_H, SH_D))
	solid(Vector3(-HALF + SH_D / 2.0, SH_H / 2.0, (D + 3.3) / 2.0), Vector3(SH_D, SH_H, D - 3.3))
	# by the wall between the counter and the shelving: brooms and mops in a stand
	box(-HALF + 0.06, 0.0, 2.35, 0.4, 0.5, 0.5, 0x8f8a80)
	for i in range(6):
		var bx := -HALF + 0.12 + 0.11 * (i % 3)
		var bz := 2.45 + 0.2 * (i / 3)
		box(bx, 0.5, bz, 0.025, 0.95, 0.025, [0xc9483b, 0x3f7fb5, 0xe3b23c, 0x4f9a63, 0xf0ede4, 0xe58a2e][i])
		box(bx - 0.05, 1.45, bz - 0.02, 0.125, 0.07, 0.065, [0xd9d2c0, 0x2d5d7c, 0xd9d2c0, 0xe3b23c, 0x3f7fb5, 0xd9d2c0][i])
	solid(Vector3(-HALF + 0.26, 0.75, 2.6), Vector3(0.44, 1.5, 0.54))
	pieces += 4

## a gondola: two lengths of low shelving back to back, a board at each head. Along z if `along_z` (from z0 to z1,
## its middle at x = c); else along x (from x = z0 to x = z1, its middle at z = c).
func _gondola(c: float, z0: float, z1: float, along_z: bool) -> void:
	var ln := z1 - z0
	if along_z:
		_put(Vector3(c, 0.0, z0), -PI / 2.0)             # the side that looks at -x
		_estante(ln, G_H, G_D, G_YS, false)
		_put(Vector3(c, 0.0, z1), PI / 2.0)              # ...and at +x
		_estante(ln, G_H, G_D, G_YS, false)
		home()
		for z in [z0 - 0.03, z1]:
			box(c - G_D - 0.01, 0.0, z, 2.0 * G_D + 0.02, G_H + 0.03, 0.03, CREAM)
		box(c - 0.05, G_H, z0, 0.1, 0.03, ln, CREAM)
		solid(Vector3(c, G_H / 2.0, (z0 + z1) / 2.0), Vector3(2.0 * G_D + 0.06, G_H, ln + 0.08))
	else:
		_put(Vector3(z0, 0.0, c), 0.0)                   # the side that looks deeper in
		_estante(ln, G_H, G_D, G_YS, false)
		_put(Vector3(z1, 0.0, c), PI)                    # ...and at the door
		_estante(ln, G_H, G_D, G_YS, false)
		home()
		for x in [z0 - 0.03, z1]:
			box(x, 0.0, c - G_D - 0.01, 0.03, G_H + 0.03, 2.0 * G_D + 0.02, CREAM)
		box(z0, G_H, c - 0.05, ln, 0.03, 0.1, CREAM)
		solid(Vector3((z0 + z1) / 2.0, G_H / 2.0, c), Vector3(ln + 0.08, G_H, 2.0 * G_D + 0.06))
	pieces += 3

## In the middle: three gondolas in rows going deeper in, one across at the back, and a pile at the head of each row
func _gondolas() -> void:
	_gondola(-3.5, 4.4, 8.8, true)
	_gondola(0.0, 4.4, 8.8, true)
	_gondola(3.9, 2.8, 8.8, true)
	_gondola(10.5, -3.9, 4.3, false)
	home()
	# a pile of white tubs with red lids at the head of the middle row
	for at in [Vector2(0.0, 3.75)]:
		for lv in range(3):
			for i in range(3 - lv):
				for j in range(2):
					var foot := Vector3(at.x - 0.36 * (2 - lv) / 2.0 + 0.36 * i, 0.3 * lv, at.y - 0.18 + 0.36 * j)
					drum(foot, 0.16, 0.17, 0.27, 0xf2f0ea, 10)
					drum(foot + Vector3(0, 0.27, 0), 0.175, 0.175, 0.03, 0xc9483b, 10)
		solid(Vector3(at.x, 0.45, at.y), Vector3(1.1, 0.9, 0.74))
	# big jugs in a crate at the head of the left row
	box(3.45, 0.0, 1.95, 0.9, 0.12, 0.6, 0x3a5a9a)
	for i in range(4):
		for j in range(2):
			var jx := 3.5 + 0.21 * i
			var jz := 2.0 + 0.27 * j
			box(jx, 0.12, jz, 0.17, 0.3, 0.22, [0x3f7fb5, 0xe58a2e][(i + j) % 2])
			box(jx + 0.05, 0.42, jz + 0.07, 0.07, 0.05, 0.07, 0xf0ede4)
			box(jx, 0.5, jz, 0.17, 0.3, 0.22, [0xe58a2e, 0x3f7fb5][(i + j) % 2])
			box(jx + 0.05, 0.8, jz + 0.07, 0.07, 0.05, 0.07, 0xf0ede4)
	solid(Vector3(3.9, 0.45, 2.25), Vector3(0.94, 0.9, 0.64))
	pieces += 6

# ---------------- the counter and the perfumery ----------------
## By the door, at your right as you come in: a pale counter with a green front, the till, the card machine, a
## little stand of small things
func _counter() -> void:
	home()
	var x0 := COUNTER.position.x
	var x1 := COUNTER.end.x
	var z0 := COUNTER.position.y
	var z1 := COUNTER.end.y
	box(x0, 0.0, z0, x1 - x0, 0.92, z1 - z0, CREAM)
	box(x0 - 0.03, 0.92, z0 - 0.03, x1 - x0 + 0.06, 0.04, z1 - z0 + 0.06, STRIP)
	box(x0 + 0.1, 0.12, z1 - 0.02, x1 - x0 - 0.2, 0.68, 0.034, GREEN)                 # its green front
	_put(Vector3(x0 + 0.55, 0.96, z0 + 0.3), PI)                                    # the till: its screen towards whoever is behind
	box(-0.22, 0.0, -0.2, 0.44, 0.1, 0.4, 0x2a2a2e)
	box(-0.2, 0.1, -0.12, 0.4, 0.06, 0.24, 0x3a3a3e)
	bar(Vector3(0, 0.16, 0.05), Vector3(0, 0.42, 0.12), 0.04, 0.04, 0x2a2a2e)
	box(-0.17, 0.38, 0.1, 0.34, 0.24, 0.03, 0x1a1a1c)
	box(-0.15, 0.4, 0.125, 0.3, 0.2, 0.017, 0x4a7ab0)
	home()
	box(x0 + 1.15, 0.96, z0 + 0.4, 0.08, 0.04, 0.16, 0x2a2a2e)                      # the card machine
	box(x0 + 1.16, 1.0, z0 + 0.42, 0.06, 0.012, 0.08, 0x4a7ab0)
	box(x1 - 0.6, 0.96, z1 - 0.3, 0.4, 0.04, 0.22, WHITE)                           # a stand of small things, towards you
	for i in range(5):
		box(x1 - 0.57 + 0.075 * i, 1.0, z1 - 0.2, 0.05, 0.09 + 0.02 * (i % 2), 0.05, SMALL[(i * 3) % SMALL.size()])
		box(x1 - 0.57 + 0.075 * i, 1.0, z1 - 0.28, 0.05, 0.12, 0.05, SMALL[(i * 3 + 1) % SMALL.size()])
	solid(Vector3((x0 + x1) / 2.0, 0.5, (z0 + z1) / 2.0), Vector3(x1 - x0 + 0.06, 1.0, z1 - z0 + 0.06))
	pieces += 5

## Behind the counter, on the front wall: the perfumery's cabinet -- a low cupboard, a lit white back, glass shelves
## of little boxes and bottles, the green band over it with its word
func _perfumery() -> void:
	var ln := 3.0
	_put(Vector3(-HALF + 0.3, 0.0, 0.0), 0.0)
	box(0.0, 0.0, 0.012, ln, 0.9, 0.44, 0x1f1f22)
	box(-0.02, 0.9, 0.012, ln + 0.04, 0.03, 0.46, 0x2c2c30)
	for i in range(4):                                                              # its doors' lines
		box(0.02 + i * ln / 4.0, 0.06, 0.45, ln / 4.0 - 0.04, 0.78, 0.012, 0x2c2c30)
	box(0.012, 0.93, 0.012, ln - 0.024, SH_H - 0.93, 0.02, "panel")
	for x in [0.0, ln - 0.03]:
		box(x, 0.93, 0.02, 0.03, SH_H - 0.93, 0.3, 0x1f1f22)
	for y in [1.22, 1.5, 1.76]:
		box(0.03, y, 0.042, ln - 0.06, 0.012, 0.26, "cristal")
	for y in [0.93, 1.232, 1.512, 1.772]:
		var x := 0.1
		while x < ln - 0.14:
			_n += 1
			var w := 0.05 + 0.02 * (_n % 3)
			var h := 0.09 + 0.03 * ((_n * 3) % 4)
			box(x, y, 0.12 + 0.03 * (_n % 2), w, h, 0.05, SMALL[(_n * 5) % SMALL.size()])
			if (_n % 3) == 0:                                                       # (a bottle: its stopper)
				box(x + w * 0.3, y + h, 0.135 + 0.03 * (_n % 2), w * 0.4, 0.025, 0.02, SMALL[(_n * 5 + 3) % SMALL.size()])
			goods += 1
			x += w + 0.04 + 0.02 * (_n % 2)
	box(0.0, SH_H, 0.012, ln, FASCIA, 0.36, GREEN)
	_text("Perfumería", Vector3(ln / 2.0, SH_H + FASCIA / 2.0, 0.39), 56, 0xf3f1e8, 0.004)
	home()
	solid(Vector3(-HALF + 0.3 + ln / 2.0, 1.2, 0.24), Vector3(ln, 2.4, 0.48))
	pieces += 6

## the yellow cards hanging from the ceiling: each names the section under it
func _cards() -> void:
	home()
	var cards: Array = [[Vector2(3.0, 3.6), "PRODUCTOS\nLIMPIEZA"], [Vector2(3.0, 9.6), "HOGAR\nY MENAJE"], [Vector2(-2.8, 9.6), "HIGIENE\nPERSONAL"], [Vector2(-3.8, 3.3), "PERFUMERÍA"]]
	for c in cards:
		var at: Vector2 = c[0]
		var words: String = c[1]
		box(at.x - 0.45, 2.2, at.y - 0.012, 0.9, 0.55, 0.024, YELLOW)
		for dx in [-0.35, 0.35]:
			box(at.x + dx - 0.004, 2.75, at.y - 0.004, 0.008, TALL - 2.75, 0.008, 0x8f8a80)
		_text(words, Vector3(at.x, 2.475, at.y + 0.028), 30, 0x3f4a1c, 0.004)
		var back := _text(words, Vector3.ZERO, 30, 0x3f4a1c, 0.004)
		back.transform = _xf * Transform3D(Basis(Vector3.UP, PI), Vector3(at.x, 2.475, at.y - 0.028))
	pieces += 4

func _lamps() -> void:
	home()
	for z in [1.4, 3.4, 5.9, 8.1, 10.2, 12.0]:
		for x in [-4.4, -1.5, 1.5, 4.4]:
			if WELL.grow(0.4).has_point(Vector2(x, z)):
				continue
			box(x - 0.6, TALL - 0.025, z - 0.15, 1.2, 0.04, 0.3, "luz")
			box(x - 0.63, TALL - 0.012, z - 0.18, 1.26, 0.045, 0.36, 0xd8d6cc)
	for at in [Vector3(-3.6, 2.6, 2.6), Vector3(3.6, 2.6, 2.6), Vector3(0.0, 2.6, 2.0), Vector3(0.0, 3.6, 7.0), Vector3(-3.8, 2.6, 7.4), Vector3(3.8, 2.6, 7.4),
			Vector3(-3.0, 2.6, 11.4), Vector3(3.0, 2.6, 11.4)]:
		var lamp := OmniLight3D.new()
		lamp.position = at
		lamp.light_color = Color(1.0, 0.97, 0.92)
		lamp.omni_range = 6.0
		lamp.light_energy = 0.45
		lamp.shadow_enabled = false
		lamp.light_cull_mask = 1 << 10
		add_child(lamp)
