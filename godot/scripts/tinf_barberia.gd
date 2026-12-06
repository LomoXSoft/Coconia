extends "res://scripts/obra.gd"
## The barber's shop of house 15 of the Calle del Teniente Infante (house tin_15 of the map, north side, its west shop
## by the brick of house 13), built from the user's photo (3 December 2026: «quería decir que usases la foto de la
## barbería como referencia Y ADEMAS que el rotativo fuese funcional»). The rest of the house stays the generic one of
## casas_calles.gd, which leaves this shop's hole empty ("gar ... k=hueco") for this script to fill:
##   - the shop front: black aluminium, a fixed pane, a narrow leaf and the door, a fixed pane; the prices in red-ringed
##     black circles on the glass (CORTE 9 €, BARBA 5 €, LAVAR 2 €; NIÑOS 7 €, JUBILADOS 7 €, MECHAS 30 €); the shutter's
##     box over it; behind the glass the lit shop: a chequered floor, the mirror along the back, two barber's chairs;
##   - over it the white board, «B A R B E R I A» in black, a round badge at its east end;
##   - on the pier to the west, eight posters of haircuts (my own drawings, not the photo's) and a little alarm sticker;
##   - on the pier to the east, the barber's pole: chrome caps, a glass sleeve, a drum striped red, white, blue and
##     white. While the shop is open it turns and lights up, the board is lit; when it shuts the blue roller shutter
##     comes down (as Street View saw it), the pole stops and goes dark.
## Mine: the badge's name «Los Primos» (the real one's is not ours to use), the hours, the shop's inside, the posters'
## drawing. Left out: the phone numbers, the alarm firm's name.
##
## Frame: the front's own (x east along it from its west end, y up from the ground at the shop, z out to the street).

const HOUSE := "tin_15"
const BADGE := "BARBERÍA\nLOS PRIMOS"      # (made-up name)
const HOLE_AT := 0.145            # the hole casas_calles.gd leaves: its middle along the front (as a share of it)...
const HOLE_W := 2.5               # ...how wide...
const HOLE_H := 2.6               # ...how high
const BOX_H := 0.36               # the shutter's box at the top of the hole (the board covers its upper part: the balcony's slab of the generic floor above is at 2.88)
const SET := 0.26                 # how far back the glass stands
const ROOM := 2.6                 # how deep the shop is behind it
const POLE_X := 3.85              # the pole: along the front...
const FOOT := 1.6                 # ...its foot over the pavement...
const TALL := 0.72                # ...how tall, caps and all...
const OUT := 0.17                 # ...its axis off the wall
const SPEED := 0.45               # turns a second
const ALU := 0x1a1a1c             # the black aluminium
const CROMO := 0xc4c8cc
const AZUL_P := 0x2a5ac8          # the roller shutter (as in Street View, shut)
const AZUL_D := 0x1f469e
const PRICES := [["CORTE", "9€"], ["BARBA", "5€"], ["LAVAR", "2€"], ["NIÑOS", "7€"], ["JUBILADOS", "7€"], ["MECHAS", "30€"]]
const HOURS_P := [[0, 4, Vector2(9.5, 14.0)], [0, 4, Vector2(16.5, 20.5)], [5, 5, Vector2(9.5, 14.0)]]   # Mon-Fri, Saturday mornings

var fits := false
var x0 := 0.0                     # the hole's ends along the front
var x1 := 0.0
var posters := 0
var prices := 0
var letters := 0
var chairs := 0
var shop_open := true
var turn := 0.0                   # how far the pole's stripes have turned (the self-test)
var axis := Vector2.ZERO          # where the pole hangs, on the map (the self-test)
var wall_out := Vector2.ZERO
var door_mid := Vector2.ZERO      # the middle of the glass, on the map (the self-test's ray)
var stripes: StandardMaterial3D
var board_mat: StandardMaterial3D
var _shut: Node3D

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	var name_of: String = String(key) if key is String else ""
	if name_of.begins_with("in:"):          # what is behind glass and lit
		var c: Color = Parts.col(name_of.substr(3).hex_to_int())
		var im := StandardMaterial3D.new()
		im.albedo_color = c
		im.emission_enabled = true
		im.emission = c
		im.emission_energy_multiplier = 0.5
		_mats[key] = im
		return im
	match name_of:
		"marmol":           # the pinkish stone slabs of the hole's sides
			m = _glow(Tex.mat("stone_tile_wall@1.8", Color(0.96, 0.85, 0.74)), 0.12)
		"cristal":          # glass you see through
			var cm := StandardMaterial3D.new()
			cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cm.albedo_color = Color(0.55, 0.68, 0.74, 0.2)
			cm.roughness = 0.15
			cm.metallic_specular = 0.6
			cm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = cm
		"posters":          # the haircuts on the pier
			var pm := StandardMaterial3D.new()
			pm.albedo_texture = ImageTexture.create_from_image(_cortes())
			pm.roughness = 0.6
			m = pm
		"tablero":          # the board, white, lit while open
			board_mat = StandardMaterial3D.new()
			board_mat.albedo_color = Color(0.97, 0.97, 0.96)
			board_mat.emission_enabled = true
			board_mat.emission = Color(1.0, 0.99, 0.96)
			board_mat.emission_energy_multiplier = 0.35
			m = board_mat
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var o := Vector2(float(hd["o"][0]), float(hd["o"][1]))
	var u := Vector2(float(hd["u"][0]), float(hd["u"][1])).normalized()
	var flen := float(hd["len"])
	fits = o.distance_to(Vector2(-52.53, 93.43)) < 0.3 and u.x > 0.9 and absf(flen - 16.37) < 0.3
	if not fits:
		push_warning("tinf_barberia.gd: the front of %s is not the expected one" % HOUSE)
		return
	var out := Vector2(-u.y, u.x)
	wall_out = out
	x0 = flen * HOLE_AT - HOLE_W / 2.0
	x1 = x0 + HOLE_W
	var xc := (x0 + x1) / 2.0
	level = MapData.height(o + u * xc + out * 0.4)
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(o.x, level, o.y))
	W.add_child(self)
	home()
	_hueco()
	_frente()
	_dentro()
	_precios()
	_tablero()
	_pilar_oeste()
	_poste_fijo()
	_commit()
	_poste_tambor()
	_shut = Node3D.new()
	_shut.name = "Barbería cerrada"
	add_child(_shut)
	_persiana()
	_commit_to(_shut)
	door_mid = spot(xc, -SET)
	solid(Vector3(xc, 1.2, -SET), Vector3(HOLE_W, 2.4, 0.12))
	set_open(true)

## the ground before the front, x along it (0.4 m out)
func _gx(x: float) -> float:
	return ground(x, 0.4)

# ---------------- the hole ----------------
## its sides clad in the pinkish slabs, its step, the shutter's box at its top
func _hueco() -> void:
	box(x0 - 0.02, -0.4, -SET - 0.02, 0.04, HOLE_H + 0.4, SET + 0.02, "marmol")
	box(x1 - 0.02, -0.4, -SET - 0.02, 0.04, HOLE_H + 0.4, SET + 0.02, "marmol")
	box(x0 - 0.03, -0.4, -SET - 0.05, HOLE_W + 0.06, 0.41, SET + 0.065, 0xb4b0aa)          # the step, grey
	box(x0 + 0.02, HOLE_H - BOX_H, -SET + 0.02, HOLE_W - 0.04, BOX_H - 0.03, SET - 0.03, 0x232325)      # the shutter's box
	box(x0, HOLE_H - 0.02, -SET - 0.02, HOLE_W, 0.04, SET + 0.01, 0x232325)                  # (its top, closing the hole)

## the black aluminium front: fixed pane, narrow leaf, the door, fixed pane; one sheet of glass behind
func _frente() -> void:
	var z := -SET
	var top := HOLE_H - BOX_H
	box(x0 + 0.02, 0.03, z - 0.012, HOLE_W - 0.04, top - 0.05, 0.006, "cristal")
	var cuts := [x0, x0 + 0.85, x0 + 1.3, x0 + 2.1, x1]
	for i in range(cuts.size()):
		var cx: float = cuts[i]
		var w := 0.07 if i == 0 or i == cuts.size() - 1 else 0.06
		var at := cx if i == 0 else (cx - w if i == cuts.size() - 1 else cx - w / 2.0)
		box(at, 0.0, z, w, top, 0.06, ALU)
	box(x0, top - 0.07, z, HOLE_W, 0.07, 0.06, ALU)                 # the head
	box(x0, 0.0, z, HOLE_W, 0.1, 0.06, ALU)                         # the foot
	box(x0 + 1.3, 1.95, z + 0.005, 0.8, 0.05, 0.05, ALU)            # the door's transom bar
	box(x0 + 0.85, 1.95, z + 0.005, 0.45, 0.05, 0.05, ALU)
	box(x0 + 1.38, 0.85, z + 0.06, 0.025, 0.55, 0.025, CROMO)       # the door's long handle...
	for y: float in [0.9, 1.35]:
		box(x0 + 1.38, y, z + 0.03, 0.025, 0.025, 0.04, CROMO)      # ...on its two stand-offs
	pieces += 4

## the lit shop behind the glass: tiled floor, the mirror along the back, two chairs, the ceiling's light
func _dentro() -> void:
	var a := x0 - 0.5
	var b := x1 + 0.5
	var z := -SET - ROOM
	var top := HOLE_H - BOX_H + 0.05
	box(a, 0.0, z - 0.02, b - a, top, 0.02, "in:ece6da")            # the back wall
	box(a - 0.02, 0.0, z, 0.02, top, ROOM - 0.05, "in:e4ddd0")       # the sides
	box(b, 0.0, z, 0.02, top, ROOM - 0.05, "in:e4ddd0")
	box(a, top, z, b - a, 0.02, ROOM - 0.05, "in:f4f2ee")             # the ceiling...
	box(x0 + 0.4, top - 0.015, z + 0.6, HOLE_W - 0.8, 0.015, 0.5, "in:ffffff")      # ...and its light panel
	var n := 0
	var y := -0.01
	var tz := z
	while tz < -SET - 0.05:                                         # the floor: grey and white squares
		var tx := a
		var k := n
		while tx < b:
			box(tx, y, tz, 0.4, 0.01, minf(0.4, -SET - 0.05 - tz), "in:d8d6d2" if k % 2 == 0 else "in:8e8c8a")
			tx += 0.4
			k += 1
		tz += 0.4
		n += 1
	box(a + 0.2, 0.95, z + 0.005, b - a - 0.4, 1.0, 0.01, "in:b8c4cc")              # the mirror...
	box(a + 0.2, 0.82, z, b - a - 0.4, 0.06, 0.3, "in:f0ece4")                         # ...the shelf under it
	for cx: float in [x0 + 0.75, x1 - 0.75]:                       # two barber's chairs, facing the mirror
		var cz := z + 0.85
		drum(Vector3(cx, 0.0, cz), 0.22, 0.2, 0.05, CROMO, 14)
		drum(Vector3(cx, 0.05, cz), 0.05, 0.05, 0.35, CROMO, 10)
		box(cx - 0.27, 0.4, cz - 0.25, 0.54, 0.14, 0.5, 0x1c1a1a)                 # the seat
		box(cx - 0.25, 0.54, cz + 0.2, 0.5, 0.7, 0.12, 0x1c1a1a)                  # the back (towards the street)
		box(cx - 0.09, 1.24, cz + 0.22, 0.18, 0.14, 0.08, 0x1c1a1a)              # the headrest
		for sx: float in [-0.3, 0.27]:
			box(cx + sx, 0.62, cz - 0.22, 0.03, 0.03, 0.46, 0x8a1c1c)            # the arms, red
		box(cx - 0.16, 0.12, cz - 0.42, 0.32, 0.04, 0.14, CROMO)                  # the footrest
		chairs += 1
	pieces += 6

# ---------------- the glass's prices ----------------
## a disc facing out of the front, at c
func _disco(c: Vector3, r: float, key) -> void:
	var n := 20
	for i in range(n):
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		tri(c, c + Vector3(cos(a0), sin(a0), 0) * r, c + Vector3(cos(a1), sin(a1), 0) * r, key, Vector3(0, 0, 1))

func _precios() -> void:
	var z := -SET + 0.065
	var spots := [Vector2(x0 + 0.42, 1.62), Vector2(x0 + 0.42, 1.12), Vector2(x0 + 0.42, 0.62), Vector2(x0 + 1.08, 1.52), Vector2(x0 + 1.08, 1.12), Vector2(x0 + 1.08, 0.72)]
	for i in range(PRICES.size()):
		var p: Vector2 = spots[i]
		var r := 0.2 if i < 3 else 0.15
		_disco(Vector3(p.x, p.y, z), r, 0xc8242a)                  # the red ring...
		_disco(Vector3(p.x, p.y, z + 0.002), r - 0.018, 0x141414)  # ...the black disc
		var word: String = PRICES[i][0]
		var wp := minf(0.0024 * r / 0.2, 1.35 * r / (word.length() * 32.0 * 0.62))      # (the word inside the ring, however long)
		var w := _text(word, Vector3(p.x, p.y + r * 0.45, z + 0.004), 32, 0xf4f4f0, wp)
		w.double_sided = false
		var v := _text(PRICES[i][1], Vector3(p.x, p.y - r * 0.18, z + 0.004), 64, 0xf4f4f0, 0.0036 * r / 0.2)
		v.double_sided = false
		prices += 1

# ---------------- the board ----------------
func _tablero() -> void:
	var a := x0 - 0.38
	var b := x1 + 0.4
	var y0 := HOLE_H - 0.22
	var y1 := HOLE_H + 0.25
	box(a, y0, 0.0, b - a, y1 - y0, 0.12, "tablero")
	box(a, y0 - 0.03, 0.0, b - a, 0.03, 0.14, 0x3a3a3c)            # its edge below
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Arial Black", "Impact", "DejaVu Sans", "sans-serif"])
	font.font_weight = 900
	var word := "BARBERIA"
	var span := b - a - 0.62
	for i in range(word.length()):
		var l := _text(word[i], Vector3(a + 0.18 + span * (i + 0.5) / word.length(), (y0 + y1) / 2.0, 0.125), 96, 0x161616, 0.0036)
		l.font = font
		l.double_sided = false
		letters += 1
	# the round badge at its east end
	var c := Vector3(b - 0.27, (y0 + y1) / 2.0, 0.122)
	_disco(c, 0.2, 0x2a2a2c)
	_disco(c + Vector3(0, 0, 0.002), 0.185, 0xf6f6f4)
	_disco(c + Vector3(0, 0, 0.004), 0.155, 0x2a2a2c)
	_disco(c + Vector3(0, 0, 0.006), 0.148, 0xf6f6f4)
	var bl := _text(BADGE, c + Vector3(0, 0, 0.009), 24, 0x2a2a2c, 0.0022)
	bl.double_sided = false
	pieces += 3

# ---------------- the pier to the west ----------------
## eight posters of haircuts in two rows of four, a little sticker of the alarm over them
func _pilar_oeste() -> void:
	var a := x0 - 0.88
	var b := x0 - 0.08
	var g := _gx((a + b) / 2.0)
	var y0 := g + 0.72
	var y1 := g + 2.36
	var z := 0.006
	box(a - 0.01, y0 - 0.01, z - 0.004, b - a + 0.02, y1 - y0 + 0.02, 0.004, 0xe8e8e6)
	quad(Vector3(a, y0, z + 0.002), Vector3(b, y0, z + 0.002), Vector3(b, y1, z + 0.002), Vector3(a, y1, z + 0.002), "posters", Vector3(0, 0, 1),
		[Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	posters = 8
	box(a + 0.02, y1 + 0.08, z, 0.22, 0.16, 0.006, 0xf2d64a)                    # the alarm's sticker, yellow...
	box(a + 0.03, y1 + 0.09, z + 0.004, 0.2, 0.06, 0.003, 0xf6f6f2)
	var s := _text("CONECTADA\nA CENTRAL", Vector3(a + 0.13, y1 + 0.2, z + 0.008), 16, 0x1c1c1e, 0.0016)
	s.double_sided = false
	pieces += 3

## the posters' picture: eight heads, each with another cut (my own drawing)
func _cortes() -> Image:
	var cw := 48
	var ch := 56
	var im := Image.create_empty(cw * 2, ch * 4, false, Image.FORMAT_RGB8)
	var skins := [Color(0.93, 0.76, 0.64), Color(0.86, 0.66, 0.52), Color(0.95, 0.8, 0.7), Color(0.78, 0.58, 0.44)]
	var hairs := [Color(0.12, 0.09, 0.07), Color(0.28, 0.18, 0.1), Color(0.06, 0.06, 0.06), Color(0.4, 0.28, 0.16)]
	for cell in range(8):
		var ox := (cell % 2) * cw
		var oy := (cell / 2) * ch
		var skin: Color = skins[cell % 4]
		var hair: Color = hairs[(cell * 3) % 4]
		var quiff := 3.0 + float((cell * 5) % 4) * 2.0          # how high the top stands
		var beard := cell % 3 == 1
		var side := (cell % 4) - 1.5                              # a little turned
		var bg := Color(0.88, 0.89, 0.9) if cell % 3 != 2 else Color(0.7, 0.74, 0.78)
		for y in range(ch):
			for x in range(cw):
				var c: Color = bg.darkened(float(y) / ch * 0.12)
				var fx := float(x) - 24.0 - side
				var fy := float(y) - 28.0
				if y > 44 and absf(float(x) - 24.0) < 22.0 - (float(y) - 44.0) * -0.4:      # the shoulders
					c = Color(0.16, 0.17, 0.2) if cell % 2 == 0 else Color(0.92, 0.92, 0.9)
				if absf(fx) < 5.0 and y > 36 and y <= 46:                                    # the neck
					c = skin.darkened(0.08)
				var face := (fx * fx) / 81.0 + (fy * fy) / 144.0
				if face < 1.0:
					c = skin
					if beard and fy > 3.0:
						c = hair.lerp(skin, 0.25)
				if absf(fx) > 8.0 and absf(fx) < 10.5 and fy > -3.0 and fy < 3.0:           # the ears
					c = skin.darkened(0.1)
				var hy := fy + 4.0
				var top := (fx * fx) / 110.25 + (hy * hy) / ((12.0 + quiff) * (12.0 + quiff))
				if top < 1.0 and fy < -5.0 + absf(fx) * 0.1:
					var fade := clampf((absf(fx) - 6.0) / 4.0, 0.0, 1.0) * clampf((fy + 12.0) / 6.0, 0.0, 1.0)
					c = hair.lerp(skin.darkened(0.15), fade * 0.8)
				im.set_pixel(ox + x, oy + y, c)
	return im

# ---------------- the pole ----------------
## its plate, arms and chrome caps (the striped drum is its own mesh: it turns)
func _poste_fijo() -> void:
	var g := _gx(POLE_X)
	var f := g + FOOT
	box(POLE_X - 0.05, f + 0.06, 0.0, 0.1, TALL - 0.12, 0.025, CROMO)
	for y: float in [f + 0.1, f + TALL - 0.14]:
		box(POLE_X - 0.015, y, 0.02, 0.03, 0.03, OUT - 0.06, CROMO)
	drum(Vector3(POLE_X, f - 0.02, OUT), 0.04, 0.082, 0.1, CROMO, 16)
	drum(Vector3(POLE_X, f + TALL - 0.12, OUT), 0.082, 0.082, 0.05, CROMO, 16)
	drum(Vector3(POLE_X, f + TALL - 0.07, OUT), 0.082, 0.06, 0.02, CROMO, 16)
	ball(Vector3(POLE_X, f + TALL - 0.05, OUT), 0.058, CROMO, 0.75, 16)
	var p := spot(POLE_X, OUT)
	axis = p
	pieces += 6

func _poste_tambor() -> void:
	var f := _gx(POLE_X) + FOOT
	var hh := TALL - 0.2
	var mid := Vector3(POLE_X, f + 0.08 + hh / 2.0, OUT)
	var drum_m := CylinderMesh.new()
	drum_m.top_radius = 0.055
	drum_m.bottom_radius = 0.055
	drum_m.height = hh
	drum_m.radial_segments = 20
	drum_m.rings = 1
	stripes = StandardMaterial3D.new()
	var tex := ImageTexture.create_from_image(_franjas())
	stripes.albedo_texture = tex
	stripes.emission_enabled = true
	stripes.emission = Color.WHITE
	stripes.emission_texture = tex
	stripes.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	stripes.roughness = 0.4
	var di := MeshInstance3D.new()
	di.mesh = drum_m
	di.material_override = stripes
	di.position = mid
	di.name = "Franjas"
	add_child(di)
	var glass_m := CylinderMesh.new()
	glass_m.top_radius = 0.072
	glass_m.bottom_radius = 0.072
	glass_m.height = hh + 0.02
	glass_m.radial_segments = 20
	glass_m.rings = 1
	glass_m.cap_top = false
	glass_m.cap_bottom = false
	var gi := MeshInstance3D.new()
	gi.mesh = glass_m
	gi.material_override = _material("cristal")
	gi.position = mid
	gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(gi)
	pieces += 2

## the stripes: red, white, blue, white, wound twice round the drum
func _franjas() -> Image:
	var n := 128
	var im := Image.create_empty(n, n, false, Image.FORMAT_RGB8)
	var cols := [Color(0.82, 0.08, 0.1), Color(0.97, 0.97, 0.95), Color(0.1, 0.22, 0.72), Color(0.97, 0.97, 0.95)]
	for y in range(n):
		for x in range(n):
			var t := float(x) / n * 2.0 + float(y) / n * 2.5
			im.set_pixel(x, y, cols[int(floor(t * 4.0)) % 4])
	return im

# ---------------- shut ----------------
## the blue roller shutter down to the step, in front of the glass
func _persiana() -> void:
	var z := -0.08
	var top := HOLE_H - BOX_H
	box(x0 + 0.05, 0.0, z, HOLE_W - 0.1, top, 0.02, AZUL_P)
	var y := 0.12
	while y < top - 0.05:
		box(x0 + 0.05, y, z + 0.02, HOLE_W - 0.1, 0.012, 0.004, AZUL_D)
		y += 0.11
	box(x0 + 0.05, 0.0, z + 0.02, HOLE_W - 0.1, 0.06, 0.01, 0x3a3c40)          # its bottom bar
	for gx: float in [x0 + 0.02, x1 - 0.06]:
		box(gx, 0.0, z - 0.02, 0.04, top, 0.06, 0x6a6c70)                       # the guides
	pieces += 2

# ---------------- hours ----------------
func open_at(day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	for h in HOURS_P:
		if day >= int(h[0]) and day <= int(h[1]) and hour >= (h[2] as Vector2).x and hour < (h[2] as Vector2).y:
			return true
	return false

func set_open(on: bool) -> void:
	shop_open = on
	if stripes != null:
		stripes.emission_energy_multiplier = 0.7 if on else 0.0
	if board_mat != null:
		board_mat.emission_energy_multiplier = 0.35 if on else 0.0
	if _shut != null:
		_shut.visible = not on

## the pole's stripes turn on by `dt` seconds
func spin(dt: float) -> void:
	turn = fposmod(turn + dt * SPEED, 1.0)
	stripes.uv1_offset = Vector3(turn, 0.0, 0.0)

func _process(delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var o := open_at(int(game.weekday), float(game.clock))
		if o != shop_open:
			set_open(o)
	if not shop_open or stripes == null:
		return
	var cam := get_viewport().get_camera_3d()
	if cam != null and cam.global_position.distance_squared_to(global_position) > 3600.0:
		return                 # (nobody sees it turn from 60 m)
	spin(delta)

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)
