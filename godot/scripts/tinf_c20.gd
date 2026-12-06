extends "res://scripts/obra.gd"
## House 20 of the Calle del Teniente Infante, south side, between house 18 (tinf_c18.gd) and the three floors of
## house 22: house tinf_c20 of the map (the user, 5 December 2026: «A mano»). A long old house of 1960, 27.4 m of front,
## pale cream render over a grey-green foot, every opening in a raised band ringed by a thin grey-green line:
##   - the one-storey wing at the east end (by house 22): the big black gate of two studded leaves under a dark timber
##     lintel, a little window up under the eaves and a grilled one low down; its own eave of tiles, lower;
##   - the house, two storeys, from the step westwards: a flat pilaster up each end, a thin line along the ground floor,
##     a string course at the first floor with the black cable along it, another line under the upper sills;
##       below: a grilled window over a vent, a door with a curtain, the tall door between two grey-green pilasters, the
##       glazed door of two leaves (white curtains, an iron grille over its lower half), the wide grilled window over
##       a vent at the west end;
##       above: a grilled window, a window with a low curled rail, the balcony on its grey slab over the tall door, a
##       wide window with a low curled rail, a grilled window; slatted blinds rolled down in all of them;
##   - a roof of tiles falling to the street with the curved tile-ends along the eaves, hipped at both ends (the
##     town's rule); the wing's tiles fall the same way;
##   - by the gate, a post with the no-parking sign, the blue one-way arrow (pointing west, as the street runs) and a
##     round mirror on top; the town's LED lamp on an arm by the eaves.
## The doors and the gate are the house's: shut to walkers. No house number, no plaques.
##
## Sources: Street View, November 2024 («20 C. Cervantes», five places along the street) for what stands there now; the
## Catastro's old photo of the front (4390003VJ5649S) for the bands, the lines and the order of the openings. The
## places of the openings come from the photos' proportions, closed on the ring's corners (the gate's strip 0-4.32,
## the party line with house 18 at 27.40): good to some 30 cm, and all in the table below, to be put right in one line
## each. What stands behind the wing's front, between the gate's strip and the step, is a guess (one storey, flat).
##
## Frame: the town's own (x east, z south), lifted to the level of the front's ground: points of the map are points here.
## Along the front (face(PA, PB)) x runs from the east end westwards and +z comes out to the street.

const HOUSE := "tinf_c20"
const PA := Vector2(61.64, 83.4)          # the front's east end (by house 22)...
const PB := Vector2(34.44, 86.69)         # ...and its west end (by house 18)
const NOTCH := Vector2(57.76, 87.3)       # the back of the gate's strip (a check that the ring is the expected one)
const STEP := 8.05                        # where the wing ends and the house rises, from the east end
# ---- the openings, x from the east end, y over the level (the table to put right after the comparison sheet) ----
const GATE := [0.75, 3.85]                # the gate's hole...
const GATE_H := 2.95                      # ...its head (the lintel's foot)
const W_ATTIC := Rect2(5.4, 3.3, 0.5, 0.5)       # the wing's little window under the eaves
const W_WIN := Rect2(6.2, 1.0, 1.05, 1.25)       # the wing's grilled window
const R1 := Rect2(8.9, 0.95, 1.15, 1.4)          # the ground floor's grilled window...
const U1 := Rect2(9.0, 4.15, 0.95, 1.35)         # ...and the grilled one over it
const D1 := [11.5, 12.65]                        # the door with the curtain...
const B1 := Rect2(11.45, 4.15, 1.25, 1.35)       # ...the window with the low rail over it
const PIL_A := [14.5, 15.0]                      # the grey-green pilasters...
const PIL_B := [16.45, 16.95]
const D2 := [15.0, 16.45]                        # ...the tall door between them
const D2_H := 2.85
const BAL := [14.75, 16.7]                       # the balcony's slab over it...
const BAL_DOOR := Rect2(15.15, 3.6, 1.15, 1.95)  # ...and its door
const B2 := Rect2(18.9, 4.15, 1.4, 1.35)         # the wide window with the low rail
const D3 := [21.3, 22.6]                         # the glazed door
const R2 := Rect2(24.5, 0.95, 2.2, 1.35)         # the wide grilled window at the west end...
const U2 := Rect2(25.0, 4.15, 1.2, 1.35)         # ...and the grilled one over it
const DOOR_H := 2.45                             # the plain doors' heads
# ---- the heights ----
const PLINTH := 1.15                      # the grey-green foot's top
const LINE_LO := 2.15                     # the thin line along the ground floor
const BAND := [3.3, 3.46]                 # the string course
const LINE_UP := 4.0                      # the line under the upper sills...
const LINE_TOP := 5.85                    # ...and the one over their heads
const UP := 3.6                           # the balcony's floor (its slab's top)
const EAVE := 6.3                         # the house's eaves...
const EAVE_C := 4.5                       # ...and the wing's
const RISE := 1.1                         # the house's ridge over its eaves
const BACK_Z := -6.6                      # how far back the house's tiles go (flat behind)
const HIP_IN := 1.5                       # how far in from each end the ridge stops
const OVER := 0.3                         # the eaves' overhang
const LOW_DEEP := 3.4                     # the wing's tiles, back to the gate's strip's depth...
const LOW_TOP := 5.25                     # ...and up to here (flat behind)
const PIL_W := 0.3                        # the flat pilasters at the step and at the west end
const CABLE := 3.22
const LAMP_X := 10.7                      # the LED lamp's bracket, from the east end (between the grilled window and the railed one)
const LAMP_Y := 5.6
const POLE_X := 0.4                       # the signs' post, from the east end

const TEJA := 0xa8623f
const HIERRO := 0x18181a
const LOSA := 0xa8a49c
const MADERA := 0x4a3020
const GLASS := 0x2a3236
const BLANCO := 0xe8e6e0                  # the aluminium of the upper windows
const PERSIANA := 0xd9d2c2                # the blinds rolled down
const NEGRO := 0x1c1c1e                   # the gate

var fits := false
var openings := 0
var balconies := 0
var rails := 0
var tile_ends := 0
var door_feet: Array = []                 # [x along, sill over the level] of the gate and each door (the self-test)
var pole_spot := Vector2.ZERO             # where the signs' post stands, on the map
var ala_ring: PackedVector2Array          # the ring's two pieces: the wing (east of the step)...
var casa_ring: PackedVector2Array         # ...and the house
var lamp_lit := false
var _lit: Node3D                          # the lamp's panel, glowing at night
var _lid: Array = []
var _outs: Array = []                     # the bands' outer edges, where the lines along the front stop
var _step_deep := 0.0                     # how deep the house is at the step (its east side over the wing)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"crema":            # the cream render
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.9, 0.71)), 0.12)
		"marco":            # the raised bands, the pilasters, the string course (a hair lighter)
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.94, 0.79)), 0.12)
		"verde":            # the grey-green of the foot, the lines and the tall door's pilasters
			m = Tex.mat("painted_plaster_wall", Color(0.6, 0.62, 0.53))
		"medianera":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.88, 0.77)), 0.06)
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
	var notch := false
	for i in range(_lid.size()):
		if (_lid[i] as Vector2).distance_to(PA) < 0.05:
			ia = i
		if (_lid[i] as Vector2).distance_to(PB) < 0.05:
			ib = i
		if (_lid[i] as Vector2).distance_to(NOTCH) < 0.05:
			notch = true
	fits = ia >= 0 and ib >= 0 and ia == (ib + 1) % _lid.size() and notch and _split()
	if not fits:
		push_warning("tinf_c20.gd: the map's ring of %s is not the expected one" % HOUSE)
		return
	var lows := 99.0
	var highs := -99.0
	for t in range(11):
		var hh := MapData.height(PA.lerp(PB, t / 10.0))
		lows = minf(lows, hh)
		highs = maxf(highs, hh)
	level = (lows + highs) / 2.0 + 0.02
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	_muros()
	var L := face(PA, PB)
	_ala()
	_bajo(L)
	_alto(L)
	_lineas(L)
	_cables(L)
	_farola()
	_poste()
	_tejados(L)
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
	for piece in [[ala_ring, LOW_TOP], [casa_ring, EAVE]]:
		for part in Geometry2D.decompose_polygon_in_convex(piece[0]):
			var pts: Array = []
			for q: Vector2 in part:
				pts.append(q)
			_prism(pts, -2.0, float(piece[1]))

## the ground at a point of the map, over the level
func _g(p: Vector2) -> float:
	return MapData.height(p) - level

## where people stand before the front, x along it (0.4 m out), over the level
func _pie(x: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, 0.4)
	return MapData.foot(Vector2(p.x, p.z)) - level

## the front's direction (from the east end west) and its outward side (to the street), on the map
func _dir() -> Vector2:
	return (PB - PA).normalized()

func _out() -> Vector2:
	var d := _dir()
	return Vector2(-d.y, d.x)

## how far along the front a point of the map is (from the east end), and how deep behind it
func _along(p: Vector2) -> float:
	return (p - PA).dot(_dir())

func _deep(p: Vector2) -> float:
	return -(p - PA).dot(_out())

## the biggest of some polygons
func _biggest(polys: Array) -> PackedVector2Array:
	var best := PackedVector2Array()
	var most := 0.0
	for pg: PackedVector2Array in polys:
		var a := 0.0
		for i in range(pg.size()):
			var p := pg[i]
			var q := pg[(i + 1) % pg.size()]
			a += p.x * q.y - q.x * p.y
		if absf(a) > most:
			most = absf(a)
			best = pg
	return best

## the ring cut in two at the step: the wing east of it, the house west of it
func _split() -> bool:
	var d := _dir()
	var o := _out()
	var east := PackedVector2Array([PA - d * 5.0 + o * 5.0, PA + d * STEP + o * 5.0, PA + d * STEP - o * 40.0, PA - d * 5.0 - o * 40.0])
	ala_ring = _biggest(Geometry2D.intersect_polygons(PackedVector2Array(_lid), east))
	casa_ring = _biggest(Geometry2D.clip_polygons(PackedVector2Array(_lid), east))
	_step_deep = 0.0
	for q: Vector2 in casa_ring:
		if absf(_along(q) - STEP) < 0.05:
			_step_deep = maxf(_step_deep, _deep(q))
	return ala_ring.size() >= 4 and casa_ring.size() >= 4 and _step_deep > 5.0

## the indices of a polygon's edges on the front, and on the step's cut
func _edges(pg: PackedVector2Array, at_step: bool) -> Array:
	var found: Array = []
	for i in range(pg.size()):
		var p := pg[i]
		var q := pg[(i + 1) % pg.size()]
		if at_step:
			if absf(_along(p) - STEP) < 0.05 and absf(_along(q) - STEP) < 0.05:
				found.append(i)
		elif absf(_deep(p)) < 0.05 and absf(_deep(q)) < 0.05:
			found.append(i)
	return found

# ---------------- the walls round the back ----------------
## the wing's walls up to its tiles' top, the house's up to its eaves (both in plain render: the neighbours hide them,
## or the yards); the house's east side over the wing's tiles, in the front's cream
func _muros() -> void:
	var wa: Array = []
	for q: Vector2 in ala_ring:
		wa.append(q)
	var ma: Array = []
	for q: Vector2 in casa_ring:
		ma.append(q)
	ring_walls(wa, -1.5, LOW_TOP, "medianera", _edges(ala_ring, false) + _edges(ala_ring, true))
	ring_walls(ma, -1.5, EAVE, "medianera", _edges(casa_ring, false) + _edges(casa_ring, true))
	face(PA, PB)
	quad(Vector3(STEP, EAVE_C - 0.05, 0.0), Vector3(STEP, EAVE_C - 0.05, -_step_deep), Vector3(STEP, EAVE, -_step_deep), Vector3(STEP, EAVE, 0.0), "crema", Vector3(-1, 0, 0))
	home()

# ---------------- the bands and the lines ----------------
## a raised band round a hole and the thin grey-green line round it; `to_ground`: a door's (its sides run down to the
## pavement, nothing under it); `open_foot`: nothing under it either, its sides from its sill (a balcony's door). Keeps
## its outer edge, where the lines along the front stop.
func _marco(r: Rect2, to_ground := false, w := 0.12, open_foot := false) -> void:
	var lw := 0.035
	var y0: float = -0.3 if to_ground else (r.position.y if open_foot else r.position.y - w)
	box(r.position.x - w, y0, 0.0, w, r.end.y + w - y0, 0.025, "marco")
	box(r.end.x, y0, 0.0, w, r.end.y + w - y0, 0.025, "marco")
	box(r.position.x, r.end.y, 0.0, r.size.x, w, 0.025, "marco")
	if not to_ground and not open_foot:
		box(r.position.x, r.position.y - w, 0.0, r.size.x, w, 0.025, "marco")
	var o := Rect2(r.position.x - w, y0, r.size.x + 2.0 * w, r.end.y + w - y0)
	var ly0: float = -0.3 if to_ground else (o.position.y if open_foot else o.position.y - lw)
	box(o.position.x - lw, ly0, 0.0, lw, o.end.y + lw - ly0, 0.03, "verde")
	box(o.end.x, ly0, 0.0, lw, o.end.y + lw - ly0, 0.03, "verde")
	box(o.position.x, o.end.y, 0.0, o.size.x, lw, 0.03, "verde")
	if not to_ground and not open_foot:
		box(o.position.x, o.position.y - lw, 0.0, o.size.x, lw, 0.03, "verde")
	_outs.append(Rect2(o.position.x - lw, ly0, o.size.x + 2.0 * lw, o.end.y + lw - ly0))

## a strip along the front from x0 to x1, broken where a band stands in its way
func _hline(y: float, h: float, proud: float, key, x0: float, x1: float) -> void:
	var cuts: Array = []
	for o: Rect2 in _outs:
		if o.position.y < y + h and o.end.y > y and o.end.x > x0 and o.position.x < x1:
			cuts.append([o.position.x, o.end.x])
	cuts.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var x := x0
	for c in cuts:
		if float(c[0]) > x:
			box(x, y, 0.0, minf(float(c[0]), x1) - x, h, proud, key)
		x = maxf(x, float(c[1]))
	if x < x1:
		box(x, y, 0.0, x1 - x, h, proud, key)

## the pilasters at both ends of the house, the lines and the string course between them
func _lineas(L: float) -> void:
	for px: float in [STEP, L - PIL_W]:
		box(px, PLINTH, 0.0, PIL_W, EAVE - 0.16 - PLINTH, 0.03, "marco")
		box(px + 0.04, PLINTH, 0.03, 0.03, EAVE - 0.16 - PLINTH, 0.005, "verde")          # (its two grooves)
		box(px + PIL_W - 0.07, PLINTH, 0.03, 0.03, EAVE - 0.16 - PLINTH, 0.005, "verde")
	var x0 := STEP + PIL_W
	var x1 := L - PIL_W
	_hline(LINE_LO, 0.035, 0.015, "verde", x0, x1)
	_hline(LINE_UP, 0.035, 0.015, "verde", x0, x1)
	_hline(LINE_TOP, 0.035, 0.015, "verde", x0, x1)
	box(x0, BAND[0], 0.0, x1 - x0, BAND[1] - BAND[0], 0.045, "marco")
	_hline(BAND[0] - 0.035, 0.035, 0.02, "verde", x0, x1)                             # its line underneath
	# the eaves' moulding
	box(STEP, EAVE - 0.16, 0.0, L - STEP, 0.16, 0.1, "marco")

# ---------------- the wing ----------------
## the black studded gate under its lintel, the little window up under the eaves, the grilled one, the foot
func _ala() -> void:
	var gx: float = (float(GATE[0]) + float(GATE[1])) / 2.0
	var gf := _pie(gx) + 0.005
	var hole := Rect2(float(GATE[0]), gf - 0.02, float(GATE[1]) - float(GATE[0]), GATE_H - gf + 0.02)
	masonry(0.0, STEP, -1.5, EAVE_C, [hole, W_ATTIC, W_WIN], [Rect2(0.0, -1.5, STEP, 1.5 + PLINTH)], "crema", "verde")
	# the gate: two leaves of black boards, each framed, a sunk panel low in each, rows of nails along the frames
	var z := -0.2
	box(hole.position.x, gf, -DEEP + 0.02, hole.size.x, GATE_H - gf, 0.02, 0x0e0e10)      # the dark behind
	var mid := gx
	for leaf in [[hole.position.x + 0.02, mid - 0.01], [mid + 0.01, hole.end.x - 0.02]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, gf + 0.01, z, x1 - x0, GATE_H - gf - 0.02, 0.06, NEGRO)
		for q in [[x0, 0.1], [x1 - 0.1, 0.1]]:                                            # its stiles...
			box(float(q[0]), gf + 0.01, z + 0.06, float(q[1]), GATE_H - gf - 0.02, 0.02, 0x232326)
		for y: float in [gf + 0.01, gf + 1.05, GATE_H - 0.12]:                             # ...and rails
			box(x0 + 0.1, y, z + 0.06, x1 - x0 - 0.2, 0.11, 0.02, 0x232326)
		box(x0 + 0.22, gf + 0.25, z + 0.06, x1 - x0 - 0.44, 0.65, 0.004, 0x141416)         # the sunk panel's shadow line
		box(x0 + 0.26, gf + 0.29, z + 0.075, x1 - x0 - 0.52, 0.57, 0.012, NEGRO)
		studs(x0 + 0.14, x1 - 0.14, GATE_H - 0.1, GATE_H - 0.06, z + 0.08, 9, 1, 0x3a3a3c)    # the nails
		studs(x0 + 0.14, x1 - 0.14, gf + 1.08, gf + 1.12, z + 0.08, 9, 1, 0x3a3a3c)
		studs(x0 + 0.14, x1 - 0.14, gf + 0.04, gf + 0.08, z + 0.08, 9, 1, 0x3a3a3c)
		studs(x0 + 0.03, x0 + 0.07, gf + 0.2, GATE_H - 0.2, z + 0.08, 1, 12, 0x3a3a3c)
		studs(x1 - 0.07, x1 - 0.03, gf + 0.2, GATE_H - 0.2, z + 0.08, 1, 12, 0x3a3a3c)
	box(mid - 0.02, gf + 0.01, z + 0.065, 0.04, GATE_H - gf - 0.02, 0.025, 0x0e0e10)        # where the leaves meet
	box(mid + 0.08, gf + 1.0, z + 0.08, 0.05, 0.14, 0.03, 0x6a6a68)                      # the lock
	box(hole.position.x - 0.2, GATE_H, 0.0, hole.size.x + 0.4, 0.2, 0.08, 0x2a231d)    # the lintel's timber
	box(hole.position.x - 0.02, gf - 0.02, -DEEP - 0.02, hole.size.x + 0.04, 0.025, DEEP + 0.08, 0x8a8a86)   # the sill, flush
	door_feet.append([gx, gf])
	openings += 1
	# the little window under the eaves: dark glass in a thin frame
	window(W_ATTIC, MADERA, GLASS, 0)
	_marco(W_ATTIC, false, 0.08)
	openings += 1
	# the grilled window: a blind half down behind it
	window(W_WIN, BLANCO, GLASS, 1)
	_persiana(W_WIN, 0.55)
	_marco(W_WIN)
	grille(W_WIN, 0.1, HIERRO)
	openings += 1
	# the eaves' moulding over the wing
	box(0.0, EAVE_C - 0.14, 0.0, STEP, 0.14, 0.08, "marco")

# ---------------- the house, below ----------------
## the foot, the grilled windows over their vents, the door with the curtain, the tall door between its pilasters, the
## glazed door
func _bajo(L: float) -> void:
	var f1 := _pie((float(D1[0]) + float(D1[1])) / 2.0) + 0.005
	var f2 := _pie((float(D2[0]) + float(D2[1])) / 2.0) + 0.005
	var f3 := _pie((float(D3[0]) + float(D3[1])) / 2.0) + 0.005
	var d1 := Rect2(float(D1[0]), f1 - 0.02, float(D1[1]) - float(D1[0]), DOOR_H - f1 + 0.02)
	var d2 := Rect2(float(D2[0]), f2 - 0.02, float(D2[1]) - float(D2[0]), D2_H - f2 + 0.02)
	var d3 := Rect2(float(D3[0]), f3 - 0.02, float(D3[1]) - float(D3[0]), DOOR_H - f3 + 0.02)
	var holes := [R1, U1, d1, B1, d2, BAL_DOOR, B2, d3, R2, U2]
	masonry(STEP, L, -1.5, EAVE, holes, [Rect2(STEP, -1.5, L - STEP, 1.5 + PLINTH)], "crema", "verde")
	# the grilled windows: a blind behind the glass, the grille, a vent in the foot under them
	for r: Rect2 in [R1, R2]:
		window(r, MADERA if r == R2 else BLANCO, GLASS, 1)
		if r == R2:                                                       # the wide one: net curtains drawn to the sides
			box(r.position.x + 0.08, r.position.y + 0.08, -DEEP + 0.052, r.size.x * 0.3, r.size.y - 0.16, 0.008, 0xe4e0d4)
			box(r.end.x - 0.08 - r.size.x * 0.3, r.position.y + 0.08, -DEEP + 0.052, r.size.x * 0.3, r.size.y - 0.16, 0.008, 0xe4e0d4)
		else:
			_persiana(r, 0.6)
		_marco(r)
		grille(r, 0.1, HIERRO)
		var vx := r.position.x + r.size.x / 2.0
		box(vx - 0.22, 0.3, 0.0, 0.44, 0.24, 0.02, 0x2c2c2a)                          # the vent
		for k in range(5):
			box(vx - 0.2, 0.33 + k * 0.042, 0.02, 0.4, 0.016, 0.012, 0x4a4a46)
		openings += 1
	# the door with the curtain: a dark frame deep in, the curtain's folds in grey-beige
	_puerta_cortina(d1, f1, [0x8e8678, 0x6a6258])
	_marco(d1, true)
	door_feet.append([d1.position.x + d1.size.x / 2.0, f1])
	# the tall door: a pale curtain in a dark wooden frame, the grey-green pilasters up to the string course, a cream
	# band between them over the door
	_puerta_cortina(d2, f2, [0xe6e0d0, 0xd2cab8])
	for p in [PIL_A, PIL_B]:
		box(float(p[0]), -0.3, 0.0, float(p[1]) - float(p[0]), BAND[0] + 0.3, 0.06, "verde")
		box(float(p[0]) - 0.03, -0.32, 0.0, float(p[1]) - float(p[0]) + 0.06, 0.32 + f2 + 0.25, 0.08, "verde")   # (their bases)
	box(float(D2[0]), D2_H, 0.0, float(D2[1]) - float(D2[0]), BAND[0] - D2_H, 0.03, "marco")
	_outs.append(Rect2(float(PIL_A[0]) - 0.03, -0.3, float(PIL_B[1]) - float(PIL_A[0]) + 0.06, BAND[0] + 0.3))
	door_feet.append([d2.position.x + d2.size.x / 2.0, f2])
	# the glazed door: two leaves of dark wood and glass, white curtains behind, an iron grille over the lower half
	_puerta_cristal(d3, f3)
	_marco(d3, true, 0.16)
	door_feet.append([d3.position.x + d3.size.x / 2.0, f3])

## a door deep in its hole with a curtain hanging in it (two tones in folds), its sill flush with the pavement
func _puerta_cortina(dr: Rect2, foot: float, tones: Array) -> void:
	var z := -DEEP + 0.06
	box(dr.position.x, foot, z - 0.05, dr.size.x, dr.end.y - foot, 0.02, 0x15110d)
	for q in [[dr.position.x, 0.07], [dr.end.x - 0.07, 0.07]]:
		box(float(q[0]), foot, z - 0.03, float(q[1]), dr.end.y - foot, 0.07, MADERA)
	box(dr.position.x, dr.end.y - 0.08, z - 0.03, dr.size.x, 0.08, 0.07, MADERA)
	var n := int(dr.size.x / 0.1)
	var sw := (dr.size.x - 0.14) / n
	for k in range(n):
		var sz := z + 0.04 + (0.015 if k % 2 == 0 else 0.0)
		box(dr.position.x + 0.07 + k * sw, foot + 0.04, sz, sw, dr.end.y - foot - 0.14, 0.012, tones[k % tones.size()])
	box(dr.position.x + 0.05, dr.end.y - 0.11, z + 0.065, dr.size.x - 0.1, 0.025, 0.025, 0x9a9a98)   # its rail
	box(dr.position.x - 0.02, foot - 0.02, -DEEP - 0.02, dr.size.x + 0.04, 0.025, DEEP + 0.08, 0x8a8a86)   # the sill
	openings += 1

## the glazed door: two leaves, each a frame of dark wood round two panes, white curtains behind the glass, the iron
## grille over the lower half with a row of curls along its head
func _puerta_cristal(dr: Rect2, foot: float) -> void:
	var z := -DEEP + 0.1
	box(dr.position.x, foot, z - 0.08, dr.size.x, dr.end.y - foot, 0.02, 0x15110d)
	var mid := dr.position.x + dr.size.x / 2.0
	for leaf in [[dr.position.x + 0.02, mid - 0.01], [mid + 0.01, dr.end.x - 0.02]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0 + 0.08, foot + 0.1, z - 0.05, x1 - x0 - 0.16, dr.end.y - foot - 0.2, 0.012, 0xe8e4da)   # the curtain...
		for k in range(4):
			box(x0 + 0.1 + k * (x1 - x0 - 0.2) / 4.0, foot + 0.1, z - 0.04, 0.025, dr.end.y - foot - 0.2, 0.008, 0xd4d0c4)
		for gx: float in [0.33, 0.66]:                                                     # ...the glazing bars
			box(x0 + (x1 - x0) * gx - 0.012, foot + 1.32, z - 0.015, 0.024, dr.end.y - foot - 1.42, 0.03, 0x3c2618)
		for q in [[x0, foot, 0.08, dr.end.y - foot], [x1 - 0.08, foot, 0.08, dr.end.y - foot],
				[x0, foot, x1 - x0, 0.1], [x0, dr.end.y - 0.1, x1 - x0, 0.1], [x0, foot + 1.25, x1 - x0, 0.07]]:
			box(float(q[0]), float(q[1]), z - 0.02, float(q[2]), float(q[3]), 0.06, 0x3c2618)
	# the grille: upright bars, a bar along its head and foot, the curls under the head
	var gz := 0.0 - 0.12
	var top := foot + 1.22
	box(dr.position.x + 0.02, top - 0.03, gz, dr.size.x - 0.04, 0.03, 0.025, HIERRO)
	box(dr.position.x + 0.02, foot + 0.08, gz, dr.size.x - 0.04, 0.03, 0.025, HIERRO)
	var n := int(dr.size.x / 0.1)
	for i in range(n + 1):
		box(dr.position.x + 0.03 + (dr.size.x - 0.06) * i / n - 0.008, foot + 0.08, gz + 0.004, 0.016, top - foot - 0.08, 0.016, HIERRO)
	for i in range(n):
		_anillo(Vector3(dr.position.x + 0.03 + (dr.size.x - 0.06) * (i + 0.5) / n, top - 0.12, 0.0), 0.045, gz + 0.012)
	box(dr.position.x - 0.02, foot - 0.02, -DEEP - 0.02, dr.size.x + 0.04, 0.025, DEEP + 0.08, 0x8a8a86)   # the sill
	openings += 1

## a slatted blind rolled down behind a window's glass, `down` of the way
func _persiana(r: Rect2, down: float) -> void:
	var zb := -DEEP + 0.13
	var y0 := r.end.y - 0.04 - (r.size.y - 0.08) * down
	box(r.position.x + 0.04, y0, zb, r.size.x - 0.08, r.end.y - 0.04 - y0, 0.012, PERSIANA)
	var y := y0 + 0.03
	while y < r.end.y - 0.1:
		box(r.position.x + 0.05, y, zb + 0.012, r.size.x - 0.1, 0.008, 0.005, 0xb0a998)
		y += 0.055
	box(r.position.x + 0.04, r.end.y - 0.08, zb - 0.03, r.size.x - 0.08, 0.06, 0.06, 0xcfc8b8)       # its roll

# ---------------- the house, above ----------------
## the grilled windows, the windows with the low curled rail, the balcony over the tall door
func _alto(_L: float) -> void:
	for r: Rect2 in [U1, U2]:
		window(r, BLANCO, GLASS, 1)
		_persiana(r, 0.7)
		_marco(r)
		grille(r, 0.1, HIERRO)
		openings += 1
	for r: Rect2 in [B1, B2]:
		window(r, BLANCO, GLASS, 1)
		_persiana(r, 0.95)
		_marco(r)
		_barandilla(r)
		openings += 1
	# the balcony's door: a blind most of the way down, a band round it
	window(BAL_DOOR, MADERA, GLASS, 3)
	_persiana(BAL_DOOR, 0.8)
	_marco(BAL_DOOR, false, 0.1, true)
	openings += 1
	var b0: float = BAL[0]
	var bw: float = float(BAL[1]) - float(BAL[0])
	var out := 0.45
	box(b0, UP - 0.16, 0.01, bw, 0.16, out - 0.01, LOSA)
	box(b0 + 0.06, UP - 0.22, 0.01, bw - 0.12, 0.06, out - 0.08, 0x969289)
	var zf := out - 0.05
	var top := 1.0
	box(b0 + 0.02, UP + top - 0.035, zf - 0.025, bw - 0.04, 0.035, 0.05, HIERRO)
	box(b0 + 0.02, UP + 0.05, zf - 0.015, bw - 0.04, 0.025, 0.03, HIERRO)
	box(b0 + 0.02, UP + top - 0.25, zf - 0.012, bw - 0.04, 0.02, 0.024, HIERRO)
	var nr := int((bw - 0.04) / 0.11)
	for i in range(nr + 1):
		box(b0 + 0.02 + (bw - 0.04) * i / nr - 0.007, UP + 0.05, zf - 0.007, 0.014, top - 0.08, 0.014, HIERRO)
	for i in range(nr):
		_anillo(Vector3(b0 + 0.02 + (bw - 0.04) * (i + 0.5) / nr, UP + top - 0.14, 0.0), 0.05, zf)
	for x: float in [b0 + 0.02, b0 + bw - 0.02]:
		box(x - 0.015, UP + top - 0.035, 0.0, 0.03, 0.035, zf, HIERRO)
		box(x - 0.007, UP + 0.05, 0.0, 0.014, top - 0.08, zf, HIERRO)
	balconies += 1

## the low rail of a window: a thin ledge under it and a short rail of curls standing a span out
func _barandilla(r: Rect2) -> void:
	var y0 := r.position.y - 0.12 - 0.035
	box(r.position.x - 0.2, y0 - 0.06, 0.0, r.size.x + 0.4, 0.06, 0.16, LOSA)          # the ledge, under the band
	var zf := 0.12
	var h := 0.36
	var x0 := r.position.x - 0.1
	var w := r.size.x + 0.2
	box(x0, y0 + h - 0.03, zf - 0.015, w, 0.03, 0.03, HIERRO)
	box(x0, y0 + 0.02, zf - 0.012, w, 0.02, 0.024, HIERRO)
	var n := maxi(4, int(w / 0.16))
	for i in range(n + 1):
		box(x0 + w * i / n - 0.007, y0 + 0.02, zf - 0.007, 0.014, h - 0.05, 0.014, HIERRO)
	for i in range(n):
		_anillo(Vector3(x0 + w * (i + 0.5) / n, y0 + h * 0.5, 0.0), 0.07, zf)
	for x: float in [x0, x0 + w]:
		box(x - 0.01, y0 + h - 0.03, 0.0, 0.02, 0.02, zf, HIERRO)
	rails += 1

## a little ring of iron facing out (the curls of the rails), its middle at c, `r` its radius, standing at z
func _anillo(c: Vector3, r: float, z: float) -> void:
	var n := 8
	for i in range(n):
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		bar(Vector3(c.x + r * cos(a0), c.y + r * sin(a0), z), Vector3(c.x + r * cos(a1), c.y + r * sin(a1), z), 0.012, 0.012, HIERRO)

# ---------------- the cable, the lamp, the signs ----------------
## the black cable along the string course (from where house 18's ends) and over the gate, the electricity box
func _cables(L: float) -> void:
	var pts: Array = [Vector3(L, 3.05, 0.04), Vector3(L - 0.6, CABLE, 0.07)]
	for k in range(1, 6):
		var x: float = lerpf(L - 0.6, STEP + 0.1, k / 5.0)
		pts.append(Vector3(x, CABLE - 0.04 * sin(PI * k / 5.0), 0.07))
	pts.append(Vector3(STEP - 0.1, 3.32, 0.07))
	pts.append(Vector3(0.0, 3.3, 0.07))
	for k in range(pts.size() - 1):
		bar(pts[k], pts[k + 1], 0.025, 0.025, 0x141414)
	box(0.12, 3.4, 0.0, 0.2, 0.28, 0.1, 0xd4d2c8)                                     # the electricity box by the gate
	bar(Vector3(0.22, 3.4, 0.06), Vector3(0.22, 3.3, 0.07), 0.02, 0.02, 0x141414)
	bar(Vector3(LAMP_X + 0.12, CABLE - 0.02, 0.07), Vector3(LAMP_X + 0.12, LAMP_Y - 0.1, 0.05), 0.02, 0.02, 0x141414)   # the lamp's own

## the town's LED lamp on its arm: a plate on the wall, the arm rising out over the pavement, the flat head
func _farola() -> void:
	box(LAMP_X - 0.07, LAMP_Y - 0.15, 0.0, 0.14, 0.3, 0.03, 0x5a5e62)
	bar(Vector3(LAMP_X, LAMP_Y, 0.03), Vector3(LAMP_X, LAMP_Y + 0.3, 0.6), 0.05, 0.05, 0x5a5e62)
	box(LAMP_X - 0.13, LAMP_Y + 0.19, 0.56, 0.26, 0.07, 0.48, 0x3c4044)
	box(LAMP_X - 0.12, LAMP_Y + 0.182, 0.58, 0.24, 0.012, 0.42, 0x9aa0a4)

## the post by the gate: no parking, the one-way arrow (west, as the street runs), the round mirror on top
func _poste() -> void:
	var p := _en(POLE_X, 0.1)
	var e: float = MapData.road_edge_dist(p)
	if MapData.road_hit != null:
		e += MapData.road_hit.hw - MapData.fitted_hw(MapData.road_hit)
	var pz := clampf(e - 0.15, 0.18, 0.4)
	pole_spot = _en(POLE_X, pz)
	var foot := MapData.foot(pole_spot) - level
	drum(Vector3(POLE_X, foot - 0.2, pz), 0.032, 0.032, 3.25, 0x9aa0a6, 8)
	var zs := pz + 0.035
	# no parking: red ring, blue field, one red stroke
	slab(_disc(POLE_X, foot + 2.43, 0.3), zs + 0.02, 0.015, 0xd23b2e)
	slab(_disc(POLE_X, foot + 2.43, 0.24), zs + 0.03, 0.008, 0x1f55c4)
	bar(Vector3(POLE_X - 0.19, foot + 2.62, zs + 0.035), Vector3(POLE_X + 0.19, foot + 2.24, zs + 0.035), 0.012, 0.06, 0xd23b2e)
	# the one-way arrow: blue field, white rim, the white arrow pointing west (+x here)
	slab(_disc(POLE_X, foot + 1.8, 0.3), zs + 0.02, 0.015, 0xf4f4f0)
	slab(_disc(POLE_X, foot + 1.8, 0.27), zs + 0.03, 0.008, 0x1f55c4)
	box(POLE_X - 0.17, foot + 1.77, zs + 0.03, 0.2, 0.06, 0.008, 0xf4f4f0)
	tri(Vector3(POLE_X + 0.02, foot + 1.68, zs + 0.039), Vector3(POLE_X + 0.19, foot + 1.8, zs + 0.039), Vector3(POLE_X + 0.02, foot + 1.92, zs + 0.039), 0xf4f4f0, Vector3(0, 0, 1))
	# the round mirror on top: its red rim and the pale convex glass
	bar(Vector3(POLE_X, foot + 2.95, pz), Vector3(POLE_X, foot + 2.95, pz + 0.12), 0.04, 0.04, 0x9aa0a6)
	slab(_disc(POLE_X, foot + 2.95, 0.3), pz + 0.16, 0.04, 0xd8582a)
	slab(_disc(POLE_X, foot + 2.95, 0.26), pz + 0.175, 0.01, 0xa9c4d6)
	ball(Vector3(POLE_X - 0.06, foot + 3.02, pz + 0.18), 0.06, 0xdfeaf2, 1.0, 6, 3)
	var mid := Vector3(pole_spot.x, MapData.foot(pole_spot) - level + 1.5, pole_spot.y)
	home()
	solid(mid, Vector3(0.12, 3.0, 0.12))
	yard.append(pole_spot)
	var d := _dir()
	var o := _out()
	MapData.keep_walk_clear(PackedVector2Array([pole_spot - d * 0.15 - o * 0.15, pole_spot + d * 0.15 - o * 0.15, pole_spot + d * 0.15 + o * 0.15, pole_spot - d * 0.15 + o * 0.15]))
	face(PA, PB)

## a round outline on the wall's plane
func _disc(cx: float, cy: float, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(16):
		pts.append(Vector2(cx + r * cos(TAU * i / 16.0), cy + r * sin(TAU * i / 16.0)))
	return pts

## a point of the front's frame, on the map
func _en(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return Vector2(p.x, p.z)

# ---------------- the roofs ----------------
## the house's tiles falling to the street, hipped at both ends, back to BACK_Z and flat behind; the wing's tiles falling
## the same way from the gate's strip's depth, flat behind; the curved tile-ends along both eaves
func _tejados(L: float) -> void:
	face(PA, PB)
	var top := EAVE + RISE
	var rz := (OVER + BACK_Z) / 2.0
	var f0 := Vector3(STEP, EAVE, OVER)
	var f1 := Vector3(L, EAVE, OVER)
	var b1 := Vector3(L, EAVE, BACK_Z)
	var b0 := Vector3(STEP, EAVE, BACK_Z)
	var r0 := Vector3(STEP + HIP_IN, top, rz)
	var r1 := Vector3(L - HIP_IN, top, rz)
	roof([f0, f1, r1, r0])
	roof([f1, b1, r1])
	roof([r0, r1, b1, b0])
	roof([f0, r0, b0])
	ridge(r0, r1)
	ridge(f1, r1)
	ridge(b1, r1)
	ridge(f0, r0)
	ridge(b0, r0)
	quad(Vector3(STEP, EAVE - 0.02, 0.0), Vector3(L, EAVE - 0.02, 0.0), Vector3(L, EAVE - 0.02, OVER), Vector3(STEP, EAVE - 0.02, OVER), "marco", Vector3.DOWN)
	# the wing: one slope from its eaves up to the gate's strip's depth, into the house's east side
	roof([Vector3(0.0, EAVE_C, OVER), Vector3(STEP, EAVE_C, OVER), Vector3(STEP + 0.03, LOW_TOP, -LOW_DEEP), Vector3(0.0, LOW_TOP, -LOW_DEEP)])
	quad(Vector3(0.0, EAVE_C - 0.02, 0.0), Vector3(STEP, EAVE_C - 0.02, 0.0), Vector3(STEP, EAVE_C - 0.02, OVER), Vector3(0.0, EAVE_C - 0.02, OVER), "marco", Vector3.DOWN)
	for run in [[0.0, STEP, EAVE_C], [STEP, L, EAVE]]:
		var x0: float = run[0]
		var x1: float = run[1]
		var nt := int((x1 - x0) / 0.22)
		for k in range(nt):
			ball(Vector3(x0 + (k + 0.5) * (x1 - x0) / nt, float(run[2]) + 0.02, OVER + 0.02), 0.075, TEJA, 0.7, 8, 4)
			tile_ends += 1
	home()
	# flat behind the tiles
	var d := _dir()
	var o := _out()
	for piece in [[casa_ring, -BACK_Z, EAVE - 0.04], [ala_ring, LOW_DEEP, LOW_TOP - 0.04]]:
		var deep: float = piece[1]
		var strip := PackedVector2Array([PA - d * 5.0 + o * 5.0, PA + d * 40.0 + o * 5.0, PA + d * 40.0 - o * deep, PA - d * 5.0 - o * deep])
		for left: PackedVector2Array in Geometry2D.clip_polygons(piece[0], strip):
			var a := 0.0
			for i in range(left.size()):
				a += left[i].x * left[(i + 1) % left.size()].y - left[(i + 1) % left.size()].x * left[i].y
			if absf(a) > 0.1:
				flat(left, float(piece[2]), 0x8f8d88)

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
