extends "res://scripts/obra.gd"
## The beer hall of the corner of the pedestrian Calle Real with the Calle del Teniente Infante, east side, with its
## awning and its terrace: "La Antigua Joya" (the user, 29 and 30 November 2026: "La Antigua Joya en vez de La Antigua
## Perla"; "Visto bueno. Vamos con La Antigua Joya"). The third piece of the pedestrian Calle Real, after the bank's
## corner (real_banco.gd) and the way in (real_entrada.gd). Texturas's house tinf_11 (Catastro 4291714VJ5649S), handed
## over to be built by hand.
##
## Three floors of peach render over a plinth of grey granite, a brick cornice, a low roof of tiles. On the Teniente
## Infante (Street View of November 2024), from the corner: a window of smoked glass with the name over it in dark
## letters under three brass lamps, a square board with the house's mark (a cut gem: our own, the real one has
## another) and "CERVECERÍA", a second window, a small barred one and, at the east end, the flats' door behind its
## curtain; above, four iron balconies and five small windows, an air conditioner. On the Calle Real (the door and its
## boards from March 2013, the last time a camera went in; the awning and the tables from November 2024, seen from
## the crossing): a window, the door between two black boards with the name down them in gold, another window; over
## them a dark grey awning in two lengths, and under it the terrace -- a row of tables against the wall, a chair at
## each end of each, the door left clear. The tables and chairs are the town's own (props.gd lays them out, they
## break, Sistemas's neighbours come to them): `tables`, `chairs`, `gente`.
## No room inside and no hours: its glass is dark. Nothing of it lights the street (no real lights).
##
## The floor (y = 0) is the Calle Real's at the door. The street falls from there: a third of a metre to the corner and
## as much again along the Teniente Infante, so the plinth runs level on the Calle Real and falls with the pavement on
## the Teniente Infante, and the flats' door starts at its own ground.
## Frame: origin at the corner, +x along the Teniente Infante eastwards, +z out of that front (south).
## Measured: referencias/calle_real/LEEME.md.

const HOUSE := "tinf_11"
const NAME := "LA ANTIGUA JOYA"
const KIND := "CERVECERÍA"
const PA := Vector2(-84.54, 98.31)        # the corner
const PB := Vector2(-69.77, 96.06)        # the east end of the front on the Teniente Infante
const PC := Vector2(-84.81, 84.51)        # the north end of the front on the Calle Real
const GF := 3.35                          # the first floor's foot
const F2 := 6.3                           # the second's
const TOP := 9.3
const SILL := 0.9                         # the big windows: their sill...
const HEAD := 2.45                        # ...and their head
const SOCLE := 0.75                       # the plinth's top at the corner and along the Calle Real
const SOCLE_UP := 0.97                    # ...and how high it stands over the pavement along the Teniente Infante
const DOOR_C0 := 6.6                      # the door on the Calle Real: from the corner, northwards
const DOOR_C1 := 7.9
const AWN: Array = [[2.2, 7.05], [7.15, 12.0]]      # the awning's two lengths (from the corner)
const AWN_OUT := 2.0                      # how far out it comes (the real one about three: the game's street is narrower)
const AWN_Y0 := 3.08                      # its canvas at the wall...
const AWN_Y1 := 2.74                      # ...and at its front bar
const VAL := 0.18                         # its valance
const TABLES: Array = [3.2, 5.3, 9.2, 11.3]         # the tables (from the corner)
const TABLE_OUT := 0.8                    # their middles, out from the wall
const SEAT := 0.72                        # each chair, from its table's middle
const TI_BAL: Array = [1.85, 6.6, 9.4, 12.9]        # the balconies on the Teniente Infante (from the corner)...
const TI_WIN: Array = [1.85, 4.2, 6.6, 9.4, 12.9]   # ...and the windows over them
const CR_BAL: Array = [3.8, 7.25, 10.7]             # the balconies on the Calle Real (from the corner)
const EAVE := 0.42
const LETTERS := 0x3a2a20                 # the name on the wall
const SMOKED := 0x15191d                  # the windows' dark glass
const DARK := 0x26262a
const WOOD := 0x33221a
const FRAME := 0x4a3426                   # the upper windows' brown frames
const GLASS := 0x232e38
const BLIND := 0xe6dfcc
const SLAB := 0xb5aea2
const GREY := 0x9a9a98
const ALU := 0xb9bbbd
const LONA := 0x4b4d52                    # the awning's canvas
const BLACK := 0x151515
const BOARD := 0x23394a                   # the square board's blue-grey
const GOLD := 0xd9b65a
const GOLD_D := 0xa9822f
const GOLD_L := 0xf0dc9a
const BRASS := 0xb89a4a
const CREAM := 0xe8e4da
const CURTAIN := 0xcbbfa6
const CURTAIN_D := 0xb6a98e

var door: Vector2                         # before its door on the Calle Real, on the map
var terrace_mid: Vector2                  # the middle of its row of tables, on the map
var tables: Array = []                    # where its tables stand (Vector2, on the map)...
var chairs: Array = []                    # ...its chairs: [where, the heading each faces]...
var gente: Array = []                     # ...and where its customers come to stand
var awning: Array = []                    # each length: [one end of its outer edge, the other (on the map), how high its lowest edge is (the world's y)]
var is_open := true                       # within its hours (open_at): the awning out and the lamps over its name lit
var _out: Node3D                          # the awning's canvas, its bar, its valance and its arms: out when open, wound up when shut
var bare: Rect2                           # where no random furniture comes: under its awning
var balconies := 0
var windows := 0
var foot_gap := 0.0                       # how far under its own ground the flats' door starts (the self-test)
var sills: Array = []                     # how high over the ground each low window's sill is (the self-test)
var _a: Vector2                           # the three corners of the fronts, in this frame
var _b: Vector2
var _c: Vector2

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"pared":            # the peach render of its walls
			m = Tex.mat("painted_plaster_wall", Color(1.0, 0.8, 0.6))
		"zocalo":           # the grey granite of its plinth
			m = Tex.mat("granite_tile_04@2.4", Color(0.74, 0.75, 0.74))
		"medianera":        # the walls on the neighbours' side and on the yard
			m = Tex.mat("painted_plaster_wall", Color(0.82, 0.74, 0.64))
		"luz":              # a lamp's bulb
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(1.0, 0.95, 0.8)
			lm.emission_enabled = true
			lm.emission = Color(1.0, 0.9, 0.65)
			lm.emission_energy_multiplier = 1.3
			m = lm
		"farol":            # a lantern's glass
			var fm := StandardMaterial3D.new()
			fm.albedo_color = Color(0.95, 0.88, 0.66)
			fm.emission_enabled = true
			fm.emission = Color(1.0, 0.85, 0.55)
			fm.emission_energy_multiplier = 0.7
			m = fm
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (PB - PA).normalized()
	var out := Vector2(-u.y, u.x)
	var north := (PC - PA).normalized()                  # along the Calle Real's front, from the corner
	var west := Vector2(north.y, -north.x)               # out of it
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(PA.x, 0.0, PA.y))
	var dm: Vector2 = PA + north * ((DOOR_C0 + DOOR_C1) / 2.0)
	level = MapData.height(dm + west * 0.45) + 0.02      # the floor: the street's at the door
	transform.origin.y = level
	W.add_child(self)
	_a = _here(PA)
	_b = _here(PB)
	_c = _here(PC)
	var ring: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	for i in range(0, raw.size(), 2):
		ring.append(_here(Vector2(float(raw[i]), float(raw[i + 1]))))
	var skip: Array = []                                 # the walls that are not fronts: plain, to under the roof
	for i in range(ring.size()):
		if _corner(ring[i]) and _corner(ring[(i + 1) % ring.size()]):
			skip.append(i)
	ring_walls(ring, -1.5, TOP - 0.03, "medianera", skip)
	_teniente()
	_real()
	_toldo(false)
	_tejado(ring)
	home()
	_commit()
	_out = Node3D.new()                  # (what of the awning is only there when it is out)
	_out.name = "ToldoFuera"
	add_child(_out)
	_toldo(true)
	home()
	_commit_merged(_out)
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(ring)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	door = dm + west * 0.9
	_terraza(north, west)
	set_open(open_at(0, 12.0))

## whether a spot of the frame is one of the fronts' three corners
func _corner(p: Vector2) -> bool:
	for q: Vector2 in [_a, _b, _c]:
		if p.distance_to(q) < 0.35:
			return true
	return false

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## how high the street is under a spot of the wall being built (x along it, z out of it), over the floor
func _under(x: float, z: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0, z)
	return ground(p.x, p.z)

# ---------------- what both fronts have ----------------
## a window or a balcony's door in its hole: brown frame of two leaves, the blind's box, the blind let down some
func _hueco(r: Rect2, how: int) -> void:
	windows += 1
	var a := r.position + Vector2(0.012, 0.012)
	var b := r.end - Vector2(0.012, 0.012)
	box(a.x, a.y, -0.27, b.x - a.x, b.y - a.y, 0.02, GLASS)
	for q in [[a.x, a.y, 0.06, b.y - a.y], [b.x - 0.06, a.y, 0.06, b.y - a.y], [a.x + 0.06, a.y, b.x - a.x - 0.12, 0.06]]:
		box(q[0], q[1], -0.235, q[2], q[3], 0.06, FRAME)
	box((a.x + b.x) / 2.0 - 0.025, a.y + 0.06, -0.235, 0.05, b.y - a.y - 0.24, 0.06, FRAME)
	box(a.x, b.y - 0.18, -0.235, b.x - a.x, 0.18, 0.1, FRAME)                    # the blind's box
	var down: float = [0.3, 0.95, 0.55, 0.15, 0.8, 0.4, 0.95, 0.65, 0.25][how % 9] * (b.y - a.y - 0.24)
	var by := b.y - 0.18 - down
	box(a.x + 0.06, by, -0.215, b.x - a.x - 0.12, down, 0.025, BLIND)
	var s := by + 0.03
	while s < b.y - 0.2:
		box(a.x + 0.06, s, -0.19, b.x - a.x - 0.12, 0.012, 0.012, 0xcfc7b2)
		s += 0.075

## a balcony at the first floor: its slab, its iron railing, its door; `pots`: how many plants stand on it
func _balcon(cx: float, how: int, pots := 0) -> void:
	balconies += 1
	var w := 1.6
	var x0 := cx - w / 2.0
	var x1 := cx + w / 2.0
	var z := 0.47
	box(x0, GF - 0.11, 0.0, w, 0.11, 0.5, SLAB)
	box(x0 + 0.05, GF - 0.17, 0.0, w - 0.1, 0.06, 0.4, 0xa39c90)
	var y0 := GF + 0.07
	var y1 := GF + 0.98
	for q in [[Vector3(x0 + 0.02, 0, 0.0), Vector3(x0 + 0.02, 0, z)], [Vector3(x0 + 0.02, 0, z), Vector3(x1 - 0.02, 0, z)], [Vector3(x1 - 0.02, 0, z), Vector3(x1 - 0.02, 0, 0.0)]]:
		var p: Vector3 = q[0]
		var r: Vector3 = q[1]
		bar(p + Vector3(0, y1, 0), r + Vector3(0, y1, 0), 0.035, 0.025, IRON)
		bar(p + Vector3(0, y0, 0), r + Vector3(0, y0, 0), 0.03, 0.02, IRON)
	var n := int((w - 0.04) / 0.115)
	for k in range(n + 1):
		box(lerpf(x0 + 0.02, x1 - 0.02, float(k) / n) - 0.007, y0, z - 0.007, 0.014, y1 - y0, 0.014, IRON)
	for sx in [x0 + 0.02, x1 - 0.02]:
		for k in range(1, 4):
			box(sx - 0.007, y0, z * k / 4.0 - 0.007, 0.014, y1 - y0, 0.014, IRON)
	_hueco(Rect2(cx - 0.5, GF, 1.0, 2.2), how)
	for k in range(pots):
		var px := x0 + 0.28 + k * 0.42
		drum(Vector3(px, GF, 0.3), 0.09, 0.12, 0.2, 0xa8623f, 8)
		ball(Vector3(px, GF + 0.36, 0.3), 0.17, 0x4f7a3a if k % 2 == 0 else 0x5f8a44, 0.9, 8, 5)

## a small window of the top floor, and its sill
func _alta(cx: float, how: int) -> void:
	_hueco(Rect2(cx - 0.5, F2 + 1.0, 1.0, 1.1), how)
	box(cx - 0.56, F2 + 0.95, 0.0, 1.12, 0.05, 0.07, SLAB)

## a window of smoked glass in a dark frame, the name on it in gold over the house's mark; its sill of grey stone
func _ventanal(r: Rect2) -> void:
	var a := r.position + Vector2(0.012, 0.012)
	var b := r.end - Vector2(0.012, 0.012)
	box(a.x, a.y, -0.3, b.x - a.x, b.y - a.y, 0.02, SMOKED)
	for q in [[a.x, a.y, 0.07, b.y - a.y], [b.x - 0.07, a.y, 0.07, b.y - a.y], [a.x + 0.07, a.y, b.x - a.x - 0.14, 0.07], [a.x + 0.07, b.y - 0.07, b.x - a.x - 0.14, 0.07]]:
		box(q[0], q[1], -0.26, q[2], q[3], 0.07, DARK)
	box(r.position.x - 0.05, r.position.y - 0.07, 0.0, r.size.x + 0.1, 0.07, 0.07, GREY)
	var cx := (a.x + b.x) / 2.0
	_text(NAME, Vector3(cx, b.y - 0.36, -0.265), 34, GOLD, 0.0036)
	_text(KIND, Vector3(cx, b.y - 0.55, -0.265), 22, GOLD, 0.0036)
	_gema(cx, a.y + 0.52, 0.36, -0.265)
	sills.append(r.position.y - _under((r.position.x + r.end.x) / 2.0, 0.4))

## the house's mark: a cut gem seen from its side, in three golds (flat, on the plane z)
func _gema(cx: float, cy: float, s: float, z: float) -> void:
	pieces += 1
	var yb := cy + 0.1 * s
	var yt := cy + 0.36 * s
	var bs: Array = [Vector3(cx - 0.5 * s, yb, z), Vector3(cx - 0.18 * s, yb, z), Vector3(cx + 0.18 * s, yb, z), Vector3(cx + 0.5 * s, yb, z)]
	var ts: Array = [Vector3(cx - 0.3 * s, yt, z), Vector3(cx, yt, z), Vector3(cx + 0.3 * s, yt, z)]
	var tip := Vector3(cx, cy - 0.5 * s, z)
	var n := Vector3(0, 0, 1)
	tri(bs[0], bs[1], ts[0], GOLD_L, n)
	tri(bs[1], ts[1], ts[0], GOLD, n)
	tri(bs[1], bs[2], ts[1], GOLD_L, n)
	tri(bs[2], ts[2], ts[1], GOLD, n)
	tri(bs[2], bs[3], ts[2], GOLD_D, n)
	tri(bs[0], bs[1], tip, GOLD, n)
	tri(bs[1], bs[2], tip, GOLD_L, n)
	tri(bs[2], bs[3], tip, GOLD_D, n)

## an air conditioner's outdoor unit on its brackets
func _aire(x: float, y: float) -> void:
	box(x, y, 0.06, 0.8, 0.55, 0.3, 0xe4e2dc)
	box(x + 0.08, y + 0.07, 0.36, 0.44, 0.41, 0.012, 0x3a3c40)
	for bx in [x + 0.1, x + 0.66]:
		box(bx, y - 0.04, 0.0, 0.04, 0.04, 0.38, 0x8a8c8e)

## a brass lamp on a goose neck, looking down at the wall under it
func _foco(x: float, y: float) -> void:
	box(x - 0.035, y - 0.035, 0.0, 0.07, 0.07, 0.015, BRASS)
	bar(Vector3(x, y, 0.0), Vector3(x, y + 0.09, 0.22), 0.018, 0.018, BRASS)
	bar(Vector3(x, y + 0.09, 0.22), Vector3(x, y + 0.03, 0.33), 0.018, 0.018, BRASS)
	drum(Vector3(x, y - 0.09, 0.33), 0.085, 0.025, 0.12, BRASS, 10)
	ball(Vector3(x, y - 0.095, 0.33), 0.032, "luz", 1.0, 8, 4)

## an iron lantern on its arm
func _farol(x: float, y: float) -> void:
	box(x - 0.04, y - 0.06, 0.0, 0.08, 0.12, 0.015, IRON)
	bar(Vector3(x, y, 0.0), Vector3(x, y + 0.12, 0.3), 0.02, 0.02, IRON)
	box(x - 0.008, y + 0.05, 0.292, 0.016, 0.08, 0.016, IRON)
	box(x - 0.1, y + 0.02, 0.2, 0.2, 0.03, 0.2, IRON)
	box(x - 0.085, y - 0.262, 0.215, 0.17, 0.025, 0.17, IRON)
	box(x - 0.065, y - 0.237, 0.235, 0.13, 0.257, 0.13, "farol")
	for sx in [-0.075, 0.075]:
		for sz in [-0.075, 0.075]:
			box(x + sx - 0.008, y - 0.237, 0.3 + sz - 0.008, 0.016, 0.257, 0.016, IRON)

# ---------------- the front on the Teniente Infante ----------------
func _teniente() -> void:
	var ln := face(_a, _b)
	var pg := _under(13.2, 0.3)                           # the flats' door: its own ground
	foot_gap = 0.02
	var w1 := Rect2(1.0, SILL, 1.55, HEAD - SILL)
	var w2 := Rect2(4.3, SILL, 1.6, HEAD - SILL)
	var reja := Rect2(9.6, 0.8, 0.6, 0.9)
	var portal := Rect2(12.65, pg - foot_gap, 1.1, 2.32)
	var holes: Array = [w1, w2, reja, portal]
	for cx: float in TI_BAL:
		holes.append(Rect2(cx - 0.5, GF, 1.0, 2.2))
	for cx: float in TI_WIN:
		holes.append(Rect2(cx - 0.5, F2 + 1.0, 1.0, 1.1))
	masonry(0.0, ln, -1.5, TOP, holes, [], "pared", "pared")
	_ventanal(w1)
	_ventanal(w2)
	# the name on the wall over the first window, in dark letters, and its three lamps
	_text(NAME, Vector3(1.95, 2.76, 0.02), 80, LETTERS, 0.004)
	for x in [0.95, 1.95, 2.95]:
		_foco(x, 3.06)
	# the square board between the windows: the mark and what the house is
	var bx := 2.9
	var by := 1.62
	box(bx, by, 0.0, 1.0, 1.0, 0.05, BOARD)
	for q in [[bx, by, 1.0, 0.04], [bx, by + 0.96, 1.0, 0.04], [bx, by + 0.04, 0.04, 0.92], [bx + 0.96, by + 0.04, 0.04, 0.92]]:
		box(q[0], q[1], 0.05, q[2], q[3], 0.015, GOLD_D)
	_gema(bx + 0.5, by + 0.6, 0.46, 0.064)
	_text(KIND, Vector3(bx + 0.5, by + 0.2, 0.065), 30, CREAM, 0.004)
	# the small barred window, the flats' door behind its curtain
	window(reja, 0x3a2a1e, 0x1f2a33, 1)
	grille(reja, 0.12)
	sills.append(reja.position.y - _under(9.9, 0.4))
	var n := 11
	for k in range(n):
		box(lerpf(portal.position.x + 0.012, portal.end.x - 0.012, float(k) / n), portal.position.y + 0.012, -0.22 - (0.014 if k % 2 == 0 else 0.0),
			(portal.size.x - 0.024) / n, portal.size.y - 0.024, 0.02, CURTAIN if k % 2 == 0 else CURTAIN_D)
	box(portal.position.x + 0.012, portal.end.y - 0.07, -0.19, portal.size.x - 0.024, 0.03, 0.03, 0x6a6c6e)
	stone_frame(portal, 0.12, 0.035, GREY)
	box(4.05, 2.92, 0.0, 0.3, 0.2, 0.02, 0x8a8c8e)                                # a vent
	_aire(3.75, GF + 0.42)
	# the plinth: it falls with the pavement; a stone at the corner closes it against the other front's
	var east := _under(ln, 0.3) + SOCLE_UP
	var top := func(x: float) -> float: return lerpf(SOCLE, east, x / ln)
	box(-0.045, -1.5, -0.01, 0.05, SOCLE + 0.013 + 1.5, 0.04, "zocalo")
	plinth(0.005, portal.position.x - 0.12, top.call(0.005), top.call(portal.position.x - 0.12), "zocalo", 0.03, -1.5)
	plinth(portal.end.x + 0.12, ln, top.call(portal.end.x + 0.12), top.call(ln), "zocalo", 0.03, -1.5)
	# above
	for i in range(TI_BAL.size()):
		_balcon(float(TI_BAL[i]), i * 2 + 1, 2 if i == 0 else 0)
	for i in range(TI_WIN.size()):
		_alta(float(TI_WIN[i]), i * 4 + 2)
	cornice(0.0, ln - 0.27, TOP)

# ---------------- the front on the Calle Real ----------------
func _real() -> void:
	var ln := face(_c, _a)                                # (from its north end to the corner: c from the corner is ln - x)
	var r1 := Rect2(ln - 4.9, SILL, 2.2, HEAD - SILL)
	var r2 := Rect2(ln - 11.8, SILL, 2.2, HEAD - SILL)
	var dr := Rect2(ln - DOOR_C1, -0.12, DOOR_C1 - DOOR_C0, 2.47)
	var holes: Array = [r1, r2, dr]
	for c: float in CR_BAL:
		holes.append(Rect2(ln - c - 0.5, GF, 1.0, 2.2))
		holes.append(Rect2(ln - c - 0.5, F2 + 1.0, 1.0, 1.1))
	masonry(0.0, ln, -1.5, TOP, holes, [], "pared", "pared")
	_ventanal(r1)
	_ventanal(r2)
	# the door: dark wood, two leaves of smoked glass, brass handles
	var a := dr.position + Vector2(0.012, 0.0)
	var b := dr.end - Vector2(0.012, 0.012)
	var mid := (a.x + b.x) / 2.0
	box(a.x, a.y, -0.3, b.x - a.x, b.y - a.y, 0.02, SMOKED)
	for q in [[a.x, 0.08], [b.x - 0.08, 0.08], [mid - 0.05, 0.1]]:
		box(q[0], a.y, -0.27, q[1], b.y - a.y, 0.08, WOOD)
	for q in [[a.y, 0.5], [1.05, 0.09], [1.98, 0.09], [b.y - 0.1, 0.1]]:
		box(a.x + 0.08, q[0], -0.265, b.x - a.x - 0.16, q[1], 0.06, WOOD)
	for hx in [mid - 0.04, mid + 0.01]:
		box(hx, 0.95, -0.19, 0.03, 0.42, 0.04, BRASS)
	# over it a black board with the name; either side of it the two boards with the name down them
	box(ln - 8.05, 2.5, 0.0, 1.6, 0.42, 0.05, BLACK)
	_text(NAME, Vector3(ln - 7.25, 2.71, 0.065), 40, GOLD, 0.0036)
	_tabla(ln - 8.45, "ANTIGUA")
	_tabla(ln - 6.45, "JOYA")
	# the plinth, level
	plinth(0.0, dr.position.x, SOCLE, SOCLE, "zocalo", 0.03, -1.5)
	plinth(dr.end.x, ln, SOCLE, SOCLE, "zocalo", 0.03, -1.5)
	# above: balconies and windows, the air conditioner and its box over the awning, two lanterns
	for i in range(CR_BAL.size()):
		_balcon(ln - float(CR_BAL[i]), i * 3 + 2, 1 if i == 1 else 0)
		_alta(ln - float(CR_BAL[i]), i * 2 + 4)
	_aire(ln - 5.95, GF + 0.4)
	box(ln - 5.1, GF + 0.45, 0.0, 0.35, 0.5, 0.18, 0xe4e2dc)
	_farol(ln - 1.0, 4.45)
	_farol(ln - 9.0, 4.45)
	box(ln - 13.3, 2.6, 0.0, 0.3, 0.2, 0.02, 0x8a8c8e)                           # a vent
	cornice(0.27, ln, TOP - 0.013)

## a black board with a word down it in gold letters, beside the door (x0: its left edge)
func _tabla(x0: float, word: String) -> void:
	box(x0, 0.8, 0.0, 0.4, 1.55, 0.04, BLACK)
	for q in [[x0, 0.8, 0.4, 0.025], [x0, 2.325, 0.4, 0.025]]:
		box(q[0], q[1], 0.04, q[2], q[3], 0.013, GOLD_D)
	var pitch := 0.2
	var y := 0.8 + 1.55 / 2.0 + (word.length() - 1) * pitch / 2.0
	for i in range(word.length()):
		_text(word.substr(i, 1), Vector3(x0 + 0.2, y - i * pitch, 0.055), 46, GOLD, 0.004)

# ---------------- the awning ----------------
## Over the terrace, in two lengths: its box on the wall, the canvas falling out to its front bar (a thin box: it is
## seen from under it too), the valance with the name, two arms each.
func _toldo(out: bool) -> void:
	var ln := face(_c, _a)
	for run in AWN:
		var x0: float = ln - float(run[1])
		var x1: float = ln - float(run[0])
		var xm := (x0 + x1) / 2.0
		var z1 := AWN_OUT - 0.03
		if not out:                      # its box on the wall, always there (the canvas winds up into it), and where it reaches
			box(x0, AWN_Y0 - 0.06, 0.0, x1 - x0, 0.12, 0.1, ALU)
			pieces += 1
			var p: Vector3 = _xf * Vector3(x0, 0, AWN_OUT + 0.012)
			var q: Vector3 = _xf * Vector3(x1, 0, AWN_OUT + 0.012)
			awning.append([spot(p.x, p.z), spot(q.x, q.z), level + AWN_Y1 - 0.05 - VAL])
			continue
		bar(Vector3(xm, AWN_Y0, 0.1), Vector3(xm, AWN_Y1, z1), x1 - x0, 0.024, LONA)
		box(x0, AWN_Y1 - 0.05, z1, x1 - x0, 0.06, 0.06, ALU)
		box(x0, AWN_Y1 - 0.05 - VAL, AWN_OUT - 0.012, x1 - x0, VAL, 0.024, LONA)
		var name_on := _text(NAME, Vector3(xm, AWN_Y1 - 0.05 - VAL / 2.0, AWN_OUT + 0.026), 30, CREAM, 0.0036)
		remove_child(name_on)            # (the valance's name goes with the canvas)
		_out.add_child(name_on)
		for x in [x0 + 0.25, x1 - 0.25]:
			bar(Vector3(x, AWN_Y0 - 0.1, 0.1), Vector3(x, AWN_Y1 - 0.07, z1 - 0.02), 0.03, 0.03, ALU)

## Its hours (relayed by Sistemas as approved by the user, 30 Nov 2026): every day from 12 to 16 and from 19 to 1; the small
## hours belong to the night before, and every day is the same. In Modo Golismeo it is always open.
func open_at(_day: int, hour: float) -> bool:
	if golismeo():
		return true
	return (hour >= 12.0 and hour < 16.0) or hour >= 19.0 or hour < 1.0

## open: the awning out over the terrace and the lamps over its name lit; shut: the canvas wound up into its box on the wall and
## the lamps off. (The terrace's tables are the town's props, props.gd: they stay out.)
func set_open(on: bool) -> void:
	is_open = on
	if _out != null:
		_out.visible = on
	var bulb := _material("luz") as StandardMaterial3D
	if bulb != null:
		bulb.emission_energy_multiplier = 1.3 if on else 0.0

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var want: bool = open_at(int(game.weekday), float(game.clock))
		if want != is_open:
			set_open(want)

# ---------------- the roof ----------------
## Low and of tiles, falling to every side from a point over the middle of the house (the yard's notch at the back is
## left open: every stretch of the outline has its own piece); its eaves come out over the two fronts.
func _tejado(ring: Array) -> void:
	home()
	var n := ring.size()
	var area2 := 0.0
	for i in range(n):
		var p: Vector2 = ring[i]
		var q: Vector2 = ring[(i + 1) % n]
		area2 += p.x * q.y - q.x * p.y
	var turn := 1.0 if area2 < 0.0 else -1.0             # (as ring_walls: which side of each stretch is out)
	var outs: Array = []
	var offs: Array = []
	for i in range(n):
		var d: Vector2 = ((ring[(i + 1) % n] as Vector2) - (ring[i] as Vector2)).normalized()
		outs.append(Vector2(-d.y, d.x) * turn)
		offs.append(EAVE if _corner(ring[i]) and _corner(ring[(i + 1) % n]) else 0.0)
	var eaves: Array = []
	for i in range(n):
		var n0: Vector2 = outs[(i + n - 1) % n]
		var n1: Vector2 = outs[i]
		var o0: float = offs[(i + n - 1) % n]
		var o1: float = offs[i]
		var c := n0.dot(n1)
		var den := maxf(0.05, 1.0 - c * c)
		eaves.append((ring[i] as Vector2) + n0 * ((o0 - c * o1) / den) + n1 * ((o1 - c * o0) / den))
	var back: Vector2 = _a
	for p: Vector2 in ring:                               # (the corner of the plot opposite the streets' one)
		if p.distance_to(_a) > back.distance_to(_a):
			back = p
	var mid := (_a + _b + _c + back) / 4.0
	var apex := Vector3(mid.x, TOP + 1.6, mid.y)
	for i in range(n):
		var p: Vector2 = eaves[i]
		var q: Vector2 = eaves[(i + 1) % n]
		roof([Vector3(p.x, TOP - 0.02, p.y), Vector3(q.x, TOP - 0.02, q.y), apex])

# ---------------- the terrace ----------------
## A row of tables against the wall of the Calle Real, under the awning, a chair at each end of each looking at it; the
## door is left clear. props.gd lays them out, as it does every terrace (they break), and brings customers to stand
## by them. No random furniture comes under the awning.
func _terraza(north: Vector2, west: Vector2) -> void:
	var lay := {"props": [], "gente": []}
	for i in range(TABLES.size()):
		var tp: Vector2 = PA + north * float(TABLES[i]) + west * TABLE_OUT
		tables.append(tp)
		lay["props"].append(["table", tp, 0.0, i])
		for s in [-1.0, 1.0]:
			var cp: Vector2 = tp + north * (s * SEAT)
			var dv: Vector2 = tp - cp
			chairs.append([cp, atan2(dv.x, dv.y)])
			lay["props"].append(["chair", cp, atan2(dv.x, dv.y), 0])
	gente = [PA + north * 1.7 + west * 1.2, PA + north * 12.9 + west * 1.0]
	lay["gente"] = gente
	terrace_mid = PA + north * ((DOOR_C0 + DOOR_C1) / 2.0) + west * TABLE_OUT
	W.extra_terrazas.append([terrace_mid, north, lay])
	var far: Vector2 = PC + west * (AWN_OUT + 0.4)
	bare = Rect2(minf(far.x, PA.x - AWN_OUT - 0.4), PC.y, 0.0, 0.0).expand(Vector2(maxf(PA.x, PC.x) + 0.1, PA.y))
	W.sin_muebles.append(bare)
