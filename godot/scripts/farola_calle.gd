extends RefCounted
## The street lamps of the pedestrian Calle Real (the user, 1 December 2026, via Sistemas: «Si, que añada farolas. Pero
## destructibles y que se apaguen al romperlas»). Each one is street furniture -- a frozen RigidBody3D holding all its
## pieces, handed to the town through world.lamp_bodies: game.gd gives it to props.gd (a car or a fist knocks it down,
## it is stood up again the next day) and to lights.gd (lit at night; dark, light and glass, while it is down). Not in
## world.lamp_spots. The lanterns on arms on the house fronts stay as lights.gd makes them (fixed, out of reach).
## Two kinds, as the photos have them (Edificios Especiales):
##   LANTERN -- a dark iron post on a round foot, a lantern of four panes widening upwards under a hat (the user's photo
##              of today, before the house of 50 Grados: real_grados.gd makes that one itself);
##   DISC    -- a slim pale-grey post with a short arm at the top and a round flat lamp hanging from it (Street View:
##              November 2024 north of the Calle del Salvador, March 2013 south of it).
## All of them are LANTERNs (the user, 1 Dec 2026: «De farol mejor, encaja mejor con la estética, aunque no sean las
## reales»); DISC stays here, unused. Where the others stand: SPOTS, by the house front each one stands before (the street views put a camera up to 3 m
## out, so a lamp is fixed against its house, not by latitude). All on the east pavement; the west side has none.

const Parts = preload("res://scripts/parts.gd")

const IRON := 0x2a2b2d
const GREY := 0x9a9ea2                     # the DISC kind's galvanised post
const DARK := 0x3c3f44                     # its lamp's shell
const GLASS := 0xfff1c4                    # the town's lantern glass: lights.gd lights it at night
const LANTERN := 3.5                       # how high the LANTERN kind's lantern foot is over the ground
const DISC_H := 4.1                        # how high the DISC kind's lamp hangs
const ARM := 0.42                          # how far its arm reaches out over the street

enum { KIND_LANTERN, KIND_DISC }

## [house of the map, metres along its front from its first point (hd.o), metres out from the front, kind, what shows it]
const SPOTS := [
	["real_8", 3.85, 0.55, KIND_LANTERN, "March 2013, «11 C. Real»: at the line between TELÉFONOS and ORTOPEDIA (measured on the long house's bays)"],
	["real_8", 21.5, 0.55, KIND_LANTERN, "March 2013 and the jewellery's photo of November 2026: before the pilaster with the downpipe, north of the Joyería"],
	["real_10", 0.6, 0.55, KIND_LANTERN, "March 2013, «12 C. Real»: at the north end of the white house, just south of the Salvador crossing"],
	["real_14", 6.5, 0.55, KIND_LANTERN, "November 2024, «14 C. Real»: before the middle of the house north of the crossing"],
	["real_16", 11.75, 0.55, KIND_LANTERN, "November 2024, «16 C. Real» and the user's capture from the north: by the south end of the ochre house, before the yard wall of 14 B"],
	["real_20", 4.7, 0.55, KIND_LANTERN, "November 2024, «20 C. Real» and «1 C. Palma», worked together: at the south end of the brick tower on the corner of the Calle de Colón, where the pastry shop begins"],
	["salvador_3", 3.9, 0.55, KIND_LANTERN, "March 2013, «6 C. Salvador» and «3 C. Salvador»: before the old empty house, between its first two balconies (a pole with a round lamp in the photos; a lantern, as the user wants)"],
	["salvador_15", 8.15, 0.55, KIND_LANTERN, "November 2024, «15» and «17 C. Salvador»: by the corner of the Callejón del Parto (on an arm from the corner in the photos; a lantern, as the user wants)"],
	["salvador_21", 0.5, 1.0, KIND_LANTERN, "November 2024, «21 C. Salvador»: at the west end of house 21 (on an arm from its brick floor in the photos; a lantern, as the user wants), 1 m out so that its lantern clears the brick floor standing out 0.5 m over the street"],
]

static var made := 0

## the lamps of SPOTS (the one before 50 Grados is real_grados.gd's own); returns how many stood up
static func calle_real(world) -> int:
	var n := 0
	for s in SPOTS:
		var hd := _house(String(s[0]))
		if hd.is_empty():
			push_warning("farola_calle: no house %s on the map" % s[0])
			continue
		var o := Vector2(hd["o"][0], hd["o"][1])
		var u := Vector2(hd["u"][0], hd["u"][1])
		var out := Vector2(-u.y, u.x)                    # (the street's side of a front: the rings run counter-clockwise)
		var at := o + u * float(s[1]) + out * float(s[2])
		var near := 99.0                                  # (how far the nearest piece of street furniture stands: a check)
		for e in world.extra_props:
			near = minf(near, at.distance_to(e[1]))
		print("FAROLA %s %.1f m along: (%.2f, %.2f), the nearest street furniture %.2f m off" % [s[0], s[1], at.x, at.y, near])
		make(world, at, int(s[3]), out)
		n += 1
	return n

static func _house(id: String) -> Dictionary:
	for hd in MapData.houses:
		if String(hd["id"]) == id:
			return hd
	return {}

## a lamp standing at `p` on the map (its foot on the ground there), its arm (DISC) reaching towards `out`; returns its body
static func make(world, p: Vector2, kind := KIND_LANTERN, out := Vector2.ZERO) -> RigidBody3D:
	var b := RigidBody3D.new()
	b.name = "Farola%d" % made
	b.mass = 120.0
	b.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	b.freeze = true
	var y := MapData.height(p) - 0.02
	var glass: MeshInstance3D
	var top: float
	if kind == KIND_DISC:
		b.add_child(Parts.part("cyl", GREY, Vector3(0, 0.15, 0), Vector3(0.09, 0.3, 0.09)))             # its foot
		b.add_child(Parts.part("cyl", GREY, Vector3(0, 2.215, 0), Vector3(0.05, 4.23, 0.05)))            # the post, up into the arm
		b.add_child(Parts.part("", GREY, Vector3(0, DISC_H + 0.2, ARM / 2.0), Vector3(0.05, 0.05, ARM + 0.05)))   # the arm
		b.add_child(Parts.part("", GREY, Vector3(0, DISC_H + 0.1, ARM), Vector3(0.03, 0.2, 0.03)))      # the hanger
		b.add_child(Parts.part("cyl", DARK, Vector3(0, DISC_H - 0.02, ARM), Vector3(0.24, 0.1, 0.24)))  # the round lamp
		b.add_child(Parts.part("cyl", DARK, Vector3(0, DISC_H + 0.04, ARM), Vector3(0.16, 0.06, 0.16)))
		glass = Parts.part("cyl", GLASS, Vector3(0, DISC_H - 0.075, ARM), Vector3(0.21, 0.03, 0.21))   # its glass underneath, 1 cm up inside the shell
		b.add_child(glass)
		top = 4.4
	else:
		b.add_child(Parts.part("cyl", IRON, Vector3(0, 0.06, 0), Vector3(0.17, 0.12, 0.17)))          # its foot
		b.add_child(Parts.part("body", IRON, Vector3(0, 0.395, 0), Vector3(0.3, 0.733, 0.3)))         # the swelling base
		b.add_child(Parts.part("cyl", IRON, Vector3(0, 0.695, 0), Vector3(0.12, 0.05, 0.12)))         # a collar
		b.add_child(Parts.part("cyl", IRON, Vector3(0, 2.02, 0), Vector3(0.055, 2.6, 0.055)))          # the shaft
		b.add_child(Parts.part("cyl", IRON, Vector3(0, 3.35, 0), Vector3(0.08, 0.06, 0.08)))          # a collar
		var cup := Parts.part("cone", IRON, Vector3(0, 3.44, 0), Vector3(0.12, 0.12, 0.12))           # the cup the lantern sits in
		cup.rotation.x = PI
		b.add_child(cup)
		glass = Parts.part("body", GLASS, Vector3(0, LANTERN + 0.24, 0), Vector3(0.5, 0.64, 0.5))      # the panes, widening upwards
		glass.rotation.x = PI
		b.add_child(glass)
		for k in range(4):                                                                               # its four iron corners
			var ang := PI / 4.0 + k * PI / 2.0
			var post := Parts.part("", IRON, Vector3(cos(ang) * 0.185, LANTERN + 0.24, sin(ang) * 0.185), Vector3(0.025, 0.5, 0.025))
			b.add_child(post)
		b.add_child(Parts.part("cyl", IRON, Vector3(0, LANTERN + 0.5, 0), Vector3(0.24, 0.03, 0.24)))  # its rim
		b.add_child(Parts.part("cone", IRON, Vector3(0, LANTERN + 0.6, 0), Vector3(0.26, 0.2, 0.26)))  # its hat
		b.add_child(Parts.part("ball", IRON, Vector3(0, LANTERN + 0.73, 0), Vector3(0.04, 0.04, 0.04)))
		top = 3.6
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.26, top, 0.26)
	cs.shape = box
	cs.position = Vector3(0, top / 2.0, 0)
	b.add_child(cs)
	world.add_child(b)
	b.global_position = Vector3(p.x, y, p.y)
	if out != Vector2.ZERO:
		b.rotation.y = atan2(out.x, out.y)                  # (its +z, where the arm reaches, towards the street)
	var lit := Vector3(p.x, y, p.y) + Basis(Vector3.UP, b.rotation.y) * glass.position     # (where its glass is, on the map)
	world.lamp_bodies.append({"at": lit, "body": b, "glass": [glass], "rad": 0.45, "heat": 5.0})
	if world.get("sin_muebles") != null:                   # (nothing random set down on its foot: props.gd, detalles.gd)
		world.sin_muebles.append(Rect2(p - Vector2(0.7, 0.7), Vector2(1.4, 1.4)))
	made += 1
	return b
