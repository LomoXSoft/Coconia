extends "res://scripts/obra.gd"
## The walled plot of the Calle del Salvador, south side, between the bank's corner of the Calle Real (salvador_10,
## real_banco.gd) and the bar's house (salvador_6): a yard with no house of the map, shut to the street by an old cart
## gate between two pillars and a whitewashed brick wall with «VIVA LOS KINTOS» on it (the user, 2 December 2026:
## «Ponte con el solar tapiado. Incluye el graffiti que pone "Viva los Kintos"»).
##
## From the east (the bank's corner): a pillar of whitewashed brick; the gate of two leaves of grey boards, studded, the
## right leaf with its wicket (left ajar into the yard: the bank's hidden saffron, approved on 30 Nov, grows in it), a no-parking plate on the left one, under a dark beam; a narrower pillar; the wall, its
## whitewash peeled off the red brick near the ground, its paint: «VIVA LOS / KINTOS» in black, «1990» in red, «Pipe» and
## «Rafa» in old grey.
##
## Sources: Street View of March 2013, «3 C. Salvador» square to the plot (the user's two pictures and the same panorama
## turned south): 9.35 m from the bank's corner to the bar's, which is the 9.31 m of the map between the two houses;
## the pillar 0.8 m, the gate 3.5 m wide and 3.77 m high, the narrow pillar 0.64 m, the wall 4.4 m and 4 m high (the
## camera's 2.55 m over the street). Where each word is painted, from the same picture. The blue plate with the number
## is not put up (no house numbers in the game). Mine: the boards, the studs, how the wicket is framed.
##
## Frame: origin at the bank's corner (the east end), +x along the street westwards, +z out of it (north, the street).

const A := Vector2(-108.62, 3.4)           # the bank's corner (salvador_10's ring)...
const B := Vector2(-117.89, 4.29)          # ...and the bar's (salvador_6's own corner)
const DEPTH := 0.3                         # the wall's thickness
const TOP := 4.0                           # the wall's top over this floor
const PTOP := 4.06                         # the pillars'
const P1 := [0.0, 0.8]                     # the wide pillar...
const GATE := [0.8, 4.28]                  # ...the gate...
const P2 := [4.28, 4.92]                   # ...the narrow pillar...
const GATE_H := 3.77                       # (the gate's head over the street under its middle)
const BEAM := 0.16
const MID := 2.57                          # where its two leaves meet
const WICKET := [2.78, 4.04, 2.3]          # the wicket in the right leaf: x0, x1, head
const WICKET_OPEN := 72.0                  # ajar into the yard, so the bank's hidden saffron behind it can be reached
const PLATE := Vector2(1.68, 2.15)         # the no-parking plate on the left leaf (middle)
const PEEL := [Rect2(4.92, -1.5, 1.6, 2.3), Rect2(7.22, 0.3, 0.68, 0.42), Rect2(8.25, -1.5, 0.45, 1.75), Rect2(6.52, -1.5, 0.7, 1.95)]
const PROUD := 0.06                        # how far the pillars stand out of the wall
const C_EAST := Vector2(-110.73, 17.95)    # the yard's back corners: the bank's house's (salvador_10)...
const C_WEST := Vector2(-119.18, 21.32)    # ...and the bar's house's (salvador_6)
const YARD_OUT := 0.03                     # the yard's walls, from this far in off the line of the house beside them...
const YARD_IN := 0.15                      # ...to this far

const BOARD := 0x7a6e5e                    # the gate's boards, grey with age
const BOARD_D := 0x5e5446
const GAP := 0x4a4238                      # the leaves' back (seen between the boards, and from the yard)
const BEAM_K := 0x4a4440
const STUD := 0x3a3632
const INK := 0x161616
const SPRAY_RED := 0xc8302a
const OLD_GREY := 0x8c8a86
const FONT := "res://assets/fuentes/KaushanScript-Regular.ttf"

var fits := false
var out_of := Vector2.ZERO
var ln := 0.0
var words: Array = []                      # the paint on the wall (its texts)
var grounds: Array = []
var gate_foot := 0.0
var wicket_free := Vector2.ZERO            # (on the map) where the open wicket's edge is
var way_in: Array = []                     # (on the map) before the wicket and behind it: the way into the yard
var top_y := TOP
var yard_pts: Array = []                   # the yard's four corners, in this frame
var yard_top := 0.0                        # its walls' top over this floor
var yard_hi := 0.0                         # the highest ground in it, over this floor
var yard_walls := 0
var _font: Font = null

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"encalado":         # whitewashed brick: the brick's own relief and shading, its colour left out
			var pw: String = Tex.pick("brick_pale")
			if pw != "":
				var wm: StandardMaterial3D = Tex.mat(pw, Color(0.93, 0.92, 0.89))
				wm.albedo_texture = null
				if wm.ao_enabled:
					wm.ao_light_affect = 0.7
				m = _glow(wm, 0.12)
			else:
				m = _glow(W._tmat(0xe6e2d8, "brick", 1.15), 0.12)
		"musgo":            # the yard's floor, mossy green
			var mm: StandardMaterial3D = W._tmat(MOSS, "grass", 1.4)
			mm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = mm
		"hoja":             # the old tree's leaves, grey-green
			m = W._tmat(0x8a9a66, "leaf", 1.6)
		"ladrillo":         # the red brick where the lime has come off
			var pk: String = Tex.pick("brick_orange")
			if pk != "":
				m = Tex.mat(pk, Color(0.86, 0.56, 0.46))
			else:
				var tm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				tm.albedo_color = Color(0.72, 0.38, 0.28)
				m = tm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	var d := (B - A)
	ln = d.length()
	var u := d / ln
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(A.x, 0.0, A.y))
	var lows := 99.0
	var highs := -99.0
	for k in range(9):
		var h := MapData.height(spot(ln * k / 8.0, 0.45))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02
	transform.origin.y = level
	W.add_child(self)
	var found := 0
	for hd in MapData.houses:
		var id := String(hd["id"])
		if id == "salvador_6" and Vector2(hd["o"][0], hd["o"][1]).distance_to(B) < 0.05:
			found += 1
		elif id == "salvador_10":
			var raw: Array = hd["pieces"][0]["ring"]
			for i in range(0, raw.size(), 2):
				if Vector2(float(raw[i]), float(raw[i + 1])).distance_to(A) < 0.05:
					found += 1
	fits = found == 2
	for x: float in [0.4, (GATE[0] + GATE[1]) / 2.0, ln - 0.4]:
		grounds.append(ground(x, 0.4))
	if ResourceLoader.exists(FONT):
		_font = load(FONT) as Font
	home()
	_pilares()
	_porton()
	_tapia()
	_corral()
	_huerto()
	_pintadas()
	_commit()
	var wx0: float = WICKET[0]
	var wx1: float = WICKET[1]
	_prism([Vector2(-0.02, PROUD), Vector2(wx0, PROUD), Vector2(wx0, -DEPTH - 0.02), Vector2(-0.02, -DEPTH - 0.02)], -2.0, PTOP)
	_prism([Vector2(wx1, PROUD), Vector2(ln, PROUD), Vector2(ln, -DEPTH - 0.02), Vector2(wx1, -DEPTH - 0.02)], -2.0, PTOP)
	_prism([Vector2(wx0, PROUD), Vector2(wx1, PROUD), Vector2(wx1, -DEPTH - 0.02), Vector2(wx0, -DEPTH - 0.02)], gate_foot + float(WICKET[2]), PTOP)

func _gx(x: float) -> float:
	return ground(x, 0.4)

# ---------------- the two pillars ----------------
func _pilares() -> void:
	for p in [P1, P2]:
		var x0: float = p[0]
		var x1: float = p[1]
		box(x0, -1.5, -DEPTH - 0.02, x1 - x0, PTOP + 1.5, DEPTH + 0.02 + PROUD, "encalado")
		# the lime gone off the foot of each one, down to the brick
		var g := minf(_gx(x0), _gx(x1))
		box(x0 + 0.04, -1.5, PROUD - 0.01, x1 - x0 - 0.08, g + 1.5 + 0.38, 0.02, "ladrillo")

# ---------------- the gate ----------------
func _porton() -> void:
	var gm := _gx((GATE[0] + GATE[1]) / 2.0)
	var head := gm + GATE_H
	var foot := minf(_gx(GATE[0]), _gx(GATE[1])) - 0.05
	gate_foot = gm
	var x0: float = GATE[0]
	var x1: float = GATE[1]
	# the dark beam over it and the wall up to the top, both into the pillars a little
	box(x0 - 0.02, head, -DEPTH + 0.02, x1 - x0 + 0.04, BEAM, DEPTH - 0.02, BEAM_K)
	box(x0 - 0.02, head + BEAM, -DEPTH, x1 - x0 + 0.04, TOP - head - BEAM, DEPTH, "encalado")
	# the leaves: a dark back, upright boards with their gaps; the right leaf's boards cut over its wicket, which
	# stands ajar into the yard (round it, at the foot of the bank's west side, is the bank's hidden saffron)
	var wx0: float = WICKET[0]
	var wx1: float = WICKET[1]
	var wh: float = gm + float(WICKET[2])
	box(x0, foot, -0.16, wx0 - x0, head - foot, 0.03, GAP)
	box(wx0, wh, -0.16, wx1 - wx0, head - wh, 0.03, GAP)
	box(wx1, foot, -0.16, x1 - wx1, head - foot, 0.03, GAP)
	var runs: Array = [[x0, MID, 4, foot], [MID, wx0, 1, foot], [wx0, wx1, 6, wh], [wx1, x1, 1, foot]]
	var nb := 0
	for r in runs:
		var a: float = r[0]
		var b: float = r[1]
		var n: int = r[2]
		var y0: float = r[3]
		if n == 4:
			n = int(round((b - a) / 0.2))
		var w := (b - a) / n
		for i in range(n):
			box(a + i * w + 0.007, y0, -0.132, w - 0.014, head - y0 - 0.005, 0.047, BOARD if (nb * 7) % 3 != 0 else BOARD_D)
			nb += 1
	# the rail across the left leaf, the stile where the two meet
	box(x0 + 0.03, gm + 1.5, -0.09, MID - x0 - 0.06, 0.16, 0.03, BOARD_D)
	box(x0 + 0.03, gm + 0.32, -0.09, MID - x0 - 0.06, 0.14, 0.03, BOARD_D)
	box(MID - 0.03, foot, -0.092, 0.06, head - foot - 0.01, 0.035, BOARD_D)
	# the wicket's frame of boards round it
	for q in [[wx0 - 0.08, foot, 0.08, wh - foot], [wx1, foot, 0.08, wh - foot], [wx0 - 0.08, wh, wx1 - wx0 + 0.16, 0.1]]:
		box(q[0], q[1], -0.09, q[2], q[3], 0.03, BOARD_D)
	# the studs, in rows over both leaves
	studs(x0 + 0.08, MID - 0.08, gm + 0.15, head - 0.15, -0.088, 6, 12, STUD)
	studs(MID + 0.08, wx0 - 0.12, wh + 0.15, head - 0.15, -0.088, 1, 6, STUD)
	studs(MID + 0.08, x1 - 0.08, wh + 0.2, head - 0.15, -0.088, 5, 5, STUD)
	# the wicket itself, hinged on its west side and swung WICKET_OPEN degrees into the yard
	var ww := wx1 - wx0 - 0.01
	_xf = Transform3D(Basis(Vector3.UP, deg_to_rad(-WICKET_OPEN)), Vector3(wx1, 0.0, -0.108))
	for i in range(6):
		box(-ww + i * ww / 6.0 + 0.007, foot + 0.04, -0.0235, ww / 6.0 - 0.014, wh - foot - 0.05, 0.047, BOARD if i % 3 != 1 else BOARD_D)
	box(-ww + 0.03, gm + 0.3, 0.021, ww - 0.06, 0.14, 0.03, BOARD_D)
	box(-ww + 0.03, gm + 1.7, 0.021, ww - 0.06, 0.14, 0.03, BOARD_D)
	studs(-ww + 0.05, -0.05, gm + 0.15, wh - 0.1, 0.0215, 4, 7, STUD)
	box(-ww + 0.04, gm + 0.95, 0.02, 0.05, 0.12, 0.04, STUD)          # its latch
	home()
	var hinge := Vector2(wx1, -0.108)
	var free := hinge + Vector2(-cos(deg_to_rad(WICKET_OPEN)), -sin(deg_to_rad(WICKET_OPEN))) * ww
	var side := Vector2(sin(deg_to_rad(WICKET_OPEN)), -cos(deg_to_rad(WICKET_OPEN))) * 0.03
	_prism([hinge - side, hinge + side, free + side, free - side], foot, wh)
	wicket_free = spot(free.x, free.y)
	way_in = [spot((wx0 + free.x) / 2.0, 1.2), spot((wx0 + free.x) / 2.0, -1.5)]
	# the no-parking plate: yellow card, the blue disc with its red ring and bar, the words under it
	var px := PLATE.x
	var py := gm + PLATE.y
	box(px - 0.1, py - 0.17, -0.087, 0.2, 0.34, 0.012, 0xe8d06a)
	box(px - 0.075, py - 0.01, -0.077, 0.15, 0.15, 0.014, 0xc8302a)
	box(px - 0.058, py + 0.007, -0.066, 0.116, 0.116, 0.012, 0x2a5aa8)
	bar(Vector3(px - 0.05, py + 0.12, -0.052), Vector3(px + 0.05, py + 0.015, -0.052), 0.016, 0.004, 0xc8302a)
	for k in range(3):
		box(px - 0.07, py - 0.06 - k * 0.035, -0.077, 0.14 - k * 0.03, 0.012, 0.012, 0x2a2a2a)

# ---------------- the wall ----------------
func _tapia() -> void:
	var x0: float = P2[1]
	masonry(x0, ln, -1.5, TOP, [], PEEL, "encalado", "ladrillo")
	quad(Vector3(ln, TOP, -DEPTH), Vector3(x0, TOP, -DEPTH), Vector3(x0, -1.5, -DEPTH), Vector3(ln, -1.5, -DEPTH), "encalado", Vector3(0, 0, -1))
	quad(Vector3(x0, TOP, 0.0), Vector3(ln, TOP, 0.0), Vector3(ln, TOP, -DEPTH), Vector3(x0, TOP, -DEPTH), "ladrillo", Vector3(0, 1, 0))
	pieces += 1
	# a few loose bricks along the top
	for b in [[5.6, 0.24], [7.45, 0.22], [8.9, 0.26]]:
		box(float(b[0]), TOP - 0.07, -DEPTH + 0.02, float(b[1]), 0.08, DEPTH - 0.04, "ladrillo")

# ---------------- the yard's other three walls ----------------
## The user, 2 December 2026: «yo pondría cuatro paredes alrededor como la fachada para que el jugador no se salga del
## mapa "jugable"». The yard is shut all round with the same whitewashed wall: down the bank's west side (salvador_10)
## to its back corner, across to the bar's house's back corner (salvador_6) and up its east side to the street. Each
## wall stands just inside the yard (YARD_IN to YARD_OUT off the line of the house beside it), a pillar at each back
## corner; as high as the front, a hair under its top.
func _corral() -> void:
	var inv := transform.affine_inverse()
	var pts: Array = []
	for p: Vector2 in [A, C_EAST, C_WEST, B]:
		var q: Vector3 = inv * Vector3(p.x, level, p.y)
		pts.append(Vector2(q.x, q.z))
	yard_pts = pts
	var hi := -99.0
	for i in range(4):
		var q: Vector2 = pts[i]
		hi = maxf(hi, ground(q.x, q.y))
	for i in range(13):
		var c: Vector2 = ((pts[0] + pts[1] + pts[2] + pts[3]) / 4.0).lerp(pts[i % 4], float(i) / 13.0)
		hi = maxf(hi, ground(c.x, c.y))
	yard_top = clampf(hi + 3.0, TOP - 0.04, TOP - 0.01)     # (3 m over the yard's highest ground; under the front's top, so as not to
	                                                        # show over it where they meet)
	yard_hi = hi
	var mid: Vector2 = (pts[0] + pts[1] + pts[2] + pts[3]) / 4.0
	for i in range(3):                                   # A -> C_EAST, C_EAST -> C_WEST, C_WEST -> B
		var p: Vector2 = pts[i]
		var q: Vector2 = pts[i + 1]
		var d := (q - p).normalized()
		var n := Vector2(-d.y, d.x)
		if n.dot(mid - p) < 0.0:
			n = -n
		var a0 := 0.0
		var a1 := p.distance_to(q)
		if i == 0:                                       # (from the front wall's back, into it a little)
			a0 = (p.y + DEPTH - 0.02) / maxf(0.2, -d.y)
		if i == 2:
			a1 -= (q.y + DEPTH - 0.02) / maxf(0.2, d.y)
		_xf = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(n.x, 0, n.y)), Vector3(p.x, 0.0, p.y))
		box(a0, -1.5, YARD_OUT, a1 - a0, yard_top + 1.5, YARD_IN - YARD_OUT, "encalado")
		home()
		var f0 := p + d * a0 + n * YARD_OUT
		var f1 := p + d * a1 + n * YARD_OUT
		_prism([f0, f1, f1 + n * (YARD_IN - YARD_OUT), f0 + n * (YARD_IN - YARD_OUT)], -2.0, yard_top)
		yard_walls += 1
	for i in [1, 2]:                                     # the two back corners
		var c: Vector2 = pts[i]
		var toward := (mid - c).normalized()
		var at := c + toward * 0.12
		_xf = Transform3D(Basis(Vector3.UP, 0.0), Vector3(at.x, 0.0, at.y))
		box(-0.2, -1.5, -0.2, 0.4, yard_top + 1.56, 0.4, "encalado")
		home()

# ---------------- the yard inside: moss, weeds, an old tree ----------------
## The user, 2 December 2026: «Falta algo de mala hierba, suelo tirando a verde musgo y algún árbol viejo». The yard's
## floor, a sheet of mossy green a few centimetres over the earth (MOSS_UP), from wall to wall; tufts of weeds about it,
## more of them along the feet of the walls, a few tall dry thistles; an old olive-like tree, crooked and split into
## three limbs, towards the back. The bank's hidden saffron (real_esquina.gd) stands in its pot in the middle, clear of
## all of it.
const MOSS_UP := 0.05
const MOSS_STEP := 0.6
const TREE_AT := Vector2(-115.4, 14.6)       # (on the map) the old tree's foot
const WEEDS := 46
const SEED := 20261202
const MOSS := 0x66703c
const WEED_COLS := [0x56692c, 0x6f8034, 0x4a5a26, 0x8c8a4a, 0xa49a5c]
const BARK := 0x5a4c40
const BARK_D := 0x473b31

var moss_tris := 0
var weeds := 0
var tree_foot := Vector2.ZERO               # (on the map)
var tree_top := 0.0

func _huerto() -> void:
	var inv := transform.affine_inverse()
	var poly := PackedVector2Array()
	for q: Vector2 in yard_pts:
		poly.append(q)
	var inner: Array = Geometry2D.offset_polygon(poly, -(YARD_IN + 0.02))
	if inner.is_empty():
		return
	var ring: PackedVector2Array = inner[0]
	# the moss: a Delaunay sheet over the ring's edges, cut every MOSS_STEP, and a grid inside it
	var pts := PackedVector2Array()
	for i in range(ring.size()):
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % ring.size()]
		var n := maxi(1, int(ceil(a.distance_to(b) / MOSS_STEP)))
		for k in range(n):
			pts.append(a.lerp(b, float(k) / n))
	var lo := Vector2(1e9, 1e9)
	var hi := Vector2(-1e9, -1e9)
	for q in ring:
		lo = lo.min(q)
		hi = hi.max(q)
	var y := lo.y + MOSS_STEP * 0.5
	while y < hi.y:
		var x := lo.x + MOSS_STEP * 0.5
		while x < hi.x:
			var c := Vector2(x, y)
			if Geometry2D.is_point_in_polygon(c, ring) and _off_ring(c, ring) > MOSS_STEP * 0.4:
				pts.append(c)
			x += MOSS_STEP
		y += MOSS_STEP
	var idx := Geometry2D.triangulate_delaunay(pts)
	for t in range(0, idx.size(), 3):
		var p0: Vector2 = pts[idx[t]]
		var p1: Vector2 = pts[idx[t + 1]]
		var p2: Vector2 = pts[idx[t + 2]]
		if not Geometry2D.is_point_in_polygon((p0 + p1 + p2) / 3.0, ring):
			continue
		var v0 := Vector3(p0.x, ground(p0.x, p0.y) + MOSS_UP, p0.y)
		var v1 := Vector3(p1.x, ground(p1.x, p1.y) + MOSS_UP, p1.y)
		var v2 := Vector3(p2.x, ground(p2.x, p2.y) + MOSS_UP, p2.y)
		if (v1 - v0).cross(v2 - v0).y < 0.0:
			var sw := v1
			v1 = v2
			v2 = sw
		tri(v0, v1, v2, "musgo", Vector3.UP)
		moss_tris += 1
	pieces += 1
	# the old tree
	var tq: Vector3 = inv * Vector3(TREE_AT.x, level, TREE_AT.y)
	tree_foot = TREE_AT
	_arbol(Vector2(tq.x, tq.z))
	# the weeds, more of them by the walls; none on the saffron's pot nor round the tree's foot
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var keep: Array = [Vector2(tq.x, tq.z)]
	var re = W.get("real_esquina")
	if re != null and re.get("saffron_spot") != null:
		var sq: Vector3 = inv * Vector3(re.saffron_spot.x, level, re.saffron_spot.y)
		keep.append(Vector2(sq.x, sq.z))
	var tries := 0
	while weeds < WEEDS and tries < WEEDS * 40:
		tries += 1
		var c := Vector2(rng.randf_range(lo.x, hi.x), rng.randf_range(lo.y, hi.y))
		if not Geometry2D.is_point_in_polygon(c, ring) or c.y > -DEPTH - 0.2:
			continue
		var edge := _off_ring(c, ring)
		if edge > 1.2 and rng.randf() < 0.55:            # (most by the walls)
			continue
		if keep.any(func(k): return (k as Vector2).distance_to(c) < 0.9):
			continue
		_mata(c, rng)
		weeds += 1

## how far a point is from the nearest side of a ring
func _off_ring(c: Vector2, ring: PackedVector2Array) -> float:
	var best := 1e9
	for i in range(ring.size()):
		var p := Geometry2D.get_closest_point_to_segment(c, ring[i], ring[(i + 1) % ring.size()])
		best = minf(best, p.distance_to(c))
	return best

## a tuft of weeds: blades leaning out from a foot, now and then a dry thistle standing up out of it
func _mata(c: Vector2, rng: RandomNumberGenerator) -> void:
	var g := ground(c.x, c.y) + MOSS_UP - 0.02
	var col: int = WEED_COLS[rng.randi() % WEED_COLS.size()]
	var tall := rng.randf_range(0.25, 0.6)
	var n := rng.randi_range(5, 8)
	for k in range(n):
		var a := TAU * k / n + rng.randf_range(-0.3, 0.3)
		var lean := rng.randf_range(0.08, 0.28)
		var h := tall * rng.randf_range(0.7, 1.15)
		bar(Vector3(c.x, g, c.y), Vector3(c.x + cos(a) * lean, g + h, c.y + sin(a) * lean), 0.035, 0.012, col, a)
	ball(Vector3(c.x, g + 0.04, c.y), 0.14, col, 0.45, 7, 3)
	if rng.randf() < 0.22:
		var hh := rng.randf_range(0.8, 1.2)
		var tip := Vector3(c.x + rng.randf_range(-0.08, 0.08), g + hh, c.y + rng.randf_range(-0.08, 0.08))
		bar(Vector3(c.x, g, c.y), tip, 0.025, 0.025, 0xa89a62)
		ball(tip, 0.06, 0x9a8a58, 1.0, 7, 4)

## the old tree: a short crooked trunk of three pieces, three limbs out of it, a crown of grey-green clumps
func _arbol(f: Vector2) -> void:
	var g := ground(f.x, f.y)
	var segs: Array = [[Vector2(0, 0), 0.0, 0.3, 0.26], [Vector2(0.08, 0.05), 0.7, 0.26, 0.22], [Vector2(-0.04, 0.12), 1.35, 0.22, 0.2]]
	for s in segs:
		var o: Vector2 = s[0]
		drum(Vector3(f.x + o.x, g + float(s[1]) - 0.3 * float(s[1] == 0.0), f.y + o.y), float(s[2]), float(s[3]), 0.75 + 0.3 * float(s[1] == 0.0), BARK if s != segs[1] else BARK_D, 9)
	var fork := Vector3(f.x - 0.04, g + 1.95, f.y + 0.12)
	var limbs: Array = [Vector3(1.3, 1.6, 0.4), Vector3(-1.0, 1.9, 0.7), Vector3(0.2, 1.8, -1.2)]
	var tops: Array = []
	for l: Vector3 in limbs:
		var mid := fork + l * 0.5 + Vector3(0.15, 0.0, -0.1)
		var tip := fork + l
		bar(fork, mid, 0.16, 0.16, BARK)
		bar(mid, tip, 0.11, 0.11, BARK_D)
		tops.append(tip)
	var clumps: Array = [[tops[0], 1.25], [tops[1], 1.35], [tops[2], 1.2], [fork + Vector3(0.1, 2.3, 0.0), 1.45],
		[(tops[0] + tops[2]) / 2.0 + Vector3(0, 0.5, 0), 1.1], [(tops[1] + tops[2]) / 2.0 + Vector3(0, 0.45, 0), 1.05]]
	for c in clumps:
		var at: Vector3 = c[0]
		ball(at + Vector3(0, 0.25, 0), float(c[1]), "hoja", 0.72, 12, 7)
		tree_top = maxf(tree_top, at.y + 0.25 + float(c[1]) * 0.72)
	var oct: Array = []
	for k in range(8):
		oct.append(f + Vector2(cos(TAU * k / 8.0), sin(TAU * k / 8.0)) * 0.3)
	_prism(oct, -1.0, 2.2)

# ---------------- the paint ----------------
## a word of paint on the wall's face: `at` its middle, `h` how high its capitals are, `wide` its width (squeezed or
## stretched to fit what the picture shows), tilted `tilt` degrees
func _word(s: String, at: Vector2, h: float, wide: float, hex: int, tilt := 0.0) -> void:
	var l := Label3D.new()
	l.text = s
	l.font_size = 96
	if _font != null:
		l.font = _font
	l.pixel_size = 0.01
	l.modulate = Parts.col(hex)
	l.outline_size = 0
	l.double_sided = false
	l.shaded = true
	l.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var em := 96.0 * 0.01                   # the label's own em
	var sy := h / (em * 0.68)               # (capitals are about two thirds of the em)
	var natural := _width(s, 96) * 0.01
	var sx := wide / natural if natural > 0.01 else sy
	var g := _gx(at.x)
	l.transform = Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(tilt)) * Basis.from_scale(Vector3(sx, sy, 1.0)), Vector3(at.x, g + at.y, 0.012))
	add_child(l)
	words.append(s)

func _width(s: String, px: int) -> float:
	if _font == null:
		return s.length() * px * 0.6
	return _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x

func _pintadas() -> void:
	_word("Pipe", Vector2(5.08, 1.76), 0.17, 0.3, OLD_GREY, 4.0)
	_word("Rafa", Vector2(5.1, 1.26), 0.19, 0.34, OLD_GREY, 2.0)
	_word("VIVA LOS", Vector2(6.45, 2.02), 0.42, 2.5, INK, 3.0)
	_word("KINTOS", Vector2(6.0, 1.36), 0.6, 1.62, INK, -2.0)
	_word("1990", Vector2(7.75, 1.56), 0.24, 0.8, SPRAY_RED, 2.0)
