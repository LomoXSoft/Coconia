extends "res://scripts/obra.gd"
## House 16 of the Calle del Teniente Infante, south side, between the Noche and the social club's gateway (house tin_16
## of the map; the user, 5 December 2026, on the generic house: «Hacerla a mano, le faltan muchos detalles»). A long old
## house of 1950, cream with every moulding in ochre, 28.6 m:
##   - the gateway (the east end, by the Noche, lower): a round arch closed by a brown wooden gate of two leaves with a
##     wicket in one, two stone guard-posts at its feet, a little window over it behind a wooden lattice, a plain eave
##     of tiles;
##   - the house: symmetrical about its door. Below, the door of two panelled leaves in a frame of grey stone and four
##     tall windows behind wrought-iron grilles, in ochre frames over an ochre plinth; an ochre band right along at the
##     first floor; above, five balconies on grey slabs with wrought-iron rails, the four side windows crowned with
##     curved ochre pediments with a rose in them, the middle one with a straight cap; ochre pilasters at both ends; an
##     ochre cornice and over it a cream parapet that rises in a soft wave over the door. A lamp hangs on the wall.
## Three clipped trees stand in the pavement before it, as in the street.
##
## Sources: Street View, November 2024 («16 C. Teniente Infante», four places along the street): the bays' places from
## the angles they were seen at (the house is symmetrical about the door, bays 4.3 m apart), the heights from the
## angles at the car's camera (the band at the first floor at 3.2 m, the cornice at 6.8 m, the parapet's wave 0.55 m
## over it), the gateway against its arch. Left out: the estate agent's board and the plaques by the door.
##
## Frame: the town's own (x east, z south), lifted to the level of the front's ground: points of the map are points here.
## Along the front (face(PA, PB)) x runs from the east end westwards and +z comes out to the street.

const HOUSE := "tin_16"
const PA := Vector2(-18.34, 100.14)       # the front's east end (by the Noche)...
const PB := Vector2(-46.68, 104.27)       # ...and its west end (by the casino's gateway)
const GATE := [0.0, 4.7]                  # the gateway, from the east end
const ARCH := [1.05, 3.35]                # its arch's width...
const SPRING := 2.15                      # ...where the round starts
const WIN_G := Rect2(1.73, 3.95, 0.95, 1.25)
const EAVE_G := 6.15                      # the gateway's eave
const PLINTH := 0.8                       # the ochre plinth's top
const BAND := [3.2, 3.5]                  # the ochre band at the first floor
const UP := 3.62                          # the balconies' floor (the slabs' top)
const WIN_TOP := 5.75                     # the upper windows' heads
const CORN := 6.8                         # the cornice's foot...
const WALL_TOP := 7.2                     # ...its top, the parapet's foot
const PARAPET := 7.85                     # the parapet's top (under its coping)
const WAVE := 0.55                        # how high the parapet rises over the door...
const WAVE_HALF := 3.0                    # ...over how far each side of the middle
const BAY := 4.3                          # from one bay to the next
const PIL := 0.45                         # the ochre pilasters' width
const TREES := [6.4, 15.3, 22.6]          # the trees in the pavement, from the east end

const OCRE := 0xc8a070
const MADERA := 0x4a2e1e                  # the doors' and windows' dark varnished wood
const MADERA_C := 0x6a4228                # the gate's lighter planks
const HIERRO := 0x18181a
const LOSA := 0x9a9a96                    # the balconies' grey slabs
const GRANITO := 0x8e9090                 # the door's grey stone
const TEJA := 0xa8623f
const GLASS := 0x1f2a33

var openings := 0
var balconies := 0
var pediments := 0
var trees := 0
var fits := false
var feet: Array = []                      # the door's and the gate's sills over the ground there (the self-test)
var door_x := 0.0                            # the door's middle, along the front
var wave_top := 0.0                       # the parapet's top over the door (the self-test)
var tree_spots: Array = []                # where the trees stand, on the map
var lamp_lit := false
var _lit: Node3D                          # the lamp's bulb, glowing at night
var _lid: Array = []

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	var name_of: String = String(key) if key is String else ""
	match name_of:
		"crema":            # the cream render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.95, 0.91, 0.8)), 0.12)
		"ocre":             # the ochre of every moulding
			m = Tex.mat("painted_plaster_wall", Color(0.84, 0.68, 0.45))
		"zocalo":           # the plinth, a duller ochre
			m = Tex.mat("painted_plaster_wall", Color(0.78, 0.69, 0.53))
		"granito":          # the door's grey stone
			var pk: String = Tex.pick("slab")
			m = Tex.mat(pk, Color(0.62, 0.63, 0.63)) if pk != "" else null
			if m == null:
				return super(GRANITO)
		"medianera":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.91, 0.86)), 0.08)
		"hoja":             # the clipped trees' dark glossy leaves
			m = W._tmat(0x3c6a30, "leaf", 1.2)
		"luz":              # the lamp's bulb at night
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(1.0, 0.86, 0.6)
			lm.emission_enabled = true
			lm.emission = Color(1.0, 0.8, 0.5)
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
		if (_lid[i] as Vector2).distance_to(PA) < 0.3:
			ia = i
		if (_lid[i] as Vector2).distance_to(PB) < 0.3:
			ib = i
	fits = ia >= 0 and ib >= 0 and ia == (ib + 1) % _lid.size() and _lid.size() == 4
	if not fits:
		push_warning("tinf_dieciseis.gd: the map's ring of %s is not the expected one" % HOUSE)
		return
	var lows := 99.0
	var highs := -99.0
	for t in range(9):
		var hh := MapData.height(PA.lerp(PB, t / 8.0))
		lows = minf(lows, hh)
		highs = maxf(highs, hh)
	level = (lows + highs) / 2.0 + 0.02
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	# the walls round the back: the west side and the back as high as the parapet, the gateway's side (by the Noche) lower
	var ic := (ia + 1) % _lid.size()                 # the east side runs from PA back
	var others: Array = []
	for i in range(_lid.size()):
		if i != ic:
			others.append(i)
	ring_walls(_lid, -1.5, PARAPET + 0.1, "medianera", [ib, ic])
	ring_walls(_lid, -1.5, EAVE_G + 0.9, "medianera", others)
	var L := face(PA, PB)
	door_x = (float(GATE[1]) + L) / 2.0
	_portalon()
	_casa_bajo(L)
	_casa_alto(L)
	_remate(L)
	_farol(Vector3(door_x + 2.05, 5.7, 0.0))
	home()
	_tejado(L)
	_arboles()
	_commit()
	_lit = Node3D.new()
	_lit.name = "Farol encendido"
	add_child(_lit)
	face(PA, PB)
	ball(Vector3(door_x + 2.05, 5.42, 0.62), 0.075, "luz", 1.0, 8, 5)
	home()
	_commit_to(_lit)
	set_lit(false)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(_lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, PARAPET)

## the ground at a point of the map, over the level
func _g(p: Vector2) -> float:
	return MapData.height(p) - level

## the ground before the front, x along it (0.4 m out)
func _gx(x: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, 0.4)
	return _g(Vector2(p.x, p.z))

## a point of the front's frame, on the map
func _en(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return Vector2(p.x, p.z)

## an ochre frame round a hole, `w` wide on its sides and top (and `foot` under it, if any), standing `out` proud
func _marco(r: Rect2, w: float, foot: float, out: float, key = "ocre") -> void:
	box(r.position.x - w, r.position.y - foot, 0.0, w, r.size.y + foot + w, out, key)
	box(r.end.x, r.position.y - foot, 0.0, w, r.size.y + foot + w, out, key)
	box(r.position.x, r.end.y, 0.0, r.size.x, w, out, key)
	if foot > 0.0:
		box(r.position.x, r.position.y - foot, 0.0, r.size.x, foot, out, key)

## a little ring of iron on the plane z (the scrolls of the grilles and the rails), `r` its radius
func _anillo(c: Vector3, r: float, z: float) -> void:
	var n := 8
	for k in range(n):
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		bar(Vector3(c.x + cos(a0) * r, c.y + sin(a0) * r, z), Vector3(c.x + cos(a1) * r, c.y + sin(a1) * r, z), 0.012, 0.012, HIERRO)

# ---------------- the gateway ----------------
## the arch with its brown gate and the guard-posts, the little latticed window over it, the plain eave
func _portalon() -> void:
	var cx: float = (ARCH[0] + ARCH[1]) / 2.0
	var r: float = (ARCH[1] - ARCH[0]) / 2.0
	var g := _gx(cx)
	var top := g + SPRING + r
	var hole := Rect2(ARCH[0], g - 0.02, ARCH[1] - ARCH[0], top - g + 0.02)
	masonry(GATE[0], GATE[1], -1.5, EAVE_G, [hole, WIN_G], [], "crema", "crema")
	var n := 12
	for k in range(n):
		var a0 := PI * k / n
		var a1 := PI * (k + 1) / n
		var p0 := Vector3(cx + cos(a0) * r, g + SPRING + sin(a0) * r, 0.0)
		var p1 := Vector3(cx + cos(a1) * r, g + SPRING + sin(a1) * r, 0.0)
		var corner := Vector3(ARCH[1] if k < n / 2 else ARCH[0], top, 0.0)
		tri(p0, p1, corner, "crema", Vector3(0, 0, 1))
		quad(p0, p1, p1 + Vector3(0, 0, -DEEP), p0 + Vector3(0, 0, -DEEP), "crema", -Vector3(cos((a0 + a1) / 2.0), sin((a0 + a1) / 2.0), 0.0))
	# the plinth either side of the arch
	box(GATE[0] + 0.03, -1.0, 0.0, ARCH[0] - GATE[0] - 0.03, 1.0 + PLINTH - 0.2, 0.03, "zocalo")
	box(ARCH[1], -1.0, 0.0, GATE[1] - ARCH[1] - 0.02, 1.0 + PLINTH - 0.2, 0.03, "zocalo")
	# the gate: two leaves of brown planks in the round, a wicket in the west one
	var z := -DEEP + 0.06
	box(ARCH[0], g, z - 0.03, ARCH[1] - ARCH[0], top - g, 0.02, MADERA)
	for leaf in [[ARCH[0] + 0.02, cx - 0.01], [cx + 0.01, ARCH[1] - 0.02]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, g + 0.01, z, x1 - x0, SPRING - 0.02, 0.05, MADERA_C)
		var m := 6
		for k in range(1, m):
			box(x0 + (x1 - x0) * k / m - 0.006, g + 0.05, z + 0.05, 0.012, SPRING - 0.1, 0.006, MADERA)
		for y: float in [0.45, 1.75]:                                                     # its iron straps
			box(x0 + 0.04, g + y, z + 0.05, x1 - x0 - 0.08, 0.05, 0.008, HIERRO)
	for k in range(n):
		var a0 := PI * k / n
		var a1 := PI * (k + 1) / n
		var c := Vector3(cx, g + SPRING - 0.01, z + 0.05)
		tri(c, c + Vector3(cos(a0) * (r - 0.02), sin(a0) * (r - 0.02), 0.0), c + Vector3(cos(a1) * (r - 0.02), sin(a1) * (r - 0.02), 0.0), MADERA_C, Vector3(0, 0, 1))
	box(cx - 0.02, g + 0.01, z + 0.05, 0.04, SPRING + r - 0.05, 0.02, MADERA)              # where the leaves meet
	var wk := Rect2(ARCH[1] - 0.92, g + 0.08, 0.72, 1.8)                                   # the wicket's outline
	for e in [[wk.position.x, wk.position.y, 0.025, wk.size.y], [wk.end.x - 0.025, wk.position.y, 0.025, wk.size.y], [wk.position.x, wk.end.y - 0.025, wk.size.x, 0.025]]:
		box(e[0], e[1], z + 0.064, e[2], e[3], 0.006, 0x2a1a10)
	box(wk.position.x + 0.08, g + 1.0, z + 0.07, 0.04, 0.1, 0.03, 0xb8b8b8)                 # its latch
	# the vado plate on the east leaf (no number)
	box(ARCH[0] + 0.3, g + 1.45, z + 0.064, 0.36, 0.24, 0.008, 0xf2f2ee)
	box(ARCH[0] + 0.32, g + 1.6, z + 0.073, 0.32, 0.06, 0.002, 0xc02020)
	_text("VADO", Vector3(ARCH[0] + 0.48, g + 1.53, z + 0.076), 48, 0x1a1a1a, 0.0016)
	box(ARCH[0] - 0.02, g - 0.3, -DEEP - 0.04, ARCH[1] - ARCH[0] + 0.04, 0.31, DEEP + 0.06, LOSA)       # the sill
	feet.append(0.01)
	openings += 1
	# the guard-posts: worn stone cones at the arch's feet, against the wall
	for x: float in [ARCH[0] - 0.14, ARCH[1] + 0.14]:
		var gp := _gx(x)
		drum(Vector3(x, gp - 0.1, 0.16), 0.2, 0.09, 0.62, "granito", 10)
		ball(Vector3(x, gp + 0.52, 0.16), 0.09, "granito", 0.8, 8, 4)
	# the little window: a cream reveal, dark glass, a lattice of brown wood in front
	box(WIN_G.position.x, WIN_G.position.y, -0.24, WIN_G.size.x, WIN_G.size.y, 0.02, 0x232628)
	box(WIN_G.position.x + 0.03, WIN_G.position.y + 0.03, -0.17, WIN_G.size.x - 0.06, WIN_G.size.y - 0.06, 0.004, GLASS)
	box(WIN_G.position.x - 0.1, WIN_G.position.y - 0.08, 0.0, WIN_G.size.x + 0.2, 0.08, 0.08, LOSA)
	var a := WIN_G.position
	var b := WIN_G.end
	for e in [[a.x - 0.05, a.y, 0.05, WIN_G.size.y], [b.x, a.y, 0.05, WIN_G.size.y], [a.x - 0.05, b.y, WIN_G.size.x + 0.1, 0.05], [a.x - 0.05, a.y, WIN_G.size.x + 0.1, 0.05]]:
		box(e[0], e[1], 0.0, e[2], e[3], 0.06, MADERA)
	var nb := 7
	for k in range(1, nb):
		box(a.x + WIN_G.size.x * k / nb - 0.012, a.y + 0.05, 0.015, 0.024, WIN_G.size.y - 0.05, 0.03, MADERA)
	for k in range(1, 4):
		box(a.x, a.y + WIN_G.size.y * k / 4.0 - 0.012, 0.005, WIN_G.size.x, 0.024, 0.03, MADERA)
	openings += 1
	# the eave: a cream moulding, a row of tiles' ends over it
	box(GATE[0] + 0.03, EAVE_G - 0.22, 0.0, GATE[1] - GATE[0] - 0.03, 0.12, 0.1, "crema")
	box(GATE[0] + 0.03, EAVE_G - 0.1, 0.0, GATE[1] - GATE[0] - 0.03, 0.1, 0.2, "ocre")
	var x := GATE[0] + 0.12
	while x < GATE[1] - 0.05:
		bar(Vector3(x, EAVE_G + 0.02, 0.26), Vector3(x, EAVE_G + 0.12, -0.15), 0.13, 0.07, TEJA)
		x += 0.2
	# a downpipe down the gateway's west edge
	drum(Vector3(GATE[1] - 0.12, -0.3, 0.07), 0.045, 0.045, EAVE_G + 0.2, 0x8a8a86, 8)

# ---------------- the house, below ----------------
## the ochre plinth, the door in its grey stone frame, the four grilled windows in their ochre frames
func _casa_bajo(L: float) -> void:
	var x0: float = GATE[1]
	var wins: Array = []
	for k: float in [-2.0, -1.0, 1.0, 2.0]:
		var c := door_x + k * BAY + (0.05 * signf(k) if absf(k) > 1.5 else 0.0)
		wins.append(Rect2(c - 0.6, 0.95, 1.2, 1.8))
	var gd := _gx(door_x)
	var dr := Rect2(door_x - 0.75, gd - 0.02, 1.5, 2.67 - gd + 0.02)
	var holes: Array = wins.duplicate()
	holes.append(dr)
	var up_holes: Array = []
	for k: float in [-2.0, -1.0, 0.0, 1.0, 2.0]:
		var c := door_x + k * BAY + (0.05 * signf(k) if absf(k) > 1.5 else 0.0)
		up_holes.append(Rect2(c - 0.55, UP, 1.1, WIN_TOP - UP))
	masonry(x0, L, -1.5, WALL_TOP, holes + up_holes, [], "crema", "crema")
	# the plinth, in runs between the openings that reach it (the door)
	box(x0 + PIL, -1.0, 0.0, dr.position.x - 0.32 - x0 - PIL, 1.0 + PLINTH, 0.03, "zocalo")
	box(dr.end.x + 0.32, -1.0, 0.0, L - PIL - dr.end.x - 0.32, 1.0 + PLINTH, 0.03, "zocalo")
	# the windows: ochre frames down to the plinth, a grey sill, the dark wood inside, the grilles
	for r: Rect2 in wins:
		_marco(r, 0.16, 0.0, 0.045)
		box(r.position.x - 0.2, r.position.y - 0.08, 0.0, r.size.x + 0.4, 0.08, 0.08, LOSA)
		window(r, MADERA, GLASS, 2)
		_reja(r)
		openings += 1
	# the door: two panelled leaves deep in a frame of grey stone, a stone step
	var z := -DEEP + 0.06
	box(dr.position.x, dr.position.y, z - 0.03, dr.size.x, dr.size.y, 0.02, 0x2a1a10)
	for leaf in [[dr.position.x + 0.02, door_x - 0.01], [door_x + 0.01, dr.end.x - 0.02]]:
		var lx0: float = leaf[0]
		var lx1: float = leaf[1]
		box(lx0, gd + 0.01, z, lx1 - lx0, dr.end.y - gd - 0.03, 0.05, MADERA)
		for p in [[0.18, 0.95], [1.25, 0.6], [1.98, 0.5]]:                               # its raised panels
			box(lx0 + 0.09, gd + float(p[0]), z + 0.05, lx1 - lx0 - 0.18, float(p[1]), 0.025, 0x5a3a24)
	box(door_x - 0.02, gd + 0.01, z + 0.05, 0.04, dr.end.y - gd - 0.04, 0.02, 0x2a1a10)
	box(door_x + 0.1, gd + 1.05, z + 0.075, 0.05, 0.12, 0.03, 0xb89a50)                        # the brass knocker
	box(door_x - 0.15, gd + 1.05, z + 0.075, 0.05, 0.12, 0.03, 0xb89a50)
	box(dr.position.x - 0.36, gd - 0.3, -DEEP - 0.04, dr.size.x + 0.72, 0.32, DEEP + 0.2, "granito")   # the step
	feet.append(0.02)
	# the grey stone frame: jambs, lintel, a cap
	box(dr.position.x - 0.32, gd + 0.02, 0.0, 0.32, dr.end.y - gd + 0.3, 0.07, "granito")
	box(dr.end.x, gd + 0.02, 0.0, 0.32, dr.end.y - gd + 0.3, 0.07, "granito")
	box(dr.position.x, dr.end.y, 0.0, dr.size.x, 0.32, 0.07, "granito")
	box(dr.position.x - 0.4, dr.end.y + 0.32, 0.0, dr.size.x + 0.8, 0.08, 0.11, "granito")
	openings += 1
	# the ochre pilasters at both ends, the band at the first floor and the white line under it
	for px: float in [x0, L - PIL]:
		box(px + 0.02, -1.0, 0.0, PIL - 0.04, CORN + 1.0, 0.05, "ocre")
	box(x0 + PIL, BAND[0], 0.0, L - x0 - 2.0 * PIL, BAND[1] - BAND[0], 0.055, "ocre")
	box(x0 + PIL, BAND[0] - 0.11, 0.0, L - x0 - 2.0 * PIL, 0.05, 0.035, 0xf4f0e6)

## a wrought-iron grille before a window: the cage of the town's grilles, a row of little rings at its head and foot
## and two in the middle (the curls of the real ones)
func _reja(r: Rect2) -> void:
	var out := 0.09
	grille(r, out, HIERRO)
	var n := 6
	for k in range(n):
		var cx := r.position.x + (k + 0.5) * r.size.x / n
		_anillo(Vector3(cx, r.end.y - 0.12, 0.0), 0.07, out)
		_anillo(Vector3(cx, r.position.y + 0.12, 0.0), 0.07, out)
	for k in range(3):
		var cx := r.position.x + (k + 0.5) * r.size.x / 3.0
		_anillo(Vector3(cx, r.position.y + r.size.y * 0.5, 0.0), 0.11, out)

# ---------------- the house, above ----------------
## five balconies on grey slabs with their rails; the windows in ochre frames, the side ones under curved pediments
func _casa_alto(L: float) -> void:
	for k: float in [-2.0, -1.0, 0.0, 1.0, 2.0]:
		var c := door_x + k * BAY + (0.05 * signf(k) if absf(k) > 1.5 else 0.0)
		var r := Rect2(c - 0.55, UP, 1.1, WIN_TOP - UP)
		window(r, MADERA, GLASS, 3)
		_marco(r, 0.18, 0.0, 0.045)
		if k == 0.0:
			# the middle one: a straight cap over its frame
			box(r.position.x - 0.3, WIN_TOP + 0.18, 0.0, r.size.x + 0.6, 0.07, 0.09, "ocre")
			box(r.position.x - 0.36, WIN_TOP + 0.25, 0.0, r.size.x + 0.72, 0.08, 0.13, "ocre")
			_balcon(c, 2.6)
		else:
			_fronton(c, WIN_TOP + 0.18, r.size.x / 2.0 + 0.32)
			_balcon(c, 1.75)
		openings += 1

## a curved pediment over a window: a flat ochre field under a segment of moulding, a rose in its middle and two little
## ones at the frame's corners; `c` its middle, `y` its foot, `half` how far it reaches each side
func _fronton(c: float, y: float, half: float) -> void:
	var rise := 0.38
	var pts := PackedVector2Array()
	var n := 10
	for i in range(n + 1):
		var t := -1.0 + 2.0 * i / n
		pts.append(Vector2(c + t * half, y + 0.08 + rise * cos(t * PI / 2.0)))
	var ring_pts := PackedVector2Array([Vector2(c - half, y)])
	for i in range(n + 1):
		ring_pts.append(pts[i])
	ring_pts.append(Vector2(c + half, y))
	slab(ring_pts, 0.035, 0.035, "ocre")
	for i in range(n):                                                                 # the moulding along the curve
		bar(Vector3(pts[i].x, pts[i].y + 0.03, 0.08), Vector3(pts[i + 1].x, pts[i + 1].y + 0.03, 0.08), 0.08, 0.1, "ocre")
	box(c - half - 0.05, y - 0.02, 0.0, 2.0 * half + 0.1, 0.1, 0.085, "ocre")               # its foot
	_rosa(Vector3(c, y + 0.25, 0.03), 0.1)
	_rosa(Vector3(c - 0.64, y - 0.09, 0.04), 0.055)
	_rosa(Vector3(c + 0.64, y - 0.09, 0.04), 0.055)
	pediments += 1

## a rose of plaster on the wall: a flat round boss facing out, `r` its radius, its face at z
func _rosa(at: Vector3, r: float) -> void:
	var pts := PackedVector2Array()
	for i in range(12):
		pts.append(Vector2(at.x + r * cos(TAU * i / 12.0), at.y + r * sin(TAU * i / 12.0)))
	slab(pts, at.z + 0.025, 0.025, "crema")
	var inner := PackedVector2Array()
	for i in range(8):
		inner.append(Vector2(at.x + r * 0.45 * cos(TAU * i / 8.0), at.y + r * 0.45 * sin(TAU * i / 8.0)))
	slab(inner, at.z + 0.04, 0.015, "ocre")

## a balcony: its grey slab on a moulding, the wrought-iron rail with a row of rings at its foot; `c` its middle
func _balcon(c: float, w: float) -> void:
	var b0 := c - w / 2.0
	var b1 := c + w / 2.0
	var out := 0.5
	box(b0, UP - 0.15, 0.01, w, 0.15, out - 0.01, LOSA)                              # (a hair off the wall: its back would
	box(b0 + 0.06, UP - 0.21, 0.01, w - 0.12, 0.06, out - 0.08, LOSA)                  # lie on the band's)
	var zf := out - 0.05
	var top := 1.0
	box(b0 + 0.02, UP + top - 0.035, zf - 0.025, w - 0.04, 0.035, 0.05, HIERRO)
	box(b0 + 0.02, UP + 0.06, zf - 0.015, w - 0.04, 0.025, 0.03, HIERRO)
	box(b0 + 0.02, UP + 0.3, zf - 0.012, w - 0.04, 0.02, 0.024, HIERRO)
	var n := int((w - 0.04) / 0.11)
	for i in range(n + 1):
		var x := b0 + 0.02 + (w - 0.04) * i / n
		box(x - 0.007, UP + 0.06, zf - 0.007, 0.014, top - 0.09, 0.014, HIERRO)
	for i in range(n):
		var x := b0 + 0.02 + (w - 0.04) * (i + 0.5) / n
		_anillo(Vector3(x, UP + 0.18, 0.0), 0.045, zf)
	for x: float in [b0 + 0.02, b1 - 0.02]:
		box(x - 0.015, UP + top - 0.035, 0.0, 0.03, 0.035, zf, HIERRO)
	balconies += 1

# ---------------- the cornice and the parapet ----------------
## the ochre cornice stepping out, the cream parapet over it with its ochre coping, rising in a wave over the door
func _remate(L: float) -> void:
	var x0: float = GATE[1]
	var steps := [[CORN, 0.12, 0.06], [CORN + 0.12, 0.13, 0.12], [CORN + 0.25, WALL_TOP - CORN - 0.25, 0.18]]
	for s in steps:
		var o: float = s[2]
		box(x0, s[0], 0.0, L - x0, s[1], o, "ocre")
	# the parapet: a cream wall a span thick, either side of the wave
	box(x0, WALL_TOP, -0.25, door_x - WAVE_HALF - x0, PARAPET - WALL_TOP, 0.25, "crema")
	box(door_x + WAVE_HALF, WALL_TOP, -0.25, L - door_x - WAVE_HALF, PARAPET - WALL_TOP, 0.25, "crema")
	# the wave: a raised piece over the middle, its outline a soft bell
	var n := 16
	var pts := PackedVector2Array()
	for i in range(n + 1):
		var t := -1.0 + 2.0 * i / n
		pts.append(Vector2(door_x + t * WAVE_HALF, PARAPET + WAVE * (0.5 + 0.5 * cos(t * PI))))
	var outline := PackedVector2Array([Vector2(door_x - WAVE_HALF, WALL_TOP)])
	for i in range(n + 1):
		outline.append(pts[i])
	outline.append(Vector2(door_x + WAVE_HALF, WALL_TOP))
	slab(outline, 0.0, 0.25, "crema")
	wave_top = PARAPET + WAVE
	# the coping: straight out to the wave on both sides, then along its curve
	box(x0 - 0.02, PARAPET, -0.27, door_x - WAVE_HALF - x0 + 0.02, 0.1, 0.33, "ocre")
	box(door_x + WAVE_HALF, PARAPET, -0.27, L - door_x - WAVE_HALF + 0.02, 0.1, 0.33, "ocre")
	for i in range(n):
		var p0 := pts[i]
		var p1 := pts[i + 1]
		var mz := -0.105
		bar(Vector3(p0.x, p0.y + 0.05, mz), Vector3(p1.x, p1.y + 0.05, mz), 0.33, 0.1, "ocre")

## the street lamp on its bracket, `at` where the bracket meets the wall
func _farol(at: Vector3) -> void:
	box(at.x - 0.06, at.y - 0.15, 0.0, 0.12, 0.3, 0.03, HIERRO)
	bar(Vector3(at.x, at.y, 0.03), Vector3(at.x, at.y + 0.05, 0.62), 0.035, 0.035, HIERRO)
	bar(Vector3(at.x, at.y - 0.12, 0.03), Vector3(at.x, at.y + 0.02, 0.4), 0.025, 0.025, HIERRO)
	box(at.x - 0.13, at.y - 0.2, 0.5, 0.26, 0.06, 0.24, 0x2a2c2e)                     # the lamp's head
	box(at.x - 0.11, at.y - 0.24, 0.52, 0.22, 0.04, 0.2, 0xd8d8d4)

# ---------------- the roof ----------------
## flat behind the parapet; the gateway's tiles from its eave back and up
func _tejado(L: float) -> void:
	home()
	var d := (PB - PA).normalized()
	var o := Vector2(-d.y, d.x)                 # outwards (the street)
	var f := PA + d * float(GATE[1])
	var back: Vector2 = PA - o * 6.0
	for i in range(_lid.size()):
		if (_lid[i] as Vector2).distance_to(PA) < 0.3:
			back = _lid[(i + 1) % _lid.size()]
	var deep := (back - PA).length()
	var ga := PA + o * 0.26
	var gb := f + o * 0.26
	var yg := EAVE_G + 0.85
	roof([Vector3(ga.x, EAVE_G, ga.y), Vector3(gb.x, EAVE_G, gb.y), Vector3((f - o * deep).x, yg, (f - o * deep).y), Vector3(back.x, yg, back.y)])
	# the house's own east side over the gateway's tiles, up to the parapet
	face(PA, PB)
	var nx := Vector3(-1, 0, 0)
	var sx: float = GATE[1] - 0.01
	quad(Vector3(sx, EAVE_G - 0.05, 0.0), Vector3(sx, EAVE_G - 0.05, -deep), Vector3(sx, PARAPET + 0.1, -deep), Vector3(sx, PARAPET + 0.1, 0.0), "medianera", nx)
	home()
	var strip := PackedVector2Array([PA + o * 2.0 - d * 2.0, f + o * 2.0, f - o * 12.0, PA - o * 12.0 - d * 2.0])
	for left: PackedVector2Array in Geometry2D.clip_polygons(PackedVector2Array(_lid), strip):
		flat(left, WALL_TOP - 0.05, 0x8f8d88)

# ---------------- the trees in the pavement ----------------
## three clipped trees before the house: a square pit in the pavement, a grey trunk, a round crown of clumps
func _arboles() -> void:
	face(PA, PB)
	for tx: float in TREES:
		var p := _en(tx, 0.1)
		var e: float = MapData.road_edge_dist(p)
		if MapData.road_hit != null:
			e += MapData.road_hit.hw - MapData.fitted_hw(MapData.road_hit)
		var tz := clampf(e + 0.1 - 0.45, 0.75, 1.6)
		var at := _en(tx, tz)
		tree_spots.append(at)
		var top := MapData.foot(at) - level
		var gy := _g(at)
		box(tx - 0.42, top - 0.02, tz - 0.42, 0.84, 0.03, 0.84, 0x4a3a2c)                   # the pit's earth
		for e2 in [[tx - 0.46, tz - 0.46, 0.92, 0.04], [tx - 0.46, tz + 0.42, 0.92, 0.04], [tx - 0.46, tz - 0.42, 0.04, 0.84], [tx + 0.42, tz - 0.42, 0.04, 0.84]]:
			box(e2[0], top - 0.03, e2[1], e2[2], 0.05, e2[3], 0xa4a29c)                    # its kerb
		var lean := Vector3(0.05 * sin(tx * 3.1), 0.0, 0.04 * cos(tx * 1.7))
		var foot := Vector3(tx, minf(gy, top) - 0.2, tz)
		var fork := Vector3(tx, top + 2.5, tz) + lean
		bar(foot, fork, 0.18, 0.18, 0x6c6258)
		bar(fork, fork + Vector3(-0.4, 1.0, 0.15), 0.11, 0.11, 0x6c6258)
		bar(fork, fork + Vector3(0.35, 1.05, 0.05), 0.11, 0.11, 0x6c6258)
		# the crown: a big round clump and smaller ones round it, clipped; as high as the balconies' heads, leaning out
		# over the street rather than into the wall (as the real ones)
		var c := Vector3(fork.x, fork.y + 1.75, maxf(tz + 0.35, 1.6))
		ball(c, 1.35, "hoja", 0.92, 12, 7)
		for q in [[-0.95, 0.3, 0.2, 0.82], [0.9, 0.2, -0.1, 0.85], [0.1, 0.7, 0.6, 0.72], [-0.25, -0.55, -0.4, 0.75], [0.4, 0.9, 0.0, 0.65]]:
			var off := Vector3(float(q[0]), float(q[1]), float(q[2]))
			if c.z + off.z - float(q[3]) < 0.25:                                           # (never into the wall)
				off.z = 0.25 + float(q[3]) - c.z
			ball(c + off, float(q[3]), "hoja", 0.92, 10, 6)
		solid(Vector3(at.x, top + 1.0, at.y), Vector3(0.3, 2.0, 0.3))
		yard.append(at)
		MapData.keep_walk_clear(PackedVector2Array([_en(tx - 0.3, tz - 0.3), _en(tx + 0.3, tz - 0.3), _en(tx + 0.3, tz + 0.3), _en(tx - 0.3, tz + 0.3)]))
		trees += 1
	home()

# ---------------- the lamp at night ----------------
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

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)
