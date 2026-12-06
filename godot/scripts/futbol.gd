extends RefCounted
## The football at the campo nuevo (the user, 28 Nov 2026: «El Cuartos estará en el campo de fútbol viendo NPCs de dos
## equipos de dos colores jugando a fútbol con NPCs animando o insultando en el público»; «una escena cinemática con
## cambios de plano y momentos de pases, centros y goles (azul Madridejos, rojo visitante)»).
##
## On the pitch of the ground you walk in (camponuevo_dentro.gd, Pretil's: nothing of it is changed here, its sizes are
## read from it): eleven a side, a referee, a ball, and neighbours on the stand. Made when you go in at a playing hour
## (HOURS) and freed when you come out; El Cuartos himself is apuestas.gd's. Two ways of playing:
##   - on its own: runs, passes, interceptions, crosses and shots, now and then a goal, the stand shouting at it;
##   - a match filmed (`play_film`): the result is decided before (apuestas.gd) and the highlights are made to fit it,
##     each a build-up of passes and its ending -- a cross and a header, a shot from the edge of the box, a ball
##     through to the striker -- and a goal, a save, a miss or the post, with the camera's cuts: the side of the pitch,
##     behind the goal, the corner flag, the scorer, the stand. Hands off and the bars down (escenas.gd, its `speed`
##     too), the scoreboard at the top, black between one highlight and the next.
## A play is a list of beats, each started when the one before is over (_start / _beat_tick): dribble, pass, cross,
## shot, kick, wait, do. Positions are the ground's own frame: u across, v along, the goals at v = ±HALF_L; Madridejos
## (side 0) attack +v.

const NpcS = preload("res://scripts/npc.gd")
const Parts = preload("res://scripts/parts.gd")
const MenuS = preload("res://scripts/menu.gd")

const HOURS := Vector2(10.0, 23.0)          # when there is football, and neighbours on the stand to watch it
const KITS := [                              # Madridejos in blue, the visitors in red (the user)
	{"shirt": 0x2a5cc0, "shorts": 0xf1f1ec, "keeper": 0x2f9e44},
	{"shirt": 0xc8302c, "shorts": 0x1c1c22, "keeper": 0xf2c230}]
const REF_SHIRT := 0x1a1a1e
## where each of the eleven stands for the side defending the north goal (the other side the same, turned round): the
## keeper, four at the back, four in the middle, two up
const FORM: Array = [Vector2(0.0, -45.0), Vector2(-20.0, -31.0), Vector2(-7.0, -34.0), Vector2(7.0, -34.0), Vector2(20.0, -31.0),
	Vector2(-22.0, -14.0), Vector2(-8.0, -17.0), Vector2(8.0, -17.0), Vector2(22.0, -14.0), Vector2(-7.0, -3.0), Vector2(7.0, -3.0)]
const FANS := 16
const JOG := 3.6
const RUN := 7.4
const BALL_R := 0.11
const PASS_V := 15.0                         # a pass along the ground, metres a second
const SHOT_V := 24.0
const HAIR := [17, 17, 32, 3, 14, 15, 41]

var G
var host                                     # apuestas.gd (El Cuartos)
var campo                                    # the ground you walk in (camponuevo_dentro.gd), or null
var on := false                              # the players are out
var players: Array = []                      # {"n", "team", "i", "uv", "run" (Vector2 or null), "rs"}
var ref = null                               # the referee, the same
var fans: Array = []                         # npc.gd, in G.npcs
var _fan_y: Array = []
var ball: Node3D
var bp := Vector2.ZERO                       # the ball (u, v)...
var by := BALL_R                             # ...and how high
var holder = null                            # the one with it at their feet (a players entry), or null
var hands := false                           # ...in the keeper's hands
var _fly = null                              # the ball on its way: {"a", "b" (Vector3 u, y, v), "t", "dur", "peak"}
var _beats: Array = []
var _beat = null
var poss := 0                                # the side on the ball
var film := false                            # a match being filmed (a bet on it)
var score := [0, 0]
var minute := 0
var rival := "Consuegra"
var _hls: Array = []                         # the highlights still to come
var _on_end = null
var _dip := false                            # (black between two highlights)
var _goals := [0, 0]                         # the result of the match filmed (skip() goes straight to it)
var _gen := 0                                # (a highlight's black from before a skip does not set it up after it)
var _skip_hint: RichTextLabel = null
var _cam_mode := ""
var _cam_arg = null
var _cam_gv := 48.0
var _anchor := Vector2.ZERO
var _bark_t := 4.0
var _clock := 0.0
var _press_t := 0.0
var _presser = null
var _kicks: Array = []                       # [figure, seconds]: the right foot out
var _dives: Array = []                       # [entry, tilt, seconds]
var _hops: Array = []                        # [entry, seconds to the jump]
var _cheered: Array = []                     # the figures escenas.gd is making cheer
var _board: PanelContainer
var _board_lbl: Label
var goals_seen := 0                          # (the tests: goals scored since the players came out)
var passes := 0                              # (the tests: passes and crosses played)

func setup(game, apuestas) -> void:
	G = game
	host = apuestas
	var cn = G.world.get("camponuevo") if G.world != null else null
	campo = cn.dentro if cn != null and cn.get("dentro") != null else null

func playing_hour() -> bool:
	return float(G.clock) >= HOURS.x and float(G.clock) < HOURS.y

## you are in the ground (by either gate)
func inside() -> bool:
	if campo == null or not campo.shown or not G.indoors:
		return false
	var io = G.get("inside_of")
	return io != null and (io == campo or io == campo.get("camino"))

# ---------------- the frame ----------------
func _w3(u: float, y: float, v: float) -> Vector3:
	var m: Vector2 = campo.map_at(u, v)
	return Vector3(m.x, float(campo.level) + y, m.y)

func _hd(d: Vector2) -> float:                   # a heading in the frame as the figures' own (atan2 of the world direction)
	var wd: Vector2 = campo.EU * d.x + campo.EV * d.y
	return atan2(wd.x, wd.y)

func _dir(t: int) -> float:                      # which way a side attacks
	return 1.0 if t == 0 else -1.0

func _goal_v(t: int) -> float:                   # the goal a side attacks
	return _dir(t) * float(campo.HALF_L)

func _clamp_pitch(p: Vector2) -> Vector2:
	return Vector2(clampf(p.x, -float(campo.HALF_W) + 0.8, float(campo.HALF_W) - 0.8), clampf(p.y, -float(campo.HALF_L) + 0.6, float(campo.HALF_L) - 0.6))

# ---------------- every frame ----------------
func tick(dt: float) -> void:
	if campo == null:
		return
	if host != null and host.n != null and is_instance_valid(host.n) and campo.shown and host.n.visible:
		host.n.global_position.y = float(campo.level)      # (the ground's floor: its decks are off while it is hidden)
	var want: bool = inside() and (on or playing_hour()) or film
	if want != on:
		if want:
			_build()
		else:
			clear()
	if not on:
		return
	var k: float = dt * (float(G.escenas.speed) if film and G.escenas != null else 1.0)
	_clock += k
	for i in range(fans.size()):
		if is_instance_valid(fans[i]):
			fans[i].global_position.y = float(_fan_y[i])
	if not _dip:
		_run_beats(k)
	_move_all(k)
	_show_ball()
	if film:
		_direct(k)
	else:
		_bark_t -= dt
		if _bark_t <= 0.0:
			_bark_t = randf_range(2.6, 5.5)
			_shout("futbol_gritos", 1)

# ---------------- the cast ----------------
func _build() -> void:
	on = true
	players = []
	for t in range(2):
		for i in range(11):
			var look := _player_look(t, i)
			var n = _figure(look)
			n._band(int(KITS[t]["shorts"]), 0.335, 0.17, 0.013)          # the shorts
			if i != 0:
				n._band(0xf1f1ec if t == 1 else 0x1c2f6e, 0.955, 0.045, 0.008)   # the collar
			players.append({"n": n, "team": t, "i": i, "uv": Vector2.ZERO, "run": null, "rs": JOG})
	var rl := {"top": 0, "shirt": REF_SHIRT, "skin": 0xe9b58c, "hair": 0x7d7d84, "hair_style": 32, "brows": 1, "eyes": 0, "build": 1.18, "shoes": 0x141416, "hat": ""}
	var rn = _figure(rl)
	rn._band(0x141416, 0.335, 0.17, 0.013)
	ref = {"n": rn, "team": -1, "i": -1, "uv": Vector2(-8.0, -4.0), "run": null, "rs": JOG}
	ball = Node3D.new()
	ball.name = "Balon"
	ball.add_child(Parts.part("ball", 0xf4f4f0, Vector3.ZERO, Vector3.ONE * BALL_R * 2.0))
	for k in range(6):                       # the dark patches
		var a: float = k * TAU / 6.0
		var d := Vector3(cos(a) * 0.8, 0.6 if k % 2 == 0 else -0.6, sin(a) * 0.8).normalized() * BALL_R * 0.9
		ball.add_child(Parts.part("ball", 0x1c1c22, d, Vector3.ONE * 0.075))
	G.add_child(ball)
	_build_fans()
	_build_board()
	score = [0, 0]
	goals_seen = 0
	_beats = []
	_beat = null
	_fly = null
	_kickoff_now(randi() % 2)

func _figure(look: Dictionary):
	var n = NpcS.new()
	G.add_child(n)
	n.setup(look)
	n.look_data = look
	n.collision_layer = 0
	n.collision_mask = 0
	n.still = true
	return n

func _player_look(t: int, i: int) -> Dictionary:
	var kit: Dictionary = KITS[t]
	var skin: int = ([0xc98e5f, 0x8d5a3b, 0x5e3a26] if randf() < 0.08 else [0xf6c9a0, 0xe9b58c, 0xe9b58c, 0xd49a6a, 0xfbd7b5]).pick_random()
	return {"top": 0, "shirt": int(kit["keeper"]) if i == 0 else int(kit["shirt"]), "skin": skin,
		"hair": [0x2a1c14, 0x2a1c14, 0x5a3a22, 0x111111, 0xb5651d, 0xd9a441].pick_random(), "hair_style": HAIR.pick_random(),
		"brows": randi() % 3, "eyes": randi() % 3, "build": randf_range(0.92, 1.24), "shoes": 0x141416, "hat": "",
		"beard": (1 + randi() % 2) if randf() < 0.3 else 0}

## the neighbours on the stand: on its rows (solid blocks the map knows nothing of: held at their height every frame),
## away from its stairs, most of them under the roof, looking at the pitch
func _build_fans() -> void:
	fans = []
	_fan_y = []
	var cells: Array = []
	var v: float = float(campo.ST_V0) + 1.5
	while v < float(campo.ST_V1) - 1.5:
		var clear := true
		for a in campo.AISLES:
			if absf(v - float(a)) < 1.5:
				clear = false
		if clear:
			for k in range(7):
				cells.append(Vector2(k, v))
		v += 1.7
	var roofed: Array = cells.filter(func(c): return absf(c.y) < float(campo.ROOF_V))
	var sunny: Array = cells.filter(func(c): return absf(c.y) >= float(campo.ROOF_V))
	roofed.shuffle()
	sunny.shuffle()
	var picked: Array = roofed.slice(0, 10) + sunny.slice(0, FANS - mini(10, roofed.size()))     # (most under the roof, a few out in the sun)
	var east: float = _hd(Vector2(1.0, 0.0))
	var voices := ["adult_m", "adult_m", "old_m", "old_m", "old_f", "adult_f", "adult_m", "old_m"]
	var kinds: Array = range(G.NEIGHBOUR_VOICES.size())
	for i in range(picked.size()):
		var c: Vector2 = picked[i]
		var row := int(c.x)
		var u: float = float(campo.ST_FRONT) - (row + 0.55) * float(campo.TREAD)
		var at: Vector2 = campo.map_at(u, c.y)
		var voice: String = voices[i % voices.size()]
		var look: Dictionary = G._neighbour_look(voice)
		look.erase("carro")
		look.erase("mandil")
		look["toquilla"] = -1
		var n = G._make_npc("", look, voice, at)
		n.lines_key = "futbol_grada"
		n.line_i = randi() % 8
		var same: Array = kinds.filter(func(j): return G.NEIGHBOUR_VOICES[j] == voice)
		n.display_name = str(same.pick_random()) if not same.is_empty() else "0"
		n.still = true
		n.walker = false
		n.home = at
		n.h = east + randf_range(-0.35, 0.35)
		n.sync()
		n.set_meta("futbol", true)
		fans.append(n)
		_fan_y.append(float(campo.level) + float(campo._sy) + float(campo.FIRST) + row * float(campo.RISE))

func _build_board() -> void:
	_board = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.12, 0.88)
	sb.border_color = Color(0.95, 0.93, 0.86, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 18; sb.content_margin_right = 18; sb.content_margin_top = 6; sb.content_margin_bottom = 6
	_board.add_theme_stylebox_override("panel", sb)
	_board.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_board.offset_top = 60.0
	_board.offset_bottom = 60.0
	_board.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board_lbl = Label.new()
	_board_lbl.add_theme_font_override("font", MenuS.paint_font())
	_board_lbl.add_theme_font_size_override("font_size", 30)
	_board_lbl.add_theme_color_override("font_color", Color("f4efe2"))
	_board_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.add_child(_board_lbl)
	_board.visible = false
	G.hud.play_ui.add_child(_board)

func _show_board(final := false) -> void:
	if _board == null or not is_instance_valid(_board):
		return
	var m: String = Loc.t("futbol_final") if final else "%d'" % minute
	_board_lbl.text = "MADRIDEJOS  %d – %d  %s    %s" % [score[0], score[1], rival.to_upper(), m]
	_board.visible = true

## everybody gone (out of the ground, a game loaded): the players, the ball, the stand, the scoreboard, a film
func clear() -> void:
	if film and G.escenas != null and G.escenas.on:
		G.escenas.end()
	film = false
	_dip = false
	_on_end = null
	for e in players:
		if is_instance_valid(e["n"]):
			e["n"].queue_free()
	players = []
	if ref != null and is_instance_valid(ref["n"]):
		ref["n"].queue_free()
	ref = null
	if ball != null and is_instance_valid(ball):
		ball.queue_free()
	ball = null
	for n in fans:
		if is_instance_valid(n):
			G.npcs.erase(n)
			if G.talk_npc == n:
				G.talk_npc = null
			n.queue_free()
	fans = []
	_fan_y = []
	if _board != null and is_instance_valid(_board):
		_board.queue_free()
	_board = null
	_hint(false)
	_beats = []
	_beat = null
	_fly = null
	holder = null
	_kicks = []
	_dives = []
	_hops = []
	_cheered = []
	on = false

# ---------------- who stands where ----------------
func _team(t: int) -> Array:
	return players.filter(func(e): return int(e["team"]) == t)

func _who(t: int, i: int) -> Variant:
	for e in players:
		if int(e["team"]) == t and int(e["i"]) == i:
			return e
	return null

## where a player goes when nothing else is asked of them: their place in the side, moved with the ball
func _slot(e) -> Vector2:
	var t: int = e["team"]
	var d := _dir(t)
	var i: int = e["i"]
	if i == 0:
		return Vector2(clampf(bp.x * 0.08, -2.4, 2.4), -d * (float(campo.HALF_L) - 1.4))
	var base: Vector2 = FORM[i] * d
	var push: float = (7.0 if poss == t else -3.0) * d
	var vv: float = base.y + bp.y * 0.55 + push
	if i <= 4:                                   # (the back four keep behind the ball, more or less)
		vv = minf(vv, bp.y - 6.0) if d > 0.0 else maxf(vv, bp.y + 6.0)
	var wob := Vector2(sin(_clock * 0.31 + i * 1.7 + t * 2.1), cos(_clock * 0.27 + i * 2.3 + t)) * 1.8
	var uu: float = base.x * 0.9 + bp.x * 0.25
	return _clamp_pitch(Vector2(uu, vv) + wob)

func _place_all() -> void:                       # (a cut: everybody at once where they would be)
	for e in players:
		e["uv"] = _slot(e)
		e["run"] = null
	if ref != null:
		ref["uv"] = _clamp_pitch(bp + Vector2(-9.0, -5.0))

func _move_all(k: float) -> void:
	_press_t -= k
	if _press_t <= 0.0:                          # the one nearest the ball of the side without it goes at it
		_press_t = 0.5
		_presser = null
		if holder != null and int(holder["i"]) != 0 and _fly == null:
			var best := 1e9
			for e in _team(1 - int(holder["team"])):
				var dd: float = (e["uv"] as Vector2).distance_squared_to(bp)
				if int(e["i"]) != 0 and dd < best:
					best = dd
					_presser = e
	for e in players + ([ref] if ref != null else []):
		var n = e["n"]
		if not is_instance_valid(n):
			continue
		var at: Vector2 = e["uv"]
		var tgt: Vector2
		var spd: float = JOG
		if e["run"] != null:
			tgt = e["run"]
			spd = float(e["rs"])
		elif is_same(e, holder):
			tgt = at
		elif is_same(e, ref):
			tgt = _clamp_pitch(bp + Vector2(-9.0 if bp.x > -12.0 else 9.0, -6.0 if bp.y > 0.0 else 6.0))
		elif is_same(e, _presser):
			var own: float = -_dir(int(e["team"]))
			tgt = bp + Vector2(0.0, own * 1.4)
			spd = JOG + 1.8
		else:
			tgt = _slot(e)
			if at.distance_to(tgt) > 12.0:
				spd = RUN * 0.8
		var gap: Vector2 = tgt - at
		var dist: float = gap.length()
		var step: float = minf(spd * k, dist) if dist > 0.25 else 0.0
		if dist > 0.25:
			step = minf(step, maxf(dist * 2.2, 0.6) * k)          # (slowing as they come to it)
		var moving := step > 0.0005
		if moving:
			at += gap / dist * step
			e["uv"] = at
		var face: Vector2 = (gap if moving and dist > 2.5 else bp - at)
		if face.length_squared() > 0.01:
			n.h = lerp_angle(n.h, _hd(face), 1.0 - exp(-9.0 * k))
		var lift := 0.0
		var pw := _w3(at.x, lift, at.y)
		n.global_position = pw
		if n.rotation.y != n.h:
			n.rotation.y = n.h
		n.anim(moving, k, step / maxf(k, 0.0001) * 0.9)
	for i in range(_kicks.size() - 1, -1, -1):
		var kk: Array = _kicks[i]
		kk[1] = float(kk[1]) - k
		if not is_instance_valid(kk[0]) or float(kk[1]) <= 0.0:
			_kicks.remove_at(i)
			continue
		kk[0]._fr.position = Vector3(kk[0]._fr.position.x, 0.24, 0.42)
	for i in range(_hops.size() - 1, -1, -1):
		var hh: Array = _hops[i]
		hh[1] = float(hh[1]) - k
		if float(hh[1]) <= 0.0:
			if is_instance_valid(hh[0]["n"]):
				hh[0]["n"].hop()
			_hops.remove_at(i)
	for i in range(_dives.size() - 1, -1, -1):
		var dv: Array = _dives[i]
		dv[2] = float(dv[2]) - k
		var n2 = dv[0]["n"]
		if not is_instance_valid(n2):
			_dives.remove_at(i)
			continue
		if float(dv[2]) <= 0.0:
			n2.inner.rotation.z = 0.0
			_dives.remove_at(i)
			continue
		n2.inner.rotation.z = lerpf(n2.inner.rotation.z, float(dv[1]), 1.0 - exp(-14.0 * k))
	if ref != null and is_instance_valid(ref["n"]):
		ref["n"].tick_bark(k)
	for e in players:
		if is_instance_valid(e["n"]):
			e["n"].tick_bark(k)

func _show_ball() -> void:
	if ball == null or not is_instance_valid(ball):
		return
	var was: Vector3 = ball.global_position
	if _fly == null and holder != null:
		var n = holder["n"]
		var f := Vector2(sin(n.h), cos(n.h))                    # (in the world)
		var fu: Vector2 = Vector2(f.dot(campo.EU), f.dot(campo.EV))
		bp = (holder["uv"] as Vector2) + fu * (0.38 if hands else 0.5)
		by = 1.0 if hands else BALL_R
	var now := _w3(bp.x, by, bp.y)
	ball.global_position = now
	var m: Vector3 = now - was
	m.y = 0.0
	if m.length() > 0.001 and m.length() < 3.0 and not hands:
		ball.rotate(Vector3.UP.cross(m).normalized(), m.length() / BALL_R)

# ---------------- the plays ----------------
func _run_beats(k: float) -> void:
	if _fly != null:
		_fly["t"] = float(_fly["t"]) + k
		var q: float = clampf(float(_fly["t"]) / maxf(0.01, float(_fly["dur"])), 0.0, 1.0)
		var a: Vector3 = _fly["a"]
		var b: Vector3 = _fly["b"]
		var p3 := a.lerp(b, q)
		p3.y += float(_fly["peak"]) * 4.0 * q * (1.0 - q)
		bp = Vector2(p3.x, p3.z)
		by = maxf(BALL_R, p3.y)
		if q >= 1.0:
			_fly = null
	if _beat == null:
		if _beats.is_empty():
			if film:
				return
			_think()
			if _beats.is_empty():
				return
		var nb: Dictionary = _beats.pop_front()
		nb["t"] = 0.0
		_beat = nb
		_start(nb)
		if not is_same(_beat, nb):               # (it started something else: the next highlight, the final whistle)
			return
	var b: Dictionary = _beat
	b["t"] = float(b["t"]) + k
	if _beat_tick(b, k) and is_same(_beat, b):
		_beat = null

func _kick_to(b: Vector3, speed: float, peak: float) -> float:
	var a := Vector3(bp.x, by, bp.y)
	var dur: float = clampf(Vector2(b.x - a.x, b.z - a.z).length() / speed, 0.35, 2.6)
	_fly = {"a": a, "b": b, "t": 0.0, "dur": dur, "peak": peak}
	if holder != null:
		_kicks.append([holder["n"], 0.22])
	holder = null
	hands = false
	return dur

## who a pass is for: someone of the same side further up (or the nearest of the other side, for one that goes astray)
func _role(role: String, from) -> Variant:
	var t: int = from["team"] if from != null else poss
	var d := _dir(t)
	var mates: Array = _team(t).filter(func(e): return not is_same(e, from) and int(e["i"]) != 0)
	match role:
		"wing":                                  # (the wide one on the ball's side: number 8 stands at +22 u for side 0)
			var side: float = signf(bp.x) if absf(bp.x) > 3.0 else (1.0 if randf() < 0.5 else -1.0)
			var w = _who(t, 8 if side * d > 0.0 else 5)
			return w if not is_same(w, from) else _who(t, 5 if side * d > 0.0 else 8)
		"striker":
			var s = _who(t, 9 + randi() % 2)
			return s if not is_same(s, from) else _who(t, 19 - int(s["i"]))
		"mid":
			var m = _who(t, 6 + randi() % 2)
			return m if not is_same(m, from) else _who(t, 13 - int(m["i"]))
		"foe":
			var best = null
			var bd := 1e9
			for e in _team(1 - t):
				var dd: float = (e["uv"] as Vector2).distance_squared_to(bp + Vector2(0.0, d * 8.0))
				if int(e["i"]) != 0 and dd < bd:
					bd = dd
					best = e
			return best
	var ahead: Array = mates.filter(func(e): return d * ((_slot(e) as Vector2).y - bp.y) > -3.0 and (_slot(e) as Vector2).distance_to(bp) < 34.0)
	if ahead.is_empty():
		ahead = mates
	return ahead.pick_random()

func _start(b: Dictionary) -> void:
	match String(b["k"]):
		"dribble":
			if holder == null:
				b["dur"] = 0.0
				return
			var to: Vector2 = _clamp_pitch(b["to"] if b.has("to") else bp + Vector2(0.0, _dir(int(holder["team"])) * 5.0))
			if b.has("v"):                       # (as long as it takes at that speed)
				b["dur"] = clampf((holder["uv"] as Vector2).distance_to(to) / float(b["v"]), 0.5, 3.0)
			holder["run"] = to
			holder["rs"] = clampf((holder["uv"] as Vector2).distance_to(to) / maxf(0.2, float(b["dur"])), 1.5, RUN)
			b["who"] = holder
		"pass", "cross":
			var from = holder
			var recv = b["recv"] if b["recv"] is Dictionary else _role(String(b["recv"]), from)
			if recv == null:
				b["done"] = true
				return
			var d := _dir(int(recv["team"]))
			var land: Vector2
			if b.has("at"):
				land = b["at"]
			else:
				land = _slot(recv) + Vector2(0.0, d * float(b.get("lead", 3.0)))
			land = _clamp_pitch(land)
			var high: float = 1.75 if String(b["k"]) == "cross" else BALL_R
			var dist: float = bp.distance_to(land)
			var peak: float = float(b.get("peak", 0.0 if dist < 24.0 else 2.2 + dist * 0.06))
			var dur := _kick_to(Vector3(land.x, high, land.y), PASS_V if String(b["k"]) == "pass" else 17.0, peak)
			recv["run"] = land
			recv["rs"] = clampf((recv["uv"] as Vector2).distance_to(land) / maxf(0.3, dur - 0.05), 2.0, RUN)
			b["recv"] = recv
			b["land"] = land
			passes += 1
			if String(b["k"]) == "cross":
				_hops.append([recv, maxf(0.0, dur - 0.42)])
			if int(recv["team"]) != poss and not film:
				poss = int(recv["team"])
		"shot":
			_shoot(b)
		"kick":
			var to3: Vector3 = b["to"]
			_kick_to(to3, float(b.get("v", 12.0)), float(b.get("peak", 0.0)))
		"do":
			(b["f"] as Callable).call()
			b["done"] = true
		"kickoff":
			_kickoff_walk(int(b["team"]))

func _beat_tick(b: Dictionary, k: float) -> bool:
	if b.get("done", false):
		return true
	match String(b["k"]):
		"dribble":
			if float(b["t"]) >= float(b["dur"]):
				var w = b.get("who")
				if w != null:
					w["run"] = null
				return true
			return false
		"pass":
			var recv = b["recv"]
			if _fly != null:
				return false
			if recv["run"] == null or (recv["uv"] as Vector2).distance_to(bp) > 1.1:
				recv["run"] = bp                     # (the ball came before them: they go and get it)
				recv["rs"] = RUN
				if float(b["t"]) < 6.0:
					return false
			recv["run"] = null
			holder = recv
			hands = false
			poss = int(recv["team"])
			return true
		"cross":
			if _fly != null:
				return false
			b["recv"]["run"] = null
			return true                              # (in the air at head height: the header is the next beat)
		"shot":
			if _fly != null:
				return false
			_shot_landed(b)
			return true
		"kick":
			return _fly == null
		"wait":
			return float(b["t"]) >= float(b["dur"])
		"kickoff":
			var all_in := true
			for e in players:
				if e["run"] != null and (e["uv"] as Vector2).distance_to(e["run"]) > 0.6:
					all_in = false
			if all_in or float(b["t"]) > 7.0:
				_kickoff_now(int(b["team"]))
				return true
			return false
		"collect":
			var e = b["who"]
			e["run"] = bp
			e["rs"] = RUN * 0.85
			if (e["uv"] as Vector2).distance_to(bp) < 0.9 and _fly == null:
				e["run"] = null
				holder = e
				hands = false
				poss = int(e["team"])
				return true
			return float(b["t"]) > 8.0
	return true

## nobody told what to do: the one on the ball decides (the side's own play, when no match is being filmed)
func _think() -> void:
	if holder == null:
		var best = null
		var bd := 1e9
		for e in players:
			var dd: float = (e["uv"] as Vector2).distance_squared_to(bp)
			if dd < bd:
				bd = dd
				best = e
		if best != null:
			_beats = [{"k": "collect", "who": best}]
		return
	var t: int = holder["team"]
	var d := _dir(t)
	var togo: float = absf(_goal_v(t) - bp.y)
	if int(holder["i"]) == 0:                    # the keeper: a long one up to the middle
		_beats = [{"k": "wait", "dur": 1.3}, {"k": "pass", "recv": "mid", "lead": 6.0, "peak": 7.0}]
		return
	var roll := randf()
	if togo < 21.0 and roll < 0.5:
		_beats = _finish(holder, "tiro", _ambient_res())
	elif togo < 34.0 and absf(bp.x) > 13.0 and roll < 0.6:
		_beats = _finish(holder, "centro", _ambient_res())
	elif togo < 38.0 and roll < 0.2:
		_beats = _finish(holder, "pase", _ambient_res())
	else:
		var fwd := bp + Vector2(randf_range(-4.0, 4.0), d * randf_range(3.0, 8.0))
		_beats = [{"k": "dribble", "to": fwd, "dur": randf_range(0.6, 1.5)},
			{"k": "pass", "recv": "foe" if randf() < 0.2 else "ahead", "lead": 2.5}]

func _ambient_res() -> String:
	var r := randf()
	return "goal" if r < 0.16 else ("save" if r < 0.58 else ("wide" if r < 0.9 else "post"))

## how a move ends, from whoever has the ball: [beats]
func _finish(e, kind: String, res: String) -> Array:
	var t: int = e["team"]
	var d := _dir(t)
	var gv := _goal_v(t)
	var out: Array = []
	match kind:
		"centro":
			var side: float = signf(bp.x) if absf(bp.x) > 2.0 else 1.0
			out.append({"k": "do", "f": _runs_in.bind(t)})
			out.append({"k": "dribble", "to": Vector2(side * 27.0, gv - d * 5.5), "v": 6.8, "dur": 1.2})
			out.append({"k": "do", "f": _cam.bind("corner", side)})
			out.append({"k": "cross", "recv": "striker", "at": Vector2(-side * randf_range(0.0, 2.6), gv - d * randf_range(7.5, 10.0)), "peak": 3.4})
			out.append({"k": "do", "f": _cam.bind("goal", -side)})
			out.append({"k": "shot", "res": res, "head": true})
		"pase":
			out.append({"k": "do", "f": _runs_in.bind(t)})
			out.append({"k": "dribble", "to": bp + Vector2(0.0, d * 3.0), "dur": 0.6})
			out.append({"k": "pass", "recv": "striker", "at": Vector2(randf_range(-6.0, 6.0), gv - d * randf_range(10.0, 13.0)), "peak": 0.0})
			out.append({"k": "do", "f": _cam.bind("goal", 1.0 if randf() < 0.5 else -1.0)})
			out.append({"k": "dribble", "to": Vector2(bp.x * 0.5, gv - d * 9.0), "dur": 0.45})
			out.append({"k": "shot", "res": res, "head": false})
		_:                                       # "tiro": from the edge of the box
			out.append({"k": "dribble", "to": Vector2(clampf(bp.x * 0.6, -12.0, 12.0), gv - d * randf_range(17.0, 20.0)), "v": 6.8, "dur": 0.9})
			out.append({"k": "do", "f": _cam.bind("goal", 1.0 if randf() < 0.5 else -1.0)})
			out.append({"k": "shot", "res": res, "head": false})
	return out

## the two up front make their runs into the box (a cross, a ball through)
func _runs_in(t: int) -> void:
	var d := _dir(t)
	var gv := _goal_v(t)
	for i in [9, 10]:
		var e = _who(t, i)
		if e != null and not is_same(e, holder):
			e["run"] = Vector2((-3.5 if i == 9 else 3.5) * d + randf_range(-1.5, 1.5), gv - d * randf_range(10.0, 13.0))
			e["rs"] = RUN

func _shoot(b: Dictionary) -> void:
	var t: int = poss
	var shooter = holder
	if shooter == null:                          # (a header: whoever went up for it)
		var best := 1e9
		for e in _team(t):
			var dd: float = (e["uv"] as Vector2).distance_squared_to(bp)
			if dd < best:
				best = dd
				shooter = e
	b["who"] = shooter
	var d := _dir(t)
	var gv := _goal_v(t)
	var keeper = _who(1 - t, 0)
	var res: String = b["res"]
	var side: float = 1.0 if randf() < 0.5 else -1.0
	var to: Vector3
	match res:
		"goal":
			to = Vector3(side * randf_range(1.0, 3.1), randf_range(0.3, 2.1), gv + d * 0.9)
		"save":
			var ku: float = clampf((keeper["uv"] as Vector2).x + side * randf_range(0.5, 2.2), -3.2, 3.2)
			to = Vector3(ku, randf_range(0.6, 1.5), gv - d * 1.3)
		"wide":
			to = Vector3(side * randf_range(4.6, 7.8), randf_range(0.4, 2.9), gv + d * 1.0)
		_:
			to = Vector3(side * 3.62, randf_range(0.7, 2.2), gv)
	var dur := _kick_to(to, SHOT_V * (0.7 if b.get("head", false) else 1.0), 0.8 if not b.get("head", false) else 0.3)
	# the keeper: the wrong way for a goal (or too late), to it for a save
	if keeper != null:
		var dive_to: float = to.x if res == "save" else (-side * 2.2 if randf() < 0.7 else side * 1.4)
		keeper["run"] = Vector2(clampf(dive_to, -3.3, 3.3), gv - d * 1.3)
		keeper["rs"] = clampf(absf(dive_to - (keeper["uv"] as Vector2).x) / maxf(0.2, dur * 0.8), 2.0, 9.0)
		if absf(dive_to - (keeper["uv"] as Vector2).x) > 1.1 or res == "goal":
			var kn = keeper["n"]
			var sdir: Vector2 = campo.EU * signf(dive_to - (keeper["uv"] as Vector2).x)
			var lx := Vector2(cos(kn.h), -sin(kn.h))             # (the figure's own right, in the world)
			_dives.append([keeper, -signf(sdir.dot(lx)) * 1.2, 1.5])
	b["keeper"] = keeper
	if film:
		_shout("futbol_uy", 1)

## the ball is where the shot went
func _shot_landed(b: Dictionary) -> void:
	var t: int = poss
	var d := _dir(t)
	var gv := _goal_v(t)
	var keeper = b.get("keeper")
	for e in players:                            # (the runs of the move are over)
		e["run"] = null
	var after: Array = []
	match String(b["res"]):
		"goal":
			score[t] += 1
			goals_seen += 1
			if film:                                 # (the scoreboard with the goal in it, at once)
				_show_board()
			after.append({"k": "kick", "to": Vector3(bp.x, BALL_R, gv + d * 1.6), "v": 4.0, "peak": 0.0})
			after.append({"k": "do", "f": _goal_party.bind(t, b.get("who"))})
			after.append({"k": "wait", "dur": 2.8})
			if film:
				after.append({"k": "do", "f": _cam.bind("crowd", t)})
				after.append({"k": "wait", "dur": 2.3})
			else:
				after.append({"k": "kickoff", "team": 1 - t})
			Sfx.noise(1.3, -12.0)
		"save":
			if keeper != null:
				holder = keeper
				hands = true
				poss = 1 - t
			after.append({"k": "wait", "dur": 1.4})
			_shout("futbol_uy", 2)
		"wide":
			after.append({"k": "kick", "to": Vector3(bp.x * 1.3, BALL_R, gv + d * 6.0), "v": 8.0, "peak": 0.0})
			after.append({"k": "wait", "dur": 1.0})
			after.append({"k": "do", "f": _goal_kick.bind(1 - t)})
			_shout("futbol_uy", 2)
		_:
			after.append({"k": "kick", "to": Vector3(signf(bp.x) * 8.0, BALL_R, gv - d * 8.0), "v": 10.0, "peak": 0.6})
			after.append({"k": "wait", "dur": 0.4})
			_shout("futbol_uy", 2)
	if film:
		after.append({"k": "do", "f": _next_hl})
	_beats = after + _beats

func _goal_party(t: int, scorer) -> void:
	var figs: Array = []
	if scorer != null:
		scorer["run"] = _clamp_pitch(Vector2(-29.0, (scorer["uv"] as Vector2).y - _dir(t) * 6.0))
		scorer["rs"] = RUN * 0.8
		figs.append(scorer["n"])
		scorer["n"].bark(Loc.t("futbol_golazo").pick_random(), 2.6)
		var mates: Array = _team(t).filter(func(e): return not is_same(e, scorer) and int(e["i"]) != 0)
		mates.sort_custom(func(a, b): return (a["uv"] as Vector2).distance_squared_to(scorer["uv"]) < (b["uv"] as Vector2).distance_squared_to(scorer["uv"]))
		for e in mates.slice(0, 3):
			e["run"] = scorer["run"] + Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5))
			e["rs"] = RUN * 0.75
			figs.append(e["n"])
		if film:
			_cam("man", scorer)
	_shout("futbol_gol" if t == 0 else "futbol_gol_contra", 4)
	if film and G.escenas != null:
		var cheer: Array = figs.duplicate()
		if t == 0:                               # (the stand is Madridejos's: up on their feet for theirs only)
			cheer += fans.slice(0, 10)
		_cheered = cheer
		G.escenas.cheer(cheer)
	else:
		for f in figs:
			f.hop()
		for n in fans.slice(0, 5):
			if t == 0 and is_instance_valid(n):
				n.hop()

func _calm_party() -> void:
	if G.escenas != null and not _cheered.is_empty():
		G.escenas.calm(_cheered)
		G.escenas.cheer([])
	_cheered = []

func _goal_kick(t: int) -> void:
	var k = _who(t, 0)
	holder = k
	hands = false
	poss = t
	_fly = null
	bp = Vector2(0.0, -_dir(t) * (float(campo.HALF_L) - 5.5))
	if k != null:
		k["uv"] = bp + Vector2(0.0, -_dir(t) * 0.6)       # (behind the ball, on his own goal's side)

## everybody back to their own half, the ball on the spot
func _kickoff_walk(t: int) -> void:
	holder = null
	_fly = null
	for e in players:
		e["run"] = _kick_spot(e, t)
		e["rs"] = JOG + 0.8
	_calm_party()

func _kick_spot(e, t: int) -> Vector2:
	var d := _dir(int(e["team"]))
	var base: Vector2 = FORM[int(e["i"])] * d
	if int(e["i"]) >= 9:
		base.y = -d * (1.2 if int(e["team"]) == t else 9.6)
		if int(e["team"]) == t and int(e["i"]) == 9:
			base = Vector2(0.4, -d * 0.6)
	return base

func _kickoff_now(t: int) -> void:
	poss = t
	_fly = null
	bp = Vector2.ZERO
	by = BALL_R
	for e in players:
		e["uv"] = _kick_spot(e, t)
		e["run"] = null
	if ref != null:
		ref["uv"] = Vector2(-6.0, 3.0)
	holder = _who(t, 9)
	hands = false
	_beats = [{"k": "wait", "dur": 0.8}, {"k": "pass", "recv": _who(t, 6 + randi() % 2), "lead": 0.0}]
	_beat = null

func _shout(key: String, many: int) -> void:
	var pool = Loc.t(key)
	if not (pool is Array) or fans.is_empty():
		return
	var pp: Vector2 = G.player.p
	var near: Array = fans.filter(func(n): return is_instance_valid(n) and not n.is_barking() and (n.p.distance_to(pp) < 60.0 or film))
	near.shuffle()
	for n in near.slice(0, many):
		n.bark(String(pool.pick_random()), randf_range(2.2, 3.2))

# ---------------- a match filmed ----------------
## the match bet on (apuestas.gd): its score decided before, the highlights made to fit it, `then` at the end (after
## the black)
func play_film(rival_name: String, goals: Array, then: Callable) -> void:
	rival = rival_name
	film = true
	_on_end = then
	score = [0, 0]
	_goals = [int(goals[0]), int(goals[1])]
	_hls = _plan(goals)
	_hint(true)
	G.escenas.hold()
	G.escenas.play([], null)                     # (bars down, hands off; the camera is this script's: no shots)
	minute = 0
	_kickoff_now(0)
	_beats = [{"k": "do", "f": _whistle.bind(1)}, {"k": "wait", "dur": 2.4}, {"k": "do", "f": _next_hl}]
	_cam("wide")
	_show_board()
	G.escenas.fade(0.0, 0.6)

## goals: [Madridejos's, the visitors'] -> the highlights, in the order of the minutes they come at
static func plan_for(goals: Array) -> Array:
	var list: Array = []
	for t in range(2):
		for i in range(int(goals[t])):
			list.append({"team": t, "res": "goal"})
	var misses: int = clampi(5 - list.size(), 1, 3)
	for i in range(misses):
		list.append({"team": randi() % 2, "res": ["save", "save", "wide", "post"].pick_random()})
	list.shuffle()
	var mins: Array = []
	for i in range(list.size()):
		mins.append(randi_range(3, 90))
	mins.sort()
	for i in range(list.size()):
		list[i]["min"] = mins[i]
		list[i]["kind"] = ["centro", "tiro", "pase"].pick_random()
	return list

func _plan(goals: Array) -> Array:
	return plan_for(goals)

func _next_hl() -> void:
	if not film:
		return
	_calm_party()
	if _hls.is_empty():
		_final()
		return
	var h: Dictionary = _hls.pop_front()
	_dip = true
	_beats = []
	_beat = null
	var gen := _gen
	G.escenas.fade(1.0, 0.25, func():
		if not film or gen != _gen:
			return
		_setup_hl(h)
		_dip = false
		G.escenas.fade(0.0, 0.3))

## a highlight: the ball with a midfielder of the side going forward, everybody where they would be, then the move
func _setup_hl(h: Dictionary) -> void:
	minute = int(h["min"])
	var t: int = h["team"]
	var d := _dir(t)
	poss = t
	_fly = null
	var kind: String = h["kind"]
	var start := Vector2(randf_range(-12.0, 12.0), d * randf_range(2.0, 12.0))      # (in their half: the build-up's end)
	bp = start
	by = BALL_R
	var m = _who(t, 6 + randi() % 2)
	holder = m
	hands = false
	_place_all()
	m["uv"] = start - Vector2(0.0, d * 0.5)
	_anchor = bp
	var b: Array = [{"k": "dribble", "to": start + Vector2(randf_range(-3.0, 3.0), d * 5.0), "dur": 1.0}]
	match kind:
		"centro":
			b.append({"k": "pass", "recv": "wing", "lead": 6.0})
		"tiro":
			b.append({"k": "pass", "recv": "striker", "lead": 4.0})
		_:
			b.append({"k": "pass", "recv": "mid", "lead": 5.0})
	b.append({"k": "do", "f": _end_buildup.bind(kind, String(h["res"]))})
	_beats = b
	_beat = null
	_cam("side")
	_show_board()

func _end_buildup(kind: String, res: String) -> void:
	if holder == null:
		return
	_beats = _finish(holder, kind, res) + _beats

func _final() -> void:
	minute = 90
	_show_board(true)
	_whistle(3)
	_cam("wide")
	holder = null
	_fly = null
	var w: int = 0 if score[0] > score[1] else 1
	var figs: Array = []
	for e in players:
		e["run"] = null
		if int(e["team"]) == w:
			figs.append(e["n"])
		else:
			e["n"].neck.rotation.x = 0.35       # (heads down)
	if w == 0:
		figs += fans.slice(0, 12)
	_cheered = figs
	G.escenas.cheer(figs)
	_shout("futbol_gol" if w == 0 else "futbol_gol_contra", 5)
	_beats = [{"k": "wait", "dur": 3.6}, {"k": "do", "f": _film_over}]
	_beat = null

## Straight to the result (the user, 5 Dec 2026: "Hace falta un botón para saltarse la cinemática de los partidos de
## fútbol e ir directamente al resultado"): the action button, on a pad, keys or a finger; the final whistle and the
## scoreboard as they come at the end, then El Cuartos and his money as ever. True if it did something.
func skip() -> bool:
	if not film or _dip:
		return false
	_gen += 1
	if _hls.is_empty() and minute >= 90:         # (the final whistle already: on to El Cuartos)
		_film_over()
		return true
	_hls = []
	_beats = []
	_beat = null
	_fly = null
	holder = null
	_dip = true
	G.escenas.fade(1.0, 0.25, func():
		if not film:
			return
		_dip = false
		score = _goals.duplicate()
		_calm_party()
		_place_all()
		_final()
		G.escenas.fade(0.0, 0.3))
	return true

func _hint(on: bool) -> void:
	if on and (_skip_hint == null or not is_instance_valid(_skip_hint)) and G.hud != null:
		_skip_hint = RichTextLabel.new()
		_skip_hint.bbcode_enabled = true
		_skip_hint.fit_content = true
		_skip_hint.scroll_active = false
		_skip_hint.autowrap_mode = TextServer.AUTOWRAP_OFF
		_skip_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_skip_hint.add_theme_font_override("normal_font", MenuS.paint_font())
		_skip_hint.add_theme_font_size_override("normal_font_size", 22)
		_skip_hint.add_theme_color_override("default_color", Color("f4efe2"))
		_skip_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		_skip_hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		_skip_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_skip_hint.offset_right = -36.0
		_skip_hint.offset_bottom = -110.0
		G.hud.play_ui.add_child(_skip_hint)
	if _skip_hint != null and is_instance_valid(_skip_hint):
		_skip_hint.text = Loc.t("futbol_skip")
		_skip_hint.visible = on and not Touch.on     # (on a phone: the button itself says it)
		if not on:
			_skip_hint.queue_free()
			_skip_hint = null

func _film_over() -> void:
	_hint(false)
	_dip = true
	G.escenas.fade(1.0, 0.6, func():
		_calm_party()
		for e in players:
			if is_instance_valid(e["n"]):
				e["n"].neck.rotation.x = 0.0
		film = false
		_dip = false
		if _board != null and is_instance_valid(_board):
			_board.visible = false
		_kickoff_now(randi() % 2)
		var cb = _on_end
		_on_end = null
		if cb != null:
			(cb as Callable).call())

func _whistle(times: int) -> void:
	for i in range(times):
		G.get_tree().create_timer(0.32 * i / maxf(1.0, float(G.escenas.speed) if G.escenas != null else 1.0)).timeout.connect(func():
			Sfx.beep(2650.0, 0.22 if i < times - 1 else 0.55, 0, -15.0))

# ---------------- the camera (a match filmed) ----------------
func _cam(mode: String, arg = null) -> void:
	if not film:
		return
	_cam_mode = mode
	_cam_arg = arg
	_cam_gv = _goal_v(poss)                      # (the goal of the side going forward now: kept, a save turns `poss` round)
	_anchor = bp
	var want := _cam_want()
	G.cam_pos = want[0]
	G.cam_look = want[1]
	G.cam_fixed = want
	if G.cam != null:
		G.cam.position = want[0]
		if (want[0] as Vector3).distance_to(want[1]) > 0.1:
			G.cam.look_at(want[1])

func _cam_want() -> Array:
	var ball3 := _w3(bp.x, by, bp.y)
	var sv: float = signf(_cam_gv)
	match _cam_mode:
		"wide":
			return [_w3(34.0, 15.0, -6.0), _w3(-8.0, 0.0, 2.0)]
		"goal":
			var su: float = float(_cam_arg) if _cam_arg != null else 1.0
			return [_w3(su * 1.6, 2.3, _cam_gv + sv * 9.5), ball3]
		"corner":
			var side: float = float(_cam_arg) if _cam_arg != null else 1.0
			return [_w3(side * 31.6, 1.8, _cam_gv - sv * 1.4), _w3(side * 7.0, 1.4, _cam_gv - sv * 9.0)]
		"man":
			var e = _cam_arg
			if e != null and is_instance_valid(e["n"]):
				var at: Vector2 = e["uv"]
				var to := Vector2(-29.0, at.y) - at
				var f: Vector2 = to.normalized() if to.length() > 0.5 else Vector2(-1.0, 0.0)
				return [_w3(at.x + f.x * 4.6 + f.y * 1.2, 1.75, at.y + f.y * 4.6 - f.x * 1.2), _w3(at.x, 1.3, at.y)]
		"crowd":
			var cv: float = host.SPOT.y if host != null else -18.0
			return [_w3(-27.2, 2.6, cv + 7.5), _w3(-35.0, 2.3, cv - 1.0)]
	# "side": from the east touchline, the stand behind the play
	return [_w3(clampf(_anchor.x + 22.0, 6.0, 40.0), 7.5, _anchor.y + 2.0), _w3(_anchor.x - 3.0, 0.8, _anchor.y)]

func _direct(k: float) -> void:
	_anchor = _anchor.lerp(bp, 1.0 - exp(-2.6 * k))
	G.cam_fixed = _cam_want()
