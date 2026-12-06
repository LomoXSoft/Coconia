extends RefCounted
## The Agenda (the user, 30 Nov 2026: "Haremos una cosa, que la Agenda se llame Misiones y solo dejamos eso y a
## Comunidad lo llamamos Agenda y que sea un objeto clave que te da la tía Paca en la primera conversación porque hay
## mucha gente, sitios y mucho lío y los árboles genealógicos se enredan demasiado en pueblo. Desde el inventario usar
## la Agenda te abrirá este menú"): a key item in the bag (inventario.gd), and an entry in the pause menu once you have
## it (stats["agenda"]: from Tía Paca at the end of the opening, in the Golismeo from the start, an old game on loading).
## Its pages: Vecinos, Ubicaciones, the figures' Colección, the Radio, Miscelánea (game.gd AGENDA). Each neighbour's
## card has their family too, among the people you have met (KIN, from guion/relaciones.json).
##
## Written first as "la Comunidad": the guide to the town in the pause menu (the user, 30 Nov 2026: "Habrá una nueva sección en el menú
## dentro del juego: "Comunidad": Hasta la primera vez que hables con un NPC único en persona aparecerán como "???" Y
## una figura con sombra ennegrecida, como "bloqueados". La primera vez que hables con ellos saldrá "[nombre] ha sido
## desbloqueado y añadido a la guía" y ya aparecerá con su nombre e foto normal. Habrá sección de Vecinos, Ubicaciones
## (edificios y lugares emblemáticos) y Miscelánea (Azafranes totales recogidos, mierdas de perro limpiada, dinero total
## ganado, kilómetros recorridos, charlas tenidas,...)"; and to the questions: the Agenda's neighbours move here; a
## "???" once seen from afar gets a hint of where they go about ("??? Con la pista"); a place opens on passing by it
## ("Al pasar"); on the big map's Vecinos view whoever you have not met is a black shape ("Sale una silueta"); the
## counters, theirs and mine ("Los tuyos"); in the Modo Golismeo everyone starts locked too, and talking opens them).
##
## Three pages of a notebook of their own (game.gd _comunidad_page): Vecinos, Ubicaciones, Miscelánea.
## Kept in G.stats["com"]: met {id: true} (talked to in person), seen {id: {street: times}} (the hint), places
## {world field: true}; and the counters in G.stats: com_talks, com_earned, com_m_foot, com_m_car, com_secs,
## com_arrests, com_escapes, com_steals, com_broken.
##
## Unlocking: talk_to (you go up to them), or a talk in a scene where they stand by you (say(): the speaker within
## TALK_NEAR, not on the phone), kept until the talk is over and opened then, the notice after the bubble has gone.
## Rodolfo, the vet's cocker, opens with his hello (perros.gd).

const GachaS = preload("res://scripts/gacha.gd")
const ToroS = preload("res://scripts/toro.gd")

const TALK_NEAR := 8.0           # in a scene: the one talking stands this near you (not a voice on the phone)
const SEE := 35.0                # a "???" this near, on the screen: their hint
const CHECK := 0.4               # seconds between looks round (the hints, the places)
const STEP_MAX := 6.0            # a step longer than this between two frames is a jump (a door, the rescue, the arrest...), not a walk
## A place is found close to its door (the user, 5 Dec 2026: «Reduciría la zona que activa que has descubierto un lugar,
## solo conduciendo recto en algunas calles "descubres" 4 o 5 sitios del tirón sin ni siquiera saber cuáles son»):
## within clampf(its size * NEAR_K, NEAR_MIN, NEAR_MAX) + NEAR_ADD metres (10 to 24) of its door, or of its middle if it
## has none; on foot or in a car going slower than SLOW; and with it on the screen. The scenery past the edge (REACH)
## from as far as before, on the screen too, at any speed.
const NEAR_K := 0.4
const NEAR_MIN := 4.0
const NEAR_MAX := 18.0
const NEAR_ADD := 6.0
const SLOW := 3.0                # m/s (about 11 km/h)
const NOTE_STALE := 3000         # ms: a "place found" still waiting its turn after this long is dropped (not shown late)

## the places of the guide: [the world's field (world.gd), Spanish, English]. Only the hand-built places with a name
## of their own: not the plain houses, the traffic lights or the signs.
const PLACES := [
	["plaza", "Plaza del Ayuntamiento", "Town Hall Square"],
	["church", "Iglesia parroquial", "Parish church"],
	["petril", "El Petril", "El Petril"],
	["coop", "La Cooperativa", "The co-op"],
	["salud", "Centro de Salud", "Health centre"],
	["toros", "Plaza de toros vieja", "The old bullring"],
	["molino", "Molino del Tío Gerardo", "Tío Gerardo's windmill"],
	["calasanz", "Escuela infantil «S. José de Calasanz»", "«S. José de Calasanz» nursery school"],
	["farmacia", "La farmacia de la Calle Real", "The chemist's on the Calle Real"],
	["real_garra", "Droguería Garra", "The Garra hardware shop"],
	["palma_estanco", "El estanco de la Palma", "The tobacconist's on the Palma"],
	["caridad", "Ermita de la Caridad", "Hermitage of the Caridad"],
	["santaana", "Convento de Santa Ana", "Convent of Santa Ana"],
	["colegio", "El viejo colegio", "The old school"],
	["colegiopub", "Colegio Público", "The state school"],
	["ies", "IES Valdeacero", "IES Valdeacero"],
	["cuartel", "Cuartel de los Tricornios", "The Tricornios' barracks"],
	["rotonda", "Rotonda de los Tricornios", "The Tricornios' roundabout"],
	["comunal", "Universidad Comunal y Papelería Rocas", "Universidad Comunal and Papelería Rocas"],
	["toledano", "Plazuela del Toledano", "Plazuela del Toledano"],
	["cultura", "Casa Grande, biblioteca y escuela de música", "Casa Grande, library and music school"],
	["correos", "Correa", "Correa"],
	["bancosancho", "Banco Cantabria y Copistería Sancho Panza", "Banco Cantabria and Copistería Sancho Panza"],
	["real_banco", "Ahorros Rurales y el kiosco de los cupones", "Ahorros Rurales and the coupon kiosk"],
	["real_joya", "La Antigua Joya", "La Antigua Joya"],
	["real_bar", "La Bondiguilla", "La Bondiguilla"],
	["real_chuches", "La Barruda, Mercería Juanete y Fotos Aguilar", "La Barruda, Mercería Juanete and Fotos Aguilar"],
	["real_salvador", "Chuches de la esquina", "The corner sweet shop"],      # (the barber's and sweet shop on the Salvador's corner: the user's name, 1 Dec 2026)
	["real_dany", "Pastelería Dany", "Dany’s pastry shop"],      # (real_18, Pretil's real_dany.gd: approved by the user, 2 Dec 2026)
	["real_paso", "El Hato", "El Hato"],                       # (the draper's under the brick house; approved 30 Nov 2026)
	["real_mirador", "Seguros Santamaría", "Seguros Santamaría"],      # (the insurance office of the glazed bays: the user's name, 30 Nov 2026)
	["real_esquina", "BBUVA y Frutos Secos", "BBUVA and Frutos Secos"],      # (the bank on the Salvador's corner and the little shop beside it: the user's names, 30 Nov 2026)
	["real_parroquia", "Acogida y Economato Parroquial, capilla de la Adoración Perpetua", "The parish shelter and food bank, Perpetual Adoration chapel"],      # (the white corner of the Salvador: approved 30 Nov 2026)
	["mercamona", "Mercamona", "Mercamona"],
	["masahorro", "MasAhorro", "MasAhorro"],
	["maxiprecio", "MaxiPrecio", "MaxiPrecio"],
	["merkocarry", "Merkocarry", "Merkocarry"],
	["noche", "Noche", "Noche"],
	["chinos", "Los chinos del Arroyuelo", "The Arroyuelo's Chinese shop"],
	["todopizza", "Todopizza", "Todopizza"],
	["teledurum", "Tele Dürum", "Tele Dürum"],
	["kebabdeluxe", "Kebab Deluxe", "Kebab Deluxe"],
	["toti", "Pizzería Toti", "Pizzería Toti"],
	["miguelangel", "Burger Pizzería Miguel Ángel", "Burger Pizzería Miguel Ángel"],
	["asador", "Pollos Asados Javi", "Pollos Asados Javi"],
	["rize", "Cafetería Rize", "Cafetería Rize"],
	["sorpasso", "Los Sorpasso", "Los Sorpasso"],
	["tetoqa", "Tetoqa", "Tetoqa"],
	["pisacastana", "Pisacastaña", "Pisacastaña"],
	["optica", "Óptica Corsa", "Óptica Corsa"],
	["tinf_optica", "Óptica Calia", "Óptica Calia"],
	["lapiz", "Taller Lápiz y Dulces San Paquito", "Taller Lápiz and Dulces San Paquito"],
	["sopiss", "Seguros Sopiss", "Seguros Sopiss"],
	["clinica", "Clínica Dental", "The dentist's"],
	["veterinario", "Clínica Veterinaria Matritellus", "Matritellus Vet Clinic"],
	["cuevas", "Sala Cavernas KAE", "Sala Cavernas KAE"],
	["almazara", "Almazara González de la Ruz", "González de la Ruz oil mill"],
	["silo", "Silo del Tío Anaranjao", "Tío Anaranjao's silo"],
	["vivero", "Vivero de Empresas", "Business incubator"],
	["sebastian", "Ermita de San Sebastián", "Hermitage of San Sebastián"],
	["cristobal", "Ermita de San Cristóbal", "Hermitage of San Cristóbal"],
	["cristoprado", "Ermita del Cristo del Prado", "Hermitage of the Cristo del Prado"],
	["residencia", "La Residencia", "The old people's home"],
	["paseo", "Parque del Paseo del Cristo", "Paseo del Cristo park"],
	["requejo", "Cruz Verde y parque del Requejo", "Cruz Verde and the Requejo park"],
	["travesia", "Travesía del Clavel", "Travesía del Clavel"],
	["ferial", "Recinto ferial y mercadillo", "Fairground and market"],
	["polideportivo", "Polideportivo Municipal", "Sports centre"],
	["camponuevo", "Campo nuevo de fútbol", "The new football ground"],
	["estacion", "Estación de autobuses", "Bus station"],
	["rotonda_estacion", "Rotonda de la estación", "The station roundabout"],
	["rotonda_norte", "Rotonda de la entrada norte", "The north entrance roundabout"],
	["entrada", "Los carteles de la entrada", "The signs at the way in"],
	["cementerio", "Cementerio", "Cemetery"],
	["torre_agua", "Torre del depósito del agua", "The water tower"],
]
## found from further off: scenery past the map's edge, seen rather than walked to
const REACH := {"torre_agua": 450.0, "toro": 450.0}
## places outside the world node (game.gd fields), same rows
const PLACES_GAME := [
	["bridge", "Puente viejo del Arroyuelo Medio", "The old bridge over the Arroyuelo Medio"],
	["vip", "V.I.P.", "V.I.P."],
	["recress", "Galaxy Recress", "Galaxy Recress"],           # (its front on the street: recress.gd sala)
	["toro", "El toro de la A-4", "The bull on the A-4"],      # (past the south edge, seen from the town: toro.gd WHERE)
]

var G
var _talk = null                 # who you have been talking to in a scene, opened when the talk is over
var _cash := -1                  # money last seen (-1: take it as it is, a game just loaded)
var _broken := -1                # props.broken_count last seen
var _last = null                 # where you were the frame before (Vector2), for the kilometres
var _t := 0.0
var _boxes := {}                 # place field -> [centre (Vector2), radius] (measured once, one a look, as they come)
var _spots := {}                 # place field -> [where it is found from (Vector2), how near, seen only (REACH)] (trigger)
var _queue: Array = []           # (the place fields still to measure)
var _notes: Array = []           # notices waiting for the one on screen to go (hud.gd has one slot: never over another)

func setup(game) -> void:
	G = game

func data() -> Dictionary:
	if not (G.stats.get("com") is Dictionary):
		G.stats["com"] = {"met": {}, "seen": {}, "places": {}}
	var d: Dictionary = G.stats["com"]
	for k in ["met", "seen", "places"]:
		if not (d.get(k) is Dictionary):
			d[k] = {}
	return d

## a new game: nobody yet (but Tía Paca, who has just met you at the bus; none in the Golismeo); the Agenda in your bag
func fresh(paca: bool) -> void:
	G.stats["com"] = {"met": {}, "seen": {}, "places": {}}
	if paca:
		data()["met"]["paca"] = true
	G.stats["agenda"] = true
	note(Loc.t("com_agenda_got" if paca else "com_agenda_have"))
	rebase()

func has_agenda() -> bool:
	return bool(G.stats.get("agenda", false))

## a game saved before the Comunidad: everyone it already knows is met (their trust is in the Agenda's old page)
func loaded() -> void:
	if not (G.stats.get("com") is Dictionary):
		var met := {}
		for id in G.folk.ids():
			met[String(id)] = true
		G.stats["com"] = {"met": met, "seen": {}, "places": {}}
	G.stats["agenda"] = true                     # (a game saved after the opening: Tía Paca gave it you then)
	rebase()

## the money and the broken things as they are now are not earned or broken now
func rebase() -> void:
	_cash = -1
	_broken = -1
	_last = null

func met(id: String) -> bool:
	return data()["met"].has(id)

## the people in the guide, in its order (the same as the gumball machines': everyone with a name, Rodolfo too)
static func roster() -> Array:
	return GachaS.FIGURES

func count_met() -> int:
	return roster().filter(func(id): return met(id)).size()

## opened: in the guide with their name and photo, and the notice
func meet(id: String, quiet := false) -> void:
	if id == "" or met(id):
		return
	data()["met"][id] = true
	if quiet or G.hud == null or not in_guide(id):
		return
	note(Loc.t("com_unlocked_f" if female(id) else "com_unlocked") % name_of(id), true)

## a woman: by her voice (the game keeps no other mark of it); Rodolfo and anybody not in the town, no
func female(id: String) -> bool:
	var n = G.named.get(id)
	return n != null and is_instance_valid(n) and String(n.voice).ends_with("_f")

## in the guide: one of the cards (the rest with a name -- the cashier, the ticket seller... -- are not in it)
static func in_guide(id: String) -> bool:
	return GachaS.FIGURES.has(id)

## a notice, after whatever is on screen now (`stale`: one that is no news if it waits long -- a place found -- is
## dropped after NOTE_STALE rather than shown late)
func note(text: String, chime := false, stale := false) -> void:
	_notes.append([text, chime, Time.get_ticks_msec() if stale else -1])
	_show_note()

func _show_note() -> void:
	if _notes.is_empty() or G.hud == null or float(G.hud._toast_t) > 0.0:
		return
	var now := Time.get_ticks_msec()
	while not _notes.is_empty():
		var nt: Array = _notes.pop_front()
		if nt.size() > 2 and int(nt[2]) >= 0 and now - int(nt[2]) > NOTE_STALE:
			continue
		G.hud.toast(String(nt[0]), 4.0)
		if nt[1]:
			Sfx.jingle([523, 659, 784], 0.1)
		return

func name_of(id: String) -> String:
	if GachaS.FIGURES.has(id):
		return GachaS.short_name(id)
	return G.folk_name(id)

## you went up to them and spoke (talk_to)
func talked(n) -> void:
	if n == null or not is_instance_valid(n):
		return
	G.stats["com_talks"] = int(G.stats.get("com_talks", 0)) + 1      # (anybody: a neighbour without a name is a chat too)
	if String(n.id) == "":
		return
	_talk = n                                    # (opened when the talk is over: the notice after the bubble; a word with
	                                             # no bubble -- Vasile's mumble -- opens on the next frame, tick)

## a talk begins (say): somebody with a name, beside you and not on the phone, is somebody you have talked to
func said(from) -> void:
	if from == null or not is_instance_valid(from) or String(from.get("id")) == "" or met(String(from.id)):
		return
	if not (G.phase == "play" or G.phase == "talking" or G.phase == "free"):
		return                                   # (the opening's scenes: Tía Paca is in it from the start, fresh())
	if G.phone_call != null and G.phone_call.get("on", false):
		return
	if not from.visible or (from.p as Vector2).distance_to(G.player.p) > TALK_NEAR:
		return
	_talk = from

## the talk is over (dialog_advance, the last line)
func talk_over() -> void:
	if _talk != null and is_instance_valid(_talk):
		meet(String(_talk.id))
	_talk = null

## every frame of play (game.gd _tick_game, by the street's name): the kilometres, the money, the hours, and now and
## then the hints and the places
func tick(dt: float, map_p: Vector2) -> void:
	var st: Dictionary = G.stats
	st["com_secs"] = float(st.get("com_secs", 0.0)) + dt
	if _talk != null and G.dlg == null:          # (a talk that closed by some other door than the last line)
		talk_over()
	_show_note()
	var here: Vector2 = G.in_car.p if G.in_car != null else G.player.p
	if _last != null and not G.indoors:
		var step: float = (here - (_last as Vector2)).length()
		if step < STEP_MAX:
			var k := "com_m_car" if G.in_car != null else "com_m_foot"
			st[k] = float(st.get(k, 0.0)) + step
	_last = here
	if _cash >= 0 and G.money > _cash:
		st["com_earned"] = int(st.get("com_earned", 0)) + (G.money - _cash)
	_cash = G.money
	var bc: int = G.props.broken_count if G.props != null else 0
	if _broken >= 0 and bc > _broken:
		st["com_broken"] = int(st.get("com_broken", 0)) + (bc - _broken)
	_broken = bc
	_t -= dt
	if _t > 0.0:
		return
	_t = CHECK
	if G.indoors:
		return
	_look_round(here)
	_pass_by(map_p)

func add(key: String, by := 1) -> void:
	G.stats[key] = int(G.stats.get(key, 0)) + by

# ---------------- the family ----------------
## [a, b, a's line, b's line] (Spanish, English): what each one's card says of the other, shown once you have met both;
## b "" = somebody who is not in the town (or you), shown on a's card as soon as you have met them. From the
## relationship tree's family links (guion/relaciones.json): add a row when a link is added there.
const KIN := [
	["luis", "chiki", ["Hermano de %s", "%s's brother"], ["Hermana de %s", "%s's sister"]],
	["alcalde", "alcaldesa", ["Casado con %s, treinta años ya", "Married thirty years to %s"], ["Casada con %s, treinta años ya", "Married thirty years to %s"]],
	["foski", "pochi", ["Primo de %s", "%s's cousin"], ["Primo de %s", "%s's cousin"]],
	["alberto", "josefa", ["Sobrino de una prima segunda de %s", "Nephew of a second cousin of %s"], ["Una prima segunda suya es tía de %s", "A second cousin of hers is %s's aunt"]],
	["paca", "", ["Tu tía: prima segunda de tu madre, «o algo»", "Your aunt: your mother's second cousin, «or summat»"]],
	["eusebio", "", ["Tu primo, dice Tía Paca (de qué grado, ni ella lo sabe)", "Your cousin, says Tía Paca (how far removed, not even she knows)"]],
	["alcalde", "", ["Su madre aún va a verle a los torneos", "His mother still goes to watch him at the tournaments"]],
	["henry", "", ["La receta es de su madre", "The recipe is his mother's"]],
	["tomasa", "", ["Sus hijos le vigilan el dinero pa que no lo gaste en vicios", "Her children keep an eye on her money so she won't spend it on vices"]],
	["kevin", "", ["Su abuelo dice que el azafrán vale más que él", "His grandad says saffron is worth more than he is"]],
	["vip", "", ["Tiene una hija o un hijo en edad de casar, y tierras", "Has a daughter or a son of marrying age, and land"]],
	["luis", "", ["Descendiente, no se sabe cómo, de Nazario", "A descendant, nobody knows quite how, of Nazario"]],
]

## the lines of family on somebody's card
func kin(id: String) -> Array:
	var out: Array = []
	var en := Loc.base() == "en"            # (the Japanese has no lines of its own here yet: the English)
	for row in KIN:
		var a: String = row[0]
		var b: String = row[1]
		if b == "":
			if a == id:
				out.append(String(row[2][1 if en else 0]))
			continue
		if not (met(a) and met(b)):
			continue
		if a == id:
			out.append(String(row[2][1 if en else 0]) % _in_line(b))
		elif b == id:
			out.append(String(row[3][1 if en else 0]) % _in_line(a))
	return out

## a name inside a sentence: "el Pochi", "la mujer del alcalde" (the article in small letters, as one says it)
func _in_line(id: String) -> String:
	var nm := name_of(id)
	for art in ["El ", "La "]:
		if nm.begins_with(art) and Loc.base() != "en":
			return art.to_lower() + nm.substr(3)
	return nm

# ---------------- the hints ----------------
## a "???" near you and on the screen: the street they were on, counted (the one they are seen on most is the hint)
func _look_round(here: Vector2) -> void:
	var vc: Camera3D = G.get_viewport().get_camera_3d()
	if vc == null:
		return
	var rect: Rect2 = G.get_viewport().get_visible_rect()
	var seen: Dictionary = data()["seen"]
	for id in G.named:
		if met(id) or not GachaS.FIGURES.has(id):
			continue
		var n = G.named[id]
		if n == null or not is_instance_valid(n) or not n.visible or bool(n.away) or (n.p as Vector2).distance_to(here) > SEE:
			continue
		var head: Vector3 = n.global_position + Vector3(0, 1.4, 0)
		if vc.is_position_behind(head) or not rect.has_point(vc.unproject_position(head)):
			continue
		var street := street_at(n.p)
		if street == "":
			continue
		if not (seen.get(id) is Dictionary):
			seen[id] = {}
		seen[id][street] = int(seen[id].get(street, 0)) + 1

static func street_at(p: Vector2, reach := 14.0) -> String:
	if MapData.road_edge_dist(p) < reach and MapData.road_hit != null:
		return String(MapData.road_hit.road["n"])
	return ""

## the hint on a "???"'s card: the street they have been seen on most ("" if never)
func hint(id: String) -> String:
	var s = data()["seen"].get(id)
	if not (s is Dictionary) or s.is_empty():
		return ""
	var best := ""
	var most := -1
	for k in s:
		if int(s[k]) > most:
			most = int(s[k]); best = String(k)
	return best

## where somebody you know goes about: the street of their home
func haunt(id: String) -> String:
	var n = G.named.get(id)
	if n == null or not is_instance_valid(n):
		return ""
	return street_at(n.home, 30.0)

# ---------------- the places ----------------
func places() -> Array:
	var out: Array = []
	for row in PLACES:
		if G.world != null and G.world.get(row[0]) != null:
			out.append(row)
	for row in PLACES_GAME:
		if place_node(row[0]) != null or row[0] == "toro":
			out.append(row)
	return out

func place_node(field: String):
	if field == "recress":
		return G.recress.sala if G.recress != null and G.recress.get("sala") is Node3D and is_instance_valid(G.recress.sala) else null
	if field == "toro":
		return null
	var n = G.world.get(field) if G.world != null else null
	if n == null:
		n = G.get(field)
	return n if n is Node3D and is_instance_valid(n) else null

func place_name(row: Array) -> String:
	return String(row[2] if Loc.base() == "en" else row[1])

func place_open(field: String) -> bool:
	return data()["places"].has(field)

func count_places() -> int:
	return places().filter(func(r): return place_open(r[0])).size()

## [centre, radius] of a place: the box round its meshes (the hand-built ones often sit at the town's origin, their
## pieces placed where they go), as game.gd _place_shot measures them
func box(field: String):
	if _boxes.has(field):
		return _boxes[field]
	if field == "toro":
		_boxes[field] = [ToroS.WHERE, 12.0 + float(REACH["toro"])]
		return _boxes[field]
	var node = place_node(field)
	if node == null:
		return null
	var all_b: Array = []
	var town_b: Array = []                       # (the pieces by a street: a set inside, built far off the town, left out)
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var bb: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		if bb.size.x > 250.0 or bb.size.z > 250.0:
			continue
		all_b.append(bb)
		var cc := bb.get_center()
		if MapData.road_edge_dist(Vector2(cc.x, cc.z)) < 60.0:
			town_b.append(bb)
	var use: Array = town_b if not town_b.is_empty() else all_b      # (past the map's edge -- the cemetery, the water tower -- all of it)
	var c := Vector3(node.global_position)
	var r := 12.0
	if not use.is_empty():
		var b: AABB = use[0]
		for bb in use:
			b = b.merge(bb)
		c = b.get_center()
		r = clampf(maxf(b.size.x, b.size.z) / 2.0, 8.0, 70.0)
	_boxes[field] = [Vector2(c.x, c.z), r + float(REACH.get(field, 0.0))]
	return _boxes[field]

## [where a place is found from, how near you must be, seen only]: its door (or gate) on the map if it has one by it,
## else the middle of its box; scenery past the edge (REACH) its middle and its long reach
func trigger(field: String):
	if _spots.has(field):
		return _spots[field]
	var bx = box(field)
	if bx == null:
		return null
	var c: Vector2 = bx[0]
	if REACH.has(field):
		_spots[field] = [c, float(bx[1]), true]
		return _spots[field]
	var r: float = float(bx[1])
	var at := c
	var node = place_node(field)
	if node != null:
		for k in ["door", "door_out", "gate"]:
			var d = node.get(k)
			# (a Vector2 that has been set, by the place: not a gate that is a body, nor one never put anywhere)
			if d is Vector2 and d != Vector2.ZERO and (d as Vector2).distance_to(c) < r + 30.0:
				at = d
				break
	var near := clampf(r * NEAR_K, NEAR_MIN, NEAR_MAX) + NEAR_ADD
	if at == c:                                  # (no door: from the middle of a big place the street may lie further off
		near = minf(maxf(near, MapData.road_edge_dist(c) + 4.0), r + 20.0)      # than that -- it reaches the street at least)
	_spots[field] = [at, near, false]
	return _spots[field]

## a point on the screen (the camera in use: a scene's, the shop's...)
func _in_sight(at: Vector2, up: float) -> bool:
	var vc: Camera3D = G.get_viewport().get_camera_3d()
	if vc == null:
		return false
	var w := Vector3(at.x, MapData.height(at) + up, at.y)
	return not vc.is_position_behind(w) and G.get_viewport().get_visible_rect().has_point(vc.unproject_position(w))

## passing by: near its door, slowly, with it before your eyes, it is found (`speed`: how fast you go, m/s; -1 as you go)
func _pass_by(p: Vector2, speed := -1.0) -> void:
	if _queue.is_empty() and _boxes.size() < places().size():
		for row in places():
			if not _boxes.has(row[0]):
				_queue.append(row[0])
	if not _queue.is_empty():
		box(_queue.pop_front())                  # (one measured a look: no stall)
	if speed < 0.0:
		speed = (G.in_car.vel as Vector2).length() if G.in_car != null else 0.0
	var pl: Dictionary = data()["places"]
	for row in places():
		var f: String = row[0]
		if pl.has(f) or not _boxes.has(f):
			continue
		var tg = trigger(f)
		if tg == null or p.distance_to(tg[0]) >= float(tg[1]):
			continue
		var far: bool = tg[2]
		if not far and speed >= SLOW:
			continue                             # (driving by: not seen, not found)
		if not _in_sight(tg[0], 10.0 if far else 2.0):
			continue
		pl[f] = true
		note(Loc.t("com_place_found") % place_name(row), false, true)

## the street a place is on
func place_street(field: String) -> String:
	var bx = box(field)
	return street_at(bx[0], 40.0) if bx != null else ""

# ---------------- the counters (Miscelánea) ----------------
## [label key, value as shown]
func counters() -> Array:
	var st: Dictionary = G.stats
	var km := func(m: float) -> String: return ("%.1f km" % (m / 1000.0)).replace(".", "," if Loc.base() != "en" else ".")
	var secs := int(float(st.get("com_secs", 0.0)))
	var cuartos: Dictionary = st.get("cuartos", {}) if st.get("cuartos") is Dictionary else {}
	var out: Array = [
		["com_c_folk", "%d / %d" % [count_met(), roster().size()]],
		["com_c_places", "%d / %d" % [count_places(), places().size()]],
		["com_c_saffron", str(int(st.get("azafran_cogido", G.saffron)))],
		["com_c_cacas", str(int(st.get("cacas", 0)))],
		["com_c_earned", "%d €" % int(st.get("com_earned", 0))],
		["com_c_foot", km.call(float(st.get("com_m_foot", 0.0)))],
		["com_c_car", km.call(float(st.get("com_m_car", 0.0)))],
		["com_c_talks", str(int(st.get("com_talks", 0)))],
		["com_c_days", str(int(G.day_n) + 1)],
		["com_c_hours", "%d h %02d min" % [secs / 3600, (secs / 60) % 60]],
		["com_c_letters", str(G.cartas.letters().size() if G.cartas != null else 0)],
		["com_c_arrests", str(int(st.get("com_arrests", 0)))],
		["com_c_escapes", str(int(st.get("com_escapes", 0)))],
		["com_c_steals", str(int(st.get("com_steals", 0)))],
		["com_c_bumped", str(int(G.bumped))],
		["com_c_broken", str(int(st.get("com_broken", 0)))],
		["com_c_box", str(int(st.get("box_wins", 0)))],
		["com_c_jamon", str(int(st.get("jamon_wins", 0)))],
		["com_c_chess", str(int(st.get("ajedrez_wins", 0)))],
		["com_c_bets", Loc.t("com_c_bets_v") % [int(cuartos.get("n", 0)), int(cuartos.get("won", 0))]],
		["com_c_gacha", "%d / %d" % [G.gacha.owned() if G.gacha != null else 0, GachaS.FIGURES.size()]],
	]
	return out
