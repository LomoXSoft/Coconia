extends "res://scripts/obra.gd"
## The children's playground of the Calle de las Viñas, across the street from the MasAhorro, by the corner with the
## Calle de los Arcos (the user, 5 Dec 2026, with a Street View picture of it: «El parque infantil de enfrente del
## Ahorramás»). Built by hand over the map's lawn there, no rebake; referencias/vinas_parque/. From Street View of
## November 2024 and the IGN's aerial (tools/ign/parque_vinas.jpg). No board or name on it.
##
##   - the enclosure: a long round-ended bed of clipped hedge on a concrete kerb, open at its west end, where a grey
##     steel canopy stands on two posts over a gabion (stones in a wire cage) and a white bench of concrete;
##   - inside, a floor of dark rubber with coral circles and a turquoise patch; a tree in a square planter of stone; a
##     white stone bench by the back hedge; two spring riders and a little seesaw; a play panel; the purple tower with
##     its tunnel, green and yellow posts, a periscope on top, a grey slide and an orange ramp; the A-framed swing with
##     two seats; a young tree in the back hedge;
##   - round it, grey concrete pavers (a drain's grate along the front kerb), bare earth to the west under the big tree
##     the map plants there, two trees in pits, two dark green lamps with flat round heads (lit at night: their own
##     panel only, no shadows), a bin;
##   - behind, the yard's wall: whitewashed, 2.3 m, a coping of tiles; behind it the hall of the yard, white, its
##     parapet coped with tiles too, a dark cable along it.
##
## The east area above was approved («Tiene buena pinta», 5 Dec 2026); then «Haz la otra zona también»: the west
## area, open, from the end of the east's pavers to the corner of the Calle de las Cruces (_west and on, W_*): a low
## wall painted with our own mural in front of the white building, the rubber with reddish circles, an A-framed swing,
## a dome of bars, a big structure (two towers, a bridge under orange arches, a slide, a net, a tube slide), a bed of
## round bushes with a young tree, pavers, two palms, two cypresses, three more trees, two benches of slats, two
## lamps, a bin. And «con niños jugando en el mismo horario que otros parques»: five children in each area on
## plaza.gd's hours, heard while out (_plays and on).
##
## Frame: the map's own (x east, z south), y the world's. The enclosure is laid out in its own frame: O its middle,
## u along it (U, eastwards), v across it (V, to the street).

const O := Vector2(108.2, 429.2)
const U := Vector2(0.98481, 0.17365)            # (10 degrees south of east: the aerial's long axis)
const V := Vector2(-0.17365, 0.98481)
const X_CUT := 86.0                             # the paving stops here to the west (the rest of the strip is the map's lawn)
const LEN0 := -8.0                              # the enclosure's west end (u)
const ARC_U := 3.0                              # its east half-round begins here
const R := 5.0                                  # its half width (and the round's radius)
const KERB := 0.12
const HEDGE := 0.75
const IH := 0.87                                # (KERB + HEDGE: the rubber begins this far in)
const ENTR_N := -3.2                            # the west end is open from here...
const GAB_N := 1.2                              # ...to here; the gabion from here to the front
const L_PAVE := 0.05
const L_EARTH := 0.045
const L_RUBBER := 0.08
const HEDGE_H := 0.95
# the yard's wall: on the north edge of the map's lawn here, (53.9, 401.3) to (122.0, 426.6)
const LINE_A := Vector2(53.9, 401.3)
const LINE_D := Vector2(0.93744, 0.34826)
const WALL_X0 := 89.6
const WALL_X1 := 118.0
const WALL_H := 2.3
const HALL_BACK := 1.28                         # the hall's front stands this far north of the wall (1.2 m square to it)
const HALL_N := 406.0                           # its back (clear of arcos_52's south wing, 405.2)
const HALL_H := 4.9
# what stands inside (u, v)
const TREE_IN := Vector2(-4.85, 1.0)            # the planter's tree (the map had one here: 103.2, 429.6)
const TOWER := Vector2(0.8, -0.3)
const SWING := Vector2(5.2, 0.0)
const LAMPS := [Vector2(-1.5, -5.75), Vector2(3.3, 6.1)]
const BIN := Vector2(3.95, 6.15)
const PAVE_TREES := [[Vector2(96.5, 433.8), 1.0], [Vector2(119.3, 430.2), 0.7]]     # (on the map: in pits)
const BACK_TREE := Vector2(6.6, -2.7)           # the young one in the back hedge (the map had one here: 115.1, 427.7)

# ---- the west play area (the user, 5 Dec 2026: «Haz la otra zona también») ----
# Open, no fence: a low wall painted with a mural (our own drawing: tools/vinas_parque/mural.py) right in front of the
# white building of the corner (arcos_52, whose south side runs along these three points), a rubber floor with
# reddish circles, a bed of round clipped bushes along its south edge, pavers round it all; two fan palms by the wall,
# two cypresses and a big tree to the west, two trees in pits to the east, two lamps, a bin, two benches of slats.
const W_SIDE := [Vector2(54.23, 402.99), Vector2(72.47, 412.13), Vector2(86.86, 417.4)]
const MURAL_X0 := 56.5                          # the wall begins here (to the west, the building's corner is the street's)
const MURAL_H := 2.1
const MURAL_OFF := 0.05                         # its back this far off the building, its face MURAL_OFF + MURAL_T
const MURAL_T := 0.25
const MURAL_PNG := "res://assets/vinas_parque/mural.png"
# the map's lawn reaches into the Calle de las Viñas at its south-west corner: the floors stay north of this line
# (the street's middle line, 4.05 m to the north: its 3.75 half width and a little more)
const W_ROAD := [Vector2(40.9, 412.3), Vector2(49.3, 417.7), Vector2(54.5, 421.1), Vector2(67.8, 428.0), Vector2(76.7, 432.6)]
const W_RUBBER := [Vector2(60.6, 409.2), Vector2(65.0, 409.9), Vector2(69.0, 411.6), Vector2(72.4, 413.2), Vector2(77.8, 415.3),
	Vector2(78.6, 418.5), Vector2(77.6, 422.0), Vector2(73.5, 423.0), Vector2(69.0, 422.4), Vector2(64.0, 421.4), Vector2(60.4, 419.0), Vector2(59.6, 414.0)]
const W_SOUTH := [Vector2(60.4, 419.0), Vector2(64.0, 421.4), Vector2(69.0, 422.4), Vector2(73.5, 423.0), Vector2(77.6, 422.0)]
const W_SPOTS := [[Vector2(61.9, 417.0), 0.6], [Vector2(65.6, 416.4), 0.7], [Vector2(70.2, 420.5), 0.8], [Vector2(76.3, 418.8), 0.7]]
const W_SWING := Vector2(63.6, 413.4)
const W_DIR1 := Vector2(0.89385, 0.44834)       # (along the building's first stretch)
const W_DIR2 := Vector2(0.93897, 0.34396)       # (along its second)
const W_DOME := Vector2(67.4, 418.7)
const W_BIG := Vector2(72.4, 416.7)             # the big structure: two towers and a bridge, along W_DIR2
const W_PALMS := [Vector2(57.6, 406.7), Vector2(60.0, 407.7)]
const W_CYPRESSES := [Vector2(54.4, 410.0), Vector2(54.3, 413.0)]
const W_BIG_TREE := Vector2(55.8, 418.0)
const W_PIT_TREES := [Vector2(79.9, 421.9), Vector2(81.5, 428.3)]
const W_LAMPS := [Vector2(62.4, 423.9), Vector2(75.6, 426.4)]
const W_BIN := Vector2(76.7, 426.8)
const W_BENCHES := [[Vector2(57.9, 415.8), Vector2(1, 0)], [Vector2(80.9, 418.4), Vector2(-1, 0)]]
const W_EARTH_LIFT := 0.09                      # the bed's earth, inside its kerb

# ---- children at play (the user, 5 Dec 2026: «con niños jugando en el mismo horario que otros parques») ----
# Five in each area, on plaza.gd's hours (_play_time): out at the weekend while it is light, from Monday to Friday from
# the afternoon until dark, never in the rain; they come and go only while nobody is looking. They stand about, hop, run
# from one spot of the rubber to another, ride the spring riders and sit on the swings; they are heard while out.
const KIDS_PER := 5
const KID_LOOK := 3.0
const RIDER_UP := 0.42
const SEAT_UP := 0.3
const KID_FAR := 90.0
const KID_SOUND := "res://assets/audio/ninos_jugando.ogg"
const KID_DB := -3.0
const KID_HEARD := 55.0

const PURPLE := 0x6b4fa8
const LIME := 0x7cc242
const YELLOW := 0xe5c43a
const ORANGE := 0xe0702a
const STEEL := 0x878d93
const SWING_COL := 0xc9ccd0
const CORAL := 0xd9706a
const TURQ := 0x3fb3a3
const LAMP_GREEN := 0x2e4636
const BIN_GREY := 0x9a9ea2
const TILE := 0xa95f3e
const TILE_D := 0x8e4f34

var fits := false                   # the map's lawn is where it was
var area := PackedVector2Array()    # that lawn
var outline := PackedVector2Array() # the enclosure's outer edge (on the map)
var rubber := PackedVector2Array()  # its rubber floor (on the map)
var paved := 0.0                    # square metres of pavers, earth and rubber laid
var floor_decks: Array = []         # where people walk: on these floors, not into them
var hedges := 0
var toys := 0
var lamps := 0
var trees := 0
var felled := 0
var walls := 0
var lamp_lit := false
var _lit: Node3D
var _lamp_spots: Array = []             # where the lamps' night panels go (on the map, y the world's)
# the frame _p and _enc build in: the enclosure's (O, U, V), or one of the west area's pieces, or the map's own
var fo := O
var fu := U
var fv := V
# the west area
var west := PackedVector2Array()        # its floors' outline (the lawn west of X_CUT, south of the mural, clear of the street)
var w_rubber := PackedVector2Array()
var w_bed := PackedVector2Array()
var w_decks_from := 0                   # floor_decks from here on are the west area's
var murals := 0
var mural_ok := false                   # the mural's picture was there to paint it
var palms := 0
var w_toys := 0
var _blocked: Array = []                # [map middle, half size, turn] of each solid: no child stands there
# the children
var _G = null
var plays: Array = []                   # per area: {name, rubber, c, r, free, riders, seats, gate, kids, out, snd}
var _kid_t := 0.0
var _hold := 0.0                        # (the self-test sent them: the clock leaves them be a while)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"adoquin":          # the grey concrete pavers
			m = W._tmat(0xa3a19c, "pavement", 0.6)
		"tierra":           # the bare earth under the big tree
			m = W._tmat(0x9a7a58, "earth", 2.0)
		"caucho":           # the rubber floor
			m = W._tmat(0x3e3838, "asphalt", 2.0)
		"coral":
			m = W._tmat(CORAL, "asphalt", 2.0)
		"turquesa":
			m = W._tmat(TURQ, "asphalt", 2.0)
		"seto":             # the clipped hedges
			m = W._tmat(0x4a6a36, "leaf", 0.7)
		"hoja":
			m = W._tmat(0x6a9444, "leaf", 1.4)
		"bordillo":
			m = Tex.mat("granular_concrete", Color(0.84, 0.83, 0.8))
		"granito":          # the planter, the stone bench
			m = Tex.mat("granite_tile_03@1.8", Color(0.92, 0.91, 0.88))
		"gavion":           # the stones in the cage
			m = Tex.mat("stone_wall", Color(0.82, 0.8, 0.76))
		"mural":            # the painted face of the west area's wall
			var mm := StandardMaterial3D.new()
			var tex: Texture2D = load(MURAL_PNG) if ResourceLoader.exists(MURAL_PNG) else null
			mural_ok = tex != null
			if tex != null:
				mm.albedo_texture = tex
				mm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			else:
				mm.albedo_color = Color(0.94, 0.93, 0.9)
			mm.roughness = 0.92
			m = mm
		"palma":            # the palms' fans, seen from both sides
			var pm: StandardMaterial3D = (W._tmat(0x587a3a, "leaf", 0.6) as StandardMaterial3D).duplicate()
			pm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = pm
		"tronco":           # the palms' trunks
			m = W._tmat(0x7a6650, "earth", 0.8)
		"cipres":
			m = W._tmat(0x2f4a2a, "leaf", 1.2)
		"listones":         # the benches' slats
			m = W._tmat(0x8a5f3a, "wood", 0.5)
		"luz":              # the lamps' panels at night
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

## a spot of the enclosure's frame, on the map
func _p(u: float, v: float) -> Vector2:
	return fo + fu * u + fv * v

func _g(q: Vector2) -> float:
	return MapData.height(q)

## build in the frame being used (the enclosure's, unless _frame chose another; local y is the world's)
func _enc() -> void:
	_xf = Transform3D(Basis(Vector3(fu.x, 0, fu.y), Vector3.UP, Vector3(fv.x, 0, fv.y)), Vector3(fo.x, 0, fo.y))

## a frame of its own at o on the map, u along `along`, v to its right (seen from above: the map's z is south)
func _frame(o: Vector2, along: Vector2) -> void:
	fo = o
	fu = along.normalized()
	fv = Vector2(-fu.y, fu.x)

## back to the enclosure's frame
func _east() -> void:
	fo = O
	fu = U
	fv = V

## the map's own frame
func _map() -> void:
	_frame(Vector2.ZERO, Vector2(1, 0))

## a polygon of the enclosure's frame, on the map, anticlockwise
func _wpoly(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Vector2 in pts:
		out.append(_p(q.x, q.y))
	if Geometry2D.is_polygon_clockwise(out):
		out.reverse()
	return out

func build(world) -> void:
	W = world
	level = 0.0
	W.add_child(self)
	for a in MapData.areas:
		var ap: Array = a["p"]
		var pts := PackedVector2Array()
		for i in range(0, ap.size(), 2):
			pts.append(Vector2(ap[i], ap[i + 1]))
		if Geometry2D.is_point_in_polygon(O, pts):
			area = pts
	fits = area.size() >= 3 and Geometry2D.is_point_in_polygon(_p(LEN0 - 2.0, 0.0), area)
	if not fits:
		return
	if Geometry2D.is_polygon_clockwise(area):
		area.reverse()
	_outline()
	_clear_map_trees()
	_floors()
	_kerbs_and_hedges()
	_canopy()
	_inside()
	_tower()
	_swing()
	for lp: Vector2 in LAMPS:
		_lamp(lp)
	_bin(BIN)
	for t: Array in PAVE_TREES:
		_tree(t[0], 4.8 * float(t[1]), 1.6 * float(t[1]), true)
	_tree(_p(BACK_TREE.x, BACK_TREE.y), 3.2, 1.0, false)
	_yard_wall()
	_hall()
	_west()
	_east()
	home()
	_commit()
	# the lamps' panels at night: a node of their own, shown by the clock
	_lit = Node3D.new()
	_lit.name = "Farolas encendidas"
	add_child(_lit)
	home()
	for i in range(_lamp_spots.size()):
		var pn: Vector3 = _lamp_spots[i]
		drum(pn, 0.24, 0.24, 0.006, "luz", 16)
	_commit_merged(_lit)
	set_lit(false)
	MapData.decks = floor_decks + MapData.decks       # (a new array: MapData indexes its decks again)
	_plays()

# ---------------- the plan ----------------
func _outline() -> void:
	var pts: Array = [Vector2(LEN0, -R)]
	for k in range(17):
		var a := -PI / 2.0 + PI * k / 16.0
		pts.append(Vector2(ARC_U + cos(a) * R, sin(a) * R))
	pts.append(Vector2(LEN0, R))
	outline = _wpoly(pts)
	var rp: Array = [Vector2(LEN0 + IH, -R + IH)]
	for k in range(17):
		var a := -PI / 2.0 + PI * k / 16.0
		rp.append(Vector2(ARC_U + cos(a) * (R - IH), sin(a) * (R - IH)))
	rp.append_array([Vector2(LEN0, R - IH), Vector2(LEN0, ENTR_N), Vector2(LEN0 + IH, ENTR_N)])
	rubber = _wpoly(rp)

## the map's own trees inside the enclosure go (it plants its own)
func _clear_map_trees() -> void:
	var grown := Geometry2D.offset_polygon(outline, 0.5)
	for i in range(W.tree_info.size()):
		var t: Dictionary = W.tree_info[i]
		if t["down"]:
			continue
		for gp: PackedVector2Array in grown:
			if Geometry2D.is_point_in_polygon(t["p"], gp):
				W.fell_tree(i)
				felled += 1
				break

# ---------------- the floors ----------------
func _floors() -> void:
	var west := _wpoly([Vector2(-80, -80), Vector2(LEN0, -80), Vector2(LEN0, R), Vector2(-80, R)])      # the earth: west of the enclosure, north of the front's line
	var cut := PackedVector2Array([Vector2(X_CUT, 300), Vector2(260, 300), Vector2(260, 560), Vector2(X_CUT, 560)])
	for half: Array in [[-80.0, 0.0], [0.0, 80.0]]:      # (in two halves along the enclosure's axis: taking it out of either leaves no hole)
		var hp := _wpoly([Vector2(-80, half[0]), Vector2(80, half[0]), Vector2(80, half[1]), Vector2(-80, half[1])])
		for piece: PackedVector2Array in _outer(Geometry2D.intersect_polygons(area, cut)):
			for part: PackedVector2Array in _outer(Geometry2D.intersect_polygons(piece, hp)):
				for rest: PackedVector2Array in _outer(Geometry2D.clip_polygons(part, outline)):
					for e: PackedVector2Array in _outer(Geometry2D.intersect_polygons(rest, west)):
						_lay(e, L_EARTH, "tierra")
					for pv: PackedVector2Array in _outer(Geometry2D.clip_polygons(rest, west)):
						_lay(pv, L_PAVE, "adoquin")
	# the rubber, with its coloured patches let into it (cut in strips through each patch's middle: none is a hole)
	var spots: Array = [[Vector2(SWING.x - 0.6, 0.0), 0.9, "coral"], [Vector2(SWING.x + 0.6, 0.0), 0.9, "coral"], [Vector2(TOWER.x + 1.4, 2.2), 0.8, "turquesa"], [Vector2(-1.2, 2.6), 0.7, "coral"]]
	var discs: Array = []
	var cuts: Array = [-80.0, 80.0]
	for c: Array in spots:
		var cc: Vector2 = c[0]
		var pts: Array = []
		for k in range(20):
			pts.append(cc + Vector2(cos(TAU * k / 20.0), sin(TAU * k / 20.0)) * float(c[1]))
		discs.append(_wpoly(pts))
		cuts.append(cc.x)
	cuts.sort()
	for i in range(cuts.size() - 1):
		var strip := _wpoly([Vector2(cuts[i], -80), Vector2(cuts[i + 1], -80), Vector2(cuts[i + 1], 80), Vector2(cuts[i], 80)])
		var bits: Array = _outer(Geometry2D.intersect_polygons(rubber, strip))
		for dsc: PackedVector2Array in discs:
			var left: Array = []
			for bt: PackedVector2Array in bits:
				left.append_array(_outer(Geometry2D.clip_polygons(bt, dsc)))
			bits = left
		for bt: PackedVector2Array in bits:
			_lay(bt, L_RUBBER, "caucho")
		for j in range(discs.size()):
			for bt: PackedVector2Array in _outer(Geometry2D.intersect_polygons(strip, discs[j])):
				var own: Array = _outer(Geometry2D.intersect_polygons(bt, rubber))
				for k2 in range(j):                       # (where two patches overlap, the first keeps it)
					var left2: Array = []
					for ow: PackedVector2Array in own:
						left2.append_array(_outer(Geometry2D.clip_polygons(ow, discs[k2])))
					own = left2
				for ow: PackedVector2Array in own:
					_lay(ow, L_RUBBER, spots[j][2])
	# its west edge, a step up from the earth
	_enc()
	var ga := _g(_p(LEN0, ENTR_N))
	var gb := _g(_p(LEN0, R - IH))
	quad(Vector3(LEN0, gb + L_EARTH, R - IH), Vector3(LEN0, ga + L_EARTH, ENTR_N), Vector3(LEN0, ga + L_RUBBER, ENTR_N), Vector3(LEN0, gb + L_RUBBER, R - IH), "caucho", Vector3(-1, 0, 0))
	home()
	# the drain's grate along the front kerb
	_enc()
	for k in range(int((ARC_U - LEN0) / 0.5)):
		var u0 := LEN0 + 0.6 + k * 0.5
		if u0 + 0.45 > ARC_U + 0.5:
			break
		var g0 := _g(_p(u0, R + 0.2)) + L_PAVE + 0.005
		box(u0, g0 - 0.004, R + 0.12, 0.46, 0.006, 0.16, 0x4a4a4c)
	home()

func _outer(polys: Array) -> Array:
	var out: Array = []
	for p: PackedVector2Array in polys:
		if p.size() >= 3 and not Geometry2D.is_polygon_clockwise(p):
			out.append(p)
	return out

## a flat piece of this outline (on the map) laid `lift` over the ground, cut along the relief's facets so it lies on
## it exactly; each piece is a floor people walk on (MapData.decks: the facet's own slope)
func _lay(wpoly: PackedVector2Array, lift: float, key, deck := true) -> void:
	if wpoly.size() < 3:
		return
	pieces += 1
	if Geometry2D.is_polygon_clockwise(wpoly):
		wpoly.reverse()
	var bx := Rect2(wpoly[0], Vector2.ZERO)
	for q in wpoly:
		bx = bx.expand(q)
	var gg: float = MapData.rg
	for i in range(int(floor((bx.position.x - MapData.rx0) / gg)), int(floor((bx.end.x - MapData.rx0) / gg)) + 1):
		for j in range(int(floor((bx.position.y - MapData.rz0) / gg)), int(floor((bx.end.y - MapData.rz0) / gg)) + 1):
			var cell := Vector2(MapData.rx0 + i * gg, MapData.rz0 + j * gg)
			for facet: PackedVector2Array in [PackedVector2Array([cell, cell + Vector2(gg, 0), cell + Vector2(gg, gg)]), PackedVector2Array([cell, cell + Vector2(gg, gg), cell + Vector2(0, gg)])]:
				if Geometry2D.is_polygon_clockwise(facet):
					facet.reverse()
				# the facet's plane: h = ha + grad . (p - a)
				var mid := (facet[0] + facet[1] + facet[2]) / 3.0
				var fa: Vector2 = facet[0].lerp(mid, 0.01)          # (three spots just inside it: the plane through them is the facet's)
				var fb: Vector2 = facet[1].lerp(mid, 0.01)
				var fc: Vector2 = facet[2].lerp(mid, 0.01)
				var e1: Vector2 = fb - fa
				var e2: Vector2 = fc - fa
				var ha := _g(fa)
				var h1 := _g(fb) - ha
				var h2 := _g(fc) - ha
				var det := e1.x * e2.y - e1.y * e2.x
				if absf(det) < 1e-6:
					continue
				var grad := Vector2((h1 * e2.y - h2 * e1.y) / det, (e1.x * h2 - e2.x * h1) / det)
				for piece: PackedVector2Array in Geometry2D.intersect_polygons(wpoly, facet):
					if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
						continue
					var idx := Geometry2D.triangulate_polygon(piece)
					var cen := Vector2.ZERO
					var got := 0.0
					var big := 0.0
					var inside := Vector2.ZERO          # (a bent sliver's middle can fall outside it: then its biggest triangle's)
					for t in range(0, idx.size(), 3):
						var p0: Vector2 = piece[idx[t]]
						var p1: Vector2 = piece[idx[t + 1]]
						var p2: Vector2 = piece[idx[t + 2]]
						var y0 := ha + grad.dot(p0 - fa) + lift
						var y1 := ha + grad.dot(p1 - fa) + lift
						var y2 := ha + grad.dot(p2 - fa) + lift
						tri(Vector3(p0.x, y0, p0.y), Vector3(p1.x, y1, p1.y), Vector3(p2.x, y2, p2.y), key, Vector3.UP)
						var ar := absf((p1 - p0).cross(p2 - p0)) / 2.0
						got += ar
						cen += (p0 + p1 + p2) / 3.0 * ar
						if ar > big:
							big = ar
							inside = (p0 + p1 + p2) / 3.0
					if got <= 0.0:
						continue
					paved += got
					if deck:
						cen /= got
						if not Geometry2D.is_point_in_polygon(cen, piece):
							cen = inside
						var r2 := 0.0
						for q in piece:
							r2 = maxf(r2, cen.distance_squared_to(q))
						floor_decks.append({"o": cen, "poly": piece, "r2": r2 + 0.5, "top": ha + grad.dot(cen - fa) + lift, "grad": grad})

# ---------------- kerbs, hedges, the canopy ----------------
## the hedge's middle line and the kerb's, round the enclosure from its west end at the back to the canopy at the front
func _path(inset: float, from_v: float) -> Array:
	var pts: Array = [Vector2(LEN0 + inset, from_v), Vector2(LEN0 + inset, -R + inset)]
	for k in range(17):
		var a := -PI / 2.0 + PI * k / 16.0
		pts.append(Vector2(ARC_U + cos(a) * (R - inset), sin(a) * (R - inset)))
	pts.append(Vector2(LEN0 + 0.45, R - inset))
	return pts

func _kerbs_and_hedges() -> void:
	_enc()
	var kp := _path(KERB / 2.0, ENTR_N)
	kp[kp.size() - 1] = Vector2(LEN0, R - KERB / 2.0)
	_strip(kp, KERB, L_PAVE - 0.1, 0.12, "bordillo", false)
	var hp := _path(KERB + HEDGE / 2.0, ENTR_N)
	hp[hp.size() - 1] = Vector2(LEN0 + 0.02, R - KERB - HEDGE / 2.0)
	_strip(hp, HEDGE, 0.0, HEDGE_H, "seto", true)
	home()

## a band of width w along these points (the enclosure's frame), mitred where it turns, from y0 over the pavers' top
## to `tall` over it; its two ends closed; a solid along each stretch for the hedges
func _strip(pts: Array, w: float, y0: float, tall: float, key, solid_too: bool, closed := false) -> void:
	var n := pts.size()
	var offs: Array = []
	for i in range(n):
		var a: Vector2 = pts[(i - 1 + n) % n] if closed else pts[maxi(i - 1, 0)]
		var b: Vector2 = pts[(i + 1) % n] if closed else pts[mini(i + 1, n - 1)]
		var c: Vector2 = pts[i]
		var d0 := (c - a).normalized() if (i > 0 or closed) else (b - c).normalized()
		var d1 := (b - c).normalized() if (i < n - 1 or closed) else d0
		var n0 := Vector2(-d0.y, d0.x)
		var n1 := Vector2(-d1.y, d1.x)
		var m := (n0 + n1).normalized()
		var k := maxf(0.5, m.dot(n1))
		offs.append(m * (w / 2.0) / k)
	var lo: Array = []
	var hi: Array = []
	for i in range(n):
		var c: Vector2 = pts[i]
		var g := _g(_p(c.x, c.y)) + L_PAVE
		lo.append(g + y0 - 0.05)
		hi.append(g + tall)
	for i in range(n if closed else n - 1):
		var j := (i + 1) % n
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[j]
		var oa: Vector2 = offs[i]
		var ob: Vector2 = offs[j]
		var la := float(lo[i])
		var lb := float(lo[j])
		var ta := float(hi[i])
		var tb := float(hi[j])
		var al := a + oa
		var ar := a - oa
		var bl := b + ob
		var br := b - ob
		quad(Vector3(al.x, ta, al.y), Vector3(bl.x, tb, bl.y), Vector3(br.x, tb, br.y), Vector3(ar.x, ta, ar.y), key, Vector3.UP)
		var nl := Vector3(oa.x + ob.x, 0, oa.y + ob.y).normalized()
		quad(Vector3(al.x, la, al.y), Vector3(bl.x, lb, bl.y), Vector3(bl.x, tb, bl.y), Vector3(al.x, ta, al.y), key, nl)
		quad(Vector3(br.x, lb, br.y), Vector3(ar.x, la, ar.y), Vector3(ar.x, ta, ar.y), Vector3(br.x, tb, br.y), key, -nl)
		pieces += 1
		if solid_too:
			var mm := (a + b) / 2.0
			var wm := _p(mm.x, mm.y)
			var wd := _p(b.x, b.y) - _p(a.x, a.y)
			solid_world(Vector3(wm.x, _g(wm) + 0.6, wm.y), Vector3(a.distance_to(b) + 0.05, 1.2, w), atan2(-wd.y, wd.x))
			yard.append(wm)
			hedges += 1
	if closed:
		return
	for e: Array in [[0, 1], [n - 1, n - 2]]:            # (its two ends)
		var c: Vector2 = pts[e[0]]
		var o: Vector2 = offs[e[0]]
		var away: Vector2 = (c - (pts[e[1]] as Vector2)).normalized()
		var l := c + o
		var r := c - o
		var y0e := float(lo[e[0]])
		var y1e := float(hi[e[0]])
		quad(Vector3(l.x, y0e, l.y), Vector3(r.x, y0e, r.y), Vector3(r.x, y1e, r.y), Vector3(l.x, y1e, l.y), key, Vector3(away.x, 0, away.y))

## a solid given on the map (this place's transform is the identity)
func solid_world(mid: Vector3, size: Vector3, turn: float) -> void:
	solid(mid, size, turn)
	_blocked.append([Vector2(mid.x, mid.z), Vector2(size.x, size.z) / 2.0, turn])

## the grey steel canopy over the gabion at the west end, and the white bench beside it
func _canopy() -> void:
	_enc()
	var p1 := Vector2(LEN0 + 0.2, R - IH - 0.1)
	var p2 := Vector2(LEN0 + 0.2, GAB_N - 0.12)
	var g1 := _g(_p(p1.x, p1.y)) + L_RUBBER
	var g2 := _g(_p(p2.x, p2.y)) + L_RUBBER
	var top := maxf(g1, g2) + 2.75
	for pp: Array in [[p1, g1], [p2, g2]]:
		var pq: Vector2 = pp[0]
		box(pq.x - 0.07, float(pp[1]) - 0.1, pq.y - 0.07, 0.14, top - float(pp[1]) + 0.1, 0.14, STEEL)
	# the gabion between them
	var gg := minf(g1, g2)
	var gy0 := gg - 0.05
	box(LEN0 + 0.02, gy0, GAB_N, 0.36, 1.2, (R - IH) - GAB_N, "gavion")
	for yy: float in [gy0 + 1.2, gy0 + 0.6]:
		box(LEN0 + 0.0, yy - 0.01, GAB_N - 0.01, 0.4, 0.02, (R - IH) - GAB_N + 0.02, 0x9aa0a6)
	for vv: float in [GAB_N, (GAB_N + R - 0.62) / 2.0, R - IH]:
		box(LEN0 + 0.0, gy0, vv - 0.01, 0.4, 1.21, 0.02, 0x9aa0a6)
	# the roof: a plate rising to the east, two beams under it
	var u0 := LEN0 - 0.15
	var u1 := LEN0 + 2.6
	var rise := 0.35
	var v0 := GAB_N - 0.4
	var v1 := R - 0.1
	for vb: float in [p2.y, p1.y]:
		bar(Vector3(u0, top - 0.06, vb), Vector3(u1, top + rise - 0.06, vb), 0.1, 0.12, STEEL)
	var t0 := Vector3(u0, top + 0.06, v0)
	var t1 := Vector3(u1, top + rise + 0.06, v0)
	var t2 := Vector3(u1, top + rise + 0.06, v1)
	var t3 := Vector3(u0, top + 0.06, v1)
	var dn := Vector3(0, -0.05, 0)
	quad(t0, t1, t2, t3, STEEL, Vector3(-rise, u1 - u0, 0).normalized())
	quad(t3 + dn, t2 + dn, t1 + dn, t0 + dn, 0x6f757b, Vector3(rise, -(u1 - u0), 0).normalized())
	for e: Array in [[t0, t1, Vector3(0, 0, -1)], [t2, t3, Vector3(0, 0, 1)], [t3, t0, Vector3(-1, 0, 0)], [t1, t2, Vector3(1, 0, 0)]]:
		var ea: Vector3 = e[0]
		var eb: Vector3 = e[1]
		quad(ea + dn, eb + dn, eb, ea, STEEL, e[2])
	var sm := _p(LEN0 + 0.2, (GAB_N + R - 0.62) / 2.0)
	solid_world(Vector3(sm.x, gg + 0.6, sm.y), Vector3(0.4, 1.3, (R - IH) - GAB_N), atan2(-U.y, U.x))
	for pq: Vector2 in [p1, p2]:
		var wq := _p(pq.x, pq.y)
		solid_world(Vector3(wq.x, gg + 1.4, wq.y), Vector3(0.16, 2.8, 0.16), 0.0)
		yard.append(wq)
	# the white concrete bench west of the gabion (on the earth)
	var bu := LEN0 - 1.4
	var gbch := _g(_p(bu, 2.7)) + L_EARTH
	box(bu, gbch - 0.05, 1.6, 0.5, 0.5, 2.2, "bordillo")
	var bw := _p(bu + 0.25, 2.7)
	solid_world(Vector3(bw.x, gbch + 0.25, bw.y), Vector3(0.5, 0.5, 2.2), atan2(-U.y, U.x))
	yard.append(bw)
	toys += 1
	home()

# ---------------- inside ----------------
func _inside() -> void:
	_enc()
	# the tree in its square planter of stone
	var tp := TREE_IN
	var gt := _g(_p(tp.x, tp.y)) + L_RUBBER
	var s := 0.85
	for side: Array in [[-s, -s, 2 * s, 0.18], [-s, s - 0.18, 2 * s, 0.18], [-s, -s + 0.18, 0.18, 2 * s - 0.36], [s - 0.18, -s + 0.18, 0.18, 2 * s - 0.36]]:
		box(tp.x + float(side[0]), gt - 0.05, tp.y + float(side[1]), float(side[2]), 0.47, float(side[3]), "granito")
	box(tp.x - s + 0.18, gt + 0.28, tp.y - s + 0.18, 2 * s - 0.36, 0.02, 2 * s - 0.36, "tierra")
	var pw := _p(tp.x, tp.y)
	solid_world(Vector3(pw.x, gt + 0.22, pw.y), Vector3(2 * s, 0.5, 2 * s), atan2(-U.y, U.x))
	home()
	_tree(pw, 5.6, 1.9, false, gt + 0.3)
	_enc()
	# the white stone bench by the back hedge
	var bu := -5.6
	var bv := -R + IH + 0.05
	var gb := _g(_p(bu, bv)) + L_RUBBER
	box(bu - 0.9, gb - 0.03, bv, 1.8, 0.45, 0.5, "granito")
	var bw := _p(bu, bv + 0.25)
	solid_world(Vector3(bw.x, gb + 0.22, bw.y), Vector3(1.8, 0.48, 0.5), atan2(-U.y, U.x))
	# two spring riders
	for r: Array in [[Vector2(-6.7, -0.8), ORANGE, 0xc8352a], [Vector2(-2.9, -2.6), 0x2f6fb5, ORANGE]]:
		_rider(r[0], r[1], r[2])
	# the little seesaw before the planter
	var su := Vector2(-4.4, 2.9)
	var gs := _g(_p(su.x, su.y)) + L_RUBBER
	box(su.x - 0.12, gs - 0.02, su.y - 0.12, 0.24, 0.32, 0.24, 0x55595e)
	var sa := Vector3(su.x - 1.1, gs + 0.12, su.y)
	var sb := Vector3(su.x + 1.1, gs + 0.5, su.y)
	bar(sa, sb, 0.26, 0.05, ORANGE)
	for e: Vector3 in [sa, sb]:
		var hx := 0.25 if e.x > su.x else -0.25
		bar(e - Vector3(hx, 0, 0), e - Vector3(hx, -0.28, 0), 0.04, 0.04, 0xc8352a)
	var sw := _p(su.x, su.y)
	solid_world(Vector3(sw.x, gs + 0.3, sw.y), Vector3(2.2, 0.6, 0.3), atan2(-U.y, U.x))
	toys += 1
	# the play panel (beads on bars in a frame)
	var pu := Vector2(-1.6, -1.7)
	var gpnl := _g(_p(pu.x, pu.y)) + L_RUBBER
	for x: float in [-0.6, 0.6]:
		box(pu.x + x - 0.05, gpnl - 0.05, pu.y - 0.05, 0.1, 1.25, 0.1, LIME)
	box(pu.x - 0.62, gpnl + 1.12, pu.y - 0.065, 1.24, 0.11, 0.13, YELLOW)
	box(pu.x - 0.55, gpnl + 0.25, pu.y - 0.02, 1.1, 0.75, 0.04, 0x2a2d33)
	for k in range(4):
		var yb := gpnl + 0.38 + k * 0.17
		bar(Vector3(pu.x - 0.55, yb, pu.y + 0.04), Vector3(pu.x + 0.55, yb, pu.y + 0.04), 0.02, 0.02, 0xbfc3c7)
		for j in range(5):
			ball(Vector3(pu.x - 0.4 + j * 0.2 + 0.05 * (k % 2), yb, pu.y + 0.04), 0.06, [CORAL, YELLOW, TURQ, ORANGE, LIME][(j + k) % 5], 1.0, 8, 4)
	var pnw := _p(pu.x, pu.y)
	solid_world(Vector3(pnw.x, gpnl + 0.6, pnw.y), Vector3(1.3, 1.2, 0.2), atan2(-U.y, U.x))
	toys += 1
	home()

## a spring rider: a coil on a plate, a body, a head, the handles
func _rider(at: Vector2, body_col: int, trim: int) -> void:
	var g := _g(_p(at.x, at.y)) + L_RUBBER
	box(at.x - 0.2, g - 0.01, at.y - 0.2, 0.4, 0.02, 0.4, 0x55595e)
	for k in range(6):
		drum(Vector3(at.x, g + 0.03 + k * 0.07, at.y), 0.11, 0.11, 0.025, 0x3a3d42, 10)
	box(at.x - 0.42, g + 0.42, at.y - 0.13, 0.84, 0.3, 0.26, body_col)
	box(at.x - 0.18, g + 0.72, at.y - 0.15, 0.36, 0.06, 0.3, trim)
	ball(Vector3(at.x + 0.42, g + 0.88, at.y), 0.17, body_col, 1.0, 10, 6)
	bar(Vector3(at.x + 0.22, g + 0.92, at.y - 0.18), Vector3(at.x + 0.22, g + 0.92, at.y + 0.18), 0.03, 0.03, trim)
	var w := _p(at.x, at.y)
	solid_world(Vector3(w.x, g + 0.5, w.y), Vector3(0.9, 1.0, 0.35), atan2(-U.y, U.x))
	toys += 1

## the purple tower: four posts, its deck, a tunnel, a periscope on top, a slide and a ramp
func _tower() -> void:
	_enc()
	var c := TOWER
	var g := _g(_p(c.x, c.y)) + L_RUBBER
	var h := 0.7
	var deck := g + 1.0
	var k := 0
	for dx: float in [-h, h]:
		for dz: float in [-h, h]:
			box(c.x + dx - 0.05, g - 0.05, c.y + dz - 0.05, 0.1, 2.75, 0.1, LIME if k % 2 == 0 else YELLOW)
			ball(Vector3(c.x + dx, g + 2.75, c.y + dz), 0.08, YELLOW if k % 2 == 0 else LIME, 1.0, 8, 4)
			k += 1
	box(c.x - h + 0.05, deck - 0.06, c.y - h + 0.05, 2 * h - 0.1, 0.06, 2 * h - 0.1, 0x8a8f94)
	box(c.x - h + 0.05, g + 0.1, c.y - h + 0.02, 2 * h - 0.1, 0.8, 0.04, PURPLE)          # (under the deck, to the back)
	box(c.x - h + 0.02, g + 0.1, c.y - h + 0.05, 0.04, 0.8, 2 * h - 0.1, PURPLE)
	box(c.x - h + 0.05, deck + 0.0, c.y - h + 0.02, 2 * h - 0.1, 0.75, 0.04, PURPLE)       # (round the deck, back and west)
	box(c.x - h + 0.02, deck + 0.0, c.y - h + 0.05, 0.04, 0.75, 2 * h - 0.1, PURPLE)
	box(c.x - h + 0.05, deck + 0.75, c.y - h + 0.0, 2 * h - 0.1, 0.06, 0.08, YELLOW)
	box(c.x - h + 0.0, deck + 0.75, c.y - h + 0.05, 0.08, 0.06, 2 * h - 0.1, YELLOW)
	# the tunnel over the deck, across it (its mouth to the street)
	var keep := _xf
	_xf = keep * Transform3D(Basis(Vector3(1, 0, 0), PI / 2.0), Vector3(c.x - 0.27, deck + 0.52, c.y - h - 0.1))
	drum(Vector3.ZERO, 0.42, 0.42, 2 * h + 0.2, PURPLE, 16)
	drum(Vector3(0, -0.012, 0), 0.34, 0.34, 0.006, 0x221d2b, 14)
	drum(Vector3(0, 2 * h + 0.206, 0), 0.34, 0.34, 0.006, 0x221d2b, 14)
	_xf = keep
	# the periscope
	box(c.x + h - 0.03, g + 2.75, c.y - h - 0.03, 0.06, 0.55, 0.06, 0xdedede)
	drum(Vector3(c.x + h, g + 3.3, c.y - h), 0.17, 0.17, 0.05, 0xdedede, 12)
	# the slide, from the deck's front down to the street side
	var s0 := c.y + h
	var s1 := c.y + h + 2.0
	var ul := c.x + 0.2
	var ur := c.x + 0.62
	var gend := _g(_p(c.x + 0.3, s1 + 0.4)) + L_RUBBER
	quad(Vector3(ul, deck, s0), Vector3(ur, deck, s0), Vector3(ur, gend + 0.28, s1), Vector3(ul, gend + 0.28, s1), 0xb8bcc0, Vector3(0, 1, 0.4).normalized())
	quad(Vector3(ul, gend + 0.28, s1), Vector3(ur, gend + 0.28, s1), Vector3(ur, gend + 0.25, s1 + 0.4), Vector3(ul, gend + 0.25, s1 + 0.4), 0xb8bcc0, Vector3.UP)
	quad(Vector3(ul, deck - 0.03, s0), Vector3(ul, gend + 0.22, s1 + 0.4), Vector3(ur, gend + 0.22, s1 + 0.4), Vector3(ur, deck - 0.03, s0), 0x8d9196, Vector3(0, -1, -0.4).normalized())
	for ux: float in [ul, ur]:
		bar(Vector3(ux, deck + 0.12, s0), Vector3(ux, gend + 0.4, s1), 0.04, 0.16, ORANGE)
		bar(Vector3(ux, gend + 0.4, s1), Vector3(ux, gend + 0.36, s1 + 0.4), 0.04, 0.16, ORANGE)
	box(c.x + 0.25, gend - 0.05, s1 + 0.1, 0.08, 0.3, 0.08, 0x8d9196)
	# the orange ramp up the east side
	var ge := _g(_p(c.x + h + 1.3, c.y)) + L_RUBBER
	quad(Vector3(c.x + h, deck, c.y - 0.3), Vector3(c.x + h, deck, c.y + 0.3), Vector3(c.x + h + 1.3, ge + 0.12, c.y + 0.3), Vector3(c.x + h + 1.3, ge + 0.12, c.y - 0.3), ORANGE, Vector3(0.6, 1, 0).normalized())
	quad(Vector3(c.x + h + 1.3, ge - 0.02, c.y - 0.3), Vector3(c.x + h + 1.3, ge - 0.02, c.y + 0.3), Vector3(c.x + h, deck - 0.06, c.y + 0.3), Vector3(c.x + h, deck - 0.06, c.y - 0.3), 0xb85a22, Vector3(-0.6, -1, 0).normalized())
	for vz: float in [c.y - 0.3, c.y + 0.3]:
		tri(Vector3(c.x + h, deck - 0.06, vz), Vector3(c.x + h + 1.3, ge - 0.02, vz), Vector3(c.x + h, ge - 0.02, vz), 0xb85a22, Vector3(0, 0, signf(vz - c.y)))
	for j in range(4):
		var f := (j + 0.5) / 4.0
		box(c.x + h + 1.3 * f - 0.02, lerpf(deck, ge + 0.12, f), c.y - 0.28, 0.04, 0.025, 0.56, 0xb85a22)
	home()
	var tw := _p(c.x, c.y)
	solid_world(Vector3(tw.x, g + 1.4, tw.y), Vector3(2 * h + 0.1, 2.8, 2 * h + 0.1), atan2(-U.y, U.x))
	var sw := _p(c.x + 0.32, c.y + h + 1.1)
	solid_world(Vector3(sw.x, g + 0.4, sw.y), Vector3(0.6, 0.8, 2.2), atan2(-U.y, U.x))
	var rw := _p(c.x + h + 0.65, c.y)
	solid_world(Vector3(rw.x, g + 0.35, rw.y), Vector3(1.3, 0.7, 0.62), atan2(-U.y, U.x))
	yard.append(tw)
	toys += 1

## the swing: an A-frame at each end of the beam, two seats on chains
func _swing(c := SWING) -> void:
	_enc()
	var g := _g(_p(c.x, c.y)) + L_RUBBER
	var top := g + 2.3
	var half := 1.4
	bar(Vector3(c.x - half - 0.1, top, c.y), Vector3(c.x + half + 0.1, top, c.y), 0.09, 0.09, SWING_COL)
	for ex: float in [-half, half]:
		for sv: float in [-1.0, 1.0]:
			var foot := Vector3(c.x + ex * 1.12, g - 0.05, c.y + sv * 0.95)
			bar(Vector3(c.x + ex, top, c.y), foot, 0.08, 0.08, SWING_COL)
			var fw := _p(foot.x, foot.z)
			solid_world(Vector3(fw.x, g + 0.6, fw.y), Vector3(0.12, 1.2, 0.12), 0.0)
	for sx: float in [-0.6, 0.6]:
		for cz: float in [-0.2, 0.2]:
			bar(Vector3(c.x + sx, top - 0.04, c.y + cz), Vector3(c.x + sx, g + 0.47, c.y + cz), 0.012, 0.012, 0x3a3d42)
		box(c.x + sx - 0.12, g + 0.42, c.y - 0.24, 0.24, 0.04, 0.48, 0x2a2a2c)
	home()
	yard.append(_p(c.x, c.y))
	toys += 1

# ---------------- lamps, bin, trees ----------------
func _lamp(at: Vector2) -> void:
	_enc()
	var w := _p(at.x, at.y)
	var on_rubber := Geometry2D.is_point_in_polygon(w, outline)
	var g := _g(w) + (L_RUBBER if on_rubber else L_PAVE)
	drum(Vector3(at.x, g - 0.05, at.y), 0.11, 0.1, 0.45, LAMP_GREEN, 10)
	drum(Vector3(at.x, g + 0.4, at.y), 0.06, 0.045, 4.15, LAMP_GREEN, 10)
	drum(Vector3(at.x, g + 4.5, at.y), 0.3, 0.3, 0.1, LAMP_GREEN, 16)
	drum(Vector3(at.x, g + 4.6, at.y), 0.3, 0.06, 0.08, LAMP_GREEN, 16)
	drum(Vector3(at.x, g + 4.47, at.y), 0.25, 0.25, 0.03, 0xe8e6de, 16)        # (the diffuser under the head, by day)
	home()
	solid_world(Vector3(w.x, g + 1.2, w.y), Vector3(0.2, 2.4, 0.2), 0.0)
	yard.append(w)
	_lamp_spots.append(Vector3(w.x, g + 4.462, w.y))
	lamps += 1

func _bin(at: Vector2) -> void:
	_enc()
	var w := _p(at.x, at.y)
	var g := _g(w) + L_PAVE
	drum(Vector3(at.x, g - 0.02, at.y), 0.24, 0.24, 0.78, BIN_GREY, 14)
	drum(Vector3(at.x, g + 0.76, at.y), 0.27, 0.27, 0.05, 0x6c7075, 14)
	box(at.x - 0.03, g + 0.1, at.y - 0.27, 0.06, 0.7, 0.04, 0x6c7075)
	home()
	solid_world(Vector3(w.x, g + 0.4, w.y), Vector3(0.5, 0.8, 0.5), 0.0)
	yard.append(w)

## a tree at p on the map: in its pit on the pavers (pit), else on what is under it (base: its foot's height)
func _tree(p: Vector2, tall: float, crown: float, pit: bool, base := -999.0) -> void:
	home()
	var g := _g(p) if base < -900.0 else base
	if pit:
		var gp := g + L_PAVE
		for side: Array in [[-0.6, -0.6, 1.2, 0.08], [-0.6, 0.52, 1.2, 0.08], [-0.6, -0.52, 0.08, 1.04], [0.52, -0.52, 0.08, 1.04]]:
			box(p.x + float(side[0]), gp - 0.06, p.y + float(side[1]), float(side[2]), 0.1, float(side[3]), "bordillo")
		box(p.x - 0.52, gp - 0.04, p.y - 0.52, 1.04, 0.035, 1.04, "tierra")
	var o := Vector3(p.x, g, p.y)
	drum(o - Vector3(0, 0.2, 0), 0.13 * crown / 1.6 + 0.05, 0.08, tall * 0.55 + 0.2, 0x6b5a45, 8)
	ball(o + Vector3(0, tall * 0.72, 0), crown, "hoja", 0.85, 10, 6)
	ball(o + Vector3(crown * 0.55, tall * 0.64, -crown * 0.3), crown * 0.7, "hoja", 0.85, 9, 5)
	ball(o + Vector3(-crown * 0.5, tall * 0.62, crown * 0.35), crown * 0.68, "hoja", 0.85, 9, 5)
	solid_world(o + Vector3(0, 1.0, 0), Vector3(0.3, 2.2, 0.3), 0.0)
	yard.append(p)
	trees += 1

# ---------------- behind: the yard's wall and its hall ----------------
func _line_z(x: float) -> float:
	return LINE_A.y + (x - LINE_A.x) * LINE_D.y / LINE_D.x

## a whitewashed wall from a to b on the map (its south face along the line a-b, `thick` behind it to the north),
## `tall` over the ground, coped with tiles; in runs of about 2 m that follow the ground
func _white_wall(a: Vector2, b: Vector2, tall: float, thick: float, cope: bool) -> void:
	var d := (b - a).normalized()
	var s := Vector2(-d.y, d.x)                     # (to the face's side)
	var n := int(ceil(a.distance_to(b) / 2.0))
	for k in range(n):
		var p0 := a.lerp(b, float(k) / n)
		var p1 := a.lerp(b, float(k + 1) / n)
		var g0 := _g(p0)
		var g1 := _g(p1)
		for side: float in [0.0, -thick]:
			var q0 := p0 + s * side
			var q1 := p1 + s * side
			var nn := Vector3(s.x, 0, s.y) * (1.0 if side == 0.0 else -1.0)
			quad(Vector3(q0.x, g0 - 0.3, q0.y), Vector3(q1.x, g1 - 0.3, q1.y), Vector3(q1.x, g1 + tall, q1.y), Vector3(q0.x, g0 + tall, q0.y), "white", nn)
		if cope:
			var f0 := p0 + s * 0.08
			var f1 := p1 + s * 0.08
			var m0 := p0 - s * (thick / 2.0)
			var m1 := p1 - s * (thick / 2.0)
			var k0 := p0 - s * (thick + 0.08)
			var k1 := p1 - s * (thick + 0.08)
			quad(Vector3(f0.x, g0 + tall, f0.y), Vector3(f1.x, g1 + tall, f1.y), Vector3(m1.x, g1 + tall + 0.16, m1.y), Vector3(m0.x, g0 + tall + 0.16, m0.y), TILE, Vector3(s.x * 0.8, 0.6, s.y * 0.8))
			quad(Vector3(m0.x, g0 + tall + 0.16, m0.y), Vector3(m1.x, g1 + tall + 0.16, m1.y), Vector3(k1.x, g1 + tall, k1.y), Vector3(k0.x, g0 + tall, k0.y), TILE, Vector3(-s.x * 0.8, 0.6, -s.y * 0.8))
			quad(Vector3(f0.x, g0 + tall - 0.05, f0.y), Vector3(f1.x, g1 + tall - 0.05, f1.y), Vector3(f1.x, g1 + tall, f1.y), Vector3(f0.x, g0 + tall, f0.y), TILE_D, Vector3(s.x, 0, s.y))
			quad(Vector3(k1.x, g1 + tall - 0.05, k1.y), Vector3(k0.x, g0 + tall - 0.05, k0.y), Vector3(k0.x, g0 + tall, k0.y), Vector3(k1.x, g1 + tall, k1.y), TILE_D, Vector3(-s.x, 0, -s.y))
		pieces += 1
	var m := (a + b) / 2.0 - s * (thick / 2.0)
	solid_world(Vector3(m.x, _g(m) + tall / 2.0, m.y), Vector3(a.distance_to(b), tall + 0.6, thick), atan2(-d.y, d.x))
	yard.append(a)
	yard.append(b)
	walls += 1

func _yard_wall() -> void:
	var wa := Vector2(WALL_X0, _line_z(WALL_X0))
	var wb := Vector2(WALL_X1, _line_z(WALL_X1))
	# (its face to the park is the lawn's edge: a, b go west to east, so its face's side is south)
	_white_wall(wa, wb, WALL_H, 0.3, true)
	# its two short returns back to the hall
	_white_wall(Vector2(WALL_X0, _line_z(WALL_X0) - HALL_BACK), wa, WALL_H, 0.3, true)
	_white_wall(wb, Vector2(WALL_X1, _line_z(WALL_X1) - HALL_BACK), WALL_H, 0.3, true)

func _hall() -> void:
	var sw := Vector2(WALL_X0, _line_z(WALL_X0) - HALL_BACK)
	var se := Vector2(WALL_X1, _line_z(WALL_X1) - HALL_BACK)
	var ne := Vector2(WALL_X1, HALL_N)
	var nw := Vector2(WALL_X0, HALL_N)
	# anticlockwise seen from above is clockwise on the map (z south): walk it so each face looks out
	var ring := [se, sw, nw, ne]
	for i in range(4):
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % 4]
		_white_wall(b, a, HALL_H, 0.25, true)
	var hi := -999.0
	for q: Vector2 in ring:
		hi = maxf(hi, _g(q))
	var lo := 999.0
	for q: Vector2 in ring:
		lo = minf(lo, _g(q))
	# the flat roof inside the parapet
	var inner := Geometry2D.offset_polygon(PackedVector2Array([sw, se, ne, nw]), -0.24)
	for piece: PackedVector2Array in inner:
		var pts := PackedVector2Array()
		for q in piece:
			pts.append(q)
		flat(pts, lo + HALL_H - 0.45, 0x9a9a96)
	# the dark cable along its face to the park
	var d := (se - sw).normalized()
	var s := Vector2(-d.y, d.x)
	var c0 := sw + s * 0.03
	var c1 := se + s * 0.03
	bar(Vector3(c0.x, _g(sw) + HALL_H - 1.15, c0.y), Vector3(c1.x, _g(se) + HALL_H - 1.15, c1.y), 0.025, 0.025, 0x222225)
	_prism([sw, se, ne, nw], lo - 0.5, hi + HALL_H)

# ---------------- the west play area ----------------
func _west() -> void:
	_map()
	west = _west_outline()
	if west.size() < 3:
		_east()
		return
	var keep_toys := toys
	_west_floors()
	_mural()
	_frame(W_SWING, W_DIR1)
	_swing(Vector2.ZERO)
	_map()
	_dome(W_DOME)
	_climber()
	_map()
	for b: Array in W_BENCHES:
		_slat_bench(b[0], b[1])
	_map()
	for q: Vector2 in W_PALMS:
		_palm(q, 5.2 if q.x < 59.0 else 4.6)
	for q: Vector2 in W_CYPRESSES:
		_cypress(q, 6.4)
	_tree(W_BIG_TREE, 7.2, 2.7, true)
	_tree(W_PIT_TREES[0], 4.4, 1.4, true)
	_tree(W_PIT_TREES[1], 5.0, 1.7, true)
	_young_tree_and_bushes()
	for q: Vector2 in W_LAMPS:
		_lamp(q)
	_bin(W_BIN)
	w_toys += toys - keep_toys                  # (the swing counts as the east's toys do: hand it over)
	toys = keep_toys
	home()

func _ccw(p: PackedVector2Array) -> PackedVector2Array:
	var q := p.duplicate()
	if Geometry2D.is_polygon_clockwise(q):
		q.reverse()
	return q

func _v3(q: Vector2, y: float) -> Vector3:
	return Vector3(q.x, y, q.y)

func _surface(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in range(p.size()):
		s += p[i].cross(p[(i + 1) % p.size()])
	return absf(s) / 2.0

func _biggest(polys: Array) -> PackedVector2Array:
	var best := PackedVector2Array()
	for p: PackedVector2Array in _outer(polys):
		if _surface(p) > _surface(best):
			best = p
	return best

## the building's south side (W_SIDE) moved `off` to the south, mitred at its bend, from x = from_x
func _side_pts(off: float, from_x: float) -> Array:
	var p0: Vector2 = W_SIDE[0]
	var p1: Vector2 = W_SIDE[1]
	var p2: Vector2 = W_SIDE[2]
	var d1 := (p1 - p0).normalized()
	var d2 := (p2 - p1).normalized()
	var s1 := Vector2(-d1.y, d1.x)
	var s2 := Vector2(-d2.y, d2.x)
	var m := (s1 + s2).normalized()
	var a := p0 + d1 * ((from_x - p0.x) / d1.x)
	return [a + s1 * off, p1 + m * (off / m.dot(s1)), p2 + s2 * off]

## the map's lawn west of X_CUT, south of the mural's face, north of the Calle de las Viñas
func _west_outline() -> PackedVector2Array:
	var f := _side_pts(MURAL_OFF + MURAL_T, (W_SIDE[0] as Vector2).x)
	var w0: Vector2 = (f[0] as Vector2) - ((f[1] as Vector2) - (f[0] as Vector2)).normalized() * 30.0
	var e0: Vector2 = (f[2] as Vector2) + ((f[2] as Vector2) - (f[1] as Vector2)).normalized() * 10.0
	var north := _ccw(PackedVector2Array([w0, f[0], f[1], f[2], e0, Vector2(e0.x, 300.0), Vector2(w0.x, 300.0)]))
	var road := PackedVector2Array(W_ROAD)
	road.append(Vector2((W_ROAD[W_ROAD.size() - 1] as Vector2).x, 480.0))
	road.append(Vector2((W_ROAD[0] as Vector2).x, 480.0))
	road = _ccw(road)
	var cut := _ccw(PackedVector2Array([Vector2(-200, 300), Vector2(X_CUT, 300), Vector2(X_CUT, 560), Vector2(-200, 560)]))
	var out: Array = []
	for a1: PackedVector2Array in _outer(Geometry2D.intersect_polygons(area, cut)):
		for a2: PackedVector2Array in _outer(Geometry2D.clip_polygons(a1, north)):
			out.append_array(Geometry2D.clip_polygons(a2, road))
	return _biggest(out)

## the west area's floors: the rubber with its reddish circles, the bed's earth, pavers round them (cut in strips
## through the middle of each island, so none is a hole), the trees' pits left open; kerbs round the rubber and the bed
func _west_floors() -> void:
	w_decks_from = floor_decks.size()
	w_rubber = _ccw(PackedVector2Array(W_RUBBER))
	# the bed: a band along the rubber's south edge, 1.15 m off it, kept off the rubber, inside the outline
	var chain := PackedVector2Array()
	for q: Vector2 in W_SOUTH:
		chain.append(q + Vector2(0, 1.15))
	var bed: Array = []
	for band: PackedVector2Array in _outer(Geometry2D.offset_polyline(chain, 0.8, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)):
		for b1: PackedVector2Array in _outer(Geometry2D.clip_polygons(band, _biggest(Geometry2D.offset_polygon(w_rubber, 0.35)))):
			bed.append_array(Geometry2D.intersect_polygons(b1, west))
	w_bed = _biggest(bed)
	# where the map's trees stood on it, they go
	for i in range(W.tree_info.size()):
		var t: Dictionary = W.tree_info[i]
		if not t["down"] and Geometry2D.is_point_in_polygon(t["p"], west):
			W.fell_tree(i)
			felled += 1
	var islands: Array = [_biggest(Geometry2D.offset_polygon(w_rubber, 0.06)), _biggest(Geometry2D.offset_polygon(w_bed, 0.06))]
	var cuts: Array = [-1000.0, 1000.0]
	for isl: PackedVector2Array in islands:
		cuts.append(_centre(isl).x)
	for q: Vector2 in W_PALMS + W_CYPRESSES + [W_BIG_TREE] + W_PIT_TREES:
		islands.append(_ccw(PackedVector2Array([q + Vector2(-0.6, -0.6), q + Vector2(0.6, -0.6), q + Vector2(0.6, 0.6), q + Vector2(-0.6, 0.6)])))
		cuts.append(q.x)
	cuts.sort()
	for i in range(cuts.size() - 1):
		if float(cuts[i + 1]) - float(cuts[i]) < 0.01:
			continue
		var strip := _ccw(PackedVector2Array([Vector2(cuts[i], 300), Vector2(cuts[i + 1], 300), Vector2(cuts[i + 1], 560), Vector2(cuts[i], 560)]))
		var bits: Array = _outer(Geometry2D.intersect_polygons(west, strip))
		for isl: PackedVector2Array in islands:
			var left: Array = []
			for bt: PackedVector2Array in bits:
				var res: Array = Geometry2D.clip_polygons(bt, isl)
				if _outer(res).size() < res.size():
					push_warning("vinas_parque: a hole in the west pavers by (%.1f, %.1f)" % [_centre(isl).x, _centre(isl).y])
				left.append_array(_outer(res))
			bits = left
		for bt: PackedVector2Array in bits:
			_lay(bt, L_PAVE, "adoquin")
	for e: PackedVector2Array in _outer(Geometry2D.offset_polygon(w_bed, -0.06)):
		_lay(e, W_EARTH_LIFT, "tierra")
	_patched(_biggest(Geometry2D.offset_polygon(w_rubber, -0.06)), W_SPOTS)
	_map()
	_enc()
	_strip(Array(w_rubber), 0.12, -0.1, 0.09, "bordillo", false, true)
	_strip(Array(w_bed), 0.12, -0.1, 0.12, "bordillo", false, true)
	home()

func _centre(p: PackedVector2Array) -> Vector2:
	var c := Vector2.ZERO
	for q in p:
		c += q
	return c / maxf(1.0, p.size())

## rubber over this outline, with round patches let into it (cut in strips through each patch's middle)
func _patched(rub: PackedVector2Array, spots: Array) -> void:
	var discs: Array = []
	var cuts: Array = [-1000.0, 1000.0]
	for c: Array in spots:
		var cc: Vector2 = c[0]
		var pts := PackedVector2Array()
		for k in range(20):
			pts.append(cc + Vector2(cos(TAU * k / 20.0), sin(TAU * k / 20.0)) * float(c[1]))
		discs.append(_ccw(pts))
		cuts.append(cc.x)
	cuts.sort()
	for i in range(cuts.size() - 1):
		var strip := _ccw(PackedVector2Array([Vector2(cuts[i], 300), Vector2(cuts[i + 1], 300), Vector2(cuts[i + 1], 560), Vector2(cuts[i], 560)]))
		var bits: Array = _outer(Geometry2D.intersect_polygons(rub, strip))
		for dsc: PackedVector2Array in discs:
			var left: Array = []
			for bt: PackedVector2Array in bits:
				left.append_array(_outer(Geometry2D.clip_polygons(bt, dsc)))
			bits = left
		for bt: PackedVector2Array in bits:
			_lay(bt, L_RUBBER, "caucho")
		for j in range(discs.size()):
			for bt: PackedVector2Array in _outer(Geometry2D.intersect_polygons(strip, discs[j])):
				var own: Array = _outer(Geometry2D.intersect_polygons(bt, rub))
				for k2 in range(j):
					var left2: Array = []
					for ow: PackedVector2Array in own:
						left2.append_array(_outer(Geometry2D.clip_polygons(ow, discs[k2])))
					own = left2
				for ow: PackedVector2Array in own:
					_lay(ow, L_RUBBER, "coral")

## the low wall in front of the building, its face painted with the mural (once along its whole length), a white
## plinth under it, a coping of tiles over it; its back, a hand from the building's wall, is not drawn
func _mural() -> void:
	home()
	var f := _side_pts(MURAL_OFF + MURAL_T, MURAL_X0)
	var o := _side_pts(MURAL_OFF + MURAL_T + 0.06, MURAL_X0)
	var c := _side_pts(MURAL_OFF + MURAL_T / 2.0, MURAL_X0)
	var b := _side_pts(MURAL_OFF, MURAL_X0)
	var total: float = (f[0] as Vector2).distance_to(f[1]) + (f[1] as Vector2).distance_to(f[2])
	var run := 0.0
	var top := MURAL_H
	for leg in range(2):
		var fa: Vector2 = f[leg]
		var fb: Vector2 = f[leg + 1]
		var d := (fb - fa).normalized()
		var s := Vector2(-d.y, d.x)
		var nn := Vector3(s.x, 0, s.y)
		var ln := fa.distance_to(fb)
		var n := int(ceil(ln / 2.0))
		for k in range(n):
			var t0 := float(k) / n
			var t1 := float(k + 1) / n
			var f0 := fa.lerp(fb, t0)
			var f1 := fa.lerp(fb, t1)
			var o0 := (o[leg] as Vector2).lerp(o[leg + 1], t0)
			var o1 := (o[leg] as Vector2).lerp(o[leg + 1], t1)
			var m0 := (c[leg] as Vector2).lerp(c[leg + 1], t0)
			var m1 := (c[leg] as Vector2).lerp(c[leg + 1], t1)
			var b0 := (b[leg] as Vector2).lerp(b[leg + 1], t0)
			var b1 := (b[leg] as Vector2).lerp(b[leg + 1], t1)
			var g0 := _g(m0)
			var g1 := _g(m1)
			var u0 := (run + ln * t0) / total
			var u1 := (run + ln * t1) / total
			quad(_v3(f0, g0 - 0.3), _v3(f1, g1 - 0.3), _v3(f1, g1 + 0.12), _v3(f0, g0 + 0.12), "white", nn)
			quad(_v3(f0, g0 + 0.12), _v3(f1, g1 + 0.12), _v3(f1, g1 + top), _v3(f0, g0 + top), "mural", nn, [Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0), Vector2(u0, 0)])
			quad(_v3(o0, g0 + top), _v3(o1, g1 + top), _v3(m1, g1 + top + 0.14), _v3(m0, g0 + top + 0.14), TILE, Vector3(s.x * 0.8, 0.6, s.y * 0.8))
			quad(_v3(m0, g0 + top + 0.14), _v3(m1, g1 + top + 0.14), _v3(b1, g1 + top), _v3(b0, g0 + top), TILE, Vector3(-s.x * 0.8, 0.6, -s.y * 0.8))
			quad(_v3(o0, g0 + top - 0.05), _v3(o1, g1 + top - 0.05), _v3(o1, g1 + top), _v3(o0, g0 + top), TILE_D, nn)
			quad(_v3(f0, g0 + top - 0.05), _v3(f1, g1 + top - 0.05), _v3(o1, g1 + top - 0.05), _v3(o0, g0 + top - 0.05), TILE_D, Vector3.DOWN)
			pieces += 1
		run += ln
		var cm: Vector2 = ((c[leg] as Vector2) + (c[leg + 1] as Vector2)) / 2.0
		solid_world(_v3(cm, _g(cm) + top / 2.0), Vector3(ln, top + 0.6, MURAL_T), atan2(-d.y, d.x))
		murals += 1
	# its two ends
	for e: Array in [[0, ((f[0] as Vector2) - (f[1] as Vector2)).normalized()], [2, ((f[2] as Vector2) - (f[1] as Vector2)).normalized()]]:
		var i: int = e[0]
		var away: Vector2 = e[1]
		var fq: Vector2 = f[i]
		var bq: Vector2 = b[i]
		var oq: Vector2 = o[i]
		var mq: Vector2 = c[i]
		var g := _g(mq)
		quad(_v3(bq, g - 0.3), _v3(fq, g - 0.3), _v3(fq, g + top), _v3(bq, g + top), "white", Vector3(away.x, 0, away.y))
		tri(_v3(oq, g + top), _v3(mq, g + top + 0.14), _v3(bq, g + top), TILE, Vector3(away.x, 0, away.y))
		quad(_v3(fq, g + top - 0.05), _v3(oq, g + top - 0.05), _v3(oq, g + top), _v3(fq, g + top), TILE_D, Vector3(away.x, 0, away.y))
	yard.append(f[0])
	yard.append(f[2])

## the dome of curved grey bars
func _dome(c: Vector2) -> void:
	home()
	var g := _g(c) + L_RUBBER
	var r := 1.35
	var hgt := 1.45
	for i in range(7):                          # (seven: no two of them in one plane)
		var az := TAU * i / 7.0 + 0.2
		var prev := Vector3(c.x + cos(az) * r, g - 0.04, c.y + sin(az) * r)
		for k in range(1, 6):
			var t := PI / 2.0 * k / 5.0
			var q := Vector3(c.x + cos(az) * r * cos(t), g + sin(t) * hgt, c.y + sin(az) * r * cos(t))
			bar(prev, q, 0.045, 0.045, STEEL, (k % 2) * PI / 4.0)
			prev = q
	for t: float in [0.5, 1.0]:
		var rr := r * cos(t)
		var y := g + sin(t) * hgt
		for k in range(14):
			var a0 := TAU * k / 14.0
			var a1 := TAU * (k + 1) / 14.0
			bar(Vector3(c.x + cos(a0) * rr, y, c.y + sin(a0) * rr), Vector3(c.x + cos(a1) * rr, y, c.y + sin(a1) * rr), 0.04, 0.04, STEEL, (k % 2) * PI / 4.0)
	ball(Vector3(c.x, g + hgt, c.y), 0.08, STEEL, 1.0, 8, 4)
	solid_world(Vector3(c.x, g + 0.7, c.y), Vector3(2.1, 1.4, 2.1), 0.0)
	yard.append(c)
	w_toys += 1

## a tube along a to b (the frame being built), open at both ends with a dark mouth where asked
func _tube(a: Vector3, b: Vector3, r: float, key, mouth_a := false, mouth_b := false) -> void:
	var dv := b - a
	var ln := dv.length()
	if ln < 0.01:
		return
	var y := dv / ln
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	var keep := _xf
	_xf = keep * Transform3D(Basis(x, y, z), a)
	drum(Vector3.ZERO, r, r, ln, key, 14)
	if mouth_a:
		drum(Vector3(0, -0.012, 0), r - 0.05, r - 0.05, 0.006, 0x221d2b, 14)
	if mouth_b:
		drum(Vector3(0, ln + 0.006, 0), r - 0.05, r - 0.05, 0.006, 0x221d2b, 14)
	_xf = keep

## the big structure: two towers of lime posts with purple panels, a bridge under orange arches between them, an
## orange slide, a climbing net, a periscope, and the tube slide from the east tower
func _climber() -> void:
	_frame(W_BIG, W_DIR2)
	_enc()
	var g := _g(_p(0, 0)) + L_RUBBER
	var deck := g + 1.2
	var h := 0.65
	for tw: float in [-1.6, 1.6]:
		var k := 0
		for dx: float in [-h, h]:
			for dz: float in [-h, h]:
				box(tw + dx - 0.05, g - 0.05, dz - 0.05, 0.1, 2.75, 0.1, LIME)
				ball(Vector3(tw + dx, g + 2.7, dz), 0.08, YELLOW if k % 2 == 0 else ORANGE, 1.0, 8, 4)
				k += 1
		box(tw - h + 0.05, deck - 0.06, -h + 0.05, 2 * h - 0.1, 0.06, 2 * h - 0.1, 0x8a8f94)
		box(tw - h + 0.05, deck, -h + 0.02, 2 * h - 0.1, 0.8, 0.04, PURPLE)            # (round the deck, to the back)
		box(tw - h + 0.05, deck + 0.8, -h - 0.0, 2 * h - 0.1, 0.06, 0.08, YELLOW)
		box(tw - h + 0.05, g + 0.15, -h + 0.02, 2 * h - 0.1, 0.75, 0.04, PURPLE)        # (and under it)
	# the east tower's front panel, with a round window
	box(1.6 - h + 0.05, deck, h - 0.06, 2 * h - 0.1, 0.8, 0.04, PURPLE)
	drum(Vector3(1.6, deck + 0.4, h - 0.02), 0.2, 0.2, 0.001, 0x221d2b, 12)
	# the bridge and its arches
	box(-0.95, deck - 0.06, -0.45, 1.9, 0.06, 0.9, 0x8a8f94)
	for au: float in [-0.55, 0.0, 0.55]:
		var prev := Vector3(au, deck - 0.02, 0.48)
		for j in range(1, 9):
			var a := PI * j / 8.0
			var q := Vector3(au, deck + sin(a) * 0.8, cos(a) * 0.48)
			bar(prev, q, 0.07, 0.07, ORANGE, (j % 2) * PI / 4.0)
			prev = q
	# the slide from the west tower's front, down to the street side
	var s0 := h
	var s1 := h + 2.2
	var ul := -1.6 - 0.22
	var ur := -1.6 + 0.24
	var gend := _g(_p(-1.6, s1 + 0.4)) + L_RUBBER
	quad(Vector3(ul, deck, s0), Vector3(ur, deck, s0), Vector3(ur, gend + 0.28, s1), Vector3(ul, gend + 0.28, s1), ORANGE, Vector3(0, 1, 0.4).normalized())
	quad(Vector3(ul, gend + 0.28, s1), Vector3(ur, gend + 0.28, s1), Vector3(ur, gend + 0.25, s1 + 0.4), Vector3(ul, gend + 0.25, s1 + 0.4), ORANGE, Vector3.UP)
	quad(Vector3(ul, deck - 0.03, s0), Vector3(ul, gend + 0.22, s1 + 0.4), Vector3(ur, gend + 0.22, s1 + 0.4), Vector3(ur, deck - 0.03, s0), 0xb85a22, Vector3(0, -1, -0.4).normalized())
	for ux: float in [ul, ur]:
		bar(Vector3(ux, deck + 0.12, s0), Vector3(ux, gend + 0.4, s1), 0.04, 0.16, 0xc85f22)
		bar(Vector3(ux, gend + 0.4, s1), Vector3(ux, gend + 0.36, s1 + 0.4), 0.04, 0.16, 0xc85f22, PI / 4.0)
	box(-1.6 - 0.04, gend - 0.05, s1 + 0.1, 0.08, 0.3, 0.08, 0x8d9196)
	# the climbing net on the west tower's west side
	var nu0 := -1.6 - h - 0.02
	var nu1 := nu0 - 1.3
	for sv: float in [-0.55, 0.55]:
		bar(Vector3(nu0, deck + 0.1, sv), Vector3(nu1, g - 0.04, sv), 0.06, 0.06, LIME)
	for j in range(5):
		var vv := -0.4 + j * 0.2
		bar(Vector3(nu0, deck, vv), Vector3(nu1, g + 0.02, vv), 0.025, 0.025, 0x2b2b2b, PI / 4.0)
	for j in range(5):
		var fr := 0.12 + j * 0.19
		var uu := lerpf(nu0, nu1, fr)
		var yy := lerpf(deck, g + 0.02, fr)
		bar(Vector3(uu, yy, -0.55), Vector3(uu, yy, 0.55), 0.025, 0.025, 0x2b2b2b)
	# the periscope on the east tower
	box(1.6 + h - 0.03, g + 2.78, -h - 0.03, 0.06, 0.5, 0.06, 0xdedede)
	drum(Vector3(1.6 + h, g + 3.28, -h), 0.17, 0.17, 0.05, 0xdedede, 12)
	# the tube slide: out of the east tower's east side, round and down to the rubber
	var p0 := Vector3(1.6 + h + 0.05, deck + 0.3, 0.0)
	var p1 := Vector3(3.9, deck - 0.2, 0.2)
	var p2 := Vector3(4.1, g + 0.45, 3.0)
	var prev := p0
	var nseg := 7
	for j in range(1, nseg + 1):
		var t := float(j) / nseg
		var q := p0 * (1 - t) * (1 - t) + p1 * 2.0 * t * (1 - t) + p2 * t * t
		_tube(prev, q, 0.36, 0xa9adb1 if j % 2 == 1 else PURPLE, j == 1, j == nseg)
		var wa: Vector3 = _xf * prev
		var wb: Vector3 = _xf * q
		var dd := Vector2(wb.x - wa.x, wb.z - wa.z)
		if (prev.y + q.y) / 2.0 - g < 1.3 and dd.length() > 0.05:
			solid_world(Vector3((wa.x + wb.x) / 2.0, g + 0.5, (wa.z + wb.z) / 2.0), Vector3(dd.length() + 0.2, 1.0, 0.8), atan2(-dd.y, dd.x))
		prev = q
	home()
	var turn := atan2(-fu.y, fu.x)
	for tw: float in [-1.6, 1.6]:
		var tq := _p(tw, 0.0)
		solid_world(_v3(tq, g + 1.4), Vector3(2 * h + 0.1, 2.8, 2 * h + 0.1), turn)
		yard.append(tq)
	var bq := _p(0.0, 0.0)
	solid_world(_v3(bq, deck + 0.3), Vector3(1.9, 1.4, 1.0), turn)
	var sq := _p(-1.6, h + 1.2)
	solid_world(_v3(sq, g + 0.4), Vector3(0.6, 0.8, 2.4), turn)
	var nq := _p(nu0 - 0.65, 0.0)
	solid_world(_v3(nq, g + 0.6), Vector3(1.3, 1.2, 1.2), turn)
	w_toys += 1

## a bench of wooden slats on two dark iron legs, facing `face` (on the map)
func _slat_bench(p: Vector2, face: Vector2) -> void:
	_frame(p, Vector2(face.y, -face.x))
	_enc()
	var g := _g(p) + L_PAVE
	for lu: float in [-0.75, 0.75]:
		box(lu - 0.04, g - 0.02, -0.25, 0.08, 0.43, 0.48, 0x2e2e30)
		box(lu - 0.04, g + 0.41, -0.3, 0.08, 0.45, 0.06, 0x2e2e30)
	for sv: float in [-0.21, -0.09, 0.03, 0.15]:
		box(-0.85, g + 0.42, sv, 1.7, 0.035, 0.1, "listones")
	for sy: float in [0.52, 0.64, 0.76]:
		box(-0.85, g + sy, -0.24, 1.7, 0.08, 0.03, "listones")
	home()
	solid_world(_v3(p, g + 0.4), Vector3(1.7, 0.8, 0.55), atan2(-fu.y, fu.x))
	yard.append(p)
	_map()
	w_toys += 1

## a tree's pit on the pavers (the pavers leave it open): a kerb round it, earth in it
func _pit(p: Vector2) -> void:
	home()
	var gp := _g(p) + L_PAVE
	for side: Array in [[-0.6, -0.6, 1.2, 0.08], [-0.6, 0.52, 1.2, 0.08], [-0.6, -0.52, 0.08, 1.04], [0.52, -0.52, 0.08, 1.04]]:
		box(p.x + float(side[0]), gp - 0.06, p.y + float(side[1]), float(side[2]), 0.1, float(side[3]), "bordillo")
	box(p.x - 0.52, gp - 0.04, p.y - 0.52, 1.04, 0.035, 1.04, "tierra")

## a fan palm: a ringed trunk, a little leaning, and a head of fans on stalks
func _palm(p: Vector2, tall: float) -> void:
	_pit(p)
	var g := _g(p)
	var lean := Vector2(0.25, 0.15) if p.x < 59.0 else Vector2(-0.2, 0.2)
	var top := Vector3(p.x + lean.x, g + tall, p.y + lean.y)
	var segs := 9
	for k in range(segs):
		var a := Vector3(p.x, g - 0.1, p.y).lerp(top, float(k) / segs)
		var r := lerpf(0.21, 0.15, float(k) / segs)
		drum(a, r, r * 0.9, (tall + 0.1) / segs + 0.03, "tronco", 9)
	ball(top + Vector3(0, 0.05, 0), 0.26, "tronco", 1.2, 9, 5)
	for i in range(13):
		var az := TAU * i / 13.0 + 0.3
		var out := Vector3(cos(az), 0, sin(az))
		var side := Vector3(-sin(az), 0, cos(az))
		var droop := -0.15 - 0.3 * float(i % 3)
		var tip := top + out * 1.0 + Vector3(0, 0.25 + droop * 0.6, 0)
		bar(top, tip, 0.04, 0.03, 0x6d7a3a)
		var fan_out := (out + Vector3(0, droop, 0)).normalized()
		var prev := Vector3.ZERO
		for j in range(8):
			var ph := -1.45 + 2.9 * j / 7.0
			var q := tip + (fan_out * cos(ph) + side * sin(ph)) * 0.95 + Vector3(0, -0.18 * absf(sin(ph)), 0)
			if j > 0:
				tri(tip, prev, q, "palma", side.cross(fan_out).normalized() * -1.0)
			prev = q
	solid_world(Vector3(p.x, g + 1.2, p.y), Vector3(0.45, 2.4, 0.45), 0.0)
	yard.append(p)
	palms += 1

func _cypress(p: Vector2, tall: float) -> void:
	_pit(p)
	var g := _g(p) + L_PAVE
	drum(Vector3(p.x, g - 0.1, p.y), 0.13, 0.1, 0.9, 0x5a4a3a, 8)
	ball(Vector3(p.x, g + 0.6 + tall * 0.42, p.y), 0.72, "cipres", tall * 0.46 / 0.72, 10, 8)
	ball(Vector3(p.x, g + 0.6 + tall * 0.8, p.y), 0.4, "cipres", 2.6, 8, 6)
	solid_world(Vector3(p.x, g + 1.0, p.y), Vector3(0.5, 2.2, 0.5), 0.0)
	yard.append(p)
	trees += 1

## the young tree in the bed and the round clipped bushes along it
func _young_tree_and_bushes() -> void:
	if w_bed.size() < 3:
		return
	var young := Vector2(70.0, 423.6)
	_tree(young, 3.4, 1.0, false, _g(young) + W_EARTH_LIFT)
	var inner := _biggest(Geometry2D.offset_polygon(w_bed, -0.5))
	var chain: Array = []
	for q: Vector2 in W_SOUTH:
		chain.append(q + Vector2(0, 1.15))
	for i in range(chain.size() - 1):
		var a: Vector2 = chain[i]
		var b: Vector2 = chain[i + 1]
		var n := int(ceil(a.distance_to(b) / 1.55))
		for k in range(n):
			var q := a.lerp(b, (k + 0.5) / n)
			if q.distance_to(young) < 1.2 or not Geometry2D.is_point_in_polygon(q, inner):
				continue
			ball(_v3(q, _g(q) + W_EARTH_LIFT + 0.3), 0.55, "seto", 0.72, 10, 6)
	home()

# ---------------- children at play ----------------
## the two areas the children play in: their rubber, where to stand, the riders and the seats of the swings
func _plays() -> void:
	plays.clear()
	_east()
	var ez := {"name": "este", "rubber": rubber, "riders": [], "seats": [], "gate": [_p(LEN0 - 1.8, -1.0), _p(LEN0 + 1.4, -1.0)]}
	for r: Vector2 in [Vector2(-6.7, -0.8), Vector2(-2.9, -2.6)]:
		ez["riders"].append({"p": _p(r.x, r.y), "f": U})
	for sx: float in [-0.6, 0.6]:
		ez["seats"].append({"p": _p(SWING.x + sx, SWING.y), "f": V})
	var zones: Array = [ez]
	if w_rubber.size() >= 3:
		_frame(W_SWING, W_DIR1)
		var wz := {"name": "oeste", "rubber": w_rubber, "riders": [], "seats": [], "gate": []}
		for sx: float in [-0.6, 0.6]:
			wz["seats"].append({"p": _p(sx, 0.0), "f": fv})
		zones.append(wz)
		_east()
	for z: Dictionary in zones:
		var rb: PackedVector2Array = z["rubber"]
		var c := _centre(rb)
		var rr := 0.0
		for q in rb:
			rr = maxf(rr, c.distance_to(q))
		var free: Array = []
		var inner: Array = Geometry2D.offset_polygon(rb, -0.45)
		var bx := Rect2(rb[0], Vector2.ZERO)
		for q in rb:
			bx = bx.expand(q)
		var x := bx.position.x + 0.4
		while x < bx.end.x:
			var zz := bx.position.y + 0.4
			while zz < bx.end.y:
				var q := Vector2(x, zz)
				var inside := false
				for ip: PackedVector2Array in inner:
					inside = inside or (not Geometry2D.is_polygon_clockwise(ip) and Geometry2D.is_point_in_polygon(q, ip))
				var clear := inside and not _in_blocked(q, 0.45)
				for s: Dictionary in z["seats"] + z["riders"]:
					clear = clear and q.distance_to(s["p"]) > 1.0
				if clear:
					free.append(q)
				zz += 0.8
			x += 0.8
		z["c"] = c
		z["r"] = rr
		z["free"] = free
		z["kids"] = []
		z["out"] = false
		z["snd"] = null
		if not free.is_empty():
			plays.append(z)

func _in_blocked(q: Vector2, pad: float) -> bool:
	for b: Array in _blocked:
		var rel: Vector2 = q - (b[0] as Vector2)
		var t: float = b[2]
		var hs: Vector2 = b[1]
		if absf(rel.dot(Vector2(cos(t), -sin(t)))) < hs.x + pad and absf(rel.dot(Vector2(sin(t), cos(t)))) < hs.y + pad:
			return true
	return false

func _make_kids() -> void:
	var kind: int = _G.NEIGHBOUR_VOICES.find("kid")
	for z: Dictionary in plays:
		var free: Array = z["free"]
		for i in range(KIDS_PER):
			var look: Dictionary = _G._neighbour_look("kid")
			look["voice_i"] = kind
			var n = _G.spawn_neighbour(free[(i * 7) % free.size()], true, look)
			n.set_meta("crio", true)
			(z["kids"] as Array).append({"n": n, "do": "stand", "t": 1.0, "way": [], "then": "stand", "a": 0.0, "toy": {}, "speed": randf_range(2.4, 3.3), "stuck": 0.0})
		z["out"] = _play_time()
		for k: Dictionary in z["kids"]:
			_send(z, k, bool(z["out"]))
		_add_sound(z)

## at the weekend while it is light; from Monday to Friday from the afternoon until dark; never in the rain (plaza.gd's)
func _play_time() -> bool:
	var h: float = _G.clock
	if _G.rain > 0.3 or h < _G.SUNRISE + 0.5 or h > _G.SUNSET - 0.25:
		return false
	return int(_G.weekday) >= 5 or _G.moment == "afternoon" or _G.moment == "evening"

## whether anybody would see children come or go here: you are by it, or it is in front of the camera
func _watched(z: Dictionary) -> bool:
	var c: Vector2 = z["c"]
	var r: float = z["r"]
	if (_G.player.p as Vector2).distance_to(c) < r + 6.0:
		return true
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return false
	for q: Vector2 in [Vector2.ZERO, Vector2(r, 0.0), Vector2(-r, 0.0), Vector2(0.0, r), Vector2(0.0, -r)]:
		var m := c + q
		var at := Vector3(m.x, MapData.foot(m) + 0.7, m.y)
		if cam.global_position.distance_to(at) < 150.0 and cam.is_position_in_frustum(at):
			return true
	return false

## the self-test: everybody out to play, or home, at once (and the clock leaves them so a while)
func send_all(out: bool) -> void:
	_hold = 30.0
	for z: Dictionary in plays:
		z["out"] = out
		for k: Dictionary in z["kids"]:
			_send(z, k, out)

func _send(z: Dictionary, k: Dictionary, out: bool) -> void:
	var n = k["n"]
	if not is_instance_valid(n):
		return
	n.y = 0.0
	n.inner.rotation.x = 0.0
	n.inner.position.y = 0.0
	n.away = not out
	n.visible = out
	n.p = (z["free"] as Array).pick_random()
	_stand(z, k)
	if not out:
		n.state = "busy"
	n.sync()

## standing about where they are, turned to the nearest toy
func _stand(z: Dictionary, k: Dictionary) -> void:
	var n = k["n"]
	n.y = 0.0
	n.state = "idle"
	n.home = n.p
	k["do"] = "stand"
	k["t"] = randf_range(2.0, 6.0)
	var face: Vector2 = z["c"]
	var best := 1e9
	for s: Dictionary in z["seats"] + z["riders"]:
		var d: float = (n.p as Vector2).distance_to(s["p"])
		if d < best:
			best = d
			face = s["p"]
	var fv2: Vector2 = face - (n.p as Vector2)
	if fv2.length() > 0.1:
		n.h = atan2(fv2.x, fv2.y)

## what next: a go on a swing, on a spring rider, or off to stand somewhere else
func _next(z: Dictionary, k: Dictionary) -> void:
	var taken: Array = []
	for o: Dictionary in z["kids"]:
		if o != k and (o["do"] in ["ride", "swing"] or (o["do"] == "run" and o["then"] in ["ride", "swing"])):
			taken.append(o["toy"])
	var go: Vector2 = (z["free"] as Array).pick_random()
	k["then"] = "stand"
	var r := randf()
	var pick: Array = []
	if r < 0.35:
		pick = [z["seats"], "swing"]
	elif r < 0.6:
		pick = [z["riders"], "ride"]
	if not pick.is_empty():
		var options: Array = (pick[0] as Array).duplicate()
		options.shuffle()
		for s: Dictionary in options:
			if not taken.has(s):
				go = (s["p"] as Vector2) + (s["f"] as Vector2) * 0.9
				k["then"] = pick[1]
				k["toy"] = s
				break
	_run_to(z, k, go)

func _run_to(z: Dictionary, k: Dictionary, go: Vector2) -> void:
	var n = k["n"]
	var way: Array = []
	if not Geometry2D.is_point_in_polygon(n.p, z["rubber"]):        # (outside, after a fall: in by the open end)
		way.append_array(z["gate"])
	way.append(go)
	k["way"] = way
	k["do"] = "run"
	k["stuck"] = 0.0
	n.state = "busy"

func _kid(z: Dictionary, k: Dictionary, dt: float) -> void:
	var n = k["n"]
	if not is_instance_valid(n) or n.away:
		return
	if n.state == "fly" or n.state == "down":
		k["do"] = "stand"
		k["t"] = 2.0
		return
	if _G.dlg != null and _G.dlg.get("from") == n:        # (you are talking to them: they stop and listen)
		if k["do"] != "stand":
			_off(k)
			_stand(z, k)
		k["t"] = maxf(float(k["t"]), 2.0)
		return
	match String(k["do"]):
		"stand":
			if n.state != "idle":
				_stand(z, k)
			k["t"] = float(k["t"]) - dt
			if randf() < dt * 0.3:
				n.hop()
			if float(k["t"]) <= 0.0:
				_next(z, k)
		"run":
			var way: Array = k["way"]
			if way.is_empty():
				_arrive(z, k)
				return
			var goal: Vector2 = way[0]
			var gv: Vector2 = goal - n.p
			if gv.length() < 0.35:
				way.pop_front()
				k["stuck"] = 0.0
				return
			var dir: Vector2 = gv.normalized()
			var was: Vector2 = n.p
			var sp: float = k["speed"]
			n.walk(dir, sp)
			n.h = lerp_angle(n.h, atan2(dir.x, dir.y), 1.0 - exp(-10.0 * dt))
			n.anim(true, dt, sp)
			n.sync()
			k["stuck"] = float(k["stuck"]) + dt if n.p.distance_to(was) < sp * dt * 0.3 else 0.0
			if float(k["stuck"]) > 0.8:                # (something in the way: they stop where they are)
				way.clear()
				k["then"] = "stand"
		"ride", "swing":
			var toy: Dictionary = k["toy"]
			var f: Vector2 = toy["f"]
			var rock: float = sin(Time.get_ticks_msec() / 1000.0 * (6.0 if k["do"] == "ride" else 2.2) + float(k["a"]))
			if k["do"] == "ride":
				n.p = toy["p"]
				n.y = RIDER_UP + absf(rock) * 0.06
				n.inner.rotation.x = rock * 0.12
			else:
				n.p = (toy["p"] as Vector2) + f * rock * 0.1
				n.y = SEAT_UP
				n.inner.rotation.x = rock * 0.08
			n.h = atan2(f.x, f.y)
			n.anim(false, dt, 0.0)
			n.sync()
			k["t"] = float(k["t"]) - dt
			if float(k["t"]) <= 0.0:
				_off(k)
				_stand(z, k)

func _arrive(z: Dictionary, k: Dictionary) -> void:
	var n = k["n"]
	if k["then"] in ["ride", "swing"] and not (k["toy"] as Dictionary).is_empty():
		k["do"] = k["then"]
		k["t"] = randf_range(5.0, 11.0)
		k["a"] = randf() * TAU
		n.hop()
	else:
		_stand(z, k)

## off the rider or the swing, on to the floor in front of it
func _off(k: Dictionary) -> void:
	var n = k["n"]
	if k["do"] in ["ride", "swing"]:
		var toy: Dictionary = k["toy"]
		n.p = (toy["p"] as Vector2) + (toy["f"] as Vector2) * 0.9
		n.inner.rotation.x = 0.0
		n.hop()
	n.y = 0.0

## a recording of children at play (ninos.gd's), looped here while they are out, fading with distance
func _add_sound(z: Dictionary) -> void:
	var s = load(KID_SOUND) if ResourceLoader.exists(KID_SOUND) else null
	if s == null:
		return
	s.loop = true
	var p := AudioStreamPlayer3D.new()
	p.stream = s
	p.bus = "SFX"
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	p.unit_size = 8.0
	p.max_distance = KID_HEARD
	p.volume_db = -60.0
	add_child(p)
	var c: Vector2 = z["c"]
	p.global_position = Vector3(c.x, MapData.foot(c) + 1.0, c.y)
	z["snd"] = p

func _hear(dt: float) -> void:
	var in_world: bool = _G.phase in ["play", "free", "talking", "failed", "flyover", "cutscene", "boxing", "ajedrez"] and not _G.paused and not _G.map_open
	for z: Dictionary in plays:
		var p: AudioStreamPlayer3D = z["snd"]
		if p == null:
			continue
		var want: float = KID_DB if in_world and bool(z["out"]) and p.global_position.distance_to(_G.player.global_position) < KID_HEARD + 10.0 else -60.0
		p.volume_db = move_toward(p.volume_db, want, 30.0 * dt)
		if p.volume_db > -58.0 and not p.playing:
			p.play(randf() * p.stream.get_length())
		elif p.volume_db <= -59.0 and p.playing:
			p.stop()

# ---------------- night ----------------
func set_lit(on: bool) -> void:
	lamp_lit = on
	if _lit != null:
		_lit.visible = on

func _process(dt: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game:
		var h := float(game.clock)
		var on := h < 7.5 or h >= 20.0
		if on != lamp_lit:
			set_lit(on)
	# the children
	if not fits or plays.is_empty():
		return
	if _G == null:
		if game == null or not game.get("_booted"):
			return
		_G = game
		_make_kids()
	_hear(dt)
	if _G.paused or _G.phase == "title":
		return
	_hold = maxf(_hold - dt, 0.0)
	_kid_t -= dt
	if _kid_t <= 0.0 and _hold <= 0.0:
		_kid_t = KID_LOOK
		var want := _play_time()
		for z: Dictionary in plays:
			if want != bool(z["out"]) and not _watched(z):
				z["out"] = want
				for k: Dictionary in z["kids"]:
					_send(z, k, want)
	for z: Dictionary in plays:
		if not bool(z["out"]) or (_G.player.p as Vector2).distance_squared_to(z["c"]) > KID_FAR * KID_FAR:
			continue
		for k: Dictionary in z["kids"]:
			_kid(z, k, dt)
