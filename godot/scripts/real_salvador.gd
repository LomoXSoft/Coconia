extends "res://scripts/obra.gd"
## The brick corner of the pedestrian Calle Real with the Calle del Salvador, east side: the house of the sweet shop on
## the corner (house salvador_12 of the map, Catastro 4291701VJ5649S; the user, 1 December 2026: «creo que es la tienda
## de chuches de la esquina»). Element 21 of the street. A house of three floors: its long front looks north on to the
## Salvador (19.9 m), a chamfer, and 3.7 m on the Calle Real up to the white house (real_blanca.gd).
##
## Below, from the east end of the Salvador: a barber's behind its folding grille, with his striped PELUQUERÍA sign; the shoe
## shop of black granite, shut and papered as it is today, its faded board (only the word CALZADOS); the flats' door in
## a recess of grey stone; then grey render on a dark foot: a door behind a folding grille in a frame of white marble,
## an air conditioner, a barred window; the chamfer blank; on the Calle Real the sweet shop's door and its window,
## the street's plate, a flag sign for ice creams and an air conditioner over them, and a room behind (shelves of
## sweets, a red drinks fridge behind the window, as in the user's capture of 2013). Above,
## two floors of orange brick standing out half a metre over the street on all three fronts, a fascia of brick under
## them: windows with white blinds in frames of brick, a recessed balcony on the Salvador, French windows with little
## iron rails on the Calle Real, and round the chamfer a bay: the first floor closed (a parapet of brick, a band of
## glass), the second open with an iron rail. Tiles on top in one range that turns the corner (a facet over the
## chamfer, a hip over the Calle Real, another at the party wall of the east: no gables).
##
## Sources: Street View of November 2024 (the Salvador, three places), March 2013 (the corner from the crossing), the
## photospheres of December 2020 from the crossing (the corner and the Salvador looking east), the Catastro's photo
## (tools/casas/4291701VJ5649S/fachada.jpg); the user's own capture of the corner (2013, 1 Dec): what is on the Calle
## Real face. Measured to about ±0.3 m. Mine: the hours, how far each blind is down, what is inside. No shop's real
## name, no brand on the fridge or the flag, no board with a phone, no lottery sign.
##
## Frame: origin at the east end of the Salvador front, +x along it westwards, +z out of it (north, into the street).
## y = 0 the street before the chamfer. The other fronts are built in frames of their own.

const HOUSE := "salvador_12"
const HELADOS := "HELADOS"                # the flag sign hanging over the sweet shop's door (a generic one: no brand)
const P_E := Vector2(-59.55, 6.93)        # the Salvador front: its east end, at the party wall...
const P_S := Vector2(-78.9, 2.23)         # ...its west end, where the chamfer begins...
const P_C := Vector2(-80.88, 3.56)        # ...where the chamfer ends and the Calle Real front begins...
const P_R := Vector2(-81.13, 7.25)        # ...and where that ends, at the white house
const GF := 3.6                           # the first floor's foot
const F2 := 6.42                          # the second floor's
const TOP := 9.25
const OV := 0.5                           # how far the floors above stand out over the street
const FASCIA := 0.36                      # how deep the brick fascia under them is
const EAVE := 0.4
const PITCH := 0.34
const BAY := 1.15                         # the corner bay: how far it runs along each wall beyond the chamfer...
const BAY_OUT := 0.4                      # ...and how far it bulges
const GRANITE_END := 7.85                 # the black granite of the two shops, from the east end
## the ground floor on the Salvador, from the east end
const BARBER := [0.35, 2.65]              # the barber's front (behind the grille)
const POLE := 2.8                         # his pole
const SHOE_W1 := [3.0, 4.55]              # the shoe shop: its windows and door
const SHOE_D := [4.75, 5.65]
const SHOE_W2 := [5.85, 7.45]
const PORTAL := [8.05, 9.25]              # the flats' door, in a recess of grey stone
const DOOR12 := [10.35, 11.3]             # the door behind a folding grille, in white marble
const WIN_S := [16.4, 17.6]               # the barred window near the corner
## the ground floor on the Calle Real, from the chamfer's end (the user's capture of 2013)
const R_DOOR := [0.36, 1.31]              # the sweet shop's door, in its marble frame
const R_WIN := [1.9, 3.3]                 # its window: from its sill...
const R_SILL := 0.55
const R_HEAD := 2.3                       # ...to its head (the door's head too)
const PLATE := [0.12, 0.46]               # the street's plate
const FLAG := 0.63                        # the flag sign: where it hangs from
const AC_X := 1.3                         # the air conditioner over the window
const GACHA := Vector2(2.3, 0.45)         # where a gumball machine stands before the window (gacha_sitios.gd, Sistemas's)
## the floors above, the middles of their windows on the Salvador (along the line of the floors, from the east end)
const S_WINS_1 := [1.9, 5.3, 12.0, 15.2]
const S_WINS_2 := [1.9, 5.3, 8.9, 12.0, 15.2]
const LOGGIA := [8.0, 9.8]                # the recessed balcony of the first floor
const R_FR := 2.6                         # the middle of the French windows on the Calle Real, from the chamfer's end
const HOURS_T := {0: [[10.5, 14.0], [17.0, 21.0]], 1: [[10.5, 14.0], [17.0, 21.0]], 2: [[10.5, 14.0], [17.0, 21.0]], 3: [[10.5, 14.0], [17.0, 21.0]],
	4: [[10.5, 14.0], [17.0, 21.0]], 5: [[10.5, 14.0], [17.0, 21.0]], 6: [[11.0, 14.5]]}
const HOURS_B := {0: [[9.5, 13.5], [16.5, 20.0]], 1: [[9.5, 13.5], [16.5, 20.0]], 2: [[9.5, 13.5], [16.5, 20.0]], 3: [[9.5, 13.5], [16.5, 20.0]],
	4: [[9.5, 13.5], [16.5, 20.0]], 5: [[9.5, 14.0]]}

const WHITE := 0xf2f1ec
const MARBLE := 0xe4e2dc
const STONE_G := 0x9a9a96                 # the grey stone of the portal
const CONCRETE := 0xc9c5bb
const ALU := 0xe9e7e0                     # the white aluminium of the windows
const GLASS := 0x232e38
const BLIND := 0xeeece4
const BLIND_D := 0xcfccc2
const NEGRO := 0x1e1f21                   # the iron
const GRILLE := 0x8d9094                  # the folding grilles
const PAPER := 0xe8e6de                   # the shoe shop's papered glass
const WOOD := 0x6a4630
const WOOD_D := 0x4a2e22
const AIRE := 0xdcdcd6
const STEP := 0x8a8a86
const EAVE_C := 0x5a3a2a
const SHUT := 0x9a9c9e
const SHUT_D := 0x7c7e82

var doors: Array = []                     # each: [where you stand before it, which way is out of its wall] (on the map)
var windows := 0                          # the windows and French windows of the floors above
var bays := 0
var grilles := 0                          # the folding grilles
var pelu_signs := 0                       # the barber's PELUQUERÍA sign
var shops := 0                            # the businesses with an inside (the barber's, the sweet shop)
var feet: Array = []                      # how far each door's foot is from the ground before it
var grounds: Array = []                   # how high the street is along its fronts, over its floor
var fits := false                         # the map's outline still has the four corners of its fronts
var out_of := Vector2.ZERO
var ridge_y := 0.0
var shop_open := true
var gacha_at := Vector2.ZERO              # the gumball machine before the window, in this frame (for gacha_sitios.gd)...
var gacha_dir := Vector2.ZERO             # ...and which way it looks (out into the Calle Real)
var signs_clear := false                  # the plate, the flag, the air conditioner and the door's marble do not touch
var barber_open := true
var kS: Vector2                           # the corners of the fronts in this frame
var kC: Vector2
var kR: Vector2
var up: Array = []                        # the line of the floors above: east end, Salvador/chamfer, chamfer/Calle Real, its end
var eaves: Array = []
var _ln := 0.0
var _t_open: Node3D                       # the sweet shop open...
var _t_shut: Node3D                       # ...and shut
var _b_open: Node3D                       # the barber's
var _b_shut: Node3D

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	var name_of: String = String(key) if key is String else ""
	if name_of.begins_with("in:"):          # what is behind glass and lit: its colour, glowing a little
		var c: Color = Parts.col(name_of.substr(3).hex_to_int())
		var im := StandardMaterial3D.new()
		im.albedo_color = c
		im.emission_enabled = true
		im.emission = c
		im.emission_energy_multiplier = 0.55
		_mats[key] = im
		return im
	match name_of:
		"gris":             # the grey render of the ground floor
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.74, 0.72, 0.67)), 0.2)
		"zocalo":           # its dark foot
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.42, 0.42, 0.41)), 0.15)
		"granito":          # the black polished granite of the two shops
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.13, 0.13, 0.135)
			gm.roughness = 0.55
			gm.metallic_specular = 0.35
			m = gm
		"cristal":          # glass you see the shop through
			var cm := StandardMaterial3D.new()
			cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cm.albedo_color = Color(0.55, 0.68, 0.74, 0.22)
			cm.roughness = 0.15
			cm.metallic_specular = 0.6
			cm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = cm
		"blanco":           # the underside of the floors that stand out
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.92, 0.91, 0.88)), 0.2)
		"ladrillo", "ladrillo_o":       # the orange brick of the two floors; the darker one of the frames and the fascia
			var dark: bool = name_of == "ladrillo_o"
			var picked: String = Tex.pick("brick_orange")
			if picked != "":
				var tinted: bool = bool(Tex.info(picked.get_slice("@", 0))["tint"])
				if tinted:
					m = Tex.mat(picked, Color(0.78, 0.56, 0.46) if dark else Color(0.92, 0.7, 0.58))
				else:
					m = Tex.mat(picked, Color(0.84, 0.72, 0.66) if dark else Color.WHITE)
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				bm.albedo_color = Color(0.78, 0.56, 0.46) if dark else Color(0.92, 0.7, 0.58)
				m = bm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (P_S - P_E).normalized()
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(P_E.x, 0.0, P_E.y))
	_ln = P_E.distance_to(P_S)
	kS = Vector2(_ln, 0.0)
	kC = _here(P_C)
	kR = _here(P_R)
	var dc := (kC - kS).normalized()
	var before := (kS + kC) / 2.0 + Vector2(-dc.y, dc.x) * 0.45
	level = MapData.height(spot(before.x, before.y)) + 0.02      # the floor: the street before the sweet shop's door
	transform.origin.y = level
	W.add_child(self)
	var outline: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var on_street: Array = []
	var found := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var hit := false
		for s: Vector2 in [P_E, P_S, P_C, P_R]:
			if p.distance_to(s) < 0.05:
				hit = true
		if hit:
			found += 1
		on_street.append(hit)
		outline.append(_here(p))
	fits = found == 4
	var rn := outline.size()
	var skip: Array = []
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
	ring_walls(outline, -1.5, GF, "gris", skip)
	ring_walls(outline, GF, TOP + 0.03, "ladrillo", skip)
	home()
	up = _paralela([Vector2.ZERO, kS, kC, kR], OV)
	eaves = _paralela(up, EAVE)
	for q: Vector2 in [Vector2(0.5, 0.4), Vector2(_ln * 0.25, 0.4), Vector2(_ln * 0.5, 0.4), Vector2(_ln * 0.75, 0.4), kS + Vector2(-0.3, 0.4), (kS + kC) / 2.0 + Vector2(-dc.y, dc.x) * 0.4, kR + (kC - kR).normalized() * 0.3 + (Vector2(-dc.y, dc.x) * 0.0)]:
		grounds.append(ground(q.x, q.y))
	_t_open = _node("TiendaAbierta")
	_t_shut = _node("TiendaCerrada")
	_b_open = _node("BarberoAbierto")
	_b_shut = _node("BarberoCerrado")
	_salvador_bajo()
	_chaflan()
	_real_bajo()
	_vuelo()
	_altos()
	_mirador()
	_tejado(outline)
	_commit()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(outline)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	set_hour(0, 12.0)

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## how high the town's ground is under a spot of the front being built (its own frame)
func _g(x: float, z: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return ground(p.x, p.z)

func _sp(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return spot(p.x, p.z)

func _pie(x: float) -> float:
	return _g(x, 0.4) + 0.03

func _door(x: float) -> Vector2:
	var at := _sp(x, 0.9)
	doors.append([at, (_sp(x, 1.9) - at).normalized()])
	return at

## an opening from its foot on the street up to `head`
func _hueco(x0: float, x1: float, head: float) -> Rect2:
	var y := _pie((x0 + x1) / 2.0)
	feet.append(y - _g((x0 + x1) / 2.0, 0.4))
	return Rect2(x0, y, x1 - x0, head - y)

## the stretches of x0..x1 that no opening cuts between two heights
func _runs(x0: float, x1: float, holes: Array, y0: float, y1: float, pad := 0.0) -> Array:
	var cuts: Array = []
	for r: Rect2 in holes:
		if r.position.y < y1 and r.end.y > y0:
			cuts.append(Vector2(r.position.x - pad, r.end.x + pad))
	cuts.sort_custom(func(a, b): return a.x < b.x)
	var res: Array = []
	var x := x0
	for c: Vector2 in cuts:
		if c.x > x + 0.01:
			res.append(Vector2(x, minf(c.x, x1)))
		x = maxf(x, c.y)
	if x < x1 - 0.01:
		res.append(Vector2(x, x1))
	return res

## the dark foot of the grey render along a wall, broken by its openings
func _zocalo(x0: float, x1: float, holes: Array, pad := 0.0) -> void:
	for run: Vector2 in _runs(x0, x1, holes, -1.5, 0.9, pad):
		box(run.x, -1.5, 0.0, run.y - run.x, 1.5 + 0.9 + _g((run.x + run.y) / 2.0, 0.4), 0.025, "zocalo")

## A folding grille across an opening: upright bars and, between each two, a lattice of crossed flat bars in three
## tiers (the "tijera" of the photos), at depth z
func _tijera(r: Rect2, z: float) -> void:
	var n := maxi(3, int(round(r.size.x / 0.13)))
	var w := r.size.x / n
	for k in range(n + 1):
		box(r.position.x + k * w - 0.012, r.position.y, z - 0.012, 0.024, r.size.y, 0.024, GRILLE)
	var tiers := 4
	var th := r.size.y / tiers
	for k in range(n):
		var xa := r.position.x + k * w
		for t in range(tiers):
			var ya := r.position.y + t * th
			bar(Vector3(xa, ya, z), Vector3(xa + w, ya + th, z), 0.012, 0.006, GRILLE)
			bar(Vector3(xa + w, ya, z), Vector3(xa, ya + th, z), 0.012, 0.006, GRILLE)
	box(r.position.x, r.position.y, z - 0.02, r.size.x, 0.04, 0.04, GRILLE)
	box(r.position.x, r.end.y - 0.05, z - 0.02, r.size.x, 0.05, 0.04, GRILLE)
	grilles += 1

## the same grille folded away to each side of the opening
func _tijera_plegada(r: Rect2, z: float) -> void:
	for x: float in [r.position.x + 0.02, r.end.x - 0.13]:
		box(x, r.position.y, z - 0.03, 0.11, r.size.y, 0.06, GRILLE)
		for k in range(6):
			box(x + 0.012 + k * 0.016, r.position.y, z + 0.03, 0.008, r.size.y, 0.004, 0x6f7276)

## a frame of white marble round an opening
func _marmol(r: Rect2) -> void:
	box(r.position.x - 0.14, r.position.y, -0.02, 0.16, r.size.y + 0.14, 0.06, MARBLE)
	box(r.end.x - 0.02, r.position.y, -0.02, 0.16, r.size.y + 0.14, 0.06, MARBLE)
	box(r.position.x + 0.02, r.end.y - 0.02, -0.02, r.size.x - 0.04, 0.16, 0.06, MARBLE)

## an air conditioner on its brackets
func _aire(x: float, y: float) -> void:
	box(x, y, 0.0, 0.8, 0.55, 0.3, AIRE)
	drum(Vector3(x + 0.3, y + 0.27, 0.3), 0.19, 0.19, 0.012, 0x4a4c50, 14)
	for bx: float in [x + 0.08, x + 0.66]:
		box(bx, y - 0.05, 0.0, 0.04, 0.05, 0.32, 0x8a8c90)
	box(x + 0.82, y + 0.1, 0.0, 0.04, 0.04, 0.05, 0xe6e6e2)

# ---------------- the Salvador, below ----------------
func _salvador_bajo() -> void:
	face(Vector2.ZERO, kS)
	var top := GF - FASCIA + 0.02
	var barber := _hueco(BARBER[0], BARBER[1], 2.7)
	var w1 := Rect2(SHOE_W1[0], 0.55 + _g(3.7, 0.4), SHOE_W1[1] - SHOE_W1[0], 2.0)
	var sd := _hueco(SHOE_D[0], SHOE_D[1], 2.55 + _g(5.2, 0.4))
	var w2 := Rect2(SHOE_W2[0], 0.55 + _g(6.6, 0.4), SHOE_W2[1] - SHOE_W2[0], 2.0)
	var portal := _hueco(PORTAL[0], PORTAL[1], 2.6 + _g(8.6, 0.4))
	var d12 := _hueco(DOOR12[0], DOOR12[1], 2.25 + _g(10.8, 0.4))
	var ws := Rect2(WIN_S[0], 0.95, WIN_S[1] - WIN_S[0], 1.3)
	var dark: Array = [barber, w1, sd, w2]
	var grey: Array = [portal, d12, ws]
	masonry(0.0, GRANITE_END, -1.5, top, dark, [], "granito", "granito")
	masonry(GRANITE_END, _ln, -1.5, top, grey, [], "gris", "gris")
	_zocalo(GRANITE_END, _ln, grey, 0.14)
	# the barber's: a glazed front behind his folding grille; his pole on the pier
	var bx := barber.position.x + 0.012
	var bw := barber.size.x - 0.024
	box(bx, barber.position.y, -0.32, bw, barber.size.y - 0.012, 0.02, GLASS)
	for q in [[bx, barber.position.y, 0.05, barber.size.y], [bx + bw - 0.05, barber.position.y, 0.05, barber.size.y], [bx + 0.9, barber.position.y, 0.05, barber.size.y], [bx, barber.position.y + 2.05, bw, 0.05]]:
		box(q[0], q[1], -0.3, q[2], q[3], 0.04, ALU)
	box(barber.position.x, -1.5, 0.0, barber.size.x, 1.5 + barber.position.y - 0.012, 0.1, STEP)
	_door(barber.position.x + 0.45)
	_commit()
	box(bx + 0.06, barber.position.y + 0.05, -0.33, bw - 0.12, barber.size.y - 0.2, 0.004, "in:e8dfc8")     # (lit inside)
	_tijera_plegada(barber, 0.0)
	_commit_to(_b_open)
	box(bx + 0.06, barber.position.y + 0.05, -0.33, bw - 0.12, barber.size.y - 0.2, 0.004, 0x2a2c30)
	_tijera(Rect2(barber.position.x + 0.02, barber.position.y, barber.size.x - 0.04, barber.size.y - 0.02), -0.06)
	_commit_to(_b_shut)
	_peluqueria(POLE, _g(POLE, 0.4))
	shops += 1
	# the shoe shop, shut for years: its glass papered over, a grille across its door, its faded board
	for r: Rect2 in [w1, w2]:
		box(r.position.x + 0.012, r.position.y, -0.3, r.size.x - 0.024, r.size.y - 0.012, 0.02, PAPER)
		for q in [[r.position.x, r.position.y, 0.05, r.size.y], [r.end.x - 0.05, r.position.y, 0.05, r.size.y], [r.position.x, r.position.y, r.size.x, 0.05], [r.position.x, r.end.y - 0.05, r.size.x, 0.05]]:
			box(q[0], q[1], -0.29, q[2], q[3], 0.04, WHITE)
		box(r.position.x - 0.02, r.position.y - 0.06, 0.0, r.size.x + 0.04, 0.06, 0.06, 0x2a2a2c)
		for k in range(3):                               # (the creases of the paper)
			box(r.position.x + 0.1 + k * r.size.x / 3.0, r.position.y + 0.1, -0.276, 0.01, r.size.y - 0.25, 0.004, 0xd4d1c6)
	var poster := Rect2(w2.end.x - 0.42, w2.position.y + 0.3, 0.3, 0.22)
	box(poster.position.x, poster.position.y, -0.274, poster.size.x, poster.size.y, 0.004, 0xd23a2a)
	_text("SE ALQUILA", Vector3(poster.get_center().x, poster.get_center().y, -0.268), 22, 0xfafafa, 0.0018)
	box(sd.position.x + 0.012, sd.position.y, -0.32, sd.size.x - 0.024, sd.size.y - 0.012, 0.02, WHITE)
	box(sd.position.x + 0.1, sd.position.y + 0.15, -0.3, sd.size.x - 0.2, sd.size.y - 0.6, 0.012, PAPER)
	_tijera(Rect2(sd.position.x + 0.02, sd.position.y, sd.size.x - 0.04, sd.size.y - 0.02), -0.05)
	box(sd.position.x, -1.5, 0.0, sd.size.x, 1.5 + sd.position.y - 0.012, 0.1, STEP)
	var by := 2.68 + _g(5.2, 0.4)
	box(SHOE_W1[0] + 0.1, by, 0.0, SHOE_W2[1] - SHOE_W1[0] - 0.2, 0.42, 0.06, 0x4f8cc4)
	box(SHOE_W1[0] + 0.14, by + 0.04, 0.06, SHOE_W2[1] - SHOE_W1[0] - 0.28, 0.34, 0.006, 0xd7e3ea)
	_text("CALZADOS", Vector3((SHOE_W1[0] + SHOE_W2[1]) / 2.0, by + 0.2, 0.072), 46, 0x2f5f90, 0.0034)
	for lx: float in [SHOE_W1[0] + 0.9, (SHOE_W1[0] + SHOE_W2[1]) / 2.0, SHOE_W2[1] - 0.9]:      # its three lamps on arms (dark)
		box(lx - 0.02, by + 0.45, 0.0, 0.04, 0.04, 0.32, NEGRO)
		box(lx - 0.07, by + 0.4, 0.28, 0.14, 0.06, 0.08, NEGRO)
	_aire(GRANITE_END - 0.95, by + 0.08)
	# the flats' door at the back of a recess of grey stone
	var pr := portal
	box(pr.position.x, pr.position.y, -0.34, 0.06, pr.size.y, 0.34, STONE_G)
	box(pr.end.x - 0.06, pr.position.y, -0.34, 0.06, pr.size.y, 0.34, STONE_G)
	box(pr.position.x, pr.end.y - 0.06, -0.34, pr.size.x, 0.06, 0.34, STONE_G)
	box(pr.position.x - 0.12, -1.5, 0.0, 0.12, 1.5 + pr.end.y, 0.04, STONE_G)
	box(pr.end.x, -1.5, 0.0, 0.12, 1.5 + pr.end.y, 0.04, STONE_G)
	box(pr.position.x + 0.06, pr.position.y, -0.33, pr.size.x - 0.12, pr.size.y - 0.07, 0.02, 0x3a3226)
	box(pr.position.x + 0.15, pr.position.y + 0.9, -0.31, pr.size.x - 0.3, 1.2, 0.01, GLASS)
	box(pr.end.x - 0.25, pr.position.y + 1.0, -0.3, 0.03, 0.2, 0.03, 0xb9a26a)
	box(pr.position.x, -1.5, 0.0, pr.size.x, 1.5 + pr.position.y + 0.1, 0.08, STEP)
	_door((PORTAL[0] + PORTAL[1]) / 2.0)
	# the door behind its folding grille, in white marble; the air conditioner over it, a pipe down
	box(d12.position.x + 0.012, d12.position.y, -0.32, d12.size.x - 0.024, d12.size.y - 0.012, 0.03, WOOD)
	for j in range(3):
		box(d12.position.x + 0.1, d12.position.y + 0.2 + j * 0.65, -0.29, d12.size.x - 0.2, 0.5, 0.01, WOOD_D)
	_tijera(Rect2(d12.position.x + 0.02, d12.position.y, d12.size.x - 0.04, d12.size.y - 0.02), -0.04)
	_marmol(d12)
	box(d12.position.x - 0.02, -1.5, 0.0, d12.size.x + 0.04, 1.5 + d12.position.y - 0.012, 0.1, MARBLE)
	_door((DOOR12[0] + DOOR12[1]) / 2.0)
	_aire(DOOR12[0] - 1.25, 2.35 + _g(10.0, 0.4))
	box(DOOR12[0] - 0.42, 0.8, 0.0, 0.04, 1.55 + _g(10.0, 0.4), 0.04, WHITE)
	# the barred window near the corner: a grey frame, glass, square bars
	window(ws, 0x8a8c8e, GLASS, 1)
	_persiana(ws, 0.6)
	box(ws.position.x - 0.06, ws.position.y - 0.05, 0.0, ws.size.x + 0.12, 0.05, 0.1, MARBLE)
	grille(ws, 0.08, NEGRO)
	home()

## the barber's sign (the user, 3 Dec 2026, with the capture of November 2024: «añade el cartel de Peluquería donde toca»):
## a blade standing out from the pier at x, its top under the fascia, the barber's red, white and blue stripes down
## both edges and PELUQUERÍA down a white band between them, on both faces; two iron arms to the wall and a white cap
func _peluqueria(x: float, g: float) -> void:
	var y0 := g + 2.05
	var y1 := g + 3.17
	var z0 := 0.07
	var z1 := 0.39
	var h := y1 - y0
	box(x - 0.012, y0, z0, 0.024, h, z1 - z0, 0xf4f4f0)
	box(x - 0.03, y1, z0 - 0.01, 0.06, 0.04, z1 - z0 + 0.02, 0xe8e8e4)
	box(x - 0.03, y0 - 0.03, z0 - 0.01, 0.06, 0.03, z1 - z0 + 0.02, 0xe8e8e4)
	for yy: float in [y1 - 0.12, y0 + 0.1]:
		box(x - 0.012, yy, 0.0, 0.024, 0.024, z0 + 0.01, NEGRO)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _pelu_tex()
	mat.roughness = 0.6
	var mid := Vector3(x, (y0 + y1) / 2.0, (z0 + z1) / 2.0)
	for side: float in [1.0, -1.0]:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(z1 - z0, h)
		q.mesh = qm
		q.material_override = mat
		var bq := Basis(Vector3(0, 0, -side), Vector3.UP, Vector3(side, 0, 0))
		q.transform = _xf * Transform3D(bq, mid + Vector3(side * 0.0185, 0, 0))
		add_child(q)
		var l := _text("PELUQUERÍA", Vector3.ZERO, 40, 0x111214, 0.003)
		l.double_sided = false
		var bl := Basis(Vector3(0, -1, 0), Vector3(0, 0, -side), Vector3(side, 0, 0))
		l.transform = _xf * Transform3D(bl, mid + Vector3(side * 0.023, 0, 0))
	pelu_signs += 1

## the sign's face: red, white and blue stripes slanting down its two edges, a white band between them, a thin dark rim
static var _pelu_img: ImageTexture = null
static func _pelu_tex() -> ImageTexture:
	if _pelu_img == null:
		var w := 72
		var h := 252
		var img := Image.create(w, h, false, Image.FORMAT_RGB8)
		var cols := [Color(0.96, 0.96, 0.94), Color(0.8, 0.16, 0.15), Color(0.96, 0.96, 0.94), Color(0.15, 0.3, 0.62)]
		for y in range(h):
			for x in range(w):
				var c: Color = cols[int(floor(float(x + y) / 7.0)) % 4]
				if x >= 20 and x < w - 20:
					c = Color(0.97, 0.97, 0.95)
				if x < 2 or x >= w - 2 or y < 2 or y >= h - 2:
					c = Color(0.25, 0.25, 0.27)
				img.set_pixel(x, y, c)
		img.generate_mipmaps()
		_pelu_img = ImageTexture.create_from_image(img)
	return _pelu_img

## a roller blind part way down inside an opening
func _persiana(r: Rect2, drop: float, col := BLIND, col_d := BLIND_D) -> void:
	box(r.position.x, r.end.y - 0.16, -0.24, r.size.x, 0.157, 0.05, col_d)
	if drop <= 0.01:
		return
	var top := r.end.y - 0.16
	var d := (top - r.position.y) * drop
	box(r.position.x, top - d, -0.23, r.size.x, d, 0.02, col)
	var y := top - d + 0.05
	while y < top - 0.03:
		box(r.position.x, y, -0.21, r.size.x, 0.012, 0.01, col_d)
		y += 0.08

# ---------------- the chamfer and the Calle Real, below: the sweet shop ----------------
## the chamfer: grey render on its dark foot, nothing on it (the user's capture of 2013)
func _chaflan() -> void:
	var ln := face(kS, kC)
	var top := GF - FASCIA + 0.02
	masonry(0.0, ln, -1.5, top, [], [], "gris", "gris")
	_zocalo(0.0, ln, [])
	home()

## sweets on the shelves behind the glass: little jars and bags of bright colours
func _golosinas(x0: float, y0: float, w: float, z: float) -> void:
	var cols := ["in:e63946", "in:f4a261", "in:2a9d8f", "in:e9c46a", "in:9b5de5", "in:f15bb5", "in:00bbf9"]
	var k := 0
	for row in range(3):
		var y := y0 + row * 0.42
		box(x0, y, z - 0.18, w, 0.02, 0.2, WOOD_D)
		var x := x0 + 0.02
		while x < x0 + w - 0.1:
			box(x, y + 0.02, z - 0.16, 0.08, 0.14 + 0.06 * (k % 3), 0.08, cols[k % cols.size()])
			x += 0.11
			k += 1

## The Calle Real face, as in the user's capture of 2013: the sweet shop's door (two leaves of wood and glass in white
## marble, the left one turned in when open), its window (glass you see in through, a grille of scales), the street's
## plate, the flag sign for ice creams, the air conditioner; behind them the shop's room.
func _real_bajo() -> void:
	var ln := face(kC, kR)
	var top := GF - FASCIA + 0.02
	var soffit := GF - FASCIA
	var r := _hueco(R_DOOR[0], R_DOOR[1], R_HEAD + _g((R_DOOR[0] + R_DOOR[1]) / 2.0, 0.4))
	var gw := _g((R_WIN[0] + R_WIN[1]) / 2.0, 0.4)
	var w := Rect2(R_WIN[0], R_SILL + gw, R_WIN[1] - R_WIN[0], R_HEAD - R_SILL)
	masonry(0.0, ln, -1.5, top, [r, w], [], "gris", "gris")
	_zocalo(0.0, ln, [r.grow_individual(0.14, 0.0, 0.14, 0.0), w])
	var fy := r.position.y - 0.012                        # the shop's floor
	# the door in its white marble, its marble step
	_marmol(r)
	var marble := Rect2(r.position.x - 0.14, r.position.y, r.size.x + 0.28, r.size.y + 0.14)
	box(r.position.x - 0.02, -1.5, 0.0, r.size.x + 0.04, 1.5 + r.position.y - 0.012, 0.12, MARBLE)
	_door((R_DOOR[0] + R_DOOR[1]) / 2.0)
	# the window: a frame of grey aluminium, glass you see in through, its marble sill, its grille of scales
	var z := -DEEP + 0.06
	box(w.position.x + 0.02, w.position.y + 0.02, z - 0.05, w.size.x - 0.04, w.size.y - 0.04, 0.012, "cristal")
	for q in [[w.position.x, w.position.y, 0.06, w.size.y], [w.end.x - 0.06, w.position.y, 0.06, w.size.y], [w.position.x + 0.06, w.position.y, w.size.x - 0.12, 0.06],
			[w.position.x + 0.06, w.end.y - 0.06, w.size.x - 0.12, 0.06], [w.get_center().x - 0.03, w.position.y + 0.06, 0.06, w.size.y - 0.12]]:
		box(q[0], q[1], z - 0.04, q[2], q[3], 0.05, 0x8a8c8e)
	box(w.position.x - 0.06, w.position.y - 0.05, 0.0, w.size.x + 0.12, 0.05, 0.1, MARBLE)
	_escamas(w, 0.12)
	# the street's plate over the door's marble
	var plate := Rect2(PLATE[0], maxf(2.58, marble.end.y + 0.08), PLATE[1] - PLATE[0], 0.22)
	box(plate.position.x, plate.position.y, 0.0, plate.size.x, plate.size.y, 0.02, 0x2f6b3a)
	_text("CALLE\nREAL", Vector3(plate.get_center().x, plate.get_center().y, 0.025), 20, 0xf2f2ea, 0.0013)
	# the flag sign for ice creams, hanging square to the wall from its iron arm
	var fy0 := maxf(2.5, marble.end.y + 0.06)
	var flag := Rect2(FLAG - 0.03, fy0 - 0.005, 0.06, 0.5)
	box(FLAG - 0.03, fy0 + 0.42, 0.0, 0.06, 0.1, 0.02, NEGRO)
	bar(Vector3(FLAG, fy0 + 0.47, 0.02), Vector3(FLAG, fy0 + 0.47, 0.52), 0.025, 0.025, NEGRO)
	for hz: float in [0.15, 0.43]:
		box(FLAG - 0.005, fy0 + 0.425, hz, 0.01, 0.035, 0.01, NEGRO)
	box(FLAG - 0.02, fy0, 0.08, 0.04, 0.42, 0.42, 0xf6f4ee)
	box(FLAG - 0.022, fy0 + 0.36, 0.078, 0.044, 0.065, 0.424, 0x2a5fa8)
	box(FLAG - 0.022, fy0 - 0.005, 0.078, 0.044, 0.06, 0.424, 0x2a5fa8)
	for side: float in [-1.0, 1.0]:
		var l := _text(HELADOS, Vector3(FLAG + side * 0.024, fy0 + 0.2, 0.29), 26, 0xc8302a, 0.0022)
		l.basis = l.basis * Basis(Vector3.UP, side * PI / 2.0)
	# the air conditioner over the window, under the floors that stand out
	var ac_y := soffit - 0.62
	_aire(AC_X, ac_y)
	var ac := Rect2(AC_X, ac_y - 0.05, 0.86, 0.6)
	signs_clear = true
	var parts: Array = [marble, plate, flag, ac, w.grow(0.06)]
	for a in range(parts.size()):
		var ra: Rect2 = parts[a]
		if ra.end.y > soffit - 0.02:
			signs_clear = false
		for b in range(a + 1, parts.size()):
			if ra.intersects(parts[b]):
				signs_clear = false
	# the gumball machine's spot before the window (it is Sistemas's: gacha_sitios.gd)
	var gp: Vector3 = _xf * Vector3(GACHA.x, 0.0, GACHA.y)
	gacha_at = Vector2(gp.x, gp.z)
	var gd: Vector3 = _xf.basis * Vector3(0.0, 0.0, 1.0)
	gacha_dir = Vector2(gd.x, gd.z).normalized()
	_commit()
	# open: the left leaf turned in against its reveal, the right one shut, the grille folded away; the room lit
	var lw := r.size.x / 2.0
	box(r.position.x + 0.01, fy, -0.36 - lw, 0.04, r.size.y - 0.03, lw, WOOD)
	box(r.position.x + 0.05, fy + 0.12, -0.36 - lw + 0.08, 0.006, 0.6, lw - 0.16, WOOD_D)
	_hoja(r.position.x + lw, fy, lw - 0.01, r.size.y - 0.03, -0.34)
	box(r.position.x + lw + 0.04, fy + 1.0, -0.3, 0.025, 0.16, 0.03, 0xb9a26a)
	_tijera_plegada(Rect2(r.position.x + 0.01, r.position.y, r.size.x - 0.02, r.size.y), 0.0)
	_cuarto(0.2, ln - 0.2, fy, fy + 2.9, -2.4, true)
	_tienda(fy, ln - 0.2, -2.4)
	_commit_to(_t_open)
	# shut: both leaves to, the folding grille across, the room dark, the window's grey shutter down
	_hoja(r.position.x + 0.01, fy, lw - 0.01, r.size.y - 0.03, -0.34)
	_hoja(r.position.x + lw, fy, lw - 0.01, r.size.y - 0.03, -0.34)
	_tijera(Rect2(r.position.x + 0.02, r.position.y, r.size.x - 0.04, r.size.y - 0.02), -0.06)
	_cuarto(0.2, ln - 0.2, fy, fy + 2.9, -2.4, false)
	box(w.position.x + 0.02, w.position.y, -0.2, w.size.x - 0.04, w.size.y - 0.02, 0.02, SHUT)
	var y := w.position.y + 0.06
	while y < w.end.y - 0.05:
		box(w.position.x + 0.02, y, -0.18, w.size.x - 0.04, 0.014, 0.012, SHUT_D)
		y += 0.09
	_commit_to(_t_shut)
	shops += 1
	home()

## a leaf of the sweet shop's door, shut at depth z: brown wood below, glass above
func _hoja(x: float, y: float, w: float, h: float, z: float) -> void:
	box(x, y, z, w, 0.85, 0.04, WOOD)
	box(x, y + 0.85, z, 0.07, h - 0.94, 0.04, WOOD)
	box(x + w - 0.07, y + 0.85, z, 0.07, h - 0.94, 0.04, WOOD)
	box(x, y + h - 0.09, z, w, 0.09, 0.04, WOOD)
	box(x + 0.065, y + 0.845, z + 0.015, w - 0.13, h - 0.93, 0.008, "cristal")
	box(x + 0.1, y + 0.12, z + 0.04, w - 0.2, 0.6, 0.006, WOOD_D)

## the shop's room: floor, ceiling, back and sides (lit when open, dark when shut)
func _cuarto(x0: float, x1: float, y0: float, y1: float, zb: float, lit: bool) -> void:
	var zf := -DEEP - 0.02
	var d := zf - zb
	var wall = 0x3a3632
	var floor_k = 0x2a2724
	var ceil_k = 0x302d2a
	if lit:
		wall = "in:b4a68e"
		floor_k = "in:7c7266"
		ceil_k = "in:d0cabc"
	box(x0, y0 - 0.03, zb, x1 - x0, 0.03, d, floor_k)
	box(x0, y1, zb, x1 - x0, 0.03, d, ceil_k)
	box(x0, y0, zb - 0.03, x1 - x0, y1 - y0, 0.03, wall)
	box(x0 - 0.03, y0, zb, 0.03, y1 - y0, d, wall)
	box(x1, y0, zb, 0.03, y1 - y0, d, wall)

## what is in the sweet shop: shelves of sweets at the back, bags on the left wall, a counter with jars, the red
## drinks fridge behind the window (no brand), a tube light
func _tienda(fy: float, x1: float, zb: float) -> void:
	_golosinas(0.35, fy + 0.45, 2.3, zb + 0.2)
	var cols := ["in:e63946", "in:f4a261", "in:2a9d8f", "in:e9c46a", "in:9b5de5", "in:f15bb5", "in:00bbf9"]
	for row in range(2):
		for k in range(8):
			box(0.205, fy + 1.0 + row * 0.36, -0.62 - k * 0.2, 0.03, 0.22, 0.14, cols[(k + row * 3) % cols.size()])
	box(1.45, fy, -1.6, 1.1, 0.94, 0.45, "in:8a5c3a")
	box(1.42, fy + 0.94, -1.63, 1.16, 0.04, 0.51, "in:d8cfc0")
	for k in range(6):
		var jx := 1.5 + k * 0.17
		box(jx, fy + 0.98, -1.45, 0.12, 0.2, 0.12, cols[(k + 2) % cols.size()])
		box(jx + 0.01, fy + 1.182, -1.44, 0.1, 0.03, 0.1, "in:ececec")
	# the fridge
	var fx0 := 2.75
	var fx1 := 3.35
	var red := "in:8c1016"
	box(fx0, fy, -1.25, fx1 - fx0, 1.9, 0.33, red)
	box(fx0 + 0.04, fy + 0.25, -0.925, fx1 - fx0 - 0.08, 1.37, 0.01, "in:eef2f4")
	box(fx0, fy, -0.925, 0.05, 1.9, 0.255, red)
	box(fx1 - 0.05, fy, -0.925, 0.05, 1.9, 0.255, red)
	box(fx0 + 0.045, fy + 1.62, -0.925, fx1 - fx0 - 0.09, 0.28, 0.257, red)
	box(fx0 + 0.045, fy, -0.925, fx1 - fx0 - 0.09, 0.25, 0.257, red)
	box(fx0 + 0.08, fy + 1.72, -0.668, fx1 - fx0 - 0.16, 0.08, 0.004, "in:f4f4f4")
	var bc := ["in:e86a1c", "in:5a2a18", "in:3fae4a", "in:f0d030", "in:d02a2a"]
	for k in range(4):
		var sy := fy + 0.25 + k * 0.33
		box(fx0 + 0.05, sy, -0.912, fx1 - fx0 - 0.1, 0.012, 0.23, "in:cfd8da")
		for b in range(5):
			var bx := fx0 + 0.075 + b * 0.093
			box(bx, sy + 0.012, -0.85, 0.06, 0.19, 0.06, bc[(b + k) % bc.size()])
			box(bx + 0.018, sy + 0.204, -0.832, 0.024, 0.04, 0.024, "in:e8e8e8")
	box(fx0 + 0.045, fy + 0.25, -0.672, fx1 - fx0 - 0.09, 1.365, 0.006, "cristal")
	box(fx1 - 0.1, fy + 0.7, -0.666, 0.025, 0.5, 0.03, "in:d8d8d8")
	# the tube light
	box(0.7, fy + 2.85, -1.4, 1.8, 0.04, 0.1, "in:fffaf0")

## A grille of scales before a window (as in the capture): a frame of flat iron in a cage that comes `out` from the
## wall, and rows of half rings hanging like the scales of a fish, each row half a scale aside
func _escamas(r: Rect2, out: float) -> void:
	var x0 := r.position.x - 0.06
	var x1 := r.end.x + 0.06
	var y0 := r.position.y - 0.05
	var y1 := r.end.y + 0.05
	for yy: float in [y0, y1]:
		box(x0, yy - 0.015, out - 0.02, x1 - x0, 0.03, 0.04, NEGRO)
		box(x0 - 0.011, yy - 0.006, 0.0, 0.022, 0.012, out - 0.02, NEGRO)
		box(x1 - 0.011, yy - 0.006, 0.0, 0.022, 0.012, out - 0.02, NEGRO)
	for xx: float in [x0, x1]:
		box(xx - 0.015, y0 + 0.015, out - 0.02, 0.03, y1 - y0 - 0.03, 0.04, NEGRO)
	var n := maxi(4, int(round((x1 - x0) / 0.2)))
	var sw := (x1 - x0) / n
	var rad := sw / 2.0
	var y := y1 - 0.015
	var row := 0
	while y - rad > y0 + 0.01:
		var x := x0 + (0.0 if row % 2 == 0 else rad)
		while x + sw <= x1 + 0.001:
			var prev := Vector3(x, y, out)
			for k in range(1, 6):
				var a := PI + PI * k / 5.0
				var nxt := Vector3(x + rad + rad * cos(a), y + rad * sin(a), out)
				bar(prev, nxt, 0.012, 0.008, NEGRO)
				prev = nxt
			x += sw
		y -= rad
		row += 1

# ---------------- the floors that stand out ----------------
## A line of points moved `off` to the left of its way (where a front looks), its corners mitred; the ends move
## squarely.
func _paralela(p: Array, off: float) -> Array:
	var n := p.size()
	var from: Array = []
	var dirs: Array = []
	for i in range(n - 1):
		var d: Vector2 = ((p[i + 1] as Vector2) - (p[i] as Vector2)).normalized()
		dirs.append(d)
		from.append((p[i] as Vector2) + Vector2(-d.y, d.x) * off)
	var res: Array = []
	for i in range(n):
		var q: Vector2 = from[mini(i, n - 2)]
		if i == n - 1:
			q = (from[n - 2] as Vector2) + (dirs[n - 2] as Vector2) * (p[n - 1] as Vector2).distance_to(p[n - 2])
		elif i > 0:
			var hit = Geometry2D.line_intersects_line(from[i - 1], dirs[i - 1], from[i], dirs[i])
			if hit != null:
				q = hit
		res.append(q)
	return res

## A body standing out of the walls: the faces of the line `outer` from y0 to y1, and its lids (1: below, 2: above),
## closed along the wall through the corners `back` (4: the lids alone).
func _cuerpo(outer: Array, back: Array, y0: float, y1: float, key, lids := 3) -> void:
	for i in range(outer.size() - 1 if not (lids & 4) else 0):
		var a: Vector2 = outer[i]
		var b: Vector2 = outer[i + 1]
		if a.distance_to(b) < 0.002:
			continue
		var d := (b - a).normalized()
		quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), key, Vector3(-d.y, 0.0, d.x))
	if lids == 0:
		return
	var poly := PackedVector2Array()
	for q: Vector2 in outer:
		poly.append(q)
	for q: Vector2 in back:
		poly.append(q)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		if lids & 1:
			tri(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(c.x, y0, c.y), key, Vector3.DOWN)
		if lids & 2:
			tri(Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3(c.x, y1, c.y), key, Vector3.UP)

## The fascia of brick under the floors that stand out, its white underside, and the two ends of the overhang
func _vuelo() -> void:
	home()
	var fl: Array = _paralela([Vector2.ZERO, kS, kC, kR], OV + 0.04)
	var o: Array = [Vector2.ZERO]
	o.append_array(fl)
	o.append(kR)
	_cuerpo(o, [kC, kS], GF - FASCIA, GF - 0.03, "ladrillo_o", 0)
	_cuerpo(o, [kC, kS], GF - FASCIA, GF - 0.03, "blanco", 5)
	for k in range(2):                                    # (two courses of the fascia, standing out a little more)
		var f2: Array = _paralela([Vector2.ZERO, kS, kC, kR], OV + 0.06 + k * 0.02)
		var o2: Array = [Vector2.ZERO]
		o2.append_array(f2)
		o2.append(kR)
		_cuerpo(o2, [kC, kS], GF - 0.2 + k * 0.08, GF - 0.13 + k * 0.08, "ladrillo_o", 3)
	# the two ends of the floors above, from the fascia to the eaves
	for q in [[Vector2.ZERO, up[0]], [kR, up[3]]]:
		var a: Vector2 = q[0]
		var b: Vector2 = q[1]
		var d := (b - a).normalized()
		var n := Vector2(-d.y, d.x)
		var mid := (a + b) / 2.0
		if n.dot(mid - (kS + kC) / 2.0) < 0.0:
			n = -n
		quad(Vector3(a.x, GF - 0.03, a.y), Vector3(b.x, GF - 0.03, b.y), Vector3(b.x, TOP, b.y), Vector3(a.x, TOP, a.y), "ladrillo", Vector3(n.x, 0.0, n.y))

# ---------------- the two floors above ----------------
func _altos() -> void:
	var drops: Array = [0.45, 1.0, 0.2, 0.7, 0.35, 0.9, 0.55, 0.15, 0.8]
	var di := 0
	# the Salvador
	var ln := face(up[0], up[1])
	var holes: Array = []
	var wins: Array = []
	for c: float in S_WINS_1:
		wins.append(Rect2(c - 0.55, GF + 0.95, 1.1, 1.3))
	for c: float in S_WINS_2:
		wins.append(Rect2(c - 0.55, F2 + 0.95, 1.1, 1.3))
	var loggia := Rect2(LOGGIA[0], GF, LOGGIA[1] - LOGGIA[0], 2.45)
	holes.append_array(wins)
	holes.append(loggia)
	masonry(0.0, ln, GF - 0.04, TOP - 0.02, holes, [], "ladrillo", "ladrillo")
	for r: Rect2 in wins:
		_ventana(r, float(drops[di % drops.size()]))
		di += 1
	# the recessed balcony: a French window at the back, its iron rail in the mouth
	window(Rect2(loggia.position.x + 0.25, loggia.position.y, loggia.size.x - 0.5, 2.25), ALU, GLASS, 1)
	_persiana(Rect2(loggia.position.x + 0.25, loggia.position.y, loggia.size.x - 0.5, 2.25), 0.5)
	box(loggia.position.x, loggia.position.y, -DEEP, 0.25, 2.45, 0.02, "ladrillo")
	box(loggia.end.x - 0.25, loggia.position.y, -DEEP, 0.25, 2.45, 0.02, "ladrillo")
	box(loggia.position.x, loggia.end.y - 0.2, -DEEP, loggia.size.x, 0.2, 0.02, "ladrillo")
	_baranda(loggia.position.x + 0.02, loggia.end.x - 0.02, GF, -0.05)
	windows += 1
	_cursos(0.0, ln)
	# the chamfer: the bay hides the first floor; the second has a French window behind the bay's rail
	ln = face(up[1], up[2])
	var fr := Rect2(ln / 2.0 - 0.45, F2, 0.9, 2.2)
	masonry(0.0, ln, GF - 0.04, TOP - 0.02, [fr], [], "ladrillo", "ladrillo")
	window(fr, ALU, GLASS, 1)
	_persiana(fr, 0.35)
	windows += 1
	# the Calle Real: a French window on each floor with its little rail of iron
	ln = face(up[2], up[3])
	var frs: Array = [Rect2(R_FR - 0.45, GF, 0.9, 2.2), Rect2(R_FR - 0.45, F2, 0.9, 2.2)]
	masonry(0.0, ln, GF - 0.04, TOP - 0.02, frs, [], "ladrillo", "ladrillo")
	for r: Rect2 in frs:
		window(r, ALU, GLASS, 1)
		_persiana(r, float(drops[di % drops.size()]))
		di += 1
		_marco(r)
		_baranda(r.position.x - 0.1, r.end.x + 0.1, r.position.y, 0.12)
		windows += 1
	_cursos(0.0, ln)
	home()

## the courses of darker brick at the second floor's foot and under the eaves, along the wall being built
func _cursos(x0: float, x1: float) -> void:
	box(x0, F2 - 0.1, 0.0, x1 - x0, 0.1, 0.04, "ladrillo_o")
	box(x0, TOP - 0.22, 0.0, x1 - x0, 0.1, 0.05, "ladrillo_o")
	box(x0, TOP - 0.12, 0.0, x1 - x0, 0.1, 0.1, "ladrillo_o")

## a frame of darker brick round a window, standing out of the wall a little; a sill of concrete under it
func _marco(r: Rect2) -> void:
	box(r.position.x - 0.12, r.position.y - 0.05, 0.0, 0.12, r.size.y + 0.17, 0.045, "ladrillo_o")
	box(r.end.x, r.position.y - 0.05, 0.0, 0.12, r.size.y + 0.17, 0.045, "ladrillo_o")
	box(r.position.x, r.end.y, 0.0, r.size.x, 0.12, 0.045, "ladrillo_o")

## a window of the floors above in its hole: white aluminium, its blind `drop` of the way down, its frame of brick
func _ventana(r: Rect2, drop: float) -> void:
	window(r, ALU, GLASS, 0)
	_persiana(r, drop)
	_marco(r)
	box(r.position.x - 0.14, r.position.y - 0.07, 0.0, r.size.x + 0.28, 0.07, 0.09, CONCRETE)
	windows += 1

## a rail of black iron from x0 to x1 at the foot `y`, standing `z` out of the wall: posts at its ends, a top rail,
## bars, a flat bar near its foot
func _baranda(x0: float, x1: float, y: float, z: float) -> void:
	box(x0, y + 0.95, z - 0.02, x1 - x0, 0.035, 0.04, NEGRO)
	box(x0, y + 0.1, z - 0.012, x1 - x0, 0.024, 0.024, NEGRO)
	box(x0, y + 0.22, z - 0.012, x1 - x0, 0.016, 0.024, NEGRO)
	var n := maxi(2, int(round((x1 - x0) / 0.11)))
	for k in range(n + 1):
		box(lerpf(x0, x1, float(k) / n) - 0.008, y + 0.1, z - 0.008, 0.016, 0.85, 0.016, NEGRO)
	if z > 0.05:
		for x: float in [x0, x1]:
			box(x - 0.012, y + 0.95, 0.0, 0.024, 0.024, z, NEGRO)
			box(x - 0.012, y + 0.1, 0.0, 0.024, 0.024, z, NEGRO)

# ---------------- the corner bay ----------------
## the bay's plan: from a point on the Salvador's wall, round the chamfer in a curve, to a point on the Calle Real's
func _arco(off: float) -> Array:
	var a: Vector2 = up[1]
	var b: Vector2 = up[2]
	var d1: Vector2 = ((up[1] as Vector2) - (up[0] as Vector2)).normalized()
	var d2: Vector2 = ((up[3] as Vector2) - (up[2] as Vector2)).normalized()
	var p0: Vector2 = a - d1 * BAY
	var p3: Vector2 = b + d2 * BAY
	# a curve that leaves each wall along it and bulges BAY_OUT beyond the chamfer at its middle: its two inner
	# controls go along the walls, as far as that takes
	var dc: Vector2 = (b - a).normalized()
	var nc := Vector2(-dc.y, dc.x)
	var mid_off: float = ((p0 + p3) / 2.0 - a).dot(nc)
	var pull: float = (d1 - d2).dot(nc)
	var k: float = (BAY_OUT - mid_off) * 8.0 / (3.0 * maxf(0.2, pull))
	var p1: Vector2 = p0 + d1 * k
	var p2: Vector2 = p3 - d2 * k
	var pts: Array = []
	var steps := 10
	for i in range(steps + 1):
		var t := float(i) / steps
		var q: Vector2 = p0.bezier_interpolate(p1, p2, p3, t)
		if i > 0 and i < steps:              # (moved `off` out of the curve, growing towards its middle: the ends stay on the walls)
			var dq: Vector2 = (p0.bezier_interpolate(p1, p2, p3, t + 0.01) - p0.bezier_interpolate(p1, p2, p3, t - 0.01)).normalized()
			q += Vector2(-dq.y, dq.x) * off * 4.0 * t * (1.0 - t)
		pts.append(q)
	return pts

## Round the chamfer: on the first floor a closed bay (a slab, a parapet of brick, a band of glass in white
## aluminium with its blinds, brick over it); on the second an open balcony on its slab with a rail of iron along the
## curve; the eaves' board round it
func _mirador() -> void:
	home()
	var o: Array = _arco(0.0)
	var back: Array = [up[2], up[1]]
	_cuerpo(_arco(0.03), back, GF - FASCIA, GF - 0.03, "ladrillo_o", 1)
	_cuerpo(o, back, GF - 0.03, GF + 0.95, "ladrillo", 0)
	_cuerpo(_arco(0.03), back, GF + 0.95, GF + 1.0, CONCRETE, 3)
	_cuerpo(_arco(-0.03), back, GF + 1.0, GF + 2.3, GLASS, 0)
	_cuerpo(_arco(0.02), back, GF + 2.3, GF + 2.38, ALU, 3)
	_cuerpo(o, back, GF + 2.38, F2 - 0.12, "ladrillo", 0)
	_cuerpo(_arco(0.04), back, F2 - 0.12, F2, CONCRETE, 3)
	for i in range(2, o.size() - 2):                     # its posts of aluminium (none on the walls at its ends)
		if i % 2 == 0:
			var v: Vector2 = o[i]
			drum(Vector3(v.x, GF + 1.0, v.y), 0.035, 0.035, 1.3, ALU, 8)
	var drops: Array = [0.4, 0.4, 0.75, 0.75, 1.0, 1.0, 0.3, 0.3, 0.55, 0.55]
	for i in range(2, o.size() - 3):                     # the blinds, panel by panel (not the two at its ends, along the walls)
		var a: Vector2 = o[i]
		var b: Vector2 = o[i + 1]
		var ln := face(a, b)
		var dd: float = 1.22 * float(drops[i % drops.size()])
		box(0.0, GF + 2.3 - 0.16, -0.028, ln, 0.15, 0.02, BLIND_D)
		box(0.0, GF + 2.3 - 0.16 - dd, -0.026, ln, dd, 0.008, BLIND)
	home()
	# the second floor's rail along the curve
	var rl: Array = _arco(-0.04)
	for i in range(rl.size() - 1):
		var a: Vector2 = rl[i]
		var b: Vector2 = rl[i + 1]
		bar(Vector3(a.x, F2 + 0.96, a.y), Vector3(b.x, F2 + 0.96, b.y), 0.04, 0.035, NEGRO)
		bar(Vector3(a.x, F2 + 0.1, a.y), Vector3(b.x, F2 + 0.1, b.y), 0.024, 0.024, NEGRO)
		bar(Vector3(a.x, F2 + 0.22, a.y), Vector3(b.x, F2 + 0.22, b.y), 0.024, 0.016, NEGRO)
		var n := maxi(1, int(round(a.distance_to(b) / 0.11)))
		for k in range(n):
			var c: Vector2 = a.lerp(b, float(k) / n)
			box(c.x - 0.008, F2 + 0.1, c.y - 0.008, 0.016, 0.85, 0.016, NEGRO)
	_cuerpo(_arco(0.1), back, TOP - 0.02, TOP + 0.05, EAVE_C, 3)          # (the eaves' board follows it round)
	home()
	bays += 1

# ---------------- the roof ----------------
func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

## The flat behind, the board of the eaves round the three fronts, and one range of tiles along the Salvador that
## turns the corner: a facet over the chamfer, a hip over the Calle Real, another against the party wall of the east
## (no gables)
func _tejado(outline: Array) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(outline)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), 0x8f8a80, Vector3.UP)
	var o: Array = [up[0]]
	o.append_array(eaves)
	o.append(up[3])
	_cuerpo(o, [up[2], up[1]], TOP - 0.02, TOP + 0.05, EAVE_C, 3)
	var e0: Vector2 = eaves[0]
	var e1: Vector2 = eaves[1]
	var e2: Vector2 = eaves[2]
	var e3: Vector2 = eaves[3]
	var ze := e0.y
	var zb := e3.y                                       # (the back of the range: as far in as the Calle Real front's end)
	var rh := (ze - zb) / 2.0
	var zr := ze - rh
	var y0 := TOP + 0.06
	var yr := y0 + PITCH * rh
	ridge_y = yr
	var d2 := (e3 - e2).normalized()
	var n2 := Vector2(-d2.y, d2.x)
	var r1 := Vector2(e2.x - rh, zr)
	var hit = Geometry2D.line_intersects_line(e2 - n2 * rh, d2, Vector2(0.0, zr), Vector2(1, 0))
	if hit != null:
		r1 = hit
	var r0 := Vector2(e0.x + rh, zr)
	var b0 := Vector2(e0.x, zb)
	roof([_v(e0, y0), _v(e1, y0), _v(r1, yr), _v(r0, yr)])
	roof([_v(e1, y0), _v(e2, y0), _v(r1, yr)])
	roof([_v(e2, y0), _v(e3, y0), _v(r1, yr)])
	roof([_v(e3, y0), _v(b0, y0), _v(r0, yr), _v(r1, yr)])
	roof([_v(b0, y0), _v(e0, y0), _v(r0, yr)])
	ridge(_v(r0, yr), _v(r1, yr))
	for q in [e1, e2, e3, e0, b0]:
		ridge(_v(q, y0).lerp(_v(r1, yr), 0.08), _v(r1, yr))

# ---------------- hours ----------------
func _within(hours: Dictionary, day: int, hour: float) -> bool:
	for span in hours.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

## the sweet shop's hours (mine): Monday to Saturday 10:30-14 and 17-21, Sunday 11-14:30; in Modo Golismeo always open
func shop_open_at(day: int, hour: float) -> bool:
	return golismeo() or _within(HOURS_T, day, hour)

## the barber's (mine): Monday to Friday 9:30-13:30 and 16:30-20, Saturday 9:30-14
func barber_open_at(day: int, hour: float) -> bool:
	return golismeo() or _within(HOURS_B, day, hour)

func set_hour(day: int, hour: float) -> void:
	shop_open = shop_open_at(day, hour)
	barber_open = barber_open_at(day, hour)
	_t_open.visible = shop_open
	_t_shut.visible = not shop_open
	_b_open.visible = barber_open
	_b_shut.visible = not barber_open

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var day := int(game.weekday)
		var hour := float(game.clock)
		if shop_open_at(day, hour) != shop_open or barber_open_at(day, hour) != barber_open:
			set_hour(day, hour)
