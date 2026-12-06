extends "res://scripts/obra.gd"
## The grey house of the pedestrian Calle Real, west side, north of the bar: the seventh piece of the street (the
## user, 30 November 2026: "Sí, sigue real_5"). The house real_5 of the map (casas.gd's description of it is left
## alone, casas_calles.gd marks it "obra").
##
## As Street View has it in March 2013, the last time a camera went in: an office that has shut. Two floors faced with
## slabs of stone, darker below. Below, from the south: a narrow door behind an iron grille (the flats' door); a strip
## of wall; the office's way in, set back, a glazed door of dark aluminium; a pane of dark glass between two strips of
## blue mosaic, old posters and what is left of others stuck on it; a wall full of posters; a window between two more
## strips of blue. Over them a blue tube along the front, two vents, and the blue brackets of a sign that is gone.
## Above: a bay of grey shutters at the south end, a balcony of green glass in a cage of black iron before a terrace
## set into the front, a white flagpole with no flag, and a bay of white shutters at the north end.
## Its north side looks on the Paseo de Sancho Álvarez. In the town the house next door stands against it and nothing
## of that side is seen; in the game's map the Paseo is open there, so the side is the plain one the house had: grey
## render, four barred windows, four with their blinds down.
##
## No name, no sign, no hours: it is a shut office (the dirt stays). No brands, no house number, no telephone; the
## posters are plain sheets, with no people and no real names on them. Only a front: nobody goes in. No lights.
##
## The floor (y = 0) is the street's at the office's door; the street rises to the north, so each door and each
## window starts from its own ground and the wall goes down under all of it.

const HOUSE := "real_5"
const PA := Vector2(-89.8, 67.16)         # the front's south end, where the bar's house ends...
const PB := Vector2(-89.54, 57.02)        # ...its north end, the corner of the Paseo...
const PC := Vector2(-106.65, 58.28)       # ...and the far end of its side on the Paseo
const GF := 3.3                           # the first floor's foot
const TOP := 6.6                          # the top of the wall
const SD0 := 0.45                         # the flats' door, along the front from the south end...
const SD1 := 1.45
const EN0 := 3.3                          # ...the office's way in, set back...
const EN1 := 4.7
const EN_DEEP := 0.9
const GL0 := 4.85                         # ...its pane of glass...
const GL1 := 6.05
const NW0 := 8.2                          # ...and its window
const NW1 := 9.5
const HEAD := 2.5                         # the head of the office's openings
const BAL0 := 2.6                         # the balcony, along the front
const BAL1 := 6.6
const BAL_OUT := 0.9                      # how far it comes out
const TER0 := 2.95                        # the terrace behind it, set into the front
const TER1 := 6.25
const TER_DEEP := 0.8
const SB0 := 0.4                          # the bay of grey shutters over the flats' door
const SB1 := 1.6
const NB0 := 8.05                         # the bay of white shutters over the window
const NB1 := 9.65
const POLE := 7.2                         # the flagpole
const BLUE := 0x2b4a9c                    # the mosaic, the tube, the brackets
const BLUE_L := 0x5b78c2
const ALU := 0x3a3d40                     # dark aluminium
const DARK := 0x1c2228                    # dark glass
const PANE := 0x2a3640
const GREEN := 0x8fb3a2                   # the balcony's glass
const CORN := 0xc9c6bc                    # the band at the first floor, the balcony's slab, the coping
const SHUT_G := 0x9c9e9e                  # grey shutters
const SHUT_GD := 0x7f8183
const SHUT_W := 0xe4e2da                  # white ones
const SHUT_WD := 0xc6c4ba
const BLIND := 0xe9e4d2
const WHITE := 0xeeece6
const PAPER := 0xe9e6dc
const STEP := 0x9a988f
const RED := 0xc0392b

var door_local: Vector2                   # before the office's door, on the map
var door_pisos: Vector2                   # before the flats' door
var balconies := 0
var side_windows := 0                     # the windows of its side on the Paseo
var sills: Array = []                     # how high over its ground each sill of the front is (the self-test)
var side_sills: Array = []                # the same for the side's lower windows
var feet: Array = []                      # how far each of the two doors' foot is from the ground before it
var fits := false                         # the map's outline still has the front's two ends and the side's far end
var _foot: Array = []
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"granito":          # the darker stone of the ground floor
			m = Tex.mat("granular_concrete", Color(0.8, 0.8, 0.78))
		"losa":             # the paler slabs above
			m = Tex.mat("granular_concrete", Color(0.9, 0.88, 0.83))
		"costado":          # the grey render of its side and its back
			m = Tex.mat("painted_plaster_wall", Color(0.72, 0.74, 0.75))
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (PB - PA).normalized()
	var out := Vector2(-u.y, u.x)
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(PA.x, 0.0, PA.y))
	_ln = PA.distance_to(PB)
	level = MapData.height(PA + u * ((EN0 + EN1) / 2.0) + out * 0.45) + 0.02      # the floor: the street's at the office's door
	transform.origin.y = level
	W.add_child(self)
	var ring: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var ends := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		if p.distance_to(PA) < 0.05 or p.distance_to(PB) < 0.05 or p.distance_to(PC) < 0.05:
			ends += 1
		ring.append(_here(p))
	fits = ends == 3
	var a0 := Vector2.ZERO
	var b0 := Vector2(_ln, 0.0)
	var c0 := _here(PC)
	var skip: Array = []                                 # the front and the side are built apart; the rest are plain walls
	for i in range(ring.size()):
		var p: Vector2 = ring[i]
		var q: Vector2 = ring[(i + 1) % ring.size()]
		if (_at(p, a0) and _at(q, b0)) or (_at(p, b0) and _at(q, a0)) or (_at(p, b0) and _at(q, c0)) or (_at(p, c0) and _at(q, b0)):
			skip.append(i)
	ring_walls(ring, -1.5, TOP - 0.02, "costado", skip)
	home()
	_bajo()
	_alto()
	_costado(b0, c0)
	_tejado(ring)
	_commit()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(ring)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	door_local = spot((EN0 + EN1) / 2.0, 0.9)
	door_pisos = spot((SD0 + SD1) / 2.0, 0.9)

func _at(p: Vector2, q: Vector2) -> bool:
	return p.distance_to(q) < 0.35

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## how high the street is under a spot of the front (x along it, z out of it), over the floor
func _under(x: float, z: float) -> float:
	return ground(x, z)

# ---------------- the ground floor: the flats' door and the shut office ----------------
func _bajo() -> void:
	var g1: float = _under((SD0 + SD1) / 2.0, 0.4)
	var g2: float = _under((EN0 + EN1) / 2.0, 0.4)
	var g3: float = _under((GL0 + GL1) / 2.0, 0.4)
	var g4: float = _under((NW0 + NW1) / 2.0, 0.4)
	var f1: float = g1 + 0.02
	var f2: float = g2 + 0.02
	_foot = [f1, f2]
	feet = [f1 - g1, f2 - g2]
	var sd := Rect2(SD0, f1, SD1 - SD0, 2.3 - f1)
	var en := Rect2(EN0, f2, EN1 - EN0, HEAD - f2)
	var gl := Rect2(GL0, g3 + 0.22, GL1 - GL0, HEAD - g3 - 0.22)
	var nw := Rect2(NW0, g4 + 0.9, NW1 - NW0, HEAD - g4 - 0.9)
	sills = [gl.position.y - g3, nw.position.y - g4]
	masonry(0.0, _ln, -1.5, GF, [sd, en, gl, nw], [], "granito", "granito")
	box(0.0, -1.5, 0.0, 0.3, 1.5 + TOP - 0.02, 0.05, "losa")                        # the pier at the south end, to the top
	box(0.3, 2.575, 0.0, _ln - 0.3, 0.01, 0.012, 0x55554f)                           # the joint over the openings
	# --- the flats' door: dark, behind a grille of iron ---
	box(sd.position.x + 0.012, sd.position.y, -0.3, sd.size.x - 0.024, sd.size.y - 0.012, 0.02, DARK)
	for q in [[sd.position.x + 0.012, sd.position.y, 0.05, sd.size.y - 0.012], [sd.end.x - 0.062, sd.position.y, 0.05, sd.size.y - 0.012], [sd.position.x + 0.062, sd.end.y - 0.062, sd.size.x - 0.124, 0.05]]:
		box(q[0], q[1], -0.26, q[2], q[3], 0.04, IRON)
	box(sd.get_center().x - 0.02, sd.position.y, -0.26, 0.04, sd.size.y - 0.062, 0.04, IRON)
	for k in range(1, 8):
		if k == 4:
			continue
		box(sd.position.x + 0.062 + (sd.size.x - 0.124) * k / 8.0 - 0.008, sd.position.y, -0.25, 0.016, sd.size.y - 0.062, 0.016, IRON)
	for y: float in [sd.position.y + 0.12, sd.position.y + 1.1, sd.end.y - 0.2]:
		box(sd.position.x + 0.062, y, -0.275, sd.size.x - 0.124, 0.02, 0.025, IRON)
	box(sd.get_center().x + 0.05, sd.position.y + 1.0, -0.22, 0.03, 0.12, 0.03, 0xb9bcc0)
	box(sd.position.x + 0.012, -1.5, 0.012, sd.size.x - 0.024, 1.5 + f1 - 0.012, 0.1, STEP)
	box(sd.end.x + 0.17, 1.3, 0.0, 0.1, 0.18, 0.02, 0xb9bbbd)                       # the bells' plate
	box(sd.end.x + 0.6, 1.55, 0.0, 0.1, 0.14, 0.012, WHITE)                         # a plain sticker
	# --- the office's way in, set back: its sides, its floor, its ceiling, the glazed door at the back ---
	var ew := EN1 - EN0
	box(EN0 - 0.1, -1.5, -EN_DEEP, 0.1, 1.5 + HEAD, EN_DEEP - DEEP, "granito")
	box(EN1, -1.5, -EN_DEEP, 0.1, 1.5 + HEAD, EN_DEEP - DEEP, "granito")
	box(EN0, HEAD, -EN_DEEP, ew, 0.1, EN_DEEP - DEEP, 0xd9d6cc)
	box(EN0, -1.5, -EN_DEEP, ew, 1.5 + f2, EN_DEEP - DEEP, STEP)
	box(EN0, f2, -EN_DEEP - 0.02, ew, HEAD - f2, 0.02, DARK)
	box(EN0, f2, -EN_DEEP, 0.06, HEAD - f2 - 0.06, 0.05, ALU)
	box(EN1 - 0.06, f2, -EN_DEEP, 0.06, HEAD - f2 - 0.06, 0.05, ALU)
	box(EN0, HEAD - 0.06, -EN_DEEP, ew, 0.06, 0.05, ALU)
	box(EN0 + 0.95, f2, -EN_DEEP, 0.05, HEAD - f2 - 0.06, 0.05, ALU)
	box(EN0 + 0.06, 2.1, -EN_DEEP, 0.89, 0.05, 0.05, ALU)
	box(EN0 + 0.84, f2 + 1.0, -EN_DEEP, 0.03, 0.3, 0.04, 0xb9bcc0)
	box(EN0 + 0.3, f2 + 1.4, -EN_DEEP, 0.18, 0.12, 0.012, RED)
	box(EN0 + 1.06, f2 + 1.25, -EN_DEEP, 0.24, 0.32, 0.012, PAPER)
	# --- the pane of glass and the window, each between two strips of blue mosaic ---
	for r: Rect2 in [gl, nw]:
		box(r.position.x + 0.012, r.position.y, -0.14, r.size.x - 0.024, r.size.y - 0.012, 0.02, DARK)
		for q in [[r.position.x + 0.012, r.position.y, 0.05, r.size.y - 0.012], [r.end.x - 0.062, r.position.y, 0.05, r.size.y - 0.012], [r.position.x + 0.062, r.end.y - 0.062, r.size.x - 0.124, 0.05], [r.position.x + 0.062, r.position.y, r.size.x - 0.124, 0.05]]:
			box(q[0], q[1], -0.12, q[2], q[3], 0.04, ALU)
	_mosaico(GL0 - 0.138, -1.5, HEAD)
	_mosaico(GL1, -1.5, HEAD)
	_mosaico(NW0 - 0.138, nw.position.y - 0.05, HEAD)
	_mosaico(NW1, nw.position.y - 0.05, HEAD)
	box(NW0, nw.position.y - 0.05, 0.0, nw.size.x, 0.05, 0.06, CORN)
	# --- over them: the blue tube, two vents, the brackets of the sign that is gone ---
	box(EN0 - 0.2, 2.66, 0.012, _ln - 0.25 - (EN0 - 0.2), 0.035, 0.035, BLUE)
	for x0: float in [EN0 + 0.75, GL0 + 0.25]:
		box(x0, 2.74, 0.0, 0.5, 0.24, 0.02, 0x8d8c86)
		for k in range(5):
			box(x0 + 0.03, 2.765 + k * 0.042, 0.02, 0.44, 0.014, 0.012, 0x3a3a38)
	for x0: float in [3.42, 3.82, 6.5, 7.9, 9.3]:
		box(x0, 2.74, 0.0, 0.04, 0.3, 0.16, BLUE)
		box(x0 - 0.06, 2.8, 0.16, 0.16, 0.18, 0.012, BLUE)
	_carteles()

## a strip of blue mosaic on the wall from y0 to y1, its joints
func _mosaico(x: float, y0: float, y1: float) -> void:
	box(x, y0, 0.0, 0.138, y1 - y0, 0.03, BLUE)
	var y := maxf(y0, 0.1) + 0.16
	while y < y1 - 0.05:
		box(x, y, 0.03, 0.138, 0.008, 0.012, BLUE_L)
		y += 0.16

## a sheet of paper stuck on the front: its middle, its size, how far it leans; z is what it is stuck on
func _papel(x: float, y: float, w: float, h: float, hex: int, lean: float, z := 0.0) -> void:
	tbox(Transform3D(Basis(Vector3.BACK, lean).scaled_local(Vector3(w, h, 0.012)), Vector3(x, y, z + 0.006)), hex)

## the posters: plain sheets on the wall, on the glass and on the window, and what is left of others
func _carteles() -> void:
	_papel(6.48, 1.88, 0.32, 0.22, PAPER, 0.02)
	_papel(6.95, 1.85, 0.36, 0.26, 0xf0eee6, 0.0)
	_text("SE ALQUILA\nPISO", Vector3(6.95, 1.85, 0.02), 40, 0x1a1a1a, 0.0012)
	_papel(7.3, 1.45, 0.26, 0.36, 0xe3e0d4, 0.05)
	_papel(7.75, 1.6, 0.4, 0.6, 0x3f8a4a, 0.0)
	box(7.63, 1.42, 0.012, 0.24, 0.2, 0.012, 0xe8eee4)
	_text("TEATRO", Vector3(7.75, 1.78, 0.02), 40, 0xffffff, 0.0016)
	_papel(6.85, 1.2, 0.34, 0.09, 0xe07a2a, 0.12)
	_papel(6.45, 1.35, 0.2, 0.3, 0xcfd3d6, -0.06)
	_papel(9.86, 1.95, 0.26, 0.2, PAPER, 0.0)
	_papel(9.88, 1.5, 0.28, 0.36, 0xe3e0d4, -0.03)
	# on the pane of glass: one poster whole, scraps of the rest
	_papel(5.6, 1.55, 0.3, 0.44, 0x7a4f9a, 0.0, -0.12)
	box(5.5, 1.42, -0.108, 0.2, 0.14, 0.012, 0xe8c22e)
	for s in [[5.05, 1.9, 0.12, 0.05, 0.3], [5.2, 1.6, 0.07, 0.1, -0.4], [5.0, 1.3, 0.14, 0.06, 0.1], [5.3, 1.1, 0.06, 0.06, 0.5], [5.85, 2.05, 0.1, 0.05, -0.2], [5.9, 1.0, 0.09, 0.12, 0.2], [5.15, 2.15, 0.16, 0.07, -0.1], [5.45, 0.9, 0.05, 0.09, 0.0]]:
		_papel(s[0], s[1], s[2], s[3], WHITE, s[4], -0.12)
	# on the window
	_papel(8.6, 1.8, 0.3, 0.24, 0xd9d4c4, 0.03, -0.12)
	for s in [[9.1, 1.6, 0.1, 0.14, -0.3], [8.95, 2.15, 0.12, 0.05, 0.2], [9.2, 1.95, 0.06, 0.08, 0.4]]:
		_papel(s[0], s[1], s[2], s[3], WHITE, s[4], -0.12)

# ---------------- the first floor: the two bays of shutters, the balcony and its terrace, the flagpole ----------------
func _alto() -> void:
	var sb := Rect2(SB0, GF + 0.12, SB1 - SB0, 2.5)
	var ter := Rect2(TER0, GF + 0.02, TER1 - TER0, 2.45)
	var nb := Rect2(NB0, GF + 0.12, NB1 - NB0, 2.8)
	masonry(0.0, _ln, GF, TOP - 0.02, [sb, ter, nb], [], "losa", "losa")
	box(0.3, GF - 0.03, 0.0, BAL0 - 0.3, 0.1, 0.05, CORN)                           # the band at the first floor
	box(BAL1, GF - 0.03, 0.0, _ln - BAL1, 0.1, 0.05, CORN)
	_juntas(1.75, 2.85, GF + 0.1, TOP - 0.1)
	_juntas(6.35, 7.95, GF + 0.1, TOP - 0.1)
	# --- the south bay: a grey shutter down, a strip of window over it, a hood of stone ---
	var sw := sb.size.x - 0.024
	_persiana(Rect2(sb.position.x + 0.012, sb.position.y, sw, 1.72), -0.2, SHUT_G, SHUT_GD)
	box(sb.position.x + 0.012, sb.position.y + 1.72, -0.28, sw, 0.06, 0.12, SHUT_GD)
	box(sb.position.x + 0.012, sb.position.y + 1.78, -0.3, sw, sb.size.y - 1.78 - 0.012, 0.02, PANE)
	box(0.3, 6.0, 0.0, 1.4, 0.5, 0.3, "losa")
	# --- the north bay: a white shutter below, a window with its blind, another shutter above ---
	var nw2 := nb.size.x - 0.024
	_persiana(Rect2(nb.position.x + 0.012, nb.position.y, nw2, 1.25), -0.14, SHUT_W, SHUT_WD)
	box(nb.position.x + 0.012, nb.position.y + 1.25, -0.3, nw2, 0.06, 0.2, WHITE)
	box(nb.position.x + 0.012, nb.position.y + 1.31, -0.3, nw2, 0.9, 0.02, BLIND)
	box(nb.position.x + 0.012, nb.position.y + 2.21, -0.3, nw2, 0.06, 0.2, WHITE)
	_persiana(Rect2(nb.position.x + 0.012, nb.position.y + 2.27, nw2, nb.size.y - 2.27 - 0.012), -0.14, SHUT_W, SHUT_WD)
	# --- the terrace set into the front: its sides, floor and ceiling, a glazed door and a shuttered window at the back ---
	var tw := TER1 - TER0
	box(TER0 - 0.1, ter.position.y, -TER_DEEP, 0.1, ter.size.y, TER_DEEP - DEEP, "losa")
	box(TER1, ter.position.y, -TER_DEEP, 0.1, ter.size.y, TER_DEEP - DEEP, "losa")
	box(TER0, ter.end.y, -TER_DEEP, tw, 0.1, TER_DEEP - DEEP, "losa")
	box(TER0, ter.position.y - 0.12, -TER_DEEP, tw, 0.12, TER_DEEP - DEEP, CORN)
	box(TER0, ter.position.y, -TER_DEEP - 0.05, tw, ter.size.y, 0.05, "losa")
	var dx := TER0 + 0.5
	box(dx, ter.position.y, -TER_DEEP, 1.5, 2.1, 0.02, DARK)
	for q in [[dx, 0.0, 0.06, 2.1], [dx + 1.44, 0.0, 0.06, 2.1], [dx + 0.06, 2.04, 1.38, 0.06], [dx + 0.72, 0.0, 0.06, 2.04]]:
		box(q[0], ter.position.y + q[1], -TER_DEEP + 0.02, q[2], q[3], 0.03, WHITE)
	_persiana(Rect2(TER0 + 2.3, ter.position.y + 0.95, 0.8, 1.15), -TER_DEEP, SHUT_W, SHUT_WD)
	box(TER0 - 0.05, 5.87, 0.0, 1.9, 0.5, 0.3, "losa")                               # the hood over its south half
	_balcon()
	# --- the flagpole, bare ---
	drum(Vector3(POLE, GF + 0.2, 0.22), 0.022, 0.022, 3.0, 0xe8e8e4, 8)
	for y: float in [GF + 0.3, GF + 2.3]:
		box(POLE - 0.02, y, 0.0, 0.04, 0.04, 0.2, 0x8a8a84)

## The balcony: a thick slab, panes of green glass between posts of black iron, a cage of bars over it
func _balcon() -> void:
	var w := BAL1 - BAL0
	var y0 := GF + 0.02
	box(BAL0, GF - 0.25, 0.0, w, 0.27, BAL_OUT, CORN)
	var n := 5
	var gap := (w - 0.06) / n
	for i in range(n + 1):
		var x: float = BAL0 + 0.03 + i * gap
		box(x - 0.02, y0, BAL_OUT - 0.05, 0.04, 2.25, 0.04, IRON)
		box(x - 0.015, y0 + 2.22, 0.0, 0.03, 0.03, BAL_OUT - 0.05, IRON)
		if i < n:
			box(x + 0.05, y0 + 0.1, BAL_OUT - 0.036, gap - 0.1, 0.9, 0.012, GREEN)
	box(BAL0 + 0.01, y0 + 1.06, BAL_OUT - 0.07, w - 0.02, 0.03, 0.08, IRON)
	for x: float in [BAL0, BAL1 - 0.08]:
		box(x, y0 + 1.06, 0.0, 0.08, 0.03, BAL_OUT - 0.07, IRON)
		box(x + 0.034, y0 + 0.1, 0.06, 0.012, 0.9, BAL_OUT - 0.14, GREEN)
	for z: float in [0.15, 0.4, 0.62, BAL_OUT - 0.05]:
		box(BAL0 + 0.01, y0 + 2.25, z, w - 0.02, 0.025, 0.04 if z > 0.8 else 0.03, IRON)
	balconies += 1

## the joints of the slabs on a plain stretch of the wall above: rows, and uprights between them
func _juntas(x0: float, x1: float, y0: float, y1: float) -> void:
	var rows: Array = [y0]
	var y := y0 + 0.62
	while y < y1 - 0.2:
		box(x0, y - 0.004, 0.0, x1 - x0, 0.008, 0.012, 0xb4b1a6)
		rows.append(y)
		y += 0.62
	rows.append(y1)
	for j in range(rows.size() - 1):
		var x := x0 + (0.8 if j % 2 == 0 else 0.4)
		while x < x1 - 0.1:
			box(x - 0.004, float(rows[j]) + 0.004, 0.0, 0.008, float(rows[j + 1]) - float(rows[j]) - 0.008, 0.012, 0xb4b1a6)
			x += 0.8

## a roller shutter down over r, its back at z: the sheet and its slats
func _persiana(r: Rect2, z: float, hex: int, slat: int) -> void:
	box(r.position.x, r.position.y, z, r.size.x, r.size.y, 0.02, hex)
	var y := r.position.y + 0.06
	while y < r.end.y - 0.03:
		box(r.position.x, y, z + 0.02, r.size.x, 0.014, 0.012, slat)
		y += 0.09

# ---------------- its side on the Paseo: grey render, four barred windows, four with their blinds down ----------------
func _costado(b: Vector2, c: Vector2) -> void:
	var d := (c - b).normalized()
	var off := Vector2(-d.y, d.x)
	var ln := face(b, c)
	var low: Array = []
	var high: Array = []
	for i in range(4):
		var xm: float = ln * (i + 0.5) / 4.0
		var at: Vector2 = b + d * xm + off * 0.4
		var g: float = ground(at.x, at.y)
		low.append(Rect2(xm - 0.55, g + 1.05, 1.1, 1.2))
		high.append(Rect2(xm - 0.8, GF + 0.95, 1.6, 1.3))
		side_sills.append(1.05)
	masonry(0.0, ln, -1.5, TOP - 0.02, low + high, [], "costado", "costado")
	for r: Rect2 in low:
		window(r, 0xe8e6e0, 0x22304a, 1)
		grille(r)
		box(r.position.x - 0.04, r.position.y - 0.06, 0.0, r.size.x + 0.08, 0.06, 0.06, CORN)
		side_windows += 1
	for r: Rect2 in high:
		_persiana(Rect2(r.position.x + 0.012, r.position.y, r.size.x - 0.024, r.size.y - 0.012), -0.2, BLIND, SHUT_WD)
		box(r.position.x - 0.04, r.position.y - 0.06, 0.0, r.size.x + 0.08, 0.06, 0.06, CORN)
		side_windows += 1
	home()

# ---------------- the flat roof, a coping along the front ----------------
func _tejado(ring: Array) -> void:
	pieces += 1
	var poly := PackedVector2Array(ring)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), 0x8f8a80, Vector3.UP)
	box(0.0, TOP - 0.02, -0.25, _ln + 0.02, 0.1, 0.33, CORN)
