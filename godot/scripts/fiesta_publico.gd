extends Node3D
## Whoever stops to watch the Pecados y Danzantes (the user, 7 Dec 2026: «mientras esté el baile haya también NPCs
## viéndolo y comentándolo. Otros simplemente caminando y pasando de largo también, lo normal»;
## referencias/corpus/LEEME.md, «El público»): a dozen neighbours like any other in the town, in their everyday
## clothes, stood along both sides of the clock's square with their faces to the dance, from half past nine to half
## past one.
##   - They come out to their places as it begins, one after another, and go as it ends. A couple of them go off
##     in the middle of the morning and somebody takes their place a while later.
##   - They do not stand still: they shift their weight, now and then one takes a step nearer, and when a Pecado runs
##     past abeam of them they take a step back.
##   - Every few seconds one of them says something, in the bark over their head as any neighbour's muttering: one at a
##     time, what is going on if there is something to say of it, and the lines of whoever has seen it all their life
##     only from the old.
## Everybody else in the town goes about as ever: nobody is taken off the streets for this.
##
## Like the festival's own figures (fiesta.gd), where each is is worked out from the game's clock and nothing else,
## and they are nobody the game counts as a neighbour: they bump into nothing, and nothing happens to them. Their
## places are found when the square is known (_plan): on its setts just outside the way the Pecados walk back by,
## clear of its lamps, boxes and benches, of the roadways and of the foot of the clock tower.

const MANY := 12
const VOICES := ["old_m", "adult_f", "adult_m", "old_f", "adult_m", "kid", "old_m", "adult_f", "old_f", "adult_m", "adult_f", "old_m"]
const ROW_C := 6.2                  # how far off the square's middle they stand
const NEARER := 0.3                 # the step one takes towards the dance now and then...
const BACK := 0.5                   # ...and the step back as a Pecado runs past
const SPEED := 1.3
const FROM_A := -36.5               # along the square: from by the church...
const TO_A := -7.5                  # ...to short of the tower
const EVERY := 7.5                  # seconds from one remark to the next
const SAYS_FOR := 3.4
const KEY := "fiesta_mira"          # the remarks (loc.gd): sixteen
const OLD := [0, 1, 2, 3, 4]        # the ones only somebody old says
const SWAPS := {3: [150.0, 174.0], 8: [290.0, 316.0]}       # who goes off in the middle of the morning, and when somebody is back in that place

var fi                              # the festival (fiesta.gd)
var g
var pz
var slots := PackedVector2Array()   # each one's place, in the square's frame
var away := PackedVector2Array()    # ...and where they come from and go to: by the fronts behind it
var figs: Array = []
var made := 0
var said: Array = []                # [seconds of the morning, who, which remark] of each remark made (the self-test)
var mute := false                   # nobody says anything (the documentary: nothing written on the picture)
var looks: Array = []               # what each looks like, if it is not to be drawn by lot (the documentary: the same people every time)
var _shown := false
var _rng := RandomNumberGenerator.new()

func setup(fiesta) -> void:
	fi = fiesta
	g = fi.g
	pz = fi.pz
	_plan()

## a spot of the square (in its frame) where somebody can stand: on its own ground, clear of all that stands in it,
## of the roadways, of the fronts, of where a game starts and of the drummer's place
func _free(p: Vector2, margin := 0.9) -> bool:
	var q: Vector2 = pz._m(p.x, p.y)
	if MapData.road_edge_dist(q) < 0.7 or MapData.room_at(q) < 0.7:
		return false
	for t in pz.things:
		if (t[1] as Vector2).distance_to(q) < margin:
			return false
	var on := Geometry2D.is_point_in_polygon(q, pz.floor_ring)
	for more: PackedVector2Array in pz.more_ground:
		on = on or Geometry2D.is_point_in_polygon(q, more)
	if not on:
		return false
	var spawn = g._start.get("stand") if g != null and g._start is Dictionary else null
	if spawn != null and (spawn as Vector2).distance_to(q) < 7.0:
		return false
	return p.distance_to(fi._slot[fi.TAMBOR]) > 1.5 and p.distance_to(fi.GUN_AT) > 1.5

func _plan() -> void:
	slots.clear()
	away.clear()
	for side: float in [-1.0, 1.0]:
		# every place there is along this side, and where somebody would walk to it from
		var ok: Array = []
		var a := FROM_A
		while a <= TO_A:
			var p := Vector2(a, side * ROW_C)
			if _free(p) and _free(p + Vector2(0, side * BACK)) and _free(p - Vector2(0, side * NEARER)):
				var out := p
				var c := ROW_C + 0.3
				while c < 13.0 and _free(Vector2(a, side * c), 0.85):
					out = Vector2(a, side * c)
					c += 0.3
				if absf(out.y) - ROW_C >= 1.5:
					ok.append([p, out])
			a += 0.5
		# six of them, spread along it
		var half := MANY / 2
		var taken: Array = []
		for j in range(half):
			var want := lerpf(FROM_A, TO_A, (j + 0.5) / half)
			var best := -1
			for k in range(ok.size()):
				var pa: float = (ok[k][0] as Vector2).x
				if taken.any(func(x): return absf(float(x) - pa) < 2.2):
					continue
				if best < 0 or absf(pa - want) < absf((ok[best][0] as Vector2).x - want):
					best = k
			if best >= 0:
				taken.append((ok[best][0] as Vector2).x)
				slots.append(ok[best][0])
				away.append(ok[best][1])

## how many of them there are
func count() -> int:
	return slots.size()

func _walk_for(k: int) -> float:
	return slots[k].distance_to(away[k]) / SPEED

## how far in their place somebody is at `t` seconds of the morning: 0 (or less) not come or gone, 1 there
func _there(k: int, t: float) -> float:
	var w := _walk_for(k)
	var f := clampf((t - 4.0 - k * 3.1) / w, 0.0, 1.0)
	f = minf(f, 1.0 - clampf((t - (fi.T_OUT + 7.0) - ((k * 5) % MANY) * 2.2) / w, 0.0, 1.0))
	if SWAPS.has(k):
		var sw: Array = SWAPS[k]
		f = minf(f, maxf(1.0 - clampf((t - float(sw[0])) / w, 0.0, 1.0), clampf((t - float(sw[1])) / w, 0.0, 1.0)))
	return f

## how far a Pecado running past has them step back (0 to 1)
func _flinch(k: int, t: float) -> float:
	var r: int = fi._run_at(t)
	if r < 0:
		return 0.0
	fi._at(fi.PEC + r % fi.PECS, t)
	if fi.o_pose != fi.RUN:
		return 0.0
	return 1.0 - smoothstep(2.5, 4.5, absf(fi.o_p.x - slots[k].x))

## Where one of them is at `t` seconds of the morning, in the square's frame; Vector2.INF if they are not there.
func place(k: int, t: float) -> Vector2:
	var f := _there(k, t)
	if f <= 0.0:
		return Vector2.INF
	var p := away[k].lerp(slots[k], smoothstep(0.0, 1.0, f))
	if f >= 1.0:
		var side := signf(slots[k].y)
		var cycle := fposmod(t + k * 17.0, 53.0 + k * 7.0)
		var nearer := smoothstep(0.0, 1.2, cycle) * (1.0 - smoothstep(9.0, 10.2, cycle))
		p.y += side * (BACK * _flinch(k, t) - NEARER * nearer)
	return p

## ...on the map, at an hour of the clock (the self-test)
func where(k: int, hour: float) -> Vector2:
	if pz == null or not fi.present(hour):
		return Vector2.INF
	var p := place(k, fi.morning(hour))
	return Vector2.INF if p == Vector2.INF else pz._m(p.x, p.y)

func _make() -> void:
	var voice: String = VOICES[made % VOICES.size()]
	var look: Dictionary = (looks[made] as Dictionary).duplicate() if made < looks.size() else g._neighbour_look(voice)
	look.erase("carro")                                       # (nobody brings the shopping trolley to this)
	var n = load("res://scripts/npc.gd").new()
	n.merge_ok = g.merge_npcs
	add_child(n)
	n.setup(look)
	n.look_data = look
	n.voice = voice
	n.collision_layer = 0
	n.collision_mask = 0
	n.visible = false
	figs.append(n)
	made += 1

func hide_all() -> void:
	if _shown:
		for n in figs:
			n.visible = false
		_shown = false

## Puts them where they are at `t` (fiesta.gd apply calls this, with what it has worked out): `was`, the last time;
## `going`, the clock has simply gone on since; `lively`, near enough to bother with how they stand.
func apply(t: float, was: float, dt: float, going: bool, lively: bool, all: bool) -> void:
	if made < count():
		for k in range(count() - made if all else 1):
			_make()
	_shown = true
	for k in range(made):
		var n = figs[k]
		var p := place(k, t)
		if p == Vector2.INF:
			if n.visible:
				n.visible = false
			continue
		if not n.visible:
			n.visible = true
		var before := place(k, t - 0.2)
		var step := Vector2.ZERO if before == Vector2.INF else p - before
		var speed := step.length() / 0.2
		var moving := speed > 0.25
		var face := step if moving and _there(k, t) < 1.0 else Vector2(lerpf(slots[k].x, -14.0, 0.35), 0.0) - p      # (at the dance)
		var at: Vector2 = pz._m(p.x, p.y)
		if (n.p as Vector2).distance_squared_to(at) > 0.000001:
			n.p = at
		var way: Vector2 = pz.along * face.x + pz.across * face.y
		var want := atan2(way.x, way.y)
		n.h = want if dt <= 0.0 else lerp_angle(n.h, want, 1.0 - exp(-8.0 * dt))
		if lively and (going or dt <= 0.0):
			n.anim(moving, dt, speed)
		n.sync()
		if dt > 0.0:
			n.tick_bark(dt)
	if going and t > was and t - was <= 1.0:
		_talk(t, was)

## what there is to say of what is going on at `t`: the remarks that fit it
func _fitting(t: float) -> Array:
	var fit: Array = []
	for c0: float in fi.CORDONES:
		if t > c0 + 8.0 and t < c0 + fi.cordon_for:
			fit.append_array([10, 12, 5])
	if fi._till_salva(t) < 3.0:
		fit.append(8)
	var r: int = fi._run_at(t)
	if r >= 0:
		var u: float = t - fi.RUN_FIRST - r * fi.RUN_EVERY
		var j: int = r % fi.PECS
		var there: float = 2.0 + fi._run_long(j)
		if u > there - 1.0 and u < there + 2.0:
			fit.append(6)
		if j != 0 and u > there - 1.5 and u < there + 3.0:
			fit.append(15)
		if j == 1 and u > there and u < there + 8.0:
			fit.append(0)
	return fit

## One of them says something as the clock goes over each EVERY seconds: who and what are the clock's to say.
func _talk(t: float, was: float) -> void:
	var q := int(floor(t / EVERY))
	if mute or q == int(floor(was / EVERY)) or t < fi.T_IN or t > fi.T_OUT or count() == 0:
		return
	var who := -1
	for tries in range(count()):                              # (whoever's turn it is, if they are in their place)
		var k := (q * 5 + 3 + tries) % count()
		if k < made and _there(k, t) >= 1.0:
			who = k
			break
	if who < 0:
		return
	var old: bool = String(figs[who].voice).begins_with("old")
	var lines = Loc.t(KEY)
	if not (lines is Array) or (lines as Array).is_empty():
		return
	var pool: Array = []
	var fit := _fitting(t)
	if not fit.is_empty() and q % 5 < 3:
		for i in fit:
			if old or not OLD.has(i):
				pool.append(i)
	if pool.is_empty():
		for i in range((lines as Array).size()):
			if i in [0, 6, 8, 10, 12, 15]:
				continue                                      # (those wait for their moment)
			if old or not OLD.has(i):
				pool.append(i)
	var line: int = pool[(q * 7) % pool.size()]
	figs[who].bark(String(lines[line]), SAYS_FOR)
	said.append([t, who, line])
