extends RefCounted
## Rufiano El Cupones (the user via Pretil, 29 Nov 2026: "Pasale a sistemas que cree a Rufiano El Cupones. Señor de 50
## años, pelo negro, cara cansada, y vendedor de cupones. Te habla con desgana de la vida y del trabajo").
##
##   Where: inside the coupon kiosk of «la DOCE» before the Ahorros Rurales of the Calle Real (Pretil's real_banco.gd:
##   seller_spot, seller_face, its floor seller_up over the pavement), behind the window, looking out at the street;
##   you talk to him from before the counter (buyer_spot). His hours are a coupon seller's: Monday to Saturday 9:30 to
##   14:00 and 17:30 to 21:00 (mine, not the user's); out of them the kiosk is shut and he is not there. In the Modo
##   Golismeo always in it, as every shop is open there.
##   Looks: fifty, black hair going grey at the temples, a tired face (heavy lids, bags under the eyes, a day's
##   stubble), a grey cardigan over a shirt. No missions; his talks (Loc "rufiano") are cycled by game.gd _chat.

const LOOK := {"top": 1, "shirt": 0x8d9096, "skin": 0xeab894, "hair": 0x17140f, "hair_style": 0, "canas": 1, "face": 5,
	"brows": 0, "eyes": 2, "eye_color": 0x3a2a1c, "nose": 2, "build": 1.1, "scale": 1.0, "shoes": 0x2a2420, "hat": ""}
const EVERY := 3.0
const Parts = preload("res://scripts/parts.gd")

var G
var n                           # himself (npc.gd)
var _t := 0.0

func setup(game) -> void:
	G = game
	var k = kiosk()
	var at: Vector2 = k.seller_spot if k != null else G._pavement(MapData.poi("Ayuntamiento"))
	n = G._make_npc("rufiano", LOOK.duplicate(), "adult_m", at)
	n.still = true
	n.walker = false
	n.home = at
	n.set_down = false                           # (stood on the kiosk's own floor, not on the pavement's sheet)
	tired(n)
	_place()
	_sync(true)

func kiosk():
	var w = G.world
	if w == null or w.get("real_banco") == null or not (w.real_banco.get("seller_spot") is Vector2):
		return null
	return w.real_banco

## behind his window, looking out over the counter, on the kiosk's floor
func _place() -> void:
	var k = kiosk()
	if k == null:
		return
	n.p = k.seller_spot
	n.home = k.seller_spot
	n.h = float(k.seller_face)
	n.y = float(k.get("seller_up")) if k.get("seller_up") != null else 0.16
	n.sync()

## a coupon seller's hours (the Modo Golismeo: always)
static func open_at(day: int, hour: float) -> bool:
	if day == 6:
		return false
	return (hour >= 9.5 and hour < 14.0) or (hour >= 17.5 and hour < 21.0)

func is_open() -> bool:
	return bool(G.chavisca) or open_at(int(G.weekday), float(G.clock))

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or n == null or not is_instance_valid(n):
		return
	_t = EVERY
	_sync(false)

## there in his hours, gone (unseen) out of them
func _sync(force: bool) -> void:
	var want := is_open() and kiosk() != null
	if not want:
		var k = kiosk()
		if not force and k != null and G.paseos.take(n, k.buyer_spot if k.get("buyer_spot") is Vector2 else k.seller_spot):
			return                               # (out for a walk round the Calle Real, the kiosk shut: paseos.gd)
		if not n.away and (force or not G.sees(n.p)):
			n.away = true
			n.visible = false
		return
	if G.paseos.out(n) and not G.paseos.back(n):
		return                                   # (still on his walk, seen: back to the kiosk later)
	if n.away and (force or not G.sees(n.p)):
		n.away = false
		n.visible = true
		n.state = "idle"
		_place()
	elif not n.away and n.state == "idle" and not G.paseos.off_spot(n) and absf(float(n.y) - float(kiosk().get("seller_up"))) > 0.01:
		_place()                                 # (knocked about somehow: back on his floor)

## a tired face: dark bags under the eyes
func tired(c) -> void:
	var bag := Parts.col(int(LOOK["skin"])).darkened(0.22)
	for sx in [-1.0, 1.0]:
		c._acc("ball", bag.to_rgba32() >> 8, Vector3(sx * 0.135, 1.405, 0.462), Vector3(0.085, 0.03, 0.03))
