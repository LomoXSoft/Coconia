extends RefCounted
## Vasile Ciobanu, "El Rumano" (the user, 29 Nov 2026: "un nuevo NPC único, sin misiones, que se llame Vasile Ciobanu, el
## vagabundo rumano. Un rumano de 72 años con coleta que huyó de la Rumanía comunista para buscar una vida mejor en
## España. Es alcohólico, iba para Madrid pero un día se emborrachó, se cayó en un remolque y apareció en Madridejos hace
## 50 años, y aquí se quedó").
##
##   Talks: in infinitives and of himself in the third person, with a Romanian accent and a curse in Romanian under his
##   breath; his tales of Ceaușescu's Romania and of Franco's Spain end with him passed out drunk somewhere (Loc "vasile",
##   twelve of them, cycled by game.gd _chat). One talk in three is instead something very deep about life and why a society must not
##   fall into communism, ending in a burp or a joke about drink or a nap (Loc "vasile_profundo", eight). He came in November 1975, the week Franco died (the user liked it). Shown
##   as "El Rumano", he gives his full name the first time (Loc "vasile_hola"), and that first talk ends asking you to
##   destroy communism or bring him a brick of wine: either way it is the wine ("Mismamente"; communism: "El comunismo
##   caer en el 89, Vasile no enterarse, estar dormido en un pajar").
##   The wine: "Don Sifón" (the user's brand), a pack of bricks for 8 € at the supermarkets (Mercamona, MasAhorro,
##   Merkocarry, Noche), the chinos and the MaxiPrecio (the user: "Maxi Precio también"), a spinning pack at each;
##   it goes in your bag (inventory "vino") and is given by talking to him: the first of the day +10 of his trust,
##   another the same day he keeps without a point more; after a drink he sways and hiccups for a while.
##   Where: always on the move with nowhere to go, round the old centre and off to its parks and churches now and then
##   (the user: "casco + parques/iglesias"); from 01:00 to 09:00 (the user, 30 Nov 2026: "Que duerma mejor de 01:00 a 9:00";
##   23:00 to 07:00 before) asleep on the nearest bench, eyes shut and Zs rising,
##   or, when it rains, in a doorway (the user: "Se va a un portal"). In the Modo Golismeo all the same.

const LOOK := {"top": 24, "shirt": 0x5e4a33, "shirt2": 0x8a8478, "detail": 0x3a2e22, "skin": 0xe2a986, "hair": 0xc9c6c0,
	"hair_style": 5, "canas": 3, "face": 5, "brows": 1, "eyes": 2, "eye_color": 0x5a6a72, "nose": 1, "build": 0.95,
	"scale": 0.97, "shoes": 0x3a2e24, "shoe_type": 1, "hat": ""}
const PACE := 0.95              # metres a second: nowhere to be
const DRUNK_PACE := 0.7
const CENTRE := Vector2(-70.0, 15.0)     # the old centre, between the square and the Divino Salvador
const CASCO_R := 380.0
## the parks and churches he wanders off to (MapData.poi names), all within ~650 m of the centre
const PLACES := ["Plaza del Ayuntamiento", "Iglesia del Divino Salvador", "Antiguo convento de San Francisco",
	"Parque de la Caridad", "Cruz en honor", "Jardines Asodema", "Parque trasero Asodema", "Iglesia de Santa Ana",
	"Convento de Santa Ana", "Parque del Cerro", "Parque Infantil", "Parque del Recinto Ferial", "Parque del Paseo del Cristo",
	"Cristo del Prado"]
const NO_ROADS := ["primary", "primary_link", "trunk", "trunk_link", "motorway", "motorway_link", "track"]
const SLEEP_FROM := 1.0
const SLEEP_TO := 9.0
const EVERY := 2.0
const PRICE := 8
const ITEM := "vino"
const TRUST := 10
const DEEP_EVERY := 3          # one talk in three, something very deep (Loc "vasile_profundo")
const DRUNK_FOR := 75.0          # seconds of swaying and hiccups after a brick
const BUY_REACH := 1.6
const Parts = preload("res://scripts/parts.gd")

var G
var n                           # himself (npc.gd)
var _t := 0.0
var _trip_t := 90.0             # seconds until he sets off to a park or a church
var asleep := false
var _bed := {}                  # where he sleeps tonight: {"p" feet, "h" heading, "y" lift, "seat" (bench) or not}
var _going := 0.0               # walking to his bed: seconds on the way (0 = not going)
var _zs: Array = []             # the Zs over him
var _drunk := 0.0
var _hic := 0.0
var _wine_spawned := false

func setup(game) -> void:
	G = game
	var at: Vector2 = G._pavement(MapData.poi("Iglesia del Divino Salvador") + Vector2(-25.0, 10.0))
	n = G._make_npc("vasile", LOOK.duplicate(), "old_m", at)
	n.still = false
	n.beat = beat()
	arm()
	dress(n)

## on the move again, round his beat (game.gd _walker_plan stops a walker who has nowhere to go: back on)
func arm() -> void:
	n.walker = true
	n.wspeed = DRUNK_PACE if _drunk > 0.0 else PACE
	if n.wpts.is_empty():
		n.wa = -1
		n.wb = -1

## The road nodes he keeps to: the old centre's streets (not the main roads nor the tracks); those of the way to each
## of his parks and churches and round them are added one place a tick after (_grow: no time taken from the loading).
var _ok := {}
var _todo: Array = []
func beat() -> Dictionary:
	_ok = {}
	for r in MapData.roads:
		if String(r["h"]) in NO_ROADS:
			continue
		for i in r["p"]:
			_ok[i] = true
	var out := {}
	for i in _ok:
		if MapData.nodes[i].distance_to(CENTRE) < CASCO_R:
			out[i] = true
	_todo = PLACES.duplicate()
	return out

func _grow() -> void:
	var to: Vector2 = MapData.poi(String(_todo.pop_back()))
	if to == Vector2.ZERO:
		return
	for i in _ok:
		if MapData.nodes[i].distance_to(to) < 70.0:
			n.beat[i] = true
	for q in MapData.path(CENTRE, to):
		var k: int = MapData.nearest_node(q)
		if k >= 0:
			n.beat[k] = true

## every place of his reached (the self-test)
func grown() -> bool:
	return _todo.is_empty()

func _sleep_hour() -> bool:
	return G.clock >= SLEEP_FROM and G.clock < SLEEP_TO      # (01:00 to 09:00: both on the same side of midnight)

func tick(dt: float) -> void:
	if n == null or not is_instance_valid(n):
		return
	if not _todo.is_empty():
		_grow()
	if not _wine_spawned and G.pickups != null:
		spawn_wine()
	if asleep:
		_pose()                                  # (a talk turns them to you, a knock sends them flying: back as he lay)
		_zzz(dt)
	elif _drunk > 0.0:
		_drunk -= dt
		_sway(dt)
	if _going > 0.0:
		_going += dt
		if n.state == "idle" or n.state == "walk":
			if n.p.distance_to(_bed["p"]) < 1.4 or _going > 200.0 or not G.sees(n.p):
				_lie()
	_t -= dt
	if _t > 0.0:
		return
	_t = EVERY
	_respawn_wine()
	_wine_shown()
	if n.state == "fly" or n.state == "down":
		return
	if _sleep_hour():
		if asleep and bool(G.raining) and _bed.has("seat"):      # rain on his bench: off to a doorway
			_wake(false)
		if not asleep and _going <= 0.0:
			_to_bed()
		return
	if asleep or _going > 0.0:
		_wake(true)
	if not n.walker:
		arm()
	_trip_t -= EVERY
	if _trip_t <= 0.0:
		_trip_t = randf_range(150.0, 320.0)
		_trip()

## off to one of his parks or churches, the long way round as it comes
func _trip() -> void:
	var far: Array = []
	for name in PLACES:
		var to: Vector2 = MapData.poi(name)
		if to != Vector2.ZERO and to.distance_to(n.p) > 120.0 and not _todo.has(name):
			far.append(to)
	if far.is_empty():
		return
	_walk_to(G._pavement(far.pick_random()))

func _walk_to(goal: Vector2) -> void:
	var pts: Array = []
	for q in MapData.path(n.p, goal):
		pts.append(G._pavement(q) if q != goal else goal)
	if pts.is_empty():
		return
	n.walker = true
	n.wpts = pts
	n.wi = 0
	n.wa = -1
	n.wb = MapData.nearest_node(goal)
	n.wtries = 0

# ---------------- the night ----------------
## Tonight's bed: the nearest bench within 300 m (rain or not, under a roof there is none: a doorway when it rains),
## else the nearest house front.
func bed(from: Vector2) -> Dictionary:
	if not bool(G.raining) and G.props != null:
		var best = null
		var bd := 300.0
		for b in G.props.get_children():
			if not (b is Node3D) or String(b.get_meta("kind", "")) != "bench":
				continue
			var d: float = Vector2(b.global_position.x, b.global_position.z).distance_to(from)
			if d < bd:
				bd = d
				best = b
		if best != null:
			var seat: Vector3 = best.to_global(Vector3(0.0, 0.45, 0.05))
			var along3: Vector3 = best.global_transform.basis.x
			var along := Vector2(along3.x, along3.z).normalized()
			var c := Vector2(seat.x, seat.z)
			var feet: Vector2 = c + along * 0.8
			return {"p": feet, "h": atan2(along.x, along.y), "y": maxf(0.3, seat.y + 0.04 - MapData.foot(feet)), "seat": best}
	# a doorway: by the facade of the street he is in, lying along it
	var r := MapData.nearest_road(from, true)
	var u: Vector2 = r["u"]
	var perp := Vector2(-u.y, u.x)
	var side := 1.0 if (from - r["p"]).dot(perp) >= 0.0 else -1.0
	var spot: Vector2 = r["p"] + perp * maxf(1.2, MapData.side_room(r) - 0.5) * side
	return {"p": spot + u * 0.8, "h": atan2(u.x, u.y), "y": 0.0}

func _to_bed() -> void:
	_bed = bed(n.p)
	if not G.sees(n.p) and not G.sees(_bed["p"]):
		_lie()                                   # (nobody watching: he is there already)
		return
	_going = 0.01
	_walk_to(_bed["p"])

func _lie() -> void:
	_going = 0.0
	if _bed.is_empty():
		_bed = bed(n.p)
	asleep = true
	_drunk = 0.0
	n.walker = false
	n.wpts = []
	n.state = "busy"
	n.p = _bed["p"]
	n.inner.rotation.z = 0.0
	_pose()
	n.sync()

## lying face up, the head away from the feet (as "down" does: game.gd), on the bench's seat or the ground
func _pose() -> void:
	if n.state == "fly":
		return
	if n.state != "busy":                        # (knocked off and up again: back to bed)
		n.state = "busy"
		n.p = _bed["p"]
	n.h = float(_bed["h"])
	n.y = float(_bed["y"])
	n.inner.rotation.x = -PI / 2.0
	n.inner.position.y = 0.35
	n.set_blink(1.0)

func _wake(morning: bool) -> void:
	_going = 0.0
	var was_at: Vector2 = n.p
	asleep = false
	n.state = "idle"
	n.y = 0.0
	n.inner.rotation.x = 0.0
	n.inner.position.y = 0.0
	n.set_blink(0.0)
	n.p = G._pavement(was_at)
	n.wpts = []
	arm()
	for z in _zs:
		z.queue_free()
	_zs.clear()
	_bed = {}
	if morning:
		n.bark(Loc.t("vasile_despierta").pick_random(), 3.0)
	n.sync()

## the Zs: one every second or so, up and off to one side, fading (only near enough to be seen)
var _z_t := 0.0
func _zzz(dt: float) -> void:
	var near: bool = G.player != null and n.p.distance_squared_to(G.player.p) < 60.0 * 60.0
	_z_t -= dt
	if _z_t <= 0.0 and near and _zs.size() < 4:
		_z_t = 0.9
		var z := Label3D.new()
		z.text = "Z"
		z.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		z.font_size = 64
		z.pixel_size = 0.006
		z.outline_size = 12
		z.modulate = Color(1, 1, 1)
		z.outline_modulate = Color(0.16, 0.18, 0.32)
		z.set_meta("age", 0.0)
		G.add_child(z)
		_zs.append(z)
	var head: Vector2 = n.p - Vector2(sin(n.h), cos(n.h)) * 1.35
	var base: Vector3 = Vector3(head.x, MapData.foot(head) + float(_bed.get("y", 0.0)) + 0.55, head.y)
	for z in _zs.duplicate():
		var age: float = float(z.get_meta("age")) + dt
		z.set_meta("age", age)
		if age > 3.4:
			z.queue_free()
			_zs.erase(z)
			continue
		z.global_position = base + Vector3(sin(age * 2.2) * 0.12 + age * 0.12, age * 0.42, 0.0)
		z.font_size = int(40 + age * 18.0)
		z.modulate.a = clampf(1.2 - age / 3.4, 0.0, 1.0)

# ---------------- the wine ----------------
## after a brick: a sway from side to side and a hiccup now and then
func _sway(dt: float) -> void:
	if n.state != "idle" and n.state != "walk":
		return
	n.inner.rotation.z = sin(Time.get_ticks_msec() / 380.0) * 0.11 * clampf(_drunk / 20.0, 0.0, 1.0)
	_hic -= dt
	if _hic <= 0.0:
		_hic = randf_range(4.0, 8.0)
		n.bark(Loc.t("vasile_hip").pick_random(), 1.4)
		Sfx.beep(330.0, 0.05, 1, -18.0, 180.0)
	if _drunk <= 0.0:
		n.inner.rotation.z = 0.0
		n.wspeed = PACE

## the shops that sell it: [tag, shop, where in it, indoors]
func shops() -> Array:
	var out: Array = []
	var w = G.world
	if w == null:
		return out
	if w.get("chinos") != null and w.chinos.get("tienda") != null:
		out.append(["vino_chinos", w.chinos.tienda, w.chinos.tienda.counter_front + Vector2(1.4, 0.0), true, w.chinos])
	if w.get("noche") != null and w.noche.get("tienda") != null:
		out.append(["vino_noche", w.noche.tienda, w.noche.tienda.counter_front + Vector2(1.4, 0.0), true, w.noche])
	if w.get("merkocarry") != null and w.merkocarry.get("tienda") != null:
		out.append(["vino_merkocarry", w.merkocarry.tienda, w.merkocarry.tienda.counter_front + Vector2(1.5, 0.0), true, w.merkocarry])
	if w.get("maxiprecio") != null and w.maxiprecio.get("dentro") != null:
		out.append(["vino_maxiprecio", w.maxiprecio.dentro, w.maxiprecio.dentro.client_spot + Vector2(0.0, -1.2), true, w.maxiprecio])
	if w.get("mercamona") != null:
		out.append(["vino_mercamona", null, w.mercamona.door, false, w.mercamona])
	if w.get("masahorro") != null:
		out.append(["vino_masahorro", null, w.masahorro.door, false, w.masahorro])
	return out

func spawn_wine() -> void:
	_wine_spawned = true
	for s in shops():
		_spawn_one(s)

func _spawn_one(s: Array) -> void:
	G.pickups.spawn(ITEM, s[2], {"tag": s[0], "auto": false, "indoors": s[3],
		"caption": Loc.t("vino_tag"), "label": Loc.t("inv_n_vino")})

## (a pack taken by something else -- the pickups' own clear-outs -- is put back)
func _respawn_wine() -> void:
	if G.pickups == null:
		return
	var have := {}
	for it in G.pickups.items:
		have[String(it.get("tag", ""))] = true
	for s in shops():
		if not have.has(s[0]):
			_spawn_one(s)

## the pack's marker only while its shop is open (Pretil's picture of the Mercamona shut at 7:30: «el marcador de
## "Don Sifón" flota delante de la persiana echada»); the sale already waited for the hours (_near_shop)
func _wine_shown() -> void:
	if G.pickups == null:
		return
	var open := {}
	for s in shops():
		var shop = s[4]
		open[String(s[0])] = not shop.has_method("open_at") or shop.open_at(int(G.weekday), float(G.clock))
	for it in G.pickups.items:
		var tag := String(it.get("tag", ""))
		if open.has(tag) and is_instance_valid(it["node"]):
			(it["node"] as Node3D).visible = bool(open[tag])

## the shop's pack within reach of you, open (empty: none)
func _near_shop() -> Array:
	if G.player == null or G.in_car != null:
		return []
	for s in shops():
		if bool(s[3]) != bool(G.indoors) or (s[3] and G.inside_of != s[1]):
			continue
		if G.player.p.distance_to(s[2]) >= BUY_REACH:
			continue
		var shop = s[4]
		if shop.has_method("open_at") and not shop.open_at(int(G.weekday), float(G.clock)):
			continue
		return s
	return []

func can_buy() -> bool:
	return not _near_shop().is_empty()

func buy_spot() -> Vector3:
	var s := _near_shop()
	if s.is_empty():
		return Vector3.ZERO
	var v: Vector2 = s[2]
	return Vector3(v.x, MapData.foot(v) + 1.85, v.y)

func buy_prompt() -> String:
	return Loc.t("p_buy_vino") % PRICE

func buy() -> bool:
	if not can_buy():
		return false
	if G.money < PRICE:
		G.hud.toast(Loc.t("t_vino_no_money") % PRICE, 3.0)
		Sfx.beep(196.0, 0.18, 1, -14.0)
		return false
	G.money -= PRICE
	G._refresh_counts()
	G.inventario.add_item(ITEM, 1)
	G.hud.toast(Loc.t("t_vino_buy"), 2.8)
	Sfx.jingle([523, 659, 784], 0.08)
	return true

func packs() -> int:
	return int(G.stats.get("inv", {}).get(ITEM, 0))

# ---------------- talking to him ----------------
## asleep: only a mumble over him, nothing else (before anything else of a talk: game.gd talk_to)
func asleep_talk(who) -> bool:
	if who != n or not asleep:
		return false
	n.bark(Loc.t("vasile_dormido").pick_random(), 3.0)
	return true

## The first time, who he is and his question; with a pack on you, whether you give it him; else false (his tales: _chat).
func talk(who) -> bool:
	if who != n:
		return false
	if not G.stats.has("vasile_hola"):
		G.stats["vasile_hola"] = int(G.day_n)
		var said: Array = Loc.t("vasile_hola")
		G.say(n.shown_name(), said.slice(0, said.size() - 1), n.voice, func():
			var before: String = G.phase
			G.ask(n, n.shown_name(), String(said[said.size() - 1]), [[Loc.t("vasile_op_comunismo"), _first.bind("vasile_comunismo", before)],
				[Loc.t("vasile_op_vino"), _first.bind("vasile_vino", before)]]))
		return true
	if packs() > 0:
		var before2: String = G.phase
		G.ask(n, n.shown_name(), Loc.t("vasile_dar_q").pick_random(), [[Loc.t("vasile_op_dar"), _give.bind(before2)],
			[Loc.t("vasile_op_no_dar"), _keep.bind(before2)]])
		return true
	# now and then, every third talk, something very deep (the user, 29 Nov 2026: "frases super profundas sobre la vida
	# y el existencialismo y porqué no hay que dejar que una sociedad caiga en el comunismo", with a burp or a joke at the end)
	var k: int = int(G.stats.get("vasile_charlas", 0)) + 1
	G.stats["vasile_charlas"] = k
	if k % DEEP_EVERY == 0:
		var deep: Array = Loc.t("vasile_profundo")
		G.say(n.shown_name(), deep[(k / DEEP_EVERY - 1) % deep.size()], n.voice)
		return true
	return false

func _first(key: String, before: String) -> void:
	G.phase = before if before != "talking" else "play"
	G.say(n.shown_name(), Loc.t(key), n.voice)

func _give(before: String) -> void:
	G.phase = before if before != "talking" else "play"
	G.inventario.remove_item(ITEM, 1)
	if int(G.stats.get("vasile_vino_dia", -1)) == int(G.day_n):
		G.say(n.shown_name(), Loc.t("vasile_ya_hoy").pick_random(), n.voice)      # (he keeps it: no trust for it)
		return
	G.stats["vasile_vino_dia"] = int(G.day_n)
	G.stats["vasile_vinos"] = int(G.stats.get("vasile_vinos", 0)) + 1
	G.folk.add("vasile", TRUST)
	Sfx.jingle([392, 523, 659], 0.09)
	G.say(n.shown_name(), Loc.t("vasile_gracias").pick_random(), n.voice, func():
		_drunk = DRUNK_FOR
		_hic = 1.5
		n.wspeed = DRUNK_PACE)

func _keep(before: String) -> void:
	G.phase = before if before != "talking" else "play"
	G.say(n.shown_name(), Loc.t("vasile_no_dar").pick_random(), n.voice)

# ---------------- his look ----------------
## what is his alone: a red drinker's nose, and a brick of Don Sifón showing out of his coat's pocket
func dress(c) -> void:
	c._acc("ball", 0xd2655a, Vector3(0.0, 1.345, 0.49), Vector3(0.07, 0.054, 0.042))
	var ang := 0.46
	var ym := 0.52
	var r: float = c._r(ym) + 0.03
	var brick := Node3D.new()
	brick.name = "vasile_brick"
	brick.position = Vector3(sin(ang) * r, ym, cos(ang) * r)
	brick.rotation = Vector3(-c._slope(), ang, 0.0)
	brick.add_child(Parts.part("box", 0x7a1f3d, Vector3.ZERO, Vector3(0.075, 0.13, 0.05)))
	brick.add_child(Parts.part("box", 0xf1ece0, Vector3(0.0, 0.035, 0.0), Vector3(0.078, 0.03, 0.053)))
	brick.add_child(Parts.part("box", 0xe8e2d4, Vector3(0.02, 0.075, 0.0), Vector3(0.012, 0.02, 0.012)))
	c.inner.add_child(brick)
