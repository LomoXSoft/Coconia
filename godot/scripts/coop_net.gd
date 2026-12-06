extends Node
## Co-op mode manager for Matritellus:
##   - WebSocket transport (Relay room codes over wss:// or ws://, AND direct/LAN WebSocket host via TCPServer)
##   - Persistent local co-op profile (user://coconia_coop.json) + read-only import from Story/Golismeo slots
##   - Room settings (police, friendly fire, clock speed, hour, rain, house state, free money)
##   - Synchronization of remote Chara avatars, vehicles (driver + co-pilot), interiors, clock/weather, bat, and chat
##   - Event dispatch to multiplayer minigames (ajedrez_humano, xandro)

const Chara = preload("res://scripts/chara.gd")
const Creator = preload("res://scripts/creator.gd")
const Entradas = preload("res://scripts/entradas.gd")
const CarS = preload("res://scripts/car.gd")

const PROFILE_PATH := "user://coconia_coop.json"
const DEFAULT_RELAY_URL := ""       # Coconia has no relay of its own yet: Matritellus's must not be used (another game on the same rooms)
const DEFAULT_PORT := 8765
const LAN_BCAST_PORT := 8766
const MAX_PEERS := 4
const STATE_HZ := 20.0
const ENV_HZ := 1.0
const PING_SECS := 12.0

const DEFAULT_CFG := {
	"police": false,
	"friendly_fire": true,
	"clock_speed": 1,
	"hour": 10.0,
	"rain": false,
	"free_money": true,
}

const CHAT_KEYS := [
	"coop_chat_0",
	"coop_chat_1",
	"coop_chat_2",
	"coop_chat_3",
	"coop_chat_4",
	"coop_chat_5",
	"coop_chat_6",
	"coop_chat_7",
]

const PEER_COLORS := [
	Color("e63946"),
	Color("2a9d8f"),
	Color("f4a261"),
	Color("457b9d"),
]

var G
var active := false              # true while a co-op session (game world) is active
var connected := false           # true once hosted/joined handshake completed
var is_host := false
var transport := ""              # "relay" | "direct" | ""
var my_id := 0
var room_code := ""
var status := ""                 # "" | "connecting" | "waiting" | "ok" | "error"
var status_msg := ""

# Profile (saved in user://coconia_coop.json)
var ephemeral_profile := false   # true during --selftest so tests never overwrite real user profile
var profile_name := "Vecino"
var profile_look_sel: Array = []
var profile_customized := false
var split_players := 2
var p2_name := "Vecino 2"
var p2_look_sel: Array = []
var p2_customized := false
var local_names: Array = ["Vecino 2", "Vecino 3", "Vecino 4"]
var local_look_sels: Array = []
var local_customized: Array = [false, false, false]
var relay_url := DEFAULT_RELAY_URL
var direct_ip := "127.0.0.1:8765"
var last_code := ""
var cfg: Dictionary = DEFAULT_CFG.duplicate()

# Network transport objects
var _ws: WebSocketPeer = null
var _pending_hello: Dictionary = {}
var _tcp: TCPServer = null
var _server_peers: Array = []    # [{ws: WebSocketPeer, id: int, name: String, look: Dictionary, ver: String, open: bool, hello: bool}]
var _next_peer_id := 2
var _direct_port := DEFAULT_PORT
var _lan_tx: PacketPeerUDP = null
var _lan_rx: PacketPeerUDP = null
var _lan_rooms: Dictionary = {}  # ip:port -> {name, port, players, t}
var _lan_bcast_t := 0.0
var _lan_ui_t := 0.0

# Sync timers & state
var _state_t := 0.0
var _env_t := 0.0
var _ping_t := 0.0
var _connecting_cb: Callable

# Peers: id -> {id, name, look, chara, label, p, target_p, h, target_h, y, target_y, spd, mv, car, seat, set, color}
var peers: Dictionary = {}

# Cars deterministic registry
var car_by_id: Dictionary = {}
var id_by_car: Dictionary = {}
var car_owners: Dictionary = {}        # car_id -> {"driver": peer_id, "passenger": peer_id}
var remote_car_tfs: Dictionary = {}    # car_id -> {pos: Vector3, rot: Vector3, vx: float, vz: float, lit: bool, turbo: bool, driver: int}
var riding_as_passenger = null         # Car node if local player is co-pilot
var _next_dyn_car_id := 1
var _remote_spawned_cars: Dictionary = {}   # cid -> Car node spawned for a remote peer
var _spawning_remote_cars: Dictionary = {}  # cid -> true while deferred spawn is queued
var _peer_hit_cool: Dictionary = {}         # pid -> last tick msec a player_hit was sent

static func _default_local_look_sel(slot: int) -> Array:
	var sel: Array = Creator.defaults()
	if slot == 2:
		sel[0] = 0   # cap
		sel[1] = 2   # blue cap
		sel[2] = 1   # blue shirt
		sel[4] = 2   # blonde hair
	elif slot == 3:
		sel[0] = 1   # beret
		sel[1] = 0   # green
		sel[2] = 3   # olive green shirt
		sel[4] = 1   # dark brown hair
	else:
		sel[0] = 10  # baseball cap
		sel[1] = 1   # red
		sel[2] = 0   # red shirt
		sel[4] = 3   # ginger hair
	return Creator.clean(sel)

static func _default_p2_look_sel() -> Array:
	return _default_local_look_sel(2)

func _sync_local_legacy() -> void:
	if local_look_sels.size() < 3:
		local_look_sels = [_default_local_look_sel(2), _default_local_look_sel(3), _default_local_look_sel(4)]
	if local_names.size() < 3:
		local_names = ["Vecino 2", "Vecino 3", "Vecino 4"]
	if local_customized.size() < 3:
		local_customized = [false, false, false]
	p2_name = String(local_names[0])
	p2_look_sel = (local_look_sels[0] as Array).duplicate()
	p2_customized = bool(local_customized[0])

func setup(game) -> void:
	G = game
	profile_look_sel = Creator.defaults()
	local_names = ["Vecino 2", "Vecino 3", "Vecino 4"]
	local_look_sels = [_default_local_look_sel(2), _default_local_look_sel(3), _default_local_look_sel(4)]
	local_customized = [false, false, false]
	_sync_local_legacy()
	load_profile()

func load_profile() -> void:
	if not FileAccess.file_exists(PROFILE_PATH):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(PROFILE_PATH))
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed
	if d.has("nombre") and String(d["nombre"]).strip_edges() != "":
		profile_name = String(d["nombre"]).strip_edges().substr(0, 16)
	if d.has("look") and d["look"] is Array:
		profile_look_sel = Creator.clean(d["look"])
	var migrated := false
	if d.has("relay_url"):
		var loaded_url := String(d["relay_url"]).strip_edges()
		if loaded_url == "" or loaded_url == "ws://127.0.0.1:8765" or loaded_url == "ws://localhost:8765":
			relay_url = DEFAULT_RELAY_URL
			migrated = true
		else:
			relay_url = loaded_url
	if d.has("direct_ip") and String(d["direct_ip"]).strip_edges() != "":
		direct_ip = String(d["direct_ip"]).strip_edges()
	if d.has("last_code"):
		last_code = String(d["last_code"]).strip_edges().to_upper()
	if d.has("cfg") and d["cfg"] is Dictionary:
		cfg = _clean_cfg(d["cfg"])
	if d.has("customized"):
		profile_customized = bool(d["customized"])
	else:
		profile_customized = (profile_name != "Vecino") or (profile_look_sel != Creator.defaults())
	if d.has("split_players"):
		split_players = clampi(int(d["split_players"]), 2, 4)
	if d.has("p2_nombre") and String(d["p2_nombre"]).strip_edges() != "":
		local_names[0] = String(d["p2_nombre"]).strip_edges().substr(0, 16)
	if d.has("p2_look") and d["p2_look"] is Array:
		local_look_sels[0] = Creator.clean(d["p2_look"])
	if d.has("p2_customized"):
		local_customized[0] = bool(d["p2_customized"])
	if d.has("local_names") and d["local_names"] is Array:
		var lns: Array = d["local_names"]
		for i in range(mini(3, lns.size())):
			var nm := String(lns[i]).strip_edges().substr(0, 16)
			if nm != "":
				local_names[i] = nm
	if d.has("local_looks") and d["local_looks"] is Array:
		var lks: Array = d["local_looks"]
		for i in range(mini(3, lks.size())):
			if lks[i] is Array:
				local_look_sels[i] = Creator.clean(lks[i])
	if d.has("local_customized") and d["local_customized"] is Array:
		var lcs: Array = d["local_customized"]
		for i in range(mini(3, lcs.size())):
			local_customized[i] = bool(lcs[i])
	_sync_local_legacy()
	if migrated:
		save_profile()

func save_profile() -> void:
	if ephemeral_profile:
		return
	_sync_local_legacy()
	var f := FileAccess.open(PROFILE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"nombre": profile_name,
		"look": profile_look_sel,
		"customized": profile_customized,
		"split_players": split_players,
		"p2_nombre": p2_name,
		"p2_look": p2_look_sel,
		"p2_customized": p2_customized,
		"local_names": local_names,
		"local_looks": local_look_sels,
		"local_customized": local_customized,
		"relay_url": relay_url,
		"direct_ip": direct_ip,
		"last_code": last_code,
		"cfg": cfg,
	}))

func _clean_cfg(src: Dictionary) -> Dictionary:
	var out := DEFAULT_CFG.duplicate()
	if src.has("police"):
		out["police"] = bool(src["police"])
	if src.has("friendly_fire"):
		out["friendly_fire"] = bool(src["friendly_fire"])
	if src.has("clock_speed"):
		out["clock_speed"] = clampi(int(src["clock_speed"]), 0, 1)
	if src.has("hour"):
		out["hour"] = clampf(float(src["hour"]), 0.0, 23.99)
	if src.has("rain"):
		out["rain"] = bool(src["rain"])
	if src.has("free_money"):
		out["free_money"] = bool(src["free_money"])
	return out

## Read-only inspection of Story and Golismeo save slots so the player can copy their character into Co-op.
func import_slots() -> Array:
	var out: Array = []
	for mode_free in [false, true]:
		var prefix: String = G.save_prefix + ("chavisca_" if mode_free else "")
		for i in range(3):
			var path := "%s%d.json" % [prefix, i + 1]
			if not FileAccess.file_exists(path):
				continue
			var d = JSON.parse_string(FileAccess.get_file_as_string(path))
			if not (d is Dictionary) or not d.has("look"):
				continue
			var stats_d: Dictionary = d.get("stats", {}) if d.get("stats") is Dictionary else {}
			var nm := String(stats_d.get("nombre", "")).strip_edges()
			if nm == "":
				nm = "%s %d" % [Loc.t("m_slot"), i + 1]
			var mode_lbl: String = Loc.t("menu_chavisca" if mode_free else "menu_story")
			out.append({
				"label": "%s (%s %d)" % [nm, mode_lbl, i + 1],
				"name": nm,
				"look": Creator.clean(d["look"]),
			})
	return out

func local_name(slot: int) -> String:
	if slot <= 1:
		return profile_name
	_sync_local_legacy()
	var idx := clampi(slot - 2, 0, local_names.size() - 1)
	return String(local_names[idx])

func local_look_sel(slot: int) -> Array:
	if slot <= 1:
		return profile_look_sel.duplicate()
	_sync_local_legacy()
	var idx := clampi(slot - 2, 0, local_look_sels.size() - 1)
	return (local_look_sels[idx] as Array).duplicate()

func local_look(slot: int) -> Dictionary:
	return Creator.look(Creator.clean(local_look_sel(slot)))

func set_local_profile(slot: int, nm: String, sel: Array) -> void:
	var clean_nm := nm.strip_edges().substr(0, 16)
	var clean_sel: Array = Creator.clean(sel)
	if slot <= 1:
		if clean_nm != "":
			profile_name = clean_nm
		profile_look_sel = clean_sel
		profile_customized = true
	else:
		_sync_local_legacy()
		var idx := clampi(slot - 2, 0, local_names.size() - 1)
		if clean_nm != "":
			local_names[idx] = clean_nm
		local_look_sels[idx] = clean_sel
		local_customized[idx] = true
		_sync_local_legacy()
	save_profile()

func my_look() -> Dictionary:
	return Creator.look(Creator.clean(profile_look_sel))

func p2_look() -> Dictionary:
	return local_look(2)

func _app_ver() -> String:
	return String(ProjectSettings.get_setting("application/config/version", "0.3.4"))

# ---------------- Connection lifecycle ----------------

func host_relay(url: String, on_ready := Callable()) -> void:
	disconnect_net()
	var target_url := _normalize_ws_url(url)
	if not _valid_ws_url(target_url):
		status = "error"
		status_msg = Loc.t("coop_err_connect")
		if G != null and G.hud != null:
			G.hud.toast(status_msg, 4.0)
		return
	relay_url = target_url
	save_profile()
	is_host = true
	transport = "relay"
	status = "connecting"
	status_msg = ""
	_connecting_cb = on_ready
	_pending_hello = {
		"t": "host",
		"ver": _app_ver(),
		"name": profile_name,
		"look": my_look(),
		"cfg": cfg,
	}
	_ws = WebSocketPeer.new()
	var err := _ws.connect_to_url(relay_url)
	if err != OK:
		push_warning("coop host_relay connect_to_url(%s) err=%d" % [relay_url, err])
		status = "error"
		status_msg = Loc.t("coop_err_connect")
		_ws = null
		if G != null and G.hud != null:
			G.hud.toast(status_msg, 4.0)

func join_relay(url: String, code: String, on_ready := Callable()) -> void:
	disconnect_net()
	var target_url := _normalize_ws_url(url)
	if not _valid_ws_url(target_url):
		status = "error"
		status_msg = Loc.t("coop_err_connect")
		if G != null and G.hud != null:
			G.hud.toast(status_msg, 4.0)
		return
	relay_url = target_url
	last_code = code.strip_edges().to_upper()
	save_profile()
	is_host = false
	transport = "relay"
	status = "connecting"
	status_msg = ""
	_connecting_cb = on_ready
	_pending_hello = {
		"t": "join",
		"code": last_code,
		"ver": _app_ver(),
		"name": profile_name,
		"look": my_look(),
	}
	_ws = WebSocketPeer.new()
	var err := _ws.connect_to_url(relay_url)
	if err != OK:
		push_warning("coop join_relay connect_to_url(%s) err=%d" % [relay_url, err])
		status = "error"
		status_msg = Loc.t("coop_err_connect")
		_ws = null
		if G != null and G.hud != null:
			G.hud.toast(status_msg, 4.0)

func _local_lan_ip() -> String:
	for a in IP.get_local_addresses():
		var ip := String(a)
		if ":" in ip or ip.begins_with("127.") or ip.begins_with("169.254."):
			continue
		if ip.begins_with("192.168.") or ip.begins_with("10."):
			return ip
		if ip.begins_with("172."):
			var parts := ip.split(".")
			if parts.size() >= 2 and int(parts[1]) >= 16 and int(parts[1]) <= 31:
				return ip
	return ""

func host_direct(port := DEFAULT_PORT, on_ready := Callable()) -> int:
	disconnect_net()
	is_host = true
	transport = "direct"
	my_id = 1
	_next_peer_id = 2
	_tcp = TCPServer.new()
	var bound_port := -1
	if port > 0:
		if _tcp.listen(port, "0.0.0.0") == OK:
			bound_port = port
	else:
		for p_try in range(DEFAULT_PORT, DEFAULT_PORT + 12):
			if _tcp.listen(p_try, "0.0.0.0") == OK:
				bound_port = p_try
				break
	if bound_port <= 0:
		_tcp = null
		status = "error"
		status_msg = Loc.t("coop_err_port")
		if G != null and G.hud != null:
			G.hud.toast(status_msg, 4.0)
		return -1
	_direct_port = bound_port
	var lip := _local_lan_ip()
	room_code = ("%s:%d" % [lip, bound_port]) if lip != "" else ("LAN:%d" % bound_port)
	connected = true
	status = "ok"
	_connecting_cb = on_ready
	_start_lan_beacon()
	_keep_screen_on(true)
	if on_ready.is_valid():
		on_ready.call()
	return bound_port

func join_direct(host_port: String, on_ready := Callable()) -> void:
	disconnect_net()
	var clean := host_port.strip_edges()
	var url := _normalize_ws_url(clean, DEFAULT_PORT)
	if not _valid_ws_url(url):
		status = "error"
		status_msg = Loc.t("coop_err_connect")
		if G != null and G.hud != null:
			G.hud.toast(status_msg, 4.0)
		return
	direct_ip = clean
	save_profile()
	is_host = false
	transport = "direct"
	status = "connecting"
	status_msg = ""
	_connecting_cb = on_ready
	_pending_hello = {
		"t": "join",
		"code": "DIRECT",
		"ver": _app_ver(),
		"name": profile_name,
		"look": my_look(),
	}
	_ws = WebSocketPeer.new()
	var err := _ws.connect_to_url(url)
	if err != OK:
		push_warning("coop join_direct connect_to_url(%s) err=%d" % [url, err])
		status = "error"
		status_msg = Loc.t("coop_err_connect")
		_ws = null
		if G != null and G.hud != null:
			G.hud.toast(status_msg, 4.0)

static func _valid_ws_url(url: String) -> bool:
	var rest := ""
	if url.begins_with("wss://"):
		rest = url.substr(6)
	elif url.begins_with("ws://"):
		rest = url.substr(5)
	else:
		return false
	var authority := rest.split("/")[0].split("?")[0]
	var host := authority.split(":")[0].strip_edges()
	return host != ""

static func _normalize_ws_url(raw: String, def_port := 0) -> String:
	var s := raw.strip_edges()
	if s.begins_with("ws://") or s.begins_with("wss://"):
		return s
	if s.begins_with("http://"):
		return "ws://" + s.substr(7)
	if s.begins_with("https://"):
		return "wss://" + s.substr(8)
	if def_port > 0 and not s.contains(":"):
		s += ":%d" % def_port
	return "ws://" + s

func disconnect_net() -> void:
	if _ws != null:
		if _ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
			_ws.close(1000, "leave")
		_ws = null
	for sp in _server_peers:
		var sws: WebSocketPeer = sp["ws"]
		if sws != null and sws.get_ready_state() == WebSocketPeer.STATE_OPEN:
			sws.close(1000, "closed")
	_server_peers.clear()
	if _tcp != null:
		_tcp.stop()
		_tcp = null
	if _lan_tx != null:
		_lan_tx.close()
		_lan_tx = null
	stop_lan_scan()
	_pending_hello.clear()
	_connecting_cb = Callable()
	connected = false
	transport = ""
	room_code = ""
	my_id = 0
	is_host = false
	status = ""
	status_msg = ""
	_clear_peers()
	_unfreeze_all_remote_cars()
	_clear_remote_spawned_cars()
	car_owners.clear()
	remote_car_tfs.clear()
	riding_as_passenger = null
	_keep_screen_on(false)

func is_busy() -> bool:
	return active or connected or _ws != null or _tcp != null or _lan_rx != null

func leave_room() -> void:
	active = false
	disconnect_net()

func _keep_screen_on(on: bool) -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.screen_set_keep_on(on)

# ---------------- LAN Broadcast Discovery ----------------

func _start_lan_beacon() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_lan_tx = PacketPeerUDP.new()
	_lan_tx.set_broadcast_enabled(true)
	_lan_bcast_t = 0.2

func _tick_lan_beacon(dt: float) -> void:
	if not is_host or transport != "direct" or _lan_tx == null:
		return
	_lan_bcast_t -= dt
	if _lan_bcast_t <= 0.0:
		_lan_bcast_t = 2.0
		var pkt := JSON.stringify({
			"matri_coop": 1,
			"name": profile_name,
			"port": _direct_port,
			"players": 1 + peers.size(),
			"max": MAX_PEERS,
		}).to_utf8_buffer()
		_lan_tx.set_dest_address("255.255.255.255", LAN_BCAST_PORT)
		_lan_tx.put_packet(pkt)

func start_lan_scan() -> void:
	if _lan_rx != null:
		return
	_lan_rooms.clear()
	_lan_rx = PacketPeerUDP.new()
	if _lan_rx.bind(LAN_BCAST_PORT) != OK:
		_lan_rx.close()
		_lan_rx = null

func stop_lan_scan() -> void:
	if _lan_rx != null:
		_lan_rx.close()
		_lan_rx = null
	_lan_rooms.clear()

func scan_lan_rooms() -> Array:
	if _lan_rx != null:
		while _lan_rx.get_available_packet_count() > 0:
			var raw: String = _lan_rx.get_packet().get_string_from_utf8()
			var ip: String = _lan_rx.get_packet_ip()
			if ip == "":
				continue
			var parsed = JSON.parse_string(raw)
			if parsed is Dictionary and parsed.has("matri_coop"):
				var port: int = int(parsed.get("port", DEFAULT_PORT))
				var key := "%s:%d" % [ip, port]
				_lan_rooms[key] = {
					"addr": key,
					"name": String(parsed.get("name", "Host")),
					"players": int(parsed.get("players", 1)),
					"max": int(parsed.get("max", MAX_PEERS)),
					"t": Time.get_ticks_msec() / 1000.0,
				}
	var now := Time.get_ticks_msec() / 1000.0
	var out: Array = []
	for k in _lan_rooms.keys():
		if now - float(_lan_rooms[k]["t"]) > 6.0:
			_lan_rooms.erase(k)
		else:
			out.append(_lan_rooms[k])
	return out

# ---------------- Sending ----------------

func _send_raw_ws(ws: WebSocketPeer, obj: Dictionary) -> void:
	if ws != null and ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		ws.send_text(JSON.stringify(obj))

func send_event(ev: String, d := {}, to_id := 0) -> void:
	if not connected:
		return
	if is_host and transport == "direct":
		var pkt := {"t": "msg", "from": my_id, "to": to_id, "ev": ev, "d": d}
		_direct_route(pkt, null)
	elif _ws != null:
		_send_raw_ws(_ws, {"t": "msg", "to": to_id, "ev": ev, "d": d})

func broadcast_cfg() -> void:
	if not connected or not is_host:
		return
	if transport == "direct":
		for sp in _server_peers:
			if sp["open"] and sp["hello"]:
				_send_raw_ws(sp["ws"], {"t": "cfg", "cfg": cfg})
	elif _ws != null:
		_send_raw_ws(_ws, {"t": "cfg", "cfg": cfg})

# ---------------- Direct Host Server Loop ----------------

func _tick_direct_server() -> void:
	if _tcp == null:
		return
	while _tcp.is_connection_available():
		var stream: StreamPeerTCP = _tcp.take_connection()
		if stream != null:
			var sws := WebSocketPeer.new()
			if sws.accept_stream(stream) == OK:
				_server_peers.append({"ws": sws, "id": 0, "name": "", "look": {}, "ver": "", "open": false, "hello": false})
	for i in range(_server_peers.size() - 1, -1, -1):
		var sp: Dictionary = _server_peers[i]
		var sws: WebSocketPeer = sp["ws"]
		sws.poll()
		var st := sws.get_ready_state()
		if st == WebSocketPeer.STATE_OPEN:
			sp["open"] = true
			while sws.get_available_packet_count() > 0:
				var txt := sws.get_packet().get_string_from_utf8()
				var parsed = JSON.parse_string(txt)
				if parsed is Dictionary:
					_direct_on_client_pkt(sp, parsed)
		elif st == WebSocketPeer.STATE_CLOSED:
			_server_peers.remove_at(i)
			if sp["hello"] and int(sp["id"]) > 0:
				var left_id: int = int(sp["id"])
				for other in _server_peers:
					if other["open"] and other["hello"]:
						_send_raw_ws(other["ws"], {"t": "peer_left", "id": left_id})
				_on_peer_left(left_id)

func _direct_on_client_pkt(sp: Dictionary, obj: Dictionary) -> void:
	var t := String(obj.get("t", ""))
	if t == "ping":
		_send_raw_ws(sp["ws"], {"t": "pong"})
		return
	if t == "join":
		var count := 1
		for o in _server_peers:
			if o["hello"]:
				count += 1
		if count >= MAX_PEERS:
			_send_raw_ws(sp["ws"], {"t": "error", "code": "full", "msg": "Sala llena"})
			sp["ws"].close(1000, "full")
			return
		var pid := _next_peer_id
		_next_peer_id += 1
		sp["id"] = pid
		sp["name"] = String(obj.get("name", "Vecino %d" % pid)).substr(0, 24)
		sp["look"] = obj.get("look", {}) if obj.get("look") is Dictionary else {}
		sp["ver"] = String(obj.get("ver", "")).substr(0, 24)
		sp["hello"] = true
		var existing: Array = [{"id": my_id, "name": profile_name, "look": my_look(), "ver": _app_ver()}]
		for o in _server_peers:
			if o != sp and o["hello"]:
				existing.append({"id": o["id"], "name": o["name"], "look": o["look"], "ver": o["ver"]})
		_send_raw_ws(sp["ws"], {
			"t": "joined",
			"code": room_code,
			"id": pid,
			"host": my_id,
			"cfg": cfg,
			"peers": existing,
		})
		var info := {"id": pid, "name": sp["name"], "look": sp["look"], "ver": sp["ver"]}
		for o in _server_peers:
			if o != sp and o["open"] and o["hello"]:
				_send_raw_ws(o["ws"], {"t": "peer_join", "peer": info})
		_on_peer_join(info)
		return
	if not sp["hello"]:
		return
	if t == "msg":
		var to_id := int(obj.get("to", 0))
		var pkt := {"t": "msg", "from": int(sp["id"]), "to": to_id, "ev": String(obj.get("ev", "")), "d": obj.get("d", {})}
		_direct_route(pkt, sp)

func _direct_route(pkt: Dictionary, from_sp) -> void:
	var to_id := int(pkt.get("to", 0))
	var from_id := int(pkt.get("from", 0))
	if to_id == my_id or (to_id == 0 and from_id != my_id):
		_on_msg(from_id, String(pkt.get("ev", "")), pkt.get("d", {}))
	for o in _server_peers:
		if o == from_sp or not o["open"] or not o["hello"]:
			continue
		if to_id == 0 or int(o["id"]) == to_id:
			_send_raw_ws(o["ws"], pkt)

# ---------------- Client / Relay Socket Loop ----------------

func _tick_ws_client(dt: float) -> void:
	if _ws == null:
		return
	_ws.poll()
	var st := _ws.get_ready_state()
	if st == WebSocketPeer.STATE_OPEN:
		if not _pending_hello.is_empty():
			var h := _pending_hello.duplicate()
			_pending_hello.clear()
			_send_raw_ws(_ws, h)
		_ping_t += dt
		if _ping_t >= PING_SECS:
			_ping_t = 0.0
			_send_raw_ws(_ws, {"t": "ping"})
		while _ws.get_available_packet_count() > 0:
			var txt := _ws.get_packet().get_string_from_utf8()
			var parsed = JSON.parse_string(txt)
			if parsed is Dictionary:
				_on_ws_packet(parsed)
	elif st == WebSocketPeer.STATE_CLOSED:
		var was_ok := connected
		var close_code := _ws.get_close_code()
		var close_reason := _ws.get_close_reason()
		_ws = null
		if status == "connecting" or status == "waiting":
			push_warning("coop ws closed while %s (%s): code=%d reason=%s" % [status, relay_url if transport == "relay" else direct_ip, close_code, close_reason])
			status = "error"
			status_msg = Loc.t("coop_err_connect")
			if G != null and G.hud != null:
				G.hud.toast(status_msg, 4.0)
			if G != null and G.menu != null and G.menu.visible:
				G.menu.rebuild.call_deferred()
		elif was_ok:
			push_warning("coop ws disconnected cleanly=%s code=%d reason=%s" % [str(close_code == 1000), close_code, close_reason])
			_handle_unexpected_disconnect.call_deferred(Loc.t("coop_disconnected"))

func _on_ws_packet(obj: Dictionary) -> void:
	var t := String(obj.get("t", ""))
	match t:
		"hosted":
			room_code = String(obj.get("code", ""))
			my_id = int(obj.get("id", 1))
			connected = true
			status = "ok"
			_keep_screen_on(true)
			if _connecting_cb.is_valid():
				var cb := _connecting_cb
				_connecting_cb = Callable()
				cb.call_deferred()
		"joined":
			room_code = String(obj.get("code", ""))
			my_id = int(obj.get("id", 0))
			connected = true
			status = "ok"
			_keep_screen_on(true)
			if obj.has("cfg") and obj["cfg"] is Dictionary:
				apply_cfg(obj["cfg"], false)
			for p_info in (obj.get("peers", []) as Array):
				if p_info is Dictionary and int(p_info.get("id", 0)) != my_id:
					_on_peer_join(p_info)
			if _connecting_cb.is_valid():
				var cb2 := _connecting_cb
				_connecting_cb = Callable()
				cb2.call_deferred()
		"peer_join":
			if obj.get("peer") is Dictionary:
				_on_peer_join(obj["peer"])
		"peer_left":
			_on_peer_left(int(obj.get("id", 0)))
		"cfg":
			if obj.get("cfg") is Dictionary:
				apply_cfg(obj["cfg"], false)
		"msg":
			_on_msg(int(obj.get("from", 0)), String(obj.get("ev", "")), obj.get("d", {}))
		"closed":
			_handle_unexpected_disconnect.call_deferred(Loc.t("coop_host_closed"))
		"error":
			var code := String(obj.get("code", ""))
			var msg := String(obj.get("msg", ""))
			status = "error"
			if code == "no_room":
				status_msg = Loc.t("coop_err_no_room")
			elif code == "full":
				status_msg = Loc.t("coop_err_full")
			else:
				status_msg = msg if msg != "" else Loc.t("coop_err_connect")
			if G != null and G.hud != null:
				G.hud.toast(status_msg, 4.0)
			_ws = null
			if G != null and G.menu != null and G.menu.visible:
				G.menu.rebuild.call_deferred()

func _handle_unexpected_disconnect(reason: String) -> void:
	var was_active := active
	disconnect_net()
	if G != null and G.hud != null:
		G.hud.toast(reason, 5.0)
	if was_active and G != null:
		G._quit_to_menu()

# ---------------- Room Settings (Ajustes de sala) ----------------

func apply_cfg(new_cfg: Dictionary, broadcast := true) -> void:
	cfg = _clean_cfg(new_cfg)
	save_profile()
	if active and G != null:
		G.raining = bool(cfg["rain"])
		if not bool(cfg["police"]) and G.police != null:
			G.police.reset()
		if bool(cfg["free_money"]):
			G.money = maxi(G.money, 9999)
		if G.hud != null:
			G._refresh_counts()
		if not is_host:
			if absf(G.clock - float(cfg["hour"])) > 0.25 and not bool(cfg["clock_speed"]):
				G.set_time(float(cfg["hour"]))
	if broadcast and is_host and connected:
		broadcast_cfg()

func apply_hour_now(h: float) -> void:
	cfg["hour"] = clampf(h, 0.0, 23.99)
	save_profile()
	if active and G != null:
		G.set_time(float(cfg["hour"]))
		if is_host and connected:
			send_env(true)
			broadcast_cfg()

func apply_house_state(st: int) -> void:
	if G == null:
		return
	var e := clampi(st, 0, 5)
	if G.get("casa") != null and G.casa.has_method("set_state"):
		G.casa.set_state(e)
	var cf = G.world.get("casa_fuera") if G.get("world") != null else null
	if cf != null and cf.has_method("set_state"):
		cf.set_state(e)

# ---------------- Vehicles Registry & Co-Pilot ----------------

func _clear_remote_spawned_cars() -> void:
	for cid in _remote_spawned_cars.keys():
		var c = _remote_spawned_cars[cid]
		if G != null and c != null:
			G.cars.erase(c)
		car_by_id.erase(cid)
		if c != null:
			id_by_car.erase(c)
		if c != null and is_instance_valid(c):
			c.queue_free()
	_remote_spawned_cars.clear()
	_spawning_remote_cars.clear()

func register_cars() -> void:
	_clear_remote_spawned_cars()
	car_by_id.clear()
	id_by_car.clear()
	car_owners.clear()
	remote_car_tfs.clear()
	riding_as_passenger = null
	_next_dyn_car_id = 1
	if G == null:
		return
	for i in range(mini(10, G.cars.size())):
		var c = G.cars[i]
		if c != null and is_instance_valid(c):
			var cid := "c_%d" % i
			car_by_id[cid] = c
			id_by_car[c] = cid
	if G.get("cuartel_coche") != null and G.cuartel_coche.get("car") != null:
		var cc = G.cuartel_coche.car
		if is_instance_valid(cc) and not id_by_car.has(cc):
			car_by_id["cuartel_0"] = cc
			id_by_car[cc] = "cuartel_0"
	if G.get("koke") != null:
		var klist: Array = []
		if G.koke.get("car") != null:
			klist.append(G.koke.car)
		var fl = G.koke.get("fleet")
		if fl is Array:
			for fc in fl:
				klist.append(fc)
		for j in range(klist.size()):
			var kc = klist[j]
			if kc != null and is_instance_valid(kc) and not id_by_car.has(kc):
				var kcid := "koke_%d" % j
				car_by_id[kcid] = kc
				id_by_car[kc] = kcid

func ensure_car_id(c) -> String:
	if c == null or not is_instance_valid(c):
		return ""
	if id_by_car.has(c):
		return String(id_by_car[c])
	var cid := "dyn_%d_%d" % [my_id, _next_dyn_car_id]
	_next_dyn_car_id += 1
	car_by_id[cid] = c
	id_by_car[c] = cid
	return cid

func car_id_of(c) -> String:
	return String(id_by_car.get(c, ""))

func register_car_id(cid: String, c) -> void:
	if cid == "" or c == null or not is_instance_valid(c):
		return
	car_by_id[cid] = c
	id_by_car[c] = cid

func unregister_cars_prefix(prefix: String) -> void:
	for cid in car_by_id.keys():
		if String(cid).begins_with(prefix):
			var c = car_by_id[cid]
			car_by_id.erase(cid)
			if c != null:
				id_by_car.erase(c)
			car_owners.erase(cid)
			remote_car_tfs.erase(cid)

func car_has_remote_driver(c) -> bool:
	if c != null and G != null and G.get("coop_local") != null and G.coop_local.active and G.coop_local.has_driver(c):
		return true
	var cid := car_id_of(c)
	if cid == "":
		return false
	var drv := int((car_owners.get(cid, {}) as Dictionary).get("driver", 0))
	return drv > 0 and drv != my_id

func car_has_remote_passenger(c) -> bool:
	if c != null and G != null and G.get("coop_local") != null and G.coop_local.active and G.coop_local.has_passenger(c):
		return true
	var cid := car_id_of(c)
	if cid == "":
		return false
	var pax := int((car_owners.get(cid, {}) as Dictionary).get("passenger", 0))
	return pax > 0 and pax != my_id

func is_car_remote_controlled(c) -> bool:
	return car_has_remote_driver(c)

func enter_passenger(c) -> bool:
	if c == null or not is_instance_valid(c) or G == null:
		return false
	if car_has_remote_passenger(c):
		if G.hud != null:
			G.hud.toast(Loc.t("coop_seat_full"), 2.5)
		return false
	riding_as_passenger = c
	G.player.knock_clear()
	G.player.visible = false
	G.player.collision_layer = 0
	G.player.collision_mask = 0
	c.seat(my_look(), 1)
	if G.hud != null:
		G.hud.speed_slot.visible = false
	G._vehicle_context_changed()
	Sfx.beep(180.0, 0.08)
	_send_state_now()
	return true

func exit_passenger() -> void:
	if riding_as_passenger == null:
		return
	var c = riding_as_passenger
	riding_as_passenger = null
	if is_instance_valid(c):
		c.seat({}, 1)
		G.player.p = G._free_side(c)
		G.player.h = c.h
	G.player.collision_layer = 4
	G.player.collision_mask = G.ON_FOOT_MASK
	G.player.visible = true
	G.cam.near = 0.3
	G.cam.fov = float(Settings.data["fov"])
	G._vehicle_context_changed()
	Sfx.beep(140.0, 0.08)
	_send_state_now()

func _unfreeze_all_remote_cars() -> void:
	for cid in car_by_id:
		var c = car_by_id[cid]
		if c != null and is_instance_valid(c):
			if c.freeze_mode == RigidBody3D.FREEZE_MODE_KINEMATIC and c.freeze:
				c.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
				c.freeze = false
				c.set_physics_process(true)
				c.park()

func _sync_car_riders(cid: String) -> void:
	var c = car_by_id.get(cid)
	if c == null or not is_instance_valid(c):
		return
	var own: Dictionary = car_owners.get(cid, {})
	var drv_id: int = int(own.get("driver", 0))
	var pax_id: int = int(own.get("passenger", 0))
	if drv_id == 0:
		if G.in_car != c and not (c.riders[0] as Dictionary).is_empty():
			c.seat({}, 0)
	elif drv_id != my_id and peers.has(drv_id):
		c.seat(peers[drv_id]["look"], 0)
	if pax_id == 0:
		if riding_as_passenger != c and not (c.riders[1] as Dictionary).is_empty():
			c.seat({}, 1)
	elif pax_id != my_id and peers.has(pax_id):
		c.seat(peers[pax_id]["look"], 1)

# ---------------- Peers Management ----------------

func _on_peer_join(info: Dictionary) -> void:
	var pid := int(info.get("id", 0))
	if pid <= 0 or pid == my_id or peers.has(pid):
		return
	var col: Color = PEER_COLORS[(pid - 1) % PEER_COLORS.size()]
	var pdict := {
		"id": pid,
		"name": String(info.get("name", "Vecino %d" % pid)),
		"look": info.get("look", {}) if info.get("look") is Dictionary else {},
		"chara": null,
		"label": null,
		"p": G.player.p if G != null and G.player != null else Vector2.ZERO,
		"target_p": G.player.p if G != null and G.player != null else Vector2.ZERO,
		"h": 0.0,
		"target_h": 0.0,
		"y": 0.0,
		"target_y": 0.0,
		"spd": 0.0,
		"mv": false,
		"car": "",
		"seat": -1,
		"set": "",
		"chat_t": 0.0,
		"color": col,
	}
	peers[pid] = pdict
	if active:
		_spawn_peer_avatar.call_deferred(pdict)
	if G != null and G.hud != null and active:
		G.hud.toast(Loc.t("coop_joined_toast") % pdict["name"], 3.5)
	if G != null and G.menu != null and G.menu.visible and G.menu.page in ["coop_players", "pause"]:
		G.menu.rebuild.call_deferred()

func _spawn_peer_avatar(pdict: Dictionary) -> void:
	if G == null or not active or pdict.get("chara") != null:
		return
	if not peers.has(int(pdict.get("id", 0))):
		return
	var ch := Chara.new()
	G.add_child(ch)
	var raw_look = pdict.get("look")
	var lk: Dictionary = raw_look if (raw_look is Dictionary and (raw_look as Dictionary).has("shirt")) else Creator.look(Creator.defaults())
	ch.setup(lk)
	ch.collision_layer = 0
	ch.collision_mask = 0
	ch.p = pdict["p"]
	ch.h = pdict["h"]
	ch.sync()
	var lbl := Label3D.new()
	lbl.text = String(pdict["name"])
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = false
	lbl.pixel_size = 0.0045
	lbl.font_size = 38
	lbl.modulate = Color.WHITE
	lbl.outline_modulate = pdict["color"]
	lbl.outline_size = 8
	lbl.position = Vector3(0.0, 2.2, 0.0)
	ch.add_child(lbl)
	pdict["chara"] = ch
	pdict["label"] = lbl

func ensure_peer_avatars() -> void:
	for pid in peers:
		_spawn_peer_avatar(peers[pid])

func _on_peer_left(pid: int) -> void:
	if not peers.has(pid):
		return
	var pdict: Dictionary = peers[pid]
	var nm: String = String(pdict.get("name", ""))
	var old_car := String(pdict.get("car", ""))
	if old_car != "":
		_release_peer_from_car(pid, old_car)
	var ch = pdict.get("chara")
	if ch != null and is_instance_valid(ch):
		ch.queue_free()
	peers.erase(pid)
	if G != null and G.get("ajedrez") != null:
		G.ajedrez.on_coop_peer_left(pid, nm)
	if G != null and G.get("xandro") != null:
		G.xandro.on_coop_peer_left(pid)
	if G != null and G.hud != null and active:
		G.hud.toast(Loc.t("coop_left_toast") % nm, 3.5)
	if G != null and G.menu != null and G.menu.visible and G.menu.page in ["coop_players", "pause"]:
		G.menu.rebuild.call_deferred()

func _clear_peers() -> void:
	for pid in peers.keys():
		var ch = peers[pid].get("chara")
		if ch != null and is_instance_valid(ch):
			ch.queue_free()
	peers.clear()

func _release_peer_from_car(pid: int, cid: String) -> void:
	if not car_owners.has(cid):
		return
	var own: Dictionary = car_owners[cid]
	var was_driver := int(own.get("driver", 0)) == pid
	if was_driver:
		own["driver"] = 0
		remote_car_tfs.erase(cid)
		var c = car_by_id.get(cid)
		if c != null and is_instance_valid(c):
			if riding_as_passenger == c:
				exit_passenger()
			c.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
			c.freeze = false
			c.set_physics_process(true)
			c.set_lights(false, false)
			c.turbo = false
			c.park()
	if int(own.get("passenger", 0)) == pid:
		own["passenger"] = 0
	if int(own.get("driver", 0)) == 0 and int(own.get("passenger", 0)) == 0:
		car_owners.erase(cid)
	_sync_car_riders(cid)

# ---------------- Main Tick & Messages ----------------

func my_set_id() -> String:
	if G == null or not G.indoors or G.entradas == null:
		return ""
	return G.entradas.set_id_of(G.inside_of)

func set_pos_of(set_id: String, fallback: Vector2) -> Vector2:
	if set_id == "" or G == null or G.entradas == null:
		return fallback
	return G.entradas.door_of_set_id(set_id, fallback)

func tick(dt: float) -> void:
	if transport == "direct" and is_host:
		_tick_direct_server()
		_tick_lan_beacon(dt)
	if _lan_rx != null and G != null and G.menu != null and G.menu.visible and G.menu.page == "coop_lan":
		_lan_ui_t += dt
		if _lan_ui_t >= 1.5:
			_lan_ui_t = 0.0
			var before_n := _lan_rooms.size()
			var rooms_now := scan_lan_rooms()
			if rooms_now.size() != before_n:
				G.menu.rebuild.call_deferred()
	if _ws != null:
		_tick_ws_client(dt)
	if not active or not connected or G == null:
		return
	if G.player == null:
		return
	_state_t += dt
	if _state_t >= 1.0 / STATE_HZ:
		_state_t = 0.0
		_send_state_now()
	if is_host:
		_env_t += dt
		if _env_t >= 1.0 / ENV_HZ:
			_env_t = 0.0
			send_env(false)
	_tick_remote_avatars(dt)
	_tick_remote_cars(dt)

func _send_state_now() -> void:
	if not connected or not active or G == null or G.player == null:
		return
	var seat := -1
	var cid := ""
	var p_now: Vector2 = G.player.p
	var y_now: float = G.player.y
	var h_now: float = G.player.h
	var spd_now := 0.0
	var mv_now := false
	var c = null
	if G.in_car != null and is_instance_valid(G.in_car):
		c = G.in_car
		seat = 0
		cid = ensure_car_id(c)
		p_now = c.p
		h_now = c.h
		spd_now = c.vel.length()
	elif riding_as_passenger != null and is_instance_valid(riding_as_passenger):
		c = riding_as_passenger
		seat = 1
		cid = car_id_of(c)
		p_now = c.p
		h_now = c.h
		G.player.p = c.p
	else:
		var vel2 := Vector2(G.player.velocity.x, G.player.velocity.z)
		spd_now = vel2.length()
		mv_now = spd_now > 0.2
	var d := {
		"p": [snappedf(p_now.x, 0.01), snappedf(p_now.y, 0.01)],
		"y": snappedf(y_now, 0.01),
		"h": snappedf(h_now, 0.002),
		"spd": snappedf(spd_now, 0.05),
		"mv": mv_now,
		"car": cid,
		"seat": seat,
		"set": my_set_id(),
	}
	if seat == 0 and cid != "" and c != null:
		var rot: Vector3 = c.global_rotation
		var pos3: Vector3 = c.global_position
		d["car_kind"] = c.kind
		d["car_paint"] = c.paint
		d["car_tf"] = [
			snappedf(pos3.x, 0.01), snappedf(pos3.y, 0.01), snappedf(pos3.z, 0.01),
			snappedf(rot.x, 0.002), snappedf(rot.y, 0.002), snappedf(rot.z, 0.002),
			snappedf(c.linear_velocity.x, 0.05), snappedf(c.linear_velocity.z, 0.05),
			c.lit, c.turbo,
		]
	elif seat < 0 and G.player != null:
		d["ks"] = G.player.knock_state
		d["rub"] = G.player.rub_t > 0.0
		if G.player.is_knocked():
			d["fa"] = snappedf(G.player.fall_a, 0.02)
			d["ft"] = snappedf(G.player.fall_t, 0.02)
			d["fu"] = G.player.fall_up
			d["ff"] = snappedf(G.player._fall_from, 0.02)
	send_event("state", d)

func send_env(force := false) -> void:
	if not connected or not is_host or G == null:
		return
	send_event("env", {
		"clock": snappedf(G.clock, 0.001),
		"weekday": G.weekday,
		"rain": G.raining,
		"force": force,
	})

func send_bat_swing() -> void:
	if connected and active:
		send_event("bat_swing", {})

func send_player_hit(target_peer_id: int, vel2: Vector2, vy: float, spin: float, kind := "bat") -> void:
	if not connected or not active or not bool(cfg.get("friendly_fire", true)):
		return
	var now := Time.get_ticks_msec()
	if int(_peer_hit_cool.get(target_peer_id, 0)) > now - 600:
		return
	_peer_hit_cool[target_peer_id] = now
	send_event("player_hit", {
		"vx": snappedf(vel2.x, 0.02),
		"vz": snappedf(vel2.y, 0.02),
		"vy": snappedf(vy, 0.02),
		"sp": snappedf(spin, 0.02),
		"k": kind,
	}, target_peer_id)

func send_bat_hit(target_peer_id: int, dir: Vector2) -> void:
	var sp := randf_range(5.0, 8.0) * (1.0 if randf() < 0.5 else -1.0)
	send_player_hit(target_peer_id, dir * 4.4, 3.4, sp, "bat")

## A quick-chat line: one of CHAT_KEYS goes as the key, and each game says it in its own language (a player in Spanish
## got a Japanese line as squares, the CJK font only loads in ja: Worldbuilding, 5 Dec 2026). Anything else goes as
## it is (and so it is read: older games, the tests).
func send_chat(text: String) -> void:
	if not connected or not active or G == null or G.player == null:
		return
	var keyed: bool = text in CHAT_KEYS
	if G.hud != null:
		G.hud.toast("%s: %s" % [profile_name, Loc.t(text) if keyed else text], 3.0)
	send_event("chat", {"k": text} if keyed else {"txt": text})

func send_horn(c) -> void:
	if not connected or not active:
		return
	var cid := car_id_of(c)
	if cid != "":
		send_event("horn", {"car": cid})

func _on_msg(from_id: int, ev: String, d) -> void:
	if not (d is Dictionary):
		d = {}
	match ev:
		"state":
			_handle_state(from_id, d)
		"env":
			_handle_env(d)
		"bat_swing":
			if peers.has(from_id) and peers[from_id]["chara"] != null and is_instance_valid(peers[from_id]["chara"]):
				peers[from_id]["chara"].swing_bat()
		"bat_hit":
			if bool(cfg.get("friendly_fire", true)) and G != null and G.in_car == null and riding_as_passenger == null:
				G._coop_knocked(Vector2(float(d.get("dx", 1.0)), float(d.get("dz", 0.0))) * 4.4, 3.4, 6.5, "bat")
		"player_hit":
			if bool(cfg.get("friendly_fire", true)) and G != null and G.in_car == null and riding_as_passenger == null:
				G._coop_knocked(Vector2(float(d.get("vx", 3.0)), float(d.get("vz", 0.0))), float(d.get("vy", 3.4)), float(d.get("sp", 6.5)), String(d.get("k", "bat")))
		"chat":
			var ck := String(d.get("k", ""))
			var txt := String(Loc.t(ck)) if ck in CHAT_KEYS else String(d.get("txt", "")).substr(0, 80)
			if txt != "" and peers.has(from_id):
				var pd: Dictionary = peers[from_id]
				if pd.get("label") != null and is_instance_valid(pd["label"]):
					pd["label"].text = "%s\n«%s»" % [pd["name"], txt]
					pd["chat_t"] = 4.0
				if G != null and G.hud != null:
					G.hud.toast("%s: %s" % [pd["name"], txt], 3.5)
		"horn":
			var cid := String(d.get("car", ""))
			var c = car_by_id.get(cid)
			if c != null and is_instance_valid(c) and G != null and G.player != null and c.p.distance_to(G.player.p) < 60.0:
				Sfx.horn_down(c.kind)
				get_tree().create_timer(0.18).timeout.connect(Sfx.horn_up)
		_:
			if ev.begins_with("chess_") and G != null and G.get("ajedrez") != null:
				G.ajedrez.on_coop_event(ev, from_id, d)
			elif ev.begins_with("race_") and G != null and G.get("xandro") != null:
				G.xandro.on_coop_event(ev, from_id, d)

func _handle_state(from_id: int, d: Dictionary) -> void:
	if not peers.has(from_id):
		return
	var pd: Dictionary = peers[from_id]
	var parr: Array = d.get("p", [0.0, 0.0])
	if parr.size() >= 2:
		pd["target_p"] = Vector2(float(parr[0]), float(parr[1]))
	pd["target_y"] = float(d.get("y", 0.0))
	pd["target_h"] = float(d.get("h", 0.0))
	pd["spd"] = float(d.get("spd", 0.0))
	pd["mv"] = bool(d.get("mv", false))
	pd["set"] = String(d.get("set", ""))
	pd["ks"] = String(d.get("ks", ""))
	pd["rub"] = bool(d.get("rub", false))
	if pd["ks"] != "":
		pd["fa"] = float(d.get("fa", 0.0))
		pd["ft"] = float(d.get("ft", 0.0))
		pd["fu"] = bool(d.get("fu", true))
		pd["ff"] = float(d.get("ff", 0.0))
	var old_car := String(pd.get("car", ""))
	var old_seat := int(pd.get("seat", -1))
	var new_car := String(d.get("car", ""))
	var new_seat := int(d.get("seat", -1))
	if old_car != "" and (old_car != new_car or old_seat != new_seat):
		_release_peer_from_car(from_id, old_car)
	pd["car"] = new_car
	pd["seat"] = new_seat
	if new_car != "" and (new_seat == 0 or new_seat == 1):
		var own: Dictionary = car_owners.get(new_car, {"driver": 0, "passenger": 0})
		if new_seat == 0:
			own["driver"] = from_id
		else:
			own["passenger"] = from_id
		car_owners[new_car] = own
		_sync_car_riders(new_car)
		if new_seat == 0 and d.has("car_tf") and d["car_tf"] is Array:
			var tf: Array = d["car_tf"]
			if tf.size() >= 10:
				remote_car_tfs[new_car] = {
					"pos": Vector3(float(tf[0]), float(tf[1]), float(tf[2])),
					"rot": Vector3(float(tf[3]), float(tf[4]), float(tf[5])),
					"vx": float(tf[6]),
					"vz": float(tf[7]),
					"lit": bool(tf[8]),
					"turbo": bool(tf[9]),
					"driver": from_id,
					"kind": String(d.get("car_kind", "panda")),
					"paint": int(d.get("car_paint", 0)),
				}
				var cur_c = car_by_id.get(new_car)
				if cur_c == null or not is_instance_valid(cur_c):
					if not _spawning_remote_cars.has(new_car):
						_spawning_remote_cars[new_car] = true
						_spawn_remote_car.call_deferred(new_car)

func _spawn_remote_car(cid: String) -> void:
	_spawning_remote_cars.erase(cid)
	if G == null or not active or not connected or not remote_car_tfs.has(cid):
		return
	var cur = car_by_id.get(cid)
	if cur != null and is_instance_valid(cur):
		return
	var st: Dictionary = remote_car_tfs[cid]
	var kind := String(st.get("kind", "panda"))
	if not CarS.SPECS.has(kind):
		kind = "panda"
	var paint := int(st.get("paint", 0))
	var pos: Vector3 = st["pos"]
	var rot: Vector3 = st["rot"]
	var c = CarS.new()
	G.add_child(c)
	c.setup(kind, paint, Vector2(pos.x, pos.z), rot.y)
	c.global_position = pos
	c.global_rotation = rot
	c.p = Vector2(pos.x, pos.z)
	c.h = rot.y
	c.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	c.freeze = true
	c.set_physics_process(false)
	c.dozing = false
	G.cars.append(c)
	car_by_id[cid] = c
	id_by_car[c] = cid
	_remote_spawned_cars[cid] = c
	_sync_car_riders(cid)

func _handle_env(d: Dictionary) -> void:
	if is_host or G == null:
		return
	var srv_clock := float(d.get("clock", G.clock))
	var srv_wd := int(d.get("weekday", G.weekday))
	var force := bool(d.get("force", false))
	if force or G.weekday != srv_wd or absf(G.clock - srv_clock) > 0.05:
		G.weekday = srv_wd
		G.set_time(srv_clock)
	G.raining = bool(d.get("rain", G.raining))

func _tick_remote_avatars(dt: float) -> void:
	var local_set := my_set_id()
	var k := 1.0 - exp(-14.0 * dt)
	for pid in peers:
		var pd: Dictionary = peers[pid]
		var ch = pd.get("chara")
		if ch == null or not is_instance_valid(ch):
			continue
		var in_car_now: bool = int(pd.get("seat", -1)) >= 0 and String(pd.get("car", "")) != ""
		var same_set: bool = String(pd.get("set", "")) == local_set
		ch.visible = (not in_car_now) and same_set
		var tp: Vector2 = pd["target_p"]
		if (pd["p"] as Vector2).distance_to(tp) > 12.0:
			pd["p"] = tp
		else:
			pd["p"] = (pd["p"] as Vector2).lerp(tp, k)
		pd["h"] = lerp_angle(float(pd["h"]), float(pd["target_h"]), k)
		pd["y"] = lerpf(float(pd["y"]), float(pd["target_y"]), k)
		ch.p = pd["p"]
		ch.h = pd["h"]
		ch.y = pd["y"]
		ch.sync()
		if ch.visible:
			var ks := String(pd.get("ks", ""))
			if ks == "fly":
				pd["_was_knocked"] = true
				ch.tumble_pose(float(pd.get("fa", 0.0)))
				if ch.vis.rotation != Vector3.ZERO:
					ch.vis.rotation = Vector3.ZERO
				ch._hl.position = Vector3(-ch._hx - 0.12, 1.12, 0.12)
				ch._hr.position = Vector3(ch._hx + 0.12, 1.12, 0.12)
				ch.dazed(false)
			elif ks == "down":
				pd["_was_knocked"] = true
				ch.fall_pose(float(pd.get("ft", 0.0)), bool(pd.get("fu", true)), float(pd.get("ff", 0.0)))
			else:
				if bool(pd.get("_was_knocked", false)):
					pd["_was_knocked"] = false
					ch.stand_up()
				if bool(pd.get("rub", false)):
					ch.rub_t = maxf(ch.rub_t, 0.25)
				ch.anim(bool(pd["mv"]), dt, float(pd["spd"]))
		var ct := float(pd.get("chat_t", 0.0))
		if ct > 0.0:
			ct -= dt
			pd["chat_t"] = ct
			if ct <= 0.0 and pd.get("label") != null and is_instance_valid(pd["label"]):
				pd["label"].text = String(pd["name"])

func _tick_remote_cars(dt: float) -> void:
	var k := 1.0 - exp(-15.0 * dt)
	for cid in remote_car_tfs:
		var c = car_by_id.get(cid)
		if c == null or not is_instance_valid(c):
			continue
		if G.in_car == c:
			continue
		var st: Dictionary = remote_car_tfs[cid]
		if c.freeze_mode != RigidBody3D.FREEZE_MODE_KINEMATIC or not c.freeze:
			c.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			c.freeze = true
			c.set_physics_process(false)
			c.dozing = false
		c.global_position = c.global_position.lerp(st["pos"], k)
		var q_cur := Quaternion.from_euler(c.global_rotation)
		var q_tgt := Quaternion.from_euler(st["rot"])
		c.global_rotation = q_cur.slerp(q_tgt, k).get_euler()
		c.p = Vector2(c.global_position.x, c.global_position.z)
		c.h = c.global_rotation.y
		c.vel = Vector2(float(st["vx"]), float(st["vz"]))
		c.set_lights(bool(st["lit"]), true)
		c.turbo = bool(st["turbo"])
		c.boosting = bool(st["turbo"])
		if bool(cfg.get("friendly_fire", true)) and G != null and G.player != null and G.in_car == null and riding_as_passenger == null and not G.player.is_knocked() and G.player.knock_cool <= 0.0 and not G.indoors:
			var spd: float = c.vel.length()
			if spd > 4.5:
				var f := Vector2(sin(c.h), cos(c.h))
				for o in [c.off, -c.off]:
					var q: Vector2 = c.p + f * o
					var nv: Vector2 = G.player.p - q
					if nv.length_squared() <= (c.r + 0.5) * (c.r + 0.5):
						G._coop_knocked(c.vel * 0.9 + nv, 5.0 + spd * 0.35, randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0), "car")
						break

## Marks for minimap.gd & big map: [{p, name, color, indoors}]
func map_marks() -> Array:
	var out: Array = []
	if not active:
		return out
	if G != null and G.get("coop_local") != null and G.coop_local.active:
		out.append_array(G.coop_local.local_map_marks())
	if not connected:
		return out
	var local_set := my_set_id()
	for pid in peers:
		var pd: Dictionary = peers[pid]
		var pset := String(pd.get("set", ""))
		var pos: Vector2 = pd["p"] if pset == local_set else set_pos_of(pset, pd["p"])
		out.append({
			"id": pid,
			"p": pos,
			"name": String(pd["name"]),
			"color": pd["color"],
			"indoors": pset != "" and pset != local_set,
		})
	return out
