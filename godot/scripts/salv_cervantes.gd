extends "res://scripts/obra.gd"
## The corner block of the Calle del Salvador and the Calle de Cervantes, south side: house cervantes_2 of the map, built by
## hand (the pedestrian stretch, the user to Pretil: «La idea es hacer a mano toda la zona peatonal, si queda alguna casa
## hay que ponerse con ella»; after the stone building of the Arcos, «Edificio de piedra y ahora volvemos»).
##
## A block of flats of 1981, three storeys, its front bending round from the Calle de Cervantes into the Salvador. The
## ground floor clad in big grey stone slabs; the two floors over it in white render, standing out over both streets.
## Down the Cervantes, from the south: a garage door (glass blocks over a white door), the iron gate of the flats' hall,
## the street's name plate. Round the corner and along the Salvador: the insurance office «Seguros Santamaría» (the
## user's name for this same insurer, 30 Nov 2026) under its blue fascia, its two big windows and a narrower one; its
## blue door with the stairs up behind the glass; the clothes shop's two windows with their mannequins (maniqui.gd) and a
## carved plaque over them with its name, «Modas Aldonza» (the user, 3 Dec 2026: «Invéntate el nombre»); at the west end the gate of the flats' second hall
## and an air conditioner over it. Upstairs: balconies with black iron rails at the Cervantes's south end and all round the
## corner over the insurance office (two air conditioners on the first floor's), windows with their beige blinds down, and
## two glazed aluminium bays at the west end, one on each floor. A flat roof behind a thin brown eave.
##
## Sources: Street View, November 2024 («11» and «13 C. Salvador», «12 C. Salvador» from the west, «6 C. Cervantes»
## from the south): what each thing is and where, their sizes against the doors and the storeys, the overhangs (more over
## the Salvador than over the Cervantes). The map's fronts (8.9 m to the Cervantes, 6.1 + 13.8 m to the Salvador). Mine:
## the sizes read by eye, the rooms behind the glass, the shops' hours. Left out: the house numbers, the brands (the alarm
## and air-conditioner labels, the posters' photos: the posters here are words only).
##
## Frame: the town's own (x east, z south), lifted to the level of the fronts' ground: points of the map are points here.

const HOUSE := "cervantes_2"
const ManiquiS = preload("res://scripts/maniqui.gd")
const GF_TOP := 3.2                       # the ground floor's top: the overhang's underside
const F1 := 3.45                          # the first floor
const F2 := 6.35                          # the second floor
const ROOF_Y := 9.1                       # the flat roof
const TOP := 9.3                          # the eave's top
const VC := 0.3                           # how far the floors above stand out over the Cervantes...
const VS := 0.6                           # ...and over the Salvador
# the ground floor (x along each front from its start: the Cervantes from the south, the Salvador from the corner westwards)
const GARAGE := [0.35, 2.45]
const GATE_C := [2.85, 3.95]
const PLATE_C := [4.6, 2.5]               # the street's name plate: x, its foot over the ground
const INS_WINS := [[0.3, 2.0], [2.4, 4.1], [4.5, 5.8]]      # the insurance office's windows (the corner's front)
const INS_DOOR := [0.35, 1.35]            # its door (the Salvador's long front)
const SHOP_A := [1.75, 4.95]              # the clothes shop's windows: the first with its glass door at the west end
const SHOP_DOOR := 0.95
const SHOP_B := [5.45, 10.6]
const GATE_S := [11.3, 12.4]
const WIN_SILL := 0.6                     # the shop windows' sill over the street, and their head
const WIN_HEAD := 2.55
# the floors above (x along each upper front, from the same ends)
const BAL_C := [0.0, 2.6]                 # the Cervantes's south balconies (both floors), their doors
const BAL_C_DOOR := [0.55, 1.75]
const WIN_C := [4.3, 5.5]
const UP_W := [[1.3, 2.5], [4.3, 5.5], [7.3, 8.5]]      # the Salvador's windows
const BAY := [9.8, 12.6]                  # its glazed bays at the west end
const BAY_OUT := 0.45

const WHITE_AL := 0xeeeeea
const BROWN_AL := 0x4a3426
const GLASS := 0x27313a
const HIERRO := 0x17181b
const BLIND := 0xd6c6a2
const BLIND_D := 0xb9a982
const INS_BLUE := 0x1e4fa3
const CURTAIN := 0xeeebe4

var openings := 0
var balconies := 0
var bays := 0
var mannequins := 0
var fits := false
var faces := {}
var grounds: Array = []
var feet: Array = []
var shop_open := true
var shutters := 0
var _shut: Node3D                         # the insurance office's shutter
var _shut2: Node3D                        # the clothes shop's
var ins_open := true
var _s := Vector2.ZERO                    # the ring's corners on the streets: the Cervantes's south end, the corner, the
var _k := Vector2.ZERO                    # bend on the Salvador, the Salvador's west end
var _m := Vector2.ZERO
var _w := Vector2.ZERO
var _sv := Vector2.ZERO                   # the same out over the streets (the floors above)
var _kv := Vector2.ZERO
var _mv := Vector2.ZERO
var _wv := Vector2.ZERO
var _lid: Array = []

# the hours (mine): the day (0 Monday ... 6 Sunday) and from when to when. Shut, grey shutters come down on their doors.
const HOURS_INS := {0: [Vector2(9.0, 14.0), Vector2(16.5, 19.0)], 1: [Vector2(9.0, 14.0), Vector2(16.5, 19.0)],
	2: [Vector2(9.0, 14.0), Vector2(16.5, 19.0)], 3: [Vector2(9.0, 14.0), Vector2(16.5, 19.0)], 4: [Vector2(9.0, 14.0)]}
const SHOP_NAME := "Modas Aldonza"            # the clothes shop (made up, the user's word: «Invéntate el nombre»)
const HOURS_SHOP := {0: [Vector2(10.0, 13.5), Vector2(17.0, 20.5)], 1: [Vector2(10.0, 13.5), Vector2(17.0, 20.5)],
	2: [Vector2(10.0, 13.5), Vector2(17.0, 20.5)], 3: [Vector2(10.0, 13.5), Vector2(17.0, 20.5)],
	4: [Vector2(10.0, 13.5), Vector2(17.0, 20.5)], 5: [Vector2(10.0, 14.0)]}

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"granito":          # the ground floor's big grey slabs
			var gm := StandardMaterial3D.new()
			gm.albedo_texture = _losas_tex()
			gm.uv1_triplanar = true
			gm.uv1_triplanar_sharpness = 8.0
			gm.uv1_scale = Vector3(1.0 / 1.2, 1.0 / 0.8, 1.0 / 1.2)
			gm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			gm.roughness = 0.9
			m = gm
		"blanco":           # the white render upstairs
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.96)), 0.14)
		"sombra":           # the overhang's underside (the same render, in its own shade)
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.92, 0.9)), 0.2)
		"medianera":
			m = Tex.mat("painted_plaster_wall", Color(0.84, 0.81, 0.75))
		"cristal":          # the shops' glass, that you see the window and the mannequins through (as real_salvador.gd's)
			var cm := StandardMaterial3D.new()
			cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cm.albedo_color = Color(0.55, 0.68, 0.74, 0.22)
			cm.roughness = 0.15
			cm.metallic_specular = 0.6
			cm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = cm
		"losa":             # the balconies' slabs and the sills
			m = _glow(Tex.mat("granular_concrete", Color(0.9, 0.9, 0.88)), 0.1)
		_:
			return super(key)
	_mats[key] = m
	return m

## the slabs' own picture: two by two slabs of 0.6 x 0.4 m, each a shade of its own, speckled, dark joints between them
static var _losas_img: ImageTexture = null
static func _losas_tex() -> ImageTexture:
	if _losas_img == null:
		var w := 240
		var h := 160
		var img := Image.create(w, h, false, Image.FORMAT_RGB8)
		var shade := [0.0, 0.035, -0.03, 0.015]
		for y in range(h):
			for x in range(w):
				var jx := x % 120 < 2
				var jy := y % 80 < 2
				var v := 0.0
				if jx or jy:
					v = 0.42
				else:
					var k := int(x / 120) + 2 * int(y / 80)
					var sp := float((x * 131 + y * 71 + (x * y) % 13) % 23) / 23.0
					v = 0.72 + float(shade[k]) + 0.06 * (sp - 0.5)
				img.set_pixel(x, y, Color(v, v * 1.005, v * 1.01))
		img.generate_mipmaps()
		_losas_img = ImageTexture.create_from_image(img)
	return _losas_img

func build(world, hd: Dictionary) -> void:
	W = world
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		_lid.append(Vector2(float(raw[i]), float(raw[i + 1])))
	var want := {"w": Vector2(-59.55, 6.93), "m": Vector2(-46.11, 9.99), "k": Vector2(-40.7, 12.81), "s": Vector2(-35.79, 20.27)}
	var at := {}
	for key in want:
		for i in range(_lid.size()):
			if (_lid[i] as Vector2).distance_to(want[key]) < 0.3:
				at[key] = i
	fits = at.size() == 4 and int(at["m"]) == (int(at["w"]) + 1) % _lid.size() and int(at["k"]) == (int(at["m"]) + 1) % _lid.size() and int(at["s"]) == (int(at["k"]) + 1) % _lid.size()
	if not fits:
		push_warning("salv_cervantes.gd: the map's ring of %s is not the expected one" % HOUSE)
		return
	_w = _lid[at["w"]]
	_m = _lid[at["m"]]
	_k = _lid[at["k"]]
	_s = _lid[at["s"]]
	# the level: the street before the fronts
	var lows := 99.0
	var highs := -99.0
	for seg in [[_s, _k], [_k, _m], [_m, _w]]:
		for t in range(5):
			var p: Vector2 = (seg[0] as Vector2).lerp(seg[1], t / 4.0)
			var hh := MapData.height(p)
			lows = minf(lows, hh)
			highs = maxf(highs, hh)
	level = (lows + highs) / 2.0 + 0.02
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	# the line of the floors above, out over each street
	var dc := (_k - _s).normalized()
	var dk := (_m - _k).normalized()
	var dw := (_w - _m).normalized()
	var nc := Vector2(-dc.y, dc.x)
	var nk := Vector2(-dk.y, dk.x)
	var nw := Vector2(-dw.y, dw.x)
	_sv = _s + nc * VC
	_kv = _cross(_s + nc * VC, dc, _k + nk * VS, dk)
	_mv = _cross(_k + nk * VS, dk, _m + nw * VS, dw)
	_wv = _w + nw * VS
	# the party walls: every edge of the ring but the three on the streets
	var skip: Array = [int(at["w"]), int(at["m"]), int(at["k"])]
	ring_walls(_lid, -1.5, TOP, "medianera", skip)
	for p: Vector2 in [_s, _k, _m, _w]:
		grounds.append(_g(p + (nc + nw) * 0.2))
	_bajo_cervantes()
	_bajo_seguros()
	_bajo_salvador()
	_alto()
	_tejado(int(at["s"]), int(at["w"]))
	_commit()
	_shut = _node("Seguros cerrado")
	_cierre(INS_DOOR[0], INS_DOOR[1])
	_commit_to(_shut)
	_shut.visible = false
	_shut2 = _node("Tienda cerrada")
	_cierre(SHOP_A[1] - SHOP_DOOR, SHOP_A[1])
	_commit_to(_shut2)
	_shut2.visible = false
	_maniquies()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(_lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)

## where two lines cross (each a point and a way)
func _cross(p: Vector2, d: Vector2, q: Vector2, e: Vector2) -> Vector2:
	var den := d.x * e.y - d.y * e.x
	if absf(den) < 0.00001:
		return p
	var t := ((q.x - p.x) * e.y - (q.y - p.y) * e.x) / den
	return p + d * t

## the ground at a point of the map, over the level
func _g(p: Vector2) -> float:
	return MapData.height(p) - level

## the ground before the front being built, x along it (0.4 m out)
func _gx(x: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, 0.4)
	return _g(Vector2(p.x, p.z))

func _face_name(called: String, a: Vector2, b: Vector2) -> void:
	var d := (b - a).normalized()
	faces[called] = [(a + b) / 2.0, Vector2(-d.y, d.x)]

# ---------------- the ground floor ----------------
func _bajo_cervantes() -> void:
	var L := face(_s, _k)
	_face_name("cervantes", _s, _k)
	var gg := _gx((GARAGE[0] + GARAGE[1]) / 2.0)
	var gr := Rect2(GARAGE[0], gg - 0.05, GARAGE[1] - GARAGE[0], 2.95)
	var gt := _gx((GATE_C[0] + GATE_C[1]) / 2.0)
	var tr := Rect2(GATE_C[0], gt - 0.05, GATE_C[1] - GATE_C[0], 2.4)
	masonry(0.0, L, -1.5, GF_TOP, [gr, tr], [], "granito", "granito")
	_garaje(gr, gg)
	_cancela(tr, gt)
	_placa(PLATE_C[0], _gx(PLATE_C[0]) + PLATE_C[1], ["Calle", "Cervantes"])
	_bajante(L - 0.25)
	home()

func _bajo_seguros() -> void:
	var L := face(_k, _m)
	_face_name("seguros", _k, _m)
	var holes: Array = []
	for w in INS_WINS:
		var g := _gx((w[0] + w[1]) / 2.0)
		holes.append(Rect2(w[0], g + WIN_SILL - 0.1, w[1] - w[0], WIN_HEAD - WIN_SILL + 0.1))
	masonry(0.0, L, -1.5, GF_TOP, holes, [], "granito", "granito")
	for i in range(holes.size()):
		_escaparate(holes[i], true, i < 2)
	# the blue fascia over it all, its name on it
	var y0 := 2.66
	box(-0.02, y0, 0.0, L + 0.02, 0.46, 0.12, INS_BLUE)
	box(0.1, y0 + 0.04, 0.12, L - 0.2, 0.025, 0.004, 0x4f7fcf)
	var l := _text("Seguros Santamaría", Vector3(L * 0.45, y0 + 0.29, 0.125), 54, 0xffffff, 0.0042)
	l.double_sided = false
	var l2 := _text("SEGUROS · HOGAR · DECESOS · AUTO", Vector3(L * 0.45, y0 + 0.08, 0.125), 20, 0xd8e4f4, 0.0042)
	l2.double_sided = false
	home()

func _bajo_salvador() -> void:
	var L := face(_m, _w)
	_face_name("salvador", _m, _w)
	var gd := _gx((INS_DOOR[0] + INS_DOOR[1]) / 2.0)
	var dr := Rect2(INS_DOOR[0], gd - 0.05, INS_DOOR[1] - INS_DOOR[0], 2.85)
	var ga := _gx((SHOP_A[0] + SHOP_A[1]) / 2.0)
	var ra := Rect2(SHOP_A[0], ga - 0.05, SHOP_A[1] - SHOP_A[0], WIN_HEAD + 0.05)
	var gb := _gx((SHOP_B[0] + SHOP_B[1]) / 2.0)
	var rb := Rect2(SHOP_B[0], gb + WIN_SILL - 0.1, SHOP_B[1] - SHOP_B[0], WIN_HEAD - WIN_SILL + 0.1)
	var gt := _gx((GATE_S[0] + GATE_S[1]) / 2.0)
	var tr := Rect2(GATE_S[0], gt - 0.05, GATE_S[1] - GATE_S[0], 2.4)
	masonry(0.0, L, -1.5, GF_TOP, [dr, ra, rb, tr], [], "granito", "granito")
	# the insurance office's door: blue frame, glass, the stairs up behind it
	_puerta_azul(dr, gd)
	# the clothes shop: its glass door at the first window's west end, then the windows on their raised floor
	var door := Rect2(ra.end.x - SHOP_DOOR, ga, SHOP_DOOR, WIN_HEAD)
	_puerta_cristal(door, ga)
	_escaparate(Rect2(ra.position.x, ga + WIN_SILL - 0.1, ra.size.x - SHOP_DOOR - 0.06, WIN_HEAD - WIN_SILL + 0.1), false, false)
	box(ra.end.x - SHOP_DOOR - 0.06, ga, -0.1, 0.06, WIN_HEAD, 0.1, BROWN_AL)
	box(ra.position.x, ga - 0.05, -0.1, ra.size.x - SHOP_DOOR - 0.06, WIN_SILL - 0.05, 0.1, "granito")      # (the stone under that window)
	_escaparate(rb, false, false)
	_cancela(tr, gt)
	# the carved plaque over the first window, with the shop's name (made up: the user, 3 Dec 2026, «Invéntate el
	# nombre»; Aldonza Lorenzo, the farm girl Don Quixote called Dulcinea)
	var px := ra.position.x + 0.35
	var py := ga + WIN_HEAD                 # (the window's head, where the plaque sits)
	box(px, py + 0.03, 0.0, 0.62, minf(0.5, GF_TOP - 0.01 - py - 0.03), 0.05, 0xece4d2)     # (up to the overhang's foot)
	box(px + 0.04, py + 0.08, 0.05, 0.54, 0.31, 0.008, 0xddd2bb)
	for t in [["MODAS", 0.33, 26], [SHOP_NAME.trim_prefix("Modas "), 0.18, 46]]:
		var lt := _text(String(t[0]), Vector3(px + 0.31, py + float(t[1]), 0.062), int(t[2]), 0x6a5038, 0.0024)
		lt.double_sided = false
	# the air conditioner over the west gate, under the overhang
	_aire(Vector3(GATE_S[0] + 0.1, GF_TOP - 0.72, 0.0), 0.0)
	_bajante(L - 0.12)
	home()

## a shop window: brown aluminium frames, the glass, behind it a sheer curtain (the clothes shop) or beige blinds and a
## blue poster (the insurance office), a raised floor, the stone sill, a grating under it for the cellar's air
func _escaparate(r: Rect2, office: bool, poster: bool) -> void:
	var a := r.position
	var b := r.end
	var z := -0.12
	box(a.x, a.y, z - 0.55, r.size.x, 0.1, 0.55, 0x6a4a30 if not office else 0x8a8478)          # the raised floor inside
	box(a.x + 0.02, a.y + 0.1, z - 0.6, r.size.x - 0.04, r.size.y - 0.1, 0.02, CURTAIN if not office else BLIND)
	if not office:
		var n := int(r.size.x / 0.22)
		for i in range(n):
			box(a.x + 0.05 + i * (r.size.x - 0.1) / n, a.y + 0.12, z - 0.57, 0.05, r.size.y - 0.16, 0.015, 0xf6f4ee)     # (its folds)
	else:
		var n := int(r.size.x / 0.12)
		for i in range(n):
			box(a.x + 0.04 + i * (r.size.x - 0.08) / n, a.y + 0.12, z - 0.57, 0.012, r.size.y - 0.16, 0.012, BLIND_D)
	if poster:
		var pw := minf(0.75, r.size.x * 0.45)
		var cx := a.x + r.size.x * 0.5
		box(cx - pw / 2.0, a.y + 0.45, z - 0.3, pw, 1.0, 0.01, INS_BLUE)
		for i in range(3):
			box(cx - pw / 2.0 + 0.08, a.y + 1.2 - i * 0.12, z - 0.288, pw - 0.16, 0.05, 0.003, 0xffffff)
		box(cx - pw / 2.0 + 0.08, a.y + 0.55, z - 0.288, pw - 0.16, 0.25, 0.003, 0xf0c040)
	for q in [[a.x, a.y, 0.06, r.size.y], [b.x - 0.06, a.y, 0.06, r.size.y], [a.x, a.y, r.size.x, 0.06], [a.x, b.y - 0.06, r.size.x, 0.06]]:
		box(q[0], q[1], z, q[2], q[3], 0.06, BROWN_AL)
	var panes := maxi(1, int(round(r.size.x / 2.6)))
	for i in range(1, panes):
		box(a.x + r.size.x * i / panes - 0.03, a.y + 0.06, z, 0.06, r.size.y - 0.12, 0.06, BROWN_AL)
	box(a.x + 0.06, a.y + 0.06, z + 0.02, r.size.x - 0.12, r.size.y - 0.12, 0.004, "cristal")
	box(a.x - 0.03, a.y - 0.06, -0.02, r.size.x + 0.06, 0.075, 0.1, "losa")          # the stone sill
	var gy := a.y - 0.48
	if gy > _gx(a.x + r.size.x / 2.0) + 0.05:
		box(a.x + r.size.x * 0.3, gy, -0.02, r.size.x * 0.4, 0.3, 0.025, 0x2a2b2d)       # the cellar's grating
		for i in range(7):
			box(a.x + r.size.x * 0.3 + 0.03 + i * (r.size.x * 0.4 - 0.06) / 6.0, gy + 0.02, 0.005, 0.012, 0.26, 0.012, 0x444648)
	openings += 1

## the insurance office's door: a blue frame, glass with a curtain, the dark stairs up behind it, a step at the foot
func _puerta_azul(r: Rect2, g: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.12
	box(a.x, g - 0.3, z - 0.02, r.size.x, 0.33, 0.16, "losa")               # the step
	for i in range(4):                                                      # the stairs behind
		box(a.x + 0.05, g + 0.1 + i * 0.17, z - 0.5 - i * 0.28, r.size.x - 0.1, 0.17, 0.28, 0x2a2826)
	box(a.x + 0.02, g, z - 1.7, r.size.x - 0.04, r.size.y, 0.02, 0x3a332c)
	for q in [[a.x, g, 0.08, b.y - g], [b.x - 0.08, g, 0.08, b.y - g], [a.x, g + 2.3, r.size.x, 0.1], [a.x, b.y - 0.08, r.size.x, 0.08]]:
		box(q[0], q[1], z, q[2], q[3], 0.07, 0x2a5fb0)
	box(a.x + 0.08, g + 0.03, z + 0.02, r.size.x - 0.16, 2.27, 0.004, GLASS)
	box(a.x + 0.12, g + 0.6, z - 0.03, r.size.x - 0.24, 1.6, 0.01, 0xd9c79a)          # its curtain
	box(a.x + 0.08, g + 2.4, z + 0.02, r.size.x - 0.16, b.y - g - 2.48, 0.004, INS_BLUE)
	box(b.x - 0.2, g + 1.0, z + 0.07, 0.03, 0.3, 0.03, 0xb8b8b8)             # its handle
	feet.append(0.03)
	openings += 1

## the clothes shop's glass door: brown frame, glass, a step
func _puerta_cristal(r: Rect2, g: float) -> void:
	var a := r.position
	var z := -0.12
	box(a.x, g - 0.3, z - 0.02, r.size.x, 0.32, 0.16, "losa")
	box(a.x, g + 0.02, z - 0.7, r.size.x, 0.02, 0.6, 0x6a4a30)
	for q in [[a.x, g + 0.02, 0.06, r.size.y], [a.x + r.size.x - 0.06, g + 0.02, 0.06, r.size.y], [a.x, g + 0.02, r.size.x, 0.12], [a.x, a.y + r.size.y - 0.06, r.size.x, 0.06]]:
		box(q[0], q[1], z, q[2], q[3], 0.06, BROWN_AL)
	box(a.x + 0.06, g + 0.14, z + 0.02, r.size.x - 0.12, r.size.y - 0.2, 0.004, "cristal")
	box(a.x + 0.02, g + 0.04, z - 0.75, r.size.x - 0.04, r.size.y - 0.04, 0.02, 0x8a7a66)
	bar(Vector3(a.x + 0.15, g + 0.9, z + 0.09), Vector3(a.x + 0.15, g + 1.3, z + 0.09), 0.025, 0.025, 0xb8b8b8)
	feet.append(0.02)
	openings += 1

## the garage door of the Cervantes: a white door of ribbed panels, a band of glass blocks over it
func _garaje(r: Rect2, g: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.1
	var top := g + 2.2
	box(a.x, g - 0.02, z, r.size.x, top - g + 0.02, 0.04, 0xe2e2de)
	var y := g + 0.25
	while y < top - 0.1:
		box(a.x + 0.02, y, z + 0.04, r.size.x - 0.04, 0.018, 0.008, 0xc8c8c4)
		y += 0.3
	box(a.x, top, z - 0.02, r.size.x, 0.08, 0.1, 0x8a8a86)
	box(a.x, top + 0.08, z - 0.06, r.size.x, b.y - top - 0.08, 0.02, 0x9aa4a8)      # the glass blocks' mortar
	var n := int(r.size.x / 0.2)
	var m := int((b.y - top - 0.1) / 0.2)
	for i in range(n):
		for j in range(m):
			box(a.x + 0.02 + i * (r.size.x - 0.04) / n + 0.012, top + 0.1 + j * 0.2 + 0.012, z - 0.04, (r.size.x - 0.04) / n - 0.024, 0.176, 0.03, 0xd8e4e8)
	openings += 1

## an iron gate to the flats' hall: bars, a cross bar, the triangle of the photos, its lock, the dark hall behind
func _cancela(r: Rect2, g: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.08
	box(a.x, g, z - 1.2, r.size.x, b.y - g, 0.02, 0x2a2622)
	box(a.x, g - 0.3, z - 1.2, r.size.x, 0.32, 1.25, "losa")
	for q in [[a.x, g, 0.05, b.y - g], [b.x - 0.05, g, 0.05, b.y - g], [a.x, b.y - 0.05, r.size.x, 0.05], [a.x, g, r.size.x, 0.05], [a.x, g + 1.05, r.size.x, 0.04]]:
		box(q[0], q[1], z, q[2], q[3], 0.04, HIERRO)
	var n := int(r.size.x / 0.1)
	for i in range(1, n):
		var x := a.x + r.size.x * i / n
		box(x - 0.007, g + 0.05, z + 0.012, 0.014, b.y - g - 0.1, 0.014, HIERRO)
	var mid := (a.x + b.x) / 2.0
	bar(Vector3(a.x + 0.05, g + 1.09, z + 0.02), Vector3(mid, g + 1.85, z + 0.02), 0.03, 0.03, HIERRO)
	bar(Vector3(b.x - 0.05, g + 1.09, z + 0.02), Vector3(mid, g + 1.85, z + 0.02), 0.03, 0.03, HIERRO)
	box(b.x - 0.2, g + 0.95, z + 0.04, 0.1, 0.16, 0.04, 0x3a3a3c)
	feet.append(0.0)
	openings += 1

## a street's name plate: white enamel, a dark frame, two words
func _placa(x: float, y: float, words: Array) -> void:
	box(x, y, 0.0, 0.42, 0.28, 0.015, 0xf4f2ec)
	box(x + 0.015, y + 0.015, 0.015, 0.39, 0.25, 0.003, 0x2a2d33)
	box(x + 0.025, y + 0.025, 0.018, 0.37, 0.23, 0.003, 0xf4f2ec)
	_text(String(words[0]), Vector3(x + 0.21, y + 0.19, 0.024), 32, 0x22252b, 0.0016)
	_text(String(words[1]), Vector3(x + 0.21, y + 0.1, 0.024), 32, 0x22252b, 0.0016)

## a grey downpipe from the overhang to the ground
func _bajante(x: float) -> void:
	var g := _gx(x)
	box(x - 0.04, g - 0.05, 0.0, 0.08, GF_TOP - g + 0.05, 0.08, 0x9a9c9e)

## an air conditioner: a pale box, the round grille of its fan (no brand), `y` its foot
func _aire(at: Vector3, out: float) -> void:
	box(at.x, at.y, at.z + out, 0.8, 0.55, 0.28, 0xe6e6e2)
	var c := Vector3(at.x + 0.3, at.y + 0.275, at.z + out + 0.28)
	pieces += 1
	for i in range(12):
		var a0 := TAU * i / 12.0
		var a1 := TAU * (i + 1) / 12.0
		tri(c + Vector3(0, 0, 0.004), c + Vector3(cos(a0), sin(a0), 0) * 0.2 + Vector3(0, 0, 0.004), c + Vector3(cos(a1), sin(a1), 0) * 0.2 + Vector3(0, 0, 0.004), 0x55585c, Vector3(0, 0, 1))
	box(at.x + 0.6, at.y + 0.1, at.z + out + 0.28, 0.14, 0.35, 0.006, 0xb0b0ac)

# ---------------- the floors above ----------------
func _alto() -> void:
	var lc := face(_sv, _kv)
	_muro(lc, [_hueco(BAL_C_DOOR, F1, true), _hueco(BAL_C_DOOR, F2, true), _hueco(WIN_C, F1, false), _hueco(WIN_C, F2, false),
		_hueco([lc - 1.7, lc - 0.5], F1, true), _hueco([lc - 1.6, lc - 0.4], F2, true)])
	for fl: float in [F1, F2]:
		_balconera(_hueco(BAL_C_DOOR, fl, true))
		_balcon(BAL_C[0], BAL_C[1], fl, 0.75, true, true)
		_ventana(_hueco(WIN_C, fl, false), 0.85)
	_balconera(_hueco([lc - 1.7, lc - 0.5], F1, true))
	_balconera(_hueco([lc - 1.6, lc - 0.4], F2, true))
	_balcon(lc - 2.2, lc + 0.002, F1, 0.8, false, false)
	_balcon(lc - 1.8, lc + 0.002, F2, 0.6, false, false)
	_tapa(0.0, VC, -1.0)
	_canto(lc)
	home()
	var lk := face(_kv, _mv)
	var k_holes := [_hueco([0.7, 1.9], F1, true), _hueco([3.0, 4.2], F1, true), _hueco([0.7, 1.9], F2, true), _hueco([3.6, 4.8], F2, false)]
	_muro(lk, k_holes)
	_balconera(k_holes[0])
	_balconera(k_holes[1])
	_balconera(k_holes[2])
	_ventana(k_holes[3], 0.9)
	_balcon(-0.002, lk - 0.3, F1, 0.8, false, true)
	_balcon(-0.002, 2.6, F2, 0.6, false, true)
	_aire(Vector3(2.05, F1 + 0.02, 0.12), 0.0)
	_aire(Vector3(4.35, F1 + 0.02, 0.12), 0.0)
	_canto(lk)
	home()
	_esquina(F1, 0.8)
	_esquina(F2, 0.6)
	var lw := face(_mv, _wv)
	var w_holes: Array = []
	for fl: float in [F1, F2]:
		for w in UP_W:
			w_holes.append(_hueco(w, fl, false))
		w_holes.append(Rect2(BAY[0], fl + 0.15, BAY[1] - BAY[0], 2.3))
	_muro(lw, w_holes)
	for r: Rect2 in w_holes:
		if r.size.x > 2.0:
			_mirador(r)
		else:
			_ventana(r, 0.8)
	_tapa(lw, VS, 1.0)
	_canto(lw)
	home()
	_aleros()

## a hole of the floors above: a balcony's door (floor to 2.2 m) or a window (sill 0.95, 1.25 high)
func _hueco(x: Array, fl: float, door: bool) -> Rect2:
	if door:
		return Rect2(float(x[0]), fl, float(x[1]) - float(x[0]), 2.2)
	return Rect2(float(x[0]), fl + 0.95, float(x[1]) - float(x[0]), 1.25)

## the white wall of the floors above, along the front being built, and the overhang's lower edge
func _muro(L: float, holes: Array) -> void:
	masonry(0.0, L, GF_TOP, TOP - 0.14, holes, [], "blanco", "blanco")
	box(0.0, GF_TOP, 0.0, L, 0.22, 0.025, "blanco")

## the overhang's open end over the street, at x of the front being built, `deep` back to the ground floor's line, facing
## `nx` (-1: the front's start, 1: its end)
func _tapa(x: float, deep: float, nx: float) -> void:
	pieces += 1
	quad(Vector3(x, GF_TOP, 0.0), Vector3(x, GF_TOP, -deep), Vector3(x, TOP, -deep), Vector3(x, TOP, 0.0), "blanco", Vector3(nx, 0, 0))

## the thin brown eave along the top of the front being built
func _canto(L: float) -> void:
	box(-0.03, TOP - 0.14, 0.0, L + 0.06, 0.14, 0.07, 0x5b4030)

## the overhangs' undersides, between the ground floor's line and the floors' line
func _aleros() -> void:
	home()
	pieces += 1
	for seg in [[_s, _k, _sv, _kv], [_k, _m, _kv, _mv], [_m, _w, _mv, _wv]]:
		var a: Vector2 = seg[0]
		var b: Vector2 = seg[1]
		var av: Vector2 = seg[2]
		var bv: Vector2 = seg[3]
		quad(Vector3(a.x, GF_TOP, a.y), Vector3(av.x, GF_TOP, av.y), Vector3(bv.x, GF_TOP, bv.y), Vector3(b.x, GF_TOP, b.y), "sombra", Vector3.DOWN)

## a window of the floors above: white aluminium, its beige blind `down` of the way, a sill of stone
func _ventana(r: Rect2, down: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.16
	box(a.x + 0.004, a.y, z - 0.05, r.size.x - 0.008, r.size.y, 0.02, 0x1d2328)
	var h := (r.size.y - 0.16) * down
	box(a.x + 0.05, b.y - 0.16 - h, z + 0.045, r.size.x - 0.1, h, 0.012, BLIND)
	var y := b.y - 0.16 - h + 0.05
	while y < b.y - 0.18:
		box(a.x + 0.05, y, z + 0.057, r.size.x - 0.1, 0.008, 0.004, BLIND_D)
		y += 0.055
	box(a.x + 0.004, b.y - 0.16, z - 0.02, r.size.x - 0.008, 0.156, 0.1, WHITE_AL)
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.004, mid], [mid, b.x - 0.004]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		for q in [[x0, a.y, 0.05, r.size.y - 0.16], [x1 - 0.05, a.y, 0.05, r.size.y - 0.16], [x0, a.y, x1 - x0, 0.05], [x0, b.y - 0.21, x1 - x0, 0.05]]:
			box(q[0], q[1], z, q[2], q[3], 0.04, WHITE_AL)
		box(x0 + 0.05, a.y + 0.05, z + 0.015, x1 - x0 - 0.1, r.size.y - 0.26, 0.004, GLASS)
	box(a.x - 0.05, a.y - 0.05, -0.03, r.size.x + 0.1, 0.065, 0.11, "losa")
	openings += 1

## a white aluminium door on to a balcony, two leaves, its beige blind half down
func _balconera(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var z := -0.16
	box(a.x + 0.004, a.y, z - 0.05, r.size.x - 0.008, r.size.y, 0.02, 0x1d2328)
	var h := (r.size.y - 0.18) * 0.55
	box(a.x + 0.05, b.y - 0.18 - h, z + 0.045, r.size.x - 0.1, h, 0.012, BLIND)
	var y := b.y - 0.18 - h + 0.05
	while y < b.y - 0.2:
		box(a.x + 0.05, y, z + 0.057, r.size.x - 0.1, 0.008, 0.004, BLIND_D)
		y += 0.055
	box(a.x + 0.004, b.y - 0.18, z - 0.02, r.size.x - 0.008, 0.176, 0.1, WHITE_AL)
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.004, mid], [mid, b.x - 0.004]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		for q in [[x0, a.y, 0.05, r.size.y - 0.18], [x1 - 0.05, a.y, 0.05, r.size.y - 0.18], [x0, a.y, x1 - x0, 0.06], [x0, b.y - 0.24, x1 - x0, 0.06]]:
			box(q[0], q[1], z, q[2], q[3], 0.04, WHITE_AL)
		box(x0 + 0.05, a.y + 0.06, z + 0.015, x1 - x0 - 0.1, r.size.y - 0.3, 0.004, GLASS)
	openings += 1

## a balcony of the floors above, x0..x1 along the front being built, `out` from it: a slab, a black iron rail along its
## front, and on the ends asked for (`a_end`, `b_end`) its sides back to the wall
func _balcon(x0: float, x1: float, fl: float, out: float, a_end: bool, b_end: bool) -> void:
	box(x0, fl - 0.16, -0.03, x1 - x0, 0.175, out + 0.03, "losa")
	var zf := out - 0.04
	var top := 1.0
	box(x0 + 0.02, fl + top - 0.03, zf - 0.02, x1 - x0 - 0.04, 0.035, 0.04, HIERRO)
	box(x0 + 0.02, fl + 0.06, zf - 0.015, x1 - x0 - 0.04, 0.025, 0.03, HIERRO)
	var n := int((x1 - x0 - 0.04) / 0.12)
	for i in range(n + 1):
		var x := x0 + 0.02 + (x1 - x0 - 0.04) * i / n
		box(x - 0.007, fl + 0.085, zf - 0.007, 0.014, top - 0.115, 0.014, HIERRO)
	var ends: Array = []
	if a_end:
		ends.append(x0 + 0.02)
	if b_end:
		ends.append(x1 - 0.02)
	for sx: float in ends:
		box(sx - 0.018, fl + top - 0.03, 0.0, 0.036, 0.035, zf, HIERRO)
		box(sx - 0.015, fl + 0.06, 0.0, 0.03, 0.025, zf, HIERRO)
		var m := maxi(2, int(zf / 0.12))
		for k in range(m):
			box(sx - 0.007, fl + 0.085, zf * k / m - 0.007, 0.014, top - 0.115, 0.014, HIERRO)
	balconies += 1

## where the corner's balconies meet (the front turns away there): the wedge of slab between them, its rail across
func _esquina(fl: float, out: float) -> void:
	home()
	var nc := (_kv - _sv).normalized()
	nc = Vector2(-nc.y, nc.x)
	var nk := (_mv - _kv).normalized()
	nk = Vector2(-nk.y, nk.x)
	var pc := _kv + nc * out
	var pk := _kv + nk * out
	if pc.distance_to(pk) < 0.02:
		return
	var c := Vector3(_kv.x, fl + 0.015, _kv.y)
	var a := Vector3(pc.x, fl + 0.015, pc.y)
	var b := Vector3(pk.x, fl + 0.015, pk.y)
	var dn := Vector3(0, -0.175, 0)
	pieces += 1
	tri(c, a, b, "losa", Vector3.UP)
	tri(c + dn, b + dn, a + dn, "losa", Vector3.DOWN)
	var o := ((nc + nk) / 2.0).normalized()
	quad(a + dn, b + dn, b, a, "losa", Vector3(o.x, 0, o.y))
	var ia := a - Vector3(nc.x, 0, nc.y) * 0.04
	var ib := b - Vector3(nk.x, 0, nk.y) * 0.04
	bar(ia + Vector3(0, 0.985, 0), ib + Vector3(0, 0.985, 0), 0.04, 0.035, HIERRO)
	bar(ia + Vector3(0, 0.07, 0), ib + Vector3(0, 0.07, 0), 0.03, 0.025, HIERRO)
	var n := maxi(1, int(ia.distance_to(ib) / 0.12))
	for i in range(1, n):
		var q := ia.lerp(ib, float(i) / n)
		box(q.x - 0.007, fl + 0.085, q.z - 0.007, 0.014, 0.885, 0.014, HIERRO)

## a glazed bay of white aluminium standing out of the hole `r`: a floor slab, a lid, its front and its two sides of
## glass in frames, the room dark behind
func _mirador(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var o := BAY_OUT
	box(a.x - 0.015, a.y - 0.12, -0.2, r.size.x + 0.03, 0.135, o + 0.2, "losa")
	box(a.x - 0.015, b.y - 0.015, -0.2, r.size.x + 0.03, 0.135, o + 0.2, "losa")
	box(a.x + 0.02, a.y, -0.25, r.size.x - 0.04, r.size.y, 0.02, 0x1d2328)
	box(a.x + 0.02, a.y, o - 0.1, r.size.x - 0.04, 0.55, 0.06, WHITE_AL)                  # the panel under the glass
	var gy := a.y + 0.55
	var n := 4
	for i in range(n + 1):
		box(a.x + 0.02 + (r.size.x - 0.04) * i / n - 0.03, gy, o - 0.1, 0.06, b.y - gy, 0.06, WHITE_AL)
	box(a.x + 0.02, b.y - 0.06, o - 0.1, r.size.x - 0.04, 0.06, 0.06, WHITE_AL)
	box(a.x + 0.02, gy, o - 0.09, r.size.x - 0.04, 0.05, 0.05, WHITE_AL)
	box(a.x + 0.05, gy + 0.05, o - 0.07, r.size.x - 0.1, b.y - gy - 0.11, 0.004, GLASS)
	for sx: float in [a.x + 0.02, b.x - 0.06]:
		box(sx, a.y, -0.2, 0.04, r.size.y, o + 0.1, WHITE_AL)
	for sx: float in [a.x + 0.005, b.x - 0.009]:
		box(sx, gy + 0.05, 0.0, 0.004, b.y - gy - 0.11, o - 0.1, GLASS)
	box(a.x + 0.1, gy + 0.1, o - 0.2, r.size.x * 0.35, b.y - gy - 0.2, 0.01, BLIND)            # a blind half down inside
	bays += 1
	openings += 1

# ---------------- the roof ----------------
## flat, over the ring and the overhangs
func _tejado(i_s: int, i_w: int) -> void:
	home()
	var pts := PackedVector2Array([_wv, _mv, _kv, _sv])
	var i := (i_s + 1) % _lid.size()
	while i != i_w:
		pts.append(_lid[i])
		i = (i + 1) % _lid.size()
	flat(pts, ROOF_Y, 0x9a948a)

# ---------------- open and shut ----------------
func _maniquies() -> void:
	face(_m, _w)
	var spots := [[SHOP_A[0] + (SHOP_A[1] - SHOP_DOOR - SHOP_A[0]) * 0.5, 0.0], [SHOP_B[0] + 1.4, 0.4], [SHOP_B[1] - 1.6, -0.3]]
	for s in spots:
		var x: float = s[0]
		var p3: Vector3 = _xf * Vector3(x, 0.0, -0.45)
		var at := Vector2(p3.x, p3.z)
		var n: Vector2 = faces["salvador"][1]
		var mq = ManiquiS.new()
		mq.setup(W, at, atan2(n.x, n.y) + float(s[1]), _gx(x) + WIN_SILL, false, true)
		add_child(mq)
		mannequins += 1
	home()

## shut: a grey shutter down on a door of the Salvador's long front, x0..x1
func _cierre(x0: float, x1: float) -> void:
	face(_m, _w)
	var g := _gx((x0 + x1) / 2.0)
	box(x0 - 0.02, g - 0.02, 0.0, x1 - x0 + 0.04, 2.62, 0.03, 0x8e9092)
	var y := g + 0.1
	while y < g + 2.55:
		box(x0, y, 0.03, x1 - x0, 0.012, 0.006, 0x6e7072)
		y += 0.09
	shutters += 1
	home()

## the insurance office's hours, and the clothes shop's. Always open in Modo Golismeo.
func open_at(day: int, hour: float, which := "tienda") -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	var hours: Dictionary = HOURS_INS if which == "seguros" else HOURS_SHOP
	var d := posmod(day, 7)
	if not hours.has(d):
		return false
	for h: Vector2 in hours[d]:
		if hour >= h.x and hour < h.y:
			return true
	return false

func set_open(on: bool, which := "tienda") -> void:
	if which == "seguros":
		ins_open = on
		if _shut != null:
			_shut.visible = not on
	else:
		shop_open = on
		if _shut2 != null:
			_shut2.visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var d := int(game.weekday)
		var h := float(game.clock)
		var o := open_at(d, h)
		if o != shop_open:
			set_open(o)
		var oi := open_at(d, h, "seguros")
		if oi != ins_open:
			set_open(oi, "seguros")

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)
