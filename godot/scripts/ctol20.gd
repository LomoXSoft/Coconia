extends "res://scripts/obra.gd"
## The white house with blue trim of the Camino de Toledo (the user, 29 November 2026, on seeing Texturas's sheet of
## the street: "Esta casa tiene muchos detalles, se merece un esfuerzo extra aparte"), built by hand on Texturas's two
## houses of the map: ctol_20, the body of two floors set back behind a little front yard, and ctol_20g, its garage on
## the street beside the yard (both handed over as ["obra"] in casas_calles.gd); referencias/ctol_20/.
## From Street View, November 2024 (from the west, from the front and from the east):
##   - the garage, on the street: white, a door of white upright slats with its wicket in a frame painted blue, a foot
##     of red tiles, a letterbox; a skirt of pantiles over a thick blue band along its front and along its side on the
##     yard, where it has a little barred window and a black plate (left blank: the game copies no names);
##   - the yard: on the street a low wall of red clay tiles under a white coping, a white balustrade of turned
##     balusters on it, pillars of the same tiles with blue and brown tiles up their edges and blue caps (a white ball
##     on each of the two at the gate), a black iron gate with scrolls and a curved crest, two meter hatches; a floor of
##     red tiles, pots;
##   - the body of two floors at the back of the yard: a barred window in blue, a little white box, the door (blue
##     jambs, a curtain in blue and white stripes) in a surround of brown brick that ends in a point, a window behind a
##     wrought grille (rosettes, scrolls) with pots on its sill; above, windows framed in brown brick, their white blinds
##     down (one more over the garage's roof); eaves of pantiles over a thick blue band;
##   - east of it, a low body: a white wall under a strip of pantiles with a blue edge, three black iron cut-outs on
##     it: a windmill, Don Quixote on his horse with his lance, Sancho on his donkey.
## No house number, no name on the plate.
##
## Frame: ctol_20's own -- origin where the garage's side meets the back of the yard, +x along the two-floor front
## (east), +z out towards the street; y = 0 the ground before the house door. The game's ground falls 0.35 m from the
## back of the yard to the street and 0.2 m along it: the yard's floor follows it, and so does each stretch of wall.

const HOUSE := "ctol_20"
const GARAGE := "ctol_20g"
const TOP := 6.0                    # the eaves of the body of two floors
const RIDGE := 7.3
const XE := 4.4                     # where that body's front ends and the low one's begins
const LOW := 3.05                   # the low body's wall, under its blue edge
const BLUE := 0x2450b4
const PLASTER := 0xf4f2ec
const NEXT_DOOR := Vector2(-624.21, -409.53)      # the corner of the next house east (ctol_18) on the street: the yard's east end
const NEXT_BACK := Vector2(-619.3, -424.85)       # where that house's west wall ends, behind this one
const NEXT_EAVES := 17.36 + 6.2                   # that wall's top (the map's base and height of ctol_18)

var door: Vector2                   # before the gate, on the map (the self-test)
var openings := 0
var balusters := 0
var figures := 0
var gate_mid := 0.0                 # the gate's middle along the yard's wall
var _gw: Vector2                    # the garage's front on the street: its west end...
var _ge: Vector2                    # ...and its east end, where the yard's wall begins
var _ye: Vector2                    # the yard's east end on the street

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"baldosa":          # the red clay tiles of the yard's wall and pillars, some 15 cm a piece
			m = _tiles(0.15, Color(0.74, 0.37, 0.23), 7)
		"suelo":            # the yard's floor: bigger ones, a little paler
			m = _tiles(0.3, Color(0.72, 0.4, 0.27), 3)
		"ladrillo":         # the brown facing brick round the door and the windows above
			m = Tex.mat("brick_wall_003@0.9", Color(0.8, 0.8, 0.84))
		"medianera":        # the next house's side wall on the yard, in that house's own warm cream
			m = Tex.mat("painted_plaster_wall", Parts.col(0xe2caa2))
		"rayas":            # the door's curtain: blue and white stripes
			var img := Image.create(64, 8, false, Image.FORMAT_RGB8)
			for x in range(64):
				var fold := 0.88 + 0.12 * sin(x / 64.0 * TAU * 4.0)
				var col: Color = Color(0.2, 0.34, 0.72) if (x / 4) % 2 == 0 else Color(0.95, 0.95, 0.93)
				for y in range(8):
					img.set_pixel(x, y, col * fold)
			var sm := StandardMaterial3D.new()
			sm.albedo_texture = ImageTexture.create_from_image(img)
			sm.roughness = 0.95
			m = sm
		_:
			return super(key)
	_mats[key] = m
	return m

## square clay tiles `size` across with a pale joint, each a little different from the next
func _tiles(size: float, base: Color, seed_n: int) -> StandardMaterial3D:
	var n := 4                                                        # (tiles across the picture)
	var px := 24
	var img := Image.create(n * px, n * px, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_n
	for ty in range(n):
		for tx in range(n):
			var col: Color = base * rng.randf_range(0.9, 1.08)
			for y in range(px):
				for x in range(px):
					var edge: bool = x == 0 or y == 0
					img.set_pixel(tx * px + x, ty * px + y, Color(0.8, 0.72, 0.62) if edge else col)
	img.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.uv1_triplanar = true
	sm.uv1_scale = Vector3.ONE / (size * n)
	sm.roughness = 0.8
	return sm

func build(world, hd: Dictionary, hg: Dictionary) -> void:
	W = world
	var o := Vector2(hd["o"][0], hd["o"][1])
	var u := Vector2(hd["u"][0], hd["u"][1])
	var out := Vector2(-u.y, u.x)
	level = MapData.height(o + u * 1.75 + out * 0.3)
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(o.x, level, o.y))
	W.add_child(self)
	var ring := _ring(hd)
	var gring := _ring(hg)
	# the body's four corners: the two on the yard, the two at the back
	ring.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y > b.y)
	var fw: Vector2 = ring[0] if ring[0].x < ring[1].x else ring[1]
	var fe: Vector2 = ring[1] if ring[0].x < ring[1].x else ring[0]
	var bw: Vector2 = ring[2] if ring[2].x < ring[3].x else ring[3]
	var be: Vector2 = ring[3] if ring[2].x < ring[3].x else ring[2]
	var go := Vector2(hg["o"][0], hg["o"][1])
	var gu := Vector2(hg["u"][0], hg["u"][1])
	_gw = _here(go)
	_ge = _here(go + gu * float(hg["len"]))
	_ye = _here(NEXT_DOOR)
	var zb: float = lerpf(bw.y, be.y, (XE - bw.x) / (be.x - bw.x))             # the back wall where the two bodies meet
	var tall: Array = [fw, Vector2(XE, 0.0), Vector2(XE, zb), bw]
	var low: Array = [Vector2(XE, 0.0), fe, be, Vector2(XE, zb)]
	_front(fw.x)
	_tall_body(tall)
	_low_body(low)
	_garage(fw)
	_yard(fe.x)
	_street_wall()
	# the next house's west wall, which the map takes for hidden behind this plot's outline (it was a hole over the
	# yard and the low body, the brick of the house beyond showing through): up to its eaves, where its gable begins
	_plain(_here(NEXT_BACK), _ye, -2.0, NEXT_EAVES - level, "medianera")
	home()
	_commit()
	_prism(tall, -2.0, TOP)
	_prism(low, -2.0, LOW + 0.4)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(gring)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, 3.3)

## a house of the map's outline, in this frame
func _ring(h: Dictionary) -> Array:
	var raw: Array = h["pieces"][0]["ring"]
	var ring: Array = []
	for i in range(0, raw.size(), 2):
		ring.append(_here(Vector2(float(raw[i]), float(raw[i + 1]))))
	return ring

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## how high the ground is under a spot of the wall being built (x along it, z out of it), over y = 0
func _under(x: float, z: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0, z)
	return ground(p.x, p.z)

# ---------------- the body of two floors: its front on the yard ----------------
func _front(x_west: float) -> void:
	home()
	var win_a := Rect2(0.12, 1.0, 0.75, 1.1)           # the barred window by the garage
	var dr := Rect2(1.3, 0.0, 0.9, 2.15)               # the door
	var win_b := Rect2(2.8, 0.95, 1.05, 1.1)           # the window behind the wrought grille
	var up_g := Rect2(-2.6, 3.6, 1.4, 1.2)             # above: the one over the garage's roof...
	var up_a := Rect2(1.2, 3.6, 0.9, 1.2)              # ...over the door...
	var up_b := Rect2(2.75, 3.6, 1.1, 1.2)             # ...and over the wrought grille
	var split := 3.3                                   # (below this the wall west of the yard is inside the garage)
	masonry(0.0, XE, -0.8, split, [win_a, dr, win_b], [], "white")
	masonry(x_west, XE, split, TOP, [up_g, up_a, up_b], [], "white")
	# the barred window in blue, its sill
	window(win_a, BLUE, 0x26323c, 1)
	_blue_reveal(win_a)
	_reja(win_a, 0.13, false)
	box(win_a.position.x - 0.05, win_a.position.y - 0.05, 0.0, win_a.size.x + 0.1, 0.05, 0.1, PLASTER)
	openings += 1
	box(0.95, 1.5, 0.0, 0.14, 0.2, 0.07, 0xecebe6)                          # the little white box between window and door
	# the door: blue jambs, the blue leaf ajar behind a curtain in stripes; its surround of brown brick, ending in a point
	box(dr.position.x, 0.0, -DEEP - 0.5, dr.size.x, dr.size.y, 0.02, 0x20242c)
	for x in [dr.position.x, dr.end.x - 0.07]:
		box(x, 0.0, -DEEP + 0.02, 0.07, dr.size.y, DEEP - 0.03, BLUE)
	box(dr.position.x, dr.end.y - 0.07, -DEEP + 0.02, dr.size.x, 0.07, DEEP - 0.03, BLUE)
	box(dr.position.x + 0.5, 0.02, -DEEP + 0.03, dr.size.x - 0.57, dr.size.y - 0.1, 0.04, BLUE)       # (the leaf)
	_curtain(Rect2(dr.position.x + 0.08, 0.06, 0.5, dr.size.y - 0.16), -DEEP + 0.16, "rayas")
	box(dr.position.x + 0.07, -0.2, -DEEP, dr.size.x - 0.14, 0.215, DEEP + 0.06, 0xb9b3a8)                            # (its step)
	var sw := 0.17
	var proud := 0.035
	box(dr.position.x - sw, -0.3, 0.0, sw, dr.end.y + 0.3, proud, "ladrillo")
	box(dr.end.x, -0.3, 0.0, sw, dr.end.y + 0.3, proud, "ladrillo")
	box(dr.position.x - sw, dr.end.y, 0.0, dr.size.x + 2.0 * sw, 0.2, proud, "ladrillo")
	slab(PackedVector2Array([Vector2(dr.position.x - sw, dr.end.y + 0.2), Vector2(dr.end.x + sw, dr.end.y + 0.2),
		Vector2((dr.position.x + dr.end.x) / 2.0, dr.end.y + 0.55)]), proud, proud, "ladrillo")
	openings += 1
	# the window behind its wrought grille, pots on its sill
	window(win_b, BLUE, 0x26323c, 1)
	_blue_reveal(win_b)
	_reja(win_b, 0.15, true)
	box(win_b.position.x - 0.06, win_b.position.y - 0.075, 0.0, win_b.size.x + 0.12, 0.075, 0.2, PLASTER)
	_pot(Vector3(win_b.position.x + 0.28, win_b.position.y, 0.1), 0.07, 0x3f7a3a)
	_pot(Vector3(win_b.end.x - 0.26, win_b.position.y, 0.1), 0.075, 0x8a3a52)
	openings += 1
	# above: frames of brown brick, white blinds down
	for r: Rect2 in [up_g, up_a, up_b]:
		var fr := 0.16
		box(r.position.x - fr, r.position.y - fr, 0.0, fr, r.size.y + 2.0 * fr, proud, "ladrillo")
		box(r.end.x, r.position.y - fr, 0.0, fr, r.size.y + 2.0 * fr, proud, "ladrillo")
		box(r.position.x, r.end.y, 0.0, r.size.x, fr, proud, "ladrillo")
		box(r.position.x, r.position.y - fr, 0.0, r.size.x, fr, proud + 0.02, "ladrillo")
		window(r, 0xe8e6e0, 0x26323c, 0)
		_blind(r, 0xf1eee6)
		openings += 1
	# the eaves: a thick blue band, the tiles over it
	box(x_west, TOP - 0.3, 0.0, XE - x_west, 0.3, 0.16, BLUE)
	box(x_west, TOP - 0.36, 0.0, XE - x_west, 0.06, 0.06, BLUE)
	yard.append(spot(0.0, 0.2))
	yard.append(spot(XE, 0.2))

## the rest of that body: its sides and back in plain white, its roof of tiles
func _tall_body(poly: Array) -> void:
	ring_walls(poly, -1.5, TOP, "white", [0])
	var fw: Vector2 = poly[0]
	var bw: Vector2 = poly[3]
	var zb: float = (poly[2] as Vector2).y
	var zr := -4.0
	var xr: float = lerpf(fw.x, bw.x, zr / bw.y)                                  # the west side under the ridge
	var out := 0.45
	roof([Vector3(fw.x, TOP - 0.02, out), Vector3(XE, TOP - 0.02, out), Vector3(XE, RIDGE, zr), Vector3(xr, RIDGE, zr)])
	roof([Vector3(xr, RIDGE, zr), Vector3(XE, RIDGE, zr), Vector3(XE, TOP - 0.2, zb), Vector3(bw.x, TOP - 0.2, bw.y)])
	ridge(Vector3(xr, RIDGE, zr), Vector3(XE, RIDGE, zr))
	tri(Vector3(fw.x + 0.025, TOP - 0.05, 0.0), Vector3(xr + 0.025, RIDGE, zr), Vector3(bw.x + 0.025, TOP - 0.2, bw.y), "white", Vector3(-1, 0, 0))
	tri(Vector3(XE - 0.025, TOP - 0.05, 0.0), Vector3(XE - 0.025, RIDGE, zr), Vector3(XE - 0.025, TOP - 0.2, zb), "white", Vector3(1, 0, 0))

# ---------------- the low body east of it: the wall of the three iron figures ----------------
func _low_body(poly: Array) -> void:
	var fe: Vector2 = poly[1]
	var be: Vector2 = poly[2]
	var zb: float = (poly[3] as Vector2).y
	var z0 := 0.12                                       # (its front stands a little before the other's)
	var x1: float = fe.x - 0.03
	var ln := face(Vector2(XE, z0), Vector2(x1, z0))
	masonry(0.0, ln, -0.9, LOW, [], [], "white")
	box(0.0, LOW, 0.0, ln, 0.14, 0.07, BLUE)             # the blue edge under its tiles
	# the three cut-outs of black iron, a finger off the wall
	for fig in [[0.55, 1.6, _windmill], [1.4, 1.55, _quixote], [2.25, 1.58, _sancho]]:
		var keep := _xf                                   # (each a third bigger than drawn, about its own foot)
		_xf = _xf * Transform3D(Basis.from_scale(Vector3(1.3, 1.3, 1.0)), Vector3(fig[0], fig[1], 0.0))
		(fig[2] as Callable).call(0.0, 0.0)
		_xf = keep
	home()
	_plain(Vector2(XE, 0.0), Vector2(XE, z0), -0.9, LOW + 0.14, "white")
	var eave := LOW + 0.14
	roof([Vector3(XE, eave, z0 + 0.3), Vector3(x1, eave, z0 + 0.3), Vector3(x1, eave + 0.75, -2.2), Vector3(XE, eave + 0.75, -2.2)])
	roof([Vector3(XE, eave + 0.75, -2.2), Vector3(x1, eave + 0.75, -2.2), Vector3(be.x - 0.03, eave + 0.3, be.y), Vector3(XE, eave + 0.3, zb)])
	ring_walls(poly, -1.5, eave + 0.3, "white", [0, 1, 3])
	yard.append(spot(x1, 0.2))

## the windmill: a tapering tower under a pointed cap, its four sails
func _windmill(x: float, y: float) -> void:
	var z := 0.03
	var d := 0.012
	slab(PackedVector2Array([Vector2(x - 0.09, y), Vector2(x + 0.09, y), Vector2(x + 0.065, y + 0.26), Vector2(x - 0.065, y + 0.26)]), z, d, IRON)
	slab(PackedVector2Array([Vector2(x - 0.08, y + 0.26), Vector2(x + 0.08, y + 0.26), Vector2(x, y + 0.36)]), z, d, IRON)
	var hub := Vector3(x, y + 0.27, z + 0.012)
	for k in range(4):
		var a := PI / 4.0 + k * PI / 2.0
		var dir := Vector3(cos(a), sin(a), 0)
		var side := Vector3(-sin(a), cos(a), 0)
		bar(hub, hub + dir * 0.24, 0.012, 0.012, IRON)
		bar(hub + dir * 0.07 + side * 0.03, hub + dir * 0.24 + side * 0.03, 0.05, 0.008, IRON, a)
	figures += 1

## Don Quixote on Rocinante, his lance up: a thin horse, a thin rider under his basin of a helmet
func _quixote(x: float, y: float) -> void:
	var z := 0.03
	var d := 0.012
	slab(oval(x, y + 0.2, 0.15, 0.045, 12), z, d, IRON)                                               # the horse's body
	for leg in [[-0.12, -0.14], [-0.08, -0.1], [0.09, 0.07], [0.13, 0.15]]:
		bar(Vector3(x + leg[0], y + 0.18, z), Vector3(x + leg[1], y, z), 0.016, d, IRON)
	bar(Vector3(x + 0.12, y + 0.21, z), Vector3(x + 0.2, y + 0.33, z), 0.04, d, IRON)                # its neck...
	slab(oval(x + 0.225, y + 0.33, 0.045, 0.022, 8), z, d, IRON)                                     # ...and long head
	bar(Vector3(x - 0.14, y + 0.21, z), Vector3(x - 0.19, y + 0.1, z), 0.012, d, IRON)               # its tail
	bar(Vector3(x - 0.01, y + 0.22, z), Vector3(x + 0.0, y + 0.42, z), 0.035, d, IRON)               # the knight: his body...
	slab(oval(x + 0.005, y + 0.455, 0.026, 0.03, 8), z, d, IRON)                                     # ...his head...
	bar(Vector3(x - 0.04, y + 0.485, z), Vector3(x + 0.05, y + 0.485, z), 0.012, d, IRON)            # ...the basin's brim
	bar(Vector3(x + 0.0, y + 0.22, z), Vector3(x + 0.035, y + 0.09, z), 0.018, d, IRON)              # his leg
	bar(Vector3(x + 0.07, y + 0.12, z + 0.006), Vector3(x + 0.09, y + 0.66, z + 0.006), 0.01, d, IRON)   # the lance
	slab(oval(x - 0.035, y + 0.33, 0.035, 0.045, 8), z + 0.004, d, IRON)                              # his shield
	figures += 1

## Sancho on his donkey: a round rider, a little beast with long ears
func _sancho(x: float, y: float) -> void:
	var z := 0.03
	var d := 0.012
	slab(oval(x, y + 0.15, 0.12, 0.05, 12), z, d, IRON)
	for leg in [[-0.09, -0.1], [-0.06, -0.07], [0.07, 0.06], [0.1, 0.11]]:
		bar(Vector3(x + leg[0], y + 0.13, z), Vector3(x + leg[1], y, z), 0.016, d, IRON)
	bar(Vector3(x + 0.09, y + 0.16, z), Vector3(x + 0.15, y + 0.23, z), 0.04, d, IRON)
	slab(oval(x + 0.17, y + 0.225, 0.04, 0.022, 8), z, d, IRON)
	for ear in [0.0, 0.025]:
		bar(Vector3(x + 0.145 + ear, y + 0.24, z), Vector3(x + 0.135 + ear, y + 0.31, z), 0.012, d, IRON)
	bar(Vector3(x - 0.11, y + 0.16, z), Vector3(x - 0.14, y + 0.08, z), 0.012, d, IRON)
	slab(oval(x - 0.005, y + 0.26, 0.055, 0.07, 10), z, d, IRON)                                      # the squire: round...
	slab(oval(x + 0.0, y + 0.355, 0.028, 0.028, 8), z, d, IRON)
	bar(Vector3(x - 0.05, y + 0.385, z), Vector3(x + 0.05, y + 0.385, z), 0.012, d, IRON)            # ...under a wide hat
	bar(Vector3(x - 0.03, y + 0.39, z), Vector3(x + 0.03, y + 0.39, z), 0.03, d, IRON)
	bar(Vector3(x + 0.01, y + 0.2, z), Vector3(x + 0.03, y + 0.08, z), 0.02, d, IRON)
	figures += 1

# ---------------- the garage, on the street ----------------
func _garage(back_west: Vector2) -> void:
	var ln := face(_gw, _ge)
	var gy: float = _under(ln / 2.0, 0.3)                # the pavement before its door
	var wall_top := gy + 2.95
	var dr := Rect2(0.42, gy, 2.3, 2.35)
	masonry(0.0, ln, gy - 0.7, wall_top, [dr], [], "white")
	# its door: white upright slats, the wicket's outline, a handle; the frame painted blue round it
	var dz := -0.13
	box(dr.position.x, dr.position.y, dz - 0.04, dr.size.x, dr.size.y, 0.04, 0xf1f1ed)
	for i in range(1, int(dr.size.x / 0.115)):
		box(dr.position.x + i * 0.115, dr.position.y + 0.03, dz, 0.007, dr.size.y - 0.06, 0.012, 0xc9c9c4)
	var wk := Rect2(dr.end.x - 1.0, dr.position.y + 0.04, 0.86, 2.0)
	for q in [[wk.position.x, wk.position.y, 0.014, wk.size.y], [wk.end.x, wk.position.y, 0.014, wk.size.y], [wk.position.x, wk.end.y, wk.size.x + 0.014, 0.014]]:
		box(q[0], q[1], dz, q[2], q[3], 0.016, 0x9a9a96)
	box(wk.position.x + 0.07, dr.position.y + 1.0, dz, 0.03, 0.13, 0.035, 0x2a2a2c)
	for q in [[dr.position.x - 0.1, gy, 0.1, dr.size.y + 0.1], [dr.end.x, gy, 0.1, dr.size.y + 0.1], [dr.position.x, dr.end.y, dr.size.x, 0.1]]:
		box(q[0], q[1], 0.0, q[2], q[3], 0.012, BLUE)
	for x in [dr.position.x, dr.end.x - 0.035]:                                  # (the reveal, blue too)
		box(x, gy, dz, 0.035, dr.size.y, -dz - 0.004, BLUE)
	box(dr.position.x, dr.end.y - 0.035, dz, dr.size.x, 0.035, -dz - 0.004, BLUE)
	# a foot of red tiles at each side of it
	box(0.0, gy - 0.5, 0.0, dr.position.x - 0.1, 0.95, 0.02, "baldosa")
	box(dr.end.x + 0.1, gy - 0.5, 0.0, ln - dr.end.x - 0.1, 0.95, 0.02, "baldosa")
	# the letterbox and a little white box by the yard's corner
	box(dr.end.x + 0.16, gy + 1.05, 0.0, 0.2, 0.3, 0.09, 0x1c1c1e)
	box(dr.end.x + 0.19, gy + 1.27, 0.09, 0.14, 0.02, 0.012, 0x55555a)
	box(dr.end.x + 0.14, gy + 2.45, 0.0, 0.16, 0.2, 0.07, 0xecebe6)
	box(0.0, wall_top, 0.0, ln + 0.1, 0.25, 0.1, BLUE)                           # the thick blue band under the tiles
	openings += 1
	yard.append(spot(_gw.x, _gw.y + 0.1))
	# its side on the yard: a little barred window in blue, the black plate (blank)
	var ln2 := face(_ge, Vector2.ZERO)
	var win := Rect2(2.0, gy + 1.3, 0.6, 0.8)
	masonry(0.0, ln2, gy - 0.7, wall_top, [win], [], "white")
	window(win, BLUE, 0x26323c, 1)
	_blue_reveal(win)
	_reja(win, 0.12, false)
	slab(oval(1.05, gy + 2.0, 0.34, 0.12, 14), 0.035, 0.02, 0x161618)
	for x in [0.8, 1.3]:
		box(x - 0.015, gy + 1.99, 0.0, 0.03, 0.03, 0.02, 0x161618)
	box(0.0, wall_top, 0.0, ln2, 0.25, 0.1, BLUE)
	openings += 1
	home()
	# the skirt of pantiles round its flat roof, along the street and along the yard
	var nf: Vector2 = (_ge - _gw).normalized()
	nf = Vector2(-nf.y, nf.x)                             # out of its front
	var ne := Vector2(1, 0)                              # out of its side
	var eave_y := wall_top + 0.25
	var top_y := eave_y + 0.34
	var o := 0.32
	var i := 0.3
	var e_w: Vector2 = _gw + nf * o
	var e_c: Vector2 = _ge + nf * o + ne * o
	var e_b := Vector2(o, 0.02)
	var t_w: Vector2 = _gw - nf * i
	var t_c: Vector2 = _ge - nf * i - ne * i
	var t_b := Vector2(-i, 0.02)
	roof([_v(e_w, eave_y), _v(e_c, eave_y), _v(t_c, top_y), _v(t_w, top_y)])
	roof([_v(e_c, eave_y), _v(e_b, eave_y), _v(t_b, top_y), _v(t_c, top_y)])
	bar(_v(e_c, eave_y + 0.03), _v(t_c, top_y + 0.03), 0.16, 0.07, ridge_hex)
	flat(PackedVector2Array([t_w, t_c, t_b, Vector2(back_west.x + 0.03, 0.02)]), top_y - 0.04, 0x9a968e)
	tri(_v(e_w, eave_y), _v(t_w, top_y), _v(t_w, eave_y), "white", Vector3(-1, 0, 0))

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

# ---------------- the yard: its floor, its pots ----------------
func _yard(x_east: float) -> void:
	home()
	var nx := 5
	var nz := 3
	var x1: float = minf(x_east, _ye.x) - 0.03
	for ix in range(nx):
		for iz in range(nz):
			var c: Array = []
			for q in [[ix, iz], [ix + 1, iz], [ix + 1, iz + 1], [ix, iz + 1]]:
				var x: float = lerpf(0.0, x1, float(q[0]) / nx)
				var zf: float = lerpf(_ge.y, _ye.y, x / _ye.x) - 0.1          # (the street's wall stands over its edge)
				var z: float = lerpf(0.0, zf, float(q[1]) / nz)
				c.append(Vector3(x, ground(x, z) + 0.03, z))
			quad(c[0], c[3], c[2], c[1], "suelo", Vector3.UP)
	pieces += 1
	# pots along the walls
	for q in [[0.35, 1.5, 0.16, 0x3f7a3a], [0.3, 2.6, 0.13, 0x4a8a40], [4.75, 0.5, 0.15, 0x3f7a3a], [6.6, 0.55, 0.17, 0x8a3a52], [6.9, 2.4, 0.14, 0x4a8a40]]:
		_pot(Vector3(q[0], ground(q[0], q[1]) + 0.03, q[1]), q[2], q[3])

## a clay pot with something growing in it
func _pot(foot: Vector3, r: float, green: int) -> void:
	drum(foot, r * 0.7, r, r * 1.5, 0xa85a38, 8)
	ball(foot + Vector3(0, r * 2.3, 0), r * 1.25, green, 0.9, 8, 5)

# ---------------- the yard's wall on the street ----------------
func _street_wall() -> void:
	var ln := face(_ge, _ye)
	var thick := 0.24
	var pil := [[0.01, 0.35, false], [3.45, 0.4, true], [4.65, 0.4, true], [ln - 0.36, 0.36, false]]      # [x, width, a ball on it]
	gate_mid = 4.25
	door = spot(_ge.x + (_ye.x - _ge.x) * gate_mid / ln, lerpf(_ge.y, _ye.y, gate_mid / ln) + 1.2)
	for st in [[0.36, 3.45], [5.05, ln - 0.36]]:
		var x0: float = st[0]
		var x1: float = st[1]
		var g: float = _under((x0 + x1) / 2.0, 0.3)
		var top: float = g + 0.5
		box(x0, g - 0.6, -thick, x1 - x0, top - g + 0.6, thick, "baldosa")
		box(x0, top, -thick - 0.03, x1 - x0, 0.07, thick + 0.06, PLASTER)               # the white coping...
		var n := int(round((x1 - x0) / 0.2))
		for k in range(n):
			_baluster(Vector3(x0 + (x1 - x0) * (k + 0.5) / n, top + 0.07, -thick / 2.0), 0.5)
		box(x0, top + 0.57, -thick - 0.02, x1 - x0, 0.09, thick + 0.04, PLASTER)        # ...and the rail on the balusters
	# the two meter hatches in the west stretch
	var gh: float = _under(1.6, 0.3)
	box(1.25, gh + 0.1, 0.0, 0.3, 0.26, 0.012, 0xd9d2bd)
	box(1.75, gh + 0.08, 0.0, 0.38, 0.3, 0.012, 0xd9d2bd)
	# the pillars: the same tiles, blue and brown tiles up their edges, a blue cap; a white ball on the gate's two
	for p in pil:
		var x: float = p[0]
		var wd: float = p[1]
		var g: float = _under(x + wd / 2.0, 0.3)
		var tall: float = 1.42 + (0.0 if p[2] else -0.08)
		box(x, g - 0.6, -thick - 0.06, wd, tall + 0.6, thick + 0.12, "baldosa")
		var rows := int(tall / 0.095)
		for r in range(rows):
			for ex in [x, x + wd - 0.05]:
				box(ex, g + 0.02 + r * 0.095, 0.06, 0.05, 0.085, 0.012, BLUE if r % 2 == 0 else 0x8a5a2c)
		box(x - 0.03, g + tall, -thick - 0.09, wd + 0.06, 0.05, thick + 0.18, BLUE)
		if p[2]:
			drum(Vector3(x + wd / 2.0, g + tall + 0.05, -thick / 2.0), 0.07, 0.045, 0.07, PLASTER, 10)
			ball(Vector3(x + wd / 2.0, g + tall + 0.05 + 0.07 + 0.105, -thick / 2.0), 0.115, PLASTER, 1.0, 12, 7)
		yard.append(spot(lerpf(_ge.x, _ye.x, (x + wd / 2.0) / ln), lerpf(_ge.y, _ye.y, (x + wd / 2.0) / ln)))
	_gate(3.85, 4.65, -thick / 2.0)
	# nobody gets into the yard: its wall and gate stop you, the balustrade too
	var a: Vector3 = _xf * Vector3(0, -1.0, -thick - 0.06)
	var b: Vector3 = _xf * Vector3(ln, -1.0, -thick - 0.06)
	var c: Vector3 = _xf * Vector3(ln, -1.0, 0.06)
	var d: Vector3 = _xf * Vector3(0, -1.0, 0.06)
	_hull([a, b, c, d, a + Vector3(0, 3.4, 0), b + Vector3(0, 3.4, 0), c + Vector3(0, 3.4, 0), d + Vector3(0, 3.4, 0)])
	home()

## a turned baluster, white: a square foot, a belly, a neck, a square head
func _baluster(foot: Vector3, tall: float) -> void:
	var k := tall / 0.5
	cbox(foot + Vector3(0, 0.02 * k, 0), Vector3(0.1, 0.04 * k, 0.1), PLASTER)
	drum(foot + Vector3(0, 0.04 * k, 0), 0.03, 0.055, 0.1 * k, PLASTER, 8)
	drum(foot + Vector3(0, 0.14 * k, 0), 0.055, 0.03, 0.13 * k, PLASTER, 8)
	drum(foot + Vector3(0, 0.27 * k, 0), 0.03, 0.024, 0.1 * k, PLASTER, 8)
	drum(foot + Vector3(0, 0.37 * k, 0), 0.024, 0.045, 0.09 * k, PLASTER, 8)
	cbox(foot + Vector3(0, 0.48 * k, 0), Vector3(0.1, 0.04 * k, 0.1), PLASTER)
	balusters += 1

## the black iron gate, shut: its frame, its bars, scrolls half way up, a curved crest with a point
func _gate(x0: float, x1: float, z: float) -> void:
	var g: float = _under((x0 + x1) / 2.0, 0.3)
	box(x0, g - 0.4, z - 0.12, x1 - x0, 0.46, 0.24, "baldosa")                     # its step
	var y0 := g + 0.1
	var y1 := g + 1.3
	var a := x0 + 0.03
	var b := x1 - 0.03
	for x in [a, b]:
		bar(Vector3(x, y0, z), Vector3(x, y1, z), 0.03, 0.03, IRON)
	for y in [y0 + 0.02, y0 + 0.55, y1 - 0.02]:
		bar(Vector3(a, y, z), Vector3(b, y, z), 0.025, 0.025, IRON)
	var n := 6
	for k in range(1, n):
		var x: float = lerpf(a, b, float(k) / n)
		bar(Vector3(x, y0, z), Vector3(x, y1, z), 0.014, 0.014, IRON)
	for k in range(n):                                                               # (scrolls between the bars)
		var x: float = lerpf(a, b, (k + 0.5) / n)
		_curl(Vector3(x, y0 + 0.7, z), 0.045)
	# the crest: an arch of flat iron rising to the middle, a scroll under each half, a point on top
	var steps := 8
	var mid := (a + b) / 2.0
	for k in range(steps):
		var t0 := float(k) / steps
		var t1 := float(k + 1) / steps
		bar(Vector3(lerpf(a, b, t0), y1 + 0.26 * sin(PI * t0), z), Vector3(lerpf(a, b, t1), y1 + 0.26 * sin(PI * t1), z), 0.02, 0.02, IRON)
	_curl(Vector3(mid - 0.14, y1 + 0.1, z), 0.065)
	_curl(Vector3(mid + 0.14, y1 + 0.1, z), 0.065)
	bar(Vector3(mid, y1, z), Vector3(mid, y1 + 0.4, z), 0.016, 0.016, IRON)
	openings += 1

## a scroll of iron: a ring of flat bar, upright, facing out
func _curl(mid: Vector3, r: float, n := 8) -> void:
	for k in range(n):
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		bar(mid + Vector3(cos(a0), sin(a0), 0) * r, mid + Vector3(cos(a1), sin(a1), 0) * r, 0.012, 0.012, IRON)

## An iron grille before a window, a crest of scrolls over it; `wrought`: rosettes across its middle and scrolls in
## its corners (the one by the door)
func _reja(r: Rect2, out: float, wrought: bool) -> void:
	grille(r, out)
	var mid: float = (r.position.x + r.end.x) / 2.0
	var y1: float = r.end.y + 0.05
	var z := out
	_curl(Vector3(mid - 0.09, y1 + 0.06, z), 0.055)
	_curl(Vector3(mid + 0.09, y1 + 0.06, z), 0.055)
	bar(Vector3(mid, y1, z), Vector3(mid, y1 + 0.2, z), 0.014, 0.014, IRON)
	if not wrought:
		return
	var n := 4
	var ym: float = r.position.y + r.size.y * 0.52
	for k in range(n):
		var x: float = lerpf(r.position.x, r.end.x, (k + 0.5) / n)
		_curl(Vector3(x, ym, z + 0.012), 0.075)
		bar(Vector3(x - 0.05, ym, z + 0.012), Vector3(x + 0.05, ym, z + 0.012), 0.012, 0.012, IRON)
		bar(Vector3(x, ym - 0.05, z + 0.012), Vector3(x, ym + 0.05, z + 0.012), 0.012, 0.012, IRON)
	for q in [[r.position.x + 0.08, r.end.y - 0.1], [r.end.x - 0.08, r.end.y - 0.1], [r.position.x + 0.08, r.position.y + 0.1], [r.end.x - 0.08, r.position.y + 0.1]]:
		_curl(Vector3(q[0], q[1], z + 0.012), 0.05)

## the sides, top and sill of a window's hole painted blue
func _blue_reveal(r: Rect2) -> void:
	var d := DEEP - 0.1
	for x in [r.position.x, r.end.x - 0.012]:
		box(x, r.position.y, -d, 0.012, r.size.y, d - 0.004, BLUE)
	for y in [r.position.y, r.end.y - 0.012]:
		box(r.position.x + 0.012, y, -d, r.size.x - 0.024, 0.012, d - 0.004, BLUE)

## a curtain in folds hanging in an opening at depth z: a few panels set at angles
func _curtain(r: Rect2, z: float, key) -> void:
	var n := maxi(4, int(r.size.x / 0.1))
	for i in range(n):
		var a := r.position.x + r.size.x * i / n
		var b := r.position.x + r.size.x * (i + 1) / n
		var za := z + (0.03 if i % 2 == 0 else -0.01)
		var zb := z + (-0.01 if i % 2 == 0 else 0.03)
		quad(Vector3(a, r.position.y, za), Vector3(b, r.position.y, zb), Vector3(b, r.end.y, zb), Vector3(a, r.end.y, za), key, Vector3(0, 0, 1),
			[Vector2(float(i) / n, 1), Vector2(float(i + 1) / n, 1), Vector2(float(i + 1) / n, 0), Vector2(float(i) / n, 0)])
	pieces += 1

## a roller blind let down to the sill in a window, in flat colour with its slats: just outside its glass and frame
func _blind(r: Rect2, col: int) -> void:
	var z := -0.09
	var a := Vector2(r.position.x + 0.035, r.position.y)
	var b := Vector2(r.end.x - 0.035, r.end.y)
	box(a.x, a.y, z, b.x - a.x, b.y - a.y, 0.02, col)
	var slat: int = Color.hex((col << 8) | 0xff).darkened(0.14).to_rgba32() >> 8
	for i in range(1, int((b.y - a.y) / 0.06)):
		box(a.x, b.y - i * 0.06, z + 0.02, b.x - a.x, 0.01, 0.012, slat)
	for x in [r.position.x, r.end.x - 0.035]:
		box(x, r.position.y, z - 0.01, 0.035, r.size.y, 0.035, 0xe0ded8)
