extends RefCounted
## The unique NPCs out for a walk whenever nothing keeps them at a spot (the user, 29 Nov 2026: "Todos los NPCs únicos
## (incluidos los nuevos) que no estén en una posición concreta (Misión, evento, ...) están dando vueltas por ahí no?",
## and then "También los de las tiendas cuando estén cerradas."):
##
##   stroll(n, around, r) / settle(n): a walker who keeps to the streets within r m of a point (game.gd _walker_plan
##     with a "beat", as Foski's street); rondas.gd uses them for its neighbours at their leisure places and about
##     their own street instead of standing at their door.
##   take(n, near) / back(n): the hand-over for those behind a counter. When their shop shuts, its owner script asks
##     take() before hiding them: where nobody sees it they are put on the pavement before their shop and walk the
##     streets round it. In its "open again" branch it asks back(), which ends the walk (unseen) and gives their post's
##     own state back (spot, facing, floor height, still), so the owner places them as it always did.
##   Day and night (the user, 30 Nov 2026: "Que salgan también de noche y madrugada, que nadie «se vaya a dormir» salvo
##   los niños"): the off-duty walks go on round the clock; only the children go home (rondas.gd, ninos.gd).
##   Every business has hours (the user, 30 Nov 2026: "Todos deben de tener horarios", then "Todos los negocios* deben
##   tener horarios"): those with a keeper of their own that had none have them here (HOURS, mine, said to the user).
##
##   And those with a fixed spot out in the street (the user, 30 Nov 2026: "aunque tengan sitio fijo los NPCs únicos
##   podrían andar alrededor de un punto (quitando los de interiores) para darle más vidilla al pueblo"; his answers:
##   10 m, all the gestures, the breaks and the corrillos too):
##   - the tether: within TETHER_R of their spot, a short outing of two or three stops and back, each one's own where
##     there is one (_route: Don Anselmo round the church's front, Genaro round the mill, Venancio's cigarette at the
##     corner, Koke round his taxi, the mayor up and down his front waving, Don Luis out front looking for custom,
##     Niño Negro round the playground, Rufiano's cigarette by his kiosk). A mission of theirs for you, a talk, or you
##     within NEAR_YOU: straight back to their spot, facing you. Not for those inside a building.
##   - a break: once a morning and once an afternoon (BREAKS) off to the nearest bar for a coffee or a smoke, and back.
##   - the corrillos: two of them meeting stop, face each other and pass a few words (Loc "corrillo_*"), then go on.
##   Off in the self-test (it moves people about itself) but in the modes that turn it on (selftest --unicos, --vidilla).

const WALK_FROM := 0.0          # off-duty walks: round the clock
const WALK_TO := 24.0
const SHOP_R := 150.0           # how far from their shop they wander
const PACE := {"old": 0.95, "kid": 1.45}       # walking speed by voice kind (else ADULT)
const ADULT := 1.15
const EVERY := 2.0

## Shops whose keeper no script of its own puts in or out: id -> [the place in world, its open_at's shop name or ""].
## Shut (by its own hours), the keeper walks round it; open, back behind the counter.
const SHOPS := {"chino": ["chinos", ""], "copista": ["bancosancho", "copia"]}
## ...and those that had no hours at all (mine, the user's rule "Todos los negocios deben tener horarios", 30 Nov 2026): id ->
## {day of the week (0 Monday) or "*" -> [[from, to], ...]}, `to` past 24 for after midnight
const WEEK_VIP := [[9.5, 14.0], [17.0, 22.0]]
const WEEK_COOP := [[8.0, 14.0], [16.0, 19.5]]
const HOURS := {
	"henry": {"*": [[12.5, 16.5], [20.0, 23.5]]},                                   # Henry's kitchen: lunch and supper
	"luis": {"*": [[12.0, 16.0], [19.5, 26.0]]},                                    # Kebab Luis: lunch, and late into the night
	"vip": {"0": WEEK_VIP, "1": WEEK_VIP, "2": WEEK_VIP, "3": WEEK_VIP, "4": WEEK_VIP, "5": [[10.0, 14.0]], "6": []},  # the V.I.P.: shut Sundays
	"loli": {"0": WEEK_COOP, "1": WEEK_COOP, "2": WEEK_COOP, "3": WEEK_COOP, "4": WEEK_COOP, "5": [[8.0, 13.0]], "6": []},  # the co-op
	"pescadera": {"0": [], "1": [[8.5, 14.0]], "2": [[8.5, 14.0]], "3": [[8.5, 14.0]], "4": [[8.5, 14.0]], "5": [[8.5, 14.0]], "6": []},  # fish: Tue-Sat
}
## the tether (see above)
const TETHER_R := 10.0
const NEAR_YOU := 6.0
const STAY_POST := [10.0, 25.0]             # seconds at their spot between outings
const STAY_OUT := [4.0, 9.0]                # seconds at each stop
const NO_TETHER := ["vasile", "pochi", "foski", "edut", "dolores", "goat"]
## the breaks: [from, to] hour windows; a quarter of an hour in them, drawn by name and day; to a bar within BAR_R m
const BREAKS := [[10.75, 11.75], [17.0, 18.0]]
const BAR_R := 120.0
const BAR_STAY := [30.0, 50.0]
## the corrillos
const CORRO_R := 2.6                        # this near, two of them stop for a word
const CORRO_NEAR := 70.0                    # only within this of you (nobody to see them otherwise)
const CORRO_PAIR := 300.0                   # seconds before the same two stop again
const CORRO_EACH := 90.0                    # ...and before either stops with anybody
const CORRO_GAP := 2.8                      # seconds between their lines
const NO_CORRO := ["pochi", "goat"]         # (El Pochi's talks are the user's own)
const OWN_CORRO := {"vasile": "vasile_corrillo", "edut": "edut_corrillo", "chino": "chino_corrillo", "alcalde": "alcalde_corrillo"}

var G
var on := true
var _out := {}                  # id -> their post's state, while out for a walk with their shop shut
var _beats := {}                # "x,z,r" -> the beat (road node -> true)
var _t := 0.0
var _teth := {}                 # id -> the tether's state: post, h, set (the home we gave them), state, until, route, i...
var _inner := {}                # "id x,z" -> their spot is inside a building (no tether)
var _talks: Array = []          # the corrillos under way: {a, b, t, said, keep}
var _pair_t := {}               # "a|b" -> G.time of their last corrillo
var _last_t := {}               # id -> G.time of their last corrillo
var heard: Array = []           # the last lines said in corrillos (the self-test)
var _fetch := {}                # id -> true while walking back to their shop because a mission of yours wants them

func setup(game) -> void:
	G = game
	on = not OS.get_cmdline_user_args().has("--selftest")
	_out.clear()
	_beats.clear()
	_teth.clear()
	_inner.clear()
	_talks.clear()
	_pair_t.clear()
	_last_t.clear()

func hours() -> bool:
	var h := float(G.clock)
	return h >= WALK_FROM and h < WALK_TO

## open by HOURS now (a `to` past 24: the night before's)
static func hours_open(id: String, day: int, hour: float) -> bool:
	var tab: Dictionary = HOURS.get(id, {})
	for dd in [[day, hour], [posmod(day - 1, 7), hour + 24.0]]:
		var rows: Array = tab.get(str(dd[0]), tab.get("*", []))
		for r in rows:
			if float(dd[1]) >= float(r[0]) and float(dd[1]) < float(r[1]):
				return true
	return false

# ---------------- a walk round a point ----------------
## the road nodes within r of a point that join up with the one nearest it (so every one has somewhere to go on to)
func beat_near(around: Vector2, r: float) -> Dictionary:
	var key := "%d,%d,%d" % [roundi(around.x), roundi(around.y), roundi(r)]
	if _beats.has(key):
		return _beats[key]
	var out := {}
	var s: int = MapData.nearest_node(around)
	if s >= 0:
		out[s] = true
		var todo: Array = [s]
		while not todo.is_empty():
			var a: int = todo.pop_back()
			for b in MapData.neighbours(a):
				if not out.has(b) and (MapData.nodes[b] as Vector2).distance_to(around) < r:
					out[b] = true
					todo.append(b)
	_beats[key] = out
	return out

## off for a walk round `around`; false (and left as they were) where no street is near enough
func stroll(n, around: Vector2, r: float) -> bool:
	var b := beat_near(around, r)
	if b.size() < 2:
		return false
	untether(n)
	n.beat = b
	n.walker = true
	n.still = false
	var v := String(n.voice)
	n.wspeed = float(PACE.get("old" if v.begins_with("old") else ("kid" if v == "kid" else ""), ADULT))
	n.wpts = []
	n.wa = -1
	n.wb = -1
	n.wi = 0
	n.wtries = 0
	return true

## along the streets to a point (seen, so not put there out of thin air): no beat, so after it they potter on
func walk_to(n, goal: Vector2) -> void:
	var pts: Array = []
	for q in MapData.path(n.p, goal):
		pts.append(G._pavement(q) if q != goal else goal)
	n.beat = {}
	if pts.is_empty():
		pts = [goal]
	n.walker = true
	n.wpts = pts
	n.wi = 0
	n.wa = -1
	n.wb = MapData.nearest_node(goal)
	n.wtries = 0

func settle(n) -> void:
	n.walker = false
	n.beat = {}
	n.wpts = []
	n.wa = -1
	n.wb = -1
	n.wi = 0

func strolling(n) -> bool:
	return n != null and n.walker and not n.beat.is_empty()

# ---------------- those behind a counter, with their shop shut ----------------
## out for a walk now, their shop shut (game.gd talk_to: only their talk, no shop, while they are)
func out(n) -> bool:
	return n != null and _out.has(String(n.id))

## where a place's street door is: its door_out (an inside set's way out to the town), door, or the place itself
static func door_of(place) -> Vector2:
	if place == null:
		return Vector2.ZERO
	for k in ["door_out", "door", "bank_door"]:
		if place.get(k) is Vector2:
			return place.get(k)
	if place is Node3D:
		return Vector2(place.global_position.x, place.global_position.z)
	return Vector2.ZERO

## Their shop has shut: true when they are out for a walk round it (or will be, once nobody sees them go), false when
## the owner script should hide them as it always did (the self-test, nowhere to put them).
func take(n, near: Vector2, keeper := true) -> bool:
	if G == null or n == null or not is_instance_valid(n):
		return false
	if _out.has(String(n.id)):
		return true
	if not on or not hours() or near == Vector2.ZERO or n.state == "fly" or n.state == "down" or n.state == "busy":
		return false
	var at: Vector2 = G._pavement(near)
	if (not n.away and G.sees(n.p)) or G.sees(at):
		return true                              # (later, where nobody sees them go)
	untether(n)
	_out[String(n.id)] = {"p": n.p, "home": n.home, "h": n.h, "y": n.y, "still": n.still, "set_down": n.set_down,
		"walker": n.walker, "beat": n.beat, "speed": n.wspeed, "near": at, "keeper": keeper}
	n.away = false
	n.visible = true
	n.state = "idle"
	n.y = 0.0
	n.set_down = true
	_put(n, at)
	if not stroll(n, at, SHOP_R):
		n.still = false
	return true

## Back to work: the walk over (only where nobody sees them go nor arrive) and their post's state given back. True
## when the owner script should now place them at their post.
func back(n) -> bool:
	if n == null or not _out.has(String(n.id)):
		return false
	var s: Dictionary = _out[String(n.id)]
	if G.sees(n.p) or G.sees(s["p"]):
		return false
	_end(n)
	return true

## out for a walk and keeping a shop: «tengo cerrao» if they have no talk of their own (game.gd talk_to); the others
## (Pili, Tomasa, the tennis pair, Ángelus) talk as anybody in the street
func keeper(n) -> bool:
	return out(n) and bool(_out[String(n.id)].get("keeper", true))

## A mission of yours wants them and their shop is shut: back now if nobody sees it, else on foot to its door (or
## their spot out in the street) and in.
func fetch(n, door: Vector2) -> void:
	var id := String(n.id)
	if not _out.has(id):
		_fetch.erase(id)
		return
	if back(n):
		_fetch.erase(id)
		return
	if door == Vector2.ZERO or n.p.distance_to(door) < 2.5:
		release(n)
		_fetch.erase(id)
		return
	if not _fetch.has(id):
		_fetch[id] = true
		walk_to(n, G._pavement(door))

## Their business open now (HOURS), or no hours of theirs here: the jobs and errands of a business only then (the user,
## 30 Nov 2026: "Fuera de horario no hay trabajos"); a mission already under way goes on as it was
func on_duty(id: String) -> bool:
	return bool(G.chavisca) or not HOURS.has(id) or hours_open(id, int(G.weekday), float(G.clock))

## at their post now, seen or not (a night beginning where they work: fiesta.gd)
func release(n) -> void:
	if n != null and _out.has(String(n.id)):
		_end(n)

func _end(n) -> void:
	var s: Dictionary = _out[String(n.id)]
	_out.erase(String(n.id))
	_fetch.erase(String(n.id))
	settle(n)
	n.beat = s["beat"]
	n.walker = bool(s["walker"])
	n.wspeed = float(s["speed"])
	n.home = s["home"]
	n.h = float(s["h"])
	n.y = float(s["y"])
	n.still = bool(s["still"])
	n.set_down = bool(s["set_down"])
	n.state = "idle"
	_put(n, s["p"])

func _put(n, to: Vector2) -> void:
	n.p = to
	n.global_position = MapData.at(to, MapData.foot(to) - MapData.height(to))
	n.reset_physics_interpolation()
	n.sync()

func tick(dt: float) -> void:
	if G == null:
		return
	_corro_tick(dt)
	_t -= dt
	if _t > 0.0:
		return
	_t = EVERY
	_shops()
	_terraces()
	if on and (G.phase == "play" or G.phase == "free"):
		_tether_all()
		_corro_find()
	if _out.is_empty() or (on and hours()):
		return
	for id in _out.keys():                       # (the walks turned off: whoever is out goes home, unseen)
		var n = G.named.get(id)
		if n == null or not is_instance_valid(n):
			_out.erase(id)
			continue
		if G.sees(n.p):
			continue
		_end(n)
		n.away = true
		n.visible = false

## A bar's terrace with its bar shut: the tables stay out, nobody at them (the user, 30 Nov 2026: «Que con el bar cerrado
## ya no se siente nadie»). Its customers (props.gd terrazas[].folk) go and come back where nobody sees it.
func _terraces() -> void:
	if G.get("props") == null or G.props == null:
		return
	for t in G.props.terrazas:
		if not t.has("owner") or not is_instance_valid(t["owner"]):
			continue
		var open: bool = t["owner"].open_at(int(G.weekday), float(G.clock))
		for n in t.get("folk", []):
			if n == null or not is_instance_valid(n) or n.state == "fly" or n.state == "down":
				continue
			if n.away == (not open) or G.sees(n.p):
				continue
			n.away = not open
			n.visible = open

## the keepers of SHOPS and HOURS: out with their shop shut, back when it opens or a mission or job of yours wants them
func _shops() -> void:
	if G.get("world") == null or G.world == null:
		return
	for id in SHOPS:
		var n = G.named.get(id)
		var place = G.world.get(SHOPS[id][0])
		if n == null or not is_instance_valid(n) or place == null or not place.has_method("open_at"):
			continue
		var d := int(G.weekday)
		var h := float(G.clock)
		var shop: String = SHOPS[id][1]
		var open: bool = bool(place.open_at(shop, d, h)) if shop != "" else bool(place.open_at(d, h))
		if id == "copista" and place.has_method("for_the_posters") and bool(place.for_the_posters(G)):
			open = true                          # (open for the Recress's posters: bancosancho.gd)
		if _wanted(n):
			fetch(n, door_of(place))
		elif open or bool(G.chavisca):
			back(n)
		elif not (G.indoors and is_same(G.inside_of, place.get("tienda"))):
			take(n, door_of(place))
	for id in HOURS:
		var n = G.named.get(id)
		if n == null or not is_instance_valid(n):
			continue
		var door := _hours_door(id, n)
		var open: bool = hours_open(id, int(G.weekday), float(G.clock)) or bool(G.chavisca)
		if _wanted(n):
			fetch(n, door)
		elif open:
			back(n)
		elif door != Vector2.ZERO and not G.indoors:
			take(n, door)

## where they walk round with their shop shut: its street door, or their own spot out in the street
func _hours_door(id: String, n) -> Vector2:
	var post: Vector2 = _out[id]["p"] if _out.has(id) else (_teth[id]["post"] if _teth.has(id) else n.home)
	match id:
		"henry":
			if G.places.has("henry"):
				return G.places["henry"]["p"]
		"luis":
			if G.places.has("kebab"):
				return G.places["kebab"]["p"]
		"vip":
			if G.get("vip") != null and G.vip != null and G.vip.get("door_out") is Vector2:
				return G.vip.door_out
			return Vector2.ZERO
		"pescadera":
			var t = G.pili._tienda() if G.get("pili") != null and G.pili != null and G.pili.has_method("_tienda") else null
			return door_of(t)
	return post

## a mission or a job of yours wants them where they are
func _wanted(n) -> bool:
	if G.marcas != null and n in G.marcas._list:
		return true
	if G.side != null and String(G.side.get("who", "")) == String(n.id):
		return true
	if G.phase == "play" and G.si >= 0 and G.si < G.steps.size():
		var s: Dictionary = G.steps[G.si]
		for k in ["npc", "passenger", "who"]:
			if String(s.get(k, "")) == String(n.id):
				return true
		if String(s.get("type", "")) == "goto" and G.si + 1 < G.steps.size():      # (on your way to them)
			var nx: Dictionary = G.steps[G.si + 1]
			if String(nx.get("type", "")) != "call" and (String(nx.get("npc", "")) == String(n.id) or String(nx.get("who", "")) == String(n.id)):
				return true
	return false

# ---------------- the tether: about their spot ----------------
## held at their spot: talking, wanted, or you near
func _held(n, post: Vector2) -> bool:
	if (G.dlg != null and G.dlg.get("from") == n) or (G._ask != null and G._ask.get("from") == n) or G.talk_npc == n:
		return true
	if _wanted(n):
		return true
	return G.player != null and (G.player.p.distance_to(n.p) < NEAR_YOU or G.player.p.distance_to(post) < NEAR_YOU)

## their spot is inside a building (a set off the map, a counter): far from any street
func _indoors(id: String, post: Vector2) -> bool:
	var key := "%s %d,%d" % [id, roundi(post.x), roundi(post.y)]
	if not _inner.has(key):
		var r: Dictionary = MapData.nearest_road(post, true)
		_inner[key] = r.is_empty() or (r["p"] as Vector2).distance_to(post) > 30.0
	return _inner[key]

func _can_tether(id: String, n) -> bool:
	return n.still and not n.walker and not n.away and n.state == "idle" and not out(n) and not (id in NO_TETHER) and not _talking(n)

## nothing in the way from a to b (the town's solid things, at waist height)
func _clear(a: Vector2, b: Vector2) -> bool:
	var space = G.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(MapData.at(a, 1.0), MapData.at(b, 1.0), 1)
	return space.intersect_ray(q).is_empty()

## the stops of one outing from their spot: [{p, look (a point to face, or null), smoke, wave}]
func _route(id: String, n, post: Vector2, h: float) -> Array:
	var out: Array = []
	var w = G.world
	match id:
		"anselmo":                               # round the front of the church, slowly
			out = _ring(post, post + Vector2(sin(h), cos(h)) * 5.0, 5.0, h + PI, [0.9, 1.8, 2.7] if randf() < 0.5 else [-0.9, -1.8, -2.7], false)
		"genaro":                                # round the mill, looking up at it
			var m = w.get("molino") if w != null else null
			if m != null:
				var c := Vector2(m.global_position.x, m.global_position.z)
				var r := clampf(post.distance_to(c), 3.0, 9.0)
				var sg := 1.0 if randf() < 0.5 else -1.0
				out = _ring(post, c, r, atan2(post.x - c.x, post.y - c.y), [0.6 * sg, 1.2 * sg], true)
		"koke":                                  # round his taxi
			var car = G.koke.car if G.get("koke") != null and G.koke != null else null
			if car != null and is_instance_valid(car):
				var c := Vector2(car.global_position.x, car.global_position.z)
				if c.distance_to(post) < TETHER_R - 3.0:
					out = _ring(post, c, 2.6, atan2(post.x - c.x, post.y - c.y), [1.2, 2.4, 3.6], true)
		"nino_negro":                            # round the playground
			if w != null and w.get("plaza") != null and w.plaza != null:
				var c: Vector2 = w.plaza.spot(w.plaza.PLAY.x, w.plaza.PLAY.y)
				var r: float = float(w.plaza.PLAY_R) + 1.5
				out = _ring(post, c, r, atan2(post.x - c.x, post.y - c.y), [0.5, 1.0, 1.5] if randf() < 0.5 else [-0.5, -1.0, -1.5], true)
		"alcalde":                               # up and down his front, waving to the town
			var along := Vector2(cos(h), -sin(h))
			for k in ([4.0, -4.0] if randf() < 0.5 else [-4.0, 4.0]):
				var q: Vector2 = post + along * float(k)
				if _clear(post, q):
					out.append({"p": q, "look": q + Vector2(sin(h), cos(h)) * 10.0, "wave": true})
		"venancio", "rufiano":                   # a cigarette a few steps off
			var r: Dictionary = MapData.nearest_road(post, true)
			var q: Vector2 = post
			var u := Vector2(sin(h), cos(h))
			if not r.is_empty():
				u = r["u"]
				var to_road: Vector2 = (r["p"] as Vector2) - post
				q = post + to_road.normalized() * minf(to_road.length() * 0.6, 4.0) + u * randf_range(-3.0, 3.0)
			if q.distance_to(post) > 0.5 and q.distance_to(post) < TETHER_R and _clear(post, q):
				out.append({"p": q, "look": q + u * (8.0 if randf() < 0.5 else -8.0), "smoke": true})
			else:
				out.append({"p": post, "look": null, "smoke": true})      # (no way out: a cigarette where they are)
		"luis":                                  # out front, looking up and down the street for custom
			var r: Dictionary = MapData.nearest_road(post, true)
			if not r.is_empty():
				var to_road: Vector2 = (r["p"] as Vector2) - post
				var q: Vector2 = post + to_road.normalized() * minf(to_road.length() * 0.7, 6.0)
				if q.distance_to(post) > 0.5 and _clear(post, q):
					out.append({"p": q, "look": q + (r["u"] as Vector2) * 10.0})
					out.append({"p": q, "look": q - (r["u"] as Vector2) * 10.0})
	if out.is_empty():                           # anybody else: two stops about their spot, looking along the street
		var prev := post
		for k in range(2):
			for _try in range(6):
				var a := randf() * TAU
				var q: Vector2 = post + Vector2(sin(a), cos(a)) * randf_range(3.0, TETHER_R - 1.0)
				if _clear(prev, q) and _clear(q, post):
					var r: Dictionary = MapData.nearest_road(q, true)
					var u: Vector2 = (r["u"] as Vector2) if not r.is_empty() else Vector2(sin(a), cos(a))
					out.append({"p": q, "look": q + u * (8.0 if randf() < 0.5 else -8.0)})
					prev = q
					break
	return out

## stops round a centre c at radius r, from angle a0 by the steps given, each in reach of their spot and in sight of the last
func _ring(post: Vector2, c: Vector2, r: float, a0: float, steps: Array, look_c: bool) -> Array:
	var pts: Array = []
	var prev := post
	for da in steps:
		var a: float = a0 + float(da)
		var q: Vector2 = c + Vector2(sin(a), cos(a)) * r
		if q.distance_to(post) > TETHER_R or not _clear(prev, q):
			break
		pts.append({"p": q, "look": c if look_c else null})
		prev = q
	return pts

func _effects(n, stop, on_now: bool) -> void:
	if stop == null:
		return
	if bool(stop.get("smoke", false)) and not bool(n.look_data.get("smoke", false)) and n.neck != null:
		var cig = n.neck.get_node_or_null("cigarette")
		if on_now and cig == null:
			n._cigarette()
		elif not on_now and cig != null:
			cig.free()
	if bool(stop.get("wave", false)):
		n.hand_at = Vector3(0.44, 1.72, 0.16) if on_now else null

## leaving their spot (Rufiano: down off his kiosk's floor onto the pavement) and back on it
func _off_post(id: String, n, leaving: bool) -> void:
	if id != "rufiano" or G.get("rufiano") == null or G.rufiano == null:
		return
	var k = G.rufiano.kiosk()
	var up: float = float(k.get("seller_up")) if k != null and k.get("seller_up") != null else 0.16
	n.y = 0.0 if leaving else up
	n.set_down = leaving

## out of their spot now, on a tether outing or a break (rufiano.gd: not put back on his floor meanwhile)
func off_spot(n) -> bool:
	return n != null and _teth.has(String(n.id)) and String(_teth[String(n.id)]["state"]) != "post"

## end it, wherever they are: their spot is their home again
func untether(n) -> void:
	if n == null:
		return
	var id := String(n.id)
	if not _teth.has(id):
		return
	var t: Dictionary = _teth[id]
	var r: Array = t.get("route", [])
	if String(t["state"]) == "out" and int(t.get("i", 0)) < r.size():
		_effects(n, r[int(t["i"])], false)
	if String(t["state"]) in ["break", "bar", "back"]:
		settle(n)
		n.still = true
	if String(t["state"]) != "post" or n.p.distance_to(t["post"]) > 0.8:
		_off_post(id, n, false)
	n.home = t["post"]
	_teth.erase(id)

func _tether_all() -> void:
	for id in G.named:
		var n = G.named[id]
		if n == null or not is_instance_valid(n) or String(id) == "":
			continue
		var t = _teth.get(id)
		if t == null:
			if not _can_tether(id, n) or _indoors(id, n.home):
				continue
			t = {"post": n.home, "h": n.h, "set": n.home, "state": "post", "faced": true,
				"until": G.time + randf_range(STAY_POST[0], STAY_POST[1])}
			_teth[id] = t
		_tether(id, n, t)

func _tether(id: String, n, t: Dictionary) -> void:
	var st: String = t["state"]
	if n.away or out(n):
		untether(n)
		return
	if n.state == "fly" or n.state == "down" or n.state == "busy":
		return
	if (st == "post" or st == "out") and (n.home != t["set"] or not n.still or n.walker):
		var was: Vector2 = n.home                # (somebody else moved them: rondas, a mission, their owner)
		untether(n)
		n.home = was
		return
	var post: Vector2 = t["post"]
	var held := _held(n, post)
	match st:
		"post":
			if not bool(t.get("faced", true)) and n.p.distance_to(post) < 0.8:
				n.h = float(t["h"])
				t["faced"] = true
				_off_post(id, n, false)
			if held or G.time < float(t["until"]) or n.p.distance_to(post) > 0.8:
				return
			if _break_due(id, n, t, post):
				return
			var route := _route(id, n, post, float(t["h"]))
			if route.is_empty():
				t["until"] = G.time + randf_range(STAY_POST[0], STAY_POST[1])
				return
			t["route"] = route
			t["i"] = 0
			t["at"] = -1.0
			t["start"] = G.time
			t["state"] = "out"
			if (route[0]["p"] as Vector2).distance_to(post) > 0.5:
				_off_post(id, n, true)
			_go(n, t, route[0]["p"])
		"out":
			var route: Array = t["route"]
			var i: int = t["i"]
			if held or G.time - float(t["start"]) > 60.0:
				_effects(n, route[i] if i < route.size() else null, false)
				_home(n, t)
				return
			if float(t["at"]) < 0.0:
				if n.p.distance_to(n.home) < 0.8:
					t["at"] = G.time
					t["leave"] = G.time + randf_range(STAY_OUT[0], STAY_OUT[1]) * (2.5 if bool(route[i].get("smoke", false)) else 1.0)
					if route[i].get("look") is Vector2:
						var lk: Vector2 = route[i]["look"] - n.p
						n.h = atan2(lk.x, lk.y)
					_effects(n, route[i], true)
				return
			if G.time < float(t["leave"]):
				return
			_effects(n, route[i], false)
			i += 1
			t["i"] = i
			if i >= route.size():
				_home(n, t)
			else:
				t["at"] = -1.0
				_go(n, t, route[i]["p"])
		"break":                                 # on the way to the bar
			if _wanted(n):
				_back_from_bar(n, t)
			elif n.p.distance_to(t["bar"]) < 2.5 or G.time - float(t["start"]) > 150.0:
				settle(n)
				n.still = true
				n.home = n.p
				t["state"] = "bar"
				t["leave"] = G.time + randf_range(BAR_STAY[0], BAR_STAY[1])
		"bar":                                   # at the bar, a coffee or a smoke
			if _wanted(n) or G.time >= float(t["leave"]):
				_back_from_bar(n, t)
		"back":                                  # on the way back
			if n.p.distance_to(post) < 3.0 or G.time - float(t["start"]) > 200.0:
				settle(n)
				if n.p.distance_to(post) > 25.0 and not G.sees(n.p) and not G.sees(post):
					_put(n, post)
				n.still = true
				_home(n, t)

func _go(n, t: Dictionary, to: Vector2) -> void:
	n.home = to
	t["set"] = to

## back to their spot (on foot, the last few metres: game.gd walks the still back to their home)
func _home(n, t: Dictionary) -> void:
	_go(n, t, t["post"])
	t["state"] = "post"
	t["faced"] = false
	t["until"] = G.time + randf_range(STAY_POST[0], STAY_POST[1])

# ---------------- the breaks ----------------
## is it their quarter of an hour for a coffee or a smoke? then off to the nearest bar (true when they go)
func _break_due(id: String, n, t: Dictionary, post: Vector2) -> bool:
	var h := float(G.clock)
	for b in range(BREAKS.size()):
		var w: Array = BREAKS[b]
		var at: float = float(w[0]) + float(posmod(hash([id, int(G.day_n), b]), 1000)) / 1000.0 * (float(w[1]) - float(w[0]) - 0.25)
		var key := "%d %d" % [int(G.day_n), b]
		if h < at or h > at + 0.25 or String(t.get("done", "")) == key:
			continue
		t["done"] = key
		if G.get("rondas") != null and G.rondas != null and G.rondas.wanted(n):
			return false                         # (the story keeps them at their spot: Josefa, Alberto and La Chiki...)
		var bar := _bar_near(post)
		if bar == Vector2.ZERO or not _can_leave(post):
			return false
		_off_post(id, n, true)
		n.still = false
		walk_to(n, bar)
		t["bar"] = bar
		t["state"] = "break"
		t["start"] = G.time
		return true
	return false

## from their spot straight out to the pavement with nothing in the way (not from behind a counter or a kiosk's glass)
func _can_leave(post: Vector2) -> bool:
	var kerb: Vector2 = G._pavement(post)
	return kerb.distance_to(post) < 0.5 or _clear(post, kerb)

func _bar_near(post: Vector2) -> Vector2:
	if G.get("rondas") == null or G.rondas == null:
		return Vector2.ZERO
	var best := Vector2.ZERO
	for q in (G.rondas.zones.get("bar", []) as Array):
		var d: float = (q as Vector2).distance_to(post)
		if d > 8.0 and d < BAR_R and (best == Vector2.ZERO or d < best.distance_to(post)):
			best = q
	return best

func _back_from_bar(n, t: Dictionary) -> void:
	n.still = false
	walk_to(n, t["post"])
	t["state"] = "back"
	t["start"] = G.time

## off for a break now, whatever the hour (the self-test)
func send_on_break(n) -> bool:
	var id := String(n.id)
	if not _teth.has(id):
		return false
	var t: Dictionary = _teth[id]
	var bar := _bar_near(t["post"])
	if bar == Vector2.ZERO or not _can_leave(t["post"]):
		return false
	_off_post(id, n, true)
	n.still = false
	walk_to(n, bar)
	t["bar"] = bar
	t["state"] = "break"
	t["start"] = G.time
	return true

# ---------------- the corrillos ----------------
func _talking(n) -> bool:
	for c in _talks:
		if c["a"] == n or c["b"] == n:
			return true
	return false

func corrillo_with(n) -> bool:
	return _talking(n)

func _free_for_corro(id: String, n) -> bool:
	if n == null or not is_instance_valid(n) or n.away or n.state != "idle" or id in NO_CORRO or _talking(n):
		return false
	if (G.dlg != null and G.dlg.get("from") == n) or G.talk_npc == n:
		return false
	if G.get("vasile") != null and G.vasile != null and G.vasile.n == n and bool(G.vasile.asleep):
		return false
	return G.time - float(_last_t.get(id, -9999.0)) > CORRO_EACH

func _corro_find() -> void:
	if _talks.size() >= 2 or G.player == null:
		return
	var near: Array = []
	for id in G.named:
		var n = G.named[id]
		if _free_for_corro(String(id), n) and n.p.distance_to(G.player.p) < CORRO_NEAR:
			near.append(n)
	for i in range(near.size()):
		for j in range(i + 1, near.size()):
			var a = near[i]
			var b = near[j]
			if a.p.distance_to(b.p) > CORRO_R:
				continue
			var key := "%s|%s" % ([a.id, b.id] if String(a.id) < String(b.id) else [b.id, a.id])
			if G.time - float(_pair_t.get(key, -9999.0)) < CORRO_PAIR:
				continue
			start_corrillo(a, b)
			return

## the two of them stop for a word (also the self-test)
func start_corrillo(a, b) -> void:
	var key := "%s|%s" % ([a.id, b.id] if String(a.id) < String(b.id) else [b.id, a.id])
	_pair_t[key] = G.time
	_last_t[String(a.id)] = G.time
	_last_t[String(b.id)] = G.time
	var c := {"a": a, "b": b, "t": 0.0, "said": 0, "lines": []}
	for m in [a, b]:
		m.state = "busy"
	_talks.append(c)

## who it is, as you would call them in the street: without the article nor what they do ("El Henry" -> "Henry")
static func address(name: String) -> String:
	var s := name
	var cut := s.find(" (")
	if cut > 0:
		s = s.left(cut)
	for art in ["El ", "La ", "The "]:
		if s.begins_with(art) and s.length() > art.length():
			s = s.substr(art.length())
			break
	return s

func _line(speaker, other, phase: String) -> String:
	var key: String = OWN_CORRO.get(String(speaker.id), "corrillo_" + phase)
	var pool = Loc.t(key)
	if not (pool is Array) or pool.is_empty():
		return ""
	return String(pool.pick_random()).replace("{otro}", address(other.shown_name()))

## the lines said in the corrillos under way (the self-test)
func corrillo_lines() -> Array:
	var out: Array = []
	for c in _talks:
		out += c["lines"]
	return out

func _corro_tick(dt: float) -> void:
	for c in _talks.duplicate():
		var a = c["a"]
		var b = c["b"]
		var gone: bool = not is_instance_valid(a) or not is_instance_valid(b) or a.state != "busy" or b.state != "busy" \
			or (G.dlg != null and (G.dlg.get("from") == a or G.dlg.get("from") == b)) or a.away or b.away
		if not gone:
			c["t"] = float(c["t"]) + dt
			for m in [[a, b], [b, a]]:
				var d: Vector2 = m[1].p - m[0].p
				m[0].h = lerp_angle(m[0].h, atan2(d.x, d.y), 1.0 - exp(-6.0 * dt))
				m[0].anim(false, dt, 0.0)
				m[0].sync()
			var due: int = int(float(c["t"]) / CORRO_GAP)
			if due >= int(c["said"]) and int(c["said"]) < 4:
				var phase: String = ["hola", "resp", "charla", "adios"][int(c["said"])]
				var who = a if int(c["said"]) % 2 == 0 else b
				var line := _line(who, b if who == a else a, phase)
				if line != "":
					who.bark(line, CORRO_GAP + 0.4)
					c["lines"].append(line)
					heard.append(line)
					if heard.size() > 8:
						heard.pop_front()
				c["said"] = int(c["said"]) + 1
			if float(c["t"]) < CORRO_GAP * 4.0 + 0.6:
				continue
		_talks.erase(c)
		for m in [a, b]:
			if is_instance_valid(m) and m.state == "busy":
				m.state = "idle"
