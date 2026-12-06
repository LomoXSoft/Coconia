extends RefCounted
## Little scenes with a camera of their own (the user, 28 Nov 2026: a fade to black, the camera moving on its own with
## pans and close-ups while somebody explains, and black again; the Tricornios' barracks after you are caught, Xandro's
## rules before a race and the podium after it). A scene is a list of shots, each a camera move:
##   [from, to, looking from, looking to, seconds]      (Vector3s in the world)
## While one plays your hands are off (G.cine_lock), the black bars are down (hud.cine) and the town goes on behind. A
## talk can drive the shots: shot i while line i is on the screen. What a scene needs besides, it keeps here:
##   - figures made for it (the racers on foot, the crowd at the podium, the Tricornio at the door): `extra`, freed at
##     the end;
##   - figures held at a height of their own, over what the map knows of the ground (a podium's steps, a landing):
##     `pin_y`;
##   - you, walked along a path by the scene's legs and not yours (`walk_you`: game.gd asks walks_you() first);
##   - a head shaken no (`shake`), and a crowd cheering (`cheer`).

const LEAD_SPEED := 1.25        # how fast it walks you (a stroll)

var G
var _tw: Array = []                    # its fades still going (reset)
var on := false
var speed := 1.0                # how fast the shots go by (the tests' quick runs: more)
var _shots: Array = []
var _i := -1
var _t := 0.0
var _talk = null                # the dialogue these shots follow (G.dlg), or null: they go by their seconds
var _done = null
var extras: Array = []
var _pins: Array = []           # [[figure, world y]]
var _path: Array = []           # [[Vector2, world y or null]] still to walk; [] when you are not being walked
var _from: Array = []           # the point last passed, the same way
var _shakes: Array = []         # [[figure, seconds left]]
var _cheer: Array = []          # [[figure, phase, hops]]
var _cheer_t := 0.0

func setup(game) -> void:
	G = game

## to black (1.0) or back (0.0) over `secs`, then `then`
func fade(to: float, secs: float, then = null) -> void:
	if G.hud == null:
		if then != null:
			then.call()
		return
	var tw: Tween = G.create_tween()
	tw.tween_property(G.hud.fade, "modulate:a", to, maxf(0.01, secs / maxf(speed, 0.1)))
	if then != null:
		tw.tween_callback(then)
	_tw = _tw.filter(func(t): return t != null and t.is_valid())
	_tw.append(tw)

## A game started or loaded (from the pause menu) in the middle of a scene: its fades stopped, so that what they were
## to do next (end the scene, put you somewhere) does not happen in the new game, and everything back to normal.
func reset() -> void:
	for t in _tw:
		if t != null and t.is_valid():
			t.kill()
	_tw = []
	if on or G.cine_lock or not extras.is_empty():
		end()
	speed = 1.0

## hands off at once (a scene about to start, set up behind the black)
func hold() -> void:
	G.cine_lock = true

## the shots one after another by their seconds, then `then`
func play(shots: Array, then = null) -> void:
	_begin(shots)
	_done = then

## a talk over the shots: shot i while line i is up (the last one for any lines after it), then `then`
func talk(who: String, lines: Array, voice: String, shots: Array, then = null) -> void:
	_begin(shots)
	G.say(who, lines, voice, func():
		_talk = null
		if then != null:
			then.call())
	_talk = G.dlg

func _begin(shots: Array) -> void:
	on = true
	G.cine_lock = true
	G.hud.cine(true)
	G.hud.toast_slot.visible = false             # (no word left over from before the black: "El Seta Panda...")
	G.hud._toast_t = 0.0
	if G.hud._card_tween != null:                # (nor a mission's card still up)
		G.hud._card_tween.kill()
	G.hud.card_box.modulate.a = 0.0
	_shots = _clear_shots(shots)
	_talk = null
	_done = null
	_cut(0)

## every shot whose camera has a wall between it and what it shows is moved to where it sees it (G.scene_shot: turned
## round it, higher, nearer); outdoors only (the user, 5 Dec 2026: "la cámara está detrás de un muro y no se ve el objetivo")
func _clear_shots(shots: Array) -> Array:
	if G.indoors or not G.is_inside_tree():
		return shots
	var space: PhysicsDirectSpaceState3D = G.get_world_3d().direct_space_state
	var out: Array = []
	for s in shots:
		if s is Array and s.size() >= 5 and s[0] is Vector3 and s[1] is Vector3 and s[2] is Vector3 and s[3] is Vector3 				and (G._shot_clear(space, s[2], s[0]) < 0.97 or G._shot_clear(space, s[3], s[1]) < 0.97):
			var p: Array = G.scene_shot(s[2], s[0], s[1])
			var t: Array = s.duplicate()
			t[0] = p[0]
			t[1] = p[1]
			out.append(t)
		else:
			out.append(s)
	return out

func _cut(i: int) -> void:
	if _shots.is_empty():
		return
	_i = clampi(i, 0, _shots.size() - 1)
	_t = 0.0
	var s: Array = _shots[_i]
	G.cam_pos = s[0]
	G.cam_look = s[2]
	G.cam_fixed = [s[0], s[2]]
	if G.cam != null:
		G.cam.position = s[0]
		if (s[0] as Vector3).distance_to(s[2]) > 0.1:
			G.cam.look_at(s[2])

## the scene over: hands back, the bars up, the camera behind you again, its figures gone
func end() -> void:
	on = false
	_shots = []
	_talk = null
	_done = null
	_path = []
	_shakes = []
	_cheer = []
	_pins = []
	G.cam_fixed = null
	G.cine_lock = false
	G.hud.cine(false)
	if G.player != null:
		G.cam_yaw = G.player.h
	for e in extras:
		if is_instance_valid(e):
			G.npcs.erase(e)
			e.queue_free()
	extras.clear()

## somebody for the scene: a neighbour's figure that stays where it is put, facing `h`
func extra(look: Dictionary, voice: String, at: Vector2, h: float):
	var f = G._make_npc("", look, voice, at)
	f.still = true
	f.walker = false
	f.h = h
	f.home = at
	f.sync()
	extras.append(f)
	return f

## held at this height in the world while the scene lasts (on a step the map does not know of)
func pin_y(fig, y: float) -> void:
	for e in _pins:
		if e[0] == fig:
			e[1] = y
			return
	_pins.append([fig, y])

## walk you along these points ([Vector2, world y or null for the ground]), at a stroll
func walk_you(pts: Array) -> void:
	_path = pts.duplicate()
	_from = [G.player.p, pts[0][1] if not pts.is_empty() else null]

## a point's height: its own, or the ground's (null)
static func _y_of(pt: Array) -> float:
	return float(pt[1]) if pt[1] != null else MapData.foot(pt[0])

func walks_you() -> bool:
	return not _path.is_empty()

## from game.gd, on foot, in place of your own legs: a step along the path
func lead(dt: float) -> void:
	var pl = G.player
	if _path.is_empty():
		return
	var nxt: Array = _path[0]
	var to: Vector2 = nxt[0]
	var d: Vector2 = to - pl.p
	var stepn: float = LEAD_SPEED * dt
	var y: float
	if d.length() <= stepn:
		pl.p = to
		y = _y_of(nxt)
		_from = nxt
		_path.pop_front()
	else:
		pl.p += d.normalized() * stepn
		pl.h = lerp_angle(pl.h, atan2(d.x, d.y), 1.0 - exp(-10.0 * dt))
		var full: float = maxf(0.01, (_from[0] as Vector2).distance_to(to))
		y = lerpf(_y_of(_from), _y_of(nxt), clampf(1.0 - pl.p.distance_to(to) / full, 0.0, 1.0))
	pl.sync()
	pl.global_position.y = y
	pl.anim(not _path.is_empty(), dt, LEAD_SPEED)

## a head shaken no for `secs`
func shake(fig, secs := 1.8) -> void:
	_shakes.append([fig, secs])

## a crowd cheering: hands up and jumps, each in its own time
func cheer(figs: Array) -> void:
	_cheer = []
	for f in figs:
		_cheer.append([f, randf() * TAU, randf() < 0.6 and f != G.player])      # (you do not jump: you are held on the step)

func tick(dt: float) -> void:
	if not on and _pins.is_empty() and _shakes.is_empty():
		return
	# the camera
	if on and not _shots.is_empty():
		if _talk != null and G.dlg == _talk:
			var li: int = mini(int(G.dlg["i"]), _shots.size() - 1)
			if li != _i:
				_cut(li)
		var s: Array = _shots[_i]
		var dur: float = maxf(0.1, float(s[4]))
		_t += dt * speed
		var k: float = clampf(_t / dur, 0.0, 1.0)
		var e: float = k * k * (3.0 - 2.0 * k)          # (eased in and out)
		G.cam_fixed = [(s[0] as Vector3).lerp(s[1], e), (s[2] as Vector3).lerp(s[3], e)]
		if _talk == null and _t >= dur:
			if _i + 1 < _shots.size():
				_cut(_i + 1)
			elif _done != null:
				var cb = _done
				_done = null
				cb.call()
	# figures on their steps
	for e in _pins:
		if is_instance_valid(e[0]):
			e[0].global_position.y = float(e[1])
	# heads shaken
	for i in range(_shakes.size() - 1, -1, -1):
		var sh: Array = _shakes[i]
		sh[1] = float(sh[1]) - dt
		var f = sh[0]
		if not is_instance_valid(f) or float(sh[1]) <= 0.0:
			if is_instance_valid(f):
				f.neck.rotation.y = 0.0
			_shakes.remove_at(i)
			continue
		f.neck.rotation.y = sin(float(sh[1]) * 13.0) * 0.42 * clampf(float(sh[1]) * 2.0, 0.0, 1.0)
	# the crowd
	_cheer_t += dt
	for c in _cheer:
		var f = c[0]
		if not is_instance_valid(f):
			continue
		var b: float = _cheer_t * 6.0 + float(c[1])
		f.hand_at = Vector3(0.42, 1.55 + absf(sin(b)) * 0.25, 0.12)
		f.inner.rotation.z = sin(b * 0.5) * 0.08
		if bool(c[2]) and sin(b * 0.5) > 0.97:
			f.hop()

## after the black: the hands are free again and everybody is back to normal (hand_at, sway)
func calm(figs: Array) -> void:
	for f in figs:
		if is_instance_valid(f):
			f.hand_at = null
			f.inner.rotation.z = 0.0
