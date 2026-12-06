extends RefCounted
## Dalia, the optician of the Óptica Calia, the corner of the Calle del Teniente Infante with the Cervantes. The shop and
## its inside are Pretil's (tinf_optica.gd, calia_dentro.gd); her hooks in the game are Sistemas's (game.gd: setup, talk,
## tick; her lines in loc.gd, keys dalia_*; the gacha, the walks, the Agenda).
##
## What the user asked for, 5 December 2026: «Que se pueda entrar y vendan gafas. La dependienta se llamará Dalia, lleva
## bata blanca y gafas y pelo negro lacio, se queja del cartel del a entrada que debería ser Óptica Dalia pero la
## cargaron al imprimirlo y es más barato cambiarse legalmente el nombre que el letrero de la puerta. Si vuelves a hablar
## con ella días después pasará a llamarse Calia (Antes Dalia) y te dirá que resolvió el problema de los nombres del
## cartel.»
##
## How she works (as Fátima at the Óptica Corsa, fatima.gd):
##   - She stands behind the counter while the shop is open (its dentro: clerk_spot, clerk_h); with it shut she walks
##     (paseos.gd), as the other shop people.
##   - The first time you talk to her she complains about the board over the door (dalia_hello): it should say
##     «Óptica Dalia», the printers got it wrong, and changing her name at the registry comes cheaper than a new board.
##   - Talked to again on a later day (stats RENAMED not yet set, a day after FIRST), she tells you she has sorted it
##     (dalia_renamed): from then on her name is «Calia (antes Dalia)» (name_shown(), the npc's name_key).
##   - Then, or any other time, she offers glasses: the fitting room's screen with every pair (game.gd open_shop_ropa),
##     PRICE each. No free pair (that is Fátima's).

const PRICE := 20             # (as every pair in town till the user sets prices)
const GLASSES := 12             # the creator's option for glasses (Creator.OPTIONS "glasses")
const SKIP := []                # (none: the pirate's patch too, as at the Corsa)
const FIRST := "dalia"          # stats: the day you first talked to her
const RENAMED := "dalia_calia"  # stats: the day she told you she is Calia now
const NAME_KEY := "n_dalia"
const NAME_KEY_NEW := "n_dalia_calia"
## white coat, glasses of thick frames, black straight hair down to the shoulders
const LOOK := {
	"top": 24, "shirt": 0xf8f8f8, "skin": 0xeac3a0, "hair": 0x0f0d0e, "hair_style": 15, "brows": 1,
	"eyes": 1, "eye_color": 0x4a3424, "lashes": 1, "earrings": 0, "face": 0, "glasses": 2, "shoe_type": 5, "shoes": 0x1b1b1f,
	"build": 1.0, "scale": 0.94, "hat": "",
}

var G
var n                           # Dalia (npc.gd)
var _t := 0.0
var _chat_i := 0

func setup(game) -> void:
	G = game
	var d = _inside()
	if d == null:
		return
	n = G._make_npc("dalia", LOOK.duplicate(), "adult_f", _clerk_spot())
	n.still = true
	n.away = true
	n.visible = false
	n.name_key = name_key()

func _shop():
	return G.world.get("tinf_optica") if G != null and G.get("world") != null else null

func _inside():
	var s = _shop()
	return s.get("dentro") if s != null else null

func open() -> bool:
	var d = _inside()
	if d != null and d.get("open") != null:
		return bool(d.open)
	var s = _shop()
	return s != null and s.has_method("open_at") and bool(s.open_at("optica", int(G.weekday), float(G.clock)))

## has she told you she is Calia now?
func renamed() -> bool:
	return G != null and G.stats.has(RENAMED)

## the key of her name as it is shown (the Agenda, the gacha, the talks): «Dalia», then «Calia (antes Dalia)»
func name_key() -> String:
	return NAME_KEY_NEW if renamed() else NAME_KEY

func name_shown() -> String:
	return Loc.t(name_key())

## where she stands: behind the dentro's counter
func _clerk_spot() -> Vector2:
	var d = _inside()
	if d == null:
		return Vector2.ZERO
	return d.clerk_spot

## where you try them on: [spot, the way you face]
func fitting() -> Array:
	var d = _inside()
	if d != null and d.get("probador_spot") != null:
		return [d.probador_spot, float(d.probador_h)]
	var to_her: Vector2 = (n.p - G.player.p) if n != null else Vector2(0.0, 1.0)
	return [G.player.p, atan2(-to_her.x, -to_her.y)]

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.5
	if n == null or not is_instance_valid(n):
		return
	n.name_key = name_key()
	var d = _inside()
	if open() and (n.away or G.paseos.back(n)):      # (back from a walk with the shop shut: paseos.gd)
		var at := _clerk_spot()
		n.away = false
		n.visible = true
		n.p = at
		n.home = at
		n.h = float(d.clerk_h)
		n.sync()
	elif not open() and not (G.indoors and G.inside_of == d) and not G.paseos.take(n, G.paseos.door_of(d)) and not n.away:
		n.away = true
		n.visible = false

func talk(who) -> bool:
	if who == null or who.id != "dalia":
		return false
	var lines: Array
	if not G.stats.has(FIRST):
		G.stats[FIRST] = int(G.day_n)
		G.folk.meet("dalia")
		lines = Loc.t("dalia_hello")
	elif not renamed() and int(G.day_n) > int(G.stats[FIRST]):
		G.stats[RENAMED] = int(G.day_n)
		n.name_key = name_key()
		lines = Loc.t("dalia_renamed")
	else:
		var pool: Array = Loc.t("dalia_chat_calia") if renamed() else Loc.t("dalia_chat")
		lines = pool[_chat_i % pool.size()]
		_chat_i += 1
	G.say(who.shown_name(), lines, who.voice, func(): _offer(who))
	return true

func _offer(who) -> void:
	var prev: String = G.phase
	G.ask(who, who.shown_name(), Loc.t("dalia_q") % PRICE, [
		[Loc.t("dalia_yes"), func():
			G.phase = prev
			try_on()],
		[Loc.t("dalia_no"), func():
			G.phase = prev
			G.say(who.shown_name(), [Loc.t("dalia_bye").pick_random()], who.voice)],
	])

## to the mirror, PRICE a pair
func try_on() -> void:
	var f: Array = fitting()
	var kind := {"opt": GLASSES, "col": -1, "skip": SKIP, "title": "arm_shop_title_calia",
		"poor": "dalia_poor", "bought": "dalia_bought", "have": "arm_have_gafas", "have_btn": "arm_have_btn_gafas"}
	G.open_shop_ropa(f[0], f[1], Vector2.ZERO, PRICE, n, kind)
