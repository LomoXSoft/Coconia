extends "res://scripts/obra.gd"
## The little paved square between the Calle del Salvador and the parish church, and the passage beside the tower that
## leads from it to the church's west square (the user, 3 December 2026, with nine captures of Street View of
## November 2024 at «21 C. Salvador»: «En el circulo rojo me faltan los tres monolitos de piedra (uno parecido a un
## faro y dos parecidos a bancos) y el suelo empedrado»). Element 39.
##
## What it is: the reddish brick pavers of the pedestrian Salvador (empedrado.gd's own tiles, laid in the world's own
## grid, so the two floors run on into each other without a seam) from the street's floor to the church's north wall,
## the sacristy and the tower, and down the passage between the tower and the farmhouse block (salv_labor.gd) as far
## as the brick of the west square (iglesia.gd). Where it meets the street it comes down to the street's own floor
## over its first RAMP, so that there is no step to trip on. At the passage's mouth, across it, three posts of old
## grey-beige stone: a tall one in the middle, like a little lighthouse (a round shaft, a collar, a pointed cap), and a
## low round one like a stool on each side.
##
## Before the block's front, as the captures have them (the user, 3 December 2026: «Tenemos ya jardineras, se pueden
## reutilizar ahí. Y digo si a la señal y las plazas pintadas»): two bays for the disabled in grey setts, white lines
## round them and the wheelchair on a blue square in each; between them, a planter (props.gd "maceton", the darker
## shrub, standing in for the palm in its box) and the parking sign for the disabled (a blue plate, a white P and the
## wheelchair); along the block's wall, two of the round planters of the Calle Real (props.gd "maceton": a car knocks
## them over, as it does the others). The bins of the captures are not here. The ground east of the sacristy, where
## the church's parking bays are, is iglesia.gd's. No characters, no lamps. Nothing is entered; nothing is shut.
##
## Frame: origin at the farmhouse block's south-east corner (P5, at the passage's mouth), the world's own axes,
## y = 0 the ground there. Everything is measured from the church's frame (MapData.church: o, u, the tower) and from
## the Calle del Salvador's own nodes, not by eye.

const HOUSE := "cervantes_1"                # (the block beside it: its outline is the passage's west side)
const P5 := Vector2(2.11, 44.64)          # that block's south-east corner, where it should be
const BAND := 5.2                         # the street's own floor reaches 5.35 m from its middle (empedrado's brick on
                                          # the pedestrian stretch, the world's pavement on the car stretch): we lie 15 cm over it
const RAMP := 0.9                         # over this far from there the brick comes up from JOIN to BASE
const JOIN := 0.0                         # (the street's brick is 1.5 cm under the ground, its pavement 6: a lip under 2 cm)
const BASE := 0.045                       # the brick, over the ground
const EAST_LX := 12.6                     # the sacristy's east wall, in the church's frame: as far east as this goes
const SQUARE_LZ := -23.85                 # the west square's brick starts at -24 in the church's frame: 15 cm over it
const STONE_AT := [0.24, 0.5, 0.76]       # the three posts, along the mouth from the block's corner to the tower's
const P4 := Vector2(0.06, 21.21)          # the block's north-east corner: its front on the passage runs from here to P5
# the bays, measured along the block's front (s, from where the street's ramp ends) and out of it (t):
const BAYS := [[0.3, 2.8], [3.8, 6.3]]    # two, 2.5 m wide; the island between them keeps the brick
const BAY_T := [2.2, 7.2]                 # 5 m long, from a strip of brick 2.2 m wide along the wall
const ISLAND := Vector2(3.3, 3.25)        # the planter on the island...
const SIGN := Vector2(3.3, 2.4)           # ...and the sign by it, facing the street
const POTS := [Vector2(8.0, 1.0), Vector2(12.5, 1.0)]     # the round planters along the wall

var paved := 0.0                          # square metres of brick laid (for the self-test)
var stones: Array = []                    # where the three posts stand, on the map
var fits := false                         # the church, the street and the block where they should be
var _axis := PackedVector2Array()         # the Calle del Salvador's middle line, west to east (on the map)
var _ramp: Array = []                     # what of the map is within BAND + RAMP of it
var bays := 0                             # bays painted (for the self-test)
var sign_at := Vector2.ZERO               # where the sign stands, on the map
var pots: Array = []                      # where the planters stand, on the map (props.gd's, in world.extra_props)
var saffron_spot := Vector2.ZERO          # where its hidden saffron flower is (in the game's flowers, "id": "salv_atrio")
const SMALL_TOP := 0.335                  # the top of a low post's rounded cap, over the brick

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"suelo":            # the pedestrian Salvador's own brick pavers (empedrado.gd): world-laid, 2 m a tile
			var b := StandardMaterial3D.new()
			b.albedo_texture = load("res://assets/empedrado/ladrillo.png")
			b.uv1_triplanar = true
			b.uv1_world_triplanar = true
			b.uv1_scale = Vector3.ONE / 2.0
			b.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			b.roughness = 1.0
			m = b
		"adoquin":          # the bays' grey setts (empedrado.gd's grey pavers)
			var c := StandardMaterial3D.new()
			c.albedo_texture = load("res://assets/empedrado/adoquin_gris.png")
			c.uv1_triplanar = true
			c.uv1_world_triplanar = true
			c.uv1_scale = Vector3.ONE / 2.0
			c.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			c.roughness = 1.0
			m = c
		"silla":            # the wheelchair, white (drawn over a blue square; the MasAhorro's own)
			var sm := StandardMaterial3D.new()
			sm.albedo_texture = load("res://assets/masahorro/minusvalido.png")
			sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			sm.alpha_scissor_threshold = 0.5
			m = sm
		"piedra":           # the posts: old grey-beige stone
			m = _glow(Tex.mat("granular_concrete", Color(0.9, 0.84, 0.74)), 0.06)
		"pie":              # ...a little darker where the rain splashes it
			m = Tex.mat("granular_concrete", Color(0.72, 0.67, 0.6))
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	var ch: Dictionary = MapData.church
	if ch.is_empty():
		return
	var o := Vector2(float(ch["o"][0]), float(ch["o"][1]))
	var u := Vector2(float(ch["u"][0]), float(ch["u"][1])).normalized()
	var n := Vector2(-u.y, u.x)                       # (the church's +z: south, away from its north wall)
	var wid: float = float(ch["wid"])
	var tw: Array = ch["tower"]                       # [x0, x1, z0, z1] in the church's frame
	var cp := func(lx: float, lz: float) -> Vector2: return o + u * lx + n * lz
	# the block beside it: its outline, as salv_labor.gd told the map of it
	var block := PackedVector2Array()
	var lab = W.get("salv_labor")
	if lab != null and lab.outline.size() >= 3:
		block = PackedVector2Array(lab.outline)
	var corner := P5
	var bd := 99.0
	for q: Vector2 in block:
		if q.distance_to(P5) < bd:
			bd = q.distance_to(P5)
			corner = q
	_axis = _salvador(cp.call(4.0, -wid - 8.0))
	fits = block.size() >= 3 and bd < 1.0 and _axis.size() >= 3
	level = MapData.height(corner)
	transform = Transform3D(Basis.IDENTITY, Vector3(corner.x, level, corner.y))
	W.add_child(self)
	if _axis.size() < 2:
		return
	# the wedge: from the street's middle line down to the sacristy, the tower and the west square's brick, and far
	# west into the block (cut away below)
	var east_n: Vector2 = cp.call(EAST_LX, -wid - 30.0)
	var west_n: Vector2 = cp.call(-14.0, -wid - 30.0)
	var wedge := PackedVector2Array([east_n, cp.call(EAST_LX, -wid - 6.0), cp.call(5.5, -wid - 6.0),
		cp.call(5.5, float(tw[2])), cp.call(float(tw[0]), float(tw[2])), cp.call(float(tw[0]), SQUARE_LZ),
		cp.call(-14.0, SQUARE_LZ), west_n])
	var parts: Array = [_ccw(wedge)]
	# ...less all that is north of the street's middle, the street's own floor, and the block
	var far := PackedVector2Array()
	var a0: Vector2 = _axis[0]
	var a1: Vector2 = _axis[_axis.size() - 1]
	far.append(a0 + Vector2(-60.0, -120.0))
	far.append(a0 + (a0 - _axis[1]).normalized() * 60.0)
	for q in _axis:
		far.append(q)
	far.append(a1 + (a1 - _axis[_axis.size() - 2]).normalized() * 60.0)
	far.append(a1 + Vector2(60.0, -120.0))
	parts = _less(parts, _ccw(far))
	for band in Geometry2D.offset_polyline(_axis, BAND, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
		parts = _less(parts, band)
	if block.size() >= 3:
		parts = _less(parts, _ccw(block))
	for band in Geometry2D.offset_polyline(_axis, BAND + RAMP, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
		if not Geometry2D.is_polygon_clockwise(band):
			_ramp.append(band)
	for part: PackedVector2Array in parts:
		_put(part)
	var p4 := P4
	bd = 99.0
	for q: Vector2 in block:
		if q.distance_to(P4) < bd:
			bd = q.distance_to(P4)
			p4 = q
	fits = fits and bd < 1.0
	_aparcamiento(p4, corner)
	# the three posts across the passage's mouth, from the block's corner to the tower's
	var tower_sw: Vector2 = cp.call(float(tw[0]), float(tw[3]))
	for k in range(3):
		var at: Vector2 = corner.lerp(tower_sw, float(STONE_AT[k]))
		stones.append(at)
		_poste(at - corner, k == 1)
		yard.append(at)
	_saffron(stones[0] - corner)
	_commit()

## A saffron flower hidden on top of the low post on the block's side (the user, 3 December 2026: «Visto bueno,
## azafrán encima de uno de los monolitos pequeños»). The game's to take away; it counts once a game, as the other
## hidden ones. `at`: in this frame.
func _saffron(at: Vector2) -> void:
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = Vector3(at.x, ground(at.x, at.y) + BASE + SMALL_TOP, at.y)
	add_child(flower)
	saffron_spot = spot(at.x, at.y)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "salv_atrio", "hidden": true})      # (hidden: Sistemas keeps count of these)

## the Calle del Salvador's middle line near a spot: its pieces' nodes, west to east (the street runs west-north-west
## to east-south-east here, its nodes one after another in x)
func _salvador(near: Vector2) -> PackedVector2Array:
	var pts: Array = []
	for r in MapData.roads:
		if not String(r.get("n", "")).contains("Salvador"):
			continue
		var p: PackedInt32Array = r["p"]
		var close := false
		for i in p:
			if (MapData.nodes[i] as Vector2).distance_to(near) < 40.0:
				close = true
				break
		if not close:
			continue
		for i in p:
			var q: Vector2 = MapData.nodes[i]
			var dup := false
			for e: Vector2 in pts:
				if e.distance_to(q) < 0.05:
					dup = true
					break
			if not dup:
				pts.append(q)
	pts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	return PackedVector2Array(pts)

func _ccw(p: PackedVector2Array) -> PackedVector2Array:
	if Geometry2D.is_polygon_clockwise(p):
		p.reverse()
	return p

## what is left of the pieces once a polygon is taken from them (holes, which come back clockwise, are dropped)
func _less(parts: Array, cut: PackedVector2Array) -> Array:
	var out: Array = []
	for part: PackedVector2Array in parts:
		for piece in Geometry2D.clip_polygons(part, cut):
			if piece.size() >= 3 and not Geometry2D.is_polygon_clockwise(piece):
				out.append(piece)
	return out

## how far over the ground the brick is at a spot of the map: BASE, but for the first RAMP from the street's floor
func _lift(q: Vector2) -> float:
	var d := 1e9
	for i in range(_axis.size() - 1):
		var a: Vector2 = _axis[i]
		var b: Vector2 = _axis[i + 1]
		var t := clampf((q - a).dot(b - a) / maxf((b - a).length_squared(), 0.0001), 0.0, 1.0)
		d = minf(d, q.distance_to(a + (b - a) * t))
	return lerpf(JOIN, BASE, clampf((d - BAND) / RAMP, 0.0, 1.0))

## the relief's facets under a rectangle of the map (the ground's own triangles: a floor cut along them neither floats
## nor sinks)
func _facets(box: Rect2) -> Array:
	var out: Array = []
	var g: float = MapData.rg
	for i in range(int(floor((box.position.x - MapData.rx0) / g)), int(floor((box.end.x - MapData.rx0) / g)) + 1):
		for j in range(int(floor((box.position.y - MapData.rz0) / g)), int(floor((box.end.y - MapData.rz0) / g)) + 1):
			var a := Vector2(MapData.rx0 + i * g, MapData.rz0 + j * g)
			out.append(_ccw(PackedVector2Array([a, a + Vector2(g, 0), a + Vector2(g, g)])))
			out.append(_ccw(PackedVector2Array([a, a + Vector2(g, g), a + Vector2(0, g)])))
	return out

## a piece of the floor (on the map) laid on the ground: cut where the ramp ends and along the relief's facets;
## `extra`: this far over the brick (what is painted or laid on it)
func _put(poly: PackedVector2Array, key = "suelo", extra := 0.0) -> void:
	pieces += 1
	var parts: Array = [poly]
	for band: PackedVector2Array in _ramp:
		var next: Array = []
		for part: PackedVector2Array in parts:
			for piece in Geometry2D.intersect_polygons(part, band):
				next.append(piece)
			for piece in Geometry2D.clip_polygons(part, band):
				next.append(piece)
		parts = next
	var o := Vector2(transform.origin.x, transform.origin.z)
	for part: PackedVector2Array in parts:
		if part.size() < 3 or Geometry2D.is_polygon_clockwise(part):
			continue
		var box := Rect2(part[0], Vector2.ZERO)
		for q in part:
			box = box.expand(q)
		for facet: PackedVector2Array in _facets(box):
			for piece in Geometry2D.intersect_polygons(part, facet):
				if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
					continue
				var idx := Geometry2D.triangulate_polygon(piece)
				for t in range(0, idx.size(), 3):
					var v: Array = []
					for k in range(3):
						var q: Vector2 = piece[idx[t + k]]
						v.append(Vector3(q.x - o.x, MapData.height(q) - level + _lift(q) + extra, q.y - o.y))
					if extra == 0.0:
						paved += absf((piece[idx[t + 1]] - piece[idx[t]]).cross(piece[idx[t + 2]] - piece[idx[t]])) * 0.5
					tri(v[0], v[1], v[2], key, Vector3.UP)

## one of the posts: the tall one like a little lighthouse, the low ones like stools
func _poste(at: Vector2, tall: bool) -> void:
	var g := ground(at.x, at.y) + BASE
	var f := Vector3(at.x, g - 0.06, at.y)
	if tall:
		drum(f, 0.16, 0.155, 0.2, "pie")                                  # its foot
		drum(Vector3(at.x, g + 0.14, at.y), 0.125, 0.115, 0.64, "piedra")   # the shaft
		drum(Vector3(at.x, g + 0.78, at.y), 0.15, 0.15, 0.06, "piedra")     # the collar
		drum(Vector3(at.x, g + 0.84, at.y), 0.1, 0.1, 0.08, "piedra")       # the neck
		drum(Vector3(at.x, g + 0.92, at.y), 0.135, 0.03, 0.15, "piedra")    # the pointed cap
		ball(Vector3(at.x, g + 1.07, at.y), 0.035, "piedra")
		solid(Vector3(at.x, g + 0.55, at.y), Vector3(0.3, 1.1, 0.3))
	else:
		drum(f, 0.15, 0.135, 0.3, "pie")                                  # the body
		drum(Vector3(at.x, g + 0.24, at.y), 0.17, 0.17, 0.05, "piedra")     # its rim
		ball(Vector3(at.x, g + 0.29, at.y), 0.15, "piedra", 0.3)           # its rounded top
		solid(Vector3(at.x, g + 0.17, at.y), Vector3(0.34, 0.34, 0.34))

# ---------------- the bays for the disabled, their sign, the planters ----------------
## the bays before the block's front `a`-`b` (its north-east and south-east corners, on the map), the planter and the
## sign on the island between them, the round planters along the wall
func _aparcamiento(a: Vector2, b: Vector2) -> void:
	var f := (b - a).normalized()                 # along the front, away from the street
	var e := Vector2(f.y, -f.x)                   # out of it, into the little square (east)
	if e.x < 0.0:
		e = -e
	var s0 := 0.0                                 # where the street's ramp ends along the front
	while s0 < a.distance_to(b) and _lift(a + f * s0) < BASE - 0.0001:
		s0 += 0.05
	var at := func(s: float, t: float) -> Vector2: return a + f * (s0 + s) + e * t
	var o := Vector2(transform.origin.x, transform.origin.z)
	var rect := func(s1: float, s2: float, t1: float, t2: float) -> PackedVector2Array:
		return _ccw(PackedVector2Array([at.call(s1, t1), at.call(s2, t1), at.call(s2, t2), at.call(s1, t2)]))
	home()
	for bay: Array in BAYS:
		var s1: float = bay[0]
		var s2: float = bay[1]
		_put(rect.call(s1, s2, BAY_T[0], BAY_T[1]), "adoquin", 0.015)                 # the setts
		for line: Array in [[s1, s1 + 0.1, BAY_T[0], BAY_T[1]], [s2 - 0.1, s2, BAY_T[0], BAY_T[1]], [s1, s2, BAY_T[0], BAY_T[0] + 0.1]]:
			_put(rect.call(line[0], line[1], line[2], line[3]), 0xf2f2ee, 0.03)      # the white lines
		var sm: float = (s1 + s2) / 2.0
		_put(rect.call(sm - 0.55, sm + 0.55, BAY_T[0] + 0.6, BAY_T[0] + 1.7), 0x2f63b5, 0.03)      # the blue square
		var c: Vector2 = at.call(sm, BAY_T[0] + 1.15) - o
		var up := -e                              # (read from the bay's mouth, looking at the wall)
		var r := Vector2(e.y, -e.x)
		var y := ground(c.x, c.y) + _lift(c + o) + 0.045
		var h := 0.45
		var k0 := up * h - r * h
		var k1 := up * h + r * h
		quad(Vector3(c.x + k0.x, y, c.y + k0.y), Vector3(c.x + k1.x, y, c.y + k1.y), Vector3(c.x - k0.x, y, c.y - k0.y), Vector3(c.x - k1.x, y, c.y - k1.y),
			"silla", Vector3.UP, [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		bays += 1
	# the planter on the island and the sign by it
	_furniture(["maceton", at.call(ISLAND.x, ISLAND.y), 0.0, 1])
	sign_at = at.call(SIGN.x, SIGN.y)
	_senal(sign_at - o, -f)
	for p: Vector2 in POTS:
		_furniture(["maceton", at.call(p.x, p.y), 0.0, 0])

## a street prop, unless there is one already within a step of it (props.gd places and knocks them over)
func _furniture(row: Array) -> void:
	var near := 99.0
	for e in W.extra_props:
		near = minf(near, (row[1] as Vector2).distance_to(e[1]))
	if near > 0.6:
		W.extra_props.append(row)
		pots.append(row[1])

## the parking sign for the disabled: a grey post, a blue plate in a white rim, a white P and the wheelchair under its
## bowl; `at` in this frame, `look` the way it faces (towards the street)
func _senal(at: Vector2, look: Vector2) -> void:
	home()
	var g := ground(at.x, at.y) + BASE
	drum(Vector3(at.x, g - 0.1, at.y), 0.03, 0.03, 2.5, 0x9aa0a6, 8)
	var d := Vector2(look.y, -look.x)            # (face(): +z = (-d.y, d.x) = look)
	face(at - d * 0.25, at + d * 0.25, g)
	box(-0.02, 1.78, 0.035, 0.54, 0.68, 0.02, 0xf4f4f0)        # the white rim
	box(0.0, 1.8, 0.055, 0.5, 0.64, 0.012, 0x2f63b5)          # the blue plate
	box(0.13, 1.98, 0.067, 0.07, 0.38, 0.008, 0xf4f4f0)        # the P: its stem...
	box(0.13, 2.29, 0.067, 0.2, 0.07, 0.008, 0xf4f4f0)         # ...its top...
	box(0.13, 2.13, 0.067, 0.2, 0.07, 0.008, 0xf4f4f0)         # ...its middle...
	box(0.31, 2.13, 0.067, 0.07, 0.23, 0.008, 0xf4f4f0)        # ...and its bowl's back
	quad(Vector3(0.3, 1.84, 0.076), Vector3(0.46, 1.84, 0.076), Vector3(0.46, 2.0, 0.076), Vector3(0.3, 2.0, 0.076),
		"silla", Vector3(0, 0, 1), [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])      # the wheelchair
	home()
	solid(Vector3(at.x, g + 1.2, at.y), Vector3(0.08, 2.4, 0.08))
	yard.append(spot(at.x, at.y))
