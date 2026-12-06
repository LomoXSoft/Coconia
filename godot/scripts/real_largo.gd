extends "res://scripts/obra.gd"
## The long new block of the pedestrian Calle Real, east side, between the white house south of the Salvador crossing
## and the brick house of 50 Grados (house real_8 of the map, its piece on the Calle Real; the user, 1 December 2026,
## with three photos: «Heladería. Abogado. Joyería (Que en vez de José Damián pondremos en ese estilo "Joyería").
## Pared Blanca. Notario»). Element 19 of the street.
##
## Forty metres of a block of the 2000s: a tall ground floor with a mezzanine, clad in pale coursed stone, each shop in
## a cladding of its own; a stone band; two floors of balconies above (brown slabs, black iron railings, roller
## blinds), the wall in bays of red brick and of white render. From the north: TELÉFONOS and ORTOPEDIA (casas.gd's
## words, kept: the user did not name them), the stone pier of portal 2, the Notaría's glass door, a brick panel with
## a big window, a stone pier, the "pared blanca" (white below a brick band, four slots on top, a metal door), the
## pilaster with the downpipe, the Joyería (as it is today: black, a louvred band over its board, two show windows
## round a glass door), a stone pier, portal 1, the Abogado's brown wooden bay, and the Heladería (dark, a big glass
## and a poster over it).
##
## Sources: Street View of March 2013 (six views, pitched up for the upper floors), the jewellery's public photos of
## November 2026 (its look today, its hours), the cadastre's front photo (tools/casas/4291717VJ5649S/fachada.jpg).
## Measured: the ground floor's bays to about ±0.15 m (±0.8 for the pale pier between the brick panel and the pared
## blanca), the storeys from the pitched-up views (the first floor's slab at about 4.9 m): the wall's top is 10.45 m,
## 0.85 m over the map's 9.6, on purpose (two floors over a tall ground floor with a mezzanine do not fit in 9.6).
## Mine: every board's lettering (no real names, no numbers: the portals say only "PORTAL 1" and "PORTAL 2"), the
## jewellery's emblem (a diamond, no initials), the ice-cream poster (no people), the balconies' places on the
## stretches no view showed (marked "supposed" in BALCONIES), the hours (proposed; the jewellery's are its real ones).
## Only the piece of the map on the Calle Real is built here; the others of real_8 (on the Calle de Cervantes and in
## the block) stay casas.gd's.

const FarolaS = preload("res://scripts/farola_calle.gd")
const HOUSE := "real_8"
const SCRIPT := "res://assets/fuentes/KaushanScript-Regular.ttf"
const MEZ := 4.5                          # the top of the ground floor and its mezzanine
const BAND1 := 4.9                        # the top of the stone band over it
const F1 := 4.9                           # the first floor's balconies
const F2 := 7.7                           # the second floor's
const OH := 2.2                           # how tall the balcony doors are
const TOP := 10.45                        # the wall's top, under the cornice
const BAL_OUT := 0.55                     # how far the balconies stand out
const BAL_T := 0.1
const RAIL := 1.0
const EAVE := 0.42                        # how far the cornice stands out
const RH := 2.2                           # half the depth of the range of tiles
const PITCH := 0.3
const SHOP_Y := 2.45                      # the head of the shops' glass
const BENCH := Vector2(14.3, 0.95)        # the bench before the brick panel's window, facing the street (the user's photo of portal 2 and the Notaría)
const BIN := Vector2(9.3, 0.45)           # the litter bin by the stone pier of portal 2 (the same photo)

## the ground floor, from the north end (metres along the front from the map's first point, hd.o): [from, to, what]
const BAYS := [
	[0.0, 0.45, "pilar"],
	[0.45, 3.97, "telefonos"],
	[3.97, 9.63, "ortopedia"],
	[9.63, 12.23, "portal2"],
	[12.23, 13.1, "notaria"],
	[13.1, 15.81, "ladrillo"],
	[15.81, 18.35, "pilar"],             # (its width ±0.8 m: the least sure of all)
	[18.35, 21.0, "pared_blanca"],
	[21.0, 22.02, "bajante"],
	[22.02, 26.75, "joyeria"],
	[26.75, 27.92, "pilar"],
	[27.92, 30.3, "portal1"],
	[30.3, 33.77, "abogado"],
	[33.77, 34.18, "pilar"],
	[34.18, 39.94, "heladeria"],
	[39.94, 40.32, "pilar"],
]
## the upper floors' wall, from the north end: [from, to, "ladrillo" or "revoco"]
const UPPER := [[0.0, 4.0, "ladrillo"], [4.0, 12.9, "revoco"], [12.9, 15.8, "ladrillo"], [15.8, 18.35, "revoco"],
	[18.35, 26.75, "ladrillo"], [26.75, 36.0, "revoco"], [36.0, 40.32, "ladrillo"]]
## the balconies of each floor, [from, to, seen]: the same on both floors
const BALCONIES := [[0.9, 3.3, false], [5.0, 6.9, false], [8.3, 10.4, true], [11.4, 12.6, true], [13.0, 15.0, true],
	[16.3, 17.8, true], [18.45, 19.95, true], [20.15, 21.5, true], [22.15, 24.7, true], [25.1, 26.5, false],
	[27.9, 29.5, true], [30.4, 32.8, true], [33.3, 35.8, true], [37.0, 39.4, false]]

## the six businesses: their names on the boards (mine but the user's words) and their hours (0 = Monday)
const SHOPS := {
	"telefonos": {"name": "TELÉFONOS", "hours": {0: [[10.0, 14.0], [17.0, 20.5]], 1: [[10.0, 14.0], [17.0, 20.5]], 2: [[10.0, 14.0], [17.0, 20.5]], 3: [[10.0, 14.0], [17.0, 20.5]], 4: [[10.0, 14.0], [17.0, 20.5]], 5: [[10.0, 14.0]]}},
	"ortopedia": {"name": "ORTOPEDIA", "hours": {0: [[9.5, 13.5], [17.0, 20.0]], 1: [[9.5, 13.5], [17.0, 20.0]], 2: [[9.5, 13.5], [17.0, 20.0]], 3: [[9.5, 13.5], [17.0, 20.0]], 4: [[9.5, 13.5], [17.0, 20.0]], 5: [[10.0, 13.5]]}},
	"notaria": {"name": "NOTARÍA", "hours": {0: [[9.0, 14.0]], 1: [[9.0, 14.0]], 2: [[9.0, 14.0]], 3: [[9.0, 14.0], [16.5, 19.0]], 4: [[9.0, 14.0]]}},
	"joyeria": {"name": "Joyería", "hours": {0: [[10.5, 14.0]], 1: [[10.5, 14.0]], 2: [[10.5, 14.0]], 3: [[10.5, 14.0], [17.5, 20.5]], 4: [[10.5, 14.0]], 5: [[10.5, 14.0]]}},
	"abogado": {"name": "ABOGADO", "hours": {0: [[9.5, 14.0], [17.0, 19.5]], 1: [[9.5, 14.0], [17.0, 19.5]], 2: [[9.5, 14.0], [17.0, 19.5]], 3: [[9.5, 14.0], [17.0, 19.5]], 4: [[9.5, 14.0]]}},
	"heladeria": {"name": "Heladería", "hours": {0: [[12.0, 14.5], [16.5, 23.0]], 1: [[12.0, 14.5], [16.5, 23.0]], 2: [[12.0, 14.5], [16.5, 23.0]], 3: [[12.0, 14.5], [16.5, 23.0]], 4: [[12.0, 14.5], [16.5, 23.5]], 5: [[12.0, 15.0], [16.5, 23.5]], 6: [[12.0, 15.0], [16.5, 23.0]]}},
}

const NEGRO := 0x1e1f21                   # the railings' black iron (obra.gd has its own IRON)
const LOSA := 0x4e3426                    # the balconies' brown slabs
const LOSA_D := 0x3a261b
const WOOD_D := 0x3a2a20                  # the balcony doors' dark joinery
const GLASS := 0x1f2a33
const BLIND := 0x7a5a3e
const BLIND_D := 0x5e432c
const ALU := 0x8d9196                     # the shop doors' aluminium
const ALU_D := 0x2a2c2f
const GOLD := 0xc9a24a
const ORANGE := 0xf28a2a
const BLUE := 0x2a8ab8
const PALE := 0xd4cfc4                    # the Abogado's letters
const WHITE := 0xf1f0ea
const RED := 0xb8302a
const PAPER := 0xf3f1ea
const RUST := 0x6e3a2a                    # the downpipe
const SHUTTER := 0x9a9c9e
const SHUT_D := 0x74767a
const SHELF := 0x8a5a36                   # the jewellery's wooden shelves
const FLAT := 0x8f8a80
const PINK := [0xf2b8c8, 0xe89ab2, 0xf7d6df, 0xd67f9c]     # the jewellery's hanging blossom
const SCOOPS := [0xf2a0b4, 0xf6ead2, 0x7a4a2e]            # the poster's ice cream: strawberry, cream, chocolate

var signs := 0                            # the boards with lettering
var openings := 0                         # the balcony doors, both floors
var balconies := 0
var shops_built := 0                      # the businesses with an inside behind their glass
var fits := false                         # the map's outline still has the two ends of its front
var out_of := Vector2.ZERO
var piece := -1                           # which piece of the map's house is the one on the Calle Real
var grounds: Array = []                   # how high the street is along its front, over its floor
var ridge_y := 0.0
var open_now: Dictionary = {}             # which businesses are open
var _ln := 0.0
var _shut: Dictionary = {}                # each business's look when shut (its shutters down)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	var k := String(key) if key is String else ""
	if k.begins_with("dentro_"):          # a shop behind its glass: dim when shut, lit when open
		var im := StandardMaterial3D.new()
		im.albedo_color = Color(0.5, 0.48, 0.45)
		im.roughness = 1.0
		im.emission_enabled = true
		im.emission = Color(1.0, 0.95, 0.84)
		im.emission_energy_multiplier = 0.2
		m = im
	else:
		match k:
			"sillar":           # the pale coursed stone of the ground floor and the band
				m = _glow(Tex.mat("stone_tile_wall@1.7", Color(0.93, 0.86, 0.74)), 0.05)
			"ladrillo":         # the red-brown brick
				m = _glow(Tex.mat("red_brick_03@0.9", Color(1.0, 0.93, 0.88)), 0.04)
			"revoco":           # the white render
				m = _glow(Tex.mat("painted_plaster_wall", Color(0.95, 0.94, 0.91)), 0.06)
			"medianera":
				m = _glow(Tex.mat("painted_plaster_wall", Color(0.86, 0.83, 0.77)), 0.2)
			"chapa":            # the dark grey cladding (TELÉFONOS, the Notaría's door, the Heladería)
				m = Tex.mat("painted_plaster_wall", Color(0.2, 0.2, 0.21))
			"chapa_j":          # the jewellery's black
				m = Tex.mat("painted_plaster_wall", Color(0.13, 0.13, 0.14))
			"chapa_m":          # the brown cladding of ORTOPEDIA
				m = _glow(Tex.mat("painted_plaster_wall", Color(0.33, 0.23, 0.17)), 0.04)
			"madera":           # the Abogado's dark brown wood
				m = _glow(Tex.mat("brown_planks_03", Color(0.55, 0.4, 0.3)), 0.04)
			"cornisa":
				m = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.95, 0.92)), 0.1)
			"vidrio":
				var gm := StandardMaterial3D.new()
				gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				gm.albedo_color = Color(0.6, 0.72, 0.76, 0.2)
				gm.roughness = 0.12
				gm.metallic_specular = 0.7
				gm.cull_mode = BaseMaterial3D.CULL_DISABLED
				m = gm
			"oro":              # the jewellery's gold lettering and line
				var om := StandardMaterial3D.new()
				om.albedo_color = Color(0.85, 0.68, 0.3)
				om.metallic = 0.6
				om.roughness = 0.35
				m = om
			_:
				return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var o := Vector2(hd["o"][0], hd["o"][1])
	var u := Vector2(hd["u"][0], hd["u"][1]).normalized()
	_ln = float(hd["len"])
	var pa := o
	var pb := o + u * _ln
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(pa.x, 0.0, pa.y))
	var lows := 99.0
	var highs := -99.0
	for k in range(11):
		var h := MapData.height(spot(_ln * k / 10.0, 0.45))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02         # the floor: halfway between the street's highest and lowest along the front
	transform.origin.y = level
	W.add_child(self)
	for x: float in [0.5, 10.0, 20.0, 30.0, 39.8]:
		grounds.append(ground(x, 0.4))
	# the piece of the map on the Calle Real: the one whose outline holds both ends of the front
	var pcs: Array = hd["pieces"]
	for i in range(pcs.size()):
		var near_a := false
		var near_b := false
		var raw0: Array = pcs[i]["ring"]
		for j in range(0, raw0.size(), 2):
			var p0 := Vector2(float(raw0[j]), float(raw0[j + 1]))
			near_a = near_a or p0.distance_to(pa) < 0.35
			near_b = near_b or p0.distance_to(pb) < 0.35
		if near_a and near_b:
			piece = i
	if piece < 0:
		push_warning("real_largo: no piece of %s holds its front" % HOUSE)
		return
	var lid: Array = []
	var on_street: Array = []
	var found := 0
	var raw: Array = pcs[piece]["ring"]
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var q := _here(p)
		var hit := false
		if p.distance_to(pa) < 0.35:
			hit = true
			q = Vector2.ZERO
		elif p.distance_to(pb) < 0.35:
			hit = true
			q = Vector2(_ln, 0.0)
		if hit:
			found += 1
		on_street.append(hit)
		lid.append(q)
	fits = found == 2
	var rn := lid.size()
	var skip: Array = []
	var ia := -1
	var ib := -1
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
		if on_street[i]:
			if (lid[i] as Vector2).x < _ln / 2.0:
				ia = i
			else:
				ib = i
	ring_walls(lid, -1.5, TOP + 0.03, "medianera", skip)
	home()
	_bajo()
	_alto()
	_farolas()
	W.extra_props.append(["bench", spot(BENCH.x, BENCH.y), atan2(out.x, out.y), 0])      # (street furniture: props.gd, a car knocks it over)
	W.extra_props.append(["bin", spot(BIN.x, BIN.y), atan2(out.x, out.y), 0])
	# where each party wall goes from the front's end: the tiles follow them
	var first := Vector2(0.0, -8.0)
	var last := Vector2(_ln, -8.0)
	if fits and ia >= 0 and ib >= 0:
		var na: Vector2 = lid[(ia + 1) % rn]
		if na.distance_to(lid[ib]) < 0.01:
			na = lid[(ia + rn - 1) % rn]
		var nb: Vector2 = lid[(ib + 1) % rn]
		if nb.distance_to(lid[ia]) < 0.01:
			nb = lid[(ib + rn - 1) % rn]
		if na.y < -1.0:
			first = na
		if nb.y < -1.0:
			last = nb
	_tejado(lid, first, last)
	home()
	_commit()
	for key in SHOPS:                         # what comes and goes with the hours: each business's shutters
		var n := Node3D.new()
		n.name = "Cerrado_" + String(key)
		add_child(n)
		_cierre(String(key))
		_commit_to(n)
		_shut[key] = n
	home()
	# what stops you: the whole piece, wall to wall
	var hard: Array = []
	for q: Vector2 in lid:
		hard.append(q)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(hard)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	set_hour(0, 12.0)

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

## a frame of four members round a rectangle, on the plane z, each `t` wide and `d` deep
func _marco(r: Rect2, z: float, t: float, d: float, key) -> void:
	box(r.position.x, r.position.y, z, t, r.size.y, d, key)
	box(r.end.x - t, r.position.y, z, t, r.size.y, d, key)
	box(r.position.x + 0.01, r.position.y, z + 0.004, r.size.x - 0.02, t, d - 0.008, key)
	box(r.position.x + 0.01, r.end.y - t, z + 0.004, r.size.x - 0.02, t, d - 0.008, key)

## a roller shutter down over a rectangle, its face on the plane z
func _persiana(r: Rect2, z: float, c := SHUTTER, cd := SHUT_D) -> void:
	box(r.position.x, r.position.y, z - 0.02, r.size.x, r.size.y, 0.02, c)
	var y := r.position.y + 0.06
	while y < r.end.y - 0.03:
		box(r.position.x, y, z, r.size.x, 0.014, 0.012, cd)
		y += 0.09

## a band of louvres: slats across a frame, their face on the plane z
func _lamas(r: Rect2, z: float, frame, slat, step := 0.09) -> void:
	_marco(r, z, 0.05, 0.05, frame)
	box(r.position.x + 0.04, r.position.y + 0.04, z - 0.01, r.size.x - 0.08, r.size.y - 0.08, 0.012, 0x161618)
	var y := r.position.y + 0.07
	while y < r.end.y - 0.06:
		box(r.position.x + 0.05, y, z + 0.005, r.size.x - 0.1, 0.05, 0.03, slat)
		y += step

## The lit inside of a shop behind a hole of a wall: its back `deep` behind the wall's plane, its sides `wide`
## beyond the hole's, its ceiling and its floor.
func _caja_luz(x0: float, x1: float, y0: float, y1: float, deep: float, wide: float, key) -> void:
	var a := x0 - wide
	var b := x1 + wide
	box(a - 0.03, y0 - 0.2, -deep - 0.03, b - a + 0.06, y1 - y0 + 0.4, 0.03, key)
	box(a - 0.03, y0 - 0.2, -deep - 0.01, 0.03, y1 - y0 + 0.4, deep - 0.32, key)
	box(b, y0 - 0.2, -deep - 0.01, 0.03, y1 - y0 + 0.4, deep - 0.32, key)
	box(a - 0.01, y1 + 0.1, -deep - 0.01, b - a + 0.02, 0.03, deep - 0.32, key)
	box(a - 0.01, y0 - 0.045, -deep - 0.01, b - a + 0.02, 0.03, deep - 0.32, 0x8c8a84)

## a shop's glass in a hole: its frame, its pane, the lit inside behind
func _escaparate(r: Rect2, frame, inside: String, deep := 1.6) -> void:
	_marco(r, -0.12, 0.06, 0.06, frame)
	box(r.position.x + 0.05, r.position.y + 0.05, -0.105, r.size.x - 0.1, r.size.y - 0.1, 0.012, "vidrio")
	_caja_luz(r.position.x, r.end.x, r.position.y, r.end.y, deep, 0.2, inside)

## a glass door in its frame, the lit inside behind
func _puerta_vidrio(r: Rect2, frame, inside: String, z := -0.12) -> void:
	_marco(r, z, 0.07, 0.06, frame)
	box(r.position.x + 0.06, r.position.y + 0.06, z + 0.015, r.size.x - 0.12, r.size.y - 0.12, 0.012, "vidrio")
	box(r.end.x - 0.2, r.position.y + 1.0, z + 0.06, 0.03, 0.4, 0.04, ALU)     # its handle
	_caja_luz(r.position.x, r.end.x, r.position.y, r.end.y, 1.6 - z, 0.2, inside)

## the name in a sign-writer's script
func _letrero(s: String, at: Vector3, hex: int, px: int, pixel: float) -> Label3D:
	var l: Label3D = _text(s, at, px, hex, pixel)
	var ft = load(SCRIPT) if ResourceLoader.exists(SCRIPT) else null
	if ft is Font:
		l.font = ft
	return l

## letters on a board, thick
func _rotulo(s: String, at: Vector3, px: int, hex: int, pixel := 0.0042, thick := 10) -> Label3D:
	var l := _text(s, at, px, hex, pixel)
	l.outline_size = thick
	l.outline_modulate = l.modulate
	return l

## a round plate on a board: its face on the plane z, 2 cm thick
func _disco(cx: float, cy: float, r: float, z: float, key) -> void:
	var pts := PackedVector2Array()
	for k in range(24):
		var ang := TAU * k / 24.0
		pts.append(Vector2(cx + cos(ang) * r, cy + sin(ang) * r))
	slab(pts, z, 0.02, key)

## one stretch of wall in a bay: its own facing, cut by the holes that lie inside it
func _lienzo(x0: float, x1: float, y0: float, y1: float, key, holes: Array) -> void:
	var mine: Array = []
	for r: Rect2 in holes:
		if r.position.x >= x0 - 0.001 and r.end.x <= x1 + 0.001 and r.position.y >= y0 - 0.001 and r.end.y <= y1 + 0.001:
			mine.append(r)
	masonry(x0, x1, y0, y1, mine, [], key, key)

# ---------------- the ground floor and its mezzanine ----------------
func _bajo() -> void:
	home()
	for b in BAYS:
		var x0: float = b[0]
		var x1: float = b[1]
		match String(b[2]):
			"pilar":
				_lienzo(x0, x1, -1.5, MEZ, "sillar", [])
			"telefonos":
				_telefonos(x0, x1)
			"ortopedia":
				_ortopedia(x0, x1)
			"portal2":
				_portal(x0, x1, 10.63, 11.89, Rect2(10.55, 3.3, 1.4, 1.05), "PORTAL 2")
			"notaria":
				_notaria(x0, x1)
			"ladrillo":
				_ladrillo(x0, x1)
			"pared_blanca":
				_pared_blanca(x0, x1)
			"bajante":
				_bajante(x0, x1)
			"joyeria":
				_joyeria(x0, x1)
			"portal1":
				_portal(x0, x1, 28.27, 29.39, Rect2(28.2, 3.25, 1.8, 1.1), "PORTAL 1")
			"abogado":
				_abogado(x0, x1)
			"heladeria":
				_heladeria(x0, x1)
	# the stone band over the whole ground floor, a little proud
	box(-0.02, MEZ, 0.0, _ln + 0.04, BAND1 - MEZ, 0.05, "sillar")
	box(-0.02, MEZ - 0.03, 0.0, _ln + 0.04, 0.03, 0.035, "sillar")

## TELÉFONOS: dark cladding, a shop window and a glass door, its board, a band of windows in the mezzanine
func _telefonos(x0: float, x1: float) -> void:
	var glass := Rect2(0.55, 0.1, 1.68, SHOP_Y - 0.1)
	var door := Rect2(2.28, 0.0, 0.52, 2.3)
	var mez := Rect2(0.75, 3.35, 3.0, 0.85)
	_lienzo(x0, x1, -1.5, MEZ, "chapa", [glass, door, mez])
	_escaparate(glass, ALU_D, "dentro_telefonos")
	_puerta_vidrio(door, ALU_D, "dentro_telefonos")
	for k in range(4):                                   # (phones on their stands behind the glass)
		box(0.7 + k * 0.38, 0.95, -0.9, 0.3, 0.06, 0.25, 0xd9d6cc)
		box(0.78 + k * 0.38, 1.01, -0.85, 0.08, 0.15, 0.012, 0x151515)
		box(0.92 + k * 0.38, 1.01, -0.85, 0.08, 0.15, 0.012, 0x222a33)
	window(mez, ALU_D, GLASS, 0)
	box(0.55, 2.55, 0.02, 3.3, 0.5, 0.08, "chapa_j")      # its board: orange letters on black
	_rotulo(SHOPS["telefonos"]["name"], Vector3(2.2, 2.8, 0.104), 88, ORANGE, 0.0042, 8)
	signs += 1
	shops_built += 1

## ORTOPEDIA: brown cladding, a shutter and two windows under a blue board, three panes in the mezzanine
func _ortopedia(x0: float, x1: float) -> void:
	var gate := Rect2(4.2, 0.0, 2.0, 2.4)
	var w1 := Rect2(6.5, 0.45, 1.4, 1.95)
	var w2 := Rect2(8.1, 0.45, 1.35, 1.95)
	var mez := Rect2(4.15, 3.25, 5.3, 1.1)
	_lienzo(x0, x1, -1.5, MEZ, "chapa_m", [gate, w1, w2, mez])
	_puerta_vidrio(Rect2(4.25, 0.0, 1.9, 2.38), ALU_D, "dentro_ortopedia", -0.2)     # (its way in: glass behind the shutter)
	_escaparate(w1, ALU_D, "dentro_ortopedia")
	_escaparate(w2, ALU_D, "dentro_ortopedia")
	box(6.7, 0.45, -0.7, 1.0, 0.55, 0.5, 0xe9e6de)       # (a stand with a crutch and a box behind the glass)
	box(6.95, 1.0, -0.6, 0.04, 1.0, 0.04, 0x9aa0a6)
	box(8.4, 0.45, -0.7, 0.8, 0.7, 0.5, 0xe9e6de)
	window(mez, 0x2a1d16, GLASS, 0)
	for x: float in [5.92, 7.68]:
		box(x - 0.035, 3.25, -DEEP + 0.04, 0.07, 1.1, 0.065, 0x2a1d16)
	box(4.2, 2.6, 0.02, 5.25, 0.5, 0.08, BLUE)
	_rotulo(SHOPS["ortopedia"]["name"], Vector3(6.82, 2.85, 0.104), 88, 0xf4f0e6, 0.0042, 8)
	_disco(4.6, 2.85, 0.17, 0.104, 0xf4f0e6)              # its mark: a white cross on a disc (mine)
	box(4.57, 2.73, 0.126, 0.06, 0.24, 0.01, BLUE)
	box(4.48, 2.82, 0.126, 0.24, 0.06, 0.01, BLUE)
	signs += 1
	shops_built += 1

## a stone pier with a portal: its glass door in a dark frame, a fanlight with the portal's word, a window above
func _portal(x0: float, x1: float, d0: float, d1: float, mez: Rect2, word: String) -> void:
	var door := Rect2(d0, 0.0, d1 - d0, 2.85)
	_lienzo(x0, x1, -1.5, MEZ, "sillar", [door, mez])
	_marco(door, -0.15, 0.08, 0.07, 0x3a2a20)
	box(d0 + 0.04, 2.38, -0.14, d1 - d0 - 0.08, 0.07, 0.06, 0x3a2a20)         # the transom
	box(d0 + 0.07, 0.07, -0.13, d1 - d0 - 0.14, 2.3, 0.012, "vidrio")
	box((d0 + d1) / 2.0 - 0.02, 0.07, -0.13, 0.04, 2.31, 0.03, 0x3a2a20)      # two leaves
	box(d0 + 0.07, 2.45, -0.13, d1 - d0 - 0.14, 0.33, 0.012, "vidrio")
	_text(word, Vector3((d0 + d1) / 2.0, 2.61, -0.112), 40, 0xd9c9a0, 0.004)
	_caja_luz(d0, d1, 0.0, 2.85, 2.2, 0.3, "dentro_portal")
	box(d0 - 0.06, -0.3, 0.0, d1 - d0 + 0.12, 0.33, 0.06, "sillar")            # its step
	window(mez, 0x3a2a20, GLASS, 0)
	box(d1 + 0.12, 1.3, 0.02, 0.18, 0.28, 0.03, 0x9a9ea2)                       # the intercom
	box(d1 + 0.15, 1.36, 0.05, 0.12, 0.1, 0.01, 0x2a2c2f)

## the Notaría: a glass door in dark aluminium with the word on the glass; over it the mezzanine's glazing
func _notaria(x0: float, x1: float) -> void:
	var door := Rect2(12.33, 0.0, 0.7, SHOP_Y)
	var mez := Rect2(12.3, 3.05, 0.77, 1.35)
	_lienzo(x0, x1, -1.5, MEZ, "chapa", [door, mez])
	_puerta_vidrio(door, ALU_D, "dentro_notaria")
	_text(SHOPS["notaria"]["name"], Vector3(12.68, 1.55, -0.092), 30, 0xe8e8e8, 0.004)
	window(mez, ALU_D, GLASS, 0)
	box(13.12, 1.45, 0.02, 0.3, 0.4, 0.015, GOLD)                               # its brass plate on the brick beside
	_text(SHOPS["notaria"]["name"], Vector3(13.27, 1.7, 0.037), 14, 0x3a2a10, 0.004)
	signs += 1
	shops_built += 1

## the brick panel: a big window below, the mezzanine's glazing above
func _ladrillo(x0: float, x1: float) -> void:
	var win := Rect2(14.02, 0.4, 1.57, 2.2)
	var mez := Rect2(13.2, 3.05, 2.5, 1.35)
	_lienzo(x0, x1, -1.5, MEZ, "ladrillo", [win, mez])
	_escaparate(win, ALU_D, "dentro_notaria")
	box(14.02, 0.33, 0.0, 1.57, 0.07, 0.06, "sillar")
	window(mez, ALU_D, GLASS, 0)
	box(13.2 + 1.25 - 0.035, 3.05, -DEEP + 0.04, 0.07, 1.35, 0.065, ALU_D)

## the "pared blanca" (the user): white below, a band of brick, white again with four slots on top, a metal door
func _pared_blanca(x0: float, x1: float) -> void:
	var door := Rect2(20.33, 0.0, 0.61, 2.1)
	var slots: Array = []
	for k in range(4):
		slots.append(Rect2(18.65 + k * 0.6, 3.98, 0.1, 0.38))
	_lienzo(x0, x1, -1.5, 2.9, "revoco", [door])
	_lienzo(x0, x1, 2.9, 3.55, "ladrillo", [])
	_lienzo(x0, x1, 3.55, MEZ, "revoco", slots)
	for r: Rect2 in slots:
		box(r.position.x, r.position.y, -0.3, r.size.x, r.size.y, 0.02, 0x101012)
	box(x0, 4.36, 0.0, x1 - x0, 0.1, 0.04, LOSA_D)                               # a brown lintel over them
	_marco(door, -0.06, 0.05, 0.06, 0x8a8e92)                                     # the metal door: a frame and louvres
	box(20.36, 0.03, -0.07, 0.55, 2.04, 0.02, 0xa4a8ac)
	for y: float in [1.55, 0.25]:
		var yy := y
		for k in range(4):
			box(20.4, yy, -0.05, 0.47, 0.035, 0.03, 0x7a7e82)
			yy += 0.07
	box(20.82, 1.0, -0.04, 0.05, 0.12, 0.04, 0x3a3c40)                          # its lock

## the pilaster with the downpipe: stone, a vent on the mezzanine
func _bajante(x0: float, x1: float) -> void:
	_lienzo(x0, x1, -1.5, MEZ, "sillar", [])
	drum(Vector3(x0 + 0.18, -0.3, 0.07), 0.045, 0.045, TOP + 0.3, RUST, 8)
	_lamas(Rect2(x0 + 0.32, 3.62, 0.6, 0.5), 0.02, 0xdedcd6, 0xcac8c2, 0.08)

## the Joyería as it is today: black, a show window either side of a glass door, a notice by the door, its board with
## the word in gold script and a diamond (mine, no initials), four louvred panels over it, blossom hanging both sides
func _joyeria(x0: float, x1: float) -> void:
	var wl := Rect2(22.14, 0.35, 1.76, SHOP_Y - 0.35)
	var door := Rect2(23.95, 0.0, 0.7, SHOP_Y)
	var wr := Rect2(25.3, 0.35, 0.82, SHOP_Y - 0.35)
	_lienzo(x0, x1, -1.5, MEZ, "chapa_j", [wl, door, wr])
	_escaparate(wl, 0x3a3a3c, "dentro_joyeria", 0.7)
	_escaparate(wr, 0x3a3a3c, "dentro_joyeria", 0.7)
	_puerta_vidrio(door, ALU, "dentro_joyeria")
	for r: Rect2 in [wl, wr]:                            # the wooden shelves and what glints on them
		for sy: float in [0.95, 1.55]:
			box(r.position.x + 0.06, sy, -0.6, r.size.x - 0.12, 0.035, 0.3, SHELF)
			var x := r.position.x + 0.14
			var k := 0
			while x < r.end.x - 0.12:
				var hex: int = [GOLD, 0xd9dde2, 0xb8bcc2, 0xe0c060][k % 4]
				box(x, sy + 0.035, -0.5, 0.07, 0.06 + 0.03 * (k % 2), 0.05, hex)
				x += 0.17
				k += 1
		box(r.position.x + 0.06, r.position.y + 0.04, -0.62, r.size.x - 0.12, 0.3, 0.3, SHELF)
	box(24.78, 1.5, 0.02, 0.4, 0.3, 0.02, 0x2a2a2a)                           # the notice by the door
	box(24.81, 1.53, 0.04, 0.34, 0.24, 0.01, PAPER)
	# its board: the gold script, a gold line under it, the diamond
	box(22.05, 2.55, 0.02, 4.67, 0.72, 0.08, "chapa_j")
	var l := _letrero(SHOPS["joyeria"]["name"], Vector3(25.0, 2.93, 0.104), GOLD, 96, 0.0055)
	l.outline_size = 2
	l.outline_modulate = l.modulate
	box(22.35, 2.6, 0.1, 4.1, 0.025, 0.01, "oro")
	var dx := 23.15
	var dy := 2.93
	slab(PackedVector2Array([Vector2(dx - 0.2, dy + 0.08), Vector2(dx - 0.1, dy + 0.18), Vector2(dx + 0.1, dy + 0.18),
		Vector2(dx + 0.2, dy + 0.08), Vector2(dx, dy - 0.2)]), 0.104, 0.012, "oro")
	slab(PackedVector2Array([Vector2(dx - 0.13, dy + 0.07), Vector2(dx - 0.07, dy + 0.13), Vector2(dx + 0.07, dy + 0.13),
		Vector2(dx + 0.13, dy + 0.07), Vector2(dx, dy - 0.11)]), 0.118, 0.006, "chapa_j")
	signs += 1
	# the four louvred panels over the board
	var pw := (x1 - x0 - 0.2) / 4.0
	for k in range(4):
		_lamas(Rect2(x0 + 0.1 + k * pw + 0.03, 3.38, pw - 0.06, 1.05), 0.02, 0x2a2b2d, 0x34363a)
	# the blossom hanging down both sides
	for side: float in [x0 + 0.1, x1 - 0.1]:
		var sd := int(side * 10.0)
		for j in range(14):
			var t := float(j) / 13.0
			var yb := 3.35 - t * 1.6
			var xb := side + (0.12 if side < 24.0 else -0.12) * sin(t * 5.0 + sd)
			ball(Vector3(xb, yb, 0.16 + 0.04 * sin(j * 1.7)), 0.09 - 0.03 * t, PINK[(j + sd) % PINK.size()], 1.0, 8, 5)
		for j in range(6):
			ball(Vector3(side + 0.15 * cos(j * 1.1), 3.35 + 0.05 * sin(j * 2.0), 0.14), 0.1, PINK[j % PINK.size()], 1.0, 8, 5)
	shops_built += 1

## the Abogado: dark brown wood, a window, a recessed wooden door, the word on a band, the mezzanine's window with
## its blinds and two shutters of louvres
func _abogado(x0: float, x1: float) -> void:
	var win := Rect2(30.4, 0.3, 1.66, 1.8)
	var door := Rect2(32.78, 0.0, 0.77, 2.1)
	var mez := Rect2(30.4, 2.85, 1.8, 1.5)
	_lienzo(x0, x1, -1.5, MEZ, "madera", [win, door, mez])
	_escaparate(win, 0x2a1d16, "dentro_abogado", 1.2)
	box(30.4, 1.4, -0.7, 1.66, 0.7, 0.04, 0xe9e6de)                             # (a blind half down behind the glass, from its head)
	window(Rect2(32.78, 0.0, 0.77, 2.1), 0x2a1d16, 0x4a3020, 0)              # the door, deep in: dark wood
	box(32.82, 0.05, -DEEP + 0.02, 0.69, 2.0, 0.03, 0x5a3a24)
	box(33.38, 0.95, -DEEP + 0.06, 0.03, 0.2, 0.04, GOLD)
	box(30.32, 2.2, 0.02, 3.42, 0.48, 0.05, 0x4a3020)                           # its band and its word
	_rotulo(SHOPS["abogado"]["name"], Vector3(32.0, 2.44, 0.074), 80, PALE, 0.0042, 4)
	signs += 1
	window(mez, 0x2a1d16, GLASS, 0)
	var y := 2.95                                        # (the vertical blinds behind its glass)
	var x := 30.5
	while x < 32.1:
		box(x, y, -DEEP - 0.04, 0.07, 1.3, 0.01, 0xd8d4ca)
		x += 0.09
	for k in range(2):
		_lamas(Rect2(32.3 + k * 0.72, 2.85, 0.7, 1.5), 0.02, 0x4a3020, 0x5a3a24, 0.08)
	shops_built += 1

## the Heladería: dark cladding, a recessed door, a small window, a big glass with tables inside, a poster above
## (mine: a cup of ice cream, no people), louvres over the door
func _heladeria(x0: float, x1: float) -> void:
	var door := Rect2(34.5, 0.0, 0.9, 2.3)
	var small := Rect2(35.6, 0.9, 0.8, 1.4)
	var big := Rect2(36.6, 0.25, 3.1, 2.2)
	_lienzo(x0, x1, -1.5, MEZ, "chapa", [door, small, big])
	_puerta_vidrio(Rect2(34.5, 0.0, 0.9, 2.3), ALU_D, "dentro_heladeria", -0.3)
	_escaparate(small, ALU_D, "dentro_heladeria")
	_escaparate(big, ALU_D, "dentro_heladeria", 2.4)
	# inside: two small round tables, each with two red chairs at it
	for tx: float in [37.4, 38.9]:
		drum(Vector3(tx, 0.0, -1.3), 0.04, 0.04, 0.72, 0x8a8e92, 8)
		drum(Vector3(tx, 0.72, -1.3), 0.32, 0.32, 0.03, 0xe8e6e0, 16)
		for sx: float in [-0.5, 0.5]:
			var chx := tx + sx
			box(chx - 0.19, 0.44, -1.49, 0.38, 0.04, 0.38, RED)            # the seat...
			var back := chx + (0.17 if sx > 0.0 else -0.21)                # ...its back on the far side from the table
			box(back, 0.48, -1.49, 0.04, 0.42, 0.38, RED)
			for lx: float in [chx - 0.16, chx + 0.13]:
				box(lx, 0.0, -1.46, 0.03, 0.44, 0.03, 0x8a8e92)
				box(lx, 0.0, -1.17, 0.03, 0.44, 0.03, 0x8a8e92)
	box(36.8, 0.25, -2.0, 2.6, 1.0, 0.5, 0xd9d6cc)                             # the counter with its tubs at the back
	for k in range(8):
		box(36.95 + k * 0.3, 1.25, -1.9, 0.24, 0.05, 0.3, [0xf2a0b4, 0xf6ead2, 0x7a4a2e, 0x9fd18a, 0xf3d36a][k % 5])
	var w := _letrero(SHOPS["heladeria"]["name"], Vector3(38.15, 2.15, -0.09), RED, 72, 0.0042)
	w.outline_size = 2
	w.outline_modulate = w.modulate
	signs += 1
	# the poster over the big glass: a cup of three scoops and a wafer (mine)
	var p0 := 36.5
	var p1 := 39.7
	box(p0, 2.62, 0.02, p1 - p0, 1.78, 0.05, 0xf6d9e0)
	var cx := (p0 + p1) / 2.0
	slab(PackedVector2Array([Vector2(cx - 0.45, 3.15), Vector2(cx + 0.45, 3.15), Vector2(cx + 0.28, 2.75), Vector2(cx - 0.28, 2.75)]), 0.072, 0.01, 0xf2f2f2)
	for k in range(3):
		_disco(cx - 0.28 + k * 0.28, 3.32 + (0.12 if k == 1 else 0.0), 0.24, 0.074 + k * 0.004, SCOOPS[k])
	_disco(cx, 3.82, 0.07, 0.09, RED)                                             # a cherry on top
	slab(PackedVector2Array([Vector2(cx + 0.3, 3.4), Vector2(cx + 0.38, 3.44), Vector2(cx + 0.62, 3.95), Vector2(cx + 0.54, 3.99)]), 0.09, 0.006, 0xd9a85a)
	_letrero("¡Helados!", Vector3(p0 + 0.62, 3.6, 0.075), RED, 64, 0.0042)
	_letrero("¡Helados!", Vector3(p1 - 0.62, 3.6, 0.075), RED, 64, 0.0042)
	for k in range(2):
		_lamas(Rect2(34.3 + k * 1.0, 2.7, 0.95, 1.7), 0.02, 0x2a2b2d, 0x3a3c40, 0.08)
	shops_built += 1

## Each business shut: its shutters down over its glass (the offices keep theirs bare, only dark inside)
func _cierre(key: String) -> void:
	home()
	match key:
		"telefonos":
			_persiana(Rect2(0.55, 0.0, 2.25, SHOP_Y + 0.05), 0.05)
		"ortopedia":
			_persiana(Rect2(4.2, 0.0, 2.0, 2.4), 0.05)
			_persiana(Rect2(6.5, 0.45, 1.4, 1.95), 0.05)
			_persiana(Rect2(8.1, 0.45, 1.35, 1.95), 0.05)
		"joyeria":
			_persiana(Rect2(22.14, 0.0, 3.98, SHOP_Y + 0.05), 0.09, 0x3a3b3e, 0x2a2b2d)      # (in front of the notice by the door)
		"heladeria":
			_persiana(Rect2(34.56, 0.0, 0.78, 2.24), -0.2)
			_persiana(Rect2(35.6, 0.9, 0.8, 1.4), 0.05)
			_persiana(Rect2(36.6, 0.25, 3.1, 2.2), 0.05)
	home()

# ---------------- the two floors of balconies ----------------
func _alto() -> void:
	home()
	var holes: Array = []
	for fy: float in [F1, F2]:
		for q in BALCONIES:
			var a: float = q[0]
			var b: float = q[1]
			holes.append(Rect2(a + 0.15, fy, b - a - 0.3, OH))
	for zone in UPPER:
		_lienzo(float(zone[0]), float(zone[1]), BAND1, TOP, String(zone[2]), holes)
	var drops: Array = [0.0, 0.6, 1.0, 0.0, 0.35, 0.0, 0.8, 0.0, 0.5, 1.0, 0.0, 0.25, 0.0, 0.7]
	var k := 0
	for fy: float in [F1, F2]:
		for q in BALCONIES:
			var a: float = q[0]
			var b: float = q[1]
			_hueco(Rect2(a + 0.15, fy, b - a - 0.3, OH), float(drops[(k * 5) % drops.size()]))
			_balcon(a, b, fy)
			k += 1

## a balcony door: dark joinery, one leaf or two, its blind part way down
func _hueco(r: Rect2, drop: float) -> void:
	window(r, WOOD_D, GLASS, 1)
	box(r.position.x, r.end.y - 0.22, -DEEP + 0.02, r.size.x, 0.217, 0.04, BLIND_D)      # the blind's box (its top under the frame's)
	if drop > 0.01:
		var d := (OH - 0.22) * drop
		var top := r.end.y - 0.22
		box(r.position.x, top - d, -0.22, r.size.x, d, 0.02, BLIND)
		var y := top - d + 0.04
		while y < top - 0.03:
			box(r.position.x, y, -0.2, r.size.x, 0.014, 0.012, BLIND_D)
			y += 0.09
	openings += 1

## a straight balcony: its brown slab, its railing of black iron bars between a flat top rail and a foot rail
func _balcon(x0: float, x1: float, fy: float) -> void:
	box(x0, fy - BAL_T + 0.004, -0.03, x1 - x0, BAL_T, BAL_OUT + 0.03, LOSA)      # (its back sunk in the wall, its top a hair over the stone band)
	box(x0 - 0.01, fy - BAL_T - 0.02, BAL_OUT - 0.04, x1 - x0 + 0.02, 0.03, 0.05, LOSA_D)     # its drip
	var z := BAL_OUT - 0.05
	var y_top := fy + RAIL
	for q in [[Vector3(x0 + 0.04, 0, 0.02), Vector3(x0 + 0.04, 0, z)], [Vector3(x0 + 0.04, 0, z), Vector3(x1 - 0.04, 0, z)],
			[Vector3(x1 - 0.04, 0, z), Vector3(x1 - 0.04, 0, 0.02)]]:
		var p: Vector3 = q[0]
		var e: Vector3 = q[1]
		bar(p + Vector3(0, y_top, 0), e + Vector3(0, y_top, 0), 0.045, 0.025, NEGRO)
		bar(p + Vector3(0, fy + 0.06, 0), e + Vector3(0, fy + 0.06, 0), 0.025, 0.025, NEGRO)
		bar(p + Vector3(0, y_top - 0.12, 0), e + Vector3(0, y_top - 0.12, 0), 0.015, 0.015, NEGRO)
		var run := p.distance_to(e)
		var n := maxi(1, int(round(run / 0.11)))
		for i in range(n + 1):
			var c := p.lerp(e, float(i) / n)
			box(c.x - 0.007, fy + 0.06, c.z - 0.007, 0.014, RAIL - 0.07, 0.014, NEGRO)
	balconies += 1

# ---------------- the cornice and the roof ----------------
## where the line from `a` to `b` is at the depth z
func _at(a: Vector2, b: Vector2, z: float) -> Vector2:
	if absf(b.y - a.y) < 0.001:
		return Vector2(a.x, z)
	return Vector2(lerpf(a.x, b.x, (z - a.y) / (b.y - a.y)), z)

## The flat behind, a plain white cornice over the street, and a range of tiles along the front, hipped at both ends
## (`north`, `south`: where each party wall goes from the front's end).
func _tejado(lid: Array, north: Vector2, south: Vector2) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(lid)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), FLAT, Vector3.UP)
	box(0.0, TOP - 0.02, 0.0, _ln, 0.16, EAVE, "cornisa")
	box(0.0, TOP - 0.1, 0.0, _ln, 0.08, 0.06, "cornisa")
	var ze := EAVE + 0.02
	var y0 := TOP + 0.14
	var yr := y0 + PITCH * RH
	ridge_y = yr
	var ka := Vector2.ZERO
	var kb := Vector2(_ln, 0.0)
	var zr := ze - RH
	var zi := ze - 2.0 * RH
	var e0 := Vector2(0.0, ze)
	var e1 := Vector2(_ln, ze)
	var t0 := Vector2(_at(ka, north, zr).x + RH, zr)
	var t1 := Vector2(_at(kb, south, zr).x - RH, zr)
	var b0 := _at(ka, north, zi)
	var b1 := _at(kb, south, zi)
	roof([_v(e0, y0), _v(e1, y0), _v(t1, yr), _v(t0, yr)])
	roof([_v(b0, y0), _v(t0, yr), _v(t1, yr), _v(b1, y0)])
	roof([_v(e0, y0), _v(b0, y0), _v(t0, yr)])
	roof([_v(e1, y0), _v(b1, y0), _v(t1, yr)])
	for q in [[e0, t0], [b0, t0], [e1, t1], [b1, t1]]:
		ridge(_v(q[0], y0).lerp(_v(q[1], yr), 0.08), _v(q[1], yr))
	ridge(_v(t0, yr), _v(t1, yr))

## the street lamps along this stretch are farola_calle.gd's (its SPOTS on real_8); nothing of its own here
func _farolas() -> void:
	pass

# ---------------- the hours ----------------
func _within(hours: Dictionary, day: int, hour: float) -> bool:
	for span in hours.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

## is the business `key` open (proposed hours, mine; the jewellery's are its real ones)? Always open in Modo Golismeo.
func open_at(key: String, day: int, hour: float) -> bool:
	return golismeo() or _within(SHOPS[key]["hours"], day, hour)

## open: lit behind its glass; shut: its shutters down, dark
func set_hour(day: int, hour: float) -> void:
	for key in SHOPS:
		var on := open_at(String(key), day, hour)
		open_now[key] = on
		if _shut.has(key):
			(_shut[key] as Node3D).visible = not on
		var mk := "dentro_" + String(key)
		if _mats.has(mk):
			(_mats[mk] as StandardMaterial3D).emission_energy_multiplier = 0.2 if on else 0.012
	if _mats.has("dentro_portal"):
		(_mats["dentro_portal"] as StandardMaterial3D).emission_energy_multiplier = 0.1

var _last := ""
func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var day := int(game.weekday)
		var hour := float(game.clock)
		var sig := ""
		for key in SHOPS:
			sig += "1" if open_at(String(key), day, hour) else "0"
		if sig != _last:
			_last = sig
			set_hour(day, hour)
