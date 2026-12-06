extends "res://scripts/obra.gd"
## House 18 of the Calle del Teniente Infante, south side, between the long olive house (tinf_c20) and the walled plot
## of the mural (tinf_mural.gd): house tinf_c18 of the map (the user, 5 December 2026: «A mano»). A plain two-storey
## house of cream render, 6.2 m of front:
##   - below: the door hidden behind a striped curtain (maroon, white and grey), a mailbox beside it, and the wide
##     window of what was a shop, aluminium in three panes with a strip of lights over them and the grey-green blinds
##     drawn behind; a foot of brown tiles under it all; a pier of grey render up the west corner;
##   - above: one balcony on a worn grey slab with a wrought-iron rail curled along its head, its door behind a slatted
##     blind rolled down, in a shallow frame;
##   - a black cable along the front with the electricity boxes by the corner, and the town's LED lamp on an arm up by
##     the eaves (only its panel glows at night: no light of its own);
##   - a roof of tiles falling to the street, with the curved tile-ends in a row along the eaves, hipped at both ends
##     (the town's rule: no sloped side gables unless the user asks; the real one shows a gable of bare brick to the
##     plot);
##   - the side the plot sees: the grey pier round the corner, then bare brick; the back wing's walls in grey render.
## The door is the house's: shut to walkers. No house number, no plaques.
##
## Sources: Street View, November 2024 («18 C. Cervantes», from the car in front of it) and a photosphere of January
## 2020 from the avenue's corner (the whole front at once). Measured on the photos' proportions (the cameras' places
## were not good enough for bearings).
##
## Frame: the town's own (x east, z south), lifted to the level of the front's ground: points of the map are points here.
## Along the front (face(PA, PB)) x runs from the east end westwards and +z comes out to the street.

const HOUSE := "tinf_c18"
const PA := Vector2(34.44, 86.69)         # the front's east end (by tinf_c20)...
const PB := Vector2(28.36, 87.95)         # ...and its west end (the plot's corner)
const SIDE_C := Vector2(29.9, 96.33)      # the west side's back end
const BACK_M := Vector2(31.87, 95.92)     # the main block's back, where the back wing starts...
const BACK_D := Vector2(35.3, 95.75)      # ...and at the party wall with tinf_c20
const DOOR := [0.35, 1.3]                 # the door, from the east end
const DOOR_H := 2.3
const SHOP := Rect2(1.75, 0.8, 3.95, 1.95)   # the old shop's window (x from the east end, y over the level)
const TRANSOM := 2.32                     # the strip of lights over its panes
const PIER := 0.5                         # the grey pier up the west corner
const PLINTH := 0.8                       # the brown tiles' top under the window...
const PLINTH_DOOR := 1.05                 # ...and by the door
const UP := 3.4                           # the balcony's floor (its slab's top)
const BAL_C := 2.55                       # the balcony's middle, from the east end
const BAL_DOOR := Vector2(1.0, 2.05)      # its door's hole
const BAL_W := 1.6                        # its slab's width...
const BAL_OUT := 0.45                     # ...and how far it comes out
const CABLE := 3.05
const EAVE := 6.15                        # the walls' tops, the eaves
const RISE := 1.0                         # the ridge over the eaves
const RIDGE_Z := -3.2                     # how far back the ridge runs
const HIP_IN := 1.3                       # how far in from each end the ridge stops (the hips)
const OVER := 0.3                         # the roof's overhang (the front and the plot's side)
const LAMP_X := 5.35                      # the LED lamp's bracket, from the east end
const LAMP_Y := 5.5

const CREMA := 0xe9dcc0
const GRIS := 0x8f8e8a
const TEJA := 0xa8623f
const ALU := 0xc4c8cc
const HIERRO := 0x18181a
const LOSA := 0xa8a49c
const MADERA := 0x4a3020
const GLASS := 0x55605a

var fits := false
var openings := 0
var balconies := 0
var tile_ends := 0
var door_x := 0.0                         # the door's middle, along the front
var door_foot := 0.0                      # its sill over the level (the self-test: on the pavement's top)
var lamp_lit := false
var _lit: Node3D                          # the lamp's panel, glowing at night
var _lid: Array = []

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"crema":            # the cream render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.88, 0.76)), 0.1)
		"gris":             # the grey render of the corner pier and the back wing
			m = Tex.mat("painted_plaster_wall", Color(0.62, 0.62, 0.6))
		"medianera":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.9, 0.87, 0.8)), 0.06)
		"plaqueta":         # the brown tiles of the foot
			var pk: String = Tex.pick("brick_orange")
			if pk != "":
				m = Tex.mat(pk, Color(0.62, 0.42, 0.32))
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.6)
				bm.albedo_color = Color(0.55, 0.36, 0.26)
				m = bm
		"ladrillo":         # the bare brick of the side to the plot
			var pk2: String = Tex.pick("brick_orange")
			if pk2 != "":
				m = Tex.mat(pk2, Color(0.86, 0.56, 0.46))
			else:
				var lm2: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				lm2.albedo_color = Color(0.72, 0.38, 0.28)
				m = lm2
		"luz":              # the lamp's panel at night
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(1.0, 0.97, 0.9)
			lm.emission_enabled = true
			lm.emission = Color(1.0, 0.95, 0.85)
			lm.emission_energy_multiplier = 3.0
			m = lm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		_lid.append(Vector2(float(raw[i]), float(raw[i + 1])))
	var ia := -1
	var ib := -1
	for i in range(_lid.size()):
		if (_lid[i] as Vector2).distance_to(PA) < 0.05:
			ia = i
		if (_lid[i] as Vector2).distance_to(PB) < 0.05:
			ib = i
	var found := 0
	for q: Vector2 in [SIDE_C, BACK_M, BACK_D]:
		for p: Vector2 in _lid:
			if p.distance_to(q) < 0.05:
				found += 1
				break
	fits = ia >= 0 and ib >= 0 and ia == (ib + 1) % _lid.size() and found == 3
	if not fits:
		push_warning("tinf_c18.gd: the map's ring of %s is not the expected one" % HOUSE)
		return
	var lows := 99.0
	var highs := -99.0
	for t in range(7):
		var hh := MapData.height(PA.lerp(PB, t / 6.0))
		lows = minf(lows, hh)
		highs = maxf(highs, hh)
	level = (lows + highs) / 2.0 + 0.02
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	_muros()
	var L := face(PA, PB)
	door_x = (float(DOOR[0]) + float(DOOR[1])) / 2.0
	_bajo(L)
	_alto()
	_cables(L)
	_farola()
	_tejado(L)
	home()
	_commit()
	_lit = Node3D.new()
	_lit.name = "Farola encendida"
	add_child(_lit)
	face(PA, PB)
	box(LAMP_X - 0.11, LAMP_Y + 0.165, 0.6, 0.22, 0.012, 0.38, "luz")
	home()
	_commit_merged(_lit)
	set_lit(false)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(_lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, EAVE)

## the ground at a point of the map, over the level
func _g(p: Vector2) -> float:
	return MapData.height(p) - level

## where people stand before the front, x along it (on the plot's new pavement, 0.4 m out), over the level
func _pie(x: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, 0.4)
	return MapData.foot(Vector2(p.x, p.z)) - level

## a point of the map in the current frame (x along, z out)
func _loc(p: Vector2) -> Vector3:
	return _xf.affine_inverse() * Vector3(p.x, 0.0, p.y)

# ---------------- the walls round the back ----------------
## the plot's side: the grey pier round the corner, then bare brick; the back wing's sides to the plot in grey render;
## the party walls in plain render (they hide behind the neighbours)
func _muros() -> void:
	var ic := -1
	for i in range(_lid.size()):
		if (_lid[i] as Vector2).distance_to(SIDE_C) < 0.05:
			ic = i
	var to_plot: Array = []           # the back wing's two sides the plot sees
	var front := -1
	var side := -1
	for i in range(_lid.size()):
		var p: Vector2 = _lid[i]
		var q: Vector2 = _lid[(i + 1) % _lid.size()]
		if p.distance_to(PB) < 0.05 and q.distance_to(PA) < 0.05:
			front = i
		elif p.distance_to(SIDE_C) < 0.05 and q.distance_to(PB) < 0.05:
			side = i
		elif (p.distance_to(BACK_M) < 0.05 and q.distance_to(SIDE_C) < 0.05) or q.distance_to(BACK_M) < 0.05:
			to_plot.append(i)
	var rest: Array = []
	for i in range(_lid.size()):
		if i != front and i != side and not (i in to_plot):
			rest.append(i)
	var skip_grey: Array = []
	for i in range(_lid.size()):
		if not (i in to_plot):
			skip_grey.append(i)
	ring_walls(_lid, -1.5, EAVE, "gris", skip_grey)
	ring_walls(_lid, -1.5, EAVE, "medianera", [front, side] + to_plot)
	# the side to the plot, on the ring's own line (the mural's wall butts into it at the corner)
	var Ls := face(PB, SIDE_C)                      # (+z out to the plot)
	masonry(0.0, Ls, -1.5, EAVE, [], [Rect2(0.0, -1.5, PIER, EAVE + 1.5)], "ladrillo", "gris")
	home()
	if ic < 0:
		fits = false

# ---------------- the house, below ----------------
## the door behind its striped curtain, the mailbox, the shop's wide window, the foot of brown tiles, the grey pier
func _bajo(L: float) -> void:
	door_foot = _pie(door_x) + 0.005
	var dr := Rect2(float(DOOR[0]), door_foot, float(DOOR[1]) - float(DOOR[0]), DOOR_H)
	var bal := Rect2(BAL_C - BAL_DOOR.x / 2.0, UP, BAL_DOOR.x, BAL_DOOR.y)
	masonry(0.0, L, -1.5, EAVE, [dr, SHOP, bal], [Rect2(L - PIER, -1.5, PIER, EAVE + 1.5)], "crema", "gris")
	# the foot: brown tiles by the door and under the window, grey under the pier
	box(0.0, -1.0, 0.0, dr.position.x, 1.0 + PLINTH_DOOR, 0.025, "plaqueta")
	box(dr.end.x, -1.0, 0.0, SHOP.position.x - dr.end.x, 1.0 + PLINTH_DOOR, 0.025, "plaqueta")
	box(SHOP.position.x, -1.0, 0.0, SHOP.size.x, 1.0 + PLINTH - 0.06, 0.025, "plaqueta")
	box(SHOP.end.x, -1.0, 0.0, L - PIER - SHOP.end.x, 1.0 + PLINTH_DOOR, 0.025, "plaqueta")
	box(L - PIER, -1.0, 0.0, PIER, 1.0 + PLINTH, 0.03, 0x6e6d6a)
	# the door: a dark frame deep in, the room dark behind, the striped curtain hanging in it
	var z := -DEEP + 0.06
	box(dr.position.x, dr.position.y, z - 0.05, dr.size.x, dr.size.y, 0.02, 0x15110d)
	for q in [[dr.position.x, 0.06], [dr.end.x - 0.06, 0.06]]:
		box(float(q[0]), dr.position.y, z - 0.03, float(q[1]), dr.size.y, 0.06, MADERA)
	box(dr.position.x, dr.end.y - 0.07, z - 0.03, dr.size.x, 0.07, 0.06, MADERA)
	var stripes := [0x7c2626, 0xe6e2d8, 0x8e8e8c, 0xe6e2d8, 0x7c2626, 0xb8b4aa]
	var n := 12
	var sw := (dr.size.x - 0.12) / n
	for k in range(n):
		var sz := z + 0.04 + (0.015 if k % 2 == 0 else 0.0)                       # (its folds)
		box(dr.position.x + 0.06 + k * sw, dr.position.y + 0.04, sz, sw, dr.size.y - 0.13, 0.012, stripes[k % stripes.size()])
	box(dr.position.x + 0.04, dr.end.y - 0.1, z + 0.06, dr.size.x - 0.08, 0.025, 0.025, 0x9a9a98)   # its rail
	box(dr.position.x - 0.02, dr.position.y - 0.02, -0.06, dr.size.x + 0.04, 0.025, 0.1, 0x9a9a96)  # the sill, flush with the pavement
	openings += 1
	# the mailbox
	box(dr.end.x + 0.08, 1.2, 0.025, 0.24, 0.3, 0.06, 0x2e2f31)
	box(dr.end.x + 0.11, 1.42, 0.088, 0.18, 0.025, 0.006, 0x111112)
	# the shop's window: grey-green blinds behind the glass, the aluminium in three panes and a strip of lights over them
	var s := SHOP
	var zw := -0.12
	box(s.position.x, s.position.y, zw - 0.06, s.size.x, s.size.y, 0.02, 0x7d877e)                  # the blinds
	var nb := int(s.size.x / 0.09)
	for k in range(nb):
		box(s.position.x + (k + 0.5) * s.size.x / nb - 0.006, s.position.y + 0.05, zw - 0.04, 0.012, s.size.y - 0.1, 0.008, 0x68716a)
	box(s.position.x, s.position.y, zw - 0.015, s.size.x, s.size.y, 0.01, GLASS)
	for k in range(nb):                                                    # (the blinds' slats showing through the glass)
		box(s.position.x + (k + 0.5) * s.size.x / nb - 0.008, s.position.y + 0.07, zw - 0.003, 0.016, TRANSOM - 0.05 - s.position.y - 0.07, 0.002, 0x7f8a80)
	for q in [[s.position.x, s.position.y, 0.06, s.size.y], [s.end.x - 0.06, s.position.y, 0.06, s.size.y],
			[s.position.x, s.position.y, s.size.x, 0.06], [s.position.x, s.end.y - 0.06, s.size.x, 0.06],
			[s.position.x, TRANSOM - 0.03, s.size.x, 0.05]]:
		box(float(q[0]), float(q[1]), zw - 0.005, float(q[2]), float(q[3]), 0.05, ALU)
	for k in [1, 2]:
		box(s.position.x + s.size.x * k / 3.0 - 0.03, s.position.y, zw - 0.005, 0.06, s.size.y, 0.05, ALU)
	for k in [1, 2, 3, 4, 5]:
		box(s.position.x + s.size.x * k / 6.0 - 0.015, TRANSOM, zw - 0.003, 0.03, s.end.y - TRANSOM, 0.045, ALU)
	box(s.position.x - 0.04, s.position.y - 0.06, -0.12, s.size.x + 0.08, 0.072, 0.16, 0x7a4a30)      # its sill of brown tile (a hair over the hole's floor)
	openings += 1

# ---------------- the house, above ----------------
## the balcony: its door in a shallow frame behind a slatted blind, the worn slab, the rail with its curls
func _alto() -> void:
	var r := Rect2(BAL_C - BAL_DOOR.x / 2.0, UP, BAL_DOOR.x, BAL_DOOR.y)
	window(r, MADERA, GLASS, 3)
	box(r.position.x - 0.14, r.position.y, 0.0, 0.14, r.size.y + 0.14, 0.025, "crema")           # the frame
	box(r.end.x, r.position.y, 0.0, 0.14, r.size.y + 0.14, 0.025, "crema")
	box(r.position.x, r.end.y, 0.0, r.size.x, 0.14, 0.025, "crema")
	var zb := -DEEP + 0.13
	box(r.position.x + 0.03, r.position.y + 0.2, zb, r.size.x - 0.06, r.size.y - 0.24, 0.015, 0xb9ae98)   # the blind
	var y := r.position.y + 0.26
	while y < r.end.y - 0.08:
		box(r.position.x + 0.04, y, zb + 0.015, r.size.x - 0.08, 0.008, 0.006, 0x7d7464)
		y += 0.055
	box(r.position.x + 0.03, r.end.y - 0.08, zb - 0.02, r.size.x - 0.06, 0.06, 0.06, 0x6e6658)      # its roll
	openings += 1
	var b0 := BAL_C - BAL_W / 2.0
	var b1 := BAL_C + BAL_W / 2.0
	box(b0, UP - 0.16, 0.01, BAL_W, 0.16, BAL_OUT - 0.01, LOSA)
	box(b0 + 0.06, UP - 0.22, 0.01, BAL_W - 0.12, 0.06, BAL_OUT - 0.08, 0x969289)
	var zf := BAL_OUT - 0.05
	var top := 1.0
	box(b0 + 0.02, UP + top - 0.035, zf - 0.025, BAL_W - 0.04, 0.035, 0.05, HIERRO)
	box(b0 + 0.02, UP + 0.05, zf - 0.015, BAL_W - 0.04, 0.025, 0.03, HIERRO)
	box(b0 + 0.02, UP + top - 0.25, zf - 0.012, BAL_W - 0.04, 0.02, 0.024, HIERRO)
	var nr := int((BAL_W - 0.04) / 0.11)
	for i in range(nr + 1):
		var x := b0 + 0.02 + (BAL_W - 0.04) * i / nr
		box(x - 0.007, UP + 0.05, zf - 0.007, 0.014, top - 0.08, 0.014, HIERRO)
	for i in range(nr):                                                                # the curls along its head
		var x := b0 + 0.02 + (BAL_W - 0.04) * (i + 0.5) / nr
		_anillo(Vector3(x, UP + top - 0.14, 0.0), 0.05, zf)
	for x: float in [b0 + 0.02, b1 - 0.02]:
		box(x - 0.015, UP + top - 0.035, 0.0, 0.03, 0.035, zf, HIERRO)
		box(x - 0.007, UP + 0.05, 0.0, 0.014, top - 0.08, zf, HIERRO)
	balconies += 1

## a little ring of iron facing out (the curls of the rails), its middle at c, `r` its radius, standing at z
func _anillo(c: Vector3, r: float, z: float) -> void:
	var n := 8
	for i in range(n):
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		bar(Vector3(c.x + r * cos(a0), c.y + r * sin(a0), z), Vector3(c.x + r * cos(a1), c.y + r * sin(a1), z), 0.012, 0.012, HIERRO)

# ---------------- the cables and the lamp ----------------
## the black cable along the front, sagging a little, the electricity boxes by the corner, the lamp's own cable up
func _cables(L: float) -> void:
	var pts: Array = []
	for k in range(7):
		var x := L * k / 6.0
		pts.append(Vector3(x, CABLE - 0.05 * sin(PI * k / 6.0), 0.04))
	for k in range(6):
		bar(pts[k], pts[k + 1], 0.025, 0.025, 0x141414)
	box(L - PIER - 0.5, CABLE + 0.15, 0.03, 0.2, 0.3, 0.1, 0xd4d2c8)          # the electricity boxes
	box(L - PIER - 0.26, CABLE + 0.2, 0.03, 0.16, 0.22, 0.08, 0xc8c6bc)
	bar(Vector3(L - PIER - 0.18, CABLE + 0.42, 0.06), Vector3(LAMP_X, LAMP_Y - 0.12, 0.06), 0.02, 0.02, 0x141414)

## the town's LED lamp on its arm: a plate on the wall, the arm rising out over the pavement, the flat head
func _farola() -> void:
	box(LAMP_X - 0.07, LAMP_Y - 0.15, 0.0, 0.14, 0.3, 0.03, 0x5a5e62)
	bar(Vector3(LAMP_X, LAMP_Y, 0.03), Vector3(LAMP_X, LAMP_Y + 0.3, 0.6), 0.05, 0.05, 0x5a5e62)
	box(LAMP_X - 0.13, LAMP_Y + 0.19, 0.56, 0.26, 0.07, 0.48, 0x3c4044)          # its head
	box(LAMP_X - 0.12, LAMP_Y + 0.182, 0.58, 0.24, 0.012, 0.42, 0x9aa0a4)        # its panel, by day

# ---------------- the roof ----------------
## tiles falling to the street, hipped at both ends, the row of curved tile-ends along the front's eaves; the back
## wing flat behind its walls
func _tejado(L: float) -> void:
	face(PA, PB)
	var c: Vector3 = _loc(SIDE_C)
	var mm: Vector3 = _loc(BACK_M)
	var dd: Vector3 = _loc(BACK_D)
	var top := EAVE + RISE
	var fe := Vector3(0.0, EAVE, OVER)
	var fw := Vector3(L + OVER, EAVE, OVER)
	var re := Vector3(HIP_IN, top, RIDGE_Z)
	var rw := Vector3(L - HIP_IN, top, RIDGE_Z)
	var cw := Vector3(c.x + OVER, EAVE, c.z)
	var mb := Vector3(mm.x, EAVE, mm.z)
	var db := Vector3(dd.x, EAVE, dd.z)
	roof([fe, fw, rw, re])
	roof([fw, cw, rw])
	roof([fe, re, db])
	roof([re, rw, mb])
	roof([rw, cw, mb])
	roof([re, mb, db])
	ridge(re, rw)
	ridge(fw, rw)
	ridge(fe, re)
	# the eaves' underside to the street and the plot, a cream board
	quad(Vector3(0.0, EAVE - 0.02, 0.0), Vector3(L + OVER, EAVE - 0.02, 0.0), Vector3(L + OVER, EAVE - 0.02, OVER), Vector3(0.0, EAVE - 0.02, OVER), "crema", Vector3.DOWN)
	quad(Vector3(L, EAVE - 0.02, 0.0), Vector3(L + OVER, EAVE - 0.02, 0.0), Vector3(cw.x, EAVE - 0.02, cw.z), Vector3(c.x, EAVE - 0.02, c.z), "crema", Vector3.DOWN)
	# the curved tile-ends along the front
	var nt := int((L + OVER) / 0.22)
	for k in range(nt):
		ball(Vector3((k + 0.5) * (L + OVER) / nt, EAVE + 0.02, OVER + 0.02), 0.075, TEJA, 0.7, 8, 4)
		tile_ends += 1
	home()
	# the back wing: flat, a hair under the walls' tops
	var wing := PackedVector2Array()
	var started := false
	for k in range(_lid.size() * 2):
		var p: Vector2 = _lid[k % _lid.size()]
		if not started:
			if p.distance_to(BACK_D) < 0.05:
				started = true
				wing.append(p)
			continue
		wing.append(p)
		if p.distance_to(BACK_M) < 0.05:
			break
	if wing.size() >= 3:
		flat(wing, EAVE - 0.04, 0x8f8d88)

func set_lit(on: bool) -> void:
	lamp_lit = on
	if _lit != null:
		_lit.visible = on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game:
		var h := float(game.clock)
		var on := h < 7.5 or h >= 20.0
		if on != lamp_lit:
			set_lit(on)
