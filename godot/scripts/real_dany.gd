extends "res://scripts/obra.gd"
## The pastry shop «Pastelería Dany» on the pedestrian Calle Real, east side, between the brick tower at the corner of
## the Calle de Colón (real_20) and the ochre house of the brown frames (real_16): house real_18 of the map, Catastro
## 4292702VJ5649S, an L that wraps round the back of the brick tower and comes out on the Calle de Colón with a long
## front of its own (the user, 1 December 2026: «Si, vamos con 18, la pastelería Andy (que llamaremos pastelería
## Dany)», with a photo of the shop). Element 25 of the street.
##
## On the Calle Real: white render; the shop below under an arched sign of raspberry pink with the name in a white
## script, «Elaboramos Dulces» under it and two chef's hats; two windows on low walls of orange brick and a glass door
## up two steps, edged in blue; at the south end the house's narrow door in a blue surround with a stepped crest, a
## striped curtain, a black letter box, a red tiled step. Above, two windows with blue reveals and brown roller blinds
## right down. A range of tiles along the front that goes on into real_16's.
## On the Calle de Colón: whitewash on a foot of tan brick laid in herringbone with a row of little tiles, every
## opening painted cobalt blue inside: from the east, the old wooden gate (a row of little panes over two leaves of
## boards in diamonds, studded), the wooden door with a balcony of flowerpots over it, a white box, the round window,
## a window with a blue shutter, two windows behind grilles full of pots, a wider window with a brown blind. The east
## bay (over the gate) stands higher, with its own balcony of flowerpots, a blue chimney and a hip at its end; a
## street lamp on an iron arm. The shop's two potted trees before it (props.gd "maceton", variant 2).
##
## Sources: the user's photo of the shop; Street View of November 2024: on the Calle Real from straight in front (one
## scale, 50.9 px to the metre, the 7.19 m of the map's front); on the Calle de Colón two panoramas, one before the
## door and one at the corner, each square to the front, their scales worked out against the 14.88 m of the map's
## and Catastro's front (±0.3 m), and the same panoramas turned and tilted (the corner, the east bay, the chimney).
## Mine: the hours, what is behind the glass (cakes only), the blinds, how high the upper floor stands: the eaves
## are those of real_16 (its range goes on into this one), so the upper openings are set from the eaves down.
##
## Frames: the place's own is the Calle Real's: origin at the north end of the front (the map's hd.o), +x along it
## southwards, +z out of it (west). The Calle de Colón's: origin at its front's east end, +x westwards along it to
## the brick tower, +z out of it (north-east); `_colon()` sets it as the frame being built.

const HOUSE := "real_18"
const SCRIPT := "res://assets/fuentes/KaushanScript-Regular.ttf"
const NAME := "Pastelería Dany"           # (the user's: «que llamaremos pastelería Dany»)
const MOTTO := "Elaboramos Dulces"
const J := Vector2(-60.6, -49.44)          # the Calle de Colón front: its west end, against the brick tower...
const E := Vector2(-47.91, -41.67)         # ...and its east end
const EAVE := 0.34
const RH := 2.3                            # half the depth of a range of tiles (real_16's)
const PITCH := 0.36
const TOP_FALLBACK := 6.48                 # the eaves over this floor when real_16 is not there to say

# ---- the Calle Real (x from the north end; heights over F0, the street at the shop's door)
const SHOP := [0.37, 5.51]                 # the shop's front, between its two blue edges
const WIN_L := [0.53, 2.0]                 # its windows...
const DOOR_S := [2.36, 3.55]               # ...its glass door...
const WIN_R := [3.96, 5.39]
const SILL := 0.69                         # the windows' sill (the brick under them), over F0
const HEAD := 2.22                         # the shop's heads, over F0
const SIGN0 := 2.3                         # the sign's foot, its ends' top, its middle's top, over F0
const SIGN1 := 3.0
const SIGN2 := 3.38
const STEP := 0.39                         # the shop's floor over the street at its door (two steps)
const HDOOR := [5.89, 6.66]                # the house's door
const HDOOR_HEAD := 2.32
const UP_R := [[1.45, 2.95], [4.54, 6.09]] # the two windows above
const UP_HEAD := 1.2                       # their heads under the eaves...
const UP_TALL := 1.37                      # ...and how tall they are
# ---- the Calle de Colón (x from the east end, westwards)
const LEN_C := 14.88
const STEP_X := 4.58                       # where the higher east bay ends
const RISE_E := 0.5                        # how much higher it stands
const GATE := [0.47, 2.89, 2.47]           # the gate: x0, x1, head over the street
const CDOOR := [4.78, 5.72, 2.38]          # the door
const BAL := [4.63, 5.62, 4.53, 5.73]      # the balcony over the door: its window, its railing
const BAL_E := [1.15, 1.85, 0.89, 2.04]    # the east bay's balcony of flowerpots
const ROUND := Vector3(8.45, 1.28, 0.38)   # the round window: x, its middle under the eaves, radius
const NARROW := [10.28, 10.83]             # the window with the blue shutter
const WIDE := [11.09, 12.6]                # the wider window with the brown blind
const LOWS := [[9.17, 10.11], [12.05, 13.26]]  # the two windows behind grilles
const LOW_SILL := 0.85
const LOW_HEAD := 1.95
const FOOT := 0.81                         # the herringbone foot's top over the street
const LAMP_X := 7.4
const CHIMNEY := [2.25, 2.75, -0.8, -1.3]
const DROP := 0.3                          # (the upper openings sit this much lower under the eaves than in Street View)

const BLUE := 0x2546b0                     # the cobalt blue round every opening
const BLUE_D := 0x1d3a92
const PINK := 0xb32a66                     # the sign
const PINK_D := 0x8a1f4e
const ALU := 0xeeeeea
const GLASS := 0x1f2a33
const BLIND := 0x6b4a32                    # the brown roller blinds
const BLIND_D := 0x523726
const WOOD := 0x6a4a30
const WOOD_D := 0x4a3424
const NEGRO := 0x1f2022
const TERRA := 0xb4643c                    # the flowerpots
const LEAF := 0x4f7f34
const LEAF2 := 0x6a9a45
const RED_TILE := 0xa8432e
const PIPE := 0x9a9a96
const FLAT := 0x8f8a80
const STEP_K := 0xbfbab0
const NOSE := 0x9a6a4e
## the pastry shop's hours (mine): Monday to Saturday 9-14 and 17-20:30, Sunday 9-14:30; always open in Modo Golismeo
const HOURS := {0: [[9.0, 14.0], [17.0, 20.5]], 1: [[9.0, 14.0], [17.0, 20.5]], 2: [[9.0, 14.0], [17.0, 20.5]],
	3: [[9.0, 14.0], [17.0, 20.5]], 4: [[9.0, 14.0], [17.0, 20.5]], 5: [[9.0, 14.0], [17.0, 20.5]], 6: [[9.0, 14.5]]}

var openings := 0
var balconies := 0
var grilles := 0
var signs := 0
var fits := false
var out_of := Vector2.ZERO                 # which way the Calle Real front looks, in the town
var out_colon := Vector2.ZERO              # which way the Calle de Colón front looks
var colon_inward := false                  # (the self-test: the Colón frame's +z points away from the house)
var top_r := TOP_FALLBACK                  # the eaves over this floor
var top_e := TOP_FALLBACK + RISE_E
var ridge_y := 0.0
var f0 := 0.0
var feet: Array = []                       # every door's foot over the street under it
var grounds_r: Array = []
var grounds_c: Array = []
var pots: Array = []                       # the two potted trees, in the town
var shop_open := true
var _ln := 0.0
var _xc := Transform3D.IDENTITY            # the Calle de Colón's frame, in this place's
var _ln_c := LEN_C
var _open: Node3D
var _shut: Node3D

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	var name_of: String = String(key) if key is String else ""
	if name_of.begins_with("in:"):          # what is behind glass and lit: its colour, glowing a little
		var c: Color = Parts.col(name_of.substr(3).hex_to_int())
		var im := StandardMaterial3D.new()
		im.albedo_color = c
		im.emission_enabled = true
		im.emission = c
		im.emission_energy_multiplier = 0.5
		_mats[key] = im
		return im
	match name_of:
		"blanco":           # the white render, whitewashed on the Calle de Colón
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.96, 0.93)), 0.15)
		"rosa":             # the sign's raspberry pink
			var pm := StandardMaterial3D.new()
			pm.albedo_color = Parts.col(PINK)
			pm.roughness = 0.45
			m = _glow(pm, 0.12)
		"ladrillo":         # the orange brick under the shop's windows
			var picked: String = Tex.pick("brick_orange")
			if picked != "":
				var tinted: bool = bool(Tex.info(picked.get_slice("@", 0))["tint"])
				m = Tex.mat(picked, Color(0.95, 0.72, 0.56) if tinted else Color.WHITE)
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				bm.albedo_color = Color(0.92, 0.66, 0.5)
				m = bm
		"espiga":           # the tan brick of the Calle de Colón's foot, laid in herringbone (drawn here)
			var em := StandardMaterial3D.new()
			em.albedo_texture = _herringbone()
			em.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			em.roughness = 0.95
			m = _glow(em, 0.06)
		"cristal":          # glass you see the shop through
			var cm := StandardMaterial3D.new()
			cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cm.albedo_color = Color(0.55, 0.68, 0.74, 0.2)
			cm.roughness = 0.15
			cm.metallic_specular = 0.6
			cm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = cm
		"farol":            # the street lamp's glass, a little lit
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(1.0, 0.9, 0.62)
			fm.emission_enabled = true
			fm.emission = Color(1.0, 0.82, 0.5)
			fm.emission_energy_multiplier = 0.6
			m = fm
		_:
			return super(key)
	_mats[key] = m
	return m

## the herringbone: rows of tan bricks in chevrons with pale joints, a tile 0.48 m wide and 0.36 m high
func _herringbone() -> ImageTexture:
	var img := Image.create(128, 96, false, Image.FORMAT_RGB8)
	var joint := Color(0.86, 0.8, 0.7)
	for y in range(96):
		var row := y / 48
		var ly := y % 48
		for x in range(128):
			var c := joint
			if ly >= 2:
				var s := x + absi(ly - 25) + row * 11
				if s % 22 >= 3:
					var k := (s / 22 + row * 5) % 4
					c = [Color(0.79, 0.6, 0.42), Color(0.74, 0.55, 0.38), Color(0.83, 0.65, 0.46), Color(0.77, 0.57, 0.4)][k]
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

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
	for k in range(7):
		var h := MapData.height(spot(_ln * k / 6.0, 0.45))
		lows = minf(lows, h)
		highs = maxf(highs, h)
	level = (lows + highs) / 2.0 + 0.02
	transform.origin.y = level
	W.add_child(self)
	var rm = W.get("real_marcos")                 # the eaves: real_16's, whose range goes on into this one
	if rm != null:
		top_r = float(rm.TOP) + float(rm.level) - level
	top_e = top_r + RISE_E
	# the Calle de Colón's frame
	var ec := _here(E)
	var jc := _here(J)
	_ln_c = ec.distance_to(jc)
	var dc := (jc - ec).normalized()
	_xc = Transform3D(Basis(Vector3(dc.x, 0, dc.y), Vector3.UP, Vector3(-dc.y, 0, dc.x)), Vector3(ec.x, 0.0, ec.y))
	var oc: Vector3 = transform.basis * Vector3(-dc.y, 0, dc.x)
	out_colon = Vector2(oc.x, oc.z)
	# the outline, its four street corners
	var lid: Array = []
	var on_real: Array = []
	var on_colon: Array = []
	var found := 0
	var raw: Array = hd["pieces"][0]["ring"]
	var mid := Vector2.ZERO
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var q := _here(p)
		var r := false
		var c := false
		if p.distance_to(pa) < 0.05:
			r = true
			q = Vector2.ZERO
		elif p.distance_to(pb) < 0.05:
			r = true
			q = Vector2(_ln, 0.0)
		elif p.distance_to(J) < 0.05:
			c = true
			q = jc
		elif p.distance_to(E) < 0.05:
			c = true
			q = ec
		if r or c:
			found += 1
		on_real.append(r)
		on_colon.append(c)
		lid.append(q)
		mid += q
	mid /= float(lid.size())
	fits = found == 4
	colon_inward = Vector2(-dc.y, dc.x).dot(mid - (ec + jc) / 2.0) > 0.0
	var rn := lid.size()
	var skip: Array = []
	for i in range(rn):
		var k := (i + 1) % rn
		if (on_real[i] and on_real[k]) or (on_colon[i] and on_colon[k]):
			skip.append(i)
	ring_walls(lid, -1.5, top_r + 0.03, "blanco", skip)
	home()
	f0 = ground((DOOR_S[0] + DOOR_S[1]) / 2.0, 0.4)
	for x: float in [0.3, _ln / 2.0, _ln - 0.3]:
		grounds_r.append(ground(x, 0.4))
	_real()
	_colon()
	for x: float in [0.3, _ln_c / 2.0, _ln_c - 0.3]:
		grounds_c.append(_g(x, 0.4))
	_calle_colon()
	home()
	_tejados(lid)
	home()
	_commit()
	_open = _node("Abierta")
	_tienda(true)
	_commit_to(_open)
	_shut = _node("Cerrada")
	_tienda(false)
	_commit_to(_shut)
	home()
	for at: float in [1.95, 4.24]:                # the shop's two potted trees (street furniture: a car knocks them over)
		var pp := spot(at, 0.62)
		pots.append(pp)
		var near := 99.0
		for e in W.extra_props:
			near = minf(near, pp.distance_to(e[1]))
		if near > 0.9:
			W.extra_props.append(["maceton", pp, 0.0, 2])
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, top_r)
	set_open(open_at(1, 12.0))

func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

## the street under a spot of the frame being built, over this place's floor
func _g(x: float, z: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return ground(p.x, p.z)

func _colon() -> void:
	_xf = _xc

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

func _letrero(s: String, at: Vector3, px: int, hex: int, pixel: float, outline := 0) -> Label3D:
	var l: Label3D = _text(s, at, px, hex, pixel)
	var ft = load(SCRIPT) if ResourceLoader.exists(SCRIPT) else null
	if ft is Font:
		l.font = ft
	if outline > 0:
		l.outline_size = outline
		l.outline_modulate = Parts.col(PINK_D)
	return l

# ---------------- pieces ----------------
## an opening's reveals painted blue (a little in front of the wall's own), and a blue band round it on the face
func _azul(r: Rect2, band := 0.0, sill := true) -> void:
	var a := r.position
	var b := r.end
	var d := DEEP - 0.004
	box(a.x + 0.002, a.y, -d, 0.01, r.size.y, d - 0.002, BLUE)
	box(b.x - 0.012, a.y, -d, 0.01, r.size.y, d - 0.002, BLUE)
	box(a.x, b.y - 0.012, -d, r.size.x, 0.01, d - 0.002, BLUE)
	if sill:
		box(a.x, a.y + 0.002, -d, r.size.x, 0.01, d - 0.002, BLUE)
	if band > 0.0:
		box(a.x - band, a.y, 0.0, band, r.size.y, 0.012, BLUE)
		box(b.x, a.y, 0.0, band, r.size.y, 0.012, BLUE)
		box(a.x - band, b.y, 0.0, r.size.x + 2.0 * band, band, 0.012, BLUE)
		if sill:
			box(a.x - band, a.y - band, 0.0, r.size.x + 2.0 * band, band, 0.012, BLUE)

## a window of white frames with a brown roller blind `drop` of the way down
func _ventana(r: Rect2, drop: float) -> void:
	window(r, ALU, GLASS, 0)
	var top := r.end.y - 0.18
	box(r.position.x + 0.01, top, -0.24, r.size.x - 0.02, 0.17, 0.04, BLIND_D)
	if drop > 0.01:
		var d := (top - r.position.y) * drop
		box(r.position.x + 0.02, top - d, -0.215, r.size.x - 0.04, d, 0.02, BLIND)
		var y := top - d + 0.045
		while y < top - 0.02:
			box(r.position.x + 0.02, y, -0.196, r.size.x - 0.04, 0.01, 0.006, BLIND_D)
			y += 0.055

## a flowerpot of terracotta with its plant, its foot at `p`
func _maceta(p: Vector3, s := 1.0) -> void:
	drum(p, 0.06 * s, 0.085 * s, 0.13 * s, TERRA, 8)
	ball(p + Vector3(0, 0.2 * s, 0), 0.1 * s, LEAF if int(p.x * 10.0) % 2 == 0 else LEAF2, 0.9, 8, 5)

## a balcony: a thin slab, a railing of upright bars, flowerpots on the rail and on the slab
func _balcon(x0: float, x1: float, y: float, out: float, rail: float, pots_on: int) -> void:
	box(x0, y - 0.08, -0.03, x1 - x0, 0.08, out + 0.03, STEP_K)
	var z := out - 0.04
	bar(Vector3(x0 + 0.03, y + rail, 0.02), Vector3(x0 + 0.03, y + rail, z), 0.03, 0.02, NEGRO)
	bar(Vector3(x0 + 0.03, y + rail, z), Vector3(x1 - 0.03, y + rail, z), 0.03, 0.02, NEGRO)
	bar(Vector3(x1 - 0.03, y + rail, z), Vector3(x1 - 0.03, y + rail, 0.02), 0.03, 0.02, NEGRO)
	bar(Vector3(x0 + 0.03, y + 0.05, z), Vector3(x1 - 0.03, y + 0.05, z), 0.02, 0.02, NEGRO)
	bar(Vector3(x0 + 0.03, y + rail * 0.55, z), Vector3(x1 - 0.03, y + rail * 0.55, z), 0.015, 0.015, NEGRO)
	var n := maxi(3, int(round((x1 - x0) / 0.1)))
	for i in range(n + 1):
		box(lerpf(x0 + 0.03, x1 - 0.03, float(i) / n) - 0.007, y, z - 0.007, 0.014, rail, 0.014, NEGRO)
	for zz: float in [0.12, z - 0.12]:
		for x: float in [x0 + 0.03, x1 - 0.03]:
			box(x - 0.007, y, zz - 0.007, 0.014, rail, 0.014, NEGRO)
	for i in range(pots_on):                      # on the rail, hung over it...
		var px := lerpf(x0 + 0.15, x1 - 0.15, (i + 0.5) / pots_on)
		_maceta(Vector3(px, y + rail + 0.01, z), 0.9)
	for i in range(pots_on - 1):                  # ...and on the slab
		var sx := lerpf(x0 + 0.2, x1 - 0.2, (i + 0.5) / maxf(1.0, pots_on - 1.0))
		_maceta(Vector3(sx, y, out * 0.45), 1.15)
	balconies += 1

## the grille before a window on the Calle de Colón: a cage of black bars with a tray of flowerpots inside
func _jaula(x0: float, x1: float, y0: float, y1: float) -> void:
	var a := x0 - 0.14
	var b := x1 + 0.14
	var bot := y0 - 0.1
	var top := y1 + 0.06
	var z := 0.2
	var n := maxi(4, int(round((b - a) / 0.11)))
	for i in range(n + 1):
		box(lerpf(a, b, float(i) / n) - 0.009, bot, z - 0.009, 0.018, top - bot, 0.018, NEGRO)
	for y: float in [bot + 0.02, (bot + top) / 2.0, top - 0.02]:
		box(a, y - 0.01, z - 0.015, b - a, 0.02, 0.03, NEGRO)
	for x: float in [a, b]:                       # its sides back to the wall
		for y: float in [bot + 0.02, top - 0.02]:
			box(x - 0.01, y - 0.01, 0.0, 0.02, 0.02, z, NEGRO)
		box(x - 0.009, bot, 0.1 - 0.009, 0.018, top - bot, 0.018, NEGRO)
	for k in range(5):                            # curls along its head
		var cx := lerpf(a + 0.1, b - 0.1, (k + 0.5) / 5.0)
		for s in range(6):
			var a0 := TAU * s / 6.0
			var a1 := TAU * (s + 1) / 6.0
			bar(Vector3(cx + cos(a0) * 0.05, top + 0.05 + sin(a0) * 0.05, z), Vector3(cx + cos(a1) * 0.05, top + 0.05 + sin(a1) * 0.05, z), 0.012, 0.012, NEGRO)
	box(a, bot - 0.02, 0.0, b - a, 0.03, z + 0.01, NEGRO)            # the tray
	var m := maxi(2, int((b - a) / 0.33))
	for i in range(m):
		_maceta(Vector3(lerpf(a + 0.15, b - 0.15, (i + 0.5) / m), bot + 0.01, z * 0.5), 1.1)
	grilles += 1

## a vent's grating low on the foot
func _rejilla(x0: float, x1: float, y0: float, y1: float) -> void:
	box(x0, y0, 0.03, x1 - x0, y1 - y0, 0.012, 0x2a2826)
	var n := maxi(2, int((x1 - x0) / 0.05))
	for i in range(n):
		box(lerpf(x0 + 0.02, x1 - 0.02, (i + 0.5) / n) - 0.008, y0 + 0.02, 0.04, 0.016, y1 - y0 - 0.04, 0.008, 0x5a5650)

# ---------------- the Calle Real ----------------
func _real() -> void:
	home()
	var us := top_r - UP_HEAD - UP_TALL
	var uh := top_r - UP_HEAD
	var holes: Array = [Rect2(WIN_L[0], f0 + SILL, WIN_L[1] - WIN_L[0], HEAD - SILL), Rect2(DOOR_S[0], -1.5, DOOR_S[1] - DOOR_S[0], f0 + HEAD + 1.5),
		Rect2(WIN_R[0], f0 + SILL, WIN_R[1] - WIN_R[0], HEAD - SILL), Rect2(HDOOR[0], -1.5, HDOOR[1] - HDOOR[0], f0 + HDOOR_HEAD + 1.5)]
	for q in UP_R:
		holes.append(Rect2(q[0], us, q[1] - q[0], uh - us))
	masonry(0.0, _ln, -1.5, top_r + 0.03, holes, [], "blanco", "blanco")
	# the shop's front: blue edges, the brick under its windows with its white sill, the vent
	for x: float in [SHOP[0], SHOP[1] - 0.12]:
		box(x, -1.5, 0.0, 0.12, 1.5 + f0 + SIGN0, 0.03, BLUE)
	for q in [[SHOP[0] + 0.12, WIN_L[1]], [WIN_R[0], SHOP[1] - 0.12]]:     # the brick under each window, its white sill
		var x0: float = q[0]
		var x1: float = q[1]
		box(x0, -1.5, 0.0, x1 - x0, 1.5 + f0 + SILL - 0.05, 0.025, "ladrillo")
		box(x0 - 0.01, f0 + SILL - 0.05, 0.0, x1 - x0 + 0.02, 0.05, 0.07, 0xe4e0d6)
	for q in [WIN_L, WIN_R]:
		_escaparate(Rect2(q[0], f0 + SILL, q[1] - q[0], HEAD - SILL))
	_rejilla(4.46, 4.83, f0 + 0.2, f0 + 0.55)
	# the glass door up its two steps
	var dr := Rect2(DOOR_S[0], f0 + STEP, DOOR_S[1] - DOOR_S[0], HEAD - STEP)
	_puerta_tienda(dr)
	feet.append(STEP)
	box(DOOR_S[0] - 0.06, -1.0, -DEEP, DOOR_S[1] - DOOR_S[0] + 0.12, 1.0 + f0 + 0.2, DEEP + 0.45, STEP_K)
	box(DOOR_S[0] - 0.03, -1.0, -DEEP, DOOR_S[1] - DOOR_S[0] + 0.06, 1.0 + f0 + STEP - 0.002, DEEP + 0.22, STEP_K)
	for q in [[f0 + 0.2, 0.45], [f0 + STEP - 0.002, 0.22]]:          # their stainless edges
		box(DOOR_S[0] - 0.05, q[0] - 0.03, q[1] - 0.004, DOOR_S[1] - DOOR_S[0] + 0.1, 0.032, 0.012, 0xb8bcc0)
	_rotulo()
	# the house's door
	_casa_puerta()
	# above: two windows with blue reveals, the brown blinds right down
	for q in UP_R:
		var r := Rect2(q[0], us, q[1] - q[0], uh - us)
		_azul(r, 0.06)
		_ventana(r, 1.0)
		box(r.position.x - 0.08, r.position.y - 0.11, 0.0, r.size.x + 0.16, 0.05, 0.08, 0xe4e0d6)
		openings += 1
	# the meter's box, the junction box, the two downpipes, the cable under the eaves
	var gm := ground(0.2, 0.4)
	box(0.06, gm + 1.53, 0.0, 0.24, 0.34, 0.12, 0x9a9890)
	box(0.1, gm + 1.62, 0.12, 0.16, 0.12, 0.006, 0x3a3c40)
	box(0.98, f0 + 3.45, 0.0, 0.2, 0.28, 0.1, 0xe8e6e0)
	for x: float in [0.04, _ln - 0.12]:
		box(x, -0.4, 0.04, 0.08, top_r - 0.1 + 0.4, 0.08, PIPE)
		box(x - 0.01, top_r - 0.14, 0.0, 0.1, 0.06, 0.13, PIPE)
	var cy := top_r - 0.13
	var cn := 3
	for i in range(cn):
		var a := _ln * i / cn
		var b := _ln * (i + 1) / cn
		var m := (a + b) / 2.0
		bar(Vector3(a, cy, 0.03), Vector3(m, cy - 0.05, 0.03), 0.02, 0.02, NEGRO)
		bar(Vector3(m, cy - 0.05, 0.03), Vector3(b, cy, 0.03), 0.02, 0.02, NEGRO)
	bar(Vector3(1.08, f0 + 3.73, 0.05), Vector3(1.08, cy, 0.03), 0.02, 0.02, NEGRO)

## a shop window: its frame of white aluminium, glass you see in through
func _escaparate(r: Rect2) -> void:
	var z := -0.12
	box(r.position.x + 0.03, r.position.y + 0.03, z - 0.01, r.size.x - 0.06, r.size.y - 0.06, 0.008, "cristal")
	for q in [[r.position.x, r.position.y, 0.05, r.size.y], [r.end.x - 0.05, r.position.y, 0.05, r.size.y], [r.position.x, r.position.y, r.size.x, 0.05],
			[r.position.x, r.end.y - 0.05, r.size.x, 0.05]]:
		box(q[0], q[1], z - 0.03, q[2], q[3], 0.06, ALU)
	box(r.position.x, r.position.y, -DEEP + 0.01, r.size.x, 0.01, DEEP - 0.165 - 0.01, 0xe4e0d6)      # the sill inside
	openings += 1

## the shop's door: a frame of white aluminium round a leaf of glass, its pull
func _puerta_tienda(r: Rect2) -> void:
	var z := -0.16
	box(r.position.x, r.position.y, z - 0.03, 0.06, r.size.y, 0.06, ALU)
	box(r.end.x - 0.06, r.position.y, z - 0.03, 0.06, r.size.y, 0.06, ALU)
	box(r.position.x, r.end.y - 0.06, z - 0.03, r.size.x, 0.06, 0.06, ALU)
	var lx := r.position.x + 0.06
	var lw := r.size.x - 0.12
	box(lx, r.position.y, z - 0.02, lw, 0.1, 0.04, ALU)
	box(lx, r.end.y - 0.14, z - 0.02, lw, 0.08, 0.04, ALU)
	box(lx, r.position.y, z - 0.02, 0.05, r.size.y - 0.06, 0.04, ALU)
	box(lx + lw - 0.05, r.position.y, z - 0.02, 0.05, r.size.y - 0.06, 0.04, ALU)
	box(lx + 0.05, r.position.y + 0.1, z - 0.004, lw - 0.1, r.size.y - 0.3, 0.008, "cristal")
	box(lx + lw - 0.14, r.position.y + 0.85, z + 0.02, 0.025, 0.4, 0.03, 0xb8bcc0)
	openings += 1

## the sign: a board of raspberry pink with an arched head, the name in a white script, the motto, two chef's hats
func _rotulo() -> void:
	var pts := PackedVector2Array()
	var a: float = SHOP[0]
	var b: float = SHOP[1]
	pts.append(Vector2(a, f0 + SIGN0))
	pts.append(Vector2(b, f0 + SIGN0))
	var n := 14
	for i in range(n + 1):
		var t := float(i) / n
		var x := lerpf(b, a, t)
		var s := (x - (a + b) / 2.0) / ((b - a) / 2.0)
		pts.append(Vector2(x, f0 + SIGN1 + (SIGN2 - SIGN1) * (1.0 - s * s)))
	slab(pts, 0.1, 0.1, "rosa")
	# its darker edge along the head
	for i in range(n):
		var p: Vector2 = pts[2 + i]
		var q: Vector2 = pts[3 + i]
		bar(Vector3(p.x, p.y - 0.025, 0.105), Vector3(q.x, q.y - 0.025, 0.105), 0.006, 0.04, PINK_D)
	var mid := (a + b) / 2.0 + 0.12
	_letrero(NAME, Vector3(mid, f0 + 2.98, 0.112), 64, 0xffffff, 0.0068, 0)
	_letrero(MOTTO, Vector3(mid, f0 + 2.52, 0.112), 64, 0xffffff, 0.0042, 10)
	for c in [Vector2(1.18, f0 + 2.86), Vector2(4.82, f0 + 2.9)]:       # the two chef's hats in white rounds
		var ring := oval(c.x, c.y, 0.17, 0.17, 16)
		slab(ring, 0.108, 0.004, 0xf6f4ee)
		box(c.x - 0.075, c.y - 0.1, 0.112, 0.15, 0.07, 0.006, PINK_D)               # the hat's band...
		for pf in [Vector3(c.x, c.y + 0.03, 0.075), Vector3(c.x - 0.06, c.y - 0.005, 0.05), Vector3(c.x + 0.06, c.y - 0.005, 0.05)]:
			slab(oval(pf.x, pf.y, pf.z, pf.z, 12), 0.114, 0.004, PINK_D)       # ...and its puff
	var lg := Vector2(2.1, f0 + 3.3)                                    # the little orange round over the name
	slab(oval(lg.x, lg.y, 0.09, 0.09, 12), 0.106, 0.006, 0xe8862a)
	box(lg.x - 0.008, lg.y - 0.05, 0.113, 0.016, 0.1, 0.004, 0xffffff)
	signs += 1

## the house's narrow door: the blue surround with its stepped crest, the black letter box, the red step, the
## striped curtain across the open doorway, the dark hall behind
func _casa_puerta() -> void:
	var x0: float = HDOOR[0]
	var x1: float = HDOOR[1]
	var g := ground((x0 + x1) / 2.0, 0.4)
	var y0 := g + 0.15
	var hy := f0 + HDOOR_HEAD
	feet.append(y0 - g)
	box(x0 - 0.09, -1.5, 0.0, 0.09, 1.5 + hy + 0.08, 0.02, BLUE)
	box(x1, -1.5, 0.0, 0.33, 1.5 + hy + 0.08, 0.02, BLUE)
	box(x0 - 0.09, hy, 0.0, x1 - x0 + 0.42, 0.08, 0.02, BLUE)
	box(x0 + 0.14, hy + 0.08, 0.0, 0.59, 0.18, 0.02, BLUE)
	box(x0 + 0.26, hy + 0.26, 0.0, 0.35, 0.17, 0.02, BLUE)
	_azul(Rect2(x0, -1.0, x1 - x0, hy + 1.0), 0.0, false)
	box(x1 + 0.02, f0 + 1.67, 0.02, 0.24, 0.39, 0.1, NEGRO)          # the letter box
	box(x1 + 0.05, f0 + 1.95, 0.12, 0.18, 0.02, 0.006, 0x3a3a3c)
	box(x0, -1.0, -DEEP, x1 - x0, 1.0 + y0 - 0.002, DEEP + 0.12, RED_TILE)      # the red tiled step
	for k in range(3):
		box(x0 + 0.005, y0 - 0.0015, -DEEP + 0.1 + k * 0.12, x1 - x0 - 0.01, 0.002, 0.004, 0x7a2e20)
	var cols := [0x6b4a32, 0xd8c8a8, 0x2a2624, 0xb89a6e, 0xe8dcc4, 0x4a3a2c]
	var n := 8
	var w := (x1 - x0 - 0.04) / n
	for i in range(n):                            # the curtain, in stripes, hanging a little loose
		box(x0 + 0.02 + i * w, y0 + 0.03, -0.12 - 0.01 * (i % 2), w, hy - y0 - 0.06, 0.01, cols[i % cols.size()])
	box(x0 + 0.02, hy - 0.05, -0.14, x1 - x0 - 0.04, 0.025, 0.04, 0x8a8a8a)       # its rod
	box(x0, y0, -DEEP - 1.2, x1 - x0, hy - y0, 0.02, 0x1a1816)                     # the hall's dark
	openings += 1

## what is behind the shop's glass: the room, cakes in the left window, the cake fridge in the right one, the
## counter at the back. Lit when it is open, dark when it is shut.
func _tienda(lit: bool) -> void:
	home()
	var fy := f0 + STEP - 0.01
	var x0: float = WIN_L[0] + 0.02
	var x1: float = WIN_R[1] - 0.02
	var zf := -DEEP - 0.02
	var zb := -3.6
	var d := zf - zb
	var wall = "in:e9dccf" if lit else 0x3a3632
	var floor_k = "in:c9b8a4" if lit else 0x2a2724
	box(x0, fy - 0.03, zb, x1 - x0, 0.03, d, floor_k)
	box(x0, f0 + 2.95, zb, x1 - x0, 0.03, d, "in:f4efe6" if lit else 0x302d2a)
	box(x0, fy, zb - 0.03, x1 - x0, f0 + 2.95 - fy, 0.03, wall)
	box(x0 - 0.03, fy, zb, 0.03, f0 + 2.95 - fy, d, wall)
	box(x1, fy, zb, 0.03, f0 + 2.95 - fy, d, wall)
	var k := func(h: int): return ("in:%06x" % h) if lit else h
	# the left window: a stepped stand of cakes and trays of pastries
	var sx0: float = WIN_L[0] + 0.1
	var sx1: float = WIN_L[1] - 0.1
	for s in range(3):
		var y := f0 + SILL + 0.02 + s * 0.32
		var z := zf - 0.3 - s * 0.25
		box(sx0, y - 0.04, z, sx1 - sx0, 0.04, 0.28, k.call(0xf2ece2))
		var m := 4 - s
		for i in range(m):
			var cx := lerpf(sx0 + 0.15, sx1 - 0.15, (i + 0.5) / m)
			var c: int = [0xf4e6d0, 0x6a3a22, 0xe8a0b4, 0xf2d27a, 0xc84a5a][(i + s) % 5]
			drum(Vector3(cx, y, z + 0.14), 0.12, 0.12, 0.1 + 0.04 * ((i + s) % 2), k.call(c), 12)
			drum(Vector3(cx, y + 0.1 + 0.04 * ((i + s) % 2), z + 0.14), 0.122, 0.122, 0.015, k.call(0xfaf6ee), 12)
			ball(Vector3(cx, y + 0.135 + 0.04 * ((i + s) % 2), z + 0.14), 0.02, k.call(0xc02030), 1.0, 6, 4)
	# the right window: the cake fridge, glass in front, shelves of cakes
	var fx0: float = WIN_R[0] + 0.2
	var fx1: float = WIN_R[1] - 0.25
	var fz := zf - 0.75
	box(fx0, fy, fz - 0.05, fx1 - fx0, 1.95, 0.05, k.call(0xd8dcdc))
	box(fx0, fy, fz, 0.05, 1.96, 0.6, k.call(0xd8dcdc))
	box(fx1 - 0.05, fy, fz, 0.05, 1.96, 0.6, k.call(0xd8dcdc))
	box(fx0 + 0.05, fy, fz, fx1 - fx0 - 0.1, 0.35, 0.59, k.call(0x9aa0a4))
	box(fx0 + 0.05, fy + 1.8, fz, fx1 - fx0 - 0.1, 0.15, 0.59, k.call(0x9aa0a4))
	for s in range(4):
		var y := fy + 0.4 + s * 0.35
		box(fx0 + 0.05, y, fz, fx1 - fx0 - 0.1, 0.012, 0.55, k.call(0xeef2f4))
		var m := 4
		for i in range(m):
			var cx := lerpf(fx0 + 0.15, fx1 - 0.15, (i + 0.5) / m)
			var c: int = [0xf6e4c4, 0x5a2e1c, 0xf0b8c8, 0xe0c070][(i + s) % 4]
			drum(Vector3(cx, y + 0.012, fz + 0.3), 0.11, 0.11, 0.12, k.call(c), 10)
	box(fx0 + 0.05, fy + 0.35, fz + 0.596, fx1 - fx0 - 0.1, 1.45, 0.008, "cristal")
	# the counter at the back, glass on its top, the shelves behind
	box(DOOR_S[0] - 0.6, fy, zb + 0.9, 2.4, 0.95, 0.55, k.call(0xe8e2d8))
	box(DOOR_S[0] - 0.62, fy + 0.95, zb + 0.88, 2.44, 0.03, 0.59, k.call(0xb8a890))
	box(DOOR_S[0] - 0.55, fy + 0.98, zb + 1.0, 2.3, 0.28, 0.4, "cristal")
	for i in range(6):
		drum(Vector3(DOOR_S[0] - 0.4 + i * 0.38, fy + 0.98, zb + 1.2), 0.08, 0.08, 0.06, k.call([0xf2d27a, 0x6a3a22, 0xe8a0b4][i % 3]), 10)
	for s in range(3):
		box(x0 + 0.4, fy + 1.1 + s * 0.4, zb, x1 - x0 - 0.8, 0.025, 0.3, k.call(0xb89a74))
		for i in range(7):
			box(x0 + 0.55 + i * 0.55, fy + 1.125 + s * 0.4, zb + 0.06, 0.3, 0.22, 0.18, k.call([0xf0e0c8, 0xe8b4c4, 0xd8c890, 0xc8d8e8][(i + s) % 4]))
	if lit:
		box(x0 + 0.6, f0 + 2.9, zf - 1.6, x1 - x0 - 1.2, 0.04, 0.12, "in:fffaf0")

# ---------------- the Calle de Colón ----------------
func _calle_colon() -> void:
	_colon()
	var gd := _g((CDOOR[0] + CDOOR[1]) / 2.0, 0.4)
	var gg := _g((GATE[0] + GATE[1]) / 2.0, 0.4)
	var gate := Rect2(GATE[0], -1.5, GATE[1] - GATE[0], gg + GATE[2] + 1.5)
	var door := Rect2(CDOOR[0], -1.5, CDOOR[1] - CDOOR[0], gd + CDOOR[2] + 1.5)
	var bal := Rect2(BAL[0], top_r - 2.17 - DROP, BAL[1] - BAL[0], 1.62)
	var bal_e := Rect2(BAL_E[0], top_r - 1.44 - DROP, BAL_E[1] - BAL_E[0], 1.55)
	var rr: float = ROUND.z
	var rc := Vector2(ROUND.x, top_r - ROUND.y - DROP)
	var round_hole := Rect2(rc.x - rr, rc.y - rr, 2.0 * rr, 2.0 * rr)
	var narrow := Rect2(NARROW[0], top_r - 1.49 - DROP, NARROW[1] - NARROW[0], 1.04)
	var wide := Rect2(WIDE[0], top_r - 1.63 - DROP, WIDE[1] - WIDE[0], 1.23)
	var lows: Array = []
	for q in LOWS:
		var gl := _g((q[0] + q[1]) / 2.0, 0.4)
		lows.append(Rect2(q[0], gl + LOW_SILL, q[1] - q[0], LOW_HEAD - LOW_SILL))
	masonry(0.0, STEP_X, -1.5, top_e + 0.03, [gate, bal_e], [], "blanco", "blanco")
	masonry(STEP_X, _ln_c, -1.5, top_r + 0.03, [door, bal, round_hole, narrow, wide] + lows, [], "blanco", "blanco")
	# the herringbone foot, broken by the gate and the door
	_espiga(GATE[1], CDOOR[0] - 0.14)
	_espiga(CDOOR[1] + 0.14, _ln_c)
	_espiga(0.0, GATE[0])
	# the gate
	_azul(gate, 0.0, false)
	_porton(Rect2(GATE[0], gg, GATE[1] - GATE[0], GATE[2]))
	# the door, its blue surround, its balcony
	_azul(door, 0.0, false)
	var dh := gd + CDOOR[2]
	box(CDOOR[0] - 0.14, -1.5, 0.0, 0.14, 1.5 + dh + 0.14, 0.02, BLUE)
	box(CDOOR[1], -1.5, 0.0, 0.14, 1.5 + dh + 0.14, 0.02, BLUE)
	box(CDOOR[0], dh, 0.0, CDOOR[1] - CDOOR[0], 0.14, 0.02, BLUE)
	_puerta_colon(Rect2(CDOOR[0], gd + 0.12, CDOOR[1] - CDOOR[0], CDOOR[2] - 0.12))
	feet.append(0.12)
	box(CDOOR[0] - 0.02, -1.0, -DEEP, CDOOR[1] - CDOOR[0] + 0.04, 1.0 + gd + 0.12 - 0.002, DEEP + 0.18, 0x3a3a3a)
	_azul(bal, 0.1)
	window(Rect2(bal.position.x, bal.position.y, bal.size.x, bal.size.y), ALU, GLASS, 1)
	box(bal.position.x + 0.08, bal.position.y + 0.1, -DEEP + 0.045, bal.size.x - 0.16, bal.size.y - 0.3, 0.008, 0xf0ece4)   # a lace curtain
	_balcon(BAL[2], BAL[3], bal.position.y, 0.32, 0.99, 3)
	openings += 1
	# the east bay's balcony of flowerpots
	_azul(bal_e, 0.0)
	window(bal_e, ALU, GLASS, 1)
	_balcon(BAL_E[2], BAL_E[3], bal_e.position.y, 0.3, 0.81, 3)
	openings += 1
	# the round window
	_ojo(rc, rr)
	# the window with the blue shutter, the wider one with the brown blind
	_azul(narrow, 0.0)
	var nz := -DEEP + 0.05
	for k in range(2):
		var lx := narrow.position.x + 0.02 + k * (narrow.size.x - 0.04) / 2.0
		var lw := (narrow.size.x - 0.04) / 2.0
		box(lx, narrow.position.y + 0.02, nz - 0.03, lw - 0.005, narrow.size.y - 0.04, 0.03, BLUE)
		box(lx + 0.05, narrow.position.y + 0.1, nz, lw - 0.1, narrow.size.y * 0.4, 0.008, BLUE_D)
		box(lx + 0.05, narrow.position.y + narrow.size.y * 0.52, nz, lw - 0.1, narrow.size.y * 0.4, 0.008, BLUE_D)
	box(narrow.position.x - 0.05, narrow.position.y - 0.06, 0.0, narrow.size.x + 0.1, 0.05, 0.07, 0xe4e0d6)
	_azul(wide, 0.0)
	_ventana(wide, 0.85)
	box(wide.position.x - 0.06, wide.position.y - 0.06, 0.0, wide.size.x + 0.12, 0.05, 0.07, 0xe4e0d6)
	openings += 2
	# the two windows behind grilles full of flowerpots, the vents under them
	for r: Rect2 in lows:
		_azul(r, 0.0)
		_ventana(r, 0.3)
		_jaula(r.position.x, r.end.x, r.position.y, r.end.y)
		openings += 1
	for q in [[9.48, 9.98], [12.48, 12.88]]:
		var gv := _g((q[0] + q[1]) / 2.0, 0.4)
		_rejilla(q[0], q[1], gv + 0.03, gv + 0.27)
	# the boxes on the wall, the extractor, the cable, the street lamp, the step's band of render
	box(4.2, gd + 1.15, 0.0, 0.3, 0.37, 0.1, 0xeeece6)
	box(4.26, gd + 1.27, 0.1, 0.18, 0.14, 0.004, 0x8a9096)
	box(3.9, gd + 2.6, 0.0, 0.16, 0.25, 0.09, 0xa8a8a2)
	var gx := _g(14.1, 0.4)
	box(14.03, gx + 2.12, 0.0, 0.14, 0.14, 0.1, 0xe8e6e0)
	drum(Vector3(14.1, gx + 2.08, 0.18), 0.1, 0.1, 0.18, 0xeeece6, 12)
	drum(Vector3(14.1, gx + 2.26, 0.18), 0.12, 0.03, 0.06, 0xeeece6, 12)
	var cy := gd + 2.73
	var cn := 6
	for i in range(cn):
		var a := _ln_c * i / cn
		var b := _ln_c * (i + 1) / cn
		var m := (a + b) / 2.0
		bar(Vector3(a, cy, 0.03), Vector3(m, cy - 0.04, 0.03), 0.02, 0.02, NEGRO)
		bar(Vector3(m, cy - 0.04, 0.03), Vector3(b, cy, 0.03), 0.02, 0.02, NEGRO)
	bar(Vector3(3.98, gd + 2.6, 0.05), Vector3(3.98, cy, 0.03), 0.02, 0.02, NEGRO)
	_farola(LAMP_X, top_r - 0.35)

## the tan brick foot in herringbone, from x0 to x1, its top following the street; a course of bricks along its head
## and a row of little tiles near its foot
func _espiga(x0: float, x1: float) -> void:
	if x1 - x0 < 0.03:
		return
	var t0 := _g(x0, 0.4) + FOOT
	var t1 := _g(x1, 0.4) + FOOT
	var z := 0.035
	var lo := -1.2
	var uv := [Vector2(x0 / 0.48, -lo / 0.36), Vector2(x1 / 0.48, -lo / 0.36), Vector2(x1 / 0.48, -(t1 - 0.06) / 0.36), Vector2(x0 / 0.48, -(t0 - 0.06) / 0.36)]
	quad(Vector3(x0, lo, z), Vector3(x1, lo, z), Vector3(x1, t1 - 0.06, z), Vector3(x0, t0 - 0.06, z), "espiga", Vector3(0, 0, 1), uv)
	pieces += 1
	# the course along its head, a little proud, and its ends
	quad(Vector3(x0, t0 - 0.06, z + 0.012), Vector3(x1, t1 - 0.06, z + 0.012), Vector3(x1, t1, z + 0.012), Vector3(x0, t0, z + 0.012), "ladrillo", Vector3(0, 0, 1))
	quad(Vector3(x0, t0, 0.0), Vector3(x1, t1, 0.0), Vector3(x1, t1, z + 0.012), Vector3(x0, t0, z + 0.012), "ladrillo", Vector3(0, 1, 0))
	quad(Vector3(x0, t0 - 0.06, z), Vector3(x1, t1 - 0.06, z), Vector3(x1, t1 - 0.06, z + 0.012), Vector3(x0, t0 - 0.06, z + 0.012), "ladrillo", Vector3(0, -1, 0))
	for x: float in [x0, x1]:
		var t := t0 if x == x0 else t1
		var sx := -1.0 if x == x0 else 1.0
		quad(Vector3(x, lo, 0.0), Vector3(x, lo, z + 0.012), Vector3(x, t, z + 0.012), Vector3(x, t, 0.0), "ladrillo", Vector3(sx, 0, 0))
	var n := int((x1 - x0) / 0.62)
	for i in range(n):
		var tx := x0 + (i + 0.5) * (x1 - x0) / n
		var gy := _g(tx, 0.4)
		box(tx - 0.055, gy + 0.12, z, 0.11, 0.11, 0.008, 0xf2eee4)
		var c := Transform3D(Basis(Vector3(0, 0, 1), PI / 4.0).scaled_local(Vector3(0.06, 0.06, 0.004)), Vector3(tx, gy + 0.175, z + 0.01))
		tbox(c, [0x3a7a6a, 0x2a5a9a][i % 2])

## the old wooden gate: a row of little panes under its head, two leaves of boards laid in diamonds between frames,
## rows of nail heads, a wicket in the right one
func _porton(r: Rect2) -> void:
	var z := -DEEP + 0.05
	var x0 := r.position.x
	var x1 := r.end.x
	var y0 := r.position.y + 0.01
	var y1 := r.end.y
	var pane0 := y1 - 0.26
	box(x0, pane0, z - 0.06, x1 - x0, y1 - pane0, 0.06, WOOD_D)
	var np := 5
	for i in range(np):
		var px := lerpf(x0 + 0.06, x1 - 0.06, float(i) / np)
		box(px + 0.03, pane0 + 0.04, z - 0.005, (x1 - x0 - 0.12) / np - 0.06, 0.17, 0.01, 0xe8ecec)
	var mid := (x0 + x1) / 2.0
	for k in range(2):
		var a: float = x0 if k == 0 else mid
		var b: float = mid if k == 0 else x1
		box(a + 0.005, y0, z - 0.05, b - a - 0.01, pane0 - y0, 0.05, WOOD)
		var rail := (y0 + pane0) / 2.0
		for q in [[a, y0, 0.09, pane0 - y0], [b - 0.09, y0, 0.09, pane0 - y0], [a, y0, b - a, 0.1], [a, rail - 0.05, b - a, 0.1], [a, pane0 - 0.08, b - a, 0.08]]:
			box(q[0], q[1], z, q[2], q[3], 0.025, WOOD_D)
		for pv in [[y0 + 0.1, rail - 0.05], [rail + 0.05, pane0 - 0.08]]:      # the diamonds in its two panels
			var pa0 := a + 0.09
			var pa1 := b - 0.09
			var py0: float = pv[0]
			var py1: float = pv[1]
			var cx := (pa0 + pa1) / 2.0
			var cy := (py0 + py1) / 2.0
			var corners := [Vector3(cx, py0 + 0.04, z + 0.012), Vector3(pa1 - 0.04, cy, z + 0.012), Vector3(cx, py1 - 0.04, z + 0.012), Vector3(pa0 + 0.04, cy, z + 0.012)]
			for i in range(4):
				bar(corners[i], corners[(i + 1) % 4], 0.012, 0.07, WOOD_D)
			bar(Vector3(pa0 + 0.03, py0 + 0.03, z + 0.008), Vector3(pa1 - 0.03, py1 - 0.03, z + 0.008), 0.006, 0.04, WOOD_D)
			bar(Vector3(pa1 - 0.03, py0 + 0.03, z + 0.008), Vector3(pa0 + 0.03, py1 - 0.03, z + 0.008), 0.006, 0.04, WOOD_D)
		studs(a + 0.12, b - 0.12, rail - 0.01, rail + 0.01, z + 0.025, 6, 1, 0x2a2624)
		studs(a + 0.12, b - 0.12, y0 + 0.04, y0 + 0.06, z + 0.025, 6, 1, 0x2a2624)
	box(mid + 0.12, y0 + 0.02, z + 0.026, 0.012, 1.75, 0.006, WOOD_D)            # the wicket's edges
	box(mid + 0.8, y0 + 0.02, z + 0.026, 0.012, 1.75, 0.006, WOOD_D)
	box(mid + 0.12, y0 + 1.77, z + 0.026, 0.692, 0.012, 0.006, WOOD_D)
	drum(Vector3(mid + 0.7, y0 + 1.0, z + 0.03), 0.02, 0.02, 0.04, 0x2a2624, 8)
	openings += 1

## the door on the Calle de Colón: wood in upright boards under three battens, a glazed light over it
func _puerta_colon(r: Rect2) -> void:
	var z := -DEEP + 0.05
	var x0 := r.position.x
	var x1 := r.end.x
	var y0 := r.position.y
	var y1 := r.end.y
	var tr := y1 - 0.3
	box(x0, tr - 0.06, z - 0.06, x1 - x0, 0.06, 0.06, WOOD_D)
	box(x0 + 0.04, tr, z - 0.04, x1 - x0 - 0.08, y1 - tr - 0.02, 0.01, 0xd8dcd8)
	for i in range(1, 4):
		box(lerpf(x0, x1, i / 4.0) - 0.01, tr, z - 0.035, 0.02, y1 - tr, 0.03, WOOD_D)
	box(x0 + 0.01, y0, z - 0.05, x1 - x0 - 0.02, tr - 0.06 - y0, 0.05, WOOD)
	for i in range(1, 6):
		box(lerpf(x0, x1, i / 6.0) - 0.004, y0 + 0.02, z, 0.008, tr - 0.1 - y0, 0.004, WOOD_D)
	for y: float in [y0 + 0.25, (y0 + tr) / 2.0, tr - 0.3]:
		box(x0 + 0.06, y, z, x1 - x0 - 0.12, 0.1, 0.02, WOOD_D)
	drum(Vector3(x1 - 0.15, y0 + 1.05, z + 0.02), 0.025, 0.025, 0.04, 0xc9a24a, 8)
	openings += 1

## the round window: the wall filled round it, a blue drum for its reveal, a white ring and dark glass with a bar
func _ojo(c: Vector2, r: float) -> void:
	var n := 24
	for q in range(4):                            # the wall's corners round the circle
		var cx := c.x + (r if q == 0 or q == 3 else -r)
		var cy := c.y + (r if q < 2 else -r)
		var a0 := q * PI / 2.0
		for i in range(n / 4):
			var t0 := a0 + (PI / 2.0) * i / (n / 4)
			var t1 := a0 + (PI / 2.0) * (i + 1) / (n / 4)
			tri(Vector3(cx, cy, 0.001), Vector3(c.x + cos(t0) * r, c.y + sin(t0) * r, 0.001), Vector3(c.x + cos(t1) * r, c.y + sin(t1) * r, 0.001), "blanco", Vector3(0, 0, 1))
	for i in range(n):                            # the blue drum, its inside
		var t0 := TAU * i / n
		var t1 := TAU * (i + 1) / n
		var p0 := Vector2(cos(t0), sin(t0)) * r
		var p1 := Vector2(cos(t1), sin(t1)) * r
		var nn := -Vector3(cos((t0 + t1) / 2.0), sin((t0 + t1) / 2.0), 0)
		quad(Vector3(c.x + p0.x, c.y + p0.y, 0.001), Vector3(c.x + p0.x, c.y + p0.y, -DEEP), Vector3(c.x + p1.x, c.y + p1.y, -DEEP), Vector3(c.x + p1.x, c.y + p1.y, 0.001), BLUE, nn)
	var gz := -DEEP + 0.06
	slab(oval(c.x, c.y, r - 0.01, r - 0.01, n), gz - 0.02, 0.01, GLASS)
	for i in range(n):
		var t0 := TAU * i / n
		var t1 := TAU * (i + 1) / n
		bar(Vector3(c.x + cos(t0) * (r - 0.04), c.y + sin(t0) * (r - 0.04), gz), Vector3(c.x + cos(t1) * (r - 0.04), c.y + sin(t1) * (r - 0.04), gz), 0.03, 0.06, ALU)
	box(c.x - r + 0.04, c.y - 0.02, gz - 0.02, 2.0 * r - 0.08, 0.04, 0.04, ALU)
	openings += 1

## the street lamp on its iron arm, a lantern hung from it (the street's lamps are lanterns)
func _farola(x: float, y: float) -> void:
	box(x - 0.08, y - 0.3, 0.0, 0.16, 0.36, 0.03, NEGRO)
	bar(Vector3(x, y, 0.03), Vector3(x, y, 0.85), 0.04, 0.04, NEGRO)
	bar(Vector3(x, y - 0.25, 0.03), Vector3(x, y - 0.02, 0.5), 0.025, 0.025, NEGRO)
	box(x - 0.012, y - 0.12, 0.8, 0.024, 0.12, 0.024, NEGRO)
	var ly := y - 0.62
	box(x - 0.15, ly + 0.42, 0.67, 0.3, 0.06, 0.3, NEGRO)
	drum(Vector3(x, ly + 0.48, 0.82), 0.16, 0.03, 0.12, NEGRO, 4)
	box(x - 0.12, ly + 0.06, 0.7, 0.24, 0.36, 0.24, "farol")
	for sx: float in [-0.12, 0.1]:
		for sz: float in [0.7, 0.92]:
			box(x + sx, ly + 0.04, sz - 0.01, 0.02, 0.4, 0.02, NEGRO)
	box(x - 0.13, ly, 0.69, 0.26, 0.06, 0.26, NEGRO)

# ---------------- the roofs ----------------
## a range of tiles along the frame being built, from xa to xb, its eaves at y0: hipped at either end or butting
func _range(xa: float, xb: float, y0: float, hip_a: bool, hip_b: bool) -> float:
	var ze := EAVE
	var zr := ze - RH
	var zi := ze - 2.0 * RH
	var yr := y0 + PITCH * RH
	var ra := xa + (RH if hip_a else 0.0)
	var rb := xb - (RH if hip_b else 0.0)
	roof([Vector3(xa, y0, ze), Vector3(xb, y0, ze), Vector3(rb, yr, zr), Vector3(ra, yr, zr)])
	roof([Vector3(ra, yr, zr), Vector3(rb, yr, zr), Vector3(xb, y0, zi), Vector3(xa, y0, zi)])
	ridge(Vector3(ra, yr, zr), Vector3(rb, yr, zr))
	if hip_a:
		roof([Vector3(xa, y0, ze), Vector3(ra, yr, zr), Vector3(xa, y0, zi)])
		ridge(Vector3(xa, y0, ze), Vector3(ra, yr, zr))
		ridge(Vector3(xa, y0, zi), Vector3(ra, yr, zr))
	if hip_b:
		roof([Vector3(xb, y0, ze), Vector3(xb, y0, zi), Vector3(rb, yr, zr)])
		ridge(Vector3(xb, y0, ze), Vector3(rb, yr, zr))
		ridge(Vector3(xb, y0, zi), Vector3(rb, yr, zr))
	var x := xa + 0.03                            # the tiles' noses along the front, the white boards under the eaves
	while x < xb - 0.1:
		box(x, y0 - 0.06, ze - 0.06, 0.16, 0.09, 0.09, NOSE)
		x += 0.2
	box(xa, y0 - 0.04, 0.0, xb - xa, 0.03, ze, 0xe8e6e0)
	if hip_a:
		var z := ze - 0.1
		while z > zi + 0.1:
			box(xa - 0.03, y0 - 0.06, z - 0.16, 0.09, 0.09, 0.16, NOSE)
			z -= 0.2
	return yr

func _tejados(lid: Array) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(lid)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, top_r - 0.02, a.y), Vector3(b.x, top_r - 0.02, b.y), Vector3(c.x, top_r - 0.02, c.y), FLAT, Vector3.UP)
	# the Calle Real: a range of tiles that goes on into real_16's
	ridge_y = _range(0.0, _ln, top_r + 0.03, false, false)
	# the Calle de Colón: a range from the brick tower to the east bay, the east bay's own a step higher, hipped at
	# its end
	_colon()
	_range(STEP_X, _ln_c, top_r + 0.03, false, false)
	var back := -(2.0 * RH - 2.0 * EAVE)          # the east bay's back wall, under its back eaves
	_range(-EAVE, STEP_X, top_e + 0.03, true, false)
	# its walls over the flat roof: its back, its exposed east end, its west end over the lower range
	var lean := -0.0617                           # (the east end leans off square to the front: the map's outline)
	var y0 := top_r + 0.03
	var y1 := top_e + 0.03
	quad(Vector3(STEP_X, y0, back), Vector3(lean * -back, y0, back), Vector3(lean * -back, y1, back), Vector3(STEP_X, y1, back), "blanco", Vector3(0, 0, -1))
	quad(Vector3(lean * -back, y0, back), Vector3(0.0, y0, 0.0), Vector3(0.0, y1, 0.0), Vector3(lean * -back, y1, back), "blanco", Vector3(-1, 0, 0))
	var prof := func(z: float, base: float) -> float:
		return base + PITCH * (RH - absf(z - (EAVE - RH)))
	var zs := [EAVE, EAVE - RH, EAVE - 2.0 * RH]
	for i in range(2):
		var za: float = zs[i]
		var zb: float = zs[i + 1]
		quad(Vector3(STEP_X, prof.call(za, y0), za), Vector3(STEP_X, prof.call(zb, y0), zb), Vector3(STEP_X, prof.call(zb, y1), zb),
			Vector3(STEP_X, prof.call(za, y1), za), "blanco", Vector3(1, 0, 0))
	# the blue chimney on the east bay, its cap of tiles, a pipe slanting out of it
	var cx0: float = CHIMNEY[0]
	var cx1: float = CHIMNEY[1]
	var cz0: float = CHIMNEY[2]
	var cz1: float = CHIMNEY[3]
	var cb: float = float(prof.call(cz0, y1)) - 0.1
	var ct := top_e + 1.55
	box(cx0, cb, cz1, cx1 - cx0, ct - cb, cz0 - cz1, BLUE)
	box(cx0 - 0.06, ct, cz1 - 0.06, cx1 - cx0 + 0.12, 0.05, cz0 - cz1 + 0.12, 0xe8e6e0)
	roof([Vector3(cx0 - 0.08, ct + 0.05, cz0 + 0.08), Vector3(cx1 + 0.08, ct + 0.05, cz0 + 0.08), Vector3(cx1 + 0.08, ct + 0.2, (cz0 + cz1) / 2.0), Vector3(cx0 - 0.08, ct + 0.2, (cz0 + cz1) / 2.0)])
	roof([Vector3(cx0 - 0.08, ct + 0.2, (cz0 + cz1) / 2.0), Vector3(cx1 + 0.08, ct + 0.2, (cz0 + cz1) / 2.0), Vector3(cx1 + 0.08, ct + 0.05, cz1 - 0.08), Vector3(cx0 - 0.08, ct + 0.05, cz1 - 0.08)])
	for sx: float in [cx0 - 0.04, cx1 - 0.04]:
		box(sx, ct + 0.05, (cz0 + cz1) / 2.0 - 0.04, 0.08, 0.12, 0.08, 0xe8e6e0)
	bar(Vector3((cx0 + cx1) / 2.0, ct - 0.2, cz0 - 0.1), Vector3((cx0 + cx1) / 2.0 - 0.45, ct + 0.35, cz0 + 0.15), 0.05, 0.05, BLUE)
	home()

# ---------------- its hours ----------------
## open or shut, by the hours above; always open in Modo Golismeo
func open_at(day: int, hour: float) -> bool:
	if golismeo():
		return true
	for span in HOURS.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

## open: the room behind the glass lit; shut: dark
func set_open(on: bool) -> void:
	shop_open = on
	if _open != null:
		_open.visible = on
	if _shut != null:
		_shut.visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var o: bool = open_at(int(game.weekday), float(game.clock))
		if o != shop_open:
			set_open(o)
