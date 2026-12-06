extends RefCounted
## The sets of the places you walk into stand off the map, out in the fields, and from the fields they could be seen and
## bumped into (the user, 30 Nov 2026, with a picture: "El interior del polideportivo está dentro de la zona jugable
## del juego"). So each one is there only while you are in it: hidden, with nothing of it to hit nor to stand on (its
## bodies taken out of the physics, its floors for the feet made nothing) and its people hidden and still, for as long
## as you are outside it. You are in it when you came in by its door (game.inside_of), or when you or the camera were
## put down in it at a stroke (a scene, a test) and are still there. Walking into its patch of field from outside, it
## stays away: there is nothing there.
## The two sets that already did this on their own (the football ground's, camponuevo_dentro.gd, and the Sala
## Cavernas's, cuevas_dentro.gd) keep doing it; only their people are hidden from here, by whether the set is shown.

const MARGIN := 3.0            # round each set's own patch, for whoever is standing at its edge
const JUMP := 30.0             # moved further than this between two looks: put there, not walked there
const FAR_ROAD := 60.0         # a set's pieces lie further than this from any street (MapData.road_edge_dist reads up to 99)
const NEAR_DOOR := 200.0       # ...and within this of where you come in
const TOO_BIG := 450.0         # a piece wider than this is no part of a room (a sky, a ground to the horizon): left out
const NPC_EVERY := 0.5         # how often the people are told which set they stand in

var G
var sets: Array = []           # {root, units: what is shown and hidden, rect: Rect2 (x, z), big: Rect2, own: bool (does it itself), shown: bool}
var _known := {}               # root -> its entry ({} for one that is not a set off the map)
var _pending: Array = []       # [root, where you come in] still to be measured, one a tick
var _list_t := 0.0
var _npc_t := 0.0
var _last_pp := Vector2.INF
var _last_eye := Vector2.INF

## (in the self-test the sets' own checks measure them from outside, door or no door: there they stay as they are,
## but for the test of this, `apartes`, and whoever turns it on)
var on := true

func setup(game) -> void:
	G = game
	var args := OS.get_cmdline_user_args()
	if args.has("--selftest") and not args.has("--apartes"):
		on = false

## the node a place hangs from: the set itself, or the set a second door of it belongs to
static func root_of(place) -> Node3D:
	var n = place
	while n != null and not (n is Node3D):
		n = n.get_parent()
	return n

## [root, where you come in] for every place with a set
func _roots() -> Array:
	var out: Array = []
	if G.entradas == null:
		return out
	var places: Array = G.entradas.shops()
	for k in ["maxiprecio", "tetoqa", "pisacastana", "optica", "tinf_optica"]:      # (shops() leaves out the clothes shops still shut to you)
		var w = G.world.get(k) if G.world != null else null
		if w != null and w.get("dentro") != null:
			places.append(w.dentro)
	var seen := {}
	for pl in places:
		if pl == null or not is_instance_valid(pl) or not (pl.get("in_spawn") is Vector2):
			continue
		var r := root_of(pl)
		if r != null and not seen.has(r):
			seen[r] = true
			out.append([r, pl.in_spawn])
	return out

static func _pieces(u: Node, kind: String) -> Array:
	var out: Array = u.find_children("*", kind, true, false)
	if u.is_class(kind):
		out.append(u)
	return out

## the patch of ground (x, z) of what is drawn of a node; empty if nothing is
static func patch(u: Node) -> Rect2:
	var any := false
	var rect := Rect2()
	for vi in _pieces(u, "GeometryInstance3D"):
		var a: AABB = (vi as GeometryInstance3D).global_transform * (vi as GeometryInstance3D).get_aabb()
		if a.size.x > TOO_BIG or a.size.z > TOO_BIG:
			continue
		var q := Rect2(a.position.x, a.position.z, a.size.x, a.size.z)
		rect = q if not any else rect.merge(q)
		any = true
	return rect if any else Rect2()

## out there in the fields, by its door, and not too big to be a room
static func _away(rect: Rect2, door: Vector2) -> bool:
	if rect.size.x > TOO_BIG or rect.size.y > TOO_BIG:
		return false
	var c := rect.get_center()
	return c.distance_to(door) < NEAR_DOOR and MapData.road_edge_dist(c) >= FAR_ROAD

## A set whose every piece is out there goes as a whole; one that also keeps pieces in the town (V.I.P.'s, the
## Recress's: their fronts) has only the pieces out by its door hidden, its direct children one by one.
func _measure(r: Node3D, door: Vector2) -> void:
	if not is_instance_valid(r) or _known.has(r):
		return
	var whole := patch(r)
	if whole.size == Vector2.ZERO:
		return                                    # (nothing drawn of it yet: looked at again with the next list)
	var units: Array = []
	var rect := Rect2()
	var any := false
	if _away(whole, door):
		units = [r]
		rect = whole
		any = true
	else:
		for u in r.get_children():
			if not (u is Node3D):
				continue
			var q := patch(u)
			if q.size == Vector2.ZERO:
				var at: Vector3 = (u as Node3D).global_position
				if Vector2(at.x, at.z).distance_to(door) >= NEAR_DOOR * 0.5:
					continue
				q = Rect2(Vector2(at.x, at.z), Vector2.ZERO)       # (a light, an empty holder: by where it is)
			elif not _away(q, door):
				continue
			units.append(u)
			rect = q if not any else rect.merge(q)
			any = true
	if not any or not _away(rect, door):
		_known[r] = {}                            # (in the town: not one of these)
		return
	var own: bool = r.get("shown") != null or r.get("peek") != null
	var e := {"root": r, "units": units, "rect": rect, "big": rect.grow(MARGIN), "own": own, "shown": true, "extra": []}
	# the solids of a place built with the kit (obra.gd) hang from the world, not from the set: its body, when every
	# piece of it is out there with the set
	var b = r.get("body")
	if b is CollisionObject3D and is_instance_valid(b) and not r.is_ancestor_of(b):
		var all_in := true
		var wide: Rect2 = rect.grow(20.0)
		for cs in (b as Node).find_children("*", "CollisionShape3D", true, false):
			var at: Vector3 = (cs as Node3D).global_position
			if not wide.has_point(Vector2(at.x, at.z)):
				all_in = false
				break
		if all_in:
			e["extra"] = [b]
	_known[r] = e
	sets.append(e)

func tick(dt: float) -> void:
	if G == null or G.player == null or not on:
		return
	_list_t -= dt
	if _list_t <= 0.0:                            # (now and then: sets come with the places, some of them late)
		_list_t = 5.0
		for rd in _roots():
			var r0 = rd[0]
			if not _known.has(r0) and not _pending.any(func(x): return x[0] == r0):
				_pending.append(rd)
	if not _pending.is_empty():
		var rd: Array = _pending.pop_front()
		_measure(rd[0], rd[1])
	var pp: Vector2 = G.in_car.p if G.in_car != null else G.player.p
	var eye := pp
	var cam: Camera3D = G.get_viewport().get_camera_3d() if G.is_inside_tree() else null
	if cam != null:
		eye = Vector2(cam.global_position.x, cam.global_position.z)
	var put_p: bool = _last_pp == Vector2.INF or pp.distance_to(_last_pp) > JUMP
	var put_e: bool = _last_eye == Vector2.INF or eye.distance_to(_last_eye) > JUMP
	_last_pp = pp
	_last_eye = eye
	var inside = root_of(G.inside_of) if bool(G.indoors) and G.inside_of != null and is_instance_valid(G.inside_of) else null
	for e in sets:
		var r: Node3D = e["root"]
		if not is_instance_valid(r):
			continue
		if e["own"]:
			e["shown"] = r.visible
			continue
		var big: Rect2 = e["big"]
		var want: bool = r == inside
		if not want and big.has_point(pp) and (put_p or e["shown"]):
			want = true
		if not want and big.has_point(eye) and (put_e or e["shown"]):
			want = true
		if want != e["shown"]:
			_show(e, want)
	_npc_t -= dt
	if _npc_t <= 0.0:
		_npc_t = NPC_EVERY
		_mark_people()

## shown or away: what is drawn, what can be hit, and the floors people stand on
func _show(e: Dictionary, on: bool) -> void:
	e["shown"] = on
	for u in e["units"]:
		if not is_instance_valid(u):
			continue
		(u as Node3D).visible = on
	for b in bodies_of(e):
		if on:
			if b.has_meta("apartes_pm"):
				b.process_mode = int(b.get_meta("apartes_pm"))
				b.remove_meta("apartes_pm")
		elif not b.has_meta("apartes_pm"):
			b.set_meta("apartes_pm", b.process_mode)
			b.process_mode = Node.PROCESS_MODE_DISABLED     # (a body whose processing is off is out of the physics)
	var big: Rect2 = e["big"]
	for d in MapData.decks:
		if not (d is Dictionary) or not d.has("o") or not big.has_point(d["o"]):
			continue
		var key := "r2" if d.has("poly") else "half"
		if on:
			if d.has("apartes_was"):
				d[key] = d["apartes_was"]
				d.erase("apartes_was")
		elif not d.has("apartes_was"):
			d["apartes_was"] = d.get(key, 0.0)
			d[key] = 0.0
	MapData._deck_n = -1                          # (the decks' grid is made again, each deck by its reach as it is now)

## who stands in which set (their figure is hidden and left still while it is away: game.gd's people loop)
func _mark_people() -> void:
	for n in G.npcs:
		if n.away:
			continue
		var at = null
		for e in sets:
			if (e["big"] as Rect2).has_point(n.p):
				at = e
				break
		n.aparte = at

## everything of a set that can be hit
func bodies_of(e: Dictionary) -> Array:
	var out: Array = []
	for u in e["units"]:
		if is_instance_valid(u):
			out.append_array(_pieces(u, "CollisionObject3D"))
	for b in e["extra"]:
		if is_instance_valid(b):
			out.append(b)
	return out

## (tests) the entry for a set, or null
func entry(r) -> Variant:
	var e = _known.get(r)
	return e if e != null and not (e as Dictionary).is_empty() else null

## (tests) whether a set is out of the way just now
func away(r) -> bool:
	var e = entry(r)
	return e != null and not bool(e["shown"])
