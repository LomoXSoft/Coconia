extends "res://scripts/obra.gd"
## The tall house of the pedestrian Calle Real, west side, next after the drugstore "Garra" going north (the user,
## 29 November 2026: "Vamos a ponernos con el tramo peatonal de la calle real ... Iremos elemento por elemento, uno a
## uno, y con atención al detalle"; 30 November: "Vamos a terminar este lado de la calle"). Element 15.
## Texturas's house real_17 (built in 1969 by the Catastro), handed over to be built by hand.
##
## Three floors, as Street View of November 2024 has it (the layout from the browser, where it is blurred; the
## detail from a sharp capture of the house the user sent on 30 November 2026, with "Si, ajustala"). Below,
## irregular flagstones of tan sandstone in wide pale joints: a narrow door with a plain olive curtain at the south,
## and a wide gate of black iron and frosted glass, in four leaves drawn in tall rectangles, towards the north. A
## ledge of pale concrete over it, all along. Above, two floors of pale thin brick, its bed joints raked, in two
## parts: at the north a tower of brick on the line of the
## front, with one window on each floor (a white blind, a low rail of black iron on a ledge of brick before its foot) and, between
## the two, a panel of nine painted tiles in a frame of brick, an iron lantern over it; at the south the wall is set back a little and a balcony runs along
## each floor, with iron rails, a glazed door with its white blind behind, an awning rolled up over it, and a slab of concrete for canopy on top.
## Tiles over it all, hipped at both ends (no gables: the user, 30 November 2026): it is taller than both its
## neighbours, so its plain side walls show over them.
##
## The panel of tiles (the user, 30 November 2026, with a photo of it: "Trata de reproducir la imagen de la virgen que
## hay"): our own drawing of what the photo shows, the Virgin in a blue mantle in a glory of gold among clouds, a
## shepherd on his knees with his crook, his dog and his sheep, a church on a hill, in a border of blue and yellow
## (tools/calle_real/azulejo.py paints it: flat shapes, no photo in it).
## A house, not a business: no sign, no name, no hours. Nothing is entered. No characters. The lantern gives no light.
## The gate's ramp is drawn only, and stays as it is; no saffron (the user, 30 November 2026: "así está bien", "Sin
## azafrán").
## APPROVED by the user on 30 November 2026: "Visto bueno", the balconies too ("Vale así").
##
## Frame: origin at the south end of the front (PA, the drugstore's north end), +x along it northwards, +z out of it
## (east, into the street). y = 0 the street before the middle of the front: the street falls some 0.6 m along it
## going north, so the door and the gate each start from their own ground (a step, a ramp) and their heads are level.
## Measured: referencias/calle_real/LEEME.md.

const HOUSE := "real_17"
const PA := Vector2(-75.3, -38.98)        # the south end of the front, the drugstore's north end...
const PB := Vector2(-74.34, -46.22)       # ...and its north end, the corner house's south end
const DOOR := [0.95, 2.05]                # the house's door along the front: from, to
const DOOR_TOP := 2.62                    # its head
const GATE := [3.2, 6.35]                 # the gate: from, to
const GATE_TOP := 2.75                    # its head
const BAND_Y := 3.15                      # the ledge of concrete over the stone: from here...
const BAND_H := 0.25                      # ...this high...
const BAND_OUT := 0.2                     # ...and this far out
const SPLIT := 4.2                        # where the tower of brick starts (north of it) and the balconies end
const SET := 0.3                          # how far back the wall of the balconies is
const FLOORS := [3.4, 6.25]               # the two upper floors
const TOP := 9.3
const BAL_OUT := 0.75                     # the balconies: how far out of the front line...
const BAL_SLAB := 0.15
const RAIL := 0.95                        # ...and how high their rails
const BDOOR := [1.25, 2.95]               # the glazed door of each balcony: from, to
const BDOOR_H := 2.15
const WIN := [4.85, 6.55]                 # the tower's window on each floor: from, to
const WIN_SILL := 0.75                    # its sill over the floor...
const WIN_H := 1.6                        # ...how high it is...
const WRAIL := 0.45                       # ...and how high the iron rail before its foot stands on its ledge
const LEDGE := 0.14                       # how far that ledge of brick comes out of the wall
const PLAQUE := Rect2(5.35, 5.88, 0.7, 0.7)       # the panel of tiles between the two windows (nine tiles, square)
const FLAG_TEX := "res://assets/calle_real/lajas_porton.png"          # the three walls painted for this house (tools/calle_real/texturas_porton.py)
const BRICK_TEX := "res://assets/calle_real/ladrillo_porton.png"
const SOLDIER_TEX := "res://assets/calle_real/sardinel_porton.png"
const PICTURE := "res://assets/calle_real/azulejo_porton.png"      # what is painted on it (tools/calle_real/azulejo.py)
const FRAME_W := 0.1                      # the frame of brick round it
const EAVE := 0.4
const SLAB := 0.12                        # the slab of the eaves
const RH := 3.0                           # half the depth of the range of tiles
const PITCH := 0.36
const BACK := 0.45                        # how far back each end's return goes
const CORNISA := 0xd8d2c4                 # pale concrete: the ledge, the slabs, the eaves
const WHITE := 0xf0eee8                   # the joinery and the blinds
const WHITE_D := 0xd9d6ce
const GLASS := 0x1f262c
const FROST := 0x9aa5a4                   # the gate's frosted glass
const BLACK := 0x1e1f22                   # the gate's iron, the rails
const WOOD := 0x4a3626                    # the door behind its curtain
const CURTAIN := [0x9c9764, 0x8f8a5a]     # the curtain: plain olive, one fold a shade from the next
const AWNING := [0xe6dcc2, 0xb98a5a]      # the awnings: cream, and stripes of tan
const MARGIN := 0xcf8d62                  # the panel: the smooth terracotta round the tiles (its frame is the wall's own brick)
const LAMP_GLASS := 0xe4dcbc              # the lantern's panes
const STEP := 0x9a968c
const FLAT := 0x8f8a80

var leaves := 0                           # the gate's leaves
var windows := 0                          # the tower's windows
var bdoors := 0                           # the balconies' glazed doors
var balconies := 0
var plaques := 0
var posts := 0                            # the slim posts that close the inside corners of its back
var door_foot := 0.0                      # where the door's threshold is...
var gate_foot := 0.0                      # ...and the gate's sill, over its floor
var steps: Array = []                     # how far each of them stands over the street at its highest (door, gate)
var grounds: Array = []                   # how high the street is along its front, over its floor (for the self-test to tell)
var fits := false                         # the map's outline still has the two ends of its front
var out_of := Vector2.ZERO                # which way is out of its front, on the map
var ridge_y := 0.0                        # how high its ridge is, over its floor
var _ln := 0.0

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the pale thin facing brick of the upper floors, its bed joints raked
			m = _glow(_painted(BRICK_TEX, 0.72), 0.06)
		"piedra":           # the flagstones of the ground floor
			m = _glow(_painted(FLAG_TEX, 2.0), 0.06)
		"sardinel":         # a soldier course: bricks on end (laid by the UVs it is given)
			m = _glow(_painted(SOLDIER_TEX, 0.0), 0.06)
		"azulejo":          # the painted tiles: glazed, bright in the shade too
			var am := StandardMaterial3D.new()
			am.albedo_texture = Parts.texture(PICTURE)
			am.roughness = 0.4
			m = _glow(am, 0.25)
		"medianera":        # the plain render of the walls nobody looks at
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.86, 0.83, 0.77)), 0.2)
		_:
			return super(key)
	_mats[key] = m
	return m

## A material of one of the house's own painted textures: laid by its place (`metres` to a tile) or, with `metres`
## 0, by the UVs it is given; with mipmaps, so that it does not shimmer from far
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
	if metres > 0.0:
		m.uv1_triplanar = true
		m.uv1_triplanar_sharpness = 8.0
		m.uv1_scale = Vector3.ONE / metres
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (PB - PA).normalized()
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(PA.x, 0.0, PA.y))
	_ln = PA.distance_to(PB)
	level = MapData.height(spot(_ln / 2.0, 0.45)) + 0.02       # the floor: the street before the middle of the front
	transform.origin.y = level
	W.add_child(self)
	var outline: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var on_street: Array = []
	var found := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var hit := p.distance_to(PA) < 0.05 or p.distance_to(PB) < 0.05
		if hit:
			found += 1
		on_street.append(hit)
		outline.append(_here(p))
	fits = found == 2
	var rn := outline.size()
	var skip: Array = []                                 # the front is built apart; the rest are plain walls
	var ia := -1                                         # (where the front's two ends are in the outline)
	var ib := -1
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
		if on_street[i]:
			if (outline[i] as Vector2).x < _ln / 2.0:
				ia = i
			else:
				ib = i
	ring_walls(outline, -1.5, TOP + 0.03, "medianera", skip)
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
			box(v.x - 0.03, -1.5, v.y - 0.03, 0.06, TOP + 1.51, 0.06, "medianera")
			posts += 1
	for x: float in [0.3, 1.5, 3.2, 4.8, 6.35, 7.0]:
		grounds.append(ground(x, 0.4))
	_bajo()
	_alto()
	# where each party wall goes from the front's end: the roof follows them
	var south := Vector2(0.0, -8.0)
	var north := Vector2(_ln, -8.0)
	if fits and ia >= 0 and ib >= 0:
		var na: Vector2 = outline[(ia + 1) % rn]
		if na.distance_to(outline[ib]) < 0.01:
			na = outline[(ia + rn - 1) % rn]
		var nb: Vector2 = outline[(ib + 1) % rn]
		if nb.distance_to(outline[ia]) < 0.01:
			nb = outline[(ib + rn - 1) % rn]
		if na.y < -1.0:
			south = na
		if nb.y < -1.0:
			north = nb
	_tejado(outline, south, north)
	_commit()
	home()
	# what stops you: the whole house (nothing of it is walked into)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(outline)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

# ---------------- the ground floor ----------------
## The wall of flagstones with its two openings, the door behind its curtain, the gate, and the ledge over them
func _bajo() -> void:
	home()
	var d0: float = DOOR[0]
	var d1: float = DOOR[1]
	var g0: float = GATE[0]
	var g1: float = GATE[1]
	var d_high := maxf(ground(d0, 0.4), ground(d1, 0.4))
	door_foot = d_high + 0.1                              # a step up from the street at its highest before the door
	var g_high := maxf(ground(g0, 0.4), ground(g1, 0.4))
	gate_foot = g_high + 0.03                             # the gate's sill: level, at the street's highest before it
	steps = [door_foot - d_high, gate_foot - g_high]
	var holes: Array = [Rect2(d0, -1.5, d1 - d0, DOOR_TOP + 1.5), Rect2(g0, -1.5, g1 - g0, GATE_TOP + 1.5)]
	masonry(0.0, _ln, -1.5, BAND_Y, holes, [], "piedra", "piedra")
	# a return of stone at the north end, for what shows past the corner house's front
	quad(Vector3(_ln, -1.5, -BACK), Vector3(_ln, -1.5, 0.0), Vector3(_ln, BAND_Y, 0.0), Vector3(_ln, BAND_Y, -BACK), "piedra", Vector3(1, 0, 0))
	pieces += 1
	_puerta(d0, d1)
	_porton(g0, g1)
	# the ledge: all along, its top a little lower under the balcony's slab
	box(0.012, BAND_Y, -0.012, SPLIT - 0.024, BAND_H - 0.014, BAND_OUT + 0.012, CORNISA)
	box(SPLIT - 0.012, BAND_Y, -0.012, _ln - SPLIT, BAND_H, BAND_OUT + 0.012, CORNISA)
	pieces += 2

## The house's door: a block of concrete for step, a dark door of wood deep in its hole and, before it, the curtain
## hanging from its rod, plain olive (as the doors of the town have them)
func _puerta(x0: float, x1: float) -> void:
	var a := x0 + 0.012
	var w := x1 - x0 - 0.024
	box(a, -1.5, -DEEP, w, 1.5 + door_foot, DEEP + 0.06, STEP)
	var h := DOOR_TOP - door_foot - 0.012
	box(a, door_foot, -0.3, w, h, 0.02, WOOD)
	box(a, door_foot, -0.265, 0.07, h, 0.05, WHITE_D)                     # its frame
	box(a + w - 0.07, door_foot, -0.265, 0.07, h, 0.05, WHITE_D)
	box(a + 0.07, door_foot + h - 0.07, -0.265, w - 0.14, 0.07, 0.05, WHITE_D)
	bar(Vector3(a + 0.03, DOOR_TOP - 0.16, -0.12), Vector3(a + w - 0.03, DOOR_TOP - 0.16, -0.12), 0.025, 0.025, BLACK)      # the rod
	var n := 9
	var cw := (w - 0.1) / n
	for i in range(n):                                    # the curtain: each fold a little before or behind the next
		box(a + 0.05 + i * cw, door_foot + 0.04, -0.14 + 0.014 * (i % 2), cw, h - 0.22, 0.016, CURTAIN[i % 2])
	pieces += 1

## The gate: a sill of concrete with a ramp down to the street, a frame of black iron and four leaves, each a panel of
## iron at its foot and frosted glass above, with two tall rectangles of flat iron drawn on it, linked low down
func _porton(x0: float, x1: float) -> void:
	var a := x0 + 0.012
	var w := x1 - x0 - 0.024
	box(a, -1.5, -DEEP, w, 1.5 + gate_foot, DEEP + 0.04, STEP)
	# the ramp: from the sill down to the street, which falls along it
	var z0 := 0.04
	var z1 := 0.5
	var ya := ground(x0, z1) - 0.04
	var yb := ground(x1, z1) - 0.04
	quad(Vector3(a, gate_foot, z0), Vector3(a, ya, z1), Vector3(a + w, yb, z1), Vector3(a + w, gate_foot, z0), STEP, Vector3(0, 0.7, 0.7).normalized())
	tri(Vector3(a + w, gate_foot, z0), Vector3(a + w, yb, z1), Vector3(a + w, yb, z0), STEP, Vector3(1, 0, 0))
	tri(Vector3(a, gate_foot, z0), Vector3(a, ya, z0), Vector3(a, ya, z1), STEP, Vector3(-1, 0, 0))
	var h := GATE_TOP - gate_foot - 0.012
	var y0 := gate_foot
	var z := -0.2
	box(a, y0, z, 0.07, h, 0.08, BLACK)                    # the frame
	box(a + w - 0.07, y0, z, 0.07, h, 0.08, BLACK)
	box(a + 0.07, y0 + h - 0.07, z, w - 0.14, 0.07, 0.08, BLACK)
	var lw := (w - 0.14) / 4.0
	var low := 0.3                                        # the panel of iron at each leaf's foot
	for i in range(4):
		var lx := a + 0.07 + i * lw
		var lh := h - 0.082
		box(lx + 0.006, y0, z + 0.012, lw - 0.012, lh, 0.02, FROST)                    # its glass, all the way down behind
		box(lx + 0.006, y0, z + 0.044, 0.05, lh, 0.04, BLACK)                         # its stiles...
		box(lx + lw - 0.056, y0, z + 0.044, 0.05, lh, 0.04, BLACK)
		box(lx + 0.056, y0 + lh - 0.05, z + 0.044, lw - 0.112, 0.05, 0.04, BLACK)     # ...its rails...
		box(lx + 0.056, y0, z + 0.044, lw - 0.112, low, 0.03, BLACK)                   # ...and the panel at its foot
		# two tall rectangles of flat iron on the glass, one starting higher than the other, linked low down
		var ix := lx + 0.056
		var iw := lw - 0.112
		var gy0 := y0 + low
		var gy1 := y0 + lh - 0.05
		var zd := z + 0.052
		var b := 0.016
		var hi := 0.32 if i % 2 == 0 else 0.12             # (the leaves alternate which of the two is the higher)
		var lo := 0.12 if i % 2 == 0 else 0.32
		var ra: Array = [ix + iw * 0.14, ix + iw * 0.42, gy0 + hi, gy1 - (0.46 - hi)]      # x from, to; y from, to
		var rb: Array = [ix + iw * 0.58, ix + iw * 0.86, gy0 + lo, gy1 - (0.46 - lo)]
		for q: Array in [ra, rb]:
			var qx0: float = q[0]
			var qx1: float = q[1]
			var qy0: float = q[2]
			var qy1: float = q[3]
			box(qx0, qy0, zd, b, qy1 - qy0, b, BLACK)
			box(qx1 - b, qy0, zd, b, qy1 - qy0, b, BLACK)
			box(qx0 + b, qy0, zd, qx1 - qx0 - 2.0 * b, b, b, BLACK)
			box(qx0 + b, qy1 - b, zd, qx1 - qx0 - 2.0 * b, b, b, BLACK)
		box(ix + iw * 0.42, gy0 + 0.62, zd, iw * 0.16, b, b, BLACK)            # the link
		leaves += 1
	box(a + w / 2.0 - 0.02, y0 + 1.0, z + 0.095, 0.04, 0.16, 0.03, 0x8a8478)          # the handle, between the two middle leaves
	pieces += 1

# ---------------- the upper floors ----------------
## The tower of brick on the front line with its two windows and the panel of tiles; the wall of the balconies set
## back at its south, with a glazed door on each floor; the two balconies and the canopy over the upper one
func _alto() -> void:
	home()
	var wins: Array = []
	for f: float in FLOORS:
		wins.append(Rect2(WIN[0], f + WIN_SILL, WIN[1] - WIN[0], WIN_H))
	masonry(SPLIT, _ln, BAND_Y, TOP - 0.02, wins, [], "ladrillo", "ladrillo")
	# the tower's south cheek (it stands SET out of the balconies' wall) and a return of brick at the north end
	quad(Vector3(SPLIT, BAND_Y, -SET), Vector3(SPLIT, BAND_Y, 0.0), Vector3(SPLIT, TOP - 0.02, 0.0), Vector3(SPLIT, TOP - 0.02, -SET), "ladrillo", Vector3(-1, 0, 0))
	quad(Vector3(_ln, BAND_Y, -BACK), Vector3(_ln, BAND_Y, 0.0), Vector3(_ln, TOP - 0.02, 0.0), Vector3(_ln, TOP - 0.02, -BACK), "ladrillo", Vector3(1, 0, 0))
	pieces += 2
	for r: Rect2 in wins:
		_ventana(r)
	_sardinel(SPLIT + 0.012, _ln - 0.012, BAND_Y + BAND_H, 0.24)       # a soldier course at the tower's foot, on the ledge
	# the corbel under the tower's eaves: two courses stepping out
	box(SPLIT - 0.02, TOP - 0.3, -0.012, _ln - SPLIT + 0.008, 0.13, 0.062, "ladrillo")
	box(SPLIT - 0.02, TOP - 0.17, -0.012, _ln - SPLIT + 0.008, 0.138, 0.112, "ladrillo")
	_azulejo(PLAQUE)
	# the wall of the balconies, set back
	var doors: Array = []
	for f: float in FLOORS:
		doors.append(Rect2(BDOOR[0], f, BDOOR[1] - BDOOR[0], BDOOR_H))
	face(Vector2(0.0, -SET), Vector2(SPLIT, -SET))
	masonry(0.0, SPLIT, BAND_Y, TOP - 0.02, doors, [], "ladrillo", "ladrillo")
	for r: Rect2 in doors:
		_balconera(r)
	home()
	# its south end: a cheek of brick inside the recess, and a return of brick outside for what shows over the drugstore
	quad(Vector3(0.0, BAND_Y, -SET - BACK), Vector3(0.0, BAND_Y, -SET + 0.012), Vector3(0.0, TOP - 0.02, -SET + 0.012), Vector3(0.0, TOP - 0.02, -SET - BACK), "ladrillo", Vector3(-1, 0, 0))
	box(0.0, BAND_Y, -SET + 0.012, 0.03, TOP - 0.032 - BAND_Y, SET - 0.012, "ladrillo")       # (the cheek itself: its end is seen from the street)
	pieces += 2
	for f: float in FLOORS:
		_balcon(f)
	# an awning rolled up over each balcony: under the upper one's slab, and under the canopy
	_toldo(float(FLOORS[1]) - BAL_SLAB)
	_toldo(TOP - 0.34)
	# the canopy over the upper balcony
	box(0.03, TOP - 0.34, -SET + 0.012, SPLIT - 0.042, 0.12, SET + BAL_OUT - 0.012, CORNISA)
	pieces += 1

## A soldier course on the wall of the current frame: bricks on end side by side from x0 to x1, `h` high from y0,
## standing a little proud of the wall
func _sardinel(x0: float, x1: float, y0: float, h: float) -> void:
	box(x0, y0, 0.0, x1 - x0, h, 0.012, "ladrillo")
	var zf := 0.025
	var u := (x1 - x0) / 0.52
	quad(Vector3(x0, y0, zf), Vector3(x1, y0, zf), Vector3(x1, y0 + h, zf), Vector3(x0, y0 + h, zf), "sardinel", Vector3(0, 0, 1),
		[Vector2(0, 1), Vector2(u, 1), Vector2(u, 0), Vector2(0, 0)])
	pieces += 2

## An awning rolled up under a slab's edge over a balcony: its roll, and its valance hanging in scallops, a stripe
## to each
func _toldo(under: float) -> void:
	var x0 := 0.12
	var x1 := SPLIT - 0.12
	var z := BAL_OUT - 0.2
	box(x0, under - 0.1, z, x1 - x0, 0.088, 0.09, AWNING[0])                  # the roll
	var n := int((x1 - x0) / 0.2)
	var sw := (x1 - x0) / n
	for i in range(n):                                                       # the valance
		box(x0 + i * sw, under - 0.27, z + 0.09, sw, 0.17, 0.012, AWNING[i % 2])
		box(x0 + i * sw + sw * 0.2, under - 0.3, z + 0.09, sw * 0.6, 0.03, 0.012, AWNING[i % 2])
	pieces += 1

## A window of the tower in its hole (in the frame of the tower's wall): white joinery in two leaves, a white blind
## half down; under it a ledge of the wall's brick on a row of teeth and, standing on the ledge, a low rail of black
## iron drawn in rectangles, tall ones and short ones linked at mid height (the user, 30 November 2026, with a photo
## of the house: "De la ventana, también son negras sus barandillas")
func _ventana(r: Rect2) -> void:
	var lx0 := r.position.x - 0.1
	var lw := r.size.x + 0.2
	box(lx0 - 0.02, r.position.y - 0.07, -DEEP, lw + 0.04, 0.082, DEEP + LEDGE, "ladrillo")      # the ledge
	var nt := 14                                                                 # its teeth: an even number, none at the middle
	for i in range(nt):
		box(r.get_center().x + (i - nt / 2.0 + 0.5) * 0.14 - 0.03, r.position.y - 0.14, 0.0, 0.06, 0.07, LEDGE - 0.04, "ladrillo")
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y + 0.012
	var h := r.size.y - 0.024
	_hoja(x0, y0, w, h, 0.5)
	# the rail: flat iron, on the ledge's edge
	var b := 0.016                               # the iron
	var z := LEDGE - 0.035
	var yb := y0 + 0.03                          # its lower bar (the end posts come down to the ledge)
	var yt := y0 + WRAIL - b                     # its upper one
	box(lx0, yb, z, lw, b, b, BLACK)
	box(lx0, yt, z, lw, b, b, BLACK)
	for e in [lx0, lx0 + lw - b]:                # the end posts, and the returns to the wall
		box(e, y0, z, b, yb - y0, b, BLACK)
		box(e, yb, 0.0, b, b, z, BLACK)
		box(e, yt, 0.0, b, b, z, BLACK)
	var n := 5                                   # the short rectangles; a tall one before, between and after them
	var tw := 0.08
	var sw := 0.14
	var lk := (lw - (n + 1) * tw - n * sw) / (2.0 * n)
	var ym := (yb + b + yt) / 2.0
	var sh := (yt - yb - b) * 0.5                # how high the short ones are
	var x := lx0
	for i in range(n + 1):
		box(x, yb + b, z, b, yt - yb - b, b, BLACK)                              # a tall one: its two sides
		box(x + tw - b, yb + b, z, b, yt - yb - b, b, BLACK)
		if i == n:
			break
		var sx := x + tw + lk
		box(x + tw, ym - b / 2.0, z, lk, b, b, BLACK)                            # the link to the short one...
		box(sx, ym - sh / 2.0, z, b, sh, b, BLACK)                               # ...its two sides...
		box(sx + sw - b, ym - sh / 2.0, z, b, sh, b, BLACK)
		box(sx + b, ym + sh / 2.0 - b, z, sw - 2.0 * b, b, b, BLACK)             # ...its head and its foot...
		box(sx + b, ym - sh / 2.0, z, sw - 2.0 * b, b, b, BLACK)
		box(sx + sw, ym - b / 2.0, z, lk, b, b, BLACK)                           # ...and the link to the next tall one
		x = sx + sw + lk
	windows += 1

## A glazed door of a balcony in its hole (in the frame of the wall set back): white joinery in two leaves, its
## white blind part of the way down
func _balconera(r: Rect2) -> void:
	_hoja(r.position.x + 0.012, r.position.y + 0.012, r.size.x - 0.024, r.size.y - 0.024, 0.4)
	bdoors += 1

## the glass, the white joinery in two leaves and the white blind `drop` of the way down, of an opening
func _hoja(x0: float, y0: float, w: float, h: float, drop: float) -> void:
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + w / 2.0 - 0.035, y0 + 0.06, 0.07, h - 0.12]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, WHITE)
	var d := maxf(0.12, h * drop)
	box(x0, y0 + h - d, -0.2, w, d, 0.02, WHITE)
	var y := y0 + h - d + 0.04
	while y < y0 + h - 0.03:
		box(x0, y, -0.18, w, 0.012, 0.012, WHITE_D)
		y += 0.08
	pieces += 1

## A balcony along the wall set back, from the south end to the tower: its slab, its rail of black iron along the
## front and back to the wall at its south end and to the tower at its north end
func _balcon(f: float) -> void:
	var x0 := 0.03
	var x1 := SPLIT - 0.012
	box(x0, f - BAL_SLAB, -SET + 0.012, x1 - x0, BAL_SLAB, SET + BAL_OUT - 0.012, CORNISA)
	var zf := BAL_OUT - 0.04
	for q in [[x0, zf], [x1 - 0.03, zf]]:                                   # the corner posts
		box(q[0], f, q[1], 0.03, RAIL, 0.03, BLACK)
	for ry in [f + 0.06, f + RAIL - 0.14, f + RAIL - 0.03]:                 # the rails: along the front...
		box(x0, ry, zf + 0.004, x1 - x0, 0.03, 0.022, BLACK)
		box(x0 + 0.004, ry, -SET + 0.02, 0.022, 0.03, zf + SET - 0.02, BLACK)          # ...back to the wall at the south end...
		box(x1 - 0.026, ry, 0.012, 0.022, 0.03, zf - 0.012, BLACK)                     # ...and back to the tower at the north
	var n := int((x1 - x0) / 0.12)
	var st := (x1 - x0) / n
	for i in range(1, n):                                                   # the balusters
		box(x0 + i * st - 0.007, f + 0.09, zf + 0.008, 0.014, RAIL - 0.23, 0.014, BLACK)
	for i in range(n):                                                      # a bar between each two, low under the handrail: a band of rectangles
		var bx0 := x0 + i * st + (0.03 if i == 0 else 0.007)
		var bx1 := x0 + (i + 1) * st - (0.03 if i == n - 1 else 0.007)
		box(bx0, f + RAIL - 0.34, zf + 0.008, bx1 - bx0, 0.014, 0.014, BLACK)
	var zs := -SET + 0.14
	while zs < zf - 0.05:
		box(x0 + 0.008, f + 0.09, zs, 0.014, RAIL - 0.23, 0.014, BLACK)
		if zs > 0.05:
			box(x1 - 0.022, f + 0.09, zs, 0.014, RAIL - 0.23, 0.014, BLACK)
		zs += 0.12
	balconies += 1
	pieces += 1

## The panel of tiles on the tower, between its two windows: nine painted tiles in a margin of smooth terracotta, in
## a frame of brick with bricks set as teeth along its four sides, and an iron lantern hanging over it from its arm
func _azulejo(r: Rect2) -> void:
	var z := 0.012
	sign_board(r.position.x, r.position.y, r.size.x, r.size.y, z, 0.008, MARGIN, "azulejo", 0.035, 0.012)
	var fw := FRAME_W
	var x0 := r.position.x
	var x1 := r.end.x
	var y0 := r.position.y
	var y1 := r.end.y
	box(x0 - fw, y1, z, r.size.x + 2.0 * fw, fw, 0.048, "ladrillo")                 # the frame: over it...
	box(x0 - fw, y0 - fw, z, r.size.x + 2.0 * fw, fw, 0.048, "ladrillo")            # ...under it...
	box(x0 - fw, y0, z, fw, r.size.y, 0.048, "ladrillo")                            # ...and at each side
	box(x1, y0, z, fw, r.size.y, 0.048, "ladrillo")
	var n := 8
	var zt := z + 0.048
	for i in range(n):                                                           # the teeth
		var tx := x0 - fw + 0.03 + i * (r.size.x + 2.0 * fw - 0.11) / (n - 1)
		box(tx, y1 + 0.025, zt, 0.05, 0.05, 0.04, "ladrillo")
		box(tx, y0 - fw + 0.025, zt, 0.05, 0.05, 0.04, "ladrillo")
		if i > 0 and i < n - 1:
			var ty := y0 - fw + 0.03 + i * (r.size.y + 2.0 * fw - 0.11) / (n - 1)
			box(x0 - fw + 0.025, ty, zt, 0.05, 0.05, 0.04, "ladrillo")
			box(x1 + 0.025, ty, zt, 0.05, 0.05, 0.04, "ladrillo")
	# the lantern: a plate on the wall, an arm out of it, and the lantern hanging before the frame's top
	var cx := (x0 + x1) / 2.0
	var ya := y1 + fw + 0.2                                                      # the arm
	var zl := 0.3
	box(cx - 0.03, ya - 0.06, z, 0.06, 0.1, 0.014, BLACK)
	bar(Vector3(cx, ya, 0.02), Vector3(cx, ya, zl + 0.02), 0.022, 0.022, BLACK)
	bar(Vector3(cx, ya - 0.11, 0.03), Vector3(cx, ya - 0.012, zl * 0.6), 0.014, 0.014, BLACK)      # its stay
	var yl := ya - 0.3                                                           # the lantern's foot
	bar(Vector3(cx, yl + 0.25, zl), Vector3(cx, ya - 0.011, zl), 0.012, 0.012, BLACK)
	drum(Vector3(cx, yl, zl), 0.025, 0.06, 0.03, BLACK, 6)
	drum(Vector3(cx, yl + 0.03, zl), 0.055, 0.085, 0.16, LAMP_GLASS, 6)
	drum(Vector3(cx, yl + 0.19, zl), 0.1, 0.02, 0.06, BLACK, 6)
	for k in range(6):                                                           # its six ribs
		var a := TAU * k / 6.0
		bar(Vector3(cx + cos(a) * 0.058, yl + 0.03, zl + sin(a) * 0.058), Vector3(cx + cos(a) * 0.088, yl + 0.19, zl + sin(a) * 0.088), 0.01, 0.01, BLACK)
	plaques += 1
	pieces += 2

# ---------------- the eaves and the roof ----------------
## where the line from `a` to `b` is at the depth z
func _at(a: Vector2, b: Vector2, z: float) -> Vector2:
	if absf(b.y - a.y) < 0.001:
		return Vector2(a.x, z)
	return Vector2(lerpf(a.x, b.x, (z - a.y) / (b.y - a.y)), z)

## The flat behind, the slab of the eaves over the street, and a range of tiles along the front, hipped at both ends
## (`south`, `north`: where each party wall goes from the front's end)
func _tejado(outline: Array, south: Vector2, north: Vector2) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(outline)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), FLAT, Vector3.UP)
	# the slab of the eaves
	var y_lo := TOP - 0.02
	var y_hi := TOP - 0.02 + SLAB
	box(0.0, y_lo + 0.012, 0.0, _ln, SLAB - 0.012, EAVE, CORNISA)
	# the tiles
	var y0 := y_hi + 0.02
	var yr := y0 + PITCH * RH
	ridge_y = yr
	var ka := Vector2.ZERO
	var kb := Vector2(_ln, 0.0)
	var zr := EAVE - RH
	var zi := EAVE - 2.0 * RH
	var es := Vector2(0.0, EAVE)
	var en := Vector2(_ln, EAVE)
	var back_s := _at(ka, south, zi)
	var back_n := _at(kb, north, zi)
	var ts := Vector2(RH, zr)
	var tn := Vector2(_ln - RH, zr)
	roof([_v(es, y0), _v(en, y0), _v(tn, yr), _v(ts, yr)])
	roof([_v(back_s, y0), _v(ts, yr), _v(tn, yr), _v(back_n, y0)])
	roof([_v(en, y0), _v(back_n, y0), _v(tn, yr)])
	roof([_v(back_s, y0), _v(es, y0), _v(ts, yr)])
	for q in [[en, tn], [back_n, tn], [es, ts], [back_s, ts]]:         # (the hips' tiles stop short of the eaves' corners)
		ridge(_v(q[0], y0).lerp(_v(q[1], yr), 0.08), _v(q[1], yr))
	ridge(_v(ts, yr), _v(tn, yr))
	# under the tiles, between the eaves' slab and their edge: a strip of concrete along the front and the two ends
	quad(Vector3(0.0, y_hi, EAVE), Vector3(_ln, y_hi, EAVE), Vector3(_ln, y0, EAVE), Vector3(0.0, y0, EAVE), CORNISA, Vector3(0, 0, 1))
