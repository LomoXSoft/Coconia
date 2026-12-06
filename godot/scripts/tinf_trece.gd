extends "res://scripts/obra.gd"
## House 13 of the Calle del Teniente Infante and its two neighbours under one roof, north side, next to the beer hall
## La Antigua Joya (house tinf_13 of the map; the user, 3 December 2026: «Podríamos continuar con la continuación después
## de la antigua perla. Subiendo la calle teniente infante. Con las casas y negocios de los dos lados de la calle hasta el
## salvador»). Three fronts of two storeys in one line, 17.4 m:
##   - house 13: cream render, its door with a curtain in a grey band, a balcony over it in a grey band too, a mailbox;
##   - the bar: its ground floor rendered white under a brown scalloped trim, flowers along it; the churros shop's white
##     shutter with its board «Churrería» at the west end, a vent and air conditioners, the bar's white door carved in
##     diamonds with its name «El Recado» over it (the user's name for it, 3 Dec 2026; in the real one's kind of letters: a
##     bold serif, pale pink edged in plum), the café's shutter and board
##     «Cafetería» at the east end; three balconies over it on the cream upper floor, an air conditioner between;
##   - a brick ground floor (a dark wooden door, a grilled window with a «SE ALQUILA» paper behind it) under the cream
##     upper floor with a balcony and a window.
## A grey cornice along the top, a tiled slope from it, a flat roof behind.
##
## Sources: Street View, November 2024 («14 C. Teniente Infante», two places): what each thing is and where, the sizes
## against the doors and the storeys. Mine: the rooms behind the shutters, the bar's hours, its name. Left out: the house
## number, the posters, the street's sign pole.
## The bar's terrace (the user, 3 Dec 2026: «Ponlas»): tables and chairs (props.gd lays them out), two white parasols
## furled, a black railing along its outer edge, open before the door. This side has no pavement, so it stands on the
## carriageway as the real one does: as deep as the street's spare width lets it, never under 1.3 m nor over 2.4 m.
##
## Frame: the town's own (x east, z south), lifted to the level of the front's ground: points of the map are points here.

const HOUSE := "tinf_13"
const BAR_NAME := "El Recado"             # the bar (the user, 3 Dec 2026: «En vez de El Pecado llamemosla El Recado, mantén un logo parecido en tipo y color»)
const PA := Vector2(-69.77, 96.06)        # the front's west end (the beer hall's east end)...
const PB := Vector2(-52.53, 93.43)        # ...and its east end
const GF := 3.1                           # the ground floor's top (the brown trim)
const UP := 3.25                          # the upper floor's foot (the balconies' slabs)
const CORN := 6.05                        # the grey cornice's foot...
const EAVE := 6.3                         # ...its top, where the tiles start
const RISE := 1.05                        # how high the tiled slope climbs...
const SLOPE := 3.4                        # ...in how far back
# the three fronts, from the west end
const P13 := [0.0, 4.3]
const BAR := [4.3, 12.9]
const BRICK := [12.9, 17.44]
# house 13
const DOOR13 := [1.6, 2.7]
const WIN13 := [1.45, 2.65]
# the bar, below
const CHURROS := [4.6, 6.0]               # the churros shop's shutter
const VENT := [6.35, 6.75]
const DOOR_BAR := [7.85, 9.25]
const CAFE := [10.9, 12.4]                # the café's shutter
const SHUT_H := 2.45
# the bar, above
const BAR_WINS := [[4.85, 6.05], [7.95, 8.85], [10.6, 11.5]]
# the brick house
const DOOR_B := [13.3, 14.4]
const GRILLE_B := [14.85, 16.25]
const UP_B_BAL := [13.05, 14.15]
const UP_B_WIN := [15.05, 16.05]
# colours
const GREY_BAND := 0xa6abb0               # the grey bands round house 13's door and window, the cornice
const BROWN := 0x6a4630                   # the bar's scalloped trim
const SHUTTER := 0xeeeeea
const SHUTTER_D := 0xc9c9c4
const CURTAIN := 0xc9bfa9
const CURTAIN_D := 0xb3a88f
const HIERRO := 0x1c1c1e
const SLAB := 0x8e8e8a
const GLASS := 0x232e38
const WOOD_D := 0x3a2a20
const LETTERS := 0x4a3020                 # the boards' letters
const PINK := 0xf0d4e2                    # the bar's name: pale pink...
const PLUM := 0x84466c                    # ...edged in plum
const FLOWERS := [0xc0508a, 0x9a3a7a, 0xe07ab0, 0x5a8a4a]
# the bar's hours (every day; the churros in the morning): Monday is 0
const HOURS := [Vector2(7.0, 13.5), Vector2(17.5, 23.0)]

var openings := 0
var balconies := 0
var shutters := 0
var fits := false
var faces := {}
var feet: Array = []
var bar_open := true
var _shut: Node3D                         # the shutters down
var _open: Node3D                         # the glass and the lit rooms behind them
var _lid: Array = []
var _ia := -1
var _ib := -1
var terrace_deep := 0.0                    # how far out the terrace comes (the self-test)...
var terrace_room := 0.0                    # ...and the room the street gives it, before the clamp
var terrace_mid := Vector2.ZERO
var tables := 0
var parasols := 0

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
		im.emission_energy_multiplier = 0.55
		_mats[key] = im
		return im
	match name_of:
		"crema":            # the cream render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.96, 0.86, 0.66)), 0.12)
		"blanco":           # the bar's white ground floor
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.99, 0.97)), 0.16)
		"medianera":
			m = Tex.mat("painted_plaster_wall", Color(0.86, 0.8, 0.7))
		"ladrillo":         # the brick ground floor
			var picked: String = Tex.pick("brick_orange")
			if picked != "":
				var tinted: bool = bool(Tex.info(picked.get_slice("@", 0))["tint"])
				m = Tex.mat(picked, Color(0.82, 0.6, 0.48) if tinted else Color(0.9, 0.8, 0.74))
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				bm.albedo_color = Color(0.82, 0.6, 0.48)
				m = bm
		"cristal":          # glass you see through
			var cm := StandardMaterial3D.new()
			cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cm.albedo_color = Color(0.55, 0.68, 0.74, 0.22)
			cm.roughness = 0.15
			cm.metallic_specular = 0.6
			cm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = cm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		_lid.append(Vector2(float(raw[i]), float(raw[i + 1])))
	for i in range(_lid.size()):
		if (_lid[i] as Vector2).distance_to(PA) < 0.3:
			_ia = i
		if (_lid[i] as Vector2).distance_to(PB) < 0.3:
			_ib = i
	fits = _ia >= 0 and _ib >= 0 and _ia == (_ib + 1) % _lid.size()
	if not fits:
		push_warning("tinf_trece.gd: the map's ring of %s is not the expected one" % HOUSE)
		return
	var lows := 99.0
	var highs := -99.0
	for t in range(9):
		var hh := MapData.height(PA.lerp(PB, t / 8.0))
		lows = minf(lows, hh)
		highs = maxf(highs, hh)
	level = (lows + highs) / 2.0 + 0.02
	transform = Transform3D(Basis(), Vector3(0.0, level, 0.0))
	W.add_child(self)
	ring_walls(_lid, -1.5, EAVE + RISE + 0.05, "medianera", [_ib])
	var L := face(PA, PB)
	var d := (PB - PA).normalized()
	faces["frente"] = [(PA + PB) / 2.0, Vector2(-d.y, d.x)]
	_casa13()
	_bar_bajo()
	_ladrillo_bajo()
	_alto(L)
	home()
	_tejado(L)
	_terraza()
	_commit()
	_open = _node("Bar abierto")
	face(PA, PB)
	for r in [CHURROS, CAFE]:
		var g := _gx((r[0] + r[1]) / 2.0)
		box(r[0] + 0.05, g + 0.05, -0.3, r[1] - r[0] - 0.1, SHUT_H - 0.12, 0.004, "in:e9d9b8")
		box(r[0] + 0.04, g + 0.02, -0.13, r[1] - r[0] - 0.08, SHUT_H - 0.18, 0.006, "cristal")
	home()
	_commit_to(_open)
	_shut = _node("Bar cerrado")
	face(PA, PB)
	for r in [CHURROS, CAFE]:
		_persiana(r)
	home()
	_commit_to(_shut)
	set_open(true)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(_lid)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, EAVE + RISE)

## the ground at a point of the map, over the level
func _g(p: Vector2) -> float:
	return MapData.height(p) - level

## the ground before the front, x along it (0.4 m out)
func _gx(x: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, 0.4)
	return _g(Vector2(p.x, p.z))

# ---------------- the ground floor ----------------
## house 13: its door with a curtain in a grey band, a mailbox
func _casa13() -> void:
	var g := _gx((DOOR13[0] + DOOR13[1]) / 2.0)
	var dr := Rect2(DOOR13[0], g - 0.02, DOOR13[1] - DOOR13[0], 2.32)
	masonry(P13[0], P13[1], -1.5, GF, [dr], [], "crema", "crema")
	_banda(dr, 0.16, true)
	box(dr.position.x, dr.position.y, -0.3, dr.size.x, dr.size.y, 0.02, 0x2a2622)
	var n := 9
	for i in range(n):                                   # the curtain's folds
		var w := (dr.size.x - 0.06) / n
		box(dr.position.x + 0.03 + i * w, g + 0.04, -0.24 + (0.02 if i % 2 == 0 else 0.0), w, dr.size.y - 0.1, 0.012, CURTAIN if i % 2 == 0 else CURTAIN_D)
	box(dr.position.x - 0.02, g - 0.3, -0.34, dr.size.x + 0.04, 0.32, 0.36, SLAB)        # the step
	feet.append(0.02)                                    # (the step's top over the street)
	box(3.25, g + 1.25, 0.0, 0.26, 0.32, 0.09, 0x1e1e20)                                  # the mailbox
	box(3.27, g + 1.47, 0.09, 0.22, 0.02, 0.006, 0x3a3a3c)
	openings += 1

## a grey band round a hole of house 13, `w` wide, standing out a little; `door`: no band under it
func _banda(r: Rect2, w: float, door: bool) -> void:
	box(r.position.x - w, r.position.y, 0.0, w, r.size.y + w, 0.015, GREY_BAND)
	box(r.end.x, r.position.y, 0.0, w, r.size.y + w, 0.015, GREY_BAND)
	box(r.position.x, r.end.y, 0.0, r.size.x, w, 0.015, GREY_BAND)
	if not door:
		box(r.position.x - w, r.position.y - w, 0.0, r.size.x + 2.0 * w, w, 0.015, GREY_BAND)

## the bar: white render under the brown scalloped trim, the two shutters with their boards and flowers, the carved door
func _bar_bajo() -> void:
	var holes: Array = []
	for r in [CHURROS, CAFE]:
		var g := _gx((r[0] + r[1]) / 2.0)
		holes.append(Rect2(r[0], g - 0.02, r[1] - r[0], SHUT_H + 0.02))
	var gd := _gx((DOOR_BAR[0] + DOOR_BAR[1]) / 2.0)
	var dr := Rect2(DOOR_BAR[0], gd - 0.02, DOOR_BAR[1] - DOOR_BAR[0], 2.47)
	holes.append(dr)
	var vg := _gx(6.55)
	masonry(BAR[0], BAR[1], -1.5, GF, holes, [], "blanco", "blanco")
	# the shutters' boxes and guides (the shutters themselves come and go)
	for r in [CHURROS, CAFE]:
		var g := _gx((r[0] + r[1]) / 2.0)
		box(r[0], g + SHUT_H - 0.16, -0.12, r[1] - r[0], 0.16, 0.1, SHUTTER_D)
		for x: float in [r[0], r[1] - 0.04]:
			box(x, g + 0.025, -0.1, 0.04, SHUT_H - 0.185, 0.06, 0xb9bbbd)
		box(r[0], g - 0.3, -0.34, r[1] - r[0], 0.32, 0.36, SLAB)
		openings += 1
	# their boards and the flowers over them
	_tablero(CHURROS, "Churrería")
	_tablero(CAFE, "Cafetería")
	# the vent
	box(VENT[0], vg + 2.55, 0.0, VENT[1] - VENT[0], 0.3, 0.03, 0xf2f2ee)
	for k in range(6):
		box(VENT[0] + 0.03, vg + 2.59 + k * 0.042, 0.03, VENT[1] - VENT[0] - 0.06, 0.02, 0.012, 0xc8c8c4)
	# the carved door
	box(dr.position.x, dr.position.y, -0.3, dr.size.x, dr.size.y, 0.02, 0x2a2622)
	var mid := (dr.position.x + dr.end.x) / 2.0
	for leaf in [[dr.position.x + 0.02, mid - 0.005], [mid + 0.005, dr.end.x - 0.02]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, gd, -0.16, x1 - x0, 2.43, 0.05, 0xf4f2ec)
		var cx := (x0 + x1) / 2.0
		var hw := (x1 - x0) / 2.0 - 0.07
		for cy: float in [gd + 0.55, gd + 1.25, gd + 1.95]:          # the diamonds in relief
			_rombo(cx, cy, hw, 0.3, -0.11)
		box(x0 + 0.04, gd + 2.3, -0.11, x1 - x0 - 0.08, 0.03, 0.02, 0xe2ded4)
	box(mid + 0.06, gd + 1.05, -0.1, 0.03, 0.18, 0.03, 0xb8b8b8)                       # its handle
	box(dr.position.x - 0.02, gd - 0.3, -0.34, dr.size.x + 0.04, 0.32, 0.36, SLAB)
	feet.append(0.02)
	openings += 1
	# its name over it
	var nl := _text(BAR_NAME, Vector3(mid, gd + 2.72, 0.02), 64, PINK, 0.0045)
	var serif := SystemFont.new()                  # (a bold serif, as the real sign's letters; the system's own serif on every platform)
	serif.font_names = PackedStringArray(["serif"])
	serif.font_weight = 800
	nl.font = serif
	nl.double_sided = false
	nl.outline_size = 12
	nl.outline_modulate = Parts.col(PLUM)
	# the brown scalloped trim along the top
	box(BAR[0], GF - 0.1, 0.0, BAR[1] - BAR[0], 0.12, 0.05, BROWN)
	var n := int((BAR[1] - BAR[0]) / 0.22)
	pieces += 1
	for i in range(n):
		var x0: float = BAR[0] + (BAR[1] - BAR[0]) * i / n
		var x1: float = BAR[0] + (BAR[1] - BAR[0]) * (i + 1) / n
		var c := Vector3((x0 + x1) / 2.0, GF - 0.1, 0.052)
		var r := (x1 - x0) / 2.0
		for k in range(6):
			var a0 := PI + PI * k / 6.0
			var a1 := PI + PI * (k + 1) / 6.0
			tri(c, c + Vector3(cos(a0), sin(a0) * 0.45, 0) * r, c + Vector3(cos(a1), sin(a1) * 0.45, 0) * r, BROWN, Vector3(0, 0, 1))
	# the air conditioners hung over it
	_aire(Vector3(6.85, GF - 0.25, 0.06))
	_aire(Vector3(9.55, GF - 0.3, 0.06))

## a diamond standing out on a door leaf, its middle at cx, cy
func _rombo(cx: float, cy: float, hw: float, hh: float, z: float) -> void:
	pieces += 1
	var t := Vector3(cx, cy + hh, z)
	var r := Vector3(cx + hw, cy, z)
	var b := Vector3(cx, cy - hh, z)
	var l := Vector3(cx - hw, cy, z)
	var c := Vector3(cx, cy, z + 0.025)
	for e in [[t, r], [r, b], [b, l], [l, t]]:
		var p0: Vector3 = e[0]
		var p1: Vector3 = e[1]
		tri(p0, p1, c, 0xe8e4da, (p1 - p0).cross(c - p0).normalized())

## a board over a shutter: a white panel, its word in dark brown, a garland of flowers along its top
func _tablero(r: Array, word: String) -> void:
	var g := _gx((r[0] + r[1]) / 2.0)
	var x0: float = r[0] - 0.08
	var x1: float = r[1] + 0.08
	box(x0, g + SHUT_H + 0.06, 0.0, x1 - x0, 0.36, 0.03, 0xf6f4ef)
	var l := _text(word, Vector3((x0 + x1) / 2.0, g + SHUT_H + 0.24, 0.034), 56, LETTERS, 0.0042)
	l.double_sided = false
	var y := g + SHUT_H + 0.48
	var k := 0
	var x := x0 - 0.15
	while x < x1 + 0.15:
		var c: int = FLOWERS[k % FLOWERS.size()]
		ball(Vector3(x, y + 0.05 * sin(x * 7.0), 0.06), 0.045 if c != FLOWERS[3] else 0.035, c, 0.8, 6, 4)
		k += 1
		x += 0.09

## a white shutter down in a hole x0..x1 of the bar
func _persiana(r: Array) -> void:
	var g := _gx((r[0] + r[1]) / 2.0)
	box(r[0] + 0.03, g, -0.07, r[1] - r[0] - 0.06, SHUT_H - 0.16, 0.02, SHUTTER)
	var y := g + 0.08
	while y < g + SHUT_H - 0.2:
		box(r[0] + 0.03, y, -0.05, r[1] - r[0] - 0.06, 0.01, 0.004, SHUTTER_D)
		y += 0.08
	shutters += 1

## the brick ground floor: a dark wooden door, a grilled window with a paper behind it
func _ladrillo_bajo() -> void:
	var gd := _gx((DOOR_B[0] + DOOR_B[1]) / 2.0)
	var gw := _gx((GRILLE_B[0] + GRILLE_B[1]) / 2.0)
	var dr := Rect2(DOOR_B[0], gd - 0.02, DOOR_B[1] - DOOR_B[0], 2.42)
	var wr := Rect2(GRILLE_B[0], gw + 0.45, GRILLE_B[1] - GRILLE_B[0], 1.95)
	masonry(BRICK[0], BRICK[1], -1.5, GF, [dr, wr], [], "ladrillo", "ladrillo")
	# a band of bricks on end over each hole
	for r: Rect2 in [dr, wr]:
		box(r.position.x - 0.1, r.end.y, 0.0, r.size.x + 0.2, 0.12, 0.02, "ladrillo")
	# the door: dark wood in two leaves, a little glass over them
	box(dr.position.x, dr.position.y, -0.28, dr.size.x, dr.size.y, 0.02, 0x1e1a16)
	for leaf in [[dr.position.x + 0.03, dr.position.x + dr.size.x * 0.5], [dr.position.x + dr.size.x * 0.5, dr.end.x - 0.03]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, gd, -0.16, x1 - x0 - 0.005, 1.95, 0.05, WOOD_D)
		var m := 5
		for k in range(1, m):
			box(x0 + (x1 - x0) * k / m - 0.006, gd + 0.05, -0.11, 0.012, 1.85, 0.008, 0x2a1e16)
	box(dr.position.x + 0.03, gd + 1.95, -0.17, dr.size.x - 0.06, 0.06, 0.06, WOOD_D)
	box(dr.position.x + 0.05, gd + 2.01, -0.16, dr.size.x - 0.1, dr.end.y - gd - 2.04, 0.004, GLASS)
	box(dr.position.x - 0.02, gd - 0.3, -0.34, dr.size.x + 0.04, 0.32, 0.36, SLAB)
	feet.append(0.02)
	openings += 1
	# the window: dark behind, the paper, its grille
	box(wr.position.x, wr.position.y, -0.24, wr.size.x, wr.size.y, 0.02, 0x232628)
	box(wr.position.x + 0.03, wr.position.y + 0.03, -0.2, wr.size.x - 0.06, wr.size.y - 0.06, 0.004, GLASS)
	var px := wr.position.x + 0.2
	var py := wr.position.y + 0.75
	box(px, py, -0.215, 0.3, 0.21, 0.004, 0xf4f2ec)
	box(px, py + 0.13, -0.218, 0.3, 0.06, 0.003, 0xc8302a)
	var sa := _text("SE ALQUILA", Vector3(px + 0.15, py + 0.07, -0.21), 18, 0xc8302a, 0.0016)
	sa.double_sided = false
	box(wr.position.x - 0.03, wr.position.y - 0.06, -0.02, wr.size.x + 0.06, 0.075, 0.1, SLAB)
	grille(wr, 0.12, HIERRO)
	openings += 1

## an air conditioner hung on the wall: a pale box with two round grilles (no brand), `at` its foot's west end
func _aire(at: Vector3) -> void:
	box(at.x, at.y, at.z, 0.72, 0.62, 0.3, 0xe6e6e2)
	pieces += 1
	for cy: float in [at.y + 0.17, at.y + 0.45]:
		var c := Vector3(at.x + 0.3, cy, at.z + 0.304)
		for i in range(12):
			var a0 := TAU * i / 12.0
			var a1 := TAU * (i + 1) / 12.0
			tri(c, c + Vector3(cos(a0), sin(a0), 0) * 0.12, c + Vector3(cos(a1), sin(a1), 0) * 0.12, 0x55585c, Vector3(0, 0, 1))
	box(at.x - 0.02, at.y - 0.03, 0.0, 0.76, 0.03, 0.32, 0x9a9c9e)

# ---------------- the upper floor ----------------
func _alto(L: float) -> void:
	var holes: Array = []
	var w13 := Rect2(WIN13[0], UP, WIN13[1] - WIN13[0], 2.05)
	holes.append(w13)
	var bars: Array = []
	for w in BAR_WINS:
		var r := Rect2(w[0], UP, w[1] - w[0], 2.05)
		holes.append(r)
		bars.append(r)
	var bb := Rect2(UP_B_BAL[0], UP, UP_B_BAL[1] - UP_B_BAL[0], 2.05)
	var bw := Rect2(UP_B_WIN[0], UP + 0.45, UP_B_WIN[1] - UP_B_WIN[0], 1.6)
	holes.append(bb)
	holes.append(bw)
	masonry(0.0, L, GF, CORN, holes, [], "crema", "crema")
	_banda(w13, 0.15, false)
	for r: Rect2 in holes:
		_balconera(r)
	_balcon(w13, 0.35, 1.6)
	for r: Rect2 in bars:
		_balcon(r, 0.32, r.size.x + 0.35)
	_balcon(bb, 0.32, bb.size.x + 0.35)
	_balcon(bw, 0.12, bw.size.x + 0.1)
	# the grey strips that part the houses upstairs, and an air conditioner on the bar's upper wall
	for x: float in [P13[1], BAR[1]]:
		box(x - 0.09, GF + 0.03, 0.0, 0.18, CORN - GF - 0.03, 0.02, GREY_BAND)
	_aire(Vector3(6.6, UP + 1.55, 0.0))
	# the grey cornice
	box(-0.02, CORN, 0.0, L + 0.04, EAVE - CORN, 0.1, GREY_BAND)
	box(-0.02, CORN + 0.07, 0.1, L + 0.04, 0.07, 0.05, 0xb6bbbf)

## a white door on to a balcony (or a window), its white blind down most of the way, glass under it
func _balconera(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	var z := -0.16
	box(a.x, a.y, z - 0.06, r.size.x, r.size.y, 0.02, 0x1d2328)
	var drop := 0.8
	var h := (r.size.y - 0.18) * drop
	box(a.x + 0.05, b.y - 0.18 - h, z + 0.035, r.size.x - 0.1, h, 0.012, 0xf2f0ea)
	var y := b.y - 0.18 - h + 0.05
	while y < b.y - 0.2:
		box(a.x + 0.05, y, z + 0.047, r.size.x - 0.1, 0.008, 0.004, 0xd2d0ca)
		y += 0.055
	box(a.x, b.y - 0.18, z - 0.02, r.size.x, 0.18, 0.1, 0xf4f4f0)
	for q in [[a.x, a.y, 0.06, r.size.y - 0.18], [b.x - 0.06, a.y, 0.06, r.size.y - 0.18]]:
		box(q[0], q[1], z - 0.02, q[2], q[3], 0.06, 0xf4f4f0)
	box(a.x + 0.06, a.y + 0.05, z + 0.01, r.size.x - 0.12, b.y - 0.18 - h - a.y - 0.05, 0.004, GLASS)
	openings += 1

## a little balcony under a hole: its grey slab set into the wall, a black rail with a band of scrolls at its foot
func _balcon(r: Rect2, out: float, wide: float) -> void:
	var cx := r.position.x + r.size.x / 2.0
	var x0 := cx - wide / 2.0
	var x1 := cx + wide / 2.0
	var fl := r.position.y
	box(x0, fl - 0.12, -0.03, x1 - x0, 0.135, out + 0.03, SLAB)
	var zf := out - 0.03
	var top := 1.0
	box(x0 + 0.02, fl + top - 0.03, zf - 0.02, x1 - x0 - 0.04, 0.03, 0.04, HIERRO)
	box(x0 + 0.02, fl + 0.06, zf - 0.015, x1 - x0 - 0.04, 0.025, 0.03, HIERRO)
	box(x0 + 0.02, fl + 0.3, zf - 0.012, x1 - x0 - 0.04, 0.02, 0.024, HIERRO)
	var n := int((x1 - x0 - 0.04) / 0.11)
	for i in range(n + 1):
		var x := x0 + 0.02 + (x1 - x0 - 0.04) * i / n
		box(x - 0.006, fl + 0.3, zf - 0.006, 0.012, top - 0.33, 0.012, HIERRO)
	# the scrolls along its foot: little rings between the two bars
	var m := maxi(2, int((x1 - x0) / 0.2))
	for i in range(m):
		var c := Vector3(x0 + 0.02 + (x1 - x0 - 0.04) * (i + 0.5) / m, fl + 0.18, zf)
		_rizo(c, 0.085)
	if out > 0.2:
		for sx: float in [x0 + 0.02, x1 - 0.02]:
			box(sx - 0.012, fl + top - 0.03, 0.0, 0.024, 0.03, zf, HIERRO)
			box(sx - 0.006, fl + 0.06, zf * 0.5 - 0.006, 0.012, top - 0.06, 0.012, HIERRO)
	balconies += 1

## an iron curl: a ring of thin bars
func _rizo(c: Vector3, r: float) -> void:
	var n := 8
	for k in range(n):
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		bar(c + Vector3(cos(a0), sin(a0), 0) * r, c + Vector3(cos(a1), sin(a1), 0) * r, 0.01, 0.01, HIERRO)

# ---------------- the roof ----------------
## a slope of tiles from the cornice back and up, a flat roof of grey sheets behind it
func _tejado(L: float) -> void:
	home()
	var d := (PB - PA).normalized()
	var o := Vector2(-d.y, d.x)                 # outwards (the street)
	var ov := 0.3
	var fa := PA + o * ov
	var fb := PB + o * ov
	var ba := PA - o * SLOPE
	var bb := PB - o * SLOPE
	roof([Vector3(fa.x, EAVE, fa.y), Vector3(fb.x, EAVE, fb.y), Vector3(bb.x, EAVE + RISE, bb.y), Vector3(ba.x, EAVE + RISE, ba.y)])
	# the slope's ends against the party walls
	var y1 := EAVE + RISE
	tri(Vector3(PB.x, EAVE, PB.y), Vector3(bb.x, EAVE, bb.y), Vector3(bb.x, y1, bb.y), "medianera", Vector3(d.x, 0, d.y))
	tri(Vector3(PA.x, EAVE, PA.y), Vector3(ba.x, y1, ba.y), Vector3(ba.x, EAVE, ba.y), "medianera", Vector3(-d.x, 0, -d.y))
	# behind: the ring less the slope's strip, flat
	var strip := PackedVector2Array([PA + o * 2.0 - d * 2.0, PB + o * 2.0 + d * 2.0, bb + d * 2.0, ba - d * 2.0])
	var rest := Geometry2D.clip_polygons(PackedVector2Array(_lid), strip)
	for poly: PackedVector2Array in rest:
		flat(poly, y1 - 0.02, 0x8f8d88)

# ---------------- the terrace ----------------
## a point of the front's frame, on the map
func _en(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return Vector2(p.x, p.z)

## the ground at a point of the front's frame, over the level
func _gz(x: float, z: float) -> float:
	return _g(_en(x, z))

## the bar's terrace before its front: as deep as the pavement and the street's spare width let it (as toti.gd's)
func _terraza() -> void:
	face(PA, PB)
	var deep := 2.4
	for x: float in [4.8, 6.5, 8.5, 10.5, 12.4]:
		var p := _en(x, 0.1)
		var e: float = MapData.road_edge_dist(p)
		if MapData.road_hit != null:
			e += MapData.road_hit.hw - MapData.fitted_hw(MapData.road_hit)
		deep = minf(deep, e - 0.15)
	terrace_room = deep
	deep = clampf(deep, 1.3, 2.4)
	terrace_deep = deep
	terrace_mid = _en(8.55, deep / 2.0)
	# the railing: along the outer edge, in two runs either side of the door's way, and back to the wall at both ends
	var rz := deep - 0.05
	var runs: Array = [[Vector2(4.5, 0.05), Vector2(4.5, rz), Vector2(7.7, rz)], [Vector2(9.4, rz), Vector2(12.7, rz), Vector2(12.7, 0.05)]]
	for run: Array in runs:
		for i in range(run.size() - 1):
			var a: Vector2 = run[i]
			var b: Vector2 = run[i + 1]
			var ln := a.distance_to(b)
			var n := maxi(1, int(ceil(ln / 1.4)))
			for k in range(n + 1):
				var q: Vector2 = a.lerp(b, float(k) / n)
				var g := _gz(q.x, q.y)
				box(q.x - 0.025, g, q.y - 0.025, 0.05, 0.95, 0.05, HIERRO)
				box(q.x - 0.12, g, q.y - 0.12, 0.24, 0.03, 0.24, HIERRO)
			var ga := _gz(a.x, a.y)
			var gb := _gz(b.x, b.y)
			bar(Vector3(a.x, ga + 0.92, a.y), Vector3(b.x, gb + 0.92, b.y), 0.035, 0.035, HIERRO)
			bar(Vector3(a.x, ga + 0.2, a.y), Vector3(b.x, gb + 0.2, b.y), 0.03, 0.03, HIERRO)
			var m := int(ln / 0.12)
			for k in range(m):
				var q: Vector2 = a.lerp(b, (k + 0.5) / m)
				var g := _gz(q.x, q.y)
				box(q.x - 0.007, g + 0.2, q.y - 0.007, 0.014, 0.72, 0.014, HIERRO)
			var w0 := _en(a.x, a.y)
			var w1 := _en(b.x, b.y)
			var dw := (w1 - w0).normalized()
			var wm := (w0 + w1) / 2.0
			solid(Vector3(wm.x, (ga + gb) / 2.0 + 0.5, wm.y), Vector3(ln + 0.05, 1.0, 0.08), atan2(-dw.y, dw.x))
	# two white parasols, furled, through the middle of two tables (as props.gd stands its own, so no chair is in the way)
	for x: float in [6.95, 10.25]:
		var z := minf(0.75, deep / 2.0) + 0.05
		var g := _gz(x, z)
		drum(Vector3(x, g + 0.08, z), 0.022, 0.022, 2.35, 0xd8d8d4, 8)
		drum(Vector3(x, g + 1.1, z), 0.04, 0.13, 1.25, 0xf4f2ec, 10)
		drum(Vector3(x, g + 2.35, z), 0.13, 0.02, 0.18, 0xf4f2ec, 10)
		parasols += 1
	# the tables and chairs: props.gd lays them out, as it does every terrace (they break), and brings customers
	var lay := {"props": [], "gente": []}
	var tz := minf(0.75, deep / 2.0)
	var along := (PB - PA).normalized()
	for tx: float in [5.3, 6.9, 10.2, 11.85]:
		var tp := _en(tx, tz)
		lay["props"].append(["table", tp, 0.0, tables])
		tables += 1
		for sgn: float in [-1.0, 1.0]:
			var cp := _en(tx + sgn * 0.62, tz)
			var dv: Vector2 = tp - cp
			lay["props"].append(["chair", cp, atan2(dv.x, dv.y), 0])
	lay["gente"] = [_en(8.0, 0.8), _en(9.0, 0.95)]          # in the railing's gap before the door (no room between the tables)
	W.extra_terrazas.append([terrace_mid, along, lay])
	var keep := Rect2(_en(4.4, 0.0), Vector2.ZERO).expand(_en(12.8, 0.0)).expand(_en(4.4, deep + 0.1)).expand(_en(12.8, deep + 0.1))
	W.sin_muebles.append(keep)
	MapData.keep_walk_clear(PackedVector2Array([_en(4.4, 0.0), _en(12.8, 0.0), _en(12.8, deep + 0.1), _en(4.4, deep + 0.1)]))     # (walkers, dogs and customers go round it, cars dodging stay out: Sistemas, 3 Dec)
	home()

## the bar's hours. Always open in Modo Golismeo.
func open_at(day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	for h: Vector2 in HOURS:
		if hour >= h.x and hour < h.y:
			return true
	return false

func set_open(on: bool) -> void:
	bar_open = on
	if _shut != null:
		_shut.visible = not on
	if _open != null:
		_open.visible = on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var o := open_at(int(game.weekday), float(game.clock))
		if o != bar_open:
			set_open(o)

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)
