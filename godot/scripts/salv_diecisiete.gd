extends "res://scripts/obra.gd"
## House 17 of the pedestrian Calle del Salvador, north side of its east arm, on the corner of the Callejón del Parto
## (across the alley from house 15): house salvador_17 of the map, built by hand (the user, 2 Dec 2026: «Empieza la 17»).
##
## Two storeys of pale salmon render lined out in blocks, on a foot of stone-look tiles, white pilasters up the corner.
## Two bodies on the Salvador: the corner one, lower, under a range of tiles falling to the alley and hipped to the
## street, its eaves edged in white ceramic; its front blank below (a meter box) and a balcony door in a white surround
## above, on a narrow iron balcony crowded with pots. The east one, taller, a white cornice and a parapet: a window
## behind an iron grille and the house door of brown wood below; two balcony doors on iron balconies of bellied bars,
## more pots, above. Down the alley: a white string course between the floors, three windows below behind grilles and
## three above (the north one the largest), all in white surrounds, their blinds ochre.
##
## Sources: Street View, November 2024 («17 C. Salvador», «2 Cjón. Parto»): what each thing is, where and in what order,
## their sizes against the door and the storeys. The map's fronts (9.22 m to the Salvador, 10.75 m to the alley). Mine:
## the sizes read by eye, where the corner body's roof meets the other one, the flat roof behind the parapet, the backs.
## Left out: the house number.
##
## Frame: origin at the Salvador front's west end (the corner; the map's hd.o), +x along it eastwards, +z out of it
## (south, the street).

const HOUSE := "salvador_17"
const F1 := 3.05                          # the first floor (the balconies' slabs)
const EAVE_W := 6.15                      # the corner body's eaves
const PITCH := 0.22
const WIDE := 3.9                         # the corner body's width, from the alley
const EAVE := 0.3
const CORNICE := 6.25                     # the east body's white cornice
const ROOF_E := 6.6                       # its flat roof
const TOP := 7.0                          # its parapet
const PLINTH := 0.6                       # the foot of stone-look tiles
const PIL := 0.3                          # the white pilasters up the corner
const COURSE := 0.45                      # the render's lines
const BLOCK := 0.9
# the Calle del Salvador (x)
const W_BAL := [1.45, 2.45]               # the corner body's balcony door
const METER := Rect2(0.75, 1.55, 0.32, 0.42)
const E_WIN := 5.3                        # the east body's window below...
const DOOR := [7.3, 8.3, 2.3]             # ...and its house door
const E_BALS := [5.3, 7.8]                # its two balconies
const BAL_DOOR_W := 1.0
const BAL_DOOR_H := 2.15
# the Callejón del Parto (s: from the corner northwards): [s, width, height] below and above
const P_LOW := [[1.5, 0.85, 1.2], [5.0, 1.0, 1.25], [9.3, 1.25, 1.3]]
const P_UP := [[1.5, 0.7, 0.95], [5.0, 0.95, 1.15], [9.0, 1.25, 1.3]]
const SILL := 0.95

const WOOD := 0x6a4a34
const WOOD_D := 0x4e3424
const BLIND := 0xd8a23c                   # the ochre blinds
const BLIND_D := 0xb8862a
const ALU := 0xeeeeea
const GLASS := 0x27313a
const BLACK := 0x1b1c1f
const LINE := 0xc9a48e                    # the lines in the render
const POT := 0xa8563a
const LEAF := 0x4f7a34

var openings := 0
var balconies := 0
var pots := 0
var fits := false
var out_of := Vector2.ZERO
var feet: Array = []
var paved := 0.0                          # metres of the alley's pavement laid here
var alley: Array = []                     # [s, how far the drawn asphalt is from the wall, the ground] along the alley (the self-test)
var grounds: Array = []
var top_y := TOP
var plen := 0.0                           # the front to the alley
var wx := WIDE                            # where the corner body ends on the Salvador (the ridge's line meets it)
var _ln := 0.0
var _e := Vector2.ZERO                    # the alley front's north end (frame)
var _dp := Vector2.ZERO                   # its way from the corner northwards
var _np := Vector2.ZERO                   # into the house from it (east)

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"salmon":           # the pale salmon render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.98, 0.83, 0.73)), 0.08)
		"baldosa":          # the alley's pavement, of pale tiles as casas.gd lays them
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		"blanco":           # the pilasters, surrounds, cornice, string course
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.95)), 0.12)
		"zocalo":           # the stone-look tiles of the foot
			m = Tex.mat("stone_tile_wall", Color(1.0, 0.9, 0.76))
		"medianera":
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
	# the ring: the Salvador front (pa -> pb) and, before pa in the ring, the alley front (its north end -> pa)
	var lid: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var ia := -1
	var ib := -1
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		if p.distance_to(pa) < 0.05:
			ia = lid.size()
		elif p.distance_to(pb) < 0.05:
			ib = lid.size()
		lid.append(_here(p))
	fits = ia >= 0 and ib >= 0
	var rn := lid.size()
	lid[ia] = Vector2.ZERO
	lid[ib] = Vector2(_ln, 0.0)
	var ie := (ia + 1) % rn if (ia - 1 + rn) % rn == ib else (ia - 1 + rn) % rn     # the alley front's far end
	_e = lid[ie]
	plen = _e.length()
	_dp = _e / plen
	_np = Vector2(-_dp.y, _dp.x)
	if _np.x < 0.0:
		_np = -_np
	# where the corner body's ridge line (WIDE in from the alley, along it) meets the Salvador front
	var r0 := _np * WIDE
	wx = r0.x - _dp.x * (r0.y / _dp.y)
	var skip: Array = []
	for i in range(rn):
		var j := (i + 1) % rn
		if (i == ia and j == ib) or (i == ib and j == ia) or (i == ia and j == ie) or (i == ie and j == ia):
			skip.append(i)
	ring_walls(lid, -1.5, ROOF_E, "medianera", skip)
	home()
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds.append(ground(x, 0.4))
	_salvador()
	_parto()
	_acera_parto()
	_tejados(lid)
	_commit()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _gx(x: float) -> float:
	return ground(x, 0.4)

## the ground before the alley front, `s` from the corner
func _gs(s: float) -> float:
	var p := _dp * s - _np * 0.4
	return ground(p.x, p.y)

# ---------------- the Calle del Salvador ----------------
func _salvador() -> void:
	home()
	var gw := _gx((DOOR[0] + DOOR[1]) / 2.0)
	var dr := Rect2(DOOR[0], gw + 0.12, DOOR[1] - DOOR[0], DOOR[2] - gw - 0.12)
	var gwin := _gx(E_WIN)
	var win := Rect2(E_WIN - 0.5, gwin + SILL, 1.0, 1.3)
	var bw := Rect2(W_BAL[0], F1, W_BAL[1] - W_BAL[0], BAL_DOOR_H)
	var be: Array = []
	for cx: float in E_BALS:
		be.append(Rect2(cx - BAL_DOOR_W / 2.0, F1, BAL_DOOR_W, BAL_DOOR_H))
	masonry(0.0, wx, -1.5, EAVE_W, [bw], [], "salmon", "salmon")
	masonry(wx, _ln, -1.5, TOP, [dr, win] + be, [], "salmon", "salmon")
	var holes: Array = [dr, win, bw] + be
	_llagas(0.0, _ln, true, holes, func(x): return EAVE_W if x < wx else CORNICE)
	_zocalo(0.0, _ln, true, [dr.grow_individual(0.124, 0.0, 0.124, 0.0)])     # (the door's white jambs run down to its foot)
	box(-0.004, _gx(0.15) + PLINTH, 0.0, PIL, EAVE_W - _gx(0.15) - PLINTH, 0.022, "blanco")      # the corner's pilaster
	# the corner body: a meter box, its balcony door and its narrow balcony with the pots
	var gm := _gx(METER.get_center().x)
	box(METER.position.x, gm + METER.position.y, 0.0, METER.size.x, METER.size.y, 0.1, 0xe8e6de)
	box(METER.position.x + 0.02, gm + METER.position.y + 0.02, 0.1, METER.size.x - 0.04, METER.size.y - 0.04, 0.006, 0xd8d6ce)
	_recerco(bw, false)
	_balconera(bw, 0.25)
	_balcon((W_BAL[0] + W_BAL[1]) / 2.0, 1.4, 0.42, false)
	_macetas((W_BAL[0] + W_BAL[1]) / 2.0, 1.4, 0.42, 6)
	# the east body: the window below, the door, the two balconies, the cornice and the parapet
	_recerco(win, true)
	_ventana(win, 0.75)
	grille(win, 0.12, BLACK)
	_recerco(dr, false)
	_portal(dr)
	for i in range(E_BALS.size()):
		var r: Rect2 = be[i]
		_recerco(r, false)
		_balconera(r, 0.55 if i == 0 else 0.35)
		_balcon(E_BALS[i], 1.45, 0.45, true)
		_macetas(E_BALS[i], 1.45, 0.45, 5)
	box(wx, CORNICE, 0.0, _ln - wx, 0.15, 0.06, "blanco")
	box(wx, CORNICE + 0.15, 0.0, _ln - wx, 0.04, 0.03, "blanco")
	box(wx, ROOF_E, -0.26, _ln - wx, TOP - ROOF_E, 0.02, "salmon")                # the parapet's back
	box(wx - 0.004, TOP, -0.27, _ln - wx + 0.008, 0.05, 0.31, "blanco")           # its coping
	# the downpipe between the two bodies
	var px := wx - 0.1
	var gp := _gx(px)
	drum(Vector3(px, gp - 0.05, 0.07), 0.04, 0.04, EAVE_W + 0.05 - gp, 0x8a8c8e, 10)
	box(px - 0.06, gp, 0.02, 0.12, 0.25, 0.12, 0x7a7c7e)

# ---------------- the Callejón del Parto ----------------
func _parto() -> void:
	face(_e, Vector2.ZERO)                    # (seen from the alley: its north end on the left, the corner on the right)
	var holes: Array = []
	var lows: Array = []
	var ups: Array = []
	for w in P_LOW:
		var x: float = plen - float(w[0])
		var r := Rect2(x - float(w[1]) / 2.0, _gs(float(w[0])) + SILL, float(w[1]), float(w[2]))
		lows.append(r)
		holes.append(r)
	for w in P_UP:
		var x: float = plen - float(w[0])
		var r := Rect2(x - float(w[1]) / 2.0, F1 + SILL, float(w[1]), float(w[2]))
		ups.append(r)
		holes.append(r)
	masonry(0.0, plen, -1.5, EAVE_W, holes, [], "salmon", "salmon")
	_llagas(0.0, plen, false, holes, func(_x): return EAVE_W)
	_zocalo(0.0, plen, false, [])
	box(plen - PIL + 0.004, _gs(0.15) + PLINTH, 0.0, PIL, EAVE_W - _gs(0.15) - PLINTH, 0.022, "blanco")     # the corner's pilaster
	box(0.0, F1 - 0.16, -0.003, plen - PIL, 0.16, 0.053, "blanco")                # the string course (its back a hair in the wall)
	for r: Rect2 in lows:
		_recerco(r, true)
		_ventana(r, 0.8)
		grille(r, 0.12, BLACK)
	for i in range(ups.size()):
		var r: Rect2 = ups[i]
		_recerco(r, true)
		_ventana(r, [0.55, 0.7, 0.45][i])
	home()

## the lines of the render: courses every COURSE, joints every BLOCK, staggered, kept off the openings
func _llagas(x0: float, x1: float, salvador: bool, holes: Array, top: Callable) -> void:
	var gmin := 99.0
	for k in range(5):
		var xx := x0 + (x1 - x0) * k / 4.0
		gmin = minf(gmin, _gx(xx) if salvador else _gs(plen - xx))
	var y := gmin + PLINTH + COURSE
	var row := 0
	while y < 7.0:
		var segs: Array = [[x0 + PIL + 0.02, x1 - 0.02]] if salvador else [[x0 + 0.02, x1 - PIL - 0.02]]
		for h: Rect2 in holes:
			if y > h.position.y - 0.16 and y < h.end.y + 0.24:
				var nsegs: Array = []
				for sg in segs:
					var a: float = sg[0]
					var b: float = sg[1]
					var ha := h.position.x - 0.16
					var hb := h.end.x + 0.16
					if hb <= a or ha >= b:
						nsegs.append(sg)
						continue
					if ha > a:
						nsegs.append([a, ha])
					if hb < b:
						nsegs.append([hb, b])
				segs = nsegs
		for sg in segs:
			var a: float = sg[0]
			var b: float = sg[1]
			var lim: float = top.call((a + b) / 2.0)
			if y > lim - 0.2 or b - a < 0.1 or (not salvador and y > F1 - 0.2 and y < F1 + 0.02):     # (none under the alley's string course)
				continue
			# a segment may run under the corner body's lower eaves at one end: cut it there
			if salvador and a < wx and b > wx:
				if y < EAVE_W - 0.2:
					box(a, y, 0.001, b - a, 0.012, 0.004, LINE)
				else:
					box(wx, y, 0.001, b - wx, 0.012, 0.004, LINE)
			else:
				box(a, y, 0.001, b - a, 0.012, 0.004, LINE)
			var jx := a + (BLOCK / 2.0 if row % 2 == 1 else 0.0) + BLOCK
			while jx < b - 0.1:
				if y + COURSE < lim - 0.15 and not (salvador and jx < wx and y + COURSE > EAVE_W - 0.2):
					var inside := false
					for h: Rect2 in holes:
						if jx > h.position.x - 0.16 and jx < h.end.x + 0.16 and y + COURSE > h.position.y - 0.16 and y < h.end.y + 0.24:
							inside = true
					if not inside:
						box(jx - 0.006, y + 0.012, 0.001, 0.012, COURSE - 0.012, 0.004, LINE)
				jx += BLOCK
		y += COURSE
		row += 1

## the foot of stone-look tiles, stepping with the street; gaps where the doors are
func _zocalo(x0: float, x1: float, salvador: bool, gaps: Array) -> void:
	var x := x0
	while x < x1 - 0.01:
		var nx := minf(x + 1.0, x1)
		for gr: Rect2 in gaps:
			if x < gr.position.x and nx > gr.position.x:
				nx = gr.position.x
			elif x >= gr.position.x - 0.001 and x < gr.end.x:
				x = gr.end.x
				nx = minf(x + 1.0, x1)
		if nx <= x:
			break
		var g := _gx((x + nx) / 2.0) if salvador else _gs(plen - (x + nx) / 2.0)
		box(x, g - 0.4, 0.0, nx - x, PLINTH + 0.4, 0.035, "zocalo")
		box(x, g + PLINTH, 0.0, nx - x, 0.03, 0.05, "blanco")        # its white capping
		x = nx

## the white surround of an opening: jambs, a head, and under a window its sill
func _recerco(r: Rect2, sill: bool) -> void:
	var s := 0.12
	box(r.position.x - s, r.position.y, 0.0, s, r.size.y, 0.03, "blanco")
	box(r.end.x, r.position.y, 0.0, s, r.size.y, 0.03, "blanco")
	box(r.position.x - s, r.end.y, 0.0, r.size.x + 2.0 * s, s, 0.03, "blanco")
	if sill:
		box(r.position.x - s - 0.03, r.position.y - 0.06, 0.0, r.size.x + 2.0 * s + 0.06, 0.06, 0.07, "blanco")

## a window: white aluminium, its ochre blind `down` of the way
func _ventana(r: Rect2, down: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.16
	box(a.x + 0.004, a.y, z - 0.05, r.size.x - 0.008, r.size.y, 0.02, 0x1d2328)
	var h := (r.size.y - 0.15) * down
	box(a.x + 0.05, b.y - 0.15 - h, z + 0.045, r.size.x - 0.1, h, 0.012, BLIND)
	var y := b.y - 0.15 - h + 0.05
	while y < b.y - 0.17:
		box(a.x + 0.05, y, z + 0.057, r.size.x - 0.1, 0.008, 0.004, BLIND_D)
		y += 0.055
	box(a.x + 0.004, b.y - 0.15, z - 0.02, r.size.x - 0.008, 0.146, 0.1, ALU)
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.004, mid], [mid, b.x - 0.004]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		for q in [[x0, a.y, 0.045, r.size.y - 0.15], [x1 - 0.045, a.y, 0.045, r.size.y - 0.15], [x0, a.y, x1 - x0, 0.045], [x0, b.y - 0.195, x1 - x0, 0.045]]:
			box(q[0], q[1], z, q[2], q[3], 0.04, ALU)
		box(x0 + 0.045, a.y + 0.045, z + 0.015, x1 - x0 - 0.09, r.size.y - 0.24, 0.004, GLASS)
	openings += 1

## a balcony door: white aluminium, two glazed leaves, a lace curtain behind, its blind `down` of the way
func _balconera(r: Rect2, down: float) -> void:
	var a := r.position
	var b := r.end
	var z := -0.16
	box(a.x + 0.004, a.y, z - 0.05, r.size.x - 0.008, r.size.y, 0.02, 0xe8e4da)              # the curtain
	var h := (r.size.y - 0.17) * down
	box(a.x + 0.05, b.y - 0.17 - h, z + 0.045, r.size.x - 0.1, h, 0.012, BLIND)
	var y := b.y - 0.17 - h + 0.05
	while y < b.y - 0.19:
		box(a.x + 0.05, y, z + 0.057, r.size.x - 0.1, 0.008, 0.004, BLIND_D)
		y += 0.055
	box(a.x + 0.004, b.y - 0.17, z - 0.02, r.size.x - 0.008, 0.166, 0.1, ALU)
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.004, mid], [mid, b.x - 0.004]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		for q in [[x0, a.y, 0.05, r.size.y - 0.17], [x1 - 0.05, a.y, 0.05, r.size.y - 0.17], [x0, a.y, x1 - x0, 0.1], [x0, b.y - 0.22, x1 - x0, 0.05]]:
			box(q[0], q[1], z, q[2], q[3], 0.04, ALU)
		box(x0 + 0.05, a.y + 0.1, z + 0.015, x1 - x0 - 0.1, r.size.y - 0.32, 0.004, GLASS)
	openings += 1

## the house door: a marble step, one leaf of brown wood in raised panels, a little glazed light at the top
func _portal(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var z := -0.18
	box(a.x - 0.06, a.y - 0.3, z, r.size.x + 0.12, 0.304, 0.42, "marmol")
	var f := a.y
	box(a.x + 0.004, f, z - 0.02, r.size.x - 0.008, b.y - f - 0.004, 0.05, WOOD)
	for p in [[0.12, 0.85], [0.95, 1.75]]:
		var y0: float = f + float(p[0])
		var y1: float = f + float(p[1])
		box(a.x + 0.1, y0, z + 0.03, r.size.x - 0.2, y1 - y0, 0.02, WOOD_D)
		box(a.x + 0.14, y0 + 0.04, z + 0.05, r.size.x - 0.28, y1 - y0 - 0.08, 0.012, WOOD)
	box(a.x + 0.12, f + 1.85, z + 0.03, r.size.x - 0.24, b.y - f - 2.0, 0.004, GLASS)
	ball(Vector3(b.x - 0.16, f + 1.0, z + 0.06), 0.03, 0xb89a50)
	feet.append(f - _gx((a.x + b.x) / 2.0))
	openings += 1

## a balcony: a white slab, an iron railing round its three sides (bellied bars on the east body's, plain on the corner's)
func _balcon(cx: float, w: float, out: float, bellied: bool) -> void:
	var x0 := cx - w / 2.0
	var x1 := cx + w / 2.0
	box(x0, F1 - 0.14, 0.0, w, 0.14, out, "blanco")
	var y0 := F1
	var top := 0.95
	var zf := out - 0.05
	for px in [x0 + 0.03, x1 - 0.03]:
		box(px - 0.02, y0, zf - 0.02, 0.04, top + 0.03, 0.04, BLACK)
	box(x0 + 0.03, y0 + top - 0.035, zf - 0.02, w - 0.06, 0.04, 0.04, BLACK)
	box(x0 + 0.03, y0 + 0.07, zf - 0.012, w - 0.06, 0.025, 0.025, BLACK)
	for sx in [x0 + 0.03, x1 - 0.03]:
		box(sx - 0.015, y0 + top - 0.035, 0.0, 0.03, 0.04, zf, BLACK)
		box(sx - 0.012, y0 + 0.07, 0.0, 0.024, 0.025, zf, BLACK)
	var n := int((w - 0.06) / 0.11)
	for i in range(1, n):
		var x := x0 + 0.03 + (w - 0.06) * i / n
		box(x - 0.008, y0 + 0.095, zf - 0.008, 0.016, top - 0.13, 0.016, BLACK)
		if bellied:
			ball(Vector3(x, y0 + 0.42, zf), 0.028, BLACK, 1.8, 8, 5)
	for sx in [x0 + 0.03, x1 - 0.03]:
		for k in range(1, 4):
			var z := zf * k / 4.0
			box(sx - 0.008, y0 + 0.095, z - 0.008, 0.016, top - 0.13, 0.016, BLACK)
	balconies += 1

## the pots on a balcony: on its floor along the railing, and hung on the rail's outside
func _macetas(cx: float, w: float, out: float, n: int) -> void:
	for i in range(n):
		var x := cx - w / 2.0 + 0.14 + (w - 0.28) * i / maxi(1, n - 1)
		var hung := i % 2 == 1
		var y := F1 + (0.82 if hung else 0.0)
		var z := out + 0.07 if hung else out - 0.17
		var r := 0.075 if hung else 0.09
		drum(Vector3(x, y, z), r * 0.8, r, r * 1.7, POT, 8)
		ball(Vector3(x, y + r * 1.8, z), r * 1.15, LEAF, 0.8, 8, 5)
		if not hung and i % 3 == 0:
			ball(Vector3(x + 0.03, y + r * 2.6, z), r * 0.5, 0xc8384a, 1.0, 6, 4)      # a geranium in flower
		pots += 1

# ---------------- the roofs ----------------
## the corner body: one range falling to the alley from a ridge WIDE in from it, hipped down to the Salvador, its eaves
## edged in white; the east body and the backs: flat behind the parapet, the corner body's ridge against their side
func _tejados(lid: Array) -> void:
	home()
	var y_e := EAVE_W - PITCH * EAVE
	var y_r := EAVE_W + PITCH * WIDE
	var t0 := (EAVE + _np.y * EAVE) / _dp.y                  # the corner of the eaves: EAVE out of both fronts
	var c0 := -_np * EAVE + _dp * t0
	var n0 := _e - _np * EAVE
	var ra_t := (-WIDE - _np.y * WIDE) / _dp.y               # where the ridge stands WIDE back from the Salvador
	var ra := _np * WIDE + _dp * ra_t
	var rn := _np * WIDE + _dp * plen
	var se_t := (EAVE - _np.y * WIDE) / _dp.y
	var se := _np * WIDE + _dp * se_t
	roof([Vector3(c0.x, y_e, c0.y), Vector3(n0.x, y_e, n0.y), Vector3(rn.x, y_r, rn.y), Vector3(ra.x, y_r, ra.y)])
	roof([Vector3(c0.x, y_e, c0.y), Vector3(ra.x, y_r, ra.y), Vector3(se.x, y_e, se.y)])
	ridge(Vector3(c0.x, y_e, c0.y), Vector3(ra.x, y_r, ra.y))
	top_y = maxf(TOP, y_r)
	# the white ceramic along its eaves: the alley's and the street's
	for e in [[c0, n0], [c0, se]]:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		var n := int(a.distance_to(b) / 0.19)
		for i in range(n + 1):
			var p := a.lerp(b, float(i) / n)
			ball(Vector3(p.x, y_e - 0.02, p.y), 0.085, 0xf2efe6, 0.6, 8, 4)
	# the east body's side over the hip, and the wall from the flat roof up to the ridge
	var sf := _np * WIDE + _dp * ((0.0 - _np.y * WIDE) / _dp.y)           # the ridge line at the Salvador front
	pieces += 1
	tri(Vector3(sf.x, EAVE_W, sf.y), Vector3(sf.x, TOP, sf.y), Vector3(ra.x, y_r, ra.y), "salmon", Vector3(-_np.x, 0, -_np.y))
	tri(Vector3(sf.x, EAVE_W, sf.y), Vector3(ra.x, y_r, ra.y), Vector3(sf.x, TOP, sf.y), "salmon", Vector3(_np.x, 0, _np.y))
	quad(Vector3(ra.x, ROOF_E, ra.y), Vector3(rn.x, ROOF_E, rn.y), Vector3(rn.x, y_r, rn.y), Vector3(ra.x, y_r, ra.y), "medianera", Vector3(_np.x, 0, _np.y))
	quad(Vector3(_e.x, EAVE_W - 0.3, _e.y), Vector3(rn.x, EAVE_W - 0.3, rn.y), Vector3(rn.x, y_r, rn.y), Vector3(_e.x, EAVE_W, _e.y), "medianera", Vector3(-_dp.x, 0, -_dp.y))
	# the flat roof: the ring less the corner body's strip
	var strip := PackedVector2Array([c0 - _dp * 0.5 + Vector2(0, 0.5), n0 - _np * 0.5, rn, se + Vector2(0, 0.5)])
	for poly in Geometry2D.clip_polygons(PackedVector2Array(lid), strip):
		flat(poly, ROOF_E, 0x9a948a)

## the pavement along the alley front, laid by hand where the drawn asphalt comes up to the wall (the street keeps its
## width: the gap is measured to the drawn road, as house 15's across the alley, salv_quince.gd)
func _acera_parto() -> void:
	home()
	var pts: Array = []
	var n := maxi(2, int(ceil(plen)))
	for i in range(n + 1):
		pts.append(_dp * (plen * i / n))
	var deep: Array = []
	for p: Vector2 in pts:
		var q: Vector2 = p - _np * 0.3
		var d: float = MapData.road_edge_dist(spot(q.x, q.y))
		var r = MapData.road_hit
		if r == null or int(r.road["k"]) == 1:
			deep.append(0.0)
			alley.append([p.length(), -1.0, ground(p.x, p.y)])
			continue
		d += r.hw - MapData.fitted_hw(r) + 0.3
		alley.append([p.length(), d, ground(p.x, p.y)])
		deep.append(clampf(maxf(d, 0.55), 0.0, 1.5) if d > 0.3 else 0.0)     # (here the gap is narrow all along: one even strip)
	for i in range(pts.size() - 1):
		var w0: float = deep[i]
		var w1: float = deep[i + 1]
		if w0 <= 0.0 or w1 <= 0.0:
			continue
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		quad(_on(a + _np * 0.02, 0.03), _on(b + _np * 0.02, 0.03), _on(b - _np * (w1 - 0.2), 0.03), _on(a - _np * (w0 - 0.2), 0.03), "baldosa", Vector3.UP)
		quad(_on(a - _np * (w0 - 0.2), 0.05), _on(b - _np * (w1 - 0.2), 0.05), _on(b - _np * (w1 + 0.02), 0.05), _on(a - _np * (w0 + 0.02), 0.05), 0xb9b4a8, Vector3.UP)    # the kerb
		paved += a.distance_to(b)
	pieces += 1

func _on(p: Vector2, lift: float) -> Vector3:
	return Vector3(p.x, ground(p.x, p.y) + lift, p.y)
