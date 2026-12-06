extends "res://scripts/obra.gd"
## The bank's corner of the pedestrian Calle Real with the Calle del Salvador, west side, north of the house of the
## two glazed bays (the user, 29 November 2026: "Vamos a ponernos con el tramo peatonal de la calle real ... Iremos
## elemento por elemento, uno a uno, y con atención al detalle"; 30 November: "Vamos a terminar este lado de la
## calle"). Texturas's house salvador_10 (Catastro 4191005VJ5649S), handed over to be built by hand.
##
## Three floors on a corner, as Street View has it in November 2024 (the Salvador side: Catastro's own photo and
## March 2013). Below, on the Calle Real from the south: a little shop of nuts and sweets -- a window and a door of
## wood, its board, a round ice-cream sign, an air conditioner --, then the bank: big blocks of cream stone, a navy
## band along the top with the name in white, the cash machine in its blue niche, two windows with their posters. The
## door is in the chamfer of the corner. Round on the Calle del Salvador the bank goes on 11.5 m, 62 cm out of the
## line of the floors above (Catastro has that strip as one floor): three windows, a staff door, an air conditioner,
## a flag sign. Then, back on the line: the flats' door of iron and glass in its piers of brick, a wall of grey render
## with two vents and a tag of the peñas (the photos have graffiti there: props.gd paints it), a white garage door, a white pier. Above, two floors of orange brick: single windows with cream
## blinds, two glazed bays on the Calle Real, a tower of three glazed faces over the chamfer, a long shallow bay over
## the flats' door. Tiles on top, hipped, their eaves round the corner.
##
## APPROVED by the user on 30 November 2026 ("1 visto bueno. BBUVA está bien. Sigue ahi, con ese nombre está bien. Vale
## ese horario. Que funcionen todos los cajeros que hagamos. Buen sitio para el azafrán"): the bank's name, the
## shop (it is still there) and its board, and the hours stay; the cash machine is to work (Sistemas wires it from
## cajero_spot, cajero_face and cajero_at); a saffron flower is hidden at the foot of the west side (_azafran).
##
## The bank's name was mine (BANCO) and the user kept it. Its lettering is plain
## (none of the real bank's marks); its posters are flat shapes and one word, no people. The shop's board says what it
## sells (TIENDA). Hours: the bank as the game's other bank (bancosancho.gd), Monday to Friday 8:30-14:30; the shop
## Monday to Saturday 10-14 and 17-21, Sunday 11-14:30 (mine). Shut, each has its shutters down; the cash machine
## stays. Nothing is entered: every door is within the wall, so the map needs no cut and no bake. No characters. No
## lamps: what is lit glows.
##
## The chamfer goes straight from the Calle Real's end (PB) to the bank's line on the Salvador (PD): the map steps in
## 62 cm there (PC), and this house's own solid fills that sliver. The floors above keep Catastro's corner (PB-PC).
##
## Frame: origin at the south end of the Calle Real front (where the house of the glazed bays ends), +x along it
## northwards, +z out of it (east, into the street). y = 0 the street before the bank's door. Each other front is
## built in a frame of its own (face()). Measured: referencias/calle_real/LEEME.md.

const HOUSE := "salvador_10"
const BANCO := "BBUVA"                    # (mine; kept by the user, 30 Nov 2026: "BBUVA está bien")
const TIENDA := "FRUTOS SECOS"            # the shop's board (kept by the user, 30 Nov 2026: "con ese nombre está bien")
const AZUL := 0x14265e                    # the bank's navy
const AZUL_C := 0x2f6fd0                  # the cash machine's blue
const PA := Vector2(-86.77, 17.01)        # the Calle Real front: its south end, where the house of the glazed bays (real_9) ends...
const PB := Vector2(-85.75, 2.28)         # ...and its north end, at the corner
const PC := Vector2(-88.05, 1.4)          # the corner of the floors above, on the Salvador (Catastro's chamfer: PB-PC)
const PD := Vector2(-88.12, 0.78)         # where the bank's front on the Salvador begins (62 cm out of the line above)...
const PE := Vector2(-99.57, 1.89)         # ...and ends
const PE2 := Vector2(-99.49, 2.51)        # back on the line: the flats' door, the grey wall, the garage...
const PF := Vector2(-108.62, 3.4)         # ...to the west end
const BA0 := 2.62                         # the navy band: its foot...
const BA1 := 3.3                          # ...its top (and the top of the bank's strip on the Salvador)...
const BAND := 0.14                        # ...and how far it stands out
const GF := 3.45                          # the first floor's foot
const F2 := 6.35                          # the second floor's
const TOP := 9.25
const HEAD := 2.45
const SILL_B := 0.42                      # the bank's windows: their sill
const TW0 := 0.95                         # the shop's window...
const TW1 := 2.05
const TD0 := 2.25                         # ...its door...
const TD1 := 3.15
const T_END := 3.4                        # ...and where the bank's stone begins
const CJ0 := 3.95                         # the cash machine's niche
const CJ1 := 5.15
const WA0 := 5.85                         # the bank's two windows on the Calle Real
const WA1 := 7.85
const WB0 := 8.75
const WB1 := 10.75
const DW := 1.5                           # the bank's door, in the middle of the chamfer
const WC0 := 0.9                          # on the Salvador, along the bank's front from the corner: its windows...
const WC1 := 2.9
const WD0 := 3.7
const WD1 := 5.7
const SD0 := 6.45                         # ...the staff door...
const SD1 := 7.35
const WE0 := 7.95
const WE1 := 9.55
const BAND_END := 9.75                    # ...where the band stops (the air conditioner and the flag sign past it)
const PD0 := 0.7                          # past the bank, along the line: the flats' door...
const PD1 := 1.9
const BRK := 2.45                         # ...where its brick ends and the grey render begins...
const GA0 := 5.6                          # ...and the garage
const GA1 := 8.5
const TWD := 1.5                          # the corner tower: how far it runs along each wall from the corner...
const TZ := 0.5                           # ...and how far it stands out
const BW := 2.8                           # the glazed bays of the Calle Real: how wide...
const MW := 0.45                          # ...how far each slanted side runs along the front...
const MZ := 0.5                           # ...and how far they stand out
const R_BAYS := [2.7, 7.7]                # ...where each begins
const R_SINGLES := [1.5, 6.6, 11.7]       # the middles of the single windows of each upper floor: on the Calle Real...
const E_SINGLES := [3.0, 5.4, 7.8, 10.2]  # ...on the Salvador over the bank (from the corner)...
const O_SINGLES := [6.2, 8.0]             # ...and past it (from where the bank ends)
const FB0 := 0.4                          # the long shallow bay over the flats' door: from...
const FB1 := 4.6                          # ...to, along the line
const EAVE := 0.62                        # how far the eaves stand out
const RH := 4.2                           # half the depth of each range of the roof
const PITCH := 0.36
const HOURS_T := {0: [[10.0, 14.0], [17.0, 21.0]], 1: [[10.0, 14.0], [17.0, 21.0]], 2: [[10.0, 14.0], [17.0, 21.0]], 3: [[10.0, 14.0], [17.0, 21.0]],
	4: [[10.0, 14.0], [17.0, 21.0]], 5: [[10.0, 14.0], [17.0, 21.0]], 6: [[11.0, 14.5]]}      # the shop's (mine, not the user's)
const JUNTA := 0x8a8068                   # the joints of the stone
const WHITE := 0xf4f4f0
const CONCRETE := 0xc4c0b6
const ALU := 0xd9d6cc                     # the cream aluminium of the windows above
const ALU_D := 0x2c2e33
const GLASS := 0x232e38
const WOOD := 0x6a4630
const WOOD_D := 0x4a2e22
const BLIND := 0xe6dfc8
const BLIND_D := 0xc6bea6
const STEP := 0x8a8a86
const AIRE := 0xdcdcd6
const SHUT := 0x9a9c9e
const SHUT_D := 0x7c7e82

var door_tienda: Vector2                  # before the shop's door, on the map
var door_banco: Vector2                   # before the bank's door, in the chamfer
var door_personal: Vector2                # before the bank's staff door, on the Salvador
var door_pisos: Vector2                   # before the flats' door
var door_cochera: Vector2                 # before the garage
var saffron_spot: Vector2                 # where its hidden saffron is, on the map
var tag_at: Vector2                       # where the grey wall of the Salvador is handed to the peñas for a tag (as its photos have it)
var doors: Array = []                     # each of them: [where you stand before it, which way is out of its wall] (on the map)
var cajero_spot: Vector2                  # the cash machine: where you stand at it, on the map...
var cajero_face := 0.0                    # ...which way you look there (a heading: atan2(x, z))...
var cajero_at: Vector3                    # ...and where its screen is, in the world
var windows := 0                          # the single windows of the two upper floors
var bays := 0                             # the glazed bays (two on the Calle Real, the corner tower, the long one on the Salvador)
var posts := 0                            # the slim posts that close the inside corners of its back
var sills: Array = []                     # how high over its ground each ground-floor window's sill is
var feet: Array = []                      # how far each door's foot is from the ground before it
var grounds: Array = []                   # how high the street is along its fronts, over its floor (for the self-test to tell)
var fits := false                         # the map's outline still has the seven corners of its fronts
var is_open := true                       # the bank, within its hours
var shop_open := true                     # the shop, within its
var kb: Vector2                           # the corners of the fronts, in this frame: PB...
var kc: Vector2
var kd: Vector2
var ke: Vector2
var ke2: Vector2
var kf: Vector2                           # ...PF
var d2: Vector2                           # along the Salvador's line (PC to PF), in this frame...
var n2: Vector2                           # ...and out of it
var _ln := 0.0
var _shut_b: Array = []                   # the bank's openings that get a shutter: [the frame's left end, its right end, the opening]
var _shut_t: Array = []                   # the shop's
var _abierto: Node3D                      # the bank open (nothing to add: its windows show their posters)
var _cerrado: Node3D                      # the bank shut: the shutters down over its windows and its doors
var _t_abierta: Node3D                    # the shop open
var _t_cerrada: Node3D                    # the shop shut: its shutters down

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
		"piedra":           # the bank's blocks of cream stone
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.95, 0.87, 0.72)), 0.3)
		"piedra_o":         # their foot, darker
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.74, 0.67, 0.55)), 0.25)
		"crema":            # the shop's front
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.93, 0.8)), 0.3)
		"gris":             # the grey render past the flats' door, and the walls behind
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.66, 0.65, 0.62)), 0.22)
		"ladrillo", "ladrillo_o":       # the orange brick of the two floors; its darker courses
			var dark: bool = name_of == "ladrillo_o"
			var picked: String = Tex.pick("brick_orange")
			if picked != "":
				var tinted: bool = bool(Tex.info(picked.get_slice("@", 0))["tint"])
				if tinted:
					m = Tex.mat(picked, Color(0.76, 0.6, 0.52) if dark else Color(0.9, 0.74, 0.64))
				else:
					m = Tex.mat(picked, Color(0.84, 0.76, 0.72) if dark else Color.WHITE)
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				bm.albedo_color = Color(0.76, 0.6, 0.52) if dark else Color(0.9, 0.74, 0.64)
				m = bm
		"luz":              # the lights behind the glass (no lamp: a glow)
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(1.0, 0.97, 0.88)
			lm.emission_enabled = true
			lm.emission = Color(1.0, 0.95, 0.8)
			lm.emission_energy_multiplier = 1.6
			m = lm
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
	kb = Vector2(_ln, 0.0)
	kc = _here(PC)
	kd = _here(PD)
	ke = _here(PE)
	ke2 = _here(PE2)
	kf = _here(PF)
	d2 = (kf - kc).normalized()
	n2 = Vector2(-d2.y, d2.x)
	var dc := (kd - kb).normalized()
	var before := (kb + kd) / 2.0 + Vector2(-dc.y, dc.x) * 0.45
	level = MapData.height(spot(before.x, before.y)) + 0.02      # the floor: the street before the bank's door
	transform.origin.y = level
	W.add_child(self)
	var outline: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var on_street: Array = []
	var found := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var hit := false
		for s: Vector2 in [PA, PB, PC, PD, PE, PE2, PF]:
			if p.distance_to(s) < 0.05:
				hit = true
		if hit:
			found += 1
		on_street.append(hit)
		outline.append(_here(p))
	fits = found == 7
	var rn := outline.size()
	var skip: Array = []                                 # the fronts are built apart; the rest are plain walls
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
	ring_walls(outline, -1.5, GF, "gris", skip)
	ring_walls(outline, GF, TOP + 0.03, "ladrillo", skip)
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
			box(v.x - 0.03, -1.5, v.y - 0.03, 0.06, GF + 1.5, 0.06, "gris")
			box(v.x - 0.03, GF, v.y - 0.03, 0.06, TOP + 0.01 - GF, 0.06, "ladrillo")
			posts += 1
	for q: Vector2 in [Vector2(0.0, 0.4), Vector2(_ln / 2.0, 0.4), kb + Vector2(0.3, 0.3), kd + n2 * 0.4, (kd + ke) / 2.0 + n2 * 0.4, ke + n2 * 0.4, (ke2 + kf) / 2.0 + n2 * 0.4, kf + n2 * 0.4]:
		grounds.append(ground(q.x, q.y))
	_real_bajo()
	_chaflan()
	_salvador_banco()
	_salvador_oeste()
	_banda()
	_altos()
	var upper: Array = []                                # the floors above: the outline without the bank's strip on the Salvador
	var hard: Array = []                                 # what stops you: the outline with the chamfer straight
	for i in range(rn):
		var v: Vector2 = outline[i]
		if v.distance_to(kd) > 0.05 and v.distance_to(ke) > 0.05:
			upper.append(v)
		if v.distance_to(kc) > 0.05:
			hard.append(v)
	_tejado(upper)
	_azafran(outline)
	_commit()
	_abierto = _node("BancoAbierto")
	_cerrado = _node("BancoCerrado")
	_t_abierta = _node("TiendaAbierta")
	_t_cerrada = _node("TiendaCerrada")
	_cierres(_shut_b)
	_commit_to(_cerrado)
	_cierres(_shut_t)
	_commit_to(_t_cerrada)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(hard)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	set_open(open_at(0, 12.0))
	set_shop(shop_open_at(0, 12.0))

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## how high the town's ground is under a spot of the front being built (its own frame)
func _g(x: float, z: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return ground(p.x, p.z)

## a spot of the front being built, on the map
func _sp(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return spot(p.x, p.z)

## where a door's foot goes: a little over the street before it
func _pie(x: float) -> float:
	return _g(x, 0.4) + 0.03

## a door of the front being built, for whoever walks up to it: where one stands before it and which way is out
func _door(x: float) -> Vector2:
	var at := _sp(x, 0.9)
	doors.append([at, (_sp(x, 1.9) - at).normalized()])
	return at

## an opening from its foot on the street up to `head` -- or, where the street falls along the front, `tall` high
func _hueco(x0: float, x1: float, head: float, tall := 0.0) -> Rect2:
	var y := _pie((x0 + x1) / 2.0)
	feet.append(y - _g((x0 + x1) / 2.0, 0.4))
	return Rect2(x0, y, x1 - x0, tall if tall > 0.0 else head - y)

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

## A wall of the bank's cream stone on the front being built, up to `top`: a darker foot, the joints of its big blocks
func _sillar(x0: float, x1: float, holes: Array, top: float) -> void:
	masonry(x0, x1, -1.5, top, holes, [], "piedra", "piedra")
	for run: Vector2 in _runs(x0, x1, holes, 0.0, 0.3, 0.0):
		box(run.x, -1.5, 0.0, run.y - run.x, 1.8, 0.03, "piedra_o")
	var ys: Array = [0.3, 0.92, 1.54, 2.16]
	for k in range(ys.size()):
		var ya: float = ys[k]
		var yb: float = ys[k + 1] if k + 1 < ys.size() else BA0
		if k > 0:
			for run: Vector2 in _runs(x0, x1, holes, ya, ya + 0.012, 0.0):
				box(run.x, ya, 0.0, run.y - run.x, 0.012, 0.012, JUNTA)
		var x := x0 + (0.55 if k % 2 == 1 else 1.1)
		while x < x1 - 0.2:
			var free := true
			for r: Rect2 in holes:
				if x > r.position.x - 0.08 and x < r.end.x + 0.08 and r.position.y < yb and r.end.y > ya:
					free = false
			if free:
				box(x, ya + 0.012, 0.0, 0.012, yb - ya - 0.012, 0.012, JUNTA)
			x += 1.1

## One of the bank's windows on the front being built: a slim frame of dark aluminium in the mouth of its hole, and
## behind it a lit display with a poster on its board -- flat shapes and one word, no people.
func _ventanal(r: Rect2, word: String, kind: int) -> void:
	sills.append(r.position.y - _g(r.get_center().x, 0.4))
	_shut_b.append([_xf, r])
	for q in [[r.position.x, r.position.y, 0.05, r.size.y], [r.end.x - 0.05, r.position.y, 0.05, r.size.y], [r.position.x + 0.05, r.end.y - 0.05, r.size.x - 0.1, 0.05], [r.position.x + 0.05, r.position.y, r.size.x - 0.1, 0.05]]:
		box(q[0], q[1], -0.09, q[2], q[3], 0.05, ALU_D)
	var x0 := r.position.x
	var x1 := r.end.x
	var y0 := r.position.y
	var y1 := r.end.y
	var z0 := -DEEP
	var z1 := -DEEP - 0.6
	quad(Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x0, y0, z0), "in:9c9a94", Vector3.UP)
	quad(Vector3(x0, y1, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3(x0, y1, z0), "in:f2efe8", Vector3.DOWN)
	quad(Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), "in:e4e1d8", Vector3(0, 0, 1))
	quad(Vector3(x0, y0, z1), Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x0, y1, z1), "in:e4e1d8", Vector3(1, 0, 0))
	quad(Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), "in:e4e1d8", Vector3(-1, 0, 0))
	box(x0 + 0.2, y1 - 0.035, z1 + 0.22, x1 - x0 - 0.4, 0.018, 0.08, "luz")
	# the poster on its board
	var pw := (x1 - x0) * 0.64
	var px := x0 + (x1 - x0 - pw) * (0.5 + 0.12 * (float(kind % 3) - 1.0))
	var py := y0 + 0.14
	var ph := (y1 - y0) - 0.36
	for fx: float in [px + 0.12, px + pw - 0.16]:
		box(fx, y0, z0 - 0.3, 0.04, 0.14, 0.03, "in:2c2e33")
	box(px, py, z0 - 0.3, pw, ph, 0.03, "in:14265e")
	var tint: String = ["in:2f6fd0", "in:e9eef6", "in:5fb6c8"][kind % 3]
	if kind % 2 == 0:
		box(px + 0.08, py + ph * 0.44, z0 - 0.27, pw - 0.16, ph * 0.48, 0.012, tint)
	else:
		box(px + 0.08, py + ph * 0.44, z0 - 0.27, (pw - 0.16) * 0.56, ph * 0.48, 0.012, tint)
		box(px + 0.08 + (pw - 0.16) * 0.62, py + ph * 0.44, z0 - 0.27, (pw - 0.16) * 0.38, ph * 0.22, 0.012, "in:f4f4f0")
	_text(word, Vector3(px + pw / 2.0, py + ph * 0.3, z0 - 0.25), 40, WHITE, 0.0022)
	box(px + 0.12, py + ph * 0.14, z0 - 0.27, pw * 0.5, 0.03, 0.012, "in:f4f4f0")
	box(px + 0.12, py + ph * 0.07, z0 - 0.27, pw * 0.34, 0.03, 0.012, "in:f4f4f0")

## an air conditioner on its two brackets (no maker's name on it)
func _aire(x: float, y: float) -> void:
	for bx: float in [x + 0.1, x + 0.67]:
		box(bx, y - 0.04, 0.0, 0.03, 0.04, 0.34, 0x6a6a6e)
	box(x, y, 0.03, 0.8, 0.55, 0.3, AIRE)
	box(x + 0.08, y + 0.08, 0.33, 0.4, 0.39, 0.012, 0x9a9a96)

## a flag sign of the bank standing out of the wall: navy, two white bars on each face
func _bandera(x: float) -> void:
	box(x, 2.5, 0.05, 0.1, 0.62, 0.72, AZUL)
	for fx: float in [x - 0.012, x + 0.1]:
		box(fx, 2.74, 0.2, 0.012, 0.05, 0.42, WHITE)
		box(fx, 2.88, 0.2, 0.012, 0.09, 0.42, WHITE)

# ---------------- the Calle Real: the shop and the bank ----------------
func _real_bajo() -> void:
	home()
	var tw := Rect2(TW0, 0.82, TW1 - TW0, 2.3 - 0.82)
	var td := _hueco(TD0, TD1, 2.3)
	sills.append(tw.position.y - _g(tw.get_center().x, 0.4))
	masonry(0.0, T_END, -1.5, BA1, [tw, td], [], "crema", "crema")
	for run: Array in [[0.03, TD0 - 0.02], [TD1 + 0.02, T_END]]:
		box(float(run[0]), -1.5, 0.0, float(run[1]) - float(run[0]), 1.5 + 0.7, 0.03, 0x8f8c86)
	_tienda(tw, td)
	door_tienda = _door((TD0 + TD1) / 2.0)
	# the bank: the cash machine's niche, two windows; a plate with its name on the pier by the corner
	var cj := Rect2(CJ0, _pie((CJ0 + CJ1) / 2.0), CJ1 - CJ0, 0.0)
	cj.size.y = HEAD - cj.position.y
	var wa := Rect2(WA0, SILL_B, WA1 - WA0, HEAD - SILL_B)
	var wb := Rect2(WB0, SILL_B, WB1 - WB0, HEAD - SILL_B)
	_sillar(T_END, _ln, [cj, wa, wb], BA1)
	_cajero(cj)
	_ventanal(wa, "HIPOTECAS", 0)
	_ventanal(wb, "PENSIONES", 1)
	_bandera(3.29)
	box(12.1, 1.45, 0.013, 0.36, 0.42, 0.03, AZUL)
	_text(BANCO, Vector3(12.28, 1.7, 0.058), 20, WHITE, 0.0026)
	box(12.16, 1.53, 0.043, 0.24, 0.012, 0.012, WHITE)
	_text(BANCO, Vector3(11.75, (BA0 + BA1) / 2.0 + 0.02, BAND + 0.015), 96, WHITE, 0.0042)
	_text(BANCO, Vector3(6.85, (BA0 + BA1) / 2.0 + 0.01, BAND + 0.015), 56, WHITE, 0.0042)

## The shop of nuts and sweets: a window and a door of wood, its board over them, a round ice-cream sign, an air
## conditioner; behind the window its shelves of jars and bags.
func _tienda(tw: Rect2, td: Rect2) -> void:
	_shut_t.append([_xf, tw])
	_shut_t.append([_xf, td])
	# the window: its frame of wood, a post in the middle; the display behind
	for q in [[tw.position.x, tw.position.y, 0.06, tw.size.y], [tw.end.x - 0.06, tw.position.y, 0.06, tw.size.y], [tw.position.x + 0.06, tw.end.y - 0.06, tw.size.x - 0.12, 0.06], [tw.position.x + 0.06, tw.position.y, tw.size.x - 0.12, 0.06],
			[tw.get_center().x - 0.025, tw.position.y + 0.06, 0.05, tw.size.y - 0.12]]:
		box(q[0], q[1], -0.09, q[2], q[3], 0.05, WOOD)
	box(tw.position.x - 0.05, tw.position.y - 0.06, 0.0, tw.size.x + 0.1, 0.06, 0.06, WOOD_D)
	var x0 := tw.position.x
	var x1 := tw.end.x
	var y0 := tw.position.y
	var y1 := tw.end.y
	var z0 := -DEEP
	var z1 := -DEEP - 0.5
	quad(Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x0, y0, z0), "in:b9935f", Vector3.UP)
	quad(Vector3(x0, y1, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3(x0, y1, z0), "in:f2e9d2", Vector3.DOWN)
	quad(Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), "in:ecdcb6", Vector3(0, 0, 1))
	quad(Vector3(x0, y0, z1), Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x0, y1, z1), "in:ecdcb6", Vector3(1, 0, 0))
	quad(Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), "in:ecdcb6", Vector3(-1, 0, 0))
	box(x0 + 0.15, y1 - 0.035, z1 + 0.2, x1 - x0 - 0.3, 0.018, 0.08, "luz")
	var hues: Array = ["in:c9362c", "in:e0a030", "in:6a9a3a", "in:d9cfb4", "in:8a5a3a", "in:d86a8a", "in:e9d27a", "in:b9532c"]
	for row in range(3):                                 # (its shelves: jars, bags and boxes)
		var sy := y0 + 0.02 + row * 0.47
		if row > 0:
			box(x0 + 0.03, sy - 0.03, z1 + 0.02, x1 - x0 - 0.06, 0.03, 0.34, "in:94703f")
		var n := 5
		for k in range(n):
			var jw := 0.12 + 0.03 * ((k + row) % 2)
			var jh := 0.2 + 0.07 * ((k * 2 + row) % 3)
			var jx := x0 + 0.08 + (x1 - x0 - 0.16 - 0.15) * k / (n - 1)
			box(jx, sy, z1 + 0.1 + 0.04 * (k % 2), jw, jh, 0.12, hues[(k * 3 + row * 5) % hues.size()])
	# the door: wood below, glass above
	var dx := td.position.x + 0.012
	var dw := td.size.x - 0.024
	var dy := td.position.y
	var dh := td.size.y - 0.012
	box(dx, dy, -0.32, dw, dh, 0.05, WOOD)
	box(dx + 0.12, dy + 0.14, -0.27, dw - 0.24, 0.72, 0.015, WOOD_D)
	box(dx + 0.13, dy + 1.0, -0.27, dw - 0.26, dh - 1.0 - 0.14, 0.012, "in:e6d9b8")
	box(dx + dw - 0.14, dy + 0.98, -0.255, 0.03, 0.2, 0.04, 0xb9a26a)
	box(td.position.x, -1.5, 0.0, td.size.x, 1.5 + td.position.y - 0.012, 0.1, STEP)
	# its board, the round sign beside it, the air conditioner over that
	box(0.75, 2.42, 0.0, 2.5, 0.44, 0.05, 0xe9e2cf)
	box(0.75, 2.4, 0.0, 2.5, 0.02, 0.062, WOOD_D)
	_text(TIENDA, Vector3(2.0, 2.64, 0.065), 56, 0x3a2a1e, 0.004)
	slab(oval(0.38, 2.6, 0.25, 0.25, 16), 0.05, 0.05, 0xc9362c)
	slab(oval(0.38, 2.6, 0.2, 0.2, 16), 0.065, 0.0, WHITE)
	_text("HELADOS", Vector3(0.38, 2.6, 0.08), 28, 0xc9362c, 0.0019)
	_aire(0.05, 2.9)

## The cash machine in its niche: blue all round, the machine of pale metal with its lit screen, its keys, its slots,
## a navy board over it. `cajero_spot`, `cajero_face`, `cajero_at`: where one stands at it, which way one looks, its screen.
func _cajero(r: Rect2) -> void:
	var x0 := r.position.x
	var w := r.size.x
	var y0 := r.position.y
	var h := r.size.y
	var cx := x0 + w / 2.0
	box(x0 + 0.012, y0, -0.32, w - 0.024, h - 0.012, 0.03, AZUL_C)
	box(x0, y0, -0.29, 0.012, h - 0.012, 0.29, AZUL_C)
	box(x0 + w - 0.012, y0, -0.29, 0.012, h - 0.012, 0.29, AZUL_C)
	box(x0 + 0.012, y0 + h - 0.024, -0.29, w - 0.024, 0.012, 0.29, AZUL_C)
	box(cx - 0.38, y0 + 0.5, -0.29, 0.76, 1.4, 0.14, 0xd8dade)
	box(cx - 0.19, y0 + 1.3, -0.15, 0.38, 0.3, 0.012, "in:2a6fd8")
	box(cx - 0.22, y0 + 0.98, -0.15, 0.44, 0.05, 0.12, 0x9a9da2)
	box(cx + 0.02, y0 + 1.03, -0.11, 0.16, 0.012, 0.07, 0x3a3d42)
	box(cx + 0.24, y0 + 1.42, -0.15, 0.08, 0.02, 0.012, 0x22252a)
	box(cx - 0.2, y0 + 0.74, -0.15, 0.4, 0.05, 0.012, 0x22252a)
	box(cx - 0.38, y0 + 1.95, -0.29, 0.76, 0.24, 0.05, AZUL)
	_text("CAJERO", Vector3(cx, y0 + 2.07, -0.225), 36, WHITE, 0.0028)
	box(x0 + 0.1, y0 + h - 0.06, -0.2, w - 0.2, 0.02, 0.1, "luz")
	box(x0, -1.5, 0.0, w, 1.5 + y0 - 0.012, 0.03, STEP)
	cajero_spot = spot(cx, 0.75)
	cajero_face = atan2(-transform.basis.z.x, -transform.basis.z.z)        # (into the wall: the frame's -z)
	cajero_at = transform * Vector3(cx, y0 + 1.45, -0.14)

# ---------------- the chamfer: the bank's door ----------------
func _chaflan() -> void:
	var ln := face(kb, kd)
	var r := _hueco((ln - DW) / 2.0, (ln + DW) / 2.0, 2.5)
	_sillar(0.0, ln, [r], BA1)
	_shut_b.append([_xf, r])
	# a frame of dark aluminium in the mouth of the hole; two leaves of glass, pale with the light behind
	for q in [[r.position.x, r.position.y, 0.05, r.size.y], [r.end.x - 0.05, r.position.y, 0.05, r.size.y], [r.position.x + 0.05, r.end.y - 0.05, r.size.x - 0.1, 0.05]]:
		box(q[0], q[1], -0.09, q[2], q[3], 0.05, ALU_D)
	var x0 := r.position.x + 0.05
	var w := r.size.x - 0.1
	var y0 := r.position.y
	var h := r.size.y - 0.05
	box(x0, y0, -0.3, w, h, 0.012, "in:c4d2d6")
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + w / 2.0 - 0.05, y0, 0.1, 2.1 - y0], [x0 + 0.06, y0, w - 0.12, 0.1], [x0 + 0.06, 2.1, w - 0.12, 0.06], [x0 + 0.06, y0 + h - 0.05, w - 0.12, 0.05]]:
		box(q[0], q[1], -0.27, q[2], q[3], 0.04, ALU_D)
	for hx: float in [x0 + w / 2.0 - 0.14, x0 + w / 2.0 + 0.11]:
		box(hx, 0.95, -0.23, 0.03, 0.42, 0.04, 0xc8cacc)
	box(x0 + 0.16, 1.32, -0.27, 0.24, 0.3, 0.012, WHITE)                    # (the hours, on the glass)
	box(r.position.x, -1.5, 0.0, r.size.x, 1.5 + r.position.y - 0.012, 0.12, STEP)
	_text(BANCO, Vector3(ln / 2.0, (BA0 + BA1) / 2.0 + 0.02, BAND + 0.015), 80, WHITE, 0.0042)
	door_banco = _door(ln / 2.0)
	home()

# ---------------- the Calle del Salvador: the bank's front ----------------
func _salvador_banco() -> void:
	var ln := face(kd, ke)
	var wc := Rect2(WC0, SILL_B, WC1 - WC0, HEAD - SILL_B)
	var wd := Rect2(WD0, SILL_B, WD1 - WD0, HEAD - SILL_B)
	var we := Rect2(WE0, SILL_B, WE1 - WE0, HEAD - SILL_B)
	var sd := _hueco(SD0, SD1, 0.0, 2.15)
	_sillar(0.0, ln, [wc, wd, sd, we], BA1)
	_ventanal(wc, "NÓMINA", 2)
	_ventanal(wd, "SEGUROS", 3)
	_ventanal(we, "AHORRO", 4)
	# the staff door: a flush leaf of navy, a slot of glass in it
	var x0 := sd.position.x + 0.012
	var w := sd.size.x - 0.024
	box(x0, sd.position.y, -0.32, w, sd.size.y - 0.012, 0.04, AZUL)
	box(x0 + w * 0.5 - 0.08, sd.position.y + 1.2, -0.28, 0.16, 0.6, 0.012, GLASS)
	box(x0 + w - 0.16, sd.position.y + 0.95, -0.28, 0.03, 0.22, 0.04, 0xc8cacc)
	box(sd.position.x, -1.5, 0.0, sd.size.x, 1.5 + sd.position.y - 0.012, 0.08, STEP)
	door_personal = _door((SD0 + SD1) / 2.0)
	# past the band: an air conditioner, the flag sign, the meters' hatch at the foot of the pier
	_aire(9.9, 2.7)
	_bandera(11.05)
	box(10.5, 0.4, 0.013, 0.44, 0.6, 0.03, 0x3a3d42)
	box(10.53, 0.43, 0.043, 0.38, 0.54, 0.012, 0x2c2e33)
	_text(BANCO, Vector3(2.3, (BA0 + BA1) / 2.0 + 0.02, BAND + 0.015), 96, WHITE, 0.0042)
	_text(BANCO, Vector3(7.0, (BA0 + BA1) / 2.0 + 0.01, BAND + 0.015), 56, WHITE, 0.0042)
	# where the bank's strip ends: its side, back to the line
	var lr := face(ke, ke2)
	masonry(0.0, lr, -1.5, BA1, [], [], "piedra", "piedra")
	box(0.0, -1.5, 0.0, lr - 0.03, 1.8, 0.03, "piedra_o")
	home()

# ---------------- the Calle del Salvador past the bank: the flats' door, the grey wall, the garage ----------------
func _salvador_oeste() -> void:
	var ln := face(ke2, kf)
	var pd := _hueco(PD0, PD1, 0.0, 2.5)
	var gar := _hueco(GA0, GA1, 0.0, 2.7)
	masonry(0.0, BRK, -1.5, GF, [pd], [], "ladrillo", "ladrillo")
	masonry(BRK, ln, -1.5, GF, [gar], [], "gris", "gris")
	for run: Array in [[0.05, PD0 - 0.02], [PD1 + 0.02, BRK]]:           # the piers' feet of grey stone
		box(float(run[0]), -1.5, 0.0, float(run[1]) - float(run[0]), 1.5 + pd.position.y + 0.6, 0.035, 0x8f9194)
	# the flats' door: two leaves of black iron and dark glass
	var x0 := pd.position.x + 0.012
	var w := pd.size.x - 0.024
	var y0 := pd.position.y
	var h := pd.size.y - 0.012
	box(x0, y0, -0.32, w, h, 0.02, GLASS)
	box(x0 + 0.04, y0 + 0.05, -0.3, w - 0.08, 0.5, 0.012, 0x232326)
	for q in [[x0, y0, 0.05, h], [x0 + w - 0.05, y0, 0.05, h], [x0 + w / 2.0 - 0.04, y0, 0.08, h], [x0 + 0.05, y0, w - 0.1, 0.05], [x0 + 0.05, y0 + h - 0.05, w - 0.1, 0.05], [x0 + 0.05, y0 + 0.58, w - 0.1, 0.04], [x0 + 0.05, y0 + 2.0, w - 0.1, 0.04]]:
		box(q[0], q[1], -0.27, q[2], q[3], 0.035, 0x1c1c1e)
	var bx := x0 + 0.14
	while bx < x0 + w - 0.1:
		if absf(bx - (x0 + w / 2.0)) > 0.07:
			box(bx, y0 + 0.62, -0.262, 0.018, 2.0 - 0.62, 0.018, 0x1c1c1e)
		bx += 0.11
	box(x0 + w / 2.0 + 0.07, y0 + 1.0, -0.235, 0.03, 0.2, 0.04, 0xb9a26a)
	box(pd.position.x - 0.02, -1.5, 0.0, pd.size.x + 0.04, 1.5 + pd.position.y - 0.012, 0.14, STEP)
	box(PD1 + 0.16, pd.end.y + 0.2, 0.0, 0.2, 0.26, 0.09, AIRE)                      # (a box of cables over it)
	door_pisos = _door((PD0 + PD1) / 2.0)
	# the two vents of the grey wall
	for vx: float in [3.0, 4.2]:
		box(vx, 2.68, 0.0, 0.3, 0.24, 0.02, 0xa5633f)
		for k in range(3):
			box(vx + 0.03, 2.71 + k * 0.07, 0.02, 0.24, 0.03, 0.012, 0x3a2a22)
	# the graffiti the photos have on the grey wall: the wall is handed to props.gd for a tag of the peñas (world.hand_tags)
	tag_at = _sp(4.0, 0.0)
	if "hand_tags" in W:
		W.hand_tags.append([tag_at, (_sp(4.0, 1.0) - tag_at).normalized(), 1.5, level + _g(4.0, 0.4)])
	# the garage: a white door of panels; the plate that keeps its way clear
	var gx := gar.position.x + 0.012
	var gw := gar.size.x - 0.024
	var gy := gar.position.y
	var gh := gar.size.y - 0.012
	box(gx, gy, -0.3, gw, gh, 0.04, 0xe9e6de)
	var y := gy + 0.5
	while y < gy + gh - 0.2:
		box(gx, y, -0.26, gw, 0.014, 0.012, 0xc4c0b4)
		y += 0.52
	box(gar.position.x, -1.5, 0.0, gar.size.x, 1.5 + gar.position.y - 0.012, 0.05, STEP)
	slab(oval(GA0 - 0.34, gar.position.y + 2.0, 0.17, 0.17, 14), 0.014, 0.014, 0xc9362c)
	slab(oval(GA0 - 0.34, gar.position.y + 2.0, 0.12, 0.12, 14), 0.028, 0.0, WHITE)
	_text("VADO", Vector3(GA0 - 0.34, gar.position.y + 2.0, 0.042), 20, 0x1c1c1e, 0.002)
	door_cochera = _door((GA0 + GA1) / 2.0)
	box(8.75, -1.5, 0.0, ln - 8.75, 1.5 + GF, 0.02, 0xe6e4dc)             # the white pier at the end
	home()

# ---------------- the navy band and the shelf of the bank's strip ----------------
## The band along the top of the bank: one piece round the corner, from where the shop ends on the Calle Real to
## where the air conditioner is on the Salvador. And the shelf of zinc over the strip that stands out on the Salvador.
func _banda() -> void:
	home()
	var s_end: Vector2 = kd + (ke - kd).normalized() * BAND_END
	var wall: Array = [Vector2(T_END, 0.0), kb, kd, s_end]
	var o: Array = [wall[0]]
	o.append_array(_paralela(wall, BAND))
	o.append(s_end)
	_cuerpo(o, [kd, kb], BA0, BA1, AZUL, 3)
	var poly := PackedVector2Array([kb, kd, ke, ke2, kc])
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, BA1, a.y), Vector3(b.x, BA1, b.y), Vector3(c.x, BA1, c.y), 0x7f8388, Vector3.UP)

# ---------------- shapes on the plan ----------------
## A line of points moved `off` out of itself (to the left of its way, where a front looks; negative: inwards), its
## corners mitred. An end slides along the wall it starts from when that wall's direction is given; otherwise it moves
## squarely.
func _paralela(p: Array, off: float, wd0 := Vector2.ZERO, wd1 := Vector2.ZERO) -> Array:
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
		if i == 0:
			if wd0 != Vector2.ZERO:
				var hit0 = Geometry2D.line_intersects_line(p[0], wd0, from[0], dirs[0])
				if hit0 != null:
					q = hit0
		elif i == n - 1:
			q = (from[n - 2] as Vector2) + (dirs[n - 2] as Vector2) * (p[n - 1] as Vector2).distance_to(p[n - 2])
			if wd1 != Vector2.ZERO:
				var hit1 = Geometry2D.line_intersects_line(p[n - 1], wd1, from[n - 2], dirs[n - 2])
				if hit1 != null:
					q = hit1
		else:
			var hit = Geometry2D.line_intersects_line(from[i - 1], dirs[i - 1], from[i], dirs[i])
			if hit != null:
				q = hit
		res.append(q)
	return res

## A body standing out of the walls: the faces of the line `outer` (from a wall, round, back to a wall) from y0 to y1,
## and its lids (1: the one below, 2: the one above), closed along the wall through the corners `back`.
func _cuerpo(outer: Array, back: Array, y0: float, y1: float, key, lids := 3) -> void:
	for i in range(outer.size() - 1):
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

# ---------------- the two floors above ----------------
## the courses of darker brick along a wall of the floors above: at the first floor's foot and under the eaves
func _cursos(x0: float, x1: float) -> void:
	box(x0, GF, 0.0, x1 - x0, 0.2, 0.03, "ladrillo_o")
	box(x0, GF + 0.2, 0.0, x1 - x0, 0.07, 0.07, "ladrillo_o")
	box(x0, TOP - 0.2, 0.0, x1 - x0, 0.09, 0.06, "ladrillo_o")
	box(x0, TOP - 0.11, 0.0, x1 - x0, 0.09, 0.12, "ladrillo_o")

## the single windows of both floors on the wall being built, their middles at `mids`
func _hilera(mids: Array) -> Array:
	var wins: Array = []
	for b: float in [GF, F2]:
		for c: float in mids:
			wins.append(Rect2(c - 0.55, b + 1.0, 1.1, 1.35))
	return wins

func _altos() -> void:
	var drops: Array = [0.35, 1.0, 0.0, 0.55, 0.8, 0.15, 0.45, 0.25, 1.0, 0.3, 0.6]
	# on the Calle Real
	home()
	var wins: Array = _hilera(R_SINGLES)
	masonry(0.0, _ln, BA1, TOP - 0.02, wins, [], "ladrillo", "ladrillo")
	var x := 0.0
	for m0: float in R_BAYS:                             # (its courses stop at each bay)
		_cursos(x, m0)
		x = m0 + BW
	_cursos(x, _ln - TWD)
	for i in range(wins.size()):
		_ventana(wins[i], drops[i % drops.size()])
	# the corner as Catastro has it, behind the tower
	var lc := face(kb, kc)
	masonry(0.0, lc, BA1, TOP - 0.02, [], [], "ladrillo", "ladrillo")
	# on the Salvador over the bank, 62 cm behind its front
	var le := face(kc, ke2)
	wins = _hilera(E_SINGLES)
	masonry(0.0, le, BA1, TOP - 0.02, wins, [], "ladrillo", "ladrillo")
	_cursos(TWD, le)
	for i in range(wins.size()):
		_ventana(wins[i], drops[(i + 4) % drops.size()])
	# and past the bank
	var lw := face(ke2, kf)
	wins = _hilera(O_SINGLES)
	masonry(0.0, lw, GF, TOP - 0.02, wins, [], "ladrillo", "ladrillo")
	_cursos(0.0, FB0)
	_cursos(FB1, lw)
	for i in range(wins.size()):
		_ventana(wins[i], drops[(i + 7) % drops.size()])
	home()
	# the glazed bays of the Calle Real
	for m0: float in R_BAYS:
		_torre([Vector2(m0, 0.0), Vector2(m0 + MW, MZ), Vector2(m0 + BW - MW, MZ), Vector2(m0 + BW, 0.0)], [], Vector2(1, 0), Vector2(1, 0), int(m0))
	# the tower of the corner: three glazed faces round the chamfer
	var a0 := Vector2(_ln - TWD, 0.0)
	var a5: Vector2 = kc + d2 * TWD
	var o: Array = [a0]
	o.append_array(_paralela([a0, kb, kc, a5], TZ))
	o.append(a5)
	_torre(o, [kc, kb], Vector2(1, 0), d2, 5)
	# the long shallow bay over the flats' door
	var q0: Vector2 = ke2 + d2 * FB0
	var q1: Vector2 = ke2 + d2 * FB1
	_torre([q0, q0 + d2 * 0.3 + n2 * 0.3, q1 - d2 * 0.3 + n2 * 0.3, q1], [], d2, d2, 9)
	home()

## A window of the upper floors in its hole: cream aluminium, a sill of concrete, its blind `drop` of the way down
func _ventana(r: Rect2, drop: float) -> void:
	box(r.position.x - 0.08, r.position.y - 0.07, 0.0, r.size.x + 0.16, 0.07, 0.08, CONCRETE)
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + w / 2.0 - 0.03, y0 + 0.06, 0.06, h - 0.12]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, ALU)
	if drop > 0.01:
		var d := maxf(0.12, h * drop)
		box(x0, y0 + h - d, -0.2, w, d, 0.02, BLIND)
		var y := y0 + h - d + 0.04
		while y < y0 + h - 0.03:
			box(x0, y, -0.18, w, 0.014, 0.012, BLIND_D)
			y += 0.09
	windows += 1

## A glazed bay from the first floor's foot to the eaves, on the plan `o` (from a wall, round, back to a wall; `back`:
## the wall's corners behind it): a slab under it, brick, and on each floor a strip of glass in cream aluminium with
## its sill and a grey trim over it; posts at its corners and along its faces, blinds part of the way down.
func _torre(o: Array, back: Array, wd0: Vector2, wd1: Vector2, first: int) -> void:
	home()
	_cuerpo(_paralela(o, 0.03, wd0, wd1), back, GF - 0.13, GF, CONCRETE, 1)
	var y := GF
	var strips: Array = []
	for b: float in [GF, F2]:
		var ys := b + 1.0
		var yh := b + 2.35
		_cuerpo(o, back, y, ys, "ladrillo", 0)
		_cuerpo(_paralela(o, 0.025, wd0, wd1), back, ys - 0.05, ys, CONCRETE, 3)
		_cuerpo(_paralela(o, -0.03, wd0, wd1), back, ys, yh, GLASS, 0)
		_cuerpo(_paralela(o, 0.05, wd0, wd1), back, yh, yh + 0.09, 0x8f9194, 3)
		strips.append(Vector2(ys, yh))
		y = yh
	_cuerpo(o, back, y, TOP - 0.02, "ladrillo", 0)
	for s: Vector2 in strips:                            # the posts at its corners
		for i in range(1, o.size() - 1):
			var v: Vector2 = o[i]
			drum(Vector3(v.x, s.x, v.y), 0.05, 0.05, s.y - s.x, ALU, 8)
	var drops: Array = [0.3, 0.62, 1.0, 0.2, 0.45, 0.0, 0.75]
	var pane := first
	for i in range(o.size() - 1):
		var ln := face(o[i], o[i + 1])
		var n := maxi(1, int(round(ln / 0.8)))
		for s: Vector2 in strips:
			box(0.05, s.y - 0.07, -0.03, ln - 0.1, 0.07, 0.045, ALU)
			box(0.05, s.x, -0.03, ln - 0.1, 0.05, 0.045, ALU)
			for k in range(1, n):
				box(ln * k / n - 0.025, s.x + 0.05, -0.03, 0.05, s.y - s.x - 0.12, 0.045, ALU)
			if ln > 0.7:
				for k in range(n):
					var dd: float = maxf(0.18, (s.y - s.x - 0.12) * float(drops[pane % drops.size()]))
					pane += 1
					if dd > 0.19:
						box(ln * k / n + 0.03, s.y - 0.07 - dd, -0.018, ln / n - 0.06, dd, 0.012, BLIND)
	home()
	bays += 1

# ---------------- the hidden saffron ----------------
## A saffron flower in a little pot of clay at the foot of the west side of the house, round the corner from the
## garage, where the Calle del Salvador does not see it (the user, 30 November 2026: "Buen sitio para el azafrán").
## The flower is the game's to take away; the pot stays.
const SAFFRON_ALONG := 8.5          # (the user, 2 Dec 2026: «el azafrán oculto más centrado»: in the middle of the walled
const SAFFRON_OFF := 4.2            # yard west of the house, salv_solar.gd; until then 6 m along and 0.4 m off its side)
func _azafran(outline: Array) -> void:
	home()
	var n := outline.size()
	var along := Vector2.ZERO                            # down the west side, from its corner on the Salvador
	for i in range(n):
		if (outline[i] as Vector2).distance_to(kf) < 0.05:
			for j: int in [(i + 1) % n, (i + n - 1) % n]:
				if (outline[j] as Vector2).distance_to(ke2) > 0.05:
					along = ((outline[j] as Vector2) - kf).normalized()
	if along == Vector2.ZERO:
		return
	var off := Vector2(-along.y, along.x)
	if off.dot(kf - kb) < 0.0:
		off = -off
	var at: Vector2 = kf + along * SAFFRON_ALONG + off * SAFFRON_OFF
	var g: float = ground(at.x, at.y) + 0.02
	drum(Vector3(at.x, g, at.y), 0.1, 0.14, 0.16, 0xb0623a, 10)
	drum(Vector3(at.x, g + 0.15, at.y), 0.12, 0.12, 0.012, 0x5a3a26, 10)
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
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "real_esquina", "hidden": true})      # (hidden: Sistemas keeps count of these)

# ---------------- the roof ----------------
func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

## The flat behind, the board of the eaves round the two streets, and a roof of tiles in two ranges that meet over
## the corner: a hip at each far end (no gables: the user, 30 November 2026), a facet over the chamfer, a valley
## behind.
func _tejado(upper: Array) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(upper)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), 0x8f8a80, Vector3.UP)
	var wall: Array = [Vector2(0.0, 0.0), kb, kc, kf]
	var e: Array = _paralela(wall, EAVE)
	var o: Array = [wall[0]]
	o.append_array(e)
	o.append(kf)
	_cuerpo(o, [kc, kb], TOP - 0.02, TOP + 0.03, WOOD_D, 3)
	var y0 := TOP + 0.05
	var yr := y0 + PITCH * RH
	var se: Vector2 = e[0]
	var e1: Vector2 = e[1]
	var e2: Vector2 = e[2]
	var wn: Vector2 = e[3]
	var ts := Vector2(RH, EAVE - RH)
	var sw := Vector2(0.0, EAVE - 2.0 * RH)
	var t: Vector2 = ts
	var hit = Geometry2D.line_intersects_line(Vector2(0.0, EAVE - RH), Vector2(1, 0), kc + n2 * (EAVE - RH), d2)
	if hit != null:
		t = hit
	var inner: Vector2 = sw
	hit = Geometry2D.line_intersects_line(Vector2(0.0, EAVE - 2.0 * RH), Vector2(1, 0), kc + n2 * (EAVE - 2.0 * RH), d2)
	if hit != null:
		inner = hit
	var tw: Vector2 = kf + n2 * (EAVE - RH) - d2 * RH
	var ws: Vector2 = kf + n2 * (EAVE - 2.0 * RH)
	roof([_v(se, y0), _v(e1, y0), _v(t, yr), _v(ts, yr)])
	roof([_v(e1, y0), _v(e2, y0), _v(t, yr)])
	roof([_v(e2, y0), _v(wn, y0), _v(tw, yr), _v(t, yr)])
	roof([_v(sw, y0), _v(ts, yr), _v(t, yr), _v(inner, y0)])
	roof([_v(inner, y0), _v(t, yr), _v(tw, yr), _v(ws, y0)])
	roof([_v(sw, y0), _v(se, y0), _v(ts, yr)])
	roof([_v(wn, y0), _v(ws, y0), _v(tw, yr)])
	for q in [[se, ts], [sw, ts], [wn, tw], [ws, tw], [e1, t], [e2, t]]:       # (the hips' tiles stop short of the eaves' corners)
		ridge(_v(q[0], y0).lerp(_v(q[1], yr), 0.08), _v(q[1], yr))
	ridge(_v(ts, yr), _v(t, yr))
	ridge(_v(t, yr), _v(tw, yr))

# ---------------- out of hours ----------------
## a shutter of grey slats down in each of these openings: [the frame it was built in, the opening]
func _cierres(list: Array) -> void:
	for it: Array in list:
		_xf = it[0]
		var r: Rect2 = it[1]
		var x0 := r.position.x + 0.012
		var w := r.size.x - 0.024
		box(x0, r.position.y, -0.17, w, r.size.y - 0.012, 0.02, SHUT)
		var y := r.position.y + 0.06
		while y < r.end.y - 0.05:
			box(x0, y, -0.15, w, 0.014, 0.012, SHUT_D)
			y += 0.09
	home()

func _within(hours: Dictionary, day: int, hour: float) -> bool:
	for span in hours.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

## The bank's hours (as the game's other bank, bancosancho.gd): Monday to Friday 8:30-14:30 (day 0 Monday ... 6
## Sunday). In Modo Golismeo always open.
func open_at(day: int, hour: float) -> bool:
	return golismeo() or (posmod(day, 7) <= 4 and hour >= 8.5 and hour < 14.5)

## The shop's hours (mine): Monday to Saturday 10-14 and 17-21, Sunday 11-14:30. In Modo Golismeo always open.
func shop_open_at(day: int, hour: float) -> bool:
	return golismeo() or _within(HOURS_T, day, hour)

## the bank open or shut: its shutters (the cash machine stays)
func set_open(on: bool) -> void:
	is_open = on
	if _abierto != null:
		_abierto.visible = on
	if _cerrado != null:
		_cerrado.visible = not on

## the shop open or shut: its shutters
func set_shop(on: bool) -> void:
	shop_open = on
	if _t_abierta != null:
		_t_abierta.visible = on
	if _t_cerrada != null:
		_t_cerrada.visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var day := int(game.weekday)
		var hour := float(game.clock)
		var want: bool = open_at(day, hour)
		if want != is_open:
			set_open(want)
		want = shop_open_at(day, hour)
		if want != shop_open:
			set_shop(want)
