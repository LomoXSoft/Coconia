extends RefCounted
## Two neighbours playing tennis on one of the courts of the campo nuevo (the user, 29 Nov 2026: «pondría un par de NPCs
## jugando al tenis en una de las pistas, que sean Solterón y Futuro Divorciado y hablen de los tópicos por los que
## juegan al tenis según su situación»; his: no talking to the wife at home, nobody shouts at him here, the quiet above
## all; the other's: a busy mind, who needs women with tennis, «tuve un susto hace un año y ahora hago tenis tres veces
## a la semana, ya casi no me drogo»).
##
## On the court by the door in the wall between the pitch and the courts (camponuevo.gd `_east`, Pretil's: its sizes are
## read from there, nothing of it is changed here), in the ground you walk in (camponuevo_dentro.gd, as futbol.gd).
##   - From HOURS, while you are in the ground: a rally from baseline to baseline, the ball over the net, a bounce, the
##     other one runs to it and hits it back; now and then a point is lost (the net, or long), and the one who won it
##     serves the next.
##   - While you are near the court, they talk to each other between shots (Loc "tenis_charla", a bubble each).
##   - Spoken to, they stop and say their piece (game.gd's _chat with their own Loc lists, "solteron" and "divorciado").
## Their names are the user's; their looks are mine and not approved.

const NpcS = preload("res://scripts/npc.gd")
const Parts = preload("res://scripts/parts.gd")

const HOURS := Vector2(9.0, 21.0)            # when they play
const C_U := 53.8                            # the court: its middle, in the ground's frame (camponuevo.gd _east)...
const C_V := -2.0                            # ...the one beside the door in the wall
const BASE := 11.6                           # the baselines (the court is 23.77 m long): where each one plays from
const SIDE := 3.6                            # how far either way of the middle a shot goes (the singles court is 8.23 m wide)
const FLOOR := 0.09                          # the court's top over the ground's floor (camponuevo.gd lays it at 0.09)
const RUN := 4.6                             # how fast they run to the ball
const SWING := 0.5                           # a swing, seconds
const NEAR := 34.0                           # how near the court you hear them talk
const LOOKS := {
	# Solterón: forty-odd, a white polo and a towelling headband, a gold chain, stubble and a quiff (mine)
	"solteron": {"top": 0, "shirt": 0xf4f4f0, "skin": 0xe9b58c, "hair": 0x2a1c14, "hair_style": 8, "face": 5, "brows": 0,
		"eyes": 0, "build": 1.0, "scale": 1.0, "shoe_type": 0, "shoes": 0xf1f1ec, "pendant": 1, "hat": "diadema", "hat_color": 0xd8282e},
	# Futuro Divorciado: fifty-odd, bald on top and greying, a moustache, a light blue polo a size too small, a white cap (mine)
	"divorciado": {"top": 0, "shirt": 0x8fb8de, "skin": 0xf0c09a, "hair": 0x5a4a3c, "hair_style": 10, "canas": 2, "face": 1,
		"brows": 1, "eyes": 2, "build": 1.22, "scale": 0.98, "shoe_type": 0, "shoes": 0xf1f1ec, "hat": "cap", "hat_color": 0xf4f4f0}}
const IDS := ["solteron", "divorciado"]      # 0 plays from the north baseline, 1 from the south

## the swing, as chara.gd's bat: [k, where the hand is, the racket's turn (x, y, z)]
const KEYS := [[0.0, Vector3(0.42, 0.78, 0.3), Vector3(0.4, 0.0, -0.3)], [0.35, Vector3(0.78, 0.95, -0.3), Vector3(0.2, 0.9, -1.2)],
	[0.55, Vector3(0.55, 0.95, 0.65), Vector3(0.0, 0.0, -1.45)], [0.8, Vector3(-0.45, 1.15, 0.4), Vector3(0.3, -0.9, -0.6)],
	[1.0, Vector3(0.42, 0.78, 0.3), Vector3(0.4, 0.0, -0.3)]]

var G
var campo                                    # the ground you walk in (camponuevo_dentro.gd), or null
var men: Array = []                          # npc.gd: [Solterón, Futuro Divorciado]
var rackets: Array = []
var on := false                              # playing (you are in the ground, at their hours)
var ball: Node3D
var _u := [C_U, C_U]                         # where each one stands across the court...
var _go := [C_U, C_U]                        # ...and where each is running to
var _swing := [0.0, 0.0]                     # seconds left of a swing
var _fly = null                              # {"a", "b" (Vector3 u, y, v), "t", "dur", "peak", "to" (who gets it), "bounce" (Vector3 or null), "out"}
var _wait := 0.0                             # between two points
var _server := 0
var _shots := 0                              # in this point
var _point_len := 6
var _last_hitter := 0                        # who hit it last (the one who loses the point if it goes in the net or out)
var shots_hit := 0                           # (the tests)
var points := 0
var _chat: Array = []                        # the exchange being said: [who, line]
var _chat_t := 6.0
var _chat_i := 0
var said := 0                                # (the tests: lines said to each other)

func setup(game) -> void:
	G = game
	var cn = G.world.get("camponuevo") if G.world != null else null
	campo = cn.dentro if cn != null and cn.get("dentro") != null else null
	if campo == null:
		return
	for i in range(2):
		var id: String = IDS[i]
		var n = G._make_npc(id, (LOOKS[id] as Dictionary).duplicate(), "adult_m", campo.map_at(C_U, _base_v(i)))
		n.still = true
		n.walker = false
		n.away = true
		n.visible = false
		n.line_i = 0
		men.append(n)
		var r := Node3D.new()                    # the racket, in the right hand (a ball of 0.12: it keeps its own size)
		r.scale = Vector3.ONE / 0.12
		var head := Node3D.new()
		head.position = Vector3(0.0, 0.42, 0.0)
		head.rotation.x = PI / 2.0               # (its face looks forward)
		head.add_child(Parts.part("cyl", 0x1c1c22, Vector3.ZERO, Vector3(0.27, 0.02, 0.33)))
		head.add_child(Parts.part("cyl", 0xe4e2d6, Vector3.ZERO, Vector3(0.23, 0.03, 0.29)))
		r.add_child(head)
		r.add_child(Parts.part("cyl", 0x2a2a30, Vector3(0.0, 0.12, 0.0), Vector3(0.035, 0.26, 0.035)))
		r.add_child(Parts.part("cyl", 0x1c1c22, Vector3(0.0, 0.29, 0.0), Vector3(0.02, 0.12, 0.02)))
		n._hr.add_child(r)
		rackets.append(r)

func _base_v(i: int) -> float:
	return C_V - BASE if i == 0 else C_V + BASE

func playing_hour() -> bool:
	return float(G.clock) >= HOURS.x and float(G.clock) < HOURS.y

## you are in the ground (by either gate)
func inside() -> bool:
	if campo == null or not campo.shown or not G.indoors:
		return false
	var io = G.get("inside_of")
	return io != null and (io == campo or io == campo.get("camino"))

func _w3(u: float, y: float, v: float) -> Vector3:
	var m: Vector2 = campo.map_at(u, v)
	return Vector3(m.x, float(campo.level) + FLOOR + y, m.y)

func _hd(d: Vector2) -> float:
	var wd: Vector2 = campo.EU * d.x + campo.EV * d.y
	return atan2(wd.x, wd.y)

## one of them is being spoken to (or is speaking to you)
func talking() -> bool:
	var tn = G.get("talk_npc")
	return G.get("dlg") != null and tn != null and tn in men

func tick(dt: float) -> void:
	if men.is_empty():
		return
	var want: bool = inside() and playing_hour()
	if want != on:
		if want:
			_start()
		else:
			clear()
	if not on:
		for n in men:                            # (off the court: a walk round the ground, paseos.gd)
			if is_instance_valid(n) and (n.away or G.paseos.out(n)):
				G.paseos.take(n, G.paseos.door_of(campo), false)
		return
	if talking():
		var pp: Vector2 = G.player.p
		for n in men:                            # (they stop and look at you)
			n.h = lerp_angle(n.h, atan2(pp.x - n.p.x, pp.y - n.p.y), 1.0 - exp(-6.0 * dt))
			n.rotation.y = n.h
			n.hand_at = KEYS[0][1]
			n.anim(false, dt, 0.0)
		return
	_play(dt)
	_talk_tick(dt)

func _start() -> void:
	on = true
	for i in range(2):
		var n = men[i]
		G.paseos.release(n)
		n.away = false
		n.visible = true
		n.state = "busy"                         # (game.gd leaves them be: this script moves them)
		_u[i] = C_U
		_go[i] = C_U
		_swing[i] = 0.0
		n.global_position = _w3(C_U, 0.0, _base_v(i))
		n.h = _hd(Vector2(0.0, 1.0 if i == 0 else -1.0))
		n.rotation.y = n.h
	if ball == null or not is_instance_valid(ball):
		ball = Node3D.new()
		ball.name = "PelotaTenis"
		ball.add_child(Parts.part("ball", 0xd8e830, Vector3.ZERO, Vector3.ONE * 0.13))
		G.add_child(ball)
	_server = randi() % 2
	_serve()
	_chat_t = 3.0

## out of the ground, or past their hours: gone till next time
func clear() -> void:
	on = false
	_fly = null
	for n in men:
		if is_instance_valid(n):
			n.state = "idle"
			n.hand_at = null
			if n.is_barking():
				n.bark("", 0.01)
			if G.paseos.take(n, G.paseos.door_of(campo), false):
				continue                         # (out for a walk round the ground, paseos.gd)
			n.away = true
			n.visible = false
	if ball != null and is_instance_valid(ball):
		ball.queue_free()
	ball = null
	_chat = []

# ---------------- the rally ----------------
func _serve() -> void:
	_shots = 0
	_point_len = randi_range(3, 11)
	var s: int = _server
	_u[s] = C_U + (0.8 if randf() < 0.5 else -0.8)
	_go[s] = _u[s]
	_go[1 - s] = C_U
	_wait = 0.0
	var a := Vector3(_u[s] + 0.4, 2.4, _base_v(s) + (0.3 if s == 0 else -0.3))
	_hit_from(s, a)

## the one at `who` hits it from `a`: over the net, a bounce in the other half, to where the other one will be
func _hit_from(who: int, a: Vector3) -> void:
	var to: int = 1 - who
	var lost: bool = _shots >= _point_len
	var land_u: float = C_U + randf_range(-SIDE, SIDE)
	var dir: float = 1.0 if who == 0 else -1.0
	var land_v: float = C_V + dir * randf_range(5.5, 10.0)
	var out := ""
	if lost:
		out = "net" if randf() < 0.5 else "long"
		if out == "net":
			land_v = C_V - dir * 0.3
		else:
			land_v = C_V + dir * randf_range(12.6, 14.0)
	var b := Vector3(land_u, 0.0, land_v)
	var dur: float = clampf(Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z)) / 15.0, 0.7, 1.3)
	_fly = {"a": a, "b": b, "t": 0.0, "dur": dur, "peak": 1.3 if out != "net" else 0.5, "to": to, "stage": 0, "out": out}
	if _swing[who] <= 0.0:                       # (a serve; a return's swing began as the ball came)
		_swing[who] = SWING
	_last_hitter = who
	_shots += 1
	shots_hit += 1
	if out == "":                                # (the other one runs to where it will come up to them)
		_go[to] = clampf(land_u + (land_u - a.x) * 0.35, C_U - SIDE - 0.8, C_U + SIDE + 0.8)
	_go[who] = C_U

func _play(dt: float) -> void:
	if _wait > 0.0:
		_wait -= dt
		if _wait <= 0.0:
			_serve()
	if _fly != null and ball != null and is_instance_valid(ball):
		_fly["t"] = float(_fly["t"]) + dt
		var k: float = clampf(float(_fly["t"]) / float(_fly["dur"]), 0.0, 1.0)
		var a: Vector3 = _fly["a"]
		var b: Vector3 = _fly["b"]
		var at := a.lerp(b, k)
		at.y += 4.0 * float(_fly["peak"]) * k * (1.0 - k)
		ball.global_position = _w3(at.x, at.y + 0.065, at.z)
		var to: int = int(_fly["to"])
		if k >= 1.0:
			if int(_fly["stage"]) == 0 and String(_fly["out"]) == "":       # bounced: up to the one who gets it
				var hv: float = _base_v(to) + (0.35 if to == 0 else -0.35)
				var meet := Vector3(_go[to] + 0.45 * (1.0 if to == 0 else -1.0), 0.95, hv)
				_fly = {"a": b, "b": meet, "t": 0.0, "dur": clampf(absf(hv - b.z) / 11.0, 0.35, 0.8), "peak": 0.75, "to": to, "stage": 1, "out": ""}
			elif int(_fly["stage"]) == 1:                                     # met: back it goes
				_hit_from(to, _fly["b"])
			else:                                                             # the point is over: in the net, or out
				_fly = null
				_server = 1 - _last_hitter                                    # (the one who won it serves)
				points += 1
				_wait = 2.4
		elif int(_fly["stage"]) == 1 and float(_fly["dur"]) - float(_fly["t"]) < SWING * 0.55 and _swing[to] <= 0.0:
			_swing[to] = SWING                                                # (the swing starts before the ball is there)
	for i in range(2):
		var n = men[i]
		var gap: float = float(_go[i]) - float(_u[i])
		var step: float = clampf(gap, -RUN * dt, RUN * dt)
		_u[i] = float(_u[i]) + step
		var moving: bool = absf(step) > 0.0005
		n.global_position = _w3(float(_u[i]), 0.0, _base_v(i))
		var face := Vector2(0.0, 1.0 if i == 0 else -1.0)
		if ball != null and is_instance_valid(ball) and _fly != null:
			var bp: Vector3 = ball.global_position
			var fwd: Vector2 = Vector2(bp.x - n.global_position.x, bp.z - n.global_position.z)
			if fwd.length() > 0.5:
				n.h = lerp_angle(n.h, atan2(fwd.x, fwd.y), 1.0 - exp(-5.0 * dt))
		else:
			n.h = lerp_angle(n.h, _hd(face), 1.0 - exp(-5.0 * dt))
		n.rotation.y = n.h
		if _swing[i] > 0.0:
			_swing[i] = maxf(0.0, float(_swing[i]) - dt)
		_pose(i, 1.0 - float(_swing[i]) / SWING if _swing[i] > 0.0 else 0.0)
		n.anim(moving, dt, absf(step) / maxf(dt, 0.0001))

func _pose(i: int, k: float) -> void:
	var n = men[i]
	var r: Node3D = rackets[i]
	for j in range(KEYS.size() - 1):
		var a: Array = KEYS[j]
		var b: Array = KEYS[j + 1]
		if k <= float(b[0]):
			var t := smoothstep(float(a[0]), float(b[0]), k)
			n.hand_at = (a[1] as Vector3).lerp(b[1], t)
			r.rotation = (a[2] as Vector3).lerp(b[2], t)
			return

# ---------------- what they say to each other ----------------
func _talk_tick(dt: float) -> void:
	var mid: Vector2 = campo.map_at(C_U, C_V)
	if G.player.p.distance_to(mid) > NEAR:
		return
	_chat_t -= dt
	if _chat_t > 0.0:
		return
	if _chat.is_empty():
		var pool = Loc.t("tenis_charla")
		if not (pool is Array) or pool.is_empty():
			_chat_t = 30.0
			return
		var ex: Array = pool[_chat_i % pool.size()]
		_chat_i += 1
		for line in ex:
			var s := String(line)
			_chat.append([0 if s.begins_with("S|") else 1, s.substr(2)])
	var next: Array = _chat.pop_front()
	var n = men[int(next[0])]
	n.bark(String(next[1]), 3.8)
	said += 1
	_chat_t = 4.2 if not _chat.is_empty() else randf_range(9.0, 15.0)

## spoken to: they stop (tick) and say their piece, the town's way (game.gd _chat: their own lists, a new one each time)
func talk(who) -> bool:
	if who == null or not (who in men):
		return false
	if not G.stats.has("tenis_" + String(who.id)):
		G.stats["tenis_" + String(who.id)] = int(G.day_n)
		G.folk.meet(String(who.id))
	G._chat(who, {})
	return true
