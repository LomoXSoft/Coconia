extends "res://scripts/obra.gd"
## The corner house of the pedestrian Calle Real with the Calle de la Palma, west side, the last of that side (the
## user, 29 November 2026: "Vamos a ponernos con el tramo peatonal de la calle real ... Iremos elemento por elemento,
## uno a uno, y con atención al detalle"; 30 November: "Vamos a terminar este lado de la calle"). Element 16.
## Texturas's house real_19 (built in 1953 by the Catastro), handed over to be built by hand.
##
## As six captures of Street View of November 2024 that the user sent on 1 December 2026 show it. Two floors under a
## flat top: sand-coloured render lined out in panels between pale smooth bands, on a grey plinth; a moulded cornice
## all round and a parapet over it. Three fronts: the Calle Real (two barred windows below, two windows above with
## their blinds down and a low iron rail on a moulded sill), a short chamfer, and the Calle de la Palma (the same,
## two and two). On the chamfer, the house's big double door of dark carved wood with brass on it and a grille over
## it; over the door a closed bay stands out on its slab, wider than the chamfer, with a window and a rail in
## hexagons on its front and a slit of a window in each cheek, and a pier with a pointed pinnacle over each of its
## corners; two more piers with their pinnacles stand at the two far ends of the parapet.
##
## A house, not a business: no sign, no name, no hours, no number. Nothing is entered. No characters. No lamps.
## The street falls some 1.3 m round it (the game's relief), from the tall house's end down to the Palma's end: the
## floor is the door's sill, the plinth's top is level, and so it stands low at the south end of the Calle Real and
## tall along the Palma.
## My own readings, not in any capture: what is behind the parapet (a low range of tiles).
## The Palma side is two windows over two (two captures have a van before it, the other two show it).
## The street signs, the mirror and the flowerpot of the captures are not built here.
##
## Frame: origin at the south end of the Calle Real front (PA, the tall house's north end), +x along it northwards,
## +z out of it (east, into the street). y = 0 the door's sill, a step over the street before the chamfer.
## Measured: referencias/calle_real/LEEME.md.

const HOUSE := "real_19"
const PA := Vector2(-74.34, -46.22)       # the Calle Real front: its south end (the tall house's north end)...
const PB := Vector2(-73.22, -54.73)       # ...and where it bends into the chamfer
const PC := Vector2(-74.36, -57.23)       # where the chamfer bends into the Palma
const PD := Vector2(-81.21, -64.13)       # the Palma side's end (the tobacconist's)
const PLINTH := 0.7                       # the grey plinth's top, level all round
const FLOOR_Y := 3.3                      # the band between the two floors (the bay's slab): its underside...
const FLOOR_H := 0.2                      # ...and how thick it is
const SILL_UP := 4.35                     # the upper windows' sills
const WIN_H := 1.8
const WIN_W := 1.2
const EAVE_Y := 6.75                      # the cornice's foot
const TOP := 7.0                          # its top: where the parapet starts
const PAR := 7.6                          # the parapet's top
const R_WIN := [2.6, 5.7]                 # the Calle Real front: the middle of each bay of windows, along it
const R_SILL := 1.1                       # its ground-floor windows: sill, head
const R_HEAD := 2.75
const P_WIN := [3.4, 7.2]                 # the Palma side: the middle of each bay, from the chamfer
const P_SILL := 0.95                      # its ground-floor windows: lower, as the street is by then
const P_HEAD := 2.75
const GF_W := 1.2
const DOOR_W := 1.5                       # the door on the chamfer: its hole...
const DOOR_H := 2.3                       # ...its leaves...
const DOOR_TOP := 2.72                    # ...and the head of the grille over them
const BAY_OUT := 0.7                     # the bay: how far its front stands out of the chamfer...
const BAY_E := 0.25                       # ...and how much wider than the chamfer it is, at each side
const BAY_WIN := 1.5
const SLIT_W := 0.34                      # the slit of a window in each cheek
const M := 0.16                           # the plain band left round each opening
const GAP := 0.035                        # half the band between two panels
const RAIL := 0.45                        # the windows' rails
const RH := 1.9                           # half the depth of the range of tiles behind the parapet
const PITCH := 0.22
const BLIND := 0xd6c8ae                   # the roller blinds: a pale beige...
const BLIND_D := 0xc9ba9f
const PINK := 0xd8baa6                    # ...and the bay's, pinkish
const PINK_D := 0xcbab97
const FRAME := 0x5a3d28                   # the windows' joinery
const GLASS := 0x1f262c
const WOOD := 0x4b2f20                    # the door
const WOOD_L := 0x5f3d29
const WOOD_D := 0x2a1a13
const BRASS := 0xb8963c
const SILL_R := 0x9c5a48                  # the thin red sill of the ground-floor windows
const STEP := 0x9a968c
const FLAT := 0x8f8a80

var windows := 0                          # the windows upstairs (the bay's and its two slits too)
var barred := 0                           # the barred windows of the ground floor
var doors := 0
var bays := 0
var pinnacles := 0
var panels := 0                           # the panels the render is lined out in
var posts := 0
var grounds: Array = []                   # how high the street is along the three fronts, over the floor (for the self-test to tell)
var sills: Array = []                     # how high each ground-floor sill is over its own pavement
var plinth_low := 9.0                     # the least the plinth stands over the street
var bay_clear := 0.0                      # how much there is under the bay's slab, over the street at its highest there
var door_step := 0.0                      # the door's sill over the street before it
var fits := false                         # the map's outline still has the four corners of the three fronts
var out_of := Vector2.ZERO                # which way is out of the Calle Real front, on the map
var ridge_y := 0.0
var _l1 := 0.0
var _a := Vector2.ZERO                    # the four corners, in the frame
var _b := Vector2.ZERO
var _c := Vector2.ZERO
var _d := Vector2.ZERO
var _bl := Vector2.ZERO                   # the bay's front: its left end and its right one...
var _br := Vector2.ZERO
var _p1 := Vector2.ZERO                   # ...and where its cheeks meet the Calle Real front and the Palma side
var _p2 := Vector2.ZERO

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"arena":            # the rough sand-coloured render of the panels
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.8, 0.66, 0.48)), 0.06)
		"banda":            # the smooth pale bands between them, the sills, the cornice
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.85, 0.72)), 0.08)
		"zocalo":           # the grey cement of the plinth
			m = _glow(Tex.mat("granular_concrete", Color(0.7, 0.7, 0.68)), 0.05)
		"medianera":        # the plain render of the walls nobody looks at
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.86, 0.83, 0.77)), 0.2)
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
	_l1 = PA.distance_to(PB)
	var uc := (PC - PB).normalized()
	var before_door := (PB + PC) / 2.0 + Vector2(-uc.y, uc.x) * 0.45
	door_step = 0.12
	level = MapData.height(before_door) + door_step            # the floor: the door's sill, a step over the street before it
	transform.origin.y = level
	W.add_child(self)
	var outline: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var on_street: Array = []
	var found := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var hit := false
		for q: Vector2 in [PA, PB, PC, PD]:
			if p.distance_to(q) < 0.05:
				hit = true
		if hit:
			found += 1
		on_street.append(hit)
		outline.append(_here(p))
	fits = found == 4
	var rn := outline.size()
	var skip: Array = []                                 # the three fronts are built apart; the rest are plain walls
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
	ring_walls(outline, -3.0, TOP + 0.03, "medianera", skip)
	home()
	# (ring_walls sets each wall 2.5 cm inside its line: where two of them meet at an inside corner that leaves a slit
	# one sees through -- a slim post in each such corner)
	var area2 := 0.0
	for i in range(rn):
		area2 += (outline[i] as Vector2).cross(outline[(i + 1) % rn] as Vector2)
	for i in range(rn):
		var prev := (i + rn - 1) % rn
		if i in skip or prev in skip:
			continue
		var v: Vector2 = outline[i]
		if (v - (outline[prev] as Vector2)).cross((outline[(i + 1) % rn] as Vector2) - v) * area2 < 0.0:
			box(v.x - 0.03, -3.0, v.y - 0.03, 0.06, TOP + 3.01, 0.06, "medianera")
			posts += 1
	# the four corners and the bay, in the frame
	_a = Vector2.ZERO
	_b = Vector2(_l1, 0.0)
	_c = _here(PC)
	_d = _here(PD)
	var dch := (_c - _b).normalized()
	var nch := Vector2(-dch.y, dch.x)
	_bl = _b + nch * BAY_OUT - dch * BAY_E
	_br = _c + nch * BAY_OUT + dch * BAY_E
	var q1 = Geometry2D.line_intersects_line(_bl, -nch, _a, _b - _a)
	var q2 = Geometry2D.line_intersects_line(_br, -nch, _c, _d - _c)
	_p1 = (q1 as Vector2) if q1 != null else _b
	_p2 = (q2 as Vector2) if q2 != null else _c
	# the street along the three fronts
	var hi_bay := -9.0
	for pair in [[_a, _b], [_b, _c], [_c, _d]]:
		var e0: Vector2 = pair[0]
		var e1: Vector2 = pair[1]
		var en := (e1 - e0).normalized()
		var eo := Vector2(-en.y, en.x)
		for t: float in [0.03, 0.25, 0.5, 0.75, 0.97]:
			var sp := e0.lerp(e1, t) + eo * 0.4
			var gh := ground(sp.x, sp.y)
			grounds.append(gh)
			plinth_low = minf(plinth_low, PLINTH - gh)
	for at: Vector2 in [_p1 + Vector2(0, 0.5), _bl + nch * 0.3, _br + nch * 0.3, (_bl + _br) / 2.0 + nch * 0.3]:
		hi_bay = maxf(hi_bay, ground(at.x, at.y))
	bay_clear = FLOOR_Y - hi_bay
	_real()
	_chaflan()
	_palma()
	_mirador()
	_molduras()
	_tejado(outline)
	# the big planter that stands before the Calle Real front, between its two windows: street furniture, to be knocked
	# over like the bins (the user, 1 December 2026; props.gd makes it)
	W.extra_props.append(["maceton", spot(4.15, 1.0), 0.0, 0])
	_commit()
	home()
	# what stops you: the whole house (nothing of it is walked into)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(outline)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, PAR)

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

## how high the street is before a spot of the wall being built (x along it), over the floor
func _calle(x: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, 0.4)
	return ground(p.x, p.z)

# ---------------- the render in panels ----------------
## A wall of the house on the plane of the frame being built: the pale smooth render with its panels of rough sand
## between bands, round the holes
func _muro(x0: float, x1: float, y0: float, y1: float, holes: Array) -> void:
	var keep: Array = []
	for r: Rect2 in holes:
		keep.append(r.grow(M))
	keep.append(Rect2(x0 - 1.0, FLOOR_Y - 0.04, x1 - x0 + 2.0, FLOOR_H + 0.08))        # (the band between the floors and the cornice go over these)
	keep.append(Rect2(x0 - 1.0, EAVE_Y - 0.04, x1 - x0 + 2.0, TOP - EAVE_Y + 0.08))
	var ps := _despiece(x0, x1, maxf(y0, PLINTH) + 0.04, y1 - 0.05, keep)
	panels += ps.size()
	masonry(x0, x1, y0, y1, holes, ps, "banda", "arena")
	# (masonry joins each row into runs of its own, so two rows of many panels do not share their corners and pinholes
	# show at them: a plain wall just behind stops them)
	var grown: Array = []
	for r: Rect2 in holes:
		grown.append(r.grow(0.02))
	var front := _xf
	_xf = front * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.014))
	masonry(x0, x1, y0, y1, grown, [], "banda")
	_xf = front

## the panels of a stretch of wall: it is cut at the edges of what is kept plain and wherever a piece would be too
## long, and every piece that is not kept plain is a panel, a band's half in from its edges
func _despiece(x0: float, x1: float, y0: float, y1: float, keep: Array) -> Array:
	var xs: Array = [x0, x1]
	var ys: Array = [y0, y1]
	for r: Rect2 in keep:
		for v: float in [r.position.x, r.end.x]:
			if v > x0 and v < x1:
				xs.append(v)
		for v: float in [r.position.y, r.end.y]:
			if v > y0 and v < y1:
				ys.append(v)
	xs = _cortes(xs, 1.0)
	ys = _cortes(ys, 1.15)
	var out: Array = []
	for i in range(xs.size() - 1):
		for j in range(ys.size() - 1):
			var cell := Rect2(float(xs[i]), float(ys[j]), float(xs[i + 1]) - float(xs[i]), float(ys[j + 1]) - float(ys[j]))
			var mid := cell.get_center()
			var plain := false
			for r: Rect2 in keep:
				if r.has_point(mid):
					plain = true
					break
			if not plain and cell.size.x > 0.16 and cell.size.y > 0.16:
				out.append(cell.grow(-GAP))
	return out

## those cuts in order, the ones too near the one before left out, the long stretches cut into equal parts
func _cortes(v: Array, longest: float) -> Array:
	v.sort()
	var kept: Array = [v[0]]
	for k in range(1, v.size() - 1):
		if float(v[k]) - float(kept[kept.size() - 1]) > 0.2 and float(v[v.size() - 1]) - float(v[k]) > 0.2:
			kept.append(v[k])
	kept.append(v[v.size() - 1])
	var out: Array = []
	for k in range(kept.size() - 1):
		var c0: float = kept[k]
		var c1: float = kept[k + 1]
		var n := maxi(1, int(ceil((c1 - c0) / longest - 0.001)))
		for q in range(n):
			out.append(c0 + (c1 - c0) * q / n)
	out.append(kept[kept.size() - 1])
	return out

# ---------------- the three fronts ----------------
## The Calle Real front: two barred windows below and two windows above; its north end, under the bay, is the
## ground floor only
func _real() -> void:
	var up := _a.distance_to(_p1)
	face(_a, _b)
	var gf: Array = []
	var uf: Array = []
	for cx: float in R_WIN:
		gf.append(Rect2(cx - GF_W / 2.0, R_SILL, GF_W, R_HEAD - R_SILL))
		uf.append(Rect2(cx - WIN_W / 2.0, SILL_UP, WIN_W, WIN_H))
	_muro(0.0, up, -3.0, PAR, gf + uf)
	_muro(up, _l1, -3.0, FLOOR_Y, [])
	for r: Rect2 in gf:
		_reja(r)
	for r: Rect2 in uf:
		_balconcillo(r, false)
	box(4.15 - 0.18, TOP, -0.28, 0.36, PAR + 0.14 - TOP, 0.31, "banda")           # a pier on the parapet, between the two bays...
	_pinaculo(0.012)                                                             # ...and one with its pinnacle at the tall house's end
	home()

## The Palma side: the same, two and two; its end by the chamfer, under the bay, is the ground floor only
func _palma() -> void:
	var from := _c.distance_to(_p2)
	var ln := face(_c, _d)
	var gf: Array = []
	var uf: Array = []
	for cx: float in P_WIN:
		gf.append(Rect2(cx - GF_W / 2.0, P_SILL, GF_W, P_HEAD - P_SILL))
		uf.append(Rect2(cx - WIN_W / 2.0, SILL_UP, WIN_W, WIN_H))
	_muro(0.0, from, -3.0, FLOOR_Y, [])
	_muro(from, ln, -3.0, PAR, gf + uf)
	for r: Rect2 in gf:
		_reja(r)
	for r: Rect2 in uf:
		_balconcillo(r, false)
	box(5.3 - 0.18, TOP, -0.28, 0.36, PAR + 0.14 - TOP, 0.31, "banda")
	_pinaculo(ln - 0.372)                                                        # (the pier at the far end, with its pinnacle)
	home()

## The chamfer: the ground floor only (the bay is over it), with the house's door
func _chaflan() -> void:
	var ln := face(_b, _c)
	var x0 := ln / 2.0 - DOOR_W / 2.0
	_muro(0.0, ln, -3.0, FLOOR_Y, [Rect2(x0, -1.5, DOOR_W, DOOR_TOP + 1.5)])
	_porton(x0)
	home()

## a pier on the parapet with its pointed pinnacle, from `px` along the wall being built
func _pinaculo(px: float) -> void:
	box(px, TOP, -0.33, 0.36, PAR + 0.3 - TOP, 0.36, "banda")
	box(px - 0.04, PAR + 0.3, -0.37, 0.44, 0.07, 0.44, "banda")
	drum(Vector3(px + 0.18, PAR + 0.37, -0.15), 0.17, 0.015, 0.8, "banda", 4)
	pinnacles += 1

## A barred window of the ground floor in its hole: dark joinery, its blind down behind it, a thin red sill, and the
## iron grille standing out before it
func _reja(r: Rect2) -> void:
	_hueco(r, 0.8)
	box(r.position.x - 0.1, r.position.y - 0.07, 0.0, r.size.x + 0.2, 0.07, 0.07, SILL_R)
	grille(r, 0.17, IRON)
	sills.append(r.position.y - _calle(r.get_center().x))
	barred += 1

## A window of the upper floor in its hole: its blind most of the way down, a moulded sill on its corbel, wider than
## the window, and a low rail of iron loops on the sill (`bay`: the bay's own, with a pinkish blind)
func _balconcillo(r: Rect2, bay: bool) -> void:
	_hueco(r, 0.72, bay)
	var wide := 0.3 if bay else 0.24
	box(r.position.x - wide, r.position.y - 0.1, 0.0, r.size.x + 2.0 * wide, 0.1, 0.26, "banda")
	box(r.position.x - wide + 0.09, r.position.y - 0.22, 0.0, r.size.x + 2.0 * wide - 0.18, 0.12, 0.14, "banda")
	_baranda(r.position.x - wide + 0.05, r.end.x + wide - 0.05, r.position.y, 0.22, true)
	windows += 1

## the glass, the brown joinery in two leaves and the blind `drop` of the way down, of an opening
func _hueco(r: Rect2, drop: float, pink := false) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y + 0.012
	var h := r.size.y - 0.024
	box(r.position.x, r.position.y, -0.33, r.size.x, r.size.y, 0.02, GLASS)
	box(x0, y0, -0.265, 0.06, h, 0.05, FRAME)
	box(x0 + w - 0.06, y0, -0.265, 0.06, h, 0.05, FRAME)
	box(x0 + 0.06, y0 + h - 0.06, -0.265, w - 0.12, 0.06, 0.05, FRAME)
	box(x0 + 0.06, y0, -0.265, w - 0.12, 0.06, 0.05, FRAME)
	if w > 0.6:
		box(x0 + w / 2.0 - 0.03, y0 + 0.06, -0.265, 0.06, h - 0.12, 0.05, FRAME)
	var dd := maxf(0.12, h * drop)
	box(x0, y0 + h - dd, -0.2, w, dd, 0.02, PINK if pink else BLIND)
	var y := y0 + h - dd + 0.04
	while y < y0 + h - 0.03:
		box(x0, y, -0.18, w, 0.03, 0.012, PINK_D if pink else BLIND_D)
		y += 0.1
	pieces += 1

## A low rail of flat iron standing on a sill, `z` out of the wall, with its returns to the wall: plain upright bars
## under a band of little squares or, with `hexagons`, a row of tall ones between its uprights
func _baranda(x0: float, x1: float, y: float, z: float, hexagons: bool) -> void:
	var bb := 0.016
	var yb := y + 0.04
	var yt := y + RAIL - bb
	box(x0, yb, z, x1 - x0, bb, bb, IRON)
	box(x0, yt, z, x1 - x0, bb, bb, IRON)
	for e: float in [x0, x1 - bb]:
		box(e, y, z, bb, yb - y, bb, IRON)
		box(e, yb + bb, z, bb, yt - yb - bb, bb, IRON)
		box(e, yb, 0.0, bb, bb, z, IRON)
		box(e, yt, 0.0, bb, bb, z, IRON)
	var i0 := x0 + bb
	var i1 := x1 - bb
	if hexagons:
		var n := maxi(2, int(round((i1 - i0) / 0.15)))
		var mw := (i1 - i0) / n
		var lo := yb + bb
		var kk := 0.085                                          # how tall each of a hexagon's two points is
		for i in range(n):
			var hx := i0 + i * mw
			var cx := hx + mw / 2.0
			var hw := mw * 0.3
			if i > 0:
				box(hx - 0.006, lo, z + 0.002, 0.012, yt - lo, 0.012, IRON)
			for sx: float in [-1.0, 1.0]:                            # (a tall hexagon between each two uprights)
				box(cx + sx * hw - 0.005, lo + kk, z + 0.003, 0.01, yt - lo - 2.0 * kk, 0.01, IRON)
				bar(Vector3(cx, yt - 0.008, z + 0.008), Vector3(cx + sx * hw, yt - kk, z + 0.008), 0.008, 0.01, IRON)
				bar(Vector3(cx, lo + 0.008, z + 0.008), Vector3(cx + sx * hw, lo + kk, z + 0.008), 0.008, 0.01, IRON)
	else:
		var n := maxi(2, int(round((i1 - i0) / 0.11)))
		var st := (i1 - i0) / n
		var yk := yt - 0.09                                    # the band's lower bar, in pieces between the uprights
		for i in range(n):
			if i > 0:
				box(i0 + i * st - 0.006, yb + bb, z + 0.002, 0.012, yt - yb - bb, 0.012, IRON)
			var k0 := i0 + i * st + (0.0 if i == 0 else 0.006)
			var k1 := i0 + (i + 1) * st - (0.0 if i == n - 1 else 0.006)
			box(k0, yk, z + 0.002, k1 - k0, 0.012, 0.012, IRON)
	pieces += 1

## The house's door on the chamfer: a stone step, a frame of dark wood, two leaves in raised panels with brass on
## them (a knocker and a pull each), and over them a grille of upright iron before dark glass
func _porton(x0: float) -> void:
	var a := x0 + 0.012
	var w := DOOR_W - 0.024
	box(a, -1.5, -DEEP, w, 1.5, DEEP + 0.32, STEP)
	var z := -0.26
	var head := DOOR_TOP - 0.012
	box(x0, 0.0, z - 0.06, DOOR_W, DOOR_TOP, 0.03, WOOD_D)                                    # the dark behind it all
	box(a, 0.0, z, 0.08, head, 0.08, WOOD)                                           # the frame...
	box(a + w - 0.08, 0.0, z, 0.08, head, 0.08, WOOD)
	box(a + 0.08, head - 0.08, z, w - 0.16, 0.08, 0.08, WOOD)
	box(a + 0.08, DOOR_H, z, w - 0.16, 0.07, 0.08, WOOD)                             # ...and the bar under the grille
	box(a + 0.08, DOOR_H + 0.07, z - 0.012, w - 0.16, head - 0.08 - DOOR_H - 0.07, 0.008, GLASS)
	var n := 9
	for i in range(n):                                                               # the grille over the door
		box(a + 0.08 + (w - 0.16) * (i + 0.5) / n - 0.006, DOOR_H + 0.07, z + 0.03, 0.012, head - 0.08 - DOOR_H - 0.07, 0.012, IRON)
	var lw := (w - 0.16) / 2.0
	for k in range(2):
		var lx := a + 0.08 + k * lw
		box(lx + 0.006, 0.0, z, lw - 0.012, DOOR_H, 0.03, WOOD)                      # a leaf...
		for row in [[0.12, 0.42], [0.62, 0.52], [1.22, 0.62], [1.92, 0.28]]:         # ...its raised panels, one inside another
			var ry: float = row[0]
			var rh: float = row[1]
			box(lx + 0.09, ry, z + 0.03, lw - 0.18, rh, 0.02, WOOD_L)
			box(lx + 0.17, ry + 0.07, z + 0.05, lw - 0.34, rh - 0.14, 0.014, WOOD)
		box(lx + lw / 2.0 - 0.015, 1.3, z + 0.064, 0.03, 0.16, 0.02, BRASS)          # ...its knocker and its pull
		box(lx + lw / 2.0 - 0.07, 0.98, z + 0.064, 0.14, 0.03, 0.02, BRASS)
	doors += 1
	pieces += 1

# ---------------- the bay over the door ----------------
## The closed bay: its front with a window and a rail in hexagons, its two cheeks with a slit each, a pier with a
## pointed pinnacle over each corner, and the underside of its slab
func _mirador() -> void:
	var y0 := FLOOR_Y + FLOOR_H
	var wd := face(_bl, _br)
	var win := Rect2(wd / 2.0 - BAY_WIN / 2.0, SILL_UP, BAY_WIN, WIN_H)
	_muro(0.0, wd, y0, PAR, [win])
	_balconcillo(win, true)
	for px: float in [-0.03, wd - 0.33]:                                             # the piers and their pinnacles
		_pinaculo(px)
	for side in range(2):                                                            # the cheeks
		var ln := face(_p1, _bl) if side == 0 else face(_br, _p2)
		var holes: Array = []
		if ln > SLIT_W + 0.24:
			holes.append(Rect2(ln / 2.0 - SLIT_W / 2.0, SILL_UP + 0.15, SLIT_W, WIN_H - 0.3))
		_muro(0.0, ln, y0, PAR, holes)
		for r: Rect2 in holes:
			_hueco(r, 0.6, true)
			box(r.position.x - 0.06, r.position.y - 0.08, 0.0, r.size.x + 0.12, 0.08, 0.12, "banda")
			_baranda(r.position.x - 0.05, r.end.x + 0.05, r.position.y, 0.09, false)
			windows += 1
	home()
	var under := PackedVector2Array([_p1, _bl, _br, _p2, _c, _b])
	var idx := Geometry2D.triangulate_polygon(under)
	for k in range(0, idx.size(), 3):
		tri(_v(under[idx[k]], FLOOR_Y), _v(under[idx[k + 1]], FLOOR_Y), _v(under[idx[k + 2]], FLOOR_Y), "banda", Vector3.DOWN)
		tri(_v(under[idx[k]], TOP - 0.02), _v(under[idx[k + 1]], TOP - 0.02), _v(under[idx[k + 2]], TOP - 0.02), FLAT, Vector3.UP)
	bays += 1
	pieces += 1

# ---------------- what runs round the house ----------------
## the line `pts` (x, z) moved `off` out of the house (in, if negative), its corners mitred
func _fuera(pts: Array, off: float) -> Array:
	var out: Array = []
	var n := pts.size()
	for i in range(n):
		var p: Vector2 = pts[i]
		var n0 := Vector2.ZERO
		var n1 := Vector2.ZERO
		if i > 0:
			var d0: Vector2 = (p - (pts[i - 1] as Vector2)).normalized()
			n0 = Vector2(-d0.y, d0.x)
		if i < n - 1:
			var d1: Vector2 = ((pts[i + 1] as Vector2) - p).normalized()
			n1 = Vector2(-d1.y, d1.x)
		if i == 0:
			n0 = n1
		if i == n - 1:
			n1 = n0
		out.append(p + (n0 + n1) * (off / (1.0 + n0.dot(n1))))
	return out

## A strip that runs along the line `pts`, from `off0` to `off1` out of it and from y0 to y1, mitred at the bends:
## its outer face, its top, its underside and its two ends (`back`: its inner face too)
func _franja(pts: Array, off0: float, off1: float, y0: float, y1: float, key, back := false) -> void:
	var inner := _fuera(pts, off0)
	var outer := _fuera(pts, off1)
	var last := pts.size() - 1
	for i in range(last):
		var dd: Vector2 = ((pts[i + 1] as Vector2) - (pts[i] as Vector2)).normalized()
		var nn := Vector3(-dd.y, 0.0, dd.x)
		var i0: Vector2 = inner[i]
		var i1: Vector2 = inner[i + 1]
		var o0: Vector2 = outer[i]
		var o1: Vector2 = outer[i + 1]
		quad(_v(o0, y0), _v(o1, y0), _v(o1, y1), _v(o0, y1), key, nn)
		quad(_v(i0, y1), _v(i1, y1), _v(o1, y1), _v(o0, y1), key, Vector3.UP)
		quad(_v(i0, y0), _v(i1, y0), _v(o1, y0), _v(o0, y0), key, Vector3.DOWN)
		if back:
			quad(_v(i0, y0), _v(i1, y0), _v(i1, y1), _v(i0, y1), key, -nn)
		if i == 0:
			quad(_v(i0, y0), _v(o0, y0), _v(o0, y1), _v(i0, y1), key, Vector3(-dd.x, 0.0, -dd.y))
		if i == last - 1:
			quad(_v(i1, y0), _v(o1, y0), _v(o1, y1), _v(i1, y1), key, Vector3(dd.x, 0.0, dd.y))
	pieces += 1

## The plinth (broken at the door), the band between the floors (round the bay it is its slab's edge), the cornice
## in two steps, and the parapet's coping and its back
func _molduras() -> void:
	home()
	var dch := (_c - _b).normalized()
	var half := _b.distance_to(_c) / 2.0
	_franja([_a, _b, _b + dch * (half - DOOR_W / 2.0)], 0.0, 0.05, -3.0, PLINTH, "zocalo")
	_franja([_b + dch * (half + DOOR_W / 2.0), _c, _d], 0.0, 0.05, -3.0, PLINTH, "zocalo")
	var line: Array = [_a, _p1, _bl, _br, _p2, _d]
	_franja(line, 0.0, 0.06, FLOOR_Y, FLOOR_Y + FLOOR_H, "banda")
	_franja([_p1, _bl, _br, _p2], 0.06, 0.15, FLOOR_Y + 0.07, FLOOR_Y + FLOOR_H, "banda")       # (the bay's slab: a thicker lip)
	_franja(line, 0.0, 0.12, EAVE_Y, EAVE_Y + 0.12, "banda")
	_franja(line, 0.0, 0.22, EAVE_Y + 0.12, TOP, "banda")
	_franja(line, -0.25, 0.05, PAR, PAR + 0.08, "banda", true)
	var inner := _fuera(line, -0.22)                                                 # the parapet's back
	for i in range(line.size() - 1):
		var dd: Vector2 = ((line[i + 1] as Vector2) - (line[i] as Vector2)).normalized()
		quad(_v(inner[i], TOP - 0.02), _v(inner[i + 1], TOP - 0.02), _v(inner[i + 1], PAR), _v(inner[i], PAR), "medianera", Vector3(dd.y, 0.0, -dd.x))
	pieces += 1

# ---------------- the top ----------------
## The flat lid behind the parapet and, over it, a low range of tiles along the three fronts (nothing of it shows
## from the street: my own reading). Its two ends die into the taller neighbours.
func _tejado(outline: Array) -> void:
	home()
	flat(PackedVector2Array(outline), TOP - 0.02, FLAT)
	var line: Array = [_a, _b, _c, _d]
	var eave := _fuera(line, -0.4)
	var top := _fuera(line, -0.4 - RH)
	var back := _fuera(line, -0.4 - 2.0 * RH)
	var y0 := TOP
	var yr := y0 + PITCH * RH
	ridge_y = yr
	for i in range(line.size() - 1):
		roof([_v(eave[i], y0), _v(eave[i + 1], y0), _v(top[i + 1], yr), _v(top[i], yr)])
		roof([_v(top[i], yr), _v(top[i + 1], yr), _v(back[i + 1], y0), _v(back[i], y0)])
		ridge(_v(top[i], yr), _v(top[i + 1], yr))
