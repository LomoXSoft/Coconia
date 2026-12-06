extends RefCounted
## Xandro and underground street races (Carreras Callejeras): unlocked when you finish your first taxi shift with Koke.
##   - Xandro stands by Talleres Xandro (Carretera de Madridejos a Villacañas), dressed in cholo plaid over white sleeves,
##     baggy dark trousers, goatee & moustache, sunglasses and white flat cap.
##   - If you don't visit him within 4 in-game hours after finishing Koke's job, he rings you on the phone.
##   - Entry fee: 100 €. Prizes: 1st 500 €, 2nd 200 €, 3rd 100 €. 8 Seta Panda cars of distinct colours, at night (auto
##     22:30). If you bring your own Seta Panda (< 25 m), 0 % commission; if Xandro lends you one, -10 % commission.
##   - Mission mode (until you finish top 3 once): always "Circuito de las Rondas" (2 laps); free retries until podium.
##   - Daily minigame afterwards: once per in-game day for 100 € (lose fee if 4th+), rotating between 3 Madridejos routes.

const Chara = preload("res://scripts/chara.gd")
const CarS = preload("res://scripts/car.gd")
const Parts = preload("res://scripts/parts.gd")
const MenuS = preload("res://scripts/menu.gd")

const LOOK := {
	"top": Chara.CHOLO_CAMISA, "shirt": 0x2b3152, "skin": 0xe6b48a, "hair": 0x241c18, "hair_style": 33,
	"brows": 1, "eyes": 0, "eye_color": 0x2a1c14, "face": 8, "barba3": 1, "glasses": 5,
	"hat": "beisbol", "hat_color": 0xf2f2ee, "shoe_type": 5, "shoes": 0xf4f4f2,
	"build": 1.24, "scale": 1.03,
}

const CALL_AFTER_H := 4.0
const ENTRY_FEE := 100
const PRIZES := [500, 200, 100]
const LOAN_COMMISSION := 0.10
const OUT_OF_CAR := 10.0
const NIGHT_HOUR := 22.5
const CP_RADIUS := 14.0
const COUNTDOWN_S := 3.2

const CAR_COLORS := [0xe6c229, 0x6fb7e6, 0xef7f1a, 0x3b5fa8, 0xf4f4f0, 0xef8fa9, 0x26262b, 0x8d99ae]
const STORY_PC := 5             # the first race won: a main mission's Puntos Cívicos
## The rivals (the user, 5 Dec 2026: "Mejorar IA coches Xandro. Demasiado fácil ganarles + se chocan con el tráfico y
## hacen cuellos de botella todo el rato"). The route is closed to the town's traffic while the race lasts
## (_close_route); each rival brakes for the bends ahead by how sharp they are (get_route "vlim"), goes round what is
## slower in its way on whichever side is free, and keeps a line of its own across the road (AI_LANES); and its car has
## a little more in it than yours (AI_BOOST: a Panda tops at 25 m/s and its pull fades near it, so they could never
## quite keep up), more still when you lead by a lot, a little less when it is far ahead of you.
const AI_PACES := [1.04, 1.02, 1.0, 0.99, 0.97, 0.955, 0.94]      # each one's skill: its top speed, and its bends (as the root)
const AI_LANES := [-1.5, 1.5, -0.5, 0.5, -2.2, 2.2, 0.0]          # where across the road each keeps, nothing in the way (m)
const AI_BOOST := 1.07          # their cars' speed_boost (car.gd)
const AI_BOOST_MAX := 1.12      # ...you a long way ahead of it
const AI_BOOST_MIN := 0.97      # ...it a long way ahead of you
const A_LAT := 11.0             # m/s²: the grip a rival of skill 1.0 takes a bend at (v = sqrt(a r)). TO TUNE
const A_BRAKE := 7.0            # m/s²: how hard it brakes before one (v² = vc² + 2 a d). TO TUNE
const CORNER_W := 14.0          # m either side of a point that a bend is measured over
const AHEAD := 26.0             # m ahead a rival looks for something in its way (more at speed)
const MY_HALF := 0.95           # half a Panda's width, and a little

const ROUTES := [
	{"id": "rondas", "name_key": "xandro_route_0", "laps": 1, "closed": true,          # (one lap: the first race, the story's -- the user, 28 Nov 2026: "Dos vueltas es demasiado")
		"anchors": [Vector2(560.0, -350.0), Vector2(150.0, -250.0), Vector2(66.0, -526.0)]},
	{"id": "avenidas", "name_key": "xandro_route_1", "laps": 1, "closed": true,
		"anchors": [Vector2(740.0, 180.0), Vector2(140.0, 80.0), Vector2(66.0, -526.0)]},
	{"id": "ferial", "name_key": "xandro_route_2", "laps": 1, "closed": false,
		"anchors": [Vector2(850.0, 260.0), Vector2(350.0, 510.0), Vector2(185.0, 520.0)]},
]

var G
var n                              # Xandro NPC
var gar_pos := Vector2(377.19, -597.72)
var gar_out := Vector2(-0.6693, -0.743)
var gar_right := Vector2(0.743, -0.6693)
var _start_ne := -1                # Graph node toward Abox-Oil / Antigua Madrid-Cádiz
var _start_sw := -1                # Graph node toward Errejota / Reyes Católicos
var _start_proj := Vector2(371.9, -603.7)
var _start_u := Vector2(0.78, -0.62)
var _start_h := 0.0
var _road_adj: Dictionary = {}     # Cached wide asphalt graph (width >= 6.5 m)
var _route_cache: Dictionary = {}  # route_idx -> built route Dictionary

var _t := 0.0
var _rung := false
var _chat_i := 0

# Active race state
var _player_car = null
var _loan_car = null
var _rivals: Array = []            # [{car, pace, lane, wp, stuck_t, stuck_p, progress, col}]
var _tractor = null                # Slow tractor cameo on the road without ITV
var _tractor_wp := 0
var _route: Dictionary = {}        # Active route data
var _checkpoints: Array = []       # Expanded per-lap checkpoints: Array[Vector2]
var _cp_path_idx: Array = []       # Matching path index (with lap offset) per checkpoint
var _cp_i := 0
var _out_t := 0.0
var _cd_t := 0.0
var _cd_last := 4
var _revving := false
var _race_t := 0.0
var _was_muted := false
var _was_max_cars := 12
var _closed_on := false            # the route closed to the town's traffic by us (_close_route)
var _was_closed: Dictionary = {}   # ...and what was closed before (sabotaje.gd's lorry)
var _closed_keys: Dictionary = {}  # ...and what we closed
var _movers: Array = []            # this tick: what moves on the road (the racers first, _n_racers of them)
var _n_racers := 0
var _parked_at: Dictionary = {}    # route point index -> the parked cars on the stretch that ends there (race start)
var _win := PackedFloat32Array()   # one rival's look ahead: [ahead, across, half width, speed along] per thing
var _cp_cur: MeshInstance3D
var _cp_next: MeshInstance3D
var _hud_slot: Control
var _hud_box: PanelContainer
var _hud_pos: Label
var _hud_lap: Label
var _hud_time: Label
var _hud_banner: Label
var _minimap_t := 0.0
# Co-op multiplayer race state
var _coop_race := false
var _coop_race_id := 0
var _coop_humans: Array = []
var _coop_human_cars: Dictionary = {}   # peer_id -> Car
var _coop_prog: Dictionary = {}         # peer_id -> float progress
var _coop_finishes: Dictionary = {}     # peer_id -> {name, time, pos}
var _local_cp: Dictionary = {}          # slot_num -> next checkpoint index
var _local_done: Dictionary = {}        # slot_num -> bool finished
var _coop_ai_targets: Array = []        # [[pos3, rot3, progress], ...]
var _coop_ai_tx := 0.0
var _coop_prog_tx := 0.0

func setup(game) -> void:
	G = game
	var gar = _find_garage()
	var spot: Vector2
	if gar != null:
		gar_pos = gar.mouth
		gar_out = gar.out.normalized()
		gar_right = gar.right.normalized()
		spot = gar.mouth + gar_out * 4.2 - gar_right * 5.2
	else:
		spot = gar_pos + gar_out * 4.2 - gar_right * 5.2
	_init_start_road()
	n = G._make_npc("xandro", LOOK.duplicate(), "adult_m", spot)
	n.still = true
	n.h = atan2(gar_out.x, gar_out.y)
	n.sync()
	place_npc()

func _find_garage():
	for g in G.garages:
		if g.id == "xandro":
			return g
	return null

func _init_start_road() -> void:
	var best_seg = null
	var best_d := 1e9
	var best_q := gar_pos
	for s in MapData.segs:
		if not MapData.drivable(s) or s.hw * 2.0 < 6.5:
			continue
		var q: Vector2 = MapData.seg_point(s, gar_pos)
		var d: float = q.distance_to(gar_pos)
		if d < best_d:
			best_d = d
			best_seg = s
			best_q = q
	if best_seg != null:
		_start_proj = best_q
		# Orient _start_u NE (increasing x toward Abox-Oil / Antigua Madrid-Cádiz)
		if best_seg.b.x >= best_seg.a.x:
			_start_ne = best_seg.nb
			_start_sw = best_seg.na
			_start_u = (best_seg.b - best_seg.a).normalized()
		else:
			_start_ne = best_seg.na
			_start_sw = best_seg.nb
			_start_u = (best_seg.a - best_seg.b).normalized()
		_start_h = atan2(_start_u.x, _start_u.y)

func now_h() -> float:
	return float(G.day_n) * 24.0 + float(G.clock)

func unlocked() -> bool:
	if G == null:
		return false
	if bool(G.get("coop")):
		return true
	if G.chavisca:
		return false
	return G.stats.has("koke_ok") or G.stats.has("koke_done_h") or called() or met()      # (Koke's story run passed: koke.gd; koke_done_h, a game saved before 28 Nov 2026)

func met() -> bool:
	return bool(G.stats.get("xandro_intro", false))

func called() -> bool:
	return bool(G.stats.get("xandro_called", false))

func mission_won() -> bool:
	if bool(G.get("coop")):
		return true
	return bool(G.stats.get("xandro_won", false))

func available() -> bool:
	if bool(G.get("coop")):
		return unlocked() and not running()
	return unlocked() and not running() and (not mission_won() or int(G.stats.get("xandro_dia", -1)) != int(G.day_n))

func running() -> bool:
	return G.trabajos != null and G.trabajos.active() and G.trabajos.kind() == "xandro"

func current_route_idx() -> int:
	if not mission_won():
		return 0
	return posmod(int(G.stats.get("xandro_route", 0)), ROUTES.size())

func place_npc() -> void:
	if n == null or not is_instance_valid(n):
		return
	var show := unlocked()
	n.away = not show
	n.visible = show

func restore() -> void:
	abort()
	_rung = false
	if G.stats.has("koke_ok") and not G.stats.has("koke_done_h"):
		G.stats["koke_done_h"] = now_h()
	place_npc()

## Called from koke.gd when a taxi shift finishes
func on_koke_done() -> void:
	if G == null or G.chavisca:
		return
	if not G.stats.has("koke_done_h"):
		G.stats["koke_done_h"] = now_h()
	place_npc()

func givers(free_hands: bool) -> Array:
	if free_hands and available() and n != null and is_instance_valid(n) and not n.away:
		return [n]
	return []

# ---------------- 4-hour phone call ----------------
func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = 1.0
	if G == null or G.chavisca:
		return
	if unlocked():
		if not G.stats.has("koke_done_h"):
			G.stats["koke_done_h"] = now_h()
		if n != null and is_instance_valid(n) and n.away and not running():
			place_npc()
	if unlocked() and not met() and not called() and not _rung and (G.phase == "free" or (G.phase == "play" and not G.in_mission())) and G.dlg == null:
		if now_h() >= float(G.stats["koke_done_h"]) + CALL_AFTER_H:
			_rung = true
			G.llamadas.ring({
				"npc": "xandro",
				"lines": "xandro_call",
				"plain": true,
				"free_hands": true,
				"valid": func(): return not met() and unlocked(),
				"after": _on_call_done,
			})

func _on_call_done() -> void:
	if G == null:
		return
	G.stats["xandro_called"] = true
	G.folk.meet("xandro")
	G.hud.toast(Loc.t("t_xandro_call"), 6.5)
	Sfx.jingle([392, 523, 659], 0.08)
	G._show_step()                               # ("Ve a ver a Xandro": game.gd _story_visit)

# ---------------- NPC interaction ----------------
func find_player_seta():
	if G.in_car != null and is_instance_valid(G.in_car) and String(G.in_car.kind) == "panda" and G.in_car != _loan_car:
		return G.in_car
	var pp: Vector2 = G.player.p
	var np: Vector2 = n.p if n != null and is_instance_valid(n) else pp
	var best = null
	var bd := 25.0
	for c in G.cars:
		if not is_instance_valid(c) or c == _loan_car or String(c.kind) != "panda":
			continue
		var d: float = minf(c.p.distance_to(pp), c.p.distance_to(np))
		if d < bd:
			bd = d
			best = c
	return best

func entry_fee() -> int:
	if bool(G.get("coop")) and G.get("coop_mgr") != null and bool(G.coop_mgr.cfg.get("free_money", true)):
		return 0
	if not mission_won() and bool(G.stats.get("xandro_paid", false)):
		return 0
	return ENTRY_FEE

func prize_for(pos: int, rented: bool) -> Dictionary:
	if pos < 1 or pos > PRIZES.size():
		return {"gross": 0, "commission": 0, "net": 0}
	var gross: int = int(PRIZES[pos - 1])
	var comm: int = int(round(float(gross) * LOAN_COMMISSION)) if rented else 0
	return {"gross": gross, "commission": comm, "net": gross - comm}

func talk(who) -> bool:
	if who == null or who.id != "xandro" or not unlocked():
		return false
	if running():
		G.say(who.shown_name(), Loc.t("xandro_busy"), who.voice)
		return true
	if bool(G.get("coop")):
		open_coop_menu()
		return true
	if mission_won() and int(G.stats.get("xandro_dia", -1)) == int(G.day_n):
		var pool: Array = Loc.t("xandro_done_today")
		G.say(who.shown_name(), pool[_chat_i % pool.size()], who.voice)
		_chat_i += 1
		return true
	if not G.trabajos._free():
		G.say(who.shown_name(), Loc.t("xandro_other_job"), who.voice)
		return true
	var own_car = find_player_seta()
	var rented: bool = own_car == null
	var fee: int = entry_fee()
	var r_idx: int = current_route_idx()
	var route_name: String = Loc.t(String(ROUTES[r_idx]["name_key"]))
	var first_time: bool = not met()
	var prev: String = G.phase if G.phase != "talking" else "play"
	if first_time:
		G.folk.meet("xandro")
		G.stats["xandro_intro"] = true
		G.say(who.shown_name(), Loc.t("xandro_intro"), who.voice, func():
			_offer_choice(who, own_car, rented, fee, r_idx, route_name, true, prev))
	else:
		var note: String = Loc.t("xandro_loan_note") if rented else Loc.t("xandro_own_note")
		var key: String = "xandro_daily" if mission_won() else "xandro_retry"
		var lines: Array = (Loc.t(key) as Array).map(func(l):
			return String(l).replace("{ruta}", route_name).replace("{nota}", note))
		G.say(who.shown_name(), lines, who.voice, func():
			_offer_choice(who, own_car, rented, fee, r_idx, route_name, false, prev))
	return true

func _offer_choice(who, own_car, rented: bool, fee: int, r_idx: int, route_name: String, first_time: bool, prev: String) -> void:
	if fee > 0 and G.money < fee:
		G.say(who.shown_name(), Loc.t("xandro_poor") % fee, who.voice)
		return
	var q_key: String = "xandro_q_daily" if mission_won() else ("xandro_q_retry" if fee == 0 else "xandro_q_mission")
	var q_text: String = String(Loc.t(q_key)).replace("{ruta}", route_name)
	var yes_lbl: String = Loc.t("xandro_opt_yes_free") if fee == 0 else (Loc.t("xandro_opt_yes_paid") % fee)
	G.ask(who, who.shown_name(), q_text, [
		[yes_lbl, func():
			G.phase = prev
			if fee > 0:
				G.money -= fee
				G._refresh_counts()
			if not mission_won():
				G.stats["xandro_paid"] = true
			else:
				G.stats["xandro_dia"] = int(G.day_n)
			_start_sequence(r_idx, own_car, rented)],
		[Loc.t("xandro_opt_no"), func():
			G.phase = prev
			if not first_time:
				G.say(who.shown_name(), Loc.t("xandro_decline"), who.voice)],
	])

# ---------------- Graph routing on MapData ----------------
func _ensure_graph() -> void:
	if not _road_adj.is_empty():
		return
	for s in MapData.segs:
		if not MapData.drivable(s) or s.hw * 2.0 < 6.5:
			continue
		var h: String = String(s.road.get("h", ""))
		if h in ["motorway", "motorway_link", "footway", "path", "pedestrian", "cycleway", "steps"]:
			continue
		var d: float = s.a.distance_to(s.b)
		if not _road_adj.has(s.na):
			_road_adj[s.na] = []
		if not _road_adj.has(s.nb):
			_road_adj[s.nb] = []
		_road_adj[s.na].append([s.nb, d, s.hw])
		_road_adj[s.nb].append([s.na, d, s.hw])

func _nearest_graph_node(p: Vector2) -> int:
	_ensure_graph()
	var best := -1
	var bd := 1e12
	for node_id in _road_adj:
		var d: float = (MapData.nodes[node_id] as Vector2).distance_squared_to(p)
		if d < bd:
			bd = d
			best = int(node_id)
	return best

func _shortest_path(src: int, dst: int, forbid_a := -1, forbid_b := -1) -> Array:
	if src < 0 or dst < 0:
		return []
	if src == dst:
		return [src]
	var dist := {src: 0.0}
	var prev := {}
	var heap: Array = [[0.0, src]]
	while not heap.is_empty():
		var top: Array = heap[0]
		var last: Array = heap.pop_back()
		if not heap.is_empty():
			heap[0] = last
			var i := 0
			var sz := heap.size()
			while true:
				var l := i * 2 + 1
				var r := l + 1
				var sm := i
				if l < sz and float(heap[l][0]) < float(heap[sm][0]):
					sm = l
				if r < sz and float(heap[r][0]) < float(heap[sm][0]):
					sm = r
				if sm == i:
					break
				var tmp: Array = heap[i]; heap[i] = heap[sm]; heap[sm] = tmp
				i = sm
		var c: float = float(top[0])
		var u: int = int(top[1])
		if c > float(dist.get(u, 1e18)):
			continue
		if u == dst:
			break
		for edge in _road_adj.get(u, []):
			var v: int = int(edge[0])
			if forbid_a >= 0 and ((u == forbid_a and v == forbid_b) or (u == forbid_b and v == forbid_a)):
				continue
			var mul: float = 0.9 if float(edge[2]) >= 4.5 else 1.0
			var nc: float = c + float(edge[1]) * mul
			if nc < float(dist.get(v, 1e18)):
				dist[v] = nc
				prev[v] = u
				heap.append([nc, v])
				var j := heap.size() - 1
				while j > 0:
					var par := (j - 1) >> 1
					if float(heap[par][0]) <= float(heap[j][0]):
						break
					var tmp2: Array = heap[par]; heap[par] = heap[j]; heap[j] = tmp2
					j = par
	if not prev.has(dst):
		return []
	var out: Array = [dst]
	var cur := dst
	while cur != src:
		cur = int(prev[cur])
		out.append(cur)
	out.reverse()
	return out

func get_route(r_idx: int) -> Dictionary:
	r_idx = posmod(r_idx, ROUTES.size())
	if _route_cache.has(r_idx):
		return _route_cache[r_idx]
	_ensure_graph()
	var def: Dictionary = ROUTES[r_idx]
	var anchors: Array = def["anchors"]
	var node_chain: Array = [_start_ne]
	for a in anchors:
		node_chain.append(_nearest_graph_node(a as Vector2))
	if bool(def["closed"]):
		node_chain.append(_start_sw)
	var start_hw := 3.5
	var s0 = MapData.seg_between(_start_sw, _start_ne) if _start_sw >= 0 and _start_ne >= 0 else null
	if s0 != null:
		start_hw = MapData.fitted_hw(s0)
	var raw_pts: Array = [_start_proj]
	var raw_hw: Array = [start_hw]               # (the half width of the stretch that ends at each point)
	var ids := PackedInt32Array()                # the junctions it goes through, in order (_close_route)
	for k in range(node_chain.size() - 1):
		var sub := _shortest_path(int(node_chain[k]), int(node_chain[k + 1]), _start_ne if bool(def["closed"]) else -1, _start_sw if bool(def["closed"]) else -1)
		for idx in sub:
			if ids.is_empty() or ids[ids.size() - 1] != int(idx):
				ids.append(int(idx))
			var q: Vector2 = MapData.nodes[idx]
			if raw_pts.is_empty() or (raw_pts[-1] as Vector2).distance_to(q) > 2.0:
				raw_pts.append(q)
				var hw_q := start_hw
				if ids.size() >= 2:
					var sq = MapData.seg_between(ids[ids.size() - 2], ids[ids.size() - 1])
					hw_q = MapData.fitted_hw(sq) if sq != null else 3.5
				raw_hw.append(hw_q)
	if bool(def["closed"]):
		if (raw_pts[-1] as Vector2).distance_to(_start_proj) > 4.0:
			raw_pts.append(_start_proj)
			raw_hw.append(start_hw)
	# Subdivide long straight legs (~22 m max) for smooth AI lookahead and minimap display
	var dense: Array = []
	var dense_hw := PackedFloat32Array()
	for k in range(raw_pts.size()):
		var a: Vector2 = raw_pts[k]
		dense.append(a)
		dense_hw.append(float(raw_hw[k]))
		if k + 1 < raw_pts.size():
			var b: Vector2 = raw_pts[k + 1]
			var d: float = a.distance_to(b)
			var steps := int(floor(d / 22.0))
			for s in range(1, steps):
				dense.append(a.lerp(b, float(s) / float(steps)))
				dense_hw.append(float(raw_hw[k + 1]))
	var cum := PackedFloat32Array([0.0])
	var total := 0.0
	for k in range(1, dense.size()):
		total += (dense[k] as Vector2).distance_to(dense[k - 1] as Vector2)
		cum.append(total)
	# What each point lets a rival of skill 1.0 go at: a bend's speed by how sharp it is over CORNER_W either side
	# (a corner of the streets as a curve of radius r: v = sqrt(A_LAT r)), then from the end backwards what braking at
	# A_BRAKE allows before the bends to come (v² = vc² + 2 a d). (The points are 2 to 44 m apart: by metres, not by
	# points.)
	var n_d := dense.size()
	var vlim := PackedFloat32Array()
	vlim.resize(n_d)
	for k in range(n_d):
		var v := 40.0
		if k > 0 and k < n_d - 1:
			var din: Vector2 = (dense[k] as Vector2) - _along(dense, cum, cum[k] - CORNER_W)
			var dout: Vector2 = _along(dense, cum, cum[k] + CORNER_W) - (dense[k] as Vector2)
			if din.length() > 0.5 and dout.length() > 0.5:
				var th: float = absf(din.angle_to(dout))
				if th > 0.05:
					v = sqrt(A_LAT * maxf(6.0, CORNER_W / tan(minf(th, 2.9) / 2.0)))
		vlim[k] = minf(v, 40.0)
	for k in range(n_d - 2, -1, -1):
		vlim[k] = minf(vlim[k], sqrt(vlim[k + 1] * vlim[k + 1] + 2.0 * A_BRAKE * (cum[k + 1] - cum[k])))
	# Build evenly spaced checkpoints + key corner checkpoints along 1 lap
	var base_cps: Array = []
	var base_cp_idx: Array = []
	var last_cp_d := 0.0
	var last_dir: Vector2 = _start_u
	for k in range(2, dense.size() - 1):
		var d_here: float = cum[k]
		var seg_d: float = d_here - last_cp_d
		var dir_here := ((dense[k] as Vector2) - (dense[k - 1] as Vector2)).normalized()
		var turn := last_dir.dot(dir_here)
		if seg_d >= 115.0 or (seg_d >= 55.0 and turn < 0.72):
			base_cps.append(dense[k])
			base_cp_idx.append(k)
			last_cp_d = d_here
			last_dir = dir_here
	base_cps.append(dense[-1])
	base_cp_idx.append(dense.size() - 1)
	var data := {
		"idx": r_idx,
		"id": def["id"],
		"name_key": def["name_key"],
		"laps": int(def["laps"]),
		"closed": bool(def["closed"]),
		"pts": PackedVector2Array(dense),
		"cum": cum,
		"lap_len": total,
		"base_cps": base_cps,
		"base_cp_idx": base_cp_idx,
		"nodes": ids,
		"hw": dense_hw,
		"vlim": vlim,
	}
	_route_cache[r_idx] = data
	return data

## the point `s` metres along a line of points whose running lengths are `cum`
static func _along(pts: Array, cum: PackedFloat32Array, s: float) -> Vector2:
	var n := cum.size()
	if s <= 0.0:
		return pts[0]
	if s >= cum[n - 1]:
		return pts[n - 1]
	var i: int = clampi(cum.bsearch(s), 1, n - 1)
	var t: float = (s - cum[i - 1]) / maxf(0.001, cum[i] - cum[i - 1])
	return (pts[i - 1] as Vector2).lerp(pts[i], t)

# ---------------- The route closed, and what is on it ----------------
## The race's streets closed to the town's traffic while it lasts (traffic.gd closed: no car comes out on them or turns
## into them, and one left on them goes when nobody sees it), as the delivery lorry's are (sabotaje.gd _close_route), and
## no neighbour out driving at all (max_cars 0): they ran into them and made bottlenecks. The neighbours' cars still out
## go now, behind the black (the autopilot's and one on a job stay). Police chases are police.gd's, not the traffic's.
func _close_route() -> void:
	var T = G.traffic
	if T == null:
		return
	var keys := {}
	var ids: PackedInt32Array = _route.get("nodes", PackedInt32Array())
	for i in range(ids.size() - 1):
		keys[T.closed_key(ids[i], ids[i + 1])] = true
	if _start_sw >= 0 and _start_ne >= 0:
		keys[T.closed_key(_start_sw, _start_ne)] = true      # (the grid's own straight)
	if not _closed_on:
		_was_closed = T.closed
		_was_max_cars = T.max_cars
	T.closed = keys
	_closed_keys = keys
	_closed_on = true
	T.max_cars = 0
	for k in range(T.list.size() - 1, -1, -1):
		var te: Dictionary = T.list[k]
		if te.get("auto", false) or te.has("job"):
			continue
		var tc = te.get("car")
		T.list.remove_at(k)
		if tc != null and is_instance_valid(tc):
			tc.queue_free()
	var seen: Array = []                         # the rivals and the tractor, for the town's cars to see (traffic.gd _gather)
	for r in _rivals:
		seen.append(r["car"])
	if _tractor != null:
		seen.append(_tractor)
	T.extra = seen
	_find_parked()

func _open_route() -> void:
	var T = G.traffic
	if T == null:
		return
	if _closed_on:
		T.max_cars = _was_max_cars
		if is_same(T.closed, _closed_keys):      # (unless something else has closed or opened streets since)
			T.closed = _was_closed
	_closed_on = false
	_closed_keys = {}
	_was_closed = {}
	T.extra = []
	_parked_at.clear()
	_movers.clear()

## The cars parked on the route, by the stretch they are on (the one ending at point k): a rival only looks at those of
## the stretches just ahead of it. Worked out once, at the start (they do not move unless knocked).
func _find_parked() -> void:
	_parked_at.clear()
	var pts: PackedVector2Array = _route["pts"]
	var cell := 24.0
	var grid := {}
	for k in range(pts.size()):
		var key := Vector2i(int(floor(pts[k].x / cell)), int(floor(pts[k].y / cell)))
		if not grid.has(key):
			grid[key] = []
		grid[key].append(k)
	var racers: Array = [_player_car, _loan_car, _tractor] + _coop_human_cars.values()
	for r in _rivals:
		racers.append(r["car"])
	for c in G.cars:
		if not is_instance_valid(c) or c in racers or not c.visible:
			continue
		var cp: Vector2 = c.p
		var gx := int(floor(cp.x / cell))
		var gy := int(floor(cp.y / cell))
		var best := 81.0                         # (within 9 m of the line)
		var at := -1
		for ax in range(gx - 1, gx + 2):
			for ay in range(gy - 1, gy + 2):
				for k in grid.get(Vector2i(ax, ay), []):
					for j in [k, k + 1]:         # the stretches into and out of that point
						if j < 1 or j >= pts.size():
							continue
						var q: Vector2 = Geometry2D.get_closest_point_to_segment(cp, pts[j - 1], pts[j])
						var d2: float = q.distance_squared_to(cp)
						if d2 < best:
							best = d2
							at = j
		if at >= 0:
			if not _parked_at.has(at):
				_parked_at[at] = []
			_parked_at[at].append(c)

## what moves on the road this tick: the racers first (you, the other players, the rivals), then the tractor, the police
## and any car of the town's still about
func _gather_movers() -> void:
	_movers.clear()
	if _player_car != null and is_instance_valid(_player_car):
		_movers.append(_player_car)
	for hc in _coop_human_cars.values():
		if hc != _player_car and is_instance_valid(hc):
			_movers.append(hc)
	for r in _rivals:
		if is_instance_valid(r["car"]):
			_movers.append(r["car"])
	_n_racers = _movers.size()
	if _tractor != null and is_instance_valid(_tractor):
		_movers.append(_tractor)
	for e in G.police.cops:
		if is_instance_valid(e["car"]):
			_movers.append(e["car"])
	if G.traffic != null:
		for e in G.traffic.list:
			if is_instance_valid(e["car"]) and e["car"].visible:
				_movers.append(e["car"])

## one thing on the road, as a rival sees it: how far ahead along its stretch, how far across the road, how wide, how fast
## along it -- if it is near enough to matter (into _win)
func _see(o, c, a_pt: Vector2, dir: Vector2, perp: Vector2, look: float) -> void:
	var op: Vector2 = o.p
	var rel: Vector2 = op - c.p
	if rel.length_squared() > (look + 6.0) * (look + 6.0):
		return
	var ah: float = rel.dot(dir)
	if ah < -5.0 or ah > look:
		return
	var ol: float = (op - a_pt).dot(perp)
	if absf(ol) > 9.0:
		return
	_win.append(ah)
	_win.append(ol)
	_win.append(float(o.spec["wid"]) * 0.5 + 0.1)
	_win.append((o.vel as Vector2).dot(dir))

## is that line across the road free of anything slower than `spd`, from just behind to a little past `upto`?
func _lane_free(cand: float, upto: float, spd: float) -> bool:
	for j in range(0, _win.size(), 4):
		var ah: float = _win[j]
		if ah < -4.0 or ah > upto + 10.0:
			continue
		if absf(_win[j + 1] - cand) < _win[j + 2] + MY_HALF + 0.1 and _win[j + 3] < spd + 1.0:
			return false
	return true

## a rival's own entry (both kinds of race)
func _new_rival(rc, col: int, i: int, slot_pos: Vector2, look: Dictionary, voice: String, grid_lat: float) -> Dictionary:
	rc.speed_boost = AI_BOOST
	return {
		"car": rc,
		"col": col,
		"pace": float(AI_PACES[i % AI_PACES.size()]),
		"lane0": float(AI_LANES[i % AI_LANES.size()]),
		"lat": grid_lat,
		"dodge": 0.0,
		"dodge_t": 0.0,
		"boost": AI_BOOST,
		"wp": 1,
		"lap": 0,
		"stuck_t": 0.0,
		"stuck_p": slot_pos,
		"progress": 0.0,
		"look": look,
		"voice": voice,
	}

# ---------------- Race lifecycle ----------------
## Yes to a race: to black, the night and the grid set up behind it. The story's race (not won yet) has Xandro's rules
## first (_briefing); a day's race goes straight to the countdown. The user, 28 Nov 2026: "De aceptar la misión de
## Xandro a empezar la carrera pasa todo muy rápido. Estaría bien un fundido a negro".
func _start_sequence(r_idx: int, own_car, rented: bool) -> void:
	var brief: bool = not mission_won()
	var E = G.escenas
	E.hold()
	E.fade(1.0, 0.5, func():
		if G.clock >= 5.0 and G.clock < 21.5:
			G.set_time(NIGHT_HOUR)
		_begin_race(r_idx, own_car, rented, brief)
		if brief and running():
			_briefing()
		else:
			E.fade(0.0, 0.5, func(): G.cine_lock = false))

## The story's race, on black: everybody out of the cars and stood at the line before Xandro, then his rules with the
## camera on its own -- the whole grid, him, a pan along the racers' faces, the beacons of light while he says not to
## miss one, him from below, the grid from the air (the user, 28 Nov 2026: "que Xandro explique las normas de la
## carrera a los corredores con cámara cinemática y paneos de cámara (un enfoque a los puntos de luz cuando explique
## no saltarse los puntos de control)"). Black again, and into the cars for the countdown (_after_briefing).
var _x_was := {}                   # where Xandro stood before a scene took him (_xandro_home)
func _briefing() -> void:
	var E = G.escenas
	var u: Vector2 = _start_u
	var r := Vector2(-u.y, u.x)
	var o: Vector2 = _start_proj
	if G.in_car != null:
		G.in_car.set_speed(Vector2.ZERO)
		G._exit_car()
	var face_x: float = atan2(u.x, u.y)
	var spots: Array = []                        # two rows of four at the line, facing him
	for row in range(2):
		for k in range(4):
			spots.append(o - u * (1.2 + 1.5 * row) + r * (-3.0 + 2.0 * k))
	G.player.p = spots[2]
	G.player.h = face_x
	G.player.sync()
	var j := 0
	for i in range(spots.size()):
		if i == 2 or j >= _rivals.size():
			continue
		var rv: Dictionary = _rivals[j]
		j += 1
		if is_instance_valid(rv["car"]):
			rv["car"].seat({}, 0)                # (out of the car for the talk)
		E.extra(rv["look"], String(rv["voice"]), spots[i], face_x)
	var xp: Vector2 = o + u * 3.2
	_xandro_to(xp, atan2(-u.x, -u.y))
	if _hud_slot != null and is_instance_valid(_hud_slot):
		_hud_slot.visible = false                # (the race's board, after his talk)
	if _hud_banner != null and is_instance_valid(_hud_banner):
		_hud_banner.visible = false              # (the countdown's 3, after it too: it pops again then)
	var at3 := func(p2: Vector2, hh: float) -> Vector3:
		return Vector3(p2.x, MapData.foot(p2) + hh, p2.y)
	var cp0: Vector2 = _checkpoints[0] if not _checkpoints.is_empty() else o + u * 60.0
	var cdir: Vector2 = (cp0 - o).normalized() if cp0.distance_to(o) > 1.0 else u
	var cside := Vector2(-cdir.y, cdir.x)
	var shots: Array = [
		[at3.call(o + u * 13.0 + r * 7.0, 5.0), at3.call(o + u * 11.0 + r * 4.5, 4.2), at3.call(o - u * 4.0, 1.0), at3.call(o - u * 1.0, 1.2), 6.0],
		[at3.call(o - u * 0.2 + r * 1.6, 1.75), at3.call(o + u * 0.4 + r * 1.0, 1.7), at3.call(xp, 1.55), at3.call(xp, 1.55), 5.0],
		[at3.call(o + u * 1.2 - r * 4.5, 1.6), at3.call(o + u * 1.2 + r * 4.5, 1.6), at3.call(o - u * 1.6 - r * 3.5, 1.35), at3.call(o - u * 1.6 + r * 3.5, 1.35), 6.0],
		[at3.call(cp0 - cdir * 16.0 + cside * 4.0, 1.2), at3.call(cp0 - cdir * 11.0 + cside * 2.5, 1.8), at3.call(cp0, 2.0), at3.call(cp0, 16.0), 5.0],
		[at3.call(xp - u * 2.4 - r * 1.4, 0.9), at3.call(xp - u * 2.8 - r * 0.8, 1.0), at3.call(xp, 1.7), at3.call(xp, 1.75), 4.0],
		[at3.call(o + u * 8.0 + r * 3.0, 12.0), at3.call(o - u * 6.0 + r * 10.0, 22.0), at3.call(o - u * 6.0, 0.5), at3.call(o - u * 10.0, 0.5), 6.0],
	]
	E.fade(0.0, 0.6)
	E.talk(n.shown_name(), Loc.t("xandro_brief"), n.voice, shots, func():
		E.fade(1.0, 0.5, _after_briefing))

## on black after his rules: the racers back at their wheels, you at yours, him back at his door; then the countdown
func _after_briefing() -> void:
	var E = G.escenas
	E.end()
	G.cine_lock = true                           # (still black)
	for rv in _rivals:
		if is_instance_valid(rv["car"]):
			rv["car"].seat(rv["look"], 0)
	_xandro_home()
	if _hud_slot != null and is_instance_valid(_hud_slot):
		_hud_slot.visible = true
	if _player_car != null and is_instance_valid(_player_car):
		if G.in_car != _player_car:
			G._enter_car(_player_car)
		G.cam_yaw = _player_car.h
	if running():
		G.side["stage"] = "countdown"
		_cd_t = COUNTDOWN_S
		_cd_last = 4
		G.hud.show_card(Loc.t("xandro_story_title"), Loc.t(String(_route["name_key"])))
		run_show()
	E.fade(0.0, 0.6, func(): G.cine_lock = false)

## Xandro taken somewhere for a scene, standing still there; and back where he was
func _xandro_to(at: Vector2, h: float) -> void:
	if n == null or not is_instance_valid(n):
		return
	if _x_was.is_empty():
		_x_was = {"p": n.p, "h": n.h, "still": n.still, "home": n.home}
	n.p = at
	n.home = at
	n.h = h
	n.still = true
	n.sync()

func _xandro_home() -> void:
	if _x_was.is_empty() or n == null or not is_instance_valid(n):
		_x_was = {}
		return
	n.p = _x_was["p"]
	n.home = _x_was["home"]
	n.h = _x_was["h"]
	n.still = _x_was["still"]
	n.sync()
	_x_was = {}

func _begin_race(r_idx: int, own_car, rented: bool, brief := false) -> void:
	abort(true)
	_route = get_route(r_idx)
	var laps: int = int(_route["laps"])
	var pts: PackedVector2Array = _route["pts"]
	var n_pts := pts.size()
	_checkpoints.clear()
	_cp_path_idx.clear()
	for lap in range(laps):
		for j in range((_route["base_cps"] as Array).size()):
			_checkpoints.append(_route["base_cps"][j])
			_cp_path_idx.append(int(_route["base_cp_idx"][j]) + lap * (n_pts - 1))
	_cp_i = 0
	_out_t = 0.0
	_cd_t = COUNTDOWN_S
	_cd_last = 4
	_revving = false
	_race_t = 0.0

	# Police off; the route closed to the town's traffic once the grid is set (_close_route, below)
	_was_muted = G.police.muted
	if G.police.chasing or G.police.heat > 0.0:
		G.police.reset()
	G.police.muted = true

	# Grid geometry: 2x4 behind start line along Talleres Xandro straight
	var rightv := Vector2(-_start_u.y, _start_u.x)
	var colors := CAR_COLORS.duplicate()
	var grid_slots: Array = []
	for slot_i in range(8):
		var row := slot_i / 2
		var col_sg := -1.0 if (slot_i % 2) == 0 else 1.0
		var pos: Vector2 = _start_proj - _start_u * (6.0 + float(row) * 6.5) + rightv * col_sg * 1.75
		grid_slots.append(pos)

	# Player Seta Panda (slot 7 = 8th on the grid)
	var p_pos: Vector2 = grid_slots[7]
	if rented or own_car == null or not is_instance_valid(own_car):
		_loan_car = CarS.new()
		G.add_child(_loan_car)
		_loan_car.setup("panda", int(colors[7]), p_pos, _start_h)
		G.cars.append(_loan_car)
		_player_car = _loan_car
	else:
		_loan_car = null
		_player_car = own_car
		_player_car.doze(false)
		_player_car.place(p_pos, _start_h)
	_player_car.unbreakable = true
	_player_car.repair()
	_player_car.set_speed(Vector2.ZERO)
	_player_car.set_lights(true, true)
	if G.in_car != _player_car:
		G._enter_car(_player_car)

	# 7 Rival Seta Pandas (slots 0..6, distinct colours)
	_rivals.clear()
	for i in range(7):
		var rc = CarS.new()
		G.add_child(rc)
		rc.setup("panda", int(colors[i]), grid_slots[i], _start_h)
		var r_voice: String = "adult_m" if i % 2 == 0 else "adult_f"
		var r_look: Dictionary = G._neighbour_look(r_voice)
		rc.seat(r_look, 0)
		rc.unbreakable = true
		rc.repair()
		rc.set_speed(Vector2.ZERO)
		rc.set_lights(true, true)
		_rivals.append(_new_rival(rc, int(colors[i]), i, grid_slots[i], r_look, r_voice, -1.75 if (i % 2) == 0 else 1.75))

	# Slow ITV-less tractor cameo along a straight stretch of the route
	_spawn_tractor_cameo(pts)
	_close_route()

	# 3D Checkpoint beacons & race HUD
	_make_beacons()
	_update_beacons()
	_make_hud()
	_update_minimap(true)

	G.side = {
		"id": "trabajo",
		"kind": "xandro",
		"stage": "briefing" if brief else "countdown",      # (the story's: Xandro's rules first, _briefing)
		"t": 0.0,
		"route": r_idx,
		"rented": rented,
		"pos": 8,
		"laps": laps,
	}
	if not brief:
		G.hud.show_card(Loc.t("faena_title_xandro" if mission_won() else "xandro_story_title"), Loc.t(String(_route["name_key"])))      # (the first race is the story's: Missions.AFTER)
	run_show()

func _spawn_tractor_cameo(pts: PackedVector2Array) -> void:
	if pts.size() < 12:
		return
	var idx := int(pts.size() * 0.58)
	idx = clampi(idx, 2, pts.size() - 3)
	var p: Vector2 = pts[idx]
	var dir: Vector2 = (pts[idx + 1] - p).normalized()
	var h: float = atan2(dir.x, dir.y)
	_tractor = CarS.new()
	G.add_child(_tractor)
	_tractor.setup("tractor", 0x3f8fd0, p + Vector2(-dir.y, dir.x) * 1.9, h)
	_tractor.seat(G._neighbour_look("old_m"), 0)
	_tractor.unbreakable = true
	_tractor.set_lights(true, false)
	_tractor_wp = idx + 1

func _make_beacons() -> void:
	_clear_beacons()
	_cp_cur = Parts.holo_beacon(Color(0.98, 0.76, 0.18, 0.54), 5.2, 34.0, 1.4)
	_cp_next = Parts.holo_beacon(Color(0.28, 0.76, 1.0, 0.28), 4.2, 24.0, 0.9)
	_cp_cur.visible = false
	_cp_next.visible = false
	G.add_child(_cp_cur)
	G.add_child(_cp_next)

func _update_beacons() -> void:
	if _cp_cur == null or not is_instance_valid(_cp_cur):
		return
	if _cp_i < _checkpoints.size():
		var p: Vector2 = _checkpoints[_cp_i]
		var is_finish := (_cp_i == _checkpoints.size() - 1)
		var mat := _cp_cur.material_override as ShaderMaterial
		var col := Color(0.28, 0.95, 0.36, 0.58) if is_finish else Color(0.98, 0.76, 0.18, 0.54)
		mat.set_shader_parameter("base_color", col)
		_cp_cur.global_position = MapData.at(p, 17.0)
		_cp_cur.visible = true
	else:
		_cp_cur.visible = false
	if _cp_i + 1 < _checkpoints.size():
		_cp_next.global_position = MapData.at(_checkpoints[_cp_i + 1], 12.0)
		_cp_next.visible = true
	else:
		_cp_next.visible = false

func _clear_beacons() -> void:
	for b in [_cp_cur, _cp_next]:
		if b != null and is_instance_valid(b):
			b.queue_free()
	_cp_cur = null
	_cp_next = null

func _make_hud() -> void:
	_clear_hud()
	if G.hud == null or G.hud.play_ui == null:
		return
	var panel: PanelContainer = G.hud._skinned("slate")
	var font := MenuS.paint_font()
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 5)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_pos = Label.new()
	_hud_pos.add_theme_font_override("font", font)
	_hud_pos.add_theme_font_size_override("font_size", 36)
	_hud_pos.add_theme_color_override("font_color", G.hud.GOLD)
	_hud_pos.add_theme_color_override("font_outline_color", Color("1a120c"))
	_hud_pos.add_theme_constant_override("outline_size", 6)
	var of_lbl := Label.new()
	of_lbl.text = "/ 8"
	of_lbl.size_flags_vertical = Control.SIZE_SHRINK_END
	of_lbl.add_theme_font_override("font", font)
	of_lbl.add_theme_font_size_override("font_size", 20)
	of_lbl.add_theme_color_override("font_color", Color("d8cbb4"))
	of_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_hud_pos)
	top.add_child(of_lbl)
	vb.add_child(top)
	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(148.0, 2.0)
	rule.color = Color(1.0, 0.96, 0.88, 0.28)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(rule)
	_hud_lap = G.hud._label(14, Color("e6dac2"))
	_hud_time = G.hud._label(18, G.hud.CREAM)
	for lb in [_hud_pos, _hud_lap, _hud_time]:
		lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(_hud_lap)
	vb.add_child(_hud_time)
	panel.add_child(vb)
	panel.rotation = deg_to_rad(-1.2)
	_hud_box = panel
	_hud_slot = G.hud._slot(G.hud.play_ui, panel, Control.SIZE_SHRINK_END, Control.SIZE_SHRINK_BEGIN, 16, 16)

	_hud_banner = Label.new()
	_hud_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_hud_banner.offset_left = -260.0
	_hud_banner.offset_right = 260.0
	_hud_banner.offset_top = 246.0
	_hud_banner.offset_bottom = 358.0
	_hud_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hud_banner.add_theme_font_override("font", font)
	_hud_banner.add_theme_font_size_override("font_size", 82)
	_hud_banner.add_theme_color_override("font_color", Color("d94a2b"))
	_hud_banner.add_theme_color_override("font_outline_color", Color("2b1b11"))
	_hud_banner.add_theme_constant_override("outline_size", 14)
	_hud_banner.add_theme_color_override("font_shadow_color", Color(0.1, 0.06, 0.03, 0.65))
	_hud_banner.add_theme_constant_override("shadow_offset_x", 4)
	_hud_banner.add_theme_constant_override("shadow_offset_y", 5)
	_hud_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	G.hud.play_ui.add_child(_hud_banner)
	_pop_banner("3", Color("d94a2b"))

func _pop_banner(txt: String, col: Color, outline := Color("2b1b11")) -> void:
	if _hud_banner == null or not is_instance_valid(_hud_banner):
		return
	_hud_banner.text = txt
	_hud_banner.modulate.a = 1.0
	_hud_banner.visible = true
	_hud_banner.add_theme_color_override("font_color", col)
	_hud_banner.add_theme_color_override("font_outline_color", outline)
	_hud_banner.pivot_offset = _hud_banner.size * 0.5
	_hud_banner.scale = Vector2(1.28, 1.28)
	var tw: Tween = _hud_banner.create_tween()
	tw.tween_property(_hud_banner, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _clear_hud() -> void:
	if _hud_slot != null and is_instance_valid(_hud_slot):
		_hud_slot.queue_free()
	if _hud_banner != null and is_instance_valid(_hud_banner):
		_hud_banner.queue_free()
	_hud_slot = null
	_hud_box = null
	_hud_banner = null
	_hud_pos = null
	_hud_lap = null
	_hud_time = null

func _update_hud(pos: int) -> void:
	if _hud_pos == null or not is_instance_valid(_hud_pos):
		return
	var ord_sfx: String = "º" if Loc.lang == "es" else ("位" if Loc.lang == "ja" else _en_ord(pos))
	_hud_pos.text = "%d%s" % [pos, ord_sfx]
	_hud_pos.add_theme_color_override("font_color", G.hud.GOLD if pos <= 3 else G.hud.CREAM)
	var laps: int = int(_route.get("laps", 1))
	var per_lap: int = maxi(1, (_route.get("base_cps", []) as Array).size())
	var cur_lap: int = clampi(_cp_i / per_lap + 1, 1, laps)
	var cp_in_lap: int = (_cp_i % per_lap) + 1
	_hud_lap.text = ("%s %d/%d · %d/%d" % [Loc.t("xandro_lap"), cur_lap, laps, cp_in_lap, per_lap]) if laps > 1 else ("%s %d/%d" % [Loc.t("xandro_cp"), mini(_cp_i + 1, _checkpoints.size()), maxi(1, _checkpoints.size())])
	var mins := int(_race_t) / 60
	var secs := fmod(_race_t, 60.0)
	_hud_time.text = "%d:%04.1f" % [mins, secs]

static func _en_ord(pos: int) -> String:
	return "st" if pos == 1 else ("nd" if pos == 2 else ("rd" if pos == 3 else "th"))

func _update_minimap(with_route := false) -> void:
	if G.hud == null:
		return
	var rcars: Array = []
	for r in _rivals:
		var c = r["car"]
		if is_instance_valid(c):
			rcars.append([c.p, Color.hex((int(r["col"]) << 8) | 0xff)])
	if _coop_race:
		var my_pid: int = G.coop_mgr.my_id if (G.get("coop_mgr") != null and G.coop_mgr.connected) else 1
		for pid in _coop_human_cars:
			if int(pid) == my_pid:
				continue
			var hc = _coop_human_cars[pid]
			if hc != null and is_instance_valid(hc):
				rcars.append([hc.p, Color("38d64d")])
	G.hud.minimap.race_cars = rcars
	G.hud.bigmap.race_cars = rcars
	if with_route:
		var rpts: PackedVector2Array = _route.get("pts", PackedVector2Array())
		G.hud.minimap.race_route = rpts
		G.hud.bigmap.race_route = rpts

func countdown_hold(c, thr: float) -> bool:
	if not running() or G.side.get("stage", "") != "countdown":
		return false
	if c == _player_car:
		if thr > 0.35:
			_revving = true
		return true
	if _coop_race and G.get("coop_local") != null and G.coop_local.active and c in _coop_human_cars.values():
		return true
	return false

func _player_progress() -> float:
	if _player_car == null or not is_instance_valid(_player_car):
		return -1.0
	if _cp_i >= _checkpoints.size():
		return 1e9
	var target_idx: int = int(_cp_path_idx[_cp_i])
	var cp_pos: Vector2 = _checkpoints[_cp_i]
	var next_d: float = _player_car.p.distance_to(cp_pos)
	return float(target_idx) * 30.0 - next_d

func _compute_pos() -> int:
	var my_prog := _player_progress()
	var pos := 1
	for r in _rivals:
		if float(r.get("progress", -1.0)) > my_prog:
			pos += 1
	if _coop_race:
		var my_pid: int = G.coop_mgr.my_id if (G.get("coop_mgr") != null and G.coop_mgr.connected) else 1
		for pid in _coop_prog:
			if int(pid) != my_pid and float(_coop_prog[pid]) > my_prog:
				pos += 1
	return pos

func _drive_ai(r: Dictionary, dt: float) -> void:
	var c = r["car"]
	if not is_instance_valid(c):
		return
	var pts: PackedVector2Array = _route["pts"]
	var n_pts := pts.size()
	var closed: bool = bool(_route["closed"])
	var laps: int = int(_route["laps"])
	var wp: int = int(r["wp"])
	var lap: int = int(r["lap"])
	# Rescue if flipped or stuck > 3 s
	if c.p.distance_to(r["stuck_p"]) < 1.2:
		r["stuck_t"] = float(r["stuck_t"]) + dt
	else:
		r["stuck_t"] = 0.0
		r["stuck_p"] = c.p
	if c.flipped() or float(r["stuck_t"]) > 3.0:
		var back_i := clampi(wp - 1, 0, n_pts - 2)
		var past: float = float(r.get("blk_s", -1.0))      # (held up behind something standing with no side free -- you on the grid, a
		if past >= 0.0 and not c.flipped():                  # broken-down car --: put past it, not back behind it again)
			var cum0: PackedFloat32Array = _route["cum"]
			for k in range(wp, n_pts - 1):
				if cum0[k] > past + 8.0:
					back_i = k
					wp = k + 1
					r["wp"] = wp
					break
			r["blk_s"] = -1.0
		var b_dir := (pts[back_i + 1] - pts[back_i]).normalized()
		var rightv := Vector2(-b_dir.y, b_dir.x)
		c.place(pts[back_i] + rightv * clampf(float(r["lane0"]), -1.8, 1.8), atan2(b_dir.x, b_dir.y))
		r["lat"] = clampf(float(r["lane0"]), -1.8, 1.8)
		c.set_speed(b_dir * 8.0)
		r["stuck_t"] = 0.0
		r["stuck_p"] = c.p
		return

	# Advance waypoint when reached, or gone past (a wide line round a corner left it behind them for good)
	while wp < n_pts - 1:
		var seg_in: Vector2 = (pts[wp] - pts[wp - 1]).normalized() if wp > 0 else (pts[1] - pts[0]).normalized()
		var d_wp: float = c.p.distance_to(pts[wp])
		if d_wp < 16.0 or (d_wp < 40.0 and (c.p - pts[wp]).dot(seg_in) > 0.0):
			wp += 1
		else:
			break
	if wp >= n_pts - 1 and c.p.distance_to(pts[n_pts - 1]) < 16.0:
		if closed and lap + 1 < laps:
			lap += 1
			wp = 1
		else:
			lap = laps
	r["wp"] = wp
	r["lap"] = lap
	var target_pt: Vector2 = pts[mini(wp, n_pts - 1)]
	r["progress"] = float(lap * (n_pts - 1) + wp) * 30.0 - c.p.distance_to(target_pt)

	if lap >= laps:
		c.drive(0.0, 0.0, true, true, dt)
		return

	# Where it is on the stretch it is driving (from point a_i to point b_i), and across the road
	var a_i := maxi(0, wp - 1)
	var b_i := mini(wp, n_pts - 1)
	var leg: Vector2 = pts[b_i] - pts[a_i]
	var dir: Vector2 = leg.normalized() if leg.length_squared() > 0.01 else Vector2(sin(c.h), cos(c.h))
	var perp := Vector2(-dir.y, dir.x)
	var cum: PackedFloat32Array = _route["cum"]
	var vlim: PackedFloat32Array = _route["vlim"]
	var s_car: float = cum[a_i] + (c.p - pts[a_i]).dot(dir)
	var my_lat: float = (c.p - pts[a_i]).dot(perp)
	var bound: float = maxf(0.3, float(_route["hw"][b_i]) - 1.05)      # (as far across as it may go, either way)
	var spd: float = c.forward_speed()
	var skill: float = float(r["pace"])

	# The catch-up: on its car's speed_boost. You far ahead, more (up to AI_BOOST_MAX); it far ahead of you, a little
	# less (down to AI_BOOST_MIN), though not in the last stretch: there it races as it is.
	var my_prog := float(r["progress"])
	var total_prog := float(laps * (n_pts - 1)) * 30.0
	var boost_to := AI_BOOST
	if _player_car != null:
		var gap: float = _player_progress() - my_prog
		if gap > 60.0:
			boost_to = lerpf(AI_BOOST, AI_BOOST_MAX, clampf((gap - 60.0) / 300.0, 0.0, 1.0))
		elif gap < -150.0 and my_prog < total_prog - 350.0:
			boost_to = lerpf(AI_BOOST, AI_BOOST_MIN, clampf((-gap - 150.0) / 300.0, 0.0, 1.0))
	r["boost"] = move_toward(float(r["boost"]), boost_to, 0.04 * dt)
	var boost: float = r["boost"]
	c.speed_boost = boost

	# The speed the road ahead allows: the bends' limits worked out with the route (get_route "vlim"), braking at
	# A_BRAKE from here; each rival's grip by its skill. (The point it aims at may be past a bend it has not reached:
	# from two points back.)
	var allow := 99.0
	for k in range(maxi(0, wp - 2), mini(n_pts, b_i + 2)):
		var d: float = cum[k] - s_car
		if d < -1.0:
			continue
		allow = minf(allow, sqrt(vlim[k] * vlim[k] + 2.0 * A_BRAKE * maxf(0.0, d - 3.0)))
	var want: float = minf(25.0 * boost * skill, allow * sqrt(skill) * (1.0 + (boost - AI_BOOST) * 0.5))

	# What is ahead: the other racers, the tractor, the police and any car of the town's still about (this tick's
	# _movers), and the cars parked on the stretches just ahead (_parked_at)
	var look: float = AHEAD + maxf(0.0, spd) * 0.5
	var a_pt: Vector2 = pts[a_i]
	_win.resize(0)
	for o in _movers:
		if o != c and is_instance_valid(o):
			_see(o, c, a_pt, dir, perp, look)
	for k in range(b_i, mini(n_pts, b_i + 3)):
		var here = _parked_at.get(k)
		if here != null:
			for o in here:
				if is_instance_valid(o):
					_see(o, c, a_pt, dir, perp, look)
	# its own line across the road, or the one it pulled out to for a while
	r["dodge_t"] = maxf(0.0, float(r["dodge_t"]) - dt)
	var target_lat: float = clampf(float(r["lane0"]), -bound, bound)
	if float(r["dodge_t"]) > 0.0:
		target_lat = clampf(float(r["dodge"]), -bound, bound)
	# the nearest thing slower than it in the line it is on or going to: round it on whichever side is free (nearer
	# where it is), or behind it at its speed if neither is
	var blk_d := INF
	var blk_v := 0.0
	var blk_lat := 0.0
	var blk_w := 0.0
	for j in range(0, _win.size(), 4):
		var ah: float = _win[j]
		if ah < 0.5 or ah >= blk_d:
			continue
		var ol: float = _win[j + 1]
		var ow: float = _win[j + 2]
		if (_win[j + 3] < spd - 0.5 or absf(_win[j + 3]) < 0.8) and (absf(ol - my_lat) < ow + MY_HALF or absf(ol - target_lat) < ow + MY_HALF):      # (slower, or standing)
			blk_d = ah
			blk_v = _win[j + 3]
			blk_lat = ol
			blk_w = ow
	if blk_d < INF:
		var pick := INF
		var c_left: float = blk_lat - blk_w - MY_HALF - 0.3
		var c_right: float = blk_lat + blk_w + MY_HALF + 0.3
		if absf(c_left) <= bound and _lane_free(c_left, blk_d, spd):
			pick = c_left
		if absf(c_right) <= bound and _lane_free(c_right, blk_d, spd) and (pick == INF or absf(c_right - my_lat) < absf(pick - my_lat)):
			pick = c_right
		if pick != INF:
			r["dodge"] = pick
			r["dodge_t"] = 2.5
			target_lat = pick
		else:
			want = minf(want, maxf(0.0, blk_v) + maxf(0.0, blk_d - 5.5) * 0.6)
			r["blk_s"] = s_car + blk_d if absf(blk_v) < 0.8 else -1.0
	else:
		r["blk_s"] = -1.0
	r["lat"] = move_toward(float(r["lat"]), target_lat, 3.0 * dt)

	# Steering: at the point ahead, on its line across the road, and kept off a racer right beside it
	var ahead_i := mini(wp + 1, n_pts - 1)
	var fwd_seg: Vector2 = (pts[ahead_i] - pts[maxi(0, wp - 1)]).normalized()
	var lane_pt: Vector2 = target_pt + Vector2(-fwd_seg.y, fwd_seg.x) * float(r["lat"])
	var avoid := Vector2.ZERO
	for j in range(_n_racers):
		var oc = _movers[j]
		if oc != c and is_instance_valid(oc):
			var delta: Vector2 = c.p - oc.p
			var dist := delta.length()
			if dist > 0.1 and dist < 5.5:
				avoid += delta / dist * (5.5 - dist) * 0.7
	var aim: Vector2 = lane_pt + avoid
	var to: Vector2 = aim - c.p
	var fwd := Vector2(sin(c.h), cos(c.h))
	var leftv2 := Vector2(cos(c.h), -sin(c.h))   # (the car's left: screen-right is (-f.y, f.x), game.gd; and a positive steer turns left, car.gd)
	var ang := atan2(leftv2.dot(to), fwd.dot(to))
	var steer := clampf(ang * 1.45, -1.0, 1.0)      # (it was -ang: they steered away from where they were going, the user's "no son capaces de llegar a casi ningún punto de control", 28 Nov 2026)

	# Throttle, a lift, or the footbrake (any negative throttle at speed is all of it, car.gd drive; the handbrake
	# only to hold it still: it breaks the back loose)
	var thr := clampf((want - spd) * 0.45, -1.0, 1.0)
	if thr > 0.0:
		c.drive(thr, steer, false, true, dt)
	elif thr > -0.3:
		c.drive(0.0, steer, false, true, dt)
	elif spd > 1.0:
		c.drive(-1.0, steer, false, true, dt)
	else:
		c.drive(0.0, steer, true, true, dt)

func _drive_tractor(dt: float) -> void:
	if _tractor == null or not is_instance_valid(_tractor):
		return
	var pts: PackedVector2Array = _route.get("pts", PackedVector2Array())
	if pts.is_empty():
		return
	if _tractor_wp >= pts.size():
		_tractor_wp = 1
	var target: Vector2 = pts[_tractor_wp]
	if _tractor.p.distance_to(target) < 12.0:
		_tractor_wp += 1
		return
	var leg: Vector2 = target - pts[maxi(0, _tractor_wp - 1)]      # (kept to the right of the road, where it was put: aiming at
	if leg.length_squared() > 0.01:                                  # the middle it went down the crown, one bottleneck more)
		var hws: PackedFloat32Array = _route.get("hw", PackedFloat32Array())
		var hw_t: float = hws[_tractor_wp] if _tractor_wp < hws.size() else 3.5
		var u: Vector2 = leg.normalized()
		target += Vector2(-u.y, u.x) * clampf(1.9, 0.0, maxf(0.0, hw_t - 1.2))
	var to: Vector2 = target - _tractor.p
	var fwd := Vector2(sin(_tractor.h), cos(_tractor.h))
	var leftv := Vector2(cos(_tractor.h), -sin(_tractor.h))     # (its left: see _drive_ai)
	var ang := atan2(leftv.dot(to), fwd.dot(to))
	var steer := clampf(ang * 1.4, -1.0, 1.0)
	var thr := clampf((7.5 - _tractor.forward_speed()) * 0.5, 0.0, 1.0)
	_tractor.drive(thr, steer, false, true, dt)

func run_tick(dt: float, _pp: Vector2) -> void:
	if not running():
		return
	if G.side.get("stage", "") in ["briefing", "over"]:      # (Xandro's rules: the grid waits, _briefing; over the line: black, _finish)
		return
	if G.side.get("stage", "") == "countdown":
		_cd_t -= dt
		var sec := int(ceil(_cd_t))
		if sec != _cd_last:
			_cd_last = sec
			if sec >= 1 and sec <= 3:
				_pop_banner(str(sec), G.hud.GOLD if sec == 1 else Color("d94a2b"))
				Sfx.beep(520.0, 0.12, 1, -12.0)
		if _cd_t <= 0.0:
			G.side["stage"] = "race"
			_pop_banner(Loc.t("xandro_go"), Color("46d85a"), Color("182914"))
			Sfx.beep(880.0, 0.28, 1, -8.0)
			if _revving and _player_car != null and is_instance_valid(_player_car):
				var fwd := Vector2(sin(_player_car.h), cos(_player_car.h))
				_player_car.set_speed(fwd * 4.5)
				G.hud.toast(Loc.t("t_xandro_launch"), 2.5)
			run_show()
		else:
			for r in _rivals:
				if is_instance_valid(r["car"]):
					r["car"].drive(0.0, 0.0, true, true, dt)
			_update_hud(8)
			return

	_race_t += dt
	if _hud_banner != null and is_instance_valid(_hud_banner) and _hud_banner.visible:
		if _race_t > 1.25:
			_hud_banner.visible = false
		elif _race_t > 0.8:
			_hud_banner.modulate.a = clampf(1.0 - (_race_t - 0.8) / 0.45, 0.0, 1.0)

	# Check player stayed in race car
	if G.in_car != _player_car or _player_car == null or not is_instance_valid(_player_car):
		_out_t += dt
		if _out_t > OUT_OF_CAR:
			if _coop_race:
				_finish_coop(8, true)
			else:
				_finish(8, true)
			return
	else:
		_out_t = 0.0

	if _coop_race:
		var is_race_host: bool = G.get("coop_mgr") == null or G.coop_mgr.is_host or not G.coop_mgr.connected
		if is_race_host:
			_gather_movers()
			for r in _rivals:
				_drive_ai(r, dt)
			_drive_tractor(dt)
			_coop_ai_tx += dt
			if _coop_ai_tx >= 0.066 and G.get("coop_mgr") != null and G.coop_mgr.connected:
				_coop_ai_tx = 0.0
				var ai_arr: Array = []
				for r in _rivals:
					var rc = r["car"]
					if is_instance_valid(rc):
						ai_arr.append([
							snappedf(rc.global_position.x, 0.01), snappedf(rc.global_position.y, 0.01), snappedf(rc.global_position.z, 0.01),
							snappedf(rc.global_rotation.x, 0.002), snappedf(rc.global_rotation.y, 0.002), snappedf(rc.global_rotation.z, 0.002),
							snappedf(float(r.get("progress", 0.0)), 0.1),
						])
				G.coop_mgr.send_event("race_ai", {"id": _coop_race_id, "r": ai_arr})
		else:
			_interp_coop_ai(dt)
		_coop_prog_tx += dt
		if _coop_prog_tx >= 0.2 and G.get("coop_mgr") != null and G.coop_mgr.connected:
			_coop_prog_tx = 0.0
			G.coop_mgr.send_event("race_prog", {"id": _coop_race_id, "p": snappedf(_player_progress(), 0.1)})
		if G.get("coop_local") != null and G.coop_local.active and not _checkpoints.is_empty():
			for ls in G.coop_local.slots:
				var snum: int = int(ls["slot"])
				if bool(_local_done.get(snum, false)):
					continue
				var lcar = _coop_human_cars.get(snum)
				if lcar == null or not is_instance_valid(lcar):
					continue
				var lcp: int = int(_local_cp.get(snum, 0))
				if lcp < _checkpoints.size():
					if lcar.p.distance_to(_checkpoints[lcp]) <= CP_RADIUS:
						lcp += 1
						_local_cp[snum] = lcp
						Sfx.beep(988.0, 0.05, 1, -16.0)
					if lcp >= _checkpoints.size():
						_local_done[snum] = true
						_coop_prog[snum] = 1e9 - _race_t
						var lnm: String = String(G.coop_mgr.local_name(snum)) if G.get("coop_mgr") != null else ("J%d" % snum)
						_coop_finishes[snum] = {"name": lnm, "time": _race_t}
						Sfx.jingle([523, 659, 784, 1047], 0.08)
						G.hud.toast("%s · %.1fs" % [lnm, _race_t], 4.0)
					else:
						_coop_prog[snum] = float(_cp_path_idx[lcp]) * 30.0 - lcar.p.distance_to(_checkpoints[lcp])
	else:
		# Drive 7 AI rivals & cameo tractor
		_gather_movers()
		for r in _rivals:
			_drive_ai(r, dt)
		_drive_tractor(dt)

	# Checkpoint progression
	if _player_car != null and is_instance_valid(_player_car) and _cp_i < _checkpoints.size():
		if _player_car.p.distance_to(_checkpoints[_cp_i]) <= CP_RADIUS:
			_cp_i += 1
			if _cp_i >= _checkpoints.size():
				var pos_done := _compute_pos()
				if _coop_race:
					_finish_coop(pos_done, false)
				else:
					_finish(pos_done, false)
				return
			Sfx.beep(988.0, 0.06, 1, -14.0)
			var per_lap: int = maxi(1, (_route.get("base_cps", []) as Array).size())
			if int(_route.get("laps", 1)) > 1 and _cp_i == per_lap:
				G.hud.toast(Loc.t("t_xandro_lap2"), 3.0)
			_update_beacons()
			run_show()

	var pos := _compute_pos()
	G.side["pos"] = pos
	_update_hud(pos)
	_minimap_t -= dt
	if _minimap_t <= 0.0:
		_minimap_t = 0.12
		_update_minimap(false)

func run_show() -> void:
	if not running():
		return
	var rname: String = Loc.t(String(_route.get("name_key", "xandro_route_0")))
	if G.side.get("stage", "") == "countdown":
		G.hud.set_objective(G._tag(), "%s · %s" % [rname, Loc.t("xandro_wait_light")])
		if _cp_i < _checkpoints.size():
			G.set_target(_checkpoints[_cp_i], false)
		return
	var cp_pos = _checkpoints[_cp_i] if _cp_i < _checkpoints.size() else null
	G.hud.set_objective(G._tag(), Loc.t("obj_xandro") % [rname, mini(_cp_i + 1, _checkpoints.size()), maxi(1, _checkpoints.size())])
	G.set_target(cp_pos, false)

## Over the line. The car is stopped at once: game.gd will not let you out of one going faster than 3 m/s, and the
## lent one was freed with you still in it -- the car gone and you invisible until you got in and out of another
## (the user, 28 Nov 2026). Then black, the podium with the first three and the neighbours cheering, the town from
## the air, black, and Xandro telling you how it went (_podium, _result_talk); what you won is paid as he finishes.
func _finish(pos: int, abandoned: bool) -> void:
	var rented: bool = bool(G.side.get("rented", false)) if G.side != null else false
	var r_idx: int = int(G.side.get("route", 0)) if G.side != null else 0
	var was_mission: bool = not mission_won()
	var pcar = _player_car
	if pcar != null and is_instance_valid(pcar):
		pcar.set_speed(Vector2.ZERO)
	if abandoned:
		_cleanup_race()
		G.hud.toast(Loc.t("t_xandro_aborted"), 5.0)
		Sfx.beep(196.0, 0.4, 2, -12.0)
		G._show_step()
		return
	var top: Array = _podium_order(pos)
	var E = G.escenas
	E.hold()
	if G.side != null:
		G.side["stage"] = "over"
	E.fade(1.0, 0.4, func():
		_cleanup_race()
		_return_player_to_garage(pcar, rented)
		G.cine_lock = true
		_podium(top, func(): _result_talk(pos, rented, r_idx, was_mission)))

## the first three: you where you came, the rivals by how far round they got
func _podium_order(pos: int) -> Array:
	var rv: Array = _rivals.filter(func(r): return is_instance_valid(r["car"]))
	rv.sort_custom(func(a, b): return float(a.get("progress", -1.0)) > float(b.get("progress", -1.0)))
	var out: Array = []
	for r in rv:
		out.append({"look": r["look"], "voice": String(r["voice"])})
	out.insert(clampi(pos - 1, 0, out.size()), {"you": true})
	return out.slice(0, 3)

## the podium before Talleres Xandro: three steps, the three on them, ten neighbours cheering, Xandro beside it; four
## shots, the last from the air (the user: "un fundido a negro y luego una pequeña cinemática con un podio con las tres
## primeras posiciones y NPCs celebrando para acabar con plano general aéreo")
func _podium(top: Array, then: Callable) -> void:
	var E = G.escenas
	var u: Vector2 = _start_u
	var r := Vector2(-u.y, u.x)
	var c: Vector2 = _start_proj + u * 2.0
	var gy: float = MapData.foot(c)
	var face: float = atan2(u.x, u.y)
	var stand := Node3D.new()
	stand.name = "xandro_podio"
	G.add_child(stand)
	E.extras.append(stand)
	var steps := [[0.0, 1.0, 0xe6b422, "1"], [-1.3, 0.7, 0xc0c4c8, "2"], [1.3, 0.45, 0xc0783a, "3"]]
	var cheering: Array = []
	for k in range(3):
		var sk: Array = steps[k]
		var at: Vector2 = c + r * float(sk[0])
		var hgt: float = float(sk[1])
		var box := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.25, hgt, 1.1)
		box.mesh = bm
		box.material_override = Parts.mat(0xf2f0ea)
		stand.add_child(box)
		box.global_position = Vector3(at.x, gy + hgt / 2.0, at.y)
		box.rotation.y = face
		var lid := MeshInstance3D.new()
		var lm := BoxMesh.new()
		lm.size = Vector3(1.27, 0.07, 1.12)
		lid.mesh = lm
		lid.material_override = Parts.mat(int(sk[2]))
		stand.add_child(lid)
		lid.global_position = Vector3(at.x, gy + hgt - 0.03, at.y)
		lid.rotation.y = face
		var num := Label3D.new()
		num.text = String(sk[3])
		num.font_size = 120
		num.pixel_size = 0.005
		num.outline_size = 18
		num.modulate = Parts.col(int(sk[2]))
		num.outline_modulate = Color("2b1b11")
		stand.add_child(num)
		num.global_position = Vector3(at.x + u.x * 0.57, gy + hgt * 0.5, at.y + u.y * 0.57)
		num.rotation.y = face
		if k >= top.size():
			continue
		var who: Dictionary = top[k]
		if bool(who.get("you", false)):
			G.player.p = at
			G.player.h = face
			G.player.sync()
			E.pin_y(G.player, gy + hgt)
			cheering.append(G.player)
		else:
			var f = E.extra(who["look"], String(who["voice"]), at, face)
			E.pin_y(f, gy + hgt)
			cheering.append(f)
	var voices := ["adult_m", "adult_f", "old_m", "adult_m", "kid", "adult_f", "old_f", "adult_m", "adult_f", "kid"]
	for i in range(voices.size()):
		var at2: Vector2 = c + u * (3.6 + (0.9 if i % 2 == 0 else 0.0)) + r * (-4.5 + float(i))
		cheering.append(E.extra(G._neighbour_look(voices[i]), voices[i], at2, atan2(-u.x, -u.y)))
	var xp: Vector2 = c + r * 3.3 + u * 0.8
	var to_c: Vector2 = c + u * 2.0 - xp
	_xandro_to(xp, atan2(to_c.x, to_c.y))
	E.cheer(cheering)
	var at3 := func(p2: Vector2, hh: float) -> Vector3:
		return Vector3(p2.x, gy + hh, p2.y)
	var shots: Array = [
		[at3.call(c + u * 8.0, 3.7), at3.call(c + u * 6.6 + r * 0.5, 3.3), at3.call(c, 1.3), at3.call(c, 1.45), 3.2],      # (over the crowd's heads)
		[at3.call(c + u * 2.6 + r * 0.8, 2.3), at3.call(c + u * 2.1 + r * 0.3, 2.4), at3.call(c, 2.4), at3.call(c, 2.45), 2.6],
		[at3.call(c + u * 1.4 - r * 5.0, 1.5), at3.call(c + u * 1.4 + r * 5.0, 1.5), at3.call(c + u * 4.0 - r * 3.5, 1.3), at3.call(c + u * 4.0 + r * 3.5, 1.3), 3.0],
		[at3.call(c + u * 6.0, 6.0), at3.call(c + u * 22.0 + r * 12.0, 38.0), at3.call(c, 1.0), at3.call(c, 0.0), 4.5],
	]
	Sfx.jingle([523, 659, 784, 1047, 1319], 0.1)
	E.fade(0.0, 0.6)
	E.play(shots, func():
		E.fade(1.0, 0.5, func():
			E.calm(cheering)
			E.end()
			_xandro_home()
			then.call()))

## on black after the podium: you before Xandro at his door, and he tells you how it went; what you won is paid as he
## finishes (_pay_out)
func _result_talk(pos: int, rented: bool, r_idx: int, was_mission: bool) -> void:
	if n == null or not is_instance_valid(n):
		G.escenas.fade(0.0, 0.6)
		_pay_out(pos, rented, r_idx, was_mission)
		G._show_step()
		return
	var fwd := Vector2(sin(n.h), cos(n.h))
	G.player.p = n.p + fwd * 1.7
	G.player.h = atan2(-fwd.x, -fwd.y)
	G.player.sync()
	G.cam_yaw = G.player.h
	G.cine_lock = false
	var key: String = "xandro_res_1" if pos == 1 else ("xandro_res_podio" if pos <= PRIZES.size() else ("xandro_res_mal" if was_mission else "xandro_res_mal_dia"))
	var lines: Array = (Loc.t(key) as Array).duplicate()
	if String(lines[0]).contains("%d"):
		lines[0] = String(lines[0]) % pos
	G.escenas.fade(0.0, 0.6)
	G.talk_npc = n                               # (shot as any talk with him: game.gd _talk_camera)
	G.say(n.shown_name(), lines, n.voice, func():
		_pay_out(pos, rented, r_idx, was_mission)
		G._show_step())

## what the race was worth: the prize (less his cut on a lent car), the story's Puntos, the next route; or what was lost
func _pay_out(pos: int, rented: bool, r_idx: int, was_mission: bool) -> void:
	if pos >= 1 and pos <= PRIZES.size():
		var pay := prize_for(pos, rented)
		var net: int = int(pay["net"])
		G.trabajos._earn("xandro", net)
		if was_mission:
			G.stats["xandro_won"] = true
			G.stats["xandro_dia"] = int(G.day_n)
			G.stats["xandro_route"] = 1
			G.folk.add("xandro", 10)
			G.add_pc(STORY_PC, true)             # (the story's mission: its Puntos Cívicos)
			G.hud.stamp(Loc.t("stamp_done"))
			var msg_key := "t_xandro_won_comm" if rented else "t_xandro_won_mission"
			var msg: String = Loc.t(msg_key) % [pos, G.trabajos._eur(net)] if not rented else (Loc.t(msg_key) % [pos, G.trabajos._eur(net), G.trabajos._eur(int(pay["commission"]))])
			G.hud.toast(msg, 6.5)
		else:
			G.stats["xandro_route"] = (r_idx + 1) % ROUTES.size()
			G.folk.played("xandro")
			G.hud.stamp(Loc.t("stamp_done"))
			if rented:
				G.hud.toast(Loc.t("t_xandro_won_daily_comm") % [pos, G.trabajos._eur(net), G.trabajos._eur(int(pay["commission"]))], 6.0)
			else:
				G.hud.toast(Loc.t("t_xandro_won_daily") % [pos, G.trabajos._eur(net)], 6.0)
		Sfx.jingle([523, 659, 784, 1047], 0.09)
	else:
		if was_mission:
			G.hud.toast(Loc.t("t_xandro_lost_mission") % pos, 6.5)
		else:
			G.stats["xandro_route"] = (r_idx + 1) % ROUTES.size()
			G.hud.toast(Loc.t("t_xandro_lost_daily") % pos, 6.0)
		Sfx.beep(196.0, 0.45, 3, -10.0, -80.0)

func _return_player_to_garage(pcar, rented: bool) -> void:
	if G.player == null:
		return
	var stand_spot: Vector2 = (n.p + gar_out * 2.2) if (n != null and is_instance_valid(n)) else _start_proj
	if rented:
		if G.in_car != null:
			G._exit_car()
		G.player.p = stand_spot
		if _loan_car != null and is_instance_valid(_loan_car):
			G.cars.erase(_loan_car)
			_loan_car.queue_free()
		_loan_car = null
	elif pcar != null and is_instance_valid(pcar):
		if G.in_car == pcar:
			G._exit_car()
		pcar.place(_start_proj - _start_u * 4.0, _start_h)
		pcar.park()
		pcar.set_speed(Vector2.ZERO)
		G.player.p = stand_spot

func _cleanup_race() -> void:
	G.side = null
	G.set_target(null, false)
	_clear_beacons()
	_clear_hud()
	if G.hud != null:
		G.hud.minimap.race_route = PackedVector2Array()
		G.hud.minimap.race_cars = []
		G.hud.bigmap.race_route = PackedVector2Array()
		G.hud.bigmap.race_cars = []
	G.police.muted = _was_muted
	_open_route()                                # (the town's traffic back as it was)
	if _player_car != null and is_instance_valid(_player_car):
		_player_car.unbreakable = false
	for r in _rivals:
		var rc = r.get("car")
		if rc != null and is_instance_valid(rc):
			if G.in_car == rc:
				G._exit_car()
			rc.queue_free()
	_rivals.clear()
	if _tractor != null and is_instance_valid(_tractor):
		if G.in_car == _tractor:
			G._exit_car()
		_tractor.queue_free()
	_tractor = null
	for pid in _coop_human_cars:
		var hc = _coop_human_cars[pid]
		if hc != null and is_instance_valid(hc):
			if G.get("coop_local") != null and G.coop_local.active:
				G.coop_local.eject_from_car(hc)
			if G.in_car == hc:
				G._exit_car()
			if G.cars.has(hc):
				G.cars.erase(hc)
			hc.queue_free()
	_coop_human_cars.clear()
	_coop_ai_targets.clear()
	_coop_prog.clear()
	_coop_humans.clear()
	_local_cp.clear()
	_local_done.clear()
	if G.get("coop_mgr") != null:
		G.coop_mgr.unregister_cars_prefix("race_")
	_coop_race = false
	_player_car = null

# ---------------- Co-op Multiplayer Races ----------------

func open_coop_menu() -> void:
	if not bool(G.get("coop")) or running():
		G.hud.toast(Loc.t("log_not_now"), 3.0)
		return
	var prev: String = G.phase if G.phase in ["play", "free"] else "free"
	var opts: Array = []
	for i in range(ROUTES.size()):
		var rname := String(Loc.t(String(ROUTES[i]["name_key"])))
		opts.append([Loc.t("xandro_coop_route") % rname, func():
			G.phase = prev
			request_coop_race(i)])
	opts.append([Loc.t("aj_later"), func(): G.phase = prev])
	G._choice = {"title": Loc.t("xandro_coop_title"), "options": opts}
	G.phase = "talking"
	G.menu.open("choice")

func request_coop_race(r_idx: int) -> void:
	if not bool(G.get("coop")) or G.get("coop_mgr") == null:
		return
	var cm = G.coop_mgr
	if not cm.connected:
		var lhumans: Array = [1]
		if G.get("coop_local") != null and G.coop_local.active:
			for ls in G.coop_local.slots:
				lhumans.append(int(ls["slot"]))
		begin_coop_race((randi() & 0x7fffffff) + 1, r_idx, lhumans)
		return
	if cm.is_host:
		var humans: Array = [cm.my_id]
		for pid in cm.peers:
			humans.append(int(pid))
		humans.sort()
		var rid := (randi() & 0x7fffffff) + 1
		cm.send_event("race_start", {"id": rid, "route": r_idx, "humans": humans})
		begin_coop_race(rid, r_idx, humans)
	else:
		cm.send_event("race_req", {"route": r_idx}, 1)
		G.hud.toast(Loc.t("xandro_coop_req_sent"), 3.5)

func on_coop_event(ev: String, from_id: int, d: Dictionary) -> void:
	if not bool(G.get("coop")) or G.get("coop_mgr") == null:
		return
	var cm = G.coop_mgr
	match ev:
		"race_req":
			if cm.is_host and not running():
				request_coop_race(clampi(int(d.get("route", 0)), 0, ROUTES.size() - 1))
		"race_start":
			var humans: Array = []
			for h_id in (d.get("humans", []) as Array):
				humans.append(int(h_id))
			if humans.is_empty():
				humans = [cm.my_id]
			begin_coop_race(int(d.get("id", 1)), clampi(int(d.get("route", 0)), 0, ROUTES.size() - 1), humans)
		"race_ai":
			if _coop_race and not cm.is_host and int(d.get("id", 0)) == _coop_race_id:
				var arr: Array = d.get("r", [])
				_coop_ai_targets = arr
				for i in range(mini(arr.size(), _rivals.size())):
					var row: Array = arr[i]
					if row.size() >= 7:
						_rivals[i]["progress"] = float(row[6])
		"race_prog":
			if _coop_race and int(d.get("id", 0)) == _coop_race_id:
				_coop_prog[from_id] = float(d.get("p", -1.0))
		"race_done":
			if _coop_race and int(d.get("id", 0)) == _coop_race_id:
				var nm := String(cm.peers.get(from_id, {}).get("name", "Vecino %d" % from_id))
				var tm := float(d.get("t", 0.0))
				_coop_finishes[from_id] = {"name": nm, "time": tm}
				if cm.is_host:
					_check_coop_all_done()
		"race_result":
			if int(d.get("id", 0)) == _coop_race_id:
				var msg := String(d.get("msg", ""))
				if msg != "":
					G.hud.toast(msg, 6.0)

func on_coop_peer_left(pid: int) -> void:
	if not _coop_race:
		return
	_coop_prog.erase(pid)
	var hc = _coop_human_cars.get(pid)
	if hc != null and is_instance_valid(hc):
		if G.cars.has(hc):
			G.cars.erase(hc)
		hc.queue_free()
	_coop_human_cars.erase(pid)

func begin_coop_race(race_id: int, r_idx: int, humans: Array) -> void:
	abort(true)
	if G.in_car != null:
		G._exit_car()
	if G.get("coop_local") != null and G.coop_local.active:
		G.coop_local.exit_all_vehicles()
	if G.get("coop_mgr") != null and G.coop_mgr.riding_as_passenger != null:
		G.coop_mgr.exit_passenger()
	_coop_race = true
	_coop_race_id = race_id
	_coop_humans = humans.duplicate()
	_coop_prog.clear()
	_coop_finishes.clear()
	_local_cp.clear()
	_local_done.clear()
	_coop_ai_targets.clear()
	_coop_ai_tx = 0.0
	_coop_prog_tx = 0.0

	_route = get_route(r_idx)
	var laps: int = int(_route["laps"])
	var pts: PackedVector2Array = _route["pts"]
	var n_pts := pts.size()
	_checkpoints.clear()
	_cp_path_idx.clear()
	for lap in range(laps):
		for j in range((_route["base_cps"] as Array).size()):
			_checkpoints.append(_route["base_cps"][j])
			_cp_path_idx.append(int(_route["base_cp_idx"][j]) + lap * (n_pts - 1))
	_cp_i = 0
	_out_t = 0.0
	_cd_t = COUNTDOWN_S
	_cd_last = 4
	_revving = false
	_race_t = 0.0

	_was_muted = G.police.muted
	G.police.muted = true

	var rightv := Vector2(-_start_u.y, _start_u.x)
	var colors := CAR_COLORS.duplicate()
	var grid_slots: Array = []
	for slot_i in range(8):
		var row := slot_i / 2
		var col_sg := -1.0 if (slot_i % 2) == 0 else 1.0
		var pos: Vector2 = _start_proj - _start_u * (6.0 + float(row) * 6.5) + rightv * col_sg * 1.75
		grid_slots.append(pos)

	var cm = G.get("coop_mgr")
	var my_pid: int = cm.my_id if (cm != null and cm.connected) else 1
	var my_slot := maxi(0, _coop_humans.find(my_pid))
	var night_now: bool = G.clock < 7.0 or G.clock >= 20.5

	_coop_human_cars.clear()
	for hi in range(mini(_coop_humans.size(), 8)):
		var pid: int = int(_coop_humans[hi])
		var hc = CarS.new()
		G.add_child(hc)
		hc.setup("panda", int(colors[hi % colors.size()]), grid_slots[hi], _start_h)
		hc.unbreakable = true
		hc.repair()
		hc.set_speed(Vector2.ZERO)
		hc.set_lights(night_now, true)
		G.cars.append(hc)
		_coop_human_cars[pid] = hc
		_coop_prog[pid] = 0.0
		if cm != null:
			cm.register_car_id("race_%d_%d" % [race_id, pid], hc)

	_loan_car = null
	_player_car = _coop_human_cars.get(my_pid)
	if _player_car != null and G.in_car != _player_car:
		G._enter_car(_player_car)
	if G.get("coop_local") != null and G.coop_local.active:
		for ls in G.coop_local.slots:
			var snum: int = int(ls["slot"])
			var lcar = _coop_human_cars.get(snum)
			if lcar != null and is_instance_valid(lcar):
				G.coop_local.force_enter_car(ls, lcar)
				_local_cp[snum] = 0
				_local_done[snum] = false

	var is_race_host: bool = cm == null or cm.is_host or not cm.connected
	_rivals.clear()
	for slot_ai in range(_coop_humans.size(), 8):
		var ai_i := slot_ai - _coop_humans.size()
		var rc = CarS.new()
		G.add_child(rc)
		rc.setup("panda", int(colors[slot_ai % colors.size()]), grid_slots[slot_ai], _start_h)
		var r_voice: String = "adult_m" if ai_i % 2 == 0 else "adult_f"
		var r_look: Dictionary = G._neighbour_look(r_voice)
		rc.seat(r_look, 0)
		rc.unbreakable = true
		rc.repair()
		rc.set_speed(Vector2.ZERO)
		rc.set_lights(night_now, true)
		if not is_race_host:
			rc.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			rc.freeze = true
			rc.set_physics_process(false)
		_rivals.append(_new_rival(rc, int(colors[slot_ai % colors.size()]), ai_i, grid_slots[slot_ai], r_look, r_voice, -1.75 if (slot_ai % 2) == 0 else 1.75))

	if is_race_host:
		_spawn_tractor_cameo(pts)
	_close_route()                               # (on every machine: the town's traffic is each one's own)

	_make_beacons()
	_update_beacons()
	_make_hud()
	_update_minimap(true)

	G.side = {
		"id": "trabajo",
		"kind": "xandro",
		"stage": "countdown",
		"t": 0.0,
		"route": r_idx,
		"rented": true,
		"pos": my_slot + 1,
		"laps": laps,
		"coop": true,
	}
	G.hud.show_card(Loc.t("xandro_coop_title"), Loc.t(String(_route["name_key"])))
	run_show()

func _interp_coop_ai(dt: float) -> void:
	var k := 1.0 - exp(-15.0 * dt)
	for i in range(mini(_coop_ai_targets.size(), _rivals.size())):
		var row: Array = _coop_ai_targets[i]
		if row.size() < 7:
			continue
		var rc = _rivals[i]["car"]
		if rc == null or not is_instance_valid(rc):
			continue
		var tgt_pos := Vector3(float(row[0]), float(row[1]), float(row[2]))
		var tgt_rot := Vector3(float(row[3]), float(row[4]), float(row[5]))
		rc.global_position = rc.global_position.lerp(tgt_pos, k)
		var qc := Quaternion.from_euler(rc.global_rotation)
		var qt := Quaternion.from_euler(tgt_rot)
		rc.global_rotation = qc.slerp(qt, k).get_euler()
		rc.p = Vector2(rc.global_position.x, rc.global_position.z)
		rc.h = rc.global_rotation.y

func _finish_coop(pos: int, abandoned: bool) -> void:
	var cm = G.get("coop_mgr")
	var my_pid: int = cm.my_id if (cm != null and cm.connected) else 1
	var my_nm: String = cm.profile_name if cm != null else "Jugador"
	var rid := _coop_race_id
	var tm := _race_t
	var pcar = _player_car
	if pcar != null and is_instance_valid(pcar):
		pcar.set_speed(Vector2.ZERO)
	if G.in_car != null:
		G._exit_car()
	if not abandoned and cm != null and cm.connected:
		_coop_finishes[my_pid] = {"name": my_nm, "time": tm}
		cm.send_event("race_done", {"id": rid, "t": snappedf(tm, 0.1)})
	elif not abandoned and G.get("coop_local") != null and G.coop_local.active:
		_coop_finishes[my_pid] = {"name": my_nm, "time": tm}
	var had_local: bool = G.get("coop_local") != null and G.coop_local.active
	var local_standings: String = ""
	if had_local and not abandoned and _coop_finishes.size() >= 2:
		var lrows: Array = _coop_finishes.values()
		lrows.sort_custom(func(a, b): return float(a["time"]) < float(b["time"]))
		var lparts: Array = []
		for li in range(lrows.size()):
			lparts.append("%d.º %s (%.1fs)" % [li + 1, String(lrows[li]["name"]), float(lrows[li]["time"])])
		local_standings = " · ".join(lparts)
	_cleanup_race()
	var stand_spot: Vector2 = (n.p + gar_out * 2.2) if (n != null and is_instance_valid(n)) else _start_proj
	if G.player != null:
		G.player.p = stand_spot
		G.player.sync()
	if had_local:
		for li2 in range(G.coop_local.slots.size()):
			var lch = G.coop_local.slots[li2].get("chara")
			if lch != null and is_instance_valid(lch):
				lch.p = stand_spot + Vector2(2.0 * float(li2 + 1), 0.0)
				lch.sync()
	G._show_step()
	if abandoned:
		G.hud.toast(Loc.t("t_xandro_aborted"), 4.0)
		Sfx.beep(196.0, 0.4, 2, -12.0)
	else:
		G.hud.toast(local_standings if local_standings != "" else (Loc.t("xandro_coop_finish") % [pos, tm]), 5.5)
		if pos <= 3:
			Sfx.jingle([523, 659, 784, 1047], 0.09)
		else:
			Sfx.beep(330.0, 0.3, 1, -12.0)
		if cm != null and cm.is_host:
			_check_coop_all_done()

func _check_coop_all_done() -> void:
	if _coop_finishes.is_empty() or G.get("coop_mgr") == null:
		return
	var rows: Array = _coop_finishes.values()
	rows.sort_custom(func(a, b): return float(a["time"]) < float(b["time"]))
	var parts: Array = []
	for i in range(rows.size()):
		parts.append("%d.º %s (%.1fs)" % [i + 1, String(rows[i]["name"]), float(rows[i]["time"])])
	var msg := " · ".join(parts)
	G.coop_mgr.send_event("race_result", {"id": _coop_race_id, "msg": msg})

func abort(silent := false) -> void:
	if G.escenas != null and G.escenas.on and (running() or not _x_was.is_empty()):
		G.escenas.end()                          # (a game loaded in the middle of his rules or the podium)
		G.hud.fade.modulate.a = 0.0
	_xandro_home()
	if not running() and _rivals.is_empty() and _coop_human_cars.is_empty() and _loan_car == null and _tractor == null:
		return
	var pcar = _player_car
	var had_loan := (_loan_car != null and is_instance_valid(_loan_car))
	_cleanup_race()
	if had_loan:
		if G.in_car == pcar:
			G._exit_car()
		if G.cars.has(pcar):
			G.cars.erase(pcar)
		if pcar != null and is_instance_valid(pcar):
			pcar.queue_free()
		_loan_car = null
	if not silent:
		G.hud.toast(Loc.t("t_xandro_aborted"), 4.0)
