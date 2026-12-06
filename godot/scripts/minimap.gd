extends Control
## Draws the street map: a small north-up minimap around the player, or the whole town when full = true.

var full := false
var zoom := 1.0              # (the whole town: how much closer, and how far from its middle; game.gd _map_nav)
var pan := Vector2.ZERO
var center := Vector2.ZERO
var heading := 0.0
var round := false           # on its plate: no frame of its own, and it turns so that the way you look is up
var spin := 0.0              # ...which is this way (the camera's heading)
var dark_gps := false        # sleek dark modern satnav palette for in-dash car GPS screens (Edison, Julietta)
var radius := 150.0
var target = null            # Vector2 or null
var target_door := false     # the target is a shop's door, the person inside it (game.gd guide_door): a door in the green dot
var givers: Array = []       # [where, round photo (or null)]: who has a mission for you (marcas.gd)
var cars: Array = []
var cops: Array = []
var repairs: Array = []
var ramps: Array = []
var spray: Array = []        # walls La Chiki told you of, not yours yet (pintadas.gd hinted)
var saffron_shops: Array = [] # the saffron sellers, once Tía Paca has told you of them (azafran.gd): a saffron circle each
var clothes_shops: Array = [] # the clothes, accessories and shoe shops, once Josefa's Vizum has opened them: [{p, kind}] (tiendas_ropa.gd)
var race_route := PackedVector2Array() # street race circuit / sprint polyline (xandro.gd)
var race_cars: Array = []     # street race rival dots: [[Vector2 pos, Color col], ...] (xandro.gd)
var coop_players: Array = []  # co-op peer dots: [{p, name, color, indoors}, ...] (coop.gd)
var blink := false
var missions: Array = []     # selectable missions on the big map: [{id, label, p}, ...]
var tracked_id := "auto"
var map_sel := 0
var marking := false            # the big map: moving the cross to put your marker (game.gd _map_mark), the list let go
var view := 0                # the big map's view: 0 misiones, 1 vecinos (mapa_vistas.gd; game.gd set_map_view)
var people: Array = []       # in Vecinos: [where, photo or null, id, something for you now, name] (mapa_vistas.gd marks)
var _tab_rects: Array = []   # the views' tabs, Rect2 in local coordinates
var _row_first := 0          # the first row of the list drawn (a long list scrolls with the one picked)
var _row_rects: Array = []   # Rect2 in local coordinates for mouse/touch click
var _giver_hits: Array = []  # [Vector2 local_pos, float radius, String giver_id]
var last_draw_us := 0        # how long its last drawing took, in microseconds (selftest --mapa-zoom)
var _passes := [[], [], []]  # segments by road kind: asphalt, dirt, footpath
const CELL := 90.0
var _seg_cells := [{}, {}, {}]      # the same, by map cell: Vector2i -> Array (so the minimap only looks at what is near)
var _ring_cells := {}
# The whole town on the big map (full), in metres and put together once: each drawing then only places and scales
# it (the user, 28 Nov 2026: «El juego se ralentiza hasta debajo de los 5 fps cuando hago zoom o muevo el mapa» --
# every drawing went through the 42,000 corners of the blocks and the 7,500 bits of street one by one, in GDScript)
var _town_built := false
var _blk_lines := PackedVector2Array()   # every edge of every block, two points a line
var _road_lines: Array = []              # [kind, half width, PackedVector2Array]: the streets by kind and width, as drawn
var _extras_src = null                   # (the extras they were made from: zonas.gd puts in a new array each time)
var _extras_lines: Array = []            # [kind, half width, PackedVector2Array]: runs of the zones' lines, in their order
# ...drawn on a layer of their own under the map's marks (_town): moving the map only moves it, and it is drawn again
# only when the zoom has changed by more than TOWN_REDO (its line widths are in pixels at the zoom it was drawn at)
var _town: Node2D = null
var _town_k := 0.0                       # the pixels a metre it was drawn at
var town_draws := 0                      # how many times it has been drawn (selftest --mapa-zoom)
const TOWN_REDO := 0.12
## What stands off the town's own plan, drawn as its streets and blocks are (zonas.gd fills it once, _plan: the
## cemetery's zone -- its road, the A-4, the cemetery's wall, the solar plant; Pretil, 25 Nov 2026, lines put in only).
## Each: [kind, PackedVector2Array of points no farther apart than some 30 m, half its width in metres]; kind 0 to 2 a
## road as the town's (asphalt, dirt, footpath), 3 an outline as a block's.
static var extras: Array = []

const INK := Color("3a2a12")
const GOLD := Color("f2c230")

## the gold coin of radius r at `at`, with a darker rim and ring (the peseta, and the shops' icons on it)
func _coin(at: Vector2, r: float) -> void:
	draw_circle(at, r + 1.2, INK)
	draw_circle(at, r, Color("c99419"))
	draw_circle(at, r * 0.8, GOLD)
	draw_arc(at, r * 0.8, 0.0, TAU, 24, Color("b07d12"), maxf(1.0, r * 0.08), true)

## The shops' icons (the user, 23 Nov 2026: "iconos para el mapa para las tiendas de ropa, de complementos y
## zapaterías. Que encajen con nuestro estilo"): the coin of the peseta, which the user chose for them first, and on it
## in ink what they sell: a shirt (ropa), a ring with its stone (complementos), an ordinary shoe (zapatos). The user
## asked for the ring over the handbag drawn first ("Figuras más reconocibles"), and for an ordinary shoe over the heeled
## boot that came next ("la bota está rara. Mejor un icono de zapato normal").
## The shapes are in units of the coin's radius, y down (drawn first in tools/iconos_mapa.py).
const SHIRT := [Vector2(-0.17, -0.52), Vector2(-0.40, -0.44), Vector2(-0.66, -0.16), Vector2(-0.48, 0.0), Vector2(-0.33, -0.12),
	Vector2(-0.33, 0.52), Vector2(0.33, 0.52), Vector2(0.33, -0.12), Vector2(0.48, 0.0), Vector2(0.66, -0.16), Vector2(0.40, -0.44),
	Vector2(0.17, -0.52), Vector2(0.09, -0.40), Vector2(0.0, -0.37), Vector2(-0.09, -0.40)]
const GEM := [Vector2(-0.17, -0.62), Vector2(0.17, -0.62), Vector2(0.33, -0.46), Vector2(0.0, -0.12), Vector2(-0.33, -0.46)]
const SHOE := [Vector2(-0.62, -0.28), Vector2(-0.32, -0.20), Vector2(-0.06, -0.34), Vector2(0.20, -0.20), Vector2(0.44, -0.08),
	Vector2(0.60, 0.05), Vector2(0.64, 0.19), Vector2(0.60, 0.28), Vector2(0.0, 0.28), Vector2(-0.20, 0.17), Vector2(-0.30, 0.17),
	Vector2(-0.30, 0.34), Vector2(-0.60, 0.34), Vector2(-0.64, 0.06)]

func _glyph(at: Vector2, r: float, pts: Array) -> void:
	var out := PackedVector2Array()
	for q in pts:
		out.append(at + q * r)
	draw_colored_polygon(out, INK)

func _shop_icon(at: Vector2, r: float, kind: String) -> void:
	match kind:
		"ropa":
			_coin(at, r)
			_glyph(at, r, SHIRT)
		"complementos":
			_coin(at, r)
			var band := PackedVector2Array()                 # the band, an oval: seen a little from above
			for i in range(25):
				var t := TAU * i / 24.0
				band.append(at + Vector2(cos(t) * 0.44, 0.2 + sin(t) * 0.30) * r)
			draw_polyline(band, INK, maxf(1.5, r * 0.17), true)
			_glyph(at, r, GEM)                               # the stone sat on it, cut
			draw_line(at + Vector2(-0.33, -0.46) * r, at + Vector2(0.33, -0.46) * r, GOLD, maxf(1.0, r * 0.06), true)
		"zapatos":
			_coin(at, r)
			_glyph(at, r, SHOE)
			draw_line(at + Vector2(0.0, 0.19) * r, at + Vector2(0.58, 0.19) * r, GOLD, maxf(1.0, r * 0.07), true)      # the welt of its sole
		"gafas":                                         # the opticians: a pair of round glasses on the coin
			_coin(at, r)
			var w := maxf(1.4, r * 0.15)
			for sx in [-1.0, 1.0]:
				draw_arc(at + Vector2(sx * 0.3, 0.08) * r, r * 0.22, 0.0, TAU, 18, INK, w, true)
			draw_arc(at + Vector2(0.0, 0.08) * r, r * 0.1, PI * 1.15, PI * 1.85, 6, INK, w * 0.8, true)      # the bridge
			draw_line(at + Vector2(-0.52, 0.02) * r, at + Vector2(-0.66, -0.1) * r, INK, w * 0.8, true)      # the arms
			draw_line(at + Vector2(0.52, 0.02) * r, at + Vector2(0.66, -0.1) * r, INK, w * 0.8, true)
		_:
			_peseta(at, r)

## a peseta of radius r at `at`: the gold coin, and on it a dark P with two strokes across
func _peseta(at: Vector2, r: float) -> void:
	var ink := INK
	_coin(at, r)
	var w: float = maxf(1.4, r * 0.17)
	var x0: float = at.x - r * 0.28
	var top: float = at.y - r * 0.5
	var bot: float = at.y + r * 0.52
	draw_line(Vector2(x0, top), Vector2(x0, bot), ink, w, true)          # the stem
	var bc := Vector2(x0 + r * 0.16, at.y - r * 0.22)                      # the bowl, to the right of it
	draw_arc(bc, r * 0.28, -PI / 2.0, PI / 2.0, 12, ink, w, true)
	draw_line(Vector2(x0, top), Vector2(bc.x, top), ink, w, true)
	draw_line(Vector2(x0, bc.y + r * 0.28), Vector2(bc.x, bc.y + r * 0.28), ink, w, true)
	for yy in [at.y - r * 0.3, at.y - r * 0.12]:                         # struck through, twice
		draw_line(Vector2(at.x - r * 0.52, yy), Vector2(at.x + r * 0.42, yy), ink, maxf(1.0, w * 0.7), true)

func _cell(p: Vector2) -> Vector2i:
	return Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL)))

func _ready() -> void:
	clip_contents = true
	for s in MapData.segs:
		_passes[s.road["k"]].append(s)
		var cells: Dictionary = _seg_cells[s.road["k"]]
		var key := _cell((s.a + s.b) / 2.0)
		if not cells.has(key):
			cells[key] = []
		cells[key].append(s)
	for ring in MapData.outlines:
		var key2 := _cell(ring[0])
		if not _ring_cells.has(key2):
			_ring_cells[key2] = []
		_ring_cells[key2].append(ring)
	if full:
		_town = Node2D.new()
		_town.name = "Pueblo"
		_town.show_behind_parent = true      # (under everything the map draws itself: the route, the marks, the list)
		_town.draw.connect(_draw_town)
		add_child(_town)

func _build_town() -> void:
	_town_built = true
	_blk_lines = PackedVector2Array()
	for ring in MapData.outlines:
		var n: int = ring.size()
		for i in range(n):
			_blk_lines.append(ring[i])
			_blk_lines.append(ring[(i + 1) % n])
	_road_lines = []
	for pass_i in [1, 2, 0]:                    # (the same order as before: dirt, then footpaths, the asphalt on top)
		var by := {}
		var widths: Array = []
		for s in _passes[pass_i]:
			if not by.has(s.hw):
				by[s.hw] = []
				widths.append(s.hw)
			var into: Array = by[s.hw]
			into.append(s.a)
			into.append(s.b)
		for w in widths:
			_road_lines.append([pass_i, float(w), PackedVector2Array(by[w])])

func _build_extras() -> void:
	_extras_src = extras
	_extras_lines = []
	var run: Array = []
	var key := ""
	for zx in extras:                           # (one run while the kind and the width stay the same: drawn in the same order)
		var zpts: PackedVector2Array = zx[1]
		var k2 := "%d|%s" % [int(zx[0]), str(float(zx[2]))]
		if k2 != key:
			if not run.is_empty():
				_extras_lines[-1][2] = PackedVector2Array(run)
			key = k2
			run = []
			_extras_lines.append([int(zx[0]), float(zx[2]), PackedVector2Array()])
		for zi in range(zpts.size() - 1):
			run.append(zpts[zi])
			run.append(zpts[zi + 1])
	if not run.is_empty():
		_extras_lines[-1][2] = PackedVector2Array(run)

func _draw_town() -> void:
	if not _town_built:
		_build_town()
	if not is_same(extras, _extras_src):
		_build_extras()
	town_draws += 1
	var k := maxf(_town_k, 0.0001)
	var cols := [Color("66758c"), Color("2d3544"), Color("3e495c")] if dark_gps else [Color("fffdf6"), Color("cdb07a"), Color("f3ead2")]
	var blk_line := Color("273142") if dark_gps else Color("b79c6e")
	var far := 20000.0                          # (the ground: well past anywhere the map can be moved to)
	_town.draw_rect(Rect2(MapData.xmin - far, MapData.zmin - far, MapData.xmax - MapData.xmin + far * 2.0, MapData.zmax - MapData.zmin + far * 2.0),
		Color("11161f") if dark_gps else Color("e9d9a6"))
	if _blk_lines.size() > 1:                    # city blocks
		_town.draw_multiline(_blk_lines, blk_line, 1.0 / k)
	for rl in _road_lines:
		var kind: int = rl[0]
		_town.draw_multiline(rl[2], cols[kind], maxf(2.0 if kind == 0 else 1.0, float(rl[1]) * 2.0 * k * 0.8) / k)
	for ex in _extras_lines:                     # (off the town's plan: the zones' roads and outlines, zonas.gd _plan)
		var ek: int = ex[0]
		if (ex[2] as PackedVector2Array).size() > 1:
			_town.draw_multiline(ex[2], cols[ek] if ek < 3 else blk_line, maxf(2.0 if ek == 0 else 1.0, float(ex[1]) * 2.0 * k * 0.8) / k)

func _draw() -> void:
	var t_us := Time.get_ticks_usec()
	var sz := size
	var k: float
	var c: Vector2
	if full:
		k = minf(sz.x / (MapData.xmax - MapData.xmin), sz.y / (MapData.zmax - MapData.zmin)) * zoom
		c = Vector2((MapData.xmin + MapData.xmax) / 2.0, (MapData.zmin + MapData.zmax) / 2.0) + pan
	else:
		k = sz.x / (2.0 * radius)
		c = center
	var half := sz / 2.0
	var mid := half                               # (the middle of the control, whatever the turning does to `half`)
	if _town == null:
		draw_rect(Rect2(Vector2.ZERO, sz), Color("11161f") if dark_gps else Color("e9d9a6"))
	if round and not full:                        # from here on everything is drawn from the middle, turned
		draw_set_transform(half, spin - PI, Vector2.ONE)
		half = Vector2.ZERO
	var reach := (radius + 60.0) * (radius + 60.0)
	var cols := [Color("66758c"), Color("2d3544"), Color("3e495c")] if dark_gps else [Color("fffdf6"), Color("cdb07a"), Color("f3ead2")]
	var blk_line := Color("273142") if dark_gps else Color("b79c6e")
	var blk_fill := Color("19202c")
	var bare: bool = full and view > 0            # (a view of people: the town and their faces, nothing else on it)
	if full:                                      # (the town: its layer, placed and scaled; drawn again only for a new zoom)
		var redo: bool = _town_k <= 0.0 or absf(k / _town_k - 1.0) > TOWN_REDO or not is_same(extras, _extras_src)
		if redo:
			_town_k = k
			_town.queue_redraw()
		_town.position = half - c * k
		_town.scale = Vector2(k, k)
	else:
		var here := _cell(c)
		var span := int(ceil((radius + 60.0) / CELL))
		for cx in range(here.x - span, here.x + span + 1):
			for cy in range(here.y - span, here.y + span + 1):
				for ring in _ring_cells.get(Vector2i(cx, cy), []):
					if ring[0].distance_squared_to(c) > reach:
						continue
					var pts := PackedVector2Array()
					for q in ring:
						pts.append((q - c) * k + half)
					if dark_gps and pts.size() >= 3:
						draw_colored_polygon(pts, blk_fill)
					pts.append(pts[0])
					draw_polyline(pts, blk_line, 1.0)
		for pass_i in [1, 2, 0]:
			var cells: Dictionary = _seg_cells[pass_i]
			for cx in range(here.x - span, here.x + span + 1):
				for cy in range(here.y - span, here.y + span + 1):
					for s in cells.get(Vector2i(cx, cy), []):
						if s.a.distance_squared_to(c) > reach:
							continue
						draw_line((s.a - c) * k + half, (s.b - c) * k + half, cols[pass_i], maxf((2.6 if dark_gps else 2.0) if pass_i == 0 else 1.0, s.hw * 2.0 * k * 0.8))
	for zx in (extras if not full else []):        # (off the town's plan: the zones' roads and outlines, zonas.gd _plan)
		var zpts: PackedVector2Array = zx[1]
		var zkind: int = zx[0]
		var zcol: Color = cols[zkind] if zkind < 3 else blk_line
		var zwide: float = maxf(2.0 if zkind == 0 else 1.0, float(zx[2]) * 2.0 * k * 0.8)
		for zi in range(zpts.size() - 1):
			if not full and zpts[zi].distance_squared_to(c) > reach:
				continue
			draw_line((zpts[zi] - c) * k + half, (zpts[zi + 1] - c) * k + half, zcol, zwide)
	var pts: PackedVector2Array = MapData.route_pts
	if pts.size() > 1:
		var line := PackedVector2Array()
		line.append((center - c) * k + half)
		for q in pts:
			line.append((q - c) * k + half)
		if dark_gps:
			draw_polyline(line, Color(0.18, 0.58, 1.0, 0.35), 8.5, true)
			draw_polyline(line, Color("389cff"), 4.0, true)
		else:
			draw_polyline(line, Color("2fb84a"), 4.0)          # (the way to what you are after: green, as everything that is: 16 Nov 2026)
	if race_route.size() > 1 and not bare:
		var rline := PackedVector2Array()
		for q in race_route:
			rline.append((q - c) * k + half)
		draw_polyline(rline, Color(0.15, 0.1, 0.04, 0.65), 6.0, true)
		draw_polyline(rline, Color("f5b922"), 3.4, true)
	for q in (cars if not bare else []):
		if not full and q.distance_squared_to(c) > reach:
			continue
		draw_rect(Rect2((q - c) * k + half - Vector2(2, 2), Vector2(4, 4)), Color("7b5ea7"))
	for q in (repairs if not bare else []):           # talleres / gasolineras
		draw_rect(Rect2((q - c) * k + half - Vector2(4, 4), Vector2(8, 8)), Color("21b6d7"))
	for q in (ramps if not bare else []):
		var rp: Vector2 = (q - c) * k + half
		draw_colored_polygon(PackedVector2Array([rp + Vector2(0, -5), rp + Vector2(5, 4), rp + Vector2(-5, 4)]), Color("f28c1e"))
	for q in (spray if not bare else []):             # a wall La Chiki thinks she saw: a spray-paint blot
		var rel: Vector2 = (q - c) * k
		if not full and rel.length() > sz.x / 2.0 - 10.0:
			continue                             # (off the corner map: it is on the big one)
		var sp: Vector2 = rel + half
		draw_circle(sp, 6.0, Color("1a1612"))
		draw_circle(sp, 4.5, Color("e0399b"))
	for q in (saffron_shops if not bare else []):     # a saffron seller: a circle the colour of saffron with its purple flower in the middle
		var rel2: Vector2 = (q - c) * k
		if not full and rel2.length() > sz.x / 2.0 - 10.0:
			continue
		var sq: Vector2 = rel2 + half
		draw_circle(sq, 8.0, Color("1a1612"))
		draw_circle(sq, 6.5, Color("d9461c"))
		draw_circle(sq, 3.0, Color("8a4fb5"))
	for q in (clothes_shops if not bare else []):     # a clothes, accessories or shoe shop: the peseta's coin with what it sells on it
		var rel3: Vector2 = (q["p"] - c) * k
		if not full and rel3.length() > sz.x / 2.0 - 10.0:
			continue
		_shop_icon(rel3 + half, 9.0, String(q["kind"]))
	for q in (cops if not bare else []):              # Los Pitufos
		draw_circle((q - c) * k + half, 5.0, Color("2f6bff") if blink else Color("ffffff"))
	for rc in (race_cars if not bare else []):        # Street race rivals (xandro.gd)
		var rcp: Vector2 = ((rc[0] as Vector2) - c) * k + half
		draw_circle(rcp, 5.2, Color("141210"))
		draw_circle(rcp, 3.8, rc[1] as Color)
	if target != null:
		var tp: Vector2 = (target - c) * k
		var edge := sz.x / 2.0 - (24.0 if round else 8.0)
		if not full and tp.length() > edge:
			tp = tp.normalized() * edge
		if target_door:          # (the person is inside: a door in the green, the way in -- entradas.gd)
			var dc := tp + half
			draw_circle(dc, 10.0, Color("4a3424"))
			draw_circle(dc, 8.0, Color("38d64d"))
			draw_rect(Rect2(dc - Vector2(3.5, 5.5), Vector2(7.0, 10.0)), Color("6b3f22"))
			draw_rect(Rect2(dc - Vector2(3.5, 5.5), Vector2(7.0, 10.0)), Color("f8f2e2"), false, 1.2)
			draw_circle(dc + Vector2(1.6, 0.6), 0.9, Color("f2c94c"))
		else:
			draw_circle(tp + half, 8.0, Color("4a3424"))
			draw_circle(tp + half, 6.0, Color("38d64d"))
	# who has a mission for you: their photo in a circle, kept upright however the map turns; at the edge if far off
	_giver_hits.clear()
	if bare:                    # the people of the view: their photos, a green arrow over whoever has something for you now
		var nfont: Font = ThemeDB.fallback_font
		for pv in people:
			var pat: Vector2 = ((pv[0] as Vector2) - c) * k + mid
			var pr := 13.0
			var pid := String(pv[2])
			var picked: bool = tracked_id == "npc:" + pid
			draw_circle(pat, pr + (4.0 if picked else 1.5), Color("38d64d") if picked else Color("1a1612"))
			if pv.size() > 5 and bool(pv[5]):    # not met yet: a black shape, head and shoulders, on grey (comunidad.gd)
				draw_circle(pat, pr - 1.0, Color("9a9086"))
				draw_circle(pat + Vector2(0.0, -3.2), 4.6, Color("15110e"))
				var sh := PackedVector2Array()
				for kk in range(13):
					var aa: float = PI + PI * kk / 12.0
					sh.append(pat + Vector2(cos(aa) * 8.2, 10.5 + sin(aa) * 8.0))
				var keep := PackedVector2Array()
				for q in sh:
					if q.distance_to(pat) <= pr - 1.0:
						keep.append(q)
					else:
						keep.append(pat + (q - pat).normalized() * (pr - 1.0))
				draw_colored_polygon(keep, Color("15110e"))
			elif pv[1] != null:
				draw_texture_rect(pv[1], Rect2(pat - Vector2(pr, pr), Vector2(pr, pr) * 2.0), false)
			else:
				draw_circle(pat, pr - 1.0, Color("f2e6c8"))
			if bool(pv[3]):
				var tip := pat + Vector2(0.0, -pr - 3.0)
				var tri := PackedVector2Array([tip, tip + Vector2(-6.0, -9.0), tip + Vector2(6.0, -9.0)])
				draw_colored_polygon(tri, Color("38d64d"))
				draw_polyline(tri + PackedVector2Array([tip]), Color("1a1612"), 1.2)
			if zoom >= 2.0 or picked:          # (their names once you come closer, or for the one followed)
				var nm := String(pv[4])
				var nw: float = nfont.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
				var npos := pat + Vector2(-nw / 2.0, pr + 15.0)
				draw_string_outline(nfont, npos, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color("f8f2e2"))
				draw_string(nfont, npos, nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("2a221c"))
			_giver_hits.append([pat, pr + 6.0, "npc:" + pid])
	if not givers.is_empty() and not bare:
		var turn := (spin - PI) if (round and not full) else 0.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for gv in givers:
			var gp: Vector2 = ((gv[0] as Vector2) - c) * k
			var r := 15.0 if full else 13.0
			if not full:
				var edge2 := sz.x / 2.0 - (26.0 if round else 14.0)
				if gp.length() > edge2:
					gp = gp.normalized() * edge2
					r = 10.0
			var at := mid + gp.rotated(turn) if not full else gp + mid
			var gid: String = String(gv[2]) if gv.size() > 2 else ""
			var tracked_here: bool = full and gid != "" and tracked_id == "giver:" + gid
			draw_circle(at, r + (4.0 if tracked_here else 1.5), Color("38d64d") if tracked_here else Color("1a1612"))
			if gv[1] != null:
				draw_texture_rect(gv[1], Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false)
			else:
				draw_circle(at, r - 1.0, Color("f2e6c8"))
			if full and gid != "":
				_giver_hits.append([at, r + 6.0, gid])
		if round and not full:
			draw_set_transform(mid, spin - PI, Vector2.ONE)
	if full:                    # the cross in the middle: where "Marcador aquí" puts your marker
		var cl := 22.0 if marking else 12.0
		if marking:             # (yours to move: bigger, in a ring, in the objective's green)
			draw_arc(mid, 15.0, 0.0, TAU, 32, Color("1d6b2e"), 4.5, true)
			draw_arc(mid, 15.0, 0.0, TAU, 32, Color("2fb84a"), 2.5, true)
		draw_line(mid - Vector2(cl, 0), mid + Vector2(cl, 0), Color("4a3424"), 2.0)
		draw_line(mid - Vector2(0, cl), mid + Vector2(0, cl), Color("4a3424"), 2.0)
	if not coop_players.is_empty():
		var turn_cp := (spin - PI) if (round and not full) else 0.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var cfont: Font = ThemeDB.fallback_font
		for cp in coop_players:
			var dp: Vector2 = ((cp["p"] as Vector2) - c) * k
			if not full:
				var edge_cp := sz.x / 2.0 - (24.0 if round else 12.0)
				if dp.length() > edge_cp:
					dp = dp.normalized() * edge_cp
			var at_cp := mid + dp.rotated(turn_cp) if not full else dp + mid
			var pr_cp := 7.5 if full else 6.0
			draw_circle(at_cp, pr_cp + 2.0, Color("1a1612"))
			draw_circle(at_cp, pr_cp, cp["color"])
			if bool(cp.get("indoors", false)):
				draw_circle(at_cp, pr_cp * 0.45, Color.WHITE)
			if full:
				var cnm := String(cp.get("name", ""))
				if cnm != "":
					var cnw: float = cfont.get_string_size(cnm, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
					var cnpos := at_cp + Vector2(-cnw / 2.0, pr_cp + 15.0)
					draw_string_outline(cfont, cnpos, cnm, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color("f8f2e2"))
					draw_string(cfont, cnpos, cnm, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("2a221c"))
		if round and not full:
			draw_set_transform(mid, spin - PI, Vector2.ONE)
	var pp := (center - c) * k + half
	var arrow := PackedVector2Array()
	for v in [Vector2(0, -10), Vector2(7, 8), Vector2(0, 4), Vector2(-7, 8)]:
		arrow.append(pp + v.rotated(PI - heading))
	draw_colored_polygon(arrow, Color("2ea4ff") if dark_gps else Color("e8553d"))
	draw_polyline(arrow + PackedVector2Array([arrow[0]]), Color.WHITE, 1.8 if dark_gps else 1.5, true)
	if not round:
		draw_rect(Rect2(Vector2.ZERO, sz), Color("4a3424"), false, 4.0)
	_row_rects.clear()
	_tab_rects.clear()
	if full:
		_tabs(sz)
	if full and not missions.is_empty():
		var font: Font = ThemeDB.fallback_font
		var pw := minf(310.0, sz.x * 0.36)
		var row_h := 32.0
		var fits: int = maxi(3, int((sz.y - 14.0 - 54.0 - 52.0) / row_h))      # (above the foot's line: the rest scrolls)
		var shown: int = mini(missions.size(), fits)
		_row_first = clampi(map_sel - shown / 2, 0, missions.size() - shown)
		var ph := 42.0 + shown * row_h + 12.0
		var box := Rect2(14.0, 14.0, pw, ph)
		draw_rect(Rect2(box.position + Vector2(4, 5), box.size), Color(0, 0, 0, 0.25))
		draw_rect(box, Color("f8f2e2eb"))
		draw_rect(box, Color("4a3424"), false, 2.5)
		draw_string(font, box.position + Vector2(14.0, 26.0), Loc.t("map_missions" if view == 0 else "map_view_title_%d" % view), HORIZONTAL_ALIGNMENT_LEFT, pw - 24.0, 16, Color("4a3424"))
		if _row_first > 0:
			draw_string(font, box.position + Vector2(pw - 26.0, 26.0), "▲", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("8a7a5e"))
		if _row_first + shown < missions.size():
			draw_string(font, box.position + Vector2(pw - 26.0, ph - 4.0), "▼", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("8a7a5e"))
		draw_line(box.position + Vector2(10.0, 34.0), box.position + Vector2(pw - 10.0, 34.0), Color("c9b99a"), 1.5)
		for i in range(_row_first, _row_first + shown):
			var m: Dictionary = missions[i]
			var rr := Rect2(box.position.x + 8.0, box.position.y + 40.0 + (i - _row_first) * row_h, pw - 16.0, row_h - 4.0)
			_row_rects.append(rr)
			var is_tracked: bool = String(m["id"]) == tracked_id
			var is_sel: bool = i == map_sel
			if is_sel:
				draw_rect(rr, Color("f3e2b3"))
				draw_rect(rr, Color("4a3424"), false, 1.5)
			elif is_tracked:
				draw_rect(rr, Color("e4f4df"))
			var dot_col := Color("2fb84a") if (is_tracked and String(m["id"]) != "none") else (Color("c04838") if is_tracked else Color("b7a78a"))
			draw_circle(Vector2(rr.position.x + 12.0, rr.get_center().y), 5.0, dot_col)
			var txt := String(m["label"])
			var most := 30
			if txt.length() > most:
				txt = txt.left(most - 1) + "…"
			draw_string(font, Vector2(rr.position.x + 24.0, rr.position.y + 19.0), txt, HORIZONTAL_ALIGNMENT_LEFT, rr.size.x - 28.0, 14, Color("2a221c"))
		var foot := String(Loc.t(("map_foot_mark" if marking else "map_foot") + ("_touch" if Touch.on else "")))
		var fbox := Rect2(14.0, sz.y - 38.0, sz.x - 28.0, 26.0)
		draw_rect(fbox, Color("f8f2e2e0"))
		draw_rect(fbox, Color("4a3424"), false, 1.5)
		draw_string(font, Vector2(fbox.position.x + 12.0, fbox.position.y + 18.0), foot, HORIZONTAL_ALIGNMENT_LEFT, fbox.size.x - 24.0, 13, Color("4a3424"))

	last_draw_us = Time.get_ticks_usec() - t_us
## the big map: the point of the town under its cross (its middle), and under a spot of the screen (null off the town)
func _frame() -> Array:
	var k: float = minf(size.x / (MapData.xmax - MapData.xmin), size.y / (MapData.zmax - MapData.zmin)) * zoom
	var c := Vector2((MapData.xmax + MapData.xmin) / 2.0, (MapData.zmax + MapData.zmin) / 2.0) + pan
	return [k, c]

func cross() -> Vector2:
	return _frame()[1]

func world_at(global_pos: Vector2):
	var f := _frame()
	var w: Vector2 = (global_pos - global_position - size / 2.0) / float(f[0]) + (f[1] as Vector2)
	if w.x < MapData.xmin or w.x > MapData.xmax or w.y < MapData.zmin or w.y > MapData.zmax:
		return null
	return w

func row_at(global_pos: Vector2) -> int:
	var lp := global_pos - global_position
	for i in range(_row_rects.size()):
		if (_row_rects[i] as Rect2).has_point(lp):
			return i + _row_first
	return -1

## the views' tabs along the top, right of the list: the one on in the map's colours, the triggers' names at the ends
func _tabs(sz: Vector2) -> void:
	var font: Font = ThemeDB.fallback_font
	var tw := 132.0
	var th := 30.0
	var hint := 0.0 if Touch.on else 34.0
	var left_x := 14.0 + minf(310.0, sz.x * 0.36) + 14.0
	var right_x := sz.x - (110.0 if Touch.on else 14.0)      # (clear of the phone's Cerrar button)
	var total := tw * 2.0 + hint * 2.0
	var x0 := maxf(left_x, (left_x + right_x) / 2.0 - total / 2.0)
	var y0 := 14.0
	var back := Rect2(x0, y0, total, th)
	draw_rect(Rect2(back.position + Vector2(3, 4), back.size), Color(0, 0, 0, 0.22))
	draw_rect(back, Color("f8f2e2eb"))
	draw_rect(back, Color("4a3424"), false, 2.0)
	if hint > 0.0:
		var pad: bool = Controls.pad
		draw_string(font, Vector2(x0 + 6.0, y0 + 20.0), "LT" if pad else "Z", HORIZONTAL_ALIGNMENT_CENTER, hint - 12.0, 13, Color("8a7a5e"))
		draw_string(font, Vector2(x0 + total - hint + 6.0, y0 + 20.0), "RT" if pad else "X", HORIZONTAL_ALIGNMENT_CENTER, hint - 12.0, 13, Color("8a7a5e"))
	for i in range(2):
		var r := Rect2(x0 + hint + i * tw + 3.0, y0 + 3.0, tw - 6.0, th - 6.0)
		_tab_rects.append(r)
		var on := i == view
		if on:
			draw_rect(r, Color("4a3424"))
		draw_string(font, Vector2(r.position.x, r.position.y + 17.0), Loc.t("map_view_%d" % i), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 14,
			Color("f8f2e2") if on else Color("4a3424"))

func tab_at(global_pos: Vector2) -> int:
	var lp := global_pos - global_position
	for i in range(_tab_rects.size()):
		if (_tab_rects[i] as Rect2).has_point(lp):
			return i
	return -1

func giver_at(global_pos: Vector2) -> String:
	var lp := global_pos - global_position
	var best := ""
	var best_d := INF
	for g in _giver_hits:                        # (the nearest face: at the whole town's zoom they overlap)
		var d: float = lp.distance_to(g[0] as Vector2)
		if d <= float(g[1]) and d < best_d:
			best_d = d
			best = String(g[2])
	return best
