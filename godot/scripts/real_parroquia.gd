extends "res://scripts/obra.gd"
## The white corner of the pedestrian Calle Real with the Calle del Salvador, west side, across the Salvador from the
## bank (the user, 29 November 2026: "Vamos a ponernos con el tramo peatonal de la calle real ... Iremos elemento por
## elemento, uno a uno, y con atención al detalle"; 30 November: "Vamos a terminar este lado de la calle").
## Texturas's house salvador_7 (Catastro 4192009VJ5649S), handed over to be built by hand.
##
## Three floors of white render on a foot of cream marble, as the photospheres of 2020 and Street View of November
## 2024 have it (in 2013 it was another thing: refurbished since). On the Calle del Salvador, from the west: two
## windows behind their bars, the door of the parish house in its frame of marble with its name over it, a wide
## barred window by the corner. On the Calle Real, from the corner northwards: a big barred window, the dark glazed
## door of the parish's charity office with its sign on the wall, a barred window, the wooden glazed door of the
## parish's food store with a banner beside it, a small barred window, the letters of the chapel on the wall and the
## chapel's door. Above, two closed balconies of tan render ("cajones") stand out through both floors: one wraps the
## corner, the other is over the food store's door; single windows with cream blinds between them. Tiles on top,
## hipped, their eaves round the corner. A tiled plate with each street's name at the corner.
##
## APPROVED by the user on 30 November 2026 ("Visto bueno, así está bien. Sin azafrán. Si, primero cruce"): the
## names, the chapel's lettering and the hours stay as they are; no saffron is hidden here.
##
## NAMES (mine, kept by the user): the real charity is a real organisation, so neither its
## name nor its emblem is here -- the office is ACOGIDA PARROQUIAL with a made-up sign (a little red house), the food
## store ECONOMATO PARROQUIAL with a banner of letters and a loaf (the real banner has a person's name and portrait:
## neither is here). The chapel keeps what its wall says (CAPILLA, ADVOCACION), as the game's churches keep their
## names. Hours, mine and kept: the office Monday to Friday 10-13; the food store Monday to Friday
## 17-19:30 and Saturday 10-13; the chapel every day 8-22. Open, each door's glass is lit; shut, the office has its
## shutter down and the other two their wooden shutters closed behind the glass. Nothing is entered: every door is
## within the wall, so the map needs no cut and no bake. No characters. No lamps: what is lit glows.
##
## Frame: origin at the corner (PS), +x along the Calle Real front northwards, +z out of it (east, into the street).
## y = 0 the street before the office's door. The Salvador front is built in a frame of its own (face()). Everything
## of the ground floor is measured from its own ground: the Salvador falls to the west.
## Measured: referencias/calle_real/LEEME.md.

const HOUSE := "salvador_7"
const CASA := "CASA PARROQUIAL"           # over the door on the Salvador (what it is; no name of a person)
const ACOGIDA := "ACOGIDA"                # (mine; kept by the user, 30 Nov 2026): the charity office; the real organisation's name and emblem are not used
const ECONOMATO := "ECONOMATO"            # (mine; kept by the user): the parish's food store
const DE_QUIEN := "PARROQUIAL"            # ...the second line of both
const CAPILLA := "ADORACIÓN PERPETUA"     # the chapel: what its wall says (kept by the user, 30 Nov 2026)...
const ADVOCACION := "VIRGEN DE FÁTIMA"    # ...and its dedication
const PW := Vector2(-95.47, -4.2)         # the west end of the front on the Salvador...
const PS := Vector2(-82.87, -5.01)        # ...the corner...
const PN := Vector2(-78.37, -23.57)       # ...and the north end of the front on the Calle Real
const GF := 3.3                           # the first floor's foot
const F2 := 6.2                           # the second floor's
const TOP := 9.1
const ZOC := 1.05                         # the marble foot: how high over its own ground...
const ZP := 0.03                          # ...how far it stands out...
const CAP := 0.05                         # ...and its cap
const CJ0 := 3.15                         # the closed balconies: their foot...
const CZ := 0.5                           # ...how far they stand out...
const C1S := 4.3                          # ...the corner one: how far it runs along the Salvador...
const C1R := 3.2                          # ...and along the Calle Real;
const C2A := 8.0                          # the other, over the food store's door: from...
const C2B := 11.2                         # ...to
const R_SINGLES := [4.7, 6.6, 12.6, 14.9, 17.3]      # the middles of the single windows of each upper floor: on the Calle Real...
const S_SINGLES := [2.3, 4.6, 6.9]                   # ...and on the Salvador (from its west end)
const EAVE := 0.62
const RH := 3.5                           # half the depth of each range of the roof
const PITCH := 0.36
const HOURS_A := {0: [[10.0, 13.0]], 1: [[10.0, 13.0]], 2: [[10.0, 13.0]], 3: [[10.0, 13.0]], 4: [[10.0, 13.0]]}
const HOURS_E := {0: [[17.0, 19.5]], 1: [[17.0, 19.5]], 2: [[17.0, 19.5]], 3: [[17.0, 19.5]], 4: [[17.0, 19.5]], 5: [[10.0, 13.0]]}
const PLACES := ["acogida", "economato", "capilla"]
const JUNTA := 0xb4a88e                   # the joints of the marble
const WHITE := 0xf4f4f0
const SILL := 0xe9e6de
const CORNISA := 0xe6dfcf                 # the board of the eaves
const ALU := 0xd9d6cc                     # the cream aluminium of the windows above
const ALU_D := 0x2c2e33
const GLASS := 0x232e38
const WOOD := 0x7a4e30
const WOOD_D := 0x5a3824
const BRASS := 0xb9a26a
const BLIND := 0xe6dfc8
const BLIND_D := 0xc6bea6
const STEP := 0x9a968c
const REJA := 0x1e1e20
const ROJO := 0xb5262a
const VERDE := 0x3c7a4a
const BRONCE := 0x3a3026
const SHUT := 0x9a9c9e
const SHUT_D := 0x7c7e82

var door_casa: Vector2                    # before the parish house's door, on the map
var door_acogida: Vector2                 # before the charity office's
var door_economato: Vector2               # before the food store's
var door_capilla: Vector2                 # before the chapel's
var doors: Array = []                     # each of them: [where you stand before it, which way is out of its wall] (on the map)
var windows := 0                          # the windows of the two upper floors (the closed balconies' too)
var rejas := 0                            # the barred windows of the ground floor
var cajones := 0                          # the closed balconies
var posts := 0                            # the slim posts that close the inside corners of its back
var sills: Array = []                     # how high over its ground each ground-floor window's sill is
var feet: Array = []                      # how far each door's foot is from the ground before it
var grounds: Array = []                   # how high the street is along its fronts, over its floor (for the self-test to tell)
var fits := false                         # the map's outline still has the three corners of its fronts
var open_now := {"acogida": true, "economato": true, "capilla": true}
var looks := {}                           # of each place: [what it shows open, what it shows shut]
var kw: Vector2                           # the corners of the fronts, in this frame: PW...
var ks := Vector2.ZERO                    # ...PS...
var kn: Vector2                           # ...PN
var d2: Vector2                           # along the Salvador's front (PW to PS), in this frame...
var n2: Vector2                           # ...and out of it
var _ln := 0.0
var _l2 := 0.0
var _mitre := 0.7                         # how far past the corner something that stands out 1 m must go to meet its like
var _panes := {"acogida": [], "economato": [], "capilla": []}      # the glass of each place's door: [the frame it was built in, the opening]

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
		im.emission_energy_multiplier = 0.55
		_mats[key] = im
		return im
	match name_of:
		"blanco":           # the white render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.97, 0.96, 0.93)), 0.3)
		"marmol":           # the cream marble of its foot
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.91, 0.85, 0.73)), 0.3)
		"marmol_c":         # its cap, the sills, the door's frame: a little darker
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.84, 0.77, 0.64)), 0.28)
		"tostado":          # the tan render of the closed balconies
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.47, 0.33, 0.22)), 0.2)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world, hd: Dictionary) -> void:
	W = world
	var u := (PN - PS).normalized()
	var out := Vector2(-u.y, u.x)
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(PS.x, 0.0, PS.y))
	_ln = PS.distance_to(PN)
	level = MapData.height(spot(4.2, 0.45)) + 0.02       # the floor: the street before the office's door
	transform.origin.y = level
	W.add_child(self)
	kn = Vector2(_ln, 0.0)
	kw = _here(PW)
	_l2 = kw.length()
	d2 = (ks - kw).normalized()
	n2 = Vector2(-d2.y, d2.x)
	_mitre = tan((PI - acos(clampf((-d2).dot(Vector2(1, 0)), -1.0, 1.0))) / 2.0)
	var outline: Array = []
	var raw: Array = hd["pieces"][0]["ring"]
	var on_street: Array = []
	var found := 0
	for i in range(0, raw.size(), 2):
		var p := Vector2(float(raw[i]), float(raw[i + 1]))
		var hit := false
		for s: Vector2 in [PW, PS, PN]:
			if p.distance_to(s) < 0.05:
				hit = true
		if hit:
			found += 1
		on_street.append(hit)
		outline.append(_here(p))
	fits = found == 3
	var rn := outline.size()
	var skip: Array = []                                 # the fronts are built apart; the rest are plain walls
	for i in range(rn):
		if on_street[i] and on_street[(i + 1) % rn]:
			skip.append(i)
	ring_walls(outline, -1.5, TOP + 0.03, "blanco", skip)
	home()
	# (ring_walls sets each wall 2.5 cm inside its line: where two of them meet at an inside corner that leaves a slit
	# one sees through -- a slim post in each such corner)
	var area2 := 0.0
	for i in range(rn):
		area2 += (outline[i] as Vector2).cross(outline[(i + 1) % rn] as Vector2)
	for i in range(rn):
		var prev := (i + rn - 1) % rn
		if i in skip or prev in skip:
			continue
		var v: Vector2 = outline[i]
		if (v - (outline[prev] as Vector2)).cross((outline[(i + 1) % rn] as Vector2) - v) * area2 < 0.0:
			box(v.x - 0.03, -1.5, v.y - 0.03, 0.06, TOP + 1.51, 0.06, "blanco")
			posts += 1
	for t: float in [0.3, 4.0, 8.0, 12.0]:
		var q: Vector2 = kw + d2 * t + n2 * 0.4
		grounds.append(ground(q.x, q.y))
	for x: float in [0.5, 5.0, 10.0, 15.0, 18.6]:
		grounds.append(ground(x, 0.4))
	_real()
	_salvador()
	_cajones()
	_tejado(outline)
	_commit()
	for which: String in PLACES:
		var on := _node(which.capitalize() + "Abierto")
		var off := _node(which.capitalize() + "Cerrado")
		looks[which] = [on, off]
		for it: Array in _panes[which]:
			_luna(it, "in:dccfa6")
			if which == "acogida":
				_dentro(it)
		_commit_to(on)
		for it: Array in _panes[which]:
			_luna(it, GLASS if which == "acogida" else WOOD_D)
		if which == "acogida":
			_cierres(_panes[which])
		else:
			_contras(_panes[which])
		_commit_to(off)
	home()
	for part in Geometry2D.decompose_polygon_in_convex(PackedVector2Array(outline)):
		var pts: Array = []
		for q: Vector2 in part:
			pts.append(q)
		_prism(pts, -2.0, TOP)
	for which: String in PLACES:
		set_place(which, place_open_at(which, 0, 12.0))

func _node(called: String) -> Node3D:
	var n := Node3D.new()
	n.name = called
	add_child(n)
	return n

## what has been built since the last commit, into a node of its own (a look that comes and goes)
func _commit_to(node: Node3D) -> void:
	_commit_merged(node)

## a place of the map, in this frame
func _here(p: Vector2) -> Vector2:
	var q: Vector3 = transform.affine_inverse() * Vector3(p.x, level, p.y)
	return Vector2(q.x, q.z)

## how high the town's ground is under a spot of the front being built (its own frame)
func _g(x: float, z: float) -> float:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return ground(p.x, p.z)

## a spot of the front being built, on the map
func _sp(x: float, z: float) -> Vector2:
	var p: Vector3 = _xf * Vector3(x, 0.0, z)
	return spot(p.x, p.z)

## where a door's foot goes: a little over the street before it
func _pie(x: float) -> float:
	return _g(x, 0.4) + 0.03

## a door of the front being built, for whoever walks up to it: where one stands before it and which way is out
func _door(x: float) -> Vector2:
	var at := _sp(x, 0.9)
	doors.append([at, (_sp(x, 1.9) - at).normalized()])
	return at

## a door's opening, `tall` high from its own foot on the street
func _hueco(x0: float, x1: float, tall: float) -> Rect2:
	var y := _pie((x0 + x1) / 2.0)
	feet.append(y - _g((x0 + x1) / 2.0, 0.4))
	return Rect2(x0, y, x1 - x0, tall)

## a ground-floor window's opening: its sill `sill` over its own ground, `tall` high
func _alta(x0: float, x1: float, sill: float, tall: float) -> Rect2:
	var y := _g((x0 + x1) / 2.0, 0.4) + sill
	sills.append(sill)
	return Rect2(x0, y, x1 - x0, tall)

## the single windows of both upper floors on the wall being built, their middles at `mids`
func _hilera(mids: Array) -> Array:
	var wins: Array = []
	for b: float in [GF, F2]:
		for c: float in mids:
			wins.append(Rect2(c - 0.55, b + 1.0, 1.1, 1.3))
	return wins

# ---------------- the marble foot ----------------
## A band along the foot of the front being built, following the street: `proud` out of the wall, from `lo` to `hi`
## under the foot's top (or, `deep`, from well under the ground).
func _faja(xa: float, xb: float, proud: float, lo: float, hi: float, key, deep: bool) -> void:
	var n := maxi(1, int(ceil((xb - xa) / 1.2)))
	for k in range(n):
		var a := lerpf(xa, xb, float(k) / n)
		var b := lerpf(xa, xb, float(k + 1) / n)
		var ga := _g(a, 0.4) + ZOC
		var gb := _g(b, 0.4) + ZOC
		var la := -1.5 if deep else ga + lo
		var lb := -1.5 if deep else gb + lo
		quad(Vector3(a, la, proud), Vector3(b, lb, proud), Vector3(b, gb + hi, proud), Vector3(a, ga + hi, proud), key, Vector3(0, 0, 1))
		quad(Vector3(a, ga + hi, 0.0), Vector3(b, gb + hi, 0.0), Vector3(b, gb + hi, proud), Vector3(a, ga + hi, proud), key, Vector3.UP)
		if not deep:
			quad(Vector3(a, la, 0.0), Vector3(b, lb, 0.0), Vector3(b, lb, proud), Vector3(a, la, proud), key, Vector3.DOWN)
	for end: Array in [[xa, -1.0], [xb, 1.0]]:
		var x: float = end[0]
		var gx := _g(x, 0.4) + ZOC
		var l := -1.5 if deep else gx + lo
		quad(Vector3(x, l, 0.0), Vector3(x, l, proud), Vector3(x, gx + hi, proud), Vector3(x, gx + hi, 0.0), key, Vector3(float(end[1]), 0, 0))

## The foot of cream marble from x0 to x1 of the front being built: its slabs with their joints, its cap. `m0`, `m1`:
## that end is the house's corner, where it goes on a little to meet the other front's.
func _zocalo(x0: float, x1: float, m0 := false, m1 := false) -> void:
	pieces += 1
	_faja(x0 - (ZP * _mitre if m0 else 0.0), x1 + (ZP * _mitre if m1 else 0.0), ZP, 0.0, -0.07, "marmol", true)
	_faja(x0 - (CAP * _mitre if m0 else 0.0), x1 + (CAP * _mitre if m1 else 0.0), CAP, -0.07, 0.0, "marmol_c", false)
	var x := x0 + 0.62
	while x < x1 - 0.25:
		var g := _g(x, 0.4)
		box(x, g - 0.3, ZP, 0.01, ZOC - 0.07 + 0.3, 0.012, JUNTA)
		x += 0.62

# ---------------- windows and doors ----------------
## A window of the ground floor in its hole, behind its bars: a sill of marble, white aluminium, its blind `drop`
## of the way down, and the bars of black iron in the mouth of the hole.
func _reja(r: Rect2, drop: float) -> void:
	box(r.position.x - 0.06, r.position.y - 0.06, 0.0, r.size.x + 0.12, 0.06, 0.075, "marmol_c")
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	var n := maxi(1, int(round(w / 0.85)))
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06], [x0 + 0.06, y0, w - 0.12, 0.06]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, WHITE)
	for k in range(1, n):
		box(x0 + w * k / n - 0.03, y0 + 0.06, -0.265, 0.06, h - 0.12, 0.05, WHITE)
	if drop > 0.01:
		var d := maxf(0.12, h * drop)
		box(x0, y0 + h - d, -0.2, w, d, 0.02, BLIND)
		var y := y0 + h - d + 0.04
		while y < y0 + h - 0.03:
			box(x0, y, -0.18, w, 0.014, 0.012, BLIND_D)
			y += 0.09
	var nb := maxi(3, int(round(w / 0.125)))
	for i in range(1, nb):
		box(x0 + w * i / nb - 0.008, y0, -0.078, 0.016, h, 0.016, REJA)
	var m := maxi(2, int(round(h / 0.6)))
	for j in range(m + 1):
		box(x0, y0 + 0.08 + (h - 0.16) * j / m - 0.014, -0.086, w, 0.028, 0.032, REJA)
	rejas += 1

## A window of the upper floors in its hole: cream aluminium, a white sill, its blind `drop` of the way down
func _ventana(r: Rect2, drop: float) -> void:
	box(r.position.x - 0.08, r.position.y - 0.07, 0.0, r.size.x + 0.16, 0.07, 0.08, SILL)
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.02, GLASS)
	for q in [[x0, y0, 0.06, h], [x0 + w - 0.06, y0, 0.06, h], [x0 + 0.06, y0 + h - 0.06, w - 0.12, 0.06], [x0 + 0.06, y0, w - 0.12, 0.06], [x0 + w / 2.0 - 0.03, y0 + 0.06, 0.06, h - 0.12]]:
		box(q[0], q[1], -0.265, q[2], q[3], 0.05, ALU)
	if drop > 0.01:
		var d := maxf(0.12, h * drop)
		box(x0, y0 + h - d, -0.2, w, d, 0.02, BLIND)
		var y := y0 + h - d + 0.04
		while y < y0 + h - 0.03:
			box(x0, y, -0.18, w, 0.014, 0.012, BLIND_D)
			y += 0.09
	windows += 1

## the step of stone at a door's foot, as wide as its opening
func _umbral(r: Rect2) -> void:
	box(r.position.x, -1.5, 0.0, r.size.x, 1.5 + r.position.y - 0.012, 0.05, STEP)

## The office's door: dark aluminium, one leaf and a light over it. Its glass comes with the hour (_luna).
func _puerta_alu(r: Rect2) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	for q in [[x0, y0, 0.07, h], [x0 + w - 0.07, y0, 0.07, h], [x0 + 0.07, y0 + h - 0.07, w - 0.14, 0.07], [x0 + 0.07, y0, w - 0.14, 0.1], [x0 + 0.07, y0 + 2.08, w - 0.14, 0.07]]:
		box(q[0], q[1], -0.27, q[2], q[3], 0.04, ALU_D)
	box(x0 + w - 0.2, y0 + 0.85, -0.225, 0.03, 0.5, 0.03, 0xc8cacc)
	_umbral(r)

## A door of wood and glass, of one leaf or two: panels below, glass above with a bar across. Its glass comes with
## the hour (_luna).
func _puerta_madera(r: Rect2, leaves: int) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	var zb := 0.8
	box(x0, y0, -0.29, w, zb, 0.03, WOOD)
	for k in range(leaves):
		var lw := w / leaves
		var lx := x0 + lw * k
		box(lx + 0.12, y0 + 0.14, -0.26, lw - 0.24, zb - 0.26, 0.014, WOOD_D)
		for q in [[lx, y0 + zb, 0.09, h - zb], [lx + lw - 0.09, y0 + zb, 0.09, h - zb], [lx + 0.09, y0 + h - 0.1, lw - 0.18, 0.1], [lx + 0.09, y0 + zb, lw - 0.18, 0.08], [lx + 0.09, y0 + zb + (h - zb) * 0.5, lw - 0.18, 0.04]]:
			box(q[0], q[1], -0.29, q[2], q[3], 0.035, WOOD)
	var hx := x0 + w / 2.0 + 0.03 if leaves == 2 else x0 + w - 0.075
	box(hx, y0 + 1.0, -0.255, 0.03, 0.18, 0.035, BRASS)
	_umbral(r)

## The parish house's door: two leaves of dark wood with raised panels, in a frame of marble
func _porton(r: Rect2) -> void:
	var x0 := r.position.x + 0.012
	var w := r.size.x - 0.024
	var y0 := r.position.y
	var h := r.size.y - 0.012
	box(x0, y0, -0.3, w, h, 0.05, WOOD_D)
	var ph := (h - 0.12) / 3.0
	for k in range(2):
		var lx := x0 + w * k / 2.0
		for j in range(3):
			box(lx + 0.09, y0 + 0.12 + ph * j, -0.25, w / 2.0 - 0.18, ph - 0.12, 0.016, WOOD)
	box(x0 + w / 2.0 - 0.01, y0, -0.25, 0.02, h, 0.012, 0x2a1a12)
	drum(Vector3(x0 + w / 2.0 + 0.1, y0 + 1.05, -0.234), 0.03, 0.03, 0.04, BRASS, 8)
	_umbral(r)
	for jx: float in [r.position.x - 0.16, r.end.x]:      # (its frame of marble: the jambs go down to the ground, which falls along the front)
		box(jx, -1.5, 0.0, 0.16, 1.5 + r.end.y, 0.06, "marmol_c")
	box(r.position.x - 0.16, r.end.y, 0.0, r.size.x + 0.32, 0.16, 0.06, "marmol_c")

## the glass of a door, lit or dark: [the frame it was built in, the opening]
func _luna(it: Array, key) -> void:
	_xf = it[0]
	var r: Rect2 = it[1]
	box(r.position.x + 0.012, r.position.y, -0.32, r.size.x - 0.024, r.size.y - 0.012, 0.02, key)

## what one sees through the office's glass when it is open: a counter across, a notice taped to the glass
func _dentro(it: Array) -> void:
	_xf = it[0]
	var r: Rect2 = it[1]
	box(r.position.x + 0.1, r.position.y + 0.1, -0.292, r.size.x - 0.2, 0.86, 0.012, "in:8c7a58")
	box(r.position.x + 0.1, r.position.y + 0.96, -0.292, r.size.x - 0.2, 0.05, 0.03, "in:5e4f38")
	box(r.position.x + 0.3, r.position.y + 1.35, -0.292, 0.3, 0.42, 0.012, "in:f6f3ea")
	for k in range(4):
		box(r.position.x + 0.34, r.position.y + 1.44 + 0.07 * k, -0.28, 0.22, 0.02, 0.012, "in:5a5a5a")

## the boards of a wooden shutter closed behind the glass of each of these doors
func _contras(list: Array) -> void:
	for it: Array in list:
		_xf = it[0]
		var r: Rect2 = it[1]
		var x := r.position.x + 0.14
		while x < r.end.x - 0.14:
			box(x, r.position.y + 0.85, -0.3, 0.012, r.size.y - 1.0, 0.012, 0x3a2416)
			x += 0.16
	home()

## a shutter of grey slats down in each of these openings
func _cierres(list: Array) -> void:
	for it: Array in list:
		_xf = it[0]
		var r: Rect2 = it[1]
		var x0 := r.position.x + 0.012
		var w := r.size.x - 0.024
		box(x0, r.position.y, -0.17, w, r.size.y - 0.012, 0.02, SHUT)
		var y := r.position.y + 0.06
		while y < r.end.y - 0.05:
			box(x0, y, -0.15, w, 0.014, 0.012, SHUT_D)
			y += 0.09
	home()

## a plate of tiles with a street's name, in two lines
func _placa(x: float, y: float, a: String, b: String) -> void:
	box(x, y, 0.0, 0.62, 0.42, 0.02, 0xf2efe6)
	for q in [[x, y, 0.62, 0.035], [x, y + 0.385, 0.62, 0.035], [x, y + 0.035, 0.035, 0.35], [x + 0.585, y + 0.035, 0.035, 0.35]]:
		box(q[0], q[1], 0.02, q[2], q[3], 0.012, 0x1d3c7a)
	_text(a, Vector3(x + 0.31, y + 0.27, 0.036), 22, 0x1d3c7a, 0.0026)
	_text(b, Vector3(x + 0.31, y + 0.13, 0.036), 22, 0x1d3c7a, 0.0026)

# ---------------- the Calle Real ----------------
func _real() -> void:
	home()
	var a := _alta(1.0, 2.7, 1.15, 1.75)
	var b := _hueco(3.7, 4.75, 2.55)
	var c := _alta(6.3, 7.4, 1.15, 1.65)
	var d := _hueco(8.7, 9.8, 2.45)
	var e := _alta(11.3, 12.3, 1.25, 1.4)
	var f := _hueco(16.7, 17.9, 2.5)
	var ups: Array = _hilera(R_SINGLES)
	masonry(0.0, _ln, -1.5, TOP - 0.02, [a, b, c, d, e, f] + ups, [], "blanco", "blanco")
	_zocalo(0.0, b.position.x, true)
	_zocalo(b.end.x, d.position.x)
	_zocalo(d.end.x, f.position.x)
	_zocalo(f.end.x, _ln)
	_reja(a, 0.35)
	_reja(c, 0.6)
	_reja(e, 1.0)
	var drops: Array = [0.35, 1.0, 0.0, 0.55, 0.8, 0.15, 0.45, 0.25, 1.0, 0.3, 0.6]
	for i in range(ups.size()):
		_ventana(ups[i], drops[i % drops.size()])
	# the charity office: its door, and its sign on the wall -- a little red house, made up
	_puerta_alu(b)
	_panes["acogida"].append([_xf, b])
	door_acogida = _door(b.get_center().x)
	var cx := 5.5
	var cy := b.position.y + 2.0
	slab(PackedVector2Array([Vector2(cx - 0.27, cy - 0.26), Vector2(cx + 0.27, cy - 0.26), Vector2(cx + 0.27, cy + 0.06), Vector2(cx, cy + 0.3), Vector2(cx - 0.27, cy + 0.06)]), 0.014, 0.014, ROJO)
	slab(PackedVector2Array([Vector2(cx - 0.2, cy - 0.19), Vector2(cx + 0.2, cy - 0.19), Vector2(cx + 0.2, cy + 0.03), Vector2(cx, cy + 0.21), Vector2(cx - 0.2, cy + 0.03)]), 0.028, 0.0, WHITE)
	slab(PackedVector2Array([Vector2(cx - 0.065, cy - 0.19), Vector2(cx + 0.065, cy - 0.19), Vector2(cx + 0.065, cy + 0.02), Vector2(cx - 0.065, cy + 0.02)]), 0.042, 0.0, ROJO)
	_text(ACOGIDA, Vector3(cx, cy - 0.4, 0.015), 30, ROJO, 0.0032)
	_text(DE_QUIEN, Vector3(cx, cy - 0.53, 0.015), 20, ROJO, 0.0032)
	# the food store: its door, and the banner beside it -- letters and a loaf
	_puerta_madera(d, 1)
	_panes["economato"].append([_xf, d])
	door_economato = _door(d.get_center().x)
	var bx := 10.0
	var by := d.position.y + 1.15
	box(bx, by, 0.0, 0.8, 1.5, 0.02, 0xf4f1e8)
	box(bx, by + 1.22, 0.02, 0.8, 0.28, 0.012, VERDE)
	box(bx, by, 0.02, 0.8, 0.1, 0.012, VERDE)
	_text(ECONOMATO, Vector3(bx + 0.4, by + 0.98, 0.036), 34, VERDE, 0.0027)
	_text(DE_QUIEN, Vector3(bx + 0.4, by + 0.82, 0.036), 26, VERDE, 0.0027)
	slab(oval(bx + 0.4, by + 0.42, 0.22, 0.13, 14), 0.034, 0.014, 0xd9a441)
	for k in range(3):
		box(bx + 0.27 + 0.1 * k, by + 0.38, 0.034, 0.025, 0.1, 0.012, 0xa9742a)
	# the chapel: its letters on the wall, a little cross, its door of two leaves
	_text(CAPILLA, Vector3(14.5, f.position.y + 2.3, 0.015), 64, BRONCE, 0.0036)
	_text(ADVOCACION, Vector3(14.5, f.position.y + 1.95, 0.015), 52, BRONCE, 0.0036)
	_puerta_madera(f, 2)
	_panes["capilla"].append([_xf, f])
	door_capilla = _door(f.get_center().x)
	var kx := f.get_center().x
	box(kx - 0.025, f.end.y + 0.14, 0.0, 0.05, 0.36, 0.025, BRONCE)
	box(kx - 0.12, f.end.y + 0.36, 0.0, 0.095, 0.05, 0.025, BRONCE)
	box(kx + 0.025, f.end.y + 0.36, 0.0, 0.095, 0.05, 0.025, BRONCE)
	# the street's name at the corner
	_placa(0.2, a.position.y + 1.42, "CALLE", "REAL")

# ---------------- the Calle del Salvador ----------------
func _salvador() -> void:
	var ln := face(kw, ks)
	var w1 := _alta(3.05, 4.05, 1.15, 1.35)
	var w2 := _alta(4.8, 5.8, 1.15, 1.35)
	var dr := _hueco(7.28, 8.38, 2.4)
	var w3 := _alta(9.6, 11.7, 1.15, 1.6)
	var ups: Array = _hilera(S_SINGLES)
	masonry(0.0, ln, -1.5, TOP - 0.02, [w1, w2, dr, w3] + ups, [], "blanco", "blanco")
	_zocalo(0.0, dr.position.x - 0.16)
	_zocalo(dr.end.x + 0.16, ln, false, true)
	_reja(w1, 0.5)
	_reja(w2, 0.2)
	_reja(w3, 0.4)
	var drops: Array = [0.6, 0.25, 1.0, 0.0, 0.45, 0.8]
	for i in range(ups.size()):
		_ventana(ups[i], drops[i % drops.size()])
	_porton(dr)
	door_casa = _door(dr.get_center().x)
	var mid := dr.get_center().x
	box(mid - 0.62, dr.end.y + 0.24, 0.0, 1.24, 0.26, 0.025, "marmol")
	_text(CASA, Vector3(mid, dr.end.y + 0.37, 0.04), 34, BRONCE, 0.003)
	_placa(ln - 0.8, w3.end.y - 0.4, "CALLE DEL", "SALVADOR")
	home()

# ---------------- shapes on the plan ----------------
## A line of points moved `off` out of itself (to the left of its way, where a front looks; negative: inwards), its
## corners mitred; its ends move squarely.
func _paralela(p: Array, off: float) -> Array:
	var n := p.size()
	var from: Array = []
	var dirs: Array = []
	for i in range(n - 1):
		var d: Vector2 = ((p[i + 1] as Vector2) - (p[i] as Vector2)).normalized()
		dirs.append(d)
		from.append((p[i] as Vector2) + Vector2(-d.y, d.x) * off)
	var res: Array = []
	for i in range(n):
		var q: Vector2 = from[mini(i, n - 2)]
		if i == n - 1:
			q = (from[n - 2] as Vector2) + (dirs[n - 2] as Vector2) * (p[n - 1] as Vector2).distance_to(p[n - 2])
		elif i > 0:
			var hit = Geometry2D.line_intersects_line(from[i - 1], dirs[i - 1], from[i], dirs[i])
			if hit != null:
				q = hit
		res.append(q)
	return res

## A body standing out of the walls: the faces of the line `outer` (from a wall, round, back to a wall) from y0 to y1,
## and its lids (1: the one below, 2: the one above), closed along the wall through the corners `back`.
func _cuerpo(outer: Array, back: Array, y0: float, y1: float, key, lids := 3) -> void:
	for i in range(outer.size() - 1):
		var a: Vector2 = outer[i]
		var b: Vector2 = outer[i + 1]
		if a.distance_to(b) < 0.002:
			continue
		var d := (b - a).normalized()
		quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), key, Vector3(-d.y, 0.0, d.x))
	if lids & 1:
		_tapa(outer, back, y0, key, Vector3.DOWN)
	if lids & 2:
		_tapa(outer, back, y1, key, Vector3.UP)

## a lid on the plan of such a body (`outer` and, along the wall, `back`), at the height y
func _tapa(outer: Array, back: Array, y: float, key, n: Vector3) -> void:
	var poly := PackedVector2Array()
	for q: Vector2 in outer:
		poly.append(q)
	for q: Vector2 in back:
		poly.append(q)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), key, n)

# ---------------- the closed balconies ----------------
## A closed balcony of tan render through both upper floors, on the plan `o` (from a wall, round, back to a wall;
## `back`: the wall's corners behind it). `wins`: for each of its faces, the windows it has on each floor -- [where
## along the face (0 to 1), how wide].
func _cajon(o: Array, back: Array, wins: Array, first: int) -> void:
	home()
	_tapa(o, back, CJ0, "tostado", Vector3.DOWN)
	var drops: Array = [0.3, 0.7, 0.0, 1.0, 0.45, 0.2]
	var k := first
	for i in range(o.size() - 1):
		var ln := face(o[i], o[i + 1])
		var holes: Array = []
		for w: Array in wins[i]:
			for b: float in [GF, F2]:
				holes.append(Rect2(ln * float(w[0]) - float(w[1]) / 2.0, b + 1.0, float(w[1]), 1.3))
		masonry(0.0, ln, CJ0, TOP - 0.02, holes, [], "tostado", "tostado")
		for r: Rect2 in holes:
			_ventana(r, drops[k % drops.size()])
			k += 1
	home()
	cajones += 1

func _cajones() -> void:
	var s0: Vector2 = ks - d2 * C1S
	var r0 := Vector2(C1R, 0.0)
	var o: Array = [s0]
	o.append_array(_paralela([s0, ks, r0], CZ))
	o.append(r0)
	_cajon(o, [ks], [[], [[0.52, 1.6]], [[0.5, 1.3]], []], 0)
	_cajon([Vector2(C2A, 0.0), Vector2(C2A, CZ), Vector2(C2B, CZ), Vector2(C2B, 0.0)], [], [[], [[0.5, 1.4]], []], 3)

# ---------------- the roof ----------------
func _v(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

## The flat behind, the board of the eaves round the two streets, and a roof of tiles in two ranges that meet over
## the corner: a hip at each far end (no gables: the user, 30 November 2026), a hip over the corner, a valley behind.
func _tejado(outline: Array) -> void:
	home()
	pieces += 1
	var poly := PackedVector2Array(outline)
	var idx := Geometry2D.triangulate_polygon(poly)
	for k in range(0, idx.size(), 3):
		var a: Vector2 = poly[idx[k]]
		var b: Vector2 = poly[idx[k + 1]]
		var c: Vector2 = poly[idx[k + 2]]
		tri(Vector3(a.x, TOP - 0.02, a.y), Vector3(b.x, TOP - 0.02, b.y), Vector3(c.x, TOP - 0.02, c.y), 0x8f8a80, Vector3.UP)
	var e: Array = _paralela([kw, ks, kn], EAVE)
	var o: Array = [kw]
	o.append_array(e)
	o.append(kn)
	_cuerpo(o, [ks], TOP - 0.02, TOP + 0.03, CORNISA, 3)
	var y0 := TOP + 0.05
	var yr := y0 + PITCH * RH
	var ew: Vector2 = e[0]
	var ec: Vector2 = e[1]
	var en: Vector2 = e[2]
	var t: Vector2 = (_paralela([kw, ks, kn], EAVE - RH) as Array)[1]
	var inner: Vector2 = (_paralela([kw, ks, kn], EAVE - 2.0 * RH) as Array)[1]
	var tn := Vector2(_ln - RH, EAVE - RH)
	var ni := Vector2(_ln, EAVE - 2.0 * RH)
	var tw: Vector2 = kw + n2 * (EAVE - RH) + d2 * RH
	var wi: Vector2 = kw + n2 * (EAVE - 2.0 * RH)
	roof([_v(ec, y0), _v(en, y0), _v(tn, yr), _v(t, yr)])
	roof([_v(ew, y0), _v(ec, y0), _v(t, yr), _v(tw, yr)])
	roof([_v(inner, y0), _v(t, yr), _v(tn, yr), _v(ni, y0)])
	roof([_v(wi, y0), _v(tw, yr), _v(t, yr), _v(inner, y0)])
	roof([_v(en, y0), _v(ni, y0), _v(tn, yr)])
	roof([_v(ew, y0), _v(wi, y0), _v(tw, yr)])
	for q in [[ec, t], [en, tn], [ni, tn], [ew, tw], [wi, tw]]:       # (the hips' tiles stop short of the eaves' corners)
		ridge(_v(q[0], y0).lerp(_v(q[1], yr), 0.08), _v(q[1], yr))
	ridge(_v(t, yr), _v(tn, yr))
	ridge(_v(tw, yr), _v(t, yr))

# ---------------- hours ----------------
func _within(hours: Dictionary, day: int, hour: float) -> bool:
	for span in hours.get(posmod(day, 7), []):
		if hour >= float(span[0]) and hour < float(span[1]):
			return true
	return false

## The hours of each place (mine, kept by the user; day 0 Monday ... 6 Sunday): the office Monday to Friday 10-13, the
## food store Monday to Friday 17-19:30 and Saturday 10-13, the chapel every day 8-22. In Modo Golismeo always open.
func place_open_at(which: String, day: int, hour: float) -> bool:
	if golismeo():
		return true
	match which:
		"acogida":
			return _within(HOURS_A, day, hour)
		"economato":
			return _within(HOURS_E, day, hour)
		"capilla":
			return hour >= 8.0 and hour < 22.0
	return false

## (the food store's, for whoever asks a place its hours)
func open_at(day: int, hour: float) -> bool:
	return place_open_at("economato", day, hour)

## a place open or shut: its door's glass lit, or its shutters
func set_place(which: String, on: bool) -> void:
	open_now[which] = on
	if looks.has(which):
		(looks[which][0] as Node3D).visible = on
		(looks[which][1] as Node3D).visible = not on

func _process(_delta: float) -> void:
	var game = W.get_parent() if W != null else null
	if game != null and "clock" in game and "weekday" in game:
		var day := int(game.weekday)
		var hour := float(game.clock)
		for which: String in PLACES:
			var want: bool = place_open_at(which, day, hour)
			if want != bool(open_now[which]):
				set_place(which, want)
