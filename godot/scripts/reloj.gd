extends "res://scripts/obra.gd"
## The Reloj Municipal of Camuñas: the town's clock tower, standing free at the east end of the Plaza Ramón y Cajal,
## where the Calle Cristo begins. A new game starts at its foot (Luis, 7 Dec 2026: «convertir el reloj municipal de
## camuñas en la nueva zona de comienzo»; referencias/zona1/LEEME.md).
##
## What it is (Street View, November 2024: from the middle of the square, from the Calle Cristo east of it and from the
## Calle Imperial north of it): a square tower of white render, a little narrower at each floor, its foot painted
## blue; three bodies parted by plain ochre bands, a heavier ochre cornice at the top under a rim of roof tiles, and on
## the flat top a crown of wrought iron -- a cage of lattice with a pointed post at each corner, a scalloped brim, the
## bell hung in the open pyramid over it, a smaller bell in the cage, a vane and a cross. A dark panelled door in the
## face that looks down the Calle Cristo, a plaque of tiles over it that says what it is; in the top body an arched
## window on that face and on the one that looks at the square, and the clock's dials on the other two (north and
## south). The dials tell the game's time (world.gd set_clock).
##
## Where it stands: the map's `reloj` frame when the bake gives one ({x, z, side, u}: its middle, its side, the run of
## one of its faces); failing that, the map's place of kind "tower" and the sizes below, which are measured off the
## photographs (the door taken as 2.05 m high), with its door looking the way the Calle Cristo runs.
##
## Its own frame: the origin is its middle, on the ground; +z comes out of the door, +x runs along that face to the
## right as you look at it (north). Face 0 is the door's, 1 the one to its right (north), 2 the square's, 3 the south.
##
## The plaque reads «RELOJ MUNICIPAL»: the monument's own name, as the streets keep theirs. No business is named.

const SIDE := 4.2                   # across its foot, when the map does not say
const DOOR_HEADING := 66.0          # degrees east of north its door looks, when the map does not say (along the Calle Cristo)
const DOWN := -1.4                  # how far under the ground it starts
const PLINTH := 1.45                # the blue paint
const BANDS := [4.45, 8.4]          # the two plain bands
const BAND_H := 0.2
const EAVES := 11.7                 # the cornice's foot
const TOP := 12.42                  # the flat top the iron stands on
const LEAN := [[0.0, 1.0], [4.45, 0.935], [8.4, 0.868], [11.7, 0.81]]       # how wide it is at each height, of its foot
const DOOR_W := 0.85
const DOOR_H := 2.05
const BLUE := 0x2b49b8
const OCHRE := 0xc8a069
const DOOR := 0x3a2a1f
const IRON_BLACK := 0x1d1e22
const BRONZE := 0x6a5836
const DIAL := 0xf4f1e6

var a0 := SIDE / 2.0                # half its side at the foot
var top := 0.0                      # how high over its foot the cross comes to (the self-test)
var where := Vector2.ZERO           # its middle, on the map
var door_out := Vector2.ZERO        # which way its door looks, on the map

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"cal":              # its white render (the kit's own white lights itself a little: a tower of it shone at night)
			m = Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.95))
		"azul":             # the blue paint of its foot
			m = Tex.mat("painted_plaster_wall", Color(0.2, 0.33, 0.86))
		"ocre":             # the bands and the cornice
			m = Tex.mat("painted_plaster_wall", Color(0.86, 0.69, 0.45))
		_:
			return super(key)
	_mats[key] = m
	return m

## Where the map says the tower is: {} if this town has none. `at`: its middle; `side`; `out`: the way the door looks.
static func place() -> Dictionary:
	var d: Dictionary = MapData.reloj
	var at := Vector2.ZERO
	var side := SIDE
	var out := Vector2(sin(deg_to_rad(DOOR_HEADING)), -cos(deg_to_rad(DOOR_HEADING)))
	if not d.is_empty():
		at = Vector2(float(d["x"]), float(d["z"]))
		side = float(d.get("side", SIDE))
		if d.has("u"):          # (one of its faces: the door's is the one that looks most to where the default says)
			var u := Vector2(float(d["u"][0]), float(d["u"][1])).normalized()
			var best := -2.0
			var pick := out
			for n: Vector2 in [Vector2(-u.y, u.x), Vector2(u.y, -u.x), u, -u]:
				if n.dot(out) > best:
					best = n.dot(out)
					pick = n
			out = pick
	else:
		var towers: Array = MapData.pois_of("tower")
		if towers.is_empty():
			return {}
		at = towers[0]
	return {"at": at, "side": side, "out": out}

func build(world) -> void:
	W = world
	var pl := place()
	if pl.is_empty():
		return
	where = pl["at"]
	door_out = pl["out"]
	a0 = float(pl["side"]) / 2.0
	level = MapData.height(where)
	for k in range(4):                  # (it stands on the highest ground under its four corners)
		var c := where + (door_out * (1.0 if k < 2 else -1.0) + Vector2(-door_out.y, door_out.x) * (1.0 if k % 2 == 0 else -1.0)) * a0
		level = maxf(level, MapData.height(c))
	var u := Vector2(door_out.y, -door_out.x)           # along the door's face, to the right as you look at it
	transform = Transform3D(Basis(Vector3.UP, atan2(-u.y, u.x)), Vector3(where.x, level, where.y))
	W.add_child(self)
	for k in range(4):
		_face(k)
		_shaft(k)
		_bands(k)
		_cornice(k)
	_door()
	_plaque()
	for k in [0, 2]:
		_window(k)
	var pairs: Array = []
	for k in [1, 3]:
		pairs.append(_dial(k))
	W._hands = pairs
	home()
	_crown()
	_commit()
	# solid, and on the map: nobody walks or parks through it
	solid(Vector3(0, (TOP + DOWN) / 2.0, 0), Vector3(2.0 * a0, TOP - DOWN, 2.0 * a0))
	var ring := PackedVector2Array()
	for c: Vector2 in [Vector2(-a0, -a0), Vector2(a0, -a0), Vector2(a0, a0), Vector2(-a0, a0)]:
		ring.append(spot(c.x, c.y))
		yard.append(spot(c.x, c.y))
	MapData.outlines.append(ring)
	if not MapData._wall_grid.is_empty():
		for i in range(ring.size()):
			var p1: Vector2 = ring[i]
			var p2: Vector2 = ring[(i + 1) % ring.size()]
			MapData._grid_add(MapData._wall_grid, p1.min(p2), p1.max(p2), [p1, p2])
	MapData.keep_walk_clear(ring)

# ---------------- its four faces ----------------
## half its side at this height
func _half(y: float) -> float:
	if y <= 0.0:
		return a0
	for i in range(1, LEAN.size()):
		if y <= float(LEAN[i][0]):
			var t: float = (y - float(LEAN[i - 1][0])) / (float(LEAN[i][0]) - float(LEAN[i - 1][0]))
			return a0 * lerpf(float(LEAN[i - 1][1]), float(LEAN[i][1]), t)
	return a0 * float(LEAN[LEAN.size() - 1][1])

## The frame of face k: x along it from its left end at the foot as seen from outside, y up, z out of it. So the
## middle of the face is x = a0, and at a height y the wall stands at z = _z(y), from x = a0 - _half(y) to a0 + _half(y).
func _face(k: int) -> void:
	var n: Vector2 = [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0)][k]
	var r := Vector2(n.y, -n.x)
	face(n * a0 - r * a0, n * a0 + r * a0)

func _z(y: float) -> float:
	return _half(y) - a0

## a stretch of the leaning wall of the face being built, from y0 up to y1; from x0 to x1 if given (measured from the
## face's middle), else the whole width
func _strip(y0: float, y1: float, key, x0 := -99.0, x1 := 99.0) -> void:
	var h0 := _half(y0)
	var h1 := _half(y1)
	var n := Vector3(0, (h0 - h1) / maxf(y1 - y0, 0.001), 1.0).normalized()
	pieces += 1
	quad(Vector3(a0 + maxf(x0, -h0), y0, _z(y0)), Vector3(a0 + minf(x1, h0), y0, _z(y0)), Vector3(a0 + minf(x1, h1), y1, _z(y1)), Vector3(a0 + maxf(x0, -h1), y1, _z(y1)), key, n)

func _shaft(k: int) -> void:
	var hw := DOOR_W / 2.0
	if k == 0:          # (the door's face: the wall goes round the doorway)
		_strip(DOWN, PLINTH, "azul", -99.0, -hw)
		_strip(DOWN, PLINTH, "azul", hw, 99.0)
		_strip(PLINTH, DOOR_H, "cal", -99.0, -hw)
		_strip(PLINTH, DOOR_H, "cal", hw, 99.0)
		_strip(DOOR_H, float(BANDS[0]), "cal")
	else:
		_strip(DOWN, PLINTH, "azul")
		_strip(PLINTH, float(BANDS[0]), "cal")
	_strip(float(BANDS[0]), float(BANDS[1]), "cal")
	_strip(float(BANDS[1]), EAVES, "cal")

## the two plain bands: a flat course standing out of the wall, a thinner lip over it
func _bands(_k: int) -> void:
	for y: float in BANDS:
		var h := _half(y)
		box(a0 - h - 0.07, y, _z(y) - 0.2, 2.0 * h + 0.14, BAND_H, 0.27, "ocre")
		box(a0 - h - 0.1, y + BAND_H, _z(y) - 0.2, 2.0 * h + 0.2, 0.05, 0.3, "ocre")

## the cornice: three courses, each further out, and the rim of tiles that sheds the rain off the top
func _cornice(_k: int) -> void:
	var h := _half(EAVES)
	var z := _z(EAVES)
	var out := 0.0
	for step: Array in [[0.0, 0.14, 0.06], [0.14, 0.12, 0.14], [0.26, 0.1, 0.22]]:
		out = float(step[2])
		box(a0 - h - out, EAVES + float(step[0]), z - 0.2, 2.0 * (h + out), float(step[1]), 0.2 + out, "ocre")
	var y0 := EAVES + 0.36
	var rim := h + 0.42                 # the tiles' lower edge, from the middle
	var inn := h - 0.3                  # ...and where they end, on the top
	box(a0 - rim + 0.02, y0 - 0.04, z - 0.2, 2.0 * rim - 0.04, 0.04, 0.2 + 0.4, "ocre")
	roof([Vector3(a0 - rim, y0, z + 0.42), Vector3(a0 + rim, y0, z + 0.42), Vector3(a0 + inn, TOP, z - 0.3), Vector3(a0 - inn, TOP, z - 0.3)])
	quad(Vector3(a0 - inn, TOP, z - 0.3), Vector3(a0 + inn, TOP, z - 0.3), Vector3(a0, TOP, -a0), Vector3(a0, TOP, -a0), 0x8d8a82, Vector3.UP)

# ---------------- the door's face ----------------
func _door() -> void:
	_face(0)
	var hw := DOOR_W / 2.0
	var back := _z(DOOR_H) - 0.22       # the door's own face: this far in at the lintel, a little more at the floor (the wall leans)
	# the sides and the head of the doorway, in the wall's thickness
	quad(Vector3(a0 - hw, DOWN, 0.0), Vector3(a0 - hw, DOOR_H, _z(DOOR_H)), Vector3(a0 - hw, DOOR_H, back), Vector3(a0 - hw, DOWN, back), "cal", Vector3(1, 0, 0))
	quad(Vector3(a0 + hw, DOWN, 0.0), Vector3(a0 + hw, DOOR_H, _z(DOOR_H)), Vector3(a0 + hw, DOOR_H, back), Vector3(a0 + hw, DOWN, back), "cal", Vector3(-1, 0, 0))
	quad(Vector3(a0 - hw, DOOR_H, back), Vector3(a0 + hw, DOOR_H, back), Vector3(a0 + hw, DOOR_H, _z(DOOR_H)), Vector3(a0 - hw, DOOR_H, _z(DOOR_H)), "cal", Vector3(0, -1, 0))
	box(a0 - hw, DOWN, back - 0.06, DOOR_W, DOOR_H - DOWN, 0.06, DOOR)
	for col in range(2):                # its panels, and the step it shuts on
		for row in range(4):
			box(a0 - hw + 0.07 + col * 0.39, 0.14 + row * 0.48, back, 0.32, 0.4, 0.018, 0x47352a)
	box(a0 + hw - 0.13, 0.98, back, 0.035, 0.12, 0.045, 0x8a7a55)
	box(a0 - hw - 0.02, DOWN, back, DOOR_W + 0.04, 0.07 - DOWN, 0.2, 0x9a958b)

## the plaque of tiles over the door
func _plaque() -> void:
	_face(0)
	var y := 3.18
	var z := _z(y)
	box(a0 - 0.6, y, z - 0.05, 1.2, 0.36, 0.09, 0x4d3524)
	box(a0 - 0.55, y + 0.04, z, 1.1, 0.28, 0.052, 0xe9dcc0)
	_text("RELOJ", Vector3(a0, y + 0.245, z + 0.056), 64, 0x2c2118, 0.0019)
	_text("MUNICIPAL", Vector3(a0, y + 0.115, z + 0.056), 64, 0x2c2118, 0.0019)

# ---------------- the top body ----------------
## an arched window, dark behind its little sill (faces 0 and 2)
func _window(k: int) -> void:
	_face(k)
	var sill := 10.2
	var spring := 10.62
	var r := 0.26
	var z := _z(sill)
	var pts := PackedVector2Array([Vector2(a0 - r, sill), Vector2(a0 + r, sill), Vector2(a0 + r, spring)])
	for i in range(1, 8):
		var a := PI * i / 8.0
		pts.append(Vector2(a0 + cos(a) * r, spring + sin(a) * r))
	pts.append(Vector2(a0 - r, spring))
	slab(pts, z + 0.012, 0.06, 0x14161b)
	box(a0 - r - 0.06, sill - 0.06, z - 0.02, 2.0 * r + 0.12, 0.06, 0.09, "cal")

## a dial of the clock (faces 1 and 3): returns its two hands, the hour's and the minutes'
func _dial(k: int) -> Array:
	_face(k)
	var cy := 10.35
	var z := _z(cy - 0.6) + 0.01        # (the wall leans back: the dial stands upright, clear of it at its foot)
	slab(oval(a0, cy, 0.58, 0.58, 28), z + 0.05, 0.07, 0x2a2622)
	slab(oval(a0, cy, 0.5, 0.5, 28), z + 0.062, 0.0, DIAL)
	for i in range(12):
		var a := i * TAU / 12.0
		var long := 0.1 if i % 3 == 0 else 0.06
		tbox(Transform3D(Basis(Vector3(0, 0, 1), -a).scaled_local(Vector3(0.035, long, 0.01)), Vector3(a0 + sin(a) * (0.47 - long / 2.0), cy + cos(a) * (0.47 - long / 2.0), z + 0.068)), 0x1b1b1f)
	var pair: Array = []
	for hand: Array in [[0.07, 0.27], [0.045, 0.4]]:
		var pivot := Node3D.new()
		pivot.transform = _xf * Transform3D(Basis(), Vector3(a0, cy, z + 0.082))
		var arm := Parts.part("box", 0x1b1b1f, Vector3(0, float(hand[1]) / 2.0 - 0.05, 0), Vector3(float(hand[0]), float(hand[1]) + 0.1, 0.02))
		arm.visibility_range_end = 900.0          # (small as they are, they are the clock: seen from the far end of the square)
		arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivot.add_child(arm)
		add_child(pivot)
		pair.append(pivot)
	return pair

# ---------------- the iron on the top ----------------
func _crown() -> void:
	var y0 := TOP
	var c := 0.74                       # the cage, from the middle to a side
	var cage := 1.95                    # how high its lattice is
	var brim := y0 + cage
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var p := Vector3(sx * c, y0, sz * c)
			bar(p, p + Vector3(0, cage + 0.55, 0), 0.07, 0.07, IRON_BLACK)
			drum(p + Vector3(0, cage + 0.55, 0), 0.075, 0.0, 0.36, IRON_BLACK, 6)
			ball(p + Vector3(0, cage + 0.5, 0), 0.07, IRON_BLACK, 1.0, 6, 4)
			bar(Vector3(sx * c, brim, sz * c), Vector3(0, y0 + cage + 1.5, 0), 0.05, 0.05, IRON_BLACK)       # the pyramid the bell hangs in
	for k in range(4):
		var n: Vector2 = [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0)][k]
		var r := Vector2(n.y, -n.x)
		face(n * c - r * c, n * c + r * c, y0)
		for y: float in [0.06, cage * 0.5, cage - 0.04]:        # the rails
			box(0.0, y - 0.02, -0.02, 2.0 * c, 0.04, 0.04, IRON_BLACK)
		for half in range(2):           # the lattice: two panels, one over the other, each a row of crossed bars
			var ya := 0.08 + half * cage * 0.5
			var yb := ya + cage * 0.5 - 0.1
			for i in range(4):
				var xa := 2.0 * c * i / 4.0
				var xb := 2.0 * c * (i + 1) / 4.0
				bar(Vector3(xa, ya, 0), Vector3(xb, yb, 0), 0.022, 0.022, IRON_BLACK)
				bar(Vector3(xb, ya, 0), Vector3(xa, yb, 0), 0.022, 0.022, IRON_BLACK)
		# the brim: a wider rail, and its scallops hanging from it
		var b := c + 0.24
		face(n * b - r * b, n * b + r * b, brim)
		box(-0.03, -0.03, -0.03, 2.0 * b + 0.06, 0.06, 0.06, IRON_BLACK)
		for i in range(9):
			var x := 2.0 * b * (i + 0.5) / 9.0
			box(x - 0.07, -0.16, -0.012, 0.14, 0.13, 0.024, IRON_BLACK)
			box(x - 0.035, -0.23, -0.012, 0.07, 0.07, 0.024, IRON_BLACK)
		bar(Vector3(0.0, 0.0, 0.0), Vector3(0.24, 0.0, -0.24), 0.04, 0.04, IRON_BLACK)        # (the brim's corner stays, back to the cage's post)
	home()
	# the bell in the pyramid, the smaller one in the cage and the hammer's plate beside it
	var by := brim + 0.42
	bar(Vector3(0, by + 0.5, 0), Vector3(0, y0 + cage + 1.5, 0), 0.04, 0.04, IRON_BLACK)
	drum(Vector3(0, by, 0), 0.31, 0.17, 0.36, BRONZE, 12)
	drum(Vector3(0, by + 0.36, 0), 0.17, 0.09, 0.12, BRONZE, 12)
	ball(Vector3(0, by - 0.02, 0), 0.07, IRON_BLACK, 1.0, 6, 4)
	drum(Vector3(-0.2, y0 + 0.85, 0.1), 0.2, 0.11, 0.26, BRONZE, 10)
	drum(Vector3(-0.2, y0 + 1.11, 0.1), 0.11, 0.06, 0.08, BRONZE, 10)
	bar(Vector3(-0.2, y0 + 1.19, 0.1), Vector3(-0.2, y0 + cage * 0.5 + 0.5, 0.1), 0.03, 0.03, IRON_BLACK)
	bar(Vector3(-c, y0 + cage * 0.5 + 0.5, 0.1), Vector3(c, y0 + cage * 0.5 + 0.5, 0.1), 0.035, 0.035, IRON_BLACK)
	drum(Vector3(0.3, y0 + 0.9, -0.15), 0.17, 0.17, 0.03, 0xb9b4a6, 12)
	# the vane, the cross and the rod beside them
	var apex := y0 + cage + 1.5
	bar(Vector3(0, apex - 0.05, 0), Vector3(0, apex + 1.0, 0), 0.035, 0.035, IRON_BLACK)
	ball(Vector3(0, apex + 0.2, 0), 0.085, IRON_BLACK, 1.0, 8, 5)
	box(-0.3, apex + 0.42, -0.012, 0.6, 0.05, 0.024, IRON_BLACK)
	tri(Vector3(0.3, apex + 0.36, 0), Vector3(0.3, apex + 0.53, 0), Vector3(0.46, apex + 0.445, 0), IRON_BLACK, Vector3(0, 0, 1))
	tri(Vector3(0.3, apex + 0.36, 0), Vector3(0.46, apex + 0.445, 0), Vector3(0.3, apex + 0.53, 0), IRON_BLACK, Vector3(0, 0, -1))
	box(-0.14, apex + 0.78, -0.015, 0.28, 0.03, 0.03, IRON_BLACK)
	top = apex + 1.0
	bar(Vector3(-c, y0, c), Vector3(-c, y0 + 3.3, c), 0.02, 0.02, 0x8c8f93)
