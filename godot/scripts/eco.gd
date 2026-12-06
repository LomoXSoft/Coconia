extends RefCounted
## El Ecoletas (the user, 28 Nov 2026): the story's mission after Xandro's first race. "Es ecologista, con coleta y gafas.
## Ropa tipo cáñamo/marrón reciclado. Concejal de Medioambiente. Se insinúa pero no se dice que fuma porros."
##
##   - he turns up under the town hall's arches once Xandro's first race is won (a giver's mark on the map). If you have
##     not gone to see him CALL_AFTER_H game hours later he rings: Alberto gave him your number, "aquí todo el mundo
##     tiene el Guasap de todo el mundo";
##   - face to face: he has followed your civic doings and is proud of the young caring for the town. His errand (an
##     offer, as the story's are): fifteen masks for the old, because the fumes of the González de la Ruz' oil mill are
##     not very harmful, but just enough, and the town being all old folk they are dropping like flies;
##   - you talk to the neighbours: about half the old ones take one and the rest give you some daft excuse; anybody
##     who is not old takes it badly ("¿tú me ves cara de viejo?"). Only the ones taken count, each neighbour is asked
##     once, and after two noes in a row the next old one says yes (so it never drags);
##   - back with him: ten Puntos Cívicos, and would you pick up the dog muck you see about, while you are at it: that
##     opens the dog muck (cacas.gd).
## Never in the Modo Golismeo. It takes the errand slot (G.side {id: "eco"}); the count is kept in G.stats, so a game
## loaded mid-way, or the errand dropped because the main story took over, goes on where it was.
##
## Kept in G.stats: "eco_seen" (game hours when he turned up), "eco_called", "eco_met", "eco_on" (the errand taken),
## "eco_masks" (how many taken), "eco_done".

const LOOK := {"top": 12, "shirt": 0xa38c5e, "shirt2": 0xcdb88c, "skin": 0xe2b089, "hair": 0x5a3e26, "hair_style": 5,
	"brows": 1, "eyes": 2, "eye_color": 0x4a6a3a, "face": 9, "glasses": 1, "earrings": 3, "shoe_type": 2, "shoes": 0xd8c49a,
	"build": 0.95, "scale": 1.02, "hat": ""}      # (provisional, not approved: a hemp-khaki hoodie, the ponytail, round wire glasses, esparto alpargatas)
const CALL_AFTER_H := 2.0       # game hours from his turning up to his ring, if you have not been
const NEED := 15                # masks to hand out
const PC := 10                  # what it is worth
const ALONG := 12.0             # where he stands: metres along the town hall's front from its middle (by the noticeboard)...
const OUT := 2.0                # ...and out into the square
const TITLE := "eco_title"
const Chara = preload("res://scripts/chara.gd")
const Parts = preload("res://scripts/parts.gd")
const MASK_COL := 0xf4f6f7

var G
var n                           # himself (npc.gd)
var _t := 0.0
var _rung := false
var _noes := 0                  # old neighbours in a row who said no
var _hint_t := 0.0

func setup(game) -> void:
	G = game
	var at := home()
	n = G._make_npc("ecoletas", LOOK.duplicate(), "adult_m", at[0])
	n.still = true
	n.h = at[1]
	n.home = n.p
	n.sync()
	place_npc()

## [where he stands, which way he faces]: under the town hall's arches, looking out over the square
static func home() -> Array:
	var th: Dictionary = MapData.townhall
	if not th.has("m"):
		return [MapData.poi("Plaza del Ayuntamiento"), 0.0]
	var m := Vector2(th["m"][0], th["m"][1])
	var tu := Vector2(th["u"][0], th["u"][1]).normalized()
	var out := Vector2(-tu.y, tu.x)
	if (MapData.poi("Plaza del Ayuntamiento") - m).dot(out) < 0.0:
		out = -out
	return [m + tu * ALONG + out * OUT, atan2(out.x, out.y)]

func now_h() -> float:
	return float(G.day_n) * 24.0 + float(G.clock)

func unlocked() -> bool:
	return G != null and not G.chavisca and G.get("xandro") != null and G.xandro.mission_won()

func met() -> bool:
	return bool(G.stats.get("eco_met", false))

func done() -> bool:
	return bool(G.stats.get("eco_done", false))

func active() -> bool:
	return G.side != null and String(G.side.get("id", "")) == "eco"

func masks() -> int:
	return int(G.stats.get("eco_masks", 0))

func place_npc() -> void:
	if n == null or not is_instance_valid(n):
		return
	var show := unlocked()
	n.away = not show
	n.visible = show

## a game loaded: the call asked for again, if it was never answered
func restore() -> void:
	_rung = false
	_noes = 0
	place_npc()

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = 1.0
	if not unlocked():
		return
	if n != null and is_instance_valid(n) and n.away:
		place_npc()
	if not G.stats.has("eco_seen"):              # he has turned up: his mark is on the map (marcas.gd, givers)
		G.stats["eco_seen"] = now_h()
		return
	var calm: bool = (G.phase == "free" or (G.phase == "play" and not G.in_mission())) and G.dlg == null and not G.cine_lock
	if not met() and not bool(G.stats.get("eco_called", false)) and not _rung and calm and now_h() >= float(G.stats["eco_seen"]) + CALL_AFTER_H:
		_rung = true
		G.llamadas.ring({"npc": "ecoletas", "lines": "eco_call", "plain": true, "free_hands": true, "valid": func(): return not met(), "after": _called})
	# the errand taken and not finished, with the slot free again (a game loaded, or the story had it dropped): on it goes
	if bool(G.stats.get("eco_on", false)) and not done() and G.side == null and calm and not G.in_mission():
		G.side = {"id": "eco", "stage": "back" if masks() >= NEED else "masks", "who": "ecoletas"}
		G._show_step()
		show()                                   # (after it: in the free phase _show_step writes only the day's leaf)
	if active() and String(G.side["stage"]) == "masks":
		_hint_t -= 1.0
		if _hint_t <= 0.0:
			_hint_t = 3.0
			show()                               # (the arrow on the nearest old neighbour you have not asked)

func _called() -> void:
	G.stats["eco_called"] = true
	G.folk.meet("ecoletas")
	G.hud.toast(Loc.t("t_eco_call"), 6.0)
	Sfx.jingle([392, 523, 659], 0.08)
	G._show_step()

## for the marks (marcas.gd): him, while he has something for you
func givers(free_hands: bool) -> Array:
	if n == null or not is_instance_valid(n) or not unlocked() or done():
		return []
	if active() and String(G.side["stage"]) == "back":
		return [n]
	if free_hands and not bool(G.stats.get("eco_on", false)):
		return [n]
	return []

## the objective and the arrow while the errand is on
func show() -> void:
	if not active():
		return
	if String(G.side["stage"]) == "back":
		G.hud.set_objective(G._tag(), Loc.t("obj_eco_back"))
		G.set_target(n.p, false)
		G.target_follow = n                      # (the arrow keeps on him wherever he is: it was left where he stood at the last mask; the user, 5 Dec 2026)
		return
	G.hud.set_objective(G._tag(), Loc.t("obj_eco_masks") % [masks(), NEED])
	var best = null
	var bd := 1e9
	var from: Vector2 = G.player.p
	for o in G.npcs:
		if not is_instance_valid(o) or o.id != "" or o.away or not o.visible or not _old(o) or o.has_meta("eco_asked"):
			continue
		var d: float = (o.p as Vector2).distance_to(from)
		if d < bd and d < 160.0:
			bd = d
			best = o
	G.set_target(best.p if best != null else null, false)

## the errand dropped (the main story took over): the count stays, and it goes on afterwards (tick)
func abort() -> void:
	if active():
		G.side = null

static func _old(o) -> bool:
	return String(o.voice) in ["old_m", "old_f"]

static func _fem(o) -> bool:
	return String(o.voice).ends_with("_f")

## talking to somebody: true if it was ours (him; or, with the masks on you, any neighbour who is not somebody)
func talk(who) -> bool:
	if who == null or not unlocked():
		return false
	if who == n:
		_talk_him()
		return true
	if active() and String(G.side["stage"]) == "masks" and who.id == "" and not (String(who.voice) in ["kid", "goat"]):
		_ask_mask(who)
		return true
	return false

func _talk_him() -> void:
	var name: String = n.shown_name()
	if done():
		var pool: Array = Loc.t("eco_chat")
		G.say(name, [pool.pick_random()], n.voice)
		return
	if active():
		if String(G.side["stage"]) == "back":
			_reward()
		else:
			G.say(name, [Loc.t("eco_busy") % [masks(), NEED]], n.voice)
		return
	if bool(G.stats.get("eco_on", false)):       # (taken, the slot busy with something else for now)
		G.say(name, [Loc.t("eco_busy") % [masks(), NEED]], n.voice)
		return
	var lines: Array = Loc.t("eco_ask") if met() else Loc.t("eco_intro")
	G.stats["eco_met"] = true
	G.folk.meet("ecoletas")
	G.say(name, lines, n.voice, func():
		G._offer(n, Loc.t(TITLE), _begin, false, "step", func(): G._show_step()))      # (turned down: his "reject_ecoletas", game.gd _offer_no)

func _begin() -> void:
	G.stats["eco_on"] = true
	G.say(n.shown_name(), Loc.t("eco_go"), n.voice, func():
		G.side = {"id": "eco", "stage": "back" if masks() >= NEED else "masks", "who": "ecoletas"}      # ("who": the rounds keep him at his spot meanwhile)
		G.hud.show_card(Loc.t(TITLE), "")
		Sfx.jingle([392, 523, 659, 784])
		G._show_step()
		show())

func _ask_mask(o) -> void:
	var who: String = G.generic_name(o)
	var fem := _fem(o)
	if o.has_meta("eco_asked"):
		G.say(who, [Loc.speaker(Loc.t("eco_mask_again").pick_random(), fem)], o.voice)
		return
	o.set_meta("eco_asked", true)
	if not _old(o):                              # "¿tú me ves cara de viejo?"
		G.say(who, [Loc.speaker(Loc.t("eco_mask_young").pick_random(), fem)], o.voice)
		return
	if _noes < 2 and randf() < 0.5:              # half of them: some daft excuse (never three in a row)
		_noes += 1
		G.say(who, [Loc.speaker(Loc.t("eco_mask_excuse").pick_random(), fem)], o.voice)
		return
	_noes = 0
	G.say(who, [Loc.speaker(Loc.t("eco_mask_yes").pick_random(), fem)], o.voice, func():
		G.stats["eco_masks"] = masks() + 1
		_wear_mask(o)
		Sfx.jingle([659, 880], 0.06)
		if masks() >= NEED:
			G.side["stage"] = "back"
			G.hud.toast(Loc.t("t_eco_all"), 5.0)
		else:
			G.hud.toast(Loc.t("t_eco_mask") % [masks(), NEED], 2.6)
		show())

## the mask on, for as long as they are about: white cloth over the mouth and the chin, curved round the head and pulled
## down under the nose (as the old here wear them), with its two loops back to the ears. On the head (chara.gd neck),
## so it turns with it; the head is the figures' own ball of half a metre at 1.38 m (chara.gd _head_pt).
static var _mask_mesh: ArrayMesh

static func _wear_mask(o) -> void:
	if o == null or not is_instance_valid(o) or o.get("neck") == null or o.has_meta("eco_mask"):
		return
	if _mask_mesh == null:
		_mask_mesh = _make_mask()
	var mi := MeshInstance3D.new()
	mi.name = "eco_mask"
	mi.mesh = _mask_mesh
	mi.material_override = Parts.mat(MASK_COL)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.neck.add_child(mi)
	o.set_meta("eco_mask", true)

## (below the nose, which is at 1.345 m: from the chin, 40 degrees below the head's middle, to 11 below; fuller in the
## middle, where the cloth stands off the mouth, and enough off the face for a moustache or a beard under it)
const MASK_B := 1.0             # half its width round the head (radians: about 57 degrees each way)
const MASK_LOW := -40.0
const MASK_HIGH := -11.0

static func _make_mask() -> ArrayMesh:
	var centre := Vector3(0.0, 1.38, 0.0)
	var nb := 14
	var ne := 6
	var rows: Array = []
	for j in range(ne + 1):
		var t := float(j) / float(ne)
		var e: float = lerpf(MASK_LOW, MASK_HIGH, t)
		var row: Array = []
		for i in range(nb + 1):
			var b: float = lerpf(-MASK_B, MASK_B, float(i) / float(nb))
			var off: float = 0.034 + 0.026 * cos(b * 1.2) * sin(PI * t)
			row.append(Chara._head_pt(b, e, 0.5 + off))
		rows.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(ne):
		for i in range(nb):
			var a: Vector3 = rows[j][i]
			var b2: Vector3 = rows[j][i + 1]
			var c: Vector3 = rows[j + 1][i]
			var d: Vector3 = rows[j + 1][i + 1]
			for q in [a, c, b2, b2, c, d]:          # (clockwise seen from in front, both halves of the quad)
				st.set_normal(((q as Vector3) - centre).normalized())
				st.add_vertex(q)
	var mesh: ArrayMesh = st.commit()
	# the loops to the ears, along the head from the top and bottom corners
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		for e0 in [MASK_HIGH + 2.0, MASK_LOW + 4.0]:
			var pts: Array = []
			var rx: Array = []
			var ry: Array = []
			for k in range(6):
				var u := float(k) / 5.0
				pts.append(Chara._head_pt(side * lerpf(MASK_B, 1.62, u), lerpf(e0, -8.0, u), lerpf(0.534, 0.508, u)))
				rx.append(0.011)
				ry.append(0.007)
			Chara._add_face_tube(st2, pts, rx, ry, false, 5)
	return st2.commit(mesh)

func _reward() -> void:
	var name: String = n.shown_name()
	G.say(name, Loc.t("eco_done"), n.voice, func():
		G.side = null
		G.stats["eco_done"] = true
		G.stats["eco_on"] = false
		G.folk.add("ecoletas", 10)
		G.stats["bolsas"] = true                  # his reusable bags, a key item: with them the dog muck can be picked up (cacas.gd)
		G.add_pc(PC, true)
		G.hud.stamp(Loc.t("stamp_done"))
		Sfx.jingle([523, 659, 784, 1047], 0.12)
		G._mission_done()
		if G.get("cacas") != null:
			G.cacas.opened()
		G._show_step())
