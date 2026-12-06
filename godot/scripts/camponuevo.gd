extends "res://scripts/obra.gd"
## The town's football ground, "el campo nuevo" (the user, 28 November 2026, with the aerial picture of it and six
## photographs of its inside: "aprovechando que tenemos el Polideportivo podemos hacer el campo nuevo de fútbol, que
## está al lado. Aunque esté la puerta abierta será mejor hagamos que se pueda «entrar» y ver el «exterior» ... Porque
## me gustaría poner eventos aquí en el futuro y será más fácil si dentro del juego es un recinto aparte"). North of
## the Polideportivo Municipal (polideportivo.gd), across its street, east of the Camino Viejo de Tembleque.
##
## Two of it are built from this one script:
##   - the one in the town (this script, `build`): what is seen from the streets and from above. Its white walls all
##     round, three blue sheet gates on the Camino, the way in on the south -- a blue gate set back between the two
##     ticket boxes, its wicket open, CAMPO DE FÚTBOL painted on the wall either side --, the back of the stand on the
##     Camino (white wall, a band of little windows, cream wall, mesh on top, the rust-red lattice masts the roof
##     hangs from), the four lattice towers of the floodlights, the pitch and what stands on it. It lies on the
##     ground as the relief has it (no rebake); nobody gets in: its walls are solid and the wicket is the green arrow.
##   - the one you walk in (camponuevo_dentro.gd, `plano`): the same ground on one level floor, far out in the
##     fields, open to the sky (the sun shines on it), with the stand's rows as floors, the seats, the advert boards
##     (the game's own shops) and the things that show over its walls.
## Frame (u, v): u to the east across the pitch, v to the south along it, from the centre spot (O on the map); y = 0
## the ground before the gate. Measures: the PNOA orthophoto (tools/ign/campo_nuevo.jpg) resampled into this frame;
## Street View (November 2024) along the Camino and the Polideportivo's street; the user's photographs for the inside.
## No real mark anywhere: our own emblem where the gate has the five rings, the game's own shops on the boards.

const NAME := "CAMPO DE FÚTBOL"
const O := Vector2(-8.26, -1120.52)
const EU := Vector2(0.98629, 0.16505)
const EV := Vector2(-0.16505, 0.98629)
const DIR := "res://assets/camponuevo/"
const HALF_W := 30.8                # the field of play: half its width...
const HALF_L := 48.0                # ...and half its length
const TURF_U := 33.0                # the turf
const TURF_V := 50.0
const RAIL := 0.35                  # the rail round it stands this far outside the turf
const WEST := -47.2                 # the outer faces of its walls
const NORTH := -61.8
const SOUTH := 66.5
const EAST: Array = [Vector2(63.1, -61.8), Vector2(63.1, 17.0), Vector2(62.5, 24.0), Vector2(59.2, 44.4), Vector2(58.6, 48.2), Vector2(58.6, 66.5)]      # the east wall, north to south (the workshop's blank wall stands 25 cm behind its slanting stretch)
const INNER := 44.5                 # the wall between the pitch and the courts
const COURTS_S := 47.5              # ...and where it turns east
const WALL := 3.0
const THICK := 0.22
const ST_V0 := -40.5                # the stand: from here...
const ST_V1 := 36.7                 # ...to here, its back on the Camino's wall
const ST_FRONT := -36.2             # its front wall
const ROWS := 10
const TREAD := 0.85
const RISE := 0.4
const FIRST := 1.1                  # the first row's height
const TOP := 5.1                    # the walk at the top (FIRST + ROWS * RISE)
const PARAPET := 6.0                # the top of its back wall
const ROOF_V := 12.5                # the roof covers the middle, this far either way
const ROOF_BACK := 9.3
const ROOF_FRONT := 10.3
const ROOF_OUT := -32.0             # how far forward it comes
const FRAMES: Array = [-12.4, -6.2, 0.0, 6.2, 12.4]      # the masts behind the back wall and the trusses over the roof
const AISLES: Array = [-39.8, -26.0, -13.0, 0.0, 13.0, 24.5, 36.0]      # the stairs up the stand (the first and last run along its end walls)
const STAIRS: Array = [-26.0, -13.0, 0.0, 13.0, 24.5]    # ...and the ones with steps down to the walk before it
const STAIR_W := 1.6
const STAIR_RUN := 1.2
const GATE_U0 := 14.2               # the way in: the gate between the two ticket boxes, set back from the wall
const GATE_U1 := 20.3
const GATE_V := 61.5
const GATE_H := 2.85
const WICKET_U := 16.55             # the gate's wicket, open
const WICKET_W := 0.95
const WICKET_H := 1.95
const CAMINO_V := -48.3             # the wicket in the gate on the Camino, at the top of the ground: the other way in
const WING_W0 := 9.2                # the two ticket boxes
const WING_E1 := 25.8
const BAR: Array = [-37.0, 61.5, -27.5, 66.28]           # the bar in the south-west corner (u0, v0, u1, v1)
const TOWERS: Array = [Vector2(-39.0, -57.0), Vector2(-38.5, 56.0), Vector2(40.5, -57.0), Vector2(40.5, 56.5)]
const TOWER_H := 17.0
const LETTER := 0.0079              # the painted words: metres to a pixel (capitals 1.2 m tall)
const WHITE := 0xf1f1ec
const ORANGE := 0xe8862a
const BLUE := 0x2a5cc0

var plano := false                  # the set: everything on one level floor (camponuevo_dentro.gd)
var at := O                         # where its centre spot is, on the map
var dentro                          # the one you walk in
var door: Vector2                   # its wicket, on the map
var camino                          # the way in by the gate on the Camino (the set's own place for it: camponuevo_dentro.gd Camino)
var blocks: Array = []              # the outlines of what it builds, on the map (the little map, the self-test)
var trees := 0
var seats := 0
var boards := 0
var towers := 0
var gates := 0
var lit := false                    # the floodlights, on
var _lights: Array = []
var _sy := 0.0                      # the stand's own floor, in the frame

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"blanco":           # its walls
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.96, 0.93)), 0.12)
		"crema":            # the stand's back, over the windows
			m = Tex.mat("painted_plaster_wall", Color(0.93, 0.88, 0.76))
		"ladrillo":
			m = Tex.mat("brick_wall_003@0.9", Color(0.95, 0.82, 0.74))
		"hormigon":
			m = Tex.mat("granular_concrete", Color(0.8, 0.8, 0.78))
		"grada":            # the stand's steps
			m = Tex.mat("granular_concrete", Color(0.86, 0.85, 0.82))
		"cn_pav":        # the red concrete round the pitch
			m = W._tmat(0xc9988a, "pavement", 2.4)
		"cn_cemento":
			m = W._tmat(0xbdb9b0, "asphalt", 2.0)
		"asfalto":
			m = W._tmat(0x6f6c73, "asphalt", 3.0)
		"cn_raya", "cn_raya7", "cn_franja":     # paint on the ground: the white lines, the seven-a-side's orange ones, the red stripe before the gate
			m = (super({"cn_raya": WHITE, "cn_raya7": ORANGE, "cn_franja": 0xb8554a}[String(key)]) as Material).duplicate()
		"tierra":           # the fields' own earth (round the set)
			m = W._earth_mat()
		"frontis":          # the brick gables of the Polideportivo's roofs (the set's backdrop), seen from either side
			var wm := StandardMaterial3D.new()
			wm.albedo_color = Color(0.72, 0.42, 0.3)
			wm.cull_mode = BaseMaterial3D.CULL_DISABLED
			wm.roughness = 0.9
			m = wm
		"losa":
			m = W._tmat(0xd2ccc0, "pavement", 1.2)
		"cn_cesped_a":
			m = W._tmat(0x3f8f3d, "grass", 2.2)
		"cn_cesped_b":
			m = W._tmat(0x357f36, "grass", 2.2)
		"cn_tenis":
			m = W._tmat(0x4d8a6c, "asphalt", 2.0)
		"cn_tenis_rojo":
			m = W._tmat(0xb4614c, "asphalt", 2.0)
		"hoja":
			m = W._tmat(0x5f8a3e, "leaf", 1.5)
		"chopo":
			m = W._tmat(0x6c9a44, "leaf", 1.3)
		"azul", "chapa", "visera":      # ribbed sheet: the gates, the stand's back under the roof, the roof
			var base := Color(0.17, 0.37, 0.76) if String(key) == "azul" else (Color(0.7, 0.72, 0.73) if String(key) == "chapa" else Color(0.1, 0.14, 0.27))
			var img := Image.create(8, 2, false, Image.FORMAT_RGB8)
			for x in range(8):
				var c := base.darkened(0.24) if x == 0 else (base.darkened(0.08) if x == 1 or x == 7 else base)
				img.set_pixel(x, 0, c)
				img.set_pixel(x, 1, c)
			img.generate_mipmaps()
			var sm := StandardMaterial3D.new()
			sm.albedo_texture = ImageTexture.create_from_image(img)
			sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			sm.uv1_triplanar = true
			sm.uv1_scale = Vector3.ONE / 0.3
			sm.roughness = 0.6
			sm.metallic = 0.2
			if String(key) == "visera":
				sm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = sm
		"oxido":            # the lattice masts and trusses, rust-red
			var om := StandardMaterial3D.new()
			om.albedo_color = Color(0.46, 0.2, 0.15)
			om.roughness = 0.8
			m = om
		"galva":            # galvanised tube: the rail, the towers
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.68, 0.7, 0.72)
			gm.roughness = 0.45
			gm.metallic = 0.5
			m = gm
		"malla", "red", "poli":         # mesh fences, the goals' nets, the dugouts' clear sheet
			var tm := StandardMaterial3D.new()
			tm.albedo_color = Color(0.62, 0.66, 0.68, 0.34) if String(key) == "malla" else (Color(0.97, 0.97, 0.97, 0.3) if String(key) == "red" else Color(0.86, 0.9, 0.92, 0.42))
			tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			tm.cull_mode = BaseMaterial3D.CULL_DISABLED
			tm.roughness = 0.35 if String(key) == "poli" else 0.9
			m = tm
		"vidrio":
			var vm := StandardMaterial3D.new()
			vm.albedo_color = Color(0.2, 0.24, 0.27)
			vm.roughness = 0.3
			vm.metallic_specular = 0.6
			m = vm
		"foco":             # the floodlights' glass: bright when they are on (_process)
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(0.86, 0.87, 0.84)
			fm.emission_enabled = true
			fm.emission = Color(1.0, 0.97, 0.88)
			fm.emission_energy_multiplier = 0.0
			m = fm
		"anuncios":         # the advert boards: the Polideportivo's sheet of the game's own shops (tools/polideportivo/dibujos.py)
			var am := StandardMaterial3D.new()
			am.albedo_texture = load("res://assets/polideportivo/anuncios.png")
			am.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			am.roughness = 0.85
			m = am
		"letras_campo", "letras_futbol", "letras_bar", "emblema":      # paint on the wall (tools/camponuevo/dibujos.py); our own emblem on the gate
			var lm := StandardMaterial3D.new()
			lm.albedo_texture = load("res://assets/polideportivo/emblema.png" if String(key) == "emblema" else DIR + String(key).trim_prefix("letras_") + ".png")
			lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			lm.alpha_scissor_threshold = 0.5
			lm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			lm.roughness = 0.9
			if String(key) == "emblema":
				lm.albedo_color = Color(0.25, 0.35, 0.6)
			m = lm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	at = O
	level = MapData.height(map_at(WICKET_U, GATE_V + 2.5))
	transform = Transform3D(Basis(Vector3(EU.x, 0, EU.y), Vector3.UP, Vector3(EV.x, 0, EV.y)), Vector3(at.x, level, at.y))
	W.add_child(self)
	door = map_at(WICKET_U, GATE_V + 0.15)
	_all()
	_outside()
	home()
	_commit()
	dentro = load("res://scripts/camponuevo_dentro.gd").new()      # (the arrow stands before the wicket, in the gate's recess)
	dentro.build_set(world, door, map_at(WICKET_U, SOUTH + 0.8), atan2(EV.x, EV.y))      # (out on the pavement before the recess, your back to the gate: the game's camera, behind you, has room over the gate)
	dentro.open = true                                 # (no hours: the user asked for a way in, and gave none)
	dentro.side_door(map_at(WEST - 0.2, CAMINO_V), map_at(WEST - 2.2, CAMINO_V), atan2(-EU.x, -EU.y))      # (out on the paving at the wall's foot, your back to the gate)
	camino = dentro.camino
	_tell_map()

## everything inside its walls, and the walls: the same in the town and in the set
func _all() -> void:
	_grounds()
	_pitch()
	_walls()
	_gate()
	_stand()
	_rail()
	_goals()
	_dugouts()
	for c: Vector2 in TOWERS:
		_tower(c)
	_east()
	_bar()
	_trees()
	if plano:
		_boards()

# ---------------- the frame ----------------
## a spot of the ground (u, v) on the map
func map_at(u: float, v: float) -> Vector2:
	return at + EU * u + EV * v

## a spot of the map in the ground's frame
func to_uv(p: Vector2) -> Vector2:
	var d := p - at
	return Vector2(d.dot(EU), d.dot(EV))

## how high the ground is there, from the frame's floor: the relief in the town, nothing in the set
func ground(x: float, z: float) -> float:
	return 0.0 if plano else MapData.height(map_at(x, z)) - level

## the highest ground under a rectangle of the frame (what stands level on a slope stands on that)
func _base(u0: float, v0: float, u1: float, v1: float) -> float:
	if plano:
		return 0.0
	var top := -1e9
	for i in range(7):
		for j in range(7):
			top = maxf(top, ground(lerpf(u0, u1, i / 6.0), lerpf(v0, v1, j / 6.0)))
	return top

# ---------------- laying things on the ground ----------------
## a flat thing lying on the ground with this outline (u, v), `lift` over it: cut along the relief's facets in the
## town, one flat piece in the set
func _lay(uv_pts: Array, lift: float, key) -> void:
	if plano:
		flat(PackedVector2Array(uv_pts), lift, key)
		return
	var wpoly := PackedVector2Array()
	for q: Vector2 in uv_pts:
		wpoly.append(map_at(q.x, q.y))
	if wpoly.size() < 3:
		return
	pieces += 1
	if Geometry2D.is_polygon_clockwise(wpoly):
		wpoly.reverse()
	var bx := Rect2(wpoly[0], Vector2.ZERO)
	for q in wpoly:
		bx = bx.expand(q)
	var g: float = MapData.rg
	for i in range(int(floor((bx.position.x - MapData.rx0) / g)), int(floor((bx.end.x - MapData.rx0) / g)) + 1):
		for j in range(int(floor((bx.position.y - MapData.rz0) / g)), int(floor((bx.end.y - MapData.rz0) / g)) + 1):
			var cell := Vector2(MapData.rx0 + i * g, MapData.rz0 + j * g)
			for facet in [PackedVector2Array([cell, cell + Vector2(g, 0), cell + Vector2(g, g)]), PackedVector2Array([cell, cell + Vector2(g, g), cell + Vector2(0, g)])]:
				if Geometry2D.is_polygon_clockwise(facet):
					facet.reverse()
				for piece in Geometry2D.intersect_polygons(wpoly, facet):
					if piece.size() < 3 or Geometry2D.is_polygon_clockwise(piece):
						continue
					var idx := Geometry2D.triangulate_polygon(piece)
					for t in range(0, idx.size(), 3):
						tri(_on(piece[idx[t]], lift), _on(piece[idx[t + 1]], lift), _on(piece[idx[t + 2]], lift), key, Vector3.UP)

## a spot on the map as a point of the frame, `lift` over the ground there
func _on(w: Vector2, lift: float) -> Vector3:
	var f := to_uv(w)
	return Vector3(f.x, MapData.height(w) - level + lift, f.y)

func _rect(u0: float, v0: float, u1: float, v1: float) -> Array:
	return [Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1)]

## a line painted on the ground from a to b (u, v)
func _line(a: Vector2, b: Vector2, lift: float, key = "cn_raya", w := 0.12) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x) * w / 2.0
	_lay([a - n - d * w / 2.0, b - n + d * w / 2.0, b + n + d * w / 2.0, a + n - d * w / 2.0], lift, key)

## an arc painted on the ground: round `c`, from angle a0 to a1 (from +u towards +v)
func _arc(c: Vector2, r: float, a0: float, a1: float, n: int, lift: float, key = "cn_raya", w := 0.12) -> void:
	for i in range(n):
		var t0 := lerpf(a0, a1, float(i) / n)
		var t1 := lerpf(a0, a1, float(i + 1) / n)
		var p0 := Vector2(cos(t0), sin(t0))
		var p1 := Vector2(cos(t1), sin(t1))
		_lay([c + p0 * (r - w / 2.0), c + p1 * (r - w / 2.0), c + p1 * (r + w / 2.0), c + p0 * (r + w / 2.0)], lift, key)

# ---------------- the ground ----------------
## (The floors inside its walls have names of their own, cn_...: in the town nobody stands on them, and the self-test
## leaves them out of the squares it keeps for people's feet -- SUELO_NO, data/aceras_suelos.json. In the set a deck
## holds people up.)
func _grounds() -> void:
	var t := THICK
	_lay(_rect(WEST + t, NORTH + t, -TURF_U, SOUTH - t), 0.06, "cn_pav")       # the red concrete round the turf: west (under the stand too)...
	_lay(_rect(TURF_U, NORTH + t, INNER, SOUTH - t), 0.06, "cn_pav")           # ...east...
	_lay(_rect(-TURF_U, NORTH + t, TURF_U, -TURF_V), 0.06, "cn_pav")           # ...north...
	_lay(_rect(-TURF_U, TURF_V, TURF_U, SOUTH - t), 0.06, "cn_pav")            # ...and south, to the gate
	# the courts' side: plain concrete from the inner wall to the east one
	var east: Array = [Vector2(INNER, NORTH + t)]
	for q: Vector2 in EAST:
		east.append(Vector2(q.x - t, clampf(q.y, NORTH + t, SOUTH - t)))
	east.append(Vector2(INNER, SOUTH - t))
	_lay(east, 0.06, "cn_cemento")
	_lay(_rect(10.0, 56.4, 22.0, 57.6), 0.075, "cn_franja")                          # the red stripe painted before the gate (the orthophoto)

func _pitch() -> void:
	# the turf, mown in bands across it
	for k in range(20):
		_lay(_rect(-TURF_U, -TURF_V + k * 5.0, TURF_U, -TURF_V + (k + 1) * 5.0), 0.045, "cn_cesped_a" if k % 2 == 0 else "cn_cesped_b")
	var y := 0.075
	# the seven-a-side pitches across each half, in orange, under the white lines
	var yo := 0.06
	for s in [-1.0, 1.0]:
		for v in [3.0, 45.0]:
			_line(Vector2(-HALF_W, s * v), Vector2(HALF_W, s * v), yo, "cn_raya7", 0.1)
		_line(Vector2(0.0, s * 3.0), Vector2(0.0, s * 45.0), yo, "cn_raya7", 0.1)
		for e in [-1.0, 1.0]:
			_line(Vector2(e * HALF_W, s * 12.0), Vector2(e * (HALF_W - 9.0), s * 12.0), yo, "cn_raya7", 0.1)
			_line(Vector2(e * HALF_W, s * 36.0), Vector2(e * (HALF_W - 9.0), s * 36.0), yo, "cn_raya7", 0.1)
			_line(Vector2(e * (HALF_W - 9.0), s * 12.0), Vector2(e * (HALF_W - 9.0), s * 36.0), yo, "cn_raya7", 0.1)
	# the eleven-a-side lines, in white
	_line(Vector2(-HALF_W, -HALF_L), Vector2(HALF_W, -HALF_L), y)
	_line(Vector2(-HALF_W, HALF_L), Vector2(HALF_W, HALF_L), y)
	_line(Vector2(-HALF_W, -HALF_L), Vector2(-HALF_W, HALF_L), y)
	_line(Vector2(HALF_W, -HALF_L), Vector2(HALF_W, HALF_L), y)
	_line(Vector2(-HALF_W, 0.0), Vector2(HALF_W, 0.0), y)
	_arc(Vector2.ZERO, 9.15, 0.0, TAU, 40, y)
	_lay(_rect(-0.16, -0.16, 0.16, 0.16), y, "cn_raya")
	for s in [-1.0, 1.0]:
		var gl: float = s * HALF_L
		_line(Vector2(-20.16, gl), Vector2(-20.16, gl - s * 16.5), y)             # the penalty area
		_line(Vector2(20.16, gl), Vector2(20.16, gl - s * 16.5), y)
		_line(Vector2(-20.16, gl - s * 16.5), Vector2(20.16, gl - s * 16.5), y)
		_line(Vector2(-9.16, gl), Vector2(-9.16, gl - s * 5.5), y)                # the goal area
		_line(Vector2(9.16, gl), Vector2(9.16, gl - s * 5.5), y)
		_line(Vector2(-9.16, gl - s * 5.5), Vector2(9.16, gl - s * 5.5), y)
		var spot_v: float = gl - s * 11.0
		_lay(_rect(-0.14, spot_v - 0.14, 0.14, spot_v + 0.14), y, "cn_raya")
		var mid := -PI / 2.0 if s > 0.0 else PI / 2.0                              # the arc: the part of the circle outside the area
		_arc(Vector2(0.0, spot_v), 9.15, mid - 0.926, mid + 0.926, 12, y)
		for e in [-1.0, 1.0]:                                                     # the corners
			var c := Vector2(e * HALF_W, gl)
			var a0 := atan2(-s, 0.0)
			var a1 := atan2(0.0, -e)
			if absf(a1 - a0) > PI:
				a1 += TAU if a1 < a0 else -TAU
			_arc(c, 1.0, a0, a1, 5, y)

# ---------------- walls ----------------
## A wall on the floor plan from a to b (u, v), `h` over the ground, its outer face on the line and its thickness
## inside it: seen from outside, a is its left end. In stretches, each on its own ground. Solid.
func _wall(a: Vector2, b: Vector2, h := WALL, key = "blanco", coping := true, thick := THICK) -> void:
	var ln := a.distance_to(b)
	if ln < 0.05:
		return
	var d := (b - a) / ln
	var n := int(ceil(ln / 6.0))
	for i in range(n):
		var p := a + d * (ln * i / n)
		var q := a + d * (ln * (i + 1) / n)
		var m := (p + q) / 2.0
		var g := maxf(ground(p.x, p.y), ground(q.x, q.y))
		var run := face(p, q)
		box(0.0, g - 1.2, -thick, run, h + 1.2, thick, key)
		if coping:
			box(-0.02, g + h, -thick - 0.04, run + 0.04, 0.06, thick + 0.08, "hormigon")
		home()
		var inward := Vector2(d.y, -d.x)
		solid(Vector3(m.x + inward.x * thick / 2.0, g + h / 2.0 - 0.4, m.y + inward.y * thick / 2.0), Vector3(run, h + 0.8, thick), atan2(-d.y, d.x))
		if not plano:
			yard.append(map_at(m.x, m.y))

## a sheet gate in a wall, shut: from a to b (as _wall), its two posts and the leaves' frames
func _sheet_gate(a: Vector2, b: Vector2, h: float, key = "azul", leaves := 2) -> void:
	var g := maxf(ground(a.x, a.y), ground(b.x, b.y))
	var d := (b - a).normalized()
	var run := face(a, b)
	box(0.0, g - 0.3, -0.16, run, h + 0.3, 0.06, key)
	for i in range(leaves + 1):                           # the frames' uprights
		var x := run * i / leaves
		box(clampf(x - 0.04, 0.0, run - 0.08), g, -0.1, 0.08, h, 0.07, key)
	box(0.0, g + h - 0.08, -0.1, run, 0.08, 0.07, key)
	box(0.0, g + 0.04, -0.1, run, 0.08, 0.07, key)
	box(-0.24, g - 1.0, -0.27, 0.25, h + 1.25, 0.32, "blanco")      # the posts (a centimetre into the opening: the walls' ends stay inside them, not on their faces)
	box(run - 0.01, g - 1.0, -0.27, 0.25, h + 1.25, 0.32, "blanco")
	home()
	var m := (a + b) / 2.0
	var inward := Vector2(d.y, -d.x)
	solid(Vector3(m.x + inward.x * 0.12, g + h / 2.0, m.y + inward.y * 0.12), Vector3(run + 0.5, h, 0.26), atan2(-d.y, d.x))
	gates += 1

func _walls() -> void:
	# the Camino's side, from the south (seen from the street, left to right): wall, the south gate, wall, the stand's
	# back (the stand builds it), wall, the north gate, wall
	_wall(Vector2(WEST, SOUTH), Vector2(WEST, 46.5))
	_sheet_gate(Vector2(WEST, 46.5), Vector2(WEST, 43.0), 2.7)
	_wall(Vector2(WEST, 43.0), Vector2(WEST, ST_V1))
	_wall(Vector2(WEST, ST_V0), Vector2(WEST, -47.0))
	_sheet_gate(Vector2(WEST, -47.0), Vector2(WEST, -51.6), 2.9)
	# ...a wicket in it, shut: the other way in (the user, 28 Nov 2026). Its frame, through the sheet, shows on both faces.
	var gw := maxf(ground(WEST, -47.0), ground(WEST, -51.6))
	for v in [CAMINO_V - 0.55, CAMINO_V + 0.5]:
		box(WEST - 0.175, gw + 0.02, v, 0.16, 2.03, 0.05, 0x1d4596)
	box(WEST - 0.175, gw + 2.0, CAMINO_V - 0.5, 0.16, 0.05, 1.0, 0x1d4596)
	_wall(Vector2(WEST, -51.6), Vector2(WEST, NORTH))
	# the north side
	_wall(EAST[0], Vector2(WEST, NORTH))
	# the east side
	for i in range(EAST.size() - 1):
		_wall(EAST[i], EAST[i + 1])
	# the south side: white to the gate's boxes and on past them, then the brick stretch with its grey gate
	_wall(Vector2(WEST, SOUTH), Vector2(WING_W0, SOUTH))
	_wall(Vector2(WING_E1, SOUTH), Vector2(46.5, SOUTH))
	_wall(Vector2(46.5, SOUTH), Vector2(49.6, SOUTH), WALL, "ladrillo")
	_sheet_gate(Vector2(49.6, SOUTH), Vector2(53.2, SOUTH), 2.6, "chapa")
	_wall(Vector2(53.2, SOUTH), Vector2((EAST[5] as Vector2).x, SOUTH), WALL, "ladrillo")
	# the wall between the pitch and the courts, a blue door in it
	_wall(Vector2(INNER, COURTS_S), Vector2(INNER, 0.6), 2.6)
	_wall(Vector2(INNER, -0.6), Vector2(INNER, NORTH + THICK), 2.6)
	var g := ground(INNER, 0.0)
	face(Vector2(INNER, 0.6), Vector2(INNER, -0.6))
	if plano:                                           # (in the set it stands open, its leaf swung out to the pitch: the way on to the courts -- 29 Nov 2026)
		box(0.0, g, -THICK - 1.2, 0.06, 2.08, 1.2, "azul")
	else:
		box(0.0, g, -0.14, 1.2, 2.1, 0.06, "azul")
	box(0.0, g + 2.1, -THICK, 1.2, 0.5, THICK, "blanco")
	home()
	if plano:
		solid(Vector3(INNER - THICK - 0.6, g + 1.05, 0.57), Vector3(1.2, 2.1, 0.08))
	else:
		solid(Vector3(INNER + 0.1, g + 1.3, 0.0), Vector3(0.2, 2.6, 1.2))
	_wall(Vector2(INNER, COURTS_S), Vector2((EAST[4] as Vector2).x - THICK, COURTS_S), 2.6)

# ---------------- the way in ----------------
func _gate() -> void:
	var g := ground(WICKET_U, GATE_V)
	var top := WALL + 0.25
	# the two ticket boxes: white, a flat lid; a blue shutter on the street, a barred window on the recess
	for w in [[WING_W0, GATE_U0], [GATE_U1, WING_E1]]:
		var u0: float = w[0]
		var u1: float = w[1]
		box(u0, g - 1.2, GATE_V, u1 - u0, top + 1.2, SOUTH - GATE_V, "blanco")
		box(u0 - 0.05, g + top, GATE_V - 0.05, u1 - u0 + 0.1, 0.08, SOUTH - GATE_V + 0.1, "hormigon")
		solid(Vector3((u0 + u1) / 2.0, g + top / 2.0, (GATE_V + SOUTH) / 2.0), Vector3(u1 - u0, top + 1.0, SOUTH - GATE_V))
	face(Vector2(WING_W0, SOUTH), Vector2(GATE_U0, SOUTH))                 # the west box's street face: its shutter by the corner
	_shutter(2.9, g + 1.0, 1.15, 1.15)
	face(Vector2(GATE_U1, SOUTH), Vector2(WING_E1, SOUTH))                 # the east box's
	_shutter(1.0, g + 1.0, 1.15, 1.15)
	face(Vector2(GATE_U0, SOUTH), Vector2(GATE_U0, GATE_V))                # the west box's face on the recess (it looks east)
	_shutter(1.9, g + 1.0, 1.1, 1.3)
	face(Vector2(GATE_U1, GATE_V), Vector2(GATE_U1, SOUTH))                # the east box's (it looks west): the ticket window, barred
	box(2.0, g + 1.05, 0.0, 1.2, 1.1, 0.02, "vidrio")
	for k in range(7):
		box(2.0 + k * 0.2 - 0.012, g + 1.05, 0.02, 0.024, 1.1, 0.03, BLUE)
	for e in [[1.92, 1.05, 0.08, 1.1], [3.2, 1.05, 0.08, 1.1], [1.92, 0.97, 1.36, 0.08], [1.92, 2.15, 1.36, 0.08]]:
		box(e[0], g + e[1], 0.0, e[2], e[3], 0.06, BLUE)
	home()
	# the gate: blue sheet from box to box, its wicket open
	var w0 := WICKET_U - WICKET_W / 2.0
	var w1 := WICKET_U + WICKET_W / 2.0
	face(Vector2(GATE_U0, GATE_V), Vector2(GATE_U1, GATE_V))               # (x from the west box; z out to the street)
	var run := GATE_U1 - GATE_U0
	var x0 := w0 - GATE_U0
	var x1 := w1 - GATE_U0
	box(0.0, g - 0.2, 0.0, x0, GATE_H + 0.2, 0.06, "azul")
	box(x1, g - 0.2, 0.0, run - x1, GATE_H + 0.2, 0.06, "azul")
	box(x0, g + WICKET_H, 0.0, x1 - x0, GATE_H - WICKET_H, 0.06, "azul")
	for x in [0.0, x0 - 0.07, x1, run - 0.07]:                             # the frames
		box(x, g, 0.06, 0.07, GATE_H, 0.05, "azul")
	box(0.0, g + GATE_H - 0.07, 0.06, run, 0.07, 0.05, "azul")
	box(x0 - 0.07, g + WICKET_H, 0.06, x1 - x0 + 0.14, 0.07, 0.05, "azul")
	box(x0 - 0.9, g, 0.02, 0.9, WICKET_H, 0.04, "azul")                    # the wicket's leaf, swung back against the gate
	# our own emblem beside it, and two blank plates
	quad(Vector3(x1 + 0.45, g + 1.55, 0.075), Vector3(x1 + 1.35, g + 1.55, 0.075), Vector3(x1 + 1.35, g + 2.15, 0.075), Vector3(x1 + 0.45, g + 2.15, 0.075), "emblema", Vector3(0, 0, 1),
		[Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	box(x1 + 0.12, g + 2.05, 0.06, 0.28, 0.2, 0.012, WHITE)
	box(x1 + 0.2, g + 1.5, 0.06, 0.2, 0.28, 0.012, WHITE)
	home()
	# the gate stops you; in the town the wicket too (the green arrow before it is the way in)
	solid(Vector3((GATE_U0 + w0) / 2.0, g + 1.4, GATE_V + 0.03), Vector3(w0 - GATE_U0, 2.9, 0.12))
	solid(Vector3((w1 + GATE_U1) / 2.0, g + 1.4, GATE_V + 0.03), Vector3(GATE_U1 - w1, 2.9, 0.12))
	solid(Vector3(WICKET_U, g + 1.4, GATE_V + 0.03), Vector3(WICKET_W, 2.9, 0.12))
	gates += 1
	# CAMPO DE FÚTBOL, painted on the wall either side of it
	# (both at one size, LETTER metres to a pixel of their pictures, each about the middle of where the real one is)
	for w in [["letras_campo", 7.7, WEST, GATE_U0], ["letras_futbol", 29.3, GATE_U1, 46.5]]:
		var tex: Texture2D = (_material(w[0]) as StandardMaterial3D).albedo_texture
		var half: float = (tex.get_width() if tex != null else 800) * LETTER / 2.0
		face(Vector2(w[2], SOUTH), Vector2(w[3], SOUTH))
		_paint(float(w[1]) - half - float(w[2]), float(w[1]) + half - float(w[2]), ground(w[1], SOUTH) + 0.85, w[0])
	home()

## a blue shutter on the wall being built: a board in its frame
func _shutter(x: float, y: float, w: float, h: float) -> void:
	box(x, y, 0.0, w, h, 0.03, BLUE)
	for e in [[x - 0.06, y - 0.06, w + 0.12, 0.06], [x - 0.06, y + h, w + 0.12, 0.06], [x - 0.06, y, 0.06, h], [x + w, y, 0.06, h]]:
		box(e[0], e[1], 0.0, e[2], e[3], 0.05, BLUE)

## words painted on the wall being built, from x0 to x1, their foot at y: as tall as the picture says
func _paint(x0: float, x1: float, y: float, key, out := 0.012) -> void:
	var tex: Texture2D = (_material(key) as StandardMaterial3D).albedo_texture
	var h: float = (x1 - x0) * tex.get_height() / float(tex.get_width()) if tex != null else 1.5
	pieces += 1
	quad(Vector3(x0, y, out), Vector3(x1, y, out), Vector3(x1, y + h, out), Vector3(x0, y + h, out), key, Vector3(0, 0, 1),
		[Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])

# ---------------- the stand ----------------
func _stand() -> void:
	var sy := _base(WEST, ST_V0, ST_FRONT, ST_V1)
	_sy = sy
	var long := ST_V1 - ST_V0
	var low := sy - 1.6
	# the steps, the walk at the top, the back wall
	for k in range(ROWS):
		var u1 := ST_FRONT - k * TREAD
		box(u1 - TREAD, low, ST_V0, TREAD, sy + FIRST + k * RISE - low, long, "grada")
	var back := ST_FRONT - ROWS * TREAD
	box(WEST + 0.3, low, ST_V0, back - WEST - 0.3, sy + TOP - low, long, "grada")
	box(WEST, low, ST_V0, 0.3, sy + 3.03 - low, long, "blanco")        # (white up to the windows, cream from there up: the wall itself, no skin over it)
	box(WEST, sy + 3.03, ST_V0, 0.3, PARAPET - 3.03, long, "crema")
	box(WEST - 0.02, sy + PARAPET, ST_V0, 0.34, 0.06, long, "hormigon")
	solid(Vector3(WEST + 0.15, sy + PARAPET / 2.0 + 0.5, (ST_V0 + ST_V1) / 2.0), Vector3(0.3, PARAPET + 1.0, long))
	# its front: white, a blue rail over it between the stairs
	box(ST_FRONT, low, ST_V0, 0.12, sy + FIRST + 0.02 - low, long, "blanco")
	var edges: Array = [ST_V0]
	for s: float in STAIRS:
		edges.append(s - STAIR_W / 2.0)
		edges.append(s + STAIR_W / 2.0)
	edges.append(ST_V1)
	for i in range(0, edges.size(), 2):
		var v0: float = edges[i]
		var v1: float = edges[i + 1]
		bar(Vector3(ST_FRONT + 0.06, sy + FIRST + 0.95, v0), Vector3(ST_FRONT + 0.06, sy + FIRST + 0.95, v1), 0.05, 0.05, BLUE)
		bar(Vector3(ST_FRONT + 0.06, sy + FIRST + 0.5, v0), Vector3(ST_FRONT + 0.06, sy + FIRST + 0.5, v1), 0.035, 0.035, BLUE)
		var n := maxi(1, int(round((v1 - v0) / 2.4)))
		for j in range(n + 1):
			box(ST_FRONT + 0.035, sy + FIRST, lerpf(v0, v1, float(j) / n) - 0.025, 0.05, 0.95, 0.05, BLUE)
		solid(Vector3(ST_FRONT + 0.06, sy + 1.0, (v0 + v1) / 2.0), Vector3(0.14, 2.3, v1 - v0))
	# the stairs down to the walk before it, and the stairs up the stand: a half step on every row
	for s: float in STAIRS:
		for j in range(4):
			box(ST_FRONT + 0.12 + j * 0.3, low, s - STAIR_W / 2.0, 0.3, sy + FIRST - (j + 1) * 0.22 - low, STAIR_W, "grada")
		for e in [-1.0, 1.0]:
			bar(Vector3(ST_FRONT + 0.06, sy + FIRST + 0.95, s + e * STAIR_W / 2.0), Vector3(ST_FRONT + 1.3, sy + 1.0, s + e * STAIR_W / 2.0), 0.05, 0.05, BLUE)
			box(ST_FRONT + 1.275, sy, s + e * STAIR_W / 2.0 - 0.025, 0.05, 1.0, 0.05, BLUE)
	for a: float in AISLES:
		for k in range(ROWS):
			var u1 := ST_FRONT - k * TREAD
			box(u1 - TREAD, sy + FIRST + k * RISE, a - 0.6, 0.42, RISE / 2.0, 1.2, "grada")
	# its end walls: white, stepped with the rows
	for e in [[ST_V0 - 0.2, ST_V0], [ST_V1, ST_V1 + 0.2]]:
		for k in range(ROWS):
			box(ST_FRONT - (k + 1) * TREAD, low, e[0], TREAD, sy + FIRST + k * RISE + 1.0 - low, 0.2, "blanco")
		box(WEST, low, e[0], back - WEST, sy + TOP + 1.0 - low, 0.2, "blanco")
		solid(Vector3((WEST + ST_FRONT) / 2.0, sy + 3.0, (float(e[0]) + float(e[1])) / 2.0), Vector3(ST_FRONT - WEST, 7.0, 0.2))
	# doors of the rooms under it, in its front
	for v in [-20.0, -5.0, 5.0, 19.0]:
		box(ST_FRONT + 0.12, sy, v - 0.5, 0.03, FIRST - 0.08, 1.0, BLUE)
	# its back on the Camino: white up to the windows, the band of little windows, cream over them
	# (The frame: its left end first, seen from the Camino -- the north one --, so +z comes out to the Camino; x is
	# v - ST_V0. Every piece starts a little inside the wall, each at its own depth: no two faces on one plane.)
	face(Vector2(WEST, ST_V0), Vector2(WEST, ST_V1))
	var o := -ST_V0
	box(0.01, sy + 3.0, -0.02, long - 0.02, 0.06, 0.08, 0x6a4a36)
	box(0.03, sy + 3.05, -0.004, long - 0.06, 0.52, 0.029, "vidrio")
	box(0.01, sy + 3.56, -0.02, long - 0.02, 0.06, 0.08, 0x6a4a36)
	var nm := int(round(long / 1.6))
	for j in range(nm + 1):
		box(clampf(long * j / nm - 0.04, 0.01, long - 0.09), sy + 3.06, 0.02, 0.08, 0.5, 0.03, 0x6a4a36)
	# the door on the Camino, under the roof, a notice board beside it, two air conditioners
	box(-2.9 + o, low, -0.006, 2.4, sy + 2.6 - low, 0.056, BLUE)
	box(-1.72 + o, sy, 0.04, 0.04, 2.58, 0.03, 0x1d4596)
	box(1.7 + o, sy + 1.3, -0.006, 0.9, 0.8, 0.056, 0xa8342c)
	box(1.8 + o, sy + 1.4, 0.04, 0.7, 0.6, 0.02, WHITE)
	for v in [-8.8, 8.7]:
		box(v + o, sy + 3.75, -0.01, 0.8, 0.55, 0.31, 0xdcdcd6)
	home()
	# mesh on top of the back wall, either side of the roof
	for r in [[ST_V0, -ROOF_V], [ROOF_V, ST_V1]]:
		var v0: float = r[0]
		var v1: float = r[1]
		quad(Vector3(WEST + 0.15, sy + PARAPET, v0), Vector3(WEST + 0.15, sy + PARAPET, v1), Vector3(WEST + 0.15, sy + PARAPET + 1.6, v1), Vector3(WEST + 0.15, sy + PARAPET + 1.6, v0), "malla", Vector3(-1, 0, 0))
		bar(Vector3(WEST + 0.15, sy + PARAPET + 1.6, v0), Vector3(WEST + 0.15, sy + PARAPET + 1.6, v1), 0.05, 0.05, "galva")
		var n := int(round((v1 - v0) / 2.8))
		for j in range(n + 1):
			box(WEST + 0.125, sy + PARAPET + 0.03, lerpf(v0, v1, float(j) / n) - 0.025, 0.05, 1.57, 0.05, "galva")
	# the roof over the middle: a dark sheet rising to the front, its fascia, ribbed sheet behind it down to the wall
	var rb := Vector3(WEST - 0.2, sy + ROOF_BACK, 0.0)
	var rf := Vector3(ROOF_OUT, sy + ROOF_FRONT, 0.0)
	bar(rb, rf, 2.0 * ROOF_V, 0.14, "visera")
	box(ROOF_OUT - 0.1, sy + ROOF_FRONT - 0.75, -ROOF_V, 0.12, 0.95, 2.0 * ROOF_V, "visera")
	for e in [-1.0, 1.0]:
		bar(rb + Vector3(0, -0.28, e * ROOF_V), rf + Vector3(0, -0.28, e * ROOF_V), 0.12, 0.6, "visera")
	box(WEST - 0.07, sy + PARAPET + 0.06, -ROOF_V, 0.05, ROOF_BACK - PARAPET - 0.06, 2.0 * ROOF_V, "chapa")
	# the lattice masts behind the wall and the trusses the roof hangs from, rust-red
	for f: float in FRAMES:
		var mast_u := WEST - 0.33
		var gm := ground(mast_u, f)
		_lattice(Vector3(mast_u, gm - 0.2, f), sy + 13.2 - gm + 0.2, 0.5, 0.5, "oxido", 1.1)
		var head := Vector3(mast_u, sy + 13.0, f)
		var tip := Vector3(ROOF_OUT + 0.3, sy + ROOF_FRONT + 0.45, f)
		bar(head, tip, 0.1, 0.1, "oxido")
		var prev := Vector3(mast_u, sy + ROOF_BACK + 0.2, f)
		for j in range(1, 5):
			var t := j / 5.0
			var up := head.lerp(tip, t)
			var down := Vector3(up.x, lerpf(sy + ROOF_BACK, sy + ROOF_FRONT, (up.x - rb.x) / (rf.x - rb.x)) + 0.08, f)
			bar(down, up, 0.06, 0.06, "oxido")
			bar(prev, up, 0.05, 0.05, "oxido")
			prev = down
	for j in range(FRAMES.size() - 1):                 # ...tied to one another along the top
		bar(Vector3(WEST - 0.33, sy + 13.0, FRAMES[j]), Vector3(WEST - 0.33, sy + 13.0, FRAMES[j + 1]), 0.06, 0.06, "oxido")
		bar(Vector3(WEST - 0.33, sy + 13.0, FRAMES[j]), Vector3(WEST - 0.33, sy + ROOF_BACK + 0.4, FRAMES[j + 1]), 0.04, 0.04, "oxido")
	if plano:
		_seats(sy)
	else:
		_seat_bands(sy)
		yard.append(map_at((WEST + ST_FRONT) / 2.0, 0.0))

## a seat's colour by where it is along the stand: blue-grey, and red, yellow, blue and red under the roof
func _seat_col(v: float) -> int:
	if absf(v) >= ROOF_V:
		return 0x5d6f8e
	return [0xb5362f, 0xe0b23a, 0x2f55a8, 0xb5362f][clampi(int(floor((v + ROOF_V) / (ROOF_V / 2.0))), 0, 3)]

## the town's stand, seen from far and from the air: each row's seats as one band of each colour
func _seat_bands(sy: float) -> void:
	var cuts: Array = [-ROOF_V, -ROOF_V / 2.0, 0.0, ROOF_V / 2.0, ROOF_V]
	for b in range(AISLES.size() - 1):
		var edges: Array = [float(AISLES[b]) + 0.75]
		for c: float in cuts:
			if c > float(edges[0]) + 0.3 and c < float(AISLES[b + 1]) - 1.05:
				edges.append(c)
		edges.append(float(AISLES[b + 1]) - 0.75)
		for i in range(edges.size() - 1):
			var v0: float = edges[i]
			var v1: float = edges[i + 1]
			for k in range(ROWS):
				box(ST_FRONT - k * TREAD - 0.66, sy + FIRST + k * RISE + 0.3, v0, 0.46, 0.4, v1 - v0, _seat_col((v0 + v1) / 2.0))

## the seats, a rail under each row of them: blue-grey along the stand, red, yellow and blue under the roof
func _seats(sy: float) -> void:
	for k in range(ROWS):
		var u1 := ST_FRONT - k * TREAD
		var top := sy + FIRST + k * RISE
		for b in range(AISLES.size() - 1):
			var v0: float = float(AISLES[b]) + 0.75
			var v1: float = float(AISLES[b + 1]) - 0.75
			box(u1 - 0.46, top, v0, 0.06, 0.34, v1 - v0, 0x3c3f46)
			if k == 0:                                     # (nobody walks along the rows: up by the stairs, along the top)
				solid(Vector3(ST_FRONT - ROWS * TREAD / 2.0, sy + 3.6, (v0 + v1) / 2.0), Vector3(ROWS * TREAD, 7.2, v1 - v0))
			var n := int(floor((v1 - v0) / 0.52))
			var pad := (v1 - v0 - n * 0.52) / 2.0
			for i in range(n):
				var v := v0 + pad + i * 0.52 + 0.05
				var mid := v + 0.21
				var col := _seat_col(mid)
				box(u1 - 0.62, top + 0.34, v, 0.42, 0.05, 0.42, col)
				box(u1 - 0.66, top + 0.34, v, 0.05, 0.36, 0.42, col)
				seats += 1

## a lattice mast: four legs and a zigzag on each face, from `foot` up `tall`, `w0` square at its foot and `w1` at its top
func _lattice(foot: Vector3, tall: float, w0: float, w1: float, key, panel := 1.2, leg := 0.07, brace := 0.04) -> void:
	var n := int(ceil(tall / panel))
	var c: Array = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for q: Vector2 in c:
		bar(foot + Vector3(q.x * w0 / 2.0, 0, q.y * w0 / 2.0), foot + Vector3(q.x * w1 / 2.0, tall, q.y * w1 / 2.0), leg, leg, key)
	for i in range(n):
		var y0 := tall * i / n
		var y1 := tall * (i + 1) / n
		var h0 := lerpf(w0, w1, float(i) / n) / 2.0
		var h1 := lerpf(w0, w1, float(i + 1) / n) / 2.0
		for f in range(4):
			var a: Vector2 = c[f]
			var b: Vector2 = c[(f + 1) % 4]
			var lo := foot + Vector3(a.x * h0, y0, a.y * h0)
			var hi := foot + Vector3(b.x * h1, y1, b.y * h1)
			if (i + f) % 2 == 1:
				lo = foot + Vector3(b.x * h0, y0, b.y * h0)
				hi = foot + Vector3(a.x * h1, y1, a.y * h1)
			bar(lo, hi, brace, brace, key)
			bar(foot + Vector3(a.x * h1, y1, a.y * h1), foot + Vector3(b.x * h1, y1, b.y * h1), brace, brace, key)

# ---------------- on the pitch ----------------
## the rail round the turf: galvanised posts and two tubes, open before the stand's middle, across from it and by the gate
func _rail() -> void:
	var ru := TURF_U + RAIL
	var rv := TURF_V + RAIL
	var runs: Array = [
		[Vector2(-ru, -rv), Vector2(ru, -rv)],                                    # north
		[Vector2(ru, -rv), Vector2(ru, -1.5)], [Vector2(ru, 1.5), Vector2(ru, rv)],      # east, a gap in the middle
		[Vector2(ru, rv), Vector2(18.6, rv)], [Vector2(14.6, rv), Vector2(-ru, rv)],     # south, a gap by the gate
		[Vector2(-ru, rv), Vector2(-ru, 1.5)], [Vector2(-ru, -1.5), Vector2(-ru, -rv)]]  # west, a gap before the stand's middle
	for r in runs:
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		var ln := a.distance_to(b)
		var n := maxi(1, int(round(ln / 2.5)))
		var prev := Vector3.ZERO
		for i in range(n + 1):
			var p := a.lerp(b, float(i) / n)
			var foot := Vector3(p.x, ground(p.x, p.y), p.y)
			box(p.x - 0.03, foot.y - 0.2, p.y - 0.03, 0.06, 1.3, 0.06, "galva")
			if i > 0:
				bar(prev + Vector3(0, 1.08, 0), foot + Vector3(0, 1.08, 0), 0.05, 0.05, "galva")
				bar(prev + Vector3(0, 0.55, 0), foot + Vector3(0, 0.55, 0), 0.04, 0.04, "galva")
			prev = foot
		if plano:
			var d := (b - a) / ln
			solid(Vector3((a.x + b.x) / 2.0, 0.6, (a.y + b.y) / 2.0), Vector3(ln, 1.2, 0.1), atan2(-d.y, d.x))

## the two goals: white posts, a net over the frame behind them; and the corner flags
func _goals() -> void:
	for s in [-1.0, 1.0]:
		var gl: float = s * HALF_L
		var g := ground(0.0, gl)
		var deep: float = s * 1.9
		for e in [-1.0, 1.0]:
			box(e * 3.66 - 0.06, g - 0.2, gl - 0.06, 0.12, 2.64, 0.12, WHITE)
			bar(Vector3(e * 3.66, g + 2.44, gl), Vector3(e * 3.66, g + 1.2, gl + deep), 0.05, 0.05, WHITE)
			bar(Vector3(e * 3.66, g + 1.2, gl + deep), Vector3(e * 3.66, g, gl + deep), 0.05, 0.05, WHITE)
			quad(Vector3(e * 3.66, g, gl), Vector3(e * 3.66, g + 2.44, gl), Vector3(e * 3.66, g + 1.2, gl + deep), Vector3(e * 3.66, g, gl + deep), "red", Vector3(e, 0, 0))
			if plano:
				solid(Vector3(e * 3.66, g + 1.2, gl), Vector3(0.14, 2.5, 0.14))
		box(-3.72, g + 2.38, gl - 0.06, 7.44, 0.12, 0.12, WHITE)
		bar(Vector3(-3.66, g + 1.2, gl + deep), Vector3(3.66, g + 1.2, gl + deep), 0.05, 0.05, WHITE)
		bar(Vector3(-3.66, g + 0.03, gl + deep), Vector3(3.66, g + 0.03, gl + deep), 0.05, 0.05, WHITE)
		quad(Vector3(-3.66, g + 2.44, gl), Vector3(3.66, g + 2.44, gl), Vector3(3.66, g + 1.2, gl + deep), Vector3(-3.66, g + 1.2, gl + deep), "red", Vector3(0, 1, 0))
		quad(Vector3(-3.66, g + 1.2, gl + deep), Vector3(3.66, g + 1.2, gl + deep), Vector3(3.66, g, gl + deep), Vector3(-3.66, g, gl + deep), "red", Vector3(0, 0, s))
		if plano:
			solid(Vector3(0.0, g + 0.9, gl + deep), Vector3(7.4, 1.8, 0.1))
		for e in [-1.0, 1.0]:
			var c := Vector2(e * HALF_W, gl)
			var gc := ground(c.x, c.y)
			box(c.x - 0.015, gc, c.y - 0.015, 0.03, 1.5, 0.03, WHITE)
			box(c.x, gc + 1.2, c.y - 0.01, 0.34, 0.26, 0.02, 0xe6d83a)

## the two dugouts on the walk before the stand: a shell of clear sheet on ribs, open to the pitch, a bench inside
func _dugouts() -> void:
	for mid in [-7.0, 7.0]:
		var v0: float = mid - 2.3
		var v1: float = mid + 2.3
		var ub := ST_FRONT + 0.35
		var deep := 1.55
		var tall := 2.05
		var g := ground(ub + 0.8, mid)
		var prev := Vector3(ub, g, 0.0)
		for i in range(1, 8):
			var t := (PI / 2.0) * i / 7.0
			var p := Vector3(ub + deep * (1.0 - cos(t)), g + tall * sin(t), 0.0)
			var n := Vector3(-cos(t) * tall, sin(t) * deep, 0.0).normalized()
			quad(prev + Vector3(0, 0, v0), prev + Vector3(0, 0, v1), p + Vector3(0, 0, v1), p + Vector3(0, 0, v0), "poli", n)
			for v in [v0, mid, v1]:
				bar(prev + Vector3(0, 0, v), p + Vector3(0, 0, v), 0.05, 0.05, 0xb0703a)
			for v in [v0, v1]:                           # its ends, closed
				tri(Vector3(ub + deep, g, v), prev + Vector3(0, 0, v), p + Vector3(0, 0, v), "poli", Vector3(0, 0, signf(v - mid)))
			prev = p
		for v in [v0, v1]:
			tri(Vector3(ub + deep, g, v), Vector3(ub, g, v), Vector3(ub + deep, g + tall, v), "poli", Vector3(0, 0, signf(v - mid)))
			bar(Vector3(ub + deep, g, v), Vector3(ub + deep, g + tall, v), 0.05, 0.05, 0xb0703a)
		bar(Vector3(ub + deep, g + tall, v0), Vector3(ub + deep, g + tall, v1), 0.05, 0.05, 0xb0703a)
		box(ub + 0.35, g + 0.4, v0 + 0.25, 0.4, 0.05, v1 - v0 - 0.5, 0x2f55a8)
		box(ub + 0.3, g + 0.45, v0 + 0.25, 0.05, 0.4, v1 - v0 - 0.5, 0x2f55a8)
		for v in [v0 + 0.4, mid, v1 - 0.4]:
			box(ub + 0.5, g, v - 0.03, 0.06, 0.4, 0.06, "galva")
		if plano:
			solid(Vector3(ub + 0.5, g + 1.0, mid), Vector3(1.0, 2.0, v1 - v0))

## a tower of the floodlights: a galvanised lattice, a frame of six lamps at its top turned to the pitch
func _tower(c: Vector2) -> void:
	var g := ground(c.x, c.y)
	var foot := Vector3(c.x, g - 0.3, c.y)
	box(c.x - 0.7, g - 0.6, c.y - 0.7, 1.4, 0.75, 1.4, "hormigon")
	_lattice(foot + Vector3(0, 0.45, 0), TOWER_H, 1.0, 0.5, "galva", 1.5, 0.08, 0.045)
	var head := Vector3(c.x, g + TOWER_H + 0.15, c.y)
	var to := (Vector2(c.x * 0.35, c.y * 0.35) - c).normalized()      # towards the pitch's middle, a little
	var side := Vector2(-to.y, to.x)
	var fr := Transform3D(Basis(Vector3(side.x, 0, side.y), Vector3.UP, Vector3(to.x, 0, to.y)), head)
	var keep := _xf
	_xf = _xf * fr
	box(-1.25, 0.0, -0.05, 2.5, 0.06, 0.1, "galva")
	box(-1.25, 0.9, -0.05, 2.5, 0.06, 0.1, "galva")
	for x in [-1.25, 1.19]:
		box(x, 0.0, -0.05, 0.06, 0.96, 0.1, "galva")
	for i in range(3):
		for j in range(2):
			box(-1.05 + i * 0.75, 0.08 + j * 0.45, 0.02, 0.6, 0.36, 0.2, 0x2c2e33)
			box(-1.0 + i * 0.75, 0.12 + j * 0.45, 0.22, 0.5, 0.28, 0.012, "foco")
	_xf = keep
	solid(Vector3(c.x, g + 1.5, c.y), Vector3(1.0, 3.6, 1.0))
	var lamp := SpotLight3D.new()                       # (no shadows: a new light never casts one)
	var from := head + Vector3(0, 0.5, 0)
	var aim := Vector3(c.x * 0.3, g, c.y * 0.3)
	lamp.transform = Transform3D(Basis.looking_at(aim - from, Vector3.UP), from)      # (in the place's own frame)
	lamp.light_color = Color(1.0, 0.97, 0.9)
	lamp.light_energy = 8.0
	lamp.spot_range = 110.0
	lamp.spot_angle = 50.0
	lamp.spot_attenuation = 0.4
	lamp.shadow_enabled = false
	lamp.visible = false
	add_child(lamp)
	_lights.append(lamp)
	towers += 1
	if not plano:
		yard.append(map_at(c.x, c.y))

## the floodlights: on from dusk to midnight
func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	var hour: float = float(game.clock) if game != null and "clock" in game else 12.0
	var want: bool = hour >= 19.75
	if want == lit and not _lights.is_empty() and (_lights[0] as Light3D).visible == lit:
		return
	lit = want
	for l: Light3D in _lights:
		l.visible = lit
	if _mats.has("foco"):
		(_mats["foco"] as StandardMaterial3D).emission_energy_multiplier = 3.0 if lit else 0.0

# ---------------- the courts' side, the bar, the trees ----------------
func _east() -> void:
	# two tennis courts inside a mesh fence, a concrete yard with two baskets south of them
	var x0 := INNER + 0.7
	var x1 := 62.6
	var y0 := NORTH + 7.6
	var y1 := 15.8
	_lay(_rect(x0, y0, x1, y1), 0.075, "cn_tenis")
	for c in [-37.0, -2.0]:
		_lay(_rect(53.8 - 5.5, c - 11.9, 53.8 + 5.5, c + 11.9), 0.09, "cn_tenis_rojo")
		if plano:
			var l := 0.105
			for u in [-5.485, -4.115, 4.115, 5.485]:
				_line(Vector2(53.8 + u, c - 11.885), Vector2(53.8 + u, c + 11.885), l, "cn_raya", 0.06)
			for v in [-11.885, -6.4, 6.4, 11.885]:
				_line(Vector2(53.8 - (5.485 if absf(v) > 7.0 else 4.115), c + v), Vector2(53.8 + (5.485 if absf(v) > 7.0 else 4.115), c + v), l, "cn_raya", 0.06)
			_line(Vector2(53.8, c - 6.4), Vector2(53.8, c + 6.4), l, "cn_raya", 0.06)
			var g := ground(53.8, c)
			quad(Vector3(53.8 - 6.4, g, c), Vector3(53.8 + 6.4, g, c), Vector3(53.8 + 6.4, g + 1.0, c), Vector3(53.8 - 6.4, g + 1.0, c), "red", Vector3(0, 0, 1))
			for u in [-6.4, 6.4]:
				box(53.8 + u - 0.04, g, c - 0.04, 0.08, 1.07, 0.08, 0x2c2e33)
	var ring: Array = [Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)]
	for i in range(4):
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % 4]
		var ga := ground(a.x, a.y)
		var gb := ground(b.x, b.y)
		if plano and i == 3:                              # (its west side: a gate in it, before the wall's door)
			_fence_gate(a.x, a.y, b.y)
		else:
			quad(Vector3(a.x, ga, a.y), Vector3(b.x, gb, b.y), Vector3(b.x, gb + 4.0, b.y), Vector3(a.x, ga + 4.0, a.y), "malla", Vector3(0, 0, 1))
		bar(Vector3(a.x, ga + 4.0, a.y), Vector3(b.x, gb + 4.0, b.y), 0.05, 0.05, "galva")
		var n := int(round(a.distance_to(b) / 3.4))
		for j in range(n):
			var p := a.lerp(b, float(j) / n)
			box(p.x - 0.035, ground(p.x, p.y) - 0.2, p.y - 0.035, 0.07, 4.2, 0.07, "galva")
	if plano:
		for v in [19.0, 43.5]:                           # the baskets
			var g := ground(51.8, v)
			var into: float = 1.0 if v < 30.0 else -1.0
			box(51.72, g, v - 0.06, 0.16, 3.05, 0.12, 0x2f55a8)
			bar(Vector3(51.8, g + 3.0, v), Vector3(51.8, g + 3.3, v + into * 1.1), 0.1, 0.1, 0x2f55a8)
			box(50.9, g + 2.85, v + into * 1.1 - 0.02, 1.8, 1.05, 0.04, WHITE)
			box(51.575, g + 3.0, v + into * 1.12 if into > 0.0 else v + into * 1.12 - 0.45, 0.45, 0.02, 0.45, ORANGE)
		_courts_solid(x0, x1, y0, y1)

## The way on to the courts, in the set (Sistemas, for the two tennis players the user asked for, 29 Nov 2026): the
## fence's west side with a gate at v = 0, open, facing the door of the wall between the pitch and the courts, and a
## short run of mesh either side joining the two, so that the door leads into the fence and nowhere else.
func _fence_gate(x: float, v_s: float, v_n: float) -> void:
	for r in [[v_s, 0.6, 0.0], [-0.6, v_n, 0.0], [0.6, -0.6, 2.05]]:
		quad(Vector3(x, r[2], r[0]), Vector3(x, r[2], r[1]), Vector3(x, 4.0, r[1]), Vector3(x, 4.0, r[0]), "malla", Vector3(0, 0, 1))
	for v in [-0.6, 0.6]:
		box(x - 0.03, 0.0, v - 0.03, 0.06, 2.05, 0.06, "galva")
		quad(Vector3(INNER, 0.0, v), Vector3(x, 0.0, v), Vector3(x, 2.05, v), Vector3(INNER, 2.05, v), "malla", Vector3(0, 0, 1))
		bar(Vector3(INNER, 2.05, v), Vector3(x, 2.05, v), 0.04, 0.04, "galva")
	bar(Vector3(x, 2.05, -0.6), Vector3(x, 2.05, 0.6), 0.05, 0.05, "galva")
	# its leaf, swung in
	quad(Vector3(x + 0.04, 0.06, 0.6), Vector3(x + 1.16, 0.06, 0.6), Vector3(x + 1.16, 1.96, 0.6), Vector3(x + 0.04, 1.96, 0.6), "malla", Vector3(0, 0, 1))
	for y in [0.06, 1.96]:
		bar(Vector3(x + 0.04, y, 0.6), Vector3(x + 1.16, y, 0.6), 0.04, 0.04, "galva")
	box(x + 1.14, 0.04, 0.58, 0.04, 1.94, 0.04, "galva")

## ...and what stops you: the fence all round but at its gate, the mesh between the door and the gate, the leaf, the nets
func _courts_solid(x0: float, x1: float, y0: float, y1: float) -> void:
	for v in [y0, y1]:
		solid(Vector3((x0 + x1) / 2.0, 2.0, v), Vector3(x1 - x0, 4.0, 0.1))
	solid(Vector3(x1, 2.0, (y0 + y1) / 2.0), Vector3(0.1, 4.0, y1 - y0))
	solid(Vector3(x0, 2.0, (y0 - 0.6) / 2.0), Vector3(0.1, 4.0, -0.6 - y0))
	solid(Vector3(x0, 2.0, (y1 + 0.6) / 2.0), Vector3(0.1, 4.0, y1 - 0.6))
	for v in [-0.6, 0.6]:
		solid(Vector3((INNER + x0) / 2.0, 1.3, v), Vector3(x0 - INNER, 2.6, 0.08))
	solid(Vector3(x0 + 0.6, 1.0, 0.6), Vector3(1.2, 2.0, 0.08))
	for c in [-37.0, -2.0]:
		solid(Vector3(53.8, 0.5, c), Vector3(12.8, 1.0, 0.1))

func _bar() -> void:
	var u0: float = BAR[0]
	var v0: float = BAR[1]
	var u1: float = BAR[2]
	var v1: float = BAR[3]
	var g := _base(u0, v0, u1, v1)
	box(u0, g - 1.2, v0, u1 - u0, 4.2, v1 - v0, "blanco")
	box(u0 - 0.06, g + 3.0, v0 - 0.06, u1 - u0 + 0.12, 0.08, v1 - v0 + 0.12, "hormigon")
	solid(Vector3((u0 + u1) / 2.0, g + 1.5, (v0 + v1) / 2.0), Vector3(u1 - u0, 3.4, v1 - v0))
	face(Vector2(u1, v0), Vector2(u0, v0))                 # its front, to the pitch (it looks north)
	box(1.0, g + 1.05, 0.0, 3.6, 1.25, 0.02, 0x2a2a2e)     # the counter's hatch, open: dark inside
	box(0.9, g + 0.97, 0.0, 3.8, 0.08, 0.28, "hormigon")
	box(0.9, g + 2.3, 0.0, 3.8, 0.4, 0.1, BLUE)            # its shutter, rolled up
	box(6.2, g, 0.0, 0.95, 2.1, 0.03, BLUE)                # the door
	box(7.9, g + 1.2, 0.0, 0.9, 0.9, 0.03, BLUE)           # a shut window
	_paint(1.6, 3.9, g + 2.45, "letras_bar", 0.115)
	home()
	if plano:                                              # its tables and chairs, out on the concrete
		for t in [Vector2(-34.6, 57.9), Vector2(-31.2, 58.6), Vector2(-28.2, 57.6)]:
			drum(Vector3(t.x, 0.0, t.y), 0.05, 0.05, 0.7, 0xf0efe8, 8)
			drum(Vector3(t.x, 0.7, t.y), 0.42, 0.42, 0.035, 0xf0efe8, 12)
			drum(Vector3(t.x, 0.0, t.y), 0.25, 0.22, 0.03, 0xf0efe8, 10)
			solid(Vector3(t.x, 0.4, t.y), Vector3(0.7, 0.8, 0.7))
			for k in range(4):
				var a := k * PI / 2.0 + 0.5
				var c := Vector3(t.x + cos(a) * 0.72, 0.0, t.y + sin(a) * 0.72)
				var tf := Transform3D(Basis(Vector3.UP, -a + PI / 2.0), c)
				var keep := _xf
				_xf = _xf * tf
				box(-0.22, 0.4, -0.22, 0.44, 0.04, 0.44, 0x2f6b44)
				box(-0.22, 0.44, -0.24, 0.44, 0.4, 0.04, 0x2f6b44)
				for q in [Vector2(-0.2, -0.2), Vector2(0.17, -0.2), Vector2(-0.2, 0.17), Vector2(0.17, 0.17)]:
					box(q.x, 0.0, q.y, 0.03, 0.4, 0.03, 0x2f6b44)
				_xf = keep

## a poplar: a slender trunk, a tall crown
func _poplar(u: float, v: float, tall: float, wide: float) -> void:
	var o := Vector3(u, ground(u, v), v)
	drum(o - Vector3(0, 0.2, 0), 0.15, 0.08, tall * 0.5, 0x8a8272, 7)
	ball(o + Vector3(0, tall * 0.6, 0), wide * 0.72, "chopo", tall * 0.42 / (wide * 0.72), 8, 6)
	ball(o + Vector3(wide * 0.2, tall * 0.4, -wide * 0.15), wide * 0.55, "chopo", tall * 0.24 / (wide * 0.55), 7, 5)
	solid(o + Vector3(0, 1.1, 0), Vector3(0.34, 2.4, 0.34))
	trees += 1
	if not plano:
		yard.append(map_at(u, v))

## an elm of the Camino: a short trunk in a ring of white kerb, a round crown
func _elm(u: float, v: float, tall: float, crown: float) -> void:
	var o := Vector3(u, ground(u, v), v)
	drum(o - Vector3(0, 0.2, 0), 0.5, 0.5, 0.36, WHITE, 10)
	drum(o - Vector3(0, 0.1, 0), 0.17, 0.12, tall * 0.55, 0x6b5a45, 7)
	ball(o + Vector3(0, tall * 0.72, 0), crown, "hoja", 0.8, 9, 5)
	ball(o + Vector3(crown * 0.55, tall * 0.62, -crown * 0.3), crown * 0.7, "hoja", 0.85, 8, 5)
	ball(o + Vector3(-crown * 0.5, tall * 0.6, crown * 0.4), crown * 0.72, "hoja", 0.85, 8, 5)
	solid(o + Vector3(0, 1.0, 0), Vector3(0.9, 2.2, 0.9))
	trees += 1
	if not plano:
		yard.append(map_at(u, v))

func _trees() -> void:
	# inside the south wall, either side of the gate
	var k := 0
	for u in [-41.2, -23.5, -18.5, -12.0, -6.0, 2.5, 30.0, 35.5, 41.0]:
		_poplar(u, 62.6, 9.5 + (k % 3) * 0.8, 1.5 + (k % 2) * 0.2)
		k += 1
	# behind the north wall, a long row
	for i in range(17):
		_poplar(-34.0 + i * 5.2, NORTH - 2.4, 11.0 + (i % 3) * 0.9, 1.6 + (i % 2) * 0.25)
	# along the Camino, on the strip of earth before the wall
	for i in range(11):
		_elm(WEST - 3.1, -57.0 + i * 11.6, 5.6 + (i % 2) * 0.6, 2.3 + (i % 3) * 0.2)

## the advert boards on the inside of its walls: the game's own shops (the Polideportivo's sheet: twelve boards, six across and two down)
func _boards() -> void:
	var k := 0
	var faces: Array = []
	for i in range(10):                                    # the north wall (it looks south)
		faces.append([Vector2(-27.0 + i * 5.6, NORTH + THICK), Vector2(1, 0)])
	for i in range(5):                                     # the south wall, west of the gate (it looks north)
		faces.append([Vector2(-20.0 + i * 5.6 + 2.4, SOUTH - THICK), Vector2(-1, 0)])
	for i in range(9):                                     # the wall before the courts (it looks west)
		faces.append([Vector2(INNER, -26.0 + i * 6.2 + (4.8 if i >= 4 else 0.0)), Vector2(0, -1)])      # (clear of the door: each runs 2.4 m north from here)
	for f in faces:
		var a: Vector2 = f[0]
		var d: Vector2 = f[1]
		var g := ground(a.x, a.y)
		face(a, a + d * 2.4)
		var col := (k % 6)
		var row := (k / 6) % 2
		box(-0.04, g + 0.56, 0.0, 2.48, 1.88, 0.02, 0xe8e6e0)
		quad(Vector3(0.0, g + 0.6, 0.032), Vector3(2.4, g + 0.6, 0.032), Vector3(2.4, g + 2.4, 0.032), Vector3(0.0, g + 2.4, 0.032), "anuncios", Vector3(0, 0, 1),
			[Vector2(col / 6.0, (row + 1) / 2.0), Vector2((col + 1) / 6.0, (row + 1) / 2.0), Vector2((col + 1) / 6.0, row / 2.0), Vector2(col / 6.0, row / 2.0)])
		k += 5
		boards += 1
	home()

# ---------------- outside its walls (the town's only) ----------------
func _outside() -> void:
	# the pavement along the Camino's wall, the earth and its elms beyond it; the gate's recess and a strip along the
	# south wall (the Polideportivo lays its own pavement on that street, a hair lower)
	_lay(_rect(WEST - 2.4, NORTH, WEST, SOUTH), 0.075, "losa")
	# ...from the south wall to the asphalt of the Polideportivo's street (polideportivo.gd lays it in its own frame,
	# half a degree off this one: its north edge runs from (-50.53, 68.49) to (44.07, 67.67) here)
	var e0 := Vector2(WEST - 2.4, 68.51)
	var e1 := Vector2(46.5, 67.68)
	_lay([Vector2(WEST - 2.4, SOUTH), Vector2(GATE_U0, SOUTH), Vector2(GATE_U0, GATE_V), Vector2(GATE_U1, GATE_V), Vector2(GATE_U1, SOUTH),
		Vector2(46.5, SOUTH), e1, e0], 0.075, "losa")

# ---------------- what the map should know ----------------
## its outlines, for the little map and for whoever asks the map how much room there is
func _tell_map() -> void:
	var rings: Array = [[Vector2(WEST, ST_V0), Vector2(ST_FRONT, ST_V0), Vector2(ST_FRONT, ST_V1), Vector2(WEST, ST_V1)],
		[Vector2(BAR[0], BAR[1]), Vector2(BAR[2], BAR[1]), Vector2(BAR[2], SOUTH), Vector2(BAR[0], SOUTH)],
		[Vector2(WING_W0, GATE_V), Vector2(GATE_U0, GATE_V), Vector2(GATE_U0, SOUTH), Vector2(WING_W0, SOUTH)],
		[Vector2(GATE_U1, GATE_V), Vector2(WING_E1, GATE_V), Vector2(WING_E1, SOUTH), Vector2(GATE_U1, SOUTH)]]
	for ring in rings:
		var pts := PackedVector2Array()
		for q: Vector2 in ring:
			pts.append(map_at(q.x, q.y))
		blocks.append(pts)
		MapData.outlines.append(pts)
		if not MapData._wall_grid.is_empty():
			for i in range(pts.size()):
				var a: Vector2 = pts[i]
				var c: Vector2 = pts[(i + 1) % pts.size()]
				MapData._grid_add(MapData._wall_grid, a.min(c), a.max(c), [a, c])
