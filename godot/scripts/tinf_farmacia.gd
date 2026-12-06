extends "res://scripts/obra.gd"
## The corner block of the Calle del Teniente Infante with the Avenida de Castilla-La Mancha (house castilla_b007 of the
## map), the chemist's below (the user, 5 December 2026: «A mano», after seeing the generic house). A block of flats of
## the seventies in red brick, a ground floor and three floors over it:
##   - the ground floor clad all round in big white panels, the word «farmacia» in grey letters along both streets, the
##     shop windows and the glass door, a lit green cross on an arm over each street, a lime cross on the avenue; at the
##     west end of the Teniente Infante the flats' doorway, a wooden door of two leaves in a frame of pink marble;
##   - the floors stand out half a metre over the ground floor, brick bands at each floor;
##   - on the Teniente Infante two bays with brown panels and two windows with white roller blinds half down, a
##     balcony set back between them (pale blue-grey wall, white rail, wooden ceiling); on the top floor the bays are
##     glazed in white frames and the balcony's rail is black;
##   - on the avenue a long balcony set back on every floor (white rails, wooden ceilings on beams, flower pots, the
##     air conditioners), a brown bay by the corner and bare brick round the corner;
##   - a brick eave at the top with a wooden ceiling, a flat roof behind.
## The board reads only «farmacia», as the real one, without the chemist's name or the year. The hours are mine; out of
## them the shutters come down and the crosses go out.
##
## Sources: Street View, 2024–2025, from four places in the two streets (the bays, the windows a floor, the shop
## windows, the doorway, the crosses). Left out: the chemist's name and the year on the board, the brands of the posters,
## the plate with a name by the avenue's door, the street signs.
##
## Frame: the town's own (x east, z south), lifted to the level of the fronts' ground. The block stands south of the
## Teniente Infante and west of the avenue: each front is built from its east or south end (face(a, b): x along it from
## `a`, +z out to the street), the Teniente Infante from the corner westwards, the avenue from its south end northwards.
## The floors are built on their own line, OUT in front of the ground floor's (the map's).

const HOUSE := "castilla_b007"
const NE := Vector2(7.07, 96.43)          # the corner of the two streets
const NW := Vector2(-2.47, 97.83)         # the Teniente Infante front's west end (the neighbour's party wall)
const SE := Vector2(11.41, 107.44)        # the avenue front's south end (the plumber's house)
const G := 3.5                            # the first floor
const STEP := 2.85                        # from floor to floor
const FLOORS := 3
const ROOF := 12.05                       # the eave's foot
const OUT := 0.45                         # how far the floors stand out over the ground floor
const BACK := 0.5                         # the balconies' walls, this far behind the ground floor's line
const BAND := 0.32                        # the brick bands at the floors: how high...
const PROUD := 0.05                       # ...and how far they stand out of the brick
const EAVE := 0.6                         # how far the eave stands out
const KAV := 0.012                        # the avenue's floors a hair higher than the Teniente Infante's: where they meet at the
                                          # corner nothing lies on one plane
const CLAD := 8.0                         # the white cladding along the Teniente Infante from the corner; the doorway after it
## the floors' bays: [kind, from, to] along each front (-1: its end)
const TI_BAYS := [["ladrillo", 0.0, 0.4], ["mirador", 0.4, 3.15], ["balcon", 3.15, 6.85], ["mirador", 6.85, 9.75], ["ladrillo", 9.75, -1.0]]
const AV_BAYS := [["ladrillo", 0.0, 0.2], ["balcon", 0.2, 6.6], ["mirador", 6.6, 8.7], ["ladrillo", 8.7, -1.0]]
## the chemist's holes on the ground floor: [from, to, a door?]
const TI_SHOP := [[0.85, 2.55, false], [3.5, 4.9, true], [5.9, 7.7, false]]
const AV_SHOP := [[0.5, 2.6, false], [3.2, 5.8, false], [6.8, 9.3, false]]
const TI_CROSS := 7.85                    # the lit cross on its arm, along the Teniente Infante from the corner...
const AV_CROSS := 1.0                     # ...and along the avenue from its south end
const CROSS_Y := 2.8                      # its middle over the ground
const HOURS := [[0, 4, 9.5, 14.0], [0, 4, 17.0, 20.5], [5, 5, 10.0, 14.0]]     # [first day, last day, from, to] (0 Monday)

const MADERA := 0x5a3a22                  # the doorway's dark wood
const MADERA_C := 0x7a5434                # the balconies' and the eave's wooden ceilings
const MARRON := 0x5b3d2a                  # the bays' brown panels
const MARCO := 0x4a3324                   # their windows' frames
const BLANCO := 0xeeeeea                  # white frames and rails
const ALU := 0xd6d8d8                     # the shop's pale aluminium
const GLASS := 0x1f2a33
const PERSIANA := 0xe8e4d8                # the white roller blinds
const LETRA := 0x454b54                   # the grey letters

var fits := false
var spread := 0.0                         # how far the ground of the two fronts falls, end to end
var windows := 0                          # the bays' windows (the glazed ones too)
var balconeras := 0                       # the doors on to the balconies
var balconies := 0
var miradors := 0
var glazed := 0
var letters := 0                          # the words «farmacia»
var doors := 0
var crosses := 0
var is_open := true
var lit_node: Node3D                      # what shows open (the lit insides, the lit crosses)...
var shut_node: Node3D                     # ...and shut (the shutters, the crosses out)
var faces := {}                           # name -> [a, b] of each front on the map (the ground floor's line)
var upper := {}                           # name -> [a, b] of the floors' line, OUT in front
var _lid: Array = []
var _lit: Array = []
var _down: Array = []
var _frames := {}

static var _poster_tex: ImageTexture

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	var name_of: String = String(key) if key is String else ""
	if name_of.begins_with("in:"):          # what is behind glass and lit
		var c: Color = Parts.col(name_of.substr(3).hex_to_int())
		var im := StandardMaterial3D.new()
		im.albedo_color = c
		im.emission_enabled = true
		im.emission = c
		im.emission_energy_multiplier = 0.28
		_mats[key] = im
		return im
	match name_of:
		"ladrillo":         # the pressed red brick (as the town's blocks of flats)
			var pk: String = Tex.pick("brick_red")
			if pk != "":
				m = Tex.mat(pk, Color(0.84, 0.6, 0.52))          # (browner than the town's: Street View)
			else:
				var tm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				tm.albedo_color = Color(0.74, 0.42, 0.32)
				m = tm
		"blanco":           # the ground floor's white panels (they face north and east: a little light of their own)
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.97, 0.96)), 0.22)
		"gresite":          # the balconies' pale blue-grey walls
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.7, 0.77, 0.84)), 0.1)
		"marmol":           # the doorway's pink marble
			m = _glow(Tex.mat("granite_tile_04@1.2", Color(1.0, 0.84, 0.78)), 0.1)
		"medianera":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.9, 0.86, 0.8)), 0.06)
		"cruz":             # the green cross, lit
			var cm := StandardMaterial3D.new()
			cm.albedo_color = Color(0.12, 0.85, 0.3)
			cm.emission_enabled = true
			cm.emission = Color(0.12, 0.95, 0.32)
			cm.emission_energy_multiplier = 1.6
			m = cm
		"cruz_v":           # the lime cross stuck on the avenue's panels
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.58, 0.8, 0.24)), 0.15)
		"vidrio":           # the top floor's glazing, catching the sky
			var vm := StandardMaterial3D.new()
			vm.albedo_color = Color(0.5, 0.62, 0.72)
			vm.metallic = 0.35
			vm.roughness = 0.12
			m = vm
		"cartel":           # the posters on the shop's glass
			var pm := StandardMaterial3D.new()
			pm.albedo_texture = _posters()
			pm.emission_enabled = true
			pm.emission_texture = pm.albedo_texture
			pm.emission_energy_multiplier = 0.25
			m = pm
		"cristal":          # glass you see through
			var gm := StandardMaterial3D.new()
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			gm.albedo_color = Color(0.55, 0.68, 0.74, 0.22)
			gm.roughness = 0.15
			gm.metallic_specular = 0.6
			gm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = gm
		_:
			return super(key)
	_mats[key] = m
	return m

## the shop's posters, drawn here: a pale blue ground, a white cross, a band of colour, lines of "words"
static func _posters() -> ImageTexture:
	if _poster_tex != null:
		return _poster_tex
	var n := 64
	var img := Image.create(n * 2, n, false, Image.FORMAT_RGB8)
	for side in range(2):
		var ground: Color = Color(0.32, 0.55, 0.8) if side == 0 else Color(0.93, 0.93, 0.95)
		var ink: Color = Color(0.96, 0.97, 1.0) if side == 0 else Color(0.85, 0.3, 0.38)
		for y in range(n):
			for x in range(n):
				var c := ground
				if absi(x - 32) < 5 and y > 10 and y < 34 or absi(y - 22) < 5 and x > 20 and x < 44:
					c = ink
				elif y > 42 and y < 48:
					c = Color(0.55, 0.8, 0.3) if side == 0 else Color(0.3, 0.5, 0.78)
				elif (y == 52 or y == 56) and x > 10 and x < 54:
					c = ink.darkened(0.1)
				img.set_pixel(side * n + x, y, c)
	img.generate_mipmaps()
	_poster_tex = ImageTexture.create_from_image(img)
	return _poster_tex

# ---------------- building it ----------------
func build(world, hd: Dictionary) -> void:
	W = world
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		_lid.append(Vector2(float(raw[i]), float(raw[i + 1])))
	var found := 0
	var skip: Array = []
	for i in range(_lid.size()):
		var p: Vector2 = _lid[i]
		var q: Vector2 = _lid[(i + 1) % _lid.size()]
		for e in [[NW, NE], [NE, SE]]:
			if p.distance_to(e[0]) < 0.3 and q.distance_to(e[1]) < 0.3:
				found += 1
				skip.append(i)
	fits = found == 2 and _lid.size() == 8
	if not fits:
		push_warning("tinf_farmacia.gd: the map's ring of %s is not the expected one" % HOUSE)
		return
	var lows := 99.0
	var highs := -99.0
	for e in [[NE, NW], [SE, NE]]:
		for t in range(9):
			var hh := MapData.height((e[0] as Vector2).lerp(e[1], t / 8.0))
			lows = minf(lows, hh)
			highs = maxf(highs, hh)
	level = (lows + highs) / 2.0 + 0.02
	spread = highs - lows
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	ring_walls(_lid, -1.5, ROOF + 0.3, "medianera", skip)
	# the floors' line: OUT in front of the map's, mitred at the corner
	var nti := _out(NE, NW)
	var nav := _out(SE, NE)
	var mid := (nti + nav).normalized()
	var corner: Vector2 = NE + mid * (OUT / mid.dot(nti))
	faces = {"teniente": [NE, NW], "avenida": [SE, NE]}
	upper = {"teniente": [corner, NW + nti * OUT], "avenida": [SE + nav * OUT, corner]}
	lit_node = Node3D.new()
	lit_node.name = "farmacia abierta"
	add_child(lit_node)
	shut_node = Node3D.new()
	shut_node.name = "farmacia cerrada"
	add_child(shut_node)
	_bajo_teniente()
	_bajo_avenida()
	_alto("teniente", TI_BAYS, 0.0)
	_alto("avenida", AV_BAYS, KAV)
	_alero()
	home()
	_commit()
	for c in _lit:
		(c as Callable).call()
	home()
	_commit_to(lit_node)
	for c in _down:
		(c as Callable).call()
	home()
	_commit_to(shut_node)
	set_open(true)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(_lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, ROOF)

## the way out of a front from `a` to `b` (face()'s +z)
func _out(a: Vector2, b: Vector2) -> Vector2:
	var d := (b - a).normalized()
	return Vector2(-d.y, d.x)

## the ground at a point of the map, over the level
func _g(p: Vector2) -> float:
	return MapData.height(p) - level

## the ground before the front being built, x along it (0.4 m out of the ground floor)
func _gx(x: float, z := 0.4) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return _g(Vector2(p.x, p.z))

## a point of the front's frame, on the map
func _en(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return Vector2(p.x, p.z)

## a frame round a hole, `w` wide, `out` proud
func _marco(r: Rect2, w: float, out: float, key, foot := false) -> void:
	box(r.position.x - w, r.position.y - (w if foot else 0.0), 0.0, w, r.size.y + w + (w if foot else 0.0), out, key)
	box(r.end.x, r.position.y - (w if foot else 0.0), 0.0, w, r.size.y + w + (w if foot else 0.0), out, key)
	box(r.position.x, r.end.y, 0.0, r.size.x, w, out, key)
	if foot:
		box(r.position.x, r.position.y - w, 0.0, r.size.x, w, out, key)

# ---------------- the ground floor ----------------
## the shop's holes along the front being built: their windows 0.45 m over the ground, the door down to it
func _huecos(list: Array) -> Array:
	var out: Array = []
	for s in list:
		var x0: float = s[0]
		var x1: float = s[1]
		var g := _gx((x0 + x1) / 2.0) - 0.02
		var top := minf(g + 2.45, G - BAND - 0.62)
		var foot: float = g if bool(s[2]) else g + 0.45
		out.append(Rect2(x0, foot, x1 - x0, top - foot))
	return out

func _bajo_teniente() -> void:
	var L := face(NE, NW)
	var holes := _huecos(TI_SHOP)
	var portal := Rect2(CLAD + 0.22, _gx(CLAD + 0.82) - 0.02, 1.2, 0.0)
	portal.size.y = G - BAND - 0.28 - portal.position.y
	masonry(0.0, CLAD, -1.5, G - BAND, holes, [], "blanco", "blanco")
	masonry(CLAD, L, -1.5, G - BAND, [portal], [], "marmol", "marmol")
	_juntas(0.0, CLAD, holes)
	for i in range(holes.size()):
		_escaparate(holes[i], bool(TI_SHOP[i][2]))
	_letras(1.15, 7.35, _gx(4.0))
	_cruz(TI_CROSS, _gx(TI_CROSS) + CROSS_Y)
	_portal(portal)
	home()

func _bajo_avenida() -> void:
	var L := face(SE, NE)
	var holes := _huecos(AV_SHOP)
	masonry(0.0, L, -1.5, G - BAND + KAV, holes, [], "blanco", "blanco")
	_juntas(0.0, L, holes)
	for i in range(holes.size()):
		_escaparate(holes[i], bool(AV_SHOP[i][2]))
	_letras(3.0, 10.6, _gx(6.0))
	_cruz(AV_CROSS, _gx(AV_CROSS) + CROSS_Y)
	# the lime cross stuck on the panels by the corner, the meters' box, an air conditioner hung by the plumber's
	var cg := _gx(10.85) + 1.6
	box(10.73, cg - 0.37, 0.0, 0.24, 0.74, 0.008, "cruz_v")
	box(10.48, cg - 0.12, 0.0, 0.74, 0.24, 0.006, "cruz_v")
	box(9.62, _gx(9.8) + 1.25, 0.0, 0.38, 0.5, 0.07, 0xe4e4e0)
	_aire(1.65, _gx(2.0) + 2.3, 0.006)          # (clear of the panels' joints)
	home()

## the joints of the white panels: one across at the windows' heads, one up from each hole's side
func _juntas(x0: float, x1: float, holes: Array) -> void:
	var head := 0.0
	for r: Rect2 in holes:
		head = maxf(head, r.end.y)
	box(x0 + 0.01, head + 0.04, 0.0, x1 - x0 - 0.02, 0.012, 0.004, 0xc8cacb)
	for r: Rect2 in holes:
		for x in [r.position.x, r.end.x]:
			box(float(x) - 0.006, head + 0.052, 0.0, 0.012, G - BAND - head - 0.06, 0.005, 0xc8cacb)

## «farmacia» in grey letters along the panels, spread wide from `x0` to `x1`, over the windows' heads
func _letras(x0: float, x1: float, g: float) -> void:
	var word := "farmacia"
	var y := minf(g + 2.86, G - BAND - 0.3)
	for i in range(word.length()):
		var x: float = lerpf(x0, x1, (i + 0.5) / word.length())
		_text(word[i], Vector3(x, y, 0.035), 96, LETRA, 0.0072)
	letters += 1

## a green cross on an arm, square to the front (seen up and down the street): lit while open, dark when shut
func _cruz(x: float, y: float) -> void:
	box(x - 0.03, y - 0.04, 0.0, 0.06, 0.08, 0.13, IRON)            # its arm
	var xf := _xf
	var arms := func(key) -> void:
		_xf = xf
		box(x - 0.045, y - 0.3, 0.33, 0.09, 0.6, 0.2, key)
		box(x - 0.043, y - 0.1, 0.13, 0.086, 0.2, 0.6, key)
		_xf = Transform3D.IDENTITY
	_lit.append(arms.bind("cruz"))
	_down.append(arms.bind(0x1e3a26))
	crosses += 1

## an air conditioner hung on the wall: its case, its fan's dark grille
func _aire(x: float, y: float, z: float) -> void:
	box(x, y, z, 0.8, 0.56, 0.28, 0xdcdcd8)
	box(x + 0.34, y + 0.08, z + 0.28, 0.4, 0.4, 0.006, 0x6a6a6a)

## a shop's window or its glass door: pale aluminium, glass you see through, posters stuck on the windows; the lit room
## behind (in the open look), a grey shutter (in the shut one)
func _escaparate(r: Rect2, door: bool) -> void:
	var a := r.position
	var b := r.end
	var z := -0.14
	var p0 := _en(a.x + 0.01, -0.33)
	var p1 := _en(b.x - 0.01, -0.33)
	var inward := _en(0.0, -1.0) - _en(0.0, 0.0)
	var q0: Vector2 = p0 + inward * 1.1
	var q1: Vector2 = p1 + inward * 1.1
	for e in [[a.x, a.y, 0.06, r.size.y], [b.x - 0.06, a.y, 0.06, r.size.y], [a.x, b.y - 0.07, r.size.x, 0.07], [a.x, a.y, r.size.x, 0.1]]:
		box(e[0], e[1], z - 0.03, e[2], e[3], 0.06, ALU)
	box(a.x + 0.06, a.y + 0.1, z, r.size.x - 0.12, r.size.y - 0.17, 0.006, "cristal")
	if door:
		var mid := (a.x + b.x) / 2.0
		box(mid - 0.025, a.y + 0.1, z + 0.006, 0.05, r.size.y - 0.17, 0.03, ALU)          # the two leaves meet
		box(mid - 0.12, a.y + 0.95, z + 0.036, 0.03, 0.35, 0.03, 0xb8b8b8)                 # the handles
		box(mid + 0.09, a.y + 0.95, z + 0.036, 0.03, 0.35, 0.03, 0xb8b8b8)
		box(a.x - 0.05, a.y - 0.02, -0.2, r.size.x + 0.1, 0.03, 0.26, 0x9a9a96)           # the step
		doors += 1
	else:
		# two posters stuck on the glass, one of each kind
		var w := minf(0.75, r.size.x * 0.3)
		var py := a.y + 0.55
		for k in range(2):
			var px: float = a.x + 0.2 + k * (r.size.x - 0.4 - w)
			var u0 := 0.5 * k
			quad(Vector3(px, py, z + 0.008), Vector3(px + w, py, z + 0.008), Vector3(px + w, py + w * 1.3, z + 0.008), Vector3(px, py + w * 1.3, z + 0.008), "cartel", Vector3(0, 0, 1), [Vector2(u0, 1), Vector2(u0 + 0.5, 1), Vector2(u0 + 0.5, 0), Vector2(u0, 0)])
	_frames[r] = _xf
	var lit := func() -> void:
		_sala(p0, p1, q1, q0, a.y + 0.02, b.y - 0.01, "in:eef0ee")
		_xf = _frames.get(r, Transform3D.IDENTITY)
		var cols := [0xd8e8f0, 0x6aa8d8, 0xe85a6a, 0x8cc63f, 0xf0c040, 0xf4f4f4]
		for h: float in [0.75, 1.2, 1.65]:
			if a.y + h > b.y - 0.2:
				continue
			box(a.x + 0.2, a.y + h, -1.38, r.size.x - 0.4, 0.025, 0.3, "in:f4f4f2")
			var x := a.x + 0.28
			var i := int(h * 10.0)
			while x < b.x - 0.35:
				box(x, a.y + h + 0.025, -1.32, 0.09, 0.14 + 0.05 * (i % 3), 0.08, cols[i % cols.size()])
				x += 0.16
				i += 1
		if door:
			box(a.x + 0.1, a.y + 0.02, -1.0, r.size.x - 0.2, 0.95, 0.35, "in:f0f0ec")         # the counter, seen through the door
		_xf = Transform3D.IDENTITY
	_lit.append(lit)
	var down := func() -> void:
		_xf = _frames.get(r, Transform3D.IDENTITY)
		box(a.x + 0.02, a.y + 0.01, -0.06, r.size.x - 0.04, r.size.y - 0.02, 0.025, 0x8e9294)
		var y := a.y + 0.12
		while y < b.y - 0.05:
			box(a.x + 0.02, y, -0.034, r.size.x - 0.04, 0.012, 0.004, 0x6e7274)
			y += 0.1
		_xf = Transform3D.IDENTITY
	_down.append(down)

## a lit room behind the glass, on the map: `p0`, `p1` at the glass, `q1`, `q0` at the back; its walls, ceiling and floor
func _sala(p0: Vector2, p1: Vector2, q1: Vector2, q0: Vector2, y0: float, y1: float, key) -> void:
	home()
	var r4 := [p0, p1, q1, q0]
	var c := (p0 + p1 + q0 + q1) / 4.0
	for i in range(1, 4):
		var u: Vector2 = r4[i]
		var v: Vector2 = r4[(i + 1) % 4]
		var dn := (c - (u + v) / 2.0).normalized()
		quad(Vector3(u.x, y0, u.y), Vector3(v.x, y0, v.y), Vector3(v.x, y1, v.y), Vector3(u.x, y1, u.y), key, Vector3(dn.x, 0.0, dn.y))
	var pts := PackedVector2Array(r4)
	var idx := Geometry2D.triangulate_polygon(pts)
	for t in range(0, idx.size(), 3):
		var A := pts[idx[t]]
		var B := pts[idx[t + 1]]
		var C := pts[idx[t + 2]]
		tri(Vector3(A.x, y1, A.y), Vector3(B.x, y1, B.y), Vector3(C.x, y1, C.y), 0xe4e4e0, Vector3.DOWN)
		tri(Vector3(A.x, y0, A.y), Vector3(B.x, y0, B.y), Vector3(C.x, y0, C.y), 0xb8b4ac, Vector3.UP)

## the flats' doorway: a wooden door of two leaves with raised panels, a wooden transom with a pane over it, in the pink
## marble; a step
func _portal(r: Rect2) -> void:
	var z := -DEEP + 0.06
	box(r.position.x, r.position.y, z - 0.03, r.size.x, r.size.y, 0.02, 0x2a1a10)
	var leaf_top := r.position.y + 2.3
	var mid := r.position.x + r.size.x / 2.0
	for leaf in [[r.position.x + 0.02, mid - 0.01], [mid + 0.01, r.end.x - 0.02]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, r.position.y + 0.01, z, x1 - x0, leaf_top - r.position.y - 0.01, 0.05, MADERA)
		for k in range(3):
			box(x0 + 0.09, r.position.y + 0.15 + k * 0.72, z + 0.05, x1 - x0 - 0.18, 0.58, 0.02, 0x6a4628)
	box(mid + 0.05, r.position.y + 1.0, z + 0.07, 0.04, 0.12, 0.03, 0xb89a50)
	box(r.position.x + 0.02, leaf_top + 0.02, z, r.size.x - 0.04, r.end.y - leaf_top - 0.04, 0.05, MADERA)
	box(r.position.x + 0.15, leaf_top + 0.1, z + 0.05, r.size.x - 0.3, maxf(0.05, r.end.y - leaf_top - 0.2), 0.01, GLASS)
	box(r.position.x - 0.05, r.position.y - 0.3, -DEEP - 0.04, r.size.x + 0.1, 0.31, DEEP + 0.07, 0x9a9a96)
	doors += 1

# ---------------- the floors ----------------
## the floors of a front, bay by bay: brick, the brown bays (glazed on the top floor), the balconies set back; the brick
## bands at each floor (the first one's foot is the ceiling over the pavement); `k` lifts the whole front a hair
func _alto(key: String, bays: Array, k: float) -> void:
	var a: Vector2 = upper[key][0]
	var b: Vector2 = upper[key][1]
	var L := face(a, b, k)
	var corner_at_start := key == "teniente"
	var spans: Array = []
	for bay in bays:
		spans.append([String(bay[0]), float(bay[1]), L if float(bay[2]) < 0.0 else float(bay[2])])
	for f in range(FLOORS):
		var yf: float = G + f * STEP
		var ytop: float = (G + (f + 1) * STEP - BAND) if f < FLOORS - 1 else ROOF - 0.02
		# the band under this floor, broken by the balconies (their slabs are the band there)
		var runs: Array = []
		var x := 0.0
		for s in spans:
			if s[0] == "balcon":
				if float(s[1]) > x + 0.01:
					runs.append([x, float(s[1])])
				x = float(s[2])
		if L > x + 0.01:
			runs.append([x, L])
		for rr in runs:
			var r0: float = rr[0]
			var r1: float = rr[1]
			if corner_at_start and r0 < 0.01:
				r0 = -0.07
			if not corner_at_start and r1 > L - 0.01:
				r1 = L + 0.07
			box(r0, yf - BAND, -OUT, r1 - r0, BAND, OUT + PROUD, "ladrillo")
		for s in spans:
			var x0: float = s[1]
			var x1: float = s[2]
			match String(s[0]):
				"ladrillo":
					masonry(x0, x1, yf, ytop, [], [], "ladrillo", "ladrillo")
				"mirador":
					if f < FLOORS - 1:
						_mirador(x0, x1, yf, ytop, f)
					else:
						_vidriera(x0, x1, yf, ytop)
				"balcon":
					_balcon(x0, x1, yf, f, key, k)
		# the open end over the neighbour's front (the floors stand out over it): brick between the bands
		var end_x := 0.0 if not corner_at_start else L
		var nx := -1.0 if not corner_at_start else 1.0
		quad(Vector3(end_x, yf, -OUT), Vector3(end_x, yf, 0.0), Vector3(end_x, ytop, 0.0), Vector3(end_x, ytop, -OUT), "ladrillo", Vector3(nx, 0, 0))
	home()

## a brown bay: brown panels round two windows with white roller blinds down, in brown frames (the first floor's tall)
func _mirador(x0: float, x1: float, yf: float, ytop: float, f: int) -> void:
	var tall := f == 0
	var r := Rect2(x0 + 0.2, yf + (0.45 if tall else 0.9), x1 - x0 - 0.4, 1.8 if tall else 1.3)
	masonry(x0, x1, yf, ytop, [r], [], MARRON, MARRON)
	window(r, MARCO, GLASS, 0)
	var drop := r.size.y * (0.72 if tall else 0.6)
	var mid := r.position.x + r.size.x / 2.0
	for half in [[r.position.x + 0.06, mid - 0.04], [mid + 0.04, r.end.x - 0.06]]:
		var hx0: float = half[0]
		var hx1: float = half[1]
		box(hx0, r.end.y - drop, -0.25, hx1 - hx0, drop - 0.06, 0.012, PERSIANA)
		for j in range(1, int(drop / 0.12)):
			box(hx0, r.end.y - drop + j * 0.12, -0.237, hx1 - hx0, 0.01, 0.004, 0xcfcabc)
	_marco(r, 0.07, 0.04, MARCO, true)
	windows += 1
	miradors += 1

## a glazed bay of the top floor: a brick sill, a big window in white frames, mullions and a transom
func _vidriera(x0: float, x1: float, yf: float, ytop: float) -> void:
	var r := Rect2(x0 + 0.1, yf + 0.55, x1 - x0 - 0.2, ytop - yf - 0.7)
	masonry(x0, x1, yf, ytop, [r], [], "ladrillo", "ladrillo")
	var z := -0.12
	box(r.position.x, r.position.y, z - 0.02, r.size.x, r.size.y, 0.01, "vidrio")
	var n := maxi(2, int(round(r.size.x / 0.85)))
	for i in range(n + 1):
		var mx: float = r.position.x + r.size.x * i / n - 0.035
		box(clampf(mx, r.position.x, r.end.x - 0.07), r.position.y, z, 0.07, r.size.y, 0.06, BLANCO)
	for yy in [r.position.y, r.end.y - 0.07, r.position.y + r.size.y * 0.68]:
		box(r.position.x + 0.07, float(yy), z + 0.001, r.size.x - 0.14, 0.07, 0.058, BLANCO)
	box(x0 + 0.05, r.position.y - 0.07, 0.0, x1 - x0 - 0.1, 0.07, 0.06, 0xb8b4ac)           # its sill
	windows += 1
	glazed += 1

## a balcony set back between the bays: its slab (brick edge, grey tiles, wooden ceiling under the next one), its pale
## wall with the doors on to it, brick returns at its ends, its rail (white; black on the Teniente Infante's top floor),
## pots and air conditioners
func _balcon(x0: float, x1: float, yf: float, f: int, key: String, k: float) -> void:
	var w := x1 - x0
	var zb := -OUT - BACK
	var yc: float = (G + (f + 1) * STEP - BAND) if f < FLOORS - 1 else ROOF - 0.02 - k      # (the eave is not lifted with the front)
	box(x0, yf - BAND, zb, w, BAND + 0.03, -zb + PROUD, "ladrillo")
	box(x0 + 0.005, yf + 0.03, zb + 0.005, w - 0.01, 0.004, -zb - 0.03, 0xa29c92)
	# the wall behind, with its doors
	var keep := _xf
	_xf = keep * Transform3D(Basis(), Vector3(0.0, 0.0, zb))
	var n := maxi(1, int(round(w / 2.1)))
	var holes: Array = []
	for i in range(n):
		var c := x0 + w * (i + 0.5) / n
		holes.append(Rect2(c - 0.45, yf + 0.03, 0.9, 2.2))
	masonry(x0, x1, yf + 0.03, yc, holes, [], "gresite", "gresite")
	for r: Rect2 in holes:
		window(r, MARCO, GLASS, 1)
		var drop := r.size.y * 0.35
		box(r.position.x + 0.05, r.end.y - drop, -0.25, r.size.x - 0.1, drop - 0.06, 0.012, PERSIANA)
		balconeras += 1
	if n > 1 and ((key == "teniente" and f == 1) or (key == "avenida" and f < 2)):
		_aire(x0 + w / n - 0.4, yf + 1.55, 0.0)        # (on the pier between the first two doors)
	_xf = keep
	# brick returns at both ends
	for e in [[x0, 1.0], [x1, -1.0]]:
		var ex: float = e[0]
		quad(Vector3(ex, yf + 0.03, zb), Vector3(ex, yf + 0.03, 0.0), Vector3(ex, yc, 0.0), Vector3(ex, yc, zb), "ladrillo", Vector3(float(e[1]), 0, 0))
	# the wooden ceiling (on beams on the avenue)
	var front: float = PROUD - 0.01 if f < FLOORS - 1 else -0.005
	box(x0 + 0.01, yc - 0.012, zb + 0.01, w - 0.02, 0.01, front - zb - 0.01, MADERA_C)
	if key == "avenida":
		var nb := maxi(2, int(w / 1.6))
		for i in range(1, nb):
			box(x0 + w * i / nb - 0.05, yc - 0.13, zb + 0.01, 0.1, 0.118, front - zb - 0.02, 0x6a4628)
	# the rail along its front, on the slab's edge
	var col: int = IRON if (key == "teniente" and f == FLOORS - 1) else BLANCO
	var zr := -0.03
	bar(Vector3(x0 + 0.02, yf + 1.0, zr), Vector3(x1 - 0.02, yf + 1.0, zr), 0.05, 0.04, col)
	bar(Vector3(x0 + 0.02, yf + 0.12, zr), Vector3(x1 - 0.02, yf + 0.12, zr), 0.03, 0.03, col)
	var nbal := maxi(2, int(w / 0.11))
	for i in range(1, nbal):
		var bx: float = x0 + w * i / nbal
		box(bx - 0.009, yf + 0.034, zr - 0.009, 0.018, 0.946, 0.018, col)
	# a few pots on the first floors
	if f < FLOORS - 1:
		var seedx := int(absf(x0 * 13.0)) + f * 7 + (3 if key == "avenida" else 0)
		for i in range(2 + seedx % 2):
			var px: float = x0 + 0.35 + fmod(seedx * 0.73 + i * 1.37, maxf(0.5, w - 0.7))
			drum(Vector3(px, yf + 0.034, -0.25), 0.11, 0.14, 0.2, 0xa0522d, 8)
			ball(Vector3(px, yf + 0.34, -0.25), 0.16, 0x3f6a2a, 0.8, 8, 5)
	balconies += 1

# ---------------- the eave and the roof ----------------
## a brick eave along both fronts, mitred at the corner, its ceiling of wooden boards; the flat roof behind
func _alero() -> void:
	home()
	var line: Array = [upper["avenida"][0], upper["avenida"][1], upper["teniente"][1]]
	# (both ends pulled in a little from the party walls, which run on the same lines)
	var dav: Vector2 = ((line[1] as Vector2) - (line[0] as Vector2)).normalized()
	var dti: Vector2 = ((line[2] as Vector2) - (line[1] as Vector2)).normalized()
	line[0] = (line[0] as Vector2) + dav * 0.06
	line[2] = (line[2] as Vector2) - dti * 0.06
	var outer := _offset(line, EAVE)
	var inner := _offset(line, -OUT - BACK - 0.02)
	_losa(inner, outer, ROOF - 0.02, ROOF + 0.3, 0x8f8d88, "ladrillo", "ladrillo")
	_losa(line, _offset(line, EAVE - 0.03), ROOF - 0.034, ROOF - 0.024, 0x8f8d88, MADERA_C, MADERA_C)
	flat(PackedVector2Array(_lid), ROOF + 0.27, 0x8f8d88)

## the outline `d` out from a line of points (mitred at its corners); the street is on the left going along
func _offset(pts: Array, d: float) -> Array:
	var out: Array = []
	for i in range(pts.size()):
		var n1 := Vector2.ZERO
		var n2 := Vector2.ZERO
		if i > 0:
			var s: Vector2 = ((pts[i] as Vector2) - (pts[i - 1] as Vector2)).normalized()
			n1 = Vector2(-s.y, s.x)
		if i < pts.size() - 1:
			var s2: Vector2 = ((pts[i + 1] as Vector2) - (pts[i] as Vector2)).normalized()
			n2 = Vector2(-s2.y, s2.x)
		if n1 == Vector2.ZERO:
			n1 = n2
		if n2 == Vector2.ZERO:
			n2 = n1
		var m := (n1 + n2).normalized()
		out.append((pts[i] as Vector2) + m * (d / maxf(0.3, m.dot(n1))))
	return out

## a slab between two lines (`inner`, `outer`) from y0 to y1: its top, its bottom, its edges along the outer line and
## the two ends
func _losa(inner: Array, outer: Array, y0: float, y1: float, top_key, under_key, edge_key) -> void:
	var poly := PackedVector2Array()
	for p: Vector2 in inner:
		poly.append(p)
	for i in range(outer.size() - 1, -1, -1):
		poly.append(outer[i])
	flat(poly, y1, top_key)
	var idx := Geometry2D.triangulate_polygon(poly)
	for t in range(0, idx.size(), 3):
		var a := poly[idx[t]]
		var b := poly[idx[t + 1]]
		var c := poly[idx[t + 2]]
		tri(Vector3(a.x, y0, a.y), Vector3(c.x, y0, c.y), Vector3(b.x, y0, b.y), under_key, Vector3.DOWN)
	var edge: Array = [inner[0]]
	edge.append_array(outer)
	edge.append(inner[inner.size() - 1])
	var c2 := Vector2.ZERO
	for v in poly:
		c2 += v / poly.size()
	for i in range(edge.size() - 1):
		var p: Vector2 = edge[i]
		var q: Vector2 = edge[i + 1]
		var s := (q - p).normalized()
		var n := Vector2(-s.y, s.x)                  # (along the outline: out, the street's side)
		if (i == 0 or i == edge.size() - 2) and n.dot((p + q) / 2.0 - c2) < 0.0:
			n = -n
		quad(Vector3(p.x, y0, p.y), Vector3(q.x, y0, q.y), Vector3(q.x, y1, q.y), Vector3(p.x, y1, p.y), edge_key, Vector3(n.x, 0.0, n.y))

# ---------------- the hours ----------------
## is the chemist's open then (weekday 0 = Monday)? Always in Modo Golismeo.
func open_at(day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	for h in HOURS:
		if day >= int(h[0]) and day <= int(h[1]) and hour >= float(h[2]) and hour < float(h[3]):
			return true
	return false

func set_open(on: bool) -> void:
	is_open = on
	if lit_node != null:
		lit_node.visible = on
		shut_node.visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game == null or not ("clock" in game) or not ("weekday" in game):
		return
	var o := open_at(int(game.weekday), float(game.clock))
	if o != is_open:
		set_open(o)

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)
