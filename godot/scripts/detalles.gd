extends RefCounted
## The small things of each street, as they stand in the street photos (Street View, November 2024): works fences,
## signs, bins, skips... (the user, 14 November 2026: "cosas que den vida al pueblo"). Hand-built places bring their
## own (salud.gd); this is for the ordinary streets, gone over one by one.
##
## Each street is a centre line (its points on the map) and a list of things along it:
##     [kind, variant, from, to, step, side, off, turn]
## `from`..`to`: metres along the line, one thing every `step` (to = from: just one); `side`: +1 to the right of
## somebody walking the line, -1 to their left; `off`: metres out from the centre line -- or, if negative, that far
## out from the front of the houses on that side (-0.5: half a metre off the wall); `turn`: which way it looks:
## "road" (at the roadway), "along" (at whoever comes walking the line), "back" (the other way).
## props.gd stands them there (world.extra_props), so a car knocks them over like any other street furniture.
## The kind "cuba" is not furniture: it is a builder's skip with scaffold boards propped against it, which is to say
## a ramp (the user's idea, the same day); it goes to world.extra_ramps and `turn` says which way you drive up it.

const STREETS := {}

static var placed := 0
static var skips := 0

static func add(world) -> void:
	placed = 0
	skips = 0
	for name in STREETS:
		var st: Dictionary = STREETS[name]
		var line: Array = st["line"]
		for t in st["things"]:
			var s: float = t[2]
			while s <= float(t[3]) + 0.001:
				var at := _along(line, s)                     # [where, direction]
				var u: Vector2 = at[1]
				var n := Vector2(-u.y, u.x) * float(t[5])      # (to the right of the walker: x east, z south)
				var off: float = t[6]
				if off < 0.0:
					off = _to_wall(at[0], n, -off)
				var face: Vector2 = -n
				if t[7] == "along":
					face = -u
				elif t[7] == "back":
					face = u
				var p: Vector2 = (at[0] as Vector2) + n * off
				if OS.get_cmdline_user_args().has("--detalles"):
					print("DETALLE %s %s s=%.1f at (%.1f, %.1f)" % [name, t[0], s, p.x, p.y])
				if t[0] == "cuba":
					world.extra_ramps.append([p, atan2(face.x, face.y)])
					skips += 1
				elif _kept_clear(world, p):          # (ground a hand-built place keeps clear: world.sin_muebles -- the porch of real_grados.gd, which a bench of the Calle Real fell into once the bake opened it; Pretil, 1 Dec 2026)
					print("DETALLE SKIPPED %s %s s=%.1f at (%.1f, %.1f)" % [name, t[0], s, p.x, p.y])
				else:
					world.extra_props.append([t[0], p, atan2(face.x, face.y), t[1]])
					placed += 1
				s += maxf(0.5, float(t[4]))

## how far out from the centre line, going the way of `n`, something must stand to be `gap` metres off the houses
static func _to_wall(c: Vector2, n: Vector2, gap: float) -> float:
	var d := 1.2
	while d < 9.0 and MapData.room_at(c + n * (d + 0.25)) >= gap:
		d += 0.25
	return d

## is this spot on ground a hand-built place keeps clear of furniture (world.sin_muebles)?
static func _kept_clear(world, p: Vector2) -> bool:
	for r in world.get("sin_muebles") if world.get("sin_muebles") != null else []:
		if r is Rect2 and (r as Rect2).has_point(p):
			return true
	return false

## the point `s` metres along a line, and the way the line runs there
static func _along(line: Array, s: float) -> Array:
	for i in range(line.size() - 1):
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		var d := a.distance_to(b)
		if s <= d or i == line.size() - 2:
			return [a + (b - a) / d * s, (b - a) / d]
		s -= d
	return [line[0], Vector2.RIGHT]
