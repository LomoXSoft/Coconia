extends "res://scripts/obra.gd"
## The tobacconist's of the Calle de la Palma, next after the corner house of the Calle Real (the user, 1 December
## 2026: "me gustaría tratar el Estanco (calle Palma 1), ya que la que tenemos actualmente no está muy bien").
## Texturas's house palma_1 (built in 2005 by the Catastro), handed over to be built by hand.
##
## As three captures of Street View that the user sent show it. Three floors of white render. The ground floor
## stands in line with the corner house's wall; the two floors over it stand out over the pavement (the map's
## outline is theirs), all but a short strip at each end. Upstairs, two wide windows on each floor, with ochre
## wooden frames and roller blinds, and the tiles of the eave along the top of the part that stands out. Below, on the
## left, cream stone slabs: the shop's door with its bead curtain and a shop window, wooden frames, folding slatted
## wooden shutters (folded at the sides when it is open, across the two openings when it is shut), a brown board
## with ESTANCO over them (the user, 1 December 2026: "En vez de TABACOS que ponga ESTANCO") and a small sign sticking out at the corner house's end. On the right, white wall: two
## air conditioners under the overhang, a vent, the house's own studded wooden door with its transom.
##
## A business: it keeps hours (HOURS: mine; the user saw them and said "así está bien") and shows them by its
## shutters. Entered by the green arrow before the shop's door (entradas.gd): its inside is a set of its own,
## palma_estanco_dentro.gd (the user, 1 December 2026: "tan solo necesita la flecha y el interior"). No characters
## here (the clerk is Sistemas's). No lamps (the street lamp on its arm is not built). No number.
## The board's mark is a leaf of my own, not the real tobacconists' sign.
## My own readings: the roof (a range of tiles hipped at its two ends, its eave along the top of the part that
## stands out; the captures show a white party wall rising with the slope on the corner house's side instead,
## which the user's rule of 30 November 2026 -no sloped side walls unless asked- leaves for them to ask for).
##
## Frame: origin at the corner house's Palma end (PA), +x along the ground floor's line to its other end (PE),
## +z out of it (into the street). y = 0 the floor, a step over the street.

const DentroS = preload("res://scripts/palma_estanco_dentro.gd")
const HOUSE := "palma_1"
const PA := Vector2(-81.21, -64.13)       # the ground floor's line: from the corner house's end...
const PE := Vector2(-86.94, -69.88)       # ...to the cook shop's
const JA := Vector2(-81.21, -64.97)       # the part that stands out (the map's front): its two corners...
const JB := Vector2(-86.16, -69.94)
const NA := Vector2(-81.63, -64.55)       # ...and where each of its sides meets the ground floor's line
const NB := Vector2(-86.56, -69.5)
const HOURS := {0: [Vector2(9.0, 14.0), Vector2(17.0, 20.5)], 1: [Vector2(9.0, 14.0), Vector2(17.0, 20.5)], 2: [Vector2(9.0, 14.0), Vector2(17.0, 20.5)],
	3: [Vector2(9.0, 14.0), Vector2(17.0, 20.5)], 4: [Vector2(9.0, 14.0), Vector2(17.0, 20.5)], 5: [Vector2(9.0, 14.0)]}
const JET := 3.05                         # the underside of the part that stands out
const W1 := 4.1                           # the first floor's windows: their sills...
const W2 := 6.9                           # ...and the second floor's
const WIN_H := 1.3
const WIN_W := 1.8
const WIN_X := [1.8, 5.1]               # the middle of each bay of windows, from the left end of the part that stands out
const JTOP := 9.1                         # its top: the foot of the skirt of tiles
const EAVE := 9.1                         # the attic wall's top: the roof's eave
const RD := 6.0                           # how deep the roof is...
const RISE := 1.1                         # ...and how high its ridge
const SLABS := 3.85                       # the stone slabs: as far along as this
const DOOR := Rect2(0.95, 0.0, 1.05, 2.3)         # the shop's door
const SHOP := Rect2(2.5, 0.55, 1.1, 1.75)         # its window
const HOME_DOOR := Rect2(6.05, 0.0, 0.95, 2.45)     # the house's own door, with its transom
const LEAF_H := 2.1                       # that door's leaf
const WHITE := 0xf0eee8
const WOOD := 0xb88a50                    # the ochre wood of frames and shutters
const WOOD_D := 0x9c7240
const BLIND := 0xc9a264                   # the roller blinds
const BLIND_D := 0xb99355
const GLASS := 0x1f2a33
const BOARD := 0x5c2c22                   # the brown of the two signs
const WORDS := 0xf0e2c0
const DOOR_C := 0xa9773c                  # the house door's wood
const UNIT := 0xdedcd6                    # the air conditioners
const UNIT_D := 0x55585c
const STEP := 0x9a968c
const FLAT := 0x8f8a80
const BEADS := [0xe6d8b8, 0xcdbb94]

var windows := 0
var shop_doors := 0
var shop_windows := 0
var home_doors := 0
var signs := 0
var coolers := 0
var shutters := 0                         # the leaves of the wooden shutters, as they stand when it is open
var posts := 0
var fits := false                         # the map's outline still has the six corners this is built on
var in_line := 9.0                        # how far its ground floor's far end is from the corner house's wall line, carried on
var out_of := Vector2.ZERO
var jet_out := 0.0                        # how far the upper floors stand out...
var jet_clear := 0.0                      # ...and how much there is under them, over the street
var door_step := 0.0
var grounds: Array = []                   # how high the street is along the front, over the floor
var is_open := false
var dentro                                # its inside (palma_estanco_dentro.gd)
var door: Vector2                         # before the shop's door, on the street: the door the green arrow stands before
var _len := 0.0
var _j0 := 0.0                            # the part that stands out: from here...
var _j1 := 0.0                            # ...to here along the front
var _abierto: Node3D                      # what is only there when it is open: the shutters folded back, the bead curtain
var _cerrado: Node3D                      # what is only there when it is shut: the shutters across the door and the window

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"blanco":           # the white render
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.99, 0.96)), 0.36)
		"crema":            # the polished cream slabs of the shop's front
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.93, 0.78)), 0.24)
		"junta":            # the joints between them
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.8, 0.72, 0.58)), 0.12)
		"medianera":
			m = _glow(Tex.mat("painted_plaster_wall", Color(1.0, 0.985, 0.95)), 0.3)
		"escaparate":       # the shop behind its glass: lit when it is open
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Parts.col(0x2a2622)
			sm.roughness = 0.4
			sm.emission_enabled = true
			sm.emission = Parts.col(0xe8c890)
			sm.emission_energy_multiplier = 0.015
			m = sm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (PE - PA).normalized()
	var out := Vector2(-u.y, u.x)
	out_of = out
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(PA.x, 0.0, PA.y))
	_len = PA.distance_to(PE)
	door_step = 0.12
	level = MapData.height((PA + PE) / 2.0 + out * 0.9) + door_step
	transform.origin.y = level
	W.add_child(self)
	# the ground floor's outline: the map's, less the two corners of the part that stands out
	var outline: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var on_street: Array = []
	var found := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var over := false
		for q: Vector2 in [JA, JB]:
			if p.distance_to(q) < 0.05:
				over = true
		var hit := false
		for q: Vector2 in [PA, PE, NA, NB]:
			if p.distance_to(q) < 0.05:
				hit = true
		if over or hit:
			found += 1
		if over:
			continue
		on_street.append(hit)
		outline.append(_here(p))
	fits = found == 6
	var ja := _here(JA)
	var jb := _here(JB)
	_j0 = ja.x
	_j1 = jb.x
	jet_out = (ja.y + jb.y) / 2.0
	var rn := outline.size()
	var skip: Array = []
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
	ring_walls(outline, -3.0, EAVE + 0.03, "medianera", skip)
	home()
	var area2 := 0.0
	for i in range(rn):
		area2 += (outline[i] as Vector2).cross(outline[(i + 1) % rn] as Vector2)
	for i in range(rn):
		var prev := (i + rn - 1) % rn
		if i in skip or prev in skip:
			continue
		var v: Vector2 = outline[i]
		if (v - (outline[prev] as Vector2)).cross((outline[(i + 1) % rn] as Vector2) - v) * area2 < 0.0:
			box(v.x - 0.03, -3.0, v.y - 0.03, 0.06, EAVE + 3.01, 0.06, "medianera")
			posts += 1
	# the street along the front, and under the part that stands out
	var hi := -9.0
	for t: float in [0.03, 0.25, 0.5, 0.75, 0.97]:
		var gh := ground(_len * t, jet_out + 0.4)
		grounds.append(gh)
		hi = maxf(hi, maxf(gh, ground(_len * t, jet_out * 0.5)))
	jet_clear = JET - hi
	_bajo()
	_alto()
	_vuelo()
	_rotulos()
	_aparatos()
	# (the outline without the corners that are on a straight run -- two of them are, to a hair --, so that the cutting
	# into convex pieces has no slivers to deal with)
	var clean: Array = []
	for i in range(rn):
		var a: Vector2 = outline[(i + rn - 1) % rn]
		var b: Vector2 = outline[i]
		var c: Vector2 = outline[(i + 1) % rn]
		if absf((b - a).normalized().cross((c - b).normalized())) > 0.01:
			clean.append(b)
	_tejado(clean)
	_commit()
	# the two looks of the shop's front
	_contraventanas(true)
	_abierto = _aparte("Abierto")
	var folded := shutters
	_contraventanas(false)
	shutters = folded
	_cerrado = _aparte("Cerrado")
	home()
	# its inside. (The map's wall round the block runs along the line of the floors that stand out, so the arrow
	# stands out on the pavement, a step before the door, clear of that wall.)
	var dmid := DOOR.position.x + DOOR.size.x / 2.0
	door = spot(dmid, 0.0)
	if "sin_muebles" in W:
		W.sin_muebles.append(Rect2(spot(dmid - 0.9, 0.2), Vector2.ZERO).expand(spot(dmid + 0.9, 0.2)).expand(spot(dmid - 0.9, 2.3)).expand(spot(dmid + 0.9, 2.3)))
	dentro = DentroS.new()
	dentro.build(world, door, spot(dmid, 1.25), atan2(out.x, out.y))
	set_open(false)
	# what stops you: the ground floor's outline. (Before it, the map's own wall round the block still follows the line
	# of the floors that stand out -- world.gd builds it from the baked outlines -- so the strip of pavement under them is
	# not walked on, as it never was; freeing it would take a new bake of the block's outline.)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(clean)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, EAVE)

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## what has been built since the last commit, as a node of its own (to show and hide)
func _aparte(label: String) -> Node3D:
	var nd := Node3D.new()
	nd.name = label
	add_child(nd)
	_commit_merged(nd)
	return nd

## whether it is open then (day: 0 Monday ... 6 Sunday). Hours of mine, for the user to confirm.
func open_at(day: int, hour: float) -> bool:
	if golismeo():             # (Modo Golismeo: every shop open day and night, the user, 28 Nov 2026)
		return true
	var d := posmod(day, 7)
	if not HOURS.has(d):
		return false
	for h: Vector2 in HOURS[d]:
		if hour >= h.x and hour < h.y:
			return true
	return false

## open: the shutters folded back, the bead curtain in the door, the shop lit behind its glass; shut: the shutters across
func set_open(on: bool) -> void:
	is_open = on
	if dentro != null:
		dentro.open = on
	if _abierto != null:
		_abierto.visible = on
	if _cerrado != null:
		_cerrado.visible = not on
	if _mats.has("escaparate"):
		(_mats["escaparate"] as StandardMaterial3D).emission_energy_multiplier = 0.2 if on else 0.015

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var want: bool = open_at(int(game.weekday), float(game.clock))
		if want != is_open:
			set_open(want)

# ---------------- walls ----------------
## A wall on the plane of the frame being built, with a plain one just behind it (masonry joins each row into runs
## of its own, so where rows of many panels meet their corners leave pinholes: real_palma.gd)
func _pared(x0: float, x1: float, y0: float, y1: float, holes: Array, panes: Array, main, other) -> void:
	masonry(x0, x1, y0, y1, holes, panes, main, other)
	if panes.is_empty():
		return
	var grown: Array = []
	for r: Rect2 in holes:
		grown.append(r.grow(0.02))
	var front := _xf
	_xf = front * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -0.014))
	masonry(x0, x1, y0, y1, grown, [], main)
	_xf = front

## The ground floor: the stone slabs of the shop on the left with its door and its window, the white wall on the
## right with the house's door
func _bajo() -> void:
	home()
	var door := Rect2(DOOR.position.x, -1.5, DOOR.size.x, DOOR.size.y + 1.5)
	var panes: Array = []
	var row := 0
	var y := 0.0
	while y < JET - 0.05:
		var h := minf(0.61, JET - y)
		var x := -0.47 if row % 2 == 1 else 0.0
		while x < SLABS:
			var a := maxf(x, 0.0) + 0.006
			var b := minf(x + 0.94, SLABS) - 0.006
			if b - a > 0.08:
				panes.append(Rect2(a, y + 0.006, b - a, h - 0.012))
			x += 0.94
		y += 0.61
		row += 1
	panes.append(Rect2(0.006, -3.0, SLABS - 0.012, 2.994))								# (down to the street and under it)
	_pared(0.0, SLABS, -3.0, JET, [door, SHOP], panes, "junta", "crema")
	var home_hole := Rect2(HOME_DOOR.position.x, -1.5, HOME_DOOR.size.x, HOME_DOOR.size.y + 1.5)
	_pared(SLABS, _len, -3.0, JET, [home_hole], [], "blanco", "blanco")
	box(SLABS - 0.012, -3.0, 0.0, 0.024, JET + 3.0, 0.012, "junta")              # (where the stone ends)
	_puerta_tienda()
	_escaparate()
	_puerta_casa()

## the shop's door: a step, a frame of ochre wood, the dark of the shop behind (its bead curtain hangs when it is open)
func _puerta_tienda() -> void:
	var x0 := DOOR.position.x
	var w := DOOR.size.x
	var top := DOOR.end.y
	box(x0 + 0.012, -1.5, -DEEP, w - 0.024, 1.5, DEEP + 0.22, STEP)
	box(x0, 0.0, -0.33, w, top, 0.02, 0x241f1c)
	box(x0 + 0.012, 0.0, -0.1, 0.07, top - 0.012, 0.1, WOOD)
	box(x0 + w - 0.082, 0.0, -0.1, 0.07, top - 0.012, 0.1, WOOD)
	box(x0 + 0.082, top - 0.082, -0.1, w - 0.164, 0.07, 0.1, WOOD)
	box(x0 + 0.082, 2.0, -0.1, w - 0.164, 0.05, 0.1, WOOD)										# (the bar under its transom)
	shop_doors += 1
	pieces += 1

## the shop's window: its frame of ochre wood, the glass, a shelf of plain boxes behind it, a sill of stone
func _escaparate() -> void:
	var r := SHOP
	box(r.position.x, r.position.y, -0.33, r.size.x, r.size.y, 0.02, "escaparate")
	box(r.position.x + 0.012, r.position.y + 0.012, -0.09, 0.06, r.size.y - 0.024, 0.09, WOOD)
	box(r.end.x - 0.072, r.position.y + 0.012, -0.09, 0.06, r.size.y - 0.024, 0.09, WOOD)
	box(r.position.x + 0.072, r.end.y - 0.072, -0.09, r.size.x - 0.144, 0.06, 0.09, WOOD)
	box(r.position.x + 0.072, r.position.y + 0.012, -0.09, r.size.x - 0.144, 0.06, 0.09, WOOD)
	box(r.position.x - 0.012, r.position.y - 0.05, 0.0, r.size.x + 0.024, 0.05, 0.05, "crema")
	var goods := [0x8a2f2a, 0xd9c9a3, 0x2f4a6a, 0xcfa23a, 0x3f6a4a, 0xe8e2d4, 0x6a3a5a]
	for shelf in range(2):
		var sy := r.position.y + 0.2 + shelf * 0.62
		box(r.position.x + 0.08, sy - 0.03, -0.3, r.size.x - 0.16, 0.03, 0.16, WOOD_D)
		var gx := r.position.x + 0.12
		var k := shelf * 3
		while gx < r.end.x - 0.22:
			var gw := 0.1 + 0.03 * (k % 3)
			box(gx, sy, -0.28, gw, 0.14 + 0.05 * (k % 2), 0.08, goods[k % goods.size()])
			gx += gw + 0.035
			k += 1
	shop_windows += 1
	pieces += 1

## the house's own door: a step, a frame, a leaf of ochre wood with rows of dark studs and a knocker, a transom of dark glass
func _puerta_casa() -> void:
	var x0 := HOME_DOOR.position.x
	var w := HOME_DOOR.size.x
	var top := HOME_DOOR.end.y
	box(x0 + 0.012, -1.5, -DEEP, w - 0.024, 1.5, DEEP + 0.2, STEP)
	var z := -0.22
	box(x0, 0.0, z - 0.06, w, top, 0.03, 0x1c1a18)
	box(x0 + 0.012, 0.0, z, 0.07, top - 0.012, 0.07, WOOD_D)
	box(x0 + w - 0.082, 0.0, z, 0.07, top - 0.012, 0.07, WOOD_D)
	box(x0 + 0.082, top - 0.082, z, w - 0.164, 0.07, 0.07, WOOD_D)
	box(x0 + 0.082, LEAF_H, z, w - 0.164, 0.06, 0.07, WOOD_D)
	box(x0 + 0.082, LEAF_H + 0.06, z - 0.012, w - 0.164, top - 0.082 - LEAF_H - 0.06, 0.008, GLASS)
	box(x0 + 0.088, 0.0, z, w - 0.176, LEAF_H, 0.035, DOOR_C)
	for band: float in [0.1, 0.72, 1.36]:                                            # three sunk panels, one over another
		box(x0 + 0.17, band, z + 0.035, w - 0.34, 0.56, 0.012, WOOD_D)
		studs(x0 + 0.2, x0 + w - 0.2, band + 0.06, band + 0.5, z + 0.047, 4, 3, 0x3a3430)
	box(x0 + w / 2.0 - 0.02, 1.02, z + 0.047, 0.04, 0.12, 0.03, 0x3a3430)
	home_doors += 1
	pieces += 1

## The white walls over the ground floor that stay on its line: the strip at each end
func _alto() -> void:
	home()
	masonry(0.0, _j0, JET, EAVE, [], [], "blanco")
	masonry(_j1, _len, JET, EAVE, [], [], "blanco")

## The two floors that stand out over the pavement: their front with its four windows, their two sides, their
## underside, and a band under the eave
func _vuelo() -> void:
	home()
	_xf = Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, jet_out))
	var holes: Array = []
	for cx: float in WIN_X:
		for sill: float in [W1, W2]:
			holes.append(Rect2(_j0 + cx - WIN_W / 2.0, sill, WIN_W, WIN_H))
	masonry(_j0, _j1, JET, JTOP, holes, [], "blanco")
	var drops := [1.0, 0.5, 1.0, 0.86]
	for i in range(holes.size()):
		_ventana(holes[i], drops[i])
	box(_j0 - 0.04, JTOP - 0.3, 0.0, _j1 - _j0 + 0.08, 0.12, 0.04, WHITE)          # the band under the eave
	home()
	quad(Vector3(_j0, JET, 0.0), Vector3(_j0, JET, jet_out), Vector3(_j0, JTOP, jet_out), Vector3(_j0, JTOP, 0.0), "blanco", Vector3(-1, 0, 0))
	quad(Vector3(_j1, JET, 0.0), Vector3(_j1, JET, jet_out), Vector3(_j1, JTOP, jet_out), Vector3(_j1, JTOP, 0.0), "blanco", Vector3(1, 0, 0))
	quad(Vector3(_j0, JET, 0.0), Vector3(_j1, JET, 0.0), Vector3(_j1, JET, jet_out), Vector3(_j0, JET, jet_out), "blanco", Vector3.DOWN)
	pieces += 4

## A wide window of the upper floors in its hole: the glass, a frame of ochre wood in three lights, the blind
## `drop` of the way down, a thin sill
func _ventana(r: Rect2, drop: float) -> void:
	box(r.position.x, r.position.y, -0.33, r.size.x, r.size.y, 0.02, GLASS)
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y + 0.012
	var h := r.size.y - 0.024
	box(x0, y0, -0.27, 0.06, h, 0.06, WOOD)
	box(x0 + w - 0.06, y0, -0.27, 0.06, h, 0.06, WOOD)
	box(x0 + 0.06, y0 + h - 0.06, -0.27, w - 0.12, 0.06, 0.06, WOOD)
	box(x0 + 0.06, y0, -0.27, w - 0.12, 0.06, 0.06, WOOD)
	for i in range(1, 3):
		box(x0 + w * i / 3.0 - 0.025, y0 + 0.06, -0.27, 0.05, h - 0.12, 0.06, WOOD)
	var dd := maxf(0.14, h * drop)
	box(x0, y0 + h - dd, -0.2, w, dd, 0.02, BLIND)
	var y := y0 + h - dd + 0.04
	while y < y0 + h - 0.04:
		box(x0, y, -0.18, w, 0.03, 0.012, BLIND_D)
		y += 0.1
	box(r.position.x - 0.05, r.position.y - 0.06, 0.0, r.size.x + 0.1, 0.06, 0.06, WHITE)
	windows += 1
	pieces += 1

# ---------------- the shop's shutters ----------------
## A leaf of slatted ochre wood on the wall being built
func _hoja(x0: float, x1: float, y0: float, y1: float, z: float) -> void:
	var st := minf(0.035, (x1 - x0) * 0.12)								# (a narrow folded leaf has slim stiles, so its slats still show)
	box(x0, y0, z, x1 - x0, y1 - y0, 0.02, WOOD_D)
	box(x0, y0, z + 0.02, st, y1 - y0, 0.014, WOOD)
	box(x1 - st, y0, z + 0.02, st, y1 - y0, 0.014, WOOD)
	var y := y0 + 0.03
	while y < y1 - 0.05:
		box(x0 + st, y, z + 0.02, x1 - x0 - st * 2.0, 0.045, 0.012, WOOD)
		y += 0.075
	shutters += 1

## The wooden shutters of the shop: `open` folded back in narrow leaves beside the door and the window, with the
## bead curtain hanging in the door; else across the two openings
func _contraventanas(open: bool) -> void:
	home()
	var d0 := DOOR.position.x
	var d1 := DOOR.end.x
	var top := DOOR.end.y
	var s0 := SHOP.position.x
	var s1 := SHOP.end.x
	if open:
		shutters = 0
		# (the door's reach the ground; the window's are as high as the window)
		for fold in [[d0 - 0.56, d0 - 0.04, 0.03, top], [d1 + 0.03, d1 + 0.26, 0.03, top],
				[s0 - 0.24, s0 - 0.03, SHOP.position.y, SHOP.end.y], [s1 + 0.03, s1 + 0.22, SHOP.position.y, SHOP.end.y]]:
			var a: float = fold[0]
			var b: float = fold[1]
			var half := (b - a) / 2.0
			_hoja(a, a + half - 0.006, fold[2], fold[3], 0.014)
			_hoja(a + half + 0.006, b, fold[2], fold[3], 0.014)
		var n := 16                                               # the bead curtain, under the door's transom
		for i in range(n):
			var bx := d0 + 0.09 + (d1 - d0 - 0.18) * i / n
			box(bx, 0.06, -0.14, (d1 - d0 - 0.18) / n - 0.012, 1.94, 0.012, BEADS[i % 2])
	else:
		var half := (d1 - d0) / 2.0
		_hoja(d0 + 0.014, d0 + half - 0.006, 0.03, top - 0.014, 0.014)
		_hoja(d0 + half + 0.006, d1 - 0.014, 0.03, top - 0.014, 0.014)
		half = (s1 - s0) / 2.0
		_hoja(s0 + 0.014, s0 + half - 0.006, SHOP.position.y + 0.014, SHOP.end.y - 0.014, 0.014)
		_hoja(s0 + half + 0.006, s1 - 0.014, SHOP.position.y + 0.014, SHOP.end.y - 0.014, 0.014)
	pieces += 1

# ---------------- signs and machines ----------------
## a leaf of my own for the signs' mark: a pale square with a brown leaf on it, on the wall being built
func _marca(cx: float, cy: float, z: float, size: float) -> void:
	box(cx - size / 2.0, cy - size / 2.0, z, size, size, 0.012, 0xd9b45a)
	var zz := z + 0.012 + 0.012
	var a := size * 0.38
	quad(Vector3(cx, cy - a, zz), Vector3(cx + a * 0.55, cy, zz), Vector3(cx, cy + a, zz), Vector3(cx - a * 0.55, cy, zz), BOARD, Vector3(0, 0, 1))

## The brown board over the shop with its word, and the small sign that sticks out at the corner house's end
func _rotulos() -> void:
	home()
	var bx := 1.2
	var bw := 1.65
	var by := 2.46
	box(bx, by, 0.0, bw, 0.4, 0.04, BOARD)
	_marca(bx + 0.24, by + 0.2, 0.04, 0.26)
	_text("ESTANCO", Vector3(bx + bw / 2.0 + 0.17, by + 0.2, 0.06), 52, WORDS, 0.004)
	signs += 1
	var sx := 0.24                                                               # the one that sticks out: a square board on edge
	box(sx, 2.42, 0.03, 0.04, 0.5, 0.56, BOARD)
	box(sx + 0.008, 2.62, 0.0, 0.024, 0.03, 0.04, IRON)
	for side in range(2):
		if side == 0:
			face(Vector2(sx, 0.03), Vector2(sx, 0.59))
		else:
			face(Vector2(sx + 0.04, 0.59), Vector2(sx + 0.04, 0.03))
		_marca(0.28, 2.42 + 0.33, 0.0, 0.2)
		_text("ESTANCO", Vector3(0.28, 2.42 + 0.11, 0.02), 26, WORDS, 0.004)
	home()
	signs += 1
	pieces += 2

## an air conditioner on its brackets, on the wall being built
func _aire(x: float, y: float) -> void:
	box(x, y, 0.06, 0.78, 0.55, 0.28, UNIT)
	box(x + 0.1, y + 0.08, 0.34, 0.4, 0.4, 0.012, UNIT_D)
	box(x + 0.2, y + 0.18, 0.352, 0.2, 0.2, 0.012, 0x8a8d90)
	box(x + 0.58, y + 0.1, 0.34, 0.12, 0.36, 0.012, 0xc9c7c1)
	for bxx: float in [x + 0.08, x + 0.66]:
		box(bxx, y - 0.04, 0.0, 0.04, 0.04, 0.36, UNIT_D)
	coolers += 1

## The air conditioners (two under the overhang, one on the left strip), the vent and the meter box
func _aparatos() -> void:
	home()
	_aire(3.9, 2.38)
	_aire(4.95, 2.38)
	box(4.5, 1.95, 0.0, 0.2, 0.2, 0.014, 0xb9b7b1)
	box(_len - 0.38, 2.45, 0.0, 0.28, 0.4, 0.1, 0xd6d4ce)
	if _j0 > 0.5:                                # (the one on the left strip: narrow, on end)
		box(0.06, JET + 0.2, 0.06, _j0 - 0.12, 0.6, 0.26, UNIT)
		box(0.12, JET + 0.3, 0.32, _j0 - 0.24, 0.4, 0.012, UNIT_D)
		coolers += 1
	pieces += 3

# ---------------- the top ----------------
## The flat lid at the eave and, over the front of the house, a range of tiles hipped at its two ends (both
## neighbours are lower). It keeps inside the plot, which narrows to the back on the right.
func _tejado(outline: Array) -> void:
	home()
	flat(PackedVector2Array(outline), EAVE - 0.02, FLAT)
	var right := _len                           # where the right party wall is at the roof's back
	var left := 0.15
	for i in range(outline.size()):
		var p: Vector2 = outline[i]
		var q: Vector2 = outline[(i + 1) % outline.size()]
		if (p.y + RD) * (q.y + RD) < 0.0:
			var at := lerpf(p.x, q.x, (-RD - p.y) / (q.y - p.y))
			if p.distance_to(Vector2(_len, 0.0)) < 0.1 or q.distance_to(Vector2(_len, 0.0)) < 0.1:
				right = at
	# (its front eave lies along the top of the part that stands out, on a white slab, with a lip of tile ends)
	var ze := jet_out + 0.16
	var s0 := _j0 - 0.14
	var s1 := _j1 + 0.14
	box(s0, EAVE - 0.07, 0.0, s1 - s0, 0.07, ze - 0.02, WHITE)
	box(s0, EAVE - 0.05, ze - 0.02, s1 - s0, 0.05, 0.04, ridge_hex)
	var fl := Vector3(s0, EAVE, ze)
	var fr := Vector3(s1, EAVE, ze)
	var br := Vector3(right, EAVE, -RD)
	var bl := Vector3(left, EAVE, -RD)
	var zr := (ze - RD) / 2.0
	var rl := Vector3((fl.x + bl.x) / 2.0 + 2.4, EAVE + RISE, zr)
	var rr := Vector3((fr.x + br.x) / 2.0 - 2.4, EAVE + RISE, zr)
	roof([fl, fr, rr, rl])
	roof([br, bl, rl, rr])
	roof([bl, fl, rl])
	roof([fr, br, rr])
	ridge(rl, rr)
	for pair in [[fl, rl], [fr, rr], [bl, rl], [br, rr]]:
		ridge(pair[0], pair[1])
