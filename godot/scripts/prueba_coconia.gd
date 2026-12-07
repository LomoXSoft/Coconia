extends RefCounted
## The self-test's mode `coconia` (python tools/run_tests.py coconia): the first playable version, played as a player
## would. From the title: a new game with the creator as it comes, out on the street by your door, across the town by
## car along the street graph from one end to the other, a stretch on foot, another station on the radio, saved, back
## to the title and continued.
##
## It knows no town: no name, no coordinate. Whatever it needs it asks the map for (MapData), so that it runs the same
## over any town baked into the data folder. Any error of a script fails it (the runner counts them).

var T                           # the self-test's node: _check, _frames
var g                           # the game

const CRUISE := 12.0            # m/s on a straight
const CORNER := 4.5             # m/s round a sharp corner
const STUCK_S := 6.0            # seconds without getting on before the car is put back on the route
const TOWN_ROOM := 14.0         # a street's node with a building this near is "in the town" (MapData.clr)

func run(t) -> void:
	T = t
	g = t.g
	for i in range(3):                           # (no saves of an earlier run: the first slot is ours)
		if FileAccess.file_exists(g._slot_path(i)):
			DirAccess.remove_absolute(g._slot_path(i))
	await _new_game()
	if not (g.phase in ["play", "free"]):
		return
	_town_checks()
	T._casas_checks()                            # (what is built by hand on this map, if anything: the houses, the clock's tower, its square)
	T._reloj_checks()
	T._plaza_checks()
	T._iglesia_checks()
	if T.shots:                                  # `coconia shots`: what the town looks like (godot/shots/coconia_*.png)
		await _pictures()
		if OS.get_cmdline_user_args().has("--solofotos"):
			return
	await _drive_across()
	await _walk()
	await _dormant_story()
	await _save_and_continue()
	_poi_checks()
	_release()

func _item(page: String, text: String):
	for it in g._menu_page(page)["items"]:
		if String(it.get("text", "")) == text and it.has("do"):
			return it["do"]
	return null

## the title's menu, as a player goes through it: (the free mode's page, where there is one,) Nueva partida, the
## creator as it comes, the name on the roll, and whatever is said before you are let go
func _new_game() -> void:
	T._check(g.phase == "title" and g.menu.visible, "the game boots to its title and its main menu (phase %s)" % g.phase)
	var page := "main"
	var new_game = _item(page, Loc.t("menu_new"))
	if new_game == null:
		var free = _item("main", Loc.t("menu_chavisca"))
		if free != null:
			free.call()
			await T._frames(3)
			page = String(g.menu.page)
			new_game = _item(page, Loc.t("menu_new"))
	T._check(new_game != null, "the menu has a Nueva partida (page %s)" % page)
	if new_game == null:
		return
	new_game.call()
	var guard := 0
	while g.phase != "creator" and guard < 200:
		if g.phase == "prologue":
			g._story_next()
		await T._frames(2)
		guard += 1
	T._check(g.phase == "creator" and g.player != null and g.player.visible, "a new game opens the character creator, with you in it (phase %s)" % g.phase)
	if g.phase != "creator":
		return
	await T._frames(10)
	g._creator_input("right")                    # (one thing changed and put back: the creator answers)
	g._creator_input("left")
	await T._frames(4)
	g._finish_creator()
	guard = 0
	while not (g.phase in ["play", "free"]) and guard < 900:
		await T._frames(2)
		guard += 1
		var roll = g.get("padron")
		if roll != null and roll.active and not roll.signed:
			roll.type_text("Prueba")
			roll.sign_up()
		if g.dlg != null:
			g.dialog_advance()
	await T._frames(20)
	T._check(g.phase in ["play", "free"] and g.in_car == null and g.player.visible and g.dlg == null,
		"the creator done, you are out in the street on foot (phase %s, in a car %s, talk %s)" % [g.phase, g.in_car != null, g.dlg != null])

## nothing heaped up at the map's origin (a place asked for by a name the map does not have comes back as (0, 0)),
## and everything where a town has it: you by a street, cars parked, neighbours about
func _town_checks() -> void:
	var here: Vector2 = g.player.p
	var road: Dictionary = MapData.nearest_road(here)
	var off: float = (road["p"] as Vector2).distance_to(here)
	T._check(off < 14.0, "you stand by a street (%.1f m from the middle of the nearest one)" % off)
	var halls: Array = MapData.pois_of("townhall")      # (a new game starts at the foot of the town clock if the town has one built, else before the town hall the map has: game.gd _pick_home)
	var clock = g.world.reloj
	if clock != null:
		var from_door: float = (clock.spot(0.0, clock.a0) as Vector2).distance_to(g.player.p)
		T._check(from_door < 3.0 and MapData.road_edge_dist(g.player.p) > 0.5 and g.home_spot.distance_to(g.player.p) < 0.5,
			"you start at the foot of the town clock, before its door (%.1f m from it, %.1f m off the asphalt, at %s), and that is where you come back to" % [from_door, MapData.road_edge_dist(g.player.p), str(g.player.p)])
	elif not halls.is_empty():
		var from_hall: float = (halls[0] as Vector2).distance_to(g.player.p)
		T._check(from_hall < 30.0, "you start before the town hall the map has (%.1f m from its place on the map, at %s)" % [from_hall, str(g.player.p)])
	var hit := PhysicsRayQueryParameters3D.create(MapData.at(here, 30.0), MapData.at(here, -30.0), 1)
	var floor_hit: Dictionary = g.get_world_3d().direct_space_state.intersect_ray(hit)
	T._check(not floor_hit.is_empty() and absf(float(floor_hit["position"].y) - g.player.global_position.y) < 1.5,
		"there is ground under your feet (%s)" % ("none" if floor_hit.is_empty() else "%.2f m below" % (g.player.global_position.y - float(floor_hit["position"].y))))
	var cars_origin := 0
	for c in g.cars:
		if (c.p as Vector2).length() < 3.0:
			cars_origin += 1
	var folk_origin := 0
	var folk_out := 0
	for n in g.npcs:
		if not is_instance_valid(n) or n.away:
			continue
		folk_out += 1
		if (n.p as Vector2).length() < 3.0:
			folk_origin += 1
	T._check(g.cars.size() >= 10 and cars_origin <= 1, "cars are parked about the town, not heaped at the map's origin (%d cars, %d at the origin)" % [g.cars.size(), cars_origin])
	T._check(folk_out >= 10 and folk_origin <= 1, "neighbours are about, not heaped at the map's origin (%d out, %d at the origin)" % [folk_out, folk_origin])
	var heaped := 0                              # (two cars on the same spot: a place that was not found, or parked twice)
	for i in range(g.cars.size()):
		for j in range(i + 1, g.cars.size()):
			if (g.cars[i].p as Vector2).distance_to(g.cars[j].p) < 1.0:
				heaped += 1
	T._check(heaped == 0, "no two cars stand on the same spot (%d pairs)" % heaped)
	var pz = g.world.plaza                       # (the square and the church's terrace are for whoever walks; a street paved in setts has its bollards)
	var posts: PackedVector2Array = g.world.empedrado.get("bollards", PackedVector2Array())
	if pz != null or not posts.is_empty():
		var on_square := 0
		var up := 0
		var post := 99.0
		var paved := 0
		var left := 0
		for c in g.cars:
			if c.running:                            # (the neighbours' own, going by)
				continue
			left += 1
			var cp: Vector2 = c.p
			for ring: PackedVector2Array in ([pz.floor_ring] + pz.more_ground + pz.beyond if pz != null else []):
				if Geometry2D.is_point_in_polygon(cp, ring):
					on_square += 1
			if MapData.foot(cp) - MapData.height(cp) > 0.3:
				up += 1
			for q in posts:
				post = minf(post, q.distance_to(cp))
			var near: Dictionary = MapData.nearest_road(cp)
			if not near.is_empty() and int(near["seg"].road.get("paved", 0)) == 3 and (near["p"] as Vector2).distance_to(cp) < near["seg"].hw + 1.6:
				paved += 1
		T._check(on_square == 0 and up == 0 and paved == 0 and post > 1.4,
			"no car is left on the clock's square, on the church's terrace or on a street paved in setts (%d, %d and %d of %d cars standing; the nearest to one of its %d bollards is %.1f m from it)" % [on_square, up, paved, left, posts.size(), post])
	T._check(g.traffic != null and g.police != null and g.hud != null and g.hud.play_ui.visible, "the traffic, the police and the HUD are there")
	var mend := 0                                # (the map's fuel stations and garages: props.gd _place_repairs)
	for e in g.props.repairs:
		if (e["p"] as Vector2).length() > 3.0 and MapData.road_edge_dist(e["p"]) < 12.0:
			mend += 1
	T._check(mend >= 1, "there is somewhere to mend the car, by a street (%d repair points, %d of them by one)" % [g.props.repairs.size(), mend])
	var low := 0                                 # (MapData.sunk: the pavements are drawn 6 cm under the ground the cars drive on)
	var asked := 0
	for sg in MapData.town_segs:
		if int(sg.road.get("paved", 0)) != 0 or sg.a.distance_to(sg.b) < 20.0:
			continue
		var q: Vector2 = (sg.a + sg.b) / 2.0 + (sg.b - sg.a).normalized().orthogonal() * (MapData.fitted_hw(sg) + 1.0)
		asked += 1
		if MapData.sunk(q) < -0.03:
			low += 1
	T._check(low * 4 > asked, "people are set down on the pavements, not left in the air over them (%d of %d spots a metre in from the kerb)" % [low, asked])

## the two ends of the town: of the streets' nodes cars can use with houses by them, the farthest from their middle,
## and the farthest from that one
## pictures of the town as it stands, from where you start and from the air (only with `shots`)
func _v3(p: Vector2, up: float) -> Vector3:
	return Vector3(p.x, MapData.height(p) + up, p.y)

func _pictures() -> void:
	var here: Vector2 = g.player.p
	var c: Vector2 = MapData.town_centre
	var r: float = maxf(MapData.town_radius, 200.0)
	await T._shot("coconia_1_inicio")
	await T._view_at(_v3(here + Vector2(-26, 18), 11.0), _v3(here, 1.5), "coconia_2_ayuntamiento", 60.0)
	await T._view_at(_v3(here + Vector2(4, 30), 2.0), _v3(here + Vector2(0, -40), 3.0), "coconia_3_calle", 65.0)
	await T._view_at(_v3(c + Vector2(0, r * 1.5), r * 0.75), _v3(c, 0.0), "coconia_4_pueblo_sur", 55.0)
	await T._view_at(_v3(c + Vector2(-r * 1.3, -r * 0.6), r * 0.45), _v3(c, 0.0), "coconia_5_pueblo_oeste", 55.0)
	await T._view_at(_v3(c + Vector2(r * 0.25, r * 0.15), 60.0), _v3(c + Vector2(-r * 0.2, -r * 0.3), 0.0), "coconia_6_tejados", 60.0)

func _town_ends() -> Array:
	var seen := {}
	var list: Array = []
	for s in MapData.segs:
		if not MapData.drivable(s):
			continue
		for n in [s.na, s.nb]:
			if not seen.has(n) and float(MapData.clr[n]) < TOWN_ROOM:
				seen[n] = true
				list.append(n)
	if list.size() < 2:
		return []
	var mid := Vector2.ZERO
	for n in list:
		mid += MapData.nodes[n]
	mid /= float(list.size())
	var a: int = list[0]
	for n in list:
		if (MapData.nodes[n] as Vector2).distance_squared_to(mid) > (MapData.nodes[a] as Vector2).distance_squared_to(mid):
			a = n
	var b: int = list[0]
	for n in list:
		if (MapData.nodes[n] as Vector2).distance_squared_to(MapData.nodes[a]) > (MapData.nodes[b] as Vector2).distance_squared_to(MapData.nodes[a]):
			b = n
	return [MapData.nodes[a], MapData.nodes[b]]

func _release() -> void:
	for act in ["forward", "back", "left", "right", "run"]:
		Input.action_release(act)

## across the town at the wheel: the route the map gives between its two ends, driven with the player's own keys
## (forward, back, left, right) by looking a few metres ahead along it
func _drive_across() -> void:
	var ends: Array = _town_ends()
	T._check(ends.size() == 2, "the map has streets for cars from one end of the town to the other")
	if ends.size() < 2:
		return
	var pts := PackedVector2Array([ends[0]])
	pts.append_array(MapData.path(ends[0], ends[1]))
	var total := 0.0
	var at_len := PackedFloat32Array([0.0])
	for i in range(1, pts.size()):
		total += pts[i].distance_to(pts[i - 1])
		at_len.append(total)
	T._check(total > (ends[0] as Vector2).distance_to(ends[1]) * 0.99 and total > 300.0,
		"a route along the streets joins them (%.0f m of streets, %.0f m as the crow flies, %d corners)" % [total, (ends[0] as Vector2).distance_to(ends[1]), pts.size()])
	var car = null                               # the parked car nearest you: yours for the drive
	for c in g.cars:
		if c.broken() or g.cop_car(c):
			continue
		if car == null or (c.p as Vector2).distance_squared_to(g.player.p) < (car.p as Vector2).distance_squared_to(g.player.p):
			car = c
	T._check(car != null, "there is a parked car to take")
	if car == null:
		return
	var u0: Vector2 = (pts[1] - pts[0]).normalized()
	car.place(pts[0], atan2(u0.x, u0.y))
	await T._frames(10)
	g._enter_car(car)
	await T._frames(10)
	T._check(g.in_car == car and not g.player.visible and g.hud.speed_slot.visible, "you get into it (%s)" % String(car.kind))
	# the radio, while we are at the wheel
	var st0: int = Ambience.station
	var press := InputEventAction.new()
	press.action = "radio"
	press.pressed = true
	g._unhandled_input(press)
	await T._frames(6)
	T._check(Ambience.stations.size() >= 2 and Ambience.station != st0, "the radio key moves on to another station (%d stations; from %d to %d)" % [Ambience.stations.size(), st0, Ambience.station])
	var seg := 0
	var s := 0.0                                  # how far along the route
	var best_s := 0.0
	var still := 0.0
	var rescues := 0
	var took := 0.0
	var fastest := 0.0
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	var limit: float = total / 3.0 + 90.0
	while took < limit:
		await g.get_tree().physics_frame
		took += dt
		if g.in_car != car:
			break
		if g.dlg != null:
			g.dialog_advance()
		if g.police.heat > 0.0 and not g.police_off():      # (a drive, not a chase: what it knocks over on the way is forgiven)
			g.police.reset()
		# where we are on the route: the nearest of the stretch we are on and the next few
		var bd := 1e12
		for k in range(seg, mini(seg + 4, pts.size() - 1)):
			var q: Vector2 = Geometry2D.get_closest_point_to_segment(car.p, pts[k], pts[k + 1])
			var d: float = q.distance_squared_to(car.p)
			if d < bd - 0.01:
				bd = d
				seg = k
				s = at_len[k] + q.distance_to(pts[k])
		if (car.p as Vector2).distance_to(ends[1]) < 12.0 or s >= total - 6.0:
			break
		var speed: float = car.vel.length()
		fastest = maxf(fastest, speed)
		var aim: Vector2 = _along(pts, at_len, s + clampf(4.0 + speed * 0.9, 6.0, 14.0))
		var far: Vector2 = _along(pts, at_len, s + 26.0)
		var want: float = atan2(aim.x - car.p.x, aim.y - car.p.y)
		var err: float = angle_difference(car.h, want)
		var bend: float = absf(angle_difference(want, atan2(far.x - aim.x, far.y - aim.y))) if far.distance_to(aim) > 1.0 else 0.0
		var v_want: float = lerpf(CRUISE, CORNER, clampf(maxf(bend, absf(err)) / 0.9, 0.0, 1.0))
		_release()
		if absf(err) > 0.04:
			Input.action_press("left" if err > 0.0 else "right", clampf(absf(err) * 1.8, 0.15, 1.0))
		if speed < v_want:
			Input.action_press("forward", 1.0)
		elif speed > v_want + 2.5:
			Input.action_press("back", 1.0)
		if s > best_s + 0.5:
			best_s = s
			still = 0.0
		else:
			still += dt
		if still > STUCK_S or car.flipped():      # against something and going nowhere: back on the route, a little on
			rescues += 1
			still = 0.0
			var on: Vector2 = _along(pts, at_len, s + 12.0)
			var nxt: Vector2 = _along(pts, at_len, s + 16.0)
			var hu: Vector2 = (nxt - on).normalized() if nxt.distance_to(on) > 0.1 else u0
			car.place(on, atan2(hu.x, hu.y))
			car.set_speed(Vector2.ZERO)
			if car.broken():
				car.repair()
			for k in range(seg, pts.size() - 1):
				if at_len[k + 1] >= s + 12.0:
					seg = k
					break
			best_s = s + 12.0
	_release()
	var left: float = (car.p as Vector2).distance_to(ends[1])
	var allowed: int = 2 + int(total / 400.0)
	T._check(g.in_car == car and (left < 16.0 or s >= total - 8.0) and rescues <= allowed,
		"driven from one end of the town to the other with the player's keys: %.0f m of streets in %.0f s (top %.0f km/h), %.0f m from the far end; put back on the route %d times (%d allowed)" % [s, took, fastest * 3.6, left, rescues, allowed])
	car.set_speed(Vector2.ZERO)
	await T._frames(20)
	g._exit_car()
	await T._frames(20)
	T._check(g.in_car == null and g.player.visible and (g.player.p as Vector2).distance_to(car.p) < 8.0, "and you get out beside it")

## the point `d` metres along the route
func _along(pts: PackedVector2Array, at_len: PackedFloat32Array, d: float) -> Vector2:
	if d >= at_len[at_len.size() - 1]:
		return pts[pts.size() - 1]
	for k in range(1, pts.size()):
		if at_len[k] >= d:
			var l: float = at_len[k] - at_len[k - 1]
			return pts[k - 1].lerp(pts[k], (d - at_len[k - 1]) / l if l > 0.001 else 0.0)
	return pts[pts.size() - 1]

## a stretch on foot, along the street where you got out
func _walk() -> void:
	if g.in_car != null:
		return
	var road: Dictionary = MapData.nearest_road(g.player.p)
	var u: Vector2 = road["u"]
	var from: Vector2 = g.player.p
	var best := 0.0
	for way in [1.0, -1.0]:                      # (one way along the street, and if something is in it, the other)
		from = g.player.p
		var took := 0
		while took < T._tk(360):
			await g.get_tree().physics_frame
			took += 1
			g.cam_yaw = atan2(u.x * way, u.y * way)
			Input.action_press("forward", 1.0)
			if g.dlg != null:
				g.dialog_advance()
		Input.action_release("forward")
		best = maxf(best, (g.player.p as Vector2).distance_to(from))
		if best > 6.0:
			break
	await T._frames(10)
	T._check(best > 6.0 and absf(g.player.global_position.y - MapData.height(g.player.p)) < 2.5,
		"on foot along the street with the player's keys: %.1f m in six seconds, feet on the ground" % best)

## saved from the pause, back to the title, and continued: the same you, the same money, by your door
## The story's code is still in game.gd, asleep: nothing in the free mode sets an errand going. Should anything ever
## do (an old save, a test), it must fall away quietly, not raise a script error every tick for people who are not here.
func _dormant_story() -> void:
	var dropped := 0
	var stages := ["none", "go", "bat", "fetch", "back"]
	for stage in stages:
		g.side = {"id": "prueba", "who": "nadie_de_aqui", "stage": stage, "t": 99.0}
		await T._frames(4)
		if g.side == null:
			dropped += 1
		g.side = null
	g.side = {"id": "prueba", "who": "vip", "stage": "none", "t": 99.0}
	g._side_show()
	g.ham_loaded()
	var vip_dropped: bool = g.side == null
	g.side = null
	g._start_boxing()
	await T._frames(2)
	T._check(dropped == stages.size() and vip_dropped and g.phase in ["play", "free"] and not g.hud.timer_slot.visible,
		"an errand of the story for somebody this town does not have is dropped, not run (%d of %d stages; a fight with no ring is not begun: phase %s)" % [dropped, stages.size(), g.phase])

func _save_and_continue() -> void:
	g.money = 37
	var look: Array = g.look_sel.duplicate()
	g._open_pause()
	await T._frames(4)
	T._check(g.paused and g.menu.visible and g.menu.page == "pause", "the pause menu comes up")
	g._pause_save()
	g._close_pause()
	await T._frames(4)
	var saved = g._load_slot(g.slot)
	T._check(saved != null and int(saved.get("money", -1)) == 37 and saved.get("look") is Array and (saved["look"] as Array).size() == look.size(),
		"the game is saved to its slot (%s)" % g._slot_path(g.slot))
	if saved == null:
		return
	var was_slot: int = g.slot
	g._quit_to_menu()
	var guard := 0
	while g.phase != "press" and guard < 600:
		await T._frames(2)
		guard += 1
	g._title_go()
	guard = 0
	while not (g.phase == "title" and g.menu.visible) and guard < 300:
		await T._frames(2)
		guard += 1
	await T._frames(10)
	T._check(g.phase == "title" and g.menu.visible and g.in_car == null, "back to the title from the pause (phase %s)" % g.phase)
	g.money = 0
	if _item("main", Loc.t("menu_chavisca")) != null:      # (the free mode's saves are its own)
		_item("main", Loc.t("menu_chavisca")).call()
		await T._frames(3)
	g._continue(was_slot)
	guard = 0
	while not (g.phase in ["play", "free"]) and guard < 300:
		await T._frames(2)
		guard += 1
		if g.dlg != null:
			g.dialog_advance()
	await T._frames(20)
	var road: Dictionary = MapData.nearest_road(g.player.p)
	T._check(g.phase in ["play", "free"] and g.money == 37 and g.look_sel == look and g.in_car == null and (road["p"] as Vector2).distance_to(g.player.p) < 14.0,
		"Continuar brings the saved game back: your look, your 37 euros, on foot by a street (phase %s, %d euros)" % [g.phase, g.money])

## no place asked of the map by a name it does not have (MapData.poi_missing: each name once)
func _poi_checks() -> void:
	var missing = MapData.get("poi_missing")
	if missing == null:
		return
	T._check((missing as Dictionary).is_empty(), "nothing asked the map for a place by a name it does not have (%s)" % ", ".join((missing as Dictionary).keys()))
