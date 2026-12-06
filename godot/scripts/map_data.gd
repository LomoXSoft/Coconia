extends Node
## Autoload. Loads data/map.json (baked from OpenStreetMap by tools/bake_map.py) and answers
## spatial questions: nearest road, street clearance, GPS route. (Collisions are Godot physics, see world.gd.) Ground positions are Vector2(x, z) in metres.

const CELL := 40.0

## The folder every file baked for the town is read from: map.json, campo.json, sierras.json, aceras_suelos.json. To
## take the game to another town, bake it into a folder of its own and change this one line (data_file() is what
## everybody asks: no script names the folder itself).
const DATA := "res://data/"

func data_file(file: String) -> String:
	return DATA + file

class Seg:
	var a: Vector2
	var b: Vector2
	var hw: float
	var road: Dictionary
	var na: int
	var nb: int

var nodes: Array = []          # Vector2 per road node
var roads: Array = []          # {w, k, h, n, p: PackedInt32Array}
var clr: Array = []            # free half-width of the street at each node (distance to the nearest building)
var walls: Array = []          # per facade style: flat [x1, z1, x2, z2, height, floors, tint, ...]
var roofs_gable: Array = []    # [cx, cz, long, short, rot, h, colour]
var roofs_flat: Array = []     # [h, colour, x, z, x, z, ...]
var outlines: Array = []       # PackedVector2Array per city block (collision + map drawing)
var towers: Array = []
var coop: Dictionary = {}        # the cooperative's frame: {o: [x, z] on the avenue, u: [x, z] north along it, len, depth}
var townhall: Dictionary = {}    # the town hall's frame: {m: [x, z], u: [x, z] along the facade, len, depth}
var wall_y: Array = []           # per facade style: the level each of those walls' buildings stands at
var looks: Array = []            # the houses drawn after the real ones: the look (fachadas.gd) of facade style 7, 8, 9...
var houses: Array = []           # the houses built by hand (casas.gd): {id, o: left end of the front, u: along it, len, h, base}
# the relief: a grid of heights, rg metres apart, starting at (rx0, rz0); inside a square the ground is two flat
# triangles split along the diagonal from its (x0, z0) corner to its (x1, z1) corner
var rh := PackedFloat32Array()
var rg := 12.0
var rx0 := 0.0
var rz0 := 0.0
var rnx := 0
var rnz := 0
var salud: Dictionary = {}       # the health centre's frame: {o: south-west corner, u: east along the Callejón Pando}
var church: Dictionary = {}      # the parish church's frame: {o: south-west corner, u: east along the south wall, len, wid, tower}
var petril: Dictionary = {}      # the Petril's frame (petril.gd): {o: south-west corner of its church, u: east along the church's front}
var molino: Dictionary = {}      # the windmill's (molino.gd): {o: the middle of the mill, u: east along the north wall of its corral}; empty on a map baked without it
var toros: Dictionary = {}       # the old bullring's (toros.gd): {o: the middle of its ring}; empty on a map baked without it
var calasanz: Dictionary = {}    # the nursery school of the Calle del Palo's (calasanz.gd): {o: the north-west corner of its front, u: along the front}; empty on a map baked without it
var caridad: Dictionary = {}     # the hermitage of the Caridad's island (caridad.gd): {o: the hermitage's south-west corner, u: along its south side}; empty on a map baked without it
var mercamona: Dictionary = {}   # the supermarket's (mercamona.gd): {o: the shop's north-west corner, u: along its west side, low: its car park's level}; empty on a map baked without it
var correos: Dictionary = {}     # the post office of the Calle de Zaragoza's (correos.gd): {o: its front's middle}; empty on a map baked without it
var polideportivo: Dictionary = {}   # the Polideportivo Municipal (polideportivo.gd): {o: its north-west corner, u: along its north wall, to the east}; empty on a map baked without it
var veterinario: Dictionary = {} # the veterinary clinic (veterinario.gd): {o: its front's south end, u: along its front, to the north}; empty on a map baked without it
var sorpasso: Dictionary = {}    # the pizzeria of the Paseo del Cristo (sorpasso.gd): {o: its front's east end, u: along its front, to the west}; empty on a map baked before it
var estacion: Dictionary = {}    # the bus station (estacion.gd): {o: the north edge of its roof where the west end begins, u: along the building, to the east}; empty on a map baked without it
var cristobal: Dictionary = {}   # the little hermitage of San Cristóbal (cristobal.gd): {o: its south-west corner, u: the street's way}; empty on a map baked without it
var almazara: Dictionary = {}    # the oil mill of the road to Villacañas (almazara.gd): {o: its corner on the road, u: along its front}; empty on a map baked without it
var cuevas: Dictionary = {}      # the dance hall of the old Madrid-Cádiz road (cuevas.gd): {o: Catastro's north-west corner of the hall, u: along its front}; empty on a map baked without it
var rize: Dictionary = {}        # the Cafetería Rize and its alley, off the Avenida de Juan Carlos I (rize.gd): {o: the corner of the café and the end wall}; empty on a map baked without it
var travesia: Dictionary = {}    # the Travesía del Clavel, a raised walk for people on foot (travesia.gd): {o: the south end of its east row's front, u: north along it}; empty on a map baked without it
var cristoprado: Dictionary = {}   # the hermitage of the Cristo del Prado (cristoprado.gd): {o: the nave's south-west corner, u: its south side's way}; empty on a map baked without it
var residencia: Dictionary = {}   # the old people's home beside it (residencia.gd): {o: its frame's origin}; empty on a map baked without it
var sebastian: Dictionary = {}   # the hermitage of San Sebastián and its park (sebastian.gd): {o: its front's south-west corner, u: the front's way}; empty on a map baked without it
var cultura: Dictionary = {}     # the block of the Casa Grande, the library and the music school (cultura.gd): {o: its north-west corner}; empty on a map baked without it
var merkocarry: Dictionary = {}  # the supermarket of the Calle de Santa Ana's (merkocarry.gd): {o: the middle of its front}; empty on a map baked without it
var masahorro: Dictionary = {}   # the supermarket of the Calle de las Viñas's (masahorro.gd): {o: the corner of its front on the Noria, u: along the front}; empty on a map baked without it
var noche: Dictionary = {}       # the Noche of the Calle del Teniente Infante's (noche.gd): {o: the east end of its front, u: along the front}; empty on a map baked without it
var cuartel: Dictionary = {}     # the barracks' (cuartel.gd): {o: the north end of its main front, u: along that front}; empty on a map baked without it
var colegio: Dictionary = {}     # the old school's (colegio.gd): {o: the south-west corner of its west tower, u: along its front}; empty on a map baked without it
var santaana: Dictionary = {}    # the convent of Santa Ana's (santaana.gd): {o: the south end of its front, u: along the front}; empty on a map baked without it
var puente: Dictionary = {}      # the old bridge of the Arroyuelo Medio's (puente.gd): {o: its middle, u: down the bed, top: its deck, pav: [[z, level], ...] the pavements}; empty on a map baked without it
var aceras: Array = []          # high pavements on walls of rubble (aceras_altas.gd): [{street, side, h, w, pts: [[x, z, nx, nz, top, node a, node b, f], ...]}]; empty on a map baked without them
var decks: Array = []            # things people walk over: {o, ax: along it, half, wide (half-width), top: its height, ramp} (the old bridge)
var _blocked := {}               # stretches of street no car can use (Seg -> true)
var garages: Array = []          # the garages you drive into: {id, m: doorway [x, z], n: out into the street, w, d, left, right}
var areas: Array = []
var trees: Array = []
var pois: Array = []
var xmin: float
var xmax: float
var zmin: float
var zmax: float

var segs: Array = []
var _seg_grid := {}
var _node_grid := {}
var _wall_grid := {}
var _seg_of := {}               # Vector2i(lower node, higher node) -> Seg
var _adj: Array = []
var main_comp := PackedByteArray()

var road_hit: Seg = null        # set by road_edge_dist()

var route_active := false
var route_target := Vector2.ZERO
var route_pts := PackedVector2Array()
var _dist := PackedFloat64Array()
var _next := PackedInt32Array()

func _ready() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(data_file("map.json")))
	var nn: Array = data["nodes"]
	for i in range(0, nn.size(), 2):
		nodes.append(Vector2(nn[i], nn[i + 1]))
	for r in data["roads"]:
		var p := PackedInt32Array()
		for v in r["p"]:
			p.append(int(v))
		roads.append({"w": float(r["w"]), "k": int(r["k"]), "h": String(r["h"]), "n": fictional(String(r["n"])), "p": p, "paved": int(r.get("paved", 0)), "ow": int(r.get("ow", 0))})   # (paved 1: a pedestrian street in setts and brick; 2: a lane in grey pavers, closed to traffic -- empedrado.gd)
	clr = data["clr"]
	walls = data["walls"]
	roofs_gable = data["roofs_gable"]
	roofs_flat = data["roofs_flat"]
	towers = data["towers"]
	townhall = data.get("townhall", {})
	coop = data.get("coop", {})
	garages = data.get("garages", [])
	church = data.get("church", {})
	salud = data.get("salud", {})
	petril = data.get("petril", {})
	molino = data.get("molino", {})
	toros = data.get("toros", {})
	puente = data.get("puente", {})
	aceras = data.get("aceras", [])
	calasanz = data.get("calasanz", {})
	caridad = data.get("caridad", {})
	santaana = data.get("santaana", {})
	colegio = data.get("colegio", {})
	cuartel = data.get("cuartel", {})
	mercamona = data.get("mercamona", {})
	masahorro = data.get("masahorro", {})
	merkocarry = data.get("merkocarry", {})
	correos = data.get("correos", {})
	cultura = data.get("cultura", {})
	sebastian = data.get("sebastian", {})
	cristobal = data.get("cristobal", {})
	polideportivo = data.get("polideportivo", {})
	estacion = data.get("estacion", {})
	veterinario = data.get("veterinario", {})
	sorpasso = data.get("sorpasso", {})
	almazara = data.get("almazara", {})
	rize = data.get("rize", {})
	cuevas = data.get("cuevas", {})
	travesia = data.get("travesia", {})
	cristoprado = data.get("cristoprado", {})
	residencia = data.get("residencia", {})
	noche = data.get("noche", {})
	wall_y = data.get("wall_y", [])
	looks = data.get("looks", [])
	houses = data.get("houses", [])
	var rel: Dictionary = data.get("relief", {})
	if not rel.is_empty():
		rg = float(rel["g"]); rx0 = float(rel["x0"]); rz0 = float(rel["z0"])
		rnx = int(rel["nx"]); rnz = int(rel["nz"])
		var hh: Array = rel["h"]
		rh.resize(hh.size())
		for i in range(hh.size()):
			rh[i] = float(hh[i]) * 0.01
	for o in data["outlines"]:
		var ring := PackedVector2Array()
		for i in range(0, o.size(), 2):
			ring.append(Vector2(o[i], o[i + 1]))
		outlines.append(ring)
	areas = data["areas"]
	trees = data["trees"]
	pois = data["pois"]
	var b: Array = data["bounds"]
	xmin = b[0]; xmax = b[1]; zmin = b[2]; zmax = b[3]
	_build_segments()
	_build_graph()
	_measure_town()

## What the game knows of the town without being told its name: where its streets with houses are. A node "of the
## town" is one of a street a car can use with a building within TOWN_ROOM of it; the roads across the fields are not.
## town_centre is the middle of those nodes, town_radius the distance most of them (nine in ten) lie within and
## town_reach how far the farthest is, town_segs the stretches between two of them and town_len what they add up to, in
## metres. The numbers the game used to carry
## for one town (cars within 1150 m, neighbours within 850) come from these now.
const TOWN_ROOM := 14.0
var town_centre := Vector2.ZERO
var town_radius := 0.0
var town_reach := 0.0
var town_segs: Array = []
var town_len := 0.0

func in_town(node: int) -> bool:
	return main_comp[node] == 1 and float(clr[node]) < TOWN_ROOM

func _measure_town() -> void:
	town_segs.clear()
	town_len = 0.0
	var seen := {}
	var sum := Vector2.ZERO
	for s: Seg in segs:
		if not drivable(s) or not in_town(s.na) or not in_town(s.nb):
			continue
		town_segs.append(s)
		town_len += s.a.distance_to(s.b)
		for n: int in [s.na, s.nb]:
			if not seen.has(n):
				seen[n] = true
				sum += nodes[n]
	if seen.is_empty():
		return
	town_centre = sum / float(seen.size())
	var far: Array = []
	for n: int in seen:
		far.append(nodes[n].distance_to(town_centre))
	far.sort()
	town_radius = far[mini(far.size() - 1, int(far.size() * 0.9))]
	town_reach = far[far.size() - 1]

## how high the ground is at a spot
func height(p: Vector2) -> float:
	if rnx == 0:
		return 0.0
	var fx := clampf((p.x - rx0) / rg, 0.0, rnx - 1.001)
	var fz := clampf((p.y - rz0) / rg, 0.0, rnz - 1.001)
	var i := int(fx)
	var j := int(fz)
	fx -= i
	fz -= j
	var o := j * rnx + i
	var a := rh[o]
	var c := rh[o + rnx + 1]
	if fx >= fz:
		var b := rh[o + 1]
		return a + fx * (b - a) + fz * (c - b)
	var d := rh[o + rnx]
	return a + fz * (d - a) + fx * (c - d)

## that spot in the world, `lift` metres above the ground
func at(p: Vector2, lift := 0.0) -> Vector3:
	return Vector3(p.x, height(p) + lift, p.y)

## which way is up there (the ground's normal)
func normal(p: Vector2) -> Vector3:
	if rnx == 0:
		return Vector3.UP
	var fx := clampf((p.x - rx0) / rg, 0.0, rnx - 1.001)
	var fz := clampf((p.y - rz0) / rg, 0.0, rnz - 1.001)
	var i := int(fx)
	var j := int(fz)
	var o := j * rnx + i
	var a := rh[o]
	var c := rh[o + rnx + 1]
	if fx - i >= fz - j:
		var b := rh[o + 1]
		return Vector3(a - b, rg, b - c).normalized()
	var d := rh[o + rnx]
	return Vector3(d - c, rg, a - d).normalized()

func _cell(v: float) -> int:
	return floori(v / CELL)

func _grid_add(grid: Dictionary, lo: Vector2, hi: Vector2, item) -> void:
	for cx in range(_cell(lo.x), _cell(hi.x) + 1):
		for cz in range(_cell(lo.y), _cell(hi.y) + 1):
			var k := Vector2i(cx, cz)
			if not grid.has(k):
				grid[k] = []
			grid[k].append(item)

## Where OpenStreetMap has the way a street runs wrong, and what is seen in the street says otherwise: [street, from
## node, to node], the stretch of that street between them one way, driving from the first to the second. None yet.
const ONE_WAY_FIX := []
var _ow_fix := {}                  # Vector2i(a, b) -> +1 that way allowed, -1 against

func _fix_one_way() -> void:
	_ow_fix.clear()
	for f in ONE_WAY_FIX:
		for r in roads:
			if String(r.get("n", "")) != String(f[0]):
				continue
			var p: PackedInt32Array = r["p"]
			var i0: int = p.find(int(f[1]))
			var i1: int = p.find(int(f[2]))
			if i0 < 0 or i1 < 0:
				continue
			var step: int = 1 if i1 > i0 else -1
			var i := i0
			while i != i1:
				_ow_fix[Vector2i(p[i], p[i + step])] = 1
				_ow_fix[Vector2i(p[i + step], p[i])] = -1
				i += step

func _build_segments() -> void:
	_fix_one_way()
	var pad := Vector2(12, 12)
	for r in roads:
		var p: PackedInt32Array = r["p"]
		for i in range(p.size() - 1):
			var s := Seg.new()
			s.a = nodes[p[i]]; s.b = nodes[p[i + 1]]; s.hw = r["w"] / 2.0; s.road = r; s.na = p[i]; s.nb = p[i + 1]
			segs.append(s)
			_seg_of[Vector2i(mini(s.na, s.nb), maxi(s.na, s.nb))] = s
			_grid_add(_seg_grid, s.a.min(s.b) - pad, s.a.max(s.b) + pad, s)

func _build_graph() -> void:
	var n := nodes.size()
	_adj.resize(n)
	for i in range(n):
		_adj[i] = []
	for r in roads:
		if r["k"] == 2:
			continue
		var h: String = r["h"]
		var mult := 2.2 if r["k"] == 1 else (4.0 if h.begins_with("motorway") else (1.5 if h == "service" else 1.0))
		var p: PackedInt32Array = r["p"]
		for i in range(p.size() - 1):
			var c: float = nodes[p[i]].distance_to(nodes[p[i + 1]]) * mult
			_adj[p[i]].append(p[i + 1]); _adj[p[i]].append(c)
			_adj[p[i + 1]].append(p[i]); _adj[p[i + 1]].append(c)
	# biggest connected piece, so missions never point at an orphan service road
	var comp := PackedInt32Array(); comp.resize(n); comp.fill(-1)
	var best_id := -1
	var best_size := 0
	for i in range(n):
		if comp[i] >= 0 or _adj[i].is_empty():
			continue
		var stack := [i]
		comp[i] = i
		var size := 0
		while not stack.is_empty():
			var u: int = stack.pop_back()
			size += 1
			var a: Array = _adj[u]
			for k in range(0, a.size(), 2):
				var v: int = a[k]
				if comp[v] < 0:
					comp[v] = i
					stack.append(v)
		if size > best_size:
			best_size = size; best_id = i
	main_comp.resize(n)
	for i in range(n):
		main_comp[i] = 1 if comp[i] == best_id else 0
		if main_comp[i] == 1:
			var k := Vector2i(_cell(nodes[i].x), _cell(nodes[i].y))
			if not _node_grid.has(k):
				_node_grid[k] = PackedInt32Array()
			_node_grid[k].append(i)
	_dist.resize(n); _next.resize(n)

# ---------------- roads ----------------
func seg_point(s: Seg, p: Vector2) -> Vector2:
	var d := s.b - s.a
	var l := d.length_squared()
	var t := clampf((p - s.a).dot(d) / l, 0.0, 1.0) if l > 0.0 else 0.0
	return s.a + d * t

## distance past the edge of the nearest road (<= 0 means on it); the road is left in road_hit
func road_edge_dist(p: Vector2) -> float:
	var best := 99.0
	road_hit = null
	var list = _seg_grid.get(Vector2i(_cell(p.x), _cell(p.y)))
	if list != null:
		for s: Seg in list:
			var d := seg_point(s, p).distance_to(p) - s.hw
			if d < best:
				best = d; road_hit = s
	return best

func drivable(s: Seg) -> bool:
	var h: String = s.road["h"]
	return s.road["k"] == 0 and not h.begins_with("motorway") and main_comp[s.na] == 1 and not _blocked.has(s)

## closes a stretch of street to cars: the traffic will not take it, and routes go round (it costs half a kilometre)
func block(s: Seg) -> void:
	_blocked[s] = true
	for pair in [[s.na, s.nb], [s.nb, s.na]]:
		var a: Array = _adj[pair[0]]
		for k in range(0, a.size(), 2):
			if a[k] == pair[1]:
				a[k + 1] = float(a[k + 1]) + 500.0

## how high somebody on foot stands at a spot: the ground, or the deck of a bridge if they are on one (its steps
## carry them up from the ground at either end)
## A deck is {o, ax, half, wide, top, ramp}: a strip `half` long each way along ax and `wide` to each side, that rises
## from the ground to `top` over `ramp` at both ends. With "low" it is a flight of steps instead: from that level at
## its -ax end up to `top` over `ramp`, and level from there on. With "poly" (and o, r2: a circle round it) it is a
## level floor of that outline (the raised pavement and the square above the Arroyuelo, plaza.gd) -- or, with "grad"
## (how much it rises to the metre, as a vector on the map), one that slopes: `top` is its height at o (puente.gd).
##
## The decks are found through a grid (the user's 2K at 30-odd fps, 16 Nov 2026): every step of every neighbour asks
## this, and going through all of them -- nearly three hundred, with the places built by hand -- took 89 microseconds
## a call. Each cell keeps the decks that reach into it, in their order in `decks` (the first that holds the spot is
## the one: a flight of steps is put before the floors it joins). The grid is made again whenever `decks` is another
## list or changes length (the places add theirs when they are built; the footbridge by the plaza while it is across).
const DECK_CELL := 16.0
var _deck_cells := {}
var _deck_list = null
var _deck_n := -1

func _index_decks() -> void:
	_deck_cells.clear()
	_deck_list = decks
	_deck_n = decks.size()
	for i in range(decks.size()):
		var d: Dictionary = decks[i]
		var lo := Vector2(1e9, 1e9)
		var hi := Vector2(-1e9, -1e9)
		if d.has("poly"):
			for q in (d["poly"] as PackedVector2Array):
				lo = lo.min(q)
				hi = hi.max(q)
		else:
			var o: Vector2 = d["o"]
			var ax: Vector2 = d["ax"]
			var side := Vector2(-ax.y, ax.x) * float(d["wide"])
			for q in [o + ax * float(d["half"]) + side, o + ax * float(d["half"]) - side, o - ax * float(d["half"]) + side, o - ax * float(d["half"]) - side]:
				lo = lo.min(q)
				hi = hi.max(q)
		for cx in range(floori(lo.x / DECK_CELL), floori(hi.x / DECK_CELL) + 1):
			for cy in range(floori(lo.y / DECK_CELL), floori(hi.y / DECK_CELL) + 1):
				var key := Vector2i(cx, cy)
				if not _deck_cells.has(key):
					_deck_cells[key] = PackedInt32Array()
				var arr: PackedInt32Array = _deck_cells[key]
				arr.append(i)
				_deck_cells[key] = arr

## whether a deck holds the spot (the same search as foot())
func on_deck(p: Vector2) -> bool:
	if decks.is_empty():
		return false
	if not is_same(decks, _deck_list) or decks.size() != _deck_n:
		_index_decks()
	var cell = _deck_cells.get(Vector2i(floori(p.x / DECK_CELL), floori(p.y / DECK_CELL)))
	if cell == null:
		return false
	for i in (cell as PackedInt32Array):
		var d: Dictionary = decks[i]
		var rel: Vector2 = p - (d["o"] as Vector2)
		if d.has("poly"):
			if rel.length_squared() < float(d["r2"]) and Geometry2D.is_point_in_polygon(p, d["poly"]):
				return true
			continue
		var ax: Vector2 = d["ax"]
		if absf(rel.dot(ax)) < float(d["half"]) and absf(rel.dot(Vector2(-ax.y, ax.x))) < float(d["wide"]):
			return true
	return false

func foot(p: Vector2) -> float:
	var h := height(p)
	if decks.is_empty():
		return h + _up(p)
	if not is_same(decks, _deck_list) or decks.size() != _deck_n:
		_index_decks()
	var cell = _deck_cells.get(Vector2i(floori(p.x / DECK_CELL), floori(p.y / DECK_CELL)))
	if cell == null:
		return h + _up(p)
	for i in (cell as PackedInt32Array):
		var d: Dictionary = decks[i]
		var rel: Vector2 = p - (d["o"] as Vector2)
		if d.has("poly"):
			if rel.length_squared() < float(d["r2"]) and Geometry2D.is_point_in_polygon(p, d["poly"]):
				return float(d["top"]) + (rel.dot(d["grad"]) if d.has("grad") else 0.0)
			continue
		var ax: Vector2 = d["ax"]
		var s := rel.dot(ax)
		var a := absf(s)
		if a < float(d["half"]) and absf(rel.dot(Vector2(-ax.y, ax.x))) < float(d["wide"]):
			if d.has("low"):
				return lerpf(float(d["low"]), float(d["top"]), clampf((float(d["half"]) + s) / float(d["ramp"]), 0.0, 1.0))
			return lerpf(h, float(d["top"]), clampf((float(d["half"]) - a) / float(d["ramp"]), 0.0, 1.0))
	return h + _up(p)

## How far under the ground everybody stands at the drawn floor is at a spot of the street (0 or less): the pavements.
## The world draws its flat layers one under another so that they do not flicker (world.gd _ground_list): the asphalt at
## the ground's own level, the pavements PAVEMENT_DOWN under it. Somebody stood on a pavement was that far up in the air
## (the user, 27 Nov 2026: "Parece que levita el jugador"), so the figure of a person goes down by this (chara.gd sync;
## the body, and everything else that asks foot() or height(), stays where it was).
## It is 0 wherever something is drawn over the pavement's sheet: the asphalt (fitted between the facades, as the world
## fits it), a footpath or a square, a street paved in brick and setts (empedrado.gd), the slabs and kerb a house
## lays along its own front, 3 and 5 cm over the ground (casas.gd _acera: `slabs`, below, read from the houses' merged
## meshes as they join the town), and whatever a hand-built place lays over the strip with no deck of its own
## (`floors`, below). Over the first SUNK_RAMP from the asphalt or a house's kerb it comes down little by little, so
## nobody drops a step on crossing a kerb that is not there.
## What it leaves alone, as before: dirt tracks, fields and bare ground (drawn lower still), and footpaths (3 cm).
const PAVEMENT_DOWN := 0.06       # (world.gd: asphalt at ROAD_Y + 0.18, pavements at ROAD_Y + 0.12)
const PAVEMENT_OUT := 3.2         # (world.gd: the pavements' ribbon is the street and this much more)
const SUNK_RAMP := 0.25
const SUNK_CELL := 10.0
const FLOOR_CELL := 0.5           # `floors`: squares this size where something built lies over the pavement's sheet
var floors := {}                  # Vector2i(square) -> true (data/aceras_suelos.json, written by the self-test's --aceras-suelos)
var floors_off := false           # the houses were not merged (--casas-sueltas): where their slabs are is not known, nobody is set down
var _floors_ok := false           # data/aceras_suelos.json was read. Without it, or without a slab of the houses' known, nobody is set down
                                  # either: better 6 cm up in the air, as it was, than as much again into every floor laid over a pavement
var sunk_hold_at := -9            # the frame somebody asked that nobody be set down (game.gd: the creator and the wardrobe, on a set's floor)
const SLAB_CELL := 6.0
const SLAB_EDGE := 0.24           # (the kerb beyond a house's slabs: casas.gd _acera, 0.22)
var _slab_v := PackedVector2Array()       # the houses' slabs: three corners a triangle
var _slab_box := PackedFloat32Array()     # four a triangle: the box round it, grown by SLAB_EDGE + SUNK_RAMP
var _slab_cells := {}                     # Vector2i(cell) -> PackedInt32Array of triangles
var sunk_eye := Vector2.INF       # where the camera is: nobody's feet are looked at from far off (game.gd sets it
var sunk_eye_at := -9             #  each frame it moves the townspeople, with the frame's number: stale, it is not heeded)
var _sk_cells = null              # Vector2i(cell) -> PackedInt32Array of the stretches near it
var _sk_a := PackedVector2Array()
var _sk_d := PackedVector2Array()
var _sk_il := PackedFloat32Array()        # 1 / length squared (0: no length)
var _sk_top0 := PackedFloat32Array()      # half the width of what is drawn over the pavement there, at each end
var _sk_top1 := PackedFloat32Array()
var _sk_out := PackedFloat32Array()       # half the width of its pavements' ribbon (0: it has none)

func _sunk_index() -> void:
	_sk_cells = {}
	_sk_a.clear(); _sk_d.clear(); _sk_il.clear(); _sk_top0.clear(); _sk_top1.clear(); _sk_out.clear()
	for r in roads:
		var k := int(r["k"])
		if k == 1:
			continue
		var wide: float = (float(r["w"]) + PAVEMENT_OUT) / 2.0
		var paved := int(r.get("paved", 0)) != 0
		var p: PackedInt32Array = r["p"]
		for i in range(p.size() - 1):
			var a: Vector2 = nodes[p[i]]
			var b: Vector2 = nodes[p[i + 1]]
			var top0: float = float(r["w"]) / 2.0
			var top1 := top0
			if paved:
				top0 = wide; top1 = wide
			elif k == 0:
				top0 = minf(top0, maxf(1.8, float(clr[p[i]]) - 0.5))
				top1 = minf(top1, maxf(1.8, float(clr[p[i + 1]]) - 0.5))
			var d := b - a
			var l := d.length_squared()
			var n := _sk_a.size()
			_sk_a.append(a); _sk_d.append(d); _sk_il.append(1.0 / l if l > 0.0001 else 0.0)
			_sk_top0.append(top0); _sk_top1.append(top1)
			_sk_out.append(wide if (k == 0 and not paved) else 0.0)
			var pad := Vector2(wide + SUNK_RAMP, wide + SUNK_RAMP)
			var lo := a.min(b) - pad
			var hi := a.max(b) + pad
			for cx in range(floori(lo.x / SUNK_CELL), floori(hi.x / SUNK_CELL) + 1):
				for cy in range(floori(lo.y / SUNK_CELL), floori(hi.y / SUNK_CELL) + 1):
					var key := Vector2i(cx, cy)
					if not _sk_cells.has(key):
						_sk_cells[key] = PackedInt32Array()
					var arr: PackedInt32Array = _sk_cells[key]
					arr.append(n)
					_sk_cells[key] = arr
	if not _floors_loaded:
		_floors_load()

## Feet up on the floors the hand-built places lay a few centimetres over the ground with no deck of their own (a
## square's flags, a yard's concrete, a park's walk): in Pretil's count of 27 Nov 2026, 17 200 m2 in 16 places where
## the shoes went 4 to 9 cm into the floor (the user: "Lo arreglamos"). `ups`: how far over the ground the floor is in
## each square of FLOOR_CELL, from data/aceras_suelos.json too (the self-test's --aceras-suelos works it out from the
## places' own meshes: 3.5 to 10 cm up, covering most of the square, out of any solid, the same in every state a place
## can be in). foot() stands people there; a deck still goes first.
var ups := {}                     # Vector2i(square) -> metres over the ground
var lift_on := true               # (the self-test turns it off while it works out what goes in the file)
var _floors_loaded := false

func _floors_load() -> void:
	_floors_loaded = true
	floors.clear()
	ups.clear()
	_floors_ok = false
	var f := FileAccess.open(data_file("aceras_suelos.json"), FileAccess.READ)
	if f == null:
		return
	var got = JSON.parse_string(f.get_as_text())
	if not (got is Dictionary) or float(got.get("cell", 0.0)) != FLOOR_CELL:
		return
	var c: Array = got.get("cells", [])
	_floors_ok = true
	for i in range(0, c.size() - 1, 2):
		floors[Vector2i(int(c[i]), int(c[i + 1]))] = true
	var u: Array = got.get("up", [])
	for i in range(0, u.size() - 2, 3):
		ups[Vector2i(int(u[i]), int(u[i + 1]))] = float(u[i + 2]) / 1000.0

func _up(p: Vector2) -> float:
	if not lift_on:
		return 0.0
	if not _floors_loaded:
		_floors_load()
	if ups.is_empty():
		return 0.0
	return float(ups.get(Vector2i(floori(p.x / FLOOR_CELL), floori(p.y / FLOOR_CELL)), 0.0))

func slabs_clear() -> void:
	_slab_v.clear()
	_slab_box.clear()
	_slab_cells.clear()

## the slabs of a mesh of houses' pavements (lotes.gd, as each joins the town), `xf` its place in the world
func slabs_add(mesh: Mesh, xf: Transform3D) -> void:
	var grow := SLAB_EDGE + SUNK_RAMP
	for sf in range(mesh.get_surface_count()):
		var arr: Array = mesh.surface_get_arrays(sf)
		if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
			continue
		var vs: PackedVector3Array = xf * (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var ix = arr[Mesh.ARRAY_INDEX]
		var n: int = (ix as PackedInt32Array).size() if ix != null else vs.size()
		for i in range(0, n - 2, 3):
			var a3: Vector3 = vs[ix[i]] if ix != null else vs[i]
			var b3: Vector3 = vs[ix[i + 1]] if ix != null else vs[i + 1]
			var c3: Vector3 = vs[ix[i + 2]] if ix != null else vs[i + 2]
			var a := Vector2(a3.x, a3.z)
			var b := Vector2(b3.x, b3.z)
			var c := Vector2(c3.x, c3.z)
			var lo: Vector2 = a.min(b).min(c) - Vector2(grow, grow)
			var hi: Vector2 = a.max(b).max(c) + Vector2(grow, grow)
			var t := _slab_v.size() / 3
			_slab_v.append(a); _slab_v.append(b); _slab_v.append(c)
			_slab_box.append(lo.x); _slab_box.append(lo.y); _slab_box.append(hi.x); _slab_box.append(hi.y)
			for cx in range(floori(lo.x / SLAB_CELL), floori(hi.x / SLAB_CELL) + 1):
				for cy in range(floori(lo.y / SLAB_CELL), floori(hi.y / SLAB_CELL) + 1):
					var key := Vector2i(cx, cy)
					if not _slab_cells.has(key):
						_slab_cells[key] = PackedInt32Array()
					var cell: PackedInt32Array = _slab_cells[key]
					cell.append(t)
					_slab_cells[key] = cell

func slab_count() -> int:
	return _slab_v.size() / 3

## how clear of the houses' slabs and kerbs a spot is: 0 on one, 1 from SUNK_RAMP past a kerb on
func _slab_clear(p: Vector2) -> float:
	var list = _slab_cells.get(Vector2i(floori(p.x / SLAB_CELL), floori(p.y / SLAB_CELL)))
	if list == null:
		return 1.0
	var best := SLAB_EDGE + SUNK_RAMP
	for t in (list as PackedInt32Array):
		var o: int = t * 4
		if p.x < _slab_box[o] or p.y < _slab_box[o + 1] or p.x > _slab_box[o + 2] or p.y > _slab_box[o + 3]:
			continue
		var a: Vector2 = _slab_v[t * 3]
		var b: Vector2 = _slab_v[t * 3 + 1]
		var c: Vector2 = _slab_v[t * 3 + 2]
		if Geometry2D.point_is_inside_triangle(p, a, b, c):
			return 0.0
		var d: float = minf(Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p), minf(Geometry2D.get_closest_point_to_segment(p, b, c).distance_to(p), Geometry2D.get_closest_point_to_segment(p, c, a).distance_to(p)))
		if d < best:
			best = d
	return clampf((best - SLAB_EDGE) / SUNK_RAMP, 0.0, 1.0)

## (`plain`: by the streets alone, without the houses' slabs or `floors` -- what the self-test asks to fill `floors`)
## How far under the level everybody stands at the ground drawn at a spot lies (the user, 1 Dec 2026: «El tunero parece
## que flota en tierra»). world.gd stacks its flat sheets under the asphalt, which is the physics' ground: pavements
## 6 cm down, dirt tracks 9, grass, parks and water 12, vineyards and the earth and ploughed fields 15, the bare earth
## 18. A car stands on the physics' ground, so off the streets it was seen that much over the earth; car.gd lowers what
## is seen of it (never its body) by this. 0, as before, wherever it cannot be told that nothing else is drawn there:
## on a street and its pavements, a footpath, a deck or a floor laid higher, a house's slabs, a square kept in
## data/aceras_suelos.json, and anything a hand-built place or a zone lays near the ground (`built`, from the meshes
## themselves); and if the town was not given to it (built_roots empty) or the houses' slabs are not known.
const DRAWN_AREA := [0.12, 0.12, 0.15, 0.15, 0.15, 0.12]     # (world.gd _ground_areas: ROAD_Y + 0.06 / 0.03, by kind)
const DRAWN_EARTH := 0.18                                    # (world.gd _terrain: at ROAD_Y)
const DRAWN_TRACK := 0.09                                    # (world.gd: dirt tracks at ROAD_Y + 0.09)
const BUILT_CELL := 2.0
var built_roots: Array = []       # game.gd: the world and the zones, whose hand-built meshes keep a car off this
var _built := {}                  # Vector2i(square of BUILT_CELL) -> true: something laid near the ground there
var _built_n := -1                # how many children the roots had when it was worked out
var _area_cells = null            # Vector2i(cell) -> Array of [kind, PackedVector2Array, Rect2]

func built_refresh() -> void:
	_built_check(true)

## (kept by squares of DRAWN_CELL: the townspeople ask it as they walk; forgotten when the built squares are worked out again)
const DRAWN_CELL := 0.5
var _drawn_memo := {}

func drawn_depth(p: Vector2) -> float:
	if built_roots.is_empty() or floors_off or not _floors_ok or _slab_v.is_empty():
		return 0.0
	_built_check()
	var key := Vector2i(floori(p.x / DRAWN_CELL), floori(p.y / DRAWN_CELL))
	var got = _drawn_memo.get(key)
	if got != null:
		return got
	if _drawn_memo.size() > 60000:
		_drawn_memo.clear()
	var d := _drawn_depth((Vector2(key) + Vector2(0.5, 0.5)) * DRAWN_CELL)
	_drawn_memo[key] = d
	return d

func _drawn_depth(p: Vector2) -> float:
	var h := height(p)
	if absf(foot(p) - h) > 0.004:
		return 0.0
	if floors.has(Vector2i(floori(p.x / FLOOR_CELL), floori(p.y / FLOOR_CELL))):
		return 0.0
	if _slab_clear(p) < 1.0:
		return 0.0
	if _built.has(Vector2i(floori(p.x / BUILT_CELL), floori(p.y / BUILT_CELL))):
		return 0.0
	var depth := DRAWN_EARTH
	var list = _seg_grid.get(Vector2i(_cell(p.x), _cell(p.y)))
	if list != null:
		for s: Seg in list:
			var d := seg_point(s, p).distance_to(p) - s.hw
			var k: int = int(s.road["k"])
			if k == 0 and d < PAVEMENT_OUT / 2.0:
				return 0.0
			if k == 2 and d < 0.0:
				return 0.0
			if k == 1 and d < 0.0:
				depth = DRAWN_TRACK
	if depth == DRAWN_TRACK:
		return depth
	if _area_cells == null:
		_area_index()
	var cell = _area_cells.get(Vector2i(_cell(p.x), _cell(p.y)))
	if cell != null:
		for a in cell:
			if (a[2] as Rect2).has_point(p) and Geometry2D.is_point_in_polygon(p, a[1]):
				depth = minf(depth, float(DRAWN_AREA[int(a[0])]))
	return depth

func _area_index() -> void:
	_area_cells = {}
	for a in areas:
		var ap: Array = a["p"]
		if ap.size() < 6:
			continue
		var pts := PackedVector2Array()
		for i in range(0, ap.size(), 2):
			pts.append(Vector2(ap[i], ap[i + 1]))
		var box := Rect2(pts[0], Vector2.ZERO)
		for q in pts:
			box = box.expand(q)
		var k: int = clampi(int(a["k"]), 0, DRAWN_AREA.size() - 1)
		_grid_add(_area_cells, box.position, box.end, [k, pts, box])

## the squares where a hand-built place or a zone lays something near the ground (its meshes whose foot is within a
## hand of it): worked out at the end of the loading (game.gd _boot_done), and again when a root has gained or lost a
## child, but not more than once every BUILT_AGAIN seconds (it takes some 50 ms on the PC)
const BUILT_AGAIN := 20.0
var built_runs := 0               # how many times it has been worked out (the self-test)
var _built_at := -1e9

func _built_check(now := false) -> void:
	var n := 0
	for r in built_roots:
		if is_instance_valid(r):
			n += (r as Node).get_child_count()
	if n == _built_n:
		return
	var t := Time.get_ticks_msec() / 1000.0
	if not now and _built_n >= 0 and t - _built_at < BUILT_AGAIN:
		return
	_built_at = t
	_built_n = n
	built_runs += 1
	_drawn_memo.clear()
	_built.clear()
	var t0 := Time.get_ticks_usec()
	for k in range(built_roots.size()):
		var r = built_roots[k]
		if not is_instance_valid(r):
			continue
		for c in (r as Node).get_children():
			if c is MeshInstance3D:
				if k > 0:                      # (the world's own are its sheets: those are what is measured here)
					_built_mesh(c)
				continue
			if String(c.name).begins_with("lote_") or not (c is Node3D):
				continue                       # (the houses: their slabs are known)
			_built_add(c)
	built_ms = (Time.get_ticks_usec() - t0) / 1000.0

var built_ms := 0.0               # how long working the squares out took, the last time (the self-test's suelo-coche)

func _built_add(n: Node) -> void:
	for c in n.get_children():
		if c is MeshInstance3D:
			_built_mesh(c)
		if c.get_child_count() > 0 and not (c is CharacterBody3D) and not (c is VehicleBody3D):
			_built_add(c)

func _built_mesh(mi: MeshInstance3D) -> void:
	if mi.mesh == null:                  # (shown or not: a place's other look, a shop's set while you are outside it)
		return
	var bb: AABB = mi.global_transform * mi.mesh.get_aabb()
	var mid := Vector2(bb.position.x + bb.size.x / 2.0, bb.position.z + bb.size.z / 2.0)
	var rel := bb.position.y - height(mid)
	if rel > -0.4 and rel < 0.3 and bb.size.x < 400.0 and bb.size.z < 400.0:
		for i in range(floori((bb.position.x - 0.5) / BUILT_CELL), floori((bb.end.x + 0.5) / BUILT_CELL) + 1):
			for j in range(floori((bb.position.z - 0.5) / BUILT_CELL), floori((bb.end.z + 0.5) / BUILT_CELL) + 1):
				_built[Vector2i(i, j)] = true

func sunk(p: Vector2, plain := false) -> float:
	if _sk_cells == null:
		_sunk_index()
	var list = _sk_cells.get(Vector2i(floori(p.x / SUNK_CELL), floori(p.y / SUNK_CELL)))
	if list == null:
		return 0.0
	var inside := 0.0             # how far in from the outer edge of a pavement's ribbon
	var off := 1e9                # how far out from the edge of whatever is drawn over it
	for i in (list as PackedInt32Array):
		var rel: Vector2 = p - _sk_a[i]
		var d: Vector2 = _sk_d[i]
		var t := clampf(rel.dot(d) * _sk_il[i], 0.0, 1.0)
		var dist := (rel - d * t).length()
		var o := dist - lerpf(_sk_top0[i], _sk_top1[i], t)
		if o <= 0.0:
			return 0.0
		if o < off:
			off = o
		if _sk_out[i] - dist > inside:
			inside = _sk_out[i] - dist
	if inside <= 0.0:
		return 0.0
	var k := minf(1.0, minf(off, inside) / SUNK_RAMP)
	if not plain:
		if floors_off or not _floors_ok or _slab_v.is_empty() or floors.has(Vector2i(floori(p.x / FLOOR_CELL), floori(p.y / FLOOR_CELL))):
			return 0.0
		if on_deck(p):           # (a deck laid over the pavement's sheet -- Pretil's strip by the mural, 5 Dec 2026 --: foot() stands people on it)
			return 0.0
		k = minf(k, _slab_clear(p))
	return -PAVEMENT_DOWN * k

## slow full scan, for setup only. Returns {p: point on the road, u: unit direction, seg}
## (29 Nov 2026, the loading.) It used to go through all 3600-odd stretches of street every time, and some hand-built
## places ask it every two metres along their fences. It now looks in the cells of _seg_grid round `p`, a ring at a
## time, until no stretch further out could be nearer, and between stretches as near as each other it keeps the one
## that comes first in `segs`: exactly the answer the full search gave (_nearest_road_scan, kept, which the test
## `cerca` compares it with).
const RING_MAX := 25             # rings of cells looked at before falling back to the full search (25 x 40 m: a kilometre)
var _seg_index := {}             # Seg -> its place in segs
var _seg_lo := Vector2i.ZERO     # the corners of _seg_grid, in cells
var _seg_hi := Vector2i.ZERO

func nearest_road(p: Vector2, any_road := false) -> Dictionary:
	if _seg_index.size() != segs.size():
		_seg_index.clear()
		for i in range(segs.size()):
			_seg_index[segs[i]] = i
		var first := true
		for k: Vector2i in _seg_grid:
			_seg_lo = k if first else Vector2i(mini(_seg_lo.x, k.x), mini(_seg_lo.y, k.y))
			_seg_hi = k if first else Vector2i(maxi(_seg_hi.x, k.x), maxi(_seg_hi.y, k.y))
			first = false
	var best: Seg = null
	var bd := 1e12
	var bi := 1 << 30
	var bp := Vector2.ZERO
	var cx := _cell(p.x)
	var cz := _cell(p.y)
	var last := maxi(maxi(cx - _seg_lo.x, _seg_hi.x - cx), maxi(cz - _seg_lo.y, _seg_hi.y - cz))
	var r := 0
	while r <= last:
		if r > RING_MAX:                          # (far out of the town, or nothing open near: the full search, as before)
			return _nearest_road_scan(p, any_road)
		var ring: Array = [Vector2i(cx, cz)] if r == 0 else []
		for i in range(-r, r + 1):                # (only the ring's own cells: its top and bottom rows, then its sides)
			if r > 0:
				ring.append(Vector2i(cx + i, cz - r)); ring.append(Vector2i(cx + i, cz + r))
		for j in range(-r + 1, r):
			ring.append(Vector2i(cx - r, cz + j)); ring.append(Vector2i(cx + r, cz + j))
		for k in ring:
			var list = _seg_grid.get(k)
			if list == null:
				continue
			for s: Seg in list:
				if any_road:
					if s.road["h"] == "motorway":
						continue
				elif not drivable(s):
					continue
				var q := seg_point(s, p)
				var d := q.distance_squared_to(p)
				if d < bd or (d == bd and _seg_index[s] < bi):
					bd = d; best = s; bp = q; bi = _seg_index[s]
		var reach := r * CELL - 0.01              # (every stretch not looked at yet is further than this)
		if best != null and reach > 0.0 and bd < reach * reach:
			break
		r += 1
	if best == null:
		return _nearest_road_scan(p, any_road)
	return {"p": bp, "u": (best.b - best.a).normalized(), "seg": best}

## the full search, as it always was
func _nearest_road_scan(p: Vector2, any_road := false) -> Dictionary:
	var best: Seg = null
	var bd := 1e12
	var bp := Vector2.ZERO
	for s: Seg in segs:
		if any_road:
			if s.road["h"] == "motorway":
				continue
		elif not drivable(s):
			continue
		var q := seg_point(s, p)
		var d := q.distance_squared_to(p)
		if d < bd:
			bd = d; best = s; bp = q
	return {"p": bp, "u": (best.b - best.a).normalized(), "seg": best}

## Ground a hand-built place takes at the edge of a street, where people would walk: a bar's terrace on the
## carriageway (tinf_trece.gd, Pretil and the user's «Ponlas», 3 Dec 2026). Polygons on the map. Strolling neighbours,
## dogs and customers bend their line round it and keep WALK_CLEAR off it (walk_line); a car getting by something in
## its lane does not swerve into it (traffic.gd). One place, one call (keep_walk_clear); a second call with the same
## polygon -- the town built again -- adds nothing.
var sin_paso: Array = []
const WALK_CLEAR := 0.5
const WALK_WALL := 0.6                # (walk_line, on a stretch with ground of sin_paso: this far off the fronts)

func keep_walk_clear(poly: PackedVector2Array) -> void:
	for q in sin_paso:
		if q == poly:
			return
	sin_paso.append(poly)

## the ground of sin_paso along the stretch from -> to, on the side `sg` of its middle (+1: Vector2(-u.y, u.x)), whose
## nearest edge comes within `reach` of the middle: [along from, along to, that edge], in metres from `from`
func paso_cuts(from: Vector2, to: Vector2, sg: float, reach: float) -> Array:
	var out: Array = []
	if sin_paso.is_empty():
		return out
	var d := to - from
	var length := d.length()
	if length < 0.01:
		return out
	var u := d / length
	var perp := Vector2(-u.y, u.x) * sg
	for poly: PackedVector2Array in sin_paso:
		var ta := INF
		var tb := -INF
		var qa := INF
		var qb := -INF
		for v in poly:
			var r := v - from
			ta = minf(ta, r.dot(u))
			tb = maxf(tb, r.dot(u))
			qa = minf(qa, r.dot(perp))
			qb = maxf(qb, r.dot(perp))
		if tb < -2.0 or ta > length + 2.0 or qb <= 0.0 or qa >= reach:
			continue
		out.append([ta, tb, qa])
	return out

## a walker's line along the stretch from -> to, `off` metres to one side of its middle (less than 0: the other side),
## cut `inset` short of each end: the two ends, or more points where it bends round ground of sin_paso
func walk_line(from: Vector2, to: Vector2, off: float, inset: float) -> Array:
	var d := to - from
	var length := maxf(d.length(), 0.01)
	var u := d / length
	var perp := Vector2(-u.y, u.x)
	var sg := 1.0 if off >= 0.0 else -1.0
	var cuts := paso_cuts(from, to, sg, absf(off) + WALK_CLEAR)
	if cuts.is_empty():
		return [from + u * inset + perp * off, to - u * inset + perp * off]
	# (on such a stretch the line also keeps WALK_WALL off the fronts all along it: the nodes' room is not the room
	# between them -- by the churros bar the line ran 0.15 m off house 13, and a neighbour stuck there never got by)
	var base := absf(off)
	var wt := inset
	while wt <= length - inset:
		var r := room_at(from + u * wt + perp * off)
		if r < WALK_WALL:
			base = minf(base, absf(off) - (WALK_WALL - r))
		wt += 1.0
	base = maxf(0.3, base)
	var ts: Array = [inset, length - inset]
	for c in cuts:
		for t: float in [c[0] - 2.0, c[0] - WALK_CLEAR, c[1] + WALK_CLEAR, c[1] + 2.0]:
			if t > inset and t < length - inset:
				ts.append(t)
	ts.sort()
	var pts: Array = []
	for tt: float in ts:
		var o := base
		for c in cuts:
			if tt >= c[0] - WALK_CLEAR - 0.01 and tt <= c[1] + WALK_CLEAR + 0.01:
				o = minf(o, maxf(0.3, c[2] - WALK_CLEAR))
		pts.append(from + u * tt + perp * o * sg)
	return pts

## a spot out of the ground of sin_paso (and WALK_CLEAR off it): `p` itself, or moved towards `toward` until it is
func off_paso(p: Vector2, toward: Vector2) -> Vector2:
	if sin_paso.is_empty():
		return p
	var dir := toward - p
	if dir.length() < 0.01:
		return p
	dir = dir.normalized()
	var q := p
	for k in range(60):
		var inside := false
		for poly: PackedVector2Array in sin_paso:
			if Geometry2D.is_point_in_polygon(q, poly):
				inside = true
				break
			for i in range(poly.size()):
				if Geometry2D.get_closest_point_to_segment(q, poly[i], poly[(i + 1) % poly.size()]).distance_to(q) < WALK_CLEAR:
					inside = true
					break
			if inside:
				break
		if not inside:
			return q
		q += dir * 0.25
	return q

## how far from the centre line something can stand/park at this road spot without touching a building
func side_room(r: Dictionary) -> float:
	return room_at(r["p"])

## distance from any point to the nearest building wall (capped at 30 m)
func room_at(p: Vector2) -> float:
	if _wall_grid.is_empty():
		for ring in outlines:
			for i in range(ring.size()):
				var a: Vector2 = ring[i]
				var b: Vector2 = ring[(i + 1) % ring.size()]
				_grid_add(_wall_grid, a.min(b), a.max(b), [a, b])
	var best := 30.0
	var cx := _cell(p.x)
	var cz := _cell(p.y)
	for ax in [-1, 0, 1]:
		for az in [-1, 0, 1]:
			var list = _wall_grid.get(Vector2i(cx + ax, cz + az))
			if list == null:
				continue
			for e in list:
				best = minf(best, Geometry2D.get_closest_point_to_segment(p, e[0], e[1]).distance_to(p))
	return best

## A place of the map by (part of) its name, or Vector2.ZERO: whoever asks must take ZERO for "there is none". A name
## the map does not have is said once in the log and kept in poi_missing (the self-test's `coconia` fails on any: the
## game should ask the map what it has -- pois_of() -- and not for a name of some town).
var poi_missing := {}

func poi(name_part: String) -> Vector2:
	for q in pois:
		if String(q["n"]).contains(name_part):
			return Vector2(q["x"], q["z"])
	if not poi_missing.has(name_part):
		poi_missing[name_part] = true
		push_warning("MapData.poi: the map has no place called \"%s\"" % name_part)
	return Vector2.ZERO

## the places of a kind the map has ("fuel", "windmill", "townhall"...), where each is; none: an empty list
func pois_of(kind: String) -> Array:
	var out: Array = []
	for q in pois:
		if String(q.get("t", "")) == kind:
			out.append(Vector2(q["x"], q["z"]))
	return out

# ---------------- GPS: one Dijkstra from the target, then follow pointers ----------------
func _nearest_node(p: Vector2, need_reach: bool) -> int:
	var best := -1
	var bd := 1e12
	var cx := _cell(p.x)
	var cz := _cell(p.y)
	for ring in range(1, 8):
		for ax in range(-ring, ring + 1):
			for az in range(-ring, ring + 1):
				var l = _node_grid.get(Vector2i(cx + ax, cz + az))
				if l == null:
					continue
				for i: int in l:
					if need_reach and _dist[i] == INF:
						continue
					var d: float = nodes[i].distance_squared_to(p)
					if d < bd:
						bd = d; best = i
		if best >= 0:
			break
	return best

func set_route_target(p: Vector2) -> void:
	if route_active and route_target.distance_squared_to(p) < 0.01:
		return
	route_target = p
	route_active = true
	_dist.fill(INF)
	_next.fill(-1)
	var src := _nearest_node(p, false)
	if src < 0:
		return
	_dist[src] = 0.0
	var heap := [[0.0, src]]
	while not heap.is_empty():
		# pop
		var top: Array = heap[0]
		var last: Array = heap.pop_back()
		if not heap.is_empty():
			heap[0] = last
			var i := 0
			while true:
				var l := i * 2 + 1
				var r := l + 1
				var m := i
				if l < heap.size() and heap[l][0] < heap[m][0]: m = l
				if r < heap.size() and heap[r][0] < heap[m][0]: m = r
				if m == i:
					break
				var tmp = heap[m]; heap[m] = heap[i]; heap[i] = tmp
				i = m
		var d: float = top[0]
		var u: int = top[1]
		if d > _dist[u]:
			continue
		var a: Array = _adj[u]
		for k in range(0, a.size(), 2):
			var v: int = a[k]
			var nd: float = d + a[k + 1]
			if nd < _dist[v]:
				_dist[v] = nd
				_next[v] = u
				heap.append([nd, v])
				var j := heap.size() - 1
				while j > 0:
					var par := (j - 1) >> 1
					if heap[par][0] <= heap[j][0]:
						break
					var t2 = heap[par]; heap[par] = heap[j]; heap[j] = t2
					j = par

func clear_route() -> void:
	route_active = false
	route_pts = PackedVector2Array()

func update_route(p: Vector2) -> void:
	route_pts = PackedVector2Array()
	if not route_active:
		return
	# Start from the street we are standing on, and from whichever END of it is really on the way.
	# (Starting from the nearest node pointed the arrow backwards, or down a parallel street.)
	var n := -1
	var best := 30.0
	var list = _seg_grid.get(Vector2i(_cell(p.x), _cell(p.y)))
	if list != null:
		for s: Seg in list:
			if s.road["k"] == 2 or _dist[s.na] == INF or _dist[s.nb] == INF:
				continue
			var d := seg_point(s, p).distance_to(p)
			if d < best:
				best = d
				n = s.na if p.distance_to(s.a) + _dist[s.na] <= p.distance_to(s.b) + _dist[s.nb] else s.nb
	if n < 0:
		n = _nearest_node(p, true)
	var guard := 0
	while n >= 0 and guard < 800:
		route_pts.append(nodes[n])
		n = _next[n]
		guard += 1
	route_pts.append(route_target)

# ---------------- extras for street furniture and the police ----------------
## how many streets meet at a node (>= 3 is a junction)
func degree(node: int) -> int:
	return _adj[node].size() / 2

## a random road node between rmin and rmax metres from p, or null
func random_node_near(p: Vector2, rmin: float, rmax: float):
	var found: Array = []
	var reach := int(ceil(rmax / CELL))
	var cx := _cell(p.x)
	var cz := _cell(p.y)
	for ax in range(-reach, reach + 1):
		for az in range(-reach, reach + 1):
			var l = _node_grid.get(Vector2i(cx + ax, cz + az))
			if l == null:
				continue
			for i: int in l:
				var d: float = nodes[i].distance_to(p)
				if d >= rmin and d <= rmax and float(clr[i]) > 2.6:
					found.append(nodes[i])
	return found.pick_random() if not found.is_empty() else null

## shortest street route between two points (A*), as a list of points ending at `to`
func path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var a := _nearest_node(from, false)
	var b := _nearest_node(to, false)
	if a < 0 or b < 0:
		out.append(to)
		return out
	var goal: Vector2 = nodes[b]
	var g := {a: 0.0}
	var came := {}
	var heap := [[nodes[a].distance_to(goal), a]]
	var guard := 0
	while not heap.is_empty() and guard < 6000:
		guard += 1
		var top: Array = heap[0]
		var last: Array = heap.pop_back()
		if not heap.is_empty():
			heap[0] = last
			var i := 0
			while true:
				var l := i * 2 + 1
				var r := l + 1
				var m := i
				if l < heap.size() and heap[l][0] < heap[m][0]: m = l
				if r < heap.size() and heap[r][0] < heap[m][0]: m = r
				if m == i:
					break
				var tmp = heap[m]; heap[m] = heap[i]; heap[i] = tmp
				i = m
		var u: int = top[1]
		if u == b:
			break
		var gu: float = g[u]
		var adj: Array = _adj[u]
		for k in range(0, adj.size(), 2):
			var v: int = adj[k]
			var nd: float = gu + adj[k + 1]
			if not g.has(v) or nd < g[v]:
				g[v] = nd
				came[v] = u
				heap.append([nd + nodes[v].distance_to(goal), v])
				var j := heap.size() - 1
				while j > 0:
					var par := (j - 1) >> 1
					if heap[par][0] <= heap[j][0]:
						break
					var t2 = heap[par]; heap[par] = heap[j]; heap[j] = t2
					j = par
	var chain: Array = []
	var n := b
	while came.has(n) and chain.size() < 800:
		chain.append(nodes[n])
		n = came[n]
	chain.reverse()
	for q in chain:
		out.append(q)
	out.append(to)
	return out

## the road nodes one street-segment away from this one
func neighbours(node: int) -> Array:
	var out: Array = []
	var a: Array = _adj[node]
	for k in range(0, a.size(), 2):
		out.append(a[k])
	return out

func seg_between(a: int, b: int) -> Seg:
	return _seg_of.get(Vector2i(mini(a, b), maxi(a, b)))

## A one-way street of the map's source (OpenStreetMap; the bake's "ow"): may it be driven from node a to node b? Only in
## the order of its points. Any other stretch (two-way, a footpath, no stretch at all): yes.
func one_way_says(a: int, b: int) -> int:
	var fixed: int = _ow_fix.get(Vector2i(a, b), 0)
	if fixed != 0:
		return fixed
	var s = seg_between(a, b)
	if s == null or int(s.road.get("ow", 0)) == 0 or int(s.road["k"]) != 0:
		return 0                                     # (it says nothing)
	return 1 if s.na == a else -1

func nearest_node(p: Vector2) -> int:
	return _nearest_node(p, false)

## half-width of the asphalt actually drawn on this stretch (narrower where the facades close in)
func fitted_hw(s: Seg) -> float:
	if s.road["k"] != 0:
		return s.hw
	return minf(s.hw, maxf(1.8, minf(float(clr[s.na]), float(clr[s.nb])) - 0.5))

## Street signs show the real names. If one ever needs a stand-in, add it here: {"Real name": "Name shown"}.
const PLACE_NAMES := {}
func fictional(name: String) -> String:
	for real in PLACE_NAMES:
		name = name.replace(real, PLACE_NAMES[real])
	return name

## a spot at the cooperative: s metres north along the avenue from its south corner, d metres in from the centre of the avenue
func coop_point(s: float, d: float) -> Vector2:
	if coop.is_empty():
		return poi("Labradores")
	var u := Vector2(coop["u"][0], coop["u"][1])
	return Vector2(coop["o"][0], coop["o"][1]) + u * s + Vector2(-u.y, u.x) * d
