extends RefCounted
## The rounds of the neighbours with a name of their own: when a unique NPC has no mission for you and is not working,
## they appear at leisure spots around town matching their personality (food places, bars, pubs, arcade/Recress, medical
## centre, churches, square, parks).
##
##   Missions first: whoever has one for you, or is wanted by the step under way, or goes with you, or is on duty, is
##   put back at their usual spot (and stays there). Nobody is moved where you can see them go or come.

const ROUNDS := {
	"paca": "old",
	"josefa": "old_social",
	"maruja": "adult",
	"alberto": "young_arcade",
	"chiki": "young_night",
	"kevin": "kid",
	"eusebio": "adult_bar",
	"ramirez": "officer_off",
	"anselmo": "priest",
	"genaro": "old_miller",
	"venancio": "undertaker",
	"alcalde": "mayor",
}
## In the Modo Golismeo, also those whose only post is a mission's (the user, 29 Nov 2026: unique NPCs without a
## fixed job walk about there): Koke at the fairground, El de las faenas, El Ecoletas
const GOLISMEO := {"koke": "adult", "faenas": "adult", "ecoletas": "adult"}
## Walking, not standing (the user, 29 Nov 2026: "Todos los NPCs únicos ... que no estén en una posición concreta
## (Misión, evento, ...) están dando vueltas por ahí no?"; paseos.gd): at these places they walk the streets round
## them; at a bar, a pub, the kebabs, the arcade or the cemetery they stay put, being there for it. By day (paseos.gd
## WALK_FROM..WALK_TO) their "home" hours are a walk about their own street instead ("barrio"); the Teniente's is a
## round of the streets about the town hall. The kid keeps to the park, or home.
const STROLL := {"square": 70.0, "church": 70.0, "park": 60.0, "salud": 60.0}
const BARRIO_R := 110.0
const PATROL := {"ramirez": 220.0}
## who walks about their street in their "home" hours: those with no work to be at (the others' "home" is their post:
## the mayor's office, the church, the mill, the tanatorio...)
## the night (the user, 30 Nov 2026: "Que salgan también de noche y madrugada, que nadie «se vaya a dormir» salvo los
## niños"): from NIGHT_FROM to NIGHT_TO everybody's "home" hours are a walk about their street, the workers' too
const NIGHT_FROM := 22.0
const NIGHT_TO := 8.0
const BARRIO := ["paca", "josefa", "maruja", "alberto", "chiki", "ramirez", "koke", "faenas", "ecoletas"]
const WALK_NEAR := 120.0                  # nearer you than this, someone off somewhere walks there instead of being put there unseen
const AFTER_PROTEST := ["alberto", "chiki"]      # (at the bridge until their demonstration is over)
const EVERY := 3.0              # seconds between looks
const STAY := [150.0, 300.0]    # seconds at one place before trying another
## what each personality does at each hour: [from, to, where]
const PLAN := {
	"old": [[8.0, 13.0, "church"], [13.0, 17.0, "home"], [17.0, 21.0, "out_old"], [21.0, 32.0, "home"]],
	"old_social": [[8.0, 12.0, "salud_or_church"], [12.0, 15.0, "comida"], [15.0, 17.5, "home"], [17.5, 21.0, "square_or_bar"], [21.0, 32.0, "home"]],
	"adult": [[10.0, 13.0, "square"], [13.0, 16.0, "bar"], [16.0, 19.0, "home"], [19.0, 23.5, "pub_or_bar"], [23.5, 34.0, "home"]],
	"adult_bar": [[9.0, 14.0, "home"], [14.0, 16.5, "comida"], [16.5, 19.5, "home"], [19.5, 24.5, "pub_or_bar"], [24.5, 33.0, "home"]],
	"young_arcade": [[10.0, 13.5, "square"], [13.5, 16.0, "comida"], [16.0, 21.0, "recreativos_or_bar"], [21.0, 25.5, "pub_or_rec"], [25.5, 34.0, "home"]],
	"young_night": [[11.0, 14.0, "square"], [14.0, 16.5, "comida"], [16.5, 20.0, "recreativos_or_bar"], [20.0, 26.0, "pub"], [26.0, 35.0, "home"]],
	"officer_off": [[8.0, 14.0, "home"], [14.0, 16.5, "comida"], [16.5, 19.0, "salud"], [19.0, 23.0, "bar"], [23.0, 32.0, "home"]],
	"priest": [[7.0, 13.0, "home"], [13.0, 15.5, "comida"], [15.5, 18.0, "salud"], [18.0, 20.5, "square"], [20.5, 31.0, "home"]],
	"old_miller": [[7.0, 14.0, "home"], [14.0, 16.5, "bar"], [16.5, 19.0, "salud_or_church"], [19.0, 21.5, "square"], [21.5, 31.0, "home"]],
	"undertaker": [[8.0, 17.0, "home"], [17.0, 19.5, "salud"], [19.5, 22.0, "church"], [22.0, 25.0, "pub"], [25.0, 32.0, "home"]],
	"mayor": [[8.5, 14.0, "home"], [14.0, 16.5, "comida"], [16.5, 19.0, "home"], [19.0, 22.5, "bar"], [22.5, 32.5, "home"]],
	"kid": [[0.0, 24.0, "park"]],
}

## how likely, in each two hours of the day from 9 to 20, that somebody with nothing to do for you is at the cemetery
## instead (the user, 25 Nov 2026: "También hay probabilidades de que aparezca un NPC único aquí si no está
## trabajando/de misión. Igual que si fuese un bar o un restaurante"): the old ones, the priest and the undertaker more
const CEMENTERIO := {"old": 0.2, "old_social": 0.2, "undertaker": 0.35, "priest": 0.2, "old_miller": 0.15, "mayor": 0.08}
const CEMENTERIO_ANY := 0.06
const CEMENTERIO_HOURS := [9.0, 20.0]

var G
var zones := {}                 # "church", "square", "comida", "bar", "pub", "recreativos", "salud", "park" -> [points on the pavement]
var base := {}                  # id -> [where they usually are, still there?]
var _at := {}                   # id -> {kind of place, point, until}
var _t := 0.0

func setup(game) -> void:
	G = game
	base.clear()
	for id in ROUNDS:
		var n = G.named.get(id)
		if n != null:
			base[id] = [n.home, n.still]
	var w = G.world
	var kerb := func(p) -> Array: return [G._pavement(p)] if p is Vector2 and p != Vector2.ZERO else []
	var of := func(place) -> Vector2: return Vector2(place.global_position.x, place.global_position.z) if place != null else Vector2.ZERO
	zones["church"] = []
	for p in [MapData.poi("Divino Salvador"), of.call(w.caridad if w != null else null), of.call(w.santaana if w != null else null), of.call(w.sebastian if w != null else null)]:
		zones["church"] += kerb.call(p)
	zones["square"] = kerb.call(MapData.poi("Plaza del Ayuntamiento"))
	zones["comida"] = []
	for p in [G.places["henry"]["p"] if G.places.has("henry") else null, G.places["kebab"]["p"] if G.places.has("kebab") else null,
			of.call(w.teledurum if w != null else null), of.call(w.kebabdeluxe if w != null else null)]:
		zones["comida"] += kerb.call(p)
	zones["bar"] = []
	for p in [of.call(w.toti if w != null else null)]:
		zones["bar"] += kerb.call(p)
	if G.props != null and G.props.get("terrazas") != null:
		for tz in G.props.terrazas:
			if tz is Dictionary and tz.has("p"):
				zones["bar"] += kerb.call(tz["p"])
			elif tz is Vector2:
				zones["bar"] += kerb.call(tz)
	zones["bar"] += zones["comida"]
	zones["bar"] += zones["square"]               # (the square's bar, with its awnings)
	zones["pub"] = []
	for p in [of.call(w.toti if w != null else null), MapData.poi("Recinto Ferial")]:
		zones["pub"] += kerb.call(p)
	zones["pub"] += zones["bar"]
	zones["recreativos"] = []
	if G.recress != null and G.recress.sala != null:
		zones["recreativos"] += kerb.call(G.recress.sala.out_spawn)
	zones["salud"] = []
	if w != null and w.get("salud") != null and w.salud != null:
		if w.salud.get("door") != null:
			zones["salud"] += kerb.call(w.salud.door)
		elif w.salud.get("casualty") != null:
			zones["salud"] += kerb.call(w.salud.casualty)
		else:
			zones["salud"] += kerb.call(of.call(w.salud))
	if zones["salud"].is_empty():
		zones["salud"] = zones["square"].duplicate()
	zones["cementerio"] = G.luto.spots() if G.get("luto") != null else []      # (in the aisles by the graves: luto.gd)
	zones["park"] = []
	if w != null and w.plaza != null:
		zones["park"].append(G._pavement(w.plaza.spot(w.plaza.PLAY.x, w.plaza.PLAY.y) + Vector2(w.plaza.PLAY_R + 2.0, 0.0)))
	for p in [of.call(w.caridad if w != null else null), MapData.poi("Recinto Ferial"), of.call(w.sebastian if w != null else null)]:
		zones["park"] += kerb.call(p)

## does a mission or job want them where they usually are?
func wanted(n) -> bool:
	var id: String = n.id
	if G.dlg != null and G.dlg.get("from") == n:
		return true
	if bool(G.chavisca):                          # (the Modo Golismeo: no missions, nobody held at a mission's spot)
		return n.away or n.state == "fly" or n.state == "down" or n.state == "busy"
	if G.marcas != null and n in G.marcas._list:                 # (a mission for you: the green arrow)
		return true
	if G.phase == "play" and G.si >= 0 and G.si < G.steps.size():
		var s: Dictionary = G.steps[G.si]
		if String(s.get("npc", "")) == id or String(s.get("passenger", "")) == id or String(s.get("who", "")) == id:
			return true
		if String(s.get("type", "")) == "goto" and G.si + 1 < G.steps.size():      # (on your way to them: home before you get there)
			var nx: Dictionary = G.steps[G.si + 1]
			if String(nx.get("type", "")) != "call" and (String(nx.get("npc", "")) == id or String(nx.get("who", "")) == id):
				return true
	if G.side != null and String(G.side.get("who", "")) == id:
		return true
	if id in AFTER_PROTEST and not G._protest_over:
		return true
	if id == "chiki" and G.pintadas != null and not G.pintadas.unlocked():      # (on the bridge until she has shown you the walls: she went off when the works began and popped back on the bridge; the user, 5 Dec 2026)
		return true
	if id == "josefa" and not G.negocio("informatica"):
		return true
	if id == "alcalde":
		if G.recress != null and (G.recress.cine or G.recress.active() or G.recress.stage() == "dinero"):
			return true
		if G.ajedrez != null and (G.ajedrez.active or G.ajedrez._scene):
			return true
	if id == "alberto" and G.recress != null and (G.recress.cine or G.recress.active()):
		return true
	return n.away or n.state == "fly" or n.state == "down" or n.state == "busy"

## is this one at the cemetery in these two hours? (the same answer all through them, so they stay there a while)
func cementerio(id: String) -> bool:
	var kind: String = ROUNDS.get(id, "")
	if kind == "kid" or kind == "" or (zones.get("cementerio", []) as Array).is_empty():
		return false
	if float(G.clock) < CEMENTERIO_HOURS[0] or float(G.clock) >= CEMENTERIO_HOURS[1]:
		return false
	var slot: int = int(G.day_n) * 12 + int(float(G.clock) / 2.0)
	return float(posmod(hash([id, slot, "cementerio"]), 1000)) / 1000.0 < float(CEMENTERIO.get(kind, CEMENTERIO_ANY))

func _recress_open() -> bool:
	return G.recress != null and G.recress.done() and G.recress.open_hours(G.clock) and not (zones.get("recreativos", []) as Array).is_empty()

## where a kind of neighbour goes at this hour
func where(kind: String) -> String:
	if kind == "kid":
		return "park" if G.ninos != null and G.ninos.street_time() and G.clock >= 9.0 and G.clock < 21.5 else "home"
	var h: float = G.clock
	for row in PLAN[kind]:
		for hh in [h, h + 24.0]:
			if hh >= float(row[0]) and hh < float(row[1]):
				var what: String = row[2]
				match what:
					"out_old":
						var r := randf()
						return "square" if r < 0.4 else ("church" if r < 0.75 else "salud")
					"salud_or_church":
						return "salud" if randf() < 0.45 else "church"
					"square_or_bar":
						return "square" if randf() < 0.5 else "bar"
					"pub_or_bar":
						return "pub" if randf() < 0.5 else "bar"
					"recreativos_or_bar":
						return "recreativos" if (_recress_open() and randf() < 0.6) else "bar"
					"pub_or_rec":
						return "recreativos" if (_recress_open() and randf() < 0.5) else "pub"
				return what
	return "home"

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = EVERY
	if not (G.phase == "play" or G.phase == "free"):
		return
	var who: Dictionary = ROUNDS.merged(GOLISMEO) if bool(G.chavisca) else ROUNDS
	for id in who:
		var n = G.named.get(id)
		if n == null or not is_instance_valid(n):
			continue
		if not base.has(id):
			base[id] = [n.home, n.still]             # (made after the rounds were: their spot as they stand now)
		var home: Vector2 = base[id][0]
		if (G.dlg != null and G.dlg.get("from") == n) or (G._ask != null and G._ask.get("from") == n):
			continue                             # (talking to you: not moved, not even home, wherever the camera is looking)
		if wanted(n):
			if _at.has(id) and n.state != "fly" and n.state != "down":
				if _move(n, home, bool(base[id][1])):
					_at.erase(id)
					G.paseos.settle(n)
				elif G.paseos.strolling(n):
					G.paseos.walk_to(n, home)        # (seen out on their walk: home along the streets, not from thin air)
			continue
		var pend: Dictionary = _at.get(id, {})
		if bool(pend.get("walk", false)):            # on their way there on foot (_move, near you): there once near it
			var pk: String = String(pend["kind"])
			if n.p.distance_to(pend["p"]) <= 25.0 or not n.walker:
				if _move(n, pend["p"], pk == "home" and bool(base[id][1])):
					G.paseos.settle(n)
					if pk == "home":
						_at.erase(id)
					else:
						pend.erase("walk")
						if STROLL.has(pk) and G.paseos.on:
							G.paseos.stroll(n, pend["p"], float(STROLL[pk]))
			continue
		var want := where(who[id])
		if want != "home" and cementerio(id):
			want = "cementerio"
		var night: bool = float(G.clock) >= NIGHT_FROM or float(G.clock) < NIGHT_TO
		if want == "home" and who[id] != "kid" and (id in BARRIO or night) and G.paseos.on and G.paseos.hours():
			want = "barrio"                      # (by day: about their own street, not stood at the door)
		var now: Dictionary = _at.get(id, {"kind": "home", "p": home, "until": 0.0})
		if want == String(now["kind"]) and (want == "home" or G.time < float(now["until"])) and not _party_over(now):
			continue
		var to: Vector2 = home
		if want == "barrio":
			if String(now["kind"]) != "home" and not _move(n, home, false):
				continue
			if G.paseos.stroll(n, home, float(PATROL.get(id, BARRIO_R))):
				_at[id] = {"kind": "barrio", "p": home, "until": INF}
			else:
				_at.erase(id)
			continue
		if want != "home":
			var options: Array = _spots(want).filter(func(q): return q != now["p"])
			if options.is_empty():
				options = _spots(want)
			if options.is_empty():
				continue
			to = options.pick_random()
			if STROLL.has(want) and G.paseos.on:      # (a few steps apart, not all of them on one spot when they set off)
				to = G._pavement(to + Vector2(randf_range(-5.0, 5.0), randf_range(-5.0, 5.0)))
		if not _move(n, to, want == "home" and bool(base[id][1])):
			if want == "home" and G.paseos.strolling(n):
				G.paseos.walk_to(n, home)            # (seen out on their walk at nightfall: home along the streets)
			elif n.walker and n.beat.is_empty() and not n.wpts.is_empty() and (n.wpts[n.wpts.size() - 1] as Vector2).distance_to(to) < 1.5:
				_at[id] = {"kind": want, "p": to, "until": INF if want == "home" else G.time + randf_range(STAY[0], STAY[1]), "walk": true}
			continue
		G.paseos.settle(n)
		if want == "home":
			_at.erase(id)
		else:
			_at[id] = {"kind": want, "p": to, "until": G.time + randf_range(STAY[0], STAY[1])}
			if STROLL.has(want) and G.paseos.on:
				G.paseos.stroll(n, to, float(STROLL[want]))

## The spots of a kind of place, now: the town's own and, among the pubs, the Sala Cavernas KAE while its night is on
## (fiesta.gd; the user, 25 Nov 2026: "y únicos, con la misma posibilidad que los demás locales según NPC"): one more
## place among them, no likelier than any other.
func _spots(kind: String) -> Array:
	var out: Array = zones.get(kind, [])
	if kind == "pub" and G.get("fiesta") != null and G.fiesta != null:
		var hall: Array = G.fiesta.unique_spots()
		if not hall.is_empty():
			out = out + [hall.pick_random()]
	return out

## at the party hall, and its night is over: off they go
func _party_over(now: Dictionary) -> bool:
	return G.get("fiesta") != null and G.fiesta != null and now.get("p") is Vector2 and G.fiesta.is_mine(now["p"]) and not G.fiesta.open()

## one of them at their usual spot at once, seen or not: a step about to have them talk to you there (the story's
## bedtime, Tía Paca at your door) when the rounds could not bring them back unseen
func bring_home(n) -> void:
	if n == null or not base.has(n.id):
		return
	_move(n, base[n.id][0], bool(base[n.id][1]), true)
	G.paseos.settle(n)
	_at.erase(n.id)

## everybody back at their usual spot at once, seen or not (for the self-test, which moves people about itself)
func home_all() -> void:
	for id in base:
		var n = G.named.get(id)
		if n != null and is_instance_valid(n):
			_move(n, base[id][0], bool(base[id][1]), true)
			G.paseos.settle(n)
	_at.clear()

## off to `to`: from far off only where nobody sees them go or arrive; near, they walk there. True once it is done.
func _move(n, to: Vector2, stand: bool, now := false) -> bool:
	var far: bool = n.p.distance_to(to) > 25.0
	if far and not now and n.p.distance_to(G.player.p) < WALK_NEAR and G.paseos.on 			and n.state != "busy" and n.state != "kebab" and n.state != "fly" and n.state != "down":
		if not (n.walker and not n.wpts.is_empty() and (n.wpts[n.wpts.size() - 1] as Vector2).distance_to(to) < 1.5):
			n.still = false                  # (near you they walk there along the streets, seen or not: from behind your back they
			G.paseos.walk_to(n, to)          # vanished and appeared; the user, 5 Dec 2026, of La Chiki)
		return false
	if far and not now and (G.sees(n.p) or G.sees(to)):
		return false
	if far:
		n.p = to
		n.global_position = MapData.at(to, MapData.foot(to) - MapData.height(to))
		n.state = "idle"
		n.reset_physics_interpolation()
	n.home = to
	n.still = stand
	n.sync()
	return true
