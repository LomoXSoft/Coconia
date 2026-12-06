extends RefCounted
## Lucía Garra, the shop assistant of the drugstore «Garra» of the Calle Real (the user via Pretil, 30 Nov 2026: "Una
## dependienta con gafas y bata blanca. Que se llame Lucía Garra. Que te venda utensilios de droguería como si fuese
## dependienta militar de una tienda de armas."; then to me: "De objetos que haya ya en el juego no se me ocurre nada. La
## dejamos así y según metamos objetos que peguen los vamos metiendo en las tiendas. Sus diálogos pueden seguir hablando
## de lo típico que se vende en una droguería, aunque no se pueda comprar nada de momento"). The shop and its inside are
## Pretil's (real_garra.gd, real_garra_dentro.gd); she is ours.
##
##   - Behind the counter inside while the shop is open (its dentro: clerk_spot, clerk_h; its hours real_garra.open_at,
##     the user's: Monday to Friday 9:30-14 and 17-20:30, Saturday 9:30-14); shut, out for a walk round its door in the
##     Calle Real (paseos.gd take/back), as every keeper.
##   - Glasses, a white coat over an olive-green top, her hair in a tight bun.
##   - Nothing to sell yet: her talks (Loc "lucia", cycled by game.gd _chat) sell brooms, mops, plungers and bleach as
##     a gunsmith would her rifles, and end with the shop not selling just now.
##   - Until the inside is built, she is nowhere.

const LOOK := {
	"top": 24, "shirt": 0xf4f4ef, "shirt2": 0x4f5b3a, "skin": 0xf1c7a3, "hair": 0x3b2416, "hair_style": 1, "brows": 1,
	"eyes": 1, "eye_color": 0x3e5b3a, "face": 0, "glasses": 1, "build": 0.95, "scale": 0.97, "hat": "",
}

var G
var n                           # Lucía (npc.gd)
var _t := 0.0

func setup(game) -> void:
	G = game
	var d = _inside()
	if d == null:
		return
	n = G._make_npc("lucia", LOOK.duplicate(), "adult_f", _clerk_spot())
	n.still = true
	n.walker = false
	n.away = true
	n.visible = false

func _shop():
	return G.world.get("real_garra") if G != null and G.get("world") != null else null

func _inside():
	var s = _shop()
	return s.get("dentro") if s != null else null

## the shop's hours (the Modo Golismeo: always)
func open() -> bool:
	if bool(G.chavisca):
		return true
	var d = _inside()
	if d != null and d.get("open") != null:
		return bool(d.open)
	var s = _shop()
	return s != null and s.has_method("open_at") and bool(s.open_at(int(G.weekday), float(G.clock)))

## behind the counter; until the inside says where, a few steps in from its door
func _clerk_spot() -> Vector2:
	var d = _inside()
	if d == null:
		return Vector2.ZERO
	if d.get("clerk_spot") is Vector2:
		return d.clerk_spot
	return G.entradas.spot(d, true) + Vector2(0.0, -3.0)

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.5
	if n == null or not is_instance_valid(n):
		return
	var d = _inside()
	if open() and (n.away or G.paseos.back(n)):      # (back from a walk with the shop shut: paseos.gd)
		_place()
	elif not open() and not (G.indoors and G.inside_of == d) and not G.paseos.take(n, G.paseos.door_of(d)) and not n.away:
		n.away = true
		n.visible = false
	elif open() and not n.away and n.state == "idle" and not G.paseos.out(n) and n.p.distance_to(_clerk_spot()) > 0.6 and not G.sees(n.p):
		_place()                                     # (sent off somehow: back behind her counter where nobody sees it)

func _place() -> void:
	var d = _inside()
	var at := _clerk_spot()
	n.away = false
	n.visible = true
	n.state = "idle"
	n.p = at
	n.home = at
	n.h = float(d.clerk_h) if d != null and d.get("clerk_h") != null else n.h
	n.sync()
