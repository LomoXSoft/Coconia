extends "res://scripts/obra.gd"
## House 14 of the Calle del Teniente Infante, south side, across from the churros bar «El Recado» (house tinf_14 of
## the map; the user, 3 December 2026: «Podríamos continuar con la continuación después de la antigua perla. Subiendo
## la calle teniente infante. Con las casas y negocios de los dos lados de la calle hasta el salvador»). The social
## club's casino and the gateway beside it, white and every edge of them in deep blue, 15.3 m:
##   - the gateway (the east end, lower): a round arch closed by a blue gate of two leaves with a wicket in one, a
##     little grilled window over it, an eave of blue glazed tiles;
##   - the casino: below, the bar's big window with «El Casino» etched on the glass, a white board with a saying of
##     Sancho's in black brush letters, the wrought-iron door, a grilled window, all of it in a blue plinth and blue
##     frames, the club's long board over them; above, one balcony right along the front with a black rail, three
##     tall windows in blue frames, the wall behind the rail painted blue, two black murals between the windows (a
##     knight on his horse under the sun, a tall knight and his round squire, windmills: drawn here, not copied), an
##     air conditioner; a white cornice edged in blue.
## The club's board says only «SOCIEDAD RECREATIVA CULTURAL» (the user: «"Sociedad recreativa cultural" está bien»; the
## real one has a name after it). The saying is Cervantes's own (Don Quixote, part two).
##
## Sources: Street View, November 2024 («14 C. Teniente Infante»): what each thing is and where, the sizes against
## the doors and the storeys. The map's ring: the gateway is the narrow strip at its east end, 4.1 m. Mine: the room
## behind the window, the hours, the club's name, the murals' drawing. Left out: a beer brand's sign, the posters.
## The terrace (as the real one, and as the user wanted the churros bar's: «Ponlas»): on the carriageway's parking
## strip past the kerb, narrow (one row of tables, a chair each side along the street), black panel fencing round it,
## six tables with chairs laid out by props.gd; two cream parasols
## furled against the wall at the casino's ends.
##
## Frame: the town's own (x east, z south), lifted to the level of the front's ground: points of the map are points here.

const HOUSE := "tinf_14"
const CLUB := "SOCIEDAD RECREATIVA CULTURAL"                 # (the user, 3 Dec 2026: «"Sociedad recreativa cultural" está bien»: no name after it)
const BAR_NAME := "El Casino"
const SAYING := "He oído decir a mi\nseñor don Quijote\nque el escudero de\ncaballero andante ha\nde comer cuando se\nle ofreciere, hasta\nno poder más..."
const PA := Vector2(-46.68, 104.27)       # the front's east end (by the long cream house)...
const PB := Vector2(-62.0, 104.56)        # ...and its west end
const GATE := [0.0, 4.13]                 # the gateway, from the east end
const CASINO := [4.13, 15.32]
const UP := 3.3                           # the balcony's floor (the slab's top)
const CORN := 6.0                         # the cornice's foot...
const EAVE := 6.4                         # ...its top, where the tiles start
const RISE := 0.9                         # how high the casino's tiled slope climbs...
const SLOPE := 3.0                        # ...in how far back
const EAVE_G := 5.35                      # the gateway's eave
# the gateway
const ARCH := [0.95, 3.15]                # its arch's width...
const SPRING := 2.25                      # ...where the round starts
const WIN_G := Rect2(1.65, 3.95, 0.8, 0.9)
# the casino, below
const GLASS_W := [5.0, 7.7]               # the bar's window
const BOARD := [7.95, 9.5]                # the saying's board
const DOOR := [9.65, 10.8]                # the iron door
const GRILLE := [12.5, 14.0]              # the grilled window
const SIGN := [4.9, 11.7]                 # the club's board
# the casino, above
const WINS := [[6.55, 7.6], [9.45, 10.5], [12.05, 13.15]]
const MURALS := [[7.9, 9.2], [10.75, 11.9]]
# colours
const BLUE := 0x2448c0                    # the blue of every edge
const BLUE_D := 0x1c3a9e
const HIERRO := 0x18181a
const SLAB := 0x9a9a96
const GLASS := 0x232e38
const WOOD := 0xa87a4a                    # the windows' varnished frames
const LACE := 0xf2efe6
const INK := 0x141414
# the casino's hours (every day): Monday is 0
const HOURS := [Vector2(8.0, 15.5), Vector2(17.0, 24.0)]

var openings := 0
var balconies := 0
var murals := 0
var shutters := 0
var fits := false
var faces := {}
var feet: Array = []
var bar_open := true
var _shut: Node3D                         # the window's shutter down
var _open: Node3D                         # the lit room behind the window
var _lid: Array = []
var _ia := -1
var _ib := -1
var terrace_deep := 0.0                   # how far out the terrace's fence stands from the wall (the self-test)...
var terrace_kerb := 0.0                   # ...where the street's asphalt starts...
var terrace_room := 0.0                   # ...as the map gives it, before the clamp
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
	if name_of.begins_with("mural:"):       # a black mural painted on the wall
		var mm := StandardMaterial3D.new()
		mm.albedo_texture = _mural_tex(int(name_of.substr(6)))
		mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mm.alpha_scissor_threshold = 0.5
		mm.roughness = 0.9
		_mats[key] = mm
		return mm
	match name_of:
		"blanco":           # the white render
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.99, 0.97)), 0.16)
		"azul":             # the deep blue paint on the render
			m = Tex.mat("painted_plaster_wall", Color(0.2, 0.33, 0.86))
		"medianera":
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.95, 0.94, 0.91)), 0.1)      # (whitewashed, as its side over the walled plot)
		"ladrillo_v":       # the bare brick where the whitewash came off
			var pk: String = Tex.pick("brick_orange")
			if pk != "":
				m = Tex.mat(pk, Color(0.86, 0.56, 0.46))
			else:
				var tm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				tm.albedo_color = Color(0.72, 0.38, 0.28)
				m = tm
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
	fits = _ia >= 0 and _ib >= 0 and _ia == (_ib + 1) % _lid.size() and _lid.size() == 8
	if not fits:
		push_warning("tinf_catorce.gd: the map's ring of %s is not the expected one" % HOUSE)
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
	# the walls round the back: the gateway's strip (the first two edges from the east end) lower
	var all_but: Array = []
	for i in range(_lid.size()):
		if i != _ia and i != (_ia + 1) % _lid.size():
			all_but.append(i)
	ring_walls(_lid, -1.5, EAVE + RISE + 0.05, "medianera", [_ib, _ia, (_ia + 1) % _lid.size()])
	ring_walls(_lid, -1.5, EAVE_G + 1.0, "medianera", all_but)
	var L := face(PA, PB)
	var d := (PB - PA).normalized()
	faces["frente"] = [(PA + PB) / 2.0, Vector2(-d.y, d.x)]
	_costado()
	face(PA, PB)
	_portalon()
	_casino_bajo()
	_casino_alto(L)
	home()
	_tejado(L)
	_terraza()
	_commit()
	_open = _node("Casino abierto")
	face(PA, PB)
	var gw := _gx((GLASS_W[0] + GLASS_W[1]) / 2.0)
	box(GLASS_W[0] + 0.05, gw + 0.95, -1.45, GLASS_W[1] - GLASS_W[0] - 0.1, 1.7, 0.004, "in:e8d0a4")
	for x: float in [5.5, 6.6]:                              # a table or two inside, against the light
		box(x, gw + 0.3, -1.2, 0.55, 0.75, 0.5, 0x3a2a20)
	box(GLASS_W[0] + 0.04, gw + 0.97, -0.15, GLASS_W[1] - GLASS_W[0] - 0.08, 1.61, 0.006, "cristal")
	home()
	_commit_to(_open)
	_shut = _node("Casino cerrado")
	face(PA, PB)
	_persiana()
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

## a frame of blue round a hole, `w` wide on its sides and top (and `foot` under it, if any), standing `out` proud
func _marco(r: Rect2, w: float, foot: float, out: float, key = "azul") -> void:
	box(r.position.x - w, r.position.y - foot, 0.0, w, r.size.y + foot + w, out, key)
	box(r.end.x, r.position.y - foot, 0.0, w, r.size.y + foot + w, out, key)
	box(r.position.x, r.end.y, 0.0, r.size.x, w, out, key)
	if foot > 0.0:
		box(r.position.x, r.position.y - foot, 0.0, r.size.x, foot, out, key)

# ---------------- the side over the walled plot ----------------
## its west side, seen over the plot's wall (tinf_solar.gd): whitewash peeled off near the front down to the brick, a
## grey patch of old render higher up
func _costado() -> void:
	var p6: Vector2 = _lid[(_ib - 1 + _lid.size()) % _lid.size()]
	var ln6 := face(PB, p6)
	var g := _g(PB + (p6 - PB).normalized() * 0.5)
	box(0.15, g - 0.5, 0.0, 2.3, 2.6, 0.012, "ladrillo_v")
	box(2.45, g - 0.5, 0.0, 0.9, 1.4, 0.012, "ladrillo_v")
	box(4.2, g + 2.9, 0.0, 1.6, 1.1, 0.01, 0xc2beb4)
	box(ln6 - 2.6, g - 0.5, 0.0, 1.2, 1.0, 0.012, "ladrillo_v")
	home()

# ---------------- the gateway ----------------
## the arch with its blue gate, the little window over it, the blue glazed eave
func _portalon() -> void:
	var cx: float = (ARCH[0] + ARCH[1]) / 2.0
	var r: float = (ARCH[1] - ARCH[0]) / 2.0
	var g := _gx(cx)
	var top := g + SPRING + r
	var hole := Rect2(ARCH[0], g - 0.02, ARCH[1] - ARCH[0], top - g + 0.02)
	masonry(GATE[0], GATE[1], -1.5, EAVE_G, [hole, WIN_G], [], "blanco", "blanco")
	# the round: the wall comes down into the two corners over it
	var n := 12
	for k in range(n):
		var a0 := PI * k / n
		var a1 := PI * (k + 1) / n
		var p0 := Vector3(cx + cos(a0) * r, g + SPRING + sin(a0) * r, 0.0)
		var p1 := Vector3(cx + cos(a1) * r, g + SPRING + sin(a1) * r, 0.0)
		var corner := Vector3(ARCH[1] if k < n / 2 else ARCH[0], top, 0.0)
		tri(p0, p1, corner, "blanco", Vector3(0, 0, 1))
		# its soffit, back to the gate
		quad(p0, p1, p1 + Vector3(0, 0, -DEEP), p0 + Vector3(0, 0, -DEEP), "blanco", -Vector3(cos((a0 + a1) / 2.0), sin((a0 + a1) / 2.0), 0.0))
	# the blue plinth and the blue edges at both ends of the strip
	box(GATE[0], g - 0.3, 0.0, ARCH[0] - GATE[0], 0.85, 0.02, "azul")
	box(ARCH[1], g - 0.3, 0.0, GATE[1] - ARCH[1] - 0.27, 0.85, 0.02, "azul")
	box(GATE[0], g + 0.55, 0.0, 0.16, EAVE_G - g - 0.75, 0.025, "azul")
	# the gate: two leaves of blue planks in the round, a wicket in the east one
	var z := -DEEP + 0.06
	box(ARCH[0], g, z - 0.03, ARCH[1] - ARCH[0], top - g, 0.02, BLUE_D)
	for leaf in [[ARCH[0] + 0.02, cx - 0.01], [cx + 0.01, ARCH[1] - 0.02]]:
		var x0: float = leaf[0]
		var x1: float = leaf[1]
		box(x0, g + 0.01, z, x1 - x0, SPRING - 0.02, 0.05, BLUE)
		var m := 7
		for k in range(1, m):
			box(x0 + (x1 - x0) * k / m - 0.006, g + 0.05, z + 0.05, 0.012, SPRING - 0.1, 0.006, BLUE_D)
	# the leaves' round heads: blue fans up into the arch
	for k in range(n):
		var a0 := PI * k / n
		var a1 := PI * (k + 1) / n
		var c := Vector3(cx, g + SPRING - 0.01, z + 0.05)
		tri(c, c + Vector3(cos(a0) * (r - 0.02), sin(a0) * (r - 0.02), 0.0), c + Vector3(cos(a1) * (r - 0.02), sin(a1) * (r - 0.02), 0.0), BLUE, Vector3(0, 0, 1))
	box(cx - 0.02, g + 0.01, z + 0.05, 0.04, SPRING + r - 0.05, 0.02, BLUE_D)              # where the leaves meet
	var wk := Rect2(ARCH[0] + 0.18, g + 0.08, 0.72, 1.75)                                    # the wicket's outline
	for e in [[wk.position.x, wk.position.y, 0.025, wk.size.y], [wk.end.x - 0.025, wk.position.y, 0.025, wk.size.y], [wk.position.x, wk.end.y - 0.025, wk.size.x, 0.025]]:
		box(e[0], e[1], z + 0.056, e[2], e[3], 0.006, 0x16285e)
	box(wk.end.x - 0.12, g + 1.0, z + 0.06, 0.04, 0.1, 0.03, 0xb8b8b8)                     # its latch
	box(ARCH[0] - 0.02, g - 0.3, -DEEP - 0.04, ARCH[1] - ARCH[0] + 0.04, 0.31, DEEP + 0.06, SLAB)       # the sill
	feet.append(0.01)
	openings += 1
	# the little window: blue frame, a curtain behind dark glass, its grille
	_marco(WIN_G, 0.12, 0.0, 0.025)
	box(WIN_G.position.x, WIN_G.position.y, -0.24, WIN_G.size.x, WIN_G.size.y, 0.02, 0x232628)
	box(WIN_G.position.x + 0.04, WIN_G.position.y + 0.04, -0.21, WIN_G.size.x - 0.08, WIN_G.size.y - 0.08, 0.01, LACE)
	box(WIN_G.position.x + 0.03, WIN_G.position.y + 0.03, -0.17, WIN_G.size.x - 0.06, WIN_G.size.y - 0.06, 0.004, GLASS)
	box(WIN_G.position.x - 0.14, WIN_G.position.y - 0.08, -0.02, WIN_G.size.x + 0.28, 0.08, 0.1, SLAB)
	grille(WIN_G, 0.1, HIERRO)
	openings += 1
	# the eave: a white moulding, a row of blue glazed tiles' ends over it
	box(GATE[0], EAVE_G - 0.22, 0.0, GATE[1] - GATE[0], 0.12, 0.1, "blanco")
	box(GATE[0], EAVE_G - 0.1, 0.0, GATE[1] - GATE[0], 0.1, 0.22, BLUE)
	var x := GATE[0] + 0.1
	while x < GATE[1] - 0.05:
		bar(Vector3(x, EAVE_G + 0.02, 0.26), Vector3(x, EAVE_G + 0.12, -0.15), 0.13, 0.07, BLUE)
		x += 0.2

# ---------------- the casino, below ----------------
func _casino_bajo() -> void:
	var gw := _gx((GLASS_W[0] + GLASS_W[1]) / 2.0)
	var gd := _gx((DOOR[0] + DOOR[1]) / 2.0)
	var gg := _gx((GRILLE[0] + GRILLE[1]) / 2.0)
	var wr := Rect2(GLASS_W[0], gw + 0.95, GLASS_W[1] - GLASS_W[0], 1.65)
	var dr := Rect2(DOOR[0], gd - 0.02, DOOR[1] - DOOR[0], 2.47)
	var gr := Rect2(GRILLE[0], gg + 0.95, GRILLE[1] - GRILLE[0], 1.5)
	masonry(CASINO[0], CASINO[1], -1.5, UP - 0.16, [wr, dr, gr], [], "blanco", "blanco")
	# the blue: the edges at both ends, a plinth, the bar's window and the board in one blue bay, the door's and the
	# grilled window's frames
	box(CASINO[0] - 0.15, gw - 0.3, 0.0, 0.42, CORN - gw + 0.3, 0.03, "azul")
	box(CASINO[1] - 0.32, gw - 0.3, 0.0, 0.34, CORN - gw + 0.3, 0.03, "azul")
	var sb := UP - 0.605                           # (the club's board's foot)
	box(CASINO[0] + 0.27, gw - 0.3, 0.0, BOARD[0] - CASINO[0] - 0.27, 1.25, 0.02, "azul")
	box(BOARD[0], gw - 0.3, 0.0, DOOR[0] - 0.15 - BOARD[0], 1.145, 0.02, "azul")
	box(CASINO[0] + 0.27, wr.end.y, 0.0, wr.end.x - CASINO[0] - 0.27, sb - wr.end.y, 0.02, "azul")
	box(CASINO[0] + 0.27, wr.position.y, 0.0, wr.position.x - CASINO[0] - 0.27, wr.size.y, 0.02, "azul")
	box(wr.end.x, wr.position.y, 0.0, BOARD[0] - wr.end.x, sb - wr.position.y, 0.02, "azul")
	box(DOOR[1] + 0.15, gw - 0.3, 0.0, GRILLE[0] - 0.2 - DOOR[1] - 0.15, 0.85, 0.02, "azul")
	box(GRILLE[1] + 0.2, gw - 0.3, 0.0, CASINO[1] - 0.32 - GRILLE[1] - 0.2, 0.85, 0.02, "azul")
	_marco(Rect2(dr.position.x, gd - 0.3, dr.size.x, dr.size.y + 0.28), 0.15, 0.0, 0.025)
	_marco(gr, 0.2, 0.0, 0.025)
	box(GRILLE[0] - 0.2, gg - 0.3, 0.0, GRILLE[1] - GRILLE[0] + 0.4, gr.position.y - gg + 0.3, 0.025, "azul")
	# the bar's window: its sill, the glass's frame, «El Casino» etched on it (the glass and the room: Casino abierto)
	box(wr.position.x - 0.05, wr.position.y - 0.06, -0.02, wr.size.x + 0.1, 0.07, 0.1, SLAB)
	for q in [[wr.position.x, 0.05], [wr.end.x - 0.05, 0.05]]:
		box(q[0], wr.position.y, -0.17, q[1], wr.size.y, 0.06, 0xe8e8e4)
	box(wr.position.x, wr.end.y - 0.05, -0.17, wr.size.x, 0.05, 0.06, 0xe8e8e4)
	var serif := SystemFont.new()                  # (a serif, as the real glass's and the board's letters; the system's own)
	serif.font_names = PackedStringArray(["serif"])
	serif.font_weight = 700
	var et := _text(BAR_NAME, Vector3((wr.position.x + wr.end.x) / 2.0, wr.position.y + 1.05, -0.115), 72, 0xffffff, 0.0042)
	et.font = serif
	et.modulate = Color(1, 1, 1, 0.8)
	et.double_sided = false
	et.render_priority = 2
	var et2 := _text("Vinos · Cervezas · Tapas", Vector3((wr.position.x + wr.end.x) / 2.0, wr.position.y + 0.78, -0.115), 30, 0xffffff, 0.0032)
	et2.font = serif
	et2.modulate = Color(1, 1, 1, 0.75)
	et2.double_sided = false
	et2.render_priority = 2
	box(wr.position.x + 0.75, wr.position.y + 0.9, -0.118, wr.size.x - 1.5, 0.012, 0.002, 0xf4f4f4)    # the etched rule under the name
	openings += 1
	# the board with the saying: white, edged in black, the words in black brush letters
	var bx: float = BOARD[0]
	box(bx, gw + 0.85, 0.0, BOARD[1] - bx, 1.8, 0.04, 0xf6f5f0)
	box(bx, gw + 0.85, 0.04, BOARD[1] - bx, 0.02, 0.004, INK)
	box(bx, gw + 2.63, 0.04, BOARD[1] - bx, 0.02, 0.004, INK)
	var brush := load("res://assets/fuentes/KaushanScript-Regular.ttf") as FontFile
	var sl := _text(SAYING, Vector3((BOARD[0] + BOARD[1]) / 2.0, gw + 1.77, 0.045), 40, INK, 0.0031)
	if brush != null:
		sl.font = brush
	sl.line_spacing = -6.0
	sl.double_sided = false
	# the iron door: dark glass behind wrought iron, scrolls in its head
	box(dr.position.x, dr.position.y, -0.3, dr.size.x, dr.size.y, 0.02, 0x101214)
	box(dr.position.x + 0.03, gd, -0.22, dr.size.x - 0.06, dr.size.y - 0.04, 0.004, GLASS)
	var zi := -0.17
	for e in [[dr.position.x + 0.02, gd, 0.05, 2.4], [dr.end.x - 0.07, gd, 0.05, 2.4], [(dr.position.x + dr.end.x) / 2.0 - 0.02, gd, 0.04, 1.95], [dr.position.x + 0.02, gd + 1.95, dr.size.x - 0.04, 0.05], [dr.position.x + 0.02, gd + 2.4, dr.size.x - 0.04, 0.05], [dr.position.x + 0.02, gd + 0.02, dr.size.x - 0.04, 0.06], [dr.position.x + 0.02, gd + 1.0, dr.size.x - 0.04, 0.035]]:
		box(e[0], e[1], zi, e[2], e[3], 0.04, HIERRO)
	for side: float in [0.0, 1.0]:                 # each leaf: a lozenge of iron above and below the rail, a ring in it
		var lx := dr.position.x + 0.07 + side * (dr.size.x / 2.0 - 0.05)
		var lw := dr.size.x / 2.0 - 0.09
		for cy: float in [gd + 0.52, gd + 1.48]:
			var c := Vector3(lx + lw / 2.0, cy, zi + 0.02)
			bar(c + Vector3(0, 0.38, 0), c + Vector3(lw / 2.0, 0, 0), 0.02, 0.02, HIERRO)
			bar(c + Vector3(lw / 2.0, 0, 0), c + Vector3(0, -0.38, 0), 0.02, 0.02, HIERRO)
			bar(c + Vector3(0, -0.38, 0), c + Vector3(-lw / 2.0, 0, 0), 0.02, 0.02, HIERRO)
			bar(c + Vector3(-lw / 2.0, 0, 0), c + Vector3(0, 0.38, 0), 0.02, 0.02, HIERRO)
			_rizo(c, 0.09)
	for k in range(4):                             # the head's scrolls
		_rizo(Vector3(dr.position.x + 0.16 + k * (dr.size.x - 0.32) / 3.0, gd + 2.18, zi + 0.02), 0.1)
	box(dr.position.x + dr.size.x * 0.5 + 0.06, gd + 1.05, zi + 0.04, 0.03, 0.14, 0.03, 0x9a9a9a)       # its handle
	box(dr.position.x - 0.05, gd - 0.3, -0.36, dr.size.x + 0.1, 0.32, 0.38, SLAB)                        # the step
	feet.append(0.02)
	openings += 1
	# the grilled window: a curtain behind the glass, its sill, the grille
	box(gr.position.x, gr.position.y, -0.24, gr.size.x, gr.size.y, 0.02, 0x232628)
	box(gr.position.x + 0.05, gr.position.y + 0.05, -0.21, gr.size.x - 0.1, gr.size.y - 0.1, 0.01, LACE)
	box(gr.position.x + 0.03, gr.position.y + 0.03, -0.17, gr.size.x - 0.06, gr.size.y - 0.06, 0.004, GLASS)
	box(gr.position.x - 0.22, gr.position.y - 0.07, -0.02, gr.size.x + 0.44, 0.08, 0.11, SLAB)
	grille(gr, 0.13, HIERRO)
	openings += 1
	# the club's board over it all: white, black serif capitals, a thin black edge
	var sy := UP - 0.6
	box(SIGN[0], sy, 0.0, SIGN[1] - SIGN[0], 0.36, 0.05, 0xf6f5f0)
	for e in [[SIGN[0], sy, SIGN[1] - SIGN[0], 0.025], [SIGN[0], sy + 0.335, SIGN[1] - SIGN[0], 0.025], [SIGN[0], sy, 0.025, 0.36], [SIGN[1] - 0.025, sy, 0.025, 0.36]]:
		box(e[0], e[1], 0.05, e[2], e[3], 0.004, INK)
	var cl := _text(CLUB, Vector3((SIGN[0] + SIGN[1]) / 2.0, sy + 0.18, 0.055), 64, INK, 0.0039)
	cl.font = serif
	cl.double_sided = false
	# a bay of white between the board and the balcony's blue edge (the slab is _casino_alto's)

## the blue roller shutter down over the bar's window (Casino cerrado)
func _persiana() -> void:
	var gw := _gx((GLASS_W[0] + GLASS_W[1]) / 2.0)
	var x0: float = GLASS_W[0] + 0.02
	var x1: float = GLASS_W[1] - 0.02
	box(x0, gw + 0.95, -0.07, x1 - x0, 1.62, 0.02, BLUE)
	var y := gw + 1.0
	while y < gw + 2.55:
		box(x0, y, -0.05, x1 - x0, 0.012, 0.004, BLUE_D)
		y += 0.075
	shutters += 1

# ---------------- the casino, above ----------------
func _casino_alto(L: float) -> void:
	var holes: Array = []
	for w in WINS:
		holes.append(Rect2(w[0], UP, w[1] - w[0], 2.25))
	masonry(CASINO[0], L, UP - 0.16, CORN, holes, [], "blanco", "blanco")
	# the wall behind the rail painted blue, between the windows; the windows' blue frames
	var xs: Array = [CASINO[0] + 0.27]
	for r: Rect2 in holes:
		xs.append(r.position.x - 0.2)
		xs.append(r.end.x + 0.2)
	xs.append(CASINO[1] - 0.32)
	for i in range(0, xs.size(), 2):
		box(xs[i], UP, 0.0, float(xs[i + 1]) - float(xs[i]), 1.0, 0.012, "azul")
	for r: Rect2 in holes:
		_marco(r, 0.2, 0.0, 0.025)
		_balconera(r)
	# the murals between the windows
	for k in range(MURALS.size()):
		var m: Array = MURALS[k]
		var x0: float = m[0]
		var x1: float = m[1]
		var y0 := UP + 1.08
		var y1 := UP + 2.5
		quad(Vector3(x0, y0, 0.014), Vector3(x1, y0, 0.014), Vector3(x1, y1, 0.014), Vector3(x0, y1, 0.014), "mural:%d" % k, Vector3(0, 0, 1), [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
		murals += 1
	_aire(Vector3(13.45, UP + 1.15, 0.03))
	# the balcony right along it: its slab with a blue edge, the black rail
	var b0: float = CASINO[0] + 0.15
	var b1: float = CASINO[1] - 0.15
	var out := 0.6
	box(b0, UP - 0.16, -0.03, b1 - b0, 0.165, out + 0.03, SLAB)
	box(b0 - 0.02, UP - 0.2, out, b1 - b0 + 0.04, 0.22, 0.03, "azul")
	box(b0, UP - 0.225, 0.0, b1 - b0, 0.055, out - 0.005, BLUE)              # its underside, blue
	var zf := out - 0.05
	var top := 1.02
	box(b0, UP + top - 0.035, zf - 0.025, b1 - b0, 0.035, 0.05, HIERRO)
	box(b0, UP + 0.08, zf - 0.015, b1 - b0, 0.025, 0.03, HIERRO)
	var n := int((b1 - b0) / 0.115)
	for i in range(n + 1):
		var x := b0 + (b1 - b0) * i / n
		box(x - 0.007, UP + 0.08, zf - 0.007, 0.014, top - 0.1, 0.014, HIERRO)
	for x: float in [b0, b1]:
		box(x - 0.015, UP + top - 0.035, 0.0, 0.03, 0.035, zf, HIERRO)
	balconies += 1
	# the white cornice, edged in blue at its top
	box(CASINO[0] - 0.02, CORN, 0.0, L - CASINO[0] + 0.04, 0.22, 0.1, "blanco")
	box(CASINO[0] - 0.02, CORN + 0.22, 0.0, L - CASINO[0] + 0.04, 0.12, 0.2, "blanco")
	box(CASINO[0] - 0.02, CORN + 0.34, 0.0, L - CASINO[0] + 0.04, 0.06, 0.22, BLUE)
	# over the gateway's roof: the casino's own side, up to its tiles (no higher at the front than its eaves)
	var sx: float = CASINO[0] - 0.02
	var yb := EAVE_G - 0.05
	var yt := EAVE + RISE
	var nx := Vector3(-1, 0, 0)
	quad(Vector3(sx, yb, -0.02), Vector3(sx, yb, -4.9), Vector3(sx, yt, -4.9), Vector3(sx, yt, -SLOPE), "medianera", nx)
	tri(Vector3(sx, yb, -0.02), Vector3(sx, yt, -SLOPE), Vector3(sx, EAVE, -0.02), "medianera", nx)

## a tall window on to the balcony: varnished frames, lace behind the glass
func _balconera(r: Rect2) -> void:
	var a := r.position
	var b := r.end
	box(a.x, a.y, -0.24, r.size.x, r.size.y, 0.02, 0x1d2328)
	box(a.x + 0.06, a.y + 0.05, -0.2, r.size.x - 0.12, r.size.y - 0.1, 0.01, LACE)
	box(a.x + 0.05, a.y + 0.04, -0.15, r.size.x - 0.1, r.size.y - 0.08, 0.004, GLASS)
	var z := -0.14
	for e in [[a.x, a.y, 0.07, r.size.y], [b.x - 0.07, a.y, 0.07, r.size.y], [a.x, b.y - 0.08, r.size.x, 0.08], [a.x, a.y, r.size.x, 0.1], [(a.x + b.x) / 2.0 - 0.03, a.y, 0.06, r.size.y], [a.x, a.y + 0.62, r.size.x, 0.06], [a.x, b.y - 0.55, r.size.x, 0.05]]:
		box(e[0], e[1], z, e[2], e[3], 0.05, WOOD)
	# the lower panels of wood under the glass
	box(a.x + 0.07, a.y + 0.1, z + 0.005, r.size.x - 0.14, 0.52, 0.02, 0x8e6238)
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

## an iron curl: a ring of thin bars
func _rizo(c: Vector3, r: float) -> void:
	var n := 8
	for k in range(n):
		var a0 := TAU * k / n
		var a1 := TAU * (k + 1) / n
		bar(c + Vector3(cos(a0), sin(a0), 0) * r, c + Vector3(cos(a1), sin(a1), 0) * r, 0.012, 0.012, HIERRO)

# ---------------- the murals ----------------
## the murals' drawings (mine): black on nothing, made once
static var _murals_img: Array = []
static func _mural_tex(k: int) -> ImageTexture:
	if _murals_img.is_empty():
		for i in range(2):
			var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
			img.fill(Color(0, 0, 0, 0))
			if i == 0:
				_draw_rider(img)
			else:
				_draw_pair(img)
			img.generate_mipmaps()
			_murals_img.append(ImageTexture.create_from_image(img))
	return _murals_img[k]

## a thick black stroke from a to b (in 0..1 of the picture, y down)
static func _stroke(img: Image, a: Vector2, b: Vector2, w: float) -> void:
	var r := maxi(1, int(w * 128.0))
	var n := maxi(1, int(a.distance_to(b) * 256.0 / maxf(1.0, r * 0.5)))
	for k in range(n + 1):
		var p := a.lerp(b, float(k) / n) * 256.0
		img.fill_rect(Rect2i(int(p.x) - r, int(p.y) - r, 2 * r + 1, 2 * r + 1), Color(0.06, 0.06, 0.07, 1.0))

## a round spot (a head, a belly)
static func _blob(img: Image, c: Vector2, r: float) -> void:
	var q := c * 256.0
	var rr := maxi(1, int(r * 256.0))
	for dy in range(-rr, rr + 1):
		for dx in range(-rr, rr + 1):
			if dx * dx + dy * dy <= rr * rr:
				var x := int(q.x) + dx
				var y := int(q.y) + dy
				if x >= 0 and x < 256 and y >= 0 and y < 256:
					img.set_pixel(x, y, Color(0.06, 0.06, 0.07, 1.0))

static func _ring(img: Image, c: Vector2, r: float, w: float) -> void:
	for k in range(24):
		_stroke(img, c + Vector2(cos(TAU * k / 24.0), sin(TAU * k / 24.0)) * r, c + Vector2(cos(TAU * (k + 1) / 24.0), sin(TAU * (k + 1) / 24.0)) * r, w)

## a little windmill: its body, its cap, four sails
static func _mill(img: Image, foot: Vector2, s: float) -> void:
	_stroke(img, foot + Vector2(-0.05, 0) * s, foot + Vector2(0.05, 0) * s, 0.012)
	_stroke(img, foot + Vector2(-0.05, 0) * s, foot + Vector2(-0.035, -0.12) * s, 0.012)
	_stroke(img, foot + Vector2(0.05, 0) * s, foot + Vector2(0.035, -0.12) * s, 0.012)
	_stroke(img, foot + Vector2(-0.045, -0.12) * s, foot + Vector2(0.0, -0.17) * s, 0.012)
	_stroke(img, foot + Vector2(0.045, -0.12) * s, foot + Vector2(0.0, -0.17) * s, 0.012)
	var hub := foot + Vector2(0.0, -0.13) * s
	for a: float in [0.6, 2.17, 3.74, 5.31]:
		_stroke(img, hub, hub + Vector2(cos(a), sin(a)) * 0.11 * s, 0.01)
	_blob(img, foot + Vector2(0.0, -0.04) * s, 0.012 * s)

## the knight on his thin horse under the sun, a mill at his feet
static func _draw_rider(img: Image) -> void:
	_ring(img, Vector2(0.17, 0.16), 0.055, 0.012)                       # the sun
	for k in range(10):
		var a := TAU * k / 10.0
		_stroke(img, Vector2(0.17, 0.16) + Vector2(cos(a), sin(a)) * 0.075, Vector2(0.17, 0.16) + Vector2(cos(a), sin(a)) * 0.11, 0.01)
	_stroke(img, Vector2(0.36, 0.56), Vector2(0.66, 0.54), 0.085)      # the horse: a lean body
	_stroke(img, Vector2(0.66, 0.53), Vector2(0.74, 0.37), 0.045)      # its neck
	_stroke(img, Vector2(0.73, 0.37), Vector2(0.82, 0.43), 0.04)       # its head
	_stroke(img, Vector2(0.72, 0.36), Vector2(0.71, 0.32), 0.015)      # an ear
	for leg in [[Vector2(0.39, 0.58), Vector2(0.36, 0.86)], [Vector2(0.44, 0.58), Vector2(0.46, 0.86)], [Vector2(0.61, 0.57), Vector2(0.6, 0.86)], [Vector2(0.65, 0.57), Vector2(0.7, 0.85)]]:
		_stroke(img, leg[0], leg[1], 0.022)
	_stroke(img, Vector2(0.36, 0.54), Vector2(0.29, 0.7), 0.018)       # its tail
	_stroke(img, Vector2(0.53, 0.5), Vector2(0.55, 0.26), 0.035)       # the knight: a long thin back
	_stroke(img, Vector2(0.53, 0.5), Vector2(0.5, 0.66), 0.022)        # a leg down the horse's flank
	_blob(img, Vector2(0.555, 0.215), 0.03)                            # his head...
	_stroke(img, Vector2(0.53, 0.19), Vector2(0.59, 0.17), 0.012)      # ...his helmet's brim
	_stroke(img, Vector2(0.56, 0.24), Vector2(0.6, 0.3), 0.012)        # his beard
	_stroke(img, Vector2(0.48, 0.42), Vector2(0.97, 0.12), 0.01)       # the lance
	_stroke(img, Vector2(0.55, 0.32), Vector2(0.6, 0.36), 0.014)       # the arm that holds it
	_ring(img, Vector2(0.49, 0.36), 0.035, 0.012)                      # the round shield
	_mill(img, Vector2(0.14, 0.95), 1.2)
	_mill(img, Vector2(0.88, 0.95), 0.8)

## the tall knight standing with his lance, his round squire beside him, two mills
static func _draw_pair(img: Image) -> void:
	_stroke(img, Vector2(0.4, 0.86), Vector2(0.42, 0.56), 0.02)        # the knight's legs
	_stroke(img, Vector2(0.46, 0.86), Vector2(0.44, 0.56), 0.02)
	_stroke(img, Vector2(0.43, 0.57), Vector2(0.44, 0.26), 0.05)       # his body
	_blob(img, Vector2(0.445, 0.2), 0.035)                             # his head
	_stroke(img, Vector2(0.41, 0.16), Vector2(0.48, 0.15), 0.014)      # his helmet
	_stroke(img, Vector2(0.45, 0.23), Vector2(0.47, 0.31), 0.014)      # his beard
	_stroke(img, Vector2(0.34, 0.06), Vector2(0.33, 0.9), 0.012)       # his lance, upright
	_stroke(img, Vector2(0.43, 0.33), Vector2(0.34, 0.42), 0.016)      # his arm to it
	_stroke(img, Vector2(0.45, 0.33), Vector2(0.53, 0.45), 0.016)
	_blob(img, Vector2(0.64, 0.66), 0.09)                              # the squire: round
	_stroke(img, Vector2(0.61, 0.74), Vector2(0.6, 0.88), 0.03)
	_stroke(img, Vector2(0.67, 0.74), Vector2(0.69, 0.88), 0.03)
	_blob(img, Vector2(0.65, 0.52), 0.045)                             # his head
	_stroke(img, Vector2(0.6, 0.48), Vector2(0.7, 0.47), 0.02)         # his hat
	_stroke(img, Vector2(0.72, 0.64), Vector2(0.8, 0.56), 0.02)        # his arm, raised to the knight
	_mill(img, Vector2(0.13, 0.95), 0.9)
	_mill(img, Vector2(0.9, 0.95), 1.1)

# ---------------- the roof ----------------
## the casino's slope of tiles from the cornice back and up, the gateway's lower one, flat roofs behind
func _tejado(L: float) -> void:
	home()
	var d := (PB - PA).normalized()
	var o := Vector2(-d.y, d.x)                 # outwards (the street)
	var f4 := PA + d * float(CASINO[0])
	var g1: Vector2 = _lid[(_ia + 1) % _lid.size()]
	var g2: Vector2 = _lid[(_ia + 2) % _lid.size()]
	# the casino
	var fa := f4 + o * 0.22
	var fb := PB + o * 0.22
	var ba := f4 - o * SLOPE
	var bb := PB - o * SLOPE
	var y1 := EAVE + RISE
	roof([Vector3(fa.x, EAVE, fa.y), Vector3(fb.x, EAVE, fb.y), Vector3(bb.x, y1, bb.y), Vector3(ba.x, y1, ba.y)])
	tri(Vector3(PB.x, EAVE, PB.y), Vector3(bb.x, EAVE, bb.y), Vector3(bb.x, y1, bb.y), "medianera", Vector3(d.x, 0, d.y))
	# the gateway: down from its back wall to its eave
	var ga := PA + o * 0.26
	var gb := f4 + o * 0.26
	var yg := EAVE_G + 0.95
	roof([Vector3(ga.x, EAVE_G, ga.y), Vector3(gb.x, EAVE_G, gb.y), Vector3(g2.x, yg, g2.y), Vector3(g1.x, yg, g1.y)])
	tri(Vector3(PA.x, EAVE_G, PA.y), Vector3(g1.x, yg, g1.y), Vector3(g1.x, EAVE_G, g1.y), "medianera", Vector3(-d.x, 0, -d.y))
	# behind: the ring less the two slopes, flat
	var strip := PackedVector2Array([f4 + o * 2.0 - d * 0.02, PB + o * 2.0 + d * 2.0, bb + d * 2.0, ba - d * 0.02])
	var gate := PackedVector2Array([PA + o * 2.0 - d * 2.0, f4 + o * 2.0 + d * 0.02, g2 + d * 0.02 - o * 0.02, g1 - d * 2.0 - o * 0.02])
	var rest := Geometry2D.clip_polygons(PackedVector2Array(_lid), strip)
	for poly: PackedVector2Array in rest:
		for left: PackedVector2Array in Geometry2D.clip_polygons(poly, gate):
			flat(left, y1 - 0.02, 0x8f8d88)

# ---------------- the terrace ----------------
## a point of the front's frame, on the map
func _en(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return Vector2(p.x, p.z)

## the ground at a point of the front's frame, over the level
func _gz(x: float, z: float) -> float:
	return _g(_en(x, z))

## the casino's terrace: past the kerb on the parking strip, black panel fencing round its three street sides, six
## tables with chairs laid out by props.gd; two cream parasols furled against the wall at the casino's ends
func _terraza() -> void:
	face(PA, PB)
	var kerb := 9.0
	for x: float in [5.0, 7.5, 10.0, 12.5, 14.8]:
		var p := _en(x, 0.1)
		var e: float = MapData.road_edge_dist(p)
		if MapData.road_hit != null:
			e += MapData.road_hit.hw - MapData.fitted_hw(MapData.road_hit)
		kerb = minf(kerb, e + 0.1)
	terrace_room = kerb
	kerb = clampf(kerb, 0.6, 3.0)
	terrace_kerb = kerb
	var z0 := kerb + 0.1
	var deep := 1.2                       # (narrow, one row: the user, 3 Dec 2026: «Pon una terraza estrecha, como es de una sola
	                                      # dirección con que quepa un coche debería valer»)
	var z1 := z0 + deep
	terrace_deep = z1
	terrace_mid = _en(9.8, z0 + deep / 2.0)
	# the fence: posts, a black panel at the foot, a rail on top, two crossed bars in each bay
	var run: Array = [Vector2(4.6, z0), Vector2(4.6, z1), Vector2(15.0, z1), Vector2(15.0, z0)]
	for i in range(run.size() - 1):
		var a: Vector2 = run[i]
		var b: Vector2 = run[i + 1]
		var ln := a.distance_to(b)
		var nb := maxi(1, int(ceil(ln / 1.75)))
		for k in range(nb + 1):
			var q: Vector2 = a.lerp(b, float(k) / nb)
			var g := _gz(q.x, q.y)
			box(q.x - 0.025, g, q.y - 0.025, 0.05, 0.98, 0.05, HIERRO)
			box(q.x - 0.13, g, q.y - 0.09, 0.26, 0.035, 0.18, HIERRO)
		for k in range(nb):
			var p0: Vector2 = a.lerp(b, float(k) / nb)
			var p1: Vector2 = a.lerp(b, float(k + 1) / nb)
			var g0 := _gz(p0.x, p0.y)
			var g1 := _gz(p1.x, p1.y)
			var dv := (p1 - p0).normalized()
			var e0 := p0 + dv * 0.03
			var e1 := p1 - dv * 0.03
			# the panel: a quad each side, a little thick
			for s: float in [-0.012, 0.012]:
				var nrm := Vector2(-dv.y, dv.x) * s
				quad(Vector3(e0.x + nrm.x, g0 + 0.08, e0.y + nrm.y), Vector3(e1.x + nrm.x, g1 + 0.08, e1.y + nrm.y), Vector3(e1.x + nrm.x, g1 + 0.6, e1.y + nrm.y), Vector3(e0.x + nrm.x, g0 + 0.6, e0.y + nrm.y), 0x1e1e20, Vector3(nrm.x, 0, nrm.y).normalized())
			bar(Vector3(e0.x, g0 + 0.95, e0.y), Vector3(e1.x, g1 + 0.95, e1.y), 0.035, 0.035, HIERRO)
			bar(Vector3(e0.x, g0 + 0.6, e0.y), Vector3(e1.x, g1 + 0.6, e1.y), 0.03, 0.03, HIERRO)
			bar(Vector3(e0.x, g0 + 0.62, e0.y), Vector3(e1.x, g1 + 0.93, e1.y), 0.015, 0.015, HIERRO)
			bar(Vector3(e0.x, g0 + 0.93, e0.y), Vector3(e1.x, g1 + 0.62, e1.y), 0.015, 0.015, HIERRO)
		var wa := _en(a.x, a.y)
		var wb := _en(b.x, b.y)
		var dw := (wb - wa).normalized()
		var wm := (wa + wb) / 2.0
		var ga := _gz(a.x, a.y)
		var gb := _gz(b.x, b.y)
		solid(Vector3(wm.x, (ga + gb) / 2.0 + 0.5, wm.y), Vector3(ln + 0.05, 1.0, 0.08), atan2(-dw.y, dw.x))
	# the two parasols, furled, on their weighted feet against the wall
	for x: float in [4.75, 14.85]:
		var z := 0.4
		var g := _gz(x, z)
		drum(Vector3(x, g, z), 0.22, 0.2, 0.08, 0x5a5c5e, 12)
		drum(Vector3(x, g + 0.08, z), 0.025, 0.025, 2.35, 0xd8d4c4, 8)
		drum(Vector3(x, g + 0.95, z), 0.05, 0.16, 1.45, 0xeee6d2, 10)
		drum(Vector3(x, g + 2.4, z), 0.16, 0.02, 0.18, 0xeee6d2, 10)
		var at := _en(x, z)
		solid(Vector3(at.x, g + 1.0, at.y), Vector3(0.3, 2.0, 0.3))
		parasols += 1
	# the tables and chairs (props.gd lays them out, as it does every terrace; they break), a chair each side
	var lay := {"props": [], "gente": []}
	var tz := z0 + deep / 2.0
	var along := (PB - PA).normalized()
	for tx: float in [5.4, 7.1, 8.8, 10.5, 12.2, 13.9]:
		var tp := _en(tx, tz)
		lay["props"].append(["table", tp, 0.0, tables])
		tables += 1
		for sgn: float in [-1.0, 1.0]:
			var cp := _en(tx + sgn * 0.62, tz)
			var dv: Vector2 = tp - cp
			lay["props"].append(["chair", cp, atan2(dv.x, dv.y), 0])
	lay["gente"] = [_en(9.7, 0.35), _en(10.35, 0.4)]          # on the pavement by the door (no room between the tables)
	W.extra_terrazas.append([terrace_mid, along, lay])
	var keep := Rect2(_en(4.5, z0 - 0.05), Vector2.ZERO).expand(_en(15.1, z0 - 0.05)).expand(_en(4.5, z1 + 0.1)).expand(_en(15.1, z1 + 0.1))
	W.sin_muebles.append(keep)
	MapData.keep_walk_clear(PackedVector2Array([_en(4.6, 0.0), _en(15.0, 0.0), _en(15.0, 2.6), _en(4.6, 2.6)]))     # (walkers, dogs and customers go round it, cars dodging stay out: Sistemas, 3 Dec)
	home()

## the casino's hours. Always open in Modo Golismeo.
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
