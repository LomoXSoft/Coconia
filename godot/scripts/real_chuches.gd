extends "res://scripts/obra.gd"
## The house of the sweet shop on the pedestrian Calle Real, west side, next to the bank's corner: the fifth piece of
## the street (the user, 30 November 2026: "3. Casa de chucherías"), after the bank's corner and its gated recess
## (real_banco.gd), the way in (real_entrada.gd) and the beer hall (real_joya.gd). The house real_1 of the map
## (Catastro 4191011VJ5649S; casas.gd's description of it is left alone, casas_calles.gd marks it "obra").
##
## As Street View has it in March 2013, the last time a camera went in. Two floors. Below, a wall of pale crazy
## paving: the sweet shop (crisps and nuts) with its glass door and a window behind an ornate iron grille, its board
## hanging out over the street; the flats' door of wood in squares; the haberdasher's, two windows and a door under
## a striped awning, its yellow board over it. Above, a balcony of wood the whole length, set back into the house at
## both ends, with a closed bay of three big blinds in the middle, a "SE ALQUILA" board on its rail; a white slab
## over it and the rail of the flat roof.
## The shops' names are the user's (30 November 2026; the real ones are other people's): the sweet shop "La Barruda"
## (theirs), the haberdasher's "Mercería Juanete" (mine, kept by them). No brands, no house number, no telephone. On the
## glass of the sweet shop's window, the poster of their made-up energy drink, "Roster Energy"
## (the chinos' one), at their word: "Que tenga un póster de Roster Energy pegado la de chuches". No saffron (theirs).
##
## Only fronts: nobody goes in. Each shop keeps its hours (mine, approved by the user: "Genial"): out of them the sweet
## shop has a shutter down over its door, the haberdasher's its awning wound up and shutters over its windows and
## door. In Modo Golismeo both are always open. No real lights.
## Since 30 November 2026 (the user: "1. Si: Fotos Aguilar"), as in the real street: the haberdasher's keeps one
## window and its door, and the north end is a photo shop, "Fotos Aguilar" (the user's name), a white front with a
## white awning and a scissor gate drawn when it is shut; its hours are the haberdasher's (mine).
##
## The floor (y = 0) is the street's at the flats' door; the street rises to the north, so each shop's door starts at
## its own ground and the wall goes down under all of it.

const HOUSE := "real_1"
const NAME_CHU := "La Barruda"            # (the user's, 30 Nov 2026)
const NAME_MER := "JUANETE"               # (mine, kept by the user)
const NAME_FOTO := "Fotos Aguilar"        # (the user's, 30 Nov 2026)
const POSTER := "res://assets/chinos/poster_roster.png"         # the user's "Roster Energy" poster (tools/chinos/poster.py)
const PA := Vector2(-90.34, 88.52)        # the front's south end, where the bank's block ends...
const PB := Vector2(-90.04, 76.47)        # ...and its north end, where the next house (real_3) begins
const GF := 3.4                           # the first floor's foot
const TOP := 6.6                          # the flat roof
const OUT := 0.75                         # how far the balcony comes out
const BACK := 1.4                         # how far back into the house its two ends go
const CD0 := 0.5                          # the sweet shop's door, along the front from the south end...
const CD1 := 1.4
const CW0 := 1.55                         # ...its window...
const CW1 := 3.7
const PD0 := 4.45                         # ...the flats' door...
const PD1 := 5.55
const MA0 := 6.25                         # ...the haberdasher's first window...
const MA1 := 8.2
const MD0 := 8.4                          # ...its door...
const MD1 := 9.3
const FW0 := 9.55                         # ...the photo shop's white front...
const FG0 := 10.0                         # ...and its door, a scissor gate drawn across it when it is shut
const FG1 := 11.0
const AW0 := 6.1                          # the haberdasher's awning
const AW1 := 9.45
const FA0 := 9.68                         # the photo shop's awning, always out
const FA1 := 11.95
const FA_OUT := 0.9
const FA_Y0 := 2.85
const FA_Y1 := 2.6
const FA_VAL := 0.16
const AWN_OUT := 1.1
const AWN_Y0 := 2.74
const AWN_Y1 := 2.5
const VAL := 0.08
const TS0 := 0.15                         # the balcony's end set back into the house, to the south...
const TS1 := 5.1
const TN0 := 9.3                          # ...and to the north (the closed bay between them)
const TN1 := 11.9
const HEAD := 2.45                        # the shop windows' heads
const CHU_HOURS := {0: [[10.0, 14.0], [17.0, 21.0]], 1: [[10.0, 14.0], [17.0, 21.0]], 2: [[10.0, 14.0], [17.0, 21.0]], 3: [[10.0, 14.0], [17.0, 21.0]], 4: [[10.0, 14.0], [17.0, 21.0]], 5: [[10.0, 14.0], [17.0, 21.0]], 6: [[10.0, 14.0]]}      # (proposed, mine: Mon-Sat 10-14 and 17-21, Sun 10-14; day 0 Monday)
const MER_HOURS := {0: [[10.0, 14.0], [17.0, 20.5]], 1: [[10.0, 14.0], [17.0, 20.5]], 2: [[10.0, 14.0], [17.0, 20.5]], 3: [[10.0, 14.0], [17.0, 20.5]], 4: [[10.0, 14.0], [17.0, 20.5]], 5: [[10.0, 14.0]]}      # (proposed, mine: Mon-Fri 10-14 and 17-20:30, Sat 10-14)
const FOTO_HOURS := {0: [[10.0, 14.0], [17.0, 20.5]], 1: [[10.0, 14.0], [17.0, 20.5]], 2: [[10.0, 14.0], [17.0, 20.5]], 3: [[10.0, 14.0], [17.0, 20.5]], 4: [[10.0, 14.0], [17.0, 20.5]], 5: [[10.0, 14.0]]}      # (mine, as the haberdasher's: Mon-Fri 10-14 and 17-20:30, Sat 10-14)
const WOOD := 0x6e4a2e                    # the balcony's wood
const WOOD_L := 0x8a5f3a
const WOOD_D := 0x4a3020
const WHITE := 0xeeece6
const ALU := 0xd9dbdc
const GLASS := 0x243240
const YELLOW := 0xe8c22e                  # the haberdasher's board
const WINE := 0x7a1f1f
const GREEN := 0x1f7a3e                   # the sweet shop's letters
const RED := 0xc0392b
const ORANGE := 0xd9622a                  # the awning's stripes
const CREAM := 0xf2ead8
const OLIVE := 0xb7b48c                   # the bay's blinds
const OLIVE_D := 0x9a976f
const STEP := 0x9a988f
const SHUTTER := 0x8c8e90

var door_chuches: Vector2                 # before the sweet shop's door, on the map
var door_pisos: Vector2                   # before the flats' door
var door_merceria: Vector2                # before the haberdasher's door
var door_fotos: Vector2                   # before the photo shop's door
var awning: Array = []                    # [one end of its outer edge, the other (on the map), how high its lowest edge is, in the world]
var windows := 0                          # the balcony's doors and the bay's blinds
var poster := false                       # the Roster poster is up (the self-test)
var sills: Array = []                     # how high over the ground each shop window's sill is (the self-test)
var feet: Array = []                      # how far each of the three doors' foot is from the ground before it (the self-test)
var _foot: Array = []                     # how high each of the three doors' foot is, over the floor
var chuches_open := true
var merceria_open := true
var fotos_open := true
var _ln := 0.0
var _awn: Node3D                          # the awning out: its canvas, its bar, its valance, its arms
var _chu_shut: Node3D                     # the sweet shop shut: the shutter over its door
var _mer_shut: Node3D                     # the haberdasher's shut: the shutters over its window and its door
var _foto_shut: Node3D                    # the photo shop shut: its scissor gate drawn

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"losa":             # the pale crazy paving of the ground floor
			m = Tex.mat("stone_wall@1.7", Color(1.0, 0.97, 0.88))
		"pared":            # the cream render above
			m = Tex.mat("painted_plaster_wall", Color(0.94, 0.9, 0.8))
		"medianera":        # the walls on the neighbours' side and on the yard
			m = Tex.mat("painted_plaster_wall", Color(0.82, 0.79, 0.73))
		"madera":           # the wood lining over the balcony
			m = Tex.mat("brown_planks_03@1.4", Color(0.78, 0.6, 0.44))
		"vitrina":          # a shop window's lit back
			var vm := StandardMaterial3D.new()
			vm.albedo_color = Color(0.93, 0.9, 0.82)
			vm.emission_enabled = true
			vm.emission = Color(1.0, 0.95, 0.84)
			vm.emission_energy_multiplier = 0.35
			m = vm
		"roster":           # the poster: printed paper, bright in the shade too
			var rm := StandardMaterial3D.new()
			rm.albedo_texture = Parts.texture(POSTER)
			rm.roughness = 1.0
			m = _glow(rm, 0.3)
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
	level = MapData.height(PA + u * ((PD0 + PD1) / 2.0) + out * 0.45) + 0.02      # the floor: the street's at the flats' door
	transform.origin.y = level
	W.add_child(self)
	var ring: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		ring.append(_here(Vector2(float(raw[i]), float(raw[i + 1]))))
	var skip: Array = []                                 # the walls that are not the front: plain, to the roof
	for i in range(ring.size()):
		if _corner(ring[i]) and _corner(ring[(i + 1) % ring.size()]):
			skip.append(i)
	ring_walls(ring, -1.5, TOP - 0.02, "medianera", skip)
	home()
	_bajo()
	_alto()
	_tejado(ring)
	_toldo(false)
	_commit()
	_awn = _node("ToldoFuera")
	_toldo(true)
	_commit_to(_awn)
	_chu_shut = _node("ChuchesCerrado")
	_persiana(Rect2(CD0 + 0.012, float(_foot[0]) + 0.03, CD1 - CD0 - 0.024, 2.3 - float(_foot[0]) - 0.045), -0.14)
	_commit_to(_chu_shut)
	_mer_shut = _node("MerceriaCerrada")
	_persiana(Rect2(MA0 + 0.012, 0.6 + 0.012, MA1 - MA0 - 0.024, HEAD - 0.6 - 0.024), -0.012)
	_persiana(Rect2(MD0 + 0.012, float(_foot[2]) + 0.03, MD1 - MD0 - 0.024, 2.35 - float(_foot[2]) - 0.045), -0.14)
	_commit_to(_mer_shut)
	_foto_shut = _node("FotosCerrado")
	_tijera(Rect2(FG0 + 0.012, float(_foot[3]) + 0.02, FG1 - FG0 - 0.024, 2.3 - float(_foot[3]) - 0.035), -0.12)
	_commit_to(_foto_shut)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(ring)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	door_chuches = spot((CD0 + CD1) / 2.0, 0.9)
	door_pisos = spot((PD0 + PD1) / 2.0, 0.9)
	door_merceria = spot((MD0 + MD1) / 2.0, 0.9)
	door_fotos = spot((FG0 + FG1) / 2.0, 0.9)
	set_open(open_chuches(0, 12.0), open_merceria(0, 12.0), open_fotos(0, 12.0))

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

# ---------------- the ground floor: the two shops and the flats' door ----------------
func _bajo() -> void:
	var ln := _ln
	var f1: float = _under((CD0 + CD1) / 2.0, 0.4) + 0.02
	var f3: float = _under((MD0 + MD1) / 2.0, 0.4) + 0.02
	var f4: float = _under((FG0 + FG1) / 2.0, 0.4) + 0.02
	feet = [f1 - _under((CD0 + CD1) / 2.0, 0.4), 0.0 - _under((PD0 + PD1) / 2.0, 0.4), f3 - _under((MD0 + MD1) / 2.0, 0.4), f4 - _under((FG0 + FG1) / 2.0, 0.4)]
	var cd := Rect2(CD0, f1, CD1 - CD0, 2.3 - f1)
	var cw := Rect2(CW0, 0.8, CW1 - CW0, HEAD - 0.8)
	var pd := Rect2(PD0, 0.0, PD1 - PD0, 2.35)
	var ma := Rect2(MA0, 0.6, MA1 - MA0, HEAD - 0.6)
	var md := Rect2(MD0, f3, MD1 - MD0, 2.35 - f3)
	var fg := Rect2(FG0, f4, FG1 - FG0, 2.3 - f4)
	masonry(0.0, ln, -1.5, GF - 0.14, [cd, cw, pd, ma, md, fg], [], "losa", "losa")
	for r: Rect2 in [cw, ma]:
		sills.append(r.position.y - _under(r.get_center().x, 0.4))
	_foot = [f1, 0.0, f3, f4]
	# --- the sweet shop ---
	_puerta_cristal(cd, ALU, [0xe8b93a, 0xc8281e, 0x2f7a4a])
	box(cd.position.x - 0.05, -1.5, 0.0, cd.size.x + 0.1, 1.5 + f1, 0.1, STEP)
	_escaparate_chuches(cw)
	_roster(cw.position.x + 0.4, cw.position.y + 0.78, -0.075, 0.05)                # the Roster poster stuck on the glass of its window, behind the grille (the user, 30 Nov 2026: "El poster en el cristal de la ventana decía")
	_reja(cw)
	_banderola()
	_cartelito(0.22, 2.5, "HELADOS", RED)
	# --- the flats' door ---
	_portal(pd)
	box(pd.position.x - 0.08, -1.5, 0.012, pd.size.x + 0.16, 1.5 - 0.012, 0.108, STEP)      # (12 mm in and down: clear of the stone frame)
	box(pd.end.x + 0.3, 1.22, 0.0, 0.14, 0.24, 0.02, 0xb9bbbd)                    # the bells' plate
	box(4.6, 2.66, 0.0, 0.8, 0.52, 0.3, 0xe6e6e2)                                # an air conditioner over it
	box(4.66, 2.72, 0.3, 0.44, 0.4, 0.014, 0xa8aaa6)
	for k in range(6):
		box(4.68, 2.76 + k * 0.06, 0.314, 0.4, 0.012, 0.012, 0x6f7276)
	box(4.5, 2.5, 0.0, 0.1, 0.16, 0.06, 0x9a9c98)                                # a box of the wires
	# --- the haberdasher's ---
	_escaparate_merceria(ma, 0)
	_puerta_cristal(md, WOOD_D, [0xf2ead8])
	box(md.position.x - 0.05, -1.5, 0.0, md.size.x + 0.1, 1.5 + f3, 0.1, STEP)
	box(6.2, 2.86, 0.012, 3.2, 0.38, 0.038, YELLOW)
	box(6.18, 2.84, 0.0, 3.24, 0.42, 0.03, WINE)
	_text("MERCERÍA " + NAME_MER, Vector3(7.8, 3.125, 0.065), 64, WINE, 0.0038)
	_text("COMPLEMENTOS DE MODA", Vector3(7.8, 2.945, 0.065), 64, 0x2a221c, 0.0023)
	# --- the photo shop ---
	_fotos(fg)

## The photo shop at the north end, under the balcony's last stretch (the user, 30 Nov 2026: "Fotos Aguilar"): a front
## painted white over the stone with a red dado right of the door, the meter's box left of it, a glazed door in a white
## frame, a white awning that is always out with the name on its red valance, a little blue board standing out
func _fotos(fg: Rect2) -> void:
	var top := FA_Y0 - 0.08
	box(FW0, -1.5, 0.0, FG0 - FW0, 1.5 + top, 0.02, WHITE)
	box(FG0, fg.end.y, 0.0, FG1 - FG0, top - fg.end.y, 0.02, WHITE)
	box(FG1, -1.5, 0.0, _ln - 0.03 - FG1, 1.5 + top, 0.02, WHITE)
	box(FG1 + 0.012, -1.5, 0.02, _ln - 0.054 - FG1, 1.5 + 0.95, 0.012, RED)
	box(FW0 + 0.09, 1.15, 0.02, 0.26, 0.4, 0.05, 0xd4d6d2)
	box(FW0 + 0.12, 1.3, 0.07, 0.2, 0.12, 0.012, 0x3a4048)
	box(fg.position.x + 0.012, fg.position.y, -0.3, fg.size.x - 0.024, fg.size.y - 0.012, 0.02, GLASS)
	for q in [[fg.position.x + 0.012, fg.position.y, 0.06, fg.size.y - 0.012], [fg.end.x - 0.072, fg.position.y, 0.06, fg.size.y - 0.012], [fg.position.x + 0.072, fg.end.y - 0.072, fg.size.x - 0.144, 0.06], [fg.position.x + 0.072, fg.position.y, fg.size.x - 0.144, 0.1], [fg.get_center().x - 0.03, fg.position.y + 0.1, 0.06, fg.size.y - 0.172]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, WHITE)
	box(fg.get_center().x + 0.05, fg.position.y + 0.95, -0.215, 0.03, 0.3, 0.04, 0xb9bcc0)
	box(fg.position.x, -1.5, 0.0, fg.size.x, 1.5 + fg.position.y - 0.012, 0.12, STEP)      # (the door's own width: clear of the facing and of the red dado)
	# its awning: white canvas, the name on a red valance
	var z1 := FA_OUT - 0.03
	box(FA0, FA_Y0 - 0.06, 0.0, FA1 - FA0, 0.12, 0.1, ALU)
	bar(Vector3((FA0 + FA1) / 2.0, FA_Y0, 0.1), Vector3((FA0 + FA1) / 2.0, FA_Y1, z1), FA1 - FA0, 0.024, WHITE)
	box(FA0, FA_Y1 - 0.05 - FA_VAL, FA_OUT - 0.012, FA1 - FA0, FA_VAL, 0.024, RED)
	box(FA0, FA_Y1 - 0.05, z1, FA1 - FA0, 0.06, 0.06, ALU)
	for x in [FA0 + 0.2, FA1 - 0.2]:
		bar(Vector3(x, FA_Y0 - 0.1, 0.1), Vector3(x, FA_Y1 - 0.07, z1 - 0.02), 0.03, 0.03, ALU)
	_text(NAME_FOTO, Vector3((FA0 + FA1) / 2.0, FA_Y1 - 0.05 - FA_VAL / 2.0, FA_OUT + 0.026), 64, 0xffffff, 0.0021)
	awning.append([spot(FA0, FA_OUT + 0.012), spot(FA1, FA_OUT + 0.012), level + FA_Y1 - 0.05 - FA_VAL])
	_cartelito(FW0 + 0.03, 2.75, "FOTOS", 0x2a5a9a)

## a scissor gate drawn across r of the front, its face at z: uprights, and the lattice between them
func _tijera(r: Rect2, z: float) -> void:
	var n := 9
	var rows := 3
	var hh := r.size.y / rows
	for i in range(n + 1):
		box(r.position.x + (r.size.x - 0.02) * i / n, r.position.y, z - 0.01, 0.02, r.size.y, 0.02, ALU)
	for j in range(rows):
		for i in range(n):
			var x0: float = r.position.x + 0.01 + (r.size.x - 0.02) * i / n
			var x1: float = r.position.x + 0.01 + (r.size.x - 0.02) * (i + 1) / n
			var y0: float = r.position.y + j * hh
			bar(Vector3(x0, y0, z + 0.016), Vector3(x1, y0 + hh, z + 0.016), 0.012, 0.012, ALU)
			bar(Vector3(x0, y0 + hh, z + 0.03), Vector3(x1, y0, z + 0.03), 0.012, 0.012, ALU)

## a glazed shop door in its hole: its frame, a rail across, a handle, and papers stuck on the glass
func _puerta_cristal(r: Rect2, frame: int, papers: Array) -> void:
	var a := r.position + Vector2(0.012, 0.012)
	var b := r.end - Vector2(0.012, 0.012)
	box(a.x, a.y, -0.3, b.x - a.x, b.y - a.y, 0.02, GLASS)
	for q in [[a.x, a.y, 0.07, b.y - a.y], [b.x - 0.07, a.y, 0.07, b.y - a.y], [a.x + 0.07, b.y - 0.07, b.x - a.x - 0.14, 0.07], [a.x + 0.07, a.y, b.x - a.x - 0.14, 0.12], [a.x + 0.07, a.y + 1.0, b.x - a.x - 0.14, 0.06]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, frame)
	box(b.x - 0.16, a.y + 0.95, -0.215, 0.03, 0.3, 0.04, 0xb9bcc0)
	for k in range(papers.size()):
		box(a.x + 0.12 + (k % 2) * 0.3, a.y + 1.2 + (k >> 1) * 0.42, -0.28, 0.24, 0.32, 0.012, int(papers[k]))

## the sweet shop's window: a lit back, three shelves of jars and boxes of sweets, a white frame
func _escaparate_chuches(r: Rect2) -> void:
	box(r.position.x + 0.012, r.position.y + 0.012, -0.32, r.size.x - 0.024, r.size.y - 0.024, 0.02, "vitrina")
	var tints: Array = [0xe84a5f, 0xf2c230, 0x6fc36a, 0xf08a3c, 0x7ab8e0, 0xd96fb0, 0xf4f0e6, 0x9a5fc0]
	for j in range(3):
		var y: float = r.position.y + 0.1 + j * 0.52
		box(r.position.x + 0.05, y, -0.3, r.size.x - 0.1, 0.025, 0.2, 0xf4f0e6)
		var n := int((r.size.x - 0.2) / 0.21)
		for i in range(n):
			var x: float = r.position.x + 0.16 + i * 0.21
			var tint: int = int(tints[(i * 3 + j * 5) % tints.size()])
			if (i + j) % 3 == 0:            # a box of packets
				box(x - 0.07, y + 0.025, -0.26, 0.14, 0.2, 0.1, tint)
			else:                           # a jar: its sweets, its lid
				drum(Vector3(x, y + 0.025, -0.2), 0.07, 0.07, 0.24, tint, 8)
				drum(Vector3(x, y + 0.265, -0.2), 0.075, 0.075, 0.035, RED, 8)
	for q in [[r.position.x + 0.012, r.position.y + 0.012, 0.05, r.size.y - 0.024], [r.end.x - 0.062, r.position.y + 0.012, 0.05, r.size.y - 0.024], [r.position.x + 0.062, r.end.y - 0.062, r.size.x - 0.124, 0.05], [r.position.x + 0.062, r.position.y + 0.012, r.size.x - 0.124, 0.05]]:
		box(q[0], q[1], -0.09, q[2], q[3], 0.05, WHITE)

## the iron grille before the sweet shop's window: upright bars, and a band of rings along its top
func _reja(r: Rect2) -> void:
	var x0 := r.position.x + 0.03
	var x1 := r.end.x - 0.03
	var y0 := r.position.y + 0.03
	var y1 := r.end.y - 0.03
	var band := y1 - 0.38
	for y in [y0, band, y1 - 0.02]:
		box(x0, y, 0.012, x1 - x0, 0.02, 0.03, IRON)
	for x in [x0, x1 - 0.02]:
		box(x, y0 + 0.02, 0.012, 0.02, y1 - y0 - 0.04, 0.03, IRON)
	var n := int(round((x1 - x0) / 0.15))
	for i in range(1, n):
		box(x0 + (x1 - x0) * i / n - 0.008, y0 + 0.02, 0.02, 0.016, band - y0 - 0.02, 0.016, IRON)
	var rings := int((x1 - x0) / 0.36)
	for i in range(rings):
		var c := Vector3(x0 + (x1 - x0) * (i + 0.5) / rings, band + 0.19, 0.028)
		for k in range(10):
			var a0 := TAU * k / 10.0
			var a1 := TAU * (k + 1) / 10.0
			bar(c + Vector3(cos(a0), sin(a0), 0) * 0.15, c + Vector3(cos(a1), sin(a1), 0) * 0.15, 0.014, 0.014, IRON)

## the sweet shop's board, hanging out over the street from its arm: what it sells and its name, on both faces
func _banderola() -> void:
	var x := 3.95
	box(x - 0.02, 3.04, 0.0, 0.04, 0.04, 1.02, IRON)
	for z in [0.25, 0.85]:
		box(x - 0.01, 3.0, z, 0.02, 0.04, 0.02, IRON)
	box(x - 0.035, 2.48, 0.12, 0.07, 0.52, 0.88, WHITE)
	box(x - 0.045, 2.47, 0.11, 0.09, 0.03, 0.9, GREEN)
	box(x - 0.045, 2.98, 0.11, 0.09, 0.03, 0.9, GREEN)
	for s: float in [-1.0, 1.0]:
		var lines: Array = [["PATATAS FRITAS", 2.9, 0.0023, GREEN], ["FRUTOS SECOS", 2.78, 0.0023, GREEN], [NAME_CHU, 2.62, 0.003, RED]]
		for ln in lines:
			var l: Label3D = _text(String(ln[0]), Vector3.ZERO, 40, int(ln[3]), float(ln[2]))
			l.transform = Transform3D(Basis(Vector3.UP, s * PI / 2.0), Vector3(x + s * 0.048, float(ln[1]), 0.56))

## The user's "Roster Energy" poster (the chinos' one, flat), stuck on the wall a little askew, its middle at (x, y),
## `z` out of the wall
func _roster(x: float, y: float, z: float, tilt: float) -> void:
	if Parts.texture(POSTER) == null:
		return
	var keep := _xf
	_xf = _xf * Transform3D(Basis(Vector3.BACK, tilt), Vector3(x, y, z))
	pieces += 1
	quad(Vector3(-0.24, -0.32, 0.0), Vector3(0.24, -0.32, 0.0), Vector3(0.24, 0.32, 0.0), Vector3(-0.24, 0.32, 0.0), "roster", Vector3(0, 0, 1),
		[Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	_xf = keep
	poster = true

## a little square board standing out from the wall, a word on both faces
func _cartelito(x: float, y: float, word: String, hex: int) -> void:
	box(x - 0.02, y, 0.0, 0.04, 0.46, 0.5, hex)
	for s: float in [-1.0, 1.0]:
		var l: Label3D = _text(word, Vector3.ZERO, 40, 0xffffff, 0.0019)
		l.transform = Transform3D(Basis(Vector3.UP, s * PI / 2.0), Vector3(x + s * 0.033, y + 0.23, 0.26))

## the flats' door: wood in raised squares, three across and six up, in a frame of stone
func _portal(r: Rect2) -> void:
	box(r.position.x + 0.012, r.position.y, -0.32, r.size.x - 0.024, r.size.y - 0.012, 0.05, WOOD_D)
	var w := 0.26
	var gap := (r.size.x - 0.024 - 3.0 * w) / 4.0
	for c in range(3):
		for j in range(6):
			var x: float = r.position.x + 0.012 + gap + c * (w + gap)
			var y: float = r.position.y + 0.1 + j * 0.37
			box(x, y, -0.27, w, w, 0.02, WOOD)
			box(x + 0.07, y + 0.07, -0.25, w - 0.14, w - 0.14, 0.015, WOOD_L)
	box(r.end.x - 0.13, r.position.y + 1.05, -0.25, 0.04, 0.12, 0.05, 0xb89a4a)
	stone_frame(r, 0.13, 0.035, 0xd8d2c2)

## one of the haberdasher's windows: a warm back, a rail of cloths hanging, two shelves of balls of wool and reels,
## a frame of dark wood
func _escaparate_merceria(r: Rect2, turn: int) -> void:
	box(r.position.x + 0.012, r.position.y + 0.012, -0.32, r.size.x - 0.024, r.size.y - 0.024, 0.02, "vitrina")
	var tints: Array = [0xc8281e, 0x2f7a8a, 0xe8b93a, 0x7a3a8a, 0x3a8a4a, 0xe07a9a, 0xf2ead8, 0x1f4f9c, 0xd9622a]
	var top := r.end.y - 0.12
	box(r.position.x + 0.08, top, -0.2, r.size.x - 0.16, 0.02, 0.02, 0x8a8f94)
	var n := int((r.size.x - 0.3) / 0.2)
	for i in range(n):                                  # the cloths
		var long: float = 0.5 + 0.12 * ((i * 5 + turn) % 3)
		box(r.position.x + 0.16 + i * 0.2, top - long, -0.215, 0.15, long, 0.03, int(tints[(i * 2 + turn) % tints.size()]))
	for j in range(2):
		var y: float = r.position.y + 0.08 + j * 0.42
		box(r.position.x + 0.05, y, -0.3, r.size.x - 0.1, 0.025, 0.22, 0xe9dfc8)
		var m := int((r.size.x - 0.2) / 0.19)
		for i in range(m):
			var x: float = r.position.x + 0.15 + i * 0.19
			var tint: int = int(tints[(i * 4 + j * 3 + turn) % tints.size()])
			if (i + j + turn) % 3 == 0:     # a reel of ribbon
				drum(Vector3(x, y + 0.025, -0.2), 0.06, 0.06, 0.1, tint, 8)
			else:                           # a ball of wool
				ball(Vector3(x, y + 0.025 + 0.075, -0.2), 0.075, tint, 1.0, 8, 5)
	for q in [[r.position.x + 0.012, r.position.y + 0.012, 0.06, r.size.y - 0.024], [r.end.x - 0.072, r.position.y + 0.012, 0.06, r.size.y - 0.024], [r.position.x + 0.072, r.end.y - 0.072, r.size.x - 0.144, 0.06], [r.position.x + 0.072, r.position.y + 0.012, r.size.x - 0.144, 0.06]]:
		box(q[0], q[1], -0.09, q[2], q[3], 0.05, WOOD_D)

# ---------------- the floor above: the balcony of wood, its two ends set back, the closed bay ----------------
func _alto() -> void:
	var ln := _ln
	var y0 := GF + 0.02
	var y1 := TOP - 0.21
	var ts := Rect2(TS0, y0, TS1 - TS0, y1 - 0.25 - y0)
	var tn := Rect2(TN0, y0, TN1 - TN0, y1 - 0.25 - y0)
	masonry(0.0, ln, GF - 0.14, TOP - 0.18, [ts, tn], [], "pared", "pared")
	box(0.0, GF - 0.14, 0.0, ln, 0.16, OUT + 0.02, WOOD_D)                      # the balcony's slab, faced in dark wood
	_fondo(ts, 1.2, 0)
	_fondo(tn, 0.55, 1)
	# the closed bay between them: out to the balcony's edge, three big blinds down
	box(TS1, y0, 0.0, TN0 - TS1, y1 - y0, OUT - 0.02, "pared")
	var bw := (TN0 - TS1 - 0.4) / 3.0
	for i in range(3):
		var x: float = TS1 + 0.1 + i * (bw + 0.1)
		box(x, y0 + 0.28, OUT - 0.02, bw, 2.3, 0.03, OLIVE)
		var y := y0 + 0.36
		while y < y0 + 2.55:
			box(x, y, OUT + 0.01, bw, 0.012, 0.012, OLIVE_D)
			y += 0.1
		box(x - 0.03, y0 + 2.58, OUT - 0.02, bw + 0.06, 0.16, 0.06, WHITE)       # the blind's box
		windows += 1
	_baranda(0.02, TS1)
	_baranda(TN0, ln - 0.02)
	box(3.2, y0 + 0.28, OUT + 0.012, 0.95, 0.46, 0.014, 0xf4f2ec)                # a board on the rail
	_text("SE ALQUILA", Vector3(3.675, y0 + 0.51, OUT + 0.039), 48, 0xc0392b, 0.0029)
	# over it all: the wood lining, the white slab, and the rail of the flat roof
	box(0.012, TOP - 0.21, 0.012, ln - 0.024, 0.03, OUT + 0.1, "madera")
	box(0.0, TOP - 0.18, 0.0, ln, 0.18, OUT + 0.15, WHITE)
	box(0.0, TOP, OUT - 0.05, ln, 0.28, 0.14, WHITE)
	var n := int(round(ln / 1.5))
	for i in range(n + 1):
		box(clampf(ln * i / n - 0.015, 0.0, ln - 0.03), TOP + 0.28, OUT + 0.005, 0.03, 0.52, 0.03, ALU)
	for y in [TOP + 0.52, TOP + 0.78]:
		box(0.0, y, OUT + 0.035, ln, 0.03, 0.03, ALU)

## one end of the balcony, set back into the house behind the hole r of the wall: its floor, its walls, its ceiling of
## wood, and at the back a glazed door with its blind part of the way down
func _fondo(r: Rect2, door_at: float, how: int) -> void:
	var x0 := r.position.x
	var x1 := r.end.x
	var y0 := r.position.y
	var y1 := r.end.y
	var run := BACK - DEEP
	box(x0, y0 - 0.12, -BACK, x1 - x0, 0.12, run, 0xb9a58c)
	box(x0, y1, -BACK, x1 - x0, 0.1, run, "madera")
	box(x0 - 0.1, y0, -BACK, 0.1, y1 - y0, run, "pared")
	box(x1, y0, -BACK, 0.1, y1 - y0, run, "pared")
	box(x0, y0, -BACK - 0.1, x1 - x0, y1 - y0, 0.1, "pared")
	var dx := x0 + door_at
	box(dx, y0, -BACK, 1.5, 2.15, 0.03, WOOD)
	box(dx + 0.08, y0 + 0.08, -BACK + 0.03, 1.34, 1.99, 0.012, GLASS)
	box(dx + 0.72, y0 + 0.08, -BACK + 0.042, 0.06, 1.99, 0.018, WOOD)
	var down: float = [0.9, 1.5][how % 2]
	box(dx + 0.08, y0 + 2.07 - down, -BACK + 0.06, 1.34, down, 0.02, OLIVE)
	windows += 1

## a length of the balcony's rail: posts, three boards along them and the handrail, all of wood
func _baranda(x0: float, x1: float) -> void:
	var y := GF + 0.02
	var n := maxi(1, int(round((x1 - x0) / 1.25)))
	for i in range(n + 1):
		box(clampf(x0 + (x1 - x0) * i / n - 0.035, x0, x1 - 0.07), y, OUT - 0.1, 0.07, 1.0, 0.07, WOOD)
	for h in [0.14, 0.4, 0.66]:
		box(x0, y + h, OUT - 0.03, x1 - x0, 0.12, 0.03, WOOD_L)
	box(x0, y + 1.0, OUT - 0.11, x1 - x0, 0.05, 0.13, WOOD)
	var side: float = x0 if x0 < 1.0 else x1 - 0.03         # its end against the neighbour: the rail turns back to the wall
	for h in [0.14, 0.4, 0.66]:
		box(side, y + h, 0.012, 0.03, 0.12, OUT - 0.112, WOOD_L)
	box(side - 0.01 if x0 < 1.0 else side - 0.02, y + 1.0, 0.012, 0.06, 0.05, OUT - 0.122, WOOD)

# ---------------- the flat roof ----------------
func _tejado(ring: Array) -> void:
	pieces += 1
	var poly := PackedVector2Array(ring)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), 0x8f8a80, Vector3.UP)

# ---------------- the haberdasher's awning ----------------
## Its box on the wall is always there, with where it reaches (`awning`); `out`: what is only there when it is out --
## the canvas in orange and cream stripes, the bar at its edge, the valance, the two arms.
func _toldo(out: bool) -> void:
	var z1 := AWN_OUT - 0.03
	if not out:
		box(AW0, AWN_Y0 - 0.06, 0.0, AW1 - AW0, 0.12, 0.1, ALU)
		awning.append([spot(AW0, AWN_OUT + 0.012), spot(AW1, AWN_OUT + 0.012), level + AWN_Y1 - 0.05 - VAL])
		return
	var n := int(round((AW1 - AW0) / 0.28))
	var w := (AW1 - AW0) / n
	for i in range(n):
		var xm := AW0 + (i + 0.5) * w
		var tint: int = ORANGE if i % 2 == 0 else CREAM
		bar(Vector3(xm, AWN_Y0, 0.1), Vector3(xm, AWN_Y1, z1), w, 0.024, tint)
		box(AW0 + i * w, AWN_Y1 - 0.05 - VAL, AWN_OUT - 0.012, w, VAL, 0.024, tint)
	box(AW0, AWN_Y1 - 0.05, z1, AW1 - AW0, 0.06, 0.06, ALU)
	for x in [AW0 + 0.2, AW1 - 0.2]:
		bar(Vector3(x, AWN_Y0 - 0.1, 0.1), Vector3(x, AWN_Y1 - 0.07, z1 - 0.02), 0.03, 0.03, ALU)

## a roller shutter down over r of the front, its face at z
func _persiana(r: Rect2, z: float) -> void:
	box(r.position.x, r.position.y, z - 0.02, r.size.x, r.size.y, 0.02, SHUTTER)
	var y := r.position.y + 0.06
	while y < r.end.y - 0.03:
		box(r.position.x, y, z, r.size.x, 0.014, 0.012, 0x74767a)
		y += 0.09

# ---------------- their hours ----------------
func _within(hours: Dictionary, day: int, hour: float) -> bool:
	for span in hours.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

## The sweet shop's hours (proposed, mine): Monday to Saturday 10-14 and 17-21, Sundays 10-14. Always open in Modo Golismeo.
func open_chuches(day: int, hour: float) -> bool:
	return golismeo() or _within(CHU_HOURS, day, hour)

## The haberdasher's (proposed, mine): Monday to Friday 10-14 and 17-20:30, Saturdays 10-14. Always open in Modo Golismeo.
func open_merceria(day: int, hour: float) -> bool:
	return golismeo() or _within(MER_HOURS, day, hour)

## The photo shop's (mine, as the haberdasher's): Monday to Friday 10-14 and 17-20:30, Saturdays 10-14. Always open in Modo Golismeo.
func open_fotos(day: int, hour: float) -> bool:
	return golismeo() or _within(FOTO_HOURS, day, hour)

## each shop open or shut: the sweet shop's shutter; the haberdasher's awning and shutters
func set_open(chuches: bool, merceria: bool, fotos := true) -> void:
	chuches_open = chuches
	merceria_open = merceria
	fotos_open = fotos
	if _chu_shut != null:
		_chu_shut.visible = not chuches
	if _mer_shut != null:
		_mer_shut.visible = not merceria
	if _awn != null:
		_awn.visible = merceria
	if _foto_shut != null:
		_foto_shut.visible = not fotos

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var c: bool = open_chuches(int(game.weekday), float(game.clock))
		var m: bool = open_merceria(int(game.weekday), float(game.clock))
		var f: bool = open_fotos(int(game.weekday), float(game.clock))
		if c != chuches_open or m != merceria_open or f != fotos_open:
			set_open(c, m, f)
