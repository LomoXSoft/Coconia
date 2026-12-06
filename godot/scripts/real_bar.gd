extends "res://scripts/obra.gd"
## The bar of the pedestrian Calle Real, west side, north of the sweet shop's house: the sixth piece of the street (the
## user, 30 November 2026: "1. real_3"). The house real_3 of the map (casas.gd's description of it is left alone,
## casas_calles.gd marks it "obra").
##
## As Street View has it in March 2013, the last time a camera went in. Two floors of cream render. Below, from the
## south: a front of varnished wood in three bays (a window, the door of two leaves, a window) over a low wall of brown
## tiles, a wine-red board with the name in cream script over it between two wall lanterns; a strip of wall with a small
## ceramic plaque and an air conditioner over it; a big window in a wooden frame, its glass etched with the name; and at
## the north end the flats' door, a white iron grille in a surround of grey stone. Above, two balconies of wrought iron
## with a band of rings, their white blinds down; eaves on wooden brackets, tiles over them.
## The bar's name is the user's, "La Bondiguilla" (the real one is other people's). No brands (the plaque
## and the alarm's stickers are plain), no house number, no telephone.
##
## Only a front: nobody goes in. It keeps its hours (shut on Mondays, the user's word): out of them a shutter is down
## over its door and its glass and lanterns are dark. In Modo Golismeo it is always open. No real lights.
##
## The floor (y = 0) is the street's at the bar's door; the street rises to the north, so the flats' door starts at
## its own ground and the wall goes down under all of it.

const HOUSE := "real_3"
const NAME := "La Bondiguilla"            # (the user's, 30 Nov 2026: "en vez de El Jaraíz mejor La Bondiguilla")
const SCRIPT := "res://assets/fuentes/KaushanScript-Regular.ttf"
const PA := Vector2(-90.04, 76.47)        # the front's south end, where the sweet shop's house ends...
const PB := Vector2(-89.8, 67.16)         # ...and its north end, where the next house (real_5) begins
const GF := 3.3                           # the first floor's foot
const TOP := 6.7                          # the eaves
const WF0 := 0.35                         # the wooden front of three bays, along the front from the south end...
const WF1 := 4.55
const EW0 := 5.6                          # ...the window of etched glass...
const EW1 := 7.6
const FD0 := 8.05                         # ...and the flats' door
const FD1 := 8.95
const HEAD := 2.55                        # the wooden front's head
const BALS := [2.45, 6.6]                 # the middle of each balcony, along the front
const BAL_OUT := 0.55                     # how far they come out
const BAL_W := 1.9
const BAR_HOURS := {1: [[9.0, 16.0], [19.0, 24.0]], 2: [[9.0, 16.0], [19.0, 24.0]], 3: [[9.0, 16.0], [19.0, 24.0]], 4: [[9.0, 16.0], [19.0, 24.0]], 5: [[9.0, 16.0], [19.0, 24.0]], 6: [[9.0, 16.0], [19.0, 24.0]]}
const VARNISH := 0x8f5a24                 # the varnished wood
const VARNISH_D := 0x6a3f16
const BRACKET := 0x5a3a22                 # the eaves' wood
const WINE := 0x6e1f24                    # the board
const LETTER := 0xf0e2bf                  # its script
const TILE := 0x6b4630                    # the low wall of brown tiles
const WHITE := 0xeeece6
const GREY := 0xa4a39d                    # the stone round the flats' door
const BLIND := 0xe6e3da
const BLIND_D := 0xc9c6bc
const FROST := 0x9fb3ad                   # etched glass, dark
const DARK := 0x1c2228
const STEP := 0x9a988f
const SHUTTER := 0x8c8e90
const BRASS := 0xb89a4a

var door_bar: Vector2                     # before the bar's door, on the map
var door_pisos: Vector2                   # before the flats' door
var balconies := 0
var sills: Array = []                     # how high over the ground each window's sill is (the self-test)
var feet: Array = []                      # how far each of the two doors' foot is from the ground before it (the self-test)
var fits := false                         # the map's outline still has both ends of the front (the self-test)
var bar_open := true
var _foot: Array = []                     # how high each door's foot is, over the floor
var _ln := 0.0
var _lit: Node3D                          # open: its glass and its lanterns lit
var _shut: Node3D                         # shut: dark glass and lanterns, the shutter over its door

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"pared":            # the cream render
			m = Tex.mat("painted_plaster_wall", Color(0.93, 0.87, 0.72))
		"medianera":        # the walls on the neighbours' side and on the yard
			m = Tex.mat("painted_plaster_wall", Color(0.82, 0.79, 0.73))
		"luz":              # etched glass with the bar's light behind it
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(0.86, 0.9, 0.86)
			lm.emission_enabled = true
			lm.emission = Color(1.0, 0.92, 0.74)
			lm.emission_energy_multiplier = 0.4
			m = lm
		"farol":            # a lantern's glass, lit
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(1.0, 0.9, 0.62)
			fm.emission_enabled = true
			fm.emission = Color(1.0, 0.82, 0.5)
			fm.emission_energy_multiplier = 1.2
			m = fm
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
	level = MapData.height(PA + u * ((WF0 + WF1) / 2.0) + out * 0.45) + 0.02      # the floor: the street's at the bar's door
	transform.origin.y = level
	W.add_child(self)
	var ring: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var ends := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		if p.distance_to(PA) < 0.05 or p.distance_to(PB) < 0.05:
			ends += 1
		ring.append(_here(p))
	fits = ends == 2
	var skip: Array = []                                 # the walls that are not the front: plain, to the roof
	for i in range(ring.size()):
		if _corner(ring[i]) and _corner(ring[(i + 1) % ring.size()]):
			skip.append(i)
	ring_walls(ring, -1.5, TOP - 0.02, "medianera", skip)
	home()
	_bajo()
	_alto()
	_tejado(ring)
	_commit()
	_lit = _node("Abierto")
	_cristales(true)
	_commit_to(_lit)
	_shut = _node("Cerrado")
	_cristales(false)
	var bay := (WF1 - WF0) / 3.0
	_persiana(Rect2(WF0 + bay + 0.05, float(_foot[0]) + 0.03, bay - 0.1, 2.1 - float(_foot[0]) - 0.03), -0.06)
	_commit_to(_shut)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(ring)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	door_bar = spot((WF0 + WF1) / 2.0, 0.9)
	door_pisos = spot((FD0 + FD1) / 2.0, 0.9)
	set_open(open_at(1, 12.0))

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

## whether a spot of the frame is one of the front's two ends
func _corner(p: Vector2) -> bool:
	return p.distance_to(Vector2.ZERO) < 0.35 or p.distance_to(Vector2(_ln, 0.0)) < 0.35

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## how high the street is under a spot of the front (x along it, z out of it), over the floor
func _under(x: float, z: float) -> float:
	return ground(x, z)

# ---------------- the ground floor: the bar and the flats' door ----------------
func _bajo() -> void:
	var bay := (WF1 - WF0) / 3.0
	var f1: float = _under((WF0 + WF1) / 2.0, 0.4) + 0.02
	var f2: float = _under((FD0 + FD1) / 2.0, 0.4) + 0.02
	_foot = [f1, f2]
	feet = [f1 - _under((WF0 + WF1) / 2.0, 0.4), f2 - _under((FD0 + FD1) / 2.0, 0.4)]
	var wf := Rect2(WF0, f1, WF1 - WF0, HEAD - f1)
	var ew := Rect2(EW0, 0.9, EW1 - EW0, 1.85)
	var fd := Rect2(FD0, f2, FD1 - FD0, 2.2)
	masonry(0.0, _ln, -1.5, GF - 0.14, [wf, ew, fd], [], "pared", "pared")
	for x: float in [WF0 + bay / 2.0, WF1 - bay / 2.0, (EW0 + EW1) / 2.0]:
		sills.append((0.55 if x < WF1 else 0.9) - _under(x, 0.4))
	# --- the wooden front: four posts, a rail over the door's height, its head; the low wall of tiles under the windows ---
	for k in range(4):
		var px: float = clampf(WF0 + k * bay - 0.045, WF0 + 0.012, WF1 - 0.102)
		box(px, -1.5, -0.14, 0.09, 1.5 + HEAD - 0.012, 0.1, VARNISH)
	box(WF0 + 0.024, 2.1, -0.13, WF1 - WF0 - 0.048, 0.07, 0.08, VARNISH_D)
	box(WF0 + 0.024, HEAD - 0.094, -0.13, WF1 - WF0 - 0.048, 0.07, 0.08, VARNISH_D)
	for k in [0, 2]:
		var x0: float = WF0 + k * bay + 0.045
		box(x0, -1.5, -0.1, bay - 0.09, 2.05, 0.088, TILE)
		box(x0, 0.55, -0.15, bay - 0.09, 0.06, 0.17, VARNISH_D)
		for j in range(1, 4):                   # the tiles' joints
			box(x0 + (bay - 0.09) * j / 4.0 - 0.006, f1, -0.012, 0.012, 0.55 - f1, 0.012, 0x4a2f20)
	# the door: two leaves of wood, a kick board and a glazed light each, brass handles
	var dx: float = WF0 + bay + 0.045
	var dw: float = (bay - 0.09) / 2.0
	for k in range(2):
		var lx: float = dx + k * dw
		for q in [[lx, f1, 0.08, 2.1 - f1], [lx + dw - 0.08, f1, 0.08, 2.1 - f1], [lx + 0.08, f1, dw - 0.16, 0.4], [lx + 0.08, 2.02, dw - 0.16, 0.08]]:
			box(q[0], q[1], -0.16, q[2], q[3], 0.05, VARNISH)
		box(dx + dw - 0.05 + k * 0.07, f1 + 1.0, -0.11, 0.03, 0.26, 0.04, BRASS)
	box(dx - 0.05, -1.5, 0.0, 2.0 * dw + 0.1, 1.5 + f1, 0.1, STEP)
	# the board over it, its two lanterns
	box(0.5, 2.68, 0.012, 3.9, 0.42, 0.038, WINE)
	box(0.48, 2.66, 0.0, 3.94, 0.46, 0.03, VARNISH_D)
	_letrero(NAME, Vector3(2.45, 2.89, 0.065), LETTER, 0.0052)
	for x: float in [0.24, 4.55]:
		box(x - 0.015, 2.98, 0.0, 0.03, 0.03, 0.2, IRON)
		box(x - 0.07, 2.92, 0.11, 0.14, 0.04, 0.14, IRON)
		box(x - 0.06, 2.66, 0.12, 0.12, 0.03, 0.12, IRON)
	# --- the strip of wall: a plain ceramic plaque, the air conditioner, an alarm's sticker ---
	box(4.9, 1.45, 0.0, 0.36, 0.36, 0.02, 0xe8e4da)
	box(4.96, 1.51, 0.02, 0.24, 0.24, 0.012, 0x5a6b7a)
	box(4.68, 2.7, 0.0, 0.8, 0.52, 0.3, 0xe6e6e2)
	box(4.74, 2.76, 0.3, 0.44, 0.4, 0.014, 0xa8aaa6)
	for k in range(6):
		box(4.76, 2.8 + k * 0.06, 0.314, 0.4, 0.012, 0.012, 0x6f7276)
	for x: float in [5.62, 7.72]:
		box(x, 2.78, 0.0, 0.16, 0.2, 0.012, WHITE)
		box(x, 2.92, 0.012, 0.16, 0.06, 0.012, 0xc0392b)
	box(0.0, 3.14, 0.012, _ln, 0.025, 0.02, 0x2a2a2a)                                # the wires along the front
	# --- the window of etched glass: a wooden frame, a rail under its top light ---
	for q in [[ew.position.x + 0.012, ew.position.y + 0.012, 0.09, ew.size.y - 0.024], [ew.end.x - 0.102, ew.position.y + 0.012, 0.09, ew.size.y - 0.024], [ew.position.x + 0.102, ew.end.y - 0.102, ew.size.x - 0.204, 0.09], [ew.position.x + 0.102, ew.position.y + 0.012, ew.size.x - 0.204, 0.09], [ew.position.x + 0.102, ew.position.y + 1.4, ew.size.x - 0.204, 0.07]]:
		box(q[0], q[1], -0.14, q[2], q[3], 0.1, VARNISH)
	box(ew.position.x - 0.04, ew.position.y - 0.072, -0.14, ew.size.x + 0.08, 0.06, 0.17, VARNISH_D)
	_letrero(NAME, Vector3((EW0 + EW1) / 2.0, ew.position.y + 0.75, -0.186), 0x4f5f5c, 0.0038)
	# --- the flats' door: dark glass behind a white iron grille, grey stone round it ---
	box(fd.position.x + 0.012, fd.position.y, -0.3, fd.size.x - 0.024, fd.size.y - 0.012, 0.02, DARK)
	for q in [[fd.position.x + 0.012, fd.position.y, 0.05, fd.size.y - 0.012], [fd.end.x - 0.062, fd.position.y, 0.05, fd.size.y - 0.012], [fd.position.x + 0.062, fd.end.y - 0.062, fd.size.x - 0.124, 0.05], [fd.position.x + 0.062, fd.position.y, fd.size.x - 0.124, 0.1], [fd.position.x + 0.062, fd.position.y + 0.75, fd.size.x - 0.124, 0.03], [fd.position.x + 0.062, fd.position.y + 1.75, fd.size.x - 0.124, 0.03]]:
		box(q[0], q[1], -0.25, q[2], q[3], 0.04, WHITE)
	for k in range(1, 6):
		var gx: float = fd.position.x + 0.062 + (fd.size.x - 0.124) * k / 6.0
		box(gx - 0.01, fd.position.y + 0.1, -0.24, 0.02, fd.size.y - 0.17, 0.02, WHITE)
		if k % 2 == 1:
			_aro(Vector3(gx, fd.position.y + 1.25, -0.222), 0.06, WHITE)
	box(fd.end.x - 0.14, fd.position.y + 1.0, -0.21, 0.03, 0.12, 0.04, BRASS)
	stone_frame(fd, 0.13, 0.035, GREY)
	box(fd.position.x + 0.012, -1.5, 0.012, fd.size.x - 0.024, 1.5 + f2 - 0.012, 0.11, STEP)
	box(fd.position.x - 0.36, 1.25, 0.0, 0.12, 0.2, 0.02, 0xb9bbbd)                 # the bells' plate

## The glass of the bar and its lanterns: lit when it is open, dark when it is shut
func _cristales(lit: bool) -> void:
	var bay := (WF1 - WF0) / 3.0
	var f1: float = _foot[0]
	var pane = "luz" if lit else FROST
	for k in [0, 2]:
		box(WF0 + k * bay + 0.045, 0.61, -0.2, bay - 0.09, 1.49, 0.02, pane)
	for k in range(3):
		box(WF0 + k * bay + 0.045, 2.17, -0.2, bay - 0.09, HEAD - 0.082 - 2.17, 0.02, pane)
	var dx: float = WF0 + bay + 0.045
	var dw: float = (bay - 0.09) / 2.0
	for k in range(2):
		box(dx + k * dw + 0.08, f1 + 0.4, -0.15, dw - 0.16, 1.62 - f1, 0.02, pane)
	box(EW0 + 0.102, 0.9 + 0.102, -0.22, EW1 - EW0 - 0.204, 1.85 - 0.204, 0.02, pane)
	for x: float in [0.24, 4.55]:
		box(x - 0.05, 2.69, 0.13, 0.1, 0.23, 0.1, "farol" if lit else 0x8a8570)

## the name in a sign-writer's script
func _letrero(s: String, at: Vector3, hex: int, pixel: float) -> void:
	var l: Label3D = _text(s, at, 64, hex, pixel)
	var ft = load(SCRIPT) if ResourceLoader.exists(SCRIPT) else null
	if ft is Font:
		l.font = ft

## a ring of iron standing in the plane of the front
func _aro(mid: Vector3, r: float, key = IRON) -> void:
	for k in range(8):
		var a0 := TAU * k / 8.0
		var a1 := TAU * (k + 1) / 8.0
		bar(mid + Vector3(cos(a0), sin(a0), 0.0) * r, mid + Vector3(cos(a1), sin(a1), 0.0) * r, 0.014, 0.014, key)

# ---------------- the first floor: two balconies of iron, the eaves ----------------
func _alto() -> void:
	var holes: Array = []
	for xm: float in BALS:
		holes.append(Rect2(xm - 0.55, GF + 0.12, 1.1, 2.2))
	masonry(0.0, _ln, GF - 0.14, TOP - 0.02, holes, [], "pared", "pared")
	for h: Rect2 in holes:
		var xm: float = h.get_center().x
		box(xm - BAL_W / 2.0, GF, 0.0, BAL_W, 0.1, BAL_OUT, 0xcfc8b8)
		box(xm - BAL_W / 2.0 + 0.1, GF - 0.08, 0.0, BAL_W - 0.2, 0.08, BAL_OUT - 0.12, 0xb9b2a2)
		box(h.position.x + 0.012, h.position.y + 0.012, -0.2, h.size.x - 0.024, h.size.y - 0.024, 0.02, BLIND)       # its blind, down
		var y := h.position.y + 0.06
		while y < h.end.y - 0.04:
			box(h.position.x + 0.012, y, -0.18, h.size.x - 0.024, 0.012, 0.012, BLIND_D)
			y += 0.075
		_baranda(xm)
		balconies += 1
	# the eaves: wooden brackets, a board over them, the tiles
	var n := int(round(_ln / 0.62))
	for i in range(n):
		box(_ln * (i + 0.5) / n - 0.04, TOP - 0.24, 0.0, 0.08, 0.14, 0.46, BRACKET)
	box(0.0, TOP - 0.1, 0.0, _ln, 0.04, 0.52, 0x7a5a3c)

## a balcony's rail of wrought iron: four rails, upright bars, a band of rings below and a smaller one above
func _baranda(xm: float) -> void:
	var x0 := xm - BAL_W / 2.0 + 0.03
	var x1 := xm + BAL_W / 2.0 - 0.03
	var y0 := GF + 0.1
	var zf := BAL_OUT - 0.03
	for y: float in [y0 + 0.06, y0 + 0.26, y0 + 0.86, y0 + 1.0]:
		box(x0, y, zf - 0.01, x1 - x0, 0.02, 0.02, IRON)
		for x: float in [x0, x1]:
			box(x - 0.01, y, 0.0, 0.02, 0.02, zf, IRON)
	var n := int(round((x1 - x0) / 0.11))
	for i in range(n + 1):
		box(x0 + (x1 - x0) * i / n - 0.008, y0 + 0.28, zf - 0.008, 0.016, 0.58, 0.016, IRON)
	for x: float in [x0, x1]:
		for k in range(1, 5):
			box(x - 0.008, y0 + 0.28, zf * k / 5.0 - 0.008, 0.016, 0.58, 0.016, IRON)
	var m := int((x1 - x0) / 0.2)
	for i in range(m):
		var rx: float = x0 + (x1 - x0) * (i + 0.5) / m
		_aro(Vector3(rx, y0 + 0.17, zf), 0.08)
		_aro(Vector3(rx, y0 + 0.94, zf), 0.055)

# ---------------- the roof: tiles down to the street, flat behind ----------------
func _tejado(ring: Array) -> void:
	pieces += 1
	var poly := PackedVector2Array(ring)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), 0x8f8a80, Vector3.UP)
	var back := -3.2
	var ridge := TOP + 1.05
	roof([Vector3(0.0, TOP - 0.04, 0.56), Vector3(_ln, TOP - 0.04, 0.56), Vector3(_ln, ridge, back), Vector3(0.0, ridge, back)])
	box(0.0, TOP - 0.02, back - 0.05, _ln, ridge - TOP + 0.02, 0.05, "medianera")
	for x: float in [0.0, _ln]:                       # its two ends (seen from either side)
		var a3 := Vector3(x, TOP - 0.02, 0.0)
		var b3 := Vector3(x, ridge, back)
		var c3 := Vector3(x, TOP - 0.02, back)
		tri(a3, b3, c3, "medianera", Vector3(-1.0 if x < 1.0 else 1.0, 0, 0))
		tri(a3, c3, b3, "medianera", Vector3(-1.0 if x < 1.0 else 1.0, 0, 0))

## a roller shutter down over r of the front, its face at z
func _persiana(r: Rect2, z: float) -> void:
	box(r.position.x, r.position.y, z - 0.02, r.size.x, r.size.y, 0.02, SHUTTER)
	var y := r.position.y + 0.06
	while y < r.end.y - 0.03:
		box(r.position.x, y, z, r.size.x, 0.014, 0.012, 0x74767a)
		y += 0.09

# ---------------- its hours ----------------
## The bar's hours (mine, with the user's rest day: "Con un día de descanso (lunes)"): Tuesday to Sunday 9-16 and 19-24, shut on Mondays. Always open in Modo Golismeo.
func open_at(day: int, hour: float) -> bool:
	if golismeo():
		return true
	for span in BAR_HOURS.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

## open or shut: its glass and lanterns lit, or dark with the shutter down over its door
func set_open(on: bool) -> void:
	bar_open = on
	if _lit != null:
		_lit.visible = on
	if _shut != null:
		_shut.visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var o: bool = open_at(int(game.weekday), float(game.clock))
		if o != bar_open:
			set_open(o)
