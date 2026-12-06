extends "res://scripts/obra.gd"
## The brick tower on the corner of the pedestrian Calle Real and the Calle de Colón, east side: house real_20 of the
## map, Catastro 4292701VJ5649S (1988, a store below and two floors over it). Element 26 of the street (the user, 2
## December 2026: «Sí, sigue», after the Pastelería Dany).
##
## Bare brick of a light brown on a grey stone foot; a ledge of white concrete runs along the Calle Real front over
## the ground floor. On the Calle Real: a wide window behind a grille of bars with a grey roller shutter down, and the
## house's wooden door with a paper stuck on it over a white step. Above, one window a floor, white frames and white
## blinds. On the Calle de Colón: the varnished panelled door with its glazed transom in a narrow frame of grey stone
## and a soldier course over it, the meter boxes (two grey ones up high, the white ones low), a white pipe and a black
## cable along the wall, the grey stone foot from the door to the corner with its vent; above, two windows a floor
## (the east one on the first floor open, with its curtain). A flat top behind a thin coping, no tiles. The two walls
## that stand up over the pastry shop's roofs are rendered cream.
## In the street: a lantern lamp at its south end (farola_calle.gd), the no-entry sign on its post at the corner and a
## planter with a shrub before the Calle Real front (props.gd "sign" and "maceton", knocked over like the rest).
##
## Sources: Street View of November 2024: «20 C. Real» (straight in front of the Calle Real front, 3.75 m out: 53 px to
## the metre), «2 C. Colón» (square to the Colón front, 2.5 m out: 81 px to the metre, the same panorama turned and
## tilted for the upper floors) and «1 C. Palma» (from the north-west: the whole tower, the ledge, the lamp and the
## sign, the lamp's place worked out from it and the first); the map's fronts (4.88 m and 6.05 m) and its 9.3 m.
## Mine: how far down each blind is, the paper on the door, what is behind the glass.
##
## Frames: the place's own is the Calle Real's: origin at the corner (the map's hd.o), +x along the front southwards,
## +z out of it (west). The Calle de Colón's: origin at its front's east end (against the pastry shop), +x westwards
## along it to the corner, +z out of it (north-east); `_colon()` sets it as the frame being built.

const HOUSE := "real_20"
const TOP := 9.3                           # the coping's foot over this floor (the map's height)
const COPE := 0.08
const CORNER_TO := Vector2(-60.6, -49.44)  # the Calle de Colón front's east end (real_dany.gd's J)
# --- the Calle Real (x from the corner southwards)
const WIN_G := [0.62, 2.42]                # the wide window behind bars
const WIN_G_SILL := 0.9                    # over the street under it
const WIN_G_HEAD := 2.35
const DOOR_R := [3.56, 4.5]                # the house's door
const DOOR_R_STEP := 0.22
const DOOR_R_HEAD := 2.45
const FOOT_R := 0.5                        # the grey stone foot's top over the street
const LEDGE := [3.15, 3.42, 0.25]          # the concrete ledge: foot, top (over this floor), how far out
const UP_R := [1.97, 3.12]                 # the window of each floor above
const FLOORS := [[4.2, 5.4], [6.95, 8.15]] # each floor's windows: sill, head (over this floor)
# --- the Calle de Colón (x from its east end westwards)
const DOOR_C := [0.45, 1.55]               # the varnished door's leaf...
const DOOR_C_STEP := 0.18
const DOOR_C_LEAF := 2.3                   # ...its head, the transom over it...
const DOOR_C_HEAD := 2.62
const DOOR_C_FRAME := 0.1                  # ...and its frame of grey stone
const UP_C := [[1.22, 2.22], [3.32, 4.32]] # the two windows of each floor
const FOOT_C := [1.72, 0.8]                # the grey stone foot: from here to the corner, its top over the street
const BOX_HI := [1.74, 2.22, 2.7, 3.0]      # the grey meter boxes: x0, x1, foot, top (over the street)
const BOX_LO := [1.87, 2.7, 1.15, 1.77]    # the white ones
const PIPE := [1.84, 5.06, 3.85]           # the white pipe: up at x0, along at that height (over this floor, under the sills) to x1
const CABLE := 3.62                        # the black cable along the wall, over this floor
const VENT := 5.3
# --- the street
const LAMP_X := 4.7                        # (farola_calle.gd's SPOTS row for this house)
const PLANTER := Vector2(3.6, 1.2)         # the planter before the Calle Real front (x, out)
const SIGN_AT := Vector2(0.15, 0.55)       # the no-entry sign's post, at the corner (x, out: on the Calle Real's paving)

const WHITE := 0xeeeeea
const GLASS := 0x1f2a33
const BLIND := 0xe6e4de
const BLIND_D := 0xc8c5bd
const SHUTTER := 0x8f9296
const SHUTTER_D := 0x6f7276
const HIERRO := 0x26262a
const WOOD := 0x7a4a26                     # the varnished door
const WOOD_D := 0x5a361c
const WOOD_R := 0x6a4a30                   # the Calle Real door, older
const WOOD_RD := 0x4a3424
const STEP_K := 0xe9e7e1
const SILL_K := 0xdedbd2
const SOLDIER := 0x9a6a4e
const GREY_BOX := 0x9c9fa1
const WHITE_BOX := 0xf2f2ee
const CABLE_K := 0x1b1b1d
const CURTAIN := 0xf4f1ea
const DARK := 0x15181b

var openings := 0
var grilles := 0
var fits := false
var out_of := Vector2.ZERO                 # which way the Calle Real front looks, in the town
var out_colon := Vector2.ZERO              # which way the Calle de Colón front looks
var colon_inward := false                  # (the self-test: the Colón frame's +z points away from the house)
var top_y := TOP                           # the coping's top over this floor
var over_dany := 0.0                       # how far it stands over the pastry shop's eaves
var feet: Array = []                       # every door's foot over the street under it
var grounds_r: Array = []
var grounds_c: Array = []
var planter := Vector2.ZERO                # in the town
var sign_post := Vector2.ZERO
var _xc := Transform3D.IDENTITY            # the Calle de Colón's frame, in this place's
var _ln := 0.0
var _ln_c := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the light brown bare brick
			var picked: String = Tex.pick("brick_brown")
			if picked != "":
				var tinted: bool = bool(Tex.info(picked.get_slice("@", 0))["tint"])
				m = Tex.mat(picked, Color(1.0, 0.95, 0.9) if tinted else Color.WHITE)
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				bm.albedo_color = Color(0.86, 0.66, 0.5)
				m = bm
		"crema":            # the render of the walls over the pastry shop's roofs
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.88, 0.76)), 0.1)
		"piedra":           # the grey stone of the foot and the door frame
			m = Tex.mat("granular_concrete", Color(0.7, 0.69, 0.67))
		"hormigon":         # the white concrete of the ledge and the coping
			var hm := StandardMaterial3D.new()
			hm.albedo_color = Color(0.95, 0.94, 0.91)
			hm.roughness = 0.9
			m = _glow(hm, 0.15)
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
	for k in range(5):
		var h := MapData.height(spot(_ln * k / 4.0, 0.45))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02
	transform.origin.y = level
	W.add_child(self)
	top_y = TOP + COPE
	var rd = W.get("real_dany")                   # how far it stands over the pastry shop's eaves
	if rd != null:
		over_dany = top_y - (float(rd.top_r) + float(rd.level) - level)
	# the Calle de Colón's frame
	var ec := _here(CORNER_TO)
	var jc := Vector2.ZERO
	_ln_c = ec.distance_to(jc)
	var dc := (jc - ec).normalized()
	_xc = Transform3D(Basis(Vector3(dc.x, 0, dc.y), Vector3.UP, Vector3(-dc.y, 0, dc.x)), Vector3(ec.x, 0.0, ec.y))
	var oc: Vector3 = transform.basis * Vector3(-dc.y, 0, dc.x)
	out_colon = Vector2(oc.x, oc.z)
	# the outline: its three street corners
	var lid: Array = []
	var on_real: Array = []
	var on_colon: Array = []
	var found := 0
	var raw: Array = hd["pieces"][0]["ring"]
	var mid := Vector2.ZERO
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var q := _here(p)
		var r := false
		var c := false
		if p.distance_to(pa) < 0.05:
			r = true
			c = true
			q = Vector2.ZERO
		elif p.distance_to(pb) < 0.05:
			r = true
			q = Vector2(_ln, 0.0)
		elif p.distance_to(CORNER_TO) < 0.05:
			c = true
			q = ec
		if r or c:
			found += 1
		on_real.append(r)
		on_colon.append(c)
		lid.append(q)
		mid += q
	mid /= float(lid.size())
	fits = found == 3
	colon_inward = Vector2(-dc.y, dc.x).dot(mid - (ec + jc) / 2.0) > 0.0
	var rn := lid.size()
	var skip: Array = []
	for i in range(rn):
		var k := (i + 1) % rn
		if (on_real[i] and on_real[k]) or (on_colon[i] and on_colon[k]):
			skip.append(i)
	ring_walls(lid, -1.5, TOP, "crema", skip)
	home()
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds_r.append(ground(x, 0.4))
	_real(dc)
	_colon()
	for x: float in [0.3, _ln_c / 2.0, _ln_c - 0.3]:
		grounds_c.append(_g(x, 0.4))
	_calle_colon()
	home()
	_remate(lid)
	_commit()
	# the street: the planter and the no-entry sign (props.gd: a car knocks them over)
	planter = spot(PLANTER.x, PLANTER.y)
	_furniture(["maceton", planter, 0.0, 0])
	sign_post = spot(SIGN_AT.x, SIGN_AT.y)
	var facing := (out - u).normalized()          # it looks north-west, to whoever comes down from the Palma
	_furniture(["sign", sign_post, atan2(facing.x, facing.y), 3])       # (3: no entry, with its white bar)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)

func _furniture(row: Array) -> void:
	var near := 99.0
	for e in W.extra_props:
		near = minf(near, (row[1] as Vector2).distance_to(e[1]))
	if near > 0.6:
		W.extra_props.append(row)

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## the street under a spot of the frame being built, over this place's floor
func _g(x: float, z: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return ground(p.x, p.z)

func _colon() -> void:
	_xf = _xc

## a flat solid with this outline (x, z) between two heights, in the frame being built: top, bottom and sides
func _plate(pts: Array, y0: float, y1: float, key) -> void:
	var pk := PackedVector2Array(pts)
	flat(pk, y1, key)
	var idx := Geometry2D.triangulate_polygon(pk)
	for t in range(0, idx.size(), 3):
		var a := pk[idx[t]]
		var b := pk[idx[t + 1]]
		var c := pk[idx[t + 2]]
		tri(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(c.x, y0, c.y), key, Vector3.DOWN)
	var mid := Vector2.ZERO
	for q: Vector2 in pk:
		mid += q / pk.size()
	for i in range(pk.size()):
		var a := pk[i]
		var b := pk[(i + 1) % pk.size()]
		var d := (b - a).normalized()
		var n := Vector2(d.y, -d.x)
		if n.dot((a + b) / 2.0 - mid) < 0.0:
			n = -n
		quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), key, Vector3(n.x, 0, n.y))

# ---------------- pieces ----------------
## a window of white frames, a sill of pale stone, a white blind `drop` of the way down; `open`: its left leaf open
## into a dark room with a curtain
func _ventana(r: Rect2, drop: float, open := false) -> void:
	var a := r.position
	var b := r.end
	box(a.x - 0.05, a.y - 0.05, 0.0, r.size.x + 0.1, 0.05, 0.06, SILL_K)
	var z := -DEEP + 0.06
	var top := b.y - 0.16
	box(a.x + 0.01, top, -0.24, r.size.x - 0.02, 0.15, 0.04, BLIND_D)
	var d := (top - a.y) * drop
	if drop > 0.01:
		box(a.x + 0.02, top - d, -0.215, r.size.x - 0.04, d, 0.02, BLIND)
		var y := top - d + 0.04
		while y < top - 0.02:
			box(a.x + 0.02, y, -0.196, r.size.x - 0.04, 0.008, 0.005, BLIND_D)
			y += 0.05
	var mx := (a.x + b.x) / 2.0
	for q in [[a.x, a.y, 0.06, r.size.y], [b.x - 0.06, a.y, 0.06, r.size.y], [a.x, a.y, r.size.x, 0.06], [a.x, b.y - 0.06, r.size.x, 0.06]]:
		box(q[0], q[1], z - 0.02, q[2], q[3], 0.05, WHITE)
	if open:
		box(a.x - 0.03, a.y - 0.03, -DEEP - 0.03, mx - a.x + 0.03, r.size.y + 0.06, 0.02, DARK)
		box(a.x + 0.1, a.y + 0.06, -DEEP + 0.005, mx - a.x - 0.16, top - d - a.y - 0.08, 0.012, CURTAIN)
		box(mx - 0.03, a.y, z - 0.02, 0.06, r.size.y, 0.05, WHITE)
		box(mx + 0.01, a.y + 0.02, z - 0.05, b.x - mx - 0.03, r.size.y - 0.04, 0.02, GLASS)
	else:
		box(a.x + 0.02, a.y + 0.02, z - 0.05, r.size.x - 0.04, r.size.y - 0.04, 0.02, GLASS)
		box(mx - 0.03, a.y, z - 0.02, 0.06, r.size.y, 0.05, WHITE)
	openings += 1

## a door's leaf of panels: nx by ny raised boards, set `z` in the hole
func _hoja(x0: float, x1: float, y0: float, y1: float, z: float, nx: int, ny: int, wood: int, dark: int) -> void:
	box(x0, y0, z, x1 - x0, y1 - y0, 0.05, wood)
	var mw := 0.08
	var w := (x1 - x0 - mw * (nx + 1)) / nx
	var h := (y1 - y0 - mw * (ny + 1)) / ny
	for i in range(nx):
		for j in range(ny):
			var px := x0 + mw + i * (w + mw)
			var py := y0 + mw + j * (h + mw)
			box(px, py, z + 0.05, w, h, 0.018, dark)
			box(px + 0.03, py + 0.03, z + 0.068, w - 0.06, h - 0.06, 0.014, wood)

func _real(dc: Vector2) -> void:
	var gw := ground((WIN_G[0] + WIN_G[1]) / 2.0, 0.4)
	var gd := ground((DOOR_R[0] + DOOR_R[1]) / 2.0, 0.4)
	var win := Rect2(WIN_G[0], gw + WIN_G_SILL, WIN_G[1] - WIN_G[0], WIN_G_HEAD - WIN_G_SILL)
	var door := Rect2(DOOR_R[0], gd + DOOR_R_STEP, DOOR_R[1] - DOOR_R[0], DOOR_R_HEAD - DOOR_R_STEP)
	var holes: Array = [win, door]
	for f in FLOORS:
		holes.append(Rect2(UP_R[0], f[0], UP_R[1] - UP_R[0], f[1] - f[0]))
	masonry(0.0, _ln, -1.5, TOP, holes, [], "ladrillo")
	# the grey stone foot, up to the door
	var g0 := ground(0.0, 0.1)
	var g1 := ground(DOOR_R[0] - 0.02, 0.1)
	plinth(0.0, DOOR_R[0] - 0.02, g0 + FOOT_R, g1 + FOOT_R, "piedra", 0.03)
	var g2 := ground(DOOR_R[1] + 0.02, 0.1)
	var g3 := ground(_ln, 0.1)
	plinth(DOOR_R[1] + 0.02, _ln, g2 + FOOT_R, g3 + FOOT_R, "piedra", 0.03)
	# the wide window: dark glass, the shutter right down, the grille of bars
	var a := win.position
	var b := win.end
	box(a.x + 0.02, a.y + 0.02, -DEEP + 0.01, win.size.x - 0.04, win.size.y - 0.04, 0.02, GLASS)
	box(a.x, b.y - 0.2, -0.2, win.size.x, 0.2, 0.05, SHUTTER_D)
	box(a.x + 0.01, a.y + 0.14, -0.17, win.size.x - 0.02, win.size.y - 0.34, 0.02, SHUTTER)
	var y := a.y + 0.18
	while y < b.y - 0.22:
		box(a.x + 0.01, y, -0.152, win.size.x - 0.02, 0.008, 0.005, SHUTTER_D)
		y += 0.06
	box(a.x - 0.05, a.y - 0.05, 0.0, win.size.x + 0.1, 0.05, 0.06, SILL_K)
	grille(win, 0.12, HIERRO)
	grilles += 1
	openings += 1
	# the door: the white step, the leaf of panels, the paper stuck on it, its handle
	var gs := gd + DOOR_R_STEP
	box(door.position.x - 0.06, gd - 0.3, -0.05, door.size.x + 0.12, 0.295 + DOOR_R_STEP, 0.33, STEP_K)
	_hoja(door.position.x + 0.03, door.end.x - 0.03, gs, door.end.y - 0.03, -0.2, 2, 4, WOOD_R, WOOD_RD)
	box(door.position.x + 0.03, door.end.y - 0.03, -0.21, door.size.x - 0.06, 0.03, 0.07, WOOD_RD)
	box(door.position.x + 0.27, gs + 1.38, -0.115, 0.21, 0.29, 0.004, 0xf6f4ee)
	box(door.end.x - 0.15, gs + 1.0, -0.13, 0.03, 0.12, 0.04, 0xb8a46a)
	feet.append(DOOR_R_STEP)
	openings += 1
	# the concrete ledge, cut at its north end along the Calle de Colón's front
	var dl := -dc                                  # (the Colón front from the corner inwards)
	var cut_x := 0.0
	if absf(dl.y) > 0.01:
		cut_x = dl.x * LEDGE[2] / dl.y if dl.y < 0.0 else 0.0
	_plate([Vector2(0.0, 0.0), Vector2(_ln, 0.0), Vector2(_ln, LEDGE[2]), Vector2(cut_x, LEDGE[2])], LEDGE[0], LEDGE[1], "hormigon")
	# the windows above
	var drops := [0.35, 0.2]
	for i in range(FLOORS.size()):
		var f: Array = FLOORS[i]
		_ventana(Rect2(UP_R[0], f[0], UP_R[1] - UP_R[0], f[1] - f[0]), drops[i])

func _calle_colon() -> void:
	var g := func(x: float) -> float: return _g(x, 0.1)
	var gd: float = _g((DOOR_C[0] + DOOR_C[1]) / 2.0, 0.4)
	var door := Rect2(DOOR_C[0], gd + DOOR_C_STEP, DOOR_C[1] - DOOR_C[0], DOOR_C_HEAD - DOOR_C_STEP)
	var holes: Array = [door]
	for f in FLOORS:
		for w in UP_C:
			holes.append(Rect2(w[0], f[0], w[1] - w[0], f[1] - f[0]))
	masonry(0.0, _ln_c, -1.5, TOP, holes, [], "ladrillo")
	# the grey stone foot from the door to the corner, its vent
	var x0: float = FOOT_C[0]
	plinth(x0, _ln_c, float(g.call(x0)) + FOOT_C[1], float(g.call(_ln_c)) + FOOT_C[1], "piedra", 0.04)
	var gv: float = g.call(VENT)
	box(VENT - 0.14, gv + 0.22, 0.04, 0.28, 0.18, 0.012, 0x3a3c3e)
	for k in range(4):
		box(VENT - 0.12, gv + 0.245 + k * 0.04, 0.052, 0.24, 0.012, 0.006, 0x1c1d1f)
	# the door: its stone frame, the soldier course over it, the leaf, the transom, the step
	var fr := DOOR_C_FRAME
	door_frame(door, fr, 0.035, "piedra", 0.0)
	box(door.position.x - fr - 0.06, door.end.y + fr, 0.0, door.size.x + 2.0 * fr + 0.12, 0.2, 0.015, SOLDIER)
	var gs: float = gd + DOOR_C_STEP
	box(door.position.x - 0.03, gd - 0.3, -0.05, door.size.x + 0.06, 0.295 + DOOR_C_STEP, 0.3, 0xa8a29a)
	var split := door.position.x + 0.78                    # the wide leaf and the narrow one
	_hoja(door.position.x + 0.02, split, gs, gd + DOOR_C_LEAF, -0.18, 2, 6, WOOD, WOOD_D)
	_hoja(split + 0.02, door.end.x - 0.02, gs, gd + DOOR_C_LEAF, -0.18, 1, 6, WOOD, WOOD_D)
	box(door.position.x, gd + DOOR_C_LEAF, -0.19, door.size.x, 0.05, 0.08, WOOD_D)
	box(door.position.x + 0.03, gd + DOOR_C_LEAF + 0.05, -0.2, door.size.x - 0.06, DOOR_C_HEAD - DOOR_C_LEAF - 0.07, 0.02, GLASS)
	box(door.position.x, door.end.y - 0.03, -0.19, door.size.x, 0.03, 0.06, WOOD_D)
	box(split - 0.1, gs + 1.0, -0.115, 0.03, 0.16, 0.04, 0xb8a46a)
	feet.append(DOOR_C_STEP)
	openings += 1
	# the meter boxes, the pipe, the cable
	box(BOX_HI[0], gd + BOX_HI[2], 0.0, (BOX_HI[1] - BOX_HI[0]) / 2.0 - 0.02, BOX_HI[3] - BOX_HI[2], 0.16, GREY_BOX)
	box((BOX_HI[0] + BOX_HI[1]) / 2.0 + 0.02, gd + BOX_HI[2] + 0.04, 0.0, (BOX_HI[1] - BOX_HI[0]) / 2.0 - 0.02, BOX_HI[3] - BOX_HI[2] - 0.04, 0.16, GREY_BOX)
	var lw: float = (BOX_LO[1] - BOX_LO[0]) / 2.0
	for k in range(2):
		var bx: float = BOX_LO[0] + k * lw
		box(bx + 0.02, gd + BOX_LO[2], 0.0, lw - 0.04, BOX_LO[3] - BOX_LO[2], 0.15, WHITE_BOX)
		box(bx + 0.1, gd + BOX_LO[2] + 0.32, 0.15, lw - 0.2, 0.18, 0.008, 0x9ea2a6)
	var pz := 0.045
	bar(Vector3(PIPE[0], gd + BOX_HI[3], pz), Vector3(PIPE[0], PIPE[2], pz), 0.05, 0.05, WHITE_BOX)
	bar(Vector3(PIPE[0] - 0.025, PIPE[2], pz), Vector3(PIPE[1], PIPE[2], pz), 0.05, 0.05, WHITE_BOX)
	box(PIPE[0] - 0.12, PIPE[2] - 0.08, 0.0, 0.12, 0.12, 0.07, WHITE_BOX)
	bar(Vector3(BOX_HI[1] - 0.02, gd + BOX_HI[3] - 0.05, 0.02), Vector3(BOX_HI[1] + 0.12, CABLE, 0.02), 0.022, 0.022, CABLE_K)
	bar(Vector3(BOX_HI[1] + 0.12, CABLE, 0.02), Vector3(_ln_c - 0.08, CABLE, 0.02), 0.022, 0.022, CABLE_K)
	# the windows above: the east one of the first floor open
	var drops := [[0.0, 0.5], [0.3, 0.15]]
	for i in range(FLOORS.size()):
		var f: Array = FLOORS[i]
		for j in range(UP_C.size()):
			var w: Array = UP_C[j]
			_ventana(Rect2(w[0], f[0], w[1] - w[0], f[1] - f[0]), drops[i][j], i == 0 and j == 0)

## the flat top: a thin coping of white concrete a little proud of every wall
func _remate(lid: Array) -> void:
	var grown := Geometry2D.offset_polygon(PackedVector2Array(lid), 0.05)
	if grown.size() == 0:
		return
	var pts: Array = []
	for q: Vector2 in grown[0]:
		pts.append(q)
	_plate(pts, TOP, TOP + COPE, "hormigon")
	pieces += 1
