extends Node
## Developer check: plays Day 0 from start to bed by teleporting between objectives.
##   godot --path godot -- --selftest            (add --shots to save screenshots into godot/shots/)

const Creator = preload("res://scripts/creator.gd")
const CarS = preload("res://scripts/car.gd")
const ObraS = preload("res://scripts/obra.gd")

var g
var fails := 0
var shots := false

func _ready() -> void:
	g = get_parent()
	g.dwell = 0.0                                  # (a mission's circle counts at once here)
	shots = OS.get_cmdline_user_args().has("--shots")
	var interactive := OS.get_cmdline_user_args().has("--manual") and (OS.get_cmdline_user_args().has("--boxeo") or OS.get_cmdline_user_args().has("--motin") or OS.get_cmdline_user_args().has("--rally"))
	if DisplayServer.get_name() != "headless" and not interactive:      # (a test's window takes no keys: whatever is being typed on the PC meanwhile went to it, and pressed through its menus)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	_run.call_deferred()

## (n ticks as they were at 60 a second, at the rate the game runs now: 30 on a phone since 30 Nov 2026)
func _tk(n: int) -> int:
	return roundi(n * Engine.physics_ticks_per_second / 60.0)

func _frames(n: int) -> void:
	await get_tree().create_timer(n / 30.0).timeout   # time-based, so it behaves the same at any frame rate

func _check(cond: bool, what: String) -> void:
	print(("  ok    " if cond else "  FAIL  ") + what)
	if not cond:
		fails += 1
		if g != null and g.get("player") != null and g.get("menu") != null:      # (how the game stood: most failures of a full run are what an earlier check left behind)
			print("  ..    (%s; menu %s %s, talk %s, call %s, side %s, riot %s, at %s)" % [_why_still(), g.menu.visible, g.menu.page, g.dlg != null,
				"none" if g.phone_call == null else "%s on %s" % [str(g.phone_call.get("npc", "?")), str(g.phone_call.get("on", "?"))],
				g.side != null, str(g.motin.get("stage")) if g.get("motin") != null else "?", g.player.p])

## a check with nothing to look at in this town (no hand-built house, no garage with a bay): said, not counted
func _skipped(what: String) -> void:
	print("  --    not checked: " + what)

func _skip_dialog(take := true) -> void:
	var guard := 0
	var this_one = g.dlg                    # only the conversation on screen now, not whatever it leads to
	while g.dlg != null and is_same(g.dlg, this_one) and guard < 60:
		g.dlg["cool"] = 0.0
		g.dialog_advance()
		guard += 1
	if take and g.menu.visible and g._choice.get("offer", false):       # a mission is being offered: take it
		g._choose(0)
	await _frames(3)

func _shot(name: String) -> void:
	if not shots:
		return
	await _frames(20)
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	get_viewport().get_texture().get_image().save_png("res://shots/%s.png" % name)

## a long, wide, straight piece of real street: {p: start, u: direction}
func _long_street() -> Dictionary:
	for s in MapData.segs:
		if MapData.drivable(s) and s.a.distance_to(s.b) > 70.0 and float(MapData.clr[s.na]) > 5.0 and float(MapData.clr[s.nb]) > 5.0 and s.a.length() < 900.0:
			_tow_away(s)
			return {"p": s.a, "u": (s.b - s.a).normalized()}
	return g.places["home"]

## a long, wide, straight stretch of street with nothing built close to it: somewhere to measure things
func _clear_street():
	for s in MapData.segs:
		if MapData.drivable(s) and s.road["k"] == 0 and s.a.distance_to(s.b) > 95.0 and MapData.fitted_hw(s) >= 3.4 and s.a.length() < 900.0 and float(MapData.clr[s.na]) > 5.0 and float(MapData.clr[s.nb]) > 5.0:
			_tow_away(s)
			return s
	return null

## cars are parked about the town at random: clear away any that happen to be standing in the street we measure on
func _tow_away(s) -> void:
	var u: Vector2 = (s.b - s.a).normalized()
	for c in g.cars.duplicate():
		if c == g.in_car or c == g.paca_car:
			continue
		var rel: Vector2 = c.p - s.a
		var along := rel.dot(u)
		if along > -30.0 and along < s.a.distance_to(s.b) + 30.0 and absf(rel.dot(Vector2(-u.y, u.x))) < 9.0:
			g.cars.erase(c)
			c.queue_free()

## Vehicles on a job stop for nobody: a tow truck on its way to a breakdown sends a neighbour in the road flying, and
## it is not your doing. But it still brakes for you.
func _duty_checks() -> void:
	var seg = _clear_street()
	if seg == null:
		return
	var u: Vector2 = (seg.b - seg.a).normalized()
	g.set_time(11.0)
	g.police.reset()
	g.traffic.clear()
	g.tow.clear()
	g.traffic._spawn_t = 99999.0
	if g.in_car != null:
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
	var rightv := Vector2(-u.y, u.x)
	var lane := clampf(MapData.fitted_hw(seg) * 0.3, 0.6, 1.25)
	g.player.p = seg.a + u * 30.0 + rightv * (MapData.fitted_hw(seg) + 3.0)        # on the pavement, watching
	await _frames(10)
	var e: Dictionary = g.traffic.add("grua", 0, seg.na, seg.nb)
	e["job"] = true
	e["route"] = []
	var truck = e["car"]
	truck.place(seg.a + u * 4.0 + rightv * lane, atan2(u.x, u.y))
	var man = g.spawn_neighbour(seg.a + u * 34.0 + rightv * lane, true)
	man.still = true
	man.home = man.p
	var heat: float = g.police.heat
	var bumped: int = g.bumped
	var flung: int = g.duty_flung
	var slowest := 99.0
	var flew := false
	for i in range(8 * 60):
		await get_tree().physics_frame
		if truck.p.distance_to(seg.a) > 16.0 and truck.p.distance_to(seg.a) < 34.0:
			slowest = minf(slowest, truck.vel.length())
		flew = flew or man.state == "fly"
		if truck.p.distance_to(seg.a) > 40.0:
			break
	_check(flew and g.duty_flung > flung and slowest > 4.0 and g.police.heat == heat and g.bumped == bumped,
		"a tow truck on a job does not brake for a neighbour in the road: off they fly (%s; slowest %.1f m/s on the way), and it is not on you (heat %.0f -> %.0f)" % [man._label.text if man.is_barking() else "-", slowest, heat, g.police.heat])
	g.npcs.erase(man)
	man.queue_free()
	# but you, standing in the road, it does stop for
	g.traffic.clear()
	await _frames(5)
	var e2: Dictionary = g.traffic.add("grua", 0, seg.na, seg.nb)
	e2["job"] = true
	e2["route"] = []
	var t2 = e2["car"]
	t2.place(seg.a + u * 4.0 + rightv * lane, atan2(u.x, u.y))
	g.player.p = seg.a + u * 30.0 + rightv * lane
	var you_flew := false
	for i in range(8 * 60):
		await get_tree().physics_frame
		g.player.p = seg.a + u * 30.0 + rightv * lane
		you_flew = you_flew or t2.p.distance_to(seg.a) > 30.5
	_check(not you_flew and t2.p.distance_to(g.player.p) < 12.0, "but it does stop for you (%.1f m short)" % t2.p.distance_to(g.player.p))
	g.traffic.clear()
	g.player.p = seg.a + u * 30.0 + rightv * (MapData.fitted_hw(seg) + 3.0)

## a car that gets nowhere for half a minute: the driver rings for the tow truck, and it comes
func _tow_checks(opposite := false) -> void:
	var seg = _clear_street()
	if seg == null:
		return
	var u: Vector2 = (seg.b - seg.a).normalized()
	var rightv := Vector2(-u.y, u.x)
	g.set_time(11.0)
	g.police.reset()
	g.traffic.clear()
	g.tow.clear()
	g.traffic._spawn_t = 99999.0
	if g.in_car != null:
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
	g.player.p = seg.a + u * 39.0 + rightv * (MapData.fitted_hw(seg) + 2.0)        # on the pavement, watching
	g.player.h = atan2(u.x, u.y)
	g.cam_yaw = g.player.h + 0.35
	g.cam_pitch = 0.16
	g.indoors = false
	await _frames(20)
	var people: int = g.npcs.size()
	var e: Dictionary = g.traffic.add("panda", 0, seg.na, seg.nb)
	var victim = e["car"]
	victim.place(seg.a + u * 48.0 + rightv * 1.0, atan2(u.x, u.y))
	e["halt"] = true                             # it will not budge
	e["mark"] = victim.p
	e["idle"] = 29.6
	await _frames(40)
	_check(not g.traffic.list.has(e) and g.tow.jobs.size() == 1 and g.npcs.size() == people + 1, "a car that has got nowhere for 30 seconds: the driver gets out")
	if g.tow.jobs.is_empty():
		return
	var job: Dictionary = g.tow.jobs[0]
	var driver = job["driver"]
	if opposite:
		job["retry"] = 99999.0                   # (we send the truck ourselves, from the far end of the street)
	_check(job["state"] == "call" and driver.phone and driver.p.distance_to(victim.p) < 4.5 and (driver.p - victim.p).dot(u) > 1.0, "stands in front of it and gets a phone out")
	await _frames(40)
	_check(driver.is_barking(), "and talks into it (%s)" % driver._label.text)
	await _shot("tow_1_call")
	var hooked := false
	var truck = null
	var spawn_far := 0.0
	var spawn_seen := false
	for i in range(9 * 60):
		await get_tree().physics_frame
		if truck == null and job["truck"] != null:           # (it may set out the moment the call ends)
			truck = job["truck"]["car"]
			spawn_far = truck.p.distance_to(g.player.p)
			spawn_seen = g.sees(truck.p)
	_check(job["state"] == "wait" and not driver.phone, "then waits by the car")
	# (how much choice the truck has here: at a town's edge there are few corners, and cars are parked on them at random)
	var corners := 0
	var unseen := 0
	var free := 0
	for nd in range(MapData.nodes.size()):
		var np: Vector2 = MapData.nodes[nd]
		var nd_far: float = np.distance_to(victim.p)
		if nd_far < 70.0 or nd_far > 170.0 or float(MapData.clr[nd]) <= 2.6:
			continue
		corners += 1
		if np.distance_to(g.player.p) >= 60.0 and not g.sees(np):
			unseen += 1
			if g.tow._room_at(np) and g.tow._route_to_car(np, victim.p).size() >= 2:
				free += 1
	print("  ..    corners the truck may set out from, 70 to 170 m off: %d, %d of them out of sight, %d of those free and with a way here (it has called %d times)" % [corners, unseen, free, int(job.get("calls", 0))])
	if opposite:
		var te: Dictionary = g.traffic.add("grua", 0, seg.nb, seg.na)
		te["job"] = true
		te["route"] = []
		job["truck"] = te
		job["t"] = 0.0
		job["route_t"] = 6.0
		job["close_t"] = 0.0
	for i in range(150 * 60):
		await get_tree().physics_frame
		if truck == null and job["truck"] != null:
			truck = job["truck"]["car"]
			spawn_far = truck.p.distance_to(g.player.p)
			spawn_seen = g.sees(truck.p)
		if job["state"] == "tow" or not g.tow.jobs.has(job):
			hooked = job["state"] == "tow"
			break
		if truck != null and i % 300 == 0 and OS.get_cmdline_user_args().has("--traza"):
			var close: Array = []
			for o in g.traffic._obs:
				if o[4] != truck and (o[0] as Vector2).distance_to(truck.p) < 9.0:
					close.append("%s %s%s" % [["car", "person", "fixed"][o[3]], str((o[0] as Vector2).round()), (" " + str(o[4].kind) + (" parked" if g.cars.has(o[4]) else "")) if o[4] != null and o[4] != g.player else ""])
			print("  tow trace %3d s: truck at %s, %.1f m/s, %.0f m to go, wait %.1f stuck %.1f tries %d rev %.1f dbg %s | near: %s" % [i / 60, str(truck.p), truck.vel.length(), truck.p.distance_to(victim.p),
				job["truck"]["wait"], job["truck"]["stuck"], job["truck"].get("tries", 0), job["truck"].get("rev", 0.0), str(job["truck"].get("dbg", "")), str(close)])
	_check(truck != null and truck.kind == "grua" and (opposite or (spawn_far > 60.0 and not spawn_seen)), "a tow truck sets out from somewhere you cannot see (%.0f m away)" % spawn_far)
	if not hooked and truck != null:             # (who is it waiting for? the nearest people to its nose)
		var who: Array = []
		for n in g.npcs:
			if n.visible and not n.away and n.p.distance_to(truck.p) < 9.0:
				who.append("%s%s %s %.1f m %s" % [n.id if n.id != "" else "neighbour", " (still)" if n.still else "", n.state, n.p.distance_to(truck.p), str(n.p)])
		print("  tow: in the way? %s | player %s %.1f m from the truck, in a car: %s | driver of the job %s" % [str(who), str(g.player.p), g.player.p.distance_to(truck.p), g.in_car != null, str(job["driver"].p) if job["driver"] != null else "-"])
	_check(hooked and victim.freeze and victim.global_position.y - MapData.height(victim.p) > 0.2, "it reaches the car and winches it on (by the %s)%s" % ["nose" if job["front"] else "tail", "" if hooked else " -- %s, truck %.0f m away at %.0f, %.0f doing %.1f m/s, %s" % [job["state"], truck.p.distance_to(victim.p) if truck != null else -1.0, truck.p.x if truck != null else 0.0, truck.p.y if truck != null else 0.0, truck.forward_speed() if truck != null else 0.0, str({"halt": job["truck"].get("halt"), "wait": snappedf(job["truck"]["wait"], 0.1), "stuck": snappedf(job["truck"]["stuck"], 0.1), "rev": snappedf(job["truck"]["rev"], 0.1), "tries": job["truck"]["tries"], "route": (job["truck"]["route"] as Array).size(), "dbg": job["truck"].get("dbg", ""), "upright": snappedf(truck.global_transform.basis.y.y, 0.01), "off": snappedf(truck.global_position.y - MapData.height(truck.p), 0.01)}) if job["truck"] != null else "no truck"]])
	if not hooked:
		return
	_check(not g.traffic.on_duty(job["truck"]), "with the car on the hook it is in no hurry: it drives like anybody again (brakes for neighbours)")
	await _shot("tow_2_hooked")
	var from_p: Vector2 = truck.p
	var gap := 0.0
	var away_t := 0.0
	for i in range(25 * 60):                     # (a neighbour crossing in front of it holds it up, as it should: give it time)
		await get_tree().physics_frame
		if not g.tow.jobs.has(job):
			break
		away_t += 1.0 / 60.0
		gap = maxf(gap, Vector2(victim.global_position.x, victim.global_position.z).distance_to(truck.p))
		if i == 70:
			await _shot("tow_3_towing")
		if i >= 8 * 60 and truck.p.distance_to(from_p) > 15.0:
			break
	_check(truck.p.distance_to(from_p) > 15.0 and gap < 8.0 and not driver.visible, "and drives off with it on the hook, the driver in the cab (%.0f m in %.0f s; %s)" % [truck.p.distance_to(from_p), away_t, str({"halt": job["truck"].get("halt"), "wait": snappedf(job["truck"]["wait"], 0.1), "stuck": snappedf(job["truck"]["stuck"], 0.1), "rev": snappedf(job["truck"]["rev"], 0.1), "tries": job["truck"]["tries"], "route": (job["truck"]["route"] as Array).size(), "a": job["truck"]["a"], "b": job["truck"]["b"], "v": snappedf(truck.forward_speed(), 0.1), "dbg": job["truck"].get("dbg", ""), "slope": snappedf(MapData.normal(truck.p).y, 0.001), "up": snappedf(truck.global_transform.basis.y.y, 0.01)})])
	if g.tow.jobs.has(job):
		job["dest"] = truck.p                    # (as if the garage were right here)
		await _frames(10)
	_check(not g.tow.jobs.has(job) and g.cars.has(victim) and not victim.freeze and victim.hp == victim.spec["hp"] and g.npcs.size() == people and not job["truck"].has("job"), "at the garage the car is left parked and mended, and the truck goes about its business")
	# where it takes them: the nearest of the repair points the map has (props.gd repairs: its garages, its fuel stations)
	var nearest_ok: bool = not g.props.repairs.is_empty()
	for r in g.props.repairs:
		var from: Vector2 = (r["p"] as Vector2) + Vector2(30, 10)
		var got: Vector2 = g.tow._garage(from)
		if g.props.repairs.any(func(o): return (o["p"] as Vector2).distance_to(from) < got.distance_to(from) - 0.01):
			nearest_ok = false
	_check(nearest_ok, "the tow truck takes a car to the nearest of the repair points the map has (%d)" % g.props.repairs.size())
	if g.garages.is_empty():
		_skipped("the garages you drive into (the map has none with a bay)")
	else:
		await _garage_bay_checks()
	# far away and unseen, the whole scene is simply cleared
	var e2: Dictionary = g.traffic.add("z15", 0, seg.na, seg.nb)
	var job2: Dictionary = g.tow.breakdown(e2["car"])
	g.traffic.list.erase(e2)
	g.player.p = seg.a + u * 30.0 - rightv * 400.0
	await _frames(20)
	_check(not g.tow.jobs.has(job2) and not is_instance_valid(job2["car"]) or job2["car"].is_queued_for_deletion(), "a breakdown nobody is near or looking at is quietly cleared away")
	g.player.p = g.places["home"]["p"]
	g.tow.clear()
	g.traffic.clear()
	g.traffic._spawn_t = 1.0

## The houses built by hand (casas.gd, from the map's `houses`): each one built, on the frame the map gives it, with walls
## and openings of its own; its front on its street's side and out of the road; and nobody walks through it. A house the
## map has and nobody has described yet (no line in casas_calles.gd, no function of its own) is named: it has no pieces.
func _casas_checks() -> void:
	if MapData.houses.is_empty():
		_skipped("the houses built by hand: this town has none yet (the map's `houses` is empty)")
		return
	var Short = load("res://scripts/casas_calles.gd")
	var space := get_tree().root.get_world_3d().direct_space_state
	var thin: Array = []
	var undescribed: Array = []
	var in_road: Array = []
	var open: Array = []
	var painted: Array = []
	var nearest := 99.0
	var not_these: Array[RID] = []          # (what the square, the clock and the church stand before a front is not the front: a bench, a tree in its box)
	for place in [g.world.get("plaza"), g.world.get("reloj"), g.world.get("iglesia")]:
		if place != null and place.body != null:
			not_these.append(place.body.get_rid())
	for casa in g.world.casas:
		var cid := String(casa.id)
		# no ordinary front of the bake has been left standing where it is
		var mid: Vector2 = casa.spot(casa.length / 2.0, 0.0)
		for style in range(MapData.walls.size()):
			var w: Array = MapData.walls[style]
			for o2 in range(0, w.size(), 7):
				var a := Vector2(w[o2], w[o2 + 1])
				var b := Vector2(w[o2 + 2], w[o2 + 3])
				if a.distance_to(b) > 3.0 and absf((b - a).normalized().dot(casa.u)) > 0.95 and Geometry2D.get_closest_point_to_segment(mid, a, b).distance_to(mid) < 1.0 and not painted.has(cid):
					painted.append(cid)
		if casa.boxes < 4:                      # (a blank whitewashed wall on its skirting under its tiles is 5: Calle Cristo 12)
			thin.append("%s: %d" % [cid, casa.boxes])
		if not (casa.has_method("_" + cid) or casa.SPECS.has(cid) or Short.HOUSES.has(cid) or Short.ADOSADOS.has(cid) or Short.ROSAS.has(cid)
				or Short.CIERRES.has(cid) or Short.HILERA21.has(cid)):
			undescribed.append(cid)
		var L: float = casa.length
		var before: Vector2 = casa.spot(L / 2.0, 0.3)
		var room: float = MapData.road_edge_dist(before)
		if MapData.road_hit != null:            # (to the asphalt as it is drawn, narrower than the street's nominal width where the fronts close in: the Calle Cristo is 7.5 m wide on paper and 4.4 m between fronts at its far end)
			room = MapData.seg_point(MapData.road_hit, before).distance_to(before) - MapData.fitted_hw(MapData.road_hit)
		nearest = minf(nearest, room)
		if room <= 0.0:
			in_road.append("%s: %.1f m" % [cid, room])
		for k in [0.2, 0.5, 0.8]:
			var from: Vector3 = MapData.at(casa.spot(L * k, 3.0), 1.0)
			var to: Vector3 = MapData.at(casa.spot(L * k, -4.0), 1.0)
			to.y = from.y
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1, not_these))
			var reach := 3.0 - from.distance_to(hit["position"]) if not hit.is_empty() else -4.0      # how far out from the front line you are stopped (under 0: inside it)
			if reach < -2.0 or reach > 0.8:
				open.append("%s at %.1f m along: %.2f m" % [cid, L * k, reach])
	_check(g.world.casas.size() == MapData.houses.size() and thin.is_empty(),
		"%d houses built by hand, each on the frame the map gives it, each with its walls and openings (too little of %s; with no line in casas_calles.gd nor a function of their own: %s)" % [
		g.world.casas.size(), str(thin) if not thin.is_empty() else "none", str(undescribed) if not undescribed.is_empty() else "none"])
	_check(in_road.is_empty(), "the front of each stands out of its street's asphalt as it is drawn (the nearest to it is %.1f m off; in it: %s)" % [nearest, str(in_road) if not in_road.is_empty() else "none"])
	_check(open.is_empty(), "and each front stops whoever walks into it from the street, at a fifth, a half and four fifths of its length (not so: %s)" % (str(open) if not open.is_empty() else "none"))
	_check(painted.is_empty(), "the bake has left no painted front standing where a house built by hand goes (it has at: %s)" % (str(painted) if not painted.is_empty() else "none"))
	# a house the map hands over before anybody has written its line: nothing of it is drawn (a gap in the street, its
	# block as solid as ever: the block's outline is what stops you) and nothing breaks; the first check above names it
	var blank: Dictionary = (MapData.houses[0] as Dictionary).duplicate(true)
	blank["id"] = "nobody_has_described_this_one"
	var ghost = load("res://scripts/casas.gd").new()
	ghost.build(g.world, blank)
	_check(ghost.boxes == 0 and ghost.get_child_count() == 0, "a house of the map with no line yet is built of nothing and breaks nothing: %d pieces, %d meshes (the street shows a gap there; the block stays solid)" % [ghost.boxes, ghost.get_child_count()])
	ghost.free()

## The town clock's tower (reloj.gd): built where the map says, out of every street, solid on its four sides, known to
## the map (nobody is set down or parked in it), and its two dials telling the game's time.
func _reloj_checks() -> void:
	var rl = g.world.reloj
	if rl == null:
		_skipped("the town clock's tower: this town has none (no `reloj` frame nor a place of kind \"tower\" in the map)")
		return
	_check(rl.pieces > 150 and rl.top > 14.0 and rl.top < 19.0 and absf(rl.level - MapData.height(rl.where)) < 1.0,
		"the town clock is built by hand at (%.1f, %.1f): %d pieces, %.1f m across its foot, %.1f m to the cross, on the ground there (%.2f m over its middle)" % [
		rl.where.x, rl.where.y, rl.pieces, rl.a0 * 2.0, rl.top, rl.level - MapData.height(rl.where)])
	var nearest := 99.0
	for q in rl.yard:
		nearest = minf(nearest, MapData.road_edge_dist(q))
	_check(rl.yard.size() == 4 and nearest >= 0.2, "none of its four corners stands in a street: the nearest to the asphalt is %.1f m off" % nearest)
	var space := get_tree().root.get_world_3d().direct_space_state
	var stops: Array = []
	for n: Vector2 in [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0)]:
		var from: Vector3 = MapData.at(rl.spot(n.x * (rl.a0 + 5.0), n.y * (rl.a0 + 5.0)), 1.0)
		var to: Vector3 = MapData.at(rl.where, 1.0)
		to.y = from.y
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
		stops.append(5.0 - from.distance_to(hit["position"]) if not hit.is_empty() else -9.0)
	_check(stops.all(func(s): return absf(s) < 0.2), "it stops whoever walks into it, on each of its four sides (stopped %s m from each face)" % str(stops.map(func(s): return snappedf(s, 0.01))))
	var room: float = MapData.room_at(rl.spot(0.0, rl.a0 + 1.0))
	var inside: float = MapData.room_at(rl.where)
	_check(absf(room - 1.0) < 0.15 and inside <= rl.a0 + 0.01, "and the map knows it is there: a metre out of its door the nearest wall is %.2f m off (so nobody is set down or parked in it)" % room)
	g.world.set_clock(3.0)
	var at_three: Array = []
	for pair in g.world._hands:
		at_three.append([snappedf(rad_to_deg(pair[0].rotation.z), 0.1), snappedf(rad_to_deg(pair[1].rotation.z), 0.1)])
	g.world.set_clock(9.5)
	var hour_hand: float = rad_to_deg(g.world._hands[0][0].rotation.z) if not g.world._hands.is_empty() else 0.0
	g.world.set_clock(g.clock)
	_check(at_three == [[-90.0, 0.0], [-90.0, 0.0]] and absf(wrapf(hour_hand + 285.0, -180.0, 180.0)) < 0.1, "its two dials tell the game's time: at three both hour hands point to the three and the minutes' stand upright (%s)" % str(at_three))


## The clock's square (plaza.gd): its ground is what the map leaves between the fronts and the streets, the tower
## stands on it, and all that stands on it -- benches, trees in their boxes, lamps -- is off every street and every wall,
## solid, and its lamps are lit with the town's.
func _plaza_checks() -> void:
	var pz = g.world.plaza
	if pz == null:
		_skipped("the clock's square: this town has none (no clock's tower in the map to start it from)")
		return
	var rl = g.world.reloj
	var on_it: bool = pz.floor_ring.size() >= 3 and Geometry2D.is_point_in_polygon(pz._m(-9.0, 0.0), pz.floor_ring) and (rl == null or Geometry2D.is_point_in_polygon(rl.spot(0.0, rl.a0 + 1.0), pz.floor_ring))
	_check(on_it and pz.area > 450.0 and pz.area < 7000.0 and pz.pieces > 300,
		"the clock's square is laid on the ground the map leaves it: %d m2 between the fronts and the streets, %d pieces, the tower's door on it; and %d m2 more of setts in %d pieces between the map's outline of it and the fronts" % [int(pz.area), pz.pieces, int(pz.beyond_area), pz.beyond.size()])
	var lo := INF
	var hi := -INF
	for q in pz.floor_ring:
		lo = minf(lo, MapData.height(q))
		hi = maxf(hi, MapData.height(q))
	_check(pz.benches >= 4 and pz.planters >= 4 and pz.lamps >= 4 and (g.world.iglesia == null or pz.cypresses >= 3) and pz.signs.size() == 2, "on it, %d benches of iron, %d trees in their white boxes (%d of them cypresses, by the church's wall), %d lamp posts and %d no-parking signs at the mouth of the street it runs on into (its ground falls %.1f m from one end to the other: the floor follows it)" % [pz.benches, pz.planters, pz.cypresses, pz.lamps, pz.signs.size(), hi - lo])
	var street := 99.0
	var wall := 99.0
	var off := 0
	for q: Vector2 in pz.yard:
		street = minf(street, MapData.road_edge_dist(q))
		wall = minf(wall, MapData.room_at(q))
		var on := Geometry2D.is_point_in_polygon(q, pz.floor_ring)
		for more: PackedVector2Array in pz.more_ground:
			on = on or Geometry2D.is_point_in_polygon(q, more)
		if not on or MapData.foot(q) - MapData.height(q) > 0.04:      # (nor on the church's terrace or its steps)
			off += 1
	_check(not pz.yard.is_empty() and street >= 0.5 and wall >= 0.5 and off == 0, "nothing of it stands in a street or in a wall: the nearest to the asphalt is %.1f m off, the nearest to a front %.1f m, and %d of %d are off its own ground" % [street, wall, off, pz.yard.size()])
	var space := get_tree().root.get_world_3d().direct_space_state
	var stopped := 0
	for t in pz.things:
		var mid: Vector3 = MapData.at(t[1], 0.5)
		for way: Vector2 in [pz.across, -pz.across, pz.along, -pz.along]:      # (from whichever side is open: some stand against a wall)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(mid + Vector3(way.x, 0.0, way.y) * 2.2, mid, 1))
			if not hit.is_empty() and (hit["position"] as Vector3).distance_to(mid) < 0.9:
				stopped += 1
				break
	_check(stopped == pz.things.size(), "each of them stops whoever walks into it (%d of %d)" % [stopped, pz.things.size()])
	var lit := 0
	for t in pz.things:
		if t[0] != "lamp":
			continue
		for h: Vector3 in g.world.lamp_spots:
			if Vector2(h.x, h.z).distance_to(t[1]) < 0.3 and h.y > MapData.height(t[1]) + 3.0:
				lit += 1
				break
	_check(lit == pz.lamps, "and its lamps are lit at dusk with the town's (%d of %d among the lamps lights.gd switches on)" % [lit, pz.lamps])
	_setts_checks()

## The Pecados y Danzantes (fiesta_trajes.gd), as the picture mode stood them: each is one of the town's figures in its
## costume, nobody the game counts as a neighbour, with a mask that lifts.
func _corpus_checks(stood: Array) -> void:
	if stood.is_empty():
		_skipped("the Pecados y Danzantes: no clock's square in this town to stand them in")
		return
	var Trajes = load("res://scripts/fiesta_trajes.gd")
	var masks := 0
	var lifts := 0
	var afoot := 0
	var apart := 0
	var most := 0
	var by_role := {}
	var shared := true
	var masked := 0
	var bare := 0
	for f in stood:
		var worn: Dictionary = f.get_meta("fiesta")
		var mask = worn["careta"]
		if String(worn["role"]) == "escopetero":
			bare += 1 if mask == null and (worn.get("escopeta", []) as Array).size() == 2 else 0
		else:
			masked += 1
		if mask != null and is_instance_valid(mask) and mask.get_parent() == f.neck and (mask as MeshInstance3D).mesh != null:
			masks += 1
			var was: bool = Trajes.is_careta_up(worn)
			Trajes.careta_up(worn, true)
			var up: bool = Trajes.is_careta_up(worn) and (mask as Node3D).rotation.x < -0.5
			Trajes.careta_up(worn, false)
			if up and not Trajes.is_careta_up(worn) and (mask as Node3D).rotation.x == 0.0:
				lifts += 1
			Trajes.careta_up(worn, was)
			if by_role.has(worn["role"]) and by_role[worn["role"]] != (mask as MeshInstance3D).mesh:
				shared = false
			by_role[worn["role"]] = (mask as MeshInstance3D).mesh
		if absf(f.global_position.y - MapData.foot(f.p)) < 0.01:
			afoot += 1
		if not g.npcs.has(f) and f.collision_layer == 0 and f.collision_mask == 0:
			apart += 1
		var drawn := 0
		var todo: Array = [f]
		while not todo.is_empty():
			var node: Node = todo.pop_back()
			if node is MeshInstance3D and (node as MeshInstance3D).visible:
				drawn += 1
			for c in node.get_children():
				todo.append(c)
		most = maxi(most, drawn)
	_check(masks == masked and lifts == masked and bare == 1, "each of the Pecados y Danzantes wears a mask on the head that lifts to the forehead and comes down again (%d of %d masks, %d lift); their gunman goes bare-faced, a shotgun in his hands that breaks open (%d)" % [masks, masked, lifts, bare])
	_check(afoot == stood.size() and apart == stood.size(), "they stand on the ground and are nobody the game counts as a neighbour or bumps into (%d and %d of %d)" % [afoot, apart, stood.size()])
	_check(shared and most <= 24, "those of one role share one mask's mesh, and none is more than 24 pieces to draw (the most: %d)" % most)

## The morning of the Pecados y Danzantes (fiesta.gd): there from half past nine to half past one and at no other
## hour, where the clock says and nowhere else, and all morning long nobody in a street, in a wall, in a bench, off
## the square's ground or at the foot of the clock tower where a game starts.
func _fiesta_checks() -> void:
	var fi = g.fiesta
	var pz = g.world.plaza
	if fi == null or fi.pz == null or pz == null:
		_skipped("the morning of the Pecados y Danzantes: no clock's square in this town")
		return
	fi.on = true
	fi.hold = -1.0
	var away := 0
	for hour: float in [8.0, 15.0, 9.49, 13.5, 2.0]:
		fi.apply(hour, 0.0, true)
		var seen := 0
		for f in fi.figs:
			if f.visible:
				seen += 1
		var somewhere := 0
		for i in range(fi.N):
			if fi.where(i, hour) != Vector2.INF:
				somewhere += 1
		if not fi.present(hour) and seen == 0 and somewhere == 0:
			away += 1
	fi.pose_at(10.5)
	var there := 0
	var apart := 0
	var same := 0
	for i in range(fi.figs.size()):
		var f = fi.figs[i]
		if f.visible:
			there += 1
		if not g.npcs.has(f) and f.collision_layer == 0 and f.collision_mask == 0:
			apart += 1
		if (f.p as Vector2).distance_to(fi.where(i, 10.5)) < 0.01 and fi.where(i, 10.5) == fi.where(i, 10.5):
			same += 1
	_check(bool(fi.get_meta("as_played", false)) and away == 5 and fi.present(10.5) and fi.figs.size() == fi.N and there == fi.N and apart == fi.N and same == fi.N,
		"the Pecados y Danzantes are in the clock's square from 9:30 to 13:30 and at no other hour (nobody at 8:00, 15:00, 9:29, 13:30 or 2:00: %d of 5); at 10:30 all %d are there (%d), none a neighbour or in anybody's way (%d), each where the clock says (%d); with the clock going they are all made and out within 45 ticks, a few at each (%s); drawing them all takes %d pieces" % [away, fi.N, there, apart, same, fi.get_meta("as_played", false), fi.drawn()])
	# all morning long, every half second: where everybody is
	var spawn = g._start.get("stand") if g._start is Dictionary else null
	var door: Vector2 = g.world.reloj.spot(0.0, g.world.reloj.a0 + 0.8)
	var church: Vector2 = pz._m(fi.PASS[0].x, fi.PASS[0].y)       # (where they come out of the church and go back into it: in its doorway, so at its wall)
	var at_door := 99.0
	if g.world.iglesia != null:
		for q: Vector2 in g.world.iglesia.doors:
			at_door = minf(at_door, q.distance_to(church))
	var worst := {"street": [99.0, ""], "wall": [99.0, ""], "thing": [99.0, ""], "start": [99.0, ""], "door": [99.0, ""], "jump": [0.0, ""]}
	var off := 0
	var off_at := ""
	var steps := int((fi.TO - fi.FROM) * fi.HOUR * 2.0)
	var before := PackedVector2Array()
	before.resize(fi.N)
	before.fill(Vector2.INF)
	for k in range(steps):
		var hour: float = fi.FROM + (k * 0.5) / fi.HOUR
		for i in range(fi.N):
			var q: Vector2 = fi.where(i, hour)
			var was: Vector2 = before[i]
			before[i] = q
			if q == Vector2.INF:
				continue
			var rel := q - (pz.origin as Vector2)
			var tag := "%s at %d s (%.1f, %.1f)" % [fi.CAST[i], k / 2, rel.dot(pz.along), rel.dot(pz.across)]
			if was != Vector2.INF and q.distance_to(was) > float(worst["jump"][0]):
				worst["jump"] = [q.distance_to(was), tag]
			var d := MapData.road_edge_dist(q)
			if d < float(worst["street"][0]):
				worst["street"] = [d, tag]
			d = MapData.room_at(q)
			if d < float(worst["wall"][0]) and q.distance_to(church) > 1.6:
				worst["wall"] = [d, tag]
			for t in pz.things:
				d = (t[1] as Vector2).distance_to(q)
				if d < float(worst["thing"][0]):
					worst["thing"] = [d, tag + " by a " + String(t[0])]
			if spawn != null and (spawn as Vector2).distance_to(q) < float(worst["start"][0]):
				worst["start"] = [(spawn as Vector2).distance_to(q), tag]
			if door.distance_to(q) < float(worst["door"][0]):
				worst["door"] = [door.distance_to(q), tag]
			var on := Geometry2D.is_point_in_polygon(q, pz.floor_ring)
			for more: PackedVector2Array in pz.more_ground:
				on = on or Geometry2D.is_point_in_polygon(q, more)
			if not on or MapData.foot(q) - MapData.height(q) > 0.04:
				off += 1
				if off_at == "":
					off_at = tag
	_check(float(worst["street"][0]) >= 0.5 and float(worst["wall"][0]) >= 0.5 and float(worst["thing"][0]) >= 0.8 and off == 0 and at_door < 1.3,
		"all morning long nobody is in a street, in a wall or in what stands in the square: the nearest to the asphalt %.1f m off (%s), to a front %.1f m (%s), to a bench, a lamp or a tree's box %.1f m (%s); %d times somebody is off the square's own ground%s; they come and go by a door of the church (%.1f m from where the church says it is)" % [worst["street"][0], worst["street"][1], worst["wall"][0], worst["wall"][1], worst["thing"][0], worst["thing"][1], off, (" (first: " + off_at + ")") if off > 0 else "", at_door])
	_check(float(worst["start"][0]) >= 4.0 and float(worst["door"][0]) >= 4.0 and float(worst["jump"][0]) < 5.0,
		"the foot of the clock tower stays clear, and nobody is suddenly somewhere else: the nearest to where a game starts %.1f m (%s), to the tower's door %.1f m (%s); the most anybody moves in half a second, %.1f m (%s)" % [worst["start"][0], worst["start"][1], worst["door"][0], worst["door"][1], worst["jump"][0], worst["jump"][1]])
	# the gunman: the shotgun straight up as each salva goes off, the flash and the smoke; broken open after it; and
	# not up in between
	var gun = fi.figs[fi.GUN]
	var worn: Dictionary = gun.get_meta("fiesta")
	var barrel: Node3D = worn["mano_d"]
	var ups := 0
	var flashes := 0
	for s in fi.salvas:
		fi.pose_at(fi.FROM + (float(s) + 0.05) / fi.HOUR)
		if gun.visible and barrel.global_transform.basis.y.normalized().y > 0.97:
			ups += 1
		if fi._flash != null and fi._flash.visible and fi._flash.global_position.y > gun.global_position.y + 1.8:
			flashes += 1
	fi.pose_at(fi.FROM + (float(fi.salvas[0]) + 3.2) / fi.HOUR)
	var loads: bool = (worn["escopeta"][1] as Node3D).visible and not (worn["escopeta"][0] as Node3D).visible and barrel.global_transform.basis.y.normalized().y < 0.6 and fi._smoke != null and not fi._smoke.visible
	fi.pose_at(fi.FROM + (float(fi.salvas[3]) - 4.5) / fi.HOUR)
	var rests: bool = (worn["escopeta"][0] as Node3D).visible and barrel.global_transform.basis.y.normalized().y < -0.4 and not fi._flash.visible
	_check(ups == fi.salvas.size() and flashes == fi.salvas.size() and loads and rests,
		"the gunman fires every salva straight up at the sky (%d of %d, the flash over his head at %d), then breaks the shotgun open to load it (%s), and carries it shut in between, its muzzles down at the ground (%s)" % [ups, fi.salvas.size(), flashes, loads, rests])
	fi.hold = -1.0
	fi.apply(10.5, 0.0, true)

## Whoever stops to watch (fiesta_publico.gd): a dozen neighbours along both sides of the square all morning and at no
## other hour, nobody the game counts; never in a street, a wall, a bench or a lamp, at the foot of the clock tower, nor
## in the way of a Danzante or a Pecado; and their remarks: one at a time, the old ones' only from the old.
func _publico_checks() -> void:
	var fi = g.fiesta
	var pz = g.world.plaza
	if fi == null or fi.pz == null or pz == null or fi.publico == null:
		_skipped("the festival's onlookers: no clock's square in this town")
		return
	var pu = fi.publico
	var n: int = pu.count()
	fi.on = true
	fi.hold = -1.0
	var away := 0
	for hour: float in [8.0, 15.0, 13.5]:
		fi.apply(hour, 0.0, true)
		var seen := 0
		for f in pu.figs:
			seen += 1 if f.visible else 0
		for k in range(n):
			seen += 1 if pu.where(k, hour) != Vector2.INF else 0
		away += 1 if seen == 0 else 0
	fi.pose_at(10.5)
	var there := 0
	var apart := 0
	var sides := {-1: 0, 1: 0}
	for k in range(pu.figs.size()):
		var f = pu.figs[k]
		there += 1 if f.visible and (f.p as Vector2).distance_to(pu.where(k, 10.5)) < 0.01 else 0
		apart += 1 if not g.npcs.has(f) and f.collision_layer == 0 and f.collision_mask == 0 else 0
		sides[int(signf(pu.slots[k].y))] += 1
	_check(n >= 8 and away == 3 and pu.figs.size() == n and there >= n - 1 and apart == n and int(sides[-1]) >= 3 and int(sides[1]) >= 3,
		"%d neighbours stop to watch the dance from both sides of the square (%d to the north, %d to the south), there at 10:30 (%d) and at no hour but the morning's (nobody at 8:00, 15:00 or 13:30: %d of 3), none of them anybody the game counts or bumps into (%d)" % [n, sides[-1], sides[1], there, away, apart])
	# all morning long, every half second
	var spawn = g._start.get("stand") if g._start is Dictionary else null
	var worst := {"street": [99.0, ""], "wall": [99.0, ""], "thing": [99.0, ""], "start": [99.0, ""], "dancer": [99.0, ""], "jump": [0.0, ""]}
	var off := 0
	var least := n
	var comes := 0
	var steps := int((fi.TO - fi.FROM) * fi.HOUR * 2.0)
	var before := PackedVector2Array()
	before.resize(n)
	before.fill(Vector2.INF)
	for s in range(steps):
		var hour: float = fi.FROM + (s * 0.5) / fi.HOUR
		var theirs: Array = []
		for i in range(fi.N):
			var q: Vector2 = fi.where(i, hour)
			if q != Vector2.INF:
				theirs.append(q)
		var here := 0
		for k in range(n):
			var q: Vector2 = pu.where(k, hour)
			var was: Vector2 = before[k]
			before[k] = q
			if q == Vector2.INF:
				continue
			here += 1
			if was == Vector2.INF and s > 0:
				comes += 1
			var rel := q - (pz.origin as Vector2)
			var tag := "at %d s (%.1f, %.1f)" % [s / 2, rel.dot(pz.along), rel.dot(pz.across)]
			if was != Vector2.INF and q.distance_to(was) > float(worst["jump"][0]):
				worst["jump"] = [q.distance_to(was), tag]
			var d := MapData.road_edge_dist(q)
			if d < float(worst["street"][0]):
				worst["street"] = [d, tag]
			d = MapData.room_at(q)
			if d < float(worst["wall"][0]):
				worst["wall"] = [d, tag]
			for t in pz.things:
				d = (t[1] as Vector2).distance_to(q)
				if d < float(worst["thing"][0]):
					worst["thing"] = [d, tag + " by a " + String(t[0])]
			if spawn != null and (spawn as Vector2).distance_to(q) < float(worst["start"][0]):
				worst["start"] = [(spawn as Vector2).distance_to(q), tag]
			for o: Vector2 in theirs:
				if o.distance_to(q) < float(worst["dancer"][0]):
					worst["dancer"] = [o.distance_to(q), tag]
			var on := Geometry2D.is_point_in_polygon(q, pz.floor_ring)
			for more: PackedVector2Array in pz.more_ground:
				on = on or Geometry2D.is_point_in_polygon(q, more)
			off += 0 if on else 1
		if s > 120 and s < 840:
			least = mini(least, here)
	_check(float(worst["street"][0]) >= 0.5 and float(worst["wall"][0]) >= 0.5 and float(worst["thing"][0]) >= 0.8 and float(worst["dancer"][0]) >= 0.8 and float(worst["start"][0]) >= 4.0 and off == 0 and float(worst["jump"][0]) < 1.5 and least >= n - 2 and comes > n,
		"all morning long none of them is in a street (the nearest %.1f m off, %s), in a wall (%.1f m, %s), in a bench, a lamp or a tree's box (%.1f m, %s), in a Danzante's or a Pecado's way (%.1f m, %s) or by where a game starts (%.1f m); %d times off the square's ground; nobody is suddenly somewhere else (%.1f m in half a second at the most); never fewer than %d are watching, and somebody goes and somebody comes (%d arrivals)" % [worst["street"][0], worst["street"][1], worst["wall"][0], worst["wall"][1], worst["thing"][0], worst["thing"][1], worst["dancer"][0], worst["dancer"][1], worst["start"][0], off, worst["jump"][0], least, comes])
	# what they say: three minutes of the morning as the clock goes
	pu.said.clear()
	var two := 0
	var t := 60.0
	fi.apply(fi.FROM + t / fi.HOUR, 0.05, true)
	while t < 240.0:
		t += 0.1
		fi.apply(fi.FROM + t / fi.HOUR, 0.1, true)
		var talking := 0
		for f in pu.figs:
			talking += 1 if f.is_barking() else 0
		two += 1 if talking > 1 else 0
	var lines = Loc.t(pu.KEY)
	var known: bool = lines is Array and (lines as Array).size() == 16
	var wrong := 0
	var who := {}
	var what := {}
	for e in pu.said:
		who[e[1]] = true
		what[e[2]] = true
		if pu.OLD.has(e[2]) and not String(pu.figs[e[1]].voice).begins_with("old"):
			wrong += 1
	var n_said: int = pu.said.size()
	fi.apply(fi.FROM + 300.0 / fi.HOUR, 0.1, true)                # (the clock put on a minute: nobody says anything for it)
	_check(known and n_said >= 18 and n_said <= 26 and two == 0 and wrong == 0 and who.size() >= 5 and what.size() >= 6 and pu.said.size() == n_said,
		"they say what they think of it (%d remarks in three minutes, by %d of them, %d different ones of the 16 written), never two of them at once (%d times), and the ones of somebody old only from the old (%d from anybody else); nothing is said for the clock being put on" % [n_said, who.size(), what.size(), two, wrong])
	fi.hold = -1.0
	fi.apply(10.5, 0.0, true)

## What the town puts up for the festival (fiesta_adornos.gd) and what it sounds like (fiesta_son.gd): the hanging is
## on the clock tower's face away from its door, nearly square; the strings, the cloths and the carpet are there;
## nothing hangs low enough to walk into or over where a game starts; and each sound goes off once when its moment
## comes, and not at all when the clock is put on.
func _adornos_checks() -> void:
	var fi = g.fiesta
	if fi == null or fi.pz == null:
		_skipped("the festival's decorations and sounds: no clock's square in this town")
		return
	var booted: bool = fi.on and fi.adornos != null             # (put up as the game starts, the way a game has them)
	fi.decorate()
	var ad = fi.adornos
	var rl = g.world.reloj
	var face: float = ((ad.hanging as Vector2) - (rl.where as Vector2)).dot(rl.door_out)
	_check(ad.hanging != Vector2.INF and face < -float(rl.a0) * 0.8 and ad.hanging_wide > 3.2 and ad.hanging_tall > 3.0 and absf(ad.hanging_wide - ad.hanging_tall) < 0.7,
		"the hanging is on the clock tower's middle body, on the face away from its door (%.1f m behind its middle), nearly square: %.1f m across, %.1f m down" % [-face, ad.hanging_wide, ad.hanging_tall])
	var spawn = g._start.get("stand") if g._start is Dictionary else null
	var low := 99.0
	var near := 99.0
	for o in ad.over:
		low = minf(low, float(o[1]))
		if spawn != null:
			near = minf(near, (o[0] as Vector2).distance_to(spawn))
	var kinds := 0
	for kind in ad.STANDARDS:
		kinds += 1 if int(ad.standards.get(kind, 0)) > 0 else 0
	var hung := 0
	for kind in ad.standards:
		hung += int(ad.standards[kind])
	_check(booted and ad.garlands >= 6 and ad.bunches >= 2 and ad.strings >= 3 and ad.flags >= 80 and ad.crowns >= 1 and ad.cloths >= 3 and kinds == 3 and hung >= 6 and ad.chalice != Vector2.INF and ad.carpet > 20.0 and ad.petals >= 100 and low >= ad.CLEAR and near >= 5.0 and ad.tris < 40000,
		"%d garlands of flowers from front to front (a bunch of flowers hanging from %d of them) and between them %d strings of paper flags (%d flags, %d crowns of flowers); %d standards on the fronts (turquoise, black with the chalice, red: %d of 3 kinds; the black one found: %s), %d cloths on the balconies and windows; a carpet of herbs %d m long down the walk and %d petals by it; the lowest any of it hangs is %.1f m (no lower than %.1f, over the tallest tractor), none of it within %.1f m of where a game starts; %d triangles in all" % [ad.garlands, ad.bunches, ad.strings, ad.flags, ad.crowns, hung, kinds, "yes" if ad.chalice != Vector2.INF else "no", ad.cloths, int(ad.carpet), ad.petals, low, ad.CLEAR, near, ad.tris])
	var where := ""
	for s in ad.standard_at:
		var rel: Vector2 = (s[0] as Vector2) - (fi.pz.origin as Vector2)
		where += " %s(%.0f,%.0f)" % [String(s[1]).substr(0, 1), rel.dot(fi.pz.along), rel.dot(fi.pz.across)]
	print("  (standards:%s)" % where)
	var sn = fi.son
	var long := 0
	for name in ["danza", "salva", "grunido"]:
		var st: AudioStreamWAV = sn.sound(name)
		if st != null and st.get_length() > 0.9 and st.data.size() > 20000:
			long += 1
	var howl: AudioStream = sn.sound("aullido")
	var wolf: bool = howl is AudioStreamOggVorbis and howl.get_length() > 2.0 and howl.get_length() < 4.6 and not (howl as AudioStreamOggVorbis).loop
	sn.played.clear()
	var t0: float = fi.SALVAS_0[0]
	var t := t0 - 0.4
	while t < t0 + 0.9:                                       # the clock going over a salva: one bang, and the growls after it
		fi.apply(fi.FROM + t / fi.HOUR, 0.05, true)
		t += 0.05
	var once := int(sn.played.get("salva", 0)) == 1 and int(sn.played.get("grunido", 0)) == 1
	var danced: bool = sn.drum.playing
	fi.apply(fi.FROM + 200.0 / fi.HOUR, 0.05, true)             # ...and put on two minutes at once: nothing
	fi.apply(8.0, 0.05, true)
	_check(long == 3 and (sn.sound("danza") as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD and once and danced and int(sn.played.get("salva", 0)) == 1 and not sn.drum.playing,
		"its sounds are made here (%d of 3: the dance's loop, the salva, the growls); as the clock goes over a salva it goes off once and the growls after it (%s), the dance sounding (%s); put on at a stroke nothing goes off, and out of hours the dance is silent (%s)" % [long, once, danced, not sn.drum.playing])
	sn.played.clear()
	var run1: float = fi.RUN_FIRST + fi.RUN_EVERY
	t = run1 + 1.6
	while t < run1 + 2.5:                                     # the clock going over the Pecado Mayor's setting off
		fi.apply(fi.FROM + t / fi.HOUR, 0.05, true)
		t += 0.05
	var howled := int(sn.played.get("aullido", 0))
	var alone: bool = howled == 1 and int(sn.played.get("coro", 0)) == 0
	fi.apply(8.0, 0.05, true)
	_check(wolf and alone,
		"the Pecado Mayor's howl is the wolf's, the recording in assets/audio/aullido.ogg (%s, %.1f s), not the one made here; it goes off once as he sets off, and alone (%d, %s)" % [wolf, howl.get_length() if howl != null else 0.0, howled, alone])
	var pack: AudioStream = sn.sound("coro")
	var wolves: bool = pack is AudioStreamOggVorbis and pack != howl and pack.get_length() > 3.0 and pack.get_length() < 5.2 and not (pack as AudioStreamOggVorbis).loop
	var times: Array = []
	for at: float in [fi.RUN_FIRST, fi.RUN_FIRST + 12.0 * fi.RUN_EVERY, fi.T_OUT, fi.RUN_FIRST + 2.0 * fi.RUN_EVERY]:
		sn.played.clear()
		t = at - 0.3
		while t < at + 2.6:                                   # the clock going over the beginning of a round of runs, their going, and any other run
			fi.apply(fi.FROM + t / fi.HOUR, 0.05, true)
			t += 0.05
		times.append(int(sn.played.get("coro", 0)) * 10 + int(sn.played.get("aullido", 0)))
		fi.apply(8.0, 0.05, true)
	_check(wolves and times == [10, 10, 10, 0] and fi.RUN_EVERY + 2.0 - fi.CHORUS_AFTER > pack.get_length() + 5.0,
		"all the Pecados howl together, the pack's recording in assets/audio/aullido_coro.ogg (%s, %.1f s): once as each of the two rounds of runs begins and once as they go, at no other run, and it is over well before the Pecado Mayor's own (%s)" % [wolves, pack.get_length() if pack != null else 0.0, str(times)])

## Nobody is anybody else's double (the user, 7 Dec 2026: «randomiza la cara, piel (ningún marrón/negro) y color de
## pelo (ningún color chillón/no natural) de los personajes, que no sean todos iguales»): the festival's thirty-one
## each with their own face, the same every time; and of a few hundred neighbours of each kind, and of the
## municipal police, nobody with a skin that is not light or medium or with hair of a colour hair does not come in.
func _caras_checks() -> void:
	var fi = g.fiesta
	var Trajes = load("res://scripts/fiesta_trajes.gd")
	var faces := {}
	var same := 0
	var fair := 0
	var bearded := 0
	for i in range(fi.N):
		var role: String = fi.CAST[i]
		var n: int = 0 if i == fi.GUN else (i if i < fi.PEC else i - fi.PEC)
		var a: Dictionary = Trajes.look(role, n)
		var b: Dictionary = Trajes.look(role, n)
		if a == b and i < fi.figs.size() and fi.figs[i].look.get("skin") == a["skin"] and fi.figs[i].look.get("eyes") == a["eyes"]:
			same += 1
		if Trajes.SKINS.has(a["skin"]) and Trajes.HAIRS.has(a["brow_color"]) and (a["hair"] == null or Trajes.HAIRS.has(a["hair"])):
			fair += 1
		if int(a["face"]) != 0:
			bearded += 1
		faces["%s|%s|%s|%s|%s|%s|%s" % [a["skin"], a["eyes"], a["eye_color"], a["nose"], a["brows"], a["brow_color"], a["face"]]] = true
	var skins := {}
	for i in range(fi.N):
		skins[fi.figs[i].look.get("skin")] = true
	_check(same == fi.N and fair == fi.N and faces.size() == fi.N and skins.size() >= 6 and bearded >= 3 and bearded <= 12 and int(Trajes.look("madama")["face"]) == 0 and Trajes.look("escopetero")["hair"] != null,
		"the festival's %d each have their own face (%d different ones; %d skins, all light or medium, %d of %d; a moustache or a beard on %d, none on the Madama), the same whenever they are made (%d), and the gunman his own hair" % [fi.N, faces.size(), skins.size(), fair, fi.N, bearded, same])
	var bad := 0
	var drawn := 0
	var seen_skin := {}
	var seen_hair := {}
	var natural: Array = g.NEIGHBOUR_HAIR + g.NEIGHBOUR_HAIR_OLD + g.NEIGHBOUR_HAIR_GREYING
	for voice in g.NEIGHBOUR_VOICES:
		for k in range(300):
			var lk: Dictionary = g._neighbour_look(String(voice))
			drawn += 1
			seen_skin[lk.get("skin")] = true
			seen_hair[lk.get("hair")] = true
			if not g.NEIGHBOUR_SKINS.has(lk.get("skin")) or not (lk.get("hair") == null or natural.has(lk.get("hair"))):
				bad += 1
	for k in range(200):
		var lk: Dictionary = g.officer_look("pitufo")
		drawn += 1
		if not g.NEIGHBOUR_SKINS.has(lk.get("skin")) or not natural.has(lk.get("hair")) and lk.get("hair") != 0xb8b8c0:
			bad += 1
	var dark := 0
	for hex in [0xc98e5f, 0x8d5a3b, 0x5e3a26]:
		if g.NEIGHBOUR_SKINS.has(hex) or Trajes.SKINS.has(hex):
			dark += 1
	_check(bad == 0 and dark == 0 and seen_skin.size() >= 5 and seen_hair.size() >= 10 and not natural.has(0x3b6fd9) and not natural.has(0xe86aa6),
		"of %d neighbours and municipal police drawn, none has a skin that is not light or medium or hair of a colour hair does not come in (%d wrong); %d skins and %d colours of hair among them" % [drawn, bad, seen_skin.size(), seen_hair.size()])

## The streets paved in setts (empedrado.gd): there is one by the clock's square, its bollards stand off every
## roadway and stop whoever walks into them, and nobody strolling along it walks into one.
func _setts_checks() -> void:
	var em: Dictionary = g.world.empedrado
	var pz = g.world.plaza
	var co: Dictionary = em.get("concrete", {})
	if int(co.get("streets", 0)) > 0:               # (streets of concrete: only their ground is other; cars use them and their pavements are still a step down)
		var by_church := 999.0
		var open := 0
		var asked := 0
		var ruled := 0
		var ch: Vector2 = Vector2(float(MapData.church["o"][0]), float(MapData.church["o"][1])) if MapData.church.has("o") else Vector2.INF
		for s in MapData.segs:
			var kind := int(s.road.get("paved", 0))
			if int(s.road["k"]) != 0 or (kind != 4 and kind != 5) or s.a.distance_to(s.b) < 0.5:
				continue
			asked += 1
			ruled += 1 if kind == 4 else 0
			by_church = minf(by_church, MapData.seg_point(s, ch).distance_to(ch))
			if MapData.drivable(s) and not g.traffic.quiet(s) and not MapData.level_paving(s.road):
				open += 1
		_check(float(co["metres"]) > 50.0 and open == asked and (ruled == 0 or (float(co["strip"]) > 40.0 and int(co["turns"]) >= 40 and float(co["kerb"]) > 40.0)),
			"the streets round the church are of concrete (%d m of %d streets, the nearest %.1f m from the church's corner), open to cars and with their kerbs (%d of %d stretches); %d of those stretches are painted: %d m of white strip down the middle in %d pieces (cut where another street meets it), a blue line along each edge and a white one outside it that turns %d times, between %d m of kerb painted blue" % [int(co["metres"]), int(co["streets"]), by_church, open, asked, ruled, int(co["strip"]), int(co["pieces"]), int(co["turns"]), int(co["kerb"])])
	if int(em.get("streets", 0)) == 0:
		_skipped("streets paved in setts: the map has none")
		return
	var posts: PackedVector2Array = em["bollards"]
	var Setts = load("res://scripts/empedrado.gd")
	var by_square := 99.0
	var marked := 0
	var paved: Array = []
	for s in MapData.segs:
		if int(s.road["k"]) == 0 and int(s.road.get("paved", 0)) == 3:
			paved.append(s)
			by_square = minf(by_square, MapData.seg_point(s, pz.origin).distance_to(pz.origin))
	_check(by_square < 12.0 and float(em["metres"]) > 50.0 and posts.size() >= 20,
		"the street by the clock is paved in setts with brick along its sides (%d m of %d streets, the nearest %.1f m from the tower), between %d bollards" % [int(em["metres"]), int(em["streets"]), by_square, posts.size()])
	var roadway := 99.0
	var wall := 99.0
	var start := 99.0
	var space := get_tree().root.get_world_3d().direct_space_state
	var stopped := 0
	for q in posts:
		for s in MapData.segs:
			if int(s.road["k"]) == 0 and (s.a.distance_to(q) < 60.0 or s.b.distance_to(q) < 60.0):
				roadway = minf(roadway, MapData.seg_point(s, q).distance_to(q) - (Setts.half_at(s, q) if Setts.is_paved(s.road) else MapData.fitted_hw(s)))      # (its own setts, and the asphalt of the others as it is drawn)
		wall = minf(wall, MapData.room_at(q))
		if g.world.reloj != null:
			start = minf(start, (g.world.reloj.spot(0.0, g.world.reloj.a0 + 1.4) as Vector2).distance_to(q))
		var mid: Vector3 = MapData.at(q, 0.5)
		for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(mid + Vector3(way.x, 0.0, way.y) * 0.8, mid, 1))
			if not hit.is_empty() and (hit["position"] as Vector3).distance_to(mid) < 0.3:
				stopped += 1
				break
	_check(roadway >= 0.1 and wall >= 1.0 and start > 1.2 and stopped == posts.size(),
		"its bollards stand off the setts and off the other streets' asphalt (the nearest %.2f m outside them), with pavement behind them (%.1f m at the least), none before the tower's door (%.1f m from where a game begins), and each stops whoever walks into it (%d of %d)" % [roadway, wall, start, stopped, posts.size()])
	var walked := 0.0                       # along it where the neighbours and the dogs stroll (game.gd, perros.gd): 0.9 m off the setts, or as near that as the fronts leave
	var bumped := 0
	for s in paved:
		var d: Vector2 = s.b - s.a
		var n := Vector2(-d.y, d.x).normalized()
		var steps := maxi(1, int(d.length() / 0.4))
		for k in range(steps + 1):
			var on: Vector2 = s.a + d * (float(k) / steps)
			for side: float in [-1.0, 1.0]:
				var at: Vector2 = on + n * side * clampf(MapData.fitted_hw(s) + 0.9, 0.9, maxf(0.9, minf(float(MapData.clr[s.na]), float(MapData.clr[s.nb])) - 0.55))
				for q in posts:
					if q.distance_to(at) < 0.45:
						bumped += 1
		walked += d.length() * 2.0
	_check(bumped == 0, "nobody strolling along it walks into one (%d m of both its sides walked, %d spots within 45 cm of a bollard)" % [int(walked), bumped])


## The church (iglesia.gd): built over the plot the map keeps for it, its floor at the ground before its doors, solid
## on its four sides; what it stands outside its plot -- the terrace before the west front, its railing, its steps
## and its lamp -- is off every street, and whoever walks is carried up on to the terrace.
func _iglesia_checks() -> void:
	var ig = g.world.iglesia
	if ig == null:
		_skipped("the church: this town's map brings none to build by hand (no `church` frame in it)")
		return
	var at_doors: Array = []
	var worst := 0.0
	for q: Vector2 in ig.doors:
		at_doors.append(snappedf(MapData.foot(q) - ig.level, 0.01))
		worst = maxf(worst, absf(MapData.foot(q) - ig.level))
	_check(ig.pieces > 400 and ig.top > 15.0 and ig.top < 23.0 and ig.bell_top > 14.0 and ig.bell_top < ig.top and ig.doors.size() == 3 and worst < 0.5,
		"the church is built by hand over its plot (%.1f x %.1f m): %d pieces, %.1f m to the cross over its crossing, %.1f m to the top of its bell tower; a metre out of its north, south and west doors whoever walks stands %s m from its floor" % [
		ig.L, ig.D, ig.pieces, ig.top, ig.bell_top, str(at_doors)])
	var streets: Array = []                 # (to the asphalt as it is drawn, as the houses' fronts are measured: the Cuesta de la Iglesia is 7.5 m wide on paper, and narrower between the church and the houses across it)
	var mid: Vector2 = ig.spot(ig.L / 2.0, ig.D / 2.0)
	for s in MapData.segs:
		if s.a.distance_to(mid) < 90.0 or s.b.distance_to(mid) < 90.0:
			streets.append(s)
	var asphalt := func(q: Vector2) -> float:
		var best := 99.0
		for s in streets:
			best = minf(best, MapData.seg_point(s, q).distance_to(q) - MapData.fitted_hw(s))
		return best
	var street := 99.0
	for q: Vector2 in ig.yard:
		street = minf(street, asphalt.call(q))
	var door_street := 99.0
	for q: Vector2 in ig.doors:
		door_street = minf(door_street, asphalt.call(q))
	_check(street >= 0.3 and door_street > 0.3, "nothing of it stands in a street: of the %d posts, steps and lamp posts it has outside its plot the nearest to the asphalt as it is drawn is %.1f m off (its terrace goes %.1f m west of the front), and the nearest of its doors %.1f m" % [
		ig.yard.size(), street if not ig.yard.is_empty() else 0.0, ig.terrace, door_street])
	var space := get_tree().root.get_world_3d().direct_space_state
	var stops: Array = []
	for ray: Array in [[Vector3(10.0, 2.5, -4.0), Vector3(10.0, 2.5, 10.0), 0.85 + 4.0], [Vector3(10.0, 2.5, ig.D + 4.0), Vector3(10.0, 2.5, 10.0), 4.0 + ig.s_in],
			[Vector3(ig.L + 5.0, 2.5, 3.0), Vector3(20.0, 2.5, 3.0), 5.0], [Vector3(-2.5, 2.5, 8.6), Vector3(10.0, 2.5, 8.6), 2.5],
			[Vector3(27.0, 2.5, -4.0), Vector3(27.0, 2.5, 10.0), 4.0], [Vector3(3.0, 2.5, ig.D + 3.0), Vector3(3.0, 2.5, 14.0), 3.0 + ig.D - ig.tw.end.y]]:
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(ig.to_global(ray[0]), ig.to_global(ray[1]), 1))
		stops.append(snappedf(ig.to_global(ray[0]).distance_to(hit["position"]) - float(ray[2]), 0.01) if not hit.is_empty() else -99.0)
	_check(stops.all(func(s): return absf(s) < 0.6), "it stops whoever walks into it: north wall, south wall, chapel, west front, north transept and bell tower (stopped %s m from each)" % str(stops))
	if ig.terrace > 0.0:
		var up: float = MapData.foot(ig.spot(-ig.terrace / 2.0, 9.0)) - ig.level
		var south: float = MapData.foot(ig.spot(10.0, ig.D + 1.0)) - ig.level
		var behind: float = ig.level - MapData.height(ig.spot(-ig.terrace - 2.4, 9.0))      # (a metre into the asphalt of the street behind)
		_check(absf(up) < 0.02 and absf(south) < 0.02 and behind > 1.0 and behind < 2.5,
			"the church stands on its terrace over the street behind it (Luis, 7 Dec 2026: a metre or two): whoever walks before the west door or along the south side stands on its floor, level with the church's (%.2f and %.2f m from it), %.2f m over the asphalt of the Cuesta de la Iglesia" % [up, south, behind])
		var head: Vector2 = ig.stair[0]
		var tail: Vector2 = ig.stair[1]
		var hs: Array = []
		var falls := true
		for k in range(9):
			hs.append(snappedf(MapData.foot(head.lerp(tail, k / 8.0)) - ig.level, 0.01))
			if k > 0 and float(hs[k]) > float(hs[k - 1]) + 0.005:
				falls = false
		var a3 := Vector3(head.x, MapData.foot(head) + 0.9, head.y)
		var b3 := Vector3(tail.x, MapData.foot(tail) + 0.9, tail.y)
		var open: bool = space.intersect_ray(PhysicsRayQueryParameters3D.create(a3, b3, 1)).is_empty() and space.intersect_ray(PhysicsRayQueryParameters3D.create(b3, a3, 1)).is_empty()
		_check(absf(float(hs[0])) < 0.03 and absf(MapData.foot(tail) - MapData.height(tail)) < 0.1 and float(hs[8]) < -0.6 and falls and open,
			"whoever walks takes its steps down to the street at the corner of the Calle Tercia: from the terrace's floor to the ground, never up on the way (%s m from the floor), with nothing in the way, %.1f m off the asphalt at their foot" % [str(hs), asphalt.call(tail)])
		var lifted := 0.0
		var spots := 0
		for s in streets:
			if s.a.distance_to(mid) > 45.0 and s.b.distance_to(mid) > 45.0:
				continue
			var along: Vector2 = (s.b - s.a).normalized()
			var t := 0.0
			while t <= s.a.distance_to(s.b):
				for side: float in [-1.0, 1.0]:
					var q: Vector2 = s.a + along * t + along.orthogonal() * side * (MapData.fitted_hw(s) + 0.9)
					lifted = maxf(lifted, MapData.foot(q) - MapData.height(q))
					spots += 1
				t += 0.5
		_check(lifted < 0.3, "and whoever strolls along the streets round it, 0.9 m off their asphalt, stays down in the street: at none of %d spots is anybody lifted on to the terrace (%.2f m over the ground at most)" % [spots, lifted])
		var lit := 0
		for q: Vector2 in ig.lamps:
			for h: Vector3 in g.world.lamp_spots:
				if Vector2(h.x, h.z).distance_to(q) < 0.3:
					lit += 1
					break
		_check(ig.lamps.size() == 2 and lit == 2, "and the terrace's %d lamp posts are lit at dusk with the town's" % ig.lamps.size())
	else:
		_skipped("the church's terrace: the streets round it leave it no room")


func _padron_checks(pictures := false) -> void:
	var P = g.padron
	var was_stats: Dictionary = g.stats.duplicate(true)
	var was_si: int = g.si
	var was_pad: bool = Controls.pad
	g.look_sel = load("res://scripts/creator.gd").defaults()
	g._start_creator()
	await _frames(10)
	g._creator_input("accept")
	g._creator_input("accept")
	await _frames(10)
	_check(P.active and P.visible and g.phase == "creator" and not g.hud.creator_slot.visible and P.player_name() == "", "after the creator, the Padrón's sheet, empty")
	if pictures:
		await _shot("padron_vacio")
	var sheet_text := ""
	for l in P.find_children("*", "Label", true, false):
		sheet_text += (l as Label).text + " "
	var streets: Array = MapData.roads.map(func(r): return String(r["n"])).filter(func(nm): return nm.length() > 6 and sheet_text.contains(nm))
	_check(streets.is_empty() and sheet_text.contains(Loc.t("pad_title")), "and no street named on it (%s)" % [streets])
	P.sign_up()
	var refused: bool = not P.signed and P._warn.modulate.a > 0.5
	Controls.pad = true
	P.refresh()
	await _frames(3)
	var keys_shown: bool = P._keys.visible
	var col_r: Rect2 = P._col.get_global_rect()
	var fits: bool = P.get_global_rect().grow(1.0).encloses(col_r)
	var on_key: bool = P.get_viewport().gui_get_focus_owner() == P._first_key
	var a_ev := InputEventJoypadButton.new()          # (A presses the yellow key: Godot's own "accept" has no pad button)
	a_ev.button_index = JOY_BUTTON_A
	a_ev.pressed = true
	P.input(a_ev)
	on_key = on_key and P._name.text == "Q"            # (a QWERTY keyboard: Q first)
	P.rub_out()
	_check(fits and on_key and P._hint.visible, "with a pad the whole sheet, its keys and Firmar fit on the screen (%s in %s, x%.2f); the key you are on is the yellow one, and A types it" % [col_r, P.get_global_rect().size, P._center.scale.x])
	if pictures:
		await _shot("padron_teclas")
	for k in ["J", "U", "A", "N"]:
		P._type(k)
	P._type(" ")
	P._type("P")
	P._type("Ñ")
	P.rub_out()
	for k in ["E", "P", "E"]:
		P._type(k)
	var typed: String = P._name.text
	Controls.pad = was_pad
	P.refresh()
	_check(refused and keys_shown and typed == "Juan Pepe" and P._keys.visible == Controls.pad, "with no name it will not register you; with a pad there are letter keys (typed: %s), with a keyboard there are not" % typed)
	P.type_text("ana maría!!3")
	var cleaned: String = P._name.text
	var mayor_there: bool = P._mayor.text == "Don Alcalde" and P._mayor.k >= 1.0 and P._signature.text == "" and P._signature.k <= 0.0
	P.sign_up()
	if pictures:                                 # (the moment the stamp is down: the sheet goes a second and a half later)
		for i in range(240):
			if P._stamp.visible and P._stamp.modulate.a >= 0.99 and P._stamp.scale.x <= 1.01:
				break
			await _frames(1)
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
		get_viewport().get_texture().get_image().save_png("res://shots/padron_firmado.png")
	await _frames(150)
	var st: Label = P._stamp
	_check(mayor_there and P._signature.k >= 1.0 and P._signature.text == "" and st.visible and absf(st.rotation) > 0.25 and st.get_theme_font_size("font_size") >= 70
		and st.material is ShaderMaterial and is_equal_approx(float((st.material as ShaderMaterial).get_shader_parameter("opacity")), 0.9),
		"two signatures: the mayor's there already (a scrawl that says Don Alcalde) and yours, a scrawl of no letters; the stamp big, crooked, in patchy ink at 90 %")
	_check(cleaned == "Ana María" and P.player_name() == "Ana María" and not P.active and g.phase in ["flyover", "cutscene", "play", "free"] and (g.caballete == null or not g.caballete.visible),
		"signed as %s (letters only, capitals at the start), stamped, and out of the creator into the game (%s; the creator's easel gone)" % [cleaned, g.phase])
	# the tile over your door
	var tile = P._plaque
	var label: Label3D = null
	if tile != null:
		for c in tile.get_children():
			if c is Label3D:
				label = c
	var near_door: float = Vector2(tile.global_position.x, tile.global_position.z).distance_to(g.home_spot) if tile != null else 99.0
	if g.home_door:
		_check(tile != null and label != null and label.text == "Casa de Ana María" and near_door < 12.0, "Casa de Ana María on a tile over the door of your house (%.1f m from it)" % near_door)
	else:
		_check(tile == null, "no tile with your name on a front while no house is yours")
	# your name in people's mouths
	var line := ["¡Ay, hermosa! Tiés cara de calcetín hervío.", "Gracias, maja, muchas gracias.", "Mira tu vecino, qué majo."]
	var n = g.spawn_neighbour(g.player.p + Vector2(2, 0), true)
	g.near_npc = n
	var who: String = g.generic_name(n)
	g.si = 0
	var early: Array = P.by_name(line, who)
	var early_w: Array = P.whispers(Loc.t("whisper"))
	g.si = g.steps.size()                        # (the whole story done, where there is one)
	var share: float = P.town_share()
	var later: Array = P.by_name(line, who)
	var later_w: Array = P.whispers(Loc.t("whisper"))
	var story: bool = g.steps.any(func(s): return s.has("card") and s.get("log", true) != false)
	_check(String(later[0]).contains("Ana María") and share >= 1.0 and not later_w.any(func(w): return String(w).contains("Eufrasia")) and later_w.any(func(w): return String(w).contains("Ana María"))
		and ((early == line and early_w.any(func(w): return String(w).contains("Eufrasia"))) if story else (early == later and early_w == later_w)),
		"a neighbour of no name: %s your name (%.0f %% of the story done), and nobody mutters that you are somebody else's" % [
		"hermosa at first; with the story done" if story else "the town has no story, so from the day you sign", share * 100.0])
	if pictures and tile != null:
		g.si = was_si
		var out := Vector3(tile.global_transform.basis.z.x, 0.0, tile.global_transform.basis.z.z).normalized()      # (its front, to the street)
		var eye: Vector3 = tile.global_position + out * 4.0 + Vector3(0, -1.1, 0)
		g.player.p = Vector2(eye.x, eye.z) + Vector2(out.x, out.z) * 3.0
		g.player.sync()
		await _frames(20)
		await _view_at(eye, tile.global_position + Vector3(0, -0.9, 0), "padron_casa", 50.0)
	g.near_npc = null
	g.npcs.erase(n)
	n.queue_free()
	g.si = was_si
	g.stats = was_stats
	P.plaque()

## What the town says about your missions (chismes.gd; the user, 16 Nov 2026): the next talk with a neighbour of no name
## after a mission is about it, then half, a quarter and a tenth of them, and after that it is one more of their sayings;
## two missions before any talk wait in a queue, the second keeping its 100 % for its turn; each neighbour says it as they
## are (glad, against, not caring); and it is all kept in a saved game.
## Feet on the pavements (27 Nov 2026; the user: "Parece que levita el jugador"): the figure goes down to the pavement's
## sheet, 6 cm under the ground, and nowhere else; the body stays where it was.
func _aceras_checks() -> void:
	var down: float = MapData.PAVEMENT_DOWN
	# a stretch of an ordinary street with room on its pavement: its middle, and a metre in from the kerb
	var mid := Vector2.ZERO
	var pav := Vector2.ZERO
	var found := false
	for sg in MapData.segs:
		var r: Dictionary = sg.road
		if int(r["k"]) != 0 or int(r.get("paved", 0)) != 0 or String(r["h"]).begins_with("motorway") or sg.a.distance_to(sg.b) < 20.0:
			continue
		var m: Vector2 = (sg.a + sg.b) / 2.0
		var nrm: Vector2 = (sg.b - sg.a).normalized().orthogonal()
		var q: Vector2 = m + nrm * (MapData.fitted_hw(sg) + 1.0)
		if absf(MapData.sunk(q) + down) < 0.0001 and MapData.room_at(q) > 0.6 and absf(MapData.foot(q) - MapData.height(q)) < 0.001 and MapData.sunk(m) == 0.0:
			mid = m
			pav = q
			found = true
			break
	_check(found, "there is a street whose pavement is %d cm under the ground people stand at, and its asphalt is not (%s)" % [roundi(down * 100.0), str(pav)])
	if not found:
		return
	var worst := 0.0
	var lowest := 0.0
	var highest := -1.0
	var last: float = MapData.sunk(mid)
	for i in range(1, 401):
		var v: float = MapData.sunk(mid.lerp(pav, i / 400.0))
		worst = maxf(worst, absf(v - last))
		lowest = minf(lowest, v)
		highest = maxf(highest, v)
		last = v
	_check(worst < 0.012 and lowest >= -down - 0.0001 and highest <= 0.0, "from the middle of the street to its pavement the way down is a slope, not a step (%.1f mm at most at a time, between 0 and %.0f mm)" % [worst * 1000.0, lowest * 1000.0])
	var pl = g.player
	var was_p: Vector2 = pl.p
	var was_y: float = pl.y
	pl.y = 0.0
	MapData.sunk_eye_at = -9             # (wherever you are put down, you are looked at: the game sets it again next frame)
	pl.p = pav
	pl.sync()
	var on_pav: float = pl.vis.position.y
	var body: float = pl.global_position.y - MapData.height(pav)
	pl.p = mid
	pl.sync()
	var on_road: float = pl.vis.position.y
	var statue = load("res://scripts/chara.gd").new()        # (a figure stood somewhere by hand: a statue, a mannequin)
	statue.setup(pl.look)
	g.world.add_child(statue)
	statue.p = pav
	statue.sync()
	var stood: float = statue.vis.position.y
	statue.queue_free()
	MapData.sunk_hold_at = Engine.get_process_frames()
	pl.p = pav + Vector2(0.05, 0.0)
	pl.sync()
	var held: float = pl.vis.position.y
	MapData.sunk_hold_at = -9
	pl.p = mid
	pl.sync()
	_check(stood == 0.0 and held == 0.0, "a figure stood by hand on a pavement stays where it was put, and so does everybody while the creator asks (%.3f, %.3f)" % [stood, held])
	_check(absf(on_pav + down) < 0.0005 and absf(body) < 0.002 and on_road == 0.0, "on the pavement your figure is set down on it and your body stays at the ground's level; on the asphalt nothing moves (figure %.3f, body %.3f, on the road %.3f)" % [on_pav, body, on_road])
	# decks: whoever stands on something of its own height is not sunk, pavement under it or not
	var decks := 0
	var over := 0
	var sunk_on_deck := 0
	for d in MapData.decks:
		var o: Vector2 = d["o"]
		if absf(MapData.foot(o) - MapData.height(o)) < 0.004:      # (a deck at the ground's own level is no deck here: chara.gd _sink, the same measure)
			continue
		decks += 1
		if MapData.sunk(o, true) < 0.0:
			over += 1
		pl.p = o
		pl.sync()
		if pl.vis.position.y != 0.0:
			sunk_on_deck += 1
	_check(sunk_on_deck == 0, "nobody is sunk on a deck (%d decks off the ground, %d of them over a pavement)" % [decks, over])
	# what is drawn over the pavements: footpaths, squares, streets paved in brick
	var wrong := 0
	var looked := 0
	for sg in MapData.segs:
		var r: Dictionary = sg.road
		if int(r["k"]) != 2 and not MapData.level_paving(r):         # (a street of concrete has its kerbs: map_data.gd)
			continue
		var m: Vector2 = (sg.a + sg.b) / 2.0
		var nrm: Vector2 = (sg.b - sg.a).normalized().orthogonal()
		var hw: float = float(r["w"]) / 2.0 - 0.1
		if MapData.level_paving(r):
			hw += MapData.PAVEMENT_OUT / 2.0
		for off in [-hw, 0.0, hw]:
			looked += 1
			if MapData.sunk(m + nrm * off) != 0.0:
				wrong += 1
	if looked == 0:
		_skipped("nobody sunk on a footpath, a square or a street paved in brick (the map has none)")
	else:
		_check(wrong == 0, "nobody is sunk on a footpath, a square or a street paved in brick (%d spots looked at, %d wrong)" % [looked, wrong])
	# the houses' own pavements, 3 cm over the ground: nobody is set down on those, nor on their kerb
	var slabs: int = MapData.slab_count()
	var on_slab := 0
	var by_kerb := 0
	for t in range(0, slabs, maxi(1, slabs / 400)):
		var ctr: Vector2 = (MapData._slab_v[t * 3] + MapData._slab_v[t * 3 + 1] + MapData._slab_v[t * 3 + 2]) / 3.0
		if MapData.sunk(ctr) != 0.0:
			on_slab += 1
		for dir in [Vector2(0.2, 0.0), Vector2(-0.2, 0.0), Vector2(0.0, 0.2), Vector2(0.0, -0.2)]:
			if MapData.sunk(MapData._slab_v[t * 3] + dir) != 0.0:
				by_kerb += 1
	if slabs == 0 and MapData.houses.is_empty():
		_skipped("nobody set down on a house's own pavement or on its kerb (no hand-built house in this town: no slabs)")
	else:
			_check((slabs > 0 or MapData.floors_off) and on_slab == 0 and by_kerb == 0, "nobody is set down on a house's own pavement or on its kerb (%d slabs known; %d and %d spots wrong)" % [slabs, on_slab, by_kerb])
	var t_us := Time.get_ticks_usec()
	var probe: Vector2 = pav               # (the dearest spot to ask about: on a pavement, a kerb's breadth from a house's slabs)
	for t in range(slabs):
		var v0: Vector2 = MapData._slab_v[t * 3]
		for dir in [Vector2(0.4, 0.0), Vector2(-0.4, 0.0), Vector2(0.0, 0.4), Vector2(0.0, -0.4)]:
			if MapData.sunk(v0 + dir, true) < -0.05 and MapData.sunk(v0 + dir) < 0.0:
				probe = v0 + dir
		if probe != pav:
			break
	for i in range(2000):
		MapData.sunk(probe + Vector2(0.00001 * i, 0.0))
	print("  ..    MapData.sunk by a house's pavement: %.1f microseconds a call; houses' cache %s" % [(Time.get_ticks_usec() - t_us) / 2000.0, str(g.world.lotes.cache_state) if g.world.lotes != null else "no lots"])
	var stale := 0
	for c in MapData.floors:                     # (a square is kept for any of its four spots of 25 cm: _aceras_tri)
		var q := (Vector2(c) + Vector2(0.5, 0.5)) * MapData.FLOOR_CELL
		var on := 0
		for d in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			if MapData.sunk(q + d * MapData.FLOOR_CELL * 0.25, true) < 0.0:
				on += 1
		if on == 0:
			stale += 1
			print("  ..    a square kept as built over, off every pavement: %s at %s" % [c, q])
	_check(stale * 5 <= MapData.floors.size(), "the squares kept as built over (data/aceras_suelos.json: %d) are on pavements (%d are not)" % [MapData.floors.size(), stale])
	pl.p = was_p
	pl.y = was_y
	pl.sync()

func _aceras_meshes(root: Node, out: Array) -> void:
	for c in root.get_children():
		if c is CharacterBody3D:
			continue
		if c is MeshInstance3D and (c as MeshInstance3D).mesh != null:
			out.append(c)
		_aceras_meshes(c, out)

## What is built over the pavements' sheet, and whether anybody's feet go into it. Every face that looks up within
## reach of a shoe of the ground, of every mesh in the town, shown or not (a place done up later has its floors too):
## - Those of the hand-built places, from 4.5 cm under the ground to 15 over, at a spot where the streets alone would
##   set a figure down and no deck holds people up, are the squares kept in data/aceras_suelos.json: MapData leaves
##   people there at the ground's level, as before. --escribe writes the file; without it the file has to be current.
##   (The houses' own pavements are not in it: MapData reads them from their meshes each time the town is built.)
## - And the test of it all: with everything MapData.sunk knows, nowhere is a figure set down under a face of anything.
func _aceras_suelos(write: bool) -> void:
	var t0 := Time.get_ticks_msec()
	MapData.lift_on = false                 # (what is worked out here is what the file is for: the ground, and the decks, as they are)
	var cells := {}
	var by := {}
	var into := {}
	var meshes: Array = []
	_aceras_meshes(g.world, meshes)
	var tris := 0
	for mi: MeshInstance3D in meshes:
		var top: Node = mi
		while top.get_parent() != g.world:
			top = top.get_parent()
		var lot: bool = top == mi and String(mi.name).begins_with("lote_")
		var sheet: bool = top == mi and not lot              # (the world's own sheets, and whatever a place lays as one: puente.gd)
		var scr: Script = top.get_script()
		var who: String = scr.resource_path.get_file() if scr != null else ("the houses" if lot else "sheet " + String(top.name))
		if scr != null and "id" in top and scr.resource_path.ends_with("casas.gd"):
			who = "casa " + String(top.id)
		var xf: Transform3D = mi.global_transform
		var mesh: Mesh = mi.mesh
		for sf in range(mesh.get_surface_count()):
			if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(sf) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var arr: Array = mesh.surface_get_arrays(sf)
			if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
				continue
			var vs: PackedVector3Array = xf * (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var ix := PackedInt32Array()
			if arr[Mesh.ARRAY_INDEX] != null:
				ix = arr[Mesh.ARRAY_INDEX]
			else:
				ix.resize(vs.size())
				for k in range(vs.size()):
					ix[k] = k
			var i := 0
			var n := ix.size()
			while i + 2 < n:
				var a: Vector3 = vs[ix[i]]
				var b: Vector3 = vs[ix[i + 1]]
				var c: Vector3 = vs[ix[i + 2]]
				i += 3
				var nrm := (b - a).cross(c - a)
				var l2 := nrm.length_squared()
				if l2 < 1e-10 or nrm.y * nrm.y < 0.81 * l2:
					continue
				var mid := Vector2((a.x + b.x + c.x) / 3.0, (a.z + b.z + c.z) / 3.0)
				var rel: float = (a.y + b.y + c.y) / 3.0 - MapData.height(mid)
				if rel < -0.6 or rel > 0.7:
					continue
				if sheet:              # (a sheet lies on the ground as it is: its middle tells; and the town's own are too big to go over spot by spot)
					if rel < -0.045 or rel > 0.15:
						continue
					if MapData.sunk(mid, true) >= 0.0 and MapData.sunk(Vector2(a.x, a.z), true) >= 0.0 and MapData.sunk(Vector2(b.x, b.z), true) >= 0.0 and MapData.sunk(Vector2(c.x, c.z), true) >= 0.0:
						continue
				tris += 1
				var got := _aceras_tri(a, b, c, {} if lot else cells, lot)
				if got.x > 0 and not lot:
					by[who] = int(by.get(who, 0)) + got.x
				if got.y > 0:
					into[who] = int(into.get(who, 0)) + got.y
	# the floors to stand people on: in every state the places can be in (worn and restored, with the works or without)
	await get_tree().physics_frame
	var best_a: Dictionary = _suelos_altos()
	var flipped: Array = _suelos_estados(g.world, [])
	await get_tree().physics_frame
	await get_tree().physics_frame
	var best_b: Dictionary = _suelos_altos()
	_suelos_estados(g.world, flipped)
	await get_tree().physics_frame
	var up_a: Dictionary = _suelos_celdas(best_a)
	var up_b: Dictionary = _suelos_celdas(best_b)
	var ups := {}
	for c in up_a:
		if up_b.has(c):
			ups[c] = mini(int(up_a[c]), int(up_b[c]))
	print("ACERAS SUELOS: floors to stand people on: %d squares (%.0f m2), of %d spots of 25 cm 3.5 to 10 cm up (%d in the other states; %d places switched)" % [ups.size(), ups.size() * MapData.FLOOR_CELL * MapData.FLOOR_CELL, best_a.size(), best_b.size(), flipped.size()])
	MapData.lift_on = true
	var names: Array = by.keys()
	names.sort_custom(func(x, y): return int(by[x]) > int(by[y]))
	print("ACERAS SUELOS: %d squares of %.2f m built over a pavement by hand, from %d faces near the ground in %d meshes; %d slabs of the houses' own (%d ms)" % [cells.size(), MapData.FLOOR_CELL, tris, meshes.size(), MapData.slab_count(), Time.get_ticks_msec() - t0])
	for w in names:
		print("  %-28s %d" % [w, by[w]])
	var missing := 0
	for c in cells:
		if not MapData.floors.has(c):
			missing += 1
	var extra := 0
	for c in MapData.floors:
		if not cells.has(c):
			extra += 1
	if write:
		var flat: Array = []
		var keys: Array = cells.keys()
		keys.sort()
		for c in keys:
			flat.append(c.x)
			flat.append(c.y)
		var up_flat: Array = []
		var up_keys: Array = ups.keys()
		up_keys.sort()
		for c in up_keys:
			up_flat.append(c.x)
			up_flat.append(c.y)
			up_flat.append(ups[c])
		var f := FileAccess.open(MapData.data_file("aceras_suelos.json"), FileAccess.WRITE)
		f.store_string(JSON.stringify({"cell": MapData.FLOOR_CELL, "cells": flat, "up": up_flat}) + "\n")
		f.close()
		print("ACERAS SUELOS: written, %d squares (%d new, %d gone), %d to stand people on; run it again without --escribe for the test of it" % [cells.size(), missing, extra, ups.size()])
		return
	var up_missing := 0
	var up_wrong := 0
	for c in ups:
		if not MapData.ups.has(c):
			up_missing += 1
		elif absf(float(MapData.ups[c]) * 1000.0 - float(ups[c])) > 2.0:
			up_wrong += 1
	var up_extra := 0
	for c in MapData.ups:
		if not ups.has(c):
			up_extra += 1
	_check(up_missing == 0 and up_wrong == 0 and up_extra == 0, "the floors to stand people on in data/aceras_suelos.json are current (%d missing, %d at another height, %d there for nothing: --aceras-suelos --escribe writes it again)" % [up_missing, up_wrong, up_extra])
	# and with them: of the spots where a hand-built floor stands 3.5 to 10 cm over the ground, how many still have the
	# feet more than 3 cm under it (the edges of a narrow walk, a corner: a square is stood on when most of it is floor),
	# and how many spots of those squares that are not floor have the feet up in the air
	var off := 0
	for k in best_a:
		var q := (Vector2(k) + Vector2(0.5, 0.5)) * 0.25
		if float(best_a[k]) - (MapData.foot(q) - MapData.height(q)) > 0.03:
			off += 1
	var air := 0
	for c in MapData.ups:
		for dx in [0, 1]:
			for dz in [0, 1]:
				var k := Vector2i(c.x * 2 + dx, c.y * 2 + dz)
				if not best_a.has(k):
					air += 1
	print("  ..    with the floors stood on: %.0f m2 of floor still over the feet by more than 3 cm, %.0f m2 of their squares' edges stood on in the air (before: %.0f m2 over the feet)" % [off * 0.0625, air * 0.0625, best_a.size() * 0.0625])
	if MapData.ups.is_empty() and best_a.size() < 16:       # (under a square metre of spots, the rim of a floor laid 3 cm up where the ground falls under it, is no floor to be stood on: the town clock's square, 7 Dec 2026)
		_skipped("people stand on the hand-built places' low floors (no hand-built place lays a floor 3.5 to 10 cm up in this town: %.2f m2 of spots that high)" % (best_a.size() * 0.0625))
	else:
		_check(not MapData.ups.is_empty() and off * 3 < best_a.size() and air < MapData.ups.size(), "people stand on the hand-built places' low floors: of %.0f m2 of floor 3.5 to 10 cm up, %.0f m2 left over the feet (%.0f m2 of edges in the air)" % [best_a.size() * 0.0625, off * 0.0625, air * 0.0625])
	_check(missing == 0 and extra == 0, "data/aceras_suelos.json is current: every square a hand-built place lays over a pavement, and no other (%d missing, %d there for nothing: --aceras-suelos --escribe writes it again)" % [missing, extra])
	# (The houses leave a few: a doorstep or a garage's ramp out on a pavement where the house lays no slabs of its own,
	# 232 spots of 25 cm in the whole town on 27 Nov 2026. Feet were 5 cm into those before; they are no floor.)
	var bad := 0
	var steps: int = int(into.get("the houses", 0))
	var worst: Array = into.keys()
	worst.sort_custom(func(x, y): return int(into[x]) > int(into[y]))
	for w in worst:
		if w != "the houses":
			bad += int(into[w])
	for w in worst.slice(0, 20):
		print("  (feet into it) %-28s %d" % [w, into[w]])
	_check((MapData.slab_count() > 0 or MapData.houses.is_empty()) and bad == 0 and steps < 400, "nowhere is a figure set down under a floor: of all the faces near the ground, none stands over where MapData.sunk puts the feet (%d spots; %d more on the houses' doorsteps and ramps; %d slabs of the houses' own known)" % [bad, steps, MapData.slab_count()])

## A face that looks up, spot by spot (every 25 cm). Returns how many spots of it are [within reach of a shoe of the
## ground, over nothing but pavement by the streets alone, and on no deck -- their squares go in `cells` --, over where
## MapData.sunk, with all it knows, puts somebody's feet (1.5 cm of grace: a paving laid just over the sheet)]
## Every 25 cm, the highest face of a hand-built place (obra.gd) that looks up 3.5 to 10 cm over the ground, where no
## deck is, out of any solid (a wall, a planter: nobody's feet get there) and shown within its place (a state that is
## not shown -- the ruin of a place restored -- is not walked on). Vector2i(spot) -> metres over the ground.
const SUELO_BAJO := 0.035
const SUELO_ALTO := 0.10
const SUELO_NO := ["agua", "seto",
	"cn_pav", "cn_cemento", "cn_cesped_a", "cn_cesped_b", "cn_tenis", "cn_tenis_rojo", "cn_raya", "cn_raya7", "cn_franja"]      # (the floors inside the football ground's walls, in the town: nobody gets in there; the one you walk in is a set with its own deck -- camponuevo.gd, 28 Nov 2026)
const SUELO_FUERA := ["casa_fuera.gd", "camponuevo_dentro.gd"]     # (six fronts, one shown at a time, each with its own steps and yard: set_state)
func _suelos_altos() -> Dictionary:
	var best := {}
	var meshes: Array = []
	_aceras_meshes(g.world, meshes)
	var space: PhysicsDirectSpaceState3D = g.world.get_world_3d().direct_space_state
	var pq := PhysicsPointQueryParameters3D.new()
	pq.collision_mask = 1
	pq.collide_with_areas = false
	for mi: MeshInstance3D in meshes:
		var ob: Node = mi.get_parent()
		var shown: bool = mi.visible
		while ob != null and ob != g.world and not is_instance_of(ob, ObraS):
			if ob is Node3D and not (ob as Node3D).visible:
				shown = false
			ob = ob.get_parent()
		if ob == null or ob == g.world or not shown:
			continue
		var scr: Script = ob.get_script()
		if scr != null and scr.resource_path.get_file() in SUELO_FUERA:
			continue
		if "_mats" in ob and mi.material_override != null:      # (water and hedges are not walked on: Pretil, 27 Nov 2026)
			var key = (ob._mats as Dictionary).find_key(mi.material_override)
			if key is String and key in SUELO_NO:
				continue
		var xf: Transform3D = mi.global_transform
		var mesh: Mesh = mi.mesh
		for sf in range(mesh.get_surface_count()):
			if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(sf) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var arr: Array = mesh.surface_get_arrays(sf)
			if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
				continue
			var vs: PackedVector3Array = xf * (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			var ix := PackedInt32Array()
			if arr[Mesh.ARRAY_INDEX] != null:
				ix = arr[Mesh.ARRAY_INDEX]
			else:
				ix.resize(vs.size())
				for k in range(vs.size()):
					ix[k] = k
			var i := 0
			while i + 2 < ix.size():
				var a: Vector3 = vs[ix[i]]
				var b: Vector3 = vs[ix[i + 1]]
				var c: Vector3 = vs[ix[i + 2]]
				i += 3
				var nrm := (b - a).cross(c - a)
				var l2 := nrm.length_squared()
				if l2 < 1e-10 or nrm.y * nrm.y < 0.81 * l2:
					continue
				var a2 := Vector2(a.x, a.z)
				var b2 := Vector2(b.x, b.z)
				var c2 := Vector2(c.x, c.z)
				var mid: Vector2 = (a2 + b2 + c2) / 3.0
				var rel_mid: float = (a.y + b.y + c.y) / 3.0 - MapData.height(mid)
				if rel_mid < -0.3 or rel_mid > 0.4:
					continue
				var det: float = (b2 - a2).cross(c2 - a2)
				if absf(det) < 1e-8:
					continue
				var lo: Vector2 = a2.min(b2).min(c2)
				var hi: Vector2 = a2.max(b2).max(c2)
				for kx in range(floori(lo.x / 0.25), floori(hi.x / 0.25) + 1):
					for kz in range(floori(lo.y / 0.25), floori(hi.y / 0.25) + 1):
						var q := Vector2((kx + 0.5) * 0.25, (kz + 0.5) * 0.25)
						var u: float = (q - a2).cross(c2 - a2) / det
						var v: float = (b2 - a2).cross(q - a2) / det
						if u < 0.0 or v < 0.0 or u + v > 1.0:
							continue
						var h: float = MapData.height(q)
						var rel: float = a.y + (b.y - a.y) * u + (c.y - a.y) * v - h
						if rel < SUELO_BAJO or rel > SUELO_ALTO:
							continue
						var key := Vector2i(kx, kz)
						if float(best.get(key, -1.0)) >= rel:
							continue
						if absf(MapData.foot(q) - h) >= 0.004:       # (a deck: it says where people stand there)
							continue
						pq.position = Vector3(q.x, h + rel + 0.06, q.y)
						var inside := false
						for hit in space.intersect_point(pq, 4):
							if hit["collider"] is StaticBody3D:
								inside = true
						if not inside:
							best[key] = rel
	return best

## the squares of FLOOR_CELL (four spots of 25 cm) three or four of whose spots are floor: how high, in millimetres
func _suelos_celdas(best: Dictionary) -> Dictionary:
	var acc := {}
	for k in best:
		var c := Vector2i(floori(k.x / 2.0), floori(k.y / 2.0))
		acc[c] = (acc.get(c, Vector2.ZERO) as Vector2) + Vector2(float(best[k]), 1.0)
	var out := {}
	for c in acc:
		var a: Vector2 = acc[c]
		if a.y >= 3.0:
			out[c] = roundi(a.x / a.y * 1000.0)
	return out

## The places with more than one state (worn and restored: cuevas.gd, toros.gd; with the works or without: puente.gd),
## each put in its other one; given those back, each put back as it was. Returns the ones it switched.
func _suelos_estados(root: Node, back: Array) -> Array:
	if not back.is_empty():
		for n in back:
			if n.has_method("set_restored"):
				n.set_restored(not n.restored)
			else:
				n.set_works(not n.works)
		return back
	var out: Array = []
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n.has_method("set_restored") and "restored" in n:
			n.set_restored(not n.restored)
			out.append(n)
		elif n.has_method("set_works") and "works" in n:
			n.set_works(not n.works)
			out.append(n)
		stack.append_array(n.get_children())
	return out

var _ac_blocks = null            # Vector2i(square of 20 m) -> the blocks of buildings (MapData.outlines) near it
func _aceras_indoors(q: Vector2) -> bool:
	if _ac_blocks == null:
		_ac_blocks = {}
		for k in range(MapData.outlines.size()):
			var ring: PackedVector2Array = MapData.outlines[k]
			var lo := Vector2(1e9, 1e9)
			var hi := Vector2(-1e9, -1e9)
			for pt in ring:
				lo = lo.min(pt)
				hi = hi.max(pt)
			for cx in range(floori(lo.x / 20.0), floori(hi.x / 20.0) + 1):
				for cy in range(floori(lo.y / 20.0), floori(hi.y / 20.0) + 1):
					var key := Vector2i(cx, cy)
					if not _ac_blocks.has(key):
						_ac_blocks[key] = []
					_ac_blocks[key].append(k)
	for k in _ac_blocks.get(Vector2i(floori(q.x / 20.0), floori(q.y / 20.0)), []):
		if Geometry2D.is_point_in_polygon(q, MapData.outlines[k]):
			return true
	return false

## (`house`: a piece of a street house. Of those only what is laid like a pavement counts -- up to a kerb's height, 6 cm,
## out of doors and a body's breadth from the wall: a doorstep, a plinth or the foot of a wall is no floor, and nobody
## walks inside the walls)
func _aceras_tri(a: Vector3, b: Vector3, c: Vector3, cells: Dictionary, house := false) -> Vector2i:
	const STEP := 0.25
	var a2 := Vector2(a.x, a.z)
	var b2 := Vector2(b.x, b.z)
	var c2 := Vector2(c.x, c.z)
	var det: float = (b2 - a2).cross(c2 - a2)
	if absf(det) < 1e-8:
		return Vector2i.ZERO
	var lo: Vector2 = a2.min(b2).min(c2)
	var hi: Vector2 = a2.max(b2).max(c2)
	var got := 0
	var into := 0
	var x: float = (floorf(lo.x / STEP) + 0.5) * STEP
	while x <= hi.x:
		var z: float = (floorf(lo.y / STEP) + 0.5) * STEP
		while z <= hi.y:
			var q := Vector2(x, z)
			z += STEP
			var u: float = (q - a2).cross(c2 - a2) / det
			var v: float = (b2 - a2).cross(q - a2) / det
			if u < 0.0 or v < 0.0 or u + v > 1.0:
				continue
			var h: float = MapData.height(q)
			var rel: float = a.y + (b.y - a.y) * u + (c.y - a.y) * v - h
			if rel < -0.045 or rel > 0.15:
				continue
			if MapData.sunk(q, true) >= 0.0 or absf(MapData.foot(q) - h) >= 0.004:      # (a deck: chara.gd _sink leaves people on one alone, by the same measure)
				continue
			cells[Vector2i(floori(q.x / MapData.FLOOR_CELL), floori(q.y / MapData.FLOOR_CELL))] = true
			got += 1
			var feet: float = MapData.sunk(q)
			if feet == 0.0:                          # (off the streets: down to the earth and the fields, chara.gd _sink)
				feet = -MapData.drawn_depth(q)
			if feet < 0.0 and rel > feet + 0.015 and (not house or (rel <= 0.06 and not _aceras_indoors(q) and MapData.room_at(q) > 0.3)):
				into += 1
		x += STEP
	return Vector2i(got, into)

## The Plaza de Jesús Requejo (requejo.gd): the Red Cross's block (its name in the game: requejo.gd's NAME) and the park
## behind it, built by hand on its house of the map: the block of flats, its two wings, the mural, the barriers of the
## square, the park's trees and benches, and the transformer hut on the corner (Texturas's requejo_1, handed over too);
## its fronts stop you, its roof closes, nothing of it stands in a street.
## why the town might be standing still (a failing check's message): what stops game._physics_process early
func _why_still() -> String:
	return "phase %s, paused %s, map %s, tree paused %s, time scale %.2f, in car %s, indoors %s" % [g.phase, g.paused, g.map_open,
		get_tree().paused, Engine.time_scale, g.in_car != null, g.indoors]

## the garages you drive into: the shutter, the bay, the horn, the bill
func _garage_bay_checks() -> void:
	_check(g.garages.size() == MapData.garages.size() and MapData.garages.all(func(d): return g.garages.any(func(x): return x.id == String(d["id"]))), "a garage with a bay inside for each one the map has (%d)" % MapData.garages.size())
	if g.in_car == null:
		g._enter_car(g.paca_car)
	var c = g.in_car
	for gar in g.garages:
		_tow_away_from(gar.mouth, 30.0)
		c.repair()
		c.place(gar.mouth + gar.out * 60.0, 0.0)
		await _frames(90)
		var shut: bool = gar.open <= 0.0 and not gar._gate.disabled
		var hit := get_tree().root.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(
			MapData.at(gar.apron, 1.0), MapData.at(gar.spot, 1.0), 1))
		c.place(gar.apron, atan2(-gar.out.x, -gar.out.y))
		await _frames(100)
		_check(shut and not hit.is_empty() and gar.open >= 1.0 and gar._gate.disabled, "%s: the shutter is down with nobody about and rolls up when a car comes to the door" % gar.id)
		g._crash(c, 12.0)
		g.money = 60
		await _frames(10)
		var outside: bool = not g.at_garage and g.hud.prompt.text == Loc.t("p_garage_in")
		for i in range(600):                     # drive in, gently, and stop in the middle of the bay
			var inn: float = -(c.p - gar.mouth).dot(gar.out)
			if inn >= gar.d * 0.5:
				break
			if c.vel.length() < 3.0:
				Input.action_press("forward")
			else:
				Input.action_release("forward")
			await get_tree().physics_frame
		Input.action_release("forward")
		Input.action_press("handbrake")
		await _frames(50)
		Input.action_release("handbrake")
		var price: int = g.repair_price(c)
		g.llamadas.reset()                       # (a call left ringing by an earlier check: the phone's «Coger» would win)
		if g.phone_call != null:
			g._hang_up()
		await _frames(20)
		_check(outside and gar.holds(c.p, c.spec["len"]) and g.at_garage and g.hud.prompt.text.contains("%d €" % price),
			"%s: at the door they tell you to bring it in; inside, the price and the horn (%s)" % [gar.id, g.hud.prompt.text])
		g._horn_cool = 0.0
		g.honk()
		await _frames(30)
		var held: bool = g.mending != null and c.hp < c.spec["hp"] and g.money == 60 and g.cam_fixed != null
		await _frames(50)
		var down: bool = gar.open <= 0.0 and not gar._gate.disabled
		if shots:
			await _shot("garage_%s_shut" % gar.id)
		await _frames(200)
		_check(held and down and g.mending == null and c.hp == c.spec["hp"] and g.money == 60 - price and g.cam_fixed == null,
			"%s: honk and the shutter comes down, they work on it, and only then is it mended and charged (%d €)" % [gar.id, price])
		await _frames(70)
		_check(gar.open >= 1.0 and gar._gate.disabled, "%s: and up it goes again to let you out" % gar.id)

## moves parked cars out of the way round a spot
func _tow_away_from(p: Vector2, r: float) -> void:
	for c in g.cars:
		if c != g.in_car and c.p.distance_to(p) < r:
			c.place(c.p + Vector2(0, 400.0 + randf() * 60.0), c.h)

## a picture from a camera of its own (the game's goes on following you)
func _view_at(from: Vector3, at: Vector3, name: String, fov := 50.0) -> void:
	var vc := Camera3D.new()
	g.add_child(vc)
	vc.fov = fov
	vc.position = from
	vc.look_at(at)
	vc.current = true
	await _frames(6)
	await _shot(name)
	vc.queue_free()
	g.cam.make_current()

func _perros_checks(pictures := false) -> void:
	var P = g.perros
	_check(P != null and P.list.size() == 5, "five roaming dogs are out on the town (%d)" % (P.list.size() if P != null else 0))
	if P == null or P.list.is_empty():
		return
	var breeds := {}
	var ok_scale := true
	var grounded := true
	for d in P.list:
		breeds[String(d["breed"])] = true
		var sc: float = (d["body"] as Node3D).scale.x
		if sc <= 0.02 or sc >= 1.0:
			ok_scale = false
		var dy: float = absf((d["root"] as Node3D).position.y - MapData.foot(d["p"]))
		if dy > 0.05:
			grounded = false
	_check(breeds.has("galgo") and breeds.has("mastin") and breeds.has("chucho") and ok_scale and grounded,
		"all three breeds (galgo, mastin, chucho) spawn at true scale and stand flush on the pavement (%s)" % [", ".join(breeds.keys())])
	var start_pos: Array = []
	for d in P.list:
		start_pos.append(d["p"])
	await _frames(120)
	var moved := 0
	for i in range(P.list.size()):
		if (P.list[i]["p"] as Vector2).distance_to(start_pos[i] as Vector2) > 0.3:
			moved += 1
	_check(moved >= 3, "the dogs stroll along the pavements on their own (%d of %d moved in 2 s)" % [moved, P.list.size()])
	var d0: Dictionary = P.list[0]
	var saved_p: Vector2 = g.player.p
	var saved_clock: float = g.clock
	g.set_time(12.0)
	g.raining = false
	g.player.p = (d0["p"] as Vector2) + Vector2(1.1, 0.0)
	g.player.sync()
	await _frames(3)
	var found = P.near(g.player.p)
	var pets_before: int = P.pet_count
	if found != null:
		P.pet(found)
	await _frames(5)
	_check(found == d0 and P.pet_count == pets_before + 1 and String(d0["state"]) == "pet" and d0["heart"] != null and (d0["heart"] as Sprite3D).visible and Loc.t("p_pet").contains("Acariciar"),
		"approaching a dog lets you pet it (%s -> state %s, heart shown)" % [Loc.t("p_pet"), String(d0["state"])])
	if pictures:
		# Line up one galgo, one mastin and one chucho on a sunlit open stretch of the Plaza / street next to the player
		var by_b := {}
		for d in P.list:
			if not by_b.has(d["breed"]):
				by_b[d["breed"]] = d
		var th: Dictionary = _hall()
		var base_p: Vector2 = g._pavement(Vector2(th["m"][0], th["m"][1]) + Vector2(22.0, 26.0))
		var idx := 0
		for bname in ["galgo", "mastin", "chucho"]:
			if by_b.has(bname):
				var dg: Dictionary = by_b[bname]
				dg["p"] = base_p + Vector2((idx - 1) * 1.5, 0.0)
				dg["h"] = 0.35
				dg["state"] = "idle"
				dg["t"] = 10.0
				dg["y"] = 0.0
				(dg["pivot"] as Node3D).rotation.x = 0.0
				P._play(dg, "Idle", 0.0)
				P._sync(dg)
				idx += 1
		g.player.p = base_p + Vector2(-2.7, -0.3)
		g.player.h = 0.5
		g.player.sync()
		if by_b.has("galgo"):
			P.pet(by_b["galgo"])
		await _frames(2)
		await _view_at(MapData.at(base_p + Vector2(0.4, 4.4), 1.45), MapData.at(base_p + Vector2(-0.3, 0.0), 0.55), "perros_razas", 46.0)
	# Car hit + quick recovery
	var hits_before: int = P.hit_count
	P.hit(d0, Vector2(9.0, 0.0), 7.0, true, 3.0)
	var flew: bool = String(d0["state"]) == "fly" and P.hit_count == hits_before + 1
	var saw_down := false
	var recovered := false
	for _k in range(280):
		await _frames(1)
		if String(d0["state"]) == "down":
			saw_down = true
		if saw_down and (String(d0["state"]) == "flee" or String(d0["state"]) == "walk"):
			recovered = absf((d0["pivot"] as Node3D).rotation.x) < 0.01
			break
	_check(flew and saw_down and recovered, "a fast car sends a dog flying (flew=%s, down=%s) and it hops right back up (recovered=%s)" % [flew, saw_down, recovered])
	# Vet door biscuits (5 € -> 5 units) + hand feeding -> guides player to nearest saffron flower (zero hint text)
	var saved_money: int = g.money
	g.money = 20
	if P.VET_SPOTS.is_empty():                   # (no vet's door in this town yet: the biscuits, and what comes of feeding a dog, wait for one)
		g.money = saved_money
		return
	var vspot: Vector2 = P.VET_SPOTS[0]
	g.player.p = vspot + Vector2(-1.1, 0.2)
	g.player.h = atan2(vspot.x - g.player.p.x, vspot.y - g.player.p.y)
	g.player.sync()
	await _frames(4)
	var vet_ok: bool = P.can_buy() and P.buy_prompt().contains("5 €")
	var bought: bool = P.buy()
	var qty_after_buy: int = int(g.stats.get("inv", {}).get(P.BISCUIT_ID, 0))
	_check(vet_ok and bought and g.money == 15 and qty_after_buy == 5,
		"vet door sells 5 Dog Biscuits for 5 € (can_buy=%s, money=%d, qty=%d)" % [vet_ok, g.money, qty_after_buy])
	if pictures:
		await _view_at(MapData.at(vspot + Vector2(-3.6, 2.2), 1.55), MapData.at(vspot, 1.0), "perros_veterinario", 48.0)
	# ...and the Clínica Veterinaria Matritellus sells them inside, at its counter (the user, 29 Nov 2026: "Que aparezcan
	# las galletas para perro dentro"), and no longer on its pavement, by the green arrow in
	var inside = P._vet_inside()
	# Feed d0 by hand near a saffron flower and verify eat -> heart -> guide -> wait/look-back -> reach flower
	var fl = P._nearest_saffron(g.player.p)
	var fl_p: Vector2 = fl["p"] if fl != null else (vspot + Vector2(0.0, 20.0))
	g.player.p = g._pavement(fl_p + Vector2(-16.0, 0.0))
	g.player.sync()
	d0["p"] = g.player.p + Vector2(1.5, 0.0)
	d0["state"] = "idle"
	d0["t"] = 5.0
	d0["y"] = 0.0
	(d0["pivot"] as Node3D).rotation.x = 0.0
	P._sync(d0)
	await _frames(3)
	var fed: bool = P.feed(d0)
	var qty_after_feed: int = int(g.stats.get("inv", {}).get(P.BISCUIT_ID, 0))
	var saw_eat := false
	var saw_guide := false
	var saw_lookback := false
	var guide_d0: float = (d0["p"] as Vector2).distance_to(fl_p)
	var shot_feed := false
	for _k in range(360):
		await _frames(1)
		if String(d0["state"]) == "feed" and int(d0["feed_phase"]) == 1:
			saw_eat = true
			if pictures and not shot_feed:
				shot_feed = true
				var mid_f: Vector2 = (g.player.p + (d0["p"] as Vector2)) * 0.5
				await _view_at(MapData.at(mid_f + Vector2(0.4, 3.2), 1.3), MapData.at(mid_f, 0.55), "perros_galleta", 46.0)
		if String(d0["state"]) == "guide":
			saw_guide = true
			if bool(d0["guide_wait"]) or bool(d0["guide_arrived"]):
				saw_lookback = true
				break
	var guide_d1: float = (d0["p"] as Vector2).distance_to(d0["guide_target"] as Vector2) if saw_guide else guide_d0
	_check(fed and qty_after_feed == 4 and saw_eat and saw_guide and saw_lookback and guide_d1 < guide_d0,
		"feeding a biscuit by hand makes the dog eat, rejoice, run toward the nearest saffron and turn back to check on you (qty=%d, eat=%s, guide=%s, lookback=%s, %.1f->%.1fm)" % [qty_after_feed, saw_eat, saw_guide, saw_lookback, guide_d0, guide_d1])
	g.money = saved_money
	if g.inventario != null:
		g.inventario.remove_item(P.BISCUIT_ID, 10)
	g.police.reset()
	g.set_time(saved_clock)
	g.player.p = saved_p
	g.player.sync()

func _choques_checks() -> void:
	if g.in_car != null:
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
	g.player.p = g._start["p"]
	await _frames(40)
	var balls := 0
	var widest := 0.0
	var masked := 0
	for n in g.npcs:
		if n.head_r > 0.0:
			balls += 1
			widest = maxf(widest, n.head_r)
		if n.collision_mask & 16:
			masked += 1
	_check(masked == g.npcs.size() and balls > 0, "every neighbour bumps into street furniture (%d of %d), and %d with a head wider than the body have a ball round it (up to %.2f m)" % [masked, g.npcs.size(), balls, widest])
	var hist := {}
	for n in g.npcs:
		var k: String = "%.2f" % snappedf(n.head_r, 0.05)
		hist[k] = int(hist.get(k, 0)) + 1
	print("  ..    head balls: ", hist)
	# walkers still get along: by the nearest of them
	var near_w = null
	for n in g.npcs:
		if n.walker and not n.away and n.aparte == null and (near_w == null or n.p.distance_to(g.player.p) < near_w.p.distance_to(g.player.p)):
			near_w = n
	if near_w != null:
		g.player.p = near_w.p + Vector2(3.0, 0.0)
		await _frames(60)
	var walkers := {}
	for n in g.npcs:
		if n.walker and not n.away and n.visible and n.p.distance_to(g.player.p) < 45.0:
			walkers[n] = n.p
	await _frames(240)
	var went := 0
	for n in walkers:
		if is_instance_valid(n) and n.p.distance_to(walkers[n]) > 1.2:
			went += 1
	_check(walkers.size() == 0 or went * 10 >= walkers.size() * 7, "and those strolling the pavements still get along (%d of %d went on more than 1.2 m in 4 s)" % [went, walkers.size()])
	# one of them, the widest head about, made to walk into the front of a house
	var who = null
	for n in g.npcs:
		if n.id == "" and not n.walker and not n.still and not n.away and n.aparte == null and n.state in ["idle", "walk"] and (who == null or n.head_r > who.head_r):
			who = n
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	var wall := {}
	var r: Dictionary = MapData.nearest_road(g.player.p)
	var u: Vector2 = r["u"]
	for side in [1.0, -1.0]:
		for along in [0.0, 6.0, -6.0, 12.0, -12.0]:
			var at: Vector2 = r["p"] + u * along
			var y: float = MapData.height(at) + 1.4
			var away: Vector2 = Vector2(-u.y, u.x) * side
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(at.x, y, at.y), Vector3(at.x + away.x * 16.0, y, at.y + away.y * 16.0), 1))
			if not hit.is_empty() and absf((hit["normal"] as Vector3).y) < 0.3:
				wall = hit
				break
		if not wall.is_empty():
			break
	_check(who != null and not wall.is_empty(), "a neighbour (%s, head %.2f m) and a house front by the street to walk into" % [who.name if who != null else "-", who.head_r if who != null else 0.0])
	if who == null or wall.is_empty():
		return
	var wn: Vector3 = wall["normal"]
	var nrm := Vector2(wn.x, wn.z).normalized()
	var face := Vector2(wall["position"].x, wall["position"].z)
	g.player.p = face + nrm * 6.0
	who.p = face + nrm * 2.0
	who.tgt = face - nrm * 3.0
	who.state = "walk"
	who.t = 6.0
	who.sync()
	var gap := 99.0
	var first_goal: Vector2 = who.tgt
	var turned := false
	for k in range(150):
		await _frames(1)
		if who.tgt == first_goal:          # (still making for the wall: once it turns, round the corner is no wall's business)
			gap = minf(gap, (who.p - face).dot(nrm))
		else:
			turned = true
	var reach: float = maxf(who.head_r, 0.38)
	_check(gap > reach - 0.06, "walked into the front of a house, it stops with its head out of it (%.2f m from the wall at the nearest, the head %.2f m wide)" % [gap, reach])
	var facing := 1.0
	var off := 0.0
	for k in range(300):                         # (a turn takes a moment: it is given five seconds more to be off)
		facing = Vector2(sin(who.h), cos(who.h)).dot(-nrm)
		off = (who.p - face).dot(nrm)
		turned = turned or who.tgt != first_goal
		if turned and (facing < 0.7 or off > 1.6):
			break
		await _frames(1)
	_check(turned and (facing < 0.7 or off > 1.6), "and it does not stay looking at the wall: it goes off elsewhere (turned %s, %s, %.2f m from it, facing it %.2f)" % [turned, who.state, off, facing])
	# where they potter to next: a free spot, with nothing in the way, by a wall
	who.home = face + nrm * 1.2
	who.p = who.home
	who.sync()
	await _frames(2)
	var clear := 0
	var space2: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for k in range(40):
		var q: Vector2 = g._potter_goal(who)
		var a := Vector3(who.p.x, MapData.foot(who.p) + 1.0, who.p.y)
		var b := Vector3(q.x, MapData.foot(q) + 1.0, q.y)
		if space2.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, g.POTTER_MASK)).is_empty():
			clear += 1
	_check(clear == 40, "a neighbour pottering by a wall picks where to go with nothing in the way (%d of 40)" % clear)
	# and into a fence (street furniture, layer 16)
	var fence := StaticBody3D.new()
	fence.collision_layer = 16
	fence.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(6.0, 1.0, 0.1)
	cs.shape = bx
	fence.add_child(cs)
	g.add_child(fence)
	var at2: Vector2 = face + nrm * 4.0
	var tan := Vector2(-nrm.y, nrm.x)
	fence.global_transform = Transform3D(Basis(Vector3.UP, atan2(nrm.x, nrm.y)), Vector3(at2.x, MapData.height(at2) + 0.5, at2.y))
	who.p = at2 + nrm * 2.0
	who.tgt = at2 - nrm * 2.0
	who.state = "walk"
	who.t = 6.0
	who.sync()
	# (through it, never: stopped on its side; going round an end afterwards, off to potter somewhere else, is fine --
	# with a 3 m fence that is how this failed on 5 Dec 2026, -0.14 and -0.46 m "past" it, never through it)
	var past := INF
	var through := false
	for _k in range(150):
		await _frames(1)
		var pz: float = (who.p - at2).dot(nrm)
		if absf((who.p - at2).dot(tan)) < 3.0 - 0.3:
			past = minf(past, pz)
			if pz < 0.0:
				through = true
	fence.queue_free()
	_check(not through and past > 0.3, "and walked at a works fence it stays on its side (%.2f m from it at the nearest, within its length)" % past)
	# far off, a neighbour pottering about does not walk (with nothing to stop it, into the houses)
	var keep: float = g.npc_far_d2
	g.npc_far_d2 = 0.01           # (everybody counts as far off: from you and from the camera's eye)
	who.p = face + nrm * 3.0
	who.tgt = face - nrm * 3.0
	who.state = "walk"
	who.t = 6.0
	who.sync()
	var p0: Vector2 = who.p
	var trail := PackedStringArray()
	for k in range(60):
		await _frames(1)
		if k < 12:
			trail.append("%s %.3f/%.3f" % [who.state, (who.p - p0).dot(-nrm), who.p.distance_to(p0)])
	print("  ..    far: ", ", ".join(trail))
	g.npc_far_d2 = keep
	_check(who.p.distance_to(p0) < 0.05, "and far off it does not walk (%.2f m)" % who.p.distance_to(p0))
	if shots:
		who.p = face + nrm * 3.0
		who.tgt = face - nrm * 3.0
		who.state = "walk"
		who.t = 6.0
		who.sync()
		g.player.p = face + nrm * 5.5 + tan * 2.5
		var look: Vector2 = (face + nrm * 0.6) - g.player.p
		g.player.h = atan2(look.x, look.y)
		g.cam_yaw = g.player.h
		await _frames(150)
		await _frames(30)
		await _shot("choques_fachada")

func _standby_checks(pictures := false) -> void:
	var CarS = preload("res://scripts/car.gd")
	var was_on: bool = g.standby_on
	var was_touch: bool = Touch.on
	var was_pad: bool = Controls.pad
	var was_play_ui: bool = g.hud.play_ui.visible
	var was_cam: int = g.car_cam
	var was_clock: float = g.clock
	g.standby_on = true
	g.hud.play_ui.visible = true
	g.set_time(11.5)
	Touch.on = false
	Controls.pad = false
	Controls.device_changed.emit()
	if g.in_car != null:
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
	g.player.p = g._start["p"]
	g.hud.timer_slot.visible = false
	g.hud.suspicion_slot.visible = false
	await _frames(30)
	var before_ok: bool = g._car_idle_t > 0.2 and not g._car_idle_on and g.hud.map_slot.modulate.a > 0.9
	g._car_idle_t = g.FOOT_IDLE_SECS - 0.1
	await _frames(55)
	var card_ok: bool = g._car_idle_on and g.hud.car_hints_slot.visible and g.hud._car_hints_title.text == Loc.t("foot_ctrl_title") 		and g.hud._car_hints_row1.get_child_count() == 5 and g.hud._car_hints_row2.get_child_count() == 4 and g.hud.map_slot.modulate.a < 0.05 and not g.arrow.visible
	_check(before_ok and card_ok, "stand still on foot for %d s and, as in a car, the HUD fades and a card of what you do on foot comes up (%d+%d)" % [int(g.FOOT_IDLE_SECS), g.hud._car_hints_row1.get_child_count(), g.hud._car_hints_row2.get_child_count()])
	var shot0: Array = g._idle_shot.duplicate()
	var want0: Vector3 = (shot0[0] as Vector3).lerp(shot0[1], smoothstep(0.0, 1.0, g._idle_shot_t / g.IDLE_CUT)) if not shot0.is_empty() else Vector3.ZERO
	_check(not shot0.is_empty() and g.cam.position.distance_to(want0) < 0.5, "and the camera goes off on a shot of its own, gliding slowly")
	if pictures:
		await _shot("standby_pie_1")
	g._idle_shot_t = g.IDLE_CUT - 0.02
	await _frames(4)
	var shot1: Array = g._idle_shot.duplicate()
	_check(not shot1.is_empty() and (shot1[0] as Vector3).distance_to(shot0[0]) > 1.0 and g._idle_shot_t < 0.5, "after %d s it cuts to another" % int(g.IDLE_CUT))
	var seen_n := 0
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	for k in range(5):
		g._idle_shot_t = g.IDLE_CUT
		await _frames(3)
		var from: Vector3 = g.cam.position
		var you := Vector3(g.player.p.x, g._feet_y() + 1.35, g.player.p.y)
		var to: Vector3 = you + (from - you).normalized() * 0.7          # (short of you: you are not in the way of yourself)
		if from.distance_to(you) < 0.8 or space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1)).is_empty():
			seen_n += 1
		if pictures:
			await _shot("standby_pie_%d" % (k + 2))
	_check(seen_n >= 4, "and from each of them you are in sight (%d of 5)" % seen_n)
	Input.action_press("forward")
	await _frames(10)
	Input.action_release("forward")
	var back_ok: bool = not g._car_idle_on and g._idle_shot.is_empty() and not g.hud.car_hints_slot.visible
	await _frames(40)
	var orbit_d: float = Vector2(g.cam.position.x, g.cam.position.z).distance_to(g.player.p)
	_check(back_ok and g.hud.map_slot.modulate.a > 0.95 and orbit_d < 9.0, "take a step and it is all back: the HUD, and the camera behind you (%.1f m)" % orbit_d)
	g._car_idle_t = g.FOOT_IDLE_SECS - 0.1
	await _frames(20)
	var on2: bool = g._car_idle_on
	g._look_idle = 0.0
	await _frames(2)
	_check(on2 and not g._car_idle_on, "and moving the camera yourself ends it too")
	# (the game hides the clock and the meter every frame when nothing needs them: they are tried here a frame at a time)
	var calm: Array = []
	for slot in [g.hud.timer_slot, g.hud.suspicion_slot]:
		slot.visible = true
		g._look_idle = 1.0                       # (the camera left alone a while: only the clock or the meter is in the way)
		g._car_idle_t = g.FOOT_IDLE_SECS + 1.0
		g._foot_idle_tick(0.02, false, false)
		calm.append(g._standby_calm() or g._car_idle_on)
		slot.visible = false
	g._look_idle = 1.0
	g._car_idle_t = g.FOOT_IDLE_SECS + 1.0
	g._foot_idle_tick(0.02, false, false)
	var bare: bool = g._car_idle_on
	if not bare:
		print("    (bare: phase %s, hud hidden %s, call %s, indoors %s, ask %s, slots %s %s %s)" % [g.phase, g.hud_hidden, g.phone_call != null, g.indoors,
			g._ask != null, g.hud.timer_slot.visible, g.hud.suspicion_slot.visible, g.hud.limit_slot.visible])
	g._reset_car_idle()
	_check(calm == [false, false] and bare, "with a clock running, or the kebab man's temper on screen, standing still does nothing of the sort (without them it does)")
	# in a car, even from the driver's seat
	var c = CarS.new()
	g.add_child(c)
	c.setup("cuatrolatas", 0xf2f0e6, g._start["p"], atan2(g._start["u"].x, g._start["u"].y))
	g.car_cam = 1
	g._enter_car(c)
	c.set_speed(Vector2.ZERO)
	await _frames(25)
	g._car_idle_t = g.CAR_IDLE_SECS - 0.1
	await _frames(40)
	var car_off: float = g.cam.position.distance_to(c.global_position)
	var car_ok: bool = g._car_idle_on and not g._idle_shot.is_empty() and car_off > 3.0 and g.hud._car_hints_title.text == Loc.t("car_ctrl_title")
	_check(car_ok, "in a car, even from the driver's seat, standing by is a shot of the car from outside (%.0f m off) with the car's own card" % car_off)
	if pictures:
		await _shot("standby_coche")
	Input.action_press("forward")
	await _frames(15)
	Input.action_release("forward")
	await _frames(2)
	var seat_d: float = g.cam.global_position.distance_to(c.driver_pov().origin)
	_check(not g._car_idle_on and seat_d < 0.8, "drive off and you are back in the driver's seat (%.2f m)" % seat_d)
	c.set_speed(Vector2.ZERO)
	g._exit_car()
	await _frames(10)
	c.queue_free()
	g.car_cam = was_cam
	g.standby_on = was_on
	Touch.on = was_touch
	Controls.pad = was_pad
	Controls.device_changed.emit()
	g.hud.play_ui.visible = was_play_ui
	g.set_time(was_clock)

## The left stick in menus, as steps (controls.gd; the user, 17 Nov 2026, with a Steam Controller: in menus and at chess
## "se mueve a toda velocidad sin parar"): a stick pushed and wobbling about is one step; held, it repeats like a key.
func _mando_checks() -> void:
	g.menu.open("graphics_adv")                   # (the longest page: twenty rows, fourteen at a time)
	await _frames(5)
	var rows: int = g._menu_page("graphics_adv")["items"].size()
	g.menu.sel = 0
	var stick := func(v: float) -> void:
		var m := InputEventJoypadMotion.new()
		m.axis = JOY_AXIS_LEFT_Y
		m.axis_value = v
		Input.parse_input_event(m)
	var t0 := Time.get_ticks_msec()
	for v in [0.6, 0.72, 0.85, 0.93, 0.88, 0.95, 0.9, 0.97, 0.92]:      # (pushed, and wobbling: every one of these used to be a step)
		stick.call(v)
		await get_tree().process_frame
	var once: int = g.menu.sel
	var t1 := Time.get_ticks_msec()
	var held := 0.0
	while held < 1.0:                              # (held down a second: steps at the pace of a key held down)
		stick.call(0.9)
		await get_tree().process_frame
		held += get_process_delta_time()
	var after_second: int = g.menu.sel
	stick.call(0.0)
	await _frames(3)
	var resting: bool = not Input.is_action_pressed("m_down") and Controls._stick_dir == ""
	g.menu.close()
	var steps_held: int = posmod(after_second - once, rows)
	_check(once == 1 and steps_held >= 3 and steps_held <= 7 and resting,
		"the stick in a menu: pushed and wobbling, one row (%d); held a second, a row every so often (%d more); let go, it stops" % [once, steps_held])

## The radio stations are on the air whether you listen or not: tune in and the song is under way; get out of the car
## and back in and it has gone on meanwhile.
## how far into its song the radio is: the player that is playing station 1's tune (-1 if none is)
func _radio_pos(A) -> float:
	var tune: AudioStream = A._radio_stream(1)
	for pl in A._players:
		if pl.playing and pl.stream == tune:
			return pl.get_playback_position()
	return -1.0

func _radio_live_checks() -> void:
	var A = Ambience
	if A.stations.is_empty():
		_check(false, "there are radio stations to listen to")
		return
	if g.in_car != null:
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
	A.station = 1
	g.police.reset()
	await _frames(10)
	g._enter_car(g.paca_car)                     # in the car: the radio comes on
	await _frames(40)
	var first: float = _radio_pos(A)
	var on: bool = A.current() == "radio_1"
	if first < 0.0:
		var seen: Array = []
		for pl in A._players:
			seen.append("%s playing %s vol %.0f at %.1f" % [pl.stream.resource_path.get_file() if pl.stream != null and pl.stream.resource_path != "" else str(pl.stream), pl.playing, pl.volume_db, pl.get_playback_position()])
		print("  radio: current %s, active %d, phase %s, in car %s, station %d, i %d | %s" % [A.current(), A._active, g.phase, g.in_car != null, A.station, int(A.stations[0]["i"]), " / ".join(seen)])
	g.in_car.set_speed(Vector2.ZERO)
	g._exit_car()                                # out of the car
	var away := Time.get_ticks_msec()
	await _frames(150)
	var gone: float = (Time.get_ticks_msec() - away) / 1000.0
	g._enter_car(g.paca_car)                     # and back in
	await _frames(3)
	var back: float = _radio_pos(A)
	_check(on and first >= 0.0 and back > first + gone * 0.7, "the radio is on the air all along: tuned in, the song is %.0f s under way; out of the car %.1f s and back in, it is at %.0f s" % [first, gone, back])
	# a station left long enough for its song to end: the next one, already going
	var st: Dictionary = A.stations[0]
	g.in_car.set_speed(Vector2.ZERO)
	g._exit_car()
	await _frames(3)
	var i0: int = int(st["i"])
	var long: float = A._radio_stream(1).get_length()
	st["since"] = A._now() - long - 30.0
	g._enter_car(g.paca_car)
	await _frames(3)
	var later: float = _radio_pos(A)
	_check(st["tracks"].size() == 1 or (int(st["i"]) == i0 + 1 and later > 25.0),
		"left until its song is over, the station is on the next one, already %.0f s in" % later)
	# the pause holds the song where it is while the clock goes on (here, as after a long pause: the song over by the
	# clock); then the dial turned all the way round (every station, off) and back to the first: the same song, from
	# where it was left plus the time the round took (the user, 2 Dec 2026: "si doy la vuelta a la radio y vuelvo a
	# empezar de repente suena otra canción distinta")
	await _frames(30)
	A.hold(true)
	await _frames(20)
	st["since"] = float(st["since"]) - 400.0
	A.hold(false)
	await _frames(5)
	var i1: int = int(st["i"])
	var p1: float = _radio_pos(A)
	var t1 := Time.get_ticks_msec()
	for k in range(A.stations.size() + 1):
		g.hud.radio_card(A.next_station())
		await _frames(12)
	await _frames(5)
	var round_s: float = (Time.get_ticks_msec() - t1) / 1000.0
	var p2: float = _radio_pos(A)
	var who: Array = []
	for pl in A._players:
		who.append("%s %s %.0f dB at %.1f" % [str(pl.stream), pl.playing, pl.volume_db, pl.get_playback_position()])
	print("  radio round: station %d, song %d -> %d, %.1f s -> %.1f s in %.1f s | %s" % [A.station, i1, int(st["i"]), p1, p2, round_s, " / ".join(who)])
	_check(A.station == 1 and int(st["i"]) == i1 and absf(p2 - (p1 + round_s)) < 1.5,
		"after a pause, the dial turned all the way round and back: the same song (%d, %d), as far on as the round took (%.1f s, then %.1f s after %.1f s)" % [i1, int(st["i"]), p1, p2, round_s])
	# off the station until its song is over by the clock, and back: the next one plays, and the card says that one
	g.hud.radio_card(A.next_station())
	await _frames(12)
	st["since"] = A._now() - A._radio_stream(1).get_length() - 30.0
	for k in range(A.stations.size()):
		g.hud.radio_card(A.next_station())
		await _frames(3)
	await _frames(5)
	var card_ok: bool = A.station == 1 and _radio_pos(A) > 25.0 and g.hud.radio_box.what == A.playing(st)[1] and g.hud.radio_box.what != ""
	_check(card_ok, "back on a station whose song ended meanwhile: the next one, %.0f s in, and the card names it (%s / %s)" % [_radio_pos(A), g.hud.radio_box.what, A.playing(st)[1]])
	# switched off quickly while the station before is still fading: nothing goes on playing
	A.station = A.stations.size() - 1
	g.hud.radio_card(A.next_station())
	await _frames(2)
	g.hud.radio_card(A.next_station())
	var t_off := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t_off < 1500:
		await _frames(5)
	_check(A.station == 0 and A._players.all(func(pl): return not pl.playing or pl.volume_db < -59.0),
		"switched off quickly, the station before goes quiet too")
	g.in_car.set_speed(Vector2.ZERO)
	g._exit_car()

## The hitch log (tirones.gd): a frame that takes too long is written down, with what was going on.
func _tirones_checks() -> void:
	var T = g.tirones
	if T == null:
		_check(false, "the hitch log is running")
		return
	var before: int = T.count
	g.prof["traffic"] = 312.0                    # (as if the traffic had taken a third of a second)
	T._process(0.6)                               # a frame of six tenths of a second
	T._since = 99.0
	T._process(0.016)
	var text := FileAccess.get_file_as_string("user://tirones.txt")
	var last: String = Array(text.strip_edges().split("
")).back()
	_check(T.count == before + 1 and last.contains("600 ms") and last.contains("traffic 312") and last.contains("shaders"),
		"a frame that takes too long is written down in tirones.txt, with what took the time: %s" % last.left(140))

## The edge of the map (limite.gd): past it, a red count-down to turn back; stay out and everybody comes after you,
## one more car and 5 % more speed for every thirty seconds out there.
func _limite_checks() -> void:
	var L = g.limite
	# everywhere the game sends you is well inside it (the first mission, the oil, was out of it: the user, 14 Nov 2026)
	var spots: Array = []
	for k in g.places:
		var pl = g.places[k]
		if pl is Dictionary and pl.has("p"):
			spots.append([String(k), pl["p"]])
	for r in g.props.repairs:                       # (not the people: the ones behind a counter are on sets built far off, where the edge does not count -- their doors are places)
		spots.append(["garage", r["p"]])
	for q in MapData.pois:
		if String(q["t"]) == "locality":             # (a name of the land round the town, out in the fields: nowhere you are sent)
			continue
		spots.append([String(q["n"]), Vector2(q["x"], q["z"])])
	spots.sort_custom(func(a, b): return (a[1] as Vector2).distance_to(MapData.town_centre) > (b[1] as Vector2).distance_to(MapData.town_centre))
	print("limit: farthest from the middle: %s" % ", ".join(spots.slice(0, 10).map(func(s): return "%s %.0f m" % [s[0], (s[1] as Vector2).distance_to(MapData.town_centre)])))
	var outs: Array = spots.filter(func(s): return (s[1] as Vector2).distance_to(MapData.town_centre) > (L.reach + L.BEYOND) - 150.0 or L.outside(s[1]))
	_check(outs.is_empty(), "every place a mission sends you to, every garage and every place on the map with a name is 150 m or more inside the edge (%s)" % ("all of them" if outs.is_empty() else ", ".join(outs.map(func(s): return "%s at %.0f m" % [s[0], (s[1] as Vector2).distance_to(MapData.town_centre)]))))
	g.police.reset()
	L.reset()
	g.traffic.clear()
	if g.in_car == null:
		g._enter_car(g.paca_car)
	var c = g.in_car
	var out_at = null                               # a road a little way out of town
	for k in range(24):
		var dir := Vector2(cos(k * TAU / 24.0), sin(k * TAU / 24.0))
		var cand = MapData.random_node_near(MapData.town_centre + dir * ((L.reach + L.BEYOND) + 120.0), 0.0, 90.0)
		if cand != null and L.outside(cand) and (cand as Vector2).distance_to(MapData.town_centre) < (L.reach + L.BEYOND) + 300.0:
			out_at = cand
			break
	if out_at == null:
		_check(false, "there is a road out of town to test the edge of the map on")
		return
	var back_in = MapData.random_node_near(MapData.town_centre + ((out_at as Vector2) - MapData.town_centre).normalized() * ((L.reach + L.BEYOND) - 150.0), 0.0, 150.0)
	c.place(out_at, 0.0)
	await _frames(70)
	var warned: bool = L.warning and g.hud.limit_slot.visible and not g.police.chasing and L.left < 29.5 and L.left > 26.0
	var shown: String = g.hud.limit_count.text
	await _shot("limite_aviso")
	c.place(back_in, 0.0)
	await _frames(10)
	var cleared: bool = not L.warning and not g.hud.limit_slot.visible and L.left == L.WARN
	_check(warned and cleared, "past the edge of the town a red count-down says to turn back (%s seconds left after one), and back inside it goes away" % shown)
	c.place(out_at, 0.0)                            # out again, and this time the count-down runs out (sped up)
	await _frames(5)
	L.left = 0.3
	var full := false                                 # (the heat full when the chase starts: in the 40 frames after, the cars
	for k in range(40):                               # just come may not have seen you yet, and it drains a little: 97, 17 Nov 2026)
		await get_tree().physics_frame
		full = full or (L.hunting and g.police.heat >= 99.0)
	var kinds := {}
	for e in g.police.cops:
		kinds[e["car"].kind] = true
	_check(L.hunting and g.police.chasing and full and kinds.has("pitufo") and kinds.has("tricornio") and g.police.cops.size() >= 5,
		"stay out and everybody comes after you: the heat full, Pitufos and Tricornios at once (%d cars: %s; heat %.0f, hunting %s, chasing %s)" % [g.police.cops.size(), str(kinds.keys()), g.police.heat, str(L.hunting), str(g.police.chasing)])
	var n0: int = g.police.cops.size()
	L._more_t = 0.2
	await _frames(30)
	var boosted: bool = g.police.cops.all(func(e): return absf(float(e["car"].speed_boost) - 1.05) < 0.001)
	_check(g.police.cops.size() == n0 + 1 and absf(g.police.boost - 1.05) < 0.001 and boosted,
		"thirty seconds more out there: one more car (%d), and every one of them 5 %% faster" % g.police.cops.size())
	L._more_t = 0.2
	await _frames(30)
	_check(g.police.cops.size() == n0 + 2 and absf(g.police.boost - 1.10) < 0.001, "and thirty more: %d cars, 10 %% faster" % g.police.cops.size())
	g.police.reset()                                # (lost them)
	await _frames(3)
	_check(not L.hunting and g.police.boost == 1.0, "lose them, or be caught, and it is over")
	c.place(back_in, 0.0)
	c.set_speed(Vector2.ZERO)
	await _frames(5)

## Rollovers. Each make of car is driven hard through the town by a reckless driver: flat out along real streets,
## braking only for the sharp corners, over the bumps, kerbs and slopes there are; then held at full lock at top speed
## on a long street, and zig-zagged. Counted: how often it ends up on its side or its roof. (The user, 13 November 2026:
## "Coches vuelcan con gran facilidad, sobre todo a gran velocidad".)
const VUELCO_MAKES := ["panda", "z15", "tunero", "edison", "julietta", "grua", "tricornio", "pitufo"]

func _vuelco_run(kind: String, route: PackedVector2Array, seconds: float) -> Dictionary:
	var c = CarS.new()
	g.add_child(c)
	var to: Vector2 = route[mini(4, route.size() - 1)] - route[0]
	c.setup(kind, 0xcc3322, route[0], atan2(to.x, to.y))
	c.running = true
	await _frames(5)
	var flips := 0
	var was_flipped := false
	var worst := 1.0
	var i := 0
	var dist := 0.0
	var last: Vector2 = c.p
	var stuck := 0
	var rescues := 0
	var ticks := int(seconds * 60.0)
	for t in range(ticks):
		var cp: Vector2 = c.p
		var speed: float = c.forward_speed()
		var ahead: float = 7.0 + absf(speed) * 0.55
		while i < route.size() - 1 and route[i].distance_to(cp) < ahead:
			i += 1
		var aim: Vector2 = route[i]
		var diff := angle_difference(c.h, atan2(aim.x - cp.x, aim.y - cp.y))
		var thr := 1.0
		if absf(diff) > 0.55 and speed > 14.0:
			thr = -1.0                                  # (a corner: brakes, as anybody would)
		if c.flipped():
			thr = 0.0
		c.drive(thr, clampf(diff * 2.2, -1.0, 1.0), false, MapData.road_edge_dist(cp) < 1.6, 1.0 / 60.0)
		await get_tree().physics_frame
		var up_y: float = c.global_transform.basis.y.y
		worst = minf(worst, up_y)
		var now_flipped: bool = up_y < 0.35
		if now_flipped and not was_flipped:
			flips += 1
		was_flipped = now_flipped
		if now_flipped and c.flipped():                 # put back on its wheels where it lies, and drive on
			c.place(c.p, c.h)
			was_flipped = false
		dist += c.p.distance_to(last)
		last = c.p
		if i >= route.size() - 1 and cp.distance_to(route[route.size() - 1]) < 8.0:
			break
		# (Flat out and steered at the next corner, in a town of narrow streets it ends against a front and stays
		# there -- 36 m into a route of 782 m, Camuñas, 7 Dec 2026. Set back on its way a corner on, it drives the
		# rest: the run is about rolling over, not about steering.)
		stuck = stuck + 1 if absf(speed) < 1.0 and t > 60 else 0
		if stuck > 90 and i < route.size() - 1:
			i += 1
			var on: Vector2 = route[mini(i + 1, route.size() - 1)] - route[i - 1]
			c.place(route[i], atan2(on.x, on.y))
			last = c.p
			stuck = 0
			rescues += 1
	var out := {"flips": flips, "worst": worst, "dist": dist, "left": c.p.distance_to(route[route.size() - 1]), "at": c.p, "speed": c.forward_speed(), "rescues": rescues}
	c.queue_free()
	return out

## hard cornering at top speed on a long, wide, straight street: full lock held; then a zig-zag
func _vuelco_lock(kind: String, st: Dictionary) -> Dictionary:
	var c = CarS.new()
	g.add_child(c)
	var u: Vector2 = st["u"]
	c.setup(kind, 0xcc3322, st["p"] + u * 5.0, atan2(u.x, u.y))
	c.running = true
	await _frames(5)
	var flips := 0
	var worst := 1.0
	for run in range(2):
		c.place(st["p"] + u * 5.0, atan2(u.x, u.y))
		await _frames(3)
		for t in range(150):
			var sp: float = float(c.spec["max"])
			if t < 30:
				c.set_speed(u * sp)                      # up to its top speed...
			var steer := 0.0
			if t >= 30:
				steer = 1.0 if run == 0 else (1.0 if (t / 25) % 2 == 0 else -1.0)      # ...then full lock, or a zig-zag
			c.drive(1.0, steer, false, true, 1.0 / 60.0)
			await get_tree().physics_frame
			worst = minf(worst, c.global_transform.basis.y.y)
		if c.global_transform.basis.y.y < 0.35 or worst < 0.35:
			flips += 1
		worst = minf(worst, 1.0)
	c.queue_free()
	return {"flips": flips, "worst": worst}

func _vuelcos_checks(short := false) -> void:
	if g.in_car != null:
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
	g.traffic.clear()
	g.traffic._spawn_t = 99999.0
	g.police.reset()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var routes: Array = []                              # three long routes across the town
	var tries := 0
	while routes.size() < (1 if short else 3) and tries < 200:
		tries += 1
		var rr: float = MapData.town_radius
		var a = MapData.random_node_near(MapData.town_centre + Vector2(rng.randf_range(-rr, rr), rng.randf_range(-rr, rr)), 0.0, 120.0)
		var b = MapData.random_node_near(MapData.town_centre + Vector2(rng.randf_range(-rr, rr), rng.randf_range(-rr, rr)), 0.0, 120.0)
		if a == null or b == null or (a as Vector2).distance_to(b) < minf(600.0, rr * 1.2):
			continue
		var path: PackedVector2Array = MapData.path(a, b)
		if path.size() > 10:
			routes.append(path)
	var st: Dictionary = _long_street()
	g.player.p = st["p"] + Vector2(40, 40)
	var total := 0
	var driven_ok := true
	var lines: Array = []
	for kind in (["panda", "z15", "julietta", "tricornio"] if short else VUELCO_MAKES):      # (the full run: the light, the tall, the fast, the police)
		var town_flips := 0
		var metres := 0.0
		var worst := 1.0
		for route in routes:
			var r: Dictionary = await _vuelco_run(kind, route, 45.0 if short else 75.0)
			var route_len := 0.0
			for q in range(1, route.size()):
				route_len += route[q - 1].distance_to(route[q])
			print("  vuelcos: %s on a route of %.0f m (%s to %s): %.0f m driven, left off %.0f m from its end at %s doing %.0f km/h, set back on its way %d times" % [kind, route_len, route[0].round(), route[route.size() - 1].round(), float(r["dist"]), float(r["left"]), (r["at"] as Vector2).round(), float(r["speed"]) * 3.6, int(r["rescues"])])
			driven_ok = driven_ok and float(r["dist"]) > minf(route_len * 0.3, 150.0)      # (set back on its way it skips a stretch each time: not all of a route is driven)
			town_flips += int(r["flips"])
			metres += float(r["dist"])
			worst = minf(worst, float(r["worst"]))
		var lk: Dictionary = await _vuelco_lock(kind, st)
		total += town_flips + int(lk["flips"])
		lines.append("%s: %d flips in %.1f km of town, %d at full lock/zig-zag (most tilted: up %.2f / %.2f)" % [kind, town_flips, metres / 1000.0, int(lk["flips"]), worst, float(lk["worst"])])
	for l in lines:
		print("  vuelcos: " + l)
	_check(total == 0 and not routes.is_empty() and driven_ok, "no make of car rolls over when driven hard: flat out through the town (%d routes, 150 m of each driven at least: %s), full lock and zig-zag at top speed (%d rollovers)" % [routes.size(), driven_ok, total])

## Anonymous neighbours' names (game.gd generic_name; the user, 2 Dec 2026: "se repiten enseguida. Que sean
## manchegos/de pueblo/clásico mote rural"): a list for each voice in the three languages, the same lengths; those of
## one voice all different until the list runs out; the name follows the language; the mourners keep theirs.
func _nombres_checks() -> void:
	var shape := true
	for v in ["old_m", "old_f", "adult_m", "adult_f", "kid", "kid_f"]:
		var e: Dictionary = Loc.TX.get("nombres_" + v, {})
		shape = shape and (e.get("es", []) as Array).size() >= 16 and (e["es"] as Array).size() == (e["en"] as Array).size() 			and (Loc.JA_SRC.JA.get("nombres_" + v, []) as Array).size() == (e["es"] as Array).size()
	var kind: int = g.NEIGHBOUR_VOICES.find("old_f")
	var pool: Array = Loc.t("nombres_old_f")
	var seen := {}
	var made: Array = []
	g._name_deck.erase("nombres_old_f")              # (a fresh deck: the town may have dealt some already)
	for i in range(pool.size()):
		var n = g.spawn_neighbour(g.player.p + Vector2(3.0 + i * 0.5, 40.0), true, {})
		n.display_name = str(kind)
		n.voice = "old_f"
		n.name_i = -1
		made.append(n)
		seen[g.generic_name(n)] = true
	var all_apart: bool = seen.size() == pool.size()
	var one = made[0]
	var es_name: String = g.generic_name(one)
	var was: String = Loc.lang
	Loc.lang = "en"
	var en_name: String = g.generic_name(one)
	Loc.lang = was
	var follows: bool = en_name == String(Loc.TX["nombres_old_f"]["en"][one.name_i]) and es_name == String(Loc.TX["nombres_old_f"]["es"][one.name_i])
	var girls := 0
	var girls_ok := true
	for k in range(60):                              # zagales and zagalas, half and half, each called as one
		var lk: Dictionary = g._neighbour_look("kid")
		var kid = g.spawn_neighbour(g.player.p + Vector2(-3.0 - k * 0.3, 40.0), true, lk)
		kid.display_name = str(g.NEIGHBOUR_VOICES.find("kid"))
		kid.voice = "kid"
		var nm: String = g.generic_name(kid)
		var nina: bool = bool(lk.get("nina", false))
		girls += 1 if nina else 0
		girls_ok = girls_ok and (nm in (Loc.t("nombres_kid_f" if nina else "nombres_kid") as Array)) and (not nina or not (int(lk["hair_style"]) in [0, 3, 6, 36, 38, 43]))
		made.append(kid)
	one.display_name = "10"
	var mourner: bool = g.generic_name(one) == String(Loc.t("generic_names")[10])
	for n in made:
		g.npcs.erase(n)
		n.queue_free()
	_check(shape and all_apart and follows and mourner and girls_ok and girls > 15 and girls < 45,
		"names for the anonymous: a list per voice in es/en/ja (%s), %d old women with %d different names, «%s» is «%s» in English, the mourners keep theirs; %d zagalas of 60 kids, each with a girl's name and hair (%s)" % [shape, pool.size(), seen.size(), es_name, en_name, girls, girls_ok])
	# what the town hall writes of you and what is muttered behind your back name nobody of another town's story
	var named: Array = []
	for key in ["pad_reason_v", "pad_home_v", "pad_notes_v", "whisper", "whisper_m", "whisper_f", "whisper_old", "whisper_old_m", "whisper_old_f", "whisper_kid"]:
		var entry: Dictionary = Loc.TX.get(key, {})
		for txt in [str(entry.get("es", "")), str(entry.get("en", "")), str(Loc.JA_SRC.JA.get(key, ""))]:
			for word in ["Eufrasia", "エウフラシア", "difunt", "great-aunt", "late lady", "故人"]:
				if txt.contains(word) and not named.has(key + ": " + word):
					named.append(key + ": " + word)
	_check(named.is_empty() and not String(Loc.TX["pad_reason_v"]["es"]).is_empty(),
		"the census sheet and the mutterings name nobody of another town's story, in es/en/ja (%s); the reason given: «%s» / «%s»" % [
		", ".join(named) if not named.is_empty() else "nobody", Loc.TX["pad_reason_v"]["es"], Loc.TX["pad_reason_v"]["en"]])

## The title, calmly: the town from the air, the name fading in, "press any button", and the menu only after that
func _titulo_checks(pictures := false) -> void:
	g.menu.close()
	g._after_intro()
	await _frames(int(30.0 * (1.5 + g.TITLE_NAME_AT + 0.5)))
	var coming: bool = g.phase == "title_in" and g.hud.title_name.modulate.a > 0.02 and not g.menu.visible
	await _frames(int(30.0 * (g.TITLE_PRESS_AT + 1.0)))
	_check(coming and g.phase == "press" and g.hud.title_name.modulate.a > 0.95 and g.hud.title_press.modulate.a > 0.3 and g.hud.title_press.text == Loc.t("t_press_any") and not g.menu.visible,
		"the title: the town from the air, the name fading in in a joined-up hand, then \"%s\" at the foot, and no menu yet" % Loc.t("t_press_any"))
	if pictures:
		await _shot("titulo_1_nombre")
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.physical_keycode = KEY_SPACE
	key.pressed = true
	Input.parse_input_event(key)
	await _frames(3)
	var going: bool = g.phase == "title_out" and not g.menu.visible
	var up := key.duplicate()
	up.pressed = false
	Input.parse_input_event(up)
	await _frames(15)
	var half: float = g.menu.modulate.a if g.menu.visible else 0.0
	await _frames(30)
	_check(going and g.phase == "title" and g.menu.visible and g.hud.title_name.modulate.a < 0.05 and half < 0.95 and g.menu.modulate.a > 0.95,
		"a key pressed: the name goes, and only then the menu fades in (%.2f on the way, then all there)" % half)
	if pictures:
		await _shot("titulo_2_menu")

func _derrape_checks(pictures := false) -> void:
	var D = g.derrape
	if g.in_car == null:
		g._enter_car(g.paca_car)
	var c = g.in_car
	g.traffic.clear()
	g.traffic._spawn_t = 99999.0
	g.police.reset()
	var st: Dictionary = _long_street()
	var u: Vector2 = st["u"]
	c.repair()
	c.place(st["p"] + u * 6.0, atan2(u.x, u.y))
	await _frames(10)
	var laid0: int = D.laid
	for i in range(_tk(90)):                       # straight down the street, foot down, no slide
		c.set_speed(u * minf(16.0, 4.0 + i * 0.3 * 60.0 / Engine.physics_ticks_per_second))
		c.drive(1.0, 0.0, false, true, 1.0 / Engine.physics_ticks_per_second)
		await get_tree().physics_frame
	_check(D.laid == laid0 and D.skidding == 0.0, "driving along at speed leaves no marks")
	# driving as anyone drives: foot down, a gentle bend, a bump under a wheel: not a squeal (it squealed nearly all the
	# time, on a slight turn or going straight over the bumps: the user, 14 November 2026)
	c.place(st["p"] + u * 6.0, atan2(u.x, u.y))
	await _frames(5)
	var heard := false
	var peak := 0.0
	var top_v := 0.0
	Input.action_press("forward")
	for i in range(_tk(200)):
		if i == _tk(90):
			Input.action_press("left", 0.3)
		if i == _tk(120) or i == _tk(160):           # (a bump under a front wheel, then under a back one)
			c.apply_impulse(Vector3(0, c.mass * 2.5, 0), c.global_transform.basis * Vector3(0.6, 0.0, 1.3 if i == _tk(120) else -1.3))
		await get_tree().physics_frame
		peak = maxf(peak, D.skidding)
		top_v = maxf(top_v, c.vel.length())
		heard = heard or Sfx._skid.playing or Sfx._screech.playing
	Input.action_release("forward")
	Input.action_release("left")
	_check(not heard, "driving as anyone does (up to %.0f km/h), a gentle bend and two bumps: not a squeal (skid reading at most %.2f)" % [top_v * 3.6, peak])
	c.place(st["p"] + u * 6.0, atan2(u.x, u.y))
	await _frames(5)
	for i in range(90):                            # (up to speed again for the handbrake)
		c.set_speed(u * minf(16.0, 4.0 + i * 0.3))
		c.drive(1.0, 0.0, false, true, 1.0 / 60.0)
		await get_tree().physics_frame
	var most := 0.0
	Input.action_press("handbrake")                # then the handbrake, and the wheel hard over
	Input.action_press("left")
	for i in range(80):
		await get_tree().physics_frame
		most = maxf(most, D.skidding)
	Input.action_release("handbrake")
	Input.action_release("left")
	_check(most > 0.3 and D.laid > laid0 + 4, "the handbrake at speed: the tyres squeal (%.2f) and leave marks on the road (%d strips)" % [most, D.laid - laid0])
	var missing: Array = []
	for kind in Sfx.ENGINES:
		if Sfx.sample(Sfx.ENGINES[kind], true) == null:
			missing.append(Sfx.ENGINES[kind])
	for kind in Sfx.HORNS:
		for nm in Sfx.HORNS[kind]:
			if Sfx.sample(nm) == null:
				missing.append(nm)
	for nm in Sfx.SCREECHES + ["derrape_bucle_1"]:
		if Sfx.sample(nm) == null:
			missing.append(nm)
	_check(missing.is_empty() and Sfx.horn("tractor") and Sfx.sample(Sfx.ENGINES["z15"], true).loop, "every make has its recorded engine (looping) and horns, and the tyres their screeches (missing: %s)" % str(missing))
	await _frames(30)
	_check(D.skidding == 0.0, "and they stop squealing when the car stops sliding")
	# a slide that ends against a wall: the car stops dead, and so does the sound (not the rest of a 3-second screech)
	c.place(st["p"] + u * 6.0, atan2(u.x, u.y))
	for i in range(40):
		c.set_speed(u * 16.0)
		await get_tree().physics_frame
	Input.action_press("handbrake")
	Input.action_press("left")
	var screeching := false
	for i in range(30):
		await get_tree().physics_frame
		screeching = screeching or Sfx._screech.playing
	Input.action_release("handbrake")
	Input.action_release("left")
	c.set_speed(Vector2.ZERO)
	c.linear_velocity = Vector3.ZERO
	await _frames(3)
	_check(screeching and not Sfx._screech.playing and not Sfx._skid.playing, "a slide stopped dead (a wall): the screech and the squeal stop with the car, under 3 km/h")
	# the horn: sounds the moment it is pressed, and a second press a moment later starts it again
	g._horn_cool = 0.0
	g.honk()
	var at_once: bool = Sfx._horn_player.playing
	var went_on := 0.0
	for i in range(120):                          # (the audio runs on its own clock: wait till it has really got going)
		await get_tree().physics_frame
		went_on = Sfx.horn_pos()
		if went_on > 0.12:
			break
	g._horn_cool = 0.0
	g.honk()
	await _frames(1)
	_check(at_once and went_on > 0.12 and Sfx._horn_player.playing and Sfx.horn_pos() < went_on - 0.05,
		"the horn sounds the moment it is pressed, and pressed again a fifth of a second later it starts again (%.2f s in, then %.2f)" % [went_on, Sfx.horn_pos()])
	# the user, 1 Dec 2026: one toot a press, the last one cut, and let go it stops; never the street's noise in the Z15
	var toots := 0
	var players := {}
	for k in range(6):                            # six quick presses, a tenth of a second apart
		var before: int = Sfx.horn_starts
		var last: AudioStreamPlayer = Sfx._horn_player
		g._horn_cool = 0.0
		g.honk()
		var now_p: AudioStreamPlayer = Sfx._horn_player
		if Sfx.horn_starts == before + 1 and now_p.playing and now_p != last and (not last.playing or Sfx._horn_tw.has(last)):
			toots += 1                            # (started again on the other player, the last one fading out)
		players[now_p] = true
		await get_tree().create_timer(0.1).timeout
	Sfx.horn_up()
	await get_tree().create_timer(0.35).timeout
	var quiet: bool = Sfx._horns.all(func(hp): return not (hp as AudioStreamPlayer).playing)
	var clean := true
	for kind in Sfx.HORNS:
		clean = clean and not (Sfx.HORNS[kind] as Array).has("claxon_furgoneta_1")
	_check(toots == 6 and players.size() == 2 and quiet and clean,
		"six quick presses are six toots, each from its start, by turns on two players; let go, it stops; no make has the street's noise for a horn (%d toots, %d players, quiet %s)" % [toots, players.size(), str(quiet)])
	if pictures:
		var mid: Vector2 = c.p
		await _view_at(MapData.at(mid - u * 10.0 + Vector2(-u.y, u.x) * 4.0, 5.5), MapData.at(mid - u * 3.0, 0.0), "derrape_1", 55.0)
	var here: int = D.count()
	_check(here > 4, "(%d marks lying on the ground)" % here)
	c.place(st["p"] + u * 6.0 + Vector2(400.0, 300.0), c.h)
	await _frames(60)
	_check(D.count() == 0, "drive off and leave them far behind and they are gone")
	g.traffic._spawn_t = 2.0

func _run() -> void:
	await _frames(10)
	if OS.get_cmdline_user_args().has("--coconia"):      # the first playable version, on whatever town is baked (prueba_coconia.gd)
		await preload("res://scripts/prueba_coconia.gd").new().run(self)
		print("COCONIA %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--limite"):        # the edge of the map
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		await _limite_checks()
		print("LIMITE %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--bench"):         # how fast it runs in this town: on foot and driving, by day and by night, with the trees and without
		await _bench()
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--coop"):          # the co-op: menus (only what can work with no relay), a room by direct connection, split screen
		await _coop_checks()
		print("COOP %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--coop-lejos"):    # split screen: the town alive round player 2 far from player 1
		await _frames(20)
		await _coop_lejos_checks()
		print("COOP-LEJOS %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--vuelcos"):       # rollovers: every make driven hard through the town
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		await _vuelcos_checks(OS.get_cmdline_user_args().has("--corto"))      # (--corto: four makes on one route, for the battery)
		print("VUELCOS %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--emisoras"):      # just the radio stations playing on in the background
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		if OS.get_cmdline_user_args().has("--tras-derrape"):
			await _derrape_checks()
		await _radio_live_checks()
		_tirones_checks()
		print("EMISORAS %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--derrape"):      # just the skids (add --shots for a picture)
		g.menu.close()
		g.slot = 0
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(30)
		await _derrape_checks(shots)
		print("DERRAPE %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--mando"):         # just the left stick in menus, as steps
		g.phase = "free"
		await _frames(20)
		await _mando_checks()
		print("MANDO %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--perros"):        # just the roaming dogs: 3 breeds, petting and car-hit recovery
		g.menu.close()
		g.phase = "free"
		shots = OS.get_cmdline_user_args().has("--window")
		await _frames(20)
		await _perros_checks(shots)
		print("PERROS %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--idioma"):        # a new install asks for its language first (the user, 1 Dec 2026); logs/idioma_eleccion.png
		var offer: Array = g.lang_offer
		var names: Array = offer[2] if offer.size() == 3 else []
		var want_first: String = "es" if OS.get_locale_language() in ["es", "ca", "gl", "eu", "ast"] else ("ja" if OS.get_locale_language() == "ja" else "en")
		_check(names.size() == 3 and String(names[0]).begins_with("Español") and names[1] == "English" and names[2] == "日本語" and offer[0] == want_first and int(offer[1]) == Loc.LANGS.find(want_first),
			"a new install is asked its language before anything else: %s, the system's (%s) chosen to start with (%s)" % [str(names), OS.get_locale_language(), str(offer.slice(0, 2)) if offer.size() == 3 else "none"])
		_check(g.lang_picked == "en" and Loc.lang == "en" and String(Settings.data["lang"]) == "en" and not Settings.fresh and Loc.t("s_lang") == "Language",
			"English chosen: the game speaks it from then on (%s, %s, %s) and does not ask again" % [g.lang_picked, Loc.lang, Loc.t("s_lang")])
		print("IDIOMA %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--choques"):       # neighbours against walls and furniture (3 Dec 2026)
		g.menu.close()
		g.phase = "free"
		g.set_time(12.5)
		shots = OS.get_cmdline_user_args().has("--window")
		await _frames(20)
		await _choques_checks()
		print("CHOQUES %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--standby"):       # standing still on foot or in a car: the card and the standby camera (28 Nov 2026)
		g.menu.close()
		g.phase = "free"
		shots = OS.get_cmdline_user_args().has("--window")
		await _frames(20)
		await _standby_checks(shots)
		print("STANDBY %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--nombres"):       # anonymous neighbours' names: Manchego nicknames, none twice (2 Dec 2026)
		g.menu.close()
		await _frames(20)
		await _nombres_checks()
		print("NOMBRES %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--casas"):         # the houses built by hand (casas.gd), each from the front, from both ends and from above: shots/casa_<id>_<n>.png; --solo=cristo_,plaza_: only the ones whose names begin so
		shots = true
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		await _frames(20)
		var solo := PackedStringArray()
		for arg in OS.get_cmdline_user_args():
			if String(arg).begins_with("--solo="):
				solo = String(arg).trim_prefix("--solo=").split(",", false)
		for casa in g.world.casas:
			if not solo.is_empty() and not Array(solo).any(func(pre): return String(casa.id).begins_with(pre)):
				continue
			var L: float = casa.length
			var back := clampf(L * 0.55 + 3.0, 7.5, 13.0)         # (far enough to take in the whole front; the camera may stand inside the house opposite)
			var views := [[Vector3(L / 2.0, 1.6, back), Vector3(L / 2.0, casa.top * 0.5, 0.0), 70.0, true],
				[Vector3(L + 3.5, 1.6, 5.2), Vector3(L * 0.4, casa.top * 0.42, 0.0), 72.0, true],
				[Vector3(-3.5, 1.6, 5.2), Vector3(L * 0.6, casa.top * 0.42, 0.0), 72.0, true],
				[Vector3(L / 2.0, casa.top + 11.0, back + 3.0), Vector3(L / 2.0, casa.top * 0.6, -4.0), 62.0, false]]
			for vi in range(views.size()):
				var cam := Camera3D.new()
				g.add_child(cam)
				cam.fov = views[vi][2]
				var in_block := false               # (only where the camera does stand inside a block: on a square it would cut the trees and lamps before the house)
				for ol: PackedVector2Array in MapData.outlines:
					if Geometry2D.is_point_in_polygon(casa.spot((views[vi][0] as Vector3).x, (views[vi][0] as Vector3).z), ol):
						in_block = true
						break
				if views[vi][3] and in_block:
					cam.near = maxf(0.05, (views[vi][0] as Vector3).z - 3.1)      # (...so what is behind it is not drawn)
				cam.global_position = casa.to_global(views[vi][0])
				cam.look_at(casa.to_global(views[vi][1]))
				cam.current = true
				await _frames(6)
				await _shot("casa_%s_%d" % [casa.id, vi + 1])
				cam.queue_free()
			print("casa %s: %d pieces, a front of %.2f m, walls %.1f m high" % [casa.id, casa.boxes, casa.length, casa.top])
		_casas_checks()
		if OS.get_cmdline_user_args().has("--prueba"):        # what the short form has learnt for this town (eaves of lime-washed tiles, a round window, a studded gate, a pierced parapet), tried on two lines of its own out in the fields: shots/casa_prueba_<a|b>_<n>.png
			var Casa = load("res://scripts/casas.gd")
			var lines := {"prueba_a": ["cal", "wall=f4f2ee plinth=1.0:2e46b4 | gar .3 2.6 2.8 k=clavos c=6b4424 | win .75 1.0 1.0 1.3 g=bars", "wall=f4f2ee | oc .3 0.7 0.9 | win .75 0.9 0.6 1.0"],
				"prueba_b": ["flat", "wall=f4f2ee plinth=1.0:2e46b4 | door .25 1.1 2.3 k=clavos c=5a3a22 | win .7 1.0 1.0 1.3 g=bars s=2e46b4 sb=0.12", "wall=f4f2ee | oc .25 0.6 1.0 s=2e46b4 | win .7 0.9 0.6 1.0 s=2e46b4 sb=0.12", "pretil=2e46b4"]}
			var keep_lotes = g.world.lotes
			g.world.lotes = null                  # (each of these makes its own meshes)
			var where: Vector2 = MapData.town_centre + Vector2(0.0, -(MapData.town_radius + 120.0))
			var nth := 0
			for pid in lines:
				Casa.TRY[pid] = lines[pid]
				var d: Dictionary = (MapData.houses[0] as Dictionary).duplicate(true)
				var to: Vector2 = where + Vector2(0.0, -90.0 * nth)
				var move: Vector2 = to - Vector2(d["o"][0], d["o"][1])
				d["id"] = pid
				d["h"] = 6.4
				d["o"] = [to.x, to.y]
				d["base"] = MapData.height(to)
				for pc in d["pieces"]:
					for q in range(0, (pc["ring"] as Array).size(), 2):
						pc["ring"][q] += move.x
						pc["ring"][q + 1] += move.y
					for e in pc["edges"]:
						e[0] += move.x; e[1] += move.y; e[2] += move.x; e[3] += move.y
				var casa = Casa.new()
				casa.build(g.world, d)
				g.world.add_child(casa)
				var L: float = casa.length
				var views := [[Vector3(L / 2.0, 1.6, 9.0), Vector3(L / 2.0, casa.top * 0.5, 0.0), 70.0], [Vector3(L + 3.0, 1.6, 5.0), Vector3(L * 0.4, casa.top * 0.45, 0.0), 72.0],
					[Vector3(L * 0.3, 2.0, 4.2), Vector3(L * 0.3, 1.5, 0.0), 58.0], [Vector3(L * 0.3, casa.top - 0.6, 5.0), Vector3(L * 0.3, casa.top - 0.4, 0.0), 52.0]]
				for vi in range(views.size()):
					var cam := Camera3D.new()
					g.add_child(cam)
					cam.fov = views[vi][2]
					cam.global_position = casa.to_global(views[vi][0])
					cam.look_at(casa.to_global(views[vi][1]))
					cam.current = true
					await _frames(6)
					await _shot("casa_%s_%d" % [pid, vi + 1])
					cam.queue_free()
				_check(casa.boxes > 40, "the line of %s, with the short form's new words, builds a house of %d pieces" % [pid, casa.boxes])
				casa.queue_free()
				nth += 1
			Casa.TRY.clear()
			g.world.lotes = keep_lotes
		print("CASAS %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--reloj"):         # the town clock's tower (reloj.gd): from its four sides, its door, its crown and from the square; shots/reloj_<n>_<what>.png; then its checks
		shots = true
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		await _frames(20)
		var rl = g.world.reloj
		if rl != null:
			var views := [["puerta", Vector3(0, 1.6, 17), Vector3(0, 7.6, 0), 75.0], ["noreste", Vector3(8.0, 1.6, 14.0), Vector3(0, 7.6, 0), 75.0],
				["plaza", Vector3(0, 1.6, -17), Vector3(0, 7.6, 0), 75.0], ["noroeste", Vector3(7.5, 1.6, -15.0), Vector3(0, 7.6, 0), 75.0],
				["suroeste", Vector3(-7.5, 1.6, -15.0), Vector3(0, 7.6, 0), 75.0], ["sureste", Vector3(-7.0, 1.6, 13.0), Vector3(0, 7.6, 0), 75.0],
				["cerca", Vector3(1.6, 1.6, 6.5), Vector3(0, 2.3, 0), 62.0], ["corona", Vector3(7.5, 16.5, 9.0), Vector3(0, 14.2, 0), 34.0],
				["esfera", Vector3(9.0, 9.0, 3.0), Vector3(0, 10.6, 0), 30.0], ["desde_la_plaza", Vector3(-2.0, 1.7, -30.0), Vector3(0, 6.5, 0), 62.0],
				["aire", Vector3(-20.0, 26.0, 24.0), Vector3(0, 5.0, 0), 55.0]]
			for vi in range(views.size()):
				var cam := Camera3D.new()
				g.add_child(cam)
				cam.fov = views[vi][3]
				cam.global_position = rl.to_global(views[vi][1])
				cam.look_at(rl.to_global(views[vi][2]))
				cam.current = true
				await _frames(6)
				await _shot("reloj_%02d_%s" % [vi + 1, views[vi][0]])
				cam.queue_free()
		_reloj_checks()
		print("RELOJ %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--plaza"):         # the clock's square (plaza.gd): from both its ends, its two sides, what stands on it and from the air; shots/plaza_<n>_<what>.png; then its checks
		shots = true
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		await _frames(20)
		var pz = g.world.plaza
		if pz != null and pz.floor_ring.size() >= 3:
			var views := [["desde_el_reloj", Vector2(-3.5, 0.6), 1.7, Vector2(-40.0, 0.0), 1.5, 70.0], ["hacia_el_reloj", Vector2(-30.0, -0.8), 1.7, Vector2(0.0, 0.0), 6.0, 70.0],
				["desde_la_iglesia", Vector2(-47.0, 1.0), 1.7, Vector2(0.0, 0.0), 4.0, 62.0], ["lado_norte", Vector2(-14.0, 2.0), 1.7, Vector2(-17.0, -9.0), 1.2, 70.0],
				["lado_sur", Vector2(-16.0, -2.0), 1.7, Vector2(-13.0, 9.0), 1.2, 70.0], ["macetero", Vector2(-3.0, -4.6), 1.3, Vector2(0.4, -8.3), 0.6, 55.0],
				["cruz", Vector2(-41.0, 0.0), 6.5, Vector2(-45.5, 0.0), 0.0, 60.0], ["boca_de_cristo", Vector2(11.0, 3.0), 1.7, Vector2(-6.0, 0.0), 3.0, 70.0],
				["aire", Vector2(-22.0, 34.0), 44.0, Vector2(-22.0, 0.0), 0.0, 55.0], ["aire_reloj", Vector2(14.0, 16.0), 22.0, Vector2(-6.0, 0.0), 0.0, 55.0],
				["desde_cristo", Vector2(27.2, 4.1), 2.5, Vector2(-6.0, 0.0), 3.0, 55.0], ["imperial", Vector2(7.4, 4.2), 2.5, Vector2(11.7, -32.9), 0.5, 70.0],      # (where Street View of Nov 2024 stood: from the Calle Cristo, at the crossing, at Imperial 11)
				["imperial_11", Vector2(41.5, -135.3), 2.5, Vector2(63.4, -155.8), 0.5, 75.0]]
			var ig = g.world.iglesia
			if ig != null:                  # round the church, in the church's own frame (x east from its west front, z south from its north side)
				var on_sq := func(x: float, z: float) -> Vector2:
					var q: Vector2 = (ig.spot(x, z) as Vector2) - (pz.origin as Vector2)
					return Vector2(q.dot(pz.along), q.dot(pz.across))
				views.append_array([["iglesia_norte", on_sq.call(46.0, -6.5), 1.7, on_sq.call(8.0, -1.5), 1.2, 70.0], ["iglesia_norte_b", on_sq.call(13.5, -3.0), 1.7, on_sq.call(38.0, -1.6), 1.2, 70.0],
					["iglesia_sur", on_sq.call(32.0, 22.4), 1.7, on_sq.call(6.0, 21.6), 1.2, 70.0], ["iglesia_sur_b", on_sq.call(2.0, 30.0), 1.7, on_sq.call(34.0, 21.5), 1.2, 70.0],
					["aire_iglesia", on_sq.call(19.0, 46.0), 52.0, on_sq.call(19.0, 10.0), 0.0, 55.0],
					["hueco_norte", on_sq.call(6.0, -4.5), 1.7, on_sq.call(36.0, -2.0), 1.2, 70.0], ["hueco_sur", on_sq.call(31.5, 23.2), 1.7, on_sq.call(44.0, 28.0), 1.2, 70.0],      # (the two spots past the map's outline of the square, towards the fronts: setts there too)
					["aire_cenital", on_sq.call(19.0, 11.0), 95.0, on_sq.call(19.0, 10.0), 0.0, 55.0]])
			if int((g.world.empedrado.get("concrete", {}) as Dictionary).get("streets", 0)) > 0:      # the streets of concrete west and south of the church (in the map's own metres: Tercia, the Cuesta, Salitrera)
				var on_map := func(x: float, z: float) -> Vector2:
					var q: Vector2 = Vector2(x, z) - (pz.origin as Vector2)
					return Vector2(q.dot(pz.along), q.dot(pz.across))
				views.append_array([["tercia", on_map.call(32.0, 188.2), 2.6, on_map.call(14.1, 192.1), 0.2, 70.0], ["tercia_dibujo", on_map.call(22.0, 190.4), 4.0, on_map.call(15.0, 191.9), 0.0, 60.0],
					["tercia_curva", on_map.call(-5.5, 200.1), 3.0, on_map.call(-22.0, 202.5), 0.0, 70.0], ["aire_tercia", on_map.call(-2.0, 199.0), 45.0, on_map.call(-2.0, 198.0), 0.0, 55.0],
					["cuesta_sur", on_map.call(61.0, 203.0), 2.5, on_map.call(74.7, 214.9), 0.3, 70.0], ["cuesta_oeste", on_map.call(36.6, 184.0), 2.5, on_map.call(40.7, 163.5), 0.3, 70.0],
					["salitrera", on_map.call(57.0, 204.0), 2.5, on_map.call(29.8, 223.9), 0.3, 70.0], ["aire_hormigon", on_map.call(40.0, 216.0), 75.0, on_map.call(40.0, 215.0), 0.0, 55.0]])
			for vi in range(views.size()):
				var cam := Camera3D.new()
				g.add_child(cam)
				cam.fov = views[vi][5]
				cam.global_position = MapData.at(pz._m(views[vi][1].x, views[vi][1].y), views[vi][2])
				cam.look_at(MapData.at(pz._m(views[vi][3].x, views[vi][3].y), views[vi][4]))
				cam.current = true
				await _frames(6)
				await _shot("plaza_%02d_%s" % [vi + 1, views[vi][0]])
				cam.queue_free()
			for t in pz.things:             # ...and a bench from close by, seen from the walk it looks at
				if t[0] == "bench":
					var side: float = signf(pz.across.dot((t[1] as Vector2) - pz.origin))
					var near := Camera3D.new()
					g.add_child(near)
					near.fov = 55.0
					near.global_position = MapData.at((t[1] as Vector2) - pz.across * side * 3.4 + pz.along * 1.6, 1.4)
					near.look_at(MapData.at(t[1], 0.5))
					near.current = true
					await _frames(6)
					await _shot("plaza_%02d_banco" % (views.size() + 1))
					near.queue_free()
					break
		_plaza_checks()
		print("PLAZA %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--actualiza"):  # is there a newer version out? the page with its two answers (25 Nov 2026; Coconia's, 8 Dec 2026)
		await _frames(20)
		await _actualiza_checks(true)
		print("ACTUALIZA %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--documental-corpus"):      # the Corpus documentary (documental_corpus.gd, tools/make_documental_corpus.py): the festival filmed as a television report, in Ultra, with nothing written on the picture
		g.menu.close()
		g.raining = false
		g.phase = "free"
		var top_d: Dictionary = Settings.PRESETS[Settings.PRESETS.size() - 1]
		for key in top_d:
			Settings.data[key] = top_d[key]
		g.apply_graphics()
		g.set_time(10.0)
		await _frames(60)
		var doc = load("res://scripts/documental_corpus.gd").new()
		doc.g = g
		add_child(doc)
		return
	if OS.get_cmdline_user_args().has("--corpus"):        # the Pecados y Danzantes: each costume (fiesta_trajes.gd) stood in the clock's square at half past ten and seen from close by -- front, back, the mask, whole -- and all together; then the morning itself (fiesta.gd) at its moments: coming in, the rows, the cordón, the handkerchiefs, a run, a Pecado on his knee, from the air; shots/corpus_<n>_<what>.png; then its checks
		shots = true
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		g.clock = 10.5
		if g.fiesta != null:                                  # (as in a game: they are made a few at a tick, with the clock going)
			await _frames(45)
			var pu0 = g.fiesta.publico
			var out := 0
			for f0 in g.fiesta.figs:
				out += 1 if f0.visible else 0
			g.fiesta.set_meta("as_played", g.fiesta.made == g.fiesta.N and pu0 != null and pu0.made == pu0.count() and out == g.fiesta.N)
			g.clock = 10.5
			g.fiesta.hold = 8.0                               # (the costumes first, one by one: the morning's crowd stays away till its own pictures)
		await _frames(20)
		var pz = g.world.plaza
		var Trajes = load("res://scripts/fiesta_trajes.gd")
		var stood: Array = []
		if pz != null and pz.floor_ring.size() >= 3:
			var face: float = atan2(pz.along.x, pz.along.y)          # (they look towards the clock)
			var fwd := Vector2(sin(face), cos(face))
			var right := Vector2(cos(face), -sin(face))
			var cast := [["danzante", "danzante", 0, true], ["danzante_careta", "danzante", 1, false], ["madama", "madama", 0, true], ["porra", "porra", 2, true], ["tambor", "tambor", 0, true],
				["capitan", "capitan", 0, true], ["alcalde", "alcalde", 0, true], ["cordel", "cordel", 2, true],
				["pecado", "pecado", 0, false], ["pecado_b", "pecado", 1, false], ["pecado_mayor", "pecado_mayor", 0, false], ["correa", "correa", 0, false], ["pecadilla", "pecadilla", 0, false], ["escopetero", "escopetero", 0, true]]
			for ci in range(cast.size()):                         # (the Danzantes in a row, the Pecados in another behind them)
				var f = Trajes.figure(g, cast[ci][1], cast[ci][2])
				f.p = pz._m(-14.0, (ci - 3.5) * 1.6) if ci < 8 else (pz._m(-20.0, (ci - 10) * 2.2) if ci < 13 else pz._m(-17.0, 0.0))
				f.h = face
				f.sync()
				Trajes.careta_up(f.get_meta("fiesta"), cast[ci][3])
				f.anim(false, 0.016, 0.0)
				Trajes.hold(f)
				stood.append(f)
			var n := 0
			for ci in range(cast.size()):
				var f = stood[ci]
				for o in stood:
					o.visible = o == f
				var at: Vector2 = f.p
				var views := [["frente", at + fwd * 2.5, 1.25, 1.12, 48.0], ["espalda", at - fwd * 2.5 + right * 0.6, 1.25, 1.12, 48.0],
					["careta", at + fwd * 1.9 + right * 0.8, 1.55, 1.4, 44.0]]
				if ci == 0 or cast[ci][0] == "pecado_mayor":
					views.append(["perfil", at - right * 2.1 + fwd * 0.2, 1.45, 1.4, 44.0])
				if f.get_meta("fiesta")["vara"] != null or cast[ci][0] == "escopetero":
					views.append(["entera", at + fwd * 3.7 + right * 0.9, 1.5, 1.45, 52.0])
				for v in views:
					var cam := Camera3D.new()
					g.add_child(cam)
					cam.fov = v[4]
					cam.global_position = MapData.at(v[1], v[2])
					cam.look_at(MapData.at(at, v[3]))
					cam.current = true
					n += 1
					await _frames(6)
					await _shot("corpus_%02d_%s_%s" % [n, cast[ci][0], v[0]])
					cam.queue_free()
			for o in stood:
				o.visible = true
			var mid: Vector2 = pz._m(-16.0, 0.0)
			for v in [["juntos", mid + fwd * 11.0, 2.4, 1.0, 62.0], ["juntos_espalda", mid - fwd * 12.0, 2.6, 1.0, 62.0], ["juntos_aire", mid + fwd * 9.0, 9.0, 0.8, 62.0]]:
				var cam := Camera3D.new()
				g.add_child(cam)
				cam.fov = v[4]
				cam.global_position = MapData.at(v[1], v[2])
				cam.look_at(MapData.at(mid, v[3]))
				cam.current = true
				n += 1
				await _frames(6)
				await _shot("corpus_%02d_%s" % [n, v[0]])
				cam.queue_free()
			for o in stood:
				o.visible = false
			var fi = g.fiesta
			if fi != null and fi.pz != null:
				var whole: float = fi.cordon_for
				var c0: float = fi.CORDONES[0]
				var run1: float = fi.RUN_FIRST + fi.RUN_EVERY          # (the Pecado Mayor's)
				var run2: float = fi.RUN_FIRST + 2.0 * fi.RUN_EVERY
				# [what, seconds of the morning, the camera (along the square, across it, up), what it looks at, its angle]
				var scenes := [["llegada", 24.0, Vector3(-36.0, 4.0, 3.2), Vector3(-47.0, -4.0, 1.0), 62.0],
					["semicirculo", 57.0, Vector3(-36.5, 0.5, 2.4), Vector3(-46.0, 0.0, 1.0), 62.0],
					["filas", 59.0, Vector3(-24.0, 0.0, 3.2), Vector3(-10.0, 0.0, 1.6), 55.0],
					["filas_torre", 59.0, Vector3(-3.5, 5.0, 2.6), Vector3(-12.5, 0.0, 0.9), 62.0],
					["cordon_medio", c0 + whole * 0.27, Vector3(-12.3, 11.0, 8.0), Vector3(-12.3, 0.0, 0.5), 60.0],
					["cordon_medio_suelo", c0 + whole * 0.27, Vector3(-21.0, -3.0, 2.2), Vector3(-11.0, 0.0, 1.0), 60.0],
					["cordon_entero", c0 + whole * 0.55, Vector3(-12.3, 11.0, 8.0), Vector3(-12.3, 0.0, 0.5), 60.0],
					["panuelos", c0 + whole + 5.0, Vector3(-22.0, 1.0, 2.6), Vector3(-9.0, 0.0, 1.9), 58.0],
					["carrera", run2 + 3.6, Vector3(-29.0, 4.6, 1.5), Vector3(-31.75, 0.0, 1.6), 55.0],
					["carrera_mayor", run1 + 3.6, Vector3(-27.0, -2.6, 1.3), Vector3(-31.75, 0.0, 1.7), 52.0],
					["rodilla", run1 + 6.6, Vector3(-18.3, 2.3, 1.35), Vector3(-21.5, 0.0, 0.9), 50.0],
					["aire", c0 + whole * 0.27, Vector3(-27.0, 24.0, 30.0), Vector3(-27.0, 0.0, 0.0), 60.0],
					["puerta", 9.0, Vector3(-65.5, -15.9, 3.4), Vector3(-73.5, -14.4, 1.0), 62.0],
					["colgadura", c0 + whole * 0.27, Vector3(-17.0, 0.4, 3.4), Vector3(-2.3, 0.0, 6.4), 50.0],
					["colgadura_cerca", c0 + whole * 0.27, Vector3(-9.5, -0.6, 5.0), Vector3(-2.3, 0.0, 6.5), 44.0],
					["adornos_plaza", c0 + whole * 0.55, Vector3(-5.6, 1.2, 2.3), Vector3(-30.0, 0.0, 3.4), 64.0],
					["adornos_iglesia", c0 + whole * 0.55, Vector3(-40.5, -1.0, 2.1), Vector3(-15.0, 0.0, 4.2), 64.0],
					["balcones_norte", 59.0, Vector3(-25.0, 4.5, 2.4), Vector3(-26.0, -9.5, 3.9), 70.0],
					["balcones_sur", 59.0, Vector3(-25.0, -4.5, 2.4), Vector3(-24.0, 9.5, 3.9), 70.0],
					["alfombra", 20.0, Vector3(-30.0, 1.4, 1.5), Vector3(-22.0, 0.0, 0.2), 58.0],
					["escopetero", 44.0, Vector3(-38.2, -2.2, 1.5), Vector3(-41.2, -3.4, 1.1), 48.0],
					["salva", 48.06, Vector3(-36.8, -1.8, 1.4), Vector3(-41.2, -3.4, 1.9), 55.0],
					["salva_humo", 48.9, Vector3(-36.8, -1.8, 1.4), Vector3(-41.2, -3.4, 1.9), 55.0],
					["recarga", 51.2, Vector3(-38.2, -2.2, 1.5), Vector3(-41.2, -3.4, 1.1), 48.0],
					["publico_norte", c0 + whole * 0.4, Vector3(-22.0, 1.5, 1.7), Vector3(-22.0, -6.2, 1.1), 78.0],
					["publico_sur", c0 + whole * 0.4, Vector3(-22.0, -1.5, 1.7), Vector3(-22.0, 6.2, 1.1), 78.0],
					["publico_aire", run1 + 3.0, Vector3(-24.0, 16.0, 13.0), Vector3(-24.0, 0.0, 0.0), 62.0],
					["guirnaldas", 20.0, Vector3(-37.0, 0.6, 1.7), Vector3(-10.0, 0.0, 5.4), 70.0],
					["guirnaldas_lado", 20.0, Vector3(-30.0, 5.5, 1.7), Vector3(-17.0, -6.0, 5.6), 70.0],
					["cristo", 59.0, Vector3(6.0, 3.0, 2.0), Vector3(24.0, 4.3, 4.6), 62.0],
					["aire_salida", 442.0, Vector3(-58.0, -32.0, 30.0), Vector3(-60.0, -9.0, 0.0), 60.0],
					["caras_fila_sur", c0 + whole + 5.0, Vector3(-6.6, 8.3, 3.0), Vector3(-12.3, 2.6, 1.2), 30.0],
					["caras_fila_norte", c0 + whole + 5.0, Vector3(-6.6, -8.3, 3.0), Vector3(-12.3, -2.6, 1.2), 30.0],
					["caras_medio", 59.0, Vector3(-8.4, -0.3, 1.4), Vector3(-12.3, -0.7, 1.2), 48.0],
					["caras_pecados_norte", 59.0, Vector3(-43.6, 0.9, 1.45), Vector3(-47.6, -3.3, 1.2), 62.0],
					["caras_pecados_centro", 59.0, Vector3(-43.2, 0.0, 1.45), Vector3(-49.1, 0.0, 1.2), 52.0],
					["caras_pecados_sur", 59.0, Vector3(-43.6, -0.9, 1.45), Vector3(-47.6, 3.3, 1.2), 62.0],
					["caras_pecados_careta", 59.0, Vector3(-43.2, 0.0, 1.45), Vector3(-49.1, 0.0, 1.2), 52.0]]
				for sc in scenes:
					var hour: float = fi.FROM + float(sc[1]) / fi.HOUR
					g.clock = hour
					fi.bare = String(sc[0]).begins_with("caras") and not String(sc[0]).ends_with("careta")      # (their faces: every mask up)
					fi.pose_at(hour)
					var eye: Vector3 = sc[2]
					var aim: Vector3 = sc[3]
					var cam := Camera3D.new()
					g.add_child(cam)
					cam.fov = sc[4]
					cam.global_position = MapData.at(pz._m(eye.x, eye.y), eye.z)
					cam.look_at(MapData.at(pz._m(aim.x, aim.y), aim.z))
					cam.current = true
					n += 1
					await _frames(6)
					await _shot("corpus_%02d_%s" % [n, sc[0]])
					cam.queue_free()
				fi.bare = false
				fi.hold = -1.0
		_corpus_checks(stood)
		_fiesta_checks()
		_publico_checks()
		_adornos_checks()
		_caras_checks()
		print("CORPUS %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--iglesia"):       # the church (iglesia.gd): its east end from the square, its three doors, its two towers, its terrace and steps, and from the air; shots/iglesia_<n>_<what>.png; then its checks
		shots = true
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		await _frames(20)
		var ig = g.world.iglesia
		if ig != null:
			var views := [["cabecera", Vector2(57.0, 10.0), 1.7, Vector3(32.0, 7.5, 10.0), 72.0], ["desde_la_plaza", Vector2(75.0, 8.0), 1.7, Vector3(30.0, 8.0, 10.0), 50.0],
				["capilla", Vector2(47.0, -3.5), 1.7, Vector3(36.5, 3.0, 3.0), 68.0], ["puerta_norte", Vector2(12.6, -5.2), 1.7, Vector3(12.6, 2.4, 0.85), 78.0],
				["crucero_norte", Vector2(27.0, -7.0), 1.7, Vector3(27.0, 7.5, 0.0), 85.0], ["puerta_sur", Vector2(12.6, 24.4), 1.7, Vector3(12.6, 2.4, 18.6), 78.0],
				["crucero_sur", Vector2(27.0, 27.0), 1.7, Vector3(27.0, 7.5, 20.0), 85.0], ["fachada_oeste", Vector2(-14.0, 9.0), 1.7, Vector3(0.0, 5.5, 9.5), 80.0],
				["torre", Vector2(-10.5, 26.0), 1.7, Vector3(3.0, 8.5, 15.6), 80.0], ["escalinata", Vector2(-11.5, 21.5), 1.7, Vector3(-3.5, -0.3, 17.8), 62.0],
				["terraza", Vector2(-9.0, 3.0), 6.5, Vector3(-2.0, 1.0, 11.0), 68.0], ["puerta_oeste", Vector2(-5.2, 8.65), 2.8, Vector3(0.0, 1.9, 8.65), 62.0],
				["cimborrio", Vector2(50.0, -8.0), 22.0, Vector3(27.0, 13.5, 8.6), 36.0], ["campanario", Vector2(-12.0, 28.0), 17.0, Vector3(3.0, 13.5, 15.6), 40.0],
				["aire_este", Vector2(62.0, 12.0), 30.0, Vector3(20.0, 5.0, 10.0), 55.0], ["aire_norte", Vector2(19.0, -30.0), 34.0, Vector3(19.0, 4.0, 10.0), 55.0],
				["aire_sur", Vector2(19.0, 50.0), 34.0, Vector3(19.0, 4.0, 10.0), 55.0], ["aire_oeste", Vector2(-30.0, 8.0), 26.0, Vector3(19.0, 5.0, 10.0), 55.0],
				["luis_1_verja", Vector2(-2.1, 13.3), 3.45, Vector3(-10.76, 1.0, 8.3), 75.0], ["luis_2_farola", Vector2(-2.1, 13.3), 3.45, Vector3(-12.0, 1.0, 14.69), 75.0],
				["luis_3_bajada", Vector2(-2.1, 13.3), 3.45, Vector3(-9.17, 1.0, 20.37), 75.0], ["luis_4_al_sur", Vector2(-2.1, 13.3), 3.45, Vector3(-1.23, 1.0, 23.26), 75.0],
				["desde_la_cuesta", Vector2(-11.0, 4.0), 1.7, Vector3(0.0, 3.0, 11.0), 80.0], ["lado_sur", Vector2(16.0, 31.0), 1.7, Vector3(8.0, 2.5, 19.0), 80.0]]
			var sq = g.world.plaza          # (its east end is seen from the square: from by the compass rose and from half way along the walk)
			for vi in range(views.size()):
				var cam := Camera3D.new()
				g.add_child(cam)
				cam.fov = views[vi][4]
				cam.global_position = MapData.at(ig.spot(views[vi][1].x, views[vi][1].y), views[vi][2])
				if vi < 2 and sq != null:
					cam.global_position = MapData.at(sq._m(-40.0 if vi == 0 else -20.0, 1.0), 1.7)
				cam.look_at(ig.to_global(views[vi][3]))
				cam.current = true
				await _frames(6)
				await _shot("iglesia_%02d_%s" % [vi + 1, views[vi][0]])
				cam.queue_free()
		_iglesia_checks()
		print("IGLESIA %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--padron"):        # just the Padrón Municipal after the creator: the sheet, the name, the tile on your house, who calls you by it
		shots = true
		g.menu.close()
		g.slot = 0
		await _frames(20)
		await _padron_checks(true)
		print("PADRON %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--aceras") or OS.get_cmdline_user_args().has("--aceras-suelos"):      # feet on the pavements; --aceras-suelos: what is built over them too ( --escribe: and keep it)
		g.menu.close()
		g.slot = 0
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		await _aceras_checks()
		if OS.get_cmdline_user_args().has("--aceras-suelos"):
			await _aceras_suelos(OS.get_cmdline_user_args().has("--escribe"))
		print("ACERAS %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--pitufos"):       # just the ramming: a patrol car 35 m behind you on a straight street
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		g._enter_car(g.paca_car)
		var pc = g.in_car
		for round in range(2):
			var st: Dictionary = _long_street()
			if round == 1:
				var cs = _clear_street()
				st = {"p": cs.a, "u": (cs.b - cs.a).normalized()}
			var hh := atan2(st["u"].x, st["u"].y)
			g.police.reset()
			g.traffic.clear()
			g.traffic._spawn_t = 99999.0
			pc.repair()
			pc.place(st["p"] + st["u"] * 55.0, hh)
			await _frames(10)
			g.police.add_heat(250.0)
			g.police.arrive()
			var k0 = g.police.cops[0]["car"]
			k0.place(st["p"] + st["u"] * 20.0, hh)
			g.police.cops[1]["car"].place(st["p"] + st["u"] * 8.0, hh)
			for i in range(4 * 60):
				await get_tree().physics_frame
				g.police.heat = 100.0
				if i % 20 == 0:
					var e0: Dictionary = g.police.cops[0]
					print("round %d t=%.1f d=%.1f v=%.1f off=%.2f sees=%s rev=%.1f stuck=%.2f hp=%.0f" % [round, i / 60.0, k0.p.distance_to(pc.p), k0.forward_speed(), float(e0.get("off", 0.0)), e0["sees"], e0["reverse"], e0["stuck"], pc.hp])
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--saves"):         # the saved games page, with a made-up save in it
		shots = true
		var f := FileAccess.open(g._slot_path(0), FileAccess.WRITE)
		var some: Array = Creator.defaults()
		some[0] = 1; some[8] = 4; some[12] = 2; some[15] = 3; some[17] = 1
		f.store_string(JSON.stringify({"weekday": 3, "clock": 10.0, "si": 8, "look": some, "money": 240}))
		f.close()
		g.menu.open("slots")
		await _shot("menu_saves")
		g.menu.close()
		g._new_game()
		for i in range(Loc.t("prologue").size()):
			g._story_next()
		g.creator_tab = 1
		g.creator_goto(17)
		g._creator_input("right"); g._creator_input("right")
		await _shot("creator_pintas")
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--menu"):          # just the menus: straight after opening each page, nothing pressed
		shots = true
		for page in ["main", "settings", "credits", "settings", "graphics", "graphics_adv", "gameplay"]:
			g.menu.open(page)
			await _shot("menu_" + page)
			print("menu: opened %s, showing %s" % [page, g.menu.page])
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--hud"):           # the dashboards, the nitro, the guide arrow, the boxes
		shots = true
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		var run = _clear_street()
		var ru: Vector2 = (run.b - run.a).normalized()
		g.traffic.clear()
		g.traffic._spawn_t = 99999.0
		g._refresh_counts()
		for v in [["panda", 60, false], ["yondir", 90, false], ["edison", 110, false], ["pitufo", 90, false], ["julietta", 150, true], ["julietta", 420, true], ["tunero", 100, true]]:
			var car = CarS.new()
			g.add_child(car)
			car.setup(v[0], 0, run.a + ru * 6.0, atan2(ru.x, ru.y))
			await _frames(10)
			g._enter_car(car)
			var goal: Vector2 = run.a + ru * (400.0 if v[1] < 400 else 30.0)
			g.target = goal
			g.map_pin = goal                             # (so that the guide shows: your own marker on the big map)
			g.track_pick = "pin"
			Input.action_press("forward")
			if v[2]:
				Input.action_press("run")
			for i in range(int(v[1])):
				await get_tree().physics_frame
				g.map_pin = goal                         # (reached, a marker is taken away: game.gd)
				g.track_pick = "pin"
				if car.p.distance_to(run.a) > run.a.distance_to(run.b) - 25.0:       # the end of the street: back to the start, still going
					var keep: Vector2 = car.vel
					car.place(run.a + ru * 6.0, atan2(ru.x, ru.y))
					car.set_speed(keep)
			await _shot("hud_%s_%d" % [v[0], v[1]])
			Input.action_release("forward")
			Input.action_release("run")
			g.map_pin = null
			g.track_pick = "auto"
			car.set_speed(Vector2.ZERO)
			await _frames(3)
			g._exit_car()
			await _frames(3)
			car.queue_free()
			await _frames(3)
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--radio"):         # the card of the station you tune in
		shots = true
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		g._enter_car(g.paca_car)
		await _frames(30)
		for k in range(6):
			var tuned: Dictionary = Ambience.next_station()
			g.hud.radio_card(tuned)
			if k == 0:
				g.hud._street_name = ""               # (so the street's name comes up too: it has to keep above the radio)
			await _frames(30)
			await _shot("radio_card_%d" % (k + 1))
		print("radio: %d stations in %s: %s" % [Ambience.stations.size(), Ambience.radio_root(), ", ".join(Ambience.stations.map(func(s): return "%s (%d: %s)" % [s["name"], s["tracks"].size(), Ambience.song_of(s)]))])
		var playable := 0
		var secs := 0.0
		for n in range(Ambience.stations.size()):
			for k in range(Ambience.stations[n]["tracks"].size()):
				Ambience.stations[n]["i"] = k
				var tune: AudioStream = Ambience._radio_stream(n + 1)
				if tune != null and tune.get_length() > 5.0:
					playable += 1
					secs += tune.get_length()
		print("radio: %d tunes load and play, %.0f minutes in all" % [playable, secs / 60.0])
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--tactil"):       # the touch-screen controls: pressed by pretend fingers, and photographed
		shots = true
		var k: float = float(get_window().size.y) / g.get_viewport().get_visible_rect().size.y     # (a finger lands on the window; the controls are laid out in the game's own frame)
		var tap := func(at: Vector2, down: bool, finger := 0) -> void:
			var e := InputEventScreenTouch.new()
			e.index = finger
			e.position = at * k
			e.pressed = down
			Input.parse_input_event(e)
		var slide := func(at: Vector2, finger := 0) -> void:
			var e := InputEventScreenDrag.new()
			e.index = finger
			e.position = at * k
			Input.parse_input_event(e)
		var button := func(action: String) -> Vector2:          # where the button that does this is, now
			Touch._context = ""
			Touch._context_tick()
			for bt in Touch._buttons:
				if bt["action"] == action and (bt["node"] as TouchScreenButton).visible:
					return bt["centre"]
			return Vector2(-999, -999)
		var press := func(action: String, finger: int) -> bool:
			var at: Vector2 = button.call(action)
			if at.x < 0.0:
				return false
			tap.call(at, true, finger)
			await _frames(3)
			tap.call(at, false, finger)
			await _frames(3)
			return true
		await _frames(10)
		# before the main menu (the loading screen, the studio's logo, the title gliding in) there is nothing to press
		var shown_before: Array = []
		var menu_was: bool = g.menu.visible
		g.menu.visible = false
		for ph in ["intro", "title_in", "title"]:
			g.phase = ph
			Touch._context = ""
			Touch._context_tick()
			shown_before.append_array(Touch._buttons.filter(func(bt): return (bt["node"] as TouchScreenButton).visible).map(func(bt): return "%s: %s" % [ph, bt["label"]]))
		g._booted = false
		Touch._context = ""
		Touch._context_tick()
		shown_before.append_array(Touch._buttons.filter(func(bt): return (bt["node"] as TouchScreenButton).visible).map(func(bt): return "loading: %s" % bt["label"]))
		g._booted = true
		g.phase = "title"
		g.menu.visible = menu_was
		_check(shown_before.is_empty(), "on a touch screen no button shows before the main menu: not while it loads, nor over the logo or the title (%s)" % str(shown_before))
		button.call("m_accept")
		await _frames(4)
		await _shot("tactil_menu")
		print("tactil debug menu: phase %s menu %s on %s wanted %s vis %s" % [g.phase, g.menu.visible, Touch.on, Touch._wanted(), Touch._buttons.map(func(bt): return (bt["node"] as TouchScreenButton).visible)])
		var labels: Array = Touch._buttons.filter(func(bt): return (bt["node"] as TouchScreenButton).visible).map(func(bt): return bt["label"])
		var sel0: int = g.menu.sel
		var here := Vector2(330, 420)                 # the stick comes up wherever the finger lands on the left
		tap.call(here, true)
		slide.call(here + Vector2(0, 85))
		await _frames(4)
		tap.call(here + Vector2(0, 85), false)
		await _frames(4)
		_check(Touch.on and g.menu.sel != sel0 and labels.has("Aceptar") and not labels.has("A"),
			"on a touch screen the menu shows words, not pad letters (%s), and a stick put down anywhere on the left goes down it (%d -> %d)" % [str(labels), sel0, g.menu.sel])
		g.menu.close()
		g.set_time(11.0)                        # (by day: at night the game may send you to bed)
		g.set_rain(false, 1e9)
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		g.phase = "free"
		var was: Vector2 = g.player.p
		tap.call(Vector2(200, 560), true, 1)
		slide.call(Vector2(200, 470), 1)
		await _frames(40)
		var walked: float = g.player.p.distance_to(was)
		await _shot("tactil_andando")
		tap.call(Vector2(200, 470), false, 1)
		var yaw0: float = g.cam_yaw
		tap.call(Vector2(760, 260), true, 2)
		for step in range(6):
			slide.call(Vector2(760 + step * 20, 260), 2)
			await _frames(2)
		tap.call(Vector2(860, 260), false, 2)
		await _frames(2)
		var turned: float = absf(g.cam_yaw - yaw0)
		var jump_at: Vector2 = button.call("handbrake")
		tap.call(jump_at, true, 3)
		await _frames(3)
		var jumped: bool = g.player._hop > 0.0
		tap.call(jump_at, false, 3)
		var foot_labels: Array = Touch._buttons.filter(func(bt): return (bt["node"] as TouchScreenButton).visible).map(func(bt): return bt["label"])
		_check(walked > 1.5 and turned > 0.05 and jumped and foot_labels.has("Saltar") and foot_labels.has("Golpe"),
			"on foot the stick walks (%.1f m), a drag on the right turns the camera (%.2f rad) and the Saltar button jumps (%s) -- buttons: %s" % [walked, turned, jumped, str(foot_labels)])
		# Android's Back (the user, 1 Dec 2026: «Que Atrás abra la pausa en vez de cerrar el juego»): it no longer quits,
		# opens the pause in town, and a second Back goes back out of it; the buttons keep their words, not keys
		Touch.go_back()
		await _frames(6)
		var back_paused: bool = g.paused and g.menu.visible
		Touch.go_back()
		await _frames(6)
		var back_out: bool = not g.paused and not g.menu.visible
		var quits: bool = ProjectSettings.get_setting("application/config/quit_on_go_back", true)
		_check(back_paused and back_out and not quits and Controls.pad,
			"Android's Back opens the pause (%s) and closes it again (%s), never quits the game (quit_on_go_back %s), and the buttons stay named as a pad's (%s)" % [back_paused, back_out, quits, Controls.pad])
		g.phase = "free"
		# the buttons' words in each language (the user, 1 Dec 2026: «Jump», «Map», «Bag» in a Japanese game)
		var words := {}
		for lg in ["en", "ja", "es"]:
			Loc.lang = lg
			Touch._context = ""
			Touch._context_tick()
			words[lg] = Touch._buttons.filter(func(bt): return (bt["node"] as TouchScreenButton).visible).map(func(bt): return bt["label"])
		_check(words["ja"].has("ジャンプ") and words["ja"].has("カバン") and words["ja"].has("地図") and not words["ja"].has("Jump")
			and words["en"].has("Jump") and words["en"].has("Bag") and words["es"].has("Saltar"),
			"the touch buttons say their words in the language played: %s" % str(words))
		await press.call("map", 4)
		await _frames(4)
		var mapped: bool = g.map_open
		await _shot("tactil_mapa")
		# the big map with a finger (the user, 28 Nov 2026: «En android no se puede seleccionar misión activa en el mapa. No
		# hay botón de seleccionar»): a tap on a row takes it, a click too, Seleccionar takes the row picked, and a finger on
		# a button puts no marker under it
		var mm = g.hud.bigmap
		var row_pt := func(id: String) -> Vector2:
			for i in range(mm.missions.size()):
				if String(mm.missions[i]["id"]) == id and i < mm._row_rects.size():
					return mm.global_position + (mm._row_rects[i] as Rect2).get_center()
			return Vector2(-999, -999)
		var tap_at := func(at: Vector2, finger: int) -> void:
			tap.call(at, true, finger)
			await _frames(3)
			tap.call(at, false, finger)
			await _frames(3)
		var click_at := func(at: Vector2) -> void:
			for down in [true, false]:
				var mb := InputEventMouseButton.new()
				mb.button_index = MOUSE_BUTTON_LEFT
				mb.pressed = down
				mb.position = at * k
				mb.global_position = at * k
				Input.parse_input_event(mb)
				await _frames(3)
		var map_labels: Array = Touch._buttons.filter(func(bt): return (bt["node"] as TouchScreenButton).visible).map(func(bt): return bt["label"])
		var pin_was = g.map_pin
		var track_was: String = g.track_pick
		g.map_pin = null
		g.select_mission("none")
		await _frames(3)
		await tap_at.call(row_pt.call("pin_here"), 4)
		var marking_on: bool = g.map_marking and g.map_pin == null      # (the list let go: the cross yours to move)
		await press.call("m_accept", 4)
		var tap_pin: String = g.track_pick
		var pinned: bool = marking_on and g.map_pin != null and not g.map_marking
		await _frames(2)
		await tap_at.call(row_pt.call("none"), 4)
		var tap_none: String = g.track_pick
		await _frames(2)
		await click_at.call(row_pt.call("pin"))
		var click_pin: String = g.track_pick
		# (the user, the same day: «Estaba tocando en el nombre de la misión, no en la cara. Mejor que se pueda en ambos»)
		g.select_mission("none")
		await _frames(3)
		var face_id := ""
		var face_pt := Vector2(-999, -999)
		for h in mm._giver_hits:
			var fp: Vector2 = mm.global_position + (h[0] as Vector2)
			if mm.row_at(fp) < 0 and not Touch.blocks_tap(fp) and g.get_viewport().get_visible_rect().grow(-20.0).has_point(fp):
				face_id = String(h[2])
				face_pt = fp
				break
		await tap_at.call(face_pt, 4)
		var tap_face: String = g.track_pick
		_check(pinned and tap_pin == "pin" and tap_none == "none" and click_pin == "pin" and (mm._giver_hits.is_empty() or (face_id != "" and tap_face == "giver:" + face_id)),
			"on the big map a finger on a mission's name takes it (Marcar aquí -> %s, Sin flecha -> %s), a finger on a face too (%s -> %s, of %d faces) and so does a click (Marcador -> %s) -- the map's mouse_filter %d" % [
			tap_pin, tap_none, face_id, tap_face, mm._giver_hits.size(), click_pin, mm.mouse_filter])
		var pin_at = g.map_pin
		for i in range(mm.missions.size()):
			if String(mm.missions[i]["id"]) == "none":
				mm.map_sel = i
		mm.queue_redraw()
		await _frames(2)
		await _shot("tactil_mapa_fila")
		var sel_pressed: bool = await press.call("m_accept", 4)
		var sel_took: String = g.track_pick
		_check(map_labels.has("Seleccionar") and sel_pressed and sel_took == "none" and g.map_pin == pin_at,
			"on the big map the Seleccionar button takes the row picked (%s) and puts no marker under it (%s) -- buttons %s" % [sel_took, str(g.map_pin == pin_at), str(map_labels)])
		await press.call("map", 4)
		await _frames(4)
		_check(mapped and not g.map_open and g.map_pin == pin_at, "the Mapa button opens the big map and Cerrar closes it again, with no marker under it (%s)" % str(g.map_pin == pin_at))
		g.map_pin = pin_was
		g.select_mission("none")
		if track_was != "none":
			g.select_mission(track_was)
		var open_road: Dictionary = _long_street()          # (a street with room ahead: where the car is parked by the start, a narrow one, a front may stand five metres on)
		g.paca_car.place((open_road["p"] as Vector2) + (open_road["u"] as Vector2) * 6.0, atan2(open_road["u"].x, open_road["u"].y))
		g._enter_car(g.paca_car)
		await _frames(20)
		var at0: Vector2 = g.in_car.p
		tap.call(Vector2(260, 560), true, 5)          # the stick pushed straight up: at the wheel it only steers, so nothing
		slide.call(Vector2(260, 465), 5)
		await _frames(30)
		tap.call(Vector2(260, 465), false, 5)
		var crept: float = g.in_car.p.distance_to(at0)
		var gas: Vector2 = button.call("forward")
		tap.call(gas, true, 6)
		await _frames(90)
		await _shot("tactil_coche")
		var car_labels: Array = Touch._buttons.filter(func(bt): return (bt["node"] as TouchScreenButton).visible).map(func(bt): return bt["label"])
		tap.call(gas, false, 6)
		var went: float = g.in_car.p.distance_to(at0)
		_check(crept < 1.0 and went > 4.0 and car_labels.has("Acelerar") and car_labels.has("Freno") and car_labels.has("Claxon"),
			"in a car the stick only steers (%.1f m with it pushed up), Acelerar drives it (%.1f m), and moving, the other pedal says Freno -- buttons: %s" % [crept, went, str(car_labels)])
		var pedal: Vector2 = button.call("back")           # held down: the car stops, and then backs up
		tap.call(pedal, true, 7)
		await _frames(150)
		Touch._context = ""
		Touch._context_tick()
		var stop_labels: Array = Touch._buttons.filter(func(bt): return (bt["node"] as TouchScreenButton).visible).map(func(bt): return bt["label"])
		var backing: float = g.in_car.forward_speed()
		tap.call(pedal, false, 7)
		_check(backing < -0.5 and stop_labels.has("Atrás") and not stop_labels.has("Freno"), "held down, Freno stops the car and then backs it up, and says so: Atrás (%.1f m/s) -- %s" % [backing, str(stop_labels)])
		# the creator: the same two buttons as its panel
		g.in_car.set_speed(Vector2.ZERO)
		g._exit_car()
		g._start_creator()
		await _frames(10)
		var visible_labels := func() -> Array:
			Touch._context = ""
			Touch._context_tick()
			return Touch._buttons.filter(func(bt): return (bt["node"] as TouchScreenButton).visible).map(func(bt): return bt["label"])
		var on_lustre: Array = visible_labels.call()
		# a finger dragged across the character turns it round; dragged on the panel, it does not
		var turn0: float = g._face_turn
		var mid: Vector2 = g.hud._creator_grab.get_center()
		tap.call(mid, true, 7)
		for s in range(8):
			slide.call(mid + Vector2(18.0 * (s + 1), 0.0), 7)
			await _frames(1)
		tap.call(mid + Vector2(144.0, 0.0), false, 7)
		await _frames(3)
		var drag_turn: float = g._face_turn - turn0
		var turn1: float = g._face_turn
		var on_panel: Vector2 = g.hud.creator_panel.get_global_rect().get_center()
		tap.call(on_panel, true, 7)
		for s in range(8):
			slide.call(on_panel + Vector2(10.0 * (s + 1), 0.0), 7)
			await _frames(1)
		tap.call(on_panel + Vector2(80.0, 0.0), false, 7)
		await _frames(3)
		_check(absf(drag_turn) > 1.0 and absf(g._face_turn - turn1) < 0.05,
			"in the creator a finger dragged across the character turns it round (%.2f rad), and one dragged on the panel does not (%.2f)" % [drag_turn, g._face_turn - turn1])
		var finger := func(c: Control) -> void:       # a finger on one of the panel's buttons
			var at: Vector2 = c.get_global_rect().get_center()
			tap.call(at, true, 6)
			await _frames(3)
			tap.call(at, false, 6)
			await _frames(4)
		await finger.call(g.hud.creator_next)
		var to_pintas: bool = g.creator_tab == 1 and g.phase == "creator"
		var on_pintas: Array = visible_labels.call()
		await finger.call(g.hud.creator_back)
		_check(on_lustre.is_empty() and on_pintas.is_empty() and to_pintas and g.creator_tab == 0 and g.phase == "creator",
			"the creator on a touch screen: its own panel buttons, pressed by a finger (Siguiente to Pintas, one page only; Volver back), and no touch buttons over them %s %s" % [str(on_lustre), str(on_pintas)])
		await finger.call(g.hud.creator_tab_boxes[1][0])          # (no shoulder buttons nor Tab on a phone: a finger on the tab)
		var tab_tapped: bool = g.creator_tab == 1 and g.phase == "creator"
		await finger.call(g.hud.creator_tab_boxes[0][0])
		_check(tab_tapped and g.creator_tab == 0, "on a touch screen a finger on a tab turns the creator's page to it")
		await _shot("tactil_creador")
		print("TACTIL %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--coches"):        # every car as it is now beside the bought-in model that would replace it
		shots = true
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = false
		g.set_time(11.0)
		await _frames(20)
		var Modelos = load("res://scripts/modelos.gd")
		var up := 400.0                     # a clean floor, well above the town
		var ground := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(120, 120)
		ground.mesh = plane
		var gm := StandardMaterial3D.new()
		gm.albedo_color = Color(0.56, 0.57, 0.6)
		gm.roughness = 1.0
		ground.material_override = gm
		ground.position = Vector3(0, up, 0)
		g.add_child(ground)
		var slab := StaticBody3D.new()
		var slab_shape := CollisionShape3D.new()
		var slab_box := BoxShape3D.new()
		slab_box.size = Vector3(120, 1, 120)
		slab_shape.shape = slab_box
		slab.add_child(slab_shape)
		slab.position = Vector3(0, up - 0.5, 0)
		g.add_child(slab)
		var who := {"shirt": 0xb5462f, "skin": 0xe9b58c, "hair": 0x2a1c14, "hat": "beret"}
		var scam := Camera3D.new()
		g.add_child(scam)
		scam.fov = 30.0
		scam.current = true
		var stage: Array = []
		var old_first := [not OS.get_cmdline_user_args().has("--juego")]     # (--juego: the first column is the car as the game now has it)
		var pick := [false]                 # take the next model from the closer set: Poly Pizza's, or with --sk Sketchfab's
		var closer: Dictionary = Modelos.SK if OS.get_cmdline_user_args().has("--sk") else Modelos.CLOSER
		var one := func(kind: String, hex: int, x: float, turn: float, old: bool) -> void:
			var node: Node3D
			if old:
				var c = CarS.new()
				g.add_child(c)
				CarS.old_look = old_first[0]
				c.setup(kind, hex, Vector2(900, 900), 0.0)
				CarS.old_look = false
				c.set_physics_process(false)
				c.seat(who, 0)
				node = c
			else:
				node = Modelos.make_from(closer, kind, CarS.SPECS[kind], hex) if pick[0] else Modelos.make(kind, CarS.SPECS[kind], hex)
				g.add_child(node)
				var sits: Node3D = CarS.rider(who, true, float(node.get_meta("rider", CarS.RIDER)))
				sits.position = node.get_meta("seat")
				node.add_child(sits)
			node.global_position = Vector3(x, up + (0.25 if old else 0.0), 0)
			node.rotation = Vector3(0, turn, 0)
			stage.append(node)
		var solo: Array = []                # --solo=tunero,grua photographs only those
		for arg in OS.get_cmdline_user_args():
			if String(arg).begins_with("--solo="):
				solo = String(arg).trim_prefix("--solo=").split(",")
		for kind in ["panda", "z15", "tractor", "yondir", "tunero", "edison", "julietta", "grua", "tricornio", "pitufo"]:
			if not solo.is_empty() and not (kind in solo):
				continue
			var sp: Dictionary = CarS.SPECS[kind]
			var gap: float = float(sp["len"]) * 0.52 + 0.7
			var far: float = float(sp["len"]) * 3.3 + 4.0
			for view in range(2):
				var turn: float = 0.75 if view == 0 else PI + 0.75        # from the front, then from behind
				one.call(kind, sp["colors"][0], -gap * 2.0, turn, true)
				one.call(kind, sp["colors"][0], 0.0, turn, false)
				if closer.has(kind):
					pick[0] = true
					one.call(kind, sp["colors"][0], gap * 2.0, turn, false)
					pick[0] = false
				scam.position = Vector3(0, up + far * 0.3, far)
				scam.look_at(Vector3(0, up + 0.9, 0))
				await _frames(50)
				await _shot("coches_%s_%d" % [kind, view])
				for n in stage:
					n.queue_free()
				stage.clear()
				await _frames(2)
		# the colours: each car that comes in more than one, in all of them
		for kind in ["panda", "tunero", "julietta", "edison", "z15", "tractor"]:
			if not solo.is_empty() and not (kind in solo):
				continue
			var cols: Array = CarS.SPECS[kind]["colors"]
			var step: float = float(CarS.SPECS[kind]["wid"]) + 1.0
			pick[0] = closer.has(kind)
			for k in range(cols.size()):
				one.call(kind, cols[k], (k - (cols.size() - 1) / 2.0) * step, 0.6, false)
			var wide: float = step * cols.size()
			scam.position = Vector3(0, up + 2.0 + wide * 0.2, 3.5 + wide * 1.08)
			scam.look_at(Vector3(0, up + 0.7, 0))
			await _frames(6)
			await _shot("coches_colores_%s" % kind)
			for n in stage:
				n.queue_free()
			stage.clear()
			await _frames(2)
		print("COCHES OK")
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--creador"):       # the creator reworked (16 Nov 2026): white and black, one size, pages only by Tab/LB/RB
		shots = true
		g.menu.close()
		g.look_sel = load("res://scripts/creator.gd").defaults()
		g._start_creator()
		await _frames(40)
		var sizes: Array = []
		var fails0 := fails
		var CrO = load("res://scripts/creator.gd")
		var named_all := true
		for lang in ["es", "en"]:
			var vals: Array = Loc.TX["c_values"][lang]
			var nms: Array = Loc.TX["c_names"][lang]
			named_all = named_all and nms.size() == CrO.OPTIONS.size() and vals.size() == CrO.OPTIONS.size()
			for k in range(mini(vals.size(), CrO.OPTIONS.size())):
				if (vals[k] as Array).size() != CrO.OPTIONS[k]["values"].size():
					named_all = false
					print("  option %d (%s): %d names for %d values" % [k, lang, (vals[k] as Array).size(), CrO.OPTIONS[k]["values"].size()])
		_check(named_all, "every option and every value has its name, in Manchego and in English")
		sizes.append(g.hud.creator_panel.size)
		await _shot("creador_1_lustre")
		for d in ["down", "down", "right", "down", "down", "right", "up", "left", "left"]:   # through the rows, changing things
			g._creator_input(d)
			await _frames(3)
			sizes.append(g.hud.creator_panel.size)
			_check(g.creator_tab == 0, "the arrows (%s) never turn the page" % d)
		await _shot("creador_2_filas")
		g._creator_input("tab")
		await _frames(8)
		sizes.append(g.hud.creator_panel.size)
		await _shot("creador_3_pintas")
		for k in range(14):                       # every row of Pintas, every value of the longest
			g._creator_input("right" if k % 3 != 2 else "down")
			await _frames(2)
			sizes.append(g.hud.creator_panel.size)
		g._creator_input("tab_prev")
		await _frames(4)
		var same := true
		for sz in sizes:
			same = same and (sz as Vector2).is_equal_approx(sizes[0])
		_check(same and g.creator_tab == 0, "the creator's panel keeps one size through both pages and every value (%s)" % str(sizes[0]))
		g._creator_input("accept")
		await _frames(4)
		_check(g.creator_tab == 1 and g.phase == "creator", "Siguiente goes on to Pintas")
		g._creator_input("back")
		await _frames(4)
		_check(g.creator_tab == 0, "Volver goes back to Lustre")
		Controls.pad = true
		Controls.device_changed.emit()
		g._creator_input("tab")
		await _frames(12)
		await _shot("creador_4_mando")
		Controls.pad = false
		Controls.device_changed.emit()
		# the three days' beard is an option of its own now: Barba never offers it, and an old save with it gets the option
		g.creator_goto(8)
		var never_stubble := true
		for k in range(CrO.OPTIONS[8]["values"].size() + 2):
			g._creator_input("right")
			never_stubble = never_stubble and CrO.OPTIONS[8]["values"][g.look_sel[8]] != CrO.STUBBLE_FACE
		var old_save: Array = CrO.defaults().slice(0, 20)
		old_save[8] = CrO.OPTIONS[8]["values"].find(CrO.STUBBLE_FACE)
		var mended: Array = CrO.clean(old_save)
		_check(never_stubble and mended[8] == 0 and mended[23] == 1 and CrO.TABS[0].has(23),
			"the three days' beard is a yes or no of its own on Lustre, not a beard; a game saved with it as a beard keeps it")
		g.look_sel[8] = 0
		# the old cropped hair (3) is gone from the creator: an old save with it gets the shaved head (17 Nov 2026)
		var hair_was: int = g.look_sel[10]
		g.creator_goto(10)
		var never_cropped := true
		for k in range(CrO.OPTIONS[10]["values"].size() + 2):
			g._creator_input("right")
			never_cropped = never_cropped and CrO.OPTIONS[10]["values"][g.look_sel[10]] != CrO.CROPPED
		var old_hair: Array = CrO.defaults()
		old_hair[10] = CrO.OPTIONS[10]["values"].find(CrO.CROPPED)
		_check(never_cropped and CrO.OPTIONS[10]["values"][CrO.clean(old_hair)[10]] == CrO.SHAVED,
			"the creator no longer offers the old cropped hair; a game saved with it gets the shaved head")
		g.look_sel[10] = hair_was
		# the peña's T-shirt is the wardrobe's: the creator's Ropa row never lands on it
		var tee_i: int = CrO.OPTIONS[15]["values"].find(CrO.PENA_TEE)
		g.creator_goto(15)
		var never_tee := true
		for k in range(CrO.OPTIONS[15]["values"].size() + 2):
			g._creator_input("right")
			never_tee = never_tee and g.look_sel[15] != tee_i
		for k in range(CrO.OPTIONS[15]["values"].size() + 2):
			g._creator_input("left")
			never_tee = never_tee and g.look_sel[15] != tee_i
		_check(never_tee, "the creator never offers the peña's T-shirt (only the wardrobe has it)")
		# the easel by you with your peña's graffiti, following your choice (the user, 16 Nov 2026)
		var front = g.casa.front_tag() if g.casa != null else null      # (the peña's logo on the front of your house, over the door, in sight)
		var easel_ok: bool = front != null and front.visible and g.casa.pena == int(g.look_sel[11]) and not g.cam.is_position_behind(front.global_position) 			and Rect2(Vector2.ZERO, g.get_viewport().get_visible_rect().size).has_point(g.cam.unproject_position(front.global_position))
		# ...and not hidden: in front of the wall as drawn (17 Nov 2026: once the houses' meshes were merged the wall
		# hid it), and clear of the creator's panel
		easel_ok = easel_ok and g.casa.front_clear() > 0.02 and g.cam.unproject_position(front.global_position).x < g.hud.creator_panel.global_position.x
		g.look_sel[11] = 3
		g._refresh_creator()
		await _frames(6)
		if g.casa == null:
			_skipped("your peña's graffiti over the door of your house in the creator (no house is yours yet)")
		else:
			_check(easel_ok and g.casa.pena == 3 and not g.props.tags.any(func(t): return t.get("node") == front),
				"in the creator your peña's graffiti is in sight over the door of your house, it changes with the peña, and it is none of the town's walls")
		# clothes of several parts: colour 1, 2 and 3 (the football shirt has three)
		var Ch2 = load("res://scripts/chara.gd")
		g.look_sel[15] = CrO.OPTIONS[15]["values"].find(Ch2.FIRST_ROPA + Ch2.ROPA.find("ropa_futbol"))
		g.look_sel[2] = 2                         # white
		g.look_sel[21] = 1                        # red
		g.look_sel[22] = 6                        # black
		g._refresh_creator()
		await _frames(6)
		var dyed := false
		for n in g.player.inner.get_children():
			if n is MeshInstance3D and (n as MeshInstance3D).mesh != null and (n as MeshInstance3D).mesh.get_surface_count() >= 3:
				var m1 = (n as MeshInstance3D).get_surface_override_material(1)
				dyed = m1 is BaseMaterial3D and (m1 as BaseMaterial3D).albedo_color.is_equal_approx(Color("e8553d"))
		_check(not CrO.not_used(g.look_sel, 21) and not CrO.not_used(g.look_sel, 22) and CrO.not_used([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], 21) and dyed,
			"clothes of several parts have a colour 2 and 3 in the creator (the football shirt's second part in red); one of one part has not")
		g.creator_tab = 1
		g.creator_row = 5
		g._refresh_creator()
		await _shot("creador_5_colores")
		# Aleatorio button visible on both Lustre and Pintas, randomising only the active tab
		g.creator_tab = 0
		g._refresh_creator()
		await _frames(4)
		var rand_vis_0: bool = g.hud.creator_rand.visible
		var before_pintas: Array = g.look_sel.duplicate()
		g.hud.creator_rand.pressed.emit()
		await _frames(4)
		var pintas_kept := true
		for opt: int in CrO.TABS[1]:
			if g.look_sel[opt] != before_pintas[opt]:
				pintas_kept = false
		g.creator_tab = 1
		g._refresh_creator()
		await _frames(4)
		var rand_vis_1: bool = g.hud.creator_rand.visible
		var before_lustre: Array = g.look_sel.duplicate()
		g.hud.creator_rand.pressed.emit()
		await _frames(4)
		var lustre_kept := true
		for opt: int in CrO.TABS[0]:
			if g.look_sel[opt] != before_lustre[opt]:
				lustre_kept = false
		_check(rand_vis_0 and rand_vis_1 and pintas_kept and lustre_kept,
			"Aleatorio button is shown on both Lustre and Pintas and only randomises the active tab")
		g._finish_creator()
		_check(g.caballete == null and (front == null or front.visible), "no easel after the creator, and the graffiti over the door stays where there is one")
		# organic non-periodic blinking: natural variable intervals, real closed state, and happy closed eyes (5) never blink
		var b_chara = Ch2.new()
		g.add_child(b_chara)
		b_chara.setup(CrO.look(CrO.defaults()))
		var b_times: Array[float] = []
		var was_closed := false
		var sim_t := 0.0
		for step in range(120 * 60):
			b_chara.anim(false, 1.0 / 60.0, 0.0, false)
			sim_t += 1.0 / 60.0
			var is_closed: bool = b_chara._eyes_closed != null and b_chara._eyes_closed.visible
			if is_closed and not was_closed:
				b_times.append(sim_t)
			was_closed = is_closed
		var min_gap := 999.0
		var max_gap := 0.0
		for k in range(1, b_times.size()):
			var gap: float = b_times[k] - b_times[k - 1]
			min_gap = minf(min_gap, gap)
			max_gap = maxf(max_gap, gap)
		var happy_sel: Array = CrO.defaults()
		happy_sel[5] = 5
		b_chara.set_look(CrO.look(happy_sel))
		var happy_no_blink: bool = b_chara._eyes_open == null and b_chara._eyes_closed == null
		b_chara.queue_free()
		_check(b_times.size() >= 15 and (max_gap - min_gap) >= 1.5 and happy_no_blink,
			"organic blinking fires non-periodically (%d blinks in 120s, gaps %.2f..%.2fs) and closed happy eyes stay closed" % [b_times.size(), min_gap, max_gap])
		print("CREADOR %s (%d failed)" % ["OK" if fails == fails0 else "FAILED", fails - fails0])
		get_tree().quit(1 if fails > fails0 else 0)
		return
	if OS.get_cmdline_user_args().has("--touch_ui"):      # creator scroll + direct row tap + D-pad + bubble tag pad + slide-to-lock gas
		var fails0 := fails
		var old_touch := Touch.on
		var k: float = float(get_window().size.y) / g.get_viewport().get_visible_rect().size.y
		var tap_ev := func(at: Vector2, down: bool, finger := 0) -> void:
			var ev := InputEventScreenTouch.new()
			ev.index = finger
			ev.position = at * k
			ev.pressed = down
			Input.parse_input_event(ev)
		var drag_ev := func(at: Vector2, finger := 0) -> void:
			var ev := InputEventScreenDrag.new()
			ev.index = finger
			ev.position = at * k
			Input.parse_input_event(ev)
		# 1. Creator scroll indicators, direct row taps and virtual D-pad
		g.menu.close()
		g.look_sel = load("res://scripts/creator.gd").defaults()
		g._start_creator()
		await _frames(6)
		var lustre_below: int = load("res://scripts/creator.gd").TABS[0].size() - g.hud.CREATOR_ROWS
		_check(g.hud._creator_more_up == 0 and g.hud._creator_more_dn == lustre_below and lustre_below >= 3 and g.hud.creator_more_dn.visible and g.hud.creator_more_dn.modulate.a > 0.5,
			"Lustre starts with 0 options above and %d below (%d rows shown at a time), showing the down scroll arrow" % [lustre_below, g.hud.CREATOR_ROWS])
		g.hud.creator_pick.emit("scroll_down")
		await _frames(2)
		_check(g._creator_first == 1 and g.hud._creator_more_up == 1 and g.hud._creator_more_dn == lustre_below - 1,
			"scroll_down moves the creator list and updates upper/lower counts (%d / %d / %d)" % [g._creator_first, g.hud._creator_more_up, g.hud._creator_more_dn])
		var row3_before: int = int(g.look_sel[Creator.TABS[0][g._creator_first + 2]])
		g.hud.creator_pick.emit("row_2")
		g.hud.creator_pick.emit("row_next_2")
		await _frames(2)
		var row3_after: int = int(g.look_sel[Creator.TABS[0][g._creator_first + 2]])
		_check(g.creator_row == g._creator_first + 3 and row3_after != row3_before,
			"direct tap selects a row and cycles its option (%d -> %d)" % [row3_before, row3_after])
		Touch._show(true)
		g._refresh_creator()
		await _frames(4)
		var row_before_dpad: int = g.creator_row
		var dpad_dn := Touch._dpad_centre() + Vector2(0.0, Touch.DPAD_ARM)
		tap_ev.call(dpad_dn, true, 1)
		await _frames(3)
		tap_ev.call(dpad_dn, false, 1)
		await _frames(2)
		_check(Touch._dpad_mode() and g.creator_row == row_before_dpad + 1,
			"virtual D-pad is active in the creator and moves selection (%d -> %d)" % [row_before_dpad, g.creator_row])
		g.hud.hide_creator()
		g.menu.open("main")
		await _frames(3)
		_check(Touch._dpad_mode(), "virtual D-pad is active in the pause/main menu")
		g.menu.close()
		# 2. Dialogue bubble top padding clears speaker tag
		g.phase = "free"
		g.hud.play_ui.visible = true
		g.hud.set_dlg_name("El pregonero", Color("d9643a"))
		g.hud.dlg_text.text = "Hoy en Madridejos paece un día tranquilo. De esos en que no pasa ná, y no pasa ná de verdad."
		g.hud.dlg_text.visible_characters = -1
		g.hud.dlg_slot.visible = true
		await _frames(4)
		var tag_bottom: float = g.hud.dlg_tag.position.y + g.hud.dlg_tag.size.y
		var text_top: float = g.hud.dlg_text.global_position.y
		_check(g.hud.dlg_top_pad.visible and tag_bottom <= text_top + 1.0,
			"dialogue top spacer prevents speaker tag (bottom %.1f) from overlapping first line (top %.1f)" % [tag_bottom, text_top])
		g.hud.dlg_slot.visible = false
		g.hud.set_dlg_name("")
		# 3. Slide-to-lock accelerator on Android while driving
		g.set_time(11.0)
		g.set_rain(false, 1e9)
		g._enter_car(g.paca_car)
		await _frames(6)
		Touch._context = ""
		Touch._context_tick()
		var gi := Touch._gas_idx()
		var gas_c: Vector2 = Touch._buttons[gi]["centre"] if gi >= 0 else Vector2.ZERO
		var lock_c := Touch._gas_lock_pos()
		var brake_c := Vector2.ZERO
		for b in Touch._buttons:
			if b["action"] == "back" and (b["node"] as TouchScreenButton).visible:
				brake_c = b["centre"]
		_check(gi >= 0 and lock_c != Vector2.ZERO and brake_c != Vector2.ZERO,
			"driving on touch exposes Acelerar, lock target above it, and Freno")
		tap_ev.call(gas_c, true, 2)
		await _frames(2)
		drag_ev.call(lock_c, 2)
		await _frames(2)
		tap_ev.call(lock_c, false, 2)
		await _frames(3)
		var locked_ok: bool = Touch.is_gas_locked() and Input.is_action_pressed("forward")
		var yaw0: float = g.cam_yaw
		tap_ev.call(Vector2(760.0, 260.0), true, 3)
		for step in range(4):
			drag_ev.call(Vector2(760.0 + (step + 1) * 25.0, 260.0), 3)
			await _frames(1)
		tap_ev.call(Vector2(860.0, 260.0), false, 3)
		await _frames(2)
		var cam_turned: float = absf(g.cam_yaw - yaw0)
		_check(locked_ok and cam_turned > 0.05,
			"sliding Acelerar up to padlock locks forward throttle while free right-half drag turns camera (yaw %.2f rad)" % cam_turned)
		# Re-tapping Acelerar unlocks
		tap_ev.call(gas_c, true, 2)
		await _frames(2)
		tap_ev.call(gas_c, false, 2)
		await _frames(2)
		var unlocked_tap: bool = not Touch.is_gas_locked() and not Input.is_action_pressed("forward")
		# Re-lock, then unlock via Brake
		tap_ev.call(gas_c, true, 2); await _frames(2); drag_ev.call(lock_c, 2); await _frames(2); tap_ev.call(lock_c, false, 2); await _frames(2)
		tap_ev.call(brake_c, true, 4); await _frames(2); tap_ev.call(brake_c, false, 4); await _frames(2)
		var unlocked_brake: bool = not Touch.is_gas_locked()
		# Re-lock, then unlock via crash impact
		tap_ev.call(gas_c, true, 2); await _frames(2); drag_ev.call(lock_c, 2); await _frames(2); tap_ev.call(lock_c, false, 2); await _frames(2)
		g._crash(g.in_car, 6.0)
		await _frames(2)
		var unlocked_crash: bool = not Touch.is_gas_locked() and not Input.is_action_pressed("forward")
		_check(unlocked_tap and unlocked_brake and unlocked_crash,
			"locked accelerator releases cleanly on re-tap (%s), brake (%s), and crash (%s)" % [unlocked_tap, unlocked_brake, unlocked_crash])
		g._exit_car()
		Touch._show(old_touch)
		print("TOUCH_UI %s (%d failed)" % ["OK" if fails == fails0 else "FAILED", fails - fails0])
		get_tree().quit(1 if fails > fails0 else 0)
		return
	if OS.get_cmdline_user_args().has("--creator"):       # the character creator: its two tabs, and the newer choices on a face
		shots = true
		g.menu.close()
		g.look_sel = load("res://scripts/creator.gd").defaults()
		g._start_creator()
		await _frames(40)
		await _shot("creator_1")
		g.creator_goto(26)                       # (the bottom of Lustre, past the panel's twelve rows: the list moves with the cursor)
		g._refresh_creator()
		await _frames(4)
		await _shot("creator_1_abajo")
		g.creator_goto(9)
		g._refresh_creator()
		g.look_sel[8] = 5; g.look_sel[19] = 2; g.look_sel[0] = 2; g.look_sel[1] = 5; g.look_sel[13] = 6; g.look_sel[4] = 1
		g._creator_input("tab")
		await _frames(12)
		await _shot("creator_2")
		g.look_sel[0] = 0; g.look_sel[19] = 1; g.look_sel[9] = 1; g.look_sel[8] = 0
		g._creator_input("down")
		await _frames(12)
		await _shot("creator_3")
		Controls.pad = true                      # the same with a pad in your hands
		Controls.device_changed.emit()
		await _frames(12)
		await _shot("creator_4_mando")
		Controls.pad = false
		Controls.device_changed.emit()
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--grua"):          # the tow truck as the full run has it: called from far off (add --traza for where it gets to)
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		for a in OS.get_cmdline_user_args():          # (--desde=x,z: the truck sets out from the corner nearest there)
			if a.begins_with("--desde="):
				var xz: PackedStringArray = a.substr(8).split(",")
				g.tow.force_from = Vector2(float(xz[0]), float(xz[1]))
		if OS.get_cmdline_user_args().has("--servicio"):    # (just the vehicles on a job running people over)
			await _duty_checks()
		else:
			await _tow_checks()
		print("GRUA %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--tow"):           # just the breakdown and the tow truck
		shots = true
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		await _tow_checks(true)
		print("TOW %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--titulo"):        # the title screen, as after the loading screen (add --shots, with --window; --brillo=N: Settings.BRIGHT[N])
		shots = OS.get_cmdline_user_args().has("--shots")
		for a2 in OS.get_cmdline_user_args():
			if String(a2).begins_with("--brillo="):
				Settings.data["bright"] = String(a2).trim_prefix("--brillo=").to_int()
				g.apply_graphics()
		await _titulo_checks(shots)
		print("TITULO %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--pausa"):         # just the pause: the car stops where it is, the sound waits, and both go on afterwards
		g.menu.close()
		g.phase = "free"
		g.hud.play_ui.visible = true
		await _frames(20)
		g._enter_car(g.paca_car)
		var pc = g.in_car
		Ambience.station = 1
		await _frames(30)
		pc.set_speed(Vector2(sin(pc.h), cos(pc.h)) * 6.0)
		var at0: Vector3 = pc.global_position
		g._open_pause()
		await _frames(20)
		var radio_waits: bool = Ambience._players.any(func(p): return p.stream_paused) and not Ambience._players.any(func(p): return p.playing and not p.stream_paused)
		_check(pc.global_position.distance_to(at0) < 0.2 and Sfx.held() and radio_waits, "paused: the car stays put (%.2f m), the engine and the radio wait" % pc.global_position.distance_to(at0))
		g._close_pause()
		await _frames(10)
		_check(pc.global_position.distance_to(at0) > 0.2 and not Sfx.held() and Ambience._players.any(func(p): return p.playing and not p.stream_paused), "resumed: the car rolls on (%.1f m) and the radio plays on" % pc.global_position.distance_to(at0))
		# a long pause, and the parked cars round about stay where they were (the user, 17 Nov 2026: the longer the pause,
		# the harder the cars flew afterwards; after a minute they all went into a wall)
		pc.set_speed(Vector2.ZERO)
		for k in range(4):                         # (some parked round about for certain, awake: not dozing)
			g._park_near(pc.p + Vector2(18.0 * (k + 1), 9.0 * k), 3.0, "edison", 0)
		await _frames(90)
		var parked: Array = g.cars.filter(func(c): return c != pc and not c.running and not c.freeze and c.p.distance_to(pc.p) < 120.0)
		var were: Array = parked.map(func(c): return c.global_position)
		g._open_pause()
		for i in range(60 * 70):                   # (seventy seconds of ticks)
			await get_tree().physics_frame
		g._close_pause()
		await _frames(30)
		var worst := 0.0
		var fastest := 0.0
		for i in range(parked.size()):
			if is_instance_valid(parked[i]):
				worst = maxf(worst, parked[i].global_position.distance_to(were[i]))
				fastest = maxf(fastest, parked[i].linear_velocity.length())
		_check(parked.size() > 0 and worst < 0.5 and fastest < 1.0, "after seventy seconds paused, the %d parked cars round about stay put (at most %.2f m, %.1f m/s)" % [parked.size(), worst, fastest])
		# the big map stops the world as the pause does, and is zoomed and moved about
		pc.set_speed(Vector2(sin(pc.h), cos(pc.h)) * 6.0)
		var at1: Vector3 = pc.global_position
		g._set_map(true)
		g._map_zoom(3.0)
		Input.action_press("right")
		await _frames(20)
		Input.action_release("right")
		var mm = g.hud.bigmap
		_check(g.map_open and pc.global_position.distance_to(at1) < 0.2 and Sfx.held() and is_equal_approx(mm.zoom, 3.0) and mm.pan.x > 10.0,
			"the big map stops the world (%.2f m), zooms in (x%.1f) and moves with the stick (%.0f m east)" % [pc.global_position.distance_to(at1), mm.zoom, mm.pan.x])
		g._set_map(false)
		await _frames(10)
		_check(not g.map_open and not Sfx.held() and pc.global_position.distance_to(at1) > 0.2, "closed, the world goes on")
		# developer mode: off unless switched on; then its page in the pause menu, and what it does
		var plain_pause: bool = not g._menu_page("pause")["items"].any(func(it): return it["text"] == Loc.t("m_dev"))
		Settings.data["dev"] = true
		var dev_in_pause: bool = g._menu_page("pause")["items"].any(func(it): return it["text"] == Loc.t("m_dev"))
		var cash: int = g.money
		g._dev_money()
		g._dev_heat()
		g.police.add_heat(50.0)
		var calm: bool = g.police.heat == 0.0
		g._dev_heat()
		g._dev_minigames()
		var all_games: bool = g.Missions.MINIGAMES.keys().all(func(id): return g.unlocked.has(id))
		var jumps: int = g._menu_page("dev_missions")["items"].size()
		g._dev_fps()
		await _frames(3)
		var fps_shown: bool = g.hud.fps_label.visible and g.hud.fps_label.text.ends_with("FPS")
		g._dev_fps()
		Settings.data["dev"] = false
		_check(plain_pause and dev_in_pause and g.money == cash + 10000 and calm and all_games and jumps >= 1 and fps_shown,
			"developer mode: not in the pause menu unless switched on; then money, no police, every minigame, the FPS and the page of jumps (%d missions to jump to)" % (jumps - 1))
		print("PAUSA %s (%d failed)" % ["OK" if fails == 0 else "FAILED", fails])
		get_tree().quit(1 if fails > 0 else 0)
		return
	if OS.get_cmdline_user_args().has("--conductores"):   # every make with you at the wheel, and its collision box drawn over it (--solo=kind)
		shots = true
		g.menu.close()
		g.phase = "selfshot"
		g.hud.play_ui.visible = false
		g.set_time(13.0)
		var street := _long_street()
		var su: Vector2 = street["u"]
		var sn := Vector2(-su.y, su.x)
		var base: Vector2 = street["p"]
		var only := ""
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--solo="):
				only = a.substr(7)
		for kind in CarS.SPECS.keys():
			if only != "" and kind != only:
				continue
			var c = CarS.new()
			g.add_child(c)
			c.setup(kind, 0, base, atan2(su.x, su.y))
			c.park()
			var lk: Dictionary = Creator.look(g.look_sel)
			lk["hat"] = "cap"                            # (the tallest you can be: in a cap)
			c.seat(lk)
			var ghost := Node3D.new()                   # the collision boxes, see-through (one for each piece of its shape)
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(1.0, 0.1, 0.6, 0.28)
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			var reach := AABB()
			for k in c.get_children():
				if k is CollisionShape3D:
					var piece := MeshInstance3D.new()
					if k.shape is BoxShape3D:
						var bm := BoxMesh.new()
						bm.size = k.shape.size
						piece.mesh = bm
					else:                                     # (a shape of its own: its edges)
						piece.mesh = k.shape.get_debug_mesh()
					piece.position = k.position
					piece.material_override = gm
					ghost.add_child(piece)
					var bb: AABB = piece.mesh.get_aabb()
					bb.position += k.position
					reach = bb if reach.size == Vector3.ZERO else reach.merge(bb)
			c.add_child(ghost)
			await _frames(20)
			var L: float = c.spec["len"]
			for v in [["lado", sn * 6.5 + su * 0.0, 1.3, 0.0, 0.9], ["tres_cuartos", sn * 4.2 + su * (L * 0.9), 1.9, 0.0, 0.9], ["arriba", sn * 0.01 + su * 0.0, 9.0, 0.0, 0.0], ["dentro", sn * 2.2 + su * 0.4, 1.6, -0.2, 1.1], ["detras", -su * (L / 2.0 + 4.6), 2.5, 1.0, 1.0]]:
				ghost.visible = v[0] == "arriba" or v[0] == "tres_cuartos"
				g.cam.position = MapData.at(base + v[1], v[2])
				g.cam.look_at(MapData.at(base + su * v[3], v[4]), Vector3.UP if v[0] != "arriba" else Vector3(su.x, 0, su.y))
				await _frames(4)
				await _shot("coche_%s_%s" % [kind, v[0]])
			print("coche %s: collision %s in %d pieces, model %s, rider %s" % [kind, str(reach.size), ghost.get_child_count(), str(c.model.get_meta("size") if c.model != null else "-"), str(c.model.get_meta("rider") if c.model != null else "-")])
			c.queue_free()
			await _frames(4)
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--garage"):        # just the new models: cars in a row, a trailer, a row of neighbours, the creator
		shots = true
		g.menu.close()
		g.phase = "selfshot"
		g.hud.play_ui.visible = false
		g.set_time(13.0)
		var street := _long_street()
		var su: Vector2 = street["u"]
		var sn := Vector2(-su.y, su.x)
		var base: Vector2 = street["p"]
		var row := ["tractor", "yondir", "edison", "julietta", "z15", "panda", "grua"]
		var parked: Array = []
		for i in range(row.size()):
			var c = CarS.new()
			g.add_child(c)
			c.setup(row[i], [0, 0, 0x1f1f24, 0xd42027, 0xc9ced3, 0xef7f1a, 0][i], base + su * (i * 6.2 - 15.0), atan2(sn.x, sn.y))
			c.park()
			parked.append(c)
		await _frames(30)
		for v in [["all", 2.0, 17.0, 5.5, 0.0, 0.0, 1.0], ["tractors", -11.5, 8.5, 2.6, -12.0, 0.0, 1.5], ["hebro", -18.5, 5.0, 2.4, -15.0, 0.0, 1.3], ["yondir_back", -5.0, -6.5, 3.0, -8.8, 0.0, 1.6], ["edison", 1.0, 6.5, 1.9, -2.6, 0.0, 0.9], ["julietta", 8.0, 6.0, 1.8, 3.6, 0.0, 0.8], ["julietta_back", 0.5, -5.5, 2.4, 3.6, 0.0, 0.8], ["grua", 27.0, 8.0, 2.6, 22.2, 0.0, 1.3], ["grua_back", 17.0, -7.5, 3.0, 22.2, 0.0, 1.4]]:
			var from: Vector2 = base + su * v[1] + sn * v[2]
			var at: Vector2 = base + su * v[4] + sn * v[5]
			g.cam.position = MapData.at(from, v[3])
			g.cam.look_at(MapData.at(at, v[6]))
			await _shot("garage_" + v[0])
		for c in parked:                                  # start them all: smoke
			c.drive(1.0, 0.0, true, true, 0.016)
		await _frames(26)
		g.cam.position = MapData.at(base + su * 2.0 + sn * 15.0, 5.0)
		g.cam.look_at(MapData.at(base, 1.5))
		await _shot("garage_smoke")
		for c in parked:
			c.queue_free()
		var tr: Dictionary = g.props.ramps[0]
		var tf := Vector2(sin(tr["h"]), cos(tr["h"]))
		var tfrom: Vector2 = tr["p"] - tf * 9.0 + Vector2(-tf.y, tf.x) * 7.0
		g.cam.position = MapData.at(tfrom, 3.2)
		g.cam.look_at(MapData.at(tr["p"], 0.8))
		await _shot("garage_trailer")
		var folk: Array = []
		for i in range(20):
			var n = g.spawn_neighbour(base + su * ((i % 10) * 1.25 - 5.6) + sn * (3.0 - (i / 10) * 1.6), true)
			n.h = atan2(sn.x, sn.y)
			n.sync()
			folk.append(n)
		await _frames(5)
		for v in [["folk", 0.0, 10.5, 2.3], ["folk_left", -3.0, 7.6, 1.7], ["folk_right", 3.0, 7.6, 1.7]]:
			var from: Vector2 = base + su * v[1] + sn * v[2]
			g.cam.position = MapData.at(from, v[3])
			g.cam.look_at(MapData.at(base + su * v[1] + sn * 2.4, 1.0))
			await _shot("garage_" + v[0])
		print("draw calls: ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "  objects: ", Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--filtros"):       # the screen filter against none (the user, 23 Nov 2026: "Comparame los tres"; all three kept in the options): two views, day and night, with what the GPU takes
		shots = true
		g.menu.close()
		g.phase = "selfshot"
		g.hud.play_ui.visible = true                     # (the HUD is left on: it stays sharp under the filter)
		var fhall: Dictionary = _hall()
		var fhm := Vector2(fhall["m"][0], fhall["m"][1])
		var fhu := Vector2(fhall["u"][0], fhall["u"][1])
		var fhn := Vector2(-fhu.y, fhu.x)
		var fst: Vector2 = g.places["home"]["p"]
		var fsu: Vector2 = g.places["home"]["u"]
		var rid: RID = get_viewport().get_viewport_rid()
		RenderingServer.viewport_set_measure_render_time(rid, true)
		var was_f = Settings.data.get("filtro", 0)
		var gpu := {}
		for hour in [13.0, 21.6]:
			g.set_time(hour)
			for view in [["plaza", fhm + fhn * 34.0 + fhu * 4.0, 13.0, fhm, 5.0], ["calle", fst - fsu * 24.0 + Vector2(-fsu.y, fsu.x) * 1.5, 2.4, fst + fsu * 6.0, 2.2]]:
				var from: Vector2 = view[1]
				var at: Vector2 = view[3]
				g.player.p = at
				g.player.sync()
				for m in range(4):                       # (the three are kept in the options, for the user to try: 23 Nov 2026)
					Settings.data["filtro"] = m
					g.apply_graphics()
					g.cam.position = MapData.at(from, view[2])
					g.cam.look_at(MapData.at(at, view[4]))
					g.sky_fx.tick(0.016, g.cam.global_position, at)
					g.lights._t = 0.0
					g.lights.tick(0.016, at)
					await _frames(20)
					var ms := 0.0
					for k in range(60):
						await get_tree().process_frame
						g.cam.position = MapData.at(from, view[2])
						g.cam.look_at(MapData.at(at, view[4]))
						ms += RenderingServer.viewport_get_measured_render_time_gpu(rid)
					var key := "%s_%s_%d" % [view[0], "dia" if hour < 20.0 else "noche", m]
					gpu[key] = ms / 60.0
					await _shot("filtro_" + key)
		for key in gpu.keys():
			print("  GPU %-16s %6.2f ms" % [key, gpu[key]])
		# the HUD with words on it (a line of talk, a toast), under each filter
		g.set_time(13.0)
		var hv_from: Vector2 = fst - fsu * 24.0 + Vector2(-fsu.y, fsu.x) * 1.5
		var hv_at: Vector2 = fst + fsu * 6.0
		g.player.p = hv_at
		g.player.sync()
		var hv_voice: String = String(g.manuela.n.voice) if g.get("manuela") != null and g.manuela.n != null else ""
		for m in range(4):
			Settings.data["filtro"] = m
			g.apply_graphics()
			g.say("Manuela Moreno", ["¡Pisa con cuidao, que mañana hay más pisaofertas!"], hv_voice)
			g.hud.toast("Filtro: " + String(Loc.t("s_filtro_v")[m]), 30.0)
			g.hud.dlg_text.visible_characters = -1      # (the line typed out at once: the typing waits for play)
			for k in range(40):
				await get_tree().process_frame
				g.cam.position = MapData.at(hv_from, 2.4)
				g.cam.look_at(MapData.at(hv_at, 2.2))
			await _shot("filtro_hud_%d" % m)
			await _skip_dialog(false)
		# the HUD under the filter while you play, its words over it; in the menu, all back as it was
		var ffail := 0
		var words: Array = g.hud.root.find_children("*", "Label", true, false).filter(func(l): return l.is_visible_in_tree())
		Settings.data["filtro"] = 3
		g.apply_graphics()
		await _frames(3)
		var lifted: int = words.filter(func(l): return l.z_index == g.filtros.WORDS_Z and not l.z_as_relative).size()
		var in_play: bool = g.filtros.over_on and g.filtros._over.visible and lifted == words.size() and words.size() > 0
		g.menu.open("graphics")
		await _frames(3)
		var back: int = words.filter(func(l): return l.z_index == 0 and l.z_as_relative).size()
		var in_menu: bool = not g.filtros.over_on and not g.filtros._over.visible and back == words.size()
		g.menu.close()
		Settings.data["filtro"] = 0
		g.apply_graphics()
		await _frames(3)
		var off_ok: bool = not g.filtros.over_on and not g.filtros._over.visible
		if not (in_play and in_menu and off_ok):
			ffail += 1
		print("  %s  the HUD under the filter while you play (%d of %d words lifted over it), nothing of it in the menu (%d back), none with the filter off" % ["ok  " if in_play and in_menu and off_ok else "FAIL", lifted, words.size(), back])
		Settings.data["filtro"] = was_f
		g.apply_graphics()
		print("FILTROS %s (%d failed)  %d pictures" % ["OK" if ffail == 0 else "FAILED", ffail, gpu.size()])
		get_tree().quit(0)
		return
	if OS.get_cmdline_user_args().has("--lights"):        # the sky and the lamps through the day: three views at each hour, then quit
		shots = true
		g.menu.close()
		g.phase = "selfshot"
		g.hud.play_ui.visible = false
		var hall: Dictionary = _hall()
		var hm := Vector2(hall["m"][0], hall["m"][1])
		var hu := Vector2(hall["u"][0], hall["u"][1])
		var hn := Vector2(-hu.y, hu.x)
		var st: Vector2 = g.places["home"]["p"]
		var su2: Vector2 = g.places["home"]["u"]
		var lit_car = CarS.new()
		g.add_child(lit_car)
		lit_car.setup("z15", 0, st - su2 * 14.0, atan2(su2.x, su2.y))
		g.traffic.list.append({"car": lit_car, "a": 0, "b": 0, "wait": 0.0, "honk": 0.0, "lat": 1.0, "stuck": 0.0, "rev": 0.0, "rs": 1.0, "tries": 0})
		for hour in [9.5, 13.0, 19.6, 20.8, 21.6, 23.5]:
			g.set_time(hour)
			for view in [["sky", hm + hn * 60.0 + hu * 10.0, 6.0, hm + hn * 10.0, 34.0], ["plaza", hm + hn * 34.0 + hu * 4.0, 13.0, hm, 5.0], ["street", st - su2 * 24.0 + Vector2(-su2.y, su2.x) * 1.5, 2.4, st + su2 * 6.0, 2.2]]:
				var from: Vector2 = view[1]
				var at: Vector2 = view[3]
				g.cam.position = MapData.at(from, view[2])
				g.cam.look_at(MapData.at(at, view[4]))
				g.player.p = at                                  # (the lights and the birds keep to wherever you are)
				g.sky_fx.tick(0.016, g.cam.global_position, at)
				g.lights._t = 0.0
				g.lights.tick(0.016, at)
				await _shot("light_%04.1f_%s" % [hour, view[0]])
		print("lanterns: ", g.lights.spots.size(), "  draw calls: ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		get_tree().quit(0)
		return
	await _frames(5)
	await _frames(5)
	await _frames(5)
	await _frames(30)
	await _frames(10)
	await _frames(120)
	await _frames(50)
	await _frames(60)
	await _frames(90)
	await _frames(30)
	await _frames(20)
	await _frames(30)
	# the town moves on its own: neighbours driving, and neighbours on foot along the pavements
	await _frames(300)
	await _frames(10)
	await _frames(40)
	await _frames(20)
	await _frames(10)
	await _frames(150)
	await _frames(40)
	await _frames(5)
	await _frames(10)
	await _frames(5)
	await _frames(8)
	await _frames(10)
	await _frames(8)
	await _frames(40)
	await _frames(12)
	await _frames(260)
	await _frames(5)
	await _frames(260)
	await _frames(150)
	await _frames(45)
	await _frames(30)
	await _frames(10)
	await _frames(40)
	await _frames(4)
	await _frames(6)
	await _frames(40)
	await _frames(30)
	await _frames(10)
	await _frames(60)
	await _frames(30)
	await _frames(115)
	await _frames(6)
	await _frames(115)
	await _frames(110)
	await _frames(40)
	await _frames(40)
	await _frames(110)
	await _frames(10)
	await _frames(100)
	await _frames(40)
	await _frames(340)
	await _frames(10)
	await _frames(5)
	await _frames(5)
	await _frames(10)
	await _frames(110)
	await _frames(60)
	await _frames(5)
	await _frames(150)
	await _frames(30)
	await _frames(20)
	await _frames(30)
	print("SELFTEST: no such mode in this build (see PROJECT_STATE.md for the ones retired)")
	get_tree().quit(1)

## the middle of the town as a frame {m, u}: the town hall the map has, the middle of its streets if it has none
func _hall() -> Dictionary:
	var at: Vector2 = MapData.town_centre
	var halls: Array = MapData.pois_of("townhall")
	if not halls.is_empty():
		at = halls[0]
	return {"m": [at.x, at.y], "u": [1.0, 0.0]}


## Local split screen with player 2 some 400 m from player 1 (the review of 0.4.0, 5 Dec 2026): the neighbours by
## player 2 are shown and moved properly, not whisked off; the parked cars there are awake; what player 2's camera has
## in front of it counts as seen; and the traffic lives round player 2 too. Alone, none of it costs anything.
func _coop_lejos_checks() -> void:
	_check(g.others.is_empty() and g.other_cams.is_empty(), "alone, there is nobody else to keep the town alive for (%d spots, %d cameras)" % [g.others.size(), g.other_cams.size()])
	g.coop_mgr.split_players = 2
	g._coop_start_split([99, 0])
	await _frames(30)
	_check(g.coop and g.coop_local.active and g.coop_local.p2 != null, "split screen started with two players")
	if not (g.coop and g.coop_local.active and g.coop_local.p2 != null):
		return
	var start_gap: float = g.coop_local.p2.p.distance_to(g.player.p)
	var start_kerb: float = MapData.road_edge_dist(g.coop_local.p2.p)
	_check(start_gap > 6.0 and start_gap < 14.0 and start_kerb < 4.0, "player 2 starts on another spot of the street, not on top of player 1 (%.1f m from them, %.1f m from the kerb)" % [start_gap, start_kerb])
	var p1: Vector2 = g.player.p
	# a neighbour pottering about some 350-550 m off, and player 2 put by them
	var who = null
	for n in g.npcs:
		if n.id == "" and not n.walker and not n.away and n.aparte == null and n.beat.is_empty():
			var d: float = n.p.distance_to(p1)
			if d > 350.0 and d < 550.0 and (who == null or absf(d - 420.0) < absf(who.p.distance_to(p1) - 420.0)):
				who = n
	_check(who != null, "a neighbour 350-550 m from player 1 to stand player 2 by")
	if who == null:
		return
	var p2 = g.coop_local.p2
	p2.p = g._pavement(who.p + Vector2(4.0, 0.0))
	p2.sync()
	p2.reset_physics_interpolation()
	await _frames(20)
	g._refresh_others()
	_check(g.others.size() == 1 and (g.others[0] as Vector2).distance_to(p2.p) < 1.0 and g.other_cams.size() >= 2, "player 2 counts: %d spots (%.0f m from player 1), %d cameras" % [g.others.size(), p2.p.distance_to(p1), g.other_cams.size()])
	# walkers near player 2 now: none of them whisked off in the next seconds
	var near_w := {}
	for n in g.npcs:
		if n.walker and not n.away and n.p.distance_to(p2.p) < 150.0:
			near_w[n] = n.p
	var jumped := 0
	var last := near_w.duplicate()
	for _k in range(240):
		await _frames(1)
		for n in near_w:
			if is_instance_valid(n) and (n.p as Vector2).distance_to(last[n]) > 15.0:
				jumped += 1
			last[n] = n.p
	_check(who.visible and not who.far_skip, "the neighbour by player 2 is shown and moved every tick (visible %s, quarter steps %s, %.0f m from player 1)" % [who.visible, who.far_skip, who.p.distance_to(p1)])
	var shown := 0
	var near_all := 0
	for n in g.npcs:
		if not n.away and n.p.distance_to(p2.p) < 40.0:
			near_all += 1
			if n.visible and not n.far_skip:
				shown += 1
	_check(near_all == 0 or shown == near_all, "every neighbour within 40 m of player 2 is shown and moved properly (%d of %d)" % [shown, near_all])
	_check(jumped == 0, "nobody strolling near player 2 is whisked off to player 1 (%d jumps of over 15 m among %d walkers)" % [jumped, near_w.size()])
	var cars_near := 0
	var awake := 0
	for c in g.cars:
		if is_instance_valid(c) and c.visible and c.p.distance_to(p2.p) < 45.0:
			cars_near += 1
			if not c.dozing:
				awake += 1
	_check(cars_near == awake, "the parked cars by player 2 are awake (%d of %d)" % [awake, cars_near])
	var cam2: Camera3D = g.coop_local.slots[0].get("cam")
	var seen_at := -1.0                         # (the nearest of a few spots straight ahead not behind a wall)
	if cam2 != null:
		var f: Vector3 = -cam2.global_transform.basis.z
		for dd in [3.0, 5.0, 7.0, 10.0, 14.0]:
			if g.sees(Vector2(cam2.global_position.x, cam2.global_position.z) + Vector2(f.x, f.z).normalized() * dd):
				seen_at = dd
				break
	_check(seen_at > 0.0, "what player 2's camera has in front of it counts as seen (%.0f m ahead)" % seen_at)
	# the traffic: driven round player 2 too (cars come round either player and go when far from both), and player 2
	# on foot is someone the cars brake for
	var tr_near := 0
	var tr_new := 0
	var seen_cars := {}
	for e in g.traffic.list:
		seen_cars[e["car"]] = true
	for _k in range(20):
		await _frames(60)
		for e in g.traffic.list:
			if not seen_cars.has(e["car"]):
				seen_cars[e["car"]] = true
				if is_instance_valid(e["car"]) and (e["car"].p as Vector2).distance_to(p2.p) < (e["car"].p as Vector2).distance_to(g.player.p):
					tr_new += 1
	for e in g.traffic.list:
		if is_instance_valid(e["car"]) and (e["car"].p as Vector2).distance_to(p2.p) < 230.0:
			tr_near += 1
	_check(tr_near > 0 and tr_new > 0, "the traffic lives round player 2 too: %d of %d cars within 230 m of them, %d new ones came nearer them than player 1" % [tr_near, g.traffic.list.size(), tr_new])
	var braked_for := false
	g.traffic._gather(g.player.p)               # (gathered only on a tick a car is driven off its rails: here, at once)
	for o in g.traffic._obs:
		if o[3] == g.traffic.PERSON and o[4] == p2:
			braked_for = true
	_check(braked_for, "player 2 on foot is among what the cars look out for")
	g._quit_to_menu()
	await _frames(6)
	g._refresh_others()
	_check(g.others.is_empty() and g.other_cams.is_empty(), "back alone: the list is empty again")

## The co-op (the original's --coop-net, without what Madridejos unlocked, the chess and the races): its menus, the
## creator after the kind of room, the lobby of the split screen, a room by direct connection with a pretend guest over
## a real WebSocket (position, quick chat, co-pilot, a vehicle of theirs), the knock-down, and split screen for 2 and 4.
func _coop_checks() -> void:
	print("-- coop checks --")
	g.menu.open("main")
	await _frames(4)
	var main_page: Dictionary = g._menu_page("main")
	var has_coop_btn := false
	for it in main_page.get("items", []):
		if String(it.get("text", "")) == Loc.t("menu_coop"):
			has_coop_btn = true
			break
	_check(has_coop_btn, "coop: main menu has Modo Cooperativo")
	g.menu.open("coop")
	await _frames(2)
	_check(g.menu.page == "coop", "coop: coop menu page opens")
	g.menu.open("coop_host")
	await _frames(2)
	_check(g.menu.page == "coop_host", "coop: coop_host page opens")
	g.menu.open("coop_join")
	await _frames(2)
	_check(g.menu.page == "coop_join", "coop: coop_join page opens")
	# what the menu offers: a room over the internet only with a relay to open it on (none of this game's own:
	# coop_net.gd DEFAULT_RELAY_URL); the local network, a direct address and the split screen always
	var texts := func(page: String) -> Array:
		return (g._menu_page(page)["items"] as Array).map(func(it): return String(it.get("text", "")))
	var relay_was: String = g.coop_mgr.relay_url
	g.coop_mgr.relay_url = ""
	var bare_host: Array = texts.call("coop_host")
	var bare_join: Array = texts.call("coop_join")
	g.coop_mgr.relay_url = "wss://ejemplo.invalid"
	var relay_host: Array = texts.call("coop_host")
	var relay_join: Array = texts.call("coop_join")
	g.coop_mgr.relay_url = relay_was
	_check(not bare_host.has(Loc.t("coop_host_relay")) and not bare_join.has(Loc.t("coop_join_code")) and bare_host.has(Loc.t("coop_host_lan")) and bare_join.has(Loc.t("coop_join_lan"))
		and relay_host.has(Loc.t("coop_host_relay")) and relay_join.has(Loc.t("coop_join_code")) and relay_host.has(Loc.t("coop_host_lan")),
		"coop: without a relay the menu offers no room over the internet, only the local network (%s | %s); with one typed in, both (%s)" % [bare_host, bare_join, relay_host])
	_check(texts.call("coop").has(Loc.t("coop_split_btn")) and texts.call("coop_lan").has(Loc.t("coop_direct_ip")), "coop: the split screen and a direct address are always on offer")
	g.menu.open("coop_settings")
	await _frames(2)
	_check(g.menu.page == "coop_settings", "coop: coop_settings page opens")
	g.coop_mgr.relay_url = "wss://ejemplo.invalid"
	g._coop_reset_relay()
	await _frames(1)
	_check(g.coop_mgr.relay_url == g.CoopNetS.DEFAULT_RELAY_URL, "coop: relay reset restores DEFAULT_RELAY_URL")
	g.menu.open("coop_split")
	await _frames(2)
	_check(g.menu.page == "coop_split", "coop: coop_split page opens")
	g.menu.open("coop_char_p2")
	await _frames(2)
	_check(g.menu.page == "coop_char_p2", "coop: coop_char_p2 page opens")
	g.menu.open("coop_cfg")
	await _frames(2)
	_check(g.menu.page == "coop_cfg", "coop: coop_cfg page opens")

	# Creator AFTER room-type selection + title overlay suppression + desktop creator check
	var was_touch := Touch.on
	if was_touch:
		Touch._show(false)
	g.coop_mgr.profile_customized = true
	g._coop_enter_create()
	await _frames(2)
	_check(g.menu.visible and g.menu.page == "coop_host" and g.phase != "creator", "coop: Create opens room-type menu BEFORE creator")
	g._coop_host_lan_flow()
	await _frames(3)
	_check(g._coop_editing_char and g._coop_after_char == "__host_lan__" and g.phase == "creator" and g._title_seq_tw == null and g.hud.title_name.modulate.a < 0.01 and g.hud.title_press.modulate.a < 0.01, "coop: picking host room type launches creator without intro title overlay")
	var r0: Dictionary = g.hud.creator_rows[0]
	var mf_ok: bool = (r0["btn_prev"] as Button).mouse_filter == Control.MOUSE_FILTER_STOP and (r0["btn_next"] as Button).mouse_filter == Control.MOUSE_FILTER_STOP and (r0["btn_row"] as Button).mouse_filter == Control.MOUSE_FILTER_STOP and (r0["btn_val"] as Button).mouse_filter == Control.MOUSE_FILTER_STOP and (g.hud.creator_tab_boxes[1][2] as Button).mouse_filter == Control.MOUSE_FILTER_STOP
	_check(mf_ok, "creator: desktop rows, arrows, value, and tab buttons accept mouse clicks")
	var hair_opt: int = Creator.TABS[0][g.creator_row - 1]
	var hair0: int = int(g.look_sel[hair_opt])
	var ev_d := InputEventKey.new()
	ev_d.physical_keycode = Controls.keys["right"]
	ev_d.pressed = true
	g._unhandled_input(ev_d)
	await _frames(1)
	var hair_after_d: int = int(g.look_sel[hair_opt])
	g.hud.creator_pick.emit("row_val_4")
	await _frames(1)
	var opt4: int = Creator.TABS[0][4]
	var ev_pad_r := InputEventJoypadButton.new()
	ev_pad_r.button_index = JOY_BUTTON_DPAD_RIGHT
	ev_pad_r.pressed = true
	ev_pad_r.device = 0
	g._unhandled_input(ev_pad_r)
	await _frames(1)
	_check(hair_after_d != hair0 and g.creator_row == 5 and int(g.look_sel[opt4]) != Creator.defaults()[opt4], "creator: keyboard D, mouse value click, and gamepad D-pad all modify look_sel")
	g._coop_cancel_creator()
	await _frames(4)
	_check(g.phase == "title" and g.menu.visible and g.menu.page == "coop_host" and g._title_seq_tw == null and g.hud.title_name.modulate.a < 0.01 and g.hud.title_press.modulate.a < 0.01, "coop: canceling creator returns to coop_host with intro title hidden")

	g._coop_enter_join()
	await _frames(2)
	_check(g.menu.visible and g.menu.page == "coop_join" and g.phase != "creator", "coop: Join opens join menu BEFORE creator")
	g._coop_join_direct("127.0.0.1")
	await _frames(2)
	_check(g._coop_editing_char and g._coop_after_char == "__join_direct__" and g.phase == "creator", "coop: selecting LAN/IP opens character creator")
	g._coop_cancel_creator()
	await _frames(3)
	_check(g.phase == "title" and g.menu.visible and g.menu.page == "coop_lan" and g.hud.title_name.modulate.a < 0.01, "coop: canceling join creator returns to coop_lan cleanly")
	if was_touch:
		Touch._show(true)

	# Local lobby press-any-button-to-join & TV scale check
	Controls.last_input_dev = 99
	g.menu.open("coop")
	await _frames(2)
	g._coop_open_local_lobby()
	await _frames(3)
	_check(g.coop_lobby != null and g.coop_lobby.active and g.coop_lobby.joined_devs == [99], "coop lobby: opens with P1 on triggering device (kb=99)")
	_check(g.coop_lobby.size.x >= 1000.0 and g.coop_lobby._center.scale.x >= 0.95, "coop lobby: full-rect backdrop and large TV scale (%.1f, scale=%.2f)" % [g.coop_lobby.size.x, g.coop_lobby._center.scale.x])
	_check(g.coop_lobby.try_join_device(0) and g.coop_lobby.try_join_device(1) and g.coop_lobby.leave_device(1), "coop lobby: extra controllers join and leave cleanly")
	g.coop_lobby.start_match()
	await _frames(2)
	_check(not g.coop_lobby.active and g._coop_editing_char and g._coop_after_char == "__split_launch__" and g._coop_split_total == 2 and g._coop_split_devs == [99, 0] and g.phase == "creator", "coop lobby: starting launches J1..J2 creator chain with bound devices")
	g._coop_editing_char = false
	g._coop_split_total = 0
	g._coop_split_devs = []
	g._coop_after_char = ""
	g._coop_pending_arg = ""
	g.hud.hide_creator()
	g._hide_easel()
	g._coop_return_to_menu("coop")
	await _frames(2)

	var port: int = g.coop_mgr.host_direct(0, g._coop_start_world)
	_check(port > 0, "coop: host_direct binds port (%d)" % port)
	await _frames(10)
	_check(g.coop and g.chavisca and not g.hud.bare and g.hud.title_name.modulate.a < 0.01 and g.hud.title_press.modulate.a < 0.01, "coop: flags active, HUD shows minimap/clock, intro title hidden")
	_check(g.coop_mgr.connected and g.coop_mgr.is_host, "coop: host connected")
	_check(g.coop_mgr.room_code != "" and g.hud.obj_text.text.contains(g.coop_mgr.room_code), "coop: mission tracker shows room code")

	# Room settings check
	_check(g.police_off(), "coop: police initially off")
	var cfg_on: Dictionary = g.coop_mgr.cfg.duplicate()
	cfg_on["police"] = true
	cfg_on["rain"] = true
	cfg_on["friendly_fire"] = true
	g.coop_mgr.apply_cfg(cfg_on, false)
	await _frames(4)
	_check(not g.police_off(), "coop: police toggled on via room settings")
	_check(g.raining, "coop: rain toggled on via room settings")
	cfg_on["police"] = false
	cfg_on["rain"] = false
	g.coop_mgr.apply_cfg(cfg_on, false)
	await _frames(4)

	# Non-blocking pause check
	var clk_before: float = g.clock
	g._open_pause()
	await _frames(10)
	_check(g.paused and not CarS.held and g.clock > clk_before, "coop: pause does not freeze physics/world")
	g._close_pause()
	await _frames(4)

	# Real WebSocket loopback client check
	var ws := WebSocketPeer.new()
	var err := ws.connect_to_url("ws://127.0.0.1:%d" % port)
	_check(err == OK, "coop: loopback WebSocket client connects")
	var joined_ok := false
	var sent_hello := false
	for _i in range(90):
		ws.poll()
		if ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
			if not sent_hello:
				sent_hello = true
				ws.send_text(JSON.stringify({"t": "join", "code": "DIRECT", "ver": "test", "name": "PacoTest", "look": g.coop_mgr.my_look()}))
			while ws.get_available_packet_count() > 0:
				var pkt = JSON.parse_string(ws.get_packet().get_string_from_utf8())
				if pkt is Dictionary and String(pkt.get("t", "")) == "joined":
					joined_ok = true
		if joined_ok and g.coop_mgr.peers.size() == 1:
			break
		await _frames(2)
	_check(joined_ok and g.coop_mgr.peers.size() == 1, "coop: WebSocket handshake and peer avatar created")

	if g.coop_mgr.peers.has(2):
		ws.send_text(JSON.stringify({"t": "msg", "to": 0, "ev": "state", "d": {
			"p": [12.0, -8.0], "y": 0.0, "h": 1.2, "spd": 5.0, "mv": true, "car": "", "seat": -1, "set": ""
		}}))
		ws.send_text(JSON.stringify({"t": "msg", "to": 0, "ev": "chat", "d": {"txt": "¡Enga!"}}))
		for _i in range(25):
			ws.poll()
			if (g.coop_mgr.peers[2]["target_p"] as Vector2).distance_to(Vector2(12.0, -8.0)) < 0.1:
				break
			await _frames(2)
		_check((g.coop_mgr.peers[2]["target_p"] as Vector2).distance_to(Vector2(12.0, -8.0)) < 0.1, "coop: peer position synced over WebSocket")
		# a quick-chat line comes as its key, and this game says it in its own language (Worldbuilding, 5 Dec 2026)
		ws.send_text(JSON.stringify({"t": "msg", "to": 0, "ev": "chat", "d": {"k": "coop_chat_2"}}))
		var said := false
		for _i in range(25):
			ws.poll()
			var lb = g.coop_mgr.peers[2].get("label")
			if lb != null and is_instance_valid(lb) and String(lb.text).contains(String(Loc.t("coop_chat_2"))):
				said = true
				break
			await _frames(2)
		_check(said, "coop: a quick-chat line comes as its key and is said in this game's language (%s)" % Loc.t("coop_chat_2"))

		# Co-pilot test on car c_0
		var c0 = g.coop_mgr.car_by_id.get("c_0")
		if c0 != null:
			var cp3: Vector3 = c0.global_position
			ws.send_text(JSON.stringify({"t": "msg", "to": 0, "ev": "state", "d": {
				"p": [c0.p.x, c0.p.y], "y": 0.0, "h": c0.h, "spd": 0.0, "mv": false, "car": "c_0", "seat": 0, "set": "",
				"car_tf": [cp3.x, cp3.y, cp3.z, c0.global_rotation.x, c0.global_rotation.y, c0.global_rotation.z, 0.0, 0.0, false, false]
			}}))
			for _i in range(25):
				ws.poll()
				if g.coop_mgr.car_has_remote_driver(c0):
					break
				await _frames(2)
			_check(g.coop_mgr.car_has_remote_driver(c0), "coop: remote driver recognized on car c_0")
			_check(g.coop_mgr.enter_passenger(c0) and g.coop_mgr.riding_as_passenger == c0, "coop: local player enters as co-pilot")
			g.coop_mgr.exit_passenger()
			_check(g.coop_mgr.riding_as_passenger == null, "coop: local player exits co-pilot cleanly")
			# Release c_0 from peer 2
			ws.send_text(JSON.stringify({"t": "msg", "to": 0, "ev": "state", "d": {
				"p": [12.0, -8.0], "y": 0.0, "h": 0.0, "spd": 0.0, "mv": false, "car": "", "seat": -1, "set": ""
			}}))
			await _frames(10)

		# Dynamic remote vehicle sync test (e.g. random car / tractor / traffic)
		var dp: Vector2 = MapData.nearest_road(Vector2(18.0, -12.0))["p"]
		var dy: float = MapData.height(dp)
		ws.send_text(JSON.stringify({"t": "msg", "to": 0, "ev": "state", "d": {
			"p": [dp.x, dp.y], "y": 0.0, "h": 0.5, "spd": 4.0, "mv": false, "car": "dyn_2_99", "seat": 0, "set": "",
			"car_kind": "tractor", "car_paint": 0x3f8fd0,
			"car_tf": [dp.x, dy, dp.y, 0.0, 0.5, 0.0, 0.0, 0.0, false, false]
		}}))
		var dyn_c = null
		for _i in range(25):
			ws.poll()
			dyn_c = g.coop_mgr.car_by_id.get("dyn_2_99")
			if dyn_c != null and is_instance_valid(dyn_c):
				break
			await _frames(2)
		_check(dyn_c != null and is_instance_valid(dyn_c) and dyn_c.kind == "tractor" and g.coop_mgr.car_has_remote_driver(dyn_c), "coop: dynamic remote vehicle synced and spawned locally")
		ws.send_text(JSON.stringify({"t": "msg", "to": 0, "ev": "state", "d": {
			"p": [12.0, -8.0], "y": 0.0, "h": 0.0, "spd": 0.0, "mv": false, "car": "", "seat": -1, "set": ""
		}}))
		await _frames(6)

	ws.close(1000, "done")
	await _frames(4)

	# Friendly fire knockdown animation (fly -> bounce -> down with stars -> roll/rise -> rub back)
	g._coop_knocked(Vector2(4.0, 0.0), 4.0, 8.0, "car")
	_check(g.player.knock_state == "fly", "coop ff: player launched into fly knockdown state")
	var saw_down := false
	for _i in range(180):
		await _frames(2)
		if g.player.knock_state == "down":
			saw_down = true
			break
	var saw_recovered := false
	if saw_down:
		for _i in range(360):
			await _frames(2)
			if g.player.knock_state == "":
				saw_recovered = true
				break
	_check(saw_down and saw_recovered and g.player.rub_t > 0.0, "coop ff: player completed NPC-style fall, stars, rise, and back rub")
	g.player.knock_clear()
	g.player.rub_t = 0.0

	g._quit_to_menu()
	await _frames(4)
	_check(not g.coop and not g.coop_mgr.active and not g.coop_mgr.car_by_id.has("dyn_2_99"), "coop: clean exit back to main menu")      # (the free mode stays on: it is the only one this game has)

	# Local split-screen test (2P + 4P, native resolution, device isolation & per-cell prompts)
	g.coop_mgr.split_players = 2
	g._coop_start_split([99, 0])
	await _frames(6)
	_check(g.coop and g.coop_local.active and g.coop_local.p2 != null and is_instance_valid(g.coop_local.p2), "coop split: local 2-player session started")
	_check(g.coop_local._vp1 != null and g.coop_local._vp2 != null and g.coop_local._vp1.world_3d == g.coop_local._vp2.world_3d, "coop split: left and right SubViewports share World3D")
	var r1_px: Rect2 = g.coop_local.cell_rect_px(1)
	var r2_px: Rect2 = g.coop_local.cell_rect_px(2)
	var scale_xy: Vector2 = Vector2(g.get_viewport().size) / g.get_viewport().get_visible_rect().size.max(Vector2.ONE)
	_check(g.coop_local._vp1.size.x >= roundi(r1_px.size.x * scale_xy.x) - 2 and g.coop_local._vp1.scaling_3d_scale == g.get_viewport().scaling_3d_scale, "coop split: native physical-pixel SubViewport resolution without 0.75 cap (%s vs rect %.0fx%.0f)" % [str(g.coop_local._vp1.size), r1_px.size.x, r1_px.size.y])
	var ev_j2_pad := InputEventJoypadButton.new()
	ev_j2_pad.button_index = JOY_BUTTON_A
	ev_j2_pad.pressed = true
	ev_j2_pad.device = 0
	Controls._input(ev_j2_pad)
	_check(not Controls.pad and Controls.fill_for("<interact>", 99).contains("kb_") and (Controls.fill_for("<interact>", 0).contains("xb_") or Controls.fill_for("<interact>", 0).contains("ps_")), "coop split: J2 gamepad input does not hijack P1 keyboard prompt glyphs")
	g.hud.set_prompt("Test P1", Vector2(r1_px.end.x + 200.0, r1_px.end.y - 10.0), false)
	await _frames(2)
	var p1_pr_end_x: float = g.hud.prompt_slot.position.x + g.hud.prompt_slot.size.x
	_check(p1_pr_end_x <= r1_px.end.x + 1.0, "coop split: P1 prompt bubble stays inside J1 cell (%.1f <= %.1f)" % [p1_pr_end_x, r1_px.end.x])
	if not g.cars.is_empty():
		var c0_test = g.cars[0]
		var prev_p2p: Vector2 = g.coop_local.p2.p
		g.coop_local.p2.p = c0_test.p + Vector2(1.4, 0.0)
		g.coop_local.p2.sync()
		await _frames(3)
		var p2_box: Control = g.coop_local.slots[0]["prompt_box"]
		_check(p2_box.visible and r2_px.encloses(p2_box.get_global_rect().grow(-1.0)), "coop split: P2 car prompt appears inside J2 cell cleanly")
		g.coop_local.p2.p = prev_p2p
		g.coop_local.p2.sync()
	g.hud.set_prompt("")
	_check(Controls.split_mode and not Controls.menu_stick_on and g.stick_speed(1.0) == 9.0 and g.coop_mgr.map_marks().size() >= 1 and g.hud.obj_text.text.contains(Loc.t("coop_split_badge") % 2), "coop split: controls split, menu-stick repeat paused, full stick hits sprint 9.0, minimap & badge OK")
	var clk_sp: float = g.clock
	g._open_pause()
	await _frames(6)
	_check(g.paused and CarS.held and g.clock == clk_sp and Controls.menu_stick_on, "coop split: pause freezes world, physics, clock, and enables menu navigation")
	g._close_pause()
	await _frames(4)
	_check(not g.paused and not CarS.held and not Controls.menu_stick_on, "coop split: unpause resumes world and pauses menu-stick repeat")
	var f2 := Vector2(sin(g.player.h), cos(g.player.h))
	g.coop_local.p2.p = g.player.p + f2 * 1.3
	g.coop_local.p2.sync()
	var hit_p2: bool = g.coop_local.hit_p2_from_bat(g.player.p, f2)
	_check(hit_p2 and g.coop_local.p2.knock_state == "fly", "coop split: friendly fire bat launches P2")
	g._quit_to_menu()
	await _frames(4)
	_check(not g.coop and not g.coop_local.active and not Controls.split_mode and Controls.menu_stick_on and not g.get_viewport().disable_3d and not g.hud._split_hud, "coop split: clean exit restores single viewport, HUD, and controls")

	# Reverse assignment check: P1 on pad 0, P2 on keyboard 99
	g._coop_start_split([0, 99])
	await _frames(4)
	var k_w := InputEventKey.new()
	k_w.physical_keycode = Controls.keys["forward"]
	k_w.pressed = true
	_check(Controls.pad and not InputMap.event_is_action(k_w, "forward"), "coop split: when P1 uses gamepad and P2 uses keyboard, P1 keeps pad glyphs and ignores WASD")
	g._quit_to_menu()
	await _frames(4)

	# 4-player split-screen test
	g.coop_mgr.split_players = 4
	g._coop_start_split()
	await _frames(6)
	var all_vp_ok: bool = g.coop_local._vp1 != null and g.coop_local.slots.size() == 3
	if all_vp_ok:
		var w3d_ref: World3D = g.coop_local._vp1.world_3d
		for sl in g.coop_local.slots:
			var svp: SubViewport = sl.get("vp")
			if svp == null or svp.world_3d != w3d_ref:
				all_vp_ok = false
				break
	_check(g.coop and g.coop_local.active and g.coop_local.player_count == 4 and all_vp_ok, "coop split 4P: all 4 SubViewports share World3D")
	_check(Controls.split_mode and Controls.split_count == 4 and g.coop_mgr.map_marks().size() == 3 and g.hud.obj_text.text.contains(Loc.t("coop_split_badge") % 4), "coop split 4P: 4-player controls, minimap marks (3 extra), and 4P objective badge")
	var j4_slot: Dictionary = g.coop_local.slots[2]
	var j4_ch = j4_slot.get("chara")
	var f4 := Vector2(sin(g.player.h), cos(g.player.h))
	j4_ch.p = g.player.p + f4 * 1.3
	j4_ch.sync()
	var hit_j4: bool = g.coop_local.hit_from_bat(g.player.p, f4, 1)
	_check(hit_j4 and j4_ch.knock_state == "fly", "coop split 4P: friendly fire bat launches J4")
	g.coop_mgr.split_players = 2
	g._quit_to_menu()
	await _frames(4)
	_check(not g.coop and not g.coop_local.active and not Controls.split_mode and not g.get_viewport().disable_3d, "coop split 4P: clean exit restores single viewport and controls")


## How fast the game runs in this town (the measures asked for on 6 Dec 2026): on foot where a game starts, turning
## right round, and driven across the town at 60 km/h, by day and by night; then by day again with the map's trees not
## drawn, to see what they weigh. In a window, with no other Godot running (--tam=1920x1080: the window's size).
## `--timing` before it prints what each step of the load took.
var _bench_rows: Array = []
var _bench_shared := 0             # rows measured with another Godot running: they are not to be believed
## other Godots running now (a test of another session, the game): this one is two processes, the console's and its own
func _other_godots() -> int:
	if OS.get_name() != "Windows":
		return 0
	var out: Array = []
	OS.execute("tasklist", ["/FI", "IMAGENAME eq Godot*", "/FO", "CSV", "/NH"], out)
	return maxi(0, String(out[0] if not out.is_empty() else "").count("Godot") - 2)

func _measure(label: String, seconds: float, each := Callable()) -> void:
	var others_before := _other_godots()
	for i in range(20):
		await get_tree().process_frame
	var vp := get_viewport().get_viewport_rid()
	var f0 := Engine.get_frames_drawn()
	var t0 := Time.get_ticks_usec()
	var last := t0
	var proc := 0.0
	var phys := 0.0
	var gpu := 0.0
	var cpu := 0.0
	var spans := PackedFloat32Array()
	while Time.get_ticks_usec() - t0 < int(seconds * 1000000.0):
		if each.is_valid():
			each.call((Time.get_ticks_usec() - t0) / 1000000.0)
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		spans.append((now - last) / 1000.0)
		last = now
		proc += Performance.get_monitor(Performance.TIME_PROCESS)
		phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
	var n := maxi(1, spans.size())
	var secs := (Time.get_ticks_usec() - t0) / 1000000.0
	var fps := (Engine.get_frames_drawn() - f0) / secs
	spans.sort()
	var slow: float = spans[mini(spans.size() - 1, int(spans.size() * 0.99))] if not spans.is_empty() else 0.0
	var others_now := maxi(others_before, _other_godots())
	if others_now > 0:
		_bench_shared += 1
	var row := "BENCH  %-46s %7.1f fps  %6.2f ms/frame, 1 %% of them over %6.2f ms, the longest %6.1f ms | script %5.2f ms  physics tick %5.2f ms | render cpu %5.2f ms  gpu %5.2f ms | %5d draw calls  %6d objects  %5.2f M tris | %s" % [
		label, fps, 1000.0 / maxf(fps, 0.01), slow, spans[-1] if not spans.is_empty() else 0.0, proc / n * 1000.0, phys / n * 1000.0, cpu / n, gpu / n,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000000.0, "alone" if others_now == 0 else "NOT ALONE: %d other Godot processes" % others_now]
	print(row)
	_bench_rows.append(row)

func _bench() -> void:
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--tam="):
			var wh: PackedStringArray = a.substr(6).split("x")
			DisplayServer.window_set_size(Vector2i(int(wh[0]), int(wh[1])))
			DisplayServer.window_set_position(Vector2i(0, 0))
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	g.menu.close()
	g.phase = "free"
	g.hud.play_ui.visible = true
	g.set_time(13.0)
	if g.in_car != null:
		g._exit_car()
	var home: Vector2 = g.player.p
	g.cam_pitch = 0.3
	await _frames(90)
	var graphics := {}
	for k in Settings.GRAPHICS:
		graphics[k] = Settings.data.get(k)
	print("BENCH  %s | %s | window %d x %d, the 3D drawn at %s x %.2f | %s" % [RenderingServer.get_video_adapter_name(), OS.get_processor_name(), DisplayServer.window_get_size().x, DisplayServer.window_get_size().y,
		get_viewport().size, get_viewport().scaling_3d_scale, RenderingServer.get_current_rendering_method()])
	print("BENCH  graphics (preset %d): %s" % [Settings.preset(), graphics])
	var tree_meshes: int = g.world._tree_root.get_child_count() if g.world._tree_root != null else 0
	print("BENCH  the town: %d trees of the map's in %d meshes, %d blocks of houses, %.1f km of streets for cars; %d neighbours, %d parked cars, %d lanterns; you at %s" % [
		MapData.trees.size(), tree_meshes, MapData.outlines.size(), MapData.town_len / 1000.0, g.npcs.size(), g.cars.size(), g.lights.spots.size(), home])
	# across the town and back: its streets from one side to the other through the middle
	var c0: Vector2 = MapData.town_centre
	var rr: float = MapData.town_radius * 0.8
	var route: PackedVector2Array = MapData.path(MapData.nodes[MapData.nearest_node(c0 + Vector2(-rr, 0.0))], MapData.nodes[MapData.nearest_node(c0 + Vector2(rr, 0.0))])
	var at_len := PackedFloat32Array([0.0])
	for i in range(1, route.size()):
		at_len.append(at_len[-1] + route[i - 1].distance_to(route[i]))
	var total: float = at_len[-1] if not at_len.is_empty() else 0.0
	print("BENCH  the drive: %.0f m of streets through the middle, at 60 km/h, there and back" % total)
	var car = g.paca_car if g.get("paca_car") != null and is_instance_valid(g.paca_car) else (g.cars[0] if not g.cars.is_empty() else null)
	var turn := func(t: float) -> void:
		g.cam_yaw = t * TAU / 8.0                    # (right round in eight seconds)
	var drive := func(t: float) -> void:
		if car == null or total < 50.0:
			return
		var d: float = fposmod(t * 16.7, total * 2.0)
		var back: bool = d > total
		if back:
			d = total * 2.0 - d
		var i := 1
		while i < at_len.size() - 1 and at_len[i] < d:
			i += 1
		var span: float = maxf(at_len[i] - at_len[i - 1], 0.001)
		var here: Vector2 = route[i - 1].lerp(route[i], clampf((d - at_len[i - 1]) / span, 0.0, 1.0))
		var dir: Vector2 = (route[i] - route[i - 1]).normalized() * (-1.0 if back else 1.0)
		car.place(here, atan2(dir.x, dir.y))
		car.set_speed(dir * 16.7)
		g.cam_yaw = atan2(dir.x, dir.y)
	var both := func(tag: String) -> void:
		if g.in_car != null:
			g._exit_car()
		g.player.p = home
		g.player.sync()
		await _frames(30)
		await _measure("on foot where a game starts, " + tag, 8.0, turn)
		if car != null and total >= 50.0:
			g._enter_car(car)
			await _frames(10)
			await _measure("driving across the town, " + tag, 24.0, drive)
			car.set_speed(Vector2.ZERO)
	await both.call("by day")
	if g.world._tree_root != null:               # (one after the other: the same light, the same people about)
		g.world._tree_root.visible = false
		await both.call("by day, trees not drawn")
		g.world._tree_root.visible = true
	g.set_time(23.0)
	await _frames(30)
	await both.call("by night")
	g.set_time(13.0)
	print("BENCH %s (%d failed)%s" % ["OK" if _bench_shared == 0 else "FAILED", _bench_shared, "" if _bench_shared == 0 else ": rows measured with another Godot running"])

## Is there a newer version out? (actualiza.gd) what GitHub answers read, the page with its answers, the download and the
## hand-off to the installer, without asking GitHub or downloading anything, and then GitHub asked for real
func _actualiza_checks(ask := false) -> void:
	var A = g.actualiza
	var U = load("res://scripts/actualiza.gd")
	_check(U.ENABLED and U.API == "https://api.github.com/repos/LomoXSoft/Coconia/releases/latest" and U.HOME == "https://github.com/LomoXSoft/Coconia/",
		"the updater is on, and asks Coconia's own releases on GitHub, not Matritellus's")
	_check(U.newer("0.0.3", "0.0.2") and U.newer("0.0.4", "0.0.3") and not U.newer("0.0.3", "0.0.3") and not U.newer("0.0.2", "0.0.3"),
		"0.0.3 is newer than 0.0.2, and with 0.0.3 installed a published 0.0.2 or 0.0.3 is not offered, a 0.0.4 is")
	var script_txt: String = U._linux_update_script()
	_check(not script_txt.contains("Matritellus") and script_txt.contains('SRC="$STAGE/Coconia"') and script_txt.contains("Coconia.x86_64") and script_txt.contains("app_userdata/Coconia"),
		"the Linux update script unpacks Coconia's folder and puts Coconia's files where instalar.sh did, and touches nothing of Matritellus")
	_check(A != null and A.valid(A.mine) and A.state == "idle", "the game knows its own version (%s) and has not asked for a newer one in a test" % (A.mine if A != null else "?"))
	if A == null:
		return
	var S = load("res://scripts/actualiza.gd")
	var order: bool = S.newer("0.1.4", "0.1.3") and S.newer("0.2.0", "0.1.9") and S.newer("0.1.10", "0.1.9") and S.newer("1.0.0", "0.9.9") \
		and not S.newer("0.1.3", "0.1.3") and not S.newer("0.1.3", "0.1.4") and not S.newer("0.1", "0.0.1") and not S.newer("v9", "0.1.3") and not S.newer("9.9.x", "0.1.3")
	var links: bool = S.safe("https://github.com/LomoXSoft/Coconia/releases/tag/v0.1.4") != "" and S.safe("https://example.com/Coconia.exe") == "" and S.safe("http://github.com/LomoXSoft/Coconia/x") == ""
	_check(order and links, "versions are told apart by their three numbers (0.1.10 after 0.1.9), and a link is followed only into the game's own repository")

	# SHA256SUMS parsing and local file hashing
	var sample_sums := "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef  Coconia-9.9.9-Windows.exe\n" \
		+ "fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210 *dist/Coconia-9.9.9-Linux.tar.gz\n"
	var parsed_ok: bool = S.parse_sha256sums(sample_sums, "Coconia-9.9.9-Windows.exe") == "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef" \
		and S.parse_sha256sums(sample_sums, "Coconia-9.9.9-Linux.tar.gz") == "fedcba9876543210fedcba9876543210fedcba9876543210fedcba9876543210" \
		and S.parse_sha256sums(sample_sums, "Coconia-9.9.9-Android.apk") == ""
	var hash_dir := ProjectSettings.globalize_path(S.DL_DIR)
	DirAccess.make_dir_recursive_absolute(hash_dir)
	var tmp_file := hash_dir.path_join("_selftest_hash.bin")
	var fh := FileAccess.open(tmp_file, FileAccess.WRITE)
	if fh != null:
		fh.store_buffer("hola".to_utf8_buffer())
		fh.close()
	var hash_ok: bool = S.file_sha256(tmp_file) == "b221d9dbb083a7f33428d7c2a3c3198ae925614d70210e28716ccaa7cd4ddb79"
	if FileAccess.file_exists(tmp_file):
		DirAccess.remove_absolute(tmp_file)
	_check(parsed_ok and hash_ok, "SHA256SUMS parsing and file SHA-256 computation match known digests")

	var was_phase: String = g.phase
	var was_open: bool = g.menu.visible
	var was_page: String = g.menu.page
	var parts: PackedStringArray = A.mine.split(".")
	var next := "%s.%s.%d" % [parts[0], parts[1], int(parts[2]) + 1]
	var release := func(v: String) -> Dictionary:
		var files: Array = []
		for suf in ["-Windows.exe", "-Android.apk", "-Linux.tar.gz"]:
			files.append({"name": "Coconia-%s%s" % [v, suf], "size": 419430400, "browser_download_url": "https://github.com/LomoXSoft/Coconia/releases/download/v%s/Coconia-%s%s" % [v, v, suf]})
		files.append({"name": "SHA256SUMS.txt", "size": 512, "browser_download_url": "https://github.com/LomoXSoft/Coconia/releases/download/v%s/SHA256SUMS.txt" % v})
		files.append({"name": "Coconia-%s%s" % [v, String(S.SUFFIX.get(OS.get_name(), "-x"))], "size": 123, "browser_download_url": "https://example.com/trampa"})
		return {"tag_name": "v" + v, "html_url": "https://github.com/LomoXSoft/Coconia/releases/tag/v" + v, "assets": files}
	A.dry = true
	g.phase = "title"
	g.menu.open("main")

	# the same version, a draft, rubbish: nothing is said
	A.platform_override = "Windows"
	A.read(release.call(A.mine))
	var same: bool = A.state == "same" and not A.available() and g.menu.page == "main" and not String(g._menu_page("main")["items"][0]["text"]).contains(A.mine)
	var draft: Dictionary = release.call(next)
	draft["draft"] = true
	A.read(draft)
	var no_draft: bool = A.state == "failed"
	A.read({"tag_name": "lo que sea"})
	var no_rubbish: bool = A.state == "failed" and g.menu.page == "main"

	# Windows PC flow: 2 options, in-app download progress, ready screen, /update /launch /pid command
	A.offered = false
	A.read(release.call(next))
	await _frames(20)
	var page: Dictionary = g._menu_page("update")
	var came: bool = A.available() and A.can_auto_update() and A.latest == next and g.menu.page == "update" and A.offered \
		and (page["items"] as Array).size() == 2 \
		and String(page["items"][0]["text"]) == Loc.t("upd_now") \
		and String(page["items"][1]["text"]) == Loc.t("upd_no") \
		and String(page["sub"]).contains(next) and String(page["sub"]).contains(A.mine)
	var right_file: bool = A.link.begins_with("https://github.com/LomoXSoft/Coconia/") and A.link.ends_with("-Windows.exe") \
		and A.sums_link.ends_with("/SHA256SUMS.txt")
	if shots:
		await _shot("actualiza_aviso")
	(page["items"][1]["do"] as Callable).call()       # "Jugar versión actual"
	await _frames(5)
	var stays: bool = g.menu.page == "main" and String(g._menu_page("main")["items"][0]["text"]) == Loc.t("menu_update") % next
	g.update_found()
	var once: bool = g.menu.page == "main"
	if shots:
		await _frames(15)
		await _shot("actualiza_menu")
	(g._menu_page("main")["items"][0]["do"] as Callable).call()
	var again: bool = g.menu.page == "update"
	(g._menu_page("update")["items"][0]["do"] as Callable).call()      # "Actualizar ahora"
	A.dl_bytes = 188743680
	A.dl_total = 419430400
	g.update_progress()
	await _frames(15)
	var dl_page: Dictionary = g._menu_page("update_dl")
	var dl_ui: bool = A.dl_state == "downloading" and g.menu.page == "update_dl" and (dl_page["items"] as Array).size() == 2 \
		and dl_page["items"][0].has("progress") and String(dl_page["items"][1]["text"]) == Loc.t("upd_cancel") \
		and absf(A.progress_ratio() - 0.45) < 0.01
	if shots:
		await _shot("actualiza_progreso")
	A.dl_state = "ready"
	A.verify_ratio = 1.0
	g.update_changed()
	await _frames(15)
	var ready_page: Dictionary = g._menu_page("update_dl")
	var ready_ui: bool = g.menu.page == "update_dl" and (ready_page["items"] as Array).size() == 2 \
		and String(ready_page["items"][0]["text"]) == Loc.t("upd_install") \
		and String(g._menu_page("main")["items"][0]["text"]) == Loc.t("menu_update_ready") % next
	if shots:
		await _shot("actualiza_lista")
	var win_cmd_ok: bool = A.apply_and_restart() and A.installed_cmd.size() == 2 \
		and "/update" in A.installed_cmd[1] and "/launch" in A.installed_cmd[1]
	_check(same and no_draft and no_rubbish and came and right_file and stays and once and again and dl_ui and ready_ui and win_cmd_ok,
		"PC Windows updater: 2-option wall, in-app progress, ready entry, and /update /launch /pid command (%s)" % str([same, no_draft, no_rubbish, came, right_file, stays, once, again, dl_ui, ready_ui, win_cmd_ok]))

	# Linux / SteamOS apply command
	A.platform_override = "Linux"
	A.dl_state = "idle"
	A.offered = false
	A.read(release.call(next))
	A.start_download()
	A.dl_state = "ready"
	var linux_dest: bool = false
	var linux_ok: bool = A.can_auto_update() and A.link.ends_with("-Linux.tar.gz") \
		and A.apply_and_restart() and A.installed_cmd.size() == 2 and String(A.installed_cmd[0]) == "/bin/bash"
	if A.installed_cmd.size() == 2:
		linux_dest = String((A.installed_cmd[1] as PackedStringArray)[3]).ends_with("/Coconia")
	linux_ok = linux_ok and linux_dest
	_check(linux_ok, "PC Linux/SteamOS updater targets -Linux.tar.gz and prepares bash apply script, into ~/.local/share/Coconia")

	# Android browser fallback (2-option wall -> OS.shell_open)
	A.platform_override = "Android"
	A.dl_state = "idle"
	A.offered = false
	g.menu.open("main")
	A.read(release.call(next))
	await _frames(15)
	var and_page: Dictionary = g._menu_page("update")
	var and_two: bool = not A.can_auto_update() and A.link.ends_with("-Android.apk") \
		and g.menu.page == "update" and (and_page["items"] as Array).size() == 2 \
		and String(and_page["items"][0]["text"]) == Loc.t("upd_yes")
	(and_page["items"][0]["do"] as Callable).call()
	await _frames(10)
	var and_go: bool = A.opened == A.link and g.menu.page == "update_go" and String(g._menu_page("update_go")["sub"]).contains(next)
	_check(and_two and and_go, "Android falls back to 2-option browser handoff (-Android.apk -> update_go)")

	# Android pre-boot update gate: Touch exposes D-pad + OK/Back and direct row tap dismisses
	var boot_was_touch: bool = Touch.on
	var boot_was_booted: bool = g._booted
	g.menu.close()
	g._booted = false
	var boot_layer := CanvasLayer.new()
	boot_layer.layer = 60
	g.add_child(boot_layer)
	var bm = load("res://scripts/menu.gd").new()
	bm.builder = g._menu_page
	boot_layer.add_child(bm)
	g._boot_menu = bm
	g._boot_continue = false
	bm.open("update")
	Touch._show(true)
	await _frames(2)
	var boot_dpad: bool = Touch._dpad_mode()
	var boot_actions: Array = Touch._wanted().map(func(w): return String(w[1]))
	var boot_btns_ok: bool = "m_accept" in boot_actions and "m_back" in boot_actions
	var tap_pt := Vector2(-1.0, -1.0)
	for rc in bm._list.get_children():
		if rc is Control and rc.has_meta("menu_i") and int(rc.get_meta("menu_i")) == 1:
			tap_pt = (rc as Control).get_global_rect().get_center()
			break
	if tap_pt.x >= 0.0:
		var ev := InputEventScreenTouch.new()
		ev.index = 0
		ev.pressed = true
		ev.position = tap_pt
		bm._unhandled_input(ev)
	await _frames(1)
	var boot_tap_ok: bool = g._boot_continue == true
	bm.queue_free()
	boot_layer.queue_free()
	g._boot_menu = null
	g._boot_continue = false
	g._booted = boot_was_booted
	Touch._show(boot_was_touch)
	await _frames(1)
	_check(boot_dpad and boot_btns_ok and boot_tap_ok, "Android pre-boot update menu enables Touch OK/Back + D-pad and direct row tap (%s)" % str([boot_dpad, boot_btns_ok, boot_tap_ok]))

	if ask:                                           # GitHub, for real: whatever it says, the game must not wait on it
		A.platform_override = ""
		A.state = "idle"
		A.dl_state = "idle"
		A.offered = true
		A.check()
		var waited := 0
		while A.state == "asking" and waited < 60 * 12:
			await _frames(1)
			waited += 1
		_check(A.state != "asking" and (A.state == "failed" or A.valid(A.latest)), "asked for real, GitHub answers «%s» in %.1f s: its latest is %s, and this machine's file is %s" % [A.state, waited / 60.0, A.latest, A.link])

	A.platform_override = ""
	A.state = "idle"
	A.dl_state = "idle"
	A.dl_error = ""
	A.dl_path = ""
	A.dl_bytes = 0
	A.dl_total = 0
	A.verify_ratio = 0.0
	A.asset_name = ""
	A.asset_size = 0
	A.sums_link = ""
	A.expected_sha = ""
	A.latest = ""
	A.link = ""
	A.opened = ""
	A.installed_cmd = []
	A.offered = false
	A.dry = false
	g.phase = was_phase
	if was_open:
		g.menu.open(was_page)
	else:
		g.menu.close()
