extends "res://scripts/obra.gd"
## The yard walls of the Calle Real between the big old house of the corner (real_14, real_casona.gd) and the ochre
## house north of it (real_16): one low white wall of the street with two great studded gates and a narrow door, under
## a coping of tiles (the user, 1 December 2026: «Te ibas a saltar la fachada que hay entre la real 14 y real 16. De
## esas singularidades que tienen los pueblos, no sé a cual de las casas pertenece»). Element 23 of the street.
##
## The Catastro: two plots of land with nothing built on them, «Calle Real 14 A» (4292709VJ5649S, the southern seven
## metres or so, by the big house: the narrow door and the bigger gate) and «14 B» (4292710VJ5649S, the northern four,
## by the ochre house: the other gate); where one ends is read from points asked of the Catastro (±0.7 m). The map has
## no house there, only the open ground of the block behind: this wall closes it from the street.
##
## Sources: the user's three captures of Street View (November 2024): the wall straight on (the openings measured on
## it, 154.6 px to the metre), from the south past the big house's door and from the north past the ochre house. The
## wall stands a little back from the two houses' fronts (their returns show in both side views). Old gates of dark
## weathered planks laid in chevrons between rows of nails, each with a wicket in its southern leaf; the narrow door
## of diamond-point panels. Mine: the depth of the recess and of the wall, the coping's section.
##
## Frame: origin at the ochre house's corner on the street (north), +x along the line of the fronts southwards to the
## big house's corner, +z out of it (west, into the street). y = 0 the street before the middle of the wall.

const N_END := Vector2(-71.34, -29.9)      # the ochre house's corner on the Calle Real (real_16)...
const S_END := Vector2(-74.11, -18.59)     # ...and the big old house's (real_14), both on one line with the wall
const BACK := 0.35                          # how far the wall stands back from that line
const THICK := 0.42
const TOPW := 3.45                          # the wall's top, under its coping...
const COPE := 3.82                          # ...and the coping's ridge
const OVER := 0.2                           # how far the coping's tiles stand out over each face
const ZOC := 0.75                           # the grey foot
const SPLIT := 4.35                         # where 14 B ends and 14 A begins (from the north; Catastro, ±0.7)
## the openings, from the north: [x0, x1, height, where the leaves meet, the wicket [x0, x1, height] or []]
const GATE_B := [0.61, 3.44, 2.55, 2.06, [2.49, 3.23, 1.9]]
const GATE_A := [5.45, 8.14, 2.9, 6.79, [7.08, 7.83, 1.85]]
const DOOR := [10.06, 10.74, 2.24]          # the narrow door of 14 A, by the big house

const WOOD := 0x3b2c22                      # the weathered planks
const WOOD_D := 0x241a14
const JOINT := 0x17110d                     # the joints between them
const NAIL := 0x5e584f                      # the nails' heads, dull
const TEJA := 0x9a6a4e                      # the old tiles' noses
const CABLE := 0x26272a

var ln := 0.0
var openings := 0
var leaves := 0
var wickets := 0
var fits := false                           # the wall's two ends are the two houses' corners in the map
var feet: Array = []                        # how high each opening's foot stands over the street before it
var grounds: Array = []
var out_of := Vector2.ZERO

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"cal":              # the white render (as the big house's)
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.95, 0.95, 0.91)), 0.08)
		"piedra":           # the grey foot
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.6, 0.59, 0.56)), 0.1)
		_:
			return super(key)
	_mats[key] = m
	return m

func build(world) -> void:
	W = world
	var u := (S_END - N_END).normalized()
	var out := Vector2(-u.y, u.x)
	out_of = out
	ln = N_END.distance_to(S_END)
	transform = Transform3D(Basis(Vector3(u.x, 0, u.y), Vector3.UP, Vector3(out.x, 0, out.y)), Vector3(N_END.x, 0.0, N_END.y))
	level = MapData.height(spot(ln / 2.0, 0.6)) + 0.02
	transform.origin.y = level
	W.add_child(self)
	var found := 0
	for hd in MapData.houses:
		var id := String(hd["id"])
		if id != "real_14" and id != "real_16":
			continue
		var raw: Array = hd["pieces"][0]["ring"]
		for i in range(0, raw.size(), 2):
			var p := Vector2(float(raw[i]), float(raw[i + 1]))
			if (id == "real_16" and p.distance_to(N_END) < 0.05) or (id == "real_14" and p.distance_to(S_END) < 0.05):
				found += 1
	fits = found == 2
	for t: float in [0.1, 0.5, 0.9]:
		grounds.append(ground(ln * t, 0.6))
	_muro()
	_portada(GATE_B)
	_portada(GATE_A)
	_postigo()
	_albardilla()
	_cables()
	_esquina()
	_commit()
	_prism([Vector2(-0.05, -BACK), Vector2(ln + 0.05, -BACK), Vector2(ln + 0.05, -BACK - THICK), Vector2(-0.05, -BACK - THICK)], -2.0, COPE)

## how high the street is at a spot along the wall, before it
func _gx(x: float) -> float:
	return ground(x, 0.3)

# ---------------- the wall ----------------
func _muro() -> void:
	var holes: Array = []
	for o: Array in [GATE_B, GATE_A]:
		holes.append([float(o[0]), float(o[1]), float(o[2])])
	holes.append([float(DOOR[0]), float(DOOR[1]), float(DOOR[2])])
	var x := -0.08                          # (its ends run a little into the two houses)
	var zb := -BACK - THICK
	for h: Array in holes:
		var x0: float = h[0]
		var x1: float = h[1]
		var g := _gx((x0 + x1) / 2.0)
		box(x, -1.5, zb, x0 - x, TOPW + 1.5, THICK, "cal")
		box(x0, g + float(h[2]), zb, x1 - x0, TOPW - g - float(h[2]), THICK, "cal")       # over it
		box(x0, -1.5, zb, x1 - x0, 1.5 + g - 0.03, THICK, "cal")                           # under its sill
		box(x0, g - 0.02, zb, x1 - x0, 0.04, THICK + 0.03, "piedra")                       # the sill, worn stone
		_zocalo(x, x0)
		x = x1
		openings += 1
		feet.append(g)
	box(x, -1.5, zb, ln + 0.08 - x, TOPW + 1.5, THICK, "cal")
	_zocalo(x, ln)

func _zocalo(x0: float, x1: float) -> void:
	var a := maxf(x0, 0.0)
	var g := _gx((a + x1) / 2.0)
	box(a, -1.5, -BACK, x1 - a, 1.5 + ZOC + g, 0.03, "piedra")
	box(a, -1.5, -BACK - THICK - 0.03, x1 - a, 1.5 + 0.35 + g, 0.03, "piedra")          # (a low one behind, the yard's)

# ---------------- the gates ----------------
## a big gate of two leaves of chevron planks between rows of nails, shut, its wicket in the southern leaf
func _portada(o: Array) -> void:
	var x0: float = o[0]
	var x1: float = o[1]
	var g := _gx((x0 + x1) / 2.0)
	var h: float = o[2]
	var mid: float = o[3]
	var z := -BACK - 0.16                   # the leaves' face, set back in the opening
	for k in range(2):
		var a: float = x0 if k == 0 else mid
		var b: float = mid if k == 0 else x1
		box(a + 0.005, g, z - 0.07, b - a - 0.01, h - 0.005, 0.07, WOOD)
		leaves += 1
		var y0 := g + 0.02
		var y1 := g + h - 0.02
		var cuts := [0.0, 0.27, 0.52, 0.76, 1.0]
		for i in range(4):
			var ya := lerpf(y0, y1, cuts[i])
			var yb := lerpf(y0, y1, cuts[i + 1])
			if i == 0:
				_tablas(a + 0.04, b - 0.04, ya, yb, z)
			else:
				_espiga(a + 0.04, b - 0.04, ya, yb, z, (1.0 if (k + i) % 2 == 0 else -1.0))
		for i in range(1, 4):                # the nailed battens between the bands
			var yc := lerpf(y0, y1, cuts[i])
			box(a + 0.045, yc - 0.035, z, b - a - 0.09, 0.07, 0.01, WOOD_D)
			studs(a + 0.04, b - 0.04, yc - 0.01, yc + 0.01, z + 0.01, int((b - a) / 0.11), 1, NAIL)
		box(a + 0.005, g, z, 0.04, h, 0.012, WOOD_D)          # the leaf's edges
		box(b - 0.045, g, z, 0.04, h, 0.012, WOOD_D)
		box(a + 0.045, g + h - 0.055, z, b - a - 0.09, 0.05, 0.012, WOOD_D)
		studs(a + 0.025, a + 0.025, g + 0.1, g + h - 0.1, z + 0.012, 1, int(h / 0.2), NAIL)
		studs(b - 0.025, b - 0.025, g + 0.1, g + h - 0.1, z + 0.012, 1, int(h / 0.2), NAIL)
		for yy: float in [0.35, 1.2, 2.0]:   # the back: plain boards and battens, for the yard
			box(a + 0.03, g + yy, z - 0.1, b - a - 0.06, 0.12, 0.03, WOOD_D)
	var w: Array = o[4]
	if not w.is_empty():                     # the wicket: its outline cut in the leaf, a ring to pull it by
		var wa: float = w[0]
		var wb: float = w[1]
		var wt: float = g + float(w[2])
		box(wa - 0.025, g, z + 0.004, 0.025, wt - g, 0.012, JOINT)
		box(wb, g, z + 0.004, 0.025, wt - g, 0.012, JOINT)
		box(wa - 0.025, wt, z + 0.004, wb - wa + 0.05, 0.025, 0.012, JOINT)
		box(wa + 0.1, g + 0.98, z + 0.016, 0.045, 0.045, 0.02, NAIL)
		wickets += 1
	box(mid - 0.012, g, z + 0.001, 0.024, h - 0.005, 0.016, JOINT)           # where the leaves meet

## planks laid on the slant, a band of a leaf: `s` +1 rising to the south, -1 to the north
func _espiga(x0: float, x1: float, y0: float, y1: float, z: float, s: float) -> void:
	var hh := y1 - y0
	var c := x0 - hh
	while c < x1 + hh:
		var xa: float
		var xb: float
		var ya: float
		var yb: float
		if s > 0.0:
			xa = maxf(c, x0)
			xb = minf(c + hh, x1)
			ya = y0 + (xa - c)
			yb = y0 + (xb - c)
		else:
			xa = maxf(c - hh, x0)
			xb = minf(c, x1)
			ya = y0 + (c - xa)
			yb = y0 + (c - xb)
		if xb - xa > 0.03:
			bar(Vector3(xa, ya, z + 0.004), Vector3(xb, yb, z + 0.004), 0.006, 0.014, JOINT)
		c += 0.17

## upright planks at the foot of a leaf
func _tablas(x0: float, x1: float, y0: float, y1: float, z: float) -> void:
	var n := maxi(2, int((x1 - x0) / 0.12))
	for i in range(1, n):
		var x := lerpf(x0, x1, float(i) / n)
		box(x - 0.007, y0, z + 0.001, 0.014, y1 - y0, 0.006, JOINT)

## the narrow door: one leaf of diamond-point panels, set deep
func _postigo() -> void:
	var x0: float = DOOR[0]
	var x1: float = DOOR[1]
	var g := _gx((x0 + x1) / 2.0)
	var h: float = DOOR[2]
	var z := -BACK - 0.2
	box(x0 + 0.005, g, z - 0.07, x1 - x0 - 0.01, h - 0.005, 0.07, WOOD)
	leaves += 1
	box(x0 + 0.005, g, z, 0.06, h, 0.02, WOOD_D)              # its stiles and rails
	box(x1 - 0.065, g, z, 0.06, h, 0.02, WOOD_D)
	var n := 6
	var pa := g + 0.12
	var pb := g + h - 0.1
	for i in range(n + 1):
		box(x0 + 0.005, lerpf(pa, pb, float(i) / n) - 0.03, z, x1 - x0 - 0.01, 0.05, 0.02, WOOD_D)
	for i in range(n):                      # the points
		var ya := lerpf(pa, pb, float(i) / n) + 0.025
		var yb := lerpf(pa, pb, float(i + 1) / n) - 0.03
		var a := Vector3(x0 + 0.075, ya, z + 0.005)
		var b := Vector3(x1 - 0.075, ya, z + 0.005)
		var c := Vector3(x1 - 0.075, yb, z + 0.005)
		var d := Vector3(x0 + 0.075, yb, z + 0.005)
		var top := Vector3((a.x + b.x) / 2.0, (ya + yb) / 2.0, z + 0.09)
		for e: Array in [[a, b, 0x271d16], [b, c, 0x4a382b], [c, d, 0x6e5443], [d, a, 0x3e2f24]]:      # (lit from above: the upper facet pale, the lower dark)
			var p: Vector3 = e[0]
			var q: Vector3 = e[1]
			tri(p, q, top, int(e[2]), (q - p).cross(top - p).normalized())
	box(x0 + 0.08, g + 1.0, z + 0.02, 0.05, 0.05, 0.03, NAIL)   # the keyhole's plate
	studs(x0 + 0.03, x1 - 0.03, g + h - 0.06, g + h - 0.04, z + 0.02, 3, 1, NAIL)

# ---------------- the coping ----------------
## old curved tiles over the top of the wall, a slope to the street and one to the yard
func _albardilla() -> void:
	var zf := -BACK + OVER
	var zb := -BACK - THICK - OVER
	var zr := -BACK - THICK / 2.0
	var a := -0.06
	var b := ln + 0.06
	box(a, TOPW, -BACK, b - a, 0.05, OVER, "cal")            # the eaves' undersides, white
	box(a, TOPW, zb, b - a, 0.05, OVER, "cal")
	roof([Vector3(a, TOPW + 0.05, zf), Vector3(b, TOPW + 0.05, zf), Vector3(b, COPE, zr), Vector3(a, COPE, zr)])
	roof([Vector3(a, COPE, zr), Vector3(b, COPE, zr), Vector3(b, TOPW + 0.05, zb), Vector3(a, TOPW + 0.05, zb)])
	var x := a + 0.02
	while x < b - 0.12:                     # the tiles' noses along the street
		box(x, TOPW - 0.01, zf - 0.08, 0.16, 0.1, 0.1, TEJA)
		box(x, TOPW - 0.01, zb - 0.02, 0.16, 0.1, 0.1, TEJA)
		x += 0.2
	bar(Vector3(a, COPE + 0.03, zr), Vector3(b, COPE + 0.03, zr), 0.2, 0.09, TEJA)   # the ridge's tiles

# ---------------- the cables ----------------
## the town's cables come off the big house's front, round its corner and along under the coping
func _cables() -> void:
	var y := TOPW - 0.2
	var cas_y := y
	var rc = W.get("real_casona")
	if rc != null:
		cas_y = float(rc.F1) - 0.5 + (float(rc.level) - level)
	var n := maxi(1, int(round(ln / 2.5)))
	for k in range(2):
		var dz := 0.05 + k * 0.035
		bar(Vector3(ln + 0.02, cas_y + k * 0.03, dz), Vector3(ln - 0.08, y + k * 0.03, -BACK + dz), 0.022, 0.022, CABLE)
		for i in range(n):
			var a := lerpf(ln - 0.08, 0.1, float(i) / n)
			var b := lerpf(ln - 0.08, 0.1, float(i + 1) / n)
			var m := (a + b) / 2.0
			bar(Vector3(a, y + k * 0.03, -BACK + dz), Vector3(m, y - 0.06 + k * 0.03, -BACK + dz), 0.022, 0.022, CABLE)
			bar(Vector3(m, y - 0.06 + k * 0.03, -BACK + dz), Vector3(b, y + k * 0.03, -BACK + dz), 0.022, 0.022, CABLE)
	for i in range(n + 1):
		box(lerpf(ln - 0.08, 0.1, float(i) / n) - 0.02, y - 0.03, -BACK, 0.04, 0.1, 0.1, CABLE)

## the big house's grey foot turns its corner on to the strip of its side the recess leaves bare
func _esquina() -> void:
	var g := _gx(ln - 0.2)
	var rc = W.get("real_casona")
	var top := 0.9 + g
	if rc != null:
		top = float(rc.PLINTH) + ground(ln - 0.1, -0.15)
	box(ln - 0.04, -1.5, -BACK, 0.06, 1.5 + top, BACK - 0.001, "piedra")
