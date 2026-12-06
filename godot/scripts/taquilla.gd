extends RefCounted
## The ticket seller behind the window of the bus station (estacion.gd and estacion_dentro.gd are Pretil's; she is ours).
##
## What the user asked for, 28 November 2026 (through Pretil): «Entrar al edificio, que haya una ventanilla con una
## "vendedora de tickets" como placeholder hasta que se me ocurra algo. Que diga que a donde quiere viajar en bus? Si
## los han quitado todos, o conduces o compartes coche o te jodes.»
##
## A placeholder: no name of her own (shown as «La de la taquilla»), a plain look, the one line. The user will make her
## into somebody, or into something else, later.
##   - She is behind the window whenever the inside is there (it is always open: estacion_dentro.gd `open`), at its
##     clerk_spot looking clerk_h; you stand at client_spot, client_h.
##   - Until the inside is built, she is not anywhere.

const LOOK := {
	"top": 2, "shirt": 0x2f4f86, "skin": 0xe9bf98, "hair": 0x3b2a20, "hair_style": 22, "brows": 0,
	"eyes": 0, "face": 0, "shoe_type": 5, "shoes": 0x1b1b1f, "build": 1.04, "scale": 0.96, "hat": "",
}

var G
var n                           # her (npc.gd)
var _t := 0.0

func setup(game) -> void:
	G = game
	var d = _inside()
	if d == null:
		return
	n = G._make_npc("taquillera", LOOK.duplicate(), "adult_f", _clerk_spot())
	n.still = true
	n.away = true
	n.visible = false

func _station():
	return G.world.get("estacion") if G != null and G.get("world") != null else null

func _inside():
	var s = _station()
	return s.get("dentro") if s != null else null

## the window's hours (mine: the user, 30 Nov 2026, "Todos deben de tener horarios"); shut, she is out for a walk (paseos.gd)
const OPEN_FROM := 7.0
const OPEN_TO := 21.0

func open() -> bool:
	var d = _inside()
	if d != null and d.get("open") != null:
		return bool(d.open)
	return d != null and (bool(G.chavisca) or (float(G.clock) >= OPEN_FROM and float(G.clock) < OPEN_TO) or (n != null and G.paseos._wanted(n)))

## where she stands: behind the window; until the inside says, a few steps in from the door
func _clerk_spot() -> Vector2:
	var d = _inside()
	if d == null:
		return Vector2.ZERO
	if d.get("clerk_spot") != null:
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
		var at := _clerk_spot()
		n.away = false
		n.visible = true
		n.p = at
		n.home = at
		n.h = float(d.clerk_h) if d.get("clerk_h") != null else n.h
		n.sync()
	elif not open() and not (G.indoors and G.inside_of == d) and not G.paseos.take(n, G.paseos.door_of(d)) and not n.away:
		n.away = true
		n.visible = false

func talk(who) -> bool:
	if who == null or who.id != "taquillera":
		return false
	if not G.stats.has("taquillera"):
		G.stats["taquillera"] = int(G.day_n)
		G.folk.meet("taquillera")
	G.say(who.shown_name(), Loc.t("taquillera_line"), who.voice)
	return true
