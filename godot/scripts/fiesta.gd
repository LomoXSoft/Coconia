extends Node3D
## The Pecados y Danzantes of Camuñas in the clock's square, every morning (Luis, 7 Dec 2026: «haz que sea todas las
## mañanas entre el reloj municipal y la iglesia», «La bandera y el baile en la torre del reloj»; what happens and in
## what order: referencias/corpus/LEEME.md). Thirty figures in their costumes (fiesta_trajes.gd): eighteen Danzantes
## and twelve Pecados, the roles of the tradition and nobody with a name; and with the Pecados their gunman, who
## fires the salvas at the sky (the user, 7 Dec 2026).
##
## From half past nine to half past one by the game's clock:
##   - they come out of the church by its north door and along its north side, one behind another (there is no room
##     for more between its lamps and the mouth of the Calle Esperanza): the Danzantes to their two rows before the
##     clock tower's face, the Pecados after them to a half circle before the church's east end, the one it shows the
##     square (its doors are on its other three sides);
##   - a salva or two, and at each the Pecados scrape the ground with their staffs. The gunman fires them, stood by
##     the head of the square's walk where the runs set off: the shotgun straight up, a flash and a puff of white
##     smoke, and then he breaks it open and loads it again;
##   - «Tejer el Cordón»: the Madama, the Porra behind her, goes round and between the rows and takes the dancers
##     with her two at each pass, until all twelve follow her in one winding file; then it is undone from its tail,
##     each back to their place, and all turn to the tower and wave their white handkerchiefs. Twice in the morning;
##   - all the while, every quarter of a minute, a salva and a Pecado's run: down the middle of the square at the
##     dancers (who pull their masks down), a leap half way, down on one knee before them, the mask off, and a slow
##     walk back along one side. The Pecadilla first, with short quiet steps, then the Pecado Mayor, then the rest,
##     El de la Correa last; and round again;
##   - at the end they go the way they came, into the church, and are gone.
##
## Where everybody is, is worked out from the hour of the game's clock and nothing else (_at): no chance, no memory.
## So it is the same for everybody in a shared game, it stops when the clock is stopped, it is where it should be
## after the clock is put on, and the self-test can ask where anybody is at any time of the morning. Places are
## measured in the square's own frame (plaza.gd): `a` metres along it from the tower's middle (the church is at
## about -50), `c` metres across it (south is +).
##
## What the town puts up for it, and leaves up all day, is fiesta_adornos.gd's; what it sounds like, fiesta_son.gd's;
## and the neighbours who stop to watch it and say what they think of it are fiesta_publico.gd's.
##
## They are no neighbours: not in the game's lists, they bump into nothing and nothing bumps into them. Further off
## than HIDE_AT nothing of this is drawn or worked out; further than LIVELY they are moved but not animated.

const Trajes = preload("res://scripts/fiesta_trajes.gd")
const Adornos = preload("res://scripts/fiesta_adornos.gd")
const Son = preload("res://scripts/fiesta_son.gd")
const Publico = preload("res://scripts/fiesta_publico.gd")

const FROM := 9.5                   # the hours of the game's clock it lasts
const TO := 13.5
const HOUR := 120.0                 # seconds an hour of that clock lasts at its usual pace (game.gd DAY_SECONDS / 24)
const N := 31                       # all of them: the thirty and the gunman
const CAST := ["madama", "porra", "capitan", "tambor", "alcalde", "judio", "cordel", "guia",
	"danzante", "danzante", "danzante", "danzante", "danzante", "danzante", "danzante", "danzante", "danzante", "danzante",
	"pecadilla", "pecado_mayor", "pecado", "pecado", "pecado", "pecado", "pecado", "pecado", "pecado", "pecado", "pecado", "correa",
	"escopetero"]
const MADAMA := 0
const PORRA := 1
const CAPITAN := 2
const TAMBOR := 3
const ALCALDE := 4
const JUDIO := 5
const ROWS := 6                     # the first of the twelve in the rows: the even ones the right row (south), the odd ones the left
const PEC := 18                     # the first of the Pecados, in the order they run
const PECS := 12                    # how many they are
const GUN := 30                     # their gunman
const GUN_AT := Vector2(-41.2, -3.4)       # where he stands: by the head of the walk, off the runs' way and the way back
const GUN_FACE := Vector2(1.0, 0.0)        # ...looking down the square, as the runs go
const GUN_UP := [Vector3(-0.62, 0.95, 0.25), Vector3(-0.62, 1.4, 0.25)]        # his hands with the shotgun straight up beside his head (the right, the left)
const GUN_LOAD := [Vector3(-0.54, 0.8, 0.2), Vector3(-0.42, 0.92, 0.44)]       # ...and broken open at his side, to load it
const GUN_POUCH := Vector3(0.36, 0.56, 0.34)                                   # his left hand at the pouch

# the Danzantes' rows, before the tower's west face
const HEAD_A := -8.7                # where the two at their heads stand
const GAP := 1.45                   # from each to the next
const ROW_C := 2.6                  # each row, off the middle of the square
const IN_C := 1.1                   # the cordón's way between the rows...
const OUT_C := 4.1                  # ...and behind them
const FILE := 1.3                   # from each in the cordón to the next
const PACE := 2.3                   # how fast it goes (m/s)
const BLEND := 2.6                  # how far the Madama goes while somebody steps into the file, or out of it
const WAVE := 11.0                  # seconds of handkerchiefs at the end
const CORDONES := [62.0, 240.0]     # when each is begun (seconds of the morning)

# the Pecados' half circle, before the church's east end, and their runs
const ARC_O := Vector2(-44.5, 0.0)
const ARC_R := 4.6
const RUN_FROM := Vector2(-42.0, 0.0)
const RUN_TO := Vector2(-21.5, 0.0)
const RUN_FIRST := 66.0
const RUN_EVERY := 14.5
const RUNS := 24
const SALVAS_0 := [48.0, 56.0]      # the salvas before the first run
const BACK_C := 5.0                 # how far off the middle they walk back
const BACK_PACE := 1.9

# coming and going
const T_IN := 45.0                  # everybody is in their place by now
const T_OUT := 425.0                # and from now on they go
const CHORUS_AFTER := 0.9           # how long after a round of runs begins, or after they set off to go, they all howl
const PACE_IN := 2.4
const PACE_P := 3.4
# The way in: out of the church's north door, along its north side clear of the boxes, benches and lamps by its wall
# and of the fronts across from it, round the end of the Calle Esperanza's roadway (which comes right up to the
# church there: a way one person wide), and into the square down its middle. The self-test walks it all.
const PASS := [Vector2(-74.5, -13.0), Vector2(-73.6, -15.6), Vector2(-69.5, -15.5), Vector2(-67.0, -14.4), Vector2(-63.0, -12.3), Vector2(-58.6, -10.2),
	Vector2(-56.8, -7.3), Vector2(-54.6, -5.85), Vector2(-52.4, -5.72), Vector2(-50.3, -6.0), Vector2(-48.0, -4.6)]
const INTO := [Vector2(-45.5, -2.2), Vector2(-42.0, 0.0), Vector2(-3.0, 0.0)]

const HIDE_AT := 150.0
const LIVELY := 75.0

enum {STAND, RHYTHM, DRUM, CLAP, CASTANETS, WAVING, SCRAPE, RUN, KNEEL, SHOOT}

var g
var pz                              # the square (plaza.gd), or null: no festival in a town without it
var on := true                      # (the self-test turns it off for every mode but its own)
var hold := -1.0                    # an hour to stay at, whatever the clock says (a picture); < 0: the clock's
var bare := false                   # every mask up, whatever they are at (a picture of their faces)
var adornos                         # the hanging on the tower, the paper flags, the herbs, the cloths on the balconies (decorate)
var son                             # its sounds
var publico                         # whoever stops to watch (fiesta_publico.gd)
var figs: Array = []                # the thirty, made when they are first needed
var made := 0
var _slot := PackedVector2Array()   # each one's place in formation
var _delay := PackedFloat32Array()  # the Danzantes: how long after the first each sets off
var _stop := PackedFloat32Array()   # ...how far along their way in their place is
var _dr := PackedVector2Array()     # their way in
var _dr_cum := PackedFloat32Array()
var _s_q := 0.0                     # ...and where on it the straight down the square begins
var _pr: Array = []                 # the Pecados' ways in, each their own: [points, lengths]
var _back: Array = []               # ...and back from a run
var _gw := PackedVector2Array()     # the gunman's way in
var _gw_cum := PackedFloat32Array()
var salvas := PackedFloat32Array()  # when each salva goes off (seconds of the morning), in order
var _flash: MeshInstance3D          # the shot's flash at the muzzles, and its smoke
var _smoke: MeshInstance3D
var _loop := PackedVector2Array()   # the cordón's way: once round both rows
var _loop_cum := PackedFloat32Array()
var _round := 0.0                   # its length
var _file := PackedInt32Array()     # each dancer's place in the file (the Madama 0, the Porra 1)
var _join := PackedFloat32Array()   # how far the Madama has gone when each steps in...
var _leave := PackedFloat32Array()  # ...and out
var cordon_for := 0.0               # how long a cordón lasts, without its handkerchiefs
var _mid := Vector2.ZERO
var _shown := false
var _last_t := -1e9

# what _at() says of one of them at a time
var o_p := Vector2.ZERO             # where, in the square's frame
var o_face := Vector2.ZERO          # which way they look when they stand, in that frame
var o_pose := STAND
var o_up := false                   # the mask up
var o_lift := 0.0
var o_gone := false                 # not there (not come yet, or gone)

func setup(game) -> void:
	g = game
	pz = g.world.plaza if g.world != null else null
	if pz == null or g.world.reloj == null or pz.floor_ring.size() < 3:
		pz = null
		return
	_mid = pz._m(-28.0, 0.0)
	_plan()
	if son != null:
		son.queue_free()
	son = Son.new()
	add_child(son)
	son.setup(MapData.at(pz._m(_slot[TAMBOR].x, _slot[TAMBOR].y), 1.0), MapData.at(pz._m(GUN_AT.x, GUN_AT.y), 1.6))
	if publico == null:
		publico = Publico.new()
		add_child(publico)
	publico.setup(self)
	if on:
		decorate()

## puts up the town's decorations (once)
func decorate() -> void:
	if adornos == null and pz != null:
		adornos = Adornos.new()
		add_child(adornos)
		adornos.build(g.world, pz)

## each one's place, and the ways there
func _plan() -> void:
	_slot.resize(N)
	_slot[MADAMA] = Vector2(HEAD_A - 2.9, -IN_C)
	_slot[PORRA] = Vector2(HEAD_A - 2.9 - FILE, -IN_C)
	_slot[CAPITAN] = Vector2(HEAD_A - 3.6, 0.0)
	_slot[TAMBOR] = Vector2(HEAD_A - 3.6, OUT_C + 1.5)
	_slot[ALCALDE] = Vector2(HEAD_A + 4.0, 0.0)
	_slot[JUDIO] = Vector2(HEAD_A - 5.0 * GAP - 3.05, 0.0)
	for i in range(ROWS, PEC):
		_slot[i] = Vector2(HEAD_A - ((i - ROWS) / 2) * GAP, ROW_C if i % 2 == 0 else -ROW_C)
	var order := [4, 5, 6]                                  # (the Pecadilla, the Pecado Mayor and El de la Correa in its middle)
	for q in [3, 7, 2, 8, 1, 9, 0, 10, 11]:
		order.insert(order.size() - 1, q)
	for j in range(PECS):
		var th := deg_to_rad(-75.0 + float(order[j]) * 150.0 / 11.0)
		_slot[PEC + j] = ARC_O + Vector2(-cos(th), sin(th)) * ARC_R
	_slot[GUN] = GUN_AT
	_gw = PackedVector2Array(PASS + [ARC_O, GUN_AT])
	_gw_cum = _lengths(_gw)
	salvas = PackedFloat32Array(SALVAS_0)
	for r in range(RUNS):
		salvas.append(RUN_FIRST + r * RUN_EVERY)
	# the Danzantes' way in, and each one's stop on it: whoever goes furthest sets off first
	_dr = PackedVector2Array(PASS + INTO)
	_dr_cum = _lengths(_dr)
	_s_q = _dr_cum[PASS.size() + 1]
	var q_a: float = INTO[1].x
	_stop.resize(PEC)
	_delay.resize(PEC)
	var by_a: Array = range(PEC)
	by_a.sort_custom(func(x, y): return _slot[x].x > _slot[y].x or (_slot[x].x == _slot[y].x and x < y))
	for r in range(PEC):
		_delay[by_a[r]] = r * 0.5
	for i in range(PEC):
		_stop[i] = _s_q + (_slot[i].x - q_a)
	# the Pecados': the same way round the church, to the middle of their half circle and out to their place
	for j in range(PECS):
		var pts := PackedVector2Array(PASS + [ARC_O, _slot[PEC + j]])
		_pr.append([pts, _lengths(pts)])
		var side := 1.0 if _slot[PEC + j].y >= 0.0 else -1.0
		var back := PackedVector2Array([RUN_TO, Vector2(RUN_TO.x - 1.6, side * BACK_C), Vector2(-41.0, side * BACK_C), _slot[PEC + j]])
		_back.append([back, _lengths(back)])
	# the cordón's way: from the Madama's place east between the rows, round before the left row's head and west
	# behind the right row, round its foot and back east between the rows, round before the right row's head and
	# west behind the left row, round its foot and back to where it began
	var h := HEAD_A
	var f := HEAD_A - 5.0 * GAP
	var big := (IN_C + OUT_C) / 2.0
	_loop = PackedVector2Array([_slot[MADAMA]])
	_arc(Vector2(h, OUT_C - big), big, -PI / 2.0, PI / 2.0, 1.0)
	_arc(Vector2(f, ROW_C), OUT_C - ROW_C, PI / 2.0, -PI / 2.0, -1.0)
	_arc(Vector2(h, big - OUT_C), big, PI / 2.0, -PI / 2.0, 1.0)
	_arc(Vector2(f, -ROW_C), OUT_C - ROW_C, -PI / 2.0, PI / 2.0, -1.0)
	_loop.append(_slot[MADAMA])
	_loop_cum = _lengths(_loop)
	_round = _loop_cum[_loop_cum.size() - 1]
	cordon_for = 6.0 * _round / PACE
	_file.resize(PEC)
	_join.resize(PEC)
	_leave.resize(PEC)
	for i in range(ROWS, PEC):
		var k := (i - ROWS) / 2
		var right := i % 2 == 0
		var turn := k / 2                                       # which time round they are taken: two of each row at each
		_file[i] = 2 + turn * 4 + (0 if right else 2) + k % 2
		var abeam := _nearest_on_loop(Vector2(_slot[i].x, OUT_C if right else -OUT_C))
		_join[i] = abeam + turn * _round + _file[i] * FILE
		_leave[i] = abeam + (5 - turn) * _round + _file[i] * FILE      # (undone from the tail: the last taken are the first left)

func _arc(o: Vector2, r: float, a0: float, a1: float, east: float) -> void:
	for k in range(13):
		var a := lerpf(a0, a1, k / 12.0)
		_loop.append(o + Vector2(east * cos(a) * r, sin(a) * r))

func _lengths(pts: PackedVector2Array) -> PackedFloat32Array:
	var cum := PackedFloat32Array([0.0])
	for k in range(1, pts.size()):
		cum.append(cum[k - 1] + pts[k - 1].distance_to(pts[k]))
	return cum

## the spot `s` metres along a line of points (its ends, beyond them)
func _along(pts: PackedVector2Array, cum: PackedFloat32Array, s: float) -> Vector2:
	var n := pts.size()
	if s <= 0.0:
		return pts[0]
	if s >= cum[n - 1]:
		return pts[n - 1]
	var lo := 0
	var hi := n - 1
	while hi - lo > 1:
		var m := (lo + hi) / 2
		if cum[m] <= s:
			lo = m
		else:
			hi = m
	return pts[lo].lerp(pts[hi], (s - cum[lo]) / maxf(cum[hi] - cum[lo], 0.0001))

func _nearest_on_loop(p: Vector2) -> float:
	var best := 0.0
	var least := INF
	var s := 0.0
	while s < _round:
		var d := _along(_loop, _loop_cum, s).distance_squared_to(p)
		if d < least:
			least = d
			best = s
		s += 0.05
	return best

## on the cordón's way, `s` metres from its start (before it: behind the Madama's place, where the Porra waits)
func _on_loop(s: float) -> Vector2:
	if s < 0.0:
		return _loop[0] + Vector2(s, 0.0)
	return _along(_loop, _loop_cum, fposmod(s, _round) if s < 6.0 * _round else 0.0)

## a Danzante on the way in, `s` metres along it: in one file past the church, each to their own side of it as the
## square opens
func _on_way(i: int, s: float) -> Vector2:
	var c := _along(_dr, _dr_cum, s)
	var ahead := _along(_dr, _dr_cum, s + 0.8) - _along(_dr, _dr_cum, s - 0.8)
	if ahead.length_squared() < 0.0001:
		return c
	var n := Vector2(-ahead.y, ahead.x).normalized()
	var mine := clampf(_slot[i].y, -OUT_C, OUT_C)              # (whoever stands further out than the rows -- the drummer -- goes out there at the last: the onlookers are along the sides)
	return c + n * (mine * smoothstep(_s_q - 2.0, _s_q + 7.0, s) + (_slot[i].y - mine) * smoothstep(_stop[i] - 3.0, _stop[i], s))

## Is the festival on at this hour of the clock?
func present(hour: float) -> bool:
	return on and pz != null and hour >= FROM and hour < TO

## seconds of the morning at an hour of the clock
func morning(hour: float) -> float:
	return (hour - FROM) * HOUR

## when the run that is on at `t` began, and whose it is (-1: none yet, or no more)
func _run_at(t: float) -> int:
	var r := int(floor((t - RUN_FIRST) / RUN_EVERY))
	return r if r >= 0 and r < RUNS and t >= RUN_FIRST else -1

func _run_long(j: int) -> float:
	return 6.0 if j == 0 else 3.2                           # (the Pecadilla's: short quiet steps)

## how long ago the last salva went off (INF: none yet), and how long till the next (INF: no more)
func _since_salva(t: float) -> float:
	var u := INF
	for s in salvas:
		if s <= t:
			u = t - s
	return u

func _till_salva(t: float) -> float:
	for s in salvas:
		if s > t:
			return s - t
	return INF

## a salva has just gone off
func _salva(t: float) -> bool:
	for s: float in SALVAS_0:
		if t >= s + 0.15 and t < s + 2.0:
			return true
	var r := _run_at(t)
	if r < 0:
		return false
	var u := t - RUN_FIRST - r * RUN_EVERY
	return u >= 0.15 and u < 2.0

## a Pecado is on his way at the dancers: their masks are down until he is on his knee and his own is off
func _run_coming(t: float) -> bool:
	var r := _run_at(t)
	if r < 0:
		return false
	return t - RUN_FIRST - r * RUN_EVERY < 2.0 + _run_long(r % 12) + 0.6

# ---------------- where everybody is ----------------

## One of them at `t` seconds of the morning: into o_p, o_face, o_pose, o_up, o_lift, o_gone.
func _at(i: int, t: float) -> void:
	o_gone = false
	o_pose = STAND
	o_lift = 0.0
	o_face = Vector2.ZERO
	if i < PEC:
		_danzante(i, t)
	elif i == GUN:
		_gunman(t)
	else:
		_pecado(i - PEC, t)

## The gunman: in after the Pecados and out after them, by their way; and there, at his place.
func _gunman(t: float) -> void:
	o_up = true
	o_p = GUN_AT
	o_face = GUN_FACE
	if t < T_IN or t >= T_OUT:
		var full := _gw_cum[_gw_cum.size() - 1]
		var s: float = PACE_P * (t - 14.0 - 0.45 * PECS) if t < T_IN else full - PACE_P * (t - T_OUT - 0.4 * PECS)
		if s <= 0.0:
			o_gone = true
			return
		if s < full:
			o_p = _along(_gw, _gw_cum, s)
			return
	o_pose = SHOOT

## How he has the shotgun at `t`: [how far up it is (1: straight up at the sky, to fire), how far broken open and at
## his side (1: loading it), how far his left hand has gone to the pouch for a cartridge].
func gun_at(t: float) -> Array:
	var u := _since_salva(t)
	var v := _till_salva(t)
	var up := 0.0
	if v < 1.5:
		up = 1.0 - smoothstep(0.45, 1.5, v)
	if u < 1.3:
		up = maxf(up, 1.0 - smoothstep(0.55, 1.3, u))
	var open := 0.0
	var pouch := 0.0
	if u >= 1.3 and u < 6.2 and v > 1.6:
		open = smoothstep(1.3, 1.9, u) * (1.0 - smoothstep(5.5, 6.2, u))
		pouch = maxf(0.0, sin((u - 2.0) / 3.4 * TAU * 2.0 - PI / 2.0)) if u > 2.0 and u < 5.4 else 0.0      # (twice: one for each barrel)
	return [up, open, pouch]

func _rest_face(i: int) -> Vector2:
	if i >= ROWS:
		return Vector2(0.0, -signf(_slot[i].y))                # (each row looks at the other)
	if i == ALCALDE:
		return Vector2(-1.0, 0.0)
	if i == TAMBOR:
		return Vector2(0.0, -1.0)
	return Vector2(1.0, 0.0)

func _danzante(i: int, t: float) -> void:
	o_up = i == MADAMA or not _run_coming(t)
	o_p = _slot[i]
	o_face = _rest_face(i)
	if t < T_IN or t >= T_OUT:                               # coming in, or going
		var s: float = PACE_IN * (t - _delay[i]) if t < T_IN else _stop[i] - PACE_IN * (t - T_OUT - 3.0 - (8.5 - _delay[i]))
		if s <= 0.0:
			o_gone = true
			return
		o_p = _on_way(i, minf(s, _stop[i]))
		if s < _stop[i]:
			o_pose = [CASTANETS, CLAP, STAND, DRUM, STAND, STAND][i] if i < ROWS else RHYTHM
		return
	o_pose = [CASTANETS, CLAP, STAND, DRUM, STAND, STAND][i] if i < ROWS else RHYTHM
	for c0: float in CORDONES:
		var u := t - c0
		if u < 0.0 or u >= cordon_for + WAVE:
			continue
		if u >= cordon_for:                                    # its end: all towards the tower, the handkerchiefs up
			o_face = Vector2(1.0, 0.0)
			if i != TAMBOR and i != PORRA:
				o_pose = WAVING
			return
		var sm := PACE * u                                     # how far the Madama has gone
		if i == MADAMA:
			o_p = _on_loop(sm)
		elif i == PORRA:
			o_p = _on_loop(sm - FILE)
		elif i >= ROWS:
			var mine := sm - _file[i] * FILE
			if sm >= _join[i] - BLEND and sm < _join[i]:
				o_p = _slot[i].lerp(_on_loop(mine), smoothstep(0.0, 1.0, (sm - _join[i] + BLEND) / BLEND))
			elif sm >= _join[i] and sm < _leave[i]:
				o_p = _on_loop(mine)
			elif sm >= _leave[i] and sm < _leave[i] + BLEND:
				o_p = _on_loop(_leave[i] - _file[i] * FILE).lerp(_slot[i], smoothstep(0.0, 1.0, (sm - _leave[i]) / BLEND))
		return

func _pecado(j: int, t: float) -> void:
	var slot := _slot[PEC + j]
	o_up = false
	o_p = slot
	o_face = (ARC_O - slot).normalized()
	if t < T_IN or t >= T_OUT:
		var way: Array = _pr[j]
		var cum: PackedFloat32Array = way[1]
		var full := cum[cum.size() - 1]
		var s: float = PACE_P * (t - 14.0 - 0.45 * j) if t < T_IN else full - PACE_P * (t - T_OUT - 0.4 * j)
		if s <= 0.0:
			o_gone = true
			return
		if s < full:
			var off := float((j * 7) % 5 - 2) * 0.3 * smoothstep(full - 12.0, full - 9.0, s) * (1.0 - smoothstep(full - 5.0, full - 2.0, s))      # (in a bunch, where there is room for one)
			var ahead := _along(way[0], cum, s + 0.8) - _along(way[0], cum, s - 0.8)
			o_p = _along(way[0], cum, s) + Vector2(-ahead.y, ahead.x).normalized() * off
			return
	if _salva(t):
		o_pose = SCRAPE
	for lap in range(2):                                      # their own runs
		var u := t - RUN_FIRST - (lap * 12 + j) * RUN_EVERY
		if u < 0.8:
			continue
		var long := _run_long(j)
		var there := 2.0 + long
		if u < 2.0:                                            # out of the half circle, to the head of the square
			o_p = slot.lerp(RUN_FROM, smoothstep(0.0, 1.0, (u - 0.8) / 1.2))
			o_pose = RUN
			return
		if u < there:                                          # the run, and its leap half way
			var k := (u - 2.0) / long
			o_p = RUN_FROM.lerp(RUN_TO, lerpf(k, smoothstep(0.0, 1.0, k), 0.5))
			o_pose = RUN
			if j != 0 and k > 0.4 and k < 0.6:
				o_lift = sin((k - 0.4) / 0.2 * PI) * 0.75
			return
		if u < there + 2.6:                                    # on one knee before the dancers, and the mask off
			o_p = RUN_TO
			o_face = Vector2(1.0, 0.0)
			o_pose = KNEEL
			o_up = u > there + 0.6
			return
		var back: Array = _back[j]
		var bcum: PackedFloat32Array = back[1]
		var bs := BACK_PACE * (u - there - 2.6)
		if bs < bcum[bcum.size() - 1]:                         # and back, slowly, along one side
			o_p = _along(back[0], bcum, bs)
			o_up = true
			o_pose = STAND
			return

## Where one of them is at an hour of the clock, on the map; Vector2.INF if they are not there. (The self-test.)
func where(i: int, hour: float) -> Vector2:
	if pz == null or hour < FROM or hour >= TO:
		return Vector2.INF
	_at(i, morning(hour))
	return Vector2.INF if o_gone else pz._m(o_p.x, o_p.y)

# ---------------- the figures ----------------

func _make(most: int) -> void:
	var n := 0
	while made < N and n < most:
		var role: String = CAST[made]
		var f = Trajes.figure(self, role, 0 if made == GUN else (made if made < PEC else made - PEC))
		f.visible = false
		figs.append(f)
		made += 1
		n += 1

func _eye() -> Vector2:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		return Vector2(cam.global_position.x, cam.global_position.z)
	return g.player.p if g != null and g.player != null else _mid

func _hide() -> void:
	if _shown:
		for f in figs:
			f.visible = false
		_shown = false
	if son != null:
		son.dance(false, 0.0)
	if _flash != null:
		_flash.visible = false
		_smoke.visible = false
	if publico != null:
		publico.hide_all()
	_last_t = -1e9

func tick(dt: float) -> void:
	if g != null:
		apply(hold if hold >= 0.0 else g.clock, dt)

## Puts everybody where they are at this hour of the clock. `dt`: how long since the last time (0: stood there, as
## for a picture).
func apply(hour: float, dt := 0.0, all := false) -> void:
	if not present(hour):
		_hide()
		return
	var d := _eye().distance_to(_mid)
	if d > HIDE_AT and not all:
		_hide()
		return
	if made < N:
		_make(N if all else 2)                                 # (a few at a time: thirty at once is a hitch)
	elif son != null and not all:
		son.warm()                                            # (...and then its sounds, one a tick)
	_shown = true
	var t := morning(hour)
	var going := dt > 0.0 and absf(t - _last_t) > 0.000001     # (the clock can be stopped: then they stand as they are)
	if son != null:
		_sounds(t, _last_t, going)
	var was := _last_t
	_last_t = t
	var lively := d < LIVELY or all
	for i in range(made):
		var f = figs[i]
		_at(i, t)
		if o_gone:
			if f.visible:
				f.visible = false
			continue
		if not f.visible:
			f.visible = true
		var p := o_p
		var face := o_face
		var pose := o_pose
		var up := o_up
		var lift := o_lift
		_at(i, t - 0.2)
		var step := Vector2.ZERO if o_gone else p - o_p
		var speed := step.length() / 0.2
		var moving := speed > 0.3
		if moving:
			face = step
		var at: Vector2 = pz._m(p.x, p.y)
		if (f.p as Vector2).distance_squared_to(at) > 0.000001:
			f.p = at
		if face != Vector2.ZERO:
			var way: Vector2 = pz.along * face.x + pz.across * face.y
			var want := atan2(way.x, way.y)
			f.h = want if dt <= 0.0 else lerp_angle(f.h, want, 1.0 - exp(-12.0 * dt))
		f.y = -0.2 if pose == KNEEL else lift
		Trajes.careta_up(f.get_meta("fiesta"), up or bare)
		if lively and (going or dt <= 0.0):                   # (the clock stopped: they stay as they were, in mid stride)
			f.anim(moving, dt, speed)
			_pose(f, i, pose, t, moving)
		f.sync()
	_shot(t, d < HIDE_AT or all)
	if publico != null:
		publico.apply(t, was, dt, going, lively, all)

## The flash at the shotgun's muzzles as a salva goes off, and the puff of white smoke that goes up from there and
## thins out: where they are at `t`, as everything else.
func _shot(t: float, seen: bool) -> void:
	var u := _since_salva(t)
	_at(GUN, t)
	if not seen or u > 3.0 or o_gone or o_pose != SHOOT:
		if _flash != null and (_flash.visible or _smoke.visible):
			_flash.visible = false
			_smoke.visible = false
		return
	if _flash == null:
		var ball := SphereMesh.new()
		ball.radius = 0.5
		ball.height = 1.0
		ball.radial_segments = 8
		ball.rings = 4
		_flash = MeshInstance3D.new()
		_smoke = MeshInstance3D.new()
		for pair: Array in [[_flash, Color(1.0, 0.93, 0.6)], [_smoke, Color(0.97, 0.97, 0.95, 0.8)]]:
			var mi: MeshInstance3D = pair[0]
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = pair[1]
			mi.mesh = ball
			mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
		(_smoke.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# the muzzles as he fires: over his right hand, up beside his head
	var fwd: Vector2 = (pz.along * GUN_FACE.x + pz.across * GUN_FACE.y).normalized()
	var at: Vector2 = pz._m(GUN_AT.x, GUN_AT.y) + Vector2(fwd.y, -fwd.x) * GUN_UP[0].x + fwd * GUN_UP[0].z
	var muzzle := Vector3(at.x, MapData.foot(at) + GUN_UP[0].y + Trajes.GUN_LONG, at.y)
	_flash.visible = u < 0.09
	if _flash.visible:
		_flash.position = muzzle + Vector3(0, 0.16, 0)
		_flash.scale = Vector3(0.34, 0.6, 0.34)
	_smoke.visible = u > 0.03
	if _smoke.visible:
		_smoke.position = muzzle + Vector3(0.12 * u, 0.3 + 0.55 * u, 0.05 * u)
		_smoke.scale = Vector3.ONE * (0.4 + 0.5 * u)
		(_smoke.material_override as StandardMaterial3D).albedo_color.a = 0.8 * (1.0 - u / 3.0)

## What is heard between the last time (`was`) and now: the dance while the Danzantes are there, and whatever went
## off in between -- a salva, the growls after it, the Pecado Mayor's howl as he sets off, and all the Pecados
## howling together as each round of runs begins (the Pecadilla's, a run before the Pecado Mayor's) and as they all
## go at the end. Nothing if the clock has not simply gone on (stopped, put forward, the first time).
func _sounds(t: float, was: float, going: bool) -> void:
	son.dance(going and t < T_OUT + 35.0, t)
	if not going or t <= was or t - was > 1.0:
		return
	var r := int(floor((t - RUN_FIRST) / RUN_EVERY))
	for k in [r - 1, r]:
		if k >= 0 and k < RUNS and k % 12 == 1 and _crossed(RUN_FIRST + k * RUN_EVERY + 2.0, was, t):
			son.play("aullido", -2.0)
		if k >= 0 and k < RUNS and k % 12 == 0 and _crossed(RUN_FIRST + k * RUN_EVERY + CHORUS_AFTER, was, t):
			son.play("coro", -3.0)
	if _crossed(T_OUT + CHORUS_AFTER, was, t):
		son.play("coro", -3.0)
	for s: float in salvas:
		if _crossed(s, was, t):
			son.play("salva", 0.0)
		if _crossed(s + 0.35, was, t):
			son.play("grunido", -4.0)

func _crossed(at: float, was: float, t: float) -> bool:
	return at > was and at <= t

## What the costume and the dance add to the figure's own way of standing and walking, after it (chara.gd anim).
func _pose(f, i: int, pose: int, t: float, moving: bool) -> void:
	var worn: Dictionary = f.get_meta("fiesta")
	var d_off := Vector3.ZERO
	var i_off := Vector3.ZERO
	var beat := sin(t * TAU * 2.0)                             # (two to the second: the drum's)
	var bow := 0.0
	var lean := 0.0
	var hop := 0.0
	var flip := 0.0
	if i == GUN:
		var gun: Node3D = worn["mano_d"]
		var how := gun_at(t) if pose == SHOOT else [0.0, 0.0, 0.0]
		var up: float = how[0]
		var open: float = how[1]
		var u := _since_salva(t)
		var kick := (1.0 - u / 0.16) * 0.07 if u < 0.16 and pose == SHOOT else 0.0
		d_off = (Trajes.GUN_REST[0] as Vector3).lerp(GUN_UP[0], up).lerp(GUN_LOAD[0], open) - Trajes.GUN_REST[0] - Vector3(0, kick, 0)
		i_off = (Trajes.GUN_REST[1] as Vector3).lerp(GUN_UP[1], up).lerp((GUN_LOAD[1] as Vector3).lerp(GUN_POUCH, float(how[2])), open) - Trajes.GUN_REST[1] - Vector3(0, kick, 0)
		gun.rotation = Vector3(0, 0, Trajes.GUN_CARRY).lerp(Vector3.ZERO, up).lerp(Vector3(1.15, 0, 0), open)      # (its muzzles at the ground; straight up; forward and down at his side)
		Trajes.gun_open(worn, open > 0.5)
		bow = -0.2 * up                                        # (he looks up after it)
	match pose:
		RHYTHM:
			hop = absf(beat) * 0.04 if not moving else 0.0
			d_off = Vector3(0.0, maxf(0.0, beat) * 0.07, 0.0)
		DRUM:
			d_off = Vector3(0.0, maxf(0.0, beat) * 0.1, 0.0)
			i_off = Vector3(0.0, maxf(0.0, -beat) * 0.1, 0.0)
		CLAP:
			d_off = Vector3(pow(maxf(0.0, beat), 3.0) * 0.14, 0.0, 0.0)
		CASTANETS:
			f._hl.position = Vector3(-f._hx, 1.02 + beat * 0.12, 0.2)
			f._hr.position = Vector3(f._hx, 1.02 - beat * 0.12, 0.2)
			hop = absf(beat) * 0.05 if not moving else 0.0
		WAVING:
			var w := t * 7.0 + i * 1.7
			if i == MADAMA:
				f._hl.position = Vector3(-f._hx * 0.8 - sin(w) * 0.1, 1.98 + cos(w) * 0.05, 0.05)
			f._hr.position = Vector3(f._hx * 0.8 + sin(w) * 0.14, 2.0 + cos(w) * 0.05, 0.05)
			flip = PI + sin(w) * 0.5
		SCRAPE:
			d_off = Vector3(0.0, 0.0, sin(t * 11.0 + i) * 0.12)
			lean = 0.16
		KNEEL:
			lean = 0.3
			bow = 0.28
			f._fl.position = Vector3(f._fl.position.x, 0.33, 0.3)
			f._fr.position = Vector3(f._fr.position.x, 0.33, -0.26)
	Trajes.hold(f, d_off, i_off)
	if absf(f.vis.rotation.x - lean) > 0.001 and (lean > 0.0 or not moving):
		f.vis.rotation.x = lean
	if absf(f.neck.rotation.x - bow) > 0.001:
		f.neck.rotation.x = bow
	if hop > 0.0 or f.inner.position.y != 0.0 and not moving:
		f.inner.position.y = hop
	var cloth = worn.get("mano_i")
	if cloth != null and absf((cloth as Node3D).rotation.z - flip) > 0.001 and String(worn["role"]) != "madama":
		(cloth as Node3D).rotation.z = flip

## Everybody as they are at this hour, for a picture or a check: made, shown wherever the eye is, and walked the
## last quarter of a second up to it, so whoever is on the move is caught in mid stride. They stay so (`hold`)
## until it is put back to -1.
func pose_at(hour: float) -> void:
	for k in range(16):
		apply(hour - (15 - k) * (1.0 / 60.0) / HOUR, 1.0 / 60.0, true)
	hold = hour

## how many pieces are drawn for them all (the self-test: what thirty of them cost)
func drawn() -> int:
	var n := 0
	for f in figs:
		for mi in f.find_children("*", "MeshInstance3D", true, false):
			if (mi as MeshInstance3D).is_visible_in_tree():
				n += 1
	return n
