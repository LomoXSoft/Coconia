extends RefCounted
## Jumps for the oil run (the user, 30 Nov 2026: "Añadir contenedores y remolques rampa en arroyuelo alto durante la
## misión del aceite. Así el jugador puede saltar un poco en esa misión"). While the oil is being loaded and taken to
## the kiosk (the story's steps "load" and "deliver"), the Calle del Arroyuelo Alto has tipping trailers at the kerb, their
## tailgates the way you drive from the cooperative, and rows of the big kerb bins to go through. They go once the oil
## has been delivered (or the mission left), when you are not looking at them. Each jump pays (game.gd jump_prize).
## Nothing of it is saved: it is there whenever those steps are.
## Two trailers of the three spots, the first and the last you come to from the cooperative, and a tractor before the
## first, as if it had it hitched behind (the user, 30 Nov 2026: "de las cuatro rampas de la misión del aceite dejaría
## solo la primera y la última. Y pondría un tractor delante de la primera que te encuentras para que quede más
## orgánico. Como que la tiene atada atrás"). The tractor is a parked car like any other (no driver: nobody in it).
## Since 5 Dec 2026 both trailers have their tractor (the user: "No hay tractores enganchados a las rampas en la misión
## del aceite como dijimos"), joined to the drawbar's ball by a short bar, both beds tipped up to TIPPED so that a car
## off the lip clears the tractor; and marked "keep", so that a car with somewhere to be does not have them taken away
## (traffic.gd _clear_parked).

const Parts = preload("res://scripts/parts.gd")
const STREET := "Calle del Arroyuelo Alto"
const STEPS := ["load", "deliver"]
const TRAILERS := 3
const BIN_ROWS := 3
const GONE_AWAY := 90.0                  # taken away only this far from you (and out of sight)

var G
var built := false
var _bodies: Array = []                  # the trailers (StaticBody3D) and their ramps' rows
var _ramp_rows: Array = []
var _bins: Array = []
var _t := 0.0
var tractors: Array = []                 # the tractors hitched to the trailers, one each (car.gd, in G.cars)
const HITCH := 5.75                      # from a trailer's middle to its drawbar's ball (props._trailer: l / 2 + 2)
const BALL_Y := 0.53                     # ...and how high the ball is (props._trailer)
const TRACTOR_GAP := 0.25                # from the ball to the tractor's back
const TIPPED := 2.6                      # the beds tipped up higher than the town's (1.5 m): over the tractor (2.4 m at its
                                         # exhaust, 1.75 at its back: cleared from about 9 m/s off the lip)

func setup(game) -> void:
	G = game

func wanted() -> bool:
	if G.chavisca or G.phase != "play" or G.si < 0 or G.si >= G.steps.size():
		return false
	return STEPS.has(String(G.steps[G.si].get("id", "")))

func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.5
	if wanted():
		if not built:
			build()
	elif built and _out_of_sight():
		clear()

func _out_of_sight() -> bool:
	var pp: Vector2 = G.in_car.p if G.in_car != null else G.player.p
	for b in _bodies + _bins:
		if is_instance_valid(b):
			var p: Vector2 = b.get_meta("p", Vector2.ZERO)
			if p.distance_to(pp) < GONE_AWAY or G.sees(p):
				return false
	for t in tractors:                       # (where they are now: one may have been pushed, or driven off)
		if is_instance_valid(t) and t != G.in_car and ((t.p as Vector2).distance_to(pp) < GONE_AWAY or G.sees(t.p)):
			return false
	return true

## the street's pieces, longest first, each with the way you drive it from the cooperative
func _segments() -> Array:
	var from: Vector2 = G.places["coop_yard"]["p"]
	var out: Array = []
	for s in MapData.segs:
		if String(s.road.get("n", "")) != STREET:
			continue
		var a: Vector2 = s.a
		var b: Vector2 = s.b
		if a.distance_to(from) > b.distance_to(from):
			var t := a
			a = b
			b = t
		out.append({"a": a, "b": b, "hw": float(s.hw), "len": a.distance_to(b)})
	out.sort_custom(func(x, y): return x["len"] > y["len"])
	return out

func _free_spot(p: Vector2, r: float, taken: Array = []) -> bool:
	for c in G.cars:
		if is_instance_valid(c) and c.p.distance_to(p) < r:
			return false
	for e in _bodies:
		if (e.get_meta("p") as Vector2).distance_to(p) < 22.0:
			return false
	for t in taken:
		if (t[0] as Vector2).distance_to(p) < 22.0:
			return false
	return true

func build() -> void:
	built = true
	var segs := _segments()
	var from: Vector2 = G.places["coop_yard"]["p"]
	var spots: Array = []                # [where, which way, how far along from the cooperative]
	var rows := 0
	for sg in segs:
		var a: Vector2 = sg["a"]
		var b: Vector2 = sg["b"]
		var L: float = sg["len"]
		if L < 24.0:
			continue
		var u := (b - a) / L
		var right := Vector2(u.y, -u.x)
		var hw: float = sg["hw"]
		# a trailer a third of the way along, on the right as you drive (a second one further on in a long stretch).
		# (`right` is the map's: on the screen, the left as you drive; the trailers go on the other side, by the pavement)
		for f in ([0.3, 0.72] if L > 70.0 else [0.4]):
			if spots.size() >= TRAILERS:
				break
			var at: Vector2 = a + u * L * f - right * hw * 0.3
			if not _free_spot(at, 7.0, spots) or not _free_spot(at + u * (HITCH + 2.0), 4.0):
				continue
			spots.append([at, u, at.distance_to(from)])
		# a row of the big bins across the far kerb, a little after it: to go through, or to land on
		if rows < BIN_ROWS and L >= 30.0:
			var at2: Vector2 = a + u * L * 0.55 + right * hw * 0.55
			if _free_spot(at2, 4.0):
				for k in range(4):
					var bp: Vector2 = at2 + u * (k - 1.5) * 1.6
					var bin = G.props._prop("container", bp, atan2(right.x, right.y), k)
					if bin != null:
						bin.set_meta("heat", 0.5)        # (the Tricornios have better things to do today)
						_bins.append(bin)
				rows += 1
	# of the spots, the first you come to and the last; a tractor before each
	spots.sort_custom(func(x, y): return float(x[2]) < float(y[2]))
	var keep: Array = spots if spots.size() <= 2 else [spots[0], spots[spots.size() - 1]]
	for k in range(keep.size()):
		var at: Vector2 = keep[k][0]
		var u: Vector2 = keep[k][1]
		var body = G.props._trailer(at, atan2(u.x, u.y), TIPPED)
		body.set_meta("p", at)
		_bodies.append(body)
		_ramp_rows.append(G.props.ramps[G.props.ramps.size() - 1])
		_hitch_tractor(body, at, u, k)

## a tractor parked with the trailer behind it: its back at the drawbar's ball, facing the same way, and a short dark
## bar from the ball into its back (in the trailer's own frame: +z is the way the drawbar points)
func _hitch_tractor(body: Node3D, at: Vector2, u: Vector2, k: int) -> void:
	var CarS = load("res://scripts/car.gd")
	var half_len: float = float(CarS.SPECS["tractor"]["len"]) / 2.0
	var cols: Array = CarS.SPECS["tractor"]["colors"]
	var c = CarS.new()
	G.add_child(c)
	c.setup("tractor", int(cols[(1 + k) % cols.size()]), at + u * (HITCH + TRACTOR_GAP + half_len), atan2(u.x, u.y))
	c.park()
	c.set_meta("keep", true)                 # (not to be taken away for a car with somewhere to be: traffic.gd _clear_parked)
	G.cars.append(c)
	tractors.append(c)
	var reach: float = TRACTOR_GAP + 0.25    # (a little into the tractor: no gap whatever its back is like)
	body.add_child(Parts.part("box", 0x3a3a40, Vector3(0.0, BALL_Y, HITCH - 0.03 + reach / 2.0), Vector3(0.08, 0.07, reach + 0.06)))

func clear() -> void:
	for body in _bodies:
		if is_instance_valid(body):
			body.queue_free()
	for row in _ramp_rows:
		G.props.ramps.erase(row)
	for bin in _bins:
		if is_instance_valid(bin):
			G.props.forget(bin)
			bin.queue_free()
	_bodies.clear()
	_ramp_rows.clear()
	_bins.clear()
	for t in tractors:
		if t != null and is_instance_valid(t) and t != G.in_car:      # (taken: it is yours now, left in the town)
			G.cars.erase(t)
			t.queue_free()
		elif t != null and is_instance_valid(t):
			t.remove_meta("keep")
	tractors.clear()
	built = false
