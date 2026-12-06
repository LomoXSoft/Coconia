extends "res://scripts/obra.gd"
## The old stone building of the Calle de los Arcos (1900; Catastro 4487133, the map's houses arcos_133a and
## arcos_133b), on the corner of the Arcos with the square at the west end of the Paseo del Cristo, built by hand
## (the user, 3 Dec 2026, through Texturas: «mandamos el edificio viejo de piedra de 1900 que hay al norte de
## arcos_53 a Pretil para que lo haga él»; then to Pretil: «Edificio de piedra y ahora volvemos»).
##
## What it is (Street View 2024 and 2026 from the Arcos, November 2024 from the Paseo; the satellite):
## - one tall storey of rubble -- grey and brown stones in pale lime -- with thin courses of brick every 0.7 m, brick
##   round every opening, brick quoins, a foot of bigger stones; restored by 2026 (in 2024 the south face was still
##   rendered white);
## - on the Arcos two bodies: the north one (arcos_133a) a little lower, with a slatted wooden door under a brick arch
##   and a plainer cornice; the south one (arcos_133b) with four tall arched windows behind iron grilles with a fan
##   of scrolls, a narrow one by the corner, and a deep cornice of corbelled brick (modillions, a dentil course);
##   an old frame of rusty pipe over the second and third windows, rising above the roof;
## - round the corner, on the square, the same cornice: a wide barred window, an arched door under a blind arch,
##   an arched window, a square window under a big relieving arch;
## - tiled roofs over the two street ranges, hipped at their ends; the middle of the plot under grey corrugated
##   sheets (the satellite).
##
## - the grey part (arcos_53, Catastro 4487101; the user, 3 Dec 2026: «falta la parte gris, que aunque tienen distintos
##   números forma parte del mismo edificio»): the north body's front runs on to the corner of the Calle Dr. Fleming
##   under the same plain cornice (Street View: no step), its windows behind grilles with brown shutters and its
##   curtained doors under low blind arches of brick on proud pilasters; its side on Fleming in cream render over a
##   maroon foot; one storey all over (Catastro) with a two-storey block behind arcos_133a (Catastro part 1);
## - the old pipe frame holds the fair banner now (the user: «podríamos usar este soporte para poner otro de los
##   carteles que podemos modificar ... manteniendo la forma»): pancarta.gd's cloth and words.
##
## Mine: the grey part's range on Fleming as deep as the front ones, its middle under the same sheets, the block
## behind (render, a flat roof of sheets, three windows up); the sizes by eye (against the doors, the windows and the brick courses), the depth of the street ranges,
## the middle roof as one low sheet, the inside (none: dark glass and grey blinds). Left out: the house number, the
## cables, the grey pole by the corner. The square before the south face is paseo.gd's: nothing is laid there.
## On the Arcos a pavement out to the asphalt as the game draws it (the street keeps its width: MapData.fitted_hw).
##
## Frame: origin at the front's north end (the ring's corner by arcos_53), the map's axes (x east, z south);
## `level` the middle of the ground under the plot. Heights of the two bodies: their bake's base + h.

const HOUSE := "arcos_133b"              # (world.gd looks for this one; the others are read here)
const HOUSE_N := "arcos_133a"
const HOUSE_53 := "arcos_53"             # the grey part: the same building under another number (the user, 3 Dec 2026)
const Pancarta = preload("res://scripts/pancarta.gd")      # the fair banners' one text (data/pancarta.json)
const REVOCO_ROJO := 0x5a2a22             # the maroon foot of the render on the Calle Dr. Fleming
const WING := 6.5                         # how deep the street ranges are
const PITCH := 0.42                       # their roofs' rise per metre
const OVER := 0.52                        # the eaves beyond the wall
const JOIN := 7.47                        # where the north body ends along the front
const KB := 1.5                           # the deep cornice's size (obra.gd cornice k)
const KA := 1.0                           # the north body's
const FRIEZE_B := 0.95                    # the brick frieze under the deep cornice
const FRIEZE_A := 0.45
const ROW := 0.62                         # the rubble between the brick courses
const COURSE := 0.1
const JB := 0.22                          # the brick jambs of an opening

const WOOD := 0x5a3c26
const WOOD_D := 0x46301e
const GLASS := 0x232c34
const BLIND := 0x8e8f8a
const BLIND_D := 0x6e706c
const IRON_D := 0x1d1d20
const RUST := 0x8a4a2a
const SHUTTER := 0x5e3a24                 # the grey part's windows: brown shutters down

var openings := 0
var fits := false
var paved := 0.0                          # metres of front with its pavement laid
var kerbs: Array = []                     # the kerb's outer edge on the map, at each step (for the self-test)
var faces := {}                           # each street face's middle and its way out (for the self-test)
var outline := PackedVector2Array()
var P := {}
var EAVE_A := 5.0                         # the cornices' tops over `level`
var EAVE_B := 5.25
var Y0A := 5.2                            # the roofs' height over the front wall's line
var Y0B := 5.45
var YC := 5.5                             # the middle roof
var H1 := 7.0                             # the two-storey block behind (Catastro), its walls' top
var S := 18.6                             # where arcos_133a begins along the front (from its north corner)
var dF := Vector2.DOWN                    # the front's way (north to south) and its way out
var oF := Vector2.LEFT
var banner_lines := 0                     # the banner on the pipe frame (the self-test)
var _fa := Vector2.ZERO
var _fd := Vector2.RIGHT
var _fo := Vector2.DOWN

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"piedra":           # the rubble: grey and brown stones in pale lime
			m = _glow(Tex.mat("stone_wall", Color(1.16, 1.06, 0.96)), 0.06)
		"zocalo":           # the foot of bigger stones
			m = Tex.mat("stone_wall", Color(0.86, 0.82, 0.77))
		"ladrillo":         # the faded red brick
			m = Tex.mat("medieval_red_brick", Color(1.08, 0.9, 0.8))
		"uralita":          # the middle roof's corrugated sheets (casas.gd's own)
			var um := StandardMaterial3D.new()
			um.albedo_texture = preload("res://scripts/casas.gd")._uralita_tex()
			um.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			um.roughness = 1.0
			um.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = um
		"baldosa":          # the pavement, of pale tiles as casas.gd lays them
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		"revoco":           # the cream render on the Calle Dr. Fleming and on the block behind
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.92, 0.76)), 0.1)
		"pancarta":         # the fair's banner: its cloth is every banner's (pancarta.gd, data/pancarta.json)
			m = Pancarta.tela()
		"lona":             # the banner on the pipes: a canvas of the banners' colour, its weave, a little see-through
			var lm := StandardMaterial3D.new()
			var c: Color = Pancarta.tela().albedo_color
			# (0.97, not the 0.90-0.95 the user asked for, 3 Dec 2026: the light is mixed in linear space, so against the
			# bright sky even 0.97 shows through clearly at the top, where it stands above the roof; over the wall it barely does)
			lm.albedo_color = Color(c.r, c.g, c.b, 0.97)
			lm.albedo_texture = _lona_tex()
			lm.uv1_triplanar = true
			lm.uv1_world_triplanar = true
			lm.uv1_scale = Vector3(9.0, 9.0, 9.0)
			lm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS   # (plain alpha casts no shadow: the banner would float)
			lm.cull_mode = BaseMaterial3D.CULL_DISABLED
			lm.roughness = 0.95
			m = lm
		"lona_dobladillo":  # its hems, the cloth doubled: a shade darker, not see-through
			var hm: StandardMaterial3D = _material("lona").duplicate()
			hm.albedo_color = Color(hm.albedo_color.r * 0.82, hm.albedo_color.g * 0.82, hm.albedo_color.b * 0.82, 1.0)
			hm.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			m = hm
		_:
			return super(key)
	_mats[key] = m
	return m

## where two lines cross (each a point and a way)
func _cross(p: Vector2, d: Vector2, q: Vector2, e: Vector2) -> Vector2:
	var den := d.x * e.y - d.y * e.x
	if absf(den) < 0.00001:
		return p
	var t := ((q.x - p.x) * e.y - (q.y - p.y) * e.x) / den
	return p + d * t

## a face from a to b seen from outside (a its left end): its frame
func _cara(a: Vector2, b: Vector2) -> float:
	_fa = a
	_fd = (b - a).normalized()
	_fo = Vector2(-_fd.y, _fd.x)
	return face(a, b)

## the ground under a spot of the face being built, `out` metres out of it
func _g(x: float, out := 0.4) -> float:
	var p := _fa + _fd * x + _fo * out
	return ground(p.x, p.y)

func _v3(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

func build(world, _hd: Dictionary) -> void:
	W = world
	var rings := {HOUSE: [], HOUSE_N: [], HOUSE_53: []}
	var heights := {}
	for h in MapData.houses:
		var id := String(h["id"])
		if rings.has(id):
			var raw: Array = h["pieces"][0]["ring"]
			for i in range(0, raw.size(), 2):
				rings[id].append(Vector2(float(raw[i]), float(raw[i + 1])))
			heights[id] = float(h["base"]) + float(h.get("h", 5.0))
	var all: Array = rings[HOUSE] + rings[HOUSE_N] + rings[HOUSE_53]
	var want := {"A": Vector2(127.85, 401.08), "M": Vector2(128.32, 408.54), "C": Vector2(129.56, 427.89),
		"D": Vector2(145.82, 434.06), "E": Vector2(151.31, 416.77), "F": Vector2(142.23, 406.25), "G": Vector2(142.55, 413.63),
		# the grey part (arcos_53): its corner on the Calle Dr. Fleming, its east side, the tail behind arcos_133a
		"N": Vector2(126.65, 382.47), "N1": Vector2(137.29, 382.36), "Y1": Vector2(138.14, 395.56), "Y2": Vector2(140.97, 395.98),
		"Y3": Vector2(141.26, 400.24), "Y4": Vector2(151.1, 402.3), "Y5": Vector2(149.79, 408.98)}
	fits = heights.size() == 3 and (rings[HOUSE] as Array).size() == 4 and (rings[HOUSE_N] as Array).size() == 4 and (rings[HOUSE_53] as Array).size() == 8
	var wp := {}
	for k in want:
		var best: Vector2 = want[k]
		var bd := 99.0
		for p: Vector2 in all:
			if p.distance_to(want[k]) < bd:
				bd = p.distance_to(want[k])
				best = p
		if bd > 1.0:
			fits = false
		wp[k] = best
	var o: Vector2 = wp["A"]
	transform = Transform3D(Basis.IDENTITY, Vector3(o.x, 0.0, o.y))
	for k in wp:
		P[k] = (wp[k] as Vector2) - o
	# the Catastro's inner corners of the grey part (not in the map's ring): the two-storey block's west side
	P["K1"] = Vector2(138.41, 399.64) - o
	P["K2"] = Vector2(138.76, 405.01) - o
	P["Y4b"] = Vector2(149.99, 408.0) - o
	# one front from the Fleming corner to the square (the two plots' lines differ by under a tenth of a degree)
	dF = ((P["C"] as Vector2) - P["N"]).normalized()
	oF = Vector2(-dF.y, dF.x)
	S = ((P["A"] as Vector2) - P["N"]).dot(dF)
	P["A"] = (P["N"] as Vector2) + dF * S
	var lows := 99.0
	var highs := -99.0
	for k in ["A", "M", "C", "D", "E", "F", "G"]:
		var h := MapData.height(wp[k])
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0
	transform.origin.y = level
	W.add_child(self)
	EAVE_A = float(heights.get(HOUSE_N, level + 5.0)) - level
	EAVE_B = float(heights.get(HOUSE, level + 5.25)) - level
	Y0A = EAVE_A + 0.27 * KB * PITCH + 0.02
	Y0B = EAVE_B + 0.27 * KB * PITCH + 0.02
	YC = maxf(Y0A, Y0B) + 0.03
	H1 = YC + 1.4
	_fachada_arcos()
	_fachada_plaza()
	_fachada_fleming()
	_tapias()
	_tapias_53()
	_bloque()
	_tejados()
	_tubos()
	_acera(P["N"], P["C"])
	_acera(P["N1"], P["N"])
	_commit()
	var poly := PackedVector2Array([P["A"], P["C"], P["D"], P["E"], P["G"], P["F"]])
	var poly53 := PackedVector2Array([P["N"], P["A"], P["Y5"], P["Y4"], P["Y3"], P["Y2"], P["Y1"], P["N1"]])
	for pl in [poly, poly53]:
		for part in Geometry2D.decompose_polygon_in_convex(pl):
			var q: Array = []
			for v: Vector2 in part:
				q.append(v)
			_prism(q, -2.0, maxf(Y0A, Y0B))
	for v: Vector2 in poly:
		outline.append(v + o)

# ---------------- the walls ----------------

## a stretch of wall of the face being built, x0..x1 up to `top`: rubble rows between brick courses (level, from the
## stretch's highest ground), brick where `overs` say, open where `holes` say, the brick frieze under `eave`
func _pared(x0: float, x1: float, top: float, eave: float, frieze: float, holes: Array, overs: Array) -> void:
	var gmax := -99.0
	var x := x0
	while x <= x1 + 0.01:
		gmax = maxf(gmax, _g(x))
		x += 1.0
	var start := gmax + 0.5
	var panels: Array = [Rect2(x0, -3.0, x1 - x0, start + 3.0)]
	var y := start + COURSE
	while y + ROW <= eave - frieze - COURSE + 0.001:
		panels.append(Rect2(x0, y, x1 - x0, ROW))
		y += ROW + COURSE
	if eave - frieze - COURSE - y > 0.25:      # (where the ground is higher, a last lower row: no plain brick band)
		panels.append(Rect2(x0, y, x1 - x0, eave - frieze - COURSE - y))
	var hs: Array = []
	for h: Rect2 in holes:
		if h.position.x >= x0 - 0.001 and h.end.x <= x1 + 0.001:
			hs.append(h)
	var ov: Array = []
	for r: Rect2 in overs:
		var a := maxf(r.position.x, x0)
		var b := minf(r.end.x, x1)
		if b > a + 0.001:
			ov.append(Rect2(a, r.position.y, b - a, r.size.y))
	ov.append(Rect2(x0, eave - frieze, x1 - x0, top - eave + frieze + 0.01))
	masonry(x0, x1, -3.0, top, hs, panels, "ladrillo", "piedra", ov)

## the foot of bigger stones along x0..x1 of the face being built, in steps that follow the ground, round `gaps`
func _zocalo(x0: float, x1: float, gaps: Array) -> void:
	var runs: Array = [Vector2(x0, x1)]
	for gp: Vector2 in gaps:
		var nr: Array = []
		for r: Vector2 in runs:
			if gp.y <= r.x or gp.x >= r.y:
				nr.append(r)
				continue
			if gp.x > r.x + 0.05:
				nr.append(Vector2(r.x, gp.x))
			if gp.y < r.y - 0.05:
				nr.append(Vector2(gp.y, r.y))
		runs = nr
	for r: Vector2 in runs:
		var n := maxi(1, int(ceil((r.y - r.x) / 2.0)))
		for i in range(n):
			var a := lerpf(r.x, r.y, float(i) / n)
			var b := lerpf(r.x, r.y, float(i + 1) / n)
			plinth(a, b, _g(a) + 0.5, _g(b) + 0.5, "zocalo", 0.03)

## an arched opening's brick: its jambs (as `overs`), the ring of the arch, a hood over it, the springing's ears
func _arco(cx: float, from: float, spring: float, r: float, overs: Array, jamb := JB, hood := true) -> void:
	overs.append(Rect2(cx - r - jamb, from, jamb, spring - from))
	overs.append(Rect2(cx + r, from, jamb, spring - from))
	spandrels(cx, spring, r, 0.0, "ladrillo", 8)
	ring(cx, spring, r, r + jamb + 0.02, 0.025, DEEP + 0.025, "ladrillo", 14)
	if hood:
		ring(cx, spring, r + jamb + 0.02, r + jamb + 0.1, 0.05, 0.05, "ladrillo", 14)
		for s in [-1.0, 1.0]:
			var ex: float = cx + s * (r + jamb * 0.5) - (jamb + 0.16) * 0.5
			box(ex, spring - 0.09, 0.0, jamb + 0.16, 0.09, 0.07, "ladrillo")

## a tall arched window: grey blinds behind dark glass, its wooden frame, the grille with its fan, a brick sill
func _ventana_arco(cx: float, sill: float, spring: float, r: float) -> void:
	var z := -DEEP + 0.04
	var pts := PackedVector2Array([Vector2(cx - r, sill), Vector2(cx + r, sill)])
	for i in range(13):
		pts.append(Vector2(cx + r * cos(PI * i / 12.0), spring + r * sin(PI * i / 12.0)))
	slab(pts, z - 0.02, 0.0, GLASS)
	box(cx - r + 0.06, sill + 0.05, z - 0.01, 2.0 * r - 0.12, spring - sill - 0.08, 0.012, BLIND)
	var y := sill + 0.12
	while y < spring - 0.08:
		box(cx - r + 0.06, y, z + 0.002, 2.0 * r - 0.12, 0.014, 0.012, BLIND_D)
		y += 0.09
	for q in [[cx - r, 0.07], [cx + r - 0.07, 0.07], [cx - 0.035, 0.07]]:
		box(q[0], sill, z, q[1], spring - sill, 0.05, WOOD)
	box(cx - r, spring - 0.07, z, 2.0 * r, 0.07, 0.05, WOOD)
	box(cx - r - 0.05, sill - 0.06, 0.0, 2.0 * r + 0.1, 0.06, 0.08, "ladrillo")
	_reja_arco(cx, sill, spring, r)
	openings += 1

## the iron in front of an arched opening: uprights up to the arch, flat bars across, the arch itself, scrolls in
## the fan
func _reja_arco(cx: float, sill: float, spring: float, r: float, out := 0.1) -> void:
	var rr := r + 0.04
	var n := maxi(4, int(round(2.0 * rr / 0.12)))
	for i in range(n + 1):
		var x := cx - rr + 2.0 * rr * i / n
		var top := spring + sqrt(maxf(0.0, rr * rr - (x - cx) * (x - cx)))
		box(x - 0.011, sill - 0.05, out - 0.011, 0.022, top - sill + 0.05, 0.022, IRON_D)
	var m := maxi(2, int(round((spring - sill) / 0.45)))
	for j in range(m + 1):
		var yy := sill - 0.05 + (spring - sill + 0.05) * j / m
		box(cx - rr, yy - 0.006, out - 0.02, 2.0 * rr, 0.012, 0.04, IRON_D)
	for s in [-1.0, 1.0]:
		for yy: float in [sill - 0.05, spring]:
			box(cx + s * rr - 0.011, yy - 0.006, 0.0, 0.022, 0.012, out, IRON_D)
	for k in range(12):
		var a0 := PI * k / 12.0
		var a1 := PI * (k + 1) / 12.0
		bar(Vector3(cx + cos(a0) * rr, spring + sin(a0) * rr, out), Vector3(cx + cos(a1) * rr, spring + sin(a1) * rr, out), 0.024, 0.024, IRON_D)
	if r > 0.5:
		for s in [-1.0, 1.0]:
			_rizo(cx + s * r * 0.45, spring + r * 0.45, out + 0.012, r * 0.18)
		_rizo(cx, spring + r * 0.72, out + 0.012, r * 0.14)

## a scroll of iron: a ring of short bars
func _rizo(cx: float, cy: float, z: float, rr: float) -> void:
	for k in range(8):
		var a0 := TAU * k / 8.0
		var a1 := TAU * (k + 1) / 8.0
		bar(Vector3(cx + cos(a0) * rr, cy + sin(a0) * rr, z), Vector3(cx + cos(a1) * rr, cy + sin(a1) * rr, z), 0.018, 0.018, IRON_D)

## a square window with a grille: glass and blinds, the frame, the iron, a brick sill
func _ventana(r: Rect2) -> void:
	window(r, WOOD, GLASS, 1)
	grille(r, 0.1, IRON_D)
	box(r.position.x - 0.08, r.position.y - 0.07, 0.0, r.size.x + 0.16, 0.07, 0.1, "ladrillo")
	openings += 1

## a wooden door under an arch: boards across (`slats`) or two panelled leaves, a fanlight of glass and iron
func _puerta_arco(cx: float, y0: float, spring: float, r: float, slats: bool) -> void:
	var z := -DEEP + 0.06
	if slats:
		var y := y0
		var k := 0
		while y < spring - 0.09:                 # (up to the head bar, never behind it)
			var h := minf(0.1, spring - 0.08 - y)
			box(cx - r, y, z - (0.01 if k % 2 == 0 else 0.0), 2.0 * r, h - 0.008, 0.04, WOOD if k % 2 == 0 else WOOD_D)
			y += 0.1
			k += 1
	else:
		box(cx - r, y0, z, 2.0 * r, spring - 0.08 - y0, 0.04, WOOD)
		box(cx - 0.015, y0, z + 0.04, 0.03, spring - y0, 0.015, WOOD_D)
		for sx in [0.08, r + 0.05]:
			for row in [[0.25, 1.0], [1.2, spring - y0 - 0.15]]:
				box(cx - r + sx, y0 + float(row[0]), z + 0.04, r - 0.13, float(row[1]) - float(row[0]), 0.015, WOOD_D)
	box(cx - r, spring - 0.08, z, 2.0 * r, 0.08, 0.06, WOOD_D)
	var pts := PackedVector2Array()
	for i in range(13):
		pts.append(Vector2(cx + r * cos(PI * i / 12.0), spring + r * sin(PI * i / 12.0)))
	slab(pts, z - 0.01, 0.0, GLASS)
	for k in range(1, 6):
		var a := PI * k / 6.0
		bar(Vector3(cx, spring, z + 0.03), Vector3(cx + cos(a) * r, spring + sin(a) * r, z + 0.03), 0.02, 0.02, IRON_D)
	box(cx - r - 0.06, y0 - 0.1, 0.0, 2.0 * r + 0.12, 0.12, 0.18, "zocalo")    # its step
	openings += 1

## the corbelled cornice of the south body: obra.gd's, bigger, with modillions under it and a dentil course lower
func _cornisa(x0: float, x1: float, eave: float, deep: bool) -> void:
	if not deep:
		cornice(x0, x1, eave, true, "ladrillo", KA)
		box(x0, eave - 0.42 * KA - 0.14, 0.0, x1 - x0, 0.07, 0.03, "ladrillo")
		return
	cornice(x0, x1, eave, true, "ladrillo", KB)
	var under := eave - 0.42 * KB
	var n := int((x1 - x0) / 0.44)
	for i in range(n):
		box(x0 + (i + 0.5) * (x1 - x0) / n - 0.06, under - 0.22, 0.0, 0.12, 0.22, 0.2, "ladrillo")
	box(x0, under - 0.3, 0.0, x1 - x0, 0.08, 0.04, "ladrillo")
	var m := int((x1 - x0) / 0.16)
	for i in range(m):
		box(x0 + (i + 0.5) * (x1 - x0) / m - 0.04, eave - FRIEZE_B + 0.08, 0.0, 0.08, 0.07, 0.05, "ladrillo")
	box(x0, eave - FRIEZE_B + 0.02, 0.0, x1 - x0, 0.06, 0.025, "ladrillo")

## the front on the Calle de los Arcos, from the corner of the Calle Dr. Fleming to the square: the grey part's
## windows and curtained doors under its blind arches, the north body's door, the south body's five windows
func _fachada_arcos() -> void:
	var L := _cara(P["N"], P["C"])
	var J := S + JOIN
	faces["arcos"] = [_fa + _fd * (S + (L - S) * 0.6), _fo]
	faces["gris"] = [_fa + _fd * (S * 0.55), _fo]
	var holes: Array = []
	var overs: Array = [Rect2(0.0, -3.0, 0.45, 9.0), Rect2(J - 0.2, -3.0, 0.4, 9.0), Rect2(L - 0.45, -3.0, 0.45, 9.0)]
	var gaps: Array = []
	# the grey part (arcos_53): a window, a blind arch over a door, a window, a blind arch over a window, a wide one
	# over a window and a door (Street View 2024)
	_ventana_53(1.7, holes, overs)
	_arco_ciego(3.0, 6.6)
	_puerta_cortina(4.8, holes, overs, gaps)
	_ventana_53(7.9, holes, overs)
	_arco_ciego(9.2, 12.8)
	_ventana_53(11.0, holes, overs)
	_arco_ciego(14.0, 19.6)
	_ventana_53(15.6, holes, overs)
	_puerta_cortina(18.0, holes, overs, gaps)
	# the north body's door
	var dc := S + 5.4
	var dr := 0.75
	var dg := _g(dc)
	var dspring := dg + 2.65
	holes.append(Rect2(dc - dr, dg - 0.05, 2.0 * dr, dspring + dr - dg + 0.05))
	_arco(dc, -3.0, dspring, dr, overs, 0.3)
	_puerta_arco(dc, dg, dspring, dr, true)
	gaps.append(Vector2(dc - dr - 0.3, dc + dr + 0.3))
	# the south body's windows
	for f in [0.12, 0.35, 0.58, 0.81]:
		var cx: float = J + 19.39 * f
		var g := _g(cx)
		holes.append(Rect2(cx - 0.7, g + 0.6, 1.4, 2.9))
		_arco(cx, g + 0.48, g + 2.8, 0.7, overs)
		_ventana_arco(cx, g + 0.6, g + 2.8, 0.7)
	var nc := J + 19.39 * 0.95
	var ng := _g(nc)
	holes.append(Rect2(nc - 0.4, ng + 0.8, 0.8, 2.3))
	_arco(nc, ng + 0.68, ng + 2.7, 0.4, overs, 0.18)
	_ventana_arco(nc, ng + 0.8, ng + 2.7, 0.4)
	_pared(0.0, J, Y0A, EAVE_A, FRIEZE_A, holes, overs)
	_pared(J, L, Y0B, EAVE_B, FRIEZE_B, holes, overs)
	_zocalo(0.0, L, gaps)
	_cornisa(0.3, J - 0.02, EAVE_A, false)
	_cornisa(J + 0.02, L, EAVE_B, true)
	home()

## a square window of the grey part at cx along the face being built: brick jambs and lintel, the grille, a brick sill
func _ventana_53(cx: float, holes: Array, overs: Array) -> void:
	var g := _g(cx)
	var r := Rect2(cx - 0.5, g + 1.0, 1.0, 1.35)
	holes.append(r)
	overs.append(Rect2(r.position.x - 0.16, r.position.y - 0.1, 0.16, r.size.y + 0.1))
	overs.append(Rect2(r.end.x, r.position.y - 0.1, 0.16, r.size.y + 0.1))
	overs.append(Rect2(r.position.x - 0.16, r.end.y, r.size.x + 0.32, 0.2))
	window(r, WOOD, SHUTTER, 1)              # (its brown shutters drawn down behind the glass)
	grille(r, 0.1, IRON_D)
	box(r.position.x - 0.08, r.position.y - 0.07, 0.0, r.size.x + 0.16, 0.07, 0.1, "ladrillo")
	openings += 1

## a door of the grey part at cx: a dark doorway with a light curtain hung in it (its folds), brick jambs, a step
func _puerta_cortina(cx: float, holes: Array, overs: Array, gaps: Array) -> void:
	var g := _g(cx)
	var r := Rect2(cx - 0.5, g - 0.05, 1.0, 2.3)
	holes.append(r)
	overs.append(Rect2(r.position.x - 0.18, -3.0, 0.18, r.end.y + 3.1))
	overs.append(Rect2(r.end.x, -3.0, 0.18, r.end.y + 3.1))
	overs.append(Rect2(r.position.x - 0.18, r.end.y, r.size.x + 0.36, 0.2))
	box(r.position.x, r.position.y, -DEEP, r.size.x, r.size.y, 0.02, 0x2a2420)
	var n := 9
	for i in range(n):
		var w := (r.size.x - 0.04) / n
		box(r.position.x + 0.02 + i * w, g + 0.04, -DEEP + 0.06 + (0.02 if i % 2 == 0 else 0.0), w, r.end.y - g - 0.12, 0.015, 0xe8e0cc if i % 2 == 0 else 0xcfc6b0)
	box(r.position.x - 0.1, g - 0.2, -DEEP + 0.02, r.size.x + 0.2, 0.2, DEEP + 0.1, "zocalo")
	gaps.append(Vector2(r.position.x - 0.2, r.end.x + 0.2))
	openings += 1

## a blind arch of the grey part, x0..x1 along the face being built: two brick pilasters standing a little proud and
## a low segmental band of brick over them
func _arco_ciego(x0: float, x1: float) -> void:
	var g := minf(_g(x0), _g(x1))
	var spring := maxf(_g(x0), _g(x1)) + 2.75
	var pw := 0.22
	var out := 0.03
	for x: float in [x0, x1 - pw]:          # (from the stone foot up: never in its face)
		var foot := maxf(_g(x), _g(x + pw)) + 0.56
		box(x, foot, 0.0, pw, spring - foot, out, "ladrillo")
	var a := (x1 - x0) / 2.0 - pw
	var cx := (x0 + x1) / 2.0
	var f := 0.5
	var R := (a * a + f * f) / (2.0 * f)
	var cy := spring + f - R
	var t0 := asin(clampf(a / R, -1.0, 1.0))
	var n := 14
	var th := 0.24
	pieces += 1
	for i in range(n):
		var u0 := lerpf(-t0, t0, float(i) / n)
		var u1 := lerpf(-t0, t0, float(i + 1) / n)
		var d0 := Vector3(sin(u0), cos(u0), 0)
		var d1 := Vector3(sin(u1), cos(u1), 0)
		var c := Vector3(cx, cy, out)
		var c0 := Vector3(cx, cy, 0.0)
		quad(c + d0 * R, c + d1 * R, c + d1 * (R + th), c + d0 * (R + th), "ladrillo", Vector3(0, 0, 1))
		quad(c0 + d0 * R, c0 + d1 * R, c + d1 * R, c + d0 * R, "ladrillo", -((d0 + d1) / 2.0).normalized())
		quad(c0 + d1 * (R + th), c0 + d0 * (R + th), c + d0 * (R + th), c + d1 * (R + th), "ladrillo", ((d0 + d1) / 2.0).normalized())

## the side on the Calle Dr. Fleming (from its east end to the corner): cream render over a maroon foot, two grilled
## windows, a white band under the eaves (Street View 2024)
func _fachada_fleming() -> void:
	var L := _cara(P["N1"], P["N"])
	faces["fleming"] = [_fa + _fd * (L * 0.5), _fo]
	var holes: Array = []
	for w in [[1.3, 0.7, 0.9, 0.95], [5.4, 0.9, 1.2, 1.15]]:
		var g := _g(float(w[0]))
		var r := Rect2(float(w[0]) - float(w[1]) / 2.0, g + float(w[3]), float(w[1]), float(w[2]))
		holes.append(r)
		window(r, WOOD, SHUTTER, 1)
		grille(r, 0.1, IRON_D)
		box(r.position.x - 0.06, r.position.y - 0.06, 0.0, r.size.x + 0.12, 0.06, 0.08, 0xe8e2d4)
		openings += 1
	masonry(0.0, L - 0.45, -3.0, Y0A, holes, [], "revoco", "revoco", [])
	_pared(L - 0.45, L, Y0A, EAVE_A, FRIEZE_A, [], [Rect2(L - 0.45, -3.0, 0.45, 9.0)])
	plinth(0.0, L - 0.45, _g(0.0) + 0.88, _g(L - 0.45) + 0.88, REVOCO_ROJO, 0.015)
	box(0.0, EAVE_A - 0.3, 0.0, L - 0.45, 0.22, 0.05, 0xf0ece2)
	home()

## the face on the square: a wide barred window, an arched door under a blind arch, an arched window, a square
## window under a big relieving arch
func _fachada_plaza() -> void:
	var L := _cara(P["C"], P["D"])
	faces["plaza"] = [_fa + _fd * (L * 0.5), _fo]
	var holes: Array = []
	var overs: Array = [Rect2(0.0, -3.0, 0.45, 9.0), Rect2(L - 0.4, -3.0, 0.4, 9.0)]
	var gaps: Array = []
	# the wide window by the corner
	var g1 := _g(4.3)
	var w1 := Rect2(3.6, g1 + 0.9, 1.4, 1.5)
	holes.append(w1)
	overs.append(Rect2(w1.position.x - JB, w1.position.y - 0.1, JB, w1.size.y + 0.1))
	overs.append(Rect2(w1.end.x, w1.position.y - 0.1, JB, w1.size.y + 0.1))
	overs.append(Rect2(w1.position.x - JB, w1.end.y, w1.size.x + 2.0 * JB, 0.24))
	_ventana(w1)
	# the arched door under its blind arch
	var dc := 7.3
	var dg := _g(dc)
	var dspring := dg + 2.3
	holes.append(Rect2(dc - 0.55, dg - 0.05, 1.1, dspring + 0.55 - dg + 0.05))
	_arco(dc, -3.0, dspring, 0.55, overs, 0.2, false)
	overs.append(Rect2(dc - 0.97, -3.0, 0.2, dspring + 3.0))
	overs.append(Rect2(dc + 0.77, -3.0, 0.2, dspring + 3.0))
	ring(dc, dspring, 0.77, 0.97, 0.045, 0.045, "ladrillo", 14)
	_puerta_arco(dc, dg, dspring, 0.55, false)
	gaps.append(Vector2(dc - 0.97, dc + 0.97))
	# the arched window
	var g3 := _g(10.4)
	holes.append(Rect2(10.4 - 0.5, g3 + 1.0, 1.0, 1.7))
	_arco(10.4, g3 + 0.88, g3 + 2.2, 0.5, overs)
	_ventana_arco(10.4, g3 + 1.0, g3 + 2.2, 0.5)
	# the square window under the big arch
	var g4 := _g(14.2)
	var w4 := Rect2(14.2 - 0.65, g4 + 1.0, 1.3, 1.6)
	holes.append(w4)
	overs.append(Rect2(w4.position.x - JB, w4.position.y - 0.1, JB, w4.size.y + 0.1))
	overs.append(Rect2(w4.end.x, w4.position.y - 0.1, JB, w4.size.y + 0.1))
	overs.append(Rect2(w4.position.x - JB, w4.end.y, w4.size.x + 2.0 * JB, 0.2))
	_ventana(w4)
	box(w4.position.x - 0.2, w4.position.y - 0.16, 0.0, w4.size.x + 0.4, 0.09, 0.14, "ladrillo")
	var spring := g4 + 2.75
	var r1 := minf(2.0, EAVE_B - FRIEZE_B - 0.12 - spring)
	var r0 := r1 - 0.26
	overs.append(Rect2(14.2 - r1, -3.0, 0.26, spring + 3.0))
	overs.append(Rect2(14.2 + r0, -3.0, 0.26, spring + 3.0))
	ring(14.2, spring, r0, r1, 0.03, 0.03, "ladrillo", 18)
	ring(14.2, spring, r1, r1 + 0.07, 0.055, 0.055, "ladrillo", 18)
	_pared(0.0, L, Y0B, EAVE_B, FRIEZE_B, holes, overs)
	_zocalo(0.0, L, gaps)
	_cornisa(0.0, L - 0.3, EAVE_B, true)
	home()

## the walls on the neighbours: the east one on the square's side, the north ones by arcos_53 and the yards; up to
## the roofs, the hips' ends following them, a low parapet round the middle roof
func _tapias() -> void:
	var t := PITCH
	var dS: Vector2 = ((P["D"] as Vector2) - P["C"]).normalized()
	var oS := Vector2(-dS.y, dS.x)
	# east: from D (the south range's end, under its hip) to E
	var dE: Vector2 = ((P["E"] as Vector2) - P["D"]).normalized()
	var bd := _cross(P["C"] - oS * WING, dS, P["D"], dE)
	var de := _cross(P["C"] + oS * OVER, dS, P["D"], dE)
	var L := _cara(P["D"], P["E"])
	var xb: float = (P["D"] as Vector2).distance_to(bd)
	var yd := lerpf(Y0B - OVER * t, Y0B, de.distance_to(P["D"]) / de.distance_to(bd))
	_pared(0.0, xb, yd, yd, 0.0, [], [Rect2(0.0, -3.0, 0.4, 9.0)])
	pieces += 1
	tri(Vector3(0, yd, 0), Vector3(xb, yd, 0), Vector3(xb, Y0B, 0), "piedra", Vector3(0, 0, 1))
	_pared(xb, L, YC + 0.3, YC + 0.3, 0.0, [], [])
	_parapeto(xb, L)
	_zocalo(0.0, L, [])
	faces["este"] = [_fa + _fd * (L * 0.3), _fo]
	# north: E to G, G to F, F to A (the last stretch under the north hip)
	for w in [["E", "G"], ["G", "F"]]:
		var ln := _cara(P[w[0]], P[w[1]])
		_pared(0.0, ln, YC + 0.3, YC + 0.3, 0.0, [], [])
		_parapeto(0.0, ln)
		_zocalo(0.0, ln, [])
	var dN: Vector2 = ((P["F"] as Vector2) - P["A"]).normalized()
	var bn := _cross(P["A"] - oF * WING, dF, P["A"], dN)
	var LN := _cara(P["F"], P["A"])
	var xn: float = minf((P["F"] as Vector2).distance_to(bn), LN)
	_pared(0.0, xn, YC + 0.3, YC + 0.3, 0.0, [], [])
	_parapeto(0.0, xn)
	home()

## the grey part's range on the Calle Dr. Fleming and its corner with the front: the eaves' corner (no), the backs'
## (ni), the ridges' (nr); at its east end the eaves' (eo), the back's (ek) and the hip's top (er); Fleming's way out
func _ala53() -> Dictionary:
	var N: Vector2 = P["N"]
	var N1: Vector2 = P["N1"]
	var dL := (N - N1).normalized()
	var oL := Vector2(-dL.y, dL.x)
	var dY := ((P["Y1"] as Vector2) - N1).normalized()
	var h2 := WING / 2.0
	return {"no": _cross(N + oF * OVER, dF, N + oL * OVER, dL), "ni": _cross(N - oF * WING, dF, N - oL * WING, dL),
		"nr": _cross(N - oF * h2, dF, N - oL * h2, dL), "eo": _cross(N1 + oL * OVER, dL, N1, dY),
		"ek": _cross(N1 - oL * WING, dL, N1, dY), "er": _cross(N1 - oL * h2, dL, N1, dY) + dL * h2, "oL": oL}

## the grey part's east side: the Fleming range's end under its hip (render, as its side), then the middle's walls
## on the open ground to the east, up to its sheets and a low parapet
func _tapias_53() -> void:
	var g := _ala53()
	var ek: Vector2 = g["ek"]
	var eo: Vector2 = g["eo"]
	var N1: Vector2 = P["N1"]
	var L := _cara(ek, N1)
	var yn := lerpf(Y0A, Y0A - OVER * PITCH, ek.distance_to(N1) / ek.distance_to(eo))
	masonry(0.0, L, -3.0, yn, [], [], "revoco", "revoco", [])
	pieces += 1
	tri(Vector3(0, yn, 0), Vector3(L, yn, 0), Vector3(0, Y0A, 0), "revoco", Vector3(0, 0, 1))
	plinth(0.0, L, _g(0.0) + 0.95, _g(L) + 0.95, REVOCO_ROJO, 0.015)
	box(0.0, yn - 0.24, 0.0, L, 0.2, 0.05, 0xf0ece2)
	faces["este53"] = [_fa + _fd * (L * 0.5), _fo]
	for w in [[P["Y1"], ek], [P["Y2"], P["Y1"]], [P["Y3"], P["Y2"]]]:
		var ln := _cara(w[0], w[1])
		_pared(0.0, ln, YC + 0.3, YC + 0.3, 0.0, [], [])
		_parapeto(0.0, ln)
		_zocalo(0.0, ln, [])
	home()

## the two-storey block behind the north body (Catastro: arcos_53's part 1): cream render on a maroon foot where it
## stands on the ground, three windows up, a flat roof of sheets inside a low parapet; its sides on the middles' roofs
## start at them
func _bloque() -> void:
	var pts: Array = [P["K1"], P["K2"], P["F"], P["Y5"], P["Y4b"], P["Y4"], P["Y3"]]
	for i in range(pts.size()):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		var L := _cara(a, b)
		var low := i == 0 or i == 1 or i == 6
		var holes: Array = []
		if i == 5:
			for f in [0.3, 0.7]:
				holes.append(Rect2(L * f - 0.45, H1 - 1.9, 0.9, 1.1))
		elif i == 4:
			holes.append(Rect2(L * 0.5 - 0.45, H1 - 1.9, 0.9, 1.1))
		for r: Rect2 in holes:
			window(r, WOOD, SHUTTER, 1)
			box(r.position.x - 0.06, r.position.y - 0.06, 0.0, r.size.x + 0.12, 0.06, 0.08, 0xe8e2d4)
			openings += 1
		masonry(0.0, L, YC - 0.05 if low else -3.0, H1 + 0.3, holes, [], "revoco", "revoco", [])
		if not low:
			plinth(0.0, L, _g(0.0) + 0.95, _g(L) + 0.95, REVOCO_ROJO, 0.015)
		pieces += 1
		quad(Vector3(0.0, H1 - 0.05, -0.25), Vector3(L, H1 - 0.05, -0.25), Vector3(L, H1 + 0.3, -0.25), Vector3(0.0, H1 + 0.3, -0.25), "revoco", Vector3(0, 0, -1))
		box(-0.02, H1 + 0.3, -0.27, L + 0.04, 0.05, 0.31, 0xf0ece2)
	home()
	var poly := PackedVector2Array()
	for v: Vector2 in pts:
		poly.append(v)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		roof([_v3(poly[idx[k]], H1), _v3(poly[idx[k + 1]], H1), _v3(poly[idx[k + 2]], H1)], "uralita")

## the parapet's inside face and its brick coping, x0..x1 of the face being built
func _parapeto(x0: float, x1: float) -> void:
	pieces += 1
	quad(Vector3(x0, YC - 0.05, -0.3), Vector3(x1, YC - 0.05, -0.3), Vector3(x1, YC + 0.3, -0.3), Vector3(x0, YC + 0.3, -0.3), "piedra", Vector3(0, 0, -1))
	box(x0, YC + 0.3, -0.32, x1 - x0, 0.06, 0.36, "ladrillo")

# ---------------- the roofs ----------------

## the two tiled street ranges, hipped at their ends, a straight step where the north body's lower roof meets the
## south one's, and the middle under one low sheet of uralita
func _tejados() -> void:
	home()
	var t := PITCH
	var A: Vector2 = P["A"]
	var C: Vector2 = P["C"]
	var D: Vector2 = P["D"]
	var dS := (D - C).normalized()
	var oS := Vector2(-dS.y, dS.x)
	var dN: Vector2 = ((P["F"] as Vector2) - A).normalized()
	var dE: Vector2 = ((P["E"] as Vector2) - D).normalized()
	var h2 := WING / 2.0
	var co := _cross(A + oF * OVER, dF, C + oS * OVER, dS)
	var ci := _cross(A - oF * WING, dF, C - oS * WING, dS)
	var r := _cross(A - oF * h2, dF, C - oS * h2, dS)
	var bn := _cross(A - oF * WING, dF, A, dN)
	var de := _cross(C + oS * OVER, dS, D, dE)
	var bd := _cross(C - oS * WING, dS, D, dE)
	var re := _cross(C - oS * h2, dS, D, dE) - dS * h2
	var je := A + dF * JOIN + oF * OVER
	var jr := A + dF * JOIN - oF * h2
	var jb := A + dF * JOIN - oF * WING
	var ea := Y0A - OVER * t
	var eb := Y0B - OVER * t
	var ra := Y0A + h2 * t
	var rb := Y0B + h2 * t
	# the north body, the grey part's front with it: one range from the corner of the Calle Dr. Fleming to the step,
	# mitred there with the range on Fleming, which is hipped at its east end
	var g := _ala53()
	var no: Vector2 = g["no"]
	var ni: Vector2 = g["ni"]
	var nr: Vector2 = g["nr"]
	var eo: Vector2 = g["eo"]
	var ek: Vector2 = g["ek"]
	var er: Vector2 = g["er"]
	roof([_v3(no, ea), _v3(je, ea), _v3(jr, ra), _v3(nr, ra)])
	roof([_v3(ni, Y0A), _v3(jb, Y0A), _v3(jr, ra), _v3(nr, ra)])
	roof([_v3(eo, ea), _v3(no, ea), _v3(nr, ra), _v3(er, ra)])
	roof([_v3(ek, Y0A), _v3(ni, Y0A), _v3(nr, ra), _v3(er, ra)])
	roof([_v3(eo, ea), _v3(ek, Y0A), _v3(er, ra)])
	ridge(_v3(nr, ra), _v3(jr, ra))
	ridge(_v3(er, ra), _v3(nr, ra))
	ridge(_v3(no, ea), _v3(nr, ra))
	ridge(_v3(ni, Y0A), _v3(nr, ra))
	ridge(_v3(eo, ea), _v3(er, ra))
	ridge(_v3(ek, Y0A), _v3(er, ra))
	# the south body's front range and the range on the square, mitred at the corner
	roof([_v3(je, eb), _v3(co, eb), _v3(r, rb), _v3(jr, rb)])
	roof([_v3(jb, Y0B), _v3(ci, Y0B), _v3(r, rb), _v3(jr, rb)])
	roof([_v3(co, eb), _v3(de, eb), _v3(re, rb), _v3(r, rb)])
	roof([_v3(ci, Y0B), _v3(bd, Y0B), _v3(re, rb), _v3(r, rb)])
	roof([_v3(de, eb), _v3(bd, Y0B), _v3(re, rb)])
	ridge(_v3(jr + dF * 0.012, rb), _v3(r, rb))      # (its end just off the step wall)
	ridge(_v3(r, rb), _v3(re, rb))
	ridge(_v3(co, eb), _v3(r, rb))
	ridge(_v3(de, eb), _v3(re, rb))
	ridge(_v3(bd, Y0B), _v3(re, rb))
	# the rounded tiles' ends along the eaves
	for e in [[eo, no, ea], [no, je, ea], [je + dF * 0.012, co, eb], [co, de, eb]]:
		bar(_v3(e[0], float(e[2]) - 0.02), _v3(e[1], float(e[2]) - 0.02), 0.16, 0.08, ridge_hex)
	# the step between the two bodies' roofs: the south one's end, down to the north one's
	var dy := Y0B - Y0A
	if absf(dy) > 0.01:
		var nn := Vector3(-dF.x, 0, -dF.y) * signf(dy)
		var lo := minf(Y0A, Y0B) - 0.04
		pieces += 1
		quad(_v3(je, lo - OVER * t), _v3(jr, lo + h2 * t), _v3(jr, maxf(ra, rb)), _v3(je, maxf(ea, eb)), "piedra", nn)
		quad(_v3(jr, lo + h2 * t), _v3(jb, lo), _v3(jb, maxf(Y0A, Y0B)), _v3(jr, maxf(ra, rb)), "piedra", nn)
	# the middle, a little over the ranges' backs, and its edge over the north body's lower back
	var mid := PackedVector2Array([bn + oF * 0.15, P["F"], P["G"], P["E"], bd + oS * 0.15, ci + (oF + oS) * 0.15])
	var idx := Geometry2D.triangulate_polygon(mid)
	for k in range(0, idx.size(), 3):
		roof([_v3(mid[idx[k]], YC), _v3(mid[idx[k + 1]], YC), _v3(mid[idx[k + 2]], YC)], "uralita")
	pieces += 1
	quad(_v3(bn, Y0A - 0.02), _v3(jb, Y0A - 0.02), _v3(jb, YC), _v3(bn, YC), "piedra", Vector3(oF.x, 0, oF.y))
	# the grey part's middle (Catastro: one storey all over), under the same sheets, over its ranges' backs
	var oL: Vector2 = g["oL"]
	var m53 := PackedVector2Array([bn + oF * 0.15, ni + (oF + oL) * 0.15, ek + oL * 0.15, P["Y1"], P["Y2"], P["Y3"], P["K1"], P["K2"]])
	var i53 := Geometry2D.triangulate_polygon(m53)
	for k in range(0, i53.size(), 3):
		roof([_v3(m53[i53[k]], YC), _v3(m53[i53[k + 1]], YC), _v3(m53[i53[k + 2]], YC)], "uralita")
	pieces += 1
	quad(_v3(ni, Y0A - 0.02), _v3(bn, Y0A - 0.02), _v3(bn, YC), _v3(ni, YC), "piedra", Vector3(oF.x, 0, oF.y))
	quad(_v3(ek, Y0A - 0.02), _v3(ni, Y0A - 0.02), _v3(ni, YC), _v3(ek, YC), "revoco", Vector3(oL.x, 0, oL.y))

## the old frame of rusty pipe over the second and third windows, standing off the wall, its top above the roof
func _tubos() -> void:
	_cara(P["N"], P["C"])
	var x0 := S + JOIN + 19.39 * 0.35 - 0.95
	var x1 := S + JOIN + 19.39 * 0.58 + 0.95
	var g := _g((x0 + x1) / 2.0)
	var y0 := g + 3.05
	var y1 := Y0B + 0.85
	var z := 0.78                              # (clear of the deep cornice and the eaves' tiles: the user, 3 Dec 2026)
	var q := 0.12
	bar(Vector3(x0, y0, z), Vector3(x1, y0, z), 0.05, 0.05, RUST)
	bar(Vector3(x0 + q, y1, z), Vector3(x1 - q, y1, z), 0.05, 0.05, RUST)
	for s in [[x0, x0 + q], [x1, x1 - q]]:
		bar(Vector3(s[0], y0, z), Vector3(s[0], y1 - q, z), 0.05, 0.05, RUST)
		bar(Vector3(s[0], y1 - q, z), Vector3(s[1], y1, z), 0.05, 0.05, RUST)
	var ups: Array = [x0, lerpf(x0, x1, 1.0 / 3.0), lerpf(x0, x1, 2.0 / 3.0), x1]
	for f in [1.0 / 3.0, 2.0 / 3.0]:
		var x := lerpf(x0, x1, f)
		bar(Vector3(x, y0, z), Vector3(x, y1, z), 0.04, 0.04, RUST)
	# its irons back to the wall, every upright at two heights, a wall plate at each; over the eaves a stay from each
	# upright down to the roof, its foot on a plate on the tiles (nothing hangs in the air: the user, 3 Dec 2026)
	var back := 1.1
	var yr := Y0B + back * PITCH
	for x: float in ups:
		for y: float in [y0, EAVE_B - 1.2]:
			bar(Vector3(x, y, 0.0), Vector3(x, y, z), 0.035, 0.035, RUST)
			box(x - 0.06, y - 0.06, 0.0, 0.12, 0.12, 0.012, RUST)
		bar(Vector3(x, y1 - 0.4, z), Vector3(x, yr + 0.03, -back), 0.03, 0.03, RUST)
		box(x - 0.08, yr - 0.01, -back - 0.08, 0.16, 0.04, 0.16, RUST)
	# the banner it holds now (the user, 3 Dec 2026: «podríamos usar este soporte para poner otro de los carteles que
	# podemos modificar ... manteniendo la forma»; then: «efecto lona ... agujeros a los lados (como si estuviese perforada
	# y atada) y hazla ligeramente translúcida»): the fair banners' words (pancarta.gd, data/pancarta.json; Pancarta.cambiar()
	# reaches it) on a canvas of their colour, a little in from the frame, bellied a touch between its ties, eyelets
	# round its edge tied to the pipes with cord
	var m := 0.14
	var cx0 := x0 + m
	var cx1 := x1 - m
	var cy0 := y0 + m
	var cy1 := y1 - m
	var zc := z + 0.06
	var nx := 42
	var ny := 24
	pieces += 1
	for i in range(nx):
		for j in range(ny):
			var a := _lona_p(cx0, cx1, cy0, cy1, zc, float(i) / nx, float(j) / ny)
			var b := _lona_p(cx0, cx1, cy0, cy1, zc, float(i + 1) / nx, float(j) / ny)
			var c := _lona_p(cx0, cx1, cy0, cy1, zc, float(i + 1) / nx, float(j + 1) / ny)
			var d := _lona_p(cx0, cx1, cy0, cy1, zc, float(i) / nx, float(j + 1) / ny)
			quad(a, b, c, d, "lona", (b - a).cross(d - a).normalized())
	var hu := 0.045 / (cx1 - cx0)              # its hems, folded over all round, following the cloth's edge
	var hv := 0.045 / (cy1 - cy0)
	var dz := Vector3(0, 0, 0.006)
	var nh := nx * 3
	for k in range(nh):
		var u0 := float(k) / nh
		var u1 := float(k + 1) / nh
		for e in [[1.0, 1.0 - hv], [0.0, hv]]:
			var a := _lona_p(cx0, cx1, cy0, cy1, zc, u0, e[0]) + dz
			var b := _lona_p(cx0, cx1, cy0, cy1, zc, u1, e[0]) + dz
			var c := _lona_p(cx0, cx1, cy0, cy1, zc, u1, e[1]) + dz
			var d := _lona_p(cx0, cx1, cy0, cy1, zc, u0, e[1]) + dz
			quad(a, b, c, d, "lona_dobladillo", Vector3(0, 0, 1))
	var nv := ny * 3
	for k in range(nv):
		var v0 := lerpf(hv, 1.0 - hv, float(k) / nv)
		var v1 := lerpf(hv, 1.0 - hv, float(k + 1) / nv)
		for e in [[0.0, hu], [1.0, 1.0 - hu]]:
			var a := _lona_p(cx0, cx1, cy0, cy1, zc, e[0], v0) + dz
			var b := _lona_p(cx0, cx1, cy0, cy1, zc, e[1], v0) + dz
			var c := _lona_p(cx0, cx1, cy0, cy1, zc, e[1], v1) + dz
			var d := _lona_p(cx0, cx1, cy0, cy1, zc, e[0], v1) + dz
			quad(a, b, c, d, "lona_dobladillo", Vector3(0, 0, 1))
	var du := 0.07 / (cx1 - cx0)
	var dv := 0.07 / (cy1 - cy0)
	var holes: Array = []
	for k in range(6):                         # up the sides
		var v := (float(k) + 0.5) / 6.0
		holes.append([0.0, v, Vector3(x0, lerpf(cy0, cy1, v), z)])
		holes.append([1.0, v, Vector3(x1, lerpf(cy0, cy1, v), z)])
	for k in range(7):                         # along the top and the foot
		var u := (float(k) + 0.5) / 7.0
		holes.append([u, 1.0, Vector3(lerpf(cx0, cx1, u), y1, z)])
		holes.append([u, 0.0, Vector3(lerpf(cx0, cx1, u), y0, z)])
	for h in holes:
		var u: float = h[0]
		var v: float = h[1]
		var at := _lona_p(cx0, cx1, cy0, cy1, zc, clampf(u, du, 1.0 - du), clampf(v, dv, 1.0 - dv)) + Vector3(0, 0, 0.008)
		_ojal(at)
		bar(at + Vector3(0, 0, 0.004), h[2], 0.012, 0.012, 0xd9d1bd)
	var mid := (x0 + x1) / 2.0
	var hl := cy1 - cy0
	for i in range(2):
		var vl := 0.6 if i == 0 else 0.33          # (just clear of the cloth where it bellies out most)
		var at := Vector3(mid, cy0 + hl * vl, _lona_p(cx0, cx1, cy0, cy1, zc, 0.5, vl).z + 0.02)
		var l := _text(Pancarta.linea(i), at, 96 if i == 0 else 64, Pancarta.color(i), 0.0044)
		l.double_sided = false
		l.render_priority = 2
		l.outline_render_priority = 1
		Pancarta.apunta(l, i)
		banner_lines += 1
	home()

## a point of the canvas, u across and v up it: bellied out in the middle, ridges pulled from each tie that die out
## towards the middle, and its edge drawn in between the ties (the eyelets: 7 along the top and the foot, 6 up each side)
func _lona_p(x0: float, x1: float, y0: float, y1: float, z: float, u: float, v: float) -> Vector3:
	var edge := 1.0 - sin(PI * v)
	var side := 1.0 - sin(PI * u)
	var belly := 0.055 * sin(PI * u) * sin(PI * v)
	belly += 0.045 * edge * edge * absf(sin(PI * 7.0 * u)) * sin(PI * minf(v, 1.0 - v) * 4.0)
	belly += 0.035 * side * side * absf(sin(PI * 6.0 * v)) * sin(PI * minf(u, 1.0 - u) * 4.0)
	var sag := 0.045
	var top := cos(PI * 7.0 * u)
	var dy := sag * top * top * (pow(1.0 - v, 10.0) - pow(v, 10.0))
	var sd := cos(PI * 6.0 * v)
	var dx := sag * sd * sd * (pow(1.0 - u, 10.0) - pow(u, 10.0))
	return Vector3(lerpf(x0, x1, u) + dx, lerpf(y0, y1, v) + dy, z + belly)

## a brass eyelet punched in the canvas: a ring, and the dark of the hole in it
func _ojal(at: Vector3) -> void:
	var r0 := 0.018
	var r1 := 0.03
	for k in range(10):
		var a0 := TAU * k / 10.0
		var a1 := TAU * (k + 1) / 10.0
		var c0 := Vector3(cos(a0), sin(a0), 0)
		var c1 := Vector3(cos(a1), sin(a1), 0)
		quad(at + c0 * r0 + Vector3(0, 0, 0.006), at + c1 * r0 + Vector3(0, 0, 0.006), at + c1 * r1 + Vector3(0, 0, 0.006), at + c0 * r1 + Vector3(0, 0, 0.006), 0xb59a5a, Vector3(0, 0, 1))
		tri(at + Vector3(0, 0, 0.004), at + c0 * r0 + Vector3(0, 0, 0.004), at + c1 * r0 + Vector3(0, 0, 0.004), 0x1c1a18, Vector3(0, 0, 1))

## the canvas's weave: threads over and under, a little uneven (its own texture, made once)
static var _lona_img: ImageTexture = null
static func _lona_tex() -> ImageTexture:
	if _lona_img == null:
		var n := 32
		var img := Image.create(n, n, false, Image.FORMAT_RGB8)
		for y in range(n):
			for x in range(n):
				var over := ((x >> 1) + (y >> 1)) % 2 == 0
				var edge := (x % 2 == 0) if over else (y % 2 == 0)
				var hsh := float((x * 73 + y * 151) % 17) / 17.0
				var v := (0.97 if over else 0.86) - (0.05 if edge else 0.0) + 0.04 * hsh
				img.set_pixel(x, y, Color(v, v, v))
		img.generate_mipmaps()
		_lona_img = ImageTexture.create_from_image(img)
	return _lona_img

## the pavement along the front on the Arcos, out to the asphalt as the game draws it (salv_quince.gd's way: the
## street keeps its width, the gap between its drawn edge and the wall is paved); none where there is no gap
func _acera(fa: Vector2, fb: Vector2) -> void:
	var L := _cara(fa, fb)
	var n := maxi(2, int(ceil(L)))
	var xs: Array = []
	var deep: Array = []
	for i in range(n + 1):
		var x := L * i / n
		var q: Vector2 = _fa + _fd * x + _fo * 0.3
		var d: float = MapData.road_edge_dist(spot(q.x, q.y))
		var rh = MapData.road_hit
		if rh == null or int(rh.road["k"]) == 1:
			deep.append(0.0)
		else:
			d += rh.hw - MapData.fitted_hw(rh) + 0.3
			deep.append(clampf(d, 0.0, 2.5) if d > 0.5 else 0.0)
		xs.append(x)
	for i in range(n):
		var w0: float = deep[i]
		var w1: float = deep[i + 1]
		if w0 <= 0.0 or w1 <= 0.0:
			continue
		var a: float = xs[i]
		var b: float = xs[i + 1]
		quad(_on(a, -0.02, 0.03), _on(b, -0.02, 0.03), _on(b, w1 - 0.2, 0.03), _on(a, w0 - 0.2, 0.03), "baldosa", Vector3.UP)
		quad(_on(a, w0 - 0.2, 0.05), _on(b, w1 - 0.2, 0.05), _on(b, w1 + 0.02, 0.05), _on(a, w0 + 0.02, 0.05), 0xb9b4a8, Vector3.UP)
		paved += b - a
		var k: Vector2 = _fa + _fd * a + _fo * (w0 + 0.02)
		kerbs.append(spot(k.x, k.y))
	pieces += 1
	home()

## a spot of the face being built (x along it, z out of it) on the ground, lifted
func _on(x: float, z: float, lift: float) -> Vector3:
	var p := _fa + _fd * x + _fo * z
	return Vector3(x, ground(p.x, p.y) + lift, z)
