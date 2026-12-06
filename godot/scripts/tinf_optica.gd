extends "res://scripts/obra.gd"
## The corner block of the Calle del Teniente Infante with the Calle de Cervantes (house cerv_b709 of the map), with the
## optician's on its ground floor (the user, 5 December 2026: «Si hazla a mano. En vez de Opticalia Innova la llamaremos
## Óptica Calia»). A block of flats of the seventies, a ground floor and four floors over it, every wall clad in brown
## glazed tiles with cream bands at the sills and deep cream reveals round the windows:
##   - three bays of balconies with wooden balusters, one over another on each floor: round the corner (along the
##     Teniente Infante, the chamfer and the Cervantes), at the west end of the Teniente Infante (by tin_x10) and at
##     the north end of the Cervantes; striped awnings over the first ones;
##   - between them windows with roller blinds half down, in deep cream reveals: two a floor on the Teniente Infante,
##     five on the Cervantes;
##   - below, a ground floor clad in cream stone: on the Teniente Infante a wooden garage door, the flats' doorway and
##     the optician's two windows with their doors; the optician's big corner window on the chamfer; on the Cervantes,
##     under a tiled canopy with a ceiling of wooden slats and little lamps, the optician's last window, the clothes
##     shop «El Roble» (two windows and its door, a green picture of leaves on the glass), the watch shop «Las Agujas»
##     (a window with a picture of wheels under a louvred vent), the flats' second doorway and a little grilled window;
##   - a deep eave of brown tiles at the top, a flat roof behind.
## The names are the game's own: «Óptica Calia» (the user's), «El Roble» and «Las Agujas» (mine). Each shop keeps its
## hours (mine) and drops its grey shutters out of them.
##
## Sources: Street View, November 2024 (five places in the two streets): the bays, the windows a floor, the shops and
## doors along the ground floor, the canopy. Left out: the brands, the alarm plates, the estate agents' boards and the
## crossing's sign.
##
## Frame: the town's own (x east, z south), lifted to the level of the fronts' ground: points of the map are points here.
## Each front is built in its own frame (face(a, b)): x along it from `a`, +z out to the street.

const DentroS = preload("res://scripts/calia_dentro.gd")
const HOUSE := "cerv_b709"
const SW := Vector2(-13.37, 87.46)        # the Teniente Infante front's west end (by tin_x10)...
const SE := Vector2(-0.86, 85.86)         # ...its east end, where the chamfer starts
const CE := Vector2(0.91, 83.4)           # the chamfer's other end, the Cervantes front's south end
const NE := Vector2(-11.24, 61.09)        # the Cervantes front's north end
const G := 3.55                           # the first floor
const STEP := 2.85                        # from floor to floor
const FLOORS := 4
const ROOF := 14.95                       # the roof's slab, under the eave
const SILL := 0.95                        # the windows' sills over their floor...
const HEAD := 2.3                         # ...and their heads
const WIN_W := 1.4
const BAL_OUT := 0.8                      # how far the balconies stand out
const TI_WEST := [0.15, 3.4]              # the bay of balconies at the Teniente Infante's west end
const TI_CORNER := 2.6                    # the corner's balconies reach this far back along the Teniente Infante...
const CV_CORNER := 2.8                    # ...and along the Cervantes
const CV_NORTH := 2.85                    # the bay of balconies at the Cervantes's north end (from its end back)
const WIN_TI := [5.3, 8.2]                # the windows' middles on the Teniente Infante
const WIN_CV := [5.0, 8.6, 12.2, 15.8, 19.4]

const MADERA := 0x5a3a22                  # the doors' dark wood
const MADERA_C := 0x6e4426                # the balusters' and the ceilings' lighter wood
const ALU := 0x2a2c30                     # the shop fronts' dark aluminium
const AZUL := 0x14284a                    # the optician's boards
const GLASS := 0x1f2a33
const PERSIANA := 0xcdb88e                # the roller blinds

const HOURS_OPTICA := [[0, 4, 9.5, 13.5], [0, 4, 17.0, 20.5], [5, 5, 10.0, 13.5]]     # [first day, last day, from, to] (0 Monday)
const HOURS_MODA := [[0, 5, 10.0, 14.0], [0, 5, 17.0, 21.0]]
const HOURS_RELOJ := [[0, 4, 9.5, 13.5], [0, 4, 17.0, 20.5], [5, 5, 10.0, 13.5]]

var dentro                                # the optician's inside, a set of its own (calia_dentro.gd), walked into by the green arrow
var door_x := 0.0                         # the middle of its door on the Teniente Infante (from SW)
var fits := false
var spread := 0.0                         # how far the ground of the two fronts falls, end to end
var windows := 0
var balconies := 0
var balusters := 0
var boards := 0
var doors := 0
var shops := {}                           # name -> {"hours", "open" (node), "shut" (node), "is_open"}
var faces := {}                           # name -> [a, b] of each front on the map
var _lid: Array = []
var _floors_y: Array = []

static var _tile_tex: ImageTexture
static var _stripe_tex: ImageTexture
static var _leaf_tex: ImageTexture
static var _gear_tex: ImageTexture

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
		"azulejo":          # the brown glazed tiles
			var tm := StandardMaterial3D.new()
			tm.albedo_texture = _tiles()
			tm.uv1_triplanar = true
			tm.uv1_triplanar_sharpness = 8.0
			tm.uv1_scale = Vector3.ONE / 0.8
			tm.roughness = 0.55
			tm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			m = tm
		"crema":            # the cream bands and reveals
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.95, 0.93, 0.87)), 0.1)
		"chapado":          # the ground floor's cream stone
			m = Tex.mat("stone_tile_wall@1.2", Color(1.0, 0.93, 0.78))
		"medianera":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.9, 0.86, 0.8)), 0.06)
		"toldo":            # the awnings' red and white stripes
			var sm := StandardMaterial3D.new()
			sm.albedo_texture = _stripes()
			sm.roughness = 0.9
			sm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = sm
		"hojas":            # the clothes shop's picture of leaves on its glass
			var lm := StandardMaterial3D.new()
			lm.albedo_texture = _leaves()
			lm.emission_enabled = true
			lm.emission_texture = lm.albedo_texture
			lm.emission_energy_multiplier = 0.35
			m = lm
		"ruedas":           # the watch shop's picture of wheels
			var gm := StandardMaterial3D.new()
			gm.albedo_texture = _gears()
			gm.emission_enabled = true
			gm.emission_texture = gm.albedo_texture
			gm.emission_energy_multiplier = 0.35
			m = gm
		"cristal":          # glass you see through
			var cm := StandardMaterial3D.new()
			cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cm.albedo_color = Color(0.55, 0.68, 0.74, 0.22)
			cm.roughness = 0.15
			cm.metallic_specular = 0.6
			cm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = cm
		_:
			return super(key)
	_mats[key] = m
	return m

# ---------------- the pictures, drawn here ----------------
## brown glazed tiles, 4 x 4 of them, each its own shade, with pale joints
static func _tiles() -> ImageTexture:
	if _tile_tex != null:
		return _tile_tex
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 709
	for ty in range(4):
		for tx in range(4):
			var k := rng.randf_range(-0.07, 0.07)
			var c := Color(0.55 + k + rng.randf_range(-0.03, 0.03), 0.37 + k * 0.8, 0.23 + k * 0.6)
			for y in range(32):
				for x in range(32):
					var p := c
					if x < 2 or y < 2:
						p = Color(0.72, 0.64, 0.55)
					elif x + y < 10:
						p = c.lightened(0.08)
					img.set_pixel(tx * 32 + x, ty * 32 + y, p)
	img.generate_mipmaps()
	_tile_tex = ImageTexture.create_from_image(img)
	return _tile_tex

## the awnings' stripes: red and white, across u
static func _stripes() -> ImageTexture:
	if _stripe_tex != null:
		return _stripe_tex
	var img := Image.create(32, 8, false, Image.FORMAT_RGB8)
	for x in range(32):
		for y in range(8):
			img.set_pixel(x, y, Color(0.72, 0.14, 0.12) if x < 16 else Color(0.95, 0.93, 0.88))
	img.generate_mipmaps()
	_stripe_tex = ImageTexture.create_from_image(img)
	return _stripe_tex

## a picture of leaves, greens in blots (the clothes shop's glass)
static func _leaves() -> ImageTexture:
	if _leaf_tex != null:
		return _leaf_tex
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	img.fill(Color(0.42, 0.55, 0.3))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1709
	for i in range(220):
		var cx := rng.randi_range(0, n - 1)
		var cy := rng.randi_range(0, n - 1)
		var r := rng.randi_range(3, 9)
		var c := Color(0.3 + rng.randf() * 0.35, 0.45 + rng.randf() * 0.35, 0.18 + rng.randf() * 0.2)
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				if x * x + y * y <= r * r:
					img.set_pixel(posmod(cx + x, n), posmod(cy + y, n), c)
	img.generate_mipmaps()
	_leaf_tex = ImageTexture.create_from_image(img)
	return _leaf_tex

## a picture of a watch's wheels: pale grey rings with teeth on a dark ground
static func _gears() -> ImageTexture:
	if _gear_tex != null:
		return _gear_tex
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	img.fill(Color(0.16, 0.17, 0.19))
	for g in [[34, 40, 26], [88, 70, 34], [40, 100, 18], [104, 22, 16]]:
		var cx: int = g[0]
		var cy: int = g[1]
		var r: int = g[2]
		for y in range(-r - 4, r + 5):
			for x in range(-r - 4, r + 5):
				var d := sqrt(float(x * x + y * y))
				var a := atan2(float(y), float(x))
				var tooth := d > r and d < r + 4 and int(floor((a + PI) / TAU * 16.0)) % 2 == 0
				var rim := d <= r and d > r - 4
				var hub := d < r * 0.22
				var spoke := d < r and (absi(x) < 2 or absi(y) < 2)
				if tooth or rim or hub or spoke:
					var px := cx + x
					var py := cy + y
					if px >= 0 and px < n and py >= 0 and py < n:
						img.set_pixel(px, py, Color(0.78, 0.76, 0.7))
	img.generate_mipmaps()
	_gear_tex = ImageTexture.create_from_image(img)
	return _gear_tex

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
		for e in [[NE, CE], [CE, SE], [SE, SW]]:
			if p.distance_to(e[0]) < 0.3 and q.distance_to(e[1]) < 0.3:
				found += 1
				skip.append(i)
	fits = found == 3 and _lid.size() == 9
	if not fits:
		push_warning("tinf_optica.gd: the map's ring of %s is not the expected one" % HOUSE)
		return
	var lows := 99.0
	var highs := -99.0
	for e in [[SW, SE], [CE, NE]]:
		for t in range(9):
			var hh := MapData.height((e[0] as Vector2).lerp(e[1], t / 8.0))
			lows = minf(lows, hh)
			highs = maxf(highs, hh)
	level = (lows + highs) / 2.0 + 0.02
	spread = highs - lows
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	for f in range(FLOORS):
		_floors_y.append(G + f * STEP)
	ring_walls(_lid, -1.5, ROOF + 0.3, "medianera", skip)
	faces = {"teniente": [SW, SE], "chaflan": [SE, CE], "cervantes": [CE, NE]}
	# the shops' looks that come and go
	for s in ["optica", "moda", "reloj"]:
		var op := Node3D.new()
		op.name = "%s abierta" % s
		add_child(op)
		var sh := Node3D.new()
		sh.name = "%s cerrada" % s
		add_child(sh)
		shops[s] = {"open": op, "shut": sh, "is_open": true, "hours": {"optica": HOURS_OPTICA, "moda": HOURS_MODA, "reloj": HOURS_RELOJ}[s], "lit": [], "down": []}
	_teniente()
	_chaflan()
	_cervantes()
	_balcones()
	_alero()
	home()
	_commit()
	# what each shop shows open (its lit inside) and shut (its shutters)
	for s in shops:
		var list_lit: Array = shops[s]["lit"]
		for c in list_lit:
			(c as Callable).call()
		home()
		_commit_to(shops[s]["open"])
		var list_down: Array = shops[s]["down"]
		for c in list_down:
			(c as Callable).call()
		home()
		_commit_to(shops[s]["shut"])
	# the optician's inside: the arrow before its white door on the Teniente Infante
	var dti := (SE - SW).normalized()
	var nf := Vector2(-dti.y, dti.x)
	var at := SW + dti * door_x
	dentro = DentroS.new()
	# (the pavement is under a metre: the door spot 0.3 m out at the door's east side, you come out 0.7 m out at its west
	# side, so the arrow, 1.1 m from the one towards the other, stands before the door 0.7 m out, all on the pavement)
	dentro.build(world, at + nf * 0.3 + dti * 0.55, at + nf * 0.7 - dti * 0.5, atan2(nf.x, nf.y))
	for s in shops:
		set_open(s, true)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(_lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, ROOF)

## the ground at a point of the map, over the level
func _g(p: Vector2) -> float:
	return MapData.height(p) - level

## the ground before the front being built, x along it (0.4 m out)
func _gx(x: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, 0.4)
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

# ---------------- the upper floors of a front ----------------
## the tiled wall from the first floor to the roof, the cream bands at the sills (not in the bays of balconies), the
## windows with their blinds in deep cream reveals; `wins` the windows' middles, `bays` the stretches of balconies
## ([x0, x1]) and the doors on to them
func _plantas(L: float, wins: Array, bays: Array) -> void:
	var holes: Array = []
	var win_rects: Array = []
	var door_rects: Array = []
	for y: float in _floors_y:
		for c: float in wins:
			var r := Rect2(c - WIN_W / 2.0, y + SILL, WIN_W, HEAD - SILL)
			holes.append(r)
			win_rects.append(r)
		for b in bays:
			var bc: float = (float(b[0]) + float(b[1])) / 2.0
			var r2 := Rect2(bc - 0.5, y + 0.03, 1.0, 2.22)
			holes.append(r2)
			door_rects.append(r2)
	masonry(0.0, L, G - 0.4, ROOF + 0.02, holes, [], "azulejo", "azulejo")
	# the cream bands at the sills, broken by the bays
	for y: float in _floors_y:
		var runs: Array = []
		var x := 0.0
		for b in bays:
			if float(b[0]) > x + 0.05:
				runs.append([x, float(b[0])])
			x = float(b[1])
		if L > x + 0.05:
			runs.append([x, L])
		for rr in runs:
			box(float(rr[0]) + 0.01, y + 0.45, 0.0, float(rr[1]) - float(rr[0]) - 0.02, SILL - 0.45 - 0.07, 0.045, "crema")
	for r: Rect2 in win_rects:
		_ventana(r)
	for r: Rect2 in door_rects:
		_balconera(r)

## a window with its roller blind half down, in a deep cream reveal with a white sill
func _ventana(r: Rect2) -> void:
	window(r, 0xe6e4de, GLASS, 1)
	var drop := r.size.y * 0.45
	box(r.position.x + 0.05, r.end.y - drop, -0.235, r.size.x - 0.1, drop, 0.012, PERSIANA)
	for k in range(1, 5):
		box(r.position.x + 0.05, r.end.y - drop * k / 5.0, -0.222, r.size.x - 0.1, 0.012, 0.004, 0xb09a70)
	_marco(r, 0.16, 0.06, "crema")
	box(r.position.x - 0.2, r.position.y - 0.065, 0.05, r.size.x + 0.4, 0.06, 0.06, 0xece8e0)      # the sill
	windows += 1

## a door on to a balcony: wooden frame and glass, its blind a third down
func _balconera(r: Rect2) -> void:
	window(r, MADERA, GLASS, 2)
	var drop := r.size.y * 0.3
	box(r.position.x + 0.05, r.end.y - drop, -0.235, r.size.x - 0.1, drop, 0.012, PERSIANA)
	box(r.position.x + 0.04, r.position.y + 0.04, -0.245, r.size.x - 0.08, 0.6, 0.02, MADERA)

# ---------------- the Teniente Infante ----------------
func _teniente() -> void:
	var L := face(SW, SE)
	_plantas(L, WIN_TI, [TI_WEST, [L - TI_CORNER, L]])
	# the ground floor: the garage door, the flats' doorway, the optician's two windows with their doors
	var garage := _hueco(0.3, 2.4, 2.55, 2.85)
	var portal := _hueco(3.1, 1.3, 2.45, 2.85)
	var ow1 := _hueco(5.0, 2.7, 2.45, 2.45)
	var ow2 := _hueco(8.3, 2.8, 2.45, 2.45)
	masonry(0.0, L, -1.5, G - 0.4, [garage, portal, ow1, ow2], [], "chapado", "chapado")
	box(0.01, G - 0.6, 0.0, L - 0.02, 0.24, 0.05, "azulejo")                           # the tiled band under the first floor
	_cochera(garage)
	_portal(portal)
	_escaparate("optica", ow1, 0.95, 0xf4f4f2)
	_escaparate("optica", ow2, 0.95, 0xc42020)
	door_x = ow1.end.x - 0.005 - 0.95 / 2.0                                              # (the white door: the way in)
	_rotulo(ow1.position.x - 0.1, ow1.end.x + 0.1, ow1.end.y + 0.06, 0.0, "ÓPTICA CALIA", AZUL, 0xffffff)
	_rotulo(ow2.position.x - 0.1, ow2.end.x + 0.1, ow2.end.y + 0.06, 0.0, "ÓPTICA CALIA", AZUL, 0xffffff)
	home()

# ---------------- the chamfer ----------------
func _chaflan() -> void:
	var L := face(SE, CE)
	_plantas(L, [], [[0.0, L]])
	var cw := _hueco(0.25, L - 0.5, 2.45, 2.45)
	masonry(0.0, L, -1.5, G - 0.4, [cw], [], "chapado", "chapado")
	box(0.01, G - 0.6, 0.0, L - 0.02, 0.24, 0.05, "azulejo")
	var ti := (SE - SW).normalized()
	var cv := (NE - CE).normalized()
	_escaparate("optica", cw, 0.0, 0, -Vector2(-ti.y, ti.x), -Vector2(-cv.y, cv.x), 0.6)
	_rotulo(0.05, L - 0.05, cw.end.y + 0.06, 0.0, "ÓPTICA CALIA", AZUL, 0xffffff)
	home()

# ---------------- the Cervantes ----------------
const CANOPY := [2.85, 3.3, 1.1]          # the Cervantes's canopy: its foot, its top, how far out
func _cervantes() -> void:
	var L := face(CE, NE)
	_plantas(L, WIN_CV, [[0.0, CV_CORNER], [L - CV_NORTH, L - 0.15]])
	var cap: float = CANOPY[0] - 0.06
	var ow1 := _hueco(0.35, 3.55, 2.5, cap)
	var ow2 := _hueco(4.3, 3.65, 2.5, cap)
	var mw1 := _hueco(8.45, 2.75, 2.5, cap)
	var md := _hueco(11.5, 1.2, 2.45, cap)
	var mw2 := _hueco(13.0, 1.75, 2.5, cap)
	var rw := _hueco(15.25, 4.3, 1.85, cap - 0.75)
	var louvre := Rect2(rw.position.x, rw.end.y + 0.12, rw.size.x, minf(0.6, cap - rw.end.y - 0.17))
	var has_louvre := louvre.size.y > 0.25
	var portal := _hueco(20.4, 1.3, 2.45, cap)
	var vent := Rect2(22.5, _gx(23.05) + 1.1, 1.1, 1.0)
	var holes := [ow1, ow2, mw1, md, mw2, rw, portal, vent]
	if has_louvre:
		holes.append(louvre)
	masonry(0.0, L, -1.5, G - 0.4, holes, [], "chapado", "chapado")
	_escaparate("optica", ow1, 0.0, 0)
	_escaparate("optica", ow2, 0.95, 0xf4f4f2)
	_escaparate("moda", mw1, 0.0, 0)
	_escaparate("moda", md, 1.2, 0xe8e8e6)
	_escaparate("moda", mw2, 0.0, 0)
	_escaparate("reloj", rw, 0.0, 0)
	_portal(portal)
	# the little grilled window, in a stone frame
	window(vent, MADERA, GLASS, 1)
	grille(vent, 0.08, IRON)
	_marco(vent, 0.12, 0.04, STONE, true)
	# the louvred vent over the watch shop
	if has_louvre:
		_rejilla(louvre)
	_marquesina(L)

func _rejilla(louvre: Rect2) -> void:
	box(louvre.position.x, louvre.position.y, -0.12, louvre.size.x, louvre.size.y, 0.02, 0x3a3a3a)
	var n := maxi(3, int(louvre.size.y / 0.095))
	for k in range(n):
		var ly := louvre.position.y + (k + 0.5) * louvre.size.y / n
		bar(Vector3(louvre.position.x + 0.03, ly, -0.05), Vector3(louvre.end.x - 0.03, ly, -0.05), 0.08, 0.012, 0xe4dccc, -0.6)

func _marquesina(L: float) -> void:
	# the canopy along it: a tiled edge, its ceiling of wooden slats, little lamps; the shops' boards on its edge
	var out: float = CANOPY[2]
	box(0.0, CANOPY[0], 0.0, L, CANOPY[1] - CANOPY[0], out, "azulejo")
	box(0.03, CANOPY[0] - 0.02, 0.03, L - 0.06, 0.015, out - 0.06, MADERA_C)
	var x := 0.12
	while x < L - 0.1:
		box(x, CANOPY[0] - 0.032, 0.05, 0.03, 0.01, out - 0.1, 0x6a4424)
		x += 0.16
	x = 1.2
	while x < L - 0.5:
		drum(Vector3(x, CANOPY[0] - 0.045, out * 0.55), 0.06, 0.06, 0.012, "in:fff4dc", 8)
		x += 2.4
	var fy: float = CANOPY[0] + 0.02
	_rotulo(0.3, 8.0, fy, out, "ÓPTICA CALIA", AZUL, 0xffffff)
	_rotulo(8.4, 14.8, fy, out, "EL ROBLE", 0x23402a, 0xf0ead8)
	_rotulo(15.2, 19.6, fy, out, "LAS AGUJAS · RELOJERÍA", 0x1a1a1c, 0xd8b860)
	home()

## a hole in the ground floor of the front being built: from `x0`, `w` wide, `h` high over the ground before it, but no
## higher than `cap` over the level
func _hueco(x0: float, w: float, h: float, cap: float) -> Rect2:
	var g := _gx(x0 + w / 2.0) - 0.02
	return Rect2(x0, g, w, maxf(1.6, minf(h, cap - g)))

# ---------------- the shops' fronts ----------------
## a shop's window (or door, when `door_w` > 0: the door at the hole's east end, framed in `door_hex`): dark aluminium,
## glass you see through, the lit inside behind it (in the shop's open look), a grey shutter (in its shut look)
func _escaparate(shop: String, r: Rect2, door_w: float, door_hex: int, d0 := Vector2.ZERO, d1 := Vector2.ZERO, deep := 1.1) -> void:
	var a := r.position
	var b := r.end
	var z := -0.14
	# the room behind the glass, on the map: from the hole's sides in (square to the wall, or along `d0`/`d1`), `deep`
	var p0 := _en(a.x + 0.01, -0.33)
	var p1 := _en(b.x - 0.01, -0.33)
	var inward := _en(0.0, -1.0) - _en(0.0, 0.0)
	var q0: Vector2 = p0 + (inward if d0 == Vector2.ZERO else d0) * (deep / maxf(0.2, (inward if d0 == Vector2.ZERO else d0).dot(inward)))
	var q1: Vector2 = p1 + (inward if d1 == Vector2.ZERO else d1) * (deep / maxf(0.2, (inward if d1 == Vector2.ZERO else d1).dot(inward)))
	# the frame and the glass, always there
	for e in [[a.x, a.y, 0.06, r.size.y], [b.x - 0.06, a.y, 0.06, r.size.y], [a.x, b.y - 0.07, r.size.x, 0.07], [a.x, a.y, r.size.x, 0.12]]:
		box(e[0], e[1], z - 0.03, e[2], e[3], 0.06, ALU)
	box(a.x + 0.06, a.y + 0.12, z, r.size.x - 0.12, r.size.y - 0.19, 0.006, "cristal")
	if door_w > 0.0:
		var dx := b.x - door_w - 0.005        # (5 mm in from the frame's sides)
		for e in [[dx, a.y + 0.005, 0.07, r.size.y - 0.01], [dx, a.y + 0.005, door_w, 0.07], [dx + door_w - 0.07, a.y + 0.005, 0.07, r.size.y - 0.01], [dx, b.y - 0.105, door_w, 0.1]]:
			box(e[0], e[1], z + 0.006, e[2], e[3], 0.03, door_hex)
		box(dx + 0.1, a.y + 1.0, z + 0.036, 0.03, 0.3, 0.03, 0xc8c8c8)            # its handle
		doors += 1
	# open: the inside lit
	var lit := func() -> void:
		_sala(p0, p1, q1, q0, a.y + 0.02, b.y - 0.01, "in:%s" % ("e6e0d6" if shop != "reloj" else "d8d0c2"))
		_xf = _xf_of(r)
		if deep < 1.0:          # (the chamfer's room is shallow: only a poster in it)
			box(a.x + r.size.x / 2.0 - 0.3, a.y + 0.9, -0.36, 0.6, 0.85, 0.02, "in:6a9ac8")
			_xf = Transform3D.IDENTITY
			return
		match shop:
			"optica":
				for h: float in [0.95, 1.35, 1.75]:
					box(a.x + 0.25, a.y + h, -0.75, r.size.x - 0.5, 0.025, 0.25, "in:e8e8e8")
					var gx := a.x + 0.35
					while gx < b.x - 0.4:
						box(gx, a.y + h + 0.03, -0.62, 0.06, 0.04, 0.01, 0x202020)
						box(gx + 0.08, a.y + h + 0.03, -0.62, 0.06, 0.04, 0.01, 0x202020)
						gx += 0.28
				box(a.x + 0.3, a.y + 0.9, -0.3, 0.6, 0.85, 0.02, "in:6a9ac8")              # a poster
			"moda":
				box(a.x + 0.3, a.y + 1.65, -0.9, r.size.x - 0.6, 0.03, 0.03, 0x8a8a8a)        # the rail
				var cx := a.x + 0.4
				var cols := [0x2a3a5a, 0xb03a2a, 0xd8c8a8, 0x3a5a3a, 0x1a1a1a, 0x8a6a4a]
				var i := 0
				while cx < b.x - 0.45:
					box(cx, a.y + 0.85, -0.92, 0.32, 0.78, 0.08, cols[i % cols.size()])
					cx += 0.42
					i += 1
				if door_w <= 0.0:
					quad(Vector3(a.x + 0.06, b.y - 0.95, z + 0.008), Vector3(b.x - 0.06, b.y - 0.95, z + 0.008), Vector3(b.x - 0.06, b.y - 0.07, z + 0.008), Vector3(a.x + 0.06, b.y - 0.07, z + 0.008), "hojas", Vector3(0, 0, 1), [Vector2(0, 1), Vector2(r.size.x / 0.9, 1), Vector2(r.size.x / 0.9, 0), Vector2(0, 0)])
			"reloj":
				box(a.x + 0.3, a.y + 0.3, -0.7, r.size.x - 0.6, 0.85, 0.4, 0x2a2a2c)           # the counter
				box(a.x + 0.32, a.y + 1.16, -0.68, r.size.x - 0.64, 0.01, 0.36, "in:d8e4ea")
				quad(Vector3(a.x + 0.06, b.y - 0.85, z + 0.008), Vector3(b.x - 0.06, b.y - 0.85, z + 0.008), Vector3(b.x - 0.06, b.y - 0.07, z + 0.008), Vector3(a.x + 0.06, b.y - 0.07, z + 0.008), "ruedas", Vector3(0, 0, 1), [Vector2(0, 1), Vector2(r.size.x / 0.8, 1), Vector2(r.size.x / 0.8, 0), Vector2(0, 0)])
		_xf = Transform3D.IDENTITY
	(shops[shop]["lit"] as Array).append(lit)
	# shut: a grey shutter down in front of the glass
	var down := func() -> void:
		_xf = _xf_of(r)
		box(a.x + 0.02, a.y + 0.01, -0.06, r.size.x - 0.04, r.size.y - 0.02, 0.025, 0x8e9294)
		var y := a.y + 0.12
		while y < b.y - 0.05:
			box(a.x + 0.02, y, -0.034, r.size.x - 0.04, 0.012, 0.004, 0x6e7274)
			y += 0.1
		_xf = Transform3D.IDENTITY
	(shops[shop]["down"] as Array).append(down)
	_frames[r] = _xf

## a shop's lit room on the map: `p0`, `p1` at the glass, `q1`, `q0` at the back; its walls, ceiling and floor
func _sala(p0: Vector2, p1: Vector2, q1: Vector2, q0: Vector2, y0: float, y1: float, key) -> void:
	home()
	var ring := [p0, p1, q1, q0]
	for i in range(1, 4):
		var u: Vector2 = ring[i]
		var v: Vector2 = ring[(i + 1) % 4]
		var mid := (u + v) / 2.0
		var c := (p0 + p1 + q0 + q1) / 4.0
		var dn := (c - mid).normalized()
		quad(Vector3(u.x, y0, u.y), Vector3(v.x, y0, v.y), Vector3(v.x, y1, v.y), Vector3(u.x, y1, u.y), key, Vector3(dn.x, 0.0, dn.y))
	var pts := PackedVector2Array([p0, p1, q1, q0])
	var idx := Geometry2D.triangulate_polygon(pts)
	for t in range(0, idx.size(), 3):
		var A := pts[idx[t]]
		var B := pts[idx[t + 1]]
		var C := pts[idx[t + 2]]
		tri(Vector3(A.x, y1, A.y), Vector3(B.x, y1, B.y), Vector3(C.x, y1, C.y), 0xd8d4cc, Vector3.DOWN)
		tri(Vector3(A.x, y0, A.y), Vector3(B.x, y0, B.y), Vector3(C.x, y0, C.y), 0x8a847a, Vector3.UP)

var _frames := {}                         # each shop hole -> the frame it was built in (its lit inside and shutter come later)
func _xf_of(r: Rect2) -> Transform3D:
	return _frames.get(r, Transform3D.IDENTITY)

## a shop's board: `back` with `ink` letters, from `x0` to `x1` along the front, its foot at `y0`, `lift` out from the wall
## (on the Cervantes they stand on the canopy's edge)
func _rotulo(x0: float, x1: float, y0: float, lift: float, words: String, back: int, ink: int) -> void:
	var h := 0.42
	box(x0, y0, 0.02 + lift, x1 - x0, h, 0.05, back)
	_text(words, Vector3((x0 + x1) / 2.0, y0 + h / 2.0, 0.075 + lift), 72, ink, minf(0.0042, (x1 - x0) * 0.8 / (words.length() * 72 * 0.62)))
	boards += 1

## a wooden garage door of planks, a strip of grille at its head
func _cochera(r: Rect2) -> void:
	var z := -0.2
	box(r.position.x, r.position.y, z - 0.03, r.size.x, r.size.y, 0.02, 0x2a1a10)
	box(r.position.x + 0.02, r.position.y + 0.01, z, r.size.x - 0.04, r.size.y - 0.5, 0.05, MADERA)
	var x := r.position.x + 0.15
	while x < r.end.x - 0.1:
		box(x, r.position.y + 0.05, z + 0.05, 0.012, r.size.y - 0.6, 0.006, 0x3a2414)
		x += 0.15
	grille(Rect2(r.position.x + 0.09, r.end.y - 0.45, r.size.x - 0.18, 0.4), -0.15, IRON)
	_marco(r, 0.12, 0.04, STONE)
	box(r.position.x - 0.05, r.position.y - 0.3, -0.24, r.size.x + 0.1, 0.31, 0.3, 0x9a9a96)
	doors += 1

## the flats' doorway: a wooden door of two leaves with a little grille, in a stone frame, a step
func _portal(r: Rect2) -> void:
	var z := -DEEP + 0.06
	box(r.position.x, r.position.y, z - 0.03, r.size.x, r.size.y, 0.02, 0x2a1a10)
	var mid := r.position.x + r.size.x / 2.0
	for leaf in [[r.position.x + 0.02, mid - 0.01], [mid + 0.01, r.end.x - 0.02]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, r.position.y + 0.01, z, x1 - x0, r.size.y - 0.03, 0.05, MADERA_C)
		box(x0 + 0.08, r.position.y + 0.15, z + 0.05, x1 - x0 - 0.16, 0.9, 0.02, MADERA)
	grille(Rect2(r.position.x + 0.3, r.position.y + 1.55, r.size.x - 0.6, 0.55), z + 0.12, IRON)
	box(mid + 0.08, r.position.y + 1.0, z + 0.07, 0.04, 0.12, 0.03, 0xb89a50)
	_marco(r, 0.15, 0.045, STONE)
	box(r.position.x - 0.05, r.position.y - 0.3, -DEEP - 0.04, r.size.x + 0.1, 0.31, DEEP + 0.07, 0x9a9a96)
	doors += 1

# ---------------- the balconies ----------------
## the three bays of balconies, floor over floor: slabs that follow the walls (their edges tiled, their tops of grey
## tiles, wooden ceilings), wooden balusters and handrails; striped awnings over the first floor's at the corner and
## at the west end
func _balcones() -> void:
	home()
	var dti := (SE - SW).normalized()
	var dcv := (NE - CE).normalized()
	var lines := [
		[SW + dti * float(TI_WEST[0]), SW + dti * float(TI_WEST[1])],
		[SE - dti * TI_CORNER, SE, CE, CE + dcv * CV_CORNER],
		[NE - dcv * CV_NORTH, NE - dcv * 0.15],
	]
	for k in range(lines.size()):
		var wall: Array = lines[k]
		var outer := _offset(wall, BAL_OUT)
		# the rail: 6 cm in from the slab's edge, round its front and back to the wall at both ends
		var d0: Vector2 = ((wall[1] as Vector2) - (wall[0] as Vector2)).normalized()
		var d1: Vector2 = ((wall[wall.size() - 1] as Vector2) - (wall[wall.size() - 2] as Vector2)).normalized()
		var rail: Array = _offset(wall, BAL_OUT - 0.06)
		rail[0] = (rail[0] as Vector2) + d0 * 0.06
		rail[rail.size() - 1] = (rail[rail.size() - 1] as Vector2) - d1 * 0.06
		rail.push_front((wall[0] as Vector2) + d0 * 0.06 + Vector2(-d0.y, d0.x) * 0.03)
		rail.append((wall[wall.size() - 1] as Vector2) - d1 * 0.06 + Vector2(-d1.y, d1.x) * 0.03)
		for f in range(FLOORS):
			var y: float = _floors_y[f]
			_losa(wall, outer, y - 0.22, y + 0.03)
			_baranda(rail, y + 0.03)
			balconies += 1
			if f == 0 and k < 2:
				_toldo(wall, y + STEP - 0.35, y + STEP - 0.95)

## the outline `d` out from a line of wall points (mitred at its corners); the street is on the left going along (as
## face() has it: out = (-d.y, d.x))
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

## a balcony's slab between the wall line and its outline: grey top, wooden ceiling, tiled edges
func _losa(wall: Array, outer: Array, y0: float, y1: float) -> void:
	var poly := PackedVector2Array()
	for p: Vector2 in wall:
		poly.append(p)
	for i in range(outer.size() - 1, -1, -1):
		poly.append(outer[i])
	flat(poly, y1, 0xa8a49c)
	var idx := Geometry2D.triangulate_polygon(poly)
	for t in range(0, idx.size(), 3):
		var a := poly[idx[t]]
		var b := poly[idx[t + 1]]
		var c := poly[idx[t + 2]]
		tri(Vector3(a.x, y0 + 0.002, a.y), Vector3(c.x, y0 + 0.002, c.y), Vector3(b.x, y0 + 0.002, b.y), MADERA_C, Vector3.DOWN)
	# its edges: along the outline and the two ends
	var edge: Array = [wall[0]]
	edge.append_array(outer)
	edge.append(wall[wall.size() - 1])
	for i in range(edge.size() - 1):
		var p: Vector2 = edge[i]
		var q: Vector2 = edge[i + 1]
		var s := (q - p).normalized()
		var n := Vector3(-s.y, 0.0, s.x)
		if i == 0 or i == edge.size() - 2:
			var mid := (p + q) / 2.0
			var c2 := Vector2.ZERO
			for v in poly:
				c2 += v / poly.size()
			if Vector2(n.x, n.z).dot(mid - c2) < 0.0:
				n = -n
		quad(Vector3(p.x, y0, p.y), Vector3(q.x, y0, q.y), Vector3(q.x, y1, q.y), Vector3(p.x, y1, p.y), "azulejo", n)

## the wooden rail along a balcony's outline: balusters with a thicker middle, a handrail, a foot rail
func _baranda(outer: Array, y: float) -> void:
	var top := 0.95
	for i in range(outer.size() - 1):
		var p: Vector2 = outer[i]
		var q: Vector2 = outer[i + 1]
		var a := p
		var b := q
		var k3 := 0.004 * (i % 2)        # (one rail a hair over the next where they meet)
		bar(Vector3(a.x, y + top + k3, a.y), Vector3(b.x, y + top + k3, b.y), 0.1, 0.06, MADERA_C)
		bar(Vector3(a.x, y + 0.06 + k3, a.y), Vector3(b.x, y + 0.06 + k3, b.y), 0.07, 0.05, MADERA_C)
		var ln := a.distance_to(b)
		var n := maxi(1, int(ln / 0.15))
		for k in range(1, n):
			var c := a.lerp(b, float(k) / n)
			bar(Vector3(c.x, y + 0.09, c.y), Vector3(c.x, y + top - 0.03, c.y), 0.035, 0.035, MADERA_C)
			bar(Vector3(c.x, y + 0.35, c.y), Vector3(c.x, y + 0.65, c.y), 0.06, 0.06, MADERA_C)
			balusters += 1
	for p: Vector2 in outer:
		bar(Vector3(p.x, y + 0.03, p.y), Vector3(p.x, y + top + 0.06, p.y), 0.08, 0.08, MADERA_C)

## a striped awning over a balcony, from the wall at `y_wall` down and out to its outline at `y_out`, with its flap
func _toldo(wall: Array, y_wall: float, y_out: float) -> void:
	var outer := _offset(wall, BAL_OUT + 0.1)
	var u := 0.0
	for i in range(wall.size() - 1):
		var p: Vector2 = wall[i]
		var q: Vector2 = wall[i + 1]
		var po: Vector2 = outer[i]
		var qo: Vector2 = outer[i + 1]
		var s := (q - p).normalized()
		var lo := po.distance_to(qo)
		var n := Vector3(-s.y, 1.6, s.x).normalized()
		var uv := [Vector2(u / 0.5, 0), Vector2((u + lo) / 0.5, 0), Vector2((u + lo) / 0.5, 1), Vector2(u / 0.5, 1)]
		quad(Vector3(p.x, y_wall, p.y), Vector3(q.x, y_wall, q.y), Vector3(qo.x, y_out, qo.y), Vector3(po.x, y_out, po.y), "toldo", n, [uv[0], uv[1], uv[2], uv[3]])
		quad(Vector3(po.x, y_out, po.y), Vector3(qo.x, y_out, qo.y), Vector3(qo.x, y_out - 0.22, qo.y), Vector3(po.x, y_out - 0.22, po.y), "toldo", Vector3(-s.y, 0.0, s.x), [uv[0], uv[1], uv[2], uv[3]])
		u += lo

# ---------------- the eave and the roof ----------------
## a deep eave of brown tiles round the three fronts, its ceiling of wood; the flat roof behind
func _alero() -> void:
	for e in [[SW, SE, 0.0, 0.25, 0.0], [SE, CE, 0.25, 0.25, 0.012], [CE, NE, 0.25, 0.0, 0.0]]:
		var L := face(e[0], e[1])
		var x0: float = -float(e[2])
		var x1: float = L + float(e[3])
		var k: float = e[4]               # (the chamfer's stands a little lower and higher: its ends sink into the others)
		box(x0, ROOF - 0.02 - k, 0.0, x1 - x0, 0.36 + 2.0 * k, 0.62 + k, "azulejo")
		box(x0 + 0.03, ROOF - 0.045 - k, 0.03, x1 - x0 - 0.06, 0.02, 0.56, MADERA_C)
	home()
	flat(PackedVector2Array(_lid), ROOF + 0.2, 0x8f8d88)

# ---------------- the shops' hours ----------------
## is that shop open then (weekday 0 = Monday)? Always in Modo Golismeo.
func open_at(shop: String, day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	for h in shops[shop]["hours"]:
		if day >= int(h[0]) and day <= int(h[1]) and hour >= float(h[2]) and hour < float(h[3]):
			return true
	return false

func set_open(shop: String, on: bool) -> void:
	shops[shop]["is_open"] = on
	if shop == "optica" and dentro != null:
		dentro.open = on
	(shops[shop]["open"] as Node3D).visible = on
	(shops[shop]["shut"] as Node3D).visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game == null or not ("clock" in game) or not ("weekday" in game):
		return
	for s in shops:
		var o := open_at(s, int(game.weekday), float(game.clock))
		if o != bool(shops[s]["is_open"]):
			set_open(s, o)

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)
