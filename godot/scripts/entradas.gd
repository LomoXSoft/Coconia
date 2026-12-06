extends Node3D
## The way into a small shop (the user, 16 November 2026, with a picture of a game's markers: "En las tiendas como esta
## o la de VIP que sean pequeñas deberíamos poner un arrow marker low-poly animado ... y pasar sobre él te mandará a la
## tienda, que será un espacio aparte y ahí podremos trabajar sin límites de fachada o tamaño"; and, on its colour:
## "Mejor hacerlo verde para que vaya a juego con la flecha de personaje que ya tenemos").
##   - Before the door of each small shop, on the pavement: a green arrow pointing down, bobbing and turning, over a
##     ring of green light on the ground. Step on it and you are in the shop: a set of its own, off the map.
##   - Inside, another at the door: standing on it, the action button ("Salir") takes you back out -- not just by
##     stepping on it, so that nobody goes out by mistake (the user, the same day).
##   - The way in only while the shop is open, and only on foot; the way out always (it may shut while you are in).
##   - None of them in a scene, a conversation or a menu: they would only be in the picture (the user, the same day).
##     Green is what you are after (the arrow over whoever has a mission for you is the same shape: marcas.gd).
## Which: every place that takes you somewhere else, a set of its own (the user, the same day: "por tienda «pequeña» me
## refiero a ubicación a la que te transportes. VIP te transporta a otro sitio, los recreativos también, así que
## necesitan flecha. Sitios abiertos como Kebab Luis no necesitan"): the V.I.P. (vipshop.gd), the Galaxy Recress
## (recress_sala.gd) and the Papelería Rocas (its set: world.comunal.tienda, once there is one).
## A shop is anything with door_out, out_spawn, out_h, in_door, in_spawn and `open` (a bool: open now; a number, as
## the V.I.P.'s, is how far its door has swung, and that shop has no hours).

const STEP := 0.8                       # how close to the arrow's middle you must step
const AWAY := 1.6                       # ...and how far off you must have gone before it takes you again
const FAR := 40.0                       # it is not drawn from further off than this
const OUT := 1.1                        # how far before the door the arrow stands
const GREEN := Color(0.22, 0.84, 0.3)
const ARROW_ALPHA := 0.8                # how solid the arrow is (a little see-through: the user, 16 Nov 2026)
const SHUT_NEAR := STEP * 2.5           # this near the spot before a shut door, the prompt line says so (shut_text)

var G
var _marks := {}                        # [place, "out"|"in"] key -> Node3D (the arrow and its ring)
var _armed := {}                        # the same key -> true once you have stepped off it
var _spin := 0.0
var _was_in := false                    # were you indoors last time
var _enter = null                       # the place whose way in you are standing on (game.gd: "Entrar" on the button)
var _exit = null                        # the place whose way out you are standing on (game.gd: "Salir" on the button)
var _shut = null                        # the shut place whose door you are standing at (game.gd: "Cerrao..." on the prompt line)
var _shut_for_good := false             # ...shut for the story, not for its hours: no "vuelve más tarde"
var _mat: StandardMaterial3D
var _ink: StandardMaterial3D
var _ring_mat: StandardMaterial3D

func setup(game) -> void:
	G = game
	# a little see-through, so that it hides nothing behind it (the user, 16 Nov 2026: 80 %). Drawn depth first, so
	# that only its near side shows, as a solid thing would, with its sides lit and inked like everything else
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = Color(GREEN, ARROW_ALPHA)
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.emission_enabled = true
	_mat.emission = Color(0.1, 0.5, 0.15)
	_mat.emission_energy_multiplier = 0.35
	_mat.roughness = 0.5
	_ink = StandardMaterial3D.new()                  # its dark outline: the same arrow a size bigger, seen from inside
	_ink.albedo_color = Color(0.06, 0.2, 0.08, ARROW_ALPHA)
	_ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ink.cull_mode = BaseMaterial3D.CULL_FRONT
	_ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.albedo_color = Color(GREEN, 0.45)
	_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

## the places that take you somewhere else: every one with a set of its own (an open place, Kebab Luis, has none)
func shops() -> Array:
	var out: Array = []
	if G.get("vip") != null:
		out.append(G.vip)
	if G.get("recress") != null and G.recress.get("sala") != null:
		out.append(G.recress.sala)
	var c = G.world.get("comunal") if G.world != null else null
	if c != null and c.get("tienda") != null:
		out.append(c.tienda)
	var n = G.world.get("noche") if G.world != null else null
	if n != null and n.get("tienda") != null:     # the Noche of the Calle del Teniente Infante (its set: noche_dentro.gd)
		out.append(n.tienda)
	var ch = G.world.get("chinos") if G.world != null else null
	if ch != null and ch.get("tienda") != null:   # los chinos del Arroyuelo (its set: chinos_dentro.gd)
		out.append(ch.tienda)
	var bs = G.world.get("bancosancho") if G.world != null else null
	if bs != null and bs.get("tienda") != null:   # the Copistería Sancho Panza, the girl of the posters inside (its set: copisteria_dentro.gd)
		out.append(bs.tienda)
	if bs != null and bs.get("banco") != null:    # the Banco Cantabria next door, its manager at his desk (its set: banco_dentro.gd)
		out.append(bs.banco)
	var co = G.world.get("correos") if G.world != null else null
	if co != null and co.get("tienda") != null:   # Correa, the post office of the Calle de Zaragoza (its set: correos_dentro.gd)
		out.append(co.tienda)
	var mk = G.world.get("merkocarry") if G.world != null else null
	if mk != null and mk.get("tienda") != null:   # the Merkocarry: one set, two doors, its front and its back (merkocarry_dentro.gd)
		out.append(mk.tienda)
		out.append(mk.trasera)
	var fe = G.world.get("ferial") if G.world != null else null
	if fe != null and fe.get("aseos") != null:      # the public toilets by the fairground's Auditorio (their set: aseos_dentro.gd)
		out.append(fe.aseos)
	var si = G.world.get("silo") if G.world != null else null
	if si != null and si.get("dentro") != null:    # the Silo del Tío Anaranjao, by its gate (its set: silo_dentro.gd, several rooms)
		out.append(si.dentro)
	var asd = G.world.get("asador") if G.world != null else null
	if asd != null and asd.get("dentro") != null:  # the roast chicken shop "Javi" of the Calle de los Arcos (its set: asador_dentro.gd)
		out.append(asd.dentro)
	var mx = G.world.get("maxiprecio") if G.world != null else null
	if mx != null and mx.get("dentro") != null and not (G.get("tiendas_ropa") != null and G.tiendas_ropa.shut(mx.dentro)):   # the clothes shop "MaxiPrecio" of the Calle de los Arcos (its set: maxiprecio_dentro.gd; shut to you until Josefa's Vizum: tiendas_ropa.gd)
		out.append(mx.dentro)
	var tq = G.world.get("tetoqa") if G.world != null else null
	if tq != null and tq.get("dentro") != null and not (G.get("tiendas_ropa") != null and G.tiendas_ropa.shut(tq.dentro)):   # the accessories shop "Tetoqa" of Santa Ana and the Cristo (its set: tetoqa_dentro.gd; shut to you until Josefa's Vizum: tiendas_ropa.gd)
		out.append(tq.dentro)
	var pc = G.world.get("pisacastana") if G.world != null else null
	if pc != null and pc.get("dentro") != null and not (G.get("tiendas_ropa") != null and G.tiendas_ropa.shut(pc.dentro)):   # the shoe shop "Pisacastaña" of the Arcos and the Calle Argentina (its set: pisacastana_dentro.gd; shut to you until Josefa's Vizum: tiendas_ropa.gd)
		out.append(pc.dentro)
	var op = G.world.get("optica") if G.world != null else null
	if op != null and op.get("dentro") != null and not (G.get("tiendas_ropa") != null and G.tiendas_ropa.shut(op.dentro)):   # the optician "Óptica Corsa" of the Calle del Salvador (its set: optica_dentro.gd; shut to you until Josefa's Vizum: tiendas_ropa.gd)
		out.append(op.dentro)
	var tio = G.world.get("tinf_optica") if G.world != null else null
	if tio != null and tio.get("dentro") != null and not (G.get("tiendas_ropa") != null and G.tiendas_ropa.shut(tio.dentro)):   # the optician "Óptica Calia" of the Teniente Infante, Pretil's (its set: calia_dentro.gd; Dalia behind the counter, dalia.gd; shut like the Corsa until Josefa's Vizum)
		out.append(tio.dentro)
	var cvs = G.world.get("cuevas") if G.world != null else null
	if cvs != null and cvs.get("dentro") != null:  # the «Sala Cavernas KAE» of the old road, once restored and only at night (its set: cuevas_dentro.gd)
		out.append(cvs.dentro)
		if cvs.dentro.get("azotea") != null:       # ...and the door from its mezzanine up to the roof: the same set, another way out (the user, 25 Nov 2026)
			out.append(cvs.dentro.azotea)
	var viv = G.world.get("vivero") if G.world != null else null
	if viv != null and viv.get("dentro") != null:  # the Vivero de Empresas of the Avenida de la Reina Sofía, in its hours (its set: vivero_dentro.gd, several rooms)
		out.append(viv.dentro)
	var poli = G.world.get("polideportivo") if G.world != null else null
	if poli != null and poli.get("dentro") != null:  # the Polideportivo Municipal, always open (its set: polideportivo_dentro.gd, the court and the stand)
		out.append(poli.dentro)
	var est = G.world.get("estacion") if G.world != null else null
	if est != null and est.get("dentro") != null:  # the bus station, always open (its set: estacion_dentro.gd, the waiting room and the ticket window)
		out.append(est.dentro)
	var vet = G.world.get("veterinario") if G.world != null else null
	if vet != null and vet.get("dentro") != null:  # the Clínica Veterinaria Matritellus, in its hours (its set: veterinario_dentro.gd, the shop and the waiting room)
		out.append(vet.dentro)
	var garra = G.world.get("real_garra") if G.world != null else null
	if garra != null and garra.get("dentro") != null:  # the drugstore "Garra" of the pedestrian Calle Real, in its hours (its set: real_garra_dentro.gd)
		out.append(garra.dentro)
	var estanco = G.world.get("palma_estanco") if G.world != null else null
	if estanco != null and estanco.get("dentro") != null:  # the tobacconist's of the Calle de la Palma, in its hours (its set: palma_estanco_dentro.gd)
		out.append(estanco.dentro)
	var campo = G.world.get("camponuevo") if G.world != null else null
	if campo != null and campo.get("dentro") != null:  # the football ground, always open (the one you walk in: camponuevo_dentro.gd, a set under the sky)
		out.append(campo.dentro)
		if campo.dentro.get("camino") != null:       # ...and its gate on the Camino: the same set, another way in and out (the user, 28 Nov 2026)
			out.append(campo.dentro.camino)
	if G.get("casa") != null:                    # your own house, Calle de Alemania 5 (casa_dentro.gd)
		out.append(G.casa)
	return out

## Whoever you are sent to may be inside one of these sets, off the map (Edmundo Monedero at his desk in the bank): seen
## from the town, the way to them is that set's door in the street, not the set itself 2 km out in the fields (a tester,
## 28 Nov 2026: the Thursday ham for somebody inside a shop sent you off the map). Every set counts, shut or open, the
## nearest door wins. A place in the town itself comes back as it is: the sets lie hundreds of metres from any
## street, and SET_NEAR is well inside that.
const SET_NEAR := 60.0

func way_to(p: Vector2) -> Vector2:
	var place = set_at(p)
	return place.door_out if place != null else p

## the set a place off the map is in (null: a place in the town)
func set_at(p: Vector2):
	var sets: Array = shops()
	for k in ["maxiprecio", "tetoqa", "pisacastana", "optica", "tinf_optica"]:      # (shops() leaves out the clothes shops still shut to you)
		var w = G.world.get(k) if G.world != null else null
		if w != null and w.get("dentro") != null and not (w.dentro in sets):
			sets.append(w.dentro)
	var best = null
	var bd := SET_NEAR
	for place in sets:
		if place == null or not (place.get("in_door") is Vector2) or not (place.get("door_out") is Vector2):
			continue
		var d: float = p.distance_to(place.in_door)
		if d < bd:
			bd = d
			best = place
	return best

## The objective says where the person is when they are inside a set ("Llévale el jamón a Edmundo (en el banco)"):
## proposal 2 of 28 Nov 2026, the user: "Venga y 2 y 3 también". Each set and the words for it, by where the game
## keeps it: [what it hangs from ("" the game itself, else a key of the world), its field, the words' key].
const SET_WORDS := [["", "vip", "set_vip"], ["recress", "sala", "set_recress"], ["comunal", "tienda", "set_rocas"],
	["noche", "tienda", "set_noche"], ["chinos", "tienda", "set_chinos"], ["bancosancho", "tienda", "set_copisteria"],
	["bancosancho", "banco", "set_banco"], ["correos", "tienda", "set_correa"], ["merkocarry", "tienda", "set_merkocarry"],
	["merkocarry", "trasera", "set_merkocarry"], ["ferial", "aseos", "set_aseos"], ["silo", "dentro", "set_silo"],
	["asador", "dentro", "set_asador"], ["maxiprecio", "dentro", "set_maxiprecio"], ["tetoqa", "dentro", "set_tetoqa"],
	["pisacastana", "dentro", "set_pisacastana"], ["optica", "dentro", "set_optica"], ["tinf_optica", "dentro", "set_calia"], ["cuevas", "dentro", "set_cuevas"],
	["vivero", "dentro", "set_vivero"], ["polideportivo", "dentro", "set_poli"], ["camponuevo", "dentro", "set_campo"], ["camponuevo", "camino", "set_campo"],
	["estacion", "dentro", "set_estacion"], ["veterinario", "dentro", "set_veterinario"], ["real_garra", "dentro", "set_garra"],
	["palma_estanco", "dentro", "set_estanco"],
	["", "casa", "set_casa"]]

## "en el banco" for someone inside the bank's set; "" in the town, or in a set with no words yet
func where_words(p: Vector2) -> String:
	var place = set_at(p)
	if place == null:
		return ""
	for e in SET_WORDS:
		var owner = G if e[0] == "" else (G.recress if e[0] == "recress" else (G.world.get(e[0]) if G.world != null else null))
		if owner == null:
			continue
		var it = owner.get(e[1])
		if it != null and (it == place or (it.get("azotea") != null and it.azotea == place)):
			return Loc.t(e[2])
	return ""

## canonical set id for a place inside a set ("" outside)
func set_id_of(place) -> String:
	if place == null:
		return ""
	for e in SET_WORDS:
		var owner = G if e[0] == "" else (G.recress if e[0] == "recress" else (G.world.get(e[0]) if G.world != null else null))
		if owner == null:
			continue
		var it = owner.get(e[1])
		if it != null and (it == place or (it.get("azotea") != null and it.azotea == place)):
			return String(e[2])
	return ""

## exterior door position in town for a given set_id (used to show co-op peers who are indoors on the map)
func door_of_set_id(sid: String, fallback: Vector2) -> Vector2:
	if sid == "":
		return fallback
	for e in SET_WORDS:
		if String(e[2]) != sid:
			continue
		var owner = G if e[0] == "" else (G.recress if e[0] == "recress" else (G.world.get(e[0]) if G.world != null else null))
		if owner == null:
			continue
		var it = owner.get(e[1])
		if it != null and it.get("door_out") is Vector2:
			return it.door_out
	return fallback

## a name with where they are after it: "Edmundo Monedero (en el banco)"
func name_where(n) -> String:
	if n == null:
		return "?"
	var w := where_words(n.p)
	var name: String = n.shown_name()
	return name + (" (%s)" % w if w != "" and not name.ends_with(")") else "")      # ("El Fonsi (V.I.P.)" says it already)

## two doors of one set (the Merkocarry's, its front and its back): inside, either of them is a way out
static func _same_set(a, b) -> bool:
	return a != null and b != null and a.get("set_id") != null and a.get("set_id") == b.get("set_id")

func is_shop(place) -> bool:
	return place != null and place in shops()

static func open(place) -> bool:
	var o = place.get("open")
	return not (o is bool) or bool(o)

## Shut, and with a word for it at its door (the user, 5 Dec 2026: «Cuando te acercas a la puerta de un negocio cerrado
## que salga un mensaje diciendo "Cerrao. Vuelve más tarde"»): a bool `open` that is false (the V.I.P.'s is how far its
## door has swung: it has no hours). Not the door from La Kueva up to its roof: that one is on the roof, and shut
## whenever you are not up there.
func _says_shut(place) -> bool:
	var o = place.get("open")
	if not (o is bool) or bool(o):
		return false
	var cvs = G.world.get("cuevas") if G.world != null else null
	var cvd = cvs.get("dentro") if cvs != null else null
	return not (cvd != null and cvd.get("azotea") != null and cvd.azotea == place)

## shut for the story rather than for the hour, and no coming back later will open it today: the Galaxy Recress until
## the tournament (and done up and shut after it), the Sala Cavernas while it is worn
func _shut_for_story(place) -> bool:
	if G.get("recress") != null and G.recress.get("sala") == place:
		return true
	var cvs = G.world.get("cuevas") if G.world != null else null
	if cvs != null and cvs.get("dentro") == place and not bool(cvs.get("restored")):
		return true
	return false

## at the door of a shut place, on foot (the place; null if not): game.gd puts shut_text() on the prompt line
func shut_here():
	return _shut if _shut != null and not G.indoors else null

## what the prompt line says there: "Cerrao. Vuelve más tarde", or just "Cerrao" where coming back later is no use
func shut_text() -> String:
	if shut_here() == null:
		return ""
	return Loc.t("p_cerrao_solo" if _shut_for_good else "p_cerrao")

## a set that keeps you in for now (its `hold_in`, if it has one): no arrow out, no "Salir" -- the Recress while the
## mayor waits for you at the machine (the user, 17 November 2026: "Quitaría la flecha de salida hasta que termine la misión")
static func held(place) -> bool:
	return place.get("hold_in") == true

## where the arrow stands: on the pavement a step before the door, outside; a step inside the door, in
static func spot(place, inside: bool) -> Vector2:
	var door: Vector2 = place.in_door if inside else place.door_out
	var into: Vector2 = (place.in_spawn if inside else place.out_spawn) - door
	return door + (into.normalized() if into.length() > 0.01 else Vector2.ZERO) * OUT

func _mark(key: Array) -> Node3D:
	if _marks.has(key):
		return _marks[key]
	var m := Node3D.new()
	var arrow := MeshInstance3D.new()
	arrow.name = "arrow"
	arrow.mesh = G.marcas._arrow_mesh           # (the same arrow as over whoever has a mission for you, bigger)
	arrow.material_override = _mat
	arrow.scale = Vector3.ONE * 2.2
	arrow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(arrow)
	var hull := MeshInstance3D.new()
	hull.mesh = arrow.mesh
	hull.material_override = _ink
	hull.scale = Vector3(1.07, 1.05, 1.5)            # (thicker through its depth, which is the thinnest way)
	hull.position = Vector3(0.0, -0.015, 0.0)
	hull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arrow.add_child(hull)
	var ring := MeshInstance3D.new()
	ring.name = "ring"
	var tm := TorusMesh.new()
	tm.inner_radius = 0.48
	tm.outer_radius = 0.62
	tm.rings = 24
	tm.ring_segments = 4
	ring.mesh = tm
	ring.material_override = _ring_mat
	ring.scale = Vector3(1.0, 0.08, 1.0)
	ring.position.y = 0.04
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(ring)
	add_child(m)
	_marks[key] = m
	return m

## every frame: where each arrow is and whether it shows; and if you have just stepped on one, in (or out) you go
func tick(dt: float) -> void:
	_spin += dt
	var pp: Vector2 = G.player.p
	var crossed: bool = G.indoors != _was_in        # (in or out this moment, by an arrow or not: a mission's scene may put you out)
	_was_in = G.indoors
	var on_foot: bool = G.in_car == null and (G.phase == "play" or G.phase == "free") and G.dlg == null and not G.cine_lock and not G.menu.visible
	# in a scene, a conversation, a menu, a game at a machine: no arrows (they would only be in the picture: the user)
	var scene: bool = G.cine_lock or G.dlg != null or G.menu.visible or not (G.phase == "play" or G.phase == "free") \
		or (G.get("recress") != null and bool(G.recress.get("cine")))
	_enter = null
	_exit = null
	_shut = null
	_shut_for_good = false
	var by_door: bool = on_foot and not scene and not G.indoors      # (where a shut door has its word: SHUT_NEAR, on foot)
	for place in shops():
		if by_door and _shut == null and _says_shut(place) and pp.distance_to(spot(place, false)) < SHUT_NEAR:
			_shut = place
			_shut_for_good = _shut_for_story(place)
		for inside in [false, true]:
			var key: Array = [place, inside]
			var m := _mark(key)
			var at: Vector2 = spot(place, inside)
			var here: bool = G.indoors == inside and (not inside or G.inside_of == place or _same_set(G.inside_of, place))
			var show: bool = here and ((inside and not held(place)) or (not inside and open(place) and pp.distance_to(at) < FAR))      # (shut while you are in: you can still get out)
			m.visible = show and not scene
			if not show:
				_armed[key] = true
				continue
			m.global_position = Vector3(at.x, MapData.foot(at), at.y)      # (the sets stand on the ground where they are, off the map)
			var arrow: Node3D = m.get_node("arrow")
			arrow.scale = Vector3.ONE * (1.5 if inside else 2.2)          # (smaller and lower in a room: it is in the camera's way in there)
			arrow.position.y = (0.9 if inside else 1.15) + sin(_spin * 3.0) * 0.12
			arrow.rotation.y = _spin * 2.2
			(m.get_node("ring") as Node3D).scale = Vector3.ONE * (1.0 + 0.08 * sin(_spin * 4.0)) * Vector3(1.0, 0.08, 1.0)
			if inside:                                   # the way out: stand on it and press the action button
				if on_foot and not scene and pp.distance_to(at) < STEP * 1.2:
					_exit = place
			else:                                        # the way in: stand on it and press the action button (same as going out)
				if on_foot and not scene and pp.distance_to(at) < STEP * 1.35:
					_enter = place
	if by_door and _shut == null and G.get("tiendas_ropa") != null:      # the clothes shops still shut to you (not in shops())
		for k in G.tiendas_ropa.SHOPS:
			var w = G.world.get(k) if G.world != null else null
			var d = w.get("dentro") if w != null else null
			if d != null and G.tiendas_ropa.shut(d) and pp.distance_to(spot(d, false)) < SHUT_NEAR:
				_shut = d
				_shut_for_good = true
				break

## standing on the way in to a set (its arrow outside): the place, for the button's "Entrar"; null if not
func enter_here():
	return _enter if _enter != null and not G.indoors and G._door_cool <= 0.0 else null

## the action button pressed on it: in you go
func enter() -> void:
	var place = enter_here()
	if place == null:
		return
	G._use_door(true, place)

## standing on the way out of a set (its arrow inside): the place, for the button's "Salir"; null if not
func exit_here():
	return _exit if _exit != null and G.indoors and G._door_cool <= 0.0 else null

## the action button pressed on it: out you go
func leave() -> void:
	var place = exit_here()
	if place == null:
		return
	G._use_door(false, place)

## what the self-test wants to know
func mark_of(place, inside: bool):
	return _marks.get([place, inside])

# ---------------- the camera inside ----------------
## Inside a set, the camera (the user, 16 November 2026: "cámara fija con algo de inclinación y al hablar o
## interaccionar con algo o alguien de la tienda pasara a una cámara más cercana y cinematográfica"):
##   - as you walk about: high up by the wall with the door, under the ceiling, looking down into the room at an
##     angle, half at the middle of it and half at you, so that the room is in sight and you are in it;
##   - talking to somebody (or a menu of theirs open): closer, from beside the two of you, their face at about two metres.
## The room comes from the set's own sizes: half its width (SHOP_W, HALF or W), its depth (SHOP_D or D) and its
## height (SHOP_H, TALL or H), from its door inwards.
const LOOK_MIX := 0.5                   # how much the camera looks at you rather than at the middle of the room
var talk_cam := false                   # (the self-test: whether the last frame was the close one)

func room(place) -> Dictionary:
	var k: Dictionary = place.get_script().get_script_constant_map() if place.get_script() != null else {}
	var fwd: Vector2 = (place.in_spawn - place.in_door).normalized()
	var half: float = float(k.get("SHOP_W", k.get("HALF", k.get("W", 4.0))))
	var deep: float = float(k.get("SHOP_D", k.get("D", 8.0)))
	var tall: float = float(k.get("SHOP_H", k.get("TALL", k.get("H", 3.0))))
	return {"o": place.in_door - fwd * 0.45, "fwd": fwd, "side": Vector2(-fwd.y, fwd.x), "half": half, "deep": deep, "tall": tall}      # (o: the middle of its door wall)

## The enclosed places in the town itself that you walk into: their room, if you are in one ({} if not). For now
## Kebab Luis's house, open to its terrace (the user, 16 November 2026: "Aplicar en todos los recintos pequeños o
## cerrados. Mejor que la primera persona, así se ve todo el escenario"); its door wall is the front, on the terrace.
func town_room(pp: Vector2) -> Dictionary:
	var K = G.get("kebab")
	if K != null and K.inside(pp):
		var fwd: Vector2 = -K.out
		return {"o": K.spot((K.X0 + K.X1) / 2.0, K.FRONT), "fwd": fwd, "side": Vector2(-fwd.y, fwd.x), "half": (K.X1 - K.X0) / 2.0,
			"deep": K.FRONT - K.BACK, "tall": K.TALL}
	return {}

## the camera, when you are on foot inside a set or an enclosed place of the town; false when it is not for here (the
## street, a car, the ring, a game at a machine)
func camera(dt: float, pp: Vector2) -> bool:
	if G.in_car != null or G.phase == "boxing" or G.phase == "tokken":
		return false
	var r: Dictionary = {}
	if G.indoors:
		var place = G.inside_of if G.inside_of != null else G.get("vip")
		if place != null:
			r = place.room_at(pp) if place.has_method("room_at") else room(place)      # (a set of several rooms says which one you are in: silo_dentro.gd)
	else:
		r = town_room(pp)
	if r.is_empty():
		return false
	var fwd: Vector2 = r["fwd"]
	var side: Vector2 = r["side"]
	var o: Vector2 = r["o"]
	var floor_y: float = MapData.foot(pp)
	G.cam_yaw = atan2(fwd.x, fwd.y)              # (forward on the stick is into the room, whatever the mouse does)
	var want: Vector3
	var look: Vector3
	var who = _talking_to(pp)
	talk_cam = who != null
	if who != null:
		# the two of you, from beside: at the side of the line between you that looks back towards the door (there
		# is room there), a little behind you, their face about two metres off
		var them: Vector2 = who.p
		var d: Vector2 = (them - pp).normalized() if them.distance_to(pp) > 0.05 else fwd
		var n := Vector2(-d.y, d.x)
		if n.dot(-fwd) < 0.0:
			n = -n
		# over your shoulder, a little above your head: their face before the lens, a couple of metres off, over
		# whatever counter stands between you
		var eye: Vector2 = _inside(r, pp - d * 1.0 + n * 1.25)          # (far enough to one side that your head is beside their face, not over it)
		var tall_them: float = float(who.look_data.get("scale", 1.0)) if who.get("look_data") != null else 1.0
		want = Vector3(eye.x, floor_y + 1.8, eye.y)
		look = Vector3(them.x, floor_y + 1.3 * tall_them, them.y)
	else:
		# in a corner of the door's wall, looking across the room on the slant (not straight down the line from the
		# door, where you come in and where the way out stands), and sliding a little after you
		var across: float = clampf((pp - o).dot(side), -r["half"] + 0.6, r["half"] - 0.6)
		var eye: Vector2 = o + fwd * 0.35 + side * clampf(-r["half"] * 0.62 + across * 0.25, -r["half"] + 0.4, r["half"] - 0.4)
		var middle: Vector2 = o + fwd * (r["deep"] * 0.5)
		var at: Vector2 = middle.lerp(pp, LOOK_MIX)
		want = Vector3(eye.x, floor_y + minf(r["tall"] - 0.25, 3.6), eye.y)
		look = Vector3(at.x, floor_y + 0.9, at.y)
	var ease: float = 1.0 - exp(-(5.0 if talk_cam else 4.0) * dt)
	G.cam_pos = G.cam_pos.lerp(want, ease) if G.cam_pos.distance_to(want) < 12.0 else want      # (straight there on coming in)
	G.cam_look = G.cam_look.lerp(look, ease) if G.cam_look.distance_to(look) < 12.0 else look
	G.cam.position = G.cam_pos
	if G.cam.position.distance_to(G.cam_look) > 0.1:
		G.cam.look_at(G.cam_look)
	return true

## whoever you are talking to in here (a dialogue, or a choice of theirs open), if anybody
func _talking_to(pp: Vector2):
	var busy: bool = G.dlg != null or G._ask != null or (G.menu.visible and G.menu.page == "choice")
	if not busy:
		return null
	var from = G.dlg.get("from") if G.dlg != null else (G._ask.get("from") if G._ask != null else null)
	if from != null and is_instance_valid(from) and from.get("p") != null and (from.p as Vector2).distance_to(pp) < 6.0:
		return from
	var best = null
	for n in G.npcs:                               # (said without saying who: the nearest person in here)
		if is_instance_valid(n) and n.visible and not n.away and (n.p as Vector2).distance_to(pp) < 4.0:
			if best == null or (n.p as Vector2).distance_to(pp) < (best.p as Vector2).distance_to(pp):
				best = n
	return best

## a spot kept inside the room's walls
func _inside(r: Dictionary, p: Vector2) -> Vector2:
	var o: Vector2 = r["o"]
	var x: float = clampf((p - o).dot(r["side"]), -r["half"] + 0.4, r["half"] - 0.4)
	var z: float = clampf((p - o).dot(r["fwd"]), 0.4, r["deep"] - 0.4)
	return o + r["side"] * x + r["fwd"] * z
