extends "res://scripts/obra.gd"
## The corner house of the Calle del Salvador and the Calle de Zaragoza, north side, west of the old empty house
## (salvador_3, salv_vieja.gd): house salvador_1 of the map, built by hand -- the last house of the west arm of the
## street's pedestrian stretch (the user, 2 Dec 2026: «Seguimos», after houses 4 and 6).
##
## Three storeys of white render, every window in a frame of buff brick laid in quoins, a sill of brick under it and a
## lintel over it; a band of buff brick over the ground floor and another under the windows of the top floor, wooden
## eaves on their rafters and a range of tiles falling to the Salvador, hipped round the corner on to the Zaragoza.
## Below, polished pink-brown granite; on the Salvador, from the corner: the estate agency's glass door and its long
## window full of sheets, the jeweller's window and glass door under a white board («JOYERÍA - RELOJERÍA»), all of it
## under one long dark red scalloped awning on white posts; then the flats' door, two leaves of varnished wood under a
## glazed fanlight, its iron gate open flat against the wall on either side. Round the corner on the Zaragoza, one bay:
## the agency's other window and a window on each floor. North of it along the Zaragoza, lower: a two-storey building of
## orange brick with one small window, and the yard's wall of the same brick with its gate of brown boards; the no-entry
## sign on its post by the gate's pier is detalles.gd's (the Calle de Zaragoza's things), not this house's.
## Behind: the tall house is 4.3 m deep at the Zaragoza and 7.2 m from the 5th metre east (a terrace behind the ridge);
## the rest of the map's plot (yards and sheds behind the old empty house and the brick building) is low, 3 m.
##
## Sources: Street View of March 2013 («4 C. Salvador», «6 C. Salvador»: the Salvador front, its awning, shops and
## door, the windows and eaves tilted up) and of November 2024 («2 C. Zaragoza»: the Zaragoza end, the brick building,
## the gate; the bands and frames); the satellite view (the hip on the corner, the deeper part with its
## terrace, the patio behind). The map's lines of both fronts (17.63 m, 10.22 m) and its plot. The user's: the agency's
## name, «Sergi Gestión», and the jeweller's board left as it is (2 Dec 2026). Mine: the sheets in the window, how far each blind is down, the
## depths of the parts behind, the heights (from the doors, 2.5 m).
##
## Frame: origin at the corner (the map's hd.o), +x along the Salvador front eastwards, +z out of it (south, the
## street). The Zaragoza front has its own frame (face): from its north end towards the corner, +z out (west).

const HOUSE := "salvador_1"
const D_W := 4.3                          # how deep the tall house is at the Zaragoza...
const XS := 5.0                           # ...and from where (along the Salvador) it is deeper, to the patio
const D_BRICK := 7.25                     # how deep the brick building goes (along the Zaragoza)
const GF_TOP := 3.3                       # where the granite ends and the band of brick begins
const BAND := 0.28
const F2_BAND := Vector2(7.1, 7.22)       # the band under the top floor's windows
const EAVE_Y := 9.2                       # the eaves
const EAVE := 0.55                        # how far the tiles come out
const PITCH := 0.3
const BRICK_TOP := 5.7                    # the brick building's top
const LOW_TOP := 3.0                      # the yard's wall and the sheds behind
const WIN_W := 1.1
const F1 := Vector2(4.35, 5.75)           # the windows of the first floor: sill, head
const F2 := Vector2(7.3, 8.65)            # ...of the second
const BAYS := [1.95, 5.4, 8.85, 12.3, 15.75]
const DOWN1 := [0.55, 0.85, 0.4, 0.9, 0.6]    # how far down each blind is
const DOWN2 := [0.9, 0.5, 0.95, 0.7, 0.3]
# the ground floor on the Salvador: x0, x1, head
const AG_DOOR := [0.42, 1.42, 2.5]        # the agency's glass door, on the corner
const AG_WIN := [1.62, 6.3, 2.55]         # its window
const JW_WIN := [6.85, 11.35, 2.55]       # the jeweller's window
const JW_DOOR := [11.5, 12.6, 2.5]        # its glass door
const DOOR := [14.35, 15.55, 2.62]        # the flats' door
const LEAF := 0.6                         # each leaf of its iron gate
const FASCIA := Rect2(0.3, 2.62, 6.2, 0.5)
const BOARD := Rect2(6.75, 2.62, 5.95, 0.5)
const TRADE := "JOYERÍA - RELOJERÍA"      # (no name of its own: the user, 2 Dec 2026, «El de la joyería está bien así»)
const AGENCY := "INMOBILIARIA"            # (its board's word; its name goes on the window's blue band:)
const NAME_A := "Sergi"                   # the user, 2 Dec 2026: «Sergi Gestión en vez de Serfi Gestión» (white...
const NAME_B := "Gestión"                 # ...and orange-red, on blue, along the foot of the glass)
const AWN := Vector2(0.05, 12.9)          # the awning: from, to
const AWN_Y := 3.26
const AWN_OUT := 1.55
const AWN_DROP := 0.42
const POSTS := [0.4, 6.58, 12.6]
const AC := Vector2(9.8, 4.45)
# the Zaragoza front: metres along it from its north end
const Z_WIN := Vector2(1.45, 0.45)        # the agency's window there: half its width, its sill over the street...
const B_WIN := Rect2(3.85, 3.3, 0.9, 1.1) # the brick building's window
const GATE := [0.25, 2.35, 2.35]          # the yard's gate

# the garage in the gap north of the yard's gate (no house of the map there; the user, 2 Dec 2026, with a capture of
# Street View 2024 «2 C. Zaragoza»: «Creo que falta esto en ese hueco que hay»): its plot on the map, between the
# corner house's and the house of the Zaragoza north of it, and the north end of its front
const GZ_N := Vector2(-138.5, -15.0)
const GZ_PLOT := [Vector2(-139.07, -11.37), Vector2(-130.25, -11.44), Vector2(-125.8, -12.16), Vector2(-124.76, -11.81),
	Vector2(-134.5, -15.1), Vector2(-138.5, -15.0)]
const G_DEEP := 4.5                       # how deep its two storeys go (the rest of the plot: a low shed)
const G_TOP := 5.3                        # where the sheets of its little roof start, at the back
const G_ROOM := Vector3(0.3, 2.45, 2.6)   # the open garage: from, to (along the front from its north end), how deep
const G_HEAD := 2.5

const WHITE := 0xeeede8
const FRAME := 0xe4e3dc                   # the white aluminium of the windows
const METAL := 0xa9adb1                   # the shops' anodised frames
const GLASS := 0x22303a
const BLIND := 0xd3c7a6
const BLIND_D := 0xb1a585
const BLIND_BOX := 0xcfc6ae
const VARNISH := 0x9a6230
const VARNISH_D := 0x6e421c
const AWNING := 0x7a2a2c
const AWNING_D := 0x5a1e20
const FASCIA_C := 0x3e2c22
const RAFTER := 0x4a3426
const BOARDS := 0x7a5638
const GATE_C := 0x6b4a2e
const GATE_D := 0x4e3520
const GOLD := 0xc9a64a
const SILVER := 0xc8cacc
const DARK := 0x15181b

var openings := 0
var fits := false
var out_of := Vector2.ZERO
var feet: Array = []                      # each door's foot over the street under it
var grounds: Array = []
var top_y := EAVE_Y
var parts := 0                            # the bodies: the tall house, the brick building, the low parts
var _ln := 0.0
var _zn := Vector2.ZERO                   # the Zaragoza front: its north end...
var _zd := Vector2.ZERO                   # ...which way it runs (to the corner)...
var _zo := Vector2.ZERO                   # ...which way it looks (west)...
var _lz := 0.0                            # ...and how long it is
var _garage_parts := 0
var garage_mouth := Vector2.ZERO          # (the test: the middle of the garage's opening, in this frame...)
var garage_in := Vector2.ZERO             # (...and which way is in)
var _pe_x := 0.0                          # where the party wall with the old empty house ends, behind
var _pe_z := -7.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"buff":             # the buff brick of the frames and bands
			m = Tex.mat(Tex.pick("brick_buff") + "@1.15", Color(1.2, 1.06, 0.82))
		"naranja":          # the orange brick of the building and the wall on the Zaragoza
			m = Tex.mat(Tex.pick("brick_orange") + "@1.15", Color(1.22, 0.86, 0.66))
		"granito":          # the polished pink-brown granite of the ground floor
			m = _glow(Tex.mat("granular_concrete", Color(0.74, 0.57, 0.52)), 0.08)
		"medianera":        # the walls on the neighbours' side and on the yards
			m = Tex.mat("painted_plaster_wall", Color(0.84, 0.81, 0.75))
		"uralita":          # the garage's corrugated sheets (a roof: its own UVs)
			var um := StandardMaterial3D.new()
			um.albedo_color = Color(0.7, 0.7, 0.68)
			um.roughness = 0.95
			um.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = um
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
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(o.x, 0.0, o.y))
	var lows := 99.0
	var highs := -99.0
	for k in range(9):
		var h := MapData.height(spot(_ln * k / 8.0, 0.45))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02
	transform.origin.y = level
	W.add_child(self)
	# the map's plot, in this frame; the corner, the Salvador's east end and the Zaragoza's north end on it
	var raw: Array = hd["pieces"][0]["ring"]
	var lid := PackedVector2Array()
	for i in range(0, raw.size(), 2):
		lid.append(_here(Vector2(float(raw[i]), float(raw[i + 1]))))
	var n := lid.size()
	var k0 := -1
	for i in range(n):
		if lid[i].length() < 0.05:
			k0 = i
	if k0 < 0:
		push_warning("salv_esquina: the corner is not on the plot")
		return
	var east: Vector2 = lid[(k0 - 1 + n) % n]
	var pe: Vector2 = lid[(k0 - 2 + n) % n]          # where the party wall with the old empty house ends, behind
	_zn = lid[(k0 + 1) % n]
	_lz = _zn.length()
	_zd = -_zn / _lz
	_zo = Vector2(-_zd.y, _zd.x)
	_pe_x = pe.x
	_pe_z = pe.y
	fits = east.distance_to(Vector2(_ln, 0.0)) < 0.05 and _lz > 9.0 and _zo.x < -0.9
	# the three bodies
	var xw := _zx(-D_W)
	var xb := _zx(-D_BRICK)
	var tall := PackedVector2Array([Vector2.ZERO, Vector2(_ln, 0.0), pe, Vector2(XS, pe.y), Vector2(XS, -D_W), Vector2(xw, -D_W)])
	var brick := PackedVector2Array([Vector2(xw, -D_W), Vector2(XS, -D_W), Vector2(XS, -D_BRICK), Vector2(xb, -D_BRICK)])
	var low: Array = []
	for p in Geometry2D.clip_polygons(lid, tall):
		for q in Geometry2D.clip_polygons(p, brick):
			if absf(_area(q)) > 0.5:
				low.append(q)
	ring_walls(Array(tall), -1.5, EAVE_Y, "medianera", _fronts(tall))
	ring_walls(Array(brick), -1.5, BRICK_TOP, "naranja", _fronts(brick))
	for q: PackedVector2Array in low:
		ring_walls(Array(q), -1.5, LOW_TOP, "medianera", _fronts(q))
	home()
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds.append(ground(x, 0.4))
	_salvador()
	_zaragoza()
	_cochera()
	_tejado(tall, pe)
	_azoteas(brick, low)
	_commit()
	# the solids
	for bd in [[tall, EAVE_Y], [brick, BRICK_TOP]]:
		_solid_poly(bd[0], bd[1])
	for q: PackedVector2Array in low:
		_solid_poly(q, LOW_TOP, true)
	parts = 2 + low.size() + _garage_parts

func _area(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in range(p.size()):
		a += p[i].x * p[(i + 1) % p.size()].y - p[(i + 1) % p.size()].x * p[i].y
	return a / 2.0

func _solid_poly(p: PackedVector2Array, top: float, tris := false, foot := -2.0) -> void:
	var convex: Array = [] if tris else Geometry2D.decompose_polygon_in_convex(p)
	if tris:                              # (the plot's long back part will not split: a prism on each triangle of it)
		var idx := Geometry2D.triangulate_polygon(p)
		for k in range(0, idx.size(), 3):
			convex.append(PackedVector2Array([p[idx[k]], p[idx[k + 1]], p[idx[k + 2]]]))
	for part in convex:
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, foot, top)

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## the x of the Zaragoza front's line at a depth z of this frame
func _zx(z: float) -> float:
	return _zn.x + (z - _zn.y) / _zd.y * _zd.x

## how far along the Zaragoza front (from its north end) a depth z of this frame is
func _zt(z: float) -> float:
	return (z - _zn.y) / _zd.y

## a spot of the Zaragoza front's frame (t along it, z out of it) in this frame
func _zp(t: float, z: float) -> Vector2:
	return _zn + _zd * t + _zo * z

## the indices of a body's edges that lie on either street (their fronts are built by hand)
func _fronts(p: PackedVector2Array) -> Array:
	var out: Array = []
	for i in range(p.size()):
		var a: Vector2 = p[i]
		var b: Vector2 = p[(i + 1) % p.size()]
		var on_s := absf(a.y) < 0.03 and absf(b.y) < 0.03
		var on_z := absf(a.dot(_zo)) < 0.03 and absf(b.dot(_zo)) < 0.03
		if (on_s or on_z) and a.distance_to(b) > 0.05:
			out.append(i)
	return out

func _gx(x: float) -> float:
	return ground(x, 0.4)

func _gz(t: float) -> float:
	var p := _zp(t, 0.4)
	return ground(p.x, p.y)

# ---------------- the Salvador front ----------------
func _salvador() -> void:
	home()
	var holes: Array = []
	var ag_d := _door_rect(AG_DOOR, _gx((AG_DOOR[0] + AG_DOOR[1]) / 2.0))
	var jw_d := _door_rect(JW_DOOR, _gx((JW_DOOR[0] + JW_DOOR[1]) / 2.0))
	var dr := _door_rect(DOOR, _gx((DOOR[0] + DOOR[1]) / 2.0))
	var ag_w := _shop_rect(AG_WIN, maxf(_gx(AG_WIN[0]), _gx(AG_WIN[1])) + 0.45)
	var jw_w := _shop_rect(JW_WIN, maxf(_gx(JW_WIN[0]), _gx(JW_WIN[1])) + 0.5)
	holes = [ag_d, ag_w, jw_w, jw_d, dr]
	masonry(0.0, _ln, -1.5, GF_TOP, holes, [], "granito")
	var ups: Array = []
	for x: float in BAYS:
		ups.append(Rect2(x - WIN_W / 2.0, F1.x, WIN_W, F1.y - F1.x))
		ups.append(Rect2(x - WIN_W / 2.0, F2.x, WIN_W, F2.y - F2.x))
	masonry(0.0, _ln, GF_TOP, EAVE_Y, ups, [], "white")
	# the bands of buff brick (on past the corner a little: the Zaragoza's run into them)
	box(-0.05, GF_TOP, 0.0, _ln + 0.04, BAND, 0.04, "buff")
	box(-0.04, F2_BAND.x, 0.0, _ln + 0.03, F2_BAND.y - F2_BAND.x, 0.03, "buff")
	for i in range(BAYS.size()):
		_ventana(ups[2 * i], DOWN1[i], true)
		_ventana(ups[2 * i + 1], DOWN2[i], true)
	_puerta_tienda(ag_d)
	_escaparate(ag_w, false)
	_escaparate(jw_w, true)
	_puerta_tienda(jw_d)
	_puerta(dr)
	# the agency's dark board and the jeweller's white one
	box(FASCIA.position.x, FASCIA.position.y, 0.0, FASCIA.size.x, FASCIA.size.y, 0.08, FASCIA_C)
	_text(AGENCY, Vector3(FASCIA.get_center().x, FASCIA.get_center().y, 0.092), 96, 0xece6d8, 0.0034)
	box(BOARD.position.x, BOARD.position.y, 0.0, BOARD.size.x, BOARD.size.y, 0.08, 0xeeeae2)
	_text(TRADE, Vector3(BOARD.get_center().x, BOARD.get_center().y, 0.092), 96, 0x2a2622, 0.0034)
	_toldo()
	_placa(0.62, "SALVADOR", "CALLE DEL")
	# the air conditioner by the third window, its pipe down the wall; the cables over the ground floor
	_aire(AC)
	bar(Vector3(0.0, 3.62, 0.02), Vector3(_ln, 3.62, 0.02), 0.018, 0.018, 0x161618)
	bar(Vector3(13.2, 3.62, 0.03), Vector3(13.22, 2.7, 0.03), 0.014, 0.014, 0x161618)

func _door_rect(d: Array, g: float) -> Rect2:
	return Rect2(d[0], g + 0.12, d[1] - d[0], d[2] - g - 0.12)

func _shop_rect(d: Array, sill: float) -> Rect2:
	return Rect2(d[0], sill, d[1] - d[0], d[2] - sill)

## a window on an upper floor: white aluminium, a light roller blind some way down, its box over it; in a frame of buff
## brick laid in quoins with a lintel and a sill of brick (quoins: or a plain white sill only, the brick building's)
func _ventana(r: Rect2, down: float, quoins: bool) -> void:
	var a := r.position
	var b := r.end
	var w := r.size.x
	if quoins:
		var rows := maxi(4, int(round(r.size.y / 0.16)))
		var hh := r.size.y / rows
		for i in range(rows):
			var bw := 0.2 if i % 2 == 0 else 0.3
			var y := a.y + i * hh + 0.002
			box(a.x - bw, y, 0.0, bw, hh - 0.004, 0.03, "buff")
			box(b.x, y, 0.0, bw, hh - 0.004, 0.03, "buff")
		box(a.x - 0.32, b.y + 0.002, 0.0, w + 0.64, 0.2, 0.035, "buff")
		box(a.x - 0.32, a.y - 0.076, 0.0, w + 0.64, 0.074, 0.06, "buff")
	else:
		box(a.x - 0.06, a.y - 0.056, 0.0, w + 0.12, 0.054, 0.07, WHITE)
	var top := b.y - 0.18
	box(a.x + 0.02, a.y + 0.02, -0.24, w - 0.04, top - a.y - 0.02, 0.02, GLASS)
	box(a.x, top, -0.26, w, 0.18, 0.12, BLIND_BOX)
	var drop := minf((top - a.y) * down, top - a.y - 0.09)
	if drop > 0.05:
		box(a.x + 0.03, top - drop, -0.2, w - 0.06, drop, 0.015, BLIND)
		var y := top - drop + 0.04
		while y < top - 0.03:
			box(a.x + 0.03, y, -0.185, w - 0.06, 0.01, 0.008, BLIND_D)
			y += 0.05
		box(a.x + 0.03, top - drop - 0.03, -0.2, w - 0.06, 0.03, 0.03, BLIND_D)
	box(a.x, a.y, -0.22, 0.05, top - a.y, 0.06, FRAME)
	box(b.x - 0.05, a.y, -0.22, 0.05, top - a.y, 0.06, FRAME)
	box(a.x + 0.05, a.y, -0.22, w - 0.1, 0.05, 0.06, FRAME)
	box((a.x + b.x) / 2.0 - 0.025, a.y + 0.05, -0.22, 0.05, top - a.y - 0.05, 0.05, FRAME)
	openings += 1

## a shop window: anodised frames, the glass, and behind it the jeweller's shelves of gold and silver or the agency's
## sheets (white, each with its picture: no words, no faces)
func _escaparate(r: Rect2, joyas: bool) -> void:
	var a := r.position
	var b := r.end
	var w := r.size.x
	var panes := maxi(1, int(round(w / 1.6)))
	var pw := w / panes
	box(a.x + 0.02, a.y + 0.02, -0.24, w - 0.04, r.size.y - 0.04, 0.02, GLASS)
	box(a.x, a.y, -0.22, 0.06, r.size.y, 0.06, METAL)
	box(b.x - 0.06, a.y, -0.22, 0.06, r.size.y, 0.06, METAL)
	box(a.x + 0.06, a.y, -0.22, w - 0.12, 0.06, 0.06, METAL)
	box(a.x + 0.06, b.y - 0.06, -0.22, w - 0.12, 0.06, 0.06, METAL)
	for i in range(1, panes):
		box(a.x + i * pw - 0.03, a.y + 0.06, -0.22, 0.06, r.size.y - 0.12, 0.06, METAL)
	for i in range(panes):
		var x0 := a.x + i * pw + 0.06
		var x1 := a.x + (i + 1) * pw - 0.06
		if joyas:
			for k in range(3):
				var y := a.y + 0.3 + k * 0.52
				if y > b.y - 0.3:
					break
				box(x0 + 0.02, y, -0.218, x1 - x0 - 0.04, 0.02, 0.046, 0xf0eee8)
				var x := x0 + 0.08
				var c := 0
				while x < x1 - 0.12:
					box(x, y + 0.02, -0.21, 0.06 + 0.03 * float(c % 3), 0.04 + 0.03 * float((c + k) % 2), 0.03, GOLD if (c + k) % 3 != 0 else SILVER)
					x += 0.2 + 0.05 * float(c % 2)
					c += 1
		else:
			var cols := maxi(1, int((x1 - x0) / 0.3))
			var cw := (x1 - x0) / cols
			for j in range(cols):
				for k in range(3):
					var sx := x0 + j * cw + 0.03
					var sy := a.y + 0.35 + k * 0.55
					if sy + 0.42 > b.y - 0.08:
						continue
					box(sx, sy, -0.218, cw - 0.06, 0.42, 0.006, 0xf4f3ee)
					box(sx + 0.03, sy + 0.2, -0.212, cw - 0.12, 0.14, 0.004, [0x6a8aa8, 0x8aa070, 0xb08a60][(j + k) % 3])
					box(sx + 0.03, sy + 0.06, -0.212, cw - 0.12, 0.03, 0.004, 0x3a3a3a)
	if not joyas:                         # the agency's name on a blue band along the foot of the glass
		var by := a.y + 0.08
		box(a.x + 0.06, by, -0.218, w - 0.12, 0.24, 0.006, 0x1f4f9a)
		var px := minf(0.0042, w * 0.62 / (13.0 * 0.6 * 96.0))
		var la: Label3D = _text(NAME_A, Vector3((a.x + b.x) / 2.0 - 0.04, by + 0.12, -0.208), 96, 0xf6f4ee, px)
		la.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var lb: Label3D = _text(NAME_B, Vector3((a.x + b.x) / 2.0 + 0.04, by + 0.12, -0.208), 96, 0xe8602c, px)
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	openings += 1

## a shop's glass door: a frame of anodised metal, the glass, a long handle, up a step of marble
func _puerta_tienda(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var g := _gx((a.x + b.x) / 2.0)
	door_frame(r.grow(-0.004), 0.06, 0.03, METAL)
	box(a.x - 0.06, g - 0.4, -0.04, r.size.x + 0.12, a.y - g + 0.406, 0.3, "marmol")
	box(a.x + 0.02, a.y + 0.02, -0.26, r.size.x - 0.04, r.size.y - 0.04, 0.02, GLASS)
	box(a.x + 0.02, a.y, -0.24, 0.08, r.size.y - 0.02, 0.05, METAL)
	box(b.x - 0.1, a.y, -0.24, 0.08, r.size.y - 0.02, 0.05, METAL)
	box(a.x + 0.1, a.y, -0.24, r.size.x - 0.2, 0.2, 0.05, METAL)
	box(a.x + 0.1, b.y - 0.12, -0.24, r.size.x - 0.2, 0.1, 0.05, METAL)
	bar(Vector3(b.x - 0.2, a.y + 0.8, -0.16), Vector3(b.x - 0.2, a.y + 1.6, -0.16), 0.025, 0.025, SILVER)
	feet.append(a.y - g)
	openings += 1

## the flats' door: two leaves of varnished wood in panels under a glazed fanlight with its bars, a frame and a step of
## marble; the iron gate before it open, a leaf flat against the wall on either side
func _puerta(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var g := _gx((a.x + b.x) / 2.0)
	door_frame(r.grow(-0.004), 0.13, 0.03, "marmol")
	box(a.x - 0.13, g - 0.4, -0.04, r.size.x + 0.26, a.y - g + 0.406, 0.34, "marmol")
	var fan := b.y - 0.5
	box(a.x + 0.02, fan + 0.04, -0.26, r.size.x - 0.04, b.y - fan - 0.06, 0.02, GLASS)
	box(a.x, fan, -0.24, r.size.x, 0.05, 0.06, VARNISH_D)
	for k in range(1, 4):
		box(a.x + r.size.x * k / 4.0 - 0.015, fan + 0.05, -0.235, 0.03, b.y - fan - 0.07, 0.03, VARNISH_D)
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.02, mid - 0.01], [mid + 0.01, b.x - 0.02]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, a.y, -0.24, x1 - x0, fan - a.y, 0.05, VARNISH_D)
		var rows := 4
		var ph := (fan - a.y - 0.2) / rows
		for j in range(rows):
			box(x0 + 0.07, a.y + 0.1 + j * ph + 0.03, -0.19, x1 - x0 - 0.14, ph - 0.06, 0.025, VARNISH)
		box(x1 - 0.16 if x0 < mid else x0 + 0.06, a.y + 1.0, -0.165, 0.1, 0.03, 0.03, 0x1e1e1e)
	box(mid - 0.02, a.y, -0.2, 0.04, fan - a.y, 0.03, VARNISH_D)
	# the gate: a leaf each side, square bars, flat to the wall
	var gh := b.y - a.y
	for x0: float in [a.x - 0.15 - LEAF, b.x + 0.15]:
		var x1 := x0 + LEAF
		for y: float in [a.y + 0.06, a.y + gh * 0.5, b.y - 0.04]:
			box(x0, y - 0.0125, 0.05, LEAF, 0.025, 0.025, IRON)
		var nb := int(LEAF / 0.1)
		for i in range(nb + 1):
			box(x0 + i * (LEAF - 0.016) / nb, a.y + 0.06, 0.0545, 0.016, gh - 0.1, 0.016, IRON)
		box(x0 if x0 > b.x else x1 - 0.03, a.y + 0.3, 0.0, 0.03, 0.04, 0.05, IRON)
		box(x0 if x0 > b.x else x1 - 0.03, b.y - 0.35, 0.0, 0.03, 0.04, 0.05, IRON)
	feet.append(a.y - g)
	openings += 1

## the long dark red awning over the agency and the jeweller: its canvas, the scalloped hem, a white bar in front on
## three white posts standing in the street (each a solid)
func _toldo() -> void:
	var x0 := AWN.x
	var x1 := AWN.y
	var lo := AWN_Y - AWN_DROP
	box(x0, AWN_Y - 0.02, 0.04, x1 - x0, 0.1, 0.1, WHITE)
	var nn := Vector3(0.0, AWN_OUT - 0.1, AWN_DROP).normalized()
	quad(Vector3(x0, AWN_Y, 0.1), Vector3(x1, AWN_Y, 0.1), Vector3(x1, lo, AWN_OUT), Vector3(x0, lo, AWN_OUT), AWNING, nn)
	quad(Vector3(x0, AWN_Y - 0.01, 0.1), Vector3(x0, lo - 0.01, AWN_OUT), Vector3(x1, lo - 0.01, AWN_OUT), Vector3(x1, AWN_Y - 0.01, 0.1), AWNING_D, -nn)
	box(x0, lo - 0.06, AWN_OUT - 0.03, x1 - x0, 0.07, 0.05, WHITE)
	var m := int((x1 - x0) / 0.2)
	for i in range(m):
		var cx := x0 + (x1 - x0) * (i + 0.5) / m
		box(cx - 0.09, lo - 0.24, AWN_OUT + 0.02, 0.18, 0.18, 0.012, AWNING)
		box(cx - 0.055, lo - 0.29, AWN_OUT + 0.02, 0.11, 0.05, 0.012, AWNING)
	for px: float in POSTS:
		var g := _gx(px)
		var zc := AWN_OUT - 0.005
		box(px - 0.035, g - 0.3, zc - 0.07, 0.07, lo - 0.06 - (g - 0.3), 0.07, WHITE)
		solid(Vector3(px, g + 1.2, zc - 0.035), Vector3(0.12, 2.4, 0.12))
	pieces += 1

## a street's name plate on the wall by the corner, white with a dark rim
func _placa(x: float, name_line: String, first: String) -> void:
	box(x - 0.3, 3.9, 0.0, 0.6, 0.32, 0.02, 0x2a2a2a)
	box(x - 0.28, 3.92, 0.02, 0.56, 0.28, 0.008, 0xf2f0ea)
	_text(first, Vector3(x, 4.12, 0.034), 48, 0x2a2a2a, 0.0018)
	_text(name_line, Vector3(x, 4.01, 0.034), 64, 0x2a2a2a, 0.0016)

## an air conditioner on its brackets, its pipe down the wall
func _aire(at: Vector2) -> void:
	box(at.x, at.y + 0.02, 0.0, 0.03, 0.03, 0.32, 0x8a8c8e)
	box(at.x + 0.72, at.y + 0.02, 0.0, 0.03, 0.03, 0.32, 0x8a8c8e)
	box(at.x, at.y + 0.05, 0.04, 0.75, 0.52, 0.27, 0xe6e4de)
	for k in range(6):
		box(at.x + 0.06, at.y + 0.12 + k * 0.06, 0.31, 0.42, 0.012, 0.01, 0xb8b6b0)
	bar(Vector3(at.x + 0.7, at.y + 0.05, 0.055), Vector3(at.x + 0.7, at.y - 1.0, 0.055), 0.02, 0.02, 0xd8d6d0)

# ---------------- the Zaragoza front ----------------
func _zaragoza() -> void:
	var t_tall := _zt(-D_W)
	var t_brick := _zt(-D_BRICK)
	face(_zn, Vector2.ZERO)
	var tm := (t_tall + _lz) / 2.0
	# the tall house's end, one bay: the agency's other window, a window on each floor
	var zw0 := maxf(_gz(tm - Z_WIN.x), _gz(tm + Z_WIN.x)) + Z_WIN.y
	var zw := Rect2(tm - Z_WIN.x, zw0, 2.0 * Z_WIN.x, AG_WIN[2] - zw0)
	masonry(t_tall, _lz, -1.5, GF_TOP, [zw], [], "granito")
	var u1 := Rect2(tm - WIN_W / 2.0, F1.x, WIN_W, F1.y - F1.x)
	var u2 := Rect2(tm - WIN_W / 2.0, F2.x, WIN_W, F2.y - F2.x)
	masonry(t_tall, _lz, GF_TOP, EAVE_Y, [u1, u2], [], "white")
	box(t_tall, GF_TOP, 0.0, _lz - t_tall + 0.05, BAND, 0.04, "buff")
	box(t_tall, F2_BAND.x, 0.0, _lz - t_tall + 0.04, F2_BAND.y - F2_BAND.x, 0.03, "buff")
	_escaparate(zw, false)
	box(zw.position.x - 0.05, AG_WIN[2] + 0.07, 0.0, zw.size.x + 0.1, 0.4, 0.06, FASCIA_C)
	_text(AGENCY, Vector3(tm, AG_WIN[2] + 0.27, 0.072), 96, 0xece6d8, 0.0028)
	_ventana(u1, 0.7, true)
	_ventana(u2, 0.45, true)
	_aire(Vector2(t_tall + 0.25, F1.x + 0.15))
	_placa(_lz - 0.62, "ZARAGOZA", "CALLE DE")
	# the brick building: two storeys of orange brick, one small window up, a meter box down, a concrete coping
	masonry(t_brick, t_tall, -1.5, BRICK_TOP, [B_WIN], [], "naranja")
	_ventana(B_WIN, 0.75, false)
	box(t_tall - 0.62, _gz(t_tall - 0.4) + 0.35, 0.0, 0.36, 0.46, 0.04, 0x8a8c8e)
	box(t_tall - 0.6, _gz(t_tall - 0.4) + 0.37, 0.04, 0.32, 0.42, 0.006, 0x9c9ea0)
	box(t_brick - 0.02, BRICK_TOP, -0.02, t_tall - t_brick + 0.02, 0.08, 0.08, 0xb8b4aa)
	# the yard's wall and its gate of brown boards, a pier of brick by it
	var gg := maxf(_gz(GATE[0]), _gz(GATE[1]))
	var gr := Rect2(GATE[0], gg + 0.02, GATE[1] - GATE[0], GATE[2] - gg - 0.02)
	masonry(0.0, t_brick, -1.5, LOW_TOP, [gr], [], "naranja")
	box(0.0, LOW_TOP, -0.02, t_brick, 0.07, 0.08, 0xb8b4aa)
	box(GATE[1] + 0.004, _gz(GATE[1]) - 0.4, 0.0, t_brick - GATE[1] - 0.008, LOW_TOP + 0.4 - _gz(GATE[1]) - 0.002, 0.06, "naranja")
	_porton(gr)
	home()

## the yard's gate: two leaves of brown boards, upright, on a dark frame
func _porton(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	box(a.x, a.y, -0.2, r.size.x, r.size.y, 0.04, GATE_D)
	var x := a.x + 0.01
	while x < b.x - 0.05:
		var w := minf(0.13, b.x - 0.01 - x)
		box(x, a.y + 0.01, -0.16, w, r.size.y - 0.02, 0.035, GATE_C)
		x += 0.14
	for y: float in [a.y + 0.25, b.y - 0.3]:
		box(a.x + 0.02, y, -0.125, r.size.x - 0.04, 0.12, 0.02, GATE_D)
	box((a.x + b.x) / 2.0 - 0.01, a.y + 0.02, -0.124, 0.02, r.size.y - 0.04, 0.025, GATE_D)
	box((a.x + b.x) / 2.0 + 0.08, a.y + 1.05, -0.1, 0.12, 0.03, 0.03, 0x1e1e1e)
	feet.append(a.y - _gz((a.x + b.x) / 2.0))
	openings += 1

# ---------------- the garage in the gap ----------------
## Two storeys of orange brick in the gap north of the yard's gate: below, the garage wide open, its walls whitewashed
## inside; a concrete band over it, the brick wall up, a little roof of corrugated sheets over the street; behind, a low
## shed to the end of the plot. (Street View, November 2024.)
func _cochera() -> void:
	var gn := _here(GZ_N)
	var gs := _zn
	var lg := gn.distance_to(gs)
	var gd := (gs - gn) / lg
	var go := Vector2(-gd.y, gd.x)
	var gi := -go
	var plot := PackedVector2Array()
	for p: Vector2 in GZ_PLOT:
		plot.append(_here(p))
	var strip := PackedVector2Array([gn - gd + go, gs + gd + go, gs + gd + gi * G_DEEP, gn - gd + gi * G_DEEP])
	var front := PackedVector2Array()
	for q in Geometry2D.intersect_polygons(plot, strip):
		if absf(_area(q)) > absf(_area(front)):
			front = q
	var rest: Array = []
	for q in Geometry2D.clip_polygons(plot, strip):
		if absf(_area(q)) > 0.5:
			rest.append(q)
	var skip: Array = []
	for i in range(front.size()):
		var a: Vector2 = front[i]
		var b: Vector2 = front[(i + 1) % front.size()]
		if absf((a - gn).dot(go)) < 0.03 and absf((b - gn).dot(go)) < 0.03:
			skip.append(i)
	var wall_top := G_TOP - 0.15
	ring_walls(Array(front), -1.5, wall_top, "naranja", skip)
	for q: PackedVector2Array in rest:
		ring_walls(Array(q), -1.5, LOW_TOP, "medianera", [])
	home()
	_lid(front, wall_top)
	for q: PackedVector2Array in rest:
		_lid(q, LOW_TOP)
	# the front
	face(gn, gs)
	var gg := maxf(_gp(gn, gd, go, G_ROOM.x), _gp(gn, gd, go, G_ROOM.y))
	var room := Rect2(G_ROOM.x, gg + 0.02, G_ROOM.y - G_ROOM.x, G_HEAD - gg - 0.02)
	masonry(0.0, lg, -1.5, wall_top, [room], [], "naranja")
	box(0.0, G_HEAD + 0.12, 0.0, lg, 0.14, 0.05, 0xb8b4aa)
	# inside the garage: whitewashed walls and ceiling, a floor of concrete
	var dp := G_ROOM.z
	box(room.position.x + 0.03, gg - 0.2, -dp, room.size.x - 0.06, 0.215, dp - 0.002, 0x8c8a86)
	box(room.position.x, gg, -dp - 0.05, room.size.x, G_HEAD - gg, 0.05, "white")
	box(room.position.x, gg, -dp, 0.03, G_HEAD - gg, dp - DEEP - 0.002, "white")
	box(room.end.x - 0.03, gg, -dp, 0.03, G_HEAD - gg, dp - DEEP - 0.002, "white")
	box(room.position.x, G_HEAD, -dp, room.size.x, 0.03, dp - DEEP - 0.002, "white")
	# the little roof of corrugated sheets, its ribs, its upstand behind; a downpipe on the pier
	var y1 := G_TOP + 0.02
	var y2 := G_TOP - 0.22
	roof([Vector3(-0.02, y1, -0.7), Vector3(lg + 0.02, y1, -0.7), Vector3(lg + 0.02, y2, 0.38), Vector3(-0.02, y2, 0.38)], "uralita")
	var t := 0.06
	while t < lg:
		bar(Vector3(t, y1 + 0.012, -0.7), Vector3(t, y2 + 0.012, 0.38), 0.035, 0.024, "uralita")
		t += 0.18
	box(0.0, wall_top, -0.74, lg, y1 - wall_top - 0.004, 0.06, "naranja")
	bar(Vector3(lg - 0.35, y2, 0.06), Vector3(lg - 0.35, _gp(gn, gd, go, lg - 0.35) - 0.05, 0.06), 0.06, 0.06, 0x8a8c8e)
	home()
	garage_mouth = gn + gd * (G_ROOM.x + G_ROOM.y) / 2.0
	garage_in = gi
	# the solids: all of it over the garage's head; below it, all but the garage
	_solid_poly(front, wall_top, false, G_HEAD)
	var hole := PackedVector2Array([gn + gd * G_ROOM.x + go * 0.5, gn + gd * G_ROOM.y + go * 0.5, gn + gd * G_ROOM.y + gi * dp, gn + gd * G_ROOM.x + gi * dp])
	var below: Array = Geometry2D.clip_polygons(front, hole)
	for q: PackedVector2Array in below:
		if Geometry2D.is_polygon_clockwise(q) != Geometry2D.is_polygon_clockwise(front):
			push_warning("salv_esquina: the garage's hole came out as a hole")
	for q: PackedVector2Array in below:
		_solid_poly(q, G_HEAD, true)
	for q: PackedVector2Array in rest:
		_solid_poly(q, LOW_TOP, true)
	_garage_parts = 1 + rest.size()

func _gp(gn: Vector2, gd: Vector2, go: Vector2, t: float) -> float:
	var p := gn + gd * t + go * 0.4
	return ground(p.x, p.y)

# ---------------- the eaves and the roof ----------------
## where the two eaves' lines cross, round the corner
func _alero_c() -> Vector2:
	return Vector2(EAVE * (1.0 - _zo.y) / _zo.x, EAVE)

## the x of the party wall with the old empty house at a depth z
func _east_x(z: float) -> float:
	return _ln + (_pe_x - _ln) * (z / _pe_z)

## a range of tiles falling to the Salvador from a ridge over the tall house's back at the Zaragoza, hipped round the
## corner; flat behind the ridge (the terrace over the deeper part, with its low wall); wooden eaves under it all
func _tejado(tall: PackedVector2Array, pe: Vector2) -> void:
	home()
	# the flat lid over the whole tall house (under the tiles; the terrace behind them)
	_lid(tall, EAVE_Y - 0.02)
	var r := D_W - 0.025
	var y0 := EAVE_Y + 0.1
	var yb := y0 + PITCH * (EAVE + r)
	top_y = yb
	var c := _alero_c()
	var h := Vector2(r * (_zo.y - 1.0) / _zo.x, -r)
	var wr := Vector2((EAVE + _zo.y * r) / _zo.x, -r)
	var ef := Vector2(_east_x(EAVE) - 0.02, EAVE)
	var eb := Vector2(_east_x(-r) - 0.02, -r)
	roof([Vector3(c.x, y0, c.y), Vector3(ef.x, y0, ef.y), Vector3(eb.x, yb, eb.y), Vector3(h.x, yb, h.y)])
	roof([Vector3(c.x, y0, c.y), Vector3(h.x, yb, h.y), Vector3(wr.x, y0, wr.y)])
	ridge(Vector3(h.x, yb, h.y), Vector3(eb.x, yb, eb.y))
	ridge(Vector3(c.x, y0, c.y), Vector3(h.x, yb, h.y))
	# the wall up under the ridge, over the terrace and over the brick building
	var xz := _zx(-r)
	var yz := y0 + PITCH * EAVE
	quad(Vector3(xz, EAVE_Y - 0.02, -r), Vector3(h.x, EAVE_Y - 0.02, -r), Vector3(h.x, yb, -r), Vector3(xz, yz, -r), "medianera", Vector3(0, 0, -1))
	quad(Vector3(h.x, EAVE_Y - 0.02, -r), Vector3(eb.x, EAVE_Y - 0.02, -r), Vector3(eb.x, yb, -r), Vector3(h.x, yb, -r), "medianera", Vector3(0, 0, -1))
	# the end over the old empty house
	var pd := Vector2(_pe_x - _ln, _pe_z).normalized()
	var en := Vector3(-pd.y, 0.0, pd.x)
	var xa := _east_x(0.0) - 0.025
	var xr := _east_x(-r) - 0.025
	quad(Vector3(xa, EAVE_Y - 0.02, 0.0), Vector3(xr, EAVE_Y - 0.02, -r), Vector3(xr, yb, -r), Vector3(xa, yz, 0.0), "medianera", en)
	# the terrace's low wall over the deeper part
	var tz := _pe_z + 0.03
	box(XS + 0.03, EAVE_Y - 0.02, tz, _east_x(_pe_z) - XS - 0.085, 0.5, 0.14, "medianera")
	box(XS + 0.03, EAVE_Y - 0.02, tz + 0.14, 0.14, 0.5, -r - tz - 0.16, "medianera")
	# the eaves: boards under them, the rafters' ends, a board along the edge; along the Salvador...
	var xe := _east_x(EAVE) - 0.02
	box(c.x, EAVE_Y - 0.02, 0.0, xe - c.x, 0.06, EAVE - 0.02, BOARDS)
	box(c.x - 0.005, EAVE_Y - 0.03, EAVE - 0.04, xe - c.x + 0.01, y0 - EAVE_Y + 0.06, 0.04, RAFTER)
	var x := 0.15
	while x < _ln - 0.1:
		box(x, EAVE_Y - 0.12, 0.0, 0.07, 0.1, EAVE - 0.05, RAFTER)
		x += 0.5
	# ...and round the corner along the Zaragoza, as far as the hip's back
	var t0 := _zt(-r)
	face(_zn, Vector2.ZERO)
	box(t0, EAVE_Y - 0.02, 0.0, _lz - t0 + 0.13, 0.06, EAVE - 0.02, BOARDS)
	box(t0 - 0.005, EAVE_Y - 0.03, EAVE - 0.04, _lz - t0 + 0.14, y0 - EAVE_Y + 0.06, 0.04, RAFTER)
	var t := t0 + 0.2
	while t < _lz - 0.1:
		box(t, EAVE_Y - 0.12, 0.0, 0.07, 0.1, EAVE - 0.05, RAFTER)
		t += 0.5
	home()

## the flat roofs of the brick building (its coping round it) and of the low parts behind
func _azoteas(brick: PackedVector2Array, low: Array) -> void:
	home()
	_lid(brick, BRICK_TOP)
	for q: PackedVector2Array in low:
		_lid(q, LOW_TOP)

func _lid(p: PackedVector2Array, y: float) -> void:
	pieces += 1
	var idx := Geometry2D.triangulate_polygon(p)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = p[idx[k]]
		var b: Vector2 = p[idx[k + 1]]
		var c: Vector2 = p[idx[k + 2]]
		tri(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), 0x8f8a80, Vector3.UP)
