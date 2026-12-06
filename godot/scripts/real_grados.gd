extends "res://scripts/obra.gd"
## The brick house of the pedestrian Calle Real, east side, north of the old ochre house (house real_6 of the map;
## the user, 1 December 2026: "Siguiente", and then, with a photo of how it is today: "las dos tiendas que hay abajo
## son ... Clara ... de productos de limpieza y supermercado varios. Y ... 50 Grados"). Element 18 of the street.
##
## Three floors of tan facing brick. Below, painted white: a pier at each end and, between them, a porch set back
## behind a low wall of granite tiles with spear-headed railings and a gate in the middle, two round white columns
## just behind the railings. The north pier has a shop window and the long white board of "50 GRADOS" (household
## linen), which runs on over the porch; an air conditioner hangs beside it. The south pier has the board of "Clara"
## (cleaning things and groceries) and a vent grille. At the back of the porch, from the north: the glazed front and
## a display pane of 50 Grados, the house's own arched door behind an iron grille, and Clara's glass door. Above,
## four balcony doors a floor framed in pale stone, two to a balcony: long balconies with rounded corners, a ribbed
## sloping soffit and iron railings. Wooden eaves on brackets and a range of tiles, hipped at both ends (no gables).
##
## Sources: the user's own photo of the north half as it is today (kept out of the project), Street View of March
## 2013 from both ends (the house was then one shop with blue shutters; its signs and the ones on the balconies
## are real brands: none is copied), and the two shops' public listings for their hours.
## Mine: the lettering of both boards, the posters' words, the look of Clara's side (no current view of it), the
## hours (the real ones, rounded: proposed). Nothing is walked into: the map's wall round the block runs along the
## front line, so the porch is looked into (a rebake of the block's outline would free it: offered to the user).

const FarolaS = preload("res://scripts/farola_calle.gd")
const HOUSE := "real_6"
const PA := Vector2(-84.84, 60.32)        # the north end of its front, by the long new block (the house's own line on the map)
const PB := Vector2(-84.93, 73.46)        # its south end = the old ochre house's north end
const NAME_N := "50 GRADOS"               # (the user's names, 1 December 2026)
const NAME_S := "Clara"
const GRADOS_HOURS := {0: [[10.0, 14.0], [17.0, 20.5]], 1: [[10.0, 14.0], [17.0, 20.5]], 2: [[10.0, 14.0], [17.0, 20.5]], 3: [[10.0, 14.0], [17.0, 20.5]], 4: [[10.0, 14.0], [17.0, 20.5]], 5: [[10.0, 14.0], [17.0, 20.5]]}       # (proposed, mine: Monday to Saturday)
const CLARA_HOURS := {0: [[9.0, 14.0], [16.5, 20.5]], 1: [[9.0, 14.0], [16.5, 20.5]], 2: [[9.0, 14.0], [16.5, 20.5]], 3: [[9.0, 14.0], [16.5, 20.5]], 4: [[9.0, 14.0], [16.5, 20.5]], 5: [[9.0, 14.0], [16.5, 20.5]]}          # (proposed, mine: Monday to Saturday)
const PIER := 2.85                        # how wide each white pier is
const PD := 2.4                           # how deep the porch is
const ZOC := 0.85                         # the top of the plinth of granite tiles
const PORCH_Y := 0.15                     # the porch's floor
const HEAD := 3.25                        # the head of the porch's mouth (the beam's soffit, the porch's ceiling)
const G_TOP := 3.45                       # where the white ends and the brick starts
const WIN0 := 1.48                        # the north pier's shop window...
const WIN1 := 2.59
const WIN_Y0 := 0.95
const WIN_Y1 := 2.45
const BOARD0 := 1.35                      # the board of 50 Grados: from the pier on over the porch
const BOARD1 := 5.4
const BOARD_Y0 := 2.6
const BOARD_Y1 := 3.3
const COLS := [3.6, 9.54]                 # the two round columns
const COL_Z := -0.46
const COL_R := 0.16
const GATE0 := 5.75                       # the gate in the railings
const GATE1 := 7.39
const BAR_TOP := 2.15                     # how high the railings' spears reach
const GA0 := 0.3                          # at the back of the porch, from its north end: 50 Grados's glazed front...
const GA1 := 2.7
const GB0 := 3.1                          # ...its display pane...
const GB1 := 4.45
const HD_X := 5.35                        # ...the middle of the house's arched door...
const HD_R := 0.45
const HD_SPRING := 2.0
const CD0 := 6.1                          # ...and Clara's glass door
const CD1 := 7.3
const SHOP_HEAD := 2.5
const F1 := 3.95                          # the first floor's balconies
const F2 := 6.85                          # the second floor's
const OH := 2.25                          # how tall their doors are
const OW := 1.15                          # and how wide
const OPEN_X := [2.23, 4.45, 8.69, 10.91] # the middles of the four doors of each floor
const BAL_X := [[1.09, 5.59], [7.55, 12.05]]      # each floor's two balconies
const BAL_OUT := 0.62
const BAL_R := 0.3                        # their rounded corners
const BAL_T := 0.16                       # how thick their edge is
const BAL_DROP := 0.4                     # how far under the floor their soffit meets the wall
const RAIL := 1.0
const JW := 0.22                          # the stone frames' jambs
const TOP := 9.6                          # the wall's top, under the eaves
const EAVE := 0.55
const RH := 2.2                           # half the depth of the range of tiles
const PITCH := 0.3
const WHITE := 0xf1f0ea
const CHAR := 0x2b2b2e                    # the letters of 50 Grados
const AMBER := 0xd98a1f                   # (the line under them, gone: the user wants it like the real board, 1 Dec)
const DOT := 0xf0b322                     # the yellow dot of its degree
const LAMP := Vector2(-0.35, 0.55)        # the street lamp before the north pier, a little north of it (the user's photo)
const LAMP_C := 0x2a2b2d                  # its dark iron
const BENCH := Vector2(3.0, 0.95)        # the bench before the shop window, facing the street (the user's photo)
const POT := Vector2(5.05, 0.8)           # the big planter before the railing, clear of the gate (the user's photo)
const GLASS := 0x1f2a33
const ANTH := 0x2e3134                    # the shop fronts' frames
const WOOD := 0x6b4a2f                    # the balcony doors' joinery
const WOOD_D := 0x4a3020
const WOOD_E := 0x7a5636                  # the eaves' boards
const BLIND := 0x8a6a45
const BLIND_D := 0x6e5334
const LOSA := 0xb9b4a8                    # the balconies' slabs
const SOFFIT := 0xcfccc3
const RIB_C := 0x55524c
const AC := 0xdcdcd8                      # the air conditioner
const AC_D := 0x8d8f90
const ZINC := 0x8e9396                    # the north downpipe
const RUST := 0x7a3b2e                    # the south one, painted
const SHEET := 0x1e1e20                   # the gate's sheet
const SHUTTER := 0x9a9c9e
const SHUT_D := 0x74767a
const FLAT := 0x8f8a80
const RED := 0xc0392b                     # the posters' letters
const PAPER := 0xf3f1ea
const YELLOW := 0xf0d23c                  # Clara's poster
const INK := 0x1c1a18
const SHELF := 0xd9d6cc
const LINEN := [0xd8c9b0, 0x9fb7c9, 0xc98f8f, 0xe9e4d6, 0x8fae9a, 0xd9b36a]
const BOTTLE := [0x2e7fc2, 0xd9412e, 0xe7c02f, 0x3aa35a, 0xe87fb0, 0xf2f2f2]

var openings := 0                         # the balcony doors, both floors
var balconies := 0
var columns := 0
var bars := 0                             # the railings' spears along the porch
var signs := 0                            # the two shops' boards
var papers := 0                           # the posters on their glass
var grounds: Array = []                   # how high the street is along its front, over its floor (for the self-test to tell)
var fits := false                         # the map's outline still has the two ends of its front
var out_of := Vector2.ZERO                # which way is out of its front, on the map
var ridge_y := 0.0                        # how high the tiles' ridge is, over its floor
var clear_y := 0.0                        # the lowest thing that hangs over the street (the air conditioner's foot)
var cut := false                          # the map's outline has the porch cut out of it (the bake's "porch"): it is walked into
var lamp_y := 0.0                         # how high the lantern's foot is, over its floor
var grados_open := true
var clara_open := true
var _ln := 0.0
var _g_shut: Node3D                       # 50 Grados shut: the shutters over its front and its display pane
var _c_shut: Node3D                       # Clara shut: the shutter over its door
var _gate_open: Node3D                    # the gate's two leaves folded back into the porch (either shop open)...
var _gate_shut: Node3D                    # ...and drawn across (both shut)
var _gate_solid: CollisionShape3D         # the drawn gate stops you; folded back it does not
var _kept := false                        # both shut but you are in the porch: the gate waits for you to come out
var _gy := 0.0                            # the ground at the gate, over its floor

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"caravista":        # the tan facing brick
			m = _glow(Tex.mat("brick_wall_003@1.15", Color(1.18, 1.25, 1.33)), 0.06)
		"blanco":           # the ground floor, painted white
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.92, 0.89)), 0.08)
		"blanco_s":         # the same inside the porch, in the shade
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.9, 0.89, 0.86)), 0.26)
		"zocalo":           # the plinth of grey granite tiles
			m = _glow(Tex.mat("granite_tile_04@1.6", Color(0.66, 0.65, 0.64)), 0.05)
		"suelo":            # the porch's floor
			m = _glow(Tex.mat("granite_tile_04@1.2", Color(0.5, 0.5, 0.5)), 0.18)
		"piedra":           # the pale stone of the frames, the caps and the moulding
			m = _glow(Tex.mat("plastered_wall_04@1.7", Color(1.0, 0.98, 0.93)), 0.07)
		"rotulo":           # the white board of 50 Grados
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.97, 0.95)), 0.1)
		"negro_c":          # the black board of Clara
			m = Tex.mat("painted_plaster_wall", Color(0.075, 0.075, 0.085))
		"medianera":        # the plain render of the walls nobody looks at
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.86, 0.83, 0.77)), 0.2)
		"farol":            # the lantern's panes, faintly lit
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(0.98, 0.92, 0.76)
			fm.emission_enabled = true
			fm.emission = Color(1.0, 0.86, 0.6)
			fm.emission_energy_multiplier = 0.35
			m = fm
		"vidrio":           # the shops' glass
			var gm := StandardMaterial3D.new()
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			gm.albedo_color = Color(0.6, 0.72, 0.76, 0.2)
			gm.roughness = 0.12
			gm.metallic_specular = 0.7
			gm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = gm
		"dentro_g", "dentro_c":     # each shop behind its glass: dim when shut, lit when open
			var im := StandardMaterial3D.new()
			im.albedo_color = Color(0.52, 0.5, 0.46)
			im.roughness = 1.0
			im.emission_enabled = true
			im.emission = Color(1.0, 0.95, 0.84)
			im.emission_energy_multiplier = 0.2
			m = im
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (PB - PA).normalized()
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(PA.x, 0.0, PA.y))
	_ln = PA.distance_to(PB)
	level = MapData.height(spot(_ln / 2.0, 0.45)) + 0.02       # the floor: the street before the middle of the front
	transform.origin.y = level
	W.add_child(self)
	# the map's outline: its two corners on the street become the two ends of the front's own line (the outline's
	# north one stands 0.2 m behind it: the houses of this row are set on one line, the user's "fachadas alineadas")
	var lid: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var on_street: Array = []
	var found := 0
	var s0 := _ln - PIER
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var q := _here(p)
		# (where the bake has cut the porch out of the block, its four corners are left out: the front is built apart)
		if q.x > PIER - 0.1 and q.x < s0 + 0.1 and q.y < 0.05 and q.y > -PD - 0.1 and p.distance_to(PA) > 0.35 and p.distance_to(PB) > 0.05:
			if q.y < -PD + 0.1:
				cut = true
			continue
		var hit := false
		if p.distance_to(PA) < 0.35:
			hit = true
			q = Vector2.ZERO
		elif p.distance_to(PB) < 0.05:
			hit = true
			q = Vector2(_ln, 0.0)
		if hit:
			found += 1
		on_street.append(hit)
		lid.append(q)
	fits = found == 2
	var rn := lid.size()
	var skip: Array = []                                 # the front is built apart; the rest are plain walls
	var ia := -1                                         # (where the front's two ends are in the outline)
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
	for x: float in [0.4, 3.3, 6.57, 9.8, 12.7]:
		grounds.append(ground(x, 0.4))
	_gy = ground((GATE0 + GATE1) / 2.0, -0.1)
	_frente()
	_verja()
	_porche()
	_alto()
	_farola()
	# no furniture in the porch (the bench of the street details, detalles.gd, fell into it once the bake opened it; it stands outside now, below; world.sin_muebles)
	if "sin_muebles" in W:
		var c0 := spot(PIER - 0.1, 0.3)
		var c1 := spot(_ln - PIER + 0.1, -PD - 0.1)
		W.sin_muebles.append(Rect2(Vector2(minf(c0.x, c1.x), minf(c0.y, c1.y)), Vector2(absf(c1.x - c0.x), absf(c1.y - c0.y))))
	W.extra_props.append(["maceton", spot(POT.x, POT.y), 0.0, 0])      # (street furniture: props.gd, a car knocks it over)
	W.extra_props.append(["bench", spot(BENCH.x, BENCH.y), atan2(out.x, out.y), 0])      # (the bench of the user's photo: detalles.gd's own, which measured out from the wall, now falls in the porch and is skipped)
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
	# what comes and goes with the hours
	_g_shut = _node("GradosCerrado")
	_cierres_grados()
	_commit_to(_g_shut)
	_c_shut = _node("ClaraCerrada")
	_cierre_clara()
	_commit_to(_c_shut)
	_gate_open = _node("CancelaAbierta")
	_cancela(true)
	_commit_to(_gate_open)
	_gate_shut = _node("CancelaCerrada")
	_cancela(false)
	_commit_to(_gate_shut)
	home()
	# what stops you: the house, but for its porch (walked into where the map has it cut out of the block: the bake's
	# "porch" on real_6); over the porch only above its ceiling; its two railings, its columns, the step along its
	# back, and the gate while it is drawn
	var hard: Array = []
	for i in range(rn):
		hard.append(lid[i])
		if on_street[i] and on_street[(i + 1) % rn]:
			var gap: Array = [Vector2(PIER, 0.0), Vector2(PIER, -PD), Vector2(s0, -PD), Vector2(s0, 0.0)]
			if (lid[i] as Vector2).x > _ln / 2.0:
				gap.reverse()
			hard.append_array(gap)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(hard)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	_prism([Vector2(PIER, 0.0), Vector2(s0, 0.0), Vector2(s0, -PD), Vector2(PIER, -PD)], HEAD, TOP)
	solid(Vector3((PIER + GATE0) / 2.0, BAR_TOP / 2.0 - 0.1, -0.09), Vector3(GATE0 - PIER, BAR_TOP + 0.4, 0.3))
	solid(Vector3((GATE1 + s0) / 2.0, BAR_TOP / 2.0 - 0.1, -0.09), Vector3(s0 - GATE1, BAR_TOP + 0.4, 0.3))
	for cx: float in COLS:
		solid(Vector3(cx, HEAD / 2.0, COL_Z), Vector3(0.36, HEAD, 0.36))
	solid(Vector3((PIER + s0) / 2.0, (PORCH_Y - 0.4) / 2.0, -PD + 0.13), Vector3(s0 - PIER, PORCH_Y + 0.4, 0.3))
	var sb := _solids()
	solid(Vector3((GATE0 + GATE1) / 2.0, BAR_TOP / 2.0 - 0.1, -0.09), Vector3(GATE1 - GATE0, BAR_TOP + 0.4, 0.14))
	_gate_solid = sb.get_child(sb.get_child_count() - 1) as CollisionShape3D
	set_open(open_grados(0, 12.0), open_clara(0, 12.0))

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

## a frame of four members round a rectangle, on the plane z (its face `d` in front of it), each `t` wide
func _marco(r: Rect2, z: float, t: float, d: float, key) -> void:
	box(r.position.x, r.position.y, z, t, r.size.y, d, key)
	box(r.end.x - t, r.position.y, z, t, r.size.y, d, key)
	box(r.position.x + 0.01, r.position.y, z + 0.004, r.size.x - 0.02, t, d - 0.008, key)
	box(r.position.x + 0.01, r.end.y - t, z + 0.004, r.size.x - 0.02, t, d - 0.008, key)

## a roller shutter down over a rectangle, its face on the plane z
func _persiana(r: Rect2, z: float) -> void:
	box(r.position.x, r.position.y, z - 0.02, r.size.x, r.size.y, 0.02, SHUTTER)
	var y := r.position.y + 0.06
	while y < r.end.y - 0.03:
		box(r.position.x, y, z, r.size.x, 0.014, 0.012, SHUT_D)
		y += 0.09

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

## a round plate on a board: its face on the plane z, 2 cm thick
func _disco(cx: float, cy: float, r: float, z: float, key) -> void:
	var pts := PackedVector2Array()
	for k in range(24):
		var ang := TAU * k / 24.0
		pts.append(Vector2(cx + cos(ang) * r, cy + sin(ang) * r))
	slab(pts, z, 0.02, key)

## the street lamp before the north pier (the user's photo; the user, 1 Dec 2026: «Pon el macetón y la farola»): a dark
## iron post on a round foot and a lantern of four panes under a hat: one of the street lamps of farola_calle.gd, which
## a car or a fist knocks down and which goes dark while it is down (the user, 1 Dec, via Sistemas)
func _farola() -> void:
	FarolaS.make(W, spot(LAMP.x, LAMP.y))           # (street furniture: knocked down, dark; farola_calle.gd)
	lamp_y = ground(LAMP.x, LAMP.y) + FarolaS.LANTERN
	FarolaS.calle_real(W)                             # (and the street's other lamps, along the east pavement: SPOTS there)

## a sheet of paper stuck on glass, its face on the plane z, with its lines of letters (each [words, size, y from its middle])
func _cartel(cx: float, cy: float, w: float, h: float, z: float, paper: int, ink: int, lines: Array) -> void:
	box(cx - w / 2.0, cy - h / 2.0, z - 0.012, w, h, 0.012, paper)
	for q in lines:
		var words: String = q[0]
		var px: int = q[1]
		var dy: float = q[2]
		_text(words, Vector3(cx, cy + dy, z + 0.014), px, ink, 0.0029)
	papers += 1

# ---------------- the front below ----------------
func _frente() -> void:
	home()
	var s0 := _ln - PIER                                  # where the south pier starts
	var porch := Rect2(PIER, -1.5, s0 - PIER, HEAD + 1.5)
	var win := Rect2(WIN0, WIN_Y0, WIN1 - WIN0, WIN_Y1 - WIN_Y0)
	masonry(0.0, _ln, -1.5, G_TOP, [porch, win], [], "blanco", "blanco")
	# the plinth of granite tiles on the two piers, and its cap
	for q in [[0.0, PIER], [s0, _ln]]:
		var a: float = q[0]
		var b: float = q[1]
		box(a, -1.5, 0.02, b - a, 1.5 + ZOC, 0.035, "zocalo")
		box(a, ZOC - 0.01, 0.032, b - a, 0.045, 0.05, "piedra")
	# the north pier's shop window: its sill, its white frame, its glass, the shop behind, two posters
	var ww := WIN1 - WIN0
	var wh := WIN_Y1 - WIN_Y0
	box(WIN0 - 0.05, WIN_Y0 - 0.05, 0.02, ww + 0.1, 0.05, 0.05, "piedra")
	_marco(Rect2(WIN0, WIN_Y0, ww, wh), -0.3, 0.06, 0.05, WHITE)
	box(WIN0 + 0.05, WIN_Y0 + 0.05, -0.285, ww - 0.1, wh - 0.1, 0.012, "vidrio")
	_caja_luz(WIN0, WIN1, WIN_Y0, WIN_Y1, 1.2, 0.19, "dentro_g")
	box(WIN0 - 0.1, WIN_Y0 - 0.2, -1.0, ww + 0.2, 0.32, 0.55, SHELF)             # (a stand of folded things behind the glass)
	for k in range(3):
		for j in range(3 + k % 2):
			box(WIN0 + 0.02 + k * 0.37 + 0.012 * (j % 2), WIN_Y0 + 0.11 + j * 0.07, -0.95 + 0.012 * (j % 2), 0.33 - 0.024 * (j % 2), 0.075, 0.42 - 0.024 * (j % 2), LINEN[(k * 2 + j) % LINEN.size()])
	_cartel(WIN0 + 0.3, WIN_Y0 + 0.8, 0.42, 1.0, -0.245, PAPER, RED, [["MANTAS", 26, 0.36], ["3x2", 64, 0.14], ["SÁBANAS", 24, -0.14], ["-30%", 54, -0.34]])
	_cartel(WIN1 - 0.3, WIN_Y0 + 0.8, 0.42, 1.0, -0.245, PAPER, RED, [["COJINES", 26, 0.36], ["3x2", 64, 0.14], ["TOALLAS", 24, -0.14], ["-15%", 54, -0.34]])
	# the board of 50 Grados: from the pier on over the porch's mouth, its letters, a line under them
	box(BOARD0, BOARD_Y0, 0.02, BOARD1 - BOARD0, BOARD_Y1 - BOARD_Y0, 0.12, "rotulo")
	var bm := (BOARD0 + BOARD1) / 2.0
	var words := NAME_N.to_lower().split(" ")
	var by := (BOARD_Y0 + BOARD_Y1) / 2.0 + 0.02
	var num := _text(words[0], Vector3(bm - 0.86, by, 0.156), 112, CHAR, 0.0042)
	var rest := _text(words[1], Vector3(bm + 0.42, by, 0.156), 112, CHAR, 0.0042)
	for l: Label3D in [num, rest]:
		l.outline_size = 18                  # (thick round letters, as on its real board: the user, 1 Dec)
		l.outline_modulate = l.modulate
	_disco(bm - 0.5, by + 0.15, 0.065, 0.158, DOT)          # its degree: a yellow dot by the number
	signs += 1
	# the air conditioner beside it on its brackets, and two small boxes on the brick over it
	var ax := 0.12
	var ay := 2.55
	clear_y = ay - 0.05
	box(ax, ay, 0.06, 0.95, 0.72, 0.36, AC)
	for bx: float in [ax + 0.12, ax + 0.79]:
		box(bx, ay - 0.045, 0.02, 0.04, 0.06, 0.4, AC_D)
	slab(oval(ax + 0.34, ay + 0.36, 0.27, 0.27, 16), 0.432, 0.0, 0x34373a)
	for k in range(5):
		box(ax + 0.06, ay + 0.14 + k * 0.11, 0.446, 0.56, 0.012, 0.014, AC_D)
	box(ax + 0.7, ay + 0.1, 0.41, 0.18, 0.5, 0.024, AC_D)
	box(0.3, 3.64, 0.02, 0.3, 0.22, 0.1, 0xe4e4e0)
	box(0.72, 3.62, 0.02, 0.22, 0.3, 0.09, 0xe4e4e0)
	# the downpipes at the two ends
	drum(Vector3(0.07, -0.4, 0.075), 0.045, 0.045, TOP + 0.4, ZINC, 8)
	drum(Vector3(_ln - 0.07, -0.4, 0.075), 0.045, 0.045, TOP + 0.4, RUST, 8)
	# the south pier: the board of Clara, its letters, and the vent grille under it
	var cb0 := s0 + 0.18
	var cbw := PIER - 0.36
	box(cb0, 2.62, 0.02, cbw, 0.76, 0.1, "negro_c")
	var cm := cb0 + cbw / 2.0
	var big := _text(NAME_S.to_lower(), Vector3(cm - 0.22, 3.02, 0.136), 124, WHITE, 0.0042)
	big.outline_size = 16                  # (thick round white letters)
	big.outline_modulate = big.modulate
	_disco(cm + 0.66, 3.0, 0.165, 0.135, WHITE)          # its mark: a soap bubble (mine)
	_disco(cm + 0.66, 3.0, 0.118, 0.15, "negro_c")
	_disco(cm + 0.715, 3.055, 0.034, 0.165, WHITE)
	signs += 1
	var vx := s0 + 1.2
	box(vx, 1.7, 0.02, 1.1, 0.85, 0.03, 0xd2d2ce)
	var vy := 1.76
	while vy < 2.5:
		box(vx + 0.05, vy, 0.05, 1.0, 0.03, 0.014, 0xb4b4b0)
		vy += 0.07

# ---------------- the low wall, the railings and the gate ----------------
func _verja() -> void:
	home()
	var s0 := _ln - PIER
	for q in [[PIER - 0.02, GATE0], [GATE1, s0 + 0.02]]:
		var a: float = q[0]
		var b: float = q[1]
		box(a, -1.5, -0.2, b - a, 1.5 + ZOC, 0.23, "zocalo")
		box(a - 0.013, ZOC - 0.012, -0.23, b - a + 0.026, 0.05, 0.29, "piedra")
		_lanzas(maxf(a, PIER) + 0.07, minf(b, s0) - 0.07, ZOC + 0.02, -0.085)
	# the gate's threshold, a finger over the ground (the porch's floor follows the ground: you walk in)
	box(GATE0 - 0.02, -1.5, -0.21, GATE1 - GATE0 + 0.04, 1.5 + _gy + 0.025, 0.23, "piedra")

## a run of railings: square bars with a spear each, every other one shorter, and two flat rails
func _lanzas(x0: float, x1: float, y0: float, z: float) -> void:
	var n := maxi(2, int(round((x1 - x0) / 0.125)))
	for k in range(n + 1):
		var x := lerpf(x0, x1, float(k) / n)
		var top := BAR_TOP - (0.17 if k % 2 == 1 else 0.0)
		box(x - 0.008, y0, z - 0.008, 0.016, top - y0, 0.016, IRON)
		drum(Vector3(x, top, z), 0.022, 0.0, 0.09, IRON, 4)
		bars += 1
	for y: float in [y0 + 0.12, BAR_TOP - 0.34]:
		box(x0 - 0.03, y, z - 0.02, x1 - x0 + 0.06, 0.012, 0.04, IRON)

## one leaf of the gate, in the frame it has been given (from its hinge along +x): a sheet below, bars with spears above
func _hoja(w: float) -> void:
	var y0 := _gy + 0.06
	var y1 := BAR_TOP - 0.14
	box(0.0, y0, -0.015, 0.03, y1 - y0, 0.03, IRON)
	box(w - 0.03, y0, -0.015, 0.03, y1 - y0, 0.03, IRON)
	for y: float in [y0, 1.02, y1 - 0.03]:
		box(0.01, y, -0.014, w - 0.02, 0.03, 0.028, IRON)
	box(0.02, y0 + 0.02, -0.002, w - 0.04, 1.03 - y0 - 0.02, 0.004, SHEET)
	var n := 6
	for k in range(n):
		var x := 0.03 + (w - 0.06) * (k + 0.5) / n
		var top := y1 + (0.12 if k % 2 == 0 else 0.0)
		box(x - 0.007, 1.04, -0.007, 0.014, top - 1.04, 0.014, IRON)
		drum(Vector3(x, top, 0.0), 0.02, 0.0, 0.08, IRON, 4)

## the gate's two leaves: folded back into the porch, or drawn across
func _cancela(folded: bool) -> void:
	var w := (GATE1 - GATE0) / 2.0 - 0.01
	var z := -0.085
	if folded:
		face(Vector2(GATE0 + 0.03, z), Vector2(GATE0 + 0.03, z - w))
		_hoja(w)
		face(Vector2(GATE1 - 0.03, z - w), Vector2(GATE1 - 0.03, z))
		_hoja(w)
	else:
		face(Vector2(GATE0, z), Vector2(GATE0 + w, z))
		_hoja(w)
		face(Vector2(GATE1 - w, z), Vector2(GATE1, z))
		_hoja(w)
	home()

# ---------------- the porch ----------------
func _porche() -> void:
	home()
	var s0 := _ln - PIER
	# its floor, its sides, its ceiling
	var n := 10                                         # (its floor follows the ground, a finger over it: no step in)
	for k in range(n):
		var xa := PIER + (s0 - PIER) * k / n
		var xb := PIER + (s0 - PIER) * (k + 1) / n
		var zf := -0.19
		var zb := -PD + 0.26
		quad(Vector3(xa, ground(xa, zf) + 0.015, zf), Vector3(xb, ground(xb, zf) + 0.015, zf), Vector3(xb, ground(xb, zb) + 0.015, zb), Vector3(xa, ground(xa, zb) + 0.015, zb), "suelo", Vector3.UP)
	pieces += n
	# the step of pale stone along its back, under the shops' doors and the house's
	box(PIER + 0.013, -0.4, -PD - 0.02, s0 - PIER - 0.026, 0.4 + PORCH_Y - 0.012, 0.3, "piedra")
	quad(Vector3(PIER, -0.4, -PD), Vector3(PIER, -0.4, -0.34), Vector3(PIER, HEAD, -0.34), Vector3(PIER, HEAD, -PD), "blanco_s", Vector3(1, 0, 0))
	quad(Vector3(s0, -0.4, -PD), Vector3(s0, -0.4, -0.34), Vector3(s0, HEAD, -0.34), Vector3(s0, HEAD, -PD), "blanco_s", Vector3(-1, 0, 0))
	quad(Vector3(PIER, HEAD, -PD), Vector3(s0, HEAD, -PD), Vector3(s0, HEAD, -0.34), Vector3(PIER, HEAD, -0.34), "blanco_s", Vector3(0, -1, 0))
	pieces += 3
	for lx: float in [PIER + 1.9, s0 - 1.9]:
		drum(Vector3(lx, HEAD - 0.05, -PD / 2.0), 0.13, 0.13, 0.07, 0xe9e7df, 10)
	# the two round columns, just behind the railings
	for cx: float in COLS:
		box(cx - 0.21, -0.4, COL_Z - 0.21, 0.42, PORCH_Y + 0.5, 0.42, WHITE)
		drum(Vector3(cx, PORCH_Y + 0.05, COL_Z), COL_R, COL_R * 0.94, HEAD - PORCH_Y - 0.1, WHITE, 14)
		box(cx - 0.2, HEAD - 0.09, COL_Z - 0.2, 0.4, 0.1, 0.4, WHITE)
		columns += 1
	# its back wall, from its north end: the glazed front and the display pane of 50 Grados, the house's arched
	# door, Clara's glass door
	var wide := face(Vector2(PIER, -PD), Vector2(s0, -PD))
	var ga := Rect2(GA0, PORCH_Y, GA1 - GA0, SHOP_HEAD - PORCH_Y)
	var gb := Rect2(GB0, 0.6, GB1 - GB0, SHOP_HEAD - 0.6)
	var hdr := Rect2(HD_X - HD_R, PORCH_Y, 2.0 * HD_R, HD_SPRING + HD_R - PORCH_Y)
	var cd := Rect2(CD0, PORCH_Y, CD1 - CD0, 2.4 - PORCH_Y)
	masonry(0.0, wide, -0.4, HEAD, [ga, gb, hdr, cd], [], "blanco_s", "blanco_s")
	# 50 Grados: a pair of glass doors between two fixed panes, the display pane, the shop behind them
	_marco(ga, -0.14, 0.06, 0.06, ANTH)
	var d0 := (GA0 + GA1) / 2.0 - 0.68
	var d1 := (GA0 + GA1) / 2.0 + 0.68
	for px: float in [d0 - 0.03, d1 - 0.03, (d0 + d1) / 2.0 - 0.025]:
		box(px, PORCH_Y + 0.02, -0.136, 0.055, SHOP_HEAD - PORCH_Y - 0.04, 0.052, ANTH)
	box(GA0 + 0.03, PORCH_Y + 0.03, -0.125, GA1 - GA0 - 0.06, SHOP_HEAD - PORCH_Y - 0.06, 0.012, "vidrio")
	for hx: float in [(d0 + d1) / 2.0 - 0.1, (d0 + d1) / 2.0 + 0.07]:
		box(hx, 1.0, -0.105, 0.03, 0.5, 0.027, 0xc9cbcc)
	_marco(gb, -0.14, 0.06, 0.06, ANTH)
	box(GB0 + 0.03, 0.63, -0.125, GB1 - GB0 - 0.06, SHOP_HEAD - 0.66, 0.012, "vidrio")
	_caja_luz(GA0, GB1, PORCH_Y, SHOP_HEAD, 1.5, 0.3, "dentro_g")
	# (its shelves of folded linen along the back, and a made-up stand behind the display pane)
	for sy: float in [0.55, 1.0, 1.45, 1.9]:
		box(GA0 - 0.25, sy, -1.48, GB1 - GA0 + 0.5, 0.03, 0.36, SHELF)
		var sx := GA0 - 0.2
		var sk := int(sy * 10.0)
		while sx < GB1 + 0.0:
			var tall := 2 + (sk % 3)
			for j in range(tall):
				box(sx + 0.012 * (j % 2), sy + 0.02 + j * 0.07, -1.46 + 0.012 * (j % 2), 0.36 - 0.024 * (j % 2), 0.075, 0.32 - 0.024 * (j % 2), LINEN[(sk + j) % LINEN.size()])
			sx += 0.44
			sk += 1
	box(GB0 + 0.1, 0.45, -0.95, GB1 - GB0 - 0.2, 0.3, 0.55, SHELF)
	for k in range(3):
		ball(Vector3(GB0 + 0.34 + k * 0.34, 0.84, -0.66), 0.17, LINEN[(k * 2 + 1) % LINEN.size()], 0.6, 10, 6)
	box(GA0 + 0.5, SHOP_HEAD + 0.18, 0.02, 1.4, 0.3, 0.03, "rotulo")
	var plate := _text(NAME_N.to_lower(), Vector3(GA0 + 1.2, SHOP_HEAD + 0.33, 0.064), 46, CHAR, 0.004)
	plate.outline_size = 6
	plate.outline_modulate = plate.modulate
	# the house's own door: dark wood under a round arch, an iron grille before it
	spandrels(HD_X, HD_SPRING, HD_R, 0.0, "blanco_s")
	arched(HD_X, PORCH_Y, HD_SPRING, HD_R, -0.26, WOOD_D)
	box(HD_X - 0.012, PORCH_Y, -0.255, 0.024, HD_SPRING + HD_R - PORCH_Y - 0.02, 0.012, 0x2e1d12)
	var nb := 9
	for k in range(1, nb):
		var bx := HD_X - HD_R + 2.0 * HD_R * k / nb
		var dx := bx - HD_X
		var top := HD_SPRING + sqrt(maxf(0.0, HD_R * HD_R - dx * dx)) - 0.02
		box(bx - 0.008, PORCH_Y, -0.078, 0.016, top - PORCH_Y, 0.016, IRON)
	for y: float in [PORCH_Y + 0.12, 1.05, HD_SPRING]:
		box(HD_X - HD_R + 0.01, y, -0.085, 2.0 * HD_R - 0.02, 0.012, 0.03, IRON)
	for k in range(10):
		var a0 := PI * k / 10.0
		var a1 := PI * (k + 1) / 10.0
		bar(Vector3(HD_X + (HD_R - 0.02) * cos(a0), HD_SPRING + (HD_R - 0.02) * sin(a0), -0.07), Vector3(HD_X + (HD_R - 0.02) * cos(a1), HD_SPRING + (HD_R - 0.02) * sin(a1), -0.07), 0.03, 0.014, IRON)
	# Clara: two sliding leaves of glass in a black frame, a poster on one, the shop behind
	_marco(cd, -0.14, 0.07, 0.06, 0x1d1d1f)
	box((CD0 + CD1) / 2.0 - 0.025, PORCH_Y + 0.02, -0.136, 0.05, 2.4 - PORCH_Y - 0.04, 0.052, 0x1d1d1f)
	box(CD0 + 0.03, PORCH_Y + 0.03, -0.125, CD1 - CD0 - 0.06, 2.4 - PORCH_Y - 0.06, 0.012, "vidrio")
	_caja_luz(CD0, CD1, PORCH_Y, 2.4, 1.5, 0.2, "dentro_c")
	for sy: float in [0.5, 0.92, 1.34, 1.76]:
		box(CD0 - 0.17, sy, -1.48, CD1 - CD0 + 0.34, 0.025, 0.3, SHELF)
		var bx2 := CD0 - 0.14
		var bk := int(sy * 10.0)
		while bx2 < CD1 + 0.06:
			box(bx2, sy + 0.015, -1.44, 0.09, 0.24 + 0.04 * (bk % 2), 0.09, BOTTLE[bk % BOTTLE.size()])
			bx2 += 0.125
			bk += 1
	_cartel(CD0 + 0.33, 1.55, 0.36, 0.5, -0.085, YELLOW, INK, [["LEJÍA", 30, 0.12], ["3x2", 58, -0.08]])
	box(CD0 + 0.1, 2.55, 0.02, 1.0, 0.3, 0.03, "negro_c")
	var small := _text(NAME_S.to_lower(), Vector3(CD0 + 0.6, 2.71, 0.064), 48, WHITE, 0.004)
	small.outline_size = 6
	small.outline_modulate = small.modulate
	home()

## 50 Grados shut: the shutters over its glazed front and its display pane
func _cierres_grados() -> void:
	var s0 := _ln - PIER
	face(Vector2(PIER, -PD), Vector2(s0, -PD))
	_persiana(Rect2(GA0 + 0.012, PORCH_Y + 0.012, GA1 - GA0 - 0.024, SHOP_HEAD - PORCH_Y - 0.024), -0.05)
	_persiana(Rect2(GB0 + 0.012, 0.612, GB1 - GB0 - 0.024, SHOP_HEAD - 0.624), -0.05)
	home()
	_persiana(Rect2(WIN0 + 0.012, WIN_Y0 + 0.012, WIN1 - WIN0 - 0.024, WIN_Y1 - WIN_Y0 - 0.024), -0.2)

## Clara shut: the shutter over its door
func _cierre_clara() -> void:
	var s0 := _ln - PIER
	face(Vector2(PIER, -PD), Vector2(s0, -PD))
	_persiana(Rect2(CD0 + 0.012, PORCH_Y + 0.012, CD1 - CD0 - 0.024, 2.4 - PORCH_Y - 0.024), -0.05)
	home()

# ---------------- the two floors of brick ----------------
func _alto() -> void:
	home()
	var holes: Array = []
	for fy: float in [F1, F2]:
		for cx: float in OPEN_X:
			holes.append(Rect2(cx - OW / 2.0, fy, OW, OH))
	masonry(0.0, _ln, G_TOP, TOP, holes, [], "caravista", "caravista")
	box(0.0, G_TOP - 0.03, 0.02, _ln, 0.13, 0.05, "piedra")                   # the moulding where the brick starts
	var drops: Array = [0.0, 0.0, 0.55, 1.0, 1.0, 0.45, 0.0, 0.8]          # how far down each door's blind is (of its height)
	var k := 0
	for fy: float in [F1, F2]:
		for cx: float in OPEN_X:
			_hueco(cx, fy, float(drops[k]))
			k += 1
		for q in BAL_X:
			var a: float = q[0]
			var b: float = q[1]
			_balcon(a, b, fy)

## a balcony door: its frame of pale stone with a little cornice, its joinery of brown wood, its blind
func _hueco(cx: float, fy: float, drop: float) -> void:
	var x0 := cx - OW / 2.0
	box(x0 - JW, fy + 0.02, 0.02, JW, OH, 0.05, "piedra")
	box(x0 + OW, fy + 0.02, 0.02, JW, OH, 0.05, "piedra")
	box(x0 - JW - 0.03, fy + OH, 0.02, OW + 2.0 * JW + 0.06, 0.22, 0.06, "piedra")
	box(x0 - JW - 0.08, fy + OH + 0.2, 0.02, OW + 2.0 * JW + 0.16, 0.05, 0.1, "piedra")
	window(Rect2(x0, fy, OW, OH), WOOD, GLASS, 1)
	if drop > 0.01:
		var d := OH * drop
		box(x0, fy + OH - d, -0.2, OW, d, 0.02, BLIND)
		var y := fy + OH - d + 0.04
		while y < fy + OH - 0.03:
			box(x0, y, -0.18, OW, 0.014, 0.012, BLIND_D)
			y += 0.09
	openings += 1

## the outline of a balcony's floor (x, z) between x0 and x1, `inset` inside its edge: square at the wall, its two
## outer corners rounded
func _planta(x0: float, x1: float, inset: float) -> PackedVector2Array:
	var a := x0 + inset
	var b := x1 - inset
	var p := BAL_OUT - inset
	var r := BAL_R - inset
	var pts := PackedVector2Array([Vector2(a, 0.0)])
	for i in range(5):
		var ang := PI - PI / 2.0 * i / 4.0
		pts.append(Vector2(a + r + r * cos(ang), p - r + r * sin(ang)))
	for i in range(5):
		var ang2 := PI / 2.0 - PI / 2.0 * i / 4.0
		pts.append(Vector2(b - r + r * cos(ang2), p - r + r * sin(ang2)))
	pts.append(Vector2(b, 0.0))
	return pts

## A long balcony with rounded corners: its floor, its thin edge, a soffit that slopes down to the wall with ribs
## under it, and its railing of iron bars, each with a knot.
func _balcon(x0: float, x1: float, fy: float) -> void:
	var pts := _planta(x0, x1, 0.0)
	var mid := Vector2((x0 + x1) / 2.0, BAL_OUT / 2.0)
	flat(pts, fy, LOSA)
	for i in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var d := (b - a).normalized()
		var n := Vector3(d.y, 0.0, -d.x)
		if Vector2(n.x, n.z).dot((a + b) / 2.0 - mid) < 0.0:
			n = -n
		var a1 := Vector3(a.x, fy - BAL_T, a.y)
		var b1 := Vector3(b.x, fy - BAL_T, b.y)
		quad(a1, b1, Vector3(b.x, fy, b.y), Vector3(a.x, fy, a.y), LOSA, n)
		var wa := Vector3(a.x, fy - BAL_DROP, 0.0)
		var wb := Vector3(b.x, fy - BAL_DROP, 0.0)
		if absf(a.x - b.x) < 0.001:                     # (the two cheeks at its ends)
			var far := a1 if a.y > b.y else b1
			tri(Vector3(a.x, fy - BAL_T, 0.0), far, wa, SOFFIT, n)
		else:
			var sn := (b1 - a1).cross(wa - a1).normalized()
			if sn.y > 0.0:
				sn = -sn
			quad(a1, b1, wb, wa, SOFFIT, sn)
	var rx := x0 + 0.3
	while rx < x1 - 0.25:
		bar(Vector3(rx, fy - BAL_DROP - 0.05, 0.03), Vector3(rx, fy - BAL_T - 0.05, BAL_OUT - 0.07), 0.05, 0.05, RIB_C)
		rx += 0.5
	# the railing
	var path := _planta(x0, x1, 0.05)
	var y_top := fy + RAIL
	var carry := 0.0
	for i in range(path.size() - 1):
		var p := Vector3(path[i].x, 0.0, path[i].y)
		var q := Vector3(path[i + 1].x, 0.0, path[i + 1].y)
		bar(p + Vector3(0, y_top, 0), q + Vector3(0, y_top, 0), 0.04, 0.028, IRON)
		bar(p + Vector3(0, y_top - 0.13, 0), q + Vector3(0, y_top - 0.13, 0), 0.016, 0.016, IRON)
		bar(p + Vector3(0, fy + 0.07, 0), q + Vector3(0, fy + 0.07, 0), 0.022, 0.02, IRON)
		var run := p.distance_to(q)
		var at := carry
		while at < run:
			var c := p.lerp(q, at / run)
			box(c.x - 0.007, fy + 0.07, c.z - 0.007, 0.014, RAIL - 0.08, 0.014, IRON)
			box(c.x - 0.016, fy + 0.5, c.z - 0.016, 0.032, 0.05, 0.032, IRON)
			at += 0.115
		carry = at - run
	balconies += 1

# ---------------- the eaves and the roof ----------------
## where the line from `a` to `b` is at the depth z
func _at(a: Vector2, b: Vector2, z: float) -> Vector2:
	if absf(b.y - a.y) < 0.001:
		return Vector2(a.x, z)
	return Vector2(lerpf(a.x, b.x, (z - a.y) / (b.y - a.y)), z)

## The flat behind, the wooden eaves on their brackets over the street, and a range of tiles along the front, hipped
## at both ends (`north`, `south`: where each party wall goes from the front's end).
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
	# the eaves: a board on brackets
	box(0.0, TOP, -0.05, _ln, 0.06, EAVE + 0.05, WOOD_E)
	var n := int(round(_ln / 0.45))
	for k in range(n + 1):
		var x := lerpf(0.06, _ln - 0.06, float(k) / n)
		box(x - 0.035, TOP - 0.13, 0.02, 0.07, 0.14, EAVE - 0.12, WOOD_D)
	box(0.0, TOP + 0.045, EAVE - 0.02, _ln, 0.05, 0.04, WOOD_D)
	# the tiles
	var ze := EAVE + 0.04
	var y0 := TOP + 0.09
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
	for q in [[e0, t0], [b0, t0], [e1, t1], [b1, t1]]:     # (the hips' tiles stop short of the eaves' corners)
		ridge(_v(q[0], y0).lerp(_v(q[1], yr), 0.08), _v(q[1], yr))
	ridge(_v(t0, yr), _v(t1, yr))

# ---------------- their hours ----------------
func _within(hours: Dictionary, day: int, hour: float) -> bool:
	for span in hours.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

## The hours of 50 Grados (proposed, mine, after the real shop's): Monday to Saturday 10-14 and 17-20:30. Always open in Modo Golismeo.
func open_grados(day: int, hour: float) -> bool:
	return golismeo() or _within(GRADOS_HOURS, day, hour)

## The hours of Clara (proposed, mine, after the real shop's): Monday to Saturday 9-14 and 16:30-20:30. Always open in Modo Golismeo.
func open_clara(day: int, hour: float) -> bool:
	return golismeo() or _within(CLARA_HOURS, day, hour)

## open: the shop lit behind its glass; shut: its shutters down, dark. The gate stands open while either is open.
func set_open(grados: bool, clara: bool, keep := false) -> void:
	grados_open = grados
	clara_open = clara
	var gate := grados or clara or keep
	if _gate_solid != null:
		_gate_solid.set_deferred("disabled", gate)
	if _g_shut != null:
		_g_shut.visible = not grados
	if _c_shut != null:
		_c_shut.visible = not clara
	if _gate_open != null:
		_gate_open.visible = gate
	if _gate_shut != null:
		_gate_shut.visible = not gate
	if _mats.has("dentro_g"):
		(_mats["dentro_g"] as StandardMaterial3D).emission_energy_multiplier = 0.2 if grados else 0.012
	if _mats.has("dentro_c"):
		(_mats["dentro_c"] as StandardMaterial3D).emission_energy_multiplier = 0.2 if clara else 0.012

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var g: bool = open_grados(int(game.weekday), float(game.clock))
		var c: bool = open_clara(int(game.weekday), float(game.clock))
		var keep := gate_kept(g, c)
		if g != grados_open or c != clara_open or keep != _kept:
			_kept = keep
			set_open(g, c, keep)

## both shops shut, but you are in the porch: the gate is not drawn on you
func gate_kept(grados: bool, clara: bool) -> bool:
	return not (grados or clara) and inside()

## are you (on foot) in the porch?
func inside() -> bool:
	var game = W.get_parent() if W != null else null
	if game == null or not ("player" in game) or game.player == null:
		return false
	var q := _here(game.player.p)
	return q.x > PIER - 0.1 and q.x < _ln - PIER + 0.1 and q.y < 0.1 and q.y > -PD - 0.1
