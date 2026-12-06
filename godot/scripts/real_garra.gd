extends "res://scripts/obra.gd"
## The drugstore of the pedestrian Calle Real, west side, next after the brick house going north: "Garra" (the
## user's name, 30 November 2026: "Vamos ahora con la droguería que la llamaremos Garra"; never the real shop's).
## Element 14 of the stretch ("Iremos elemento por elemento, uno a uno, y con atención al detalle"). Texturas's house
## real_15 (Catastro 4192010VJ5649S), handed over to be built by hand.
##
## As Street View of November 2024 has it. Below, two piers clad in pale travertine at the ends and, between them,
## the shop: a display window to the street at each side, on a low plinth of the same stone, and in the middle a
## recess (looked into, not walked into: the map's wall round the block runs along the front), glazed down both sides, with four glass doors in white frames at its back. A beige awning
## over the whole front, a long green board over it with the name in white, and a green banderole standing out of the
## wall between the two balconies. Above, ochre render, two French windows in white with moulded surrounds and low
## iron balconies, a cornice with dentils and tiles: the roof is hipped on the south (it is a little lower than the
## brick house's) and dies into the taller house on the north (no gables: the user, 30 November 2026).
##
## Approved by the user on 30 November 2026, its board's words and its hours too.
## A business, so it keeps hours (open_at; mine, confirmed by the user: the real shop's listing only says it opens at 9:30):
## Monday to Friday 9:30-14 and 17-20:30, Saturday 9:30-14. Open: the awning out, the shop lit behind its glass, the
## card on the door says ABIERTO. Shut: the awning wound up into its box, the shop dark, CERRADO. In Modo Golismeo it
## is always open. Entered by the green arrow before its mouth (entradas.gd): its inside is a set of its own,
## real_garra_dentro.gd (the user, 30 November 2026: "Que se pueda entrar"). No characters. No lamps
## (emission only). The goods in the windows are plain boxes and bottles with no brand.
##
## Frame: origin at the south end of the front (PA, the brick house's north end), +x along it northwards, +z out of
## it (east, into the street). y = 0 the street before the middle of the recess's mouth.
## Measured: referencias/calle_real/LEEME.md.

const DentroS = preload("res://scripts/real_garra_dentro.gd")
const HOUSE := "real_15"
const NAME := "GARRA"
const PA := Vector2(-76.22, -32.89)       # the south end of the front, by the brick house...
const PB := Vector2(-75.3, -38.98)        # ...and its north end
const HOURS := {0: [Vector2(9.5, 14.0), Vector2(17.0, 20.5)], 1: [Vector2(9.5, 14.0), Vector2(17.0, 20.5)], 2: [Vector2(9.5, 14.0), Vector2(17.0, 20.5)],
	3: [Vector2(9.5, 14.0), Vector2(17.0, 20.5)], 4: [Vector2(9.5, 14.0), Vector2(17.0, 20.5)], 5: [Vector2(9.5, 14.0)]}
const PIER_S := 0.48                      # the stone pier at the south end...
const PIER_N := 0.55                      # ...and at the north end
const PIER_D := 0.4                       # how deep they are
const MOUTH0 := 1.35                      # the recess: its mouth from here...
const MOUTH1 := 4.55                      # ...to here...
const REC := 1.6                          # ...and how far back its doors are
const POST := 0.07                        # the white posts of the glazing
const PLINTH := 0.5                       # the windows' plinth, over the street
const SHOP_TOP := 2.55                    # the head of the glazing and of the recess
const DOOR_TOP := 2.3                     # the doors' head (a fixed light over them)
const AWN_BOX := 2.95                     # the awning's box on the wall
const AWN_OUT := 1.25                     # how far out it comes
const AWN_Y0 := 2.98                      # its canvas at the wall...
const AWN_Y1 := 2.62                      # ...and at its front bar
const VAL := 0.15                         # its valance
const SIGN_Y0 := 3.08                     # the long board: its foot...
const SIGN_Y1 := 3.7                      # ...and its top
const BAL_Y := 4.25                       # the balconies' floor
const WIN_HEAD := 6.05                    # the French windows' head
const WINS := [1.9, 4.26]                 # their middles along the front
const WIN_W := 1.0
const BAL_W := 1.5                        # a balcony: how wide...
const BAL_OUT := 0.3                      # ...how far out...
const RAIL := 0.52                        # ...and how high its railing
const FLAG_X := 3.08                      # the banderole: where it stands out of the wall...
const FLAG_Y0 := 4.0                      # ...from here...
const FLAG_Y1 := 6.6                      # ...up to here
const TOP := 7.1                          # the cornice's top
const EAVE := 0.4                         # the tiles' edge, out of the wall
const RH := 2.6                           # half the depth of the range of tiles
const PITCH := 0.36
const GREEN := 0x1f5a45                   # the boards
const GREEN_L := 0xcfe3d6                 # their thin edge
const WORDS := 0xf3f1e8                   # the long board's letters
const WORDS_Y := 0xe9dc9c                 # the banderole's
const WHITE := 0xf0efea                   # the glazing's frames, the windows
const GLASS := 0x24303a
const BLIND := 0xe9e7df
const MOLD := 0xdccfb8                    # the windows' surrounds, the cornice
const SLAB_C := 0xcfc8b8
const FORJA := 0x1d1d20
const LONA := 0xd9c79c                    # the awning's canvas
const LONA_D := 0xc4b186
const ALU := 0xeceae4
const FLOOR := 0x7b6753                   # the recess's polished floor
const CREAM := 0xe9e3d3
const SHELF := 0xd8d6d0
const DARK := 0x2a2a2c
const FLAT := 0x8f8a80
const JOINT := 0xb9ac92                   # the joints between the slabs of stone
const IN_D := 0.9                         # how deep the glimpse of the shop behind the doors is
const GOODS := [0x3f7fb5, 0xd9d2c0, 0xc9483b, 0xe3b23c, 0x4f9a63, 0x8a5aa5, 0xe07a9a, 0x2d5d7c, 0xf0ede4, 0x6fb6c4]

var dentro                                # its inside (real_garra_dentro.gd)
var door: Vector2                         # before its mouth, on the street: the door the green arrow stands before
var mouth: Vector2                        # the middle of the recess's mouth, on the map
var out_of := Vector2.ZERO                # which way is out of its front, on the map
var awning: Array = []                    # each length: [one end of its outer edge, the other (on the map), how high its lowest edge is (the world's height)]
var bare: Rect2                           # where no random furniture comes: under its awning and before its mouth
var is_open := true                       # within its hours (open_at): the awning out, the shop lit
var windows := 0
var balconies := 0
var displays := 0
var leaves := 0                           # the doors' leaves
var fits := false                         # the map's outline still has the two ends of its front
var grounds: Array = []                   # how high the street is at the mouth's two ends and its middle, and under the recess's middle, over its floor (the self-test)
var floor_gap: Array = []                 # how far over its own ground the recess's floor is at each end of the mouth (the self-test)
var ridge_y := 0.0
var _out: Node3D                          # the awning's canvas, its bar, its valance and its arms: out when open, wound up when shut
var _card_on: Label3D
var _card_off: Label3D
var _ln := 0.0
var _ya := 0.0                            # the recess's floor at the south end of the mouth...
var _yb := 0.0                            # ...and at the north end

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"pared":            # the ochre render of the upper floor
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.88, 0.7, 0.45)), 0.1)
		"travertino":       # the pale stone of the piers and the plinths
			m = _glow(Tex.mat("white_plaster_02", Color(0.93, 0.86, 0.72)), 0.1)
		"medianera":        # the plain render of the walls nobody looks at
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.86, 0.8, 0.7)), 0.2)
		"vidrio":           # the shop's glass
			var gm := StandardMaterial3D.new()
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			gm.albedo_color = Color(0.6, 0.72, 0.76, 0.2)
			gm.roughness = 0.12
			gm.metallic_specular = 0.7
			gm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = gm
		"interior":         # the shop behind its doors and at the back of its windows: dim when shut, lit when open
			var im := StandardMaterial3D.new()
			im.albedo_color = Color(0.5, 0.49, 0.46)
			im.roughness = 1.0
			im.emission_enabled = true
			im.emission = Color(1.0, 0.95, 0.84)
			im.emission_energy_multiplier = 0.16
			m = im
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (PB - PA).normalized()
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(PA.x, 0.0, PA.y))
	_ln = PA.distance_to(PB)
	var mid := (MOUTH0 + MOUTH1) / 2.0
	level = MapData.height(spot(mid, 0.45)) + 0.02             # the floor: the street before the middle of the mouth
	transform.origin.y = level
	W.add_child(self)
	var outline: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var on_street: Array = []
	var found := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var hit := p.distance_to(PA) < 0.05 or p.distance_to(PB) < 0.05
		if hit:
			found += 1
		on_street.append(hit)
		outline.append(_here(p))
	fits = found == 2
	var rn := outline.size()
	var skip: Array = []                                 # the front is built apart; the rest are plain walls
	var ia := -1                                         # (where the front's two ends are in the outline)
	var ib := -1
	var front := -1
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
			front = i
		if on_street[i]:
			if (outline[i] as Vector2).x < _ln / 2.0:
				ia = i
			else:
				ib = i
	ring_walls(outline, -1.5, TOP + 0.03, "medianera", skip)
	home()
	# (ring_walls sets each wall 2.5 cm inside its line: a slim post in each inside corner, or one sees through the slit)
	var area2 := 0.0
	for i in range(rn):
		area2 += (outline[i] as Vector2).cross(outline[(i + 1) % rn] as Vector2)
	for i in range(rn):
		var prev := (i + rn - 1) % rn
		if i in skip or prev in skip:
			continue
		var v: Vector2 = outline[i]
		if (v - (outline[prev] as Vector2)).cross((outline[(i + 1) % rn] as Vector2) - v) * area2 < 0.0:
			box(v.x - 0.03, -1.5, v.y - 0.03, 0.06, TOP + 1.51, 0.06, "medianera")
	_ya = ground(MOUTH0, 0.4) + 0.035
	_yb = ground(MOUTH1, 0.4) + 0.035
	floor_gap = [_ya - ground(MOUTH0, 0.4), _yb - ground(MOUTH1, 0.4)]
	grounds = [ground(MOUTH0, 0.4), ground(mid, 0.4), ground(MOUTH1, 0.4), ground(mid, -REC / 2.0)]
	_bajo()
	_alto()
	_rotulos()
	_toldo(false)
	# where each party wall goes from the front's end: the roof follows them
	var south := Vector2(0.0, -8.0)
	var north := Vector2(_ln, -8.0)
	if fits and ia >= 0 and ib >= 0:
		var na: Vector2 = outline[(ia + 1) % rn]
		if na.distance_to(outline[ib]) < 0.01:
			na = outline[(ia + rn - 1) % rn]
		var nb: Vector2 = outline[(ib + 1) % rn]
		if nb.distance_to(outline[ia]) < 0.01:
			nb = outline[(ib + rn - 1) % rn]
		if na.y < -1.0:
			south = na
		if nb.y < -1.0:
			north = nb
	_tejado(outline, south, north)
	home()
	_commit()
	_out = Node3D.new()                  # (what of the awning is only there when it is out)
	_out.name = "ToldoFuera"
	add_child(_out)
	_toldo(true)
	home()
	_commit_merged(_out)
	# what stops you: the whole house (the map's wall round the block runs along its front, so the recess is looked
	# into and not walked into)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(outline)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	door = spot(mid, 0.6)
	mouth = spot(mid, 0.0)
	var c0 := spot(-0.2, -REC)
	var c1 := spot(_ln + 0.2, AWN_OUT + 0.4)
	bare = Rect2(c0, Vector2.ZERO).expand(c1).expand(spot(-0.2, AWN_OUT + 0.4)).expand(spot(_ln + 0.2, -REC))
	if "sin_muebles" in W:
		W.sin_muebles.append(bare)
	dentro = DentroS.new()                 # (its door before the mouth, clear of the awning: the arrow stands a step out from it)
	dentro.build(world, door, spot(mid, 2.2), atan2(out.x, out.y))
	set_open(open_at(0, 12.0))

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

## how high the recess's floor is at this place along the front (it falls with the street)
func _floor(x: float) -> float:
	return lerpf(_ya, _yb, clampf((x - MOUTH0) / (MOUTH1 - MOUTH0), 0.0, 1.0))

# ---------------- the ground floor: the shop ----------------
func _bajo() -> void:
	home()
	# the two piers of stone, and the stone band over the shop, under the awning's box
	box(0.0, -1.5, -PIER_D, PIER_S, SHOP_TOP + 1.5, PIER_D + 0.03, "travertino")
	box(_ln - PIER_N, -1.5, -PIER_D, PIER_N, SHOP_TOP + 1.5, PIER_D + 0.03, "travertino")
	box(0.0, SHOP_TOP, 0.0, _ln, AWN_BOX - 0.06 - SHOP_TOP, 0.03, "travertino")
	for jy in [0.62, 1.24, 1.86, 2.48]:                # (the slabs' joints on the piers)
		box(0.006, jy, 0.018, PIER_S - 0.012, 0.008, 0.024, JOINT)
		box(_ln - PIER_N + 0.006, jy, 0.018, PIER_N - 0.012, 0.008, 0.024, JOINT)
	# the ceiling over the windows and the recess
	box(PIER_S, SHOP_TOP - 0.08, -REC - IN_D - 0.05, _ln - PIER_S - PIER_N, 0.08, REC + IN_D + 0.038, CREAM)
	# the recess: its floor falls with the street, a lip of the same stone at its mouth
	quad(Vector3(MOUTH0, _ya, 0.05), Vector3(MOUTH1, _yb, 0.05), Vector3(MOUTH1, _yb, -REC), Vector3(MOUTH0, _ya, -REC), FLOOR, Vector3.UP)
	quad(Vector3(MOUTH0, -1.0, 0.05), Vector3(MOUTH1, -1.0, 0.05), Vector3(MOUTH1, _yb, 0.05), Vector3(MOUTH0, _ya, 0.05), "travertino", Vector3(0, 0, 1))
	pieces += 2
	_puertas()
	_escaparate(PIER_S, MOUTH0, true)
	_escaparate(MOUTH1, _ln - PIER_N, false)

## The four glass doors at the back of the recess, in white frames, a fixed light over them; the shop shows dim or
## lit behind them. A card hangs on one of the middle leaves.
func _puertas() -> void:
	var x0 := MOUTH0
	var w := MOUTH1 - MOUTH0
	var zb := -REC
	# the shop behind: a shallow room, its back wall with the green band and shelves of goods (dim when shut)
	var fy := maxf(_ya, _yb) + 0.02
	var bx0 := x0 - 0.5
	var bw := w + 1.0
	var zw := zb - IN_D
	box(bx0, -1.0, zw - 0.03, bw, SHOP_TOP + 0.95, 0.03, "interior")
	box(bx0 - 0.03, -1.0, zw, 0.03, SHOP_TOP + 0.95, IN_D - 0.05, "interior")
	box(bx0 + bw, -1.0, zw, 0.03, SHOP_TOP + 0.95, IN_D - 0.05, "interior")
	box(bx0, -1.0, zw, bw, 1.0 + fy, IN_D - 0.08, 0xbdbbb4)
	box(bx0, fy + 2.0, zw, bw, 0.3, 0.3, GREEN)
	var gk := 3
	for sy in [fy + 0.2, fy + 0.62, fy + 1.04, fy + 1.46]:
		box(bx0, sy, zw, bw, 0.025, 0.28, SHELF)
		var gx := bx0 + 0.08
		while gx < bx0 + bw - 0.2:
			var gw := 0.09 + 0.04 * ((gk * 5) % 3)
			box(gx, sy + 0.025, zw + 0.1, gw, 0.16 + 0.05 * ((gk * 3) % 4), 0.1, GOODS[(gk * 3) % GOODS.size()])
			gx += gw + 0.02 + 0.03 * (gk % 2)
			gk += 1
	box(x0, DOOR_TOP, zb - 0.06, w, 0.07, 0.08, WHITE)                           # the transom
	box(x0, SHOP_TOP - 0.14, zb - 0.06, w, 0.06, 0.08, WHITE)                    # the head
	var lw := w / 4.0
	for i in range(5):                                                           # the posts between the leaves
		var px := x0 + i * lw - (0.0 if i == 0 else (POST if i == 4 else POST / 2.0))
		box(px, -0.5, zb - 0.06, POST, SHOP_TOP - 0.14 + 0.5, 0.08, WHITE)
	for i in range(4):
		var a := x0 + i * lw + POST / 2.0 + 0.02
		var b := x0 + (i + 1) * lw - POST / 2.0 - 0.02
		var foot := maxf(_floor(a), _floor(b)) + 0.03
		box(x0 + i * lw, -1.0, zb - 0.07, lw, 1.0 + foot, 0.09, WHITE)             # the sill under it (the floor falls along the doors)
		box(a, foot, zb - 0.02, b - a, 0.09, 0.03, WHITE)                          # each leaf's bottom rail...
		box(a, DOOR_TOP - 0.07, zb - 0.02, b - a, 0.05, 0.03, WHITE)               # ...and its top one
		box(a, foot + 0.09, zb - 0.011, b - a, DOOR_TOP - 0.16 - foot, 0.012, "vidrio")     # its glass
		if i == 1 or i == 2:                                                       # the middle two open: a long handle each
			var hx := (b - 0.1) if i == 1 else (a + 0.07)
			box(hx, foot + 0.85, zb + 0.012, 0.03, 0.5, 0.03, 0xb9bbbd)
		leaves += 1
	# the card on the door
	var cx := x0 + lw * 1.5
	var cy := 1.45
	box(cx - 0.17, cy - 0.07, zb - 0.02, 0.34, 0.14, 0.025, CREAM)
	_card_on = _text("ABIERTO", Vector3(cx, cy, zb + 0.02), 30, 0x1f6a3a, 0.0026)
	_card_off = _text("CERRADO", Vector3(cx, cy, zb + 0.02), 30, 0xa5281f, 0.0026)
	pieces += 6

## A display window between `a` and `b` along the front: a plinth of stone, glass to the street and down the side of
## the recess (`mouth_at_b`: the recess is past b; else before a), white posts and rails, and plain goods on its
## floor and on two shelves at its back.
func _escaparate(a: float, b: float, mouth_at_b: bool) -> void:
	var here := ground((a + b) / 2.0, 0.4)
	var yp := here + PLINTH
	var h := SHOP_TOP - 0.08 - yp
	var w := b - a
	var side := b if mouth_at_b else a                   # the recess's side of it
	var wall := a if mouth_at_b else b                   # the pier's side of it
	box(a, -1.5, -REC, w, yp + 1.5, REC, "travertino")                             # the plinth
	box(a + 0.02, yp + 0.013, -REC + 0.02, w - 0.04, 0.015, REC - 0.06, CREAM)     # its floor
	box(a + 0.012, yp, -REC - 0.036, w - 0.024, h - 0.012, 0.03, "interior")       # its back (just behind its posts)
	box(wall - (0.03 if not mouth_at_b else 0.0), yp, -REC, 0.03, h, REC - PIER_D, CREAM)     # its side by the pier
	# the glass: to the street, and down the recess
	box(a + POST, yp + 0.04, -0.045, w - 2.0 * POST, h - 0.09, 0.012, "vidrio")
	box(side - (0.045 if mouth_at_b else -0.033), yp + 0.04, -REC + POST, 0.012, h - 0.09, REC - 2.0 * POST, "vidrio")
	# the posts: at the corner on the mouth, at the pier, at the back of the recess
	var cpx := (side - POST) if mouth_at_b else side
	box(cpx, yp, -POST, POST, h, POST, WHITE)
	box((wall if mouth_at_b else wall - POST), yp, -POST, POST, h, POST - 0.012, WHITE)
	box(cpx, yp, -REC, POST, h, POST, WHITE)
	# the rails: foot and head, along the street and down the recess
	for y in [yp, yp + h - 0.05]:
		box(a + POST, y, -POST + 0.006, w - 2.0 * POST, 0.05, POST - 0.018, WHITE)
		box(cpx + 0.006, y, -REC + POST, POST - 0.012, 0.05, REC - 2.0 * POST, WHITE)
	# two shelves at the back, and what is on show (no brands: boxes and bottles of plain colours)
	var k := displays * 7
	for sy in [yp + 0.62, yp + 1.2]:
		box(a + 0.08, sy, -REC + 0.04, w - 0.16, 0.02, 0.3, SHELF)
		var x := a + 0.14
		while x < b - 0.24:
			var bw := 0.07 + 0.03 * ((k * 5) % 3)
			var bh := 0.14 + 0.05 * ((k * 3) % 4)
			box(x, sy + 0.02, -REC + 0.1 + 0.02 * (k % 3), bw, bh, 0.08, GOODS[k % GOODS.size()])
			if (k % 3) != 1:                             # (a bottle: a cap on it)
				box(x + bw / 2.0 - 0.015, sy + 0.02 + bh, -REC + 0.125 + 0.02 * (k % 3), 0.03, 0.035, 0.03, GOODS[(k + 4) % GOODS.size()])
			x += bw + 0.05 + 0.02 * (k % 2)
			k += 1
	var x2 := a + 0.16
	while x2 < b - 0.3:                                  # on its floor, nearer the glass: bigger things
		var bw2 := 0.14 + 0.05 * ((k * 2) % 3)
		var bh2 := 0.2 + 0.07 * ((k * 3) % 3)
		box(x2, yp + 0.015, -0.55 - 0.08 * (k % 3), bw2, bh2, 0.14, GOODS[(k * 3) % GOODS.size()])
		x2 += bw2 + 0.09
		k += 1
	displays += 1
	pieces += 12

# ---------------- the upper floor ----------------
func _alto() -> void:
	home()
	var holes: Array = []
	for cx: float in WINS:
		holes.append(Rect2(cx - WIN_W / 2.0, BAL_Y + 0.05, WIN_W, WIN_HEAD - BAL_Y - 0.05))
	masonry(0.0, _ln, SHOP_TOP, TOP - 0.02, holes, [], "pared", "pared")
	for i in range(holes.size()):
		var r: Rect2 = holes[i]
		window(r, WHITE, GLASS, 0)
		if i == 1:                                       # (the north one's blind is part of the way down)
			box(r.position.x + 0.07, r.end.y - 0.07 - r.size.y * 0.3, -DEEP + 0.068, r.size.x - 0.14, r.size.y * 0.3, 0.02, BLIND)
		# its moulded surround, with ears at the head and a key over it
		stone_frame(r, 0.13, 0.035, MOLD)
		box(r.position.x - 0.2, r.end.y - 0.16, 0.0, 0.07, 0.29, 0.03, MOLD)
		box(r.end.x + 0.13, r.end.y - 0.16, 0.0, 0.07, 0.29, 0.03, MOLD)
		box(r.position.x + r.size.x / 2.0 - 0.09, r.end.y + 0.012, 0.0, 0.18, 0.2, 0.055, MOLD)
		windows += 1
		_balcon(r.position.x + r.size.x / 2.0)
	# the cornice, with its dentils (its ends step back in: it is not carried over the neighbours' fronts)
	cornice(0.27, _ln - 0.27, TOP, true, MOLD, 1.0)
	pieces += 2

## A low balcony before a French window: a thin slab and a railing of black iron
func _balcon(cx: float) -> void:
	var x0 := cx - BAL_W / 2.0
	var y := BAL_Y
	box(x0, y - 0.1, -0.012, BAL_W, 0.1, BAL_OUT + 0.032, SLAB_C)
	var zf := BAL_OUT - 0.02
	for q in [[x0, zf], [x0 + BAL_W - 0.03, zf]]:                        # the corner posts
		box(q[0], y, q[1], 0.03, RAIL, 0.03, FORJA)
	for ry in [y + 0.05, y + RAIL - 0.12, y + RAIL - 0.025]:             # the rails: along the front and back to the wall
		box(x0, ry, zf + 0.004, BAL_W, 0.025, 0.022, FORJA)
		box(x0 + 0.004, ry, 0.0, 0.022, 0.025, zf, FORJA)
		box(x0 + BAL_W - 0.026, ry, 0.0, 0.022, 0.025, zf, FORJA)
	var n := int(BAL_W / 0.11)
	for i in range(1, n):                                                # the balusters
		box(x0 + i * BAL_W / n - 0.007, y + 0.075, zf + 0.008, 0.014, RAIL - 0.195, 0.014, FORJA)
	for z in [0.1, 0.19]:
		box(x0 + 0.008, y + 0.075, z, 0.014, RAIL - 0.195, 0.014, FORJA)
		box(x0 + BAL_W - 0.022, y + 0.075, z, 0.014, RAIL - 0.195, 0.014, FORJA)
	balconies += 1
	pieces += 1

# ---------------- the name ----------------
## The long green board over the awning, with the name in the middle and what it sells at each side; and the
## banderole that stands out of the wall between the balconies, read from down the street and from up it.
func _rotulos() -> void:
	home()
	var x0 := 0.15
	var w := _ln - 0.3
	var h := SIGN_Y1 - SIGN_Y0
	box(x0, SIGN_Y0, 0.0, w, h, 0.07, GREEN)
	for y in [SIGN_Y0 + 0.03, SIGN_Y1 - 0.045]:
		box(x0 + 0.04, y, 0.07, w - 0.08, 0.015, 0.012, GREEN_L)
	var ym := (SIGN_Y0 + SIGN_Y1) / 2.0
	_text("Droguería", Vector3(x0 + w * 0.17, ym - 0.01, 0.086), 54, WORDS, 0.004)
	_text(NAME, Vector3(x0 + w / 2.0, ym, 0.086), 92, WORDS, 0.004)
	_text("Perfumería", Vector3(x0 + w * 0.83, ym - 0.01, 0.086), 54, WORDS, 0.004)
	# the banderole: a board edge-on to the wall, held by two arms
	var fx := FLAG_X - 0.06
	var z0 := 0.22
	var fw := 0.58
	box(fx, FLAG_Y0, z0, 0.12, FLAG_Y1 - FLAG_Y0, fw, GREEN)
	for y in [FLAG_Y0 + 0.25, FLAG_Y1 - 0.3]:
		box(FLAG_X - 0.02, y, 0.0, 0.04, 0.04, z0, DARK)
	var zc := z0 + fw / 2.0
	var head := FLAG_Y1 - 0.2
	var south := Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0))        # read walking up the street (northwards)
	var north := Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0))        # read walking down it
	for side in [[south, fx - 0.014, "PERFUMERÍA", fx - 0.012], [north, fx + 0.134, "DROGUERÍA", fx + 0.12]]:
		var bs: Basis = side[0]
		var sx: float = side[1]
		var word: String = side[2]
		var lx: float = side[3]
		var head_l := _text(NAME, Vector3.ZERO, 30, WORDS, 0.0034)
		head_l.transform = _xf * Transform3D(bs, Vector3(sx, head, zc))
		box(lx, head - 0.17, z0 + 0.05, 0.012, 0.012, fw - 0.1, GREEN_L)        # a thin line under the name
		var room := head - 0.3 - (FLAG_Y0 + 0.12)
		var pitch := room / word.length()
		for i in range(word.length()):
			var l := _text(word.substr(i, 1), Vector3.ZERO, 44, WORDS_Y, 0.004)
			l.transform = _xf * Transform3D(bs, Vector3(sx, head - 0.3 - (i + 0.5) * pitch, zc))
	pieces += 3

# ---------------- the awning ----------------
## Over the whole front: its box on the wall, the canvas falling out to its front bar (a thin box: it is seen from
## under it too), the valance, an arm at each end.
func _toldo(out: bool) -> void:
	home()
	var x0 := 0.1
	var x1 := _ln - 0.1
	var xm := (x0 + x1) / 2.0
	var z1 := AWN_OUT - 0.03
	if not out:                          # its box on the wall, always there (the canvas winds up into it), and where it reaches
		box(x0, AWN_BOX, 0.0, x1 - x0, 0.12, 0.11, ALU)
		pieces += 1
		awning.append([spot(x0, AWN_OUT + 0.012), spot(x1, AWN_OUT + 0.012), level + AWN_Y1 - 0.05 - VAL])
		return
	bar(Vector3(xm, AWN_Y0, 0.11), Vector3(xm, AWN_Y1, z1), x1 - x0, 0.024, LONA)
	box(x0, AWN_Y1 - 0.05, z1, x1 - x0, 0.06, 0.06, ALU)
	box(x0, AWN_Y1 - 0.05 - VAL, AWN_OUT - 0.012, x1 - x0, VAL, 0.024, LONA_D)
	for x in [x0 + 0.06, x1 - 0.09]:
		bar(Vector3(x, AWN_Y0 - 0.06, 0.11), Vector3(x, AWN_Y1 - 0.07, z1 - 0.02), 0.03, 0.03, ALU)

## whether it is open then (day: 0 Monday ... 6 Sunday). Hours of mine, confirmed by the user (30 November 2026).
func open_at(day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	var d := posmod(day, 7)
	if not HOURS.has(d):
		return false
	for h: Vector2 in HOURS[d]:
		if hour >= h.x and hour < h.y:
			return true
	return false

## open: the awning out, the shop lit behind its glass, ABIERTO on the door; shut: the canvas wound up, the shop dark, CERRADO
func set_open(on: bool) -> void:
	is_open = on
	if dentro != null:
		dentro.open = on
	if _out != null:
		_out.visible = on
	if _card_on != null:
		_card_on.visible = on
	if _card_off != null:
		_card_off.visible = not on
	if _mats.has("interior"):
		(_mats["interior"] as StandardMaterial3D).emission_energy_multiplier = 0.16 if on else 0.015

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var want: bool = open_at(int(game.weekday), float(game.clock))
		if want != is_open:
			set_open(want)

# ---------------- the roof ----------------
## where the line from `a` to `b` is at the depth z
func _at(a: Vector2, b: Vector2, z: float) -> Vector2:
	if absf(b.y - a.y) < 0.001:
		return Vector2(a.x, z)
	return Vector2(lerpf(a.x, b.x, (z - a.y) / (b.y - a.y)), z)

## The flat behind and a range of tiles along the front, their edge out over the cornice: hipped on the south (the
## brick house's own hip comes down to the same party wall) and dying into the taller house's wall on the north
## (`south`, `north`: where each party wall goes from the front's end).
func _tejado(outline: Array, south: Vector2, north: Vector2) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(outline)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), FLAT, Vector3.UP)
	var y0 := TOP + 0.02
	var yr := y0 + PITCH * RH
	ridge_y = yr
	var ka := Vector2.ZERO
	var kb := Vector2(_ln, 0.0)
	var zr := EAVE - RH
	var zi := EAVE - 2.0 * RH
	var es := Vector2(0.0, EAVE)
	var en := Vector2(_ln, EAVE)
	var tn := _at(kb, north, zr)
	var back_n := _at(kb, north, zi)
	var back_s := _at(ka, south, zi)
	var ts := Vector2(RH, zr)
	roof([_v(es, y0), _v(en, y0), _v(tn, yr), _v(ts, yr)])
	roof([_v(back_s, y0), _v(ts, yr), _v(tn, yr), _v(back_n, y0)])
	roof([_v(back_s, y0), _v(es, y0), _v(ts, yr)])
	for q in [[es, ts], [back_s, ts]]:                  # (the hips' tiles stop short of the eaves' corners)
		ridge(_v(q[0], y0).lerp(_v(q[1], yr), 0.08), _v(q[1], yr))
	ridge(_v(ts, yr), _v(tn, yr))
