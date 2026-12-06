extends "res://scripts/obra.gd"
## The Clínica Veterinaria Matritellus (the user, 29 November 2026: "Vamos con el centro veterinario madridejos. Lo
## llamaremos Clínica Veterinaria Matritellus", and "Sin azafrán pero con galletas para perro en la puerta"): the real
## Centro Veterinario Madridejos, on the little one-way street that leaves the Calle del Arroyuelo Medio to the north
## (the map's road with no name; the real address is on the Arroyuelo Medio). Built by hand on Catastro's plot
## 4094306VJ5649S, which the map no longer raises (tools/bake_godot.py: VET_RC); referencias/veterinario/. Measures:
## Catastro (its three parts: the house of two floors, the strip of its floor above standing out over the pavement,
## the covered yard behind), the user's photograph and Street View of November 2024.
##
## The front, from its south end (the left, seen from the street), in two stretches that meet at a slight corner:
##   - the ground floor of pale sandstone facing, its foot a shade darker: the clinic's own door of white aluminium
##     and glass, two little plaques beside it; the shop's window with its awning rolled up and the board over it
##     (CLÍNICA VETERINARIA in green); past the corner a window behind a white grille with the big board over it
##     (CLÍNICA VETERINARIA / MATRITELLUS / ALIMENTACIÓN · ACCESORIOS, a paw beside the name); the house's door of
##     studded dark wood in its brown frame, a little grille over it; another window behind its grille, its blind down;
##   - the floor above of orange render, standing half a metre out over the ground floor: three windows of white
##     aluminium in deep reveals (blinds part down, shut, nearly up), a box of render under the two north ones; the
##     street lamp on its arm; the white sign standing out from the south corner (the user's name on both sides);
##   - the roof terrace's parapet: four raised stretches whose tops rise a little to the north, a railing with green
##     netting between them; the aerial.
## Behind and beside: plain cement party walls, the terrace's red tiles, the covered yard's flat roof; the low brick
## wall with a white door that shuts the gap to the house to the north; the pavement laid from the wall to the map's
## own pavement (which stops short of it), its kerb, and the two clipped trees before the door.
## No saffron (the user's word). No house numbers, telephones or the real name (the game shows none).
## Its inside (the user, the same day: "Haz el interior de la clínica ... Que aparezcan las galletas para perro dentro y
## que en el mostrador te reciba un cocker spaniel adulto apoyado en el mostrador como si trabajase allí") is a set of
## its own, veterinario_dentro.gd, walked into by the green arrow before the clinic's door (entradas.gd) while it is
## open: the real hours (Google Maps), Monday to Friday 10:00-13:30 and 17:30-20:30, Saturday 10:00-13:00, shut on
## Sundays; a card on the door's glass says which (ABIERTO / CERRADO). The dog biscuits are perros.gd's (Sistemas):
## they are bought inside, at `dentro.galletas`; `galletas`, on the pavement, is the spot they had before the inside.
##
## Frame: the map's own metres (x east, z south), y = 0 the ground before the clinic's door. Each wall is built in its
## own frame (obra.face: +x along it from its left end seen from outside, +z out of it).

const READY := true
const NAME := "Clínica Veterinaria Matritellus"        # (the user's name, 29 Nov 2026)
const DentroS = preload("res://scripts/veterinario_dentro.gd")
const AcerasAltas = preload("res://scripts/aceras_altas.gd")
const HOURS := {0: [[10.0, 13.5], [17.5, 20.5]], 1: [[10.0, 13.5], [17.5, 20.5]], 2: [[10.0, 13.5], [17.5, 20.5]], 3: [[10.0, 13.5], [17.5, 20.5]],
	4: [[10.0, 13.5], [17.5, 20.5]], 5: [[10.0, 13.0]]}        # when it is open (0 Monday; hours of the day): mornings and evenings, Saturday mornings, never on Sundays
const B := Vector2(-153.64, -212.35)                    # the front's south end, on the party wall...
const K := Vector2(-152.04, -216.32)                    # ...its slight corner...
const A := Vector2(-150.2, -224.31)                     # ...and its north end
const RING: Array = [Vector2(-159.86, -220.38), Vector2(-163.24, -222.75), Vector2(-159.85, -227.02), Vector2(-157.73, -226.43), Vector2(-156.72, -226.14),
	Vector2(-150.2, -224.31), Vector2(-152.04, -216.32), Vector2(-153.64, -212.35), Vector2(-157.05, -214.34), Vector2(-159.86, -215.98), Vector2(-157.87, -218.98),
	Vector2(-157.0, -218.3), Vector2(-156.36, -221.1), Vector2(-156.64, -221.56), Vector2(-159.44, -222.19)]      # Catastro's part of two floors (edges 5 and 6 are the front)
const PATIO: Array = [Vector2(-157.87, -218.98), Vector2(-159.86, -220.38), Vector2(-159.44, -222.19), Vector2(-156.64, -221.56), Vector2(-156.36, -221.1), Vector2(-157.0, -218.3)]      # its covered yard, one floor
const NEXT := Vector2(-149.2, -228.5)                   # the corner of the house to the north: the brick wall runs to it
const DOWN := -3.0
const G1 := 3.05                    # the ground floor's stone ends and the floor above begins, standing...
const OV := 0.5                     # ...this far out (Catastro: 0.65; the photographs: about half a metre)
const SILL := 4.15                  # the sills of the floor above
const WIN_H := 1.25
const ROOF := 6.15                  # the terrace's floor
const PAR := 6.55                   # the top of its parapet where it is low
const PIER := 6.95                  # ...and of its raised stretches, at their south end; they rise...
const PIER_UP := 0.14               # ...this much to their north end
const RAIL := 6.98                  # the railing's top
const DOOR := [0.5, 1.45]           # the clinic's door (metres from the south end)...
const SHOP := [1.95, 3.85]          # ...and the shop's window
const WIN1 := [0.55, 1.95]          # past the corner (metres from it): the window under the big board...
const DOOR2 := [3.3, 4.55]          # ...the house's door...
const WIN2 := [5.7, 7.4]            # ...and the north window
const UP_S := [[1.2, 2.3, 0.45]]                        # the windows above, south stretch: from, to, how far down the blind is...
const UP_N := [[1.0, 2.1, 1.0], [4.6, 6.5, 0.18]]       # ...and north stretch (those two with a box of render under them)
const PIERS := [[0.0, 0.95], [2.75, 5.05], [7.0, 9.1], [11.75, 99.0]]      # the parapet's raised stretches, along the whole front from its south end
const TREES := [[0, 1.15, 1.55, 0.0], [1, 1.3, 1.5, 0.45]]                 # the clipped trees: which stretch, along it, out from it, how far its head leans north
const ALU := 0xf2f2ee               # white aluminium
const GREEN := 0x2f7a4a             # the boards' letters
const DARKWOOD := 0x47281a
const LEAF := 0x3c5a2a

var door: Vector2                   # before the clinic's door, on its pavement (the self-test)
var galletas: Vector2               # where the dog biscuits went, by that door, before it had an inside (now: dentro.galletas)
var dentro                          # its inside (veterinario_dentro.gd)
var is_open := false                # (its hours: open_at)
var _abierto: Label3D               # the card on the door's glass: one word or the other
var _cerrado: Label3D
var outline: PackedVector2Array     # the whole plot, on the map
var apron: PackedVector2Array       # the pavement laid before it, on the map
var on_high := false                # it stands on a high pavement (aceras_altas.gd: the row's, on its wall of rubble), which is its pavement then
var edge := 0.0                     # how far from the street's middle the map's own pavement ends (the self-test)
var trees := 0
var signs: Array = []               # what its boards read
var b2: Vector2                     # the floor above's corners, standing out
var k2: Vector2
var a2: Vector2
var _ds: Vector2
var _dn: Vector2
var _os: Vector2
var _on: Vector2

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"naranja":          # the floor above's render (Street View, overcast: about 224, 144, 80)
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.55, 0.27)), 0.08)
		"piedra":           # the ground floor's facing of pale sandstone slabs (Street View: about 215, 200, 170)
			m = _glow(Tex.mat("stone_tile_wall@1.6", Color(1.0, 0.9, 0.72)), 0.1)
		"zocalo":           # ...and its foot, a shade darker
			m = Tex.mat("stone_tile_wall@1.6", Color(0.86, 0.74, 0.55))
		"medianera":        # the party walls' bare cement
			m = Tex.mat("plastered_wall_04", Color(0.72, 0.71, 0.69))
		"ladrillo":         # the yard wall's red brick
			m = Tex.mat("brick_wall_003@1.0", Color(0.92, 0.66, 0.56))
		"terraza":          # the terrace's red tiles
			m = Tex.mat("granite_tile_03@1.2", Color(0.82, 0.5, 0.4), false)
		"acera":            # the pavement before it
			m = Tex.mat("granite_tile_03@1.6", Color(0.9, 0.82, 0.74), false)
		"cristal":
			var gm := StandardMaterial3D.new()
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			gm.albedo_color = Color(0.3, 0.36, 0.38, 0.35)
			gm.roughness = 0.15
			gm.metallic_specular = 0.5
			m = gm
		"sala":             # the shop window's inside, lit a little
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Color(0.9, 0.89, 0.84)
			sm.emission_enabled = true
			sm.emission = Color(0.96, 0.95, 0.9)
			sm.emission_energy_multiplier = 0.35
			m = sm
		"malla":            # the green netting behind the terrace's railings
			var nm := StandardMaterial3D.new()
			nm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			nm.albedo_color = Color(0.28, 0.42, 0.3, 0.7)
			nm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = nm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	_ds = (K - B).normalized()
	_dn = (A - K).normalized()
	_os = Vector2(-_ds.y, _ds.x)                         # out of the south stretch, into the street...
	_on = Vector2(-_dn.y, _dn.x)                         # ...and out of the north one
	door = B + _ds * ((DOOR[0] + DOOR[1]) / 2.0) + _os * 1.1
	galletas = B + _ds * 1.7 + _os * 0.95                # (between the door and the shop's window, clear of both)
	var high: float = AcerasAltas.top_at(door)           # (the row's high pavement, where the map has it: the clinic stands on its floor)
	on_high = not is_nan(high)
	level = high if on_high else MapData.height(door)
	transform = Transform3D(Basis.IDENTITY, Vector3(0, level, 0))
	W.add_child(self)
	b2 = B + _os * OV
	a2 = A + _on * OV
	var meet = Geometry2D.line_intersects_line(b2, _ds, a2, _dn)
	k2 = meet if meet != null else K + (_os + _on).normalized() * OV
	outline = PackedVector2Array(RING.slice(0, 11))      # (the two floors and the yard together: the yard's west edge closes it)
	_ground_floor()
	_upper()
	_parapet()
	_rest()
	_signs()
	_yard_wall()
	_apron()
	_trees()
	home()
	_commit()
	for part in Geometry2D.decompose_polygon_in_convex(outline):
		_prism(Array(part), DOWN, PAR)
	MapData.outlines.append(outline)
	if not MapData._wall_grid.is_empty():
		for i in range(outline.size()):
			var a: Vector2 = outline[i]
			var c: Vector2 = outline[(i + 1) % outline.size()]
			MapData._grid_add(MapData._wall_grid, a.min(c), a.max(c), [a, c])
	var mid: Vector2 = B + _ds * ((DOOR[0] + DOOR[1]) / 2.0)
	dentro = DentroS.new()                               # (its door a little inside the glass: the arrow stays on the pavement, short of the tree)
	dentro.build(world, mid - _os * 0.35, mid + _os * 0.95, atan2(_os.x, _os.y))
	set_open(open_at(0, 12.0))

## whether the clinic is open then (day: 0 Monday ... 6 Sunday)
func open_at(day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	for h in HOURS.get(posmod(day, 7), []):
		if hour >= float(h[0]) and hour < float(h[1]):
			return true
	return false

func set_open(on: bool) -> void:
	is_open = on
	if dentro != null:
		dentro.open = on
	if _abierto != null:
		_abierto.visible = on
		_cerrado.visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var want: bool = open_at(int(game.weekday), float(game.clock))
		if want != is_open:
			set_open(want)

# ---------------- helpers ----------------
## the ground about it is the high pavement's floor, where it stands on one
func ground(x: float, z: float) -> float:
	if on_high:
		var t: float = AcerasAltas.top_at(Vector2(x, z))
		if not is_nan(t):
			return t - level
	return super(x, z)

## how high the ground is before the wall being built, x along it
func _gl(x: float, z := 0.4) -> float:
	var p := _xf * Vector3(x, 0, z)
	return ground(p.x, p.z)

## where a spot of the wall being built is on the map
func _on_map(x: float, z: float) -> Vector2:
	var p := _xf * Vector3(x, 0, z)
	return Vector2(p.x, p.z)

## A window of white aluminium in its hole (the wall leaves it DEEP back): the dark glass, the frame, its leaves, the
## blind `blind` of the way down (0: up), a sill. Every piece stops short of the next one's face.
func _alu(r: Rect2, leaves: int, blind: float, sill := true) -> void:
	var x0 := r.position.x
	var y0 := r.position.y
	var w := r.size.x
	var h := r.size.y
	box(x0 - 0.05, y0 - 0.05, -DEEP - 0.03, w + 0.1, h + 0.1, 0.05, 0x1d262c)           # the dark room behind (5 cm into the wall all round)
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06]]:
		box(q[0], q[1], -0.27, q[2], q[3], 0.06, ALU)
	for i in range(1, leaves):
		box(x0 + w * i / leaves - 0.03, y0 + 0.055, -0.265, 0.06, h - 0.11, 0.05, ALU)       # (5 mm into the rails: no end of it flush with the blind's)
	if blind > 0.01:
		var drop := (h - 0.112) * clampf(blind, 0.0, 1.0)
		box(x0 + 0.06, y0 + h - 0.052 - drop, -0.255, w - 0.12, drop, 0.03, 0xe9e8e2)
		var n := int(drop / 0.09)
		for k in range(1, n + 1):
			box(x0 + 0.06, y0 + h - 0.052 - k * 0.09, -0.225, w - 0.12, 0.012, 0.012, 0xc9c8c1)
	if sill:
		box(x0 - 0.06, y0 - 0.05, -0.2, w + 0.12, 0.062, 0.25, 0xe6e2d8)

## a raised stretch of the parapet from x0 to x1 of the wall being built, its top at t0 and t1
func _pier(x0: float, x1: float, t0: float, t1: float) -> void:
	pieces += 1
	var th := 0.22
	quad(Vector3(x0, PAR, 0), Vector3(x1, PAR, 0), Vector3(x1, t1, 0), Vector3(x0, t0, 0), "naranja", Vector3(0, 0, 1))
	quad(Vector3(x0, PAR, -th), Vector3(x1, PAR, -th), Vector3(x1, t1, -th), Vector3(x0, t0, -th), "naranja", Vector3(0, 0, -1))
	quad(Vector3(x0, t0, -th), Vector3(x1, t1, -th), Vector3(x1, t1, 0), Vector3(x0, t0, 0), "naranja", Vector3(0, 1, 0))
	quad(Vector3(x0, PAR, -th), Vector3(x0, PAR, 0), Vector3(x0, t0, 0), Vector3(x0, t0, -th), "naranja", Vector3(-1, 0, 0))
	quad(Vector3(x1, PAR, -th), Vector3(x1, PAR, 0), Vector3(x1, t1, 0), Vector3(x1, t1, -th), "naranja", Vector3(1, 0, 0))

## a stretch of railing over the low parapet, with its green netting
func _railing(x0: float, x1: float) -> void:
	if x1 - x0 < 0.2:
		return
	var n := maxi(1, int(round((x1 - x0) / 1.1)))
	for i in range(n + 1):
		box(lerpf(x0, x1 - 0.03, float(i) / n), PAR, -0.125, 0.03, RAIL - PAR, 0.03, 0x8d9296)
	box(x0, RAIL, -0.13, x1 - x0, 0.03, 0.04, 0x8d9296)
	box(x0, PAR + 0.2, -0.12, x1 - x0, 0.02, 0.02, 0x8d9296)
	pieces += 1
	quad(Vector3(x0, PAR + 0.01, -0.14), Vector3(x1, PAR + 0.01, -0.14), Vector3(x1, RAIL - 0.01, -0.14), Vector3(x0, RAIL - 0.01, -0.14), "malla", Vector3(0, 0, 1))

# ---------------- the ground floor ----------------
func _ground_floor() -> void:
	# the south stretch: the clinic's door, the shop's window
	var ln := face(B, K)
	var g := _gl(ln / 2.0)
	var shop := Rect2(SHOP[0], g + 0.75, SHOP[1] - SHOP[0], 1.4)
	masonry(0.0, ln, DOWN, G1, [Rect2(DOOR[0], DOWN, DOOR[1] - DOOR[0], g + 2.15 - DOWN), shop], [Rect2(0.0, DOWN, ln, g + 0.95 - DOWN)], "piedra", "zocalo")
	_clinic_door(g)
	_shop_window(shop)
	for q in [[0.13, 1.35, 0.24, 0.32], [0.15, 1.02, 0.2, 0.26]]:                        # the two little plaques by the door (blank: the game shows no names of people)
		box(q[0], g + q[1], 0.0, q[2], q[3], 0.014, 0xf0efe9)
		box(q[0] + 0.02, g + q[1] + 0.02, 0.014, q[2] - 0.04, q[3] - 0.04, 0.012, 0xd9dde0)
	# the north stretch: a window, the house's door, a window
	ln = face(K, A)
	g = _gl(ln / 2.0)
	var w1 := Rect2(WIN1[0], g + 0.95, WIN1[1] - WIN1[0], 1.3)
	var w2 := Rect2(WIN2[0], g + 0.95, WIN2[1] - WIN2[0], 1.3)
	var d2 := Rect2(DOOR2[0], DOWN, DOOR2[1] - DOOR2[0], g + 2.55 - DOWN)
	masonry(0.0, ln, DOWN, G1, [w1, d2, w2], [Rect2(0.0, DOWN, ln, g + 0.95 - DOWN)], "piedra", "zocalo")
	_alu(w1, 2, 0.0)
	grille(w1, 0.12, ALU)
	_alu(w2, 2, 1.0)
	grille(w2, 0.12, ALU)
	_house_door(g)
	box(7.72, g + 0.35, 0.0, 0.3, 0.22, 0.02, 0x8a8d90)                                  # the meters' little grey door by the north corner
	home()

## the clinic's door: white aluminium, a leaf of glass with a white rail across, a fixed light over it, notices on it
func _clinic_door(g: float) -> void:
	var x0: float = DOOR[0]
	var w: float = DOOR[1] - DOOR[0]
	box(x0 - 0.05, g - 0.3, -DEEP - 0.03, w + 0.1, 2.5, 0.05, 0x2a3338)
	box(x0, g - 0.3, -0.34, w, 0.32, 0.34, 0xcfc6b4)                                      # its step of stone, level with the pavement
	for q in [[x0, 0.02, 0.07, 2.13], [x0 + w - 0.07, 0.02, 0.07, 2.13], [x0 + 0.07, 2.08, w - 0.14, 0.07], [x0 + 0.07, 1.72, w - 0.14, 0.06], [x0 + 0.07, 0.02, w - 0.14, 0.12], [x0 + 0.07, 0.86, w - 0.14, 0.06]]:
		box(q[0], g + q[1], -0.26, q[2], q[3], 0.06, ALU)
	pieces += 1
	quad(Vector3(x0 + 0.07, g + 0.14, -0.235), Vector3(x0 + w - 0.07, g + 0.14, -0.235), Vector3(x0 + w - 0.07, g + 2.08, -0.235), Vector3(x0 + 0.07, g + 2.08, -0.235), "cristal", Vector3(0, 0, 1))
	for q in [[0.16, 1.2, 0.26, 0.36, 0xf4efe0], [0.5, 1.28, 0.24, 0.3, 0x9cc7e0], [0.2, 0.98, 0.22, 0.16, 0xf2d86a]]:      # notices stuck inside the glass
		box(x0 + q[0], g + q[1], -0.25, q[2], q[3], 0.004, int(q[4]))
	box(x0 + w - 0.16, g + 1.0, -0.2, 0.03, 0.3, 0.04, 0xb9bcc0)                          # its handle
	box(x0 + 0.5, g + 0.98, -0.252, 0.3, 0.18, 0.012, 0xf4f4f0)                           # the card that says whether it is open
	_abierto = _text("ABIERTO", Vector3(x0 + 0.65, g + 1.07, -0.22), 18, GREEN, 0.003)
	_cerrado = _text("CERRADO", Vector3(x0 + 0.65, g + 1.07, -0.22), 18, 0xb0302a, 0.003)

## the shop's window: white frame in three lights, the display behind the glass (sacks and tins of no brand), the
## awning rolled up in its box over it
func _shop_window(r: Rect2) -> void:
	var x0 := r.position.x
	var y0 := r.position.y
	var w := r.size.x
	var h := r.size.y
	var deep := 1.1
	box(x0 - 0.05, y0 - 0.05, -deep - 0.05, w + 0.1, h + 0.1, 0.05, "sala")              # the display's back...
	box(x0 - 0.05, y0 - 0.05, -deep, w + 0.1, 0.05 + 0.012, deep - DEEP + 0.02, 0xd8d2c4)     # ...its floor...
	box(x0 - 0.05, y0 + h - 0.012, -deep, w + 0.1, 0.05 + 0.012, deep - DEEP + 0.02, 0xe9e7e0)   # ...its ceiling...
	box(x0 - 0.045, y0, -deep, 0.045 + 0.012, h, deep - DEEP + 0.015, 0xe9e7e0)          # ...and its sides (5 mm short of the floor's ends and front)
	box(x0 + w - 0.012, y0, -deep, 0.045 + 0.012, h, deep - DEEP + 0.015, 0xe9e7e0)
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06], [x0 + w / 3.0 - 0.025, y0 + 0.06, 0.05, h - 0.12], [x0 + 2.0 * w / 3.0 - 0.025, y0 + 0.06, 0.05, h - 0.12]]:
		box(q[0], q[1], -0.27, q[2], q[3], 0.06, ALU)
	pieces += 1
	quad(Vector3(x0 + 0.06, y0 + 0.06, -0.245), Vector3(x0 + w - 0.06, y0 + 0.06, -0.245), Vector3(x0 + w - 0.06, y0 + h - 0.06, -0.245), Vector3(x0 + 0.06, y0 + h - 0.06, -0.245), "cristal", Vector3(0, 0, 1))
	box(x0 - 0.06, y0 - 0.05, -0.2, w + 0.12, 0.062, 0.25, 0xe6e2d8)                      # its sill
	# the display: a shelf across, sacks of feed standing on the floor, tins and boxes on the shelf, a cat's scratching post
	box(x0 + 0.1, y0 + 0.72, -0.95, w - 0.2, 0.03, 0.4, 0xf1efe8)
	var sacks := [0xc94f3d, 0x3f7fb5, 0xe2b93b, 0x4f9a5c, 0x8a5aa8]
	for i in range(5):
		box(x0 + 0.14 + i * 0.34, y0 + 0.012, -0.8 + 0.06 * (i % 2), 0.28, 0.5, 0.16, int(sacks[i]))
		box(x0 + 0.17 + i * 0.34, y0 + 0.2, -0.64 + 0.06 * (i % 2), 0.22, 0.16, 0.012, 0xf4f1e6)
	for i in range(7):
		box(x0 + 0.16 + i * 0.23, y0 + 0.75, -0.86, 0.15, 0.14 + 0.07 * (i % 3), 0.15, int(sacks[(i + 2) % 5]))
	drum(Vector3(x0 + w - 0.2, y0 + 0.012, -0.55), 0.05, 0.05, 0.55, 0xc8b28c, 8)
	box(x0 + w - 0.34, y0 + 0.56, -0.69, 0.28, 0.04, 0.28, 0x9a8468)
	# the awning rolled up in its box, a striped edge hanging
	box(x0 - 0.04, y0 + h + 0.03, 0.0, w + 0.08, 0.17, 0.2, 0xe4dccb)
	for i in range(8):
		box(x0 + 0.02 + i * (w - 0.04) / 8.0, y0 + h - 0.05, 0.17, (w - 0.04) / 16.0, 0.08, 0.012, 0xb99a62)

## the house's door: dark wood in two leaves of panels with studs, in a brown frame, a little grille over it
func _house_door(g: float) -> void:
	var x0: float = DOOR2[0]
	var w: float = DOOR2[1] - DOOR2[0]
	box(x0 - 0.05, g - 0.3, -DEEP - 0.03, w + 0.1, 2.9, 0.05, 0x2a1d14)
	box(x0, g - 0.3, -0.34, w, 0.33, 0.36, 0xcfc6b4)                                      # the step
	door_frame(Rect2(x0, g + 0.03, w, 2.514), 0.11, 0.035, DARKWOOD)      # (its lintel 6 mm under the hole's head: not flush with it)
	for side in range(2):
		var lx := x0 + 0.012 + side * (w / 2.0)
		var lw := w / 2.0 - 0.024
		box(lx, g + 0.03, -0.3, lw, 2.07, 0.06, 0x4d2f1f)
		for q in [[0.06, 0.1, 0.5], [0.06, 0.68, 0.62], [0.06, 1.38, 0.6]]:                # its raised panels
			box(lx + q[0], g + 0.03 + q[1], -0.24, lw - 0.12, q[2], 0.02, 0x573623)
	studs(x0 + 0.12, x0 + w - 0.12, g + 0.2, g + 1.9, -0.215, 4, 5, 0x3a2a20)
	box(x0 + w / 2.0 - 0.012, g + 0.03, -0.24, 0.024, 2.07, 0.03, 0x4a2c1a)
	box(x0 + 0.012, g + 2.1, -0.3, w - 0.024, 0.07, 0.07, DARKWOOD)                       # the rail over the leaves...
	box(x0 + 0.012, g + 2.17, -0.3, w - 0.024, 0.36, 0.03, 0x1c1410)                     # ...and the little grille over it
	for i in range(1, 8):
		box(x0 + w * i / 8.0 - 0.008, g + 2.17, -0.27, 0.016, 0.36, 0.016, IRON)
	box(x0 + w / 2.0 + 0.07, g + 1.05, -0.215, 0.03, 0.14, 0.03, 0x8a7a4a)               # the knocker

# ---------------- the floor above ----------------
func _upper() -> void:
	pieces += 2                                                                          # the underside of what stands out
	quad(Vector3(B.x, G1, B.y), Vector3(K.x, G1, K.y), Vector3(k2.x, G1, k2.y), Vector3(b2.x, G1, b2.y), "naranja", Vector3.DOWN)
	quad(Vector3(K.x, G1, K.y), Vector3(A.x, G1, A.y), Vector3(a2.x, G1, a2.y), Vector3(k2.x, G1, k2.y), "naranja", Vector3.DOWN)
	_plain(B, b2, G1, PAR, "naranja")                                                    # its two ends
	_plain(a2, A, G1, PAR, "naranja")
	var ln := face(b2, k2)
	var holes: Array = []
	for w in UP_S:
		holes.append(Rect2(w[0], SILL, w[1] - w[0], WIN_H))
	masonry(0.0, ln, G1, PAR, holes, [], "naranja")
	for w in UP_S:
		_alu(Rect2(w[0], SILL, w[1] - w[0], WIN_H), 2, w[2])
	box(0.0, G1, 0.0, ln, 0.06, 0.03, 0xb9703a)                                          # the moulding along its foot
	box(0.0, ROOF - 0.05, -0.2, ln, PAR - ROOF + 0.05, 0.19, "naranja")                  # the parapet's thickness
	_lamp(3.45)
	ln = face(k2, a2)
	holes = []
	for w in UP_N:
		holes.append(Rect2(w[0], SILL, w[1] - w[0], WIN_H))
	masonry(0.0, ln, G1, PAR, holes, [], "naranja")
	for w in UP_N:
		_alu(Rect2(w[0], SILL, w[1] - w[0], WIN_H), 3 if w[1] - w[0] > 1.5 else 2, w[2])
		box(w[0] - 0.06, SILL - 0.86, 0.0, w[1] - w[0] + 0.12, 0.8, 0.05, "naranja")     # the box of render under it
	box(0.0, G1, 0.0, ln, 0.06, 0.03, 0xb9703a)
	box(0.0, ROOF - 0.05, -0.2, ln, PAR - ROOF + 0.05, 0.19, "naranja")
	home()

## the town's street lamp on its arm, between the first two windows above (no light of its own)
func _lamp(x: float) -> void:
	box(x - 0.05, 4.35, 0.0, 0.1, 0.3, 0.05, 0x8d9296)
	bar(Vector3(x, 4.5, 0.05), Vector3(x - 0.25, 5.15, 0.75), 0.04, 0.04, 0x8d9296)
	bar(Vector3(x - 0.25, 5.15, 0.75), Vector3(x - 0.35, 5.3, 1.0), 0.04, 0.04, 0x8d9296)
	bar(Vector3(x - 0.33, 5.3, 0.95), Vector3(x - 0.5, 5.36, 1.5), 0.2, 0.06, 0x3a3d42)
	bar(Vector3(x - 0.35, 5.265, 1.02), Vector3(x - 0.48, 5.315, 1.44), 0.14, 0.012, 0xf3efdc)

## the terrace's parapet: its raised stretches and the railings between them, along the two stretches of the front
func _parapet() -> void:
	var ls := b2.distance_to(k2)
	var total := ls + k2.distance_to(a2)
	var cuts: Array = []                                 # each raised stretch, from and to, clipped to the front
	for p in PIERS:
		cuts.append([minf(float(p[0]), total), minf(float(p[1]), total)])
	for part in range(2):
		var from := 0.0 if part == 0 else ls
		var to := ls if part == 0 else total
		if part == 0:
			face(b2, k2)
		else:
			face(k2, a2)
		var at := from
		for c in cuts:
			var c0: float = maxf(c[0], from)
			var c1: float = minf(c[1], to)
			if c1 - c0 < 0.01:
				continue
			_railing(at - from, c0 - from)
			var span: float = maxf(0.01, c[1] - c[0])
			_pier(c0 - from, c1 - from, PIER + PIER_UP * (c0 - c[0]) / span, PIER + PIER_UP * (c1 - c[0]) / span)
			at = c1
		_railing(at - from, to - from)
	home()

# ---------------- the rest of the house ----------------
func _rest() -> void:
	ring_walls(RING, DOWN, PAR, "medianera", [5, 6])     # the party walls and the yard's own (all but the front)
	_plain(PATIO[1], PATIO[0], DOWN, G1, "medianera")    # the covered yard's west wall...
	flat(PackedVector2Array(PATIO), G1, 0x9a9a96)        # ...and its flat roof
	flat(PackedVector2Array(RING), ROOF, "terraza")      # the terrace
	flat(PackedVector2Array([B, K, A, a2, k2, b2]), ROOF, "terraza")
	# the aerial on its mast, behind the parapet by the front's corner (the user's photograph)
	var at := K - (_os + _on).normalized() * 1.4
	var mast := Vector3(at.x, ROOF, at.y)
	box(mast.x - 0.015, mast.y, mast.z - 0.015, 0.03, 3.4, 0.03, 0x9a9da0)
	bar(mast + Vector3(-0.5, 3.3, 0), mast + Vector3(0.5, 3.3, 0), 0.02, 0.02, 0x9a9da0)
	for i in range(5):
		bar(mast + Vector3(-0.45 + i * 0.2, 3.3, -0.22 + i * 0.03), mast + Vector3(-0.45 + i * 0.2, 3.3, 0.22 - i * 0.03), 0.012, 0.012, 0x9a9da0)

# ---------------- its boards ----------------
func _signs() -> void:
	# over the shop's window
	var ln := face(B, K)
	var g := _gl(ln / 2.0)
	var top: float = g + 0.75 + 1.4 + 0.2
	box(SHOP[0] - 0.15, top + 0.04, 0.0, SHOP[1] - SHOP[0] + 0.3, 0.36, 0.04, 0xf5f4ee)
	var l := _text("CLÍNICA VETERINARIA", Vector3((SHOP[0] + SHOP[1]) / 2.0, top + 0.22, 0.052), 64, GREEN, 0.0027)
	l.double_sided = false
	signs.append(l.text)
	# the big board past the corner, over the window
	ln = face(K, A)
	g = _gl(ln / 2.0)
	var y0 := g + 2.32                                   # (between the window's head and the floor above, which stands out over it)
	var x0 := 0.12
	var w := 2.56
	box(x0, y0, 0.0, w, minf(0.5, G1 - 0.02 - y0), 0.05, 0xf5f4ee)
	box(x0 + 0.03, y0 + 0.03, 0.05, w - 0.06, 0.1, 0.014, 0x2c3f34)
	for q in [["CLÍNICA VETERINARIA", 0.415, 44, GREEN, 0.0026, 0.062], [NAME.get_slice(" ", 2).to_upper(), 0.25, 52, 0x23302a, 0.003, 0.062], ["ALIMENTACIÓN · ACCESORIOS", 0.08, 32, 0xf5f4ee, 0.002, 0.076]]:
		var t := _text(String(q[0]), Vector3(x0 + w / 2.0 + (0.14 if int(q[2]) == 52 else 0.0), y0 + float(q[1]), float(q[5])), int(q[2]), int(q[3]), float(q[4]))
		t.double_sided = false
		signs.append(t.text)
	_paw(x0 + 0.5, y0 + 0.26, 0.058, 0.85)
	# the white sign standing out from the south corner of the floor above, read from both ways along the street
	var foot := b2 + _ds * 0.14
	for side in range(2):
		if side == 0:
			face(foot, foot + _os * 0.92, 4.8)
		else:
			face(foot + _os * 0.92, foot, 4.8)
		if side == 0:
			box(0.12, 0.0, -0.04, 0.72, 0.66, 0.08, 0xf5f4ee)
			box(0.0, 0.14, -0.012, 0.12, 0.024, 0.024, 0x8d9296)
			box(0.0, 0.5, -0.012, 0.12, 0.024, 0.024, 0x8d9296)
		var mid := 0.48 if side == 0 else 0.44
		for q in [["CLÍNICA", 0.52, 40, GREEN], ["VETERINARIA", 0.4, 40, GREEN], [NAME.get_slice(" ", 2).to_upper(), 0.2, 40, 0x23302a]]:
			var t := _text(String(q[0]), Vector3(mid, float(q[1]), 0.046), int(q[2]), int(q[3]), 0.0022)
			t.double_sided = false
		_paw(mid, 0.07, 0.046, 0.6)
	signs.append("%s (corner)" % NAME)
	home()

## a paw print: its pad and four toes, in the boards' green
func _paw(cx: float, cy: float, z: float, k := 1.0) -> void:
	slab(oval(cx, cy - 0.02 * k, 0.062 * k, 0.05 * k, 12), z, 0.0, GREEN)
	for q in [[-0.075, 0.035, 0.024], [-0.028, 0.075, 0.026], [0.028, 0.075, 0.026], [0.075, 0.035, 0.024]]:
		slab(oval(cx + q[0] * k, cy + q[1] * k, q[2] * k, q[2] * 1.2 * k, 10), z, 0.0, GREEN)

# ---------------- the gap to the north ----------------
## the low wall of red brick with a white iron door that shuts the gap between this house and the next one north
func _yard_wall() -> void:
	var a := A - _on * 0.25
	var ln := face(a, NEXT - _on * 0.25)
	var g := _gl(ln / 2.0)
	var dx := ln - 1.25
	masonry(0.0, ln, DOWN, g + 2.75, [Rect2(dx, DOWN, 0.9, g + 2.05 - DOWN)], [], "ladrillo")
	box(0.0, g + 2.75, -0.22, ln, 0.06, 0.26, 0xb9b3a6)                                   # its coping
	pieces += 1
	quad(Vector3(0, DOWN, -0.22), Vector3(ln, DOWN, -0.22), Vector3(ln, g + 2.75, -0.22), Vector3(0, g + 2.75, -0.22), "ladrillo", Vector3(0, 0, -1))
	box(dx - 0.04, g - 0.3, -DEEP - 0.03, 0.98, 2.4, 0.05, 0x2b2b2b)
	box(dx + 0.012, g + 0.02, -0.19, 0.876, 2.02, 0.04, 0xe9e9e4)                        # the white iron door (before the wall's back)
	for i in range(1, 4):
		box(dx + 0.012, g + 0.02 + i * 0.5, -0.15, 0.876, 0.03, 0.01, 0xcfcfc8)
	box(dx + 0.1, g + 1.0, -0.15, 0.03, 0.12, 0.035, 0x77797c)
	var mid := _on_map(ln / 2.0, -0.11)
	yard.append(mid)
	var d := (NEXT - A).normalized()
	solid(Vector3(mid.x, 1.0, mid.y), Vector3(0.24, 4.0, ln), atan2(d.x, d.y))
	home()

# ---------------- the pavement before it ----------------
## The map's own pavement runs along the street and stops short of the house: bare earth is left between. The
## clinic's pavement is laid from its wall out to where the map's ends (never over it: the floor's layers are not
## stacked), on the ground as it lies, with a kerb down to the map's sheet and to the earth at its two ends.
func _apron() -> void:
	if on_high:                                          # (the row's high pavement is its pavement: none of its own under it)
		apron = PackedVector2Array([B, K, A, A + _on * 2.6, K + (_os + _on).normalized() * 2.6, B + _os * 2.6])
		return
	var mid := (B + A) / 2.0 + _on * 4.0
	var best = null
	var far := 1e9
	for sg in MapData.segs:
		if int(sg.road["k"]) != 0:
			continue
		var d: float = MapData.seg_point(sg, mid).distance_to(mid)
		if d < far:
			far = d
			best = sg
	if best == null:
		return
	edge = (float(best.road["w"]) + MapData.PAVEMENT_OUT) / 2.0 + 0.02
	var ra: Vector2 = best.a
	var rd: Vector2 = (best.b - best.a).normalized()
	var inner: Array = []                                # along the wall's foot, from south to north...
	var outer: Array = []                                # ...and where the map's pavement ends, before each
	for part in range(2):
		var p: Vector2 = B if part == 0 else K
		var q: Vector2 = K if part == 0 else A
		var o: Vector2 = _os if part == 0 else _on
		var n := 4 if part == 0 else 8
		for i in range(n + 1):
			var w: Vector2 = p.lerp(q, float(i) / n)
			var side: float = rd.cross(w - ra)                                           # which side of the street's middle the wall is, and how far
			var gain: float = rd.cross(o)
			if absf(gain) < 0.05:
				return
			var t: float = ((edge if side > 0.0 else -edge) - side) / gain
			if t < 0.3:                                                                  # (the map's pavement reaches the wall: nothing to lay)
				return
			inner.append(w)
			outer.append(w + o * t)
	var lift := 0.02
	for i in range(inner.size() - 1):
		var a: Vector2 = inner[i]
		var b: Vector2 = inner[i + 1]
		var c: Vector2 = outer[i + 1]
		var d: Vector2 = outer[i]
		pieces += 1
		if a.distance_to(b) < 0.001:                     # at the corner the two stretches' ways out part: a wedge between them
			tri(_up(a, lift), _up(c, lift), _up(d, lift), "acera", Vector3.UP)
		else:
			quad(_up(a, lift), _up(b, lift), _up(c, lift), _up(d, lift), "acera", Vector3.UP)
		_kerb(d, c, lift, 0.12)                          # the kerb down to the map's pavement
	_kerb(outer[0], inner[0], lift, 0.24)                # ...and down to the earth at its two ends
	_kerb(inner[inner.size() - 1], outer[outer.size() - 1], lift, 0.24)
	apron = PackedVector2Array(inner)
	outer.reverse()
	apron.append_array(PackedVector2Array(outer))

func _up(p: Vector2, lift: float) -> Vector3:
	return Vector3(p.x, ground(p.x, p.y) + lift, p.y)

## a kerb's face from a to b (the pavement on its left), from the pavement's top down `drop`
func _kerb(a: Vector2, b: Vector2, lift: float, drop: float) -> void:
	if a.distance_to(b) < 0.001:
		return
	var d := (b - a).normalized()
	var n := Vector3(d.y, 0, -d.x)
	var mid := (apron_mid() - (a + b) / 2.0)
	if Vector2(n.x, n.z).dot(mid) > 0.0:
		n = -n
	pieces += 1
	quad(_up(a, lift), _up(b, lift), _up(b, lift) - Vector3(0, drop, 0), _up(a, lift) - Vector3(0, drop, 0), 0xb9b2a4, n)

func apron_mid() -> Vector2:
	return K + (_os + _on).normalized() * 1.0

# ---------------- the two trees ----------------
## The two clipped trees on the pavement before the door (privets with round heads; the north one leans)
func _trees() -> void:
	for t in TREES:
		var p: Vector2 = (B + _ds * float(t[1]) + _os * float(t[2])) if int(t[0]) == 0 else (K + _dn * float(t[1]) + _on * float(t[2]))
		var g := ground(p.x, p.y)
		var lean: Vector2 = _dn * float(t[3])
		var foot := Vector3(p.x, g, p.y)
		var head := Vector3(p.x + lean.x, g + 2.3, p.y + lean.y)
		bar(foot, head, 0.16, 0.16, 0x5c4a3a)
		bar(head, head + Vector3(lean.x * 0.3, 0.5, lean.y * 0.3), 0.12, 0.12, 0x5c4a3a)
		var c := head + Vector3(lean.x * 0.4, 0.95, lean.y * 0.4)
		ball(c, 1.15, LEAF, 0.82, 12, 7)
		ball(c + Vector3(0.45, 0.25, 0.3), 0.7, 0x45662f, 0.9, 10, 6)
		ball(c + Vector3(-0.5, 0.15, -0.35), 0.75, 0x36532a, 0.9, 10, 6)
		ball(c + Vector3(0.1, -0.2, -0.55), 0.6, 0x45662f, 0.9, 10, 6)
		solid(Vector3(p.x, g + 1.2, p.y), Vector3(0.24, 2.4, 0.24))
		yard.append(p)
		trees += 1
