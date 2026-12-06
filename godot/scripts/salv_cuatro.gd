extends "res://scripts/obra.gd"
## House 4 of the pedestrian Calle del Salvador, south side, between the bar's house (salvador_6, salv_bar.gd) and the
## tall house on the corner of the Calle de Ramón y Cajal: house salvador_4 of the map, built by hand (the user, 2 Dec
## 2026: «Vamos con 4 y 6», with photos of both fronts).
##
## Two storeys. Below, square tiles of speckled brown-red stoneware with a foot of three bands, green over a thin white
## line over red (what is left of a supermarket's colours); from the east: a wide opening shut by two cream roller
## shutters in a frame of veined marble under a band of red tiles with the shop's name, «SIMPAR» (the user's), and its white badge, a green ring round a
## little tree; a
## window with a blind down behind a white iron grille; the house door of two leaves of varnished wood in small square
## panels, its frame of marble, up a step. Above, a slab faced with the same tiles all along the front: on its east part
## a balcony with a white railing of bars with little discs on them, before a wall of orange-red tile with a balcony door
## behind a light roller blind and a lamp; on its west part a glazed gallery of white aluminium, a corrugated panel below,
## four windows with their slatted blinds. The eaves come out over the balcony on a dark concrete soffit, a range of
## tiles falling to the street.
##
## Sources: the user's photos from Street View of March 2013 («4 C. Salvador»): what each thing is and the order they
## come in, and their sizes against the door (1.3 m). The map's line of the front (9.68 m). The user's: the name.
## Mine: the badge's drawing, the light of the lamp off, how far each blind is down.
##
## Frame: origin at the front's east end (the map's hd.o), +x along it westwards, +z out of it (north, the street).

const HOUSE := "salvador_4"
const GES := "res://assets/calle_real/gres_salv4.png"      # (tools/calle_real/texturas_salv46.py)
const SLAB_Y := 3.1                       # the slab's underside...
const SLAB_T := 0.22                      # ...how thick...
const SLAB_OUT := 0.8                     # ...how far out
const EAVE_Y := 6.05                      # the eaves over this floor
const EAVE := 1.05                        # how far the tiles come out (over the balcony)
const PITCH := 0.3
const RANGE := 3.0                        # how far back the range of tiles goes
const SHUTTER := [0.3, 4.9, 2.55]         # the shop's opening: x0, x1, head (over this floor)
const LEAF := 2.5                         # where its marble post stands between the two shutters
const WINDOW := Rect2(6.08, 0.82, 1.2, 1.5)
const DOOR := [7.93, 9.23, 2.42]          # the house door: x0, x1, head
const BAND := Rect2(0.3, 2.62, 4.6, 0.48) # the red band over the shop...
const NAME := "SIMPAR"                    # ...and its name on it (the user, 2 Dec 2026: «En vez de SPAR diremos SIMPAR»)
const BADGE := Rect2(4.98, 2.62, 0.44, 0.44)   # its white badge: a green ring round a little green tree
const SPLIT := 4.4                        # where the balcony ends and the gallery begins, along the front
const BAL_DOOR := Rect2(1.2, SLAB_Y + SLAB_T, 1.8, 2.25)

const RED_BAND := 0xa3303a
const GREEN := 0x24804a
const WHITE := 0xeeede8
const SHUT := 0xd9d1b6
const SHUT_D := 0xb9b199
const VARNISH := 0xa4682f
const VARNISH_D := 0x7d4c20
const ORANGE := 0xb9593b                  # the orange-red tile of the floor above
const BLIND := 0xd6cdb6
const BLIND_D := 0xb3aa92
const SLATS := 0xdedbd2                   # the gallery's slatted blinds
const SOFFIT := 0x6a625a
const NOSE := 0x9a5e44
const GLASS := 0x2a333a
const DARK := 0x15181b

var openings := 0
var fits := false
var out_of := Vector2.ZERO
var feet: Array = []                      # each ground-floor opening's foot over the street under it
var grounds: Array = []
var top_y := EAVE_Y
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"gres":             # the speckled brown-red stoneware tiles
			m = _glow(_painted(GES, 1.0), 0.05)
		"medianera":        # the walls on the neighbours' side and on the yard
			m = Tex.mat("painted_plaster_wall", Color(0.82, 0.79, 0.73))
		"marmol":           # the veined pale marble round the openings
			m = _glow(Tex.mat("granular_concrete", Color(0.93, 0.92, 0.9)), 0.12)
		_:
			return super(key)
	_mats[key] = m
	return m

func _painted(path: String, metres: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var t: Texture2D = Parts.texture(path)
	if t != null:
		var img: Image = t.get_image()
		if img != null:
			if img.is_compressed():
				img.decompress()
			if not img.has_mipmaps():
				img.generate_mipmaps()
			t = ImageTexture.create_from_image(img)
	m.albedo_texture = t
	m.roughness = 1.0
	m.metallic_specular = 0.0
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = 8.0
	m.uv1_scale = Vector3.ONE / metres
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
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
	var g_sh := maxf(_gx(SHUTTER[0]), _gx(SHUTTER[1]))
	var sh := Rect2(SHUTTER[0], g_sh + 0.04, SHUTTER[1] - SHUTTER[0], SHUTTER[2] - g_sh - 0.04)
	var g_dr := _gx((DOOR[0] + DOOR[1]) / 2.0)
	var dr := Rect2(DOOR[0], g_dr + 0.14, DOOR[1] - DOOR[0], DOOR[2] - g_dr - 0.14)
	masonry(0.0, _ln, -1.5, SLAB_Y, [sh, WINDOW, dr], [BAND], "gres", RED_BAND)
	# the foot of three bands: red, a thin white line, green (not under the shop's shutters nor the door)
	for c in [[0.0, SHUTTER[0]], [SHUTTER[1], DOOR[0] - 0.13]]:
		var x0: float = c[0]
		var x1: float = c[1]
		var g0 := _gx(x0)
		var g1 := _gx(x1)
		plinth(x0, x1, g0 + 0.5, g1 + 0.5, GREEN, 0.008)
		plinth(x0 + 0.002, x1 - 0.002, g0 + 0.28, g1 + 0.28, WHITE, 0.011)
		plinth(x0 + 0.004, x1 - 0.004, g0 + 0.25, g1 + 0.25, RED_BAND, 0.014)
	_text(NAME, Vector3(BAND.get_center().x, BAND.get_center().y, 0.012), 96, 0xf4f2ec, 0.0042)
	_insignia(BADGE)
	_persianas(sh)
	_ventana(WINDOW)
	_puerta(dr)
	# a junction box and the cables over the window
	box(6.55, 2.62, 0.0, 0.22, 0.28, 0.08, 0xd6ceb8)
	bar(Vector3(0.0, 3.07, 0.02), Vector3(_ln, 3.07, 0.02), 0.018, 0.018, 0x161618)
	bar(Vector3(6.6, 2.62, 0.03), Vector3(6.62, 1.95, 0.03), 0.014, 0.014, 0x161618)

## the shop's badge: a white square, a green ring, a little green tree in it
func _insignia(r: Rect2) -> void:
	box(r.position.x, r.position.y, 0.0, r.size.x, r.size.y, 0.012, WHITE)
	var c := r.get_center()
	var rad := r.size.x * 0.38
	for k in range(28):
		var a := TAU * k / 28.0
		box(c.x + cos(a) * rad - 0.018, c.y + sin(a) * rad - 0.018, 0.012, 0.036, 0.036, 0.006, GREEN)
	slab(PackedVector2Array([Vector2(c.x - 0.11, c.y - 0.07), Vector2(c.x + 0.11, c.y - 0.07), Vector2(c.x, c.y + 0.13)]), 0.02, 0.008, GREEN)
	box(c.x - 0.015, c.y - 0.15, 0.012, 0.03, 0.09, 0.006, GREEN)

## the shop's opening: two cream roller shutters down, a marble frame and post, a marble sill under them
func _persianas(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	door_frame(Rect2(a.x + 0.1, a.y, r.size.x - 0.2, r.size.y - 0.1), 0.1, 0.03, "marmol")
	box(a.x, -1.5, -0.06, r.size.x, a.y + 1.506, 0.12, "marmol")
	box(LEAF - 0.07, a.y, -0.1, 0.14, r.size.y - 0.1, 0.16, "marmol")
	for leaf in [[a.x + 0.1, LEAF - 0.07], [LEAF + 0.07, b.x - 0.1]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, a.y, -0.16, x1 - x0, r.size.y - 0.1, 0.02, SHUT)
		var y := a.y + 0.06
		while y < b.y - 0.16:
			box(x0, y, -0.142, x1 - x0, 0.012, 0.012, SHUT_D)
			y += 0.085
		box(x0, a.y + 0.01, -0.15, x1 - x0, 0.06, 0.03, SHUT_D)
		box((x0 + x1) / 2.0 - 0.06, a.y + 0.08, -0.135, 0.12, 0.05, 0.02, 0x6f6b62)
	feet.append(a.y - _gx((a.x + b.x) / 2.0))
	openings += 1

## the window: white aluminium, a blind down behind the glass, a white grille before it, a marble sill
func _ventana(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var z := -0.2
	box(a.x + 0.03, a.y + 0.03, z - 0.04, r.size.x - 0.06, r.size.y - 0.06, 0.02, BLIND)
	var y := a.y + 0.06
	while y < b.y - 0.05:
		box(a.x + 0.04, y, z - 0.022, r.size.x - 0.08, 0.01, 0.012, BLIND_D)
		y += 0.05
	for q in [[a.x, a.y, 0.06, r.size.y], [b.x - 0.06, a.y, 0.06, r.size.y], [a.x, a.y, r.size.x, 0.06], [a.x, b.y - 0.06, r.size.x, 0.06], [(a.x + b.x) / 2.0 - 0.025, a.y, 0.05, r.size.y]]:
		box(q[0], q[1], z, q[2], q[3], 0.05, WHITE)
	box(a.x - 0.06, a.y - 0.046, -0.02, r.size.x + 0.12, 0.05, 0.12, "marmol")
	grille(r, 0.13, WHITE)
	openings += 1

## the house door: two leaves of varnished wood in small square panels, a frame of marble, a marble step
func _puerta(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var g := _gx((a.x + b.x) / 2.0)
	door_frame(r.grow(-0.004), 0.13, 0.03, "marmol")
	box(a.x - 0.13, g - 0.4, -0.04, r.size.x + 0.26, a.y - g + 0.406, 0.34, "marmol")
	var mid := (a.x + b.x) / 2.0
	for leaf in [[a.x + 0.02, mid - 0.01], [mid + 0.01, b.x - 0.02]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, a.y, -0.24, x1 - x0, r.size.y - 0.02, 0.05, VARNISH_D)
		var cols := 2
		var rows := 8
		var pw := (x1 - x0 - 0.1) / cols
		var ph := (r.size.y - 0.2) / rows
		for i in range(cols):
			for j in range(rows):
				box(x0 + 0.05 + i * pw + 0.02, a.y + 0.1 + j * ph + 0.02, -0.19, pw - 0.04, ph - 0.04, 0.025, VARNISH)
		box(x1 - 0.2 if x0 < mid else x0 + 0.06, a.y + 1.0, -0.165, 0.14, 0.03, 0.03, 0x1e1e1e)
	box(mid - 0.02, a.y, -0.2, 0.04, r.size.y - 0.02, 0.03, VARNISH_D)
	feet.append(a.y - g)
	openings += 1

# ---------------- the floor above ----------------
func _alto() -> void:
	# the slab all along the front, faced with the tiles
	box(0.0, SLAB_Y, 0.0, _ln, SLAB_T, SLAB_OUT, "gres")
	# the wall: orange-red tile behind the balcony, the gallery's own back behind the gallery
	masonry(0.0, _ln, SLAB_Y + SLAB_T, EAVE_Y, [BAL_DOOR], [Rect2(0.0, SLAB_Y + SLAB_T, SPLIT, 0.3)], ORANGE, 0xa64a30)
	_puerta_balcon(BAL_DOOR)
	_baranda()
	_galeria()
	# the lamp by the balcony door, off
	box(0.72, 5.0, 0.0, 0.08, 0.14, 0.06, 0x2a2a2a)
	ball(Vector3(0.76, 5.12, 0.1), 0.06, 0xd8cfb0)

## the balcony door: aluminium frame, a light roller blind most of the way down, its box over it
func _puerta_balcon(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	box(a.x + 0.02, a.y + 0.02, -0.26, r.size.x - 0.04, r.size.y - 0.04, 0.02, DARK)
	var down := (r.size.y - 0.22) * 0.82
	box(a.x + 0.04, b.y - 0.2 - down, -0.2, r.size.x - 0.08, down, 0.02, BLIND)
	var y := b.y - 0.2 - down + 0.04
	while y < b.y - 0.22:
		box(a.x + 0.04, y, -0.182, r.size.x - 0.08, 0.01, 0.012, BLIND_D)
		y += 0.05
	box(a.x, b.y - 0.2, -0.22, r.size.x, 0.2, 0.06, BLIND_D)
	for q in [[a.x, a.y, 0.05, r.size.y - 0.2], [b.x - 0.05, a.y, 0.05, r.size.y - 0.2]]:
		box(q[0], q[1], -0.22, q[2], q[3], 0.05, WHITE)
	openings += 1

## the balcony's white railing: a top rail and a foot rail, upright bars, each with a little disc somewhere up it
func _baranda() -> void:
	var y0 := SLAB_Y + SLAB_T
	var top := 1.0
	var zf := SLAB_OUT - 0.05
	var x0 := 0.06
	var x1 := SPLIT - 0.02
	box(x0, y0 + top - 0.04, zf - 0.025, x1 - x0, 0.04, 0.05, WHITE)
	box(x0, y0 + 0.06, zf - 0.015, x1 - x0, 0.03, 0.03, WHITE)
	box(x0, y0 + top - 0.04, 0.0, 0.05, 0.04, zf, WHITE)
	box(x0, y0, zf - 0.025, 0.04, top, 0.04, WHITE)
	var n := int((x1 - x0) / 0.12)
	for i in range(1, n):
		var x := x0 + (x1 - x0) * i / n
		box(x - 0.009, y0 + 0.09, zf - 0.009, 0.018, top - 0.13, 0.018, WHITE)
		var dy := 0.3 + 0.13 * float(i % 4)
		drum(Vector3(x, y0 + dy, zf), 0.05, 0.05, 0.02, WHITE, 8)
	for k in range(1, 5):                   # the short side back to the wall
		var z := zf * k / 5.0
		box(x0 + 0.01, y0 + 0.09, z - 0.009, 0.018, top - 0.13, 0.018, WHITE)

## the glazed gallery: white aluminium, a corrugated panel below, four windows with slatted blinds, a band above
func _galeria() -> void:
	var y0 := SLAB_Y + SLAB_T
	var y1 := y0 + 0.95                       # the panel's top
	var y2 := EAVE_Y - 0.38                   # the windows' head
	var zf := SLAB_OUT - 0.04
	var x0 := SPLIT
	var x1 := _ln - 0.03
	# the panel, its ribs
	box(x0, y0, zf - 0.03, x1 - x0, y1 - y0, 0.03, WHITE)
	var x := x0 + 0.05
	while x < x1 - 0.03:
		box(x, y0 + 0.02, zf, 0.02, y1 - y0 - 0.04, 0.012, 0xd4d3cd)
		x += 0.07
	# the windows: glass, the blinds behind it, the frames
	var n := 4
	var w := (x1 - x0) / n
	box(x0 + 0.05, y1, zf - 0.09, x1 - x0 - 0.05, y2 - y1, 0.02, SLATS)
	var y := y1 + 0.05
	while y < y2 - 0.03:
		box(x0 + 0.03, y, zf - 0.072, x1 - x0 - 0.06, 0.012, 0.014, 0xbdb9ae)
		y += 0.045
	for i in range(n + 1):
		var fx := clampf(x0 + i * w - 0.03, x0, x1 - 0.06)
		box(fx, y1, zf - 0.03, 0.06, y2 - y1, 0.06, WHITE)
	box(x0, y1 - 0.03, zf - 0.03, x1 - x0, 0.07, 0.08, WHITE)
	box(x0, y2 - 0.03, zf - 0.03, x1 - x0, 0.06, 0.06, WHITE)
	# the band over the windows (the blinds' boxes), up to the soffit
	box(x0 + 0.05, y2 + 0.03, zf - 0.05, x1 - x0 - 0.05, EAVE_Y - y2 - 0.035, 0.05, 0xd8c79a)
	# its east side, on to the balcony: the same panel and window, square to the front
	box(x0, y0, 0.0, 0.05, EAVE_Y - y0 - 0.025, zf - 0.005, WHITE)
	box(x1, y0, 0.0, 0.025, EAVE_Y - y0 - 0.025, zf - 0.005, WHITE)
	openings += 1

# ---------------- the roof ----------------
## a range of tiles falling to the street from a ridge 3 m back, flat behind; a dark soffit under the eaves
func _tejado(lid: Array) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(lid)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, EAVE_Y - 0.02, a.y), Vector3(b.x, EAVE_Y - 0.02, b.y), Vector3(c.x, EAVE_Y - 0.02, c.y), 0x8f8a80, Vector3.UP)
	var y0 := EAVE_Y + 0.06
	var zb := -RANGE
	var yb := y0 + PITCH * (EAVE - zb)
	top_y = yb
	roof([Vector3(0.02, y0, EAVE), Vector3(_ln - 0.02, y0, EAVE), Vector3(_ln - 0.02, yb, zb), Vector3(0.02, yb, zb)])
	ridge(Vector3(0.02, yb, zb), Vector3(_ln - 0.02, yb, zb))
	var x := 0.05
	while x < _ln - 0.12:
		box(x, y0 - 0.06, EAVE - 0.06, 0.16, 0.09, 0.09, NOSE)
		x += 0.2
	box(0.0, EAVE_Y - 0.02, 0.0, _ln, 0.08, EAVE, SOFFIT)
	box(0.004, EAVE_Y - 0.04, EAVE - 0.03, _ln - 0.008, 0.085, 0.045, 0x7a7068)
	# the back wall up under the tiles and the two ends (over the yard and the neighbours)
	box(0.0, EAVE_Y - 0.02, zb - 0.05, _ln, yb - EAVE_Y + 0.02, 0.05, "medianera")
	for e in [[0.03, -1.0], [_ln - 0.03, 1.0]]:
		var ex: float = e[0]
		var a3 := Vector3(ex, EAVE_Y - 0.02, 0.0)
		var b3 := Vector3(ex, yb, zb)
		var c3 := Vector3(ex, EAVE_Y - 0.02, zb)
		var f3 := Vector3(ex, y0 + PITCH * EAVE, 0.0)
		quad(a3, c3, b3, f3, "medianera", Vector3(float(e[1]), 0, 0))
