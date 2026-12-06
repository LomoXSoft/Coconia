extends "res://scripts/obra.gd"
## The old ochre house of the pedestrian Calle Real, east side, next to the beer hall "La Antigua Joya" going north
## (the user, 29 November 2026: "Vamos a ponernos con el tramo peatonal de la calle real ... Iremos elemento por
## elemento, uno a uno, y con atención al detalle"; "Vamos a terminar este lado de la calle y luego pasamos al
## siguiente desde la antigua perla"; 1 December: "Sí, empieza"; "toca la casa vieja con un negocio debajo que tiene
## al lado"). Element 17, the first of the east side.
## Texturas's house real_4 (its old description stays in casas.gd, unused), handed over to be built by hand.
##
## As the user's own capture and Street View of March 2013 have it (in November 2024, seen from the crossing, the
## whole front is wrapped in black netting). An old house of two floors, its ochre render stained and flaking.
## Below, from the north: a pier of dark granite under a wall painted maroon; the shop, shut: a porch set back
## from the street (dark granite on its north side, a floor of slate; at its back a grey panel with a letter box,
## two panes with their blinds down and a red door), a boxed post of aluminium and a big pane on the street's line
## with a poster of a closing-down sale and loose sheets; over it all the three plain boards of a sign long gone; a
## pilaster of black polished granite with a plain red board over it; and the house's own door of ribbed leaves at
## the south end, a blank blue plate over it and the meters' boxes beside it. A thin red moulding and the
## street's cables over it. Above, three balconies: tall openings framed in pale stone, brown blinds down (the
## south one rolled up over its glass and curtains), iron rails with a frieze under the handrail and another at
## their foot. A cornice in two steps and a low parapet in panels with its coping; the tiles behind it do not show
## from the street. Both neighbours are taller: the roof dies into them (no gables, no hips).
##
## The shop is shut in every picture: no business, no name, no hours. Nothing is entered. No characters. No lamps.
## The words on the poster ("LIQUIDACIÓN POR CIERRE") are mine, not the real ones. The red board is blurred in the
## pictures: left plain. No number on the plate.
## The porch is seen but not stepped into: the map's wall round the block runs along the street's line (it would
## take a new bake of the block's outline to free it).
##
## Frame: origin at the NORTH end of the front (PA), +x along it southwards, +z out of it (west, into the street).
## y = 0 the street before the middle of the front. The shop's sill and the door start from their own ground.
## Measured: referencias/calle_real/LEEME.md.

const HOUSE := "real_4"
const PA := Vector2(-84.93, 73.46)        # the north end of the front, by the brick house (real_6)...
const PB := Vector2(-84.81, 84.51)        # ...and its south end, where La Antigua Joya begins
const REC0 := 0.72                        # the shop: where its porch starts (the north pier's end)...
const REC1 := 5.08                        # ...where the porch ends and the boxed post starts...
const POST1 := 5.58                       # ...where the big pane starts...
const SHOP1 := 8.27                       # ...and where it ends, at the black pilaster
const REC := 0.8                          # how far back the porch goes
const BACK_X := [0.75, 1.61, 2.99, 4.3, 5.08]       # the porch's back: the grey panel, two panes, the red door
const SHOP_TOP := 2.4                     # the shop's head
const NORTH_W := 1.05                     # how far the maroon wall goes from the north end
const BLACK1 := 8.9                       # where the pilaster of black granite ends
const BOARD0 := 8.1                       # where the boards of the old sign end and the red board starts
const DOOR := [9.32, 10.56]               # the house's door: from, to
const DOOR_TOP := 2.4
const BAND_Y := 3.25                      # the thin red moulding: from here...
const BAND_H := 0.12                      # ...this high...
const BAND_OUT := 0.05                    # ...and this far out
const FLOOR := 3.65                       # the balconies' floor
const HEAD := 5.95                        # the head of their openings
const BALS := [2.17, 5.12, 8.07]          # the middle of each, along the front
const DROPS := [1.0, 1.0, 0.28]           # how far down each one's blind is
const OW := 1.2                           # how wide the openings are
const JAMB := 0.22                        # the stone round them
const BW := 1.9                           # the balconies: how wide...
const BAL_OUT := 0.55                     # ...how far out...
const RAIL := 0.98                        # ...and how high their rails
const EAVE_Y := 7.6                       # the cornice's foot
const TOP := 7.9                          # its top: where the parapet starts
const PAR := 8.45                         # the parapet's top (its coping on it)
const RH := 1.9                           # half the depth of the range of tiles behind the parapet
const PITCH := 0.22
const BOARD_D := 0xa6a296                 # the trims between them
const ALU := 0xa9adad                     # the shop front's aluminium
const ALU_D := 0x878c8d
const SHADE := 0x8ea4a0                   # the blinds behind the glass
const SLAT := 0x748a87
const DARK := 0x1b2024                    # dark glass, what is behind
const SLATE := 0x33363a                   # the porch's floor
const SOFFIT := 0xb9b6ad
const RED := 0xb8432f                     # the shop's door
const RED_D := 0x99331f
const PAPER := 0xeeece4
const ORANGE := 0xe0623a                  # the poster's paper...
const INK := 0x1c1a18                     # ...and its letters
const RIB := 0x9c7642                     # the house's door: ribbed leaves, tan...
const RIB_D := 0x7a5a2e                   # ...and brown
const FRAME_D := 0x64481f                 # its frame
const LOSA := 0x4a4744                    # the balconies' slabs
const FRAME := 0x5a4030                   # the balconies' joinery
const CURTAIN := 0xcfd2cc                 # the net curtains behind the south one's glass
const BLIND_W := 0x76603f                 # the brown blinds
const BLIND_WD := 0x5f4c31
const PLATE := 0x2a4f9c                   # the blank enamel plate over the door
const BOX_C := 0xc4c6c2                   # the meters' boxes
const CEMENT := 0x9c9a94                  # the piers' foot of grey cement
const CABLE := 0x1c1c1e
const STEP := 0x9a968c
const FLAT := 0x8f8a80

var panes := 0                            # the shop's panes of glass, blinds down behind them
var doors := 0                            # the shop's red door and the house's own
var papers := 0                           # the poster's two strips and the loose sheets
var balconies := 0
var patches := 0                          # where the render has come off
var posts := 0                            # the slim posts that close the inside corners of its back
var shop_foot := 0.0                      # where the shop's sill is...
var door_foot := 0.0                      # ...and the door's threshold, over its floor
var steps: Array = []                     # how far each of them stands over the street (the shop's sill at its lowest, the door)
var grounds: Array = []                   # how high the street is along its front, over its floor (for the self-test to tell)
var fits := false                         # the map's outline still has the two ends of its front
var out_of := Vector2.ZERO                # which way is out of its front, on the map
var ridge_y := 0.0                        # how high the tiles' ridge is, over its floor
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"revoco":           # the old ochre render, stained
			m = _glow(Tex.mat("plastered_wall_04@3.2", Color(0.83, 0.68, 0.4)), 0.06)
		"desconchado":      # where it has come off: the pale coat under it...
			m = _glow(Tex.mat("plastered_wall_04@2.1", Color(0.97, 0.91, 0.76)), 0.06)
		"desconchado2":     # ...and the sandy one under that
			m = _glow(Tex.mat("plastered_wall_04@2.1", Color(0.92, 0.81, 0.58)), 0.06)
		"granate":          # the wall painted maroon at the north end
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.5, 0.21, 0.2)), 0.05)
		"rojo":             # the plain red board over the black pilaster
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.64, 0.21, 0.17)), 0.05)
		"tablero":          # the boards of the sign that is gone: the wall's own ochre, smooth
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.88, 0.73, 0.45)), 0.06)
		"piedra":           # the pale stone round the balconies' openings, weathered
			m = _glow(Tex.mat("plastered_wall_04@1.7", Color(1.0, 0.96, 0.85)), 0.07)
		"moldura":          # the cornice, the parapet's piers and coping: a paler ochre
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.88, 0.77, 0.54)), 0.07)
		"granito":          # the north pier and the porch's side: dark granite
			m = _glow(Tex.mat("granite_tile_04@1.6", Color(0.27, 0.25, 0.25)), 0.04)
		"granito_negro":    # the black polished pilaster
			var gm: StandardMaterial3D = Tex.mat("granite_tile_04@1.6", Color(0.15, 0.15, 0.16))
			gm.roughness = 0.25
			m = gm
		"medianera":        # the plain render of the walls nobody looks at
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.86, 0.83, 0.77)), 0.2)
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
	level = MapData.height(spot(_ln / 2.0, 0.45)) + 0.02       # the floor: the street before the middle of the front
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
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
		if on_street[i]:
			if (outline[i] as Vector2).x < _ln / 2.0:
				ia = i
			else:
				ib = i
	ring_walls(outline, -1.5, TOP + 0.03, "medianera", skip)
	home()
	# (ring_walls sets each wall 2.5 cm inside its line: where two of them meet at an inside corner that leaves a slit
	# one sees through -- a slim post in each such corner)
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
			posts += 1
	for x: float in [0.4, 2.8, 5.5, 8.3, 10.6]:
		grounds.append(ground(x, 0.4))
	_frente()
	# where each party wall goes from the front's end: the tiles follow them
	var first := Vector2(0.0, -8.0)
	var last := Vector2(_ln, -8.0)
	if fits and ia >= 0 and ib >= 0:
		var na: Vector2 = outline[(ia + 1) % rn]
		if na.distance_to(outline[ib]) < 0.01:
			na = outline[(ia + rn - 1) % rn]
		var nb: Vector2 = outline[(ib + 1) % rn]
		if nb.distance_to(outline[ia]) < 0.01:
			nb = outline[(ib + rn - 1) % rn]
		if na.y < -1.0:
			first = na
		if nb.y < -1.0:
			last = nb
	_coronacion()
	_tejado(outline, first, last)
	_commit()
	home()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(outline)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

# ---------------- the front ----------------
func _frente() -> void:
	home()
	var shop := Rect2(REC0, -1.5, SHOP1 - REC0, SHOP_TOP + 1.5)       # (down to the wall's own foot: a sill fills it up to the street)
	var door := Rect2(DOOR[0], -1.5, DOOR[1] - DOOR[0], DOOR_TOP + 1.5)
	masonry(0.0, _ln, -1.5, BAND_Y, [shop, door], [Rect2(0.0, SHOP_TOP, NORTH_W, BAND_Y - SHOP_TOP)], "revoco", "granate")
	var holes: Array = []
	for cx: float in BALS:
		holes.append(Rect2(cx - OW / 2.0, FLOOR, OW, HEAD - FLOOR))
	masonry(0.0, _ln, BAND_Y, EAVE_Y, holes, [], "revoco", "revoco")
	# the north pier of dark granite, and the little plate on the maroon over it
	box(0.0, -1.5, 0.0, REC0, 1.5 + SHOP_TOP, 0.03, "granito")
	box(0.44, SHOP_TOP + 0.08, 0.0, 0.14, 0.26, 0.02, 0xd8cfae)
	# the three boards of the sign that is gone, a trim between each two
	box(NORTH_W, SHOP_TOP + 0.012, 0.0, BOARD0 - NORTH_W, BAND_Y - SHOP_TOP - 0.02, 0.035, "tablero")
	for jx: float in [3.42, 5.77]:
		box(jx - 0.015, SHOP_TOP + 0.012, 0.02, 0.03, BAND_Y - SHOP_TOP - 0.02, 0.03, BOARD_D)
	# the black pilaster, the plain red board over it
	box(SHOP1, -1.5, 0.0, BLACK1 - SHOP1, 1.5 + SHOP_TOP, 0.03, "granito_negro")
	box(BOARD0 + 0.015, SHOP_TOP + 0.012, 0.0, 0.84, 1.08, 0.065, "rojo")
	# the thin red moulding (it stops at the red board), the street's cables over it
	box(0.0, BAND_Y, 0.0, BOARD0, BAND_H, BAND_OUT, "granate")
	var sag: Array = [0.1, 3.6, 7.3, 9.3, _ln - 0.05]
	var hang: Array = [0.2, 0.16, 0.2, 0.1, 0.02]
	for k in range(sag.size() - 1):
		var ya: float = BAND_Y + float(hang[k])
		var yb: float = BAND_Y + float(hang[k + 1])
		var sa: float = sag[k]
		var sb: float = sag[k + 1]
		bar(Vector3(sa, ya, 0.03), Vector3(sb, yb, 0.03), 0.02, 0.02, CABLE)
		bar(Vector3(sa, ya - 0.045, 0.03), Vector3(sb, yb - 0.06, 0.03), 0.014, 0.014, CABLE)
	_escaparate()
	_puerta()
	for i in range(BALS.size()):
		_balcon(BALS[i], DROPS[i])
	_desconchados()
	# the foot of grey cement of the two piers by the door
	box(BLACK1 + 0.03, -1.5, 0.0, DOOR[0] - BLACK1 - 0.03, 1.5 + 0.85, 0.02, CEMENT)
	box(DOOR[1], -1.5, 0.0, _ln - DOOR[1], 1.5 + 0.95, 0.02, CEMENT)
	# the blank blue plate over the door, the meters' two boxes on the last pier and the tube that hangs from them
	var dm: float = (DOOR[0] + DOOR[1]) / 2.0 + 0.18
	box(dm - 0.1, DOOR_TOP + 0.07, 0.0, 0.2, 0.2, 0.03, PAPER)
	box(dm - 0.085, DOOR_TOP + 0.085, 0.02, 0.17, 0.17, 0.025, PLATE)
	box(_ln - 0.24, 2.68, 0.0, 0.17, 0.14, 0.08, BOX_C)
	box(_ln - 0.3, 2.1, 0.0, 0.26, 0.27, 0.13, BOX_C)
	box(_ln - 0.27, 2.14, 0.13, 0.2, 0.17, 0.012, 0x9a9c98)
	bar(Vector3(_ln - 0.17, 2.1, 0.06), Vector3(_ln - 0.12, 1.75, 0.05), 0.03, 0.03, 0x6f7272)
	bar(Vector3(_ln - 0.16, 2.68, 0.04), Vector3(_ln - 0.16, 2.37, 0.04), 0.02, 0.02, CABLE)
	pieces += 6

## a sheet of paper stuck on a pane whose glass is at `z`: its middle, its size, its lean
func _papel(x: float, y: float, w: float, h: float, hex: int, lean: float, z: float) -> void:
	tbox(Transform3D(Basis(Vector3.BACK, lean).scaled_local(Vector3(w, h, 0.036)), Vector3(x, y, z + 0.008)), hex)
	papers += 1

## The shop, shut: the porch set back from the street (granite on its north side, slate for floor; at its back a
## grey panel with a letter box, two panes with their blinds down and the red door), the boxed post, and the big
## pane on the street's line with its poster and its loose sheets
func _escaparate() -> void:
	var hi := -9.0
	var lo := 9.0
	for k in range(9):
		var gy := ground(lerpf(REC0, SHOP1, float(k) / 8.0), 0.4)
		hi = maxf(hi, gy)
		lo = minf(lo, gy)
	var foot := hi + 0.03
	shop_foot = foot
	steps.append(foot - lo)
	var a0 := REC0 + 0.012
	var a1 := SHOP1 - 0.012
	var top := SHOP_TOP - 0.012
	var h := top - foot
	# the porch: its floor, its north side, its ceiling, what is behind its back
	box(a0, -1.5, -REC - 0.06, REC1 - a0, 1.5 + foot, REC + 0.09, SLATE)
	box(REC0, foot, -REC - 0.06, 0.03, h - 0.02, REC + 0.06, "granito")
	box(a0, SHOP_TOP - 0.03, -REC - 0.06, REC1 - a0, 0.03, REC - 0.07, SOFFIT)
	box(BACK_X[0], foot, -REC - 0.1, REC1 - BACK_X[0], h, 0.02, DARK)
	box(BACK_X[0], top - 0.1, -REC - 0.05, REC1 - BACK_X[0], 0.082, 0.11, ALU)
	var zb := -REC
	var y1 := top - 0.1
	# ...the grey panel and its letter box
	box(BACK_X[0], foot, zb - 0.04, BACK_X[1] - BACK_X[0] - 0.03, y1 - foot, 0.05, ALU_D)
	box(1.0, foot + 1.08, zb + 0.01, 0.3, 0.42, 0.03, 0xd8cfae)
	box(1.05, foot + 1.36, zb + 0.04, 0.2, 0.03, 0.012, 0x4a4a48)
	# ...the two panes, the posts between the bays
	for i in [1, 2, 3]:
		box(BACK_X[i] - 0.03, foot, zb - 0.05, 0.06, y1 - foot, 0.11, ALU)
	_cristal(BACK_X[1] + 0.03, BACK_X[2] - BACK_X[1] - 0.06, foot, y1, 0.0, zb)
	_cristal(BACK_X[2] + 0.03, BACK_X[3] - BACK_X[2] - 0.06, foot, y1, 0.0, zb)
	var p2: float = BACK_X[2]
	_papel(p2 + 0.36, 1.92, 0.44, 0.46, 0x25382c, 0.0, zb)                  # a dark poster, a paler strip along its foot
	box(p2 + 0.16, 1.71, zb + 0.026, 0.4, 0.1, 0.012, 0x9cc08a)
	_papel(p2 + 0.3, 1.5, 0.3, 0.21, PAPER, 0.03, zb)
	_papel(p2 + 0.98, 1.52, 0.13, 0.2, 0x2f5fa8, 0.0, zb)
	_papel(p2 + 1.08, 2.12, 0.16, 0.12, 0xe6e2d2, -0.04, zb)
	# ...and the red door: one leaf under a strip of glass
	var dx: float = BACK_X[3] + 0.03
	var dw: float = REC1 - dx
	var lh := 2.05 - foot
	box(dx, foot + 0.015, zb - 0.04, dw, lh - 0.015, 0.04, RED)
	box(dx + 0.1, foot + 0.2, zb, dw - 0.2, lh - 0.36, 0.012, RED_D)
	box(dx + 0.07, foot + 0.92, zb, 0.03, 0.34, 0.045, ALU)
	box(dx, foot + lh, zb - 0.04, dw, 0.04, 0.08, ALU)
	box(dx, foot + lh + 0.04, zb - 0.04, dw, y1 - foot - lh - 0.04, 0.04, SHADE)
	doors += 1
	# the rail along the shop's head on the street's line, the boxed post (its side closes the porch)
	box(a0, top - 0.09, -0.13, a1 - a0, 0.09, 0.12, ALU)
	box(REC1, foot, -REC - 0.06, POST1 - REC1, h - 0.02, REC + 0.03, ALU_D)
	box(REC1 + 0.02, foot + 0.02, -0.03, POST1 - REC1 - 0.04, h - 0.13, 0.014, ALU)
	# the big pane: its sill, what is behind it, its end post
	box(REC1, -1.5, -DEEP, a1 - REC1, 1.5 + foot, DEEP + 0.03, STEP)
	var zf := -0.12
	box(POST1, foot, zf - 0.1, a1 - POST1, h - 0.09, 0.02, DARK)
	box(a1 - 0.05, foot, zf - 0.05, 0.05, h - 0.09, 0.11, ALU)
	var bx0 := POST1 + 0.012
	var bw := a1 - 0.05 - bx0
	_cristal(bx0, bw, foot, top - 0.09, 0.0, zf)
	# its poster (two strips of orange paper, one a step down from the other) and four loose sheets
	var s0 := foot + 0.335 + 0.03 + 0.0435                 # (half way between two slats of the blind; they are 0.075 apart)
	var y_a := s0 + 0.075 * 19.5
	var y_b := s0 + 0.075 * 16.5
	_papel(bx0 + 0.8, y_a, 1.34, 0.225, ORANGE, 0.012, zf)
	_papel(bx0 + 1.08, y_b, 1.34, 0.225, ORANGE, -0.008, zf)
	_text("LIQUIDACIÓN", Vector3(bx0 + 0.8, y_a, zf + 0.034), 64, INK, 0.0028)
	_text("POR CIERRE", Vector3(bx0 + 1.08, y_b, zf + 0.034), 64, INK, 0.0028)
	for q in [[0.28, 11, 2, 0.2, 0.0], [0.86, 11, 3, 0.26, 0.02], [1.56, 11, 3, 0.28, -0.02], [2.26, 12, 3, 0.3, 0.01]]:
		var sh: float = 0.075 * float(q[2])
		var sy: float = s0 + 0.075 * float(q[1]) + sh / 2.0
		_papel(bx0 + q[0], sy, q[3], sh, PAPER, q[4], zf)
		if int(q[2]) > 2:
			for r in range(3):
				box(bx0 + q[0] - 0.09, sy + 0.05 - r * 0.045, zf + 0.026, 0.18, 0.012, 0.012, 0x8a8a86)

## a pane from x0, `w` wide, between y0 and y1, its glass at `z`: a panel of aluminium for foot, the blind down
## behind the glass (`up`: how much of the glass it leaves bare at its foot)
func _cristal(x0: float, w: float, y0: float, y1: float, up: float, z: float) -> void:
	box(x0, y0, z - 0.04, w, 0.3, 0.06, ALU_D)
	box(x0, y0 + 0.3, z - 0.04, w, 0.035, 0.08, ALU)
	var g0 := y0 + 0.335
	if up > 0.01:
		box(x0, g0, z - 0.04, w, up, 0.02, DARK)
	box(x0, g0 + up, z - 0.04, w, y1 - g0 - up, 0.04, SHADE)
	var y := g0 + up + 0.03
	while y < y1 - 0.03:
		box(x0, y, z, w, 0.012, 0.012, SLAT)
		y += 0.075
	panes += 1

## the house's own door at the south end: a step, a frame, two ribbed leaves and their pull
func _puerta() -> void:
	var x0: float = DOOR[0] + 0.012
	var w: float = DOOR[1] - DOOR[0] - 0.024
	var here := ground((DOOR[0] + DOOR[1]) / 2.0, 0.4)
	var foot := here + 0.05
	door_foot = foot
	steps.append(foot - here)
	var top := DOOR_TOP - 0.012
	box(x0, -1.5, -DEEP, w, 1.5 + foot, DEEP + 0.05, STEP)
	box(x0, foot, -0.24, 0.06, top - foot, 0.1, FRAME_D)
	box(x0 + w - 0.06, foot, -0.24, 0.06, top - foot, 0.1, FRAME_D)
	box(x0 + 0.06, top - 0.06, -0.24, w - 0.12, 0.06, 0.1, FRAME_D)
	box(x0 + 0.06, foot, -0.22, w - 0.12, top - foot - 0.06, 0.04, RIB)
	var n := 30
	var rw := (w - 0.12) / n
	for k in range(n):
		box(x0 + 0.06 + rw * k + rw * 0.3, foot + 0.02, -0.18, rw * 0.4, top - foot - 0.1, 0.012, RIB_D)
	box(x0 + w / 2.0 - 0.012, foot + 0.02, -0.18, 0.024, top - foot - 0.1, 0.02, FRAME_D)    # where the two leaves meet
	box(x0 + w / 2.0 - 0.06, foot + 0.95, -0.16, 0.035, 0.16, 0.035, 0xb9bbbd)                # the pull
	doors += 1
	pieces += 1

## A balcony at `cx`: its opening framed in pale stone, the joinery and the brown blind (`drop` of the way down;
## rolled up, it shows the glass and its curtains), the slab and the rail
func _balcon(cx: float, drop: float) -> void:
	balconies += 1
	var r := Rect2(cx - OW / 2.0, FLOOR, OW, HEAD - FLOOR)
	box(r.position.x - JAMB, FLOOR, 0.0, JAMB, r.size.y, 0.04, "piedra")
	box(r.end.x, FLOOR, 0.0, JAMB, r.size.y, 0.04, "piedra")
	box(r.position.x - JAMB, HEAD, 0.0, OW + 2.0 * JAMB, JAMB, 0.055, "piedra")
	# what is in the opening
	var a := r.position + Vector2(0.012, 0.012)
	var b := r.end - Vector2(0.012, 0.012)
	var w := b.x - a.x
	var h := b.y - a.y
	box(a.x, a.y, -0.3, w, h, 0.02, DARK if drop > 0.9 else CURTAIN)
	for q in [[a.x, a.y, 0.07, h], [b.x - 0.07, a.y, 0.07, h], [a.x + 0.07, b.y - 0.07, w - 0.14, 0.07], [a.x + 0.07, a.y, w - 0.14, 0.45], [a.x + w / 2.0 - 0.035, a.y + 0.45, 0.07, h - 0.52]]:
		box(q[0], q[1], -0.28, q[2], q[3], 0.05, FRAME)
	if drop < 0.9:                                       # (the glazing bars of its two leaves)
		for gy: float in [a.y + 1.05, a.y + 1.6]:
			box(a.x + 0.07, gy, -0.28, w - 0.14, 0.03, 0.04, FRAME)
	var d := clampf(h * drop, 0.15, h)
	var bz := -0.21 if drop > 0.9 else -0.1              # (rolled up, it hangs further out)
	box(a.x + 0.02, b.y - d, bz, w - 0.04, d, 0.025, BLIND_W)
	var y := b.y - d + 0.035
	while y < b.y - 0.02:
		box(a.x + 0.02, y, bz + 0.025, w - 0.04, 0.012, 0.012, BLIND_WD)
		y += 0.07
	if drop < 0.9:
		bar(Vector3(a.x + 0.02, b.y - d, bz + 0.03), Vector3(b.x - 0.02, b.y - d, bz + 0.03), 0.07, 0.07, BLIND_WD)      # its roll
	# the slab and the two irons that carry it
	box(cx - BW / 2.0, FLOOR - 0.1, 0.0, BW, 0.1, BAL_OUT, LOSA)
	for sx: float in [cx - BW / 2.0 + 0.22, cx + BW / 2.0 - 0.22]:
		bar(Vector3(sx, FLOOR - 0.27, 0.0), Vector3(sx, FLOOR - 0.11, BAL_OUT - 0.2), 0.025, 0.025, IRON)
	_baranda(cx)

## its rail of iron: plain bars, a frieze of little points under the handrail and one of crossed bars along its foot
func _baranda(cx: float) -> void:
	var x0 := cx - BW / 2.0 + 0.03
	var x1 := cx + BW / 2.0 - 0.03
	var z := BAL_OUT - 0.04
	var y0 := FLOOR + 0.05
	var yf := y0 + 0.17
	var y1 := FLOOR + RAIL
	var yt := y1 - 0.1
	var runs: Array = [[Vector3(x0, 0, 0.0), Vector3(x0, 0, z)], [Vector3(x0, 0, z), Vector3(x1, 0, z)], [Vector3(x1, 0, z), Vector3(x1, 0, 0.0)]]
	for q in runs:
		var p: Vector3 = q[0]
		var r: Vector3 = q[1]
		bar(p + Vector3(0, y1, 0), r + Vector3(0, y1, 0), 0.035, 0.025, IRON)
		bar(p + Vector3(0, yt, 0), r + Vector3(0, yt, 0), 0.018, 0.018, IRON)
		bar(p + Vector3(0, yf, 0), r + Vector3(0, yf, 0), 0.02, 0.02, IRON)
		bar(p + Vector3(0, y0, 0), r + Vector3(0, y0, 0), 0.025, 0.02, IRON)
		var run := p.distance_to(r)
		var cells := maxi(2, int(round(run / 0.17)))
		for k in range(cells):
			var c0 := p.lerp(r, float(k) / cells)
			var c1 := p.lerp(r, float(k + 1) / cells)
			bar(c0 + Vector3(0, y0, 0), c1 + Vector3(0, yf, 0), 0.012, 0.012, IRON)
			bar(c0 + Vector3(0, yf, 0), c1 + Vector3(0, y0, 0), 0.012, 0.012, IRON)
		var bars := maxi(2, int(round(run / 0.115)))
		for k in range(bars):
			var c := p.lerp(r, float(k) / bars)
			var cn := p.lerp(r, float(k + 1) / bars)
			var cm := c.lerp(cn, 0.5)
			if k > 0:
				box(c.x - 0.007, yf, c.z - 0.007, 0.014, y1 - yf, 0.014, IRON)
			bar(c + Vector3(0, yt, 0), cm + Vector3(0, y1 - 0.02, 0), 0.01, 0.01, IRON)
			bar(cm + Vector3(0, y1 - 0.02, 0), cn + Vector3(0, yt, 0), 0.01, 0.01, IRON)
	for sx: float in [x0, x1]:
		box(sx - 0.013, FLOOR, z - 0.013, 0.026, RAIL + 0.02, 0.026, IRON)
		ball(Vector3(sx, FLOOR + RAIL + 0.045, z), 0.03, IRON, 1.0, 6, 4)

## where the render has come off: thin ragged patches of the coats under it, a hair proud of the wall. Each is a blot
## round its middle (x, y; half its width, half its height), always the same one; two by the door are drawn by hand
func _desconchados() -> void:
	var e := _ln - 0.01
	var rng := RandomNumberGenerator.new()
	var blots: Array = [[10.3, 5.2, 0.72, 1.5], [10.45, 7.1, 0.55, 0.38], [6.62, 4.2, 0.4, 0.65], [5.1, 6.78, 0.75, 0.38], [0.6, 4.85, 0.5, 0.7],
		[3.65, 5.6, 0.48, 0.62], [2.1, 6.95, 0.75, 0.38], [6.65, 6.0, 0.42, 0.5], [3.6, 4.0, 0.42, 0.45], [8.0, 6.85, 0.6, 0.35]]
	for i in range(blots.size()):
		var q: Array = blots[i]
		rng.seed = 4004 + i * 37
		var pts := PackedVector2Array()
		var n := 15
		for k in range(n):
			var ang := TAU * float(k) / n
			var rr := rng.randf_range(0.62, 1.0)
			pts.append(Vector2(clampf(float(q[0]) + cos(ang) * float(q[2]) * rr, 0.01, e), float(q[1]) + sin(ang) * float(q[3]) * rr))
		slab(pts, 0.013, 0.0, "desconchado" if i % 3 != 2 else "desconchado2")
		patches += 1
	var drawn: Array = [
		[[8.97, 2.46], [9.6, 2.5], [10.5, 2.44], [e, 2.6], [e, 3.6], [10.6, 3.45], [10.3, 3.56], [9.9, 3.3], [9.5, 3.38], [9.2, 3.2], [8.97, 3.3]],
		[[8.93, 0.9], [9.1, 1.0], [9.3, 0.92], [9.3, 2.3], [9.12, 2.2], [8.93, 2.28]]]
	for d in drawn:
		var pts2 := PackedVector2Array()
		for v in d:
			pts2.append(Vector2(float(v[0]), float(v[1])))
		slab(pts2, 0.013, 0.0, "desconchado")
		patches += 1

# ---------------- the top ----------------
## The cornice in two steps, and the parapet over it: its wall, its piers and rails (which leave it in panels), its
## coping and its back
func _coronacion() -> void:
	home()
	box(0.0, EAVE_Y, 0.0, _ln, 0.12, 0.12, "moldura")
	box(0.0, EAVE_Y + 0.12, 0.0, _ln, TOP - EAVE_Y - 0.12, 0.22, "moldura")
	masonry(0.0, _ln, TOP, PAR, [], [], "revoco", "revoco")
	box(0.0, TOP, 0.0, _ln, 0.07, 0.03, "moldura")
	box(0.0, PAR - 0.07, 0.0, _ln, 0.07, 0.03, "moldura")
	var n := 6
	for k in range(n):
		var px := lerpf(0.0, _ln - 0.3, float(k) / (n - 1))
		box(px, TOP + 0.07, 0.0, 0.3, PAR - TOP - 0.14, 0.03, "moldura")
	box(0.0, PAR, -0.25, _ln, 0.08, 0.31, "moldura")
	quad(Vector3(0.0, TOP - 0.02, -0.22), Vector3(_ln, TOP - 0.02, -0.22), Vector3(_ln, PAR, -0.22), Vector3(0.0, PAR, -0.22), "medianera", Vector3(0, 0, -1))
	quad(Vector3(0.0, TOP, -0.22), Vector3(0.0, TOP, 0.0), Vector3(0.0, PAR, 0.0), Vector3(0.0, PAR, -0.22), "medianera", Vector3(-1, 0, 0))
	quad(Vector3(_ln, TOP, -0.22), Vector3(_ln, TOP, 0.0), Vector3(_ln, PAR, 0.0), Vector3(_ln, PAR, -0.22), "medianera", Vector3(1, 0, 0))
	pieces += 3

## where the line from `a` to `b` is at the depth z
func _at(a: Vector2, b: Vector2, z: float) -> Vector2:
	if absf(b.y - a.y) < 0.001:
		return Vector2(a.x, z)
	return Vector2(lerpf(a.x, b.x, (z - a.y) / (b.y - a.y)), z)

## The flat lid, and behind the parapet a low range of tiles along the front (nothing of it shows from the street:
## my own reading). Its two ends die into the taller neighbours (`first`, `last`: where each party wall goes from
## the front's end).
func _tejado(outline: Array, first: Vector2, last: Vector2) -> void:
	home()
	flat(PackedVector2Array(outline), TOP - 0.02, FLAT)
	var ka := Vector2.ZERO
	var kb := Vector2(_ln, 0.0)
	var y0 := TOP
	var yr := y0 + PITCH * RH
	ridge_y = yr
	var ze := -0.4
	var zr := ze - RH
	var zi := ze - 2.0 * RH
	var e0 := _at(ka, first, ze)
	var e1 := _at(kb, last, ze)
	var t0 := _at(ka, first, zr)
	var t1 := _at(kb, last, zr)
	var b0 := _at(ka, first, zi)
	var b1 := _at(kb, last, zi)
	roof([_v(e0, y0), _v(e1, y0), _v(t1, yr), _v(t0, yr)])
	roof([_v(t0, yr), _v(t1, yr), _v(b1, y0), _v(b0, y0)])
	ridge(_v(t0, yr), _v(t1, yr))
