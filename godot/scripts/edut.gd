extends RefCounted
## Eduț Chelulb (the user, 2 Dec 2026, with a picture of how he looks: "Nuevo NPC único sin misión (tipo Foski o El
## Pochi) Que irá dando vueltas entre Urbanización el Cerro y Calle Socorro). Otro rumano llamado Eduț Chelulb").
##
##   Where: up and down the Calle del Socorro and the Urbanización El Cerro, at any hour (a walker with a "beat", as
##   Foski on his street: game.gd _walker_plan). No missions.
##   How he talks (the user: "la misma forma de hablar que Vasile quitando el uso de la tercera persona"): infinitives,
##   a Romanian curse under his breath, but "yo". The town is dead and a dump, Romania gives it a thousand turns, and
##   its great fiesta is taking the goats up the mountain in May (the user: "quiero ironizar sobre lo aburridas que
##   son las fiestas que Eduț defiende"). His talks (Loc "edut") go in order, kept in stats["edut_i"]: the one about his
##   parents' divorce ("no lo suelo mencionar, no me afecta") is followed by one that brings it up twice.
##   At 100 of trust (folk.golden) the next talk is the truth, in plain Manchego (Loc "edut_verdad"): he is from
##   Madridejos, married a Romanian, went to live there, changed his name and always says life is better there, but
##   Madridejos is much better, and nobody likes taking the goats up the mountain. After that, his talks with you are
##   in Manchego (Loc "edut_manchego"); with anybody else, still the Romanian (Loc "edut_corrillo", paseos.gd).
##   Looks (the user's picture): shaved head, a full dark beard, bushy brows, grey-green eyes, a hoop in one ear, a
##   beige linen shirt open at the neck with his sunglasses hanging from it, a black watch.

const ID := "edut"
const LOOK := {"top": 1, "shirt": 0xe2d6bf, "skin": 0xe9b58c, "hair": 0x1e1611, "hair_style": 33, "face": 10, "brows": 1,
	"eyes": 0, "eye_color": 0x7d8a6e, "earrings": 1, "build": 1.0, "shoes": 0x4a3424, "shoe_type": 0, "hat": ""}
const STREETS := ["Calle del Socorro", "Urbanización El Cerro"]
const PACE := 1.1               # metres a second: a man on holiday with nothing to do
const Parts = preload("res://scripts/parts.gd")

var G
var n                           # himself (npc.gd)

func setup(game) -> void:
	G = game
	var beat := street()
	n = G._make_npc(ID, LOOK.duplicate(), "adult_m", start())
	n.still = false
	if not beat.is_empty():
		n.walker = true
		n.beat = beat
		n.wspeed = PACE
	dress(n)

## the road nodes of his two streets (a walker's "beat"; they meet at two corners)
func street() -> Dictionary:
	var out := {}
	for pts in lines():
		for i in pts:
			out[i] = true
	return out

## every stretch of his streets, as the map has them
func lines() -> Array:
	var out: Array = []
	for r in MapData.roads:
		if String(r["n"]) in STREETS:
			out.append(r["p"])
	return out

## where he starts from: the pavement, half way along the longest stretch of the Calle del Socorro
func start() -> Vector2:
	var best := PackedInt32Array()
	for r in MapData.roads:
		if String(r["n"]) == STREETS[0] and (r["p"] as PackedInt32Array).size() > best.size():
			best = r["p"]
	if best.is_empty():                          # (a map without the street: by the square, then)
		return G._pavement(MapData.poi("Ayuntamiento"))
	return G._pavement(MapData.nodes[best[best.size() / 2]])

## how far a spot is from the middle of his streets
func off_street(at: Vector2) -> float:
	var best := 1e9
	for pts in lines():
		for i in range(pts.size() - 1):
			best = minf(best, Geometry2D.get_closest_point_to_segment(at, MapData.nodes[pts[i]], MapData.nodes[pts[i + 1]]).distance_to(at))
	return best

## Talking to him (game.gd talk_to): his first talk, then his talks in turn; at 100 of trust, the truth, once; after it,
## his talks in Manchego.
func talk(who) -> bool:
	if who != n:
		return false
	var name: String = n.shown_name()
	if not G.stats.has("edut_hola"):
		G.stats["edut_hola"] = int(G.day_n)
		G.say(name, Loc.t("edut_hola"), n.voice)
		return true
	if G.folk.golden(ID) and not G.stats.has("edut_verdad"):
		G.stats["edut_verdad"] = int(G.day_n)
		G.say(name, Loc.t("edut_verdad"), n.voice)
		return true
	var key: String = "edut_manchego" if G.stats.has("edut_verdad") else "edut"
	var talks: Array = Loc.t(key)
	var k: int = int(G.stats.get(key + "_i", 0))
	G.stats[key + "_i"] = k + 1
	G.say(name, talks[k % talks.size()], n.voice)
	return true

# ---------------- his look ----------------
## what is his alone: the sunglasses hanging from his shirt's opening, by one arm, and a black watch
func dress(c) -> void:
	var ym := 0.8
	var r: float = c._r(ym) + 0.012
	var shades := Node3D.new()
	shades.name = "edut_gafas"
	shades.position = Vector3(-0.07, ym, r)
	shades.rotation = Vector3(-c._slope(), 0.0, 0.0)
	for k in range(2):                            # the two lenses, one under the other (folded, hanging by one arm), in gold rims
		var y: float = -0.075 - k * 0.11
		shades.add_child(Parts.part("ball", 0x0e0f12, Vector3(0.0, y, 0.01), Vector3(0.058, 0.048, 0.012)))
		var rim := Parts.part("ring_thin", 0xc9a85a, Vector3(0.0, y, 0.012), Vector3(0.062, 0.02, 0.052))
		rim.rotation = Vector3(PI / 2.0, 0.0, 0.0)
		shades.add_child(rim)
	shades.add_child(Parts.part("box", 0xc9a85a, Vector3(0.0, -0.13, 0.014), Vector3(0.016, 0.02, 0.01)))       # the bridge between them
	shades.add_child(Parts.part("box", 0xc9a85a, Vector3(0.0, -0.01, 0.0), Vector3(0.008, 0.12, 0.008)))      # the arm hooked over the shirt
	c.inner.add_child(shades)
	if c._hl != null:                            # (the game's people have no arms: the watch goes round the hand's wrist side)
		var band := Parts.part("ball", 0x18181b, Vector3(0.0, 0.55, -0.1), Vector3(0.98, 0.3, 0.98))
		band.name = "edut_reloj"
		c._hl.add_child(band)
		c._hl.add_child(Parts.part("box", 0x0c0c0e, Vector3(signf(c._hl.position.x) * 0.55, 0.6, 0.35), Vector3(0.45, 0.3, 0.42)))
