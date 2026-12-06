extends "res://scripts/obra.gd"
## The pizzeria of the Paseo del Cristo, opposite the lamp of the bus station's roundabout: "Los Sorpasso" in the game
## (the user, 29 November 2026: "Vamos con la pizzería Los Soprano (que llamaremos Los Sorpasso) que está justo
## enfrente de la farola. De momento sin poder pasar, pero con el sistema de abierto y cerrado"). The real name is
## never shown. Built by hand from Street View (November 2024: cameras across the street, before it, east and west of
## it; August 2019 from the Calle del Amarguillo), and gone over again the same day, measured on the picture taken
## square to its front from across the street (the user: "tiene muchas diferencias respecto al original").
##
## A low house of one tall floor, rendered in cream, under a roof of grey ribbed sheet whose edge shows over the
## front. It stands behind a pavement of concrete raised over the street, with a railing of dark steel: steps come
## down from it at its east end, on the Calle del Amarguillo, and at its west end, beside the house, with a ramp
## along the street side there. Two wide windows under low arches behind iron grilles, the wide door with its white
## grille under the big red board with the name, one old lantern by the east corner. A big tree at the ramp's foot.
##
## Open and shut (its real hours, Google Maps, 29 Nov 2026: Thursday to Saturday 15 to 24, Sunday 15 to 23:30, shut
## Monday to Wednesday): shut, the blinds are down, the door's grille is drawn across and the chairs stand in piles
## against the wall; open, the windows and the door are lit, the grille is folded back and the tables are out on the
## terrace. Nobody goes in: there is no room inside yet.
##
## Rebake: Catastro's part of its parcel is not raised (tools/bake_godot.py, SORPASSO_RC; the map's "sorpasso").
## Frame: x along its front from its east end (by the Calle del Amarguillo) to the west, z out of it to the street,
## y = 0 the ground before it. The street is level in the game (it falls to the east in the town: the real terrace
## is a metre over the road at its east end and meets the pavement at the west), and twice as far from the front as
## in the town: the terrace fills the plot's strip out to the map's pavement.

const READY := true                 # (tools/bake_godot.py reads this line: the map leaves its parcel to this script)
const EAST := Vector2(362.58, 562.57)        # its front's two ends (Catastro)
const WEST := Vector2(348.18, 554.85)
const RING := [Vector2(362.58, 562.57), Vector2(348.18, 554.85), Vector2(342.01, 566.4), Vector2(345.0, 568.0), Vector2(345.44, 567.18), Vector2(348.74, 568.95), Vector2(350.19, 566.25), Vector2(358.25, 570.59)]
const F := 0.6                      # the terrace's floor, over the ground
const TOP := 4.9                    # the wall's top (4.3 m over the terrace)
const DEPTH := 2.6                  # the lane along the wall at the west end, beside the ramp...
const OUTER := 4.2                  # ...and the terrace's whole depth
const STEP := 0.4                   # a tread of its steps (three treads, four risers, at either end)
const RAMP_X := 10.9                # where the ramp's head is; it comes down to the west end
const ARCH := 0.22                  # how far the windows' arches rise
const RAIL := 0x3e2c24
const SIGN_RED := 0xb5252b
const BLIND := 0x9c5a46
const OPENS := 15.0                 # its hours: from three in the afternoon...
const SHUTS := [0.0, 0.0, 0.0, 24.0, 24.0, 24.0, 23.5]     # ...to midnight (half past eleven on Sunday); shut Monday to Wednesday (0 Monday ... 6 Sunday)
const WIN_A := Rect2(0.9, F + 0.7, 2.35, 1.4)
const WIN_B := Rect2(4.15, F + 0.7, 2.55, 1.4)
const DOOR := Rect2(8.6, F, 1.8, 2.15)
const TABLES := [Vector2(1.5, 2.1), Vector2(3.6, 2.1), Vector2(5.7, 2.1), Vector2(7.8, 2.3)]
const TREE := Vector2(18.1, 3.6)    # the big tree at the ramp's foot (x, z)

var is_open := true
var forced := false                 # (the self-test's pictures: held open or shut whatever the hour, force())
var length := 0.0
var door: Vector2                   # before its door, on the terrace, on the map (the self-test)
var steps_foot: Vector2             # on the ground before its east steps
var ramp_foot: Vector2              # on the ground at the ramp's foot
var west_foot: Vector2              # on the ground before its west steps
var decks := 0
var lamps: Array = []
var _shut: Node3D                   # what shows only while it is shut: blinds down, grille across, chairs in piles
var _open: Node3D                   # ...and while it is open: lit glass, the grille folded, the tables out

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"crema":            # the cream render of its walls
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.9, 0.72)), 0.22)      # (its front looks north: lit a little, or it reads grey in the shade)
		"hormigon":         # the terrace's walls of concrete, its steps
			m = Tex.mat("granular_concrete", Color(0.66, 0.65, 0.62))
		"terraza":          # the terrace's floor: pale concrete
			m = Tex.mat("granular_concrete", Color(0.8, 0.79, 0.76))
		"rampa":            # the ramp's floor: dark red, rough
			m = Tex.mat("granular_concrete", Color(0.52, 0.33, 0.28))
		"chapa":            # the roof: grey ribbed sheet
			m = Tex.mat("granular_concrete", Color(0.7, 0.69, 0.67))
		"hoja":
			m = W._tmat(0x5f8a3e, "leaf", 1.5)
		"sala":             # the room seen through the glass while it is open: lit
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Color(0.95, 0.8, 0.5)
			sm.emission_enabled = true
			sm.emission = Color(1.0, 0.82, 0.5)
			sm.emission_energy_multiplier = 0.9
			m = sm
		"foco":
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(1.0, 0.95, 0.8)
			fm.emission_enabled = true
			fm.emission = Color(1.0, 0.9, 0.7)
			fm.emission_energy_multiplier = 1.2
			m = fm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	var u := (WEST - EAST).normalized()
	var out := Vector2(-u.y, u.x)
	length = EAST.distance_to(WEST)
	level = MapData.height(EAST + u * (length / 2.0) + out * 1.0)
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(EAST.x, level, EAST.y))
	W.add_child(self)
	door = spot(DOOR.position.x + DOOR.size.x / 2.0, 1.0)
	steps_foot = spot(-3.0 * STEP - 0.45, OUTER / 2.0)
	ramp_foot = spot(length + 0.8, (DEPTH + OUTER) / 2.0)
	west_foot = spot(length + 0.8, DEPTH / 2.0)
	_body()
	_front()
	_terrace()
	_rails()
	_tree()
	home()
	_commit()
	_states()
	_walkable()
	_solid_things()
	_no_furniture()
	set_open(open_at(3, 16.0))

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

# ---------------- the house ----------------
## its other walls, its roof of ribbed sheet with its edge over the front
func _body() -> void:
	var ring: Array = []
	for q: Vector2 in RING:
		ring.append(_here(q))
	ring_walls(ring, -0.5, TOP, "crema", [0], 0.0)
	var top := PackedVector2Array()
	for q: Vector2 in ring:
		top.append(q)
	flat(top, TOP - 0.02, "chapa")
	box(-0.06, TOP - 0.05, -0.02, length + 0.12, 0.08, 0.2, "chapa")          # the sheets' edge, out over the front
	var n := int(length / 0.18)
	for i in range(n):                                                       # ...and their ribs, seen end on
		box(0.03 + i * 0.18, TOP + 0.03, -0.02, 0.09, 0.03, 0.2, 0x9b9892)
	for part in Geometry2D.decompose_polygon_in_convex(top):
		_prism(Array(part), -1.0, TOP)

## the low arch over a window: the wall comes down into the hole's two top corners, on its face, with the arch's
## underside as deep as the hole
func _arch(r: Rect2) -> void:
	var cx := r.position.x + r.size.x / 2.0
	var half := r.size.x / 2.0
	var rad := (half * half + ARCH * ARCH) / (2.0 * ARCH)
	var cy := r.end.y - rad
	var n := 7
	for side in [-1.0, 1.0]:
		var arc: Array = []
		for i in range(n + 1):
			var x: float = cx + side * half * (1.0 - float(i) / n)
			arc.append(Vector2(x, cy + sqrt(maxf(0.0, rad * rad - (x - cx) * (x - cx)))))
		var pts := PackedVector2Array([Vector2(cx + side * half, r.end.y)])
		for q: Vector2 in arc:
			pts.append(q)
		slab(pts, 0.0, 0.0, "crema")
		for i in range(n):
			var a: Vector2 = arc[i]
			var b: Vector2 = arc[i + 1]
			var nn := Vector3(-(b.y - a.y) * side, -absf(b.x - a.x), 0).normalized()
			quad(Vector3(a.x, a.y, -DEEP), Vector3(b.x, b.y, -DEEP), Vector3(b.x, b.y, 0), Vector3(a.x, a.y, 0), "crema", nn)

## its front: the cream wall with its openings, what never changes in them, the boards, the lantern
func _front() -> void:
	masonry(0.0, length, -0.5, TOP - 0.05, [WIN_A, WIN_B, DOOR], [], "crema")
	box(0.0, F + 3.9, 0.0, length, 0.06, 0.03, 0xd8c7a2)                     # a thin moulding under the roof
	for r: Rect2 in [WIN_A, WIN_B]:
		_arch(r)
		box(r.position.x - 0.06, r.position.y - 0.08, 0.0, r.size.x + 0.12, 0.08, 0.09, 0xb9b3a8)      # its sill
		for q in [[r.position.x, 0.07], [r.end.x - 0.07, 0.07]]:               # its frame of brown wood, in the hole
			box(q[0], r.position.y, -DEEP + 0.04, q[1], r.size.y - ARCH, 0.08, 0x5a3a26)
		box(r.position.x + 0.07, r.end.y - ARCH - 0.02, -DEEP + 0.04, r.size.x - 0.14, 0.07, 0.08, 0x5a3a26)      # the bar under the blind's box
		box(r.position.x + 0.07, r.end.y - ARCH + 0.05, -DEEP + 0.06, r.size.x - 0.14, ARCH - 0.05, 0.03, 0xcfc6b4)   # the blind's box, in the arch
		grille(Rect2(r.position.x + 0.06, r.position.y + 0.08, r.size.x - 0.12, r.size.y - 0.13), 0.05)
	# the door: its white frame in the hole
	for q in [[DOOR.position.x, 0.06], [DOOR.end.x - 0.06, 0.06]]:
		box(q[0], DOOR.position.y, -DEEP + 0.04, q[1], DOOR.size.y, 0.07, 0xf0eee8)
	box(DOOR.position.x + 0.06, DOOR.end.y - 0.06, -DEEP + 0.04, DOOR.size.x - 0.12, 0.06, 0.07, 0xf0eee8)
	# the big red board with its name, over the door; the white one under it
	var sx := 7.65
	box(sx, F + 2.72, 0.0, 3.5, 0.9, 0.06, SIGN_RED)
	box(sx + 0.05, F + 2.77, 0.06, 3.4, 0.8, 0.012, 0xc93a3a)
	var t := _text("PIZZERÍA                    BURGUER", Vector3(sx + 1.75, F + 3.44, 0.085), 40, 0xfff6e0, 0.0034)
	t.double_sided = false
	var t2 := _text("LOS SORPASSO", Vector3(sx + 1.75, F + 3.05, 0.085), 64, 0x1c1a1a, 0.0068)
	t2.double_sided = false
	box(8.75, F + 2.26, 0.0, 1.5, 0.36, 0.04, 0xf4f0e6)
	var t3 := _text("CAFETERÍA - BAR", Vector3(9.5, F + 2.44, 0.055), 32, SIGN_RED, 0.0042)
	t3.double_sided = false
	box(8.0, F + 1.95, 0.0, 0.3, 0.42, 0.02, 0xf2f0ea)                       # a notice by the door
	box(12.3, F + 3.3, 0.0, 0.45, 0.5, 0.14, 0xe4e2dc)                       # the alarm's box, high on the wall
	# the old lantern of black iron by the east corner, on its bracket (lights.gd lights it at dusk)
	var lx := 0.86
	box(lx - 0.02, F + 3.42, 0.0, 0.04, 0.04, 0.42, 0x26262a)
	bar(Vector3(lx, F + 3.12, 0.0), Vector3(lx, F + 3.42, 0.3), 0.03, 0.03, 0x26262a)
	box(lx - 0.015, F + 3.3, 0.36, 0.03, 0.12, 0.03, 0x26262a)
	drum(Vector3(lx, F + 3.24, 0.375), 0.17, 0.05, 0.08, 0x26262a, 6)         # its cap
	drum(Vector3(lx, F + 2.88, 0.375), 0.09, 0.14, 0.37, "foco", 6)           # its glass, wider at the top
	drum(Vector3(lx, F + 2.86, 0.375), 0.1, 0.1, 0.04, 0x26262a, 6)
	var w: Vector3 = transform * Vector3(lx, F + 3.05, 0.4)
	W.lamp_spots.append(w)
	lamps.append(w)

# ---------------- the terrace ----------------
func _outline() -> PackedVector2Array:
	return PackedVector2Array([Vector2(0, 0), Vector2(length - 3.0 * STEP, 0), Vector2(length - 3.0 * STEP, DEPTH), Vector2(RAMP_X, DEPTH), Vector2(RAMP_X, OUTER), Vector2(0, OUTER)])

## the raised floor before the house and its walls of concrete; three steps down at its east end, to the Calle del
## Amarguillo's pavement; at its west end three steps down beside the house and the ramp along the street
func _terrace() -> void:
	var o := _outline()
	var pts: Array = []
	for q in o:
		pts.append(q)
	ring_walls(pts, -0.5, F, "hormigon", [0], 0.0)
	flat(o, F, "terraza")
	for k in range(3):
		var top: float = F - 0.15 * (k + 1)
		var gap: float = 0.015 if k == 0 else 0.0
		box(-STEP * (k + 1), -0.5, 0.0, STEP - gap, 0.5 + top, OUTER, "hormigon")                                  # the east steps
		box(length - 3.0 * STEP + STEP * k + gap, -0.5, 0.012, STEP - gap, 0.5 + top, DEPTH - 0.012, "hormigon")   # the west ones
	box(7.62, F + 0.015, 0.25, 0.5, 0.95, 0.5, 0x2a2a2c)                     # a black bin by the door
	# the ramp: its floor and its outer wall
	var a := Vector3(RAMP_X + 0.015, F, DEPTH + 0.015)
	var b := Vector3(length, 0.0, DEPTH + 0.015)
	var c := Vector3(length, 0.0, OUTER)
	var d := Vector3(RAMP_X + 0.015, F, OUTER)
	pieces += 2
	quad(a, b, c, d, "rampa", Vector3(F, length - RAMP_X, 0).normalized())
	quad(Vector3(d.x, -0.5, OUTER), Vector3(c.x, -0.5, OUTER), c, d, "hormigon", Vector3(0, 0, 1))

## a railing of dark steel from a to b (on the floor there): a post every two metres or so, a rail at the top and
## one half way up
func _rail(a: Vector3, b: Vector3) -> void:
	var n := maxi(1, int(round(a.distance_to(b) / 1.9)))
	for i in range(n + 1):
		var p: Vector3 = a.lerp(b, float(i) / n)
		box(p.x - 0.02, p.y, p.z - 0.02, 0.04, 0.98, 0.04, RAIL)
	for h in [0.5, 0.96]:
		bar(a + Vector3(0, h, 0), b + Vector3(0, h, 0), 0.04, 0.035, RAIL)

func _rails() -> void:
	var e := 0.06                   # (the posts stand this far in from the floor's edge)
	_rail(Vector3(-3.0 * STEP + e, 0.0, OUTER - e), Vector3(-0.12, F, OUTER - e))        # down the east steps, on the street side
	_rail(Vector3(e, F, OUTER - e), Vector3(RAMP_X - e, F, OUTER - e))                  # along the street
	_rail(Vector3(RAMP_X + 0.12, F, OUTER - e), Vector3(length - 0.1, 0.0, OUTER - e))  # down the ramp, outside
	_rail(Vector3(RAMP_X + 0.12, F, DEPTH - e), Vector3(length - 3.0 * STEP - e, F, DEPTH - e))      # between the lane and the ramp

## the big tree on the pavement at the ramp's foot (it hides half the front from across the street)
func _tree() -> void:
	var o := Vector3(TREE.x, 0.0, TREE.y)
	drum(o - Vector3(0, 0.3, 0), 0.2, 0.15, 3.9, 0x5e4d3c, 8)
	bar(o + Vector3(0, 3.4, 0), o + Vector3(-1.5, 5.2, -0.3), 0.13, 0.13, 0x5e4d3c)
	bar(o + Vector3(0, 3.4, 0), o + Vector3(1.3, 5.0, 0.5), 0.12, 0.12, 0x5e4d3c)
	ball(o + Vector3(0, 6.4, 0.3), 2.7, "hoja", 0.8, 10, 6)
	ball(o + Vector3(-2.0, 5.7, 0.5), 2.1, "hoja", 0.82, 9, 5)
	ball(o + Vector3(1.9, 5.5, 0.9), 2.0, "hoja", 0.82, 9, 5)
	ball(o + Vector3(-0.4, 5.2, 1.7), 1.8, "hoja", 0.85, 8, 5)
	solid(o + Vector3(0, 1.2, 0), Vector3(0.45, 2.6, 0.45))

# ---------------- open and shut ----------------
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

func _chair(at: Vector3, turn: float, col: int) -> void:
	var keep := _xf
	_xf = _xf * Transform3D(Basis(Vector3.UP, turn), at)
	box(-0.2, 0.42, -0.2, 0.4, 0.04, 0.4, col)
	box(-0.2, 0.46, -0.2, 0.4, 0.4, 0.04, col)
	for q in [[-0.2, -0.2], [0.16, -0.2], [-0.2, 0.16], [0.16, 0.16]]:
		box(q[0], 0.0, q[1], 0.04, 0.42, 0.04, col)
	_xf = keep

func _states() -> void:
	# shut: the blinds down, the grille across the door, the chairs in piles and the tables against the wall
	_shut = Node3D.new()
	add_child(_shut)
	home()
	for r: Rect2 in [WIN_A, WIN_B]:
		var bh: float = r.size.y - ARCH - 0.02
		box(r.position.x + 0.07, r.position.y, -DEEP + 0.14, r.size.x - 0.14, bh, 0.03, BLIND)
		for k in range(1, 9):
			box(r.position.x + 0.07, r.position.y + bh * k / 9.0, -DEEP + 0.17, r.size.x - 0.14, 0.012, 0.012, 0x8a452f)
	box(DOOR.position.x + 0.06, DOOR.position.y, -DEEP + 0.02, DOOR.size.x - 0.12, DOOR.size.y - 0.06, 0.02, 0x2a2622)      # the dark door behind
	var n := 13
	for i in range(n + 1):
		box(DOOR.position.x + 0.06 + (DOOR.size.x - 0.14) * i / n, DOOR.position.y, -0.12, 0.022, DOOR.size.y - 0.06, 0.022, 0xf0eee8)
	for y in [0.12, 1.05, 1.95]:
		box(DOOR.position.x + 0.06, DOOR.position.y + y, -0.115, DOOR.size.x - 0.12, 0.03, 0.012, 0xf0eee8)
	var cols := [0x2f4a3a, 0x2f4a3a, 0xa9adb0, 0xa9adb0, 0xa9adb0]
	var piles := [1.2, 1.8, 4.4, 5.0, 7.0]
	for i in range(cols.size()):
		var cx: float = piles[i]
		for k in range(5):                               # a pile of five chairs, each a little over the one under it; their seats to the wall and their backs to the street, as they are left in the town (the other way round they were back to front: the user, 29 Nov 2026)
			box(cx - 0.21, F + 0.42 + 0.11 * k, 0.32, 0.42, 0.04, 0.42, cols[i])
			box(cx - 0.21, F + 0.46 + 0.11 * k, 0.70 + 0.03 * k, 0.42, 0.4, 0.04, cols[i])
		for q in [[-0.21, 0.32], [0.17, 0.32], [-0.21, 0.7], [0.17, 0.7]]:
			box(cx + q[0], F + 0.015, q[1], 0.04, 0.41, 0.04, cols[i])
	for tx in [2.7, 5.75]:                               # the tables, their tops one on another
		for k in range(3):
			box(tx, F + 0.7 + 0.06 * k, 0.3, 0.75, 0.035, 0.75, 0x3a3a3e)
		box(tx + 0.35, F + 0.015, 0.65, 0.05, 0.685, 0.05, 0x3a3a3e)
	_commit_to(_shut)
	# open: the windows and the door lit, the grille folded to the jambs, the tables out with their chairs
	_open = Node3D.new()
	add_child(_open)
	home()
	for r: Rect2 in [WIN_A, WIN_B]:
		box(r.position.x + 0.07, r.position.y, -DEEP + 0.02, r.size.x - 0.14, r.size.y - ARCH - 0.02, 0.02, "sala")
		box(r.position.x + r.size.x / 2.0 - 0.025, r.position.y, -DEEP + 0.05, 0.05, r.size.y - ARCH - 0.02, 0.04, 0x5a3a26)
	box(DOOR.position.x + 0.06, DOOR.position.y, -DEEP + 0.02, DOOR.size.x - 0.12, DOOR.size.y - 0.06, 0.02, "sala")
	box(DOOR.position.x + DOOR.size.x / 2.0 - 0.025, DOOR.position.y, -DEEP + 0.05, 0.05, DOOR.size.y - 0.06, 0.04, 0xf0eee8)
	for side in [DOOR.position.x + 0.06, DOOR.end.x - 0.16]:
		for i in range(4):
			box(side + 0.026 * i, DOOR.position.y, -0.12, 0.018, DOOR.size.y - 0.06, 0.022, 0xf0eee8)
	var k2 := 0
	for tb: Vector2 in TABLES:
		drum(Vector3(tb.x, F + 0.015, tb.y), 0.22, 0.22, 0.03, 0x3a3a3e, 10)
		drum(Vector3(tb.x, F + 0.045, tb.y), 0.03, 0.03, 0.66, 0x3a3a3e, 8)
		drum(Vector3(tb.x, F + 0.705, tb.y), 0.38, 0.38, 0.035, 0x3a3a3e, 14)
		for k in range(4):
			var a: float = TAU * k / 4.0 + 0.5
			_chair(Vector3(tb.x + cos(a) * 0.62, F + 0.015, tb.y + sin(a) * 0.62), -a - PI / 2.0, 0x2f4a3a if k2 < 2 else 0xa9adb0)      # (its seat to the table, its back out: the other way round they sat back to front -- the user, 29 Nov 2026, as at Kebab Luis)
		k2 += 1
	_commit_to(_open)

## whether it is open on that day of the week (0 Monday ... 6 Sunday) at that hour
func open_at(day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	var shuts: float = SHUTS[posmod(day, 7)]
	return shuts > 0.0 and hour >= OPENS and hour < shuts

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and not forced and "clock" in game and "weekday" in game:
		var want: bool = open_at(int(game.weekday), float(game.clock))
		if want != is_open:
			set_open(want)

## held open or shut whatever the hour (the self-test's pictures)
func force(on: bool) -> void:
	forced = true
	set_open(on)

func set_open(on: bool) -> void:
	is_open = on
	if _shut != null:
		_shut.visible = not on
		_open.visible = on

# ---------------- walking on it ----------------
## a floor over the rectangle x0..x1, z0..z1 of the frame, `y` over the ground at its middle
func _deck(x0: float, z0: float, x1: float, z1: float, y: float) -> Dictionary:
	var d := _poly_deck(PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]), level + y)
	MapData.decks.append(d)
	decks += 1
	return d

## whoever walks on the terrace stands on its floor; its steps and its ramp are slopes up to it
func _walkable() -> void:
	var u := Vector2(transform.basis.x.x, transform.basis.x.z)
	var run := 3.0 * STEP
	_deck(0.0, 0.0, RAMP_X, OUTER, F)
	_deck(RAMP_X, 0.0, length - run, DEPTH, F)
	var east := _deck(-run - 0.3, 0.0, 0.0, OUTER, F - F * ((run + 0.3) / 2.0) / run)        # (a little past its foot, as the slope goes)
	east["grad"] = u * (F / run)
	var west := _deck(length - run, 0.0, length + 0.3, DEPTH, F - F * ((run + 0.3) / 2.0) / run)
	west["grad"] = u * (-F / run)
	var ramp := _deck(RAMP_X, DEPTH, length, OUTER, F / 2.0)
	ramp["grad"] = u * (-F / (length - RAMP_X))

## what stops you: the terrace's walls under its railings (not across the heads of the steps nor the ramp's)
func _wall(a: Vector2, b: Vector2, y0: float, y1a: float, y1b: float) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x) * 0.06
	var pts: Array = []
	for q in [[a, y1a], [b, y1b]]:
		for s in [-1.0, 1.0]:
			var p: Vector2 = (q[0] as Vector2) + n * s
			pts.append(Vector3(p.x, y0, p.y))
			pts.append(Vector3(p.x, q[1], p.y))
	_hull(pts)

func _solid_things() -> void:
	var top := F + 1.0
	_wall(Vector2(-3.0 * STEP, OUTER - 0.06), Vector2(0.0, OUTER - 0.06), -1.0, 1.0, top)
	_wall(Vector2(0.0, OUTER - 0.06), Vector2(RAMP_X, OUTER - 0.06), -1.0, top, top)
	_wall(Vector2(RAMP_X, OUTER - 0.06), Vector2(length, OUTER - 0.06), -1.0, top, 1.0)
	_wall(Vector2(RAMP_X + 0.1, DEPTH - 0.06), Vector2(length - 3.0 * STEP, DEPTH - 0.06), -1.0, top, top)

## no random furniture on the terrace nor before it, no car parked at random there (world.sin_muebles: Rect2s)
func _no_furniture() -> void:
	if W.get("sin_muebles") == null:
		return
	var x := -1.0
	while x < length + 2.5:
		var z := 0.5
		while z < OUTER + 1.5:
			var c := spot(x, z)
			W.sin_muebles.append(Rect2(c - Vector2(0.8, 0.8), Vector2(1.6, 1.6)))
			z += 1.0
		x += 1.0
