extends RefCounted
## More gumball machines round the town, all of them the Tele Dürum's (gacha.gd: a euro, a ball, a figure), only more
## places to play it (the user, 29 Nov 2026: "Antes quiero que pongas más máquinas de gacha como la del tele Kebab en
## varios sitios. En la puerta de este veterinario, en el todo pizza, cerca de la puerta de la estación de autobuses, en
## el kebab luis, en el kiosko de la plaza cerca de la terraza, dentro de la oficina de Correa, cerca de los baños del
## ferial pegada a la pared del auditorio pero por fuera. Cambia los colores cada vez para que pegue con el ambiente. Que
## todas hagan lo mismo, es solo para dar más puntos de acceso").
##
## Each one stands on a spot of its place's own frame (the place's spot(x, z): Pretil's hand-built places, Kebab Luis),
## its slot facing `face` in that frame, in colours of its own (its body and its dark trim). One inside a set (Correa's
## office) is drawn on the indoor layer and played only from inside that set (gacha.gd near()).
## They are put up by game.gd once the world and Kebab Luis are built (add()); no place's script is touched.

const GachaS = preload("res://scripts/gacha.gd")

## [the place, its key (where to find it), the spot in its frame, which way the slot faces in that frame, body, trim]
const SITES := [
	["veterinario", "world.veterinario", Vector2(3.35, 0.36), Vector2(0, 0), 0x2f7a4a, 0x1d4a2e],      # before the shop's window, north of the door (along its front from the south end, out): the boards' green
	["todopizza", "world.todopizza", Vector2(4.85, 0.38), Vector2(0, 1), 0xf2c230, 0xc8281e],         # by its door, before the glass: cheese and tomato
	["estacion", "world.estacion", Vector2(16.4, 15.86), Vector2(0, 1), 0x1f4f9c, 0x9b6c5d],          # by the main door, south front: the station's blue and its columns' brown
	["kebab", "game.kebab", Vector2(9.35, -11.14), Vector2(0, 1), 0xe07a2a, 0x5a3a24],                # beside the doorway: orange, with the brown of its wood
	["plaza", "world.plaza", Vector2(-19.66, 61.3), Vector2(1, 0), 0xe8dcc0, 0xb02a22],               # the bar's wall to the terrace: its cream, the awnings' red
	["correos", "world.correos.tienda", Vector2(-4.12, 2.4), Vector2(1, 0), 0xf8cc00, 0x1e4aa0],      # inside the office, by the left wall: the post's yellow and blue
	["ferial", "world.ferial", Vector2(0, 0), Vector2(0, 0), 0x2ab0a8, 0x1a6a66],                     # outside the Auditorio's north wall, past the toilets (spot worked out below)
	["realbanco", "world.real_banco", Vector2(18.837, -11.593), Vector2(0.988, 0.154), 0xb5562a, 0x7c8084],      # in the gap behind the folded railing past the bank, Calle Real (the user to Pretil, 30 Nov 2026: «en el hueco podríamos poner una maquina de gacha»; Pretil's spot): the rust of its post, the railing's galvanised grey
	["realsalvador", "world.real_salvador", Vector2(21.576, -4.103), Vector2(0.985, -0.170), 0x2f6fd0, 0xf4f1ea],      # before the corner sweet shop's window, facing the Calle Real (the user to Pretil, 1 Dec 2026: «donde creo que podríamos poner una máquina de gacha (azul)»; Pretil's spot): blue, with white trim
]
const SOLID := Vector3(0.44, 1.4, 0.44)

## where each one went: place -> {"m": the machine, "p": Vector2, "face": Vector2, "inside": the set or null}
static var placed := {}

static func add(game) -> void:
	placed = {}
	for s in SITES:
		var place = _find(game, String(s[1]))
		if place == null:
			continue
		var p: Vector2
		var face: Vector2
		if String(s[0]) == "ferial":
			var fe = place
			var en: Vector2 = fe.AUD_E
			var no: Vector2 = fe.AUD_N
			p = fe.AUD_C0 + en * 11.6 + no * 0.8          # (the way in through the wall is 7.5 to 10 m along it; the wall's seat runs 0.53 m out of its line)
			face = no
		elif String(s[0]) == "veterinario":              # (its front is no frame of its own: along it from its south end, B, and out of it)
			var vt = place
			p = vt.B + vt._ds * s[2].x + vt._os * s[2].y
			face = vt._os
		else:
			p = place.spot(s[2].x, s[2].y)
			face = (place.spot(s[2].x + s[3].x, s[2].y + s[3].y) - p).normalized()
		var inside = place if String(s[1]).ends_with(".tienda") else null
		var fy: float = MapData.foot(p)
		if place.get("gacha_floor") != null and String(s[0]) == "realbanco":
			fy = float(place.gacha_floor)            # (on the gap's own floor, a little over the street: real_banco.gd)
		var m: Node3D = GachaS.machine(int(s[4]), int(s[5]))
		m.name = "MaquinaDeBolas_" + String(s[0])
		m.position = Vector3(p.x, fy, p.y)
		m.rotation.y = atan2(face.x, face.y)             # (its slot, +z, that way)
		var root: Node = place if inside != null else game.world
		root.add_child(m)
		m.global_position = Vector3(p.x, fy, p.y)
		m.global_rotation = Vector3(0.0, atan2(face.x, face.y), 0.0)
		if inside != null:
			m.set_meta("inside", inside)
			_layer(m)
		var sb := StaticBody3D.new()
		sb.collision_layer = 1
		sb.collision_mask = 0
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = SOLID
		cs.shape = b
		sb.add_child(cs)
		m.add_child(sb)
		sb.position = Vector3(0, SOLID.y / 2.0, 0)
		placed[String(s[0])] = {"m": m, "p": p, "face": face, "inside": inside}

static func _find(game, key: String):
	var parts := key.split(".")
	var at = game if parts[0] == "game" else game.world
	for k in range(1, parts.size()):
		if at == null:
			return null
		at = at.get(parts[k])
	return at

static func _layer(n: Node) -> void:
	if n is VisualInstance3D:
		(n as VisualInstance3D).layers = 1 << 10
	for c in n.get_children():
		_layer(c)
