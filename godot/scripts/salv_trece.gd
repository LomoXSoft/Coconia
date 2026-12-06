extends "res://scripts/obra.gd"
## House 13 of the pedestrian Calle del Salvador, north side of its east arm, between the Super Bazar's house on the west
## (salvador_11, salv_bazar.gd) and house 15 on the east: house salvador_13 of the map, built by hand (the user, 2 Dec
## 2026: «Sigue con la 13»).
##
## Three storeys. Below, buff facing brick up to the first floor; from the west: two white conduits down the edge, a
## shop let into the brick, its frame of brown varnished wood well back (a narrow glazed door with its transom, a wide
## pane papered over from inside: the shop is empty), a brick pier with a brick-faced meter hatch and a smaller one at its
## foot, the house door well back in its brick porch: two black leaves in raised panels under a dark fanlight, up a step
## of white marble. A bundle of cables along the top of the brick, a white junction box. Above, white render: on the first
## floor two balconies on white slabs with black iron railings of bellied bars, their doors framed in brown brick (the
## west one behind a wooden roller blind let right down, the east one glazed, its blind up); on the second floor two
## windows framed in brown brick on brick sills (the west blind down, the east one part way); a cornice of brown brick
## stepping out in three courses, a grey gutter, a range of tiles to the street, the downpipe at the east end.
##
## Sources: Street View, November 2024 («13 C. Salvador», «15 C. Salvador»): what each thing is and the order they come
## in, their sizes against the door (1.4 m), the depths of the shop and the porch from oblique shots. The map's front
## (7.37 m). Mine: the inside of the porch and the shop, how far each blind is down, the cornice's courses, the tiles.
## Left out: the house number. The red hanging sign «CASA COMPLETO» at the west end and the white conduits by it are on
## the Super Bazar's last pilaster (salv_bazar.gd's house), but they are built here (the user, 2 Dec 2026, with a photo:
## «Falta el banderín y el cartel de casa completo»).
##
## Frame: origin at the front's west end (the map's hd.o), +x along it eastwards, +z out of it (south, the street).

const HOUSE := "salvador_13"
const BRICK_TOP := 3.1                    # where the brick ends and the render begins (the first floor's slab)
const F1 := 3.35                          # the first floor (the balconies' tops)
const F2 := 6.3                           # the second floor
const EAVE_Y := 8.95                      # the cornice's top
const RANGE := 3.0                        # the tiles' range back from the front
const PITCH := 0.3
const EAVE := 0.36                        # how far the tiles come out
const SHOP := [0.76, 4.18, 2.66]          # the shop's hole in the brick: x0, x1, head
const SHOP_IN := 0.45                     # how far back its frame stands
const SHOP_DOOR := 1.75                   # where its door ends and the big pane begins
const DOOR := [5.44, 6.84, 2.66]          # the porch's hole: x0, x1, head
const DOOR_IN := 0.65                     # how far back the door stands
const HATCH := Rect2(4.58, 0.85, 0.61, 0.77)
const HATCH_LOW := Rect2(4.7, 0.06, 0.35, 0.26)
const BAYS := [2.26, 5.72]                # the bays' middles (balcony doors below, windows above; from the level shot)
const BAL_DOOR_W := 1.3
const BAL_DOOR_H := 2.2
const WIN_W := 1.2
const WIN_SILL := 0.75                    # over the second floor
const WIN_H := 1.15
const BAL_W := 2.3
const BAL_OUT := 0.55
const BAL_T := 0.25
const SURROUND := 0.12                    # the brown brick round the bays
const CABLE_Y := 2.99                     # (under the slabs)
const BOX := Rect2(4.28, 3.38, 0.3, 0.38) # the white junction box (over the pier east of the shop)
const PLATE := Rect2(0.5, 2.38, 0.16, 0.2) # a little alarm plate (white, a red band; no name)
const SIGN_X := -0.28                     # the red hanging sign, on the bazaar's last pilaster (x < 0: house 11's)
const SIGN := Rect2(0.32, 2.4, 0.62, 0.52) # ...out from the wall (z) and up (y): where its board is
const SIGN_RED := 0xc22a2c

const WOOD := 0x6a4a34                    # the shop's varnished frame
const WOOD_D := 0x4e3424
const PAPER := 0xeeece4
const BLACK := 0x15171a
const BLACK_P := 0x202328
const BLIND := 0x8a5a36                   # the wooden roller blinds
const BLIND_D := 0x6e4528
const FRAME := 0x7a4e2e                   # the windows' wooden frames
const GLASS := 0x27313a
const GUTTER := 0x8a8c8e
const CABLE := 0x111214
const CONDUIT := 0xe4e4e0

var openings := 0
var balconies := 0
var fits := false
var out_of := Vector2.ZERO
var feet: Array = []                      # the shop's and the door's feet over the street before them
var grounds: Array = []
var top_y := EAVE_Y
var letrero := false                      # the «CASA COMPLETO» sign hung
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the buff facing brick of the ground floor (as salv_bar.gd's)
			m = Tex.mat(Tex.pick("brick_buff") + "@1.15", Color(1.14, 1.26, 1.34))      # (pale buff, nearly grey: casas.gd's own tint for it)
		"rojo":             # the brown brick round the bays and in the cornice
			m = Tex.mat("medieval_red_brick", Color(0.92, 0.78, 0.7))
		"revoco":           # the white render above
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.95)), 0.12)
		"medianera":        # the walls on the neighbours' side and on the yards
			m = Tex.mat("painted_plaster_wall", Color(0.84, 0.81, 0.75))
		"marmol":
			m = _glow(Tex.mat("granular_concrete", Color(0.93, 0.92, 0.9)), 0.12)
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
	for k in range(9):
		var h := MapData.height(spot(_ln * k / 8.0, 0.45))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02
	transform.origin.y = level
	W.add_child(self)
	var lid: Array = []
	var on_front: Array = []
	var found := 0
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var q := _here(p)
		var f := false
		if p.distance_to(pa) < 0.05:
			f = true
			q = Vector2.ZERO
		elif p.distance_to(pb) < 0.05:
			f = true
			q = Vector2(_ln, 0.0)
		if f:
			found += 1
		on_front.append(f)
		lid.append(q)
	fits = found == 2
	var rn := lid.size()
	var skip: Array = []
	for i in range(rn):
		if on_front[i] and on_front[(i + 1) % rn]:
			skip.append(i)
	ring_walls(lid, -1.5, EAVE_Y, "medianera", skip)
	home()
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds.append(ground(x, 0.4))
	_bajo()
	_alto()
	_tejado(lid)
	_commit()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, EAVE_Y)

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _gx(x: float) -> float:
	return ground(x, 0.4)

# ---------------- the ground floor ----------------
func _bajo() -> void:
	home()
	var g_sh := _gx((SHOP[0] + SHOP[1]) / 2.0)
	var g_dr := _gx((DOOR[0] + DOOR[1]) / 2.0)
	var sh := Rect2(SHOP[0], g_sh, SHOP[1] - SHOP[0], SHOP[2] - g_sh)
	var dr := Rect2(DOOR[0], g_dr, DOOR[1] - DOOR[0], DOOR[2] - g_dr)
	masonry(0.0, _ln, -1.5, BRICK_TOP, [sh, dr], [], "ladrillo", "ladrillo")
	_hueco(sh, SHOP_IN)
	_tienda(sh)
	_hueco(dr, DOOR_IN)
	_portal(dr)
	# the meter hatches, faced with the same brick, a thin dark joint round them
	for r: Rect2 in [HATCH, HATCH_LOW]:
		var g := _gx(r.get_center().x)
		var rr := Rect2(r.position.x, g + r.position.y, r.size.x, r.size.y)
		box(rr.position.x, rr.position.y, 0.0, rr.size.x, rr.size.y, 0.012, "ladrillo")
		for q in [[rr.position.x - 0.01, rr.position.y - 0.01, rr.size.x + 0.02, 0.01], [rr.position.x - 0.01, rr.end.y, rr.size.x + 0.02, 0.01],
				[rr.position.x - 0.01, rr.position.y, 0.01, rr.size.y], [rr.end.x, rr.position.y, 0.01, rr.size.y]]:
			box(q[0], q[1], 0.0, q[2], q[3], 0.006, 0x4a4038)
		box(rr.end.x - 0.08, rr.get_center().y - 0.02, 0.012, 0.03, 0.04, 0.008, 0x3a3a3a)
	# the little alarm plate high on the west pier: white, a red band, no name
	var gp := _gx(PLATE.get_center().x)
	box(PLATE.position.x, gp + PLATE.position.y, 0.0, PLATE.size.x, PLATE.size.y, 0.015, 0xf2f2ee)
	box(PLATE.position.x + 0.01, gp + PLATE.end.y - 0.07, 0.015, PLATE.size.x - 0.02, 0.05, 0.004, 0xc8282a)
	# the two white conduits down the bazaar's last pilaster, into the cables, and the red sign hung by them
	for cx in [-0.38, -0.2]:
		var g0 := _gx(cx)
		drum(Vector3(cx, g0 - 0.05, 0.235), 0.028, 0.028, CABLE_Y - 0.04 - g0 + 0.05, CONDUIT, 8)
	_casa_completo()
	# the cables along the top of the brick, the white box, its lead
	for k in range(3):
		var y := CABLE_Y + k * 0.025
		bar(Vector3(0.0, y, 0.03 + k * 0.012), Vector3(_ln, y - 0.02, 0.03 + k * 0.012), 0.016, 0.016, CABLE)
	box(BOX.position.x, BOX.position.y, 0.0, BOX.size.x, BOX.size.y, 0.12, 0xe8e6de)
	box(BOX.position.x + 0.02, BOX.position.y + 0.02, 0.12, BOX.size.x - 0.04, BOX.size.y - 0.04, 0.008, 0xd8d6ce)
	bar(Vector3(BOX.get_center().x, BOX.position.y, 0.06), Vector3(BOX.get_center().x + 0.05, CABLE_Y + 0.05, 0.05), 0.014, 0.014, CABLE)

## the red sign hung out from the wall: «CASA COMPLETO» in white on both faces, its iron bracket over it
func _casa_completo() -> void:
	var x := SIGN_X
	var z0 := SIGN.position.x
	var z1 := SIGN.end.x
	var y0 := _gx(x) + SIGN.position.y
	var y1 := y0 + SIGN.size.y
	box(x - 0.03, y0, z0, 0.06, y1 - y0, z1 - z0, SIGN_RED)
	box(x - 0.034, y0 + 0.02, z0 + 0.02, 0.068, y1 - y0 - 0.04, 0.012, 0x8a1a1c)        # its rim, darker, front and back edges
	box(x - 0.034, y0 + 0.02, z1 - 0.032, 0.068, y1 - y0 - 0.04, 0.012, 0x8a1a1c)
	bar(Vector3(x, y1 + 0.08, 0.12), Vector3(x, y1 + 0.08, z1 + 0.04), 0.025, 0.025, IRON)   # the bracket
	bar(Vector3(x, y1 + 0.08, 0.12), Vector3(x, y1 - 0.2, 0.12), 0.025, 0.025, IRON)
	for zz in [z0 + 0.08, z1 - 0.08]:
		bar(Vector3(x, y1 + 0.08, zz), Vector3(x, y1, zz), 0.012, 0.012, IRON)
	var zc := (z0 + z1) / 2.0
	for side in [1.0, -1.0]:
		for e in [["CASA", 0.36], ["COMPLETO", 0.15]]:
			var at := Vector3(x + 0.034 * side, y0 + float(e[1]), zc)
			var l := _text(String(e[0]), at, 64, 0xf6f2ea, 0.0016)
			l.double_sided = false
			l.transform = _xf * Transform3D(Basis(Vector3.UP, PI / 2.0 * side), at)
	letrero = true

## a hole let into the brick going back past the masonry's own reveal (DEEP) to `deep`: its sides, its head, its floor
func _hueco(r: Rect2, deep: float) -> void:
	var back := -deep - 0.02
	var len_in := deep - DEEP + 0.03
	box(r.position.x, r.position.y - 0.3, back, 0.004, r.size.y + 0.3, len_in, "ladrillo")
	box(r.end.x - 0.004, r.position.y - 0.3, back, 0.004, r.size.y + 0.3, len_in, "ladrillo")
	box(r.position.x + 0.004, r.end.y - 0.004, back, r.size.x - 0.008, 0.004, len_in, "ladrillo")

## the shop: its floor of pale stone, the brown varnished frame well back, the narrow glazed door with a transom, the wide
## pane papered over from inside, a dark kick panel along its foot
func _tienda(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var z := -SHOP_IN
	box(a.x + 0.006, a.y - 0.1, z, r.size.x - 0.012, 0.12, SHOP_IN - 0.02, "marmol")
	var f := a.y + 0.02
	box(a.x + 0.006, f, z - 0.06, r.size.x - 0.012, b.y - f - 0.006, 0.02, 0x1a1c1e)          # what is behind (dark)
	# the frame: jambs, head, the post between the door and the pane, the transom over the door
	for q in [[a.x + 0.006, 0.08], [b.x - 0.086, 0.08], [SHOP_DOOR, 0.1]]:
		box(q[0], f, z - 0.02, q[1], b.y - f - 0.006, 0.08, WOOD)
	box(a.x + 0.006, b.y - 0.1, z - 0.02, r.size.x - 0.012, 0.094, 0.08, WOOD)
	var tr := 2.2
	box(a.x + 0.086, a.y + tr, z - 0.02, SHOP_DOOR - a.x - 0.086, 0.07, 0.08, WOOD)
	# the door: a glazed leaf, white paper behind its glass, a black pull, a round sticker
	var dx0 := a.x + 0.086
	var dx1 := SHOP_DOOR
	var lh := a.y + tr - f
	for q in [[dx0 + 0.005, f, 0.085, lh], [dx1 - 0.09, f, 0.085, lh], [dx0 + 0.09, f, dx1 - dx0 - 0.18, 0.12], [dx0 + 0.09, f + lh - 0.1, dx1 - dx0 - 0.18, 0.1]]:
		box(q[0], q[1], z - 0.01, q[2], q[3], 0.05, WOOD_D)
	box(dx0 + 0.09, f + 0.12, z + 0.01, dx1 - dx0 - 0.18, lh - 0.22, 0.004, PAPER)
	bar(Vector3(dx1 - 0.16, f + 0.85, z + 0.07), Vector3(dx1 - 0.16, f + 1.15, z + 0.07), 0.025, 0.025, 0x111111)
	drum(Vector3(dx0 + 0.3, f + 1.65, z + 0.045), 0.06, 0.06, 0.004, 0x1c1c22, 12)
	# the transom's dark glass
	box(dx0 + 0.02, a.y + tr + 0.07, z - 0.012, dx1 - dx0 - 0.04, b.y - 0.1 - a.y - tr - 0.07, 0.004, GLASS)
	# the wide pane: paper behind the glass, the dark kick panel
	var px0 := SHOP_DOOR + 0.1
	var px1 := b.x - 0.086
	box(px0, f, z - 0.015, px1 - px0, 0.22, 0.06, 0x1c1c1e)
	box(px0, f + 0.22, z - 0.016, px1 - px0, b.y - 0.1 - f - 0.22, 0.004, PAPER)
	feet.append(a.y + 0.02 - _gx((a.x + b.x) / 2.0))
	openings += 1

## the house door well back in its porch: a step of white marble, two black leaves in raised panels, a dark fanlight
func _portal(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var z := -DOOR_IN
	box(a.x + 0.006, a.y - 0.2, z, r.size.x - 0.012, 0.32, DOOR_IN + 0.02, "marmol")          # the step
	var f := a.y + 0.12
	door_frame(Rect2(a.x + 0.1, f, r.size.x - 0.2, b.y - f - 0.1), 0.094, 0.06, BLACK, 0.0, z - 0.04)
	var top := 2.32
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.1, mid - 0.005], [mid + 0.005, b.x - 0.1]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, f, z - 0.04, x1 - x0, a.y + top - f, 0.05, BLACK)
		for p in [[0.15, 0.55], [0.75, 1.5], [1.65, top - 0.12 - 0.15]]:          # (from the step)
			var y0: float = f + float(p[0])
			var y1: float = f + float(p[1])
			box(x0 + 0.08, y0, z + 0.01, x1 - x0 - 0.16, y1 - y0, 0.02, BLACK_P)
			box(x0 + 0.12, y0 + 0.04, z + 0.03, x1 - x0 - 0.24, y1 - y0 - 0.08, 0.012, BLACK)
	ball(Vector3(mid - 0.2, f + 1.45, z + 0.04), 0.035, 0xb89a50)                                 # the knocker
	box(mid - 0.23, f + 1.32, z + 0.01, 0.06, 0.03, 0.02, 0xb89a50)
	box(a.x + 0.1, a.y + top, z - 0.04, r.size.x - 0.2, 0.06, 0.06, BLACK)                        # the fanlight
	box(a.x + 0.1, a.y + top + 0.06, z - 0.03, r.size.x - 0.2, b.y - 0.1 - a.y - top - 0.06, 0.006, GLASS)
	feet.append(f - _gx((a.x + b.x) / 2.0))
	openings += 1

# ---------------- the floors above ----------------
func _alto() -> void:
	home()
	var holes: Array = []
	for cx: float in BAYS:
		holes.append(Rect2(cx - BAL_DOOR_W / 2.0, F1, BAL_DOOR_W, BAL_DOOR_H))
		holes.append(Rect2(cx - WIN_W / 2.0, F2 + WIN_SILL, WIN_W, WIN_H))
	masonry(0.0, _ln, BRICK_TOP, EAVE_Y - 0.36, holes, [], "revoco", "revoco")
	for i in range(BAYS.size()):
		var cx: float = BAYS[i]
		var d := Rect2(cx - BAL_DOOR_W / 2.0, F1, BAL_DOOR_W, BAL_DOOR_H)
		var w := Rect2(cx - WIN_W / 2.0, F2 + WIN_SILL, WIN_W, WIN_H)
		_marco(d, false)
		_marco(w, true)
		_balcon(cx)
		if i == 0:
			_persiana(d, 1.0)
			_persiana(w, 1.0)
		else:
			_puerta_cristal(d)
			_ventana(w, 0.3)

## the brown brick round a bay: jambs and a head of soldiers, and under a window its sill
func _marco(r: Rect2, sill: bool) -> void:
	var s := SURROUND
	box(r.position.x - s, r.position.y, 0.0, s, r.size.y, 0.02, "rojo")
	box(r.end.x, r.position.y, 0.0, s, r.size.y, 0.02, "rojo")
	box(r.position.x - s, r.end.y, 0.0, r.size.x + 2.0 * s, 0.2, 0.025, "rojo")
	if sill:
		box(r.position.x - s - 0.03, r.position.y - 0.07, 0.0, r.size.x + 2.0 * s + 0.06, 0.07, 0.07, "rojo")

## a wooden roller blind `down` of the way down a bay, its box at the head, a wooden frame round it
func _persiana(r: Rect2, down: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.2
	box(a.x + 0.004, a.y, z - 0.08, r.size.x - 0.008, r.size.y, 0.02, GLASS)
	var h := (r.size.y - 0.2) * down
	box(a.x + 0.05, b.y - 0.2 - h, z, r.size.x - 0.1, h, 0.02, BLIND)
	var y := b.y - 0.2 - h + 0.05
	while y < b.y - 0.22:
		box(a.x + 0.05, y, z + 0.02, r.size.x - 0.1, 0.01, 0.006, BLIND_D)
		y += 0.055
	box(a.x + 0.004, b.y - 0.2, z - 0.02, r.size.x - 0.008, 0.196, 0.06, BLIND_D)
	for q in [[a.x + 0.004, 0.046], [b.x - 0.05, 0.046]]:
		box(q[0], a.y, z - 0.02, q[1], r.size.y - 0.2, 0.05, FRAME)
	openings += 1

## the east balcony's door: two glazed leaves of brown wood, the blind rolled up in its box
func _puerta_cristal(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var z := -0.2
	box(a.x + 0.004, a.y, z - 0.08, r.size.x - 0.008, r.size.y - 0.2, 0.02, 0x1d2328)
	box(a.x + 0.004, b.y - 0.2, z - 0.02, r.size.x - 0.008, 0.196, 0.06, BLIND_D)
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.004, mid], [mid, b.x - 0.004]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		for q in [[x0, a.y, 0.07, r.size.y - 0.2], [x1 - 0.07, a.y, 0.07, r.size.y - 0.2], [x0, a.y, x1 - x0, 0.3], [x0, b.y - 0.27, x1 - x0, 0.07]]:
			box(q[0], q[1], z, q[2], q[3], 0.05, FRAME)
		box(x0 + 0.07, a.y + 0.3, z + 0.02, x1 - x0 - 0.14, r.size.y - 0.57, 0.006, GLASS)
	openings += 1

## the east window of the second floor: two glazed leaves of brown wood, its blind part way down
func _ventana(r: Rect2, down: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.2
	box(a.x + 0.004, a.y, z - 0.08, r.size.x - 0.008, r.size.y, 0.02, 0x1d2328)
	var h := (r.size.y - 0.2) * down
	box(a.x + 0.05, b.y - 0.2 - h, z + 0.06, r.size.x - 0.1, h, 0.016, BLIND)
	var y := b.y - 0.2 - h + 0.05
	while y < b.y - 0.22:
		box(a.x + 0.05, y, z + 0.076, r.size.x - 0.1, 0.008, 0.005, BLIND_D)
		y += 0.055
	box(a.x + 0.004, b.y - 0.2, z - 0.02, r.size.x - 0.008, 0.196, 0.1, BLIND_D)
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.004, mid], [mid, b.x - 0.004]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		for q in [[x0, a.y, 0.06, r.size.y - 0.2], [x1 - 0.06, a.y, 0.06, r.size.y - 0.2], [x0, a.y, x1 - x0, 0.06], [x0, b.y - 0.26, x1 - x0, 0.06]]:
			box(q[0], q[1], z, q[2], q[3], 0.05, FRAME)
		box(x0 + 0.06, a.y + 0.06, z + 0.02, x1 - x0 - 0.12, r.size.y - 0.32, 0.006, GLASS)
	openings += 1

## a balcony: its white slab with a brown tile nosing, and its black iron railing of bellied bars on three sides
func _balcon(cx: float) -> void:
	var x0 := cx - BAL_W / 2.0
	var x1 := cx + BAL_W / 2.0
	box(x0, F1 - BAL_T, 0.0, BAL_W, BAL_T, BAL_OUT, "revoco")
	box(x0 - 0.01, F1 + 0.002, 0.004, BAL_W + 0.02, 0.025, BAL_OUT + 0.011, 0x9a5a3a)      # (4 mm off the wall: the jambs' backs)
	var y0 := F1 + 0.025
	var top := 1.0
	var zf := BAL_OUT - 0.06
	# posts at the front corners, the handrail and the foot rail round the three sides
	for px in [x0 + 0.04, x1 - 0.04]:
		box(px - 0.025, y0, zf - 0.025, 0.05, top + 0.04, 0.05, IRON)
		ball(Vector3(px, y0 + top + 0.08, zf), 0.035, IRON)
	box(x0 + 0.04, y0 + top - 0.04, zf - 0.025, x1 - x0 - 0.08, 0.045, 0.05, IRON)
	box(x0 + 0.04, y0 + 0.08, zf - 0.015, x1 - x0 - 0.08, 0.03, 0.03, IRON)
	for sx in [x0 + 0.04, x1 - 0.04]:
		box(sx - 0.02, y0 + top - 0.04, 0.0, 0.04, 0.045, zf, IRON)
		box(sx - 0.015, y0 + 0.08, 0.0, 0.03, 0.03, zf, IRON)
	# the bars, each with its belly
	var n := int((x1 - x0 - 0.08) / 0.12)
	for i in range(1, n):
		var x := x0 + 0.04 + (x1 - x0 - 0.08) * i / n
		box(x - 0.009, y0 + 0.11, zf - 0.009, 0.018, top - 0.15, 0.018, IRON)
		ball(Vector3(x, y0 + 0.45, zf), 0.03, IRON, 1.8, 8, 5)
	for sx in [x0 + 0.04, x1 - 0.04]:
		for k in range(1, 4):
			var z := zf * k / 4.0
			box(sx - 0.009, y0 + 0.11, z - 0.009, 0.018, top - 0.15, 0.018, IRON)
			ball(Vector3(sx, y0 + 0.45, z), 0.03, IRON, 1.8, 8, 5)
	balconies += 1

# ---------------- the roof ----------------
## the brown brick cornice in three courses stepping out, the grey gutter, a range of tiles falling to the street from a
## ridge 3 m back, flat behind; the downpipe at the east end
func _tejado(lid: Array) -> void:
	home()
	box(0.0, EAVE_Y - 0.36, 0.0, _ln, 0.12, 0.06, "rojo")
	box(0.0, EAVE_Y - 0.24, 0.0, _ln, 0.12, 0.14, "rojo")
	box(0.0, EAVE_Y - 0.12, 0.0, _ln, 0.12, 0.24, "rojo")
	pieces += 1
	var poly := PackedVector2Array(lid)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, EAVE_Y - 0.02, a.y), Vector3(b.x, EAVE_Y - 0.02, b.y), Vector3(c.x, EAVE_Y - 0.02, c.y), 0x8f8a80, Vector3.UP)
	var y0 := EAVE_Y + 0.04
	var zb := -RANGE
	var yb := y0 + PITCH * (EAVE - zb)
	top_y = yb
	roof([Vector3(0.02, y0, EAVE), Vector3(_ln - 0.02, y0, EAVE), Vector3(_ln - 0.02, yb, zb), Vector3(0.02, yb, zb)])
	ridge(Vector3(0.02, yb, zb), Vector3(_ln - 0.02, yb, zb))
	# the gutter along the eaves
	box(0.0, EAVE_Y - 0.06, EAVE - 0.02, _ln, 0.1, 0.1, GUTTER)
	# the back wall up under the tiles and the two ends (over the neighbours)
	box(0.0, EAVE_Y - 0.02, zb - 0.05, _ln, yb - EAVE_Y + 0.02, 0.05, "medianera")
	for e in [[0.03, -1.0], [_ln - 0.03, 1.0]]:
		var ex: float = e[0]
		var a3 := Vector3(ex, EAVE_Y - 0.02, 0.0)
		var b3 := Vector3(ex, yb, zb)
		var c3 := Vector3(ex, EAVE_Y - 0.02, zb)
		var f3 := Vector3(ex, y0 + PITCH * EAVE, 0.0)
		quad(a3, c3, b3, f3, "medianera", Vector3(float(e[1]), 0, 0))
	# the downpipe: from the gutter back to the wall, then down to the street
	var px := _ln - 0.1
	var gd := _gx(px)
	bar(Vector3(px, EAVE_Y - 0.02, EAVE + 0.02), Vector3(px, EAVE_Y - 0.5, 0.07), 0.07, 0.07, GUTTER)
	drum(Vector3(px, gd - 0.05, 0.07), 0.04, 0.04, EAVE_Y - 0.5 - gd + 0.05, GUTTER, 10)
	box(px - 0.06, gd, 0.02, 0.12, 0.25, 0.12, 0x7a7c7e)                                          # its shoe at the foot
