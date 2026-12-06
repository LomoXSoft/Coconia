extends "res://scripts/obra.gd"
## The corner of the pedestrian Calle Real with the Calle del Teniente Infante, west side: the block of flats with the
## bank on its ground floor, the coupon kiosk before its cut corner and the planter beside it (the user, 29 November
## 2026: "Vamos a ponernos con el tramo peatonal de la calle real ... Iremos elemento por elemento, uno a uno, y con
## atención al detalle"; "1. Esquina de banco con quisco. 2. Ahorros rurales para Unicaja y el kiosko será de la DOCE
## en vez de la ONCE"). Texturas's house tinf_b012 (Catastro 4191012VJ5649S), handed over to be built by hand.
##
## Four floors. Above, red pressed brick; each column of windows a stripe of grey pebble-dash from floor to floor,
## white windows with their roller blinds, a thin band at each floor, air conditioners, a dish. Below, on the Teniente
## Infante from the west: the flats' door of iron and glass in dark polished granite; the bank in white stone under its
## green band (the game's own bank, Ahorros Rurales: brand.gd) -- its doorway set back, the glass door, the cash
## machine beside it. On the cut corner two windows of posters; on the Calle Real one more and, past it, a shut
## shop front in grey stone (Street View of March 2013: nothing newer goes into the street).
## The kiosk: a square cabin on a dark foot, blue, yellow panels below, glass above, a band of "DOCE" round the top
## and a low four-sided roof. The seller is Sistemas's (Rufiano El Cupones): `seller_spot`, `seller_face`, `buyer_spot`.
## A saffron flower is hidden behind the kiosk, at the foot of the wall (the user's yes, 29 Nov 2026: _saffron).
##
## Frame: origin at the west end of the front on the Teniente Infante, +x along it eastwards, +z out of it (south).
## y = 0 the bank's floor. Measured: referencias/calle_real/LEEME.md.

const Brand = preload("res://scripts/brand.gd")
const HOUSE := "tinf_b012"
const PA := Vector2(-107.78, 103.1)       # the front on the Teniente Infante: its west end...
const PB := Vector2(-96.52, 101.65)       # ...where the cut corner begins...
const PC := Vector2(-90.5, 94.65)         # ...where the Calle Real's front begins...
const PD := Vector2(-90.34, 88.52)        # ...and where the next house (real_1) begins
const GF := 3.45                          # the first floor's foot
const FLOOR := 2.95
const TOP := 12.3
const BAND0 := 2.72                       # the bank's band: its foot...
const BAND1 := 3.4                        # ...and its top
const GREEN := 0x1f6a4a                   # the band's green (as on the bank's other branch, tin_x11)
const POSTER := 0x2f8f55
const WHITE := 0xf0eee8
const ALU := 0xe6e6e2
const GLASS := 0x232e38
const BLIND := 0xdcd8cc
const REJA := 0x6a2f28
const K_BLUE := 0x1f5fa8                  # the kiosk
const K_DARK := 0x16305a
const K_YELLOW := 0xf2c230
const K_W := 1.8
const K_ALONG := 5.3                      # its middle along the cut corner, from the Teniente Infante's end...
const K_OUT := 1.95                       # ...and out from the wall
const POT_ALONG := 7.5
const POT_OUT := 1.55
# the columns of windows of the three upper floors: [middle along the face, width]
const TI_COLS: Array = [[1.9, 1.4], [5.6, 2.1], [9.35, 1.4]]
const CH_COLS: Array = [[2.5, 1.5], [6.6, 1.5]]
const CR_COLS: Array = [[1.6, 1.4], [4.5, 1.4]]
# the ground floor on the Teniente Infante
const PORTAL_END := 3.2                   # the dark granite of the flats' door
const PORTAL_X0 := 1.25                   # the flats' door
const PORTAL_X1 := 2.75
const REC0 := 4.4                         # the bank's doorway, set back
const REC1 := 7.9
const RECESS_DEEP := 1.0
const DOOR0 := 4.65                       # its glass door
const DOOR1 := 6.35
const CAJERO_X := 6.7
const CAJERO_W := 0.85
const GAP0 := 3.3                         # the gated recess past the bank, on the Calle Real: its mouth from here...
const GAP1 := 5.93                        # ...to here along that front, from the corner
const GAP_H := 2.45                       # how high its mouth is
const GAP_DEEP := 1.45                    # how far back it goes
const GACHA_X := 5.45                     # where the gumball machine stands in it: along that front...
const GACHA_Z := -0.22                    # ...and back from the wall's line (at the mouth: you play it from the street)
const GALV := 0x9a9d9f                    # the gate's galvanised steel
const WIRE := 0x86898c
const VEND_RED := 0xb8322a                # the drinks machine's red

var door: Vector2                         # before the bank's doorway, on the map
var cajero_spot: Vector2                  # the cash machine: where you stand at it, on the map...
var cajero_face := 0.0                    # ...which way you look there (a heading: atan2(x, z))...
var cajero_at: Vector3                    # ...and where its screen is, in the world
var seller_spot: Vector2                  # inside the kiosk, on the map: where its seller stands (Sistemas's figure)...
var seller_face := 0.0                    # ...looking out over the counter (a heading)
var seller_up := 0.16                     # ...and how high the kiosk's floor is over the pavement there
var buyer_spot: Vector2                   # before the counter, on the pavement
var kiosk_at: Vector2                     # the kiosk's middle, on the map
var pot_at: Vector2                       # the planter's
var saffron_spot: Vector2                 # where its hidden saffron flower grows (in the game's flowers, "id": "real_banco")
var windows := 0
var is_open := true                       # the office, within its hours (open_at); the cash machine is there all day
var _shut: Node3D                         # the shutter down over its glass door, out of hours
var gacha_at: Vector2                     # the gumball machine's place in the recess past the bank, in this place's frame (what spot() takes: gacha_sitios.gd)...
var gacha_face: Vector2                   # ...which way its slot looks, in that frame...
var gacha_spot: Vector2                   # ...the same place on the map...
var gacha_floor := 0.0                    # ...and how high the recess's floor is there, in the world
var leaves := 0                           # the leaves of its gate, folded open
var stacked := 0                          # the chairs piled in it
var _a: Vector2                           # the four corners of the fronts, in this frame
var _b: Vector2
var _c: Vector2
var _d: Vector2

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"ladrillo":         # the block's pressed red brick, as casas.gd's "brick_red"
			var pk: String = Tex.pick("brick_red")
			if pk == "":
				pk = "brick_wall_003@1.15"
			m = Tex.mat(pk, Color(0.96, 0.74, 0.68) if Tex.info(pk.get_slice("@", 0))["tint"] else Color.WHITE)
		"china":            # the grey pebble-dash of the stripes
			m = Tex.mat("granular_concrete", Color(0.66, 0.66, 0.64))
		"piedra":           # the bank's white stone, in courses
			m = _glow(Tex.mat("stone_tile_wall@3.6", Color(0.98, 0.97, 0.94)), 0.12)
		"granito":          # the dark polished granite of the flats' door
			var gm: StandardMaterial3D = Tex.mat("granular_concrete", Color(0.3, 0.31, 0.34))
			gm.roughness = 0.35
			m = gm
		"gris":             # the grey stone of the shut shop on the Calle Real
			m = Tex.mat("granite_tile_04@2.4", Color(0.78, 0.8, 0.78))
		"medianera":        # the walls on the neighbours' side
			m = Tex.mat("painted_plaster_wall", Color(0.8, 0.78, 0.74))
		"cristal":
			var cm := StandardMaterial3D.new()
			cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cm.albedo_color = Color(0.55, 0.68, 0.74, 0.3)
			cm.roughness = 0.25
			cm.metallic_specular = 0.4
			cm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = cm
		"pantalla":         # the cash machine's screen, lit
			var pm := StandardMaterial3D.new()
			pm.albedo_color = Color(0.14, 0.4, 0.3)
			pm.emission_enabled = true
			pm.emission = Color(0.2, 0.7, 0.45)
			pm.emission_energy_multiplier = 0.9
			m = pm
		"vitrina":          # the lit inside of the drinks machine, behind its glass
			var vm := StandardMaterial3D.new()
			vm.albedo_color = Color(0.9, 0.91, 0.88)
			vm.emission_enabled = true
			vm.emission = Color(1.0, 0.97, 0.88)
			vm.emission_energy_multiplier = 0.5
			m = vm
		"luz":
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(1.0, 0.98, 0.93)
			lm.emission_enabled = true
			lm.emission = Color(1.0, 0.97, 0.9)
			lm.emission_energy_multiplier = 1.4
			m = lm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (PB - PA).normalized()
	var out := Vector2(-u.y, u.x)
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(PA.x, 0.0, PA.y))
	level = 0.0
	var top := -1e9                       # the floor: the highest the pavement is along the three fronts
	var fronts: Array = [[PA, PB], [PB, PC], [PC, PD]]
	for f in fronts:
		var p: Vector2 = f[0]
		var q: Vector2 = f[1]
		var n := Vector2(-(q - p).normalized().y, (q - p).normalized().x)
		for k in range(5):
			top = maxf(top, MapData.height(p.lerp(q, (k + 0.5) / 5.0) + n * 0.45))
	level = top + 0.02
	transform.origin.y = level
	W.add_child(self)
	_a = _here(PA)
	_b = _here(PB)
	_c = _here(PC)
	_d = _here(PD)
	var ring: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		ring.append(_here(Vector2(float(raw[i]), float(raw[i + 1]))))
	# the walls that are not fronts (the neighbours' side, the yard's well): plain, to the eaves
	var skip: Array = []
	for i in range(ring.size()):
		var p: Vector2 = ring[i]
		var q: Vector2 = ring[(i + 1) % ring.size()]
		if _corner(p) and _corner(q):
			skip.append(i)
	ring_walls(ring, -1.5, TOP, "medianera", skip)
	_teniente()
	_chaflan()
	_real()
	_tejado(ring)
	_quiosco()
	_jardinera()
	home()
	_commit()
	_shut = Node3D.new()                 # (the office shut: a shutter of slats down before its glass door, in a node of its own)
	_shut.name = "Persiana"
	add_child(_shut)
	face(_a, _b)
	var sz := -RECESS_DEEP + 0.14
	box(DOOR0 - 0.03, 0.0, sz, DOOR1 - DOOR0 + 0.06, 2.4, 0.02, 0x8c8e90)
	var sy := 0.06
	while sy < 2.36:
		box(DOOR0 - 0.03, sy, sz + 0.02, DOOR1 - DOOR0 + 0.06, 0.014, 0.012, 0x74767a)
		sy += 0.09
	box(DOOR0 - 0.03, 0.0, sz + 0.02, DOOR1 - DOOR0 + 0.06, 0.05, 0.02, 0x5c5e62)
	home()
	_commit_merged(_shut)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(ring)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	door = spot((DOOR0 + DOOR1) / 2.0, 0.9)
	cajero_spot = spot(CAJERO_X + CAJERO_W / 2.0, 0.55)
	cajero_face = atan2(u.y, -u.x)                        # (into the wall: the frame's -z)
	cajero_at = transform * Vector3(CAJERO_X + CAJERO_W / 2.0, 1.56, -RECESS_DEEP + 0.1)
	set_open(open_at(0, 12.0))

## The office's hours (the common table approved by the user on 30 Nov 2026, relayed by Sistemas): Monday to Friday from
## 8:30 to 14:30 (day 0 Monday ... 6 Sunday). The cash machine in its doorway is there all day. In Modo Golismeo always open.
func open_at(day: int, hour: float) -> bool:
	if golismeo():
		return true
	return day >= 0 and day <= 4 and hour >= 8.5 and hour < 14.5

## shut: the shutter down before the glass door (the doorway's light stays on for the cash machine)
func set_open(on: bool) -> void:
	is_open = on
	if _shut != null:
		_shut.visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var want: bool = open_at(int(game.weekday), float(game.clock))
		if want != is_open:
			set_open(want)

## whether a spot of the frame is one of the fronts' four corners
func _corner(p: Vector2) -> bool:
	for q: Vector2 in [_a, _b, _c, _d]:
		if p.distance_to(q) < 0.35:
			return true
	return false

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## how high the pavement is under a spot of the wall being built (x along it, z out of it), over the floor
func _under(x: float, z: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0, z)
	return ground(p.x, p.z)

func _wall(x0: float, x1: float, y0: float, y1: float, holes: Array, key) -> void:
	masonry(x0, x1, y0, y1, holes, [], key, key)

## something of the bank's (its name and mark, its mark alone) standing on the wall being built
func _put(n: Node3D, at: Vector3, turn := 0.0) -> void:
	n.transform = _xf * Transform3D(Basis(Vector3.UP, turn), at)
	add_child(n)

# ---------------- the three upper floors of a front ----------------
## brick, a stripe of pebble-dash down each column of windows, the bands of the floors, the eaves
func _upper(ln: float, cols: Array, seed_n: int, dy := 0.0) -> void:
	var holes: Array = []
	var panels: Array = []
	for c in cols:
		var cx: float = c[0]
		var w: float = c[1]
		panels.append(Rect2(cx - w / 2.0, GF, w, TOP - GF))
		for k in range(3):
			holes.append(Rect2(cx - w / 2.0, GF + k * FLOOR + 0.95, w, 1.3))
	masonry(0.0, ln, GF, TOP, holes, panels, "ladrillo", "china")
	var n := 0
	for c in cols:
		for k in range(3):
			_ventana(c[0], GF + k * FLOOR + 0.95, c[1], (seed_n * 7 + n * 5) % 9)
			n += 1
	box(-0.06, GF - 0.04 + dy, 0.0, ln + 0.12, 0.3, 0.16, WHITE)                    # the slab over the ground floor
	for k in range(1, 3):                                                       # the thin band at each floor
		box(-0.03, GF + k * FLOOR - 0.1 + dy, 0.0, ln + 0.06, 0.16, 0.04, 0xb9b7b0)
	box(-0.3, TOP - 0.2 + dy, 0.0, ln + 0.6, 0.2, 0.34, WHITE)                      # the eaves

## a window in its hole: white frame of two or three leaves, the blind's box, the blind let down more or less
func _ventana(cx: float, y: float, w: float, how: int) -> void:
	windows += 1
	var x0 := cx - w / 2.0 + 0.012
	var x1 := cx + w / 2.0 - 0.012
	var y1 := y + 1.3 - 0.012
	var y0 := y + 0.012
	box(x0, y0, -0.27, x1 - x0, y1 - y0, 0.02, GLASS)
	for q in [[x0, y0, 0.05, y1 - y0], [x1 - 0.05, y0, 0.05, y1 - y0], [x0 + 0.05, y0, x1 - x0 - 0.1, 0.05]]:
		box(q[0], q[1], -0.235, q[2], q[3], 0.06, ALU)
	var leaves := 3 if w > 1.8 else 2
	for i in range(1, leaves):
		box(lerpf(x0, x1, float(i) / leaves) - 0.025, y0 + 0.05, -0.235, 0.05, y1 - y0 - 0.23, 0.06, ALU)
	box(x0, y1 - 0.18, -0.235, x1 - x0, 0.18, 0.1, ALU)                         # the blind's box
	var down: float = [0.0, 0.25, 0.5, 0.95, 0.35, 0.0, 0.7, 0.95, 0.15][how] * (y1 - y0 - 0.23)
	if down > 0.05:
		var by := y1 - 0.18 - down
		box(x0 + 0.05, by, -0.215, x1 - x0 - 0.1, down, 0.025, BLIND)
		var s := by + 0.03
		while s < y1 - 0.2:
			box(x0 + 0.05, s, -0.19, x1 - x0 - 0.1, 0.012, 0.012, 0xc4c0b4)
			s += 0.075
	box(cx - w / 2.0 - 0.05, y - 0.05, 0.0, w + 0.1, 0.05, 0.07, 0xb9b7b0)        # the sill

## an air conditioner's outdoor unit on its brackets
func _aire(x: float, y: float) -> void:
	box(x, y, 0.06, 0.8, 0.55, 0.3, 0xe4e2dc)
	box(x + 0.08, y + 0.07, 0.36, 0.44, 0.41, 0.012, 0x3a3c40)
	for bx in [x + 0.1, x + 0.66]:
		box(bx, y - 0.04, 0.0, 0.04, 0.04, 0.38, 0x8a8c8e)

## the bank's band over a stretch of ground floor, and (with `sign`) its name and mark on it
func _banda(x0: float, x1: float, at := -1.0, dy := 0.0) -> void:
	box(x0, BAND0 + dy, 0.0, x1 - x0, BAND1 - BAND0 - 2.0 * dy, 0.13, GREEN)
	box(x0, BAND0 - 0.035 - dy, 0.0, x1 - x0, 0.035, 0.15, 0xe9ece4)
	if at >= 0.0:
		_put(Brand.sign(0.46), Vector3(at, (BAND0 + BAND1) / 2.0, 0.145))

## a window of the bank: its hole is the wall's; dark glass, a grey frame, a green poster of the bank's behind it
func _escaparate(r: Rect2, words: Array) -> void:
	var a := r.position + Vector2(0.012, 0.012)
	var b := r.end - Vector2(0.012, 0.012)
	box(a.x, a.y, -0.3, b.x - a.x, b.y - a.y, 0.02, 0x1c2630)
	for q in [[a.x, a.y, 0.06, b.y - a.y], [b.x - 0.06, a.y, 0.06, b.y - a.y], [a.x + 0.06, a.y, b.x - a.x - 0.12, 0.06], [a.x + 0.06, b.y - 0.06, b.x - a.x - 0.12, 0.06]]:
		box(q[0], q[1], -0.26, q[2], q[3], 0.07, 0x55585c)
	box(r.position.x - 0.04, r.position.y - 0.06, 0.0, r.size.x + 0.08, 0.06, 0.06, 0xcfcdc6)
	var n := words.size()
	for i in range(n):
		var pw := minf(1.25, (b.x - a.x - 0.3) / n - 0.15)
		var px := lerpf(a.x, b.x, (i + 0.5) / n) - pw / 2.0
		var py := a.y + 0.16
		var ph := b.y - a.y - 0.32
		box(px, py, -0.25, pw, ph, 0.02, POSTER)
		box(px, py, -0.228, pw, 0.3, 0.012, 0xe9ece4)
		_put(Brand.mark(minf(pw * 0.62, ph * 0.5), Brand.YELLOW), Vector3(px + pw / 2.0, py + ph * 0.6, -0.215))
		_text(String(words[i]), Vector3(px + pw / 2.0, py + 0.15, -0.21), 40, GREEN, 0.0032)

# ---------------- the front on the Teniente Infante ----------------
func _teniente() -> void:
	var ln := face(_a, _b)
	_upper(ln, TI_COLS, 1)
	_aire(0.35, GF + 0.55)
	_aire(7.2, GF + FLOOR + 0.5)
	# the flats' door, in dark polished granite
	var pd := Rect2(PORTAL_X0, 0.0, PORTAL_X1 - PORTAL_X0, 2.55)
	_wall(0.0, PORTAL_END, -1.5, GF, [pd], "granito")
	box(pd.position.x + 0.012, 0.012, -0.3, pd.size.x - 0.024, pd.size.y - 0.024, 0.02, 0x1c2228)
	for q in [[pd.position.x + 0.012, 0.07], [pd.end.x - 0.082, 0.07], [pd.position.x + pd.size.x / 2.0 - 0.04, 0.08]]:
		box(q[0], 0.012, -0.27, q[1], pd.size.y - 0.024, 0.07, REJA)
	for y in [0.012, 0.95, 1.9, pd.size.y - 0.082]:
		box(pd.position.x + 0.082, y, -0.27, pd.size.x - 0.164, 0.07, 0.055, REJA)
	var bx := pd.position.x + 0.16                                             # its bars of iron
	while bx < pd.end.x - 0.14:
		if absf(bx - (pd.position.x + pd.size.x / 2.0)) > 0.07:
			box(bx, 0.082, -0.245, 0.02, pd.size.y - 0.164, 0.02, REJA)
		bx += 0.115
	box(pd.position.x + pd.size.x / 2.0 + 0.06, 1.05, -0.2, 0.03, 0.22, 0.05, 0xb89a4a)      # the handle
	box(pd.position.x - 0.1, -1.2, 0.0, pd.size.x + 0.2, 1.2, 0.3, 0x8a8a86)                 # its step
	box(pd.position.x - 0.32, 1.25, 0.0, 0.16, 0.3, 0.03, 0xb9bbbd)                          # the bells' plate
	box(0.5, 2.9, 0.0, 0.3, 0.38, 0.14, 0x9a9c98)                                           # a box of the wires
	# the bank: white stone either side of its doorway, the band over it
	var r0 := REC0
	var r1 := REC1
	_wall(PORTAL_END, r0, -1.5, GF, [], "piedra")
	_wall(r1, ln, -1.5, GF, [], "piedra")
	_wall(r0, r1, 2.6, GF, [], "piedra")
	_banda(PORTAL_END + 0.25, ln, (r0 + r1) / 2.0 + 0.35)
	var rd := RECESS_DEEP
	quad(Vector3(r0, 0, 0), Vector3(r0, 0, -rd), Vector3(r0, 2.6, -rd), Vector3(r0, 2.6, 0), "piedra", Vector3(1, 0, 0))
	quad(Vector3(r1, 0, -rd), Vector3(r1, 0, 0), Vector3(r1, 2.6, 0), Vector3(r1, 2.6, -rd), "piedra", Vector3(-1, 0, 0))
	quad(Vector3(r0, 2.6, -rd), Vector3(r1, 2.6, -rd), Vector3(r1, 2.6, 0), Vector3(r0, 2.6, 0), WHITE, Vector3(0, -1, 0))
	quad(Vector3(r0, 0, -rd), Vector3(r1, 0, -rd), Vector3(r1, 2.6, -rd), Vector3(r0, 2.6, -rd), 0x3a3d42, Vector3(0, 0, 1))
	box(r0, -1.2, -rd, r1 - r0, 1.2, rd + 0.3, 0x8a8a86)                         # its floor, and the step out to the pavement
	box((r0 + r1) / 2.0 - 0.5, 2.57, -0.6, 1.0, 0.018, 0.25, "luz")
	# the glass door at the back of it
	var d0 := DOOR0
	var d1 := DOOR1
	box(d0, 0.0, -rd + 0.012, d1 - d0, 2.3, 0.02, 0x1c2630)
	for q in [[d0, 0.06], [d1 - 0.06, 0.06], [(d0 + d1) / 2.0 - 0.03, 0.06]]:
		box(q[0], 0.0, -rd + 0.035, q[1], 2.3, 0.05, 0x55585c)
	box(d0, 2.3, -rd + 0.035, d1 - d0, 0.08, 0.05, 0x55585c)
	for hx in [(d0 + d1) / 2.0 - 0.12, (d0 + d1) / 2.0 + 0.09]:
		box(hx, 0.95, -rd + 0.085, 0.03, 0.4, 0.04, 0xc8cacc)
	_put(Brand.mark(0.34, 0xe9ece4), Vector3(lerpf(d0, d1, 0.27), 1.5, -rd + 0.05))
	_put(Brand.mark(0.34, 0xe9ece4), Vector3(lerpf(d0, d1, 0.73), 1.5, -rd + 0.05))
	_cajero(CAJERO_X, -rd)
	box(8.6, 0.95, 0.0, 0.42, 0.5, 0.04, 0x8a6a4a)                              # the meters' hatch
	plinth(PORTAL_END, r0 - 0.012, 0.12, 0.12, 0x9a9a96, 0.03, -1.5)
	plinth(r1 + 0.012, ln, 0.12, 0.12, 0x9a9a96, 0.03, -1.5)

## the cash machine on the wall at depth z: a green frame, the dark face with its lit screen, the keypad's shelf, the
## slots, a hood with its light. `cajero_spot`, `cajero_face` (build): where you stand at it; `cajero_at`: its screen.
func _cajero(x0: float, z: float) -> void:
	var w := CAJERO_W
	box(x0, 0.6, z, w, 1.4, 0.06, GREEN)
	box(x0 + 0.07, 0.67, z + 0.06, w - 0.14, 1.26, 0.03, 0x3a3c42)
	box(x0 + 0.07, 1.83, z + 0.09, w - 0.14, 0.1, 0.012, Brand.YELLOW)
	box(x0 + 0.16, 1.36, z + 0.09, 0.53, 0.4, 0.015, "pantalla")
	_text("Bienvenido", Vector3(x0 + w / 2.0, 1.62, z + 0.12), 30, 0xffffff, 0.0022)
	_text("Introduzca su tarjeta", Vector3(x0 + w / 2.0, 1.49, z + 0.12), 30, 0xffffff, 0.0011)
	for i in range(4):
		for sx in [x0 + 0.09, x0 + w - 0.14]:
			box(sx, 1.4 + i * 0.09, z + 0.09, 0.05, 0.045, 0.012, 0x9a9ca0)
	box(x0 + 0.1, 1.0, z + 0.09, w - 0.2, 0.05, 0.2, 0x55585e)
	for r in range(4):
		for c in range(3):
			box(x0 + 0.2 + c * 0.065, 1.05, z + 0.12 + r * 0.04, 0.045, 0.012, 0.028, 0xd2d4d6)
		box(x0 + 0.42, 1.05, z + 0.12 + r * 0.04, 0.07, 0.012, 0.028, [0xc0392b, 0xe0b020, 0x2e9a4a, 0x8a8c90][r])
	box(x0 + 0.5, 1.22, z + 0.09, 0.2, 0.022, 0.012, 0x101012)
	box(x0 + 0.5, 1.255, z + 0.09, 0.2, 0.012, 0.012, "luz")
	box(x0 + 0.14, 1.22, z + 0.09, 0.22, 0.014, 0.012, 0x101012)
	box(x0 + 0.12, 0.8, z + 0.09, w - 0.24, 0.07, 0.02, 0x121316)
	box(x0 - 0.04, 2.0, z, w + 0.08, 0.07, 0.32, GREEN)
	box(x0 + 0.1, 1.985, z + 0.1, w - 0.2, 0.015, 0.12, "luz")
	for sx in [x0 - 0.04, x0 + w + 0.01]:
		box(sx, 1.0, z, 0.03, 1.0, 0.28, 0x2c2e33)

# ---------------- the cut corner ----------------
func _chaflan() -> void:
	var ln := face(_b, _c)
	_upper(ln, CH_COLS, 2, -0.014)
	_aire(4.1, GF + 0.5)
	_aire(7.9, GF + FLOOR + 0.45)
	# the dish, on its arm
	bar(Vector3(8.05, GF + FLOOR + 1.6, 0.0), Vector3(8.05, GF + FLOOR + 1.75, 0.45), 0.03, 0.03, 0x9a9c9e)
	bar(Vector3(8.05, GF + FLOOR + 1.75, 0.45), Vector3(8.05, GF + FLOOR + 2.25, 0.45), 0.03, 0.03, 0x9a9c9e)
	var keep := _xf
	_xf = _xf * Transform3D(Basis(Vector3.RIGHT, PI / 2.0 - 0.45), Vector3(8.05, GF + FLOOR + 2.3, 0.52))
	ball(Vector3.ZERO, 0.34, 0xe6e6e2, 0.14, 12, 5)
	_xf = keep
	var w1 := Rect2(1.2, 0.75, 2.2, 1.8)
	var w2 := Rect2(4.6, 0.75, 3.8, 1.8)
	_wall(0.0, ln, -1.5, GF, [w1, w2], "piedra")
	_escaparate(w1, ["HIPOTECAS"])
	_escaparate(w2, ["PENSIONES", "SEGUROS"])
	box(w2.position.x + w2.size.x / 2.0 - 0.04, w2.position.y, -0.26, 0.08, w2.size.y, 0.08, 0x55585c)
	_banda(-0.07, ln + 0.07, 2.6, 0.014)
	plinth(0.0, ln, 0.12, 0.12, 0x9a9a96, 0.03, -1.5)

# ---------------- the front on the Calle Real ----------------
func _real() -> void:
	var ln := face(_c, _d)
	_upper(ln, CR_COLS, 3)
	_aire(2.65, GF + 0.5)
	_aire(2.65, GF + FLOOR + 0.5)
	var bank_end := 3.0
	var w1 := Rect2(0.55, 0.75, 1.9, 1.8)
	_wall(0.0, bank_end, -1.5, GF, [w1], "piedra")
	_escaparate(w1, ["AHORRO"])
	_banda(0.0, bank_end)
	plinth(0.0, bank_end, 0.12, 0.12, 0x9a9a96, 0.03, -1.5)
	# the bank's square sign, standing out at the corner
	box(-0.06, BAND0 - 0.1, 0.145, 0.12, 0.85, 0.85, GREEN)
	_put(Brand.mark(0.6, Brand.YELLOW), Vector3(0.075, BAND0 + 0.325, 0.57), PI / 2.0)
	_put(Brand.mark(0.6, Brand.YELLOW), Vector3(-0.075, BAND0 + 0.325, 0.57), -PI / 2.0)
	# the stretch past it: grey stone round a recess behind a gate of mesh (March 2013). The user, 30 Nov 2026: "Habrá abrir la
	# verja y poner lo que hay detrás, una máquina [expendedora], sillas amontonadas y un hueco, en el hueco podríamos poner
	# una maquina de gacha". Its floor is the street's at its mouth; it is looked into and played from the street, not walked into
	# (the block's wall of the map runs along the front)
	var fy := -9.0
	for k in range(5):
		fy = maxf(fy, _under(lerpf(GAP0, GAP1, k / 4.0), 0.35))
	fy += 0.02
	var sh := Rect2(GAP0, fy, GAP1 - GAP0, GAP_H)
	_wall(bank_end, ln, -1.5, GF, [sh], "gris")
	box(GAP0 - 0.1, sh.end.y, 0.0, sh.size.x + 0.2, 0.3, 0.05, 0x9a9c98)       # the band of steel over its mouth
	box(GAP0 - 0.05, -1.2, 0.0, sh.size.x + 0.1, 1.2 + fy, 0.05, 0x8a8a86)     # its sill
	_hueco(sh)
	var gp: Vector3 = _xf * Vector3(GACHA_X, 0.0, GACHA_Z)
	var gq: Vector3 = _xf.basis * Vector3(0, 0, 1)
	gacha_at = Vector2(gp.x, gp.z)
	gacha_face = Vector2(gq.x, gq.z)
	gacha_spot = spot(gp.x, gp.z)
	gacha_floor = level + fy

## the recess past the bank, behind the hole of the wall being built: its floor, its three walls and its ceiling (the
## hole is lined DEEP back already), a door at the back, a strip light, and what is kept in it: the drinks machine, the
## terrace's chairs in a pile, and a bare place at its mouth for the gumball machine (gacha_sitios.gd)
func _hueco(sh: Rect2) -> void:
	var x0 := sh.position.x
	var x1 := sh.end.x
	var y0 := sh.position.y
	var y1 := sh.end.y
	var zb := -GAP_DEEP
	var run := GAP_DEEP - DEEP
	box(x0, y0 - 0.2, zb, x1 - x0, 0.2, run, 0x7d7b75)                      # the floor
	box(x0, y1, zb, x1 - x0, 0.1, run, 0x47474a)                            # the ceiling
	box(x0 - 0.1, y0, zb, 0.1, y1 - y0, run, 0x8d897f)                      # the side walls
	box(x1, y0, zb, 0.1, y1 - y0, run, 0x8d897f)
	box(x0, y0, zb - 0.1, x1 - x0, y1 - y0, 0.1, 0x979186)                  # the back wall
	box(x0, y0, zb, x1 - x0, 0.14, 0.014, 0x6a6862)                         # its skirting
	# the door at the back, behind the chairs
	var d0 := x0 + 1.18
	box(d0 - 0.06, y0 + 0.14, zb, 0.96, 1.98, 0.03, 0x4f3a2a)
	box(d0, y0 + 0.14, zb + 0.03, 0.84, 1.9, 0.014, 0x7a5638)
	box(d0 + 0.7, y0 + 1.02, zb + 0.044, 0.07, 0.14, 0.02, 0x2a2a2c)
	box(d0 + 0.3, y0 + 1.5, zb + 0.044, 0.24, 0.16, 0.012, 0xd9d2bf)        # a card pinned to it
	box(x1 - 0.5, y0 + 1.25, zb, 0.3, 0.42, 0.09, 0x9a9c98)                 # the meters' box
	# the strip light
	var mid := (x0 + x1) / 2.0
	box(mid - 0.5, y1 - 0.05, -0.92, 1.0, 0.038, 0.09, 0xd9dbdc)
	box(mid - 0.46, y1 - 0.078, -0.895, 0.92, 0.028, 0.04, "luz")
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.95, 0.86)
	lamp.omni_range = 3.4
	lamp.light_energy = 0.3
	lamp.shadow_enabled = false
	lamp.position = _xf * Vector3(mid, y1 - 0.4, -0.8)
	add_child(lamp)
	# the gate, of three leaves of mesh hung from a rail: folded open, two against the south wall and one against the north
	box(x0 + 0.012, y1 - 0.082, -0.15, x1 - x0 - 0.024, 0.07, 0.05, GALV)
	box(x0 + 0.012, y0, -0.145, x1 - x0 - 0.024, 0.018, 0.04, 0x6f7276)
	_hoja(x0 + 0.03, -1.0, -0.14, y0 + 0.03, y1 - 0.1)
	_hoja(x0 + 0.075, -1.02, -0.16, y0 + 0.03, y1 - 0.1)
	_hoja(x1 - 0.045, -1.0, -0.14, y0 + 0.03, y1 - 0.1)
	box(x0 + 0.1, y0 + 1.05, -1.0, 0.03, 0.09, 0.06, 0x55585c)              # the lock of the leaves, hanging open
	_expendedora(x0 + 0.2, y0, -0.5)
	_sillas(x0 + 1.72, y0, -0.95, 10)

## a leaf of the gate, folded back: standing in the plane x of the wall being built, from z0 to z1 (z0 the deeper end)
func _hoja(x: float, z0: float, z1: float, y0: float, y1: float) -> void:
	var t := 0.03
	box(x - 0.009, y0, z0, t, y1 - y0, t, GALV)
	box(x - 0.009, y0, z1 - t, t, y1 - y0, t, GALV)
	box(x - 0.009, y0, z0 + t, t, t, z1 - z0 - 2.0 * t, GALV)
	box(x - 0.009, y1 - t, z0 + t, t, t, z1 - z0 - 2.0 * t, GALV)
	var z := z0 + t + 0.05
	while z < z1 - t - 0.02:              # the mesh: its upright wires...
		box(x - 0.0025, y0 + t, z - 0.0025, 0.005, y1 - y0 - 2.0 * t, 0.005, WIRE)
		z += 0.055
	var y := y0 + t + 0.05
	while y < y1 - t - 0.02:              # ...and the ones across, on their other side
		box(x + 0.0095, y - 0.0025, z0 + t, 0.005, 0.005, z1 - z0 - 2.0 * t, WIRE)
		y += 0.055
	leaves += 1

## the drinks machine (no brand's: a red head with a word, cans and packets behind its glass, the coins' side, the
## tray below): its south side at x, standing on the floor y, its front at z
func _expendedora(x: float, y: float, z: float) -> void:
	var w := 0.86
	var d := 0.76
	var h := 1.83
	for fx in [x + 0.03, x + w - 0.09]:
		for fz in [z - 0.1, z - d + 0.04]:
			box(fx, y, fz, 0.06, 0.04, 0.06, 0x2a2a2c)
	box(x, y + 0.04, z - d, w, h - 0.04, d, 0xd9dbdc)
	box(x + w, y + 0.95, z - d + 0.06, 0.012, 0.3, d - 0.12, VEND_RED)       # a red band round its side
	# its head, lit, with its word
	box(x + 0.03, y + h - 0.25, z, w - 0.06, 0.2, 0.014, VEND_RED)
	_text("REFRESCOS", Vector3(x + w / 2.0, y + h - 0.15, z + 0.02), 44, 0xffffff, 0.0026)
	# behind its glass: five shelves of cans and packets
	var gx := x + 0.05
	var gw := 0.52
	var gy := y + 0.52
	var gh := 1.0
	box(gx, gy, z, gw, gh, 0.012, "vitrina")
	var tins: Array = [0xc8281e, 0xe8b93a, 0x2f7a4a, 0x1f5fa8, 0xe07a2a, 0x7a3a8a, 0xf0eee8]
	for r in range(5):
		var sy := gy + 0.03 + r * 0.195
		box(gx, sy, z + 0.012, gw, 0.014, 0.016, 0x55585c)
		for c in range(6):
			var tall := 0.115 if r < 2 else (0.14 if (r + c) % 2 == 0 else 0.1)
			box(gx + 0.03 + c * 0.082, sy + 0.014, z + 0.012, 0.055, tall, 0.013, int(tins[(r * 3 + c * 2) % tins.size()]))
	box(gx - 0.02, gy - 0.02, z, 0.02, gh + 0.04, 0.05, 0x3a3d42)            # the glass's frame...
	box(gx + gw, gy - 0.02, z, 0.02, gh + 0.04, 0.05, 0x3a3d42)
	box(gx, gy - 0.02, z, gw, 0.02, 0.05, 0x3a3d42)
	box(gx, gy + gh, z, gw, 0.02, 0.05, 0x3a3d42)
	box(gx, gy, z + 0.034, gw, gh, 0.006, "cristal")                        # ...and the glass
	# the coins' side
	var cx := x + 0.62
	box(cx, gy - 0.02, z, 0.2, gh + 0.04, 0.012, 0x2e3136)
	box(cx + 0.03, gy + 0.8, z + 0.012, 0.14, 0.055, 0.008, "pantalla")
	box(cx + 0.04, gy + 0.52, z + 0.012, 0.12, 0.17, 0.01, 0x8a8d90)
	for r in range(4):
		for c in range(3):
			box(cx + 0.05 + c * 0.036, gy + 0.535 + r * 0.039, z + 0.022, 0.024, 0.026, 0.006, 0xd9dbdc)
	box(cx + 0.085, gy + 0.38, z + 0.012, 0.03, 0.075, 0.008, 0x15171a)     # where the coins go...
	box(cx + 0.05, gy + 0.14, z + 0.012, 0.1, 0.07, 0.014, 0x8a8d90)        # ...and where the change falls
	# the tray the can falls into
	box(x + 0.08, y + 0.16, z, 0.5, 0.24, 0.014, 0x2e3136)
	box(x + 0.1, y + 0.2, z + 0.014, 0.46, 0.15, 0.008, 0x55585c)
	_text("24 H", Vector3(cx + 0.1, y + 0.3, z + 0.02), 40, 0x3a3d42, 0.0024)

## the terrace's chairs in a pile (the town's own chair, props.gd's sizes and greys; these are not props): n of them one
## on another, each a little further south than the one under it; the pile's foot at x, on the floor y, its middle at z
func _sillas(x: float, y: float, z: float, n: int) -> void:
	for k in range(n):
		var dx := -0.03 * k
		var dy := 0.075 * k
		var tone: int = 0x8b9096 if k % 2 == 0 else 0x777c83
		box(x - 0.21 + dx, y + 0.43 + dy, z - 0.2, 0.42, 0.04, 0.4, tone)
		box(x + 0.19 + dx, y + 0.47 + dy, z - 0.21, 0.024, 0.36, 0.42, tone)
		for lx in [-0.18, 0.18]:
			for lz in [-0.17, 0.17]:
				box(x + lx + dx - 0.012, y + dy, z + lz - 0.012, 0.024, 0.43, 0.024, 0x5c6168)
		stacked += 1

# ---------------- the roof ----------------
## low and of tiles, falling to every side from a point over the middle
func _tejado(ring: Array) -> void:
	home()
	var hull: PackedVector2Array = Geometry2D.convex_hull(PackedVector2Array(ring))
	var mid := Vector2.ZERO
	for i in range(hull.size() - 1):
		mid += hull[i]
	mid /= float(hull.size() - 1)
	var apex := Vector3(mid.x, TOP + 1.5, mid.y)
	for i in range(hull.size() - 1):
		var p: Vector2 = hull[i] + (hull[i] - mid).normalized() * 0.3
		var q: Vector2 = hull[i + 1] + (hull[i + 1] - mid).normalized() * 0.3
		roof([Vector3(p.x, TOP - 0.02, p.y), Vector3(q.x, TOP - 0.02, q.y), apex])

# ---------------- the kiosk ----------------
## Before the cut corner, its counter looking out from it. In its own frame: x across its front, z out of it, y from
## the pavement there.
func _quiosco() -> void:
	var dc := (_c - _b).normalized()
	var n := Vector2(-dc.y, dc.x)
	var mid: Vector2 = _b + dc * K_ALONG + n * K_OUT
	var h := K_W / 2.0
	home()
	var g := ground(mid.x, mid.y)
	var d := Vector2(n.y, -n.x)                                                 # (the front's own run: its +z is n)
	var fa: Vector2 = mid + n * h - d * h
	face(fa, fa + d * K_W, g)
	var w := K_W
	box(-0.04, -0.3, -w - 0.04, w + 0.08, 0.44, w + 0.08, K_DARK)               # its foot
	box(0.06, 0.14, -w + 0.06, w - 0.12, 0.02, w - 0.12, 0x6a6c70)               # its floor
	box(-0.04, 2.2, -w - 0.04, w + 0.08, 0.3, w + 0.08, K_BLUE)                  # the band round its top, in one piece
	box(-0.052, 2.18, -w - 0.052, w + 0.104, 0.02, w + 0.104, K_YELLOW)
	# the lower half: blue, a yellow panel on each side
	for s in range(4):
		_k_side(mid, n, s)
	# the roof: a band of the name all round, a low hip
	var y := 2.2
	var o := 0.22
	var a := Vector3(-o, y + 0.36, o)
	var b := Vector3(w + o, y + 0.36, o)
	var c := Vector3(w + o, y + 0.36, -w - o)
	var e := Vector3(-o, y + 0.36, -w - o)
	var t := Vector3(w / 2.0, y + 0.8, -w / 2.0)
	face(fa, fa + d * K_W, g)
	box(-o, y + 0.3, -w - o, w + 2.0 * o, 0.06, w + 2.0 * o, K_DARK)
	for q in [[a, b], [b, c], [c, e], [e, a]]:
		var qa: Vector3 = q[0]
		var qb: Vector3 = q[1]
		var up: Vector3 = (qb - qa).cross(t - qa).normalized()
		tri(qa, qb, t, 0x2466b2, up if up.y > 0.0 else -up)
	pieces += 4
	drum(t - Vector3(0, 0.06, 0), 0.07, 0.03, 0.14, K_DARK, 8)
	# what it keeps inside: a shelf under the counter's window, the stool's place is the seller's
	box(0.12, 0.16, -0.5, w - 0.24, 0.8, 0.38, 0x8a7a5a)
	box(0.12, 0.96, -0.5, w - 0.24, 0.03, 0.4, 0xb9a074)
	home()
	solid(Vector3(mid.x, g + 1.3, mid.y), Vector3(K_W + 0.1, 2.9, K_W + 0.1), atan2(-d.y, d.x))
	_saffron(_b + dc * K_ALONG + n * 0.45)
	kiosk_at = spot(mid.x, mid.y)
	var back: Vector2 = mid - n * 0.3
	seller_spot = spot(back.x, back.y)
	var front: Vector2 = mid + n * (h + 0.75)
	buyer_spot = spot(front.x, front.y)
	var nm: Vector2 = (buyer_spot - kiosk_at).normalized()
	seller_face = atan2(nm.x, nm.y)

## one side of the kiosk (0 the front with its counter, 1 its right, 2 the back with its door, 3 its left)
func _k_side(mid: Vector2, n: Vector2, s: int) -> void:
	var h := K_W / 2.0
	var w := K_W
	var out: Vector2 = n.rotated(-s * PI / 2.0)
	var run := Vector2(out.y, -out.x)
	var fa: Vector2 = mid + out * h - run * h
	home()
	var g := ground(mid.x, mid.y)
	face(fa, fa + run * w, g)
	var y0 := 0.14
	var y1 := 1.02                          # where the glass begins
	var y2 := 2.2
	var e := 0.0 if s % 2 == 0 else 0.05                                        # (the sides stand between the front and the back)
	box(e, y0, -0.05, w - 2.0 * e, y1 - y0, 0.05, K_BLUE)
	if s % 2 == 0:                           # the corner posts
		for x in [0.0, w - 0.06]:
			box(x, y1, -0.06, 0.06, y2 - 0.02 - y1, 0.06, K_BLUE)
	_text("DOCE", Vector3(w / 2.0, y2 + 0.16, 0.055), 72, 0xffffff, 0.0031)
	if s == 2:                               # the back: the seller's door, a small window in it
		box(0.06, y1, -0.05, w - 0.12, y2 - 0.02 - y1, 0.05, K_BLUE)
		box(0.25, y0 + 0.04, 0.0, 0.8, y2 - y0 - 0.1, 0.014, 0x2a6ab4)
		box(0.4, 1.3, 0.014, 0.5, 0.5, 0.012, 0x9ab4c4)
		box(0.95, 1.05, 0.014, 0.04, 0.14, 0.04, 0xc8cacc)
		return
	quad(Vector3(0.06, y1, -0.03), Vector3(w - 0.06, y1, -0.03), Vector3(w - 0.06, y2 - 0.02, -0.03), Vector3(0.06, y2 - 0.02, -0.03), "cristal", Vector3(0, 0, 1))
	pieces += 1
	# the yellow panel of the coupons
	box(0.12, y0 + 0.08, 0.0, w - 0.24, y1 - y0 - 0.16, 0.014, K_YELLOW)
	if s == 0:                               # the counter: its little window, its shelf
		box(0.38, y1 - 0.04, 0.0, w - 0.76, 0.04, 0.24, 0x9a9c9e)
		for x in [0.38, w - 0.42]:
			box(x, y1, -0.02, 0.04, 0.92, 0.04, 0x9a9c9e)                           # (tall: the seller's face shows clear in it, 1.3 to 1.9 m up)
		box(0.38, y1 + 0.92, -0.02, w - 0.76, 0.04, 0.04, 0x9a9c9e)
		_text("CUPÓN DIARIO", Vector3(w / 2.0, 0.72, 0.028), 48, K_DARK, 0.0027)
		_text("HOY TOCA", Vector3(w / 2.0, 0.44, 0.028), 64, 0xc0392b, 0.0031)
		box(0.1, y1 + 0.75, -0.02, 0.26, 0.34, 0.012, 0xf4f2ec)                   # the day's number, on a card
		_text("Nº", Vector3(0.23, y1 + 0.92, 0.006), 40, K_DARK, 0.0022)
	else:
		_text("DOCE", Vector3(w / 2.0, 0.7, 0.028), 96, K_DARK, 0.0036)
		_text("SORTEO DE HOY" if s == 1 else "TODOS LOS DÍAS", Vector3(w / 2.0, 0.4, 0.028), 40, 0xc0392b, 0.0026)
	if s == 1:                               # the box on its right side
		box(w - 0.5, 0.24, 0.014, 0.36, 0.46, 0.26, 0x2a6ab4)
		box(w - 0.5, 0.7, 0.014, 0.36, 0.03, 0.28, K_DARK)

# ---------------- the planter beside it ----------------
## a wide dark bowl on its foot, a round bush in it
func _jardinera() -> void:
	var dc := (_c - _b).normalized()
	var n := Vector2(-dc.y, dc.x)
	var mid: Vector2 = _b + dc * POT_ALONG + n * POT_OUT
	home()
	var g := ground(mid.x, mid.y)
	var foot := Vector3(mid.x, g, mid.y)
	drum(foot - Vector3(0, 0.3, 0), 0.3, 0.24, 0.5, 0x34363a, 12)
	drum(foot + Vector3(0, 0.17, 0), 0.26, 0.62, 0.38, 0x3a3c40, 14)
	drum(foot + Vector3(0, 0.5, 0), 0.62, 0.66, 0.08, 0x44464a, 14)
	drum(foot + Vector3(0, 0.52, 0), 0.56, 0.56, 0.075, 0x4a3a2a, 12)
	ball(foot + Vector3(0, 1.0, 0), 0.52, 0x2f5a2c, 0.95, 10, 6)
	ball(foot + Vector3(0.2, 1.3, 0.1), 0.34, 0x356632, 1.0, 8, 5)
	ball(foot + Vector3(-0.22, 1.22, -0.12), 0.3, 0x2a5228, 1.0, 8, 5)
	pieces += 7
	solid(Vector3(mid.x, g + 0.6, mid.y), Vector3(1.1, 1.6, 1.1))
	pot_at = spot(mid.x, mid.y)

## A saffron flower hidden behind the kiosk, in the gap between its back and the bank's wall, a tuft of dry grass by it
## (the user, 29 November 2026: "2. Si"). The flower is the game's to take away; it counts once a game, as the other
## hidden ones. `at`: in this frame.
func _saffron(at: Vector2) -> void:
	home()
	var g := ground(at.x, at.y)
	ball(Vector3(at.x + 0.2, g + 0.05, at.y - 0.08), 0.15, 0x9a8a55, 0.55, 7, 4)
	pieces += 1
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = Vector3(at.x, g - 0.06, at.y)
	add_child(flower)
	saffron_spot = spot(at.x, at.y)
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "real_banco", "hidden": true})      # (hidden: Sistemas keeps count of these)
