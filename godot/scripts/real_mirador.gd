extends "res://scripts/obra.gd"
## The house of the two glazed bays on the pedestrian Calle Real, west side, north of the brick house over the Paseo
## (the user, 29 November 2026: "Vamos a ponernos con el tramo peatonal de la calle real ... Iremos elemento por
## elemento, uno a uno, y con atención al detalle"; 30 November: "Vamos a terminar este lado de la calle"). Texturas's
## house real_9 (Catastro 4191006VJ5649S), handed over to be built by hand.
##
## Three floors. Below, salmon render over a pale blue-grey plinth, from the south (Street View of March 2013): a shop
## shut for good (its yellow board blank, its blue frames, the glass papered over, a notice to let, a blank light box
## on the corner), the garage's two leaves of wood under their grille, and the flats' door of wood in its frame of
## stone. Then, as it is today (the user's photo of 30 November 2026: "La Caixa es ahora Seguros Santalucía, así que
## cambialo para que se parezca a como es ahora y llámalo Seguros Santamaría"), the insurance agency "Seguros
## Santamaría": grey stone, a blue board along the top with the name in white (louvres in its south stretch), a flag
## sign, two great lit windows with a round column between them -- behind them the office: panelling of wood, the blue
## desk, a ring of light in the ceiling -- and its open lobby: white, a ceiling of wooden slats, the glazed screen and
## the door of the office on its south side. The two floors above stand 45 cm out over the street on their slab: brown
## brick, a band at each floor, two panels in relief under each window, grey aluminium windows with white blinds, and
## at the south end a glazed bay on each floor. Tiles on top, hipped.
##
## The agency's name is the user's; its lettering is plain (none of the real firm's marks). Its hours are those of the
## game's other insurance office (sopiss.gd): Monday to Friday 9-14 and 17-20; shut, its shutters are down over the two
## windows and over the office's door. The lobby is walked into (the bake cuts it out of the block: "porch" on real_9);
## the office is not entered. No characters. No lamps: what is lit glows.
##
## Frame: origin at the south end of the front (where the brick house ends), +x along it northwards, +z out of it
## (east, into the street). y = 0 the street at the flats' door. Measured: referencias/calle_real/LEEME.md.

const HOUSE := "real_9"
const NAME := "Seguros Santamaría"        # (the user, 30 Nov 2026)
const AZUL := 0x1f4fa0                    # the agency's blue
const AZUL_D := 0x183f84
const PA := Vector2(-88.0, 34.86)         # the front's south end, where the brick house (real_7) ends...
const PB := Vector2(-86.77, 17.01)        # ...and its north end, where the next house (salvador_10) begins
const V := 0.45                           # how far the two upper floors stand out over the street
const SOF := 3.2                          # the underside of their slab
const GF := 3.4                           # the first floor's foot
const F2 := 6.3                           # the second floor's
const TOP := 9.2
const PL := 0.85                          # the plinth's top
const HEAD := 2.5
const FW := 0.07                          # the shut shop's blue frames
const SD0 := 0.55                         # the shut shop's door...
const SD1 := 1.5
const SW0 := 1.7                          # ...its window...
const SW1 := 4.4
const SILL := 0.55
const NW0 := 4.75                         # ...and its narrow window
const NW1 := 5.3
const G0 := 5.9                           # the garage
const G1 := 8.6
const P0 := 9.35                          # the flats' door
const P1 := 10.45
const B0 := 10.7                          # where the agency's grey stone begins
const W10 := 11.0                         # its first window...
const W11 := 13.0
const W20 := 13.45                        # ...and its second, past the column
const W21 := 14.9
const SILL_A := 0.22
const HEAD_A := 2.45
const ROOM := 1.5                         # how far the office behind the windows goes back, past the wall
const FA0 := 2.5                          # the blue board: its foot...
const FA1 := 3.12                         # ...and its top
const L0 := 15.0                          # the lobby: from...
const L1 := 17.35                         # ...to...
const RD := 2.2                           # ...how deep...
const LH := 2.6                           # ...and its ceiling
const M0 := 1.1                           # the glazed bay: from...
const M1 := 4.1                           # ...to, on the wall...
const MW := 0.45                          # ...how far each slanted side runs along the front...
const MZ := 0.5                           # ...and how far it stands out of the wall
const SINGLES := [5.9, 8.9, 11.4, 13.6]   # the middles of the single windows of each upper floor
const WIDE := 16.1                        # ...and of the wide one, over the lobby
const HOURS := {0: [[9.0, 14.0], [17.0, 20.0]], 1: [[9.0, 14.0], [17.0, 20.0]], 2: [[9.0, 14.0], [17.0, 20.0]], 3: [[9.0, 14.0], [17.0, 20.0]],
	4: [[9.0, 14.0], [17.0, 20.0]]}       # (as the game's other insurance office: Mon-Fri 9-14 and 17-20; mine, not the user's)
const SALMON_P := 0x8d9ba6                # the plinth
const BLUE := 0x2a4f9a
const YELLOW := 0xe0b82e
const PAPER := 0xcfc6a6
const WHITE := 0xf0eee8
const CONCRETE := 0xc4c0b6
const ALU := 0x7a7c7e
const ALU_D := 0x2c2e33
const GLASS := 0x232e38
const STONE_G := 0x8f9194                 # the agency's stone...
const STONE_D := 0x6f7174                 # ...and its foot
const STONE_P := 0xcfc8b8
const WOOD := 0x6a4630
const WOOD_D := 0x4a2e22
const BLIND := 0xe6e2d8
const BLIND_D := 0xc4c0b4
const STEP := 0x8a8a86
const CABLE := 0x2a2a2c
const AIRE := 0xdcdcd6

var door_tienda: Vector2                  # before the shut shop's door, on the map
var door_cochera: Vector2                 # before the garage
var door_pisos: Vector2                   # before the flats' door
var door_agencia: Vector2                 # on the street before the agency's lobby...
var lobby: Vector2                        # ...and inside it
var lobby_room := 0.0                     # how high the lobby's ceiling is over its floor, in its middle
var lobby_floor := 0.0                    # how far its floor is over the map's ground there
var windows := 0                          # the windows of the two upper floors
var bays := 0                             # the glazed bays
var posts := 0                            # the slim posts that close the inside corners of its back
var sills: Array = []                     # how high over its ground each ground-floor window's sill is
var feet: Array = []                      # how far each door's foot is from the ground before it
var fits := false                         # the map's outline still has the front's two ends
var cut := false                          # the map's outline has the lobby cut out of it: it can be walked into
var is_open := true                       # the agency, within its hours
var _ln := 0.0
var _abierto: Node3D                      # the agency open (nothing to add: its windows show the office)
var _cerrado: Node3D                      # the agency shut: the shutters down over its windows and over the office's door

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	var name_of: String = String(key) if key is String else ""
	if name_of.begins_with("in:"):          # what is inside the lit office: its colour, glowing a little
		var c: Color = Parts.col(name_of.substr(3).hex_to_int())
		var im := StandardMaterial3D.new()
		im.albedo_color = c
		im.emission_enabled = true
		im.emission = c
		im.emission_energy_multiplier = 0.55
		_mats[key] = im
		return im
	match name_of:
		"rosa":             # the salmon render of the ground floor
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.87, 0.68, 0.58)), 0.3)
		"blanco":           # the white of the lobby and of the walls behind
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.95)), 0.3)
		"ladrillo", "ladrillo_o":       # the brown brick of the two floors; its darker courses
			var dark: bool = name_of == "ladrillo_o"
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
		"luz":              # the lights of the lobby and of the office (no lamp: a glow)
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
	level = MapData.height(PA + u * ((P0 + P1) / 2.0) + out * 0.45) + 0.02      # the floor: the street at the flats' door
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
	var b0 := Vector2(_ln, 0.0)
	var skip: Array = []                                 # the front (and the lobby cut into it, where the map has it) is built apart; the rest are plain walls
	var front := -1
	var turned := false
	var cut_in := false                                  # the map's outline has the lobby cut out of it (the bake's "porch")
	for i in range(ring.size()):
		var p: Vector2 = ring[i]
		var q: Vector2 = ring[(i + 1) % ring.size()]
		if _front(p) and _front(q):
			skip.append(i)
			front = i
			turned = _at(p, b0)
		if _at(p, Vector2(L0, -RD)):
			cut_in = true
	ring_walls(ring, -1.5, GF, "blanco", skip)
	ring_walls(ring, GF, TOP + 0.03, "ladrillo", skip)
	home()
	# (ring_walls sets each wall 2.5 cm inside its line: where two of them meet at an inside corner that leaves a slit
	# one sees through -- a slim post in each such corner)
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
			box(v.x - 0.03, -1.5, v.y - 0.03, 0.06, GF + 1.5, 0.06, "blanco")
			box(v.x - 0.03, GF, v.y - 0.03, 0.06, TOP + 0.01 - GF, 0.06, "ladrillo")
			posts += 1
	_bajo()
	_agencia()
	_alto()
	_tejado(ring)
	_commit()
	_abierto = _node("AgenciaAbierta")
	_cerrado = _node("AgenciaCerrada")
	_cierres()
	_commit_to(_cerrado)
	# what stops you: the house, but for its lobby; over the lobby only above its ceiling
	var hard: Array = []
	for i in range(rn):
		hard.append(ring[i])
		if i == front and not cut_in:
			var gap: Array = [Vector2(L1, 0.0), Vector2(L1, -RD), Vector2(L0, -RD), Vector2(L0, 0.0)]
			if not turned:
				gap.reverse()
			hard.append_array(gap)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(hard)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	_prism([Vector2(L0, 0.0), Vector2(L1, 0.0), Vector2(L1, -RD), Vector2(L0, -RD)], LH + 0.05, TOP)
	cut = cut_in
	door_tienda = spot((SD0 + SD1) / 2.0, 0.9)
	door_cochera = spot((G0 + G1) / 2.0, 0.9)
	door_pisos = spot((P0 + P1) / 2.0, 0.9)
	door_agencia = spot((L0 + L1) / 2.0, 1.0)
	lobby = spot((L0 + L1) / 2.0, -RD / 2.0)
	var fy := _suelo((L0 + L1) / 2.0, -RD / 2.0)
	lobby_room = LH - fy
	lobby_floor = fy - ground((L0 + L1) / 2.0, -RD / 2.0)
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

## whether a corner of the outline belongs to the front (the street's line, or the lobby cut into it)
func _front(p: Vector2) -> bool:
	return p.y > -RD - 0.15 and p.x > -0.3 and p.x < _ln + 0.3

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## where a door's foot goes: a little over the street before it
func _pie(x: float) -> float:
	return ground(x, 0.4) + 0.03

# ---------------- the ground floor: the shut shop, the garage, the flats' door ----------------
func _bajo() -> void:
	var sd := Rect2(SD0, _pie((SD0 + SD1) / 2.0), SD1 - SD0, 0.0)
	sd.size.y = HEAD - sd.position.y
	var sw := Rect2(SW0, SILL, SW1 - SW0, HEAD - SILL)
	var nw := Rect2(NW0, 1.0, NW1 - NW0, 1.4)
	var gar := Rect2(G0, _pie((G0 + G1) / 2.0), G1 - G0, 0.0)
	gar.size.y = 2.95 - gar.position.y
	var pd := Rect2(P0, _pie((P0 + P1) / 2.0), P1 - P0, 0.0)
	pd.size.y = 2.95 - pd.position.y
	for r: Rect2 in [sd, gar, pd]:
		feet.append(r.position.y - ground(r.get_center().x, 0.4))
	for r: Rect2 in [sw, nw]:
		sills.append(r.position.y - ground(r.get_center().x, 0.4))
	masonry(0.0, B0, -1.5, SOF, [sd, sw, nw, gar, pd], [], "rosa", "rosa")
	# the plinth, between the openings; under the shop's window a base of grey stone
	for run: Array in [[0.03, SD0 - FW], [SW1 + FW, G0 - 0.02], [G1 + 0.02, P0 - 0.13]]:
		box(float(run[0]), -1.5, 0.0, float(run[1]) - float(run[0]), 1.5 + PL, 0.03, SALMON_P)
	box(SW0 - FW, -1.5, 0.0, sw.size.x + 2.0 * FW, 1.5 + SILL - 0.06, 0.03, 0x8c8c88)
	_local(sd, sw, nw)
	_cochera(gar)
	_portal(pd)
	# between the garage and the flats' door: the meters' hatch, the bells' plate over it
	box(G1 + 0.12, 1.0, 0.0, 0.36, 0.5, 0.03, 0x9aa0a4)
	box(G1 + 0.15, 1.03, 0.03, 0.3, 0.44, 0.012, 0x868c90)
	box(G1 + 0.34, 1.62, 0.0, 0.14, 0.24, 0.03, ALU)
	box(G1 + 0.36, 1.67, 0.03, 0.1, 0.1, 0.012, 0x3a4048)
	# the cables along the wall, under the slab; a box of theirs
	box(0.05, 3.16, 0.012, B0 - 0.1, 0.02, 0.02, CABLE)
	box(G1 + 0.15, 2.96, 0.0, 0.2, 0.14, 0.07, 0x55565a)

## The shop shut for good: blue frames, the glass papered over from inside, a notice to let; its board blank; the
## narrow window past it; a blank light box standing out of the wall at the corner; an air conditioner.
func _local(sd: Rect2, sw: Rect2, nw: Rect2) -> void:
	# the frames on the wall
	box(sd.position.x - FW, -1.5, 0.0, FW, 1.5 + sd.end.y, 0.035, BLUE)
	box(sd.end.x, -1.5, 0.0, FW, 1.5 + sd.end.y, 0.035, BLUE)
	box(sd.position.x - FW, sd.end.y, 0.0, sd.size.x + 2.0 * FW, FW, 0.035, BLUE)
	for r: Rect2 in [sw, nw]:
		box(r.position.x - FW, r.position.y, 0.0, FW, r.size.y, 0.035, BLUE)
		box(r.end.x, r.position.y, 0.0, FW, r.size.y, 0.035, BLUE)
		box(r.position.x - FW, r.end.y, 0.0, r.size.x + 2.0 * FW, FW, 0.035, BLUE)
		box(r.position.x - FW, r.position.y - 0.06, 0.0, r.size.x + 2.0 * FW, 0.06, 0.06, BLUE)
	# the door: one leaf of glass, papered
	var x0 := sd.position.x + 0.012
	var w := sd.size.x - 0.024
	var y0 := sd.position.y
	var h := sd.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, PAPER)
	for q in [[x0, y0, 0.07, h], [x0 + w - 0.07, y0, 0.07, h], [x0 + 0.07, y0 + h - 0.07, w - 0.14, 0.07], [x0 + 0.07, y0, w - 0.14, 0.12], [x0 + 0.07, 2.05, w - 0.14, 0.05]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, BLUE)
	box(x0 + 0.12, y0 + 0.9, -0.215, 0.03, 0.34, 0.04, 0x2c2e33)
	box(sd.position.x, -1.5, 0.0, sd.size.x, 1.5 + sd.position.y - 0.012, 0.12, STEP)
	# the window: papered, the notice in the middle of it
	x0 = sw.position.x + 0.012
	w = sw.size.x - 0.024
	y0 = sw.position.y
	h = sw.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, PAPER)
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + w * 0.36, y0 + 0.06, 0.06, h - 0.12]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, BLUE)
	for k in range(1, 4):                                # (the sheets of paper: their edges)
		box(x0 + w * 0.36 + 0.06 + (w * 0.64 - 0.12) * k / 4.0, y0 + 0.06, -0.28, 0.012, h - 0.12, 0.012, 0xbdb492)
	var nx := x0 + w * 0.68
	box(nx - 0.32, 1.42, -0.265, 0.64, 0.4, 0.015, 0xe8731a)
	_text("SE ALQUILA", Vector3(nx, 1.66, -0.235), 48, 0xffffff, 0.0017)
	_text("LOCAL", Vector3(nx, 1.53, -0.235), 32, 0x2a221c, 0.0017)
	# the narrow window
	x0 = nw.position.x + 0.012
	w = nw.size.x - 0.024
	y0 = nw.position.y
	h = nw.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, PAPER)
	for q in [[x0, y0, 0.05, h], [x0 + w - 0.05, y0, 0.05, h], [x0 + 0.05, y0 + h - 0.05, w - 0.1, 0.05], [x0 + 0.05, y0, w - 0.1, 0.05]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, BLUE)
	# its board over the door and the window: yellow, the letters long gone
	box(sd.position.x - FW, HEAD + FW + 0.03, 0.0, sw.end.x + FW - (sd.position.x - FW), 0.5, 0.06, YELLOW)
	# the light box at the corner, blank
	box(0.24, 2.25, 0.05, 0.12, 0.8, 0.75, 0x1f3f80)
	box(0.228, 2.3, 0.1, 0.012, 0.7, 0.65, WHITE)
	box(0.36, 2.3, 0.1, 0.012, 0.7, 0.65, WHITE)
	var ax := (NW0 + NW1) / 2.0 - 0.4                    # the air conditioner over the narrow window
	for bx: float in [ax + 0.1, ax + 0.67]:
		box(bx, 2.56, 0.0, 0.03, 0.04, 0.34, 0x6a6a6e)
	box(ax, 2.6, 0.03, 0.8, 0.55, 0.3, AIRE)
	box(ax + 0.08, 2.68, 0.33, 0.4, 0.39, 0.012, 0x9a9a96)

## the garage: two leaves of boards, a grille of bars over them
func _cochera(r: Rect2) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var top := 2.5
	box(x0, y0, -0.32, w, top - y0, 0.05, WOOD)
	var n := int(round(w / 0.145))
	for k in range(1, n):
		box(x0 + w * k / n - 0.006, y0 + 0.04, -0.27, 0.012, top - y0 - 0.08, 0.012, WOOD_D)
	box(x0 + w / 2.0 - 0.03, y0, -0.27, 0.06, top - y0, 0.025, WOOD_D)
	box(x0 + w / 2.0 + 0.1, 1.05, -0.245, 0.03, 0.2, 0.035, 0x2a2a2c)
	box(x0, top, -0.32, w, 0.07, 0.08, WOOD_D)
	box(x0, top + 0.07, -0.3, w, r.end.y - 0.012 - top - 0.07, 0.02, 0x1c1a18)
	var bx := x0 + 0.06
	while bx < x0 + w - 0.04:
		box(bx, top + 0.07, -0.27, 0.022, r.end.y - 0.012 - top - 0.07, 0.022, WOOD_D)
		bx += 0.11
	box(r.position.x, -1.5, 0.0, r.size.x, 1.5 + r.position.y - 0.012, 0.1, STEP)

## the flats' door: two leaves of dark wood with raised panels, a grille over them, in a frame of pale stone
func _portal(r: Rect2) -> void:
	box(r.position.x - 0.13, -1.5, 0.0, 0.13, 1.5 + r.end.y, 0.04, STONE_P)
	box(r.end.x, -1.5, 0.0, 0.13, 1.5 + r.end.y, 0.04, STONE_P)
	box(r.position.x - 0.13, r.end.y, 0.0, r.size.x + 0.26, 0.13, 0.04, STONE_P)
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var top := 2.4
	box(x0, y0, -0.32, w, top - y0, 0.05, WOOD_D)
	for s: float in [0.0, 1.0]:
		var lx := x0 + s * w / 2.0
		for q in [[0.08, 0.14, 0.62], [0.08, 0.86, 0.62], [0.08, 1.58, 0.68]]:
			box(lx + float(q[0]), y0 + float(q[1]), -0.27, w / 2.0 - 0.16, float(q[2]), 0.015, 0x5a382a)
			box(lx + float(q[0]) + 0.07, y0 + float(q[1]) + 0.07, -0.255, w / 2.0 - 0.3, float(q[2]) - 0.14, 0.012, WOOD_D)
	box(x0 + w / 2.0 - 0.02, y0, -0.27, 0.04, top - y0, 0.03, 0x3a241a)
	box(x0 + w / 2.0 + 0.06, 1.05, -0.24, 0.03, 0.18, 0.04, 0xb9a26a)
	box(x0, top, -0.32, w, 0.07, 0.08, 0x3a241a)
	box(x0, top + 0.07, -0.3, w, r.end.y - 0.012 - top - 0.07, 0.02, 0x1c1a18)
	var bx := x0 + 0.07
	while bx < x0 + w - 0.04:
		box(bx, top + 0.07, -0.27, 0.02, r.end.y - 0.012 - top - 0.07, 0.02, 0x2a2a2c)
		bx += 0.1
	box(r.position.x, -1.5, 0.0, r.size.x, 1.5 + r.position.y - 0.012, 0.12, STEP)

# ---------------- the insurance agency ----------------
## Grey stone from the flats' door to the end of the front: its two windows with the column between them, the office
## seen through them, its lobby, the blue board along the top and the flag sign.
func _agencia() -> void:
	var w1 := Rect2(W10, SILL_A, W11 - W10, HEAD_A - SILL_A)
	var w2 := Rect2(W20, SILL_A, W21 - W20, HEAD_A - SILL_A)
	sills.append(SILL_A - ground(w1.get_center().x, 0.4))
	masonry(B0, L0, -1.5, SOF, [w1, w2], [], STONE_G, STONE_G)
	masonry(L1, _ln, -1.5, SOF, [], [], STONE_G, STONE_G)
	masonry(L0, L1, LH, SOF, [], [], STONE_G, STONE_G)
	box(B0, -1.5, 0.0, L0 - B0, 1.5 + 0.14, 0.03, STONE_D)
	box(L1, -1.5, 0.0, _ln - L1 - 0.02, 1.5 + 0.14, 0.03, STONE_D)
	for x: float in [B0 + 0.012, W11 + 0.012, L1 + 0.48]:      # (the joints of the stone, upright)
		box(x, 0.14, 0.0, 0.012, FA0 - 0.14, 0.012, STONE_D)
	# the windows: a slim frame of dark aluminium in the mouth of each hole; nothing behind but the office
	for r: Rect2 in [w1, w2]:
		for q in [[r.position.x, r.position.y, 0.04, r.size.y], [r.end.x - 0.04, r.position.y, 0.04, r.size.y], [r.position.x + 0.04, r.end.y - 0.04, r.size.x - 0.08, 0.04], [r.position.x + 0.04, r.position.y, r.size.x - 0.08, 0.04]]:
			box(q[0], q[1], -0.09, q[2], q[3], 0.05, ALU_D)
	# the round column between them
	drum(Vector3((W11 + W20) / 2.0, -0.3, 0.05), 0.15, 0.15, FA0 + 0.3, 0x7d7f83, 18)
	_oficina()
	# the blue board along the top: louvres over the first window, the name over the rest; the flag sign
	box(W10 - 0.1, FA0, 0.0, L1 + 0.2 - W10, FA1 - FA0, 0.08, AZUL)
	var y := FA0 + 0.09
	while y < FA1 - 0.08:
		box(W10 + 0.02, y, 0.08, W11 - W10 - 0.04, 0.03, 0.02, AZUL_D)
		y += 0.075
	for f: float in [0.0, 1.0 / 3.0, 2.0 / 3.0, 1.0]:
		box(lerpf(W10, W11 - 0.03, f), FA0 + 0.05, 0.08, 0.03, FA1 - FA0 - 0.1, 0.032, AZUL)
	_text(NAME, Vector3((W20 + L1) / 2.0, (FA0 + FA1) / 2.0 + 0.02, 0.095), 64, 0xf4f4f0, 0.0045)
	box((W20 + L1) / 2.0 - 0.9, FA0 + 0.09, 0.08, 1.8, 0.018, 0.012, 0xf4f4f0)
	box(B0 + 0.06, 2.42, 0.05, 0.1, 0.62, 0.72, AZUL)
	for x: float in [B0 + 0.048, B0 + 0.16]:
		box(x, 2.66, 0.2, 0.012, 0.05, 0.42, 0xf4f4f0)
		box(x, 2.8, 0.2, 0.012, 0.09, 0.42, 0xf4f4f0)
	# the meters' hatch on the pier past the lobby
	box(L1 + 0.1, 0.9, 0.0, 0.34, 0.5, 0.03, 0xe6e6e2)
	_vestibulo()

## The office seen through the two windows: one room behind both. A floor of grey, warm white walls, panelling of
## wood at the back, the blue desk with the name on it, a ring of light in the ceiling over it; past the column a
## blue stand with its notice and a cabinet. All of it glows a little: the office is lit. Nobody in it.
func _oficina() -> void:
	var x0 := W10 - 0.4
	var x1 := L0 - 0.02
	var z0 := -DEEP
	var z1 := -DEEP - ROOM
	var f := 0.12                                        # its floor: over the ground under it (which rises into the house), under the sills
	for q: Vector2 in [Vector2(x0, z0), Vector2(x1, z0), Vector2(x0, z1), Vector2(x1, z1)]:
		f = maxf(f, ground(q.x, q.y) + 0.03)
	f = minf(f, SILL_A - 0.03)
	var c := LH + 0.02
	quad(Vector3(x0, f, z1), Vector3(x1, f, z1), Vector3(x1, f, z0), Vector3(x0, f, z0), "in:9c9a94", Vector3.UP)
	quad(Vector3(x0, c, z1), Vector3(x1, c, z1), Vector3(x1, c, z0), Vector3(x0, c, z0), "in:f2efe8", Vector3.DOWN)
	quad(Vector3(x0, f, z1), Vector3(x1, f, z1), Vector3(x1, c, z1), Vector3(x0, c, z1), "in:efe9dc", Vector3(0, 0, 1))
	quad(Vector3(x0, f, z1), Vector3(x0, f, z0), Vector3(x0, c, z0), Vector3(x0, c, z1), "in:efe9dc", Vector3(1, 0, 0))
	quad(Vector3(x1, f, z0), Vector3(x1, f, z1), Vector3(x1, c, z1), Vector3(x1, c, z0), "in:efe9dc", Vector3(-1, 0, 0))
	# the panelling at the back, behind the desk: boards of wood, a door of the same in it
	box(x0 + 0.15, f, z1, 2.3, 2.3, 0.03, "in:b9935f")
	for k in range(1, 5):
		box(x0 + 0.15 + 2.3 * k / 5.0 - 0.006, f, z1 + 0.03, 0.012, 2.3, 0.012, "in:94703f")
	box(x0 + 2.65, f, z1, 0.9, 2.1, 0.03, "in:d9d2c2")
	box(x0 + 3.42, f + 0.95, z1 + 0.03, 0.03, 0.14, 0.04, "in:8a8c90")
	# the desk: blue, a white top, the name on its front
	var dx := W10 + 0.35
	box(dx, f, z1 + 0.5, 1.5, 1.02, 0.5, "in:1f4fa0")
	box(dx - 0.04, f + 1.02, z1 + 0.46, 1.58, 0.04, 0.58, "in:f4f4f0")
	box(dx + 0.1, f + 0.12, z1 + 1.0, 1.3, 0.03, 0.012, "luz")
	_text("Santamaría", Vector3(dx + 0.75, f + 0.62, z1 + 1.015), 48, 0xf4f4f0, 0.0026)
	box(dx + 0.25, f + 1.06, z1 + 0.6, 0.42, 0.3, 0.03, "in:2a2c30")              # (its screen, from behind)
	box(dx + 0.42, f + 1.06, z1 + 0.66, 0.08, 0.02, 0.12, "in:2a2c30")
	# the ring of light over it
	var rx := dx - 0.1
	var rz := z1 + 0.25
	for q in [[rx, rz, 1.7, 0.07], [rx, rz + 0.83, 1.7, 0.07], [rx, rz + 0.07, 0.07, 0.76], [rx + 1.63, rz + 0.07, 0.07, 0.76]]:
		box(float(q[0]), c - 0.02, float(q[1]), float(q[2]), 0.02, float(q[3]), "luz")
	# past the column: a blue stand with its notice, a low cabinet, a plant in its pot
	var sx := W20 + 0.35
	box(sx, f, z1 + 0.55, 0.5, 1.65, 0.1, "in:1f4fa0")
	box(sx + 0.05, f + 0.75, z1 + 0.65, 0.4, 0.75, 0.012, "in:f4f4f0")
	_text("HOGAR", Vector3(sx + 0.25, f + 1.34, z1 + 0.68), 32, 0x1f4fa0, 0.0016)
	_text("COCHE", Vector3(sx + 0.25, f + 1.2, z1 + 0.68), 32, 0x1f4fa0, 0.0016)
	_text("VIDA", Vector3(sx + 0.25, f + 1.06, z1 + 0.68), 32, 0x1f4fa0, 0.0016)
	box(x1 - 0.5, f, z1 + 0.03, 0.42, 0.8, 0.4, "in:d9d2c2")
	drum(Vector3(x1 - 0.29, f + 0.8, z1 + 0.23), 0.1, 0.13, 0.2, "in:8a5a3a", 10)
	drum(Vector3(x1 - 0.29, f + 1.0, z1 + 0.23), 0.2, 0.06, 0.5, "in:4a8a4a", 8)
	box(W20 - 0.02, c - 0.02, z1 + 0.5, 1.2, 0.02, 0.07, "luz")

## how high the lobby's floor is at a spot of it: it follows the ground, a finger over it
func _suelo(x: float, z: float) -> float:
	return ground(x, z) + 0.015

## The lobby: open to the street, white, a ceiling of wooden slats with two lights; on its south side the office's
## glazed screen (the lit office pale behind it) and its door; a board of notices at the back. Its floor follows the
## ground.
func _vestibulo() -> void:
	var lo := -0.3
	quad(Vector3(L0, lo, 0.0), Vector3(L0, lo, -RD), Vector3(L0, LH, -RD), Vector3(L0, LH, 0.0), "blanco", Vector3(1, 0, 0))
	quad(Vector3(L1, lo, -RD), Vector3(L1, lo, 0.0), Vector3(L1, LH, 0.0), Vector3(L1, LH, -RD), "blanco", Vector3(-1, 0, 0))
	quad(Vector3(L0, lo, -RD), Vector3(L1, lo, -RD), Vector3(L1, LH, -RD), Vector3(L0, LH, -RD), "blanco", Vector3(0, 0, 1))
	quad(Vector3(L0, LH, -RD), Vector3(L1, LH, -RD), Vector3(L1, LH, 0.0), Vector3(L0, LH, 0.0), 0xa9814f, Vector3(0, -1, 0))
	var sz := -0.12
	while sz > -RD + 0.05:                               # (the slats: the gaps between them)
		box(L0, LH - 0.012, sz, L1 - L0, 0.012, 0.025, 0x6f5230)
		sz -= 0.13
	quad(Vector3(L0, _suelo(L0, 0.1), 0.1), Vector3(L1, _suelo(L1, 0.1), 0.1), Vector3(L1, _suelo(L1, -RD), -RD), Vector3(L0, _suelo(L0, -RD), -RD), 0x9a9690, Vector3.UP)
	for z: float in [-0.75, -1.65]:
		box((L0 + L1) / 2.0 - 0.1, LH - 0.045, z, 0.2, 0.03, 0.2, "luz")
	# the screen: glass in dark aluminium, the door at the far end of it
	var z0 := -RD + 0.12
	var z1 := -0.3
	box(L0 + 0.012, 0.0, z0 + 0.02, 0.012, 2.28, z1 - z0 - 0.04, "in:b9c6c8")
	for q in [[z0, 0.06], [z0 + 0.95, 0.06], [z1 - 0.06, 0.06]]:
		box(L0, 0.0, float(q[0]), 0.05, 2.3, float(q[1]), ALU_D)
	box(L0, 2.24, z0 + 0.06, 0.05, 0.06, z1 - z0 - 0.12, ALU_D)
	box(L0, 0.0, z0 + 1.01, 0.05, 0.1, z1 - z0 - 1.07, ALU_D)
	box(L0 + 0.05, 0.95, z0 + 0.78, 0.04, 0.4, 0.03, 0xc8cacc)
	box(L0 + 0.024, 1.45, z0 + 1.2, 0.012, 0.3, 0.42, AZUL)                   # (the hours, on the glass)
	box(L0 + 0.036, 1.5, z0 + 1.25, 0.012, 0.2, 0.32, 0xf4f4f0)
	# the board of notices at the back
	box(L0 + 0.75, 1.15, -RD, 0.9, 0.65, 0.03, 0x9a7a4a)
	for q in [[0.06, 0.3, 0.24, 0.3], [0.36, 0.08, 0.2, 0.26], [0.6, 0.28, 0.22, 0.3]]:
		box(L0 + 0.75 + float(q[0]), 1.15 + float(q[1]), -RD + 0.03, float(q[2]), float(q[3]), 0.012, 0xf0eee8)

## Out of hours: a shutter of grey slats down in each of the two windows, and one before the office's screen in the lobby
func _cierres() -> void:
	for win: Array in [[W10, W11], [W20, W21]]:
		var x0: float = float(win[0]) + 0.012
		var w: float = float(win[1]) - float(win[0]) - 0.024
		box(x0, SILL_A, -0.17, w, HEAD_A - SILL_A - 0.012, 0.02, 0x9a9c9e)
		var y := SILL_A + 0.06
		while y < HEAD_A - 0.05:
			box(x0, y, -0.15, w, 0.014, 0.012, 0x7c7e82)
			y += 0.09
	var z0 := -RD + 0.1
	var ln := RD - 0.38
	box(L0 + 0.1, 0.0, z0, 0.02, 2.36, ln, 0x9a9c9e)
	var sy := 0.06
	while sy < 2.32:
		box(L0 + 0.12, sy, z0, 0.012, 0.014, ln, 0x7c7e82)
		sy += 0.09

# ---------------- the two floors above ----------------
func _alto() -> void:
	# the slab they stand out on, and the two cheeks of brick at its ends
	box(0.0, SOF, 0.0, _ln, GF - SOF, V, CONCRETE)
	quad(Vector3(0.0, GF, 0.0), Vector3(0.0, GF, V), Vector3(0.0, TOP + 0.03, V), Vector3(0.0, TOP + 0.03, 0.0), "ladrillo", Vector3(-1, 0, 0))
	quad(Vector3(_ln, GF, V), Vector3(_ln, GF, 0.0), Vector3(_ln, TOP + 0.03, 0.0), Vector3(_ln, TOP + 0.03, V), "ladrillo", Vector3(1, 0, 0))
	face(Vector2(0.0, V), Vector2(_ln, V))
	var wins: Array = []
	for b: float in [GF, F2]:
		for c: float in SINGLES:
			wins.append(Rect2(c - 0.55, b + 1.0, 1.1, 1.3))
		wins.append(Rect2(WIDE - 0.95, b + 1.0, 1.9, 1.3))
	masonry(0.0, _ln, GF, TOP - 0.02, wins, [], "ladrillo", "ladrillo")
	for b: float in [GF, F2]:                           # the band at each floor
		box(0.0, b, 0.0, _ln, 0.28, 0.03, "ladrillo_o")
	box(0.0, TOP - 0.2, 0.0, _ln, 0.09, 0.06, "ladrillo_o")              # the courses under the eaves
	box(0.0, TOP - 0.11, 0.0, _ln, 0.09, 0.12, "ladrillo_o")
	for i in range(wins.size()):
		var r: Rect2 = wins[i]
		_ventana(r, [0.35, 1.0, 0.0, 0.55, 0.8, 0.0, 0.45, 0.2, 1.0, 0.3][i % 10])
		# the panels in relief under it
		var n := 3 if r.size.x > 1.5 else 2
		var pw := (r.size.x - 0.1 * (n - 1)) / n
		for k in range(n):
			box(r.position.x + k * (pw + 0.1), r.position.y - 0.72, 0.0, pw, 0.44, 0.02, "ladrillo_o")
	_mirador(GF, 0.3)
	_mirador(F2, 0.62)
	_aire(6.95, F2 + 0.45)
	_aire(7.0, F2 + 1.15)
	_aire(12.1, F2 + 1.2)
	home()

## A window of the upper floors in its hole: grey aluminium, a sill of concrete, its blind `drop` of the way down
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

## the plan of the glazed bay, `off` inside its faces: from the wall, out along the slant, along the front, back
func _bay(off: float) -> Array:
	var n := Vector2(-MZ, MW).normalized()
	var ax := M0 + off / absf(n.x)
	var z := MZ - off
	var bx := ax + z * MW / MZ
	return [Vector2(ax, 0.0), Vector2(bx, z), Vector2(M0 + M1 - bx, z), Vector2(M0 + M1 - ax, 0.0)]

## the three faces of a stretch of the bay from y0 to y1, and its two lids
func _franja(p: Array, y0: float, y1: float, key) -> void:
	for i in range(3):
		var a: Vector2 = p[i]
		var b: Vector2 = p[i + 1]
		var d := (b - a).normalized()
		quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), key, Vector3(-d.y, 0.0, d.x))
	for y: float in [y0, y1]:
		quad(Vector3(p[0].x, y, p[0].y), Vector3(p[1].x, y, p[1].y), Vector3(p[2].x, y, p[2].y), Vector3(p[3].x, y, p[3].y), key, Vector3.DOWN if y == y0 else Vector3.UP)

## A glazed bay on the floor whose foot is at b: a slab, an apron of brick, glass in grey aluminium on its three faces
## (two double windows in front, one pane on each slant), a head of brick and its lid; the blinds `drop` of the way down.
func _mirador(b: float, drop: float) -> void:
	var y0 := b + 0.5
	var ya := b + 0.62
	var yg := b + 1.02
	var yh := b + 2.42
	var yt := b + 2.62
	_franja(_bay(-0.04), y0, ya, CONCRETE)
	_franja(_bay(0.0), ya, yg, "ladrillo")
	_franja(_bay(0.03), yg - 0.015, yh + 0.015, GLASS)
	_franja(_bay(0.0), yh, yt, "ladrillo")
	_franja(_bay(-0.05), yt, yt + 0.08, CONCRETE)
	var p: Array = _bay(0.0)
	var bx: float = p[1].x
	var cx: float = p[2].x
	# the posts: at the wall, at the two corners, between the front's two windows and in the middle of each
	for q in [[p[0].x, 0.0, 0.06], [p[3].x - 0.06, 0.0, 0.06]]:
		box(float(q[0]), yg, float(q[1]), 0.06, yh - yg, float(q[2]), ALU)
	for x: float in [bx - 0.035, cx - 0.035]:
		box(x, yg, MZ - 0.06, 0.07, yh - yg, 0.075, ALU)
	box((bx + cx) / 2.0 - 0.04, yg, MZ - 0.05, 0.08, yh - yg, 0.065, ALU)
	for f: float in [0.25, 0.75]:
		box(lerpf(bx, cx, f) - 0.025, yg, MZ - 0.05, 0.05, yh - yg - 0.2, 0.065, ALU)
	# the rails: at the sill, under the blinds' boxes, at the head
	var r: Array = _bay(0.01)
	for i in range(3):
		var a: Vector2 = r[i]
		var c: Vector2 = r[i + 1]
		for y: float in [yg + 0.03, yh - 0.2, yh - 0.03]:
			bar(Vector3(a.x, y, a.y), Vector3(c.x, y, c.y), 0.05, 0.06, ALU)
	# the blinds of the front's two windows
	var d := maxf(0.2, (yh - yg) * drop)
	for s: float in [0.0, 1.0]:
		var x0 := lerpf(bx, cx, s * 0.5) + 0.05
		var w := (cx - bx) / 2.0 - 0.1
		var dd := d if s < 0.5 else maxf(0.2, d * 0.55)
		box(x0, yh - 0.06 - dd, MZ - 0.018, w, dd, 0.012, BLIND)
	bays += 1

## an air conditioner on its two brackets (no maker's name on it)
func _aire(x: float, y: float) -> void:
	for bx: float in [x + 0.1, x + 0.67]:
		box(bx, y - 0.04, 0.0, 0.03, 0.04, 0.34, 0x6a6a6e)
	box(x, y, 0.03, 0.8, 0.55, 0.3, AIRE)
	box(x + 0.08, y + 0.08, 0.33, 0.4, 0.39, 0.012, 0x9a9a96)

# ---------------- the roof ----------------
## A roof of four slopes over x0..x1, from zf (the street's side) back to zb: its ridge along the street, a hip at each
## end (no gables: the user, 30 November 2026).
func _cuatro(x0: float, x1: float, zf: float, zb: float, y: float, pitch: float) -> void:
	var r := (zf - zb) / 2.0
	var zm := (zf + zb) / 2.0
	var yr := y + pitch * r
	var a := Vector3(x0, y, zf)
	var b := Vector3(x1, y, zf)
	var c := Vector3(x1, y, zb)
	var d := Vector3(x0, y, zb)
	var t0 := Vector3(x0 + r, yr, zm)
	var t1 := Vector3(x1 - r, yr, zm)
	roof([a, b, t1, t0])
	roof([c, d, t0, t1])
	roof([b, c, t1])
	roof([d, a, t0])
	for q in [[a, t0], [d, t0], [b, t1], [c, t1]]:       # (the hips' tiles stop short of the eaves' corners)
		ridge((q[0] as Vector3).lerp(q[1], 0.08), q[1])
	ridge(t0, t1)

## The flat behind, and two hipped roofs of tiles: one over the front range, one over the block behind it (the house
## steps in on its north side 4.6 m back: the second roof keeps to that line).
func _tejado(ring: Array) -> void:
	pieces += 1
	var poly := PackedVector2Array(ring)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), 0x8f8a80, Vector3.UP)
	box(0.0, TOP - 0.02, V, _ln, 0.05, 0.4, WOOD_D)                                # the board under the eaves
	var north := _ln                                                             # where the block behind ends to the north
	for q in ring:
		var v: Vector2 = q
		if v.y < -3.0 and v.y > -6.0 and v.x > _ln * 0.6:
			north = minf(north, v.x)
	_cuatro(0.0, _ln, V + 0.4, -4.6, TOP + 0.05, 0.36)
	_cuatro(-0.6, north, -4.6, -15.4, TOP + 0.05, 0.36)

# ---------------- its hours ----------------
func _within(hours: Dictionary, day: int, hour: float) -> bool:
	for span in hours.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

## The agency's hours (as the game's other insurance office, sopiss.gd): Monday to Friday 9-14 and 17-20 (day 0
## Monday ... 6 Sunday). In Modo Golismeo always open.
func open_at(day: int, hour: float) -> bool:
	return golismeo() or _within(HOURS, day, hour)

## the agency open or shut: its shutters (the lobby stays open)
func set_open(on: bool) -> void:
	is_open = on
	if _abierto != null:
		_abierto.visible = on
	if _cerrado != null:
		_cerrado.visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var want: bool = open_at(int(game.weekday), float(game.clock))
		if want != is_open:
			set_open(want)
