extends "res://scripts/obra.gd"
## The brick house of the pedestrian Calle Real, north of the grey house (the user, 30 November 2026: "Vamos a terminar
## este lado de la calle"): element 8 of the street, built by hand on the house `real_7` of the map, and over the mouth
## of the Paseo de Sancho Álvarez beside it.
##
## As in Street View (March 2013), seen from the street, south to north:
##   - the way into the Paseo goes UNDER the house: a passage with a ceiling of white render whose corners are rounded,
##     a band of render over its mouth, and on its north side a white wall with a barred window over a grey plinth,
##     its corner on the street rounded. In the map the Paseo is an open gap of 6.4 m between this house and the grey
##     one (`real_5`): the two upper floors bridge it (`BRIDGE`), and nothing is added at the ground, so the Paseo is
##     walked as before;
##   - the ground floor, white: the flats' door, and a draper's with three shop windows and a glazed door between
##     pilasters, its folding shutters of grey slats gathered at each jamb, a long cream awning with a scalloped valance
##     over them all, cables along the wall;
##   - two floors of brown brick: a band of courses stepping out at each floor, windows in ochre frames with their
##     blinds, two terraces set into the front on each floor behind balusters of turned wood, air conditioners, a
##     brick course under tiled eaves.
## The draper's is a business: its name is mine and provisional (`NAME`), its hours too (`HOURS`), and it has a shut
## look (the shutters drawn, the awning in). Nothing is entered: a front only. No characters. No lights.
## APPROVED by the user on 30 November 2026 ("1. Visto bueno 2. Se queda 3. Así está bien 4. Azafrán en el paso"):
## the bridge stays, the name and the hours stay, and a saffron flower is hidden under the passage (_azafran).
## The bridge's face to the Paseo (west) is invented: it cannot be seen from the Calle Real.

const HOUSE := "real_7"
const NAME := "El Hato"                   # (mine; kept by the user, 30 Nov 2026: "Así está bien")
const PA := Vector2(-89.1, 50.6)          # the front's south end, on the Paseo's mouth...
const PB := Vector2(-88.0, 34.86)         # ...and its north end, where the next house (real_9) begins
const PF := Vector2(-97.11, 50.58)        # the far end of its side on the Paseo
const GA := Vector2(-89.54, 57.02)        # the grey house's corner on the Paseo: where the bridge lands...
const GC := Vector2(-106.65, 58.28)       # ...and the far end of the grey house's side
const BRIDGE := true                      # the upper floors go over the Paseo's mouth (false: the house alone, its side a finished wall)
const GF := 3.3                           # the first floor's foot
const F2 := 6.1                           # the second floor's
const TOP := 8.9                          # the eaves
const SOF := 3.0                          # the passage's ceiling
const COVE := 0.3                         # how round its two long corners are
const RC := 0.3                           # how round the house's corner on the passage is
const PL := 0.55                          # the plinth's top, on the street
const PLF := 0.8                          # ...and in the passage
const FW := 0.12                          # how wide the ochre frames of the ground floor are
const HEAD := 2.5                         # the shop windows' heads
const SILL := 0.6
const PD0 := 1.0                          # the flats' door, along the front from the south end...
const PD1 := 2.1
const W10 := 3.1                          # ...the first shop window...
const W11 := 5.5
const SD0 := 6.1                          # ...the shop's door...
const SD1 := 7.3
const W20 := 7.9                          # ...the second window...
const W21 := 10.7
const W30 := 11.4                         # ...and the third
const W31 := 14.2
const AW0 := 2.8                          # the awning
const AW1 := 14.5
const AWN_OUT := 1.25
const AWN_Y0 := 3.0
const AWN_Y1 := 2.66
const VAL := 0.13
const BAND := 0.36                        # how high the band of courses at each floor is
const TS0 := 0.9                          # the south terrace of each floor...
const TS1 := 3.5
const TN0 := 12.3                         # ...and the north one
const TN1 := 14.9
const T_H := 2.2
const T_DEEP := 0.9
const HOURS := {0: [[10.0, 14.0], [17.0, 20.5]], 1: [[10.0, 14.0], [17.0, 20.5]], 2: [[10.0, 14.0], [17.0, 20.5]], 3: [[10.0, 14.0], [17.0, 20.5]], 4: [[10.0, 14.0], [17.0, 20.5]], 5: [[10.0, 14.0]]}      # (mine, kept by the user: Mon-Fri 10-14 and 17-20:30, Sat 10-14)
const WHITE := 0xeeece6
const ALU := 0xd9dbdc
const GLASS := 0x243240
const OCHRE := 0xc8a04e                   # the frames
const CREAM := 0xe3d6b4                   # the plinth on the street
const CANVAS := 0xe8dfc6                  # the awning
const LETTERS := 0x55627a
const SHUTTER := 0x8c8e90
const SHUT_D := 0x74767a
const STEP := 0x9a988f
const GREY_P := 0x8d8d88                  # the plinth in the passage
const BLIND := 0xe9e4d2
const BLIND_D := 0xcfcabb
const WOOD := 0x7a5230                    # the balusters
const WOOD_D := 0x4a3020
const BRONZE := 0x6e5a3a                  # the flats' door
const CABLE := 0x1c1c1e
const AIRE := 0xd8d8d2
const CLOTH := [0x9a2f3a, 0x2f5a8a, 0xd8c9a0, 0x3d6b4a, 0x6a4a7a, 0xc9742e, 0x2a2a30, 0xb8b0a8]

var door_tienda: Vector2                  # before the shop's door, on the map
var door_pisos: Vector2                   # before the flats' door
var mouth: Vector2                        # on the Calle Real before the passage...
var through: Vector2                      # ...and on the Paseo beyond it (the self-test walks from one to the other)
var headroom: Array = []                  # how high the passage's ceiling is over the ground, at its four corners
var awning: Array = []                    # [one end of its outer edge, the other (on the map), how high its lowest edge is, in the world]
var terraces := 0
var saffron_spot: Vector2                 # where its hidden saffron is, on the map
var posts := 0                            # the slim posts that close the inside corners of its back (the self-test)
var windows := 0                          # the windows of the two upper floors
var sills: Array = []                     # how high over its ground each shop window's sill is (the self-test)
var side_sills: Array = []                # the same for the window in the passage
var feet: Array = []                      # how far each of the two doors' foot is from the ground before it
var fits := false                         # the map's outline still has the front's two ends and the side's far end
var shop_open := true
var _foot: Array = []
var _ln := 0.0
var _fa: Vector2                          # the side's far end, in this frame
var _ga: Vector2                          # the grey house's corner
var _gb: Vector2                          # the grey house's side, as deep as this house's side goes
var _nb: Vector2                          # the far end of the wall shared with the next house
var _cx := 0.0                            # where the rounded corner meets the front
var _abierto: Node3D                      # the shop open: the awning out, the shutters gathered at the jambs
var _cerrado: Node3D                      # the shop shut: the shutters drawn

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"revoco":           # the white render of the ground floor and of the passage, none too clean
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.95)), 0.3)
		"ladrillo", "ladrillo_o":       # the brown brick of the two floors; its darker courses
			var dark: bool = String(key) == "ladrillo_o"
			var picked: String = Tex.pick("brick_brown")
			if picked != "":
				var tinted: bool = bool(Tex.info(picked.get_slice("@", 0))["tint"])
				if tinted:
					m = Tex.mat(picked, Color(0.7, 0.6, 0.58) if dark else Color(0.84, 0.76, 0.76))
				else:
					m = Tex.mat(picked, Color(0.82, 0.78, 0.76) if dark else Color.WHITE)
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				bm.albedo_color = Color(0.7, 0.6, 0.58) if dark else Color(0.84, 0.76, 0.76)
				m = bm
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
	level = MapData.height(PA + u * ((SD0 + SD1) / 2.0) + out * 0.45) + 0.02      # the floor: the street at the shop's door
	transform.origin.y = level
	W.add_child(self)
	var ring: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var ends := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		if p.distance_to(PA) < 0.05 or p.distance_to(PB) < 0.05 or p.distance_to(PF) < 0.05:
			ends += 1
		ring.append(_here(p))
	fits = ends == 3
	_fa = _here(PF)
	_ga = _here(GA)
	var gc := _here(GC)
	_gb = _ga.lerp(gc, (_fa.y - _ga.y) / (gc.y - _ga.y))
	var fd := _fa.normalized()                           # the rounded corner: a drum that touches the front and the side
	var fn := Vector2(-fd.y, fd.x)
	if fn.x < 0.0:
		fn = -fn
	_cx = RC * (1.0 + fn.y) / fn.x
	var a0 := Vector2.ZERO
	var b0 := Vector2(_ln, 0.0)
	_nb = Vector2(_ln, -8.0)
	var skip: Array = []                                 # the front and the side are built apart; the rest are plain walls
	for i in range(ring.size()):
		var p: Vector2 = ring[i]
		var q: Vector2 = ring[(i + 1) % ring.size()]
		if (_at(p, a0) and _at(q, b0)) or (_at(p, b0) and _at(q, a0)) or (_at(p, a0) and _at(q, _fa)) or (_at(p, _fa) and _at(q, a0)):
			skip.append(i)
		elif _at(p, b0) and q.y < -1.0:
			_nb = q
		elif _at(q, b0) and p.y < -1.0:
			_nb = p
	ring_walls(ring, -1.5, GF, "revoco", skip)
	ring_walls(ring, GF, TOP - 0.02, "ladrillo", skip)
	home()
	# (ring_walls sets each wall 2.5 cm inside its line: where two of them meet at an inside corner that leaves a slit
	# one sees through, from the Paseo too -- a slim post in each such corner)
	var area2 := 0.0
	var rn := ring.size()
	for i in range(rn):
		area2 += (ring[i] as Vector2).cross(ring[(i + 1) % rn] as Vector2)
	for i in range(rn):
		var before := (i + rn - 1) % rn
		if i in skip or before in skip:
			continue
		var v: Vector2 = ring[i]
		if (v - (ring[before] as Vector2)).cross((ring[(i + 1) % rn] as Vector2) - v) * area2 < 0.0:
			box(v.x - 0.03, -1.5, v.y - 0.03, 0.06, GF + 1.5, 0.06, "revoco")
			box(v.x - 0.03, GF, v.y - 0.03, 0.06, TOP - 0.04 - GF, 0.06, "ladrillo")
			posts += 1
	_bajo()
	_alto()
	_flanco()
	if BRIDGE:
		_puente()
	_tejado(ring)
	_toldo(false)
	_azafran()
	_commit()
	_abierto = _node("TiendaAbierta")
	_toldo(true)
	_recogidas()
	_commit_to(_abierto)
	var y := AWN_Y1 - 0.05 - VAL / 2.0
	for word: Array in [["TEJIDOS", AW0 + 1.5], [NAME.to_upper(), (AW0 + AW1) / 2.0], ["CONFECCIONES", AW1 - 2.0]]:
		var l := _text(String(word[0]), Vector3(float(word[1]), y, AWN_OUT + 0.026), 64, LETTERS, 0.0019)
		remove_child(l)
		_abierto.add_child(l)
	_cerrado = _node("TiendaCerrada")
	_echadas()
	_commit_to(_cerrado)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(ring)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	if BRIDGE:                                           # (over the passage only above its ceiling: nothing to walk into, and the camera behind you comes in under it)
		_prism([Vector2.ZERO, _fa, _gb, _ga], SOF + 0.05, TOP)
	door_tienda = spot((SD0 + SD1) / 2.0, 0.9)
	door_pisos = spot((PD0 + PD1) / 2.0, 0.9)
	mouth = spot(_ga.x / 2.0, 1.7)
	through = spot((_fa.x + _gb.x) / 2.0, _fa.y - 2.5)
	if BRIDGE:
		for c: Vector2 in [Vector2(-0.6, -0.4), Vector2(_fa.x - 0.6, _fa.y + 0.4), Vector2(_gb.x + 0.6, _gb.y + 0.4), Vector2(_ga.x + 0.6, -0.4)]:
			headroom.append(SOF - ground(c.x, c.y))
	set_open(open_at(0, 12.0))

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

func _at(p: Vector2, q: Vector2) -> bool:
	return p.distance_to(q) < 0.35

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## how high the street is under a spot of the front (x along it, z out of it), over the floor
func _under(x: float, z: float) -> float:
	return ground(x, z)

## where the front begins to the south: at the grey house with the bridge, at its own corner without it
func _south() -> float:
	return _ga.x if BRIDGE else 0.0

# ---------------- the ground floor: the flats' door and the draper's ----------------
func _bajo() -> void:
	var gp: float = _under((PD0 + PD1) / 2.0, 0.4)
	var gs: float = _under((SD0 + SD1) / 2.0, 0.4)
	var pd := Rect2(PD0, gp + 0.03, PD1 - PD0, 2.45 - gp - 0.03)
	var sd := Rect2(SD0, gs + 0.03, SD1 - SD0, HEAD - gs - 0.03)
	var wins: Array = [Rect2(W10, SILL, W11 - W10, HEAD - SILL), Rect2(W20, SILL, W21 - W20, HEAD - SILL), Rect2(W30, SILL, W31 - W30, HEAD - SILL)]
	_foot = [pd.position.y, sd.position.y]
	feet = [pd.position.y - gp, sd.position.y - gs]
	for r: Rect2 in wins:
		sills.append(SILL - _under(r.get_center().x, 0.4))
	masonry(_cx, _ln, -1.5, GF, [pd, sd] + wins, [], "revoco", "revoco")
	# the corner on the passage, rounded, its grey plinth round it
	var low_top := SOF if BRIDGE else GF
	drum(Vector3(_cx, -1.5, -RC), RC, RC, low_top + 1.5, "revoco", 20)
	drum(Vector3(_cx, -1.5, -RC), RC + 0.03, RC + 0.03, 1.5 + PLF, GREY_P, 20)
	# the plinth, between the doors
	for run: Array in [[_cx, PD0 - FW], [PD1 + FW, SD0 - FW], [SD1 + FW, _ln - 0.03]]:
		box(float(run[0]), -1.5, 0.0, float(run[1]) - float(run[0]), 1.5 + PL, 0.03, CREAM)
	# the ochre frames: the doors' to the ground, the windows' on the plinth, each window's sill
	for r: Rect2 in [pd, sd]:
		box(r.position.x - FW, -1.5, 0.0, FW, 1.5 + r.end.y, 0.035, OCHRE)
		box(r.end.x, -1.5, 0.0, FW, 1.5 + r.end.y, 0.035, OCHRE)
		box(r.position.x - FW, r.end.y, 0.0, r.size.x + 2.0 * FW, FW, 0.035, OCHRE)
	for r: Rect2 in wins:
		box(r.position.x - FW, PL, 0.0, FW, r.end.y - PL, 0.035, OCHRE)
		box(r.end.x, PL, 0.0, FW, r.end.y - PL, 0.035, OCHRE)
		box(r.position.x - FW, r.end.y, 0.0, r.size.x + 2.0 * FW, FW, 0.035, OCHRE)
		box(r.position.x, PL, 0.0, r.size.x, SILL - PL, 0.07, 0xd9d2c0)
	_portal(pd)
	_puerta_tienda(sd)
	for i in range(wins.size()):
		_escaparate(wins[i], i)
	# the flats' entry phone, the shop's little board on the pilaster by its door
	box(PD1 + FW + 0.08, 1.25, 0.0, 0.14, 0.22, 0.03, ALU)
	box(PD1 + FW + 0.1, 1.29, 0.03, 0.1, 0.1, 0.012, 0x3a4048)
	box(W11 + FW + 0.03, 1.5, 0.0, SD0 - W11 - 2.0 * FW - 0.06, 0.42, 0.02, 0xf1ead6)
	var bx := (W11 + SD0) / 2.0
	_text(NAME, Vector3(bx, 1.79, 0.034), 48, 0x2a4a7a, 0.00095)
	_text("TEJIDOS", Vector3(bx, 1.62, 0.034), 32, 0x4a4a4a, 0.00095)
	# the cables along the wall, over the awning
	var x0 := _south()
	box(x0 + 0.05, 3.15, 0.012, _ln - x0 - 0.1, 0.02, 0.02, CABLE)
	box(x0 + 0.05, 3.215, 0.012, _ln - x0 - 0.1, 0.014, 0.014, CABLE)
	box(8.6, 3.12, 0.032, 0.16, 0.12, 0.06, 0x55565a)

## the flats' door: bronze aluminium, dark glass behind upright bars, a light over it; its step
func _portal(r: Rect2) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q in [[x0, y0, 0.07, h], [x0 + w - 0.07, y0, 0.07, h], [x0 + 0.07, y0 + h - 0.07, w - 0.14, 0.07], [x0 + 0.07, 2.02, w - 0.14, 0.06], [x0 + 0.07, y0, w - 0.14, 0.14]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, BRONZE)
	for k in range(1, 5):
		box(x0 + 0.07 + (w - 0.14) * k / 5.0 - 0.012, y0 + 0.14, -0.265, 0.024, 2.02 - y0 - 0.14, 0.04, BRONZE)
	box(x0 + w - 0.2, y0 + 0.9, -0.215, 0.03, 0.3, 0.04, 0xb9a26a)
	box(r.position.x, -1.5, 0.0, r.size.x, 1.5 + r.position.y - 0.012, 0.12, STEP)

## the shop's door: two leaves of glass in aluminium, a long handle on each; its step
func _puerta_tienda(r: Rect2) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06], [x0 + 0.06, y0, w - 0.12, 0.1], [x0 + w / 2.0 - 0.035, y0 + 0.1, 0.07, h - 0.16]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, ALU)
	for s: float in [-1.0, 1.0]:
		box(x0 + w / 2.0 + s * 0.11 - 0.015, y0 + 0.85, -0.215, 0.03, 0.5, 0.04, 0xb9bcc0)
	box(r.position.x, -1.5, 0.0, r.size.x, 1.5 + r.position.y - 0.012, 0.12, STEP)

## A shop window of the draper's: dark glass in aluminium; before it a rail of clothes on their hangers (no dummies),
## bolts of cloth stood on end and folded lengths in piles.
func _escaparate(r: Rect2, k: int) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + w / 2.0 - 0.025, y0 + 0.06, 0.05, h - 0.12]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, ALU)
	var ry := y0 + 1.5
	box(x0 + 0.25, ry, -0.165, w - 0.5, 0.025, 0.025, ALU)
	var n := int((w - 0.7) / 0.55)
	var gap := (w - 0.7) / n
	for i in range(n):
		var xm := x0 + 0.35 + (i + 0.5) * gap
		var tint: int = CLOTH[(i * 3 + k * 5) % CLOTH.size()]
		var long: bool = (i + k) % 2 == 0
		var top := ry - 0.07
		var bh := 0.9 if long else 0.58
		box(xm - 0.006, top, -0.158, 0.012, 0.07, 0.012, 0x3a3a3e)
		box(xm - 0.2, top - bh, -0.165, 0.4, bh, 0.03, tint)
		if not long:
			for s: float in [-1.0, 1.0]:
				tbox(Transform3D(Basis(Vector3(0, 0, 1), s * 0.26).scaled_local(Vector3(0.1, 0.4, 0.02)), Vector3(xm + s * 0.255, top - 0.21, -0.185)), tint)
	# bolts of cloth at the two ends, folded lengths in the middle
	for j in range(3):
		var tj: int = CLOTH[(j * 2 + k * 3 + 1) % CLOTH.size()]
		drum(Vector3(x0 + 0.2 + j * 0.02, y0, -0.2 + j * 0.065), 0.055, 0.055, 0.78 - j * 0.07, tj, 8)
		var tk: int = CLOTH[(j * 3 + k + 4) % CLOTH.size()]
		drum(Vector3(x0 + w - 0.2 - j * 0.02, y0, -0.2 + j * 0.065), 0.055, 0.055, 0.72 - j * 0.06, tk, 8)
	for j in range(4):
		var tf: int = CLOTH[(j * 5 + k * 2 + 2) % CLOTH.size()]
		box(x0 + w / 2.0 - 0.45 + 0.02 * j, y0 + 0.012 + j * 0.062, -0.21, 0.36, 0.05, 0.16, tf)
		var tg: int = CLOTH[(j * 3 + k * 7 + 5) % CLOTH.size()]
		box(x0 + w / 2.0 + 0.1 - 0.015 * j, y0 + 0.012 + j * 0.062, -0.2, 0.34, 0.05, 0.15, tg)

# ---------------- the awning ----------------
## Its box on the wall is always there, with where it reaches (`awning`); `out`: what is only there when the shop is
## open -- the cream canvas, the bar at its edge, the scalloped valance, its arms.
func _toldo(out: bool) -> void:
	var z1 := AWN_OUT - 0.03
	var low := AWN_Y1 - 0.05 - VAL - 0.075
	if not out:
		box(AW0, AWN_Y0 - 0.06, 0.0, AW1 - AW0, 0.12, 0.1, 0xd4cdb8)
		awning.append([spot(AW0, AWN_OUT + 0.012), spot(AW1, AWN_OUT + 0.012), level + low])
		return
	bar(Vector3((AW0 + AW1) / 2.0, AWN_Y0, 0.1), Vector3((AW0 + AW1) / 2.0, AWN_Y1, z1), AW1 - AW0, 0.024, CANVAS)
	box(AW0, AWN_Y1 - 0.05, z1, AW1 - AW0, 0.06, 0.06, ALU)
	box(AW0, AWN_Y1 - 0.05 - VAL, AWN_OUT - 0.012, AW1 - AW0, VAL, 0.024, CANVAS)
	var n := int(round((AW1 - AW0) / 0.45))
	var w := (AW1 - AW0) / n
	for i in range(n):
		box(AW0 + i * w + 0.04, AWN_Y1 - 0.05 - VAL - 0.045, AWN_OUT - 0.012, w - 0.08, 0.045, 0.024, CANVAS)
		box(AW0 + i * w + 0.12, low, AWN_OUT - 0.012, w - 0.24, 0.03, 0.024, CANVAS)
	for x: float in [AW0 + 0.25, AW0 + (AW1 - AW0) / 3.0, AW0 + (AW1 - AW0) * 2.0 / 3.0, AW1 - 0.25]:
		bar(Vector3(x, AWN_Y0 - 0.1, 0.1), Vector3(x, AWN_Y1 - 0.07, z1 - 0.02), 0.03, 0.03, ALU)

## the shop's openings, along the front: [left, foot, width, height] of each
func _huecos() -> Array:
	return [Rect2(W10, SILL, W11 - W10, HEAD - SILL), Rect2(SD0, float(_foot[1]), SD1 - SD0, HEAD - float(_foot[1])), Rect2(W20, SILL, W21 - W20, HEAD - SILL), Rect2(W30, SILL, W31 - W30, HEAD - SILL)]

## the folding shutters gathered at each jamb, the shop open
func _recogidas() -> void:
	for r: Rect2 in _huecos():
		for x: float in [r.position.x + 0.012, r.end.x - 0.012 - 0.11]:
			box(x, r.position.y + 0.012, -0.2, 0.11, r.size.y - 0.024, 0.26, SHUTTER)
			for k in range(3):
				box(x + 0.014 + k * 0.035, r.position.y + 0.012, 0.06, 0.012, r.size.y - 0.024, 0.012, SHUT_D)

## the folding shutters drawn across each opening, the shop shut
func _echadas() -> void:
	for r: Rect2 in _huecos():
		var x0 := r.position.x + 0.012
		var w := r.size.x - 0.024
		box(x0, r.position.y + 0.012, -0.045, w, r.size.y - 0.024, 0.02, SHUTTER)
		var n := int(round(w / 0.1))
		for k in range(n):
			box(x0 + (k + 0.5) * w / n - 0.012, r.position.y + 0.012, -0.025, 0.024, r.size.y - 0.024, 0.012, SHUT_D)

# ---------------- the two floors of brown brick ----------------
func _alto() -> void:
	var x0 := _south()
	var holes: Array = []
	var wins: Array = []
	var ters: Array = []
	for b: float in [GF, F2]:
		for t: Array in [[TS0, TS1], [TN0, TN1]]:
			ters.append(Rect2(float(t[0]), b + BAND, float(t[1]) - float(t[0]), T_H))
		for c: float in [6.2, 9.6]:
			wins.append(Rect2(c - 0.75, b + 1.2, 1.5, 1.25))
		if BRIDGE:
			for f: float in [0.27, 0.73]:
				wins.append(Rect2(x0 * (1.0 - f) - 0.65, b + 1.2, 1.3, 1.25))
	holes = ters + wins
	masonry(x0, _ln, GF, TOP - 0.02, holes, [], "ladrillo", "ladrillo")
	for b: float in [GF, F2]:                           # the band at each floor: three courses stepping out
		box(x0, b, 0.0, _ln - x0, 0.1, 0.05, "ladrillo_o")
		box(x0, b + 0.1, 0.0, _ln - x0, 0.1, 0.09, "ladrillo")
		box(x0, b + 0.2, 0.0, _ln - x0, BAND - 0.2, 0.13, "ladrillo_o")
	box(x0, TOP - 0.2, 0.0, _ln - x0, 0.09, 0.06, "ladrillo_o")          # the courses under the eaves
	box(x0, TOP - 0.11, 0.0, _ln - x0, 0.09, 0.12, "ladrillo_o")
	for i in range(wins.size()):
		_ventana(wins[i], [0.35, 0.0, 0.6, 1.0, 0.2, 0.45, 0.0, 0.75][i % 8])
	for r: Rect2 in ters:
		_terraza(r)
	_aire(3.85, GF + 0.6)
	_aire(10.9, F2 + 0.6)
	if BRIDGE:
		_aire(x0 * 0.5 - 0.4, F2 + 0.6)

## A window of the upper floors in its hole: an ochre frame round it, white aluminium, its blind `drop` of the way down
func _ventana(r: Rect2, drop: float) -> void:
	stone_frame(r, 0.1, 0.03, OCHRE)
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + w / 2.0 - 0.03, y0 + 0.06, 0.06, h - 0.12]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, WHITE)
	if drop > 0.01:
		var d := maxf(0.12, h * drop)
		box(x0, y0 + h - d, -0.2, w, d, 0.02, BLIND)
		var y := y0 + h - d + 0.04
		while y < y0 + h - 0.03:
			box(x0, y, -0.18, w, 0.014, 0.012, BLIND_D)
			y += 0.09
	windows += 1

## A terrace set into the front: its sides, floor and ceiling of brick, a glazed door with its blind at the back, and
## along its edge a rail of turned balusters of wood.
func _terraza(r: Rect2) -> void:
	var t0 := r.position.x
	var tw := r.size.x
	box(t0 - 0.1, r.position.y, -T_DEEP, 0.1, r.size.y, T_DEEP - DEEP, "ladrillo")
	box(r.end.x, r.position.y, -T_DEEP, 0.1, r.size.y, T_DEEP - DEEP, "ladrillo")
	box(t0, r.end.y, -T_DEEP, tw, 0.1, T_DEEP - DEEP, "revoco")
	box(t0, r.position.y - 0.12, -T_DEEP, tw, 0.12, T_DEEP - DEEP, 0xa89a88)
	box(t0, r.position.y, -T_DEEP - 0.05, tw, r.size.y, 0.05, "ladrillo")
	var dx := t0 + 0.55
	box(dx, r.position.y, -T_DEEP, 1.5, 2.05, 0.02, GLASS)
	for q in [[dx, 0.0, 0.06, 2.05], [dx + 1.44, 0.0, 0.06, 2.05], [dx + 0.06, 1.99, 1.38, 0.06], [dx + 0.72, 0.0, 0.06, 1.99]]:
		box(q[0], r.position.y + q[1], -T_DEEP + 0.02, q[2], q[3], 0.03, WHITE)
	box(dx + 0.012, r.position.y + 1.25, -T_DEEP + 0.062, 1.5 - 0.024, 0.8 - 0.012, 0.02, BLIND)
	# the balusters: a rail below, a rail above, each baluster turned (thin, a belly, thin)
	var y0 := r.position.y
	box(t0 + 0.012, y0, -0.13, tw - 0.024, 0.05, 0.09, WOOD_D)
	box(t0 + 0.012, y0 + 0.9, -0.14, tw - 0.024, 0.06, 0.11, WOOD_D)
	var n := int(round((tw - 0.1) / 0.14))
	for i in range(n):
		var x := t0 + 0.05 + (i + 0.5) * (tw - 0.1) / n
		drum(Vector3(x, y0 + 0.05, -0.085), 0.02, 0.04, 0.25, WOOD, 6)
		drum(Vector3(x, y0 + 0.3, -0.085), 0.04, 0.02, 0.33, WOOD, 6)
		drum(Vector3(x, y0 + 0.63, -0.085), 0.02, 0.03, 0.27, WOOD, 6)
	terraces += 1

## an air conditioner on its two brackets
func _aire(x: float, y: float) -> void:
	for bx: float in [x + 0.1, x + 0.67]:
		box(bx, y - 0.04, 0.0, 0.03, 0.04, 0.34, 0x6a6a6e)
	box(x, y, 0.03, 0.8, 0.55, 0.3, AIRE)
	box(x + 0.08, y + 0.08, 0.33, 0.4, 0.39, 0.012, 0x9a9a96)

# ---------------- its side on the Paseo: the passage's north wall ----------------
## White render over a grey plinth, a barred window. Under the bridge it stops at the ceiling; without the bridge it
## goes on up in brick, two windows on each floor.
func _flanco() -> void:
	var ln := face(_fa, Vector2.ZERO)
	var low_top := SOF if BRIDGE else GF
	var at := _fa.lerp(Vector2.ZERO, (ln - 3.0) / ln)
	var g: float = ground(at.x - 0.4, at.y)
	var wr := Rect2(ln - 3.55, maxf(g + 1.1, PLF + 0.12), 1.1, 1.2)
	side_sills.append(wr.position.y - g)
	masonry(0.0, ln - _cx, -1.5, low_top, [wr], [], "revoco", "revoco")
	box(0.0, -1.5, 0.0, ln - _cx, 1.5 + PLF, 0.03, GREY_P)
	window(wr, 0xe8e6e0, 0x22304a, 1)
	grille(wr)
	if not BRIDGE:
		var wins: Array = []
		for b: float in [GF, F2]:
			for f: float in [0.3, 0.72]:
				wins.append(Rect2(ln * f - 0.65, b + 1.2, 1.3, 1.25))
			box(0.0, b, 0.0, ln, 0.1, 0.05, "ladrillo_o")
		masonry(0.0, ln, GF, TOP - 0.02, wins, [], "ladrillo", "ladrillo")
		for i in range(wins.size()):
			_ventana(wins[i], [0.5, 0.0, 1.0, 0.3][i % 4])
	home()
	# (the side stands on the map's line and the back wall 2.5 cm off it: the slit between them, seen from the Paseo, closed)
	box(_fa.x - 0.03, -1.5, _fa.y - 0.03, 0.06, low_top + 1.5, 0.06, "revoco")      # (a post at the corner: whichever way the slit is looked at)

# ---------------- the bridge over the Paseo's mouth ----------------
## The band of render over the mouth, the ceiling and its two rounded corners, the face to the Paseo (invented: brick,
## two windows on each floor), and the end wall that shows over the grey house's roof. Nothing at the ground: the Paseo
## is walked under it as before (its only solid is above the ceiling, for the camera; see build).
func _puente() -> void:
	masonry(_ga.x, _cx, SOF, GF, [], [], "revoco", "revoco")
	quad(Vector3(0.0, SOF, 0.0), Vector3(_fa.x, SOF, _fa.y), Vector3(_gb.x, SOF, _gb.y), Vector3(_ga.x, SOF, _ga.y), "revoco", Vector3.DOWN)
	var d1 := _fa.normalized()
	var o1 := Vector2(-d1.y, d1.x)
	if o1.x > 0.0:
		o1 = -o1
	_cove(Vector2.ZERO, _fa, o1)
	tri(Vector3(0.0, SOF, 0.0), Vector3(_cx, SOF, 0.0), Vector3(d1.x * _cx, SOF, d1.y * _cx), "revoco", Vector3.DOWN)      # (the ceiling over the rounded corner)
	var d2 := (_gb - _ga).normalized()
	var o2 := Vector2(-d2.y, d2.x)
	if o2.x < 0.0:
		o2 = -o2
	_cove(_ga, _gb, o2)
	# the face to the Paseo
	var ln := face(_fa, _gb)
	var wins: Array = []
	for b: float in [GF, F2]:
		for f: float in [0.28, 0.72]:
			wins.append(Rect2(ln * f - 0.6, b + 1.2, 1.2, 1.25))
	masonry(0.0, ln, SOF, GF, [], [], "revoco", "revoco")
	masonry(0.0, ln, GF, TOP - 0.02, wins, [], "ladrillo", "ladrillo")
	for b: float in [GF, F2]:
		box(0.0, b, 0.0, ln, 0.1, 0.05, "ladrillo_o")
	for i in range(wins.size()):
		_ventana(wins[i], [0.6, 0.25, 0.0, 1.0][i % 4])
	home()
	box(_fa.x - 0.03, SOF, _fa.y - 0.03, 0.06, GF - SOF, 0.06, "revoco")      # (the same post, above)
	box(_fa.x - 0.03, GF, _fa.y - 0.03, 0.06, TOP - 0.04 - GF, 0.06, "ladrillo")
	# the end wall, where it shows over the grey house's roof
	var foot := SOF
	var grey = W.get("real_gris")
	if grey != null:
		foot = maxf(SOF, float(grey.level) + 6.6 - level - 0.4)
	var en := face(_gb + o2 * 0.03, _ga + o2 * 0.03)
	pieces += 1
	quad(Vector3(0.0, foot, 0.0), Vector3(en, foot, 0.0), Vector3(en, TOP - 0.02, 0.0), Vector3(0.0, TOP - 0.02, 0.0), "ladrillo", Vector3(0, 0, 1))
	home()

## A rounded corner between a wall and the passage's ceiling: from a to b along the wall's foot line, `off` into the
## passage; a quarter of a circle in four strips, and its two ends.
func _cove(a: Vector2, b: Vector2, off: Vector2) -> void:
	pieces += 1
	var n := 4
	var po := 0.0
	var py := SOF - COVE
	var ea := Vector3(a.x - b.x, 0.0, a.y - b.y).normalized()
	for i in range(1, n + 1):
		var t := PI - (PI / 2.0) * i / n
		var tm := PI - (PI / 2.0) * (i - 0.5) / n
		var o := COVE + COVE * cos(t)
		var y := SOF - COVE + COVE * sin(t)
		var nm := Vector3(-cos(tm) * off.x, -sin(tm), -cos(tm) * off.y)
		var a0 := Vector3(a.x + off.x * po, py, a.y + off.y * po)
		var b0 := Vector3(b.x + off.x * po, py, b.y + off.y * po)
		var a1 := Vector3(a.x + off.x * o, y, a.y + off.y * o)
		var b1 := Vector3(b.x + off.x * o, y, b.y + off.y * o)
		quad(a0, b0, b1, a1, "revoco", nm)
		tri(Vector3(a.x, SOF, a.y), a0, a1, "revoco", ea)
		tri(Vector3(b.x, SOF, b.y), b0, b1, "revoco", -ea)
		po = o
		py = y

# ---------------- the hidden saffron ----------------
## A saffron flower in a little pot of clay under the passage, at the foot of its north wall, below the barred window
## (the user, 30 November 2026: "Azafrán en el paso"). The flower is the game's to take away; the pot stays.
func _azafran() -> void:
	var fd := _fa.normalized()
	var off := Vector2(-fd.y, fd.x)
	if off.x > 0.0:
		off = -off
	var at := fd * 3.0 + off * 0.3
	var g: float = ground(at.x, at.y) + 0.02
	drum(Vector3(at.x, g, at.y), 0.1, 0.14, 0.16, 0xb0623a, 10)
	drum(Vector3(at.x, g + 0.15, at.y), 0.12, 0.12, 0.022, 0x5a3a26, 10)      # (the earth: 12 mm over the pot's own top)
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = Vector3(at.x, g + 0.12, at.y)
	add_child(flower)
	saffron_spot = spot(at.x, at.y)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "real_paso", "hidden": true})      # (hidden: Sistemas keeps count of these)

# ---------------- the roof: tiles in two slopes over the front, flat behind ----------------
## how far south the house reaches at a depth z: along the grey house's side with the bridge, along its own without
func _xs(z: float) -> float:
	if BRIDGE:
		return _ga.x + (_gb.x - _ga.x) * (z - _ga.y) / (_gb.y - _ga.y)
	return _fa.x * z / _fa.y

## ...and how far north, along the wall shared with the next house
func _xn(z: float) -> float:
	return _ln + (_nb.x - _ln) * z / _nb.y

func _tejado(ring: Array) -> void:
	pieces += 1
	var poly := PackedVector2Array(ring)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), 0x8f8a80, Vector3.UP)
	if BRIDGE:
		quad(Vector3(0.0, TOP - 0.02, 0.0), Vector3(_fa.x, TOP - 0.02, _fa.y), Vector3(_gb.x, TOP - 0.02, _gb.y), Vector3(_ga.x, TOP - 0.02, minf(_ga.y, 0.0)), 0x8f8a80, Vector3.UP)      # (kept behind the front: clear of the courses under the eaves)
	var x0 := _south()
	box(x0, TOP - 0.02, 0.0, _ln - x0, 0.05, 0.42, WOOD_D)                        # the board under the eaves
	var zr := -4.0                                                                # the ridge
	var zb := -8.25
	var y0 := TOP + 0.2
	var yr := y0 + 0.35 * 4.0
	var yf := y0 - 0.35 * 0.45
	var yb := yr - 0.35 * (zr - zb)
	roof([Vector3(_xs(0.45), yf, 0.45), Vector3(_xn(0.45), yf, 0.45), Vector3(_xn(zr), yr, zr), Vector3(_xs(zr), yr, zr)])
	roof([Vector3(_xs(zr), yr, zr), Vector3(_xn(zr), yr, zr), Vector3(_xn(zb), yb, zb), Vector3(_xs(zb), yb, zb)])
	ridge(Vector3(_xs(zr), yr, zr), Vector3(_xn(zr), yr, zr))
	# the two gables, a little inside the lines shared with the neighbours
	var ze := -8.0
	var ye := yr - 0.35 * (zr - ze)
	for s: float in [-1.0, 1.0]:
		var pts: Array = []
		for q: Array in [[0.0, TOP - 0.02], [0.0, y0], [zr, yr], [ze, ye], [ze, TOP - 0.02]]:
			var z: float = float(q[0])
			var x: float = (_xs(z) + 0.03) if s < 0.0 else (_xn(z) - 0.03)
			pts.append(Vector3(x, float(q[1]), z))
		for k in range(1, 4):
			tri(pts[0], pts[k], pts[k + 1], "ladrillo", Vector3(s, 0, 0))

# ---------------- its hours ----------------
func _within(hours: Dictionary, day: int, hour: float) -> bool:
	for span in hours.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

## The draper's hours (mine, provisional): Monday to Friday 10-14 and 17-20:30, Saturdays 10-14. Always open in Modo Golismeo.
func open_at(day: int, hour: float) -> bool:
	return golismeo() or _within(HOURS, day, hour)

## the shop open or shut: its awning and its shutters
func set_open(open: bool) -> void:
	shop_open = open
	if _abierto != null:
		_abierto.visible = open
	if _cerrado != null:
		_cerrado.visible = not open

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var o: bool = open_at(int(game.weekday), float(game.clock))
		if o != shop_open:
			set_open(o)
