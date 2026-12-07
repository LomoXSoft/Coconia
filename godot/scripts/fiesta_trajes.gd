extends RefCounted
## The costumes of the Pecados y Danzantes, Camuñas' festival of Corpus Christi (the user, 7 Dec 2026: «NPCs de
## pecados, danzantes (máscara roja) y el cabeza de cerdo (máscara negra)»; who is who and what each wears:
## referencias/corpus/LEEME.md, from the book of 1985, the declaration of 2017 and the user's photographs). They are
## the roles of the tradition, not people: none has a name of their own, and no other figure is made here.
##
## Each is one of the town's own round figures (chara.gd) in a plain look, dressed over it. The figure has no legs:
## its body is a cone from the shoulders to the knees under a head a metre across, so the trousers or breeches are
## the cone's lower band and the likeness is carried by the mask, its nose and horns, what is worn on the head, the
## valona over the shoulders, the cloth down the back (the serenero) and what is held in the hands.
##
## What is put on is not a node a piece, as the figure's own clothes are: each holder (the body, the head, the mask,
## what a hand holds) gets one mesh, painted vertex by vertex, drawn with one material whatever its colours; and the
## mesh is made once for each role and variant and shared by everybody who wears it. Thirty of them in the square
## must stay cheap on a phone.
##
## The mask is a piece of its own that lifts: down over the face (it covers the eyes, which blink on their own
## underneath) or up on the forehead, as the Danzantes wear it when no Pecado is near.

const Parts = preload("res://scripts/parts.gd")

const RED := 0xc4201c          # the masks' lacquer and the Pecados' sashes
const WHITE := 0xf4f1e8
const LACE := 0xfffdf6
const BLACK := 0x1b1b1f
const GOLD := 0xe0b030
const BLUE := 0x3f55c8
const VIOLET := 0x7a3fb0
const CREAM := 0xefe6d2
const WOOD := 0x6a4a2e
const CINTAS := [0xe8452f, 0xf2c230, 0x3aa655, 0x2f7fd0, 0x8a4fc0, 0xe86aa6]      # the ribbons: six colours
const SERENEROS := [0xa9d3ee, 0xf0e2bd, 0xf2c6d0, 0xbfe0c2, 0xe9d08a]             # the Pecados' cloths, each their own: pale blue, cream, pale pink, pale green, pale gold (the user's photograph)
const SAFFRON := 0xe2a31c
const ROPE := 0xb99a5b
const PALE := [0xefe6d2, 0xbfd8ee, 0xf0cfd6]                                      # the Danzantes' cloths: cream, pale blue, pale pink
const ROLES := ["danzante", "madama", "porra", "tambor", "capitan", "alcalde", "judio", "cordel", "guia", "pecado", "pecado_mayor", "correa", "pecadilla", "escopetero"]
const PECADOS := ["pecado", "pecado_mayor", "correa", "pecadilla"]
## What each role wears: which make of body, of what goes on the head, of mask, and what the right hand ("d") and the
## left ("i") hold. Whoever has no role of their own in a brotherhood wears the plain one.
const DANZANTE := {"cuerpo": "danzante", "cabeza": "danzante", "careta": "nariz", "d": "sonaja", "i": "panuelo"}
const WEAR := {
	"danzante": DANZANTE, "judio": DANZANTE, "guia": DANZANTE,
	"cordel": {"cuerpo": "cordel", "cabeza": "danzante", "careta": "nariz", "d": "sonaja", "i": "panuelo"},
	"tambor": {"cuerpo": "tambor", "cabeza": "danzante", "careta": "nariz", "d": "palillo", "i": "palillo"},
	"porra": {"cuerpo": "danzante", "cabeza": "danzante", "careta": "nariz", "d": "mazo", "i": "porra"},
	"madama": {"cuerpo": "madama", "cabeza": "madama", "careta": "chata", "d": "castanuela", "i": "castanuela"},
	"capitan": {"cuerpo": "capitan", "cabeza": "danzante", "careta": "nariz", "d": "vara_capitan", "i": "panuelo"},
	"alcalde": {"cuerpo": "alcalde", "cabeza": "danzante", "careta": "nariz", "d": "vara_alcalde", "i": "panuelo"},
	"pecado": {"cuerpo": "pecado", "cabeza": "pecado", "careta": "cuernos", "d": "vara", "i": ""},
	"pecado_mayor": {"cuerpo": "pecado_mayor", "cabeza": "pecado_mayor", "careta": "cerdo", "d": "vara_mayor", "i": ""},
	"correa": {"cuerpo": "correa", "cabeza": "correa", "careta": "cuernos", "d": "correa", "i": ""},
	"pecadilla": {"cuerpo": "pecadilla", "cabeza": "pecadilla", "careta": "chata", "d": "vara_pecadilla", "i": ""},
	# the gunman who fires the salvas (the user, 7 Dec 2026; the 2017 declaration: «traje de caza»): one of the Pecados,
	# bare-faced and bare-headed, a shotgun in his hands
	"escopetero": {"cuerpo": "escopetero", "cabeza": "", "careta": "", "d": "escopeta", "i": "manga"},
}
const GUN_CARRY := -2.25               # how the shotgun is turned in his hand when he just carries it: across his body, its muzzles down at the ground by his left foot
const GUN_LONG := 0.84                 # from the hand on the shotgun's grip to its muzzles
const GUN_REST := [Vector3(-0.3, 0.64, 0.46), Vector3(-0.06, 0.45, 0.48)]      # where his hands hold it then (the right, the left)
const MANY := {"danzante": 3, "sonaja": 3, "pecado": 5, "vara": 5}        # of how many kinds a make comes (the rest: of one)

const HEAD := Vector3(0, 1.38, 0)      # the middle of the head (chara.gd: a ball half a metre in radius)
const HEAD_R := 0.5
const SLOPE := 0.18455                 # how far the body's side leans in (chara.gd _slope, at build 1)
const HAND := 0.12                     # a hand's size (chara.gd HAND_SIZE): what it holds is made in metres all the same
const MASK_UP := -1.3                  # how far the mask turns back to sit on the forehead (radians)

static var _made := {}                 # "role|variant|part" -> Mesh
static var _prims := {}                # a primitive's arrays, read once
static var _paints := {}

## The plain figure under a costume: nothing left to chance, nothing of a neighbour's (no hat, glasses, trolley...),
## and no hair: the band on the forehead and the cloth down the back cover the head.
## Whoever is under the costume, each their own (the user, 7 Dec 2026: «randomiza la cara, piel (ningún marrón/negro)
## y color de pelo (ningún color chillón/no natural) de los personajes, que no sean todos iguales»): the skin, light
## or medium; the eyes and their colour; a nose or none; the eyebrows and their colour, a hair's; and a moustache
## or three days' beard on some of the dark-haired men (no goatee: on these faces it reads as an open mouth). All of it worked out of who they are (the role and
## `n`) and nothing else: everybody playing sees the same ones, and so does every picture.
const SKINS := [0xfbd7b5, 0xf6c9a0, 0xf2c4a0, 0xf0bf98, 0xe9b98c, 0xe9b58c, 0xdca87c, 0xd49a6a]
const HAIRS := [0x2a1c14, 0x5a3a22, 0x3a2a1c, 0x111111, 0x7b5b38, 0x2a1c14, 0xb5651d, 0x5a3a22, 0xd9a441, 0x9a9aa0, 0xb5451b]
const EYES := [0, 2, 3, 0, 6, 8, 4]
const EYE_COLOURS := [0x2a1c14, 0x2f6bb5, 0x5a3a22, 0x3f7d4a, 0x111111, 0xb9812e, 0x2a1c14, 0x7d8a96, 0x5a3a22]
const BEARDS := [0, 1, 0, 5, 0, 4, 0, 0, 1]                # (chara.gd: a moustache, three days, the big moustache)
const BROWN := [0x2a1c14, 0x5a3a22, 0x3a2a1c]              # (a beard comes out brown on whoever has no hair to show: only on these)

## which of them all this one is: the Danzantes' side first, then the Pecados, then the gunman
static func who(role: String, n := 0) -> int:
	return n + (18 if PECADOS.has(role) else 0) + (30 if role == "escopetero" else 0)

static func look(role: String, n := 0) -> Dictionary:
	var k := who(role, n)
	var hair: int = HAIRS[(k * 4 + 2) % HAIRS.size()]
	var o := {"shirt": BLACK, "skin": SKINS[(k * 3 + 1) % SKINS.size()], "shoes": BLACK, "socks": BLACK, "hair": null,
		"top": 0, "build": 1.0, "scale": 1.0, "face": 0, "brows": [0, 1, 2, 1, 0][k % 5], "brow_color": hair,
		"eyes": EYES[(k * 3) % EYES.size()], "eye_color": EYE_COLOURS[(k * 2) % EYE_COLOURS.size()], "nose": [0, 2, 0, 1, 2][(k * 2) % 5],
		"glasses": 0, "earrings": 0, "pendant": 0, "hat": ""}
	if BROWN.has(hair) and role != "madama" and role != "pecadilla":
		o["face"] = BEARDS[k % BEARDS.size()]
	if not PECADOS.has(role) or role == "pecadilla":      # (the Pecadilla: a Danzante from the waist down)
		o["shoes"] = WHITE
		o["socks"] = BLACK if role == "capitan" else WHITE
	if role == "madama":
		o["shirt"] = WHITE
	if role == "escopetero":                              # (his own hair, a white shirt, and leather sandals over black stockings)
		o["shirt"] = WHITE
		o["hair"] = hair
		o["shoes"] = 0x8a5a30
	return o

## One of them, made and dressed under `parent`: a figure of chara.gd nobody else knows of (not a neighbour: it is
## not in the game's lists, it bumps into nothing and nothing bumps into it). Its meta "fiesta" is what dress() gave.
static func figure(parent: Node, role: String, n := 0) -> CharacterBody3D:
	var f = load("res://scripts/chara.gd").new()            # (load, not preload: chara.gd is the player's and every neighbour's, and knows nothing of this)
	f.merge_ok = true
	parent.add_child(f)
	f.setup(look(role, n))
	f.collision_layer = 0
	f.collision_mask = 0
	f.set_meta("fiesta", dress(f, role, n))
	return f

## Dresses a figure made with look(role, n). What it put on, for whoever moves it: {"role", "n", "careta": the mask
## (careta_up lifts it), "vara": the staff in the right hand or null, "mano_d", "mano_i": what each hand holds or
## null, "sitio_d", "sitio_i": where that hand is held, or null if it swings as anybody's (hold())}
## (The figure looks along +z, so its right hand is the one at -x: chara.gd's `_hl`, whatever that is called.)
static func dress(fig, role: String, n := 0) -> Dictionary:
	var w: Dictionary = WEAR[role]
	var out := {"role": role, "n": n, "careta": null, "vara": null, "mano_d": null, "mano_i": null, "sitio_d": null, "sitio_i": null}
	_wear(fig.inner, _mesh("cuerpo", w["cuerpo"], n), Vector3.ZERO, false)
	if w["cabeza"] != "":
		_wear(fig.neck, _mesh("cabeza", w["cabeza"], n), Vector3.ZERO, false)
	if w["careta"] != "":
		var mask := _wear(fig.neck, _mesh("careta", w["careta"], 0), HEAD, true)
		mask.name = "careta"
		out["careta"] = mask
	var sleeve := "" if PECADOS.has(role) else ("blanca" if role == "madama" or role == "escopetero" else "negra")
	if w["d"] == "escopeta":
		# his sleeve stays as the arm is; the shotgun turns in his hand (fiesta.gd): shut, or broken open to load it
		_hold(fig._hl, _mesh("mano", "manga", 0, -1, sleeve))
		out["mano_d"] = _hold(fig._hl, _mesh("mano", "escopeta", 0))
		(out["mano_d"] as Node3D).rotation.z = GUN_CARRY
		var open := _wear(out["mano_d"], _mesh("mano", "escopeta_abierta", 0), Vector3.ZERO, false)
		open.visible = false
		out["escopeta"] = [out["mano_d"].get_child(0), open]
	elif w["d"] != "":
		out["mano_d"] = _hold(fig._hl, _mesh("mano", w["d"], n, -1, sleeve))
	if w["i"] != "":
		out["mano_i"] = _hold(fig._hr, _mesh("mano", w["i"], n, 1, sleeve))
	var hx: float = fig._hx
	match String(w["d"]):
		"sonaja":
			out["sitio_d"] = Vector3(-hx + 0.02, 0.84, 0.22)
		"palillo":                                           # over the drum, one each side of its skin
			out["sitio_d"] = Vector3(-0.1, 0.78, 0.5)
			out["sitio_i"] = Vector3(0.34, 0.78, 0.46)
		"mazo":                                              # the mallet before the clapper
			out["sitio_d"] = Vector3(-0.2, 0.8, 0.44)
			out["sitio_i"] = Vector3(0.14, 0.74, 0.46)
		"castanuela":
			pass
		"correa":
			out["sitio_d"] = Vector3(-hx - 0.02, 0.7, 0.16)
		"escopeta":
			out["sitio_d"] = GUN_REST[0]
			out["sitio_i"] = GUN_REST[1]
		_:
			out["sitio_d"] = Vector3(-hx - 0.16, 0.78, 0.2)
			out["vara"] = out["mano_d"]
	if out["careta"] != null:
		careta_up(out, not PECADOS.has(role))
	fig.set_meta("fiesta", out)
	hold(fig)
	Parts.thin(fig.vis)
	return out

## After the figure's own animation (chara.gd anim) has put its hands where they swing: the hand that holds a staff,
## the sonaja or a drumstick goes back to where it is held (and `d_off`, `i_off` from there: a shake, a blow).
## Whoever moves one of them calls this each time.
static func hold(fig, d_off := Vector3.ZERO, i_off := Vector3.ZERO) -> void:
	var worn: Dictionary = fig.get_meta("fiesta", {})
	if worn.get("sitio_d") != null:
		var at: Vector3 = (worn["sitio_d"] as Vector3) + d_off
		if not (fig._hl.position as Vector3).is_equal_approx(at):
			fig._hl.position = at
	if worn.get("sitio_i") != null:
		var at2: Vector3 = (worn["sitio_i"] as Vector3) + i_off
		if not (fig._hr.position as Vector3).is_equal_approx(at2):
			fig._hr.position = at2

## the shotgun broken open (to load it), or shut
static func gun_open(worn: Dictionary, open: bool) -> void:
	var both: Array = worn.get("escopeta", [])
	if both.size() == 2 and (both[1] as Node3D).visible != open:
		(both[0] as Node3D).visible = not open
		(both[1] as Node3D).visible = open

## the mask up on the forehead, or down over the face
static func careta_up(worn: Dictionary, up: bool) -> void:
	var mask = worn["careta"]
	if mask != null and (mask.rotation.x < -0.5) != up:
		mask.rotation.x = MASK_UP if up else 0.0

static func is_careta_up(worn: Dictionary) -> bool:
	return worn["careta"] != null and (worn["careta"] as Node3D).rotation.x < -0.5

static func _wear(holder: Node3D, m: Mesh, at: Vector3, gloss: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = _paint(gloss)
	mi.position = at
	holder.add_child(mi)
	return mi

## in a hand: the hand is a ball scaled down, what it holds is not
static func _hold(hand: Node3D, m: Mesh) -> Node3D:
	var h := Node3D.new()
	h.scale = Vector3.ONE / HAND
	hand.add_child(h)
	_wear(h, m, Vector3.ZERO, false)
	return h

static func _paint(gloss: bool) -> StandardMaterial3D:
	if not _paints.has(gloss):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.32 if gloss else 1.0
		m.rim_enabled = true            # (as parts.gd's own: the soft light edge of everything in the town)
		m.rim = 0.35
		m.rim_tint = 0.6
		_paints[gloss] = m
	return _paints[gloss]

## The mesh of a piece: `part` is the holder ("cuerpo", "cabeza", "careta", "mano"), `make` which one of them, `n`
## whose (it comes in as many kinds as MANY says); for a hand, `side` (-1 the right, at -x; 1 the left) and its sleeve.
static func _mesh(part: String, make: String, n: int, side := 0, sleeve := "") -> Mesh:
	n = posmod(n, int(MANY.get(make, 1)))
	var key := "%s|%s|%d|%d|%s" % [part, make, n, side, sleeve]
	if _made.has(key):
		return _made[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match part:
		"cuerpo":
			match make:
				"danzante", "cordel", "tambor":
					_danzante_body(st, n, make)
				"capitan", "alcalde":
					_officer_body(st, make == "alcalde")
				"madama":
					_madama_body(st)
				"pecadilla":
					_pecadilla_body(st)
				"escopetero":
					_gunman_body(st)
				_:
					_pecado_body(st, n, make)
		"cabeza":
			_head(st, make, n)
		"careta":
			if make == "cerdo":
				_pig_mask(st)
			else:
				_red_mask(st, make)
		"mano":
			if sleeve != "":
				_sleeve(st, float(side), WHITE if sleeve == "blanca" else BLACK, make in ["palillo", "mazo", "porra", "manga"])
			match make:
				"escopeta", "escopeta_abierta":
					_shotgun(st, make == "escopeta_abierta")
				"vara":
					_vara(st, n, false)
				"vara_mayor":
					_vara(st, n, true)
				"vara_capitan":
					_short_vara(st, "capitan")
				"vara_alcalde":
					_short_vara(st, "alcalde")
				"vara_pecadilla":
					_short_vara(st, "pecadilla")
				"sonaja":
					_sonaja(st, n)
				"panuelo":
					_put(st, "cone", 0xd9dde2, Vector3(0, -0.215, -0.004), Vector3(0.175, 0.39, 0.012), Vector3(0, 0, PI))      # (its edge, a shade darker: white on white trousers)
					_put(st, "cone", LACE, Vector3(0, -0.2, 0.004), Vector3(0.155, 0.35, 0.014), Vector3(0, 0, PI))
				"palillo":
					_put(st, "cyl", WOOD, Vector3(0, -0.06, 0.1), Vector3(0.012, 0.3, 0.012), Vector3(1.0, 0, 0))
					_put(st, "ball", WOOD, Vector3(0, -0.14, 0.225), Vector3.ONE * 0.022)
				"mazo":
					_put(st, "cyl", WOOD, Vector3(0, 0.0, 0.1), Vector3(0.014, 0.3, 0.014), Vector3(PI / 2.0, 0, 0))
					_put(st, "cyl", 0x8a6238, Vector3(0, 0.0, 0.26), Vector3(0.045, 0.13, 0.045), Vector3(0, 0, PI / 2.0))
				"porra":                                     # two boards in the shape of a big castanet, their mouths up
					for k in range(2):
						_put(st, "ball", 0x8a6238 if k == 0 else 0x9c7242, Vector3(0, 0.1, 0.03 + (k * 2 - 1) * 0.024), Vector3(0.11, 0.17, 0.02), Vector3((k * 2 - 1) * 0.1, 0, 0))
					_put(st, "ball", RED, Vector3(0, -0.04, 0.03), Vector3(0.03, 0.03, 0.04))
				"castanuela":
					for k in range(2):
						_put(st, "ball", 0x3a2418, Vector3(0, -0.07, 0.03 + (k * 2 - 1) * 0.02), Vector3(0.05, 0.062, 0.018), Vector3((k * 2 - 1) * 0.16, 0, 0))
					_put(st, "ball", RED, Vector3(0, -0.005, 0.03), Vector3(0.02, 0.02, 0.03))
				"correa":                                    # a leather strap, doubled
					for k in range(2):
						_put(st, "box", 0x5a3a22, Vector3((k * 2 - 1) * 0.022, -0.2, 0.02), Vector3(0.012, 0.52, 0.05), Vector3(0, 0, (k * 2 - 1) * 0.04))
					_put(st, "ball", 0x5a3a22, Vector3(0, -0.46, 0.02), Vector3(0.032, 0.03, 0.026))
					_put(st, "box", GOLD, Vector3(0.024, 0.02, 0.02), Vector3(0.02, 0.05, 0.06))
	st.index()
	var m := st.commit()
	_made[key] = m
	return m

# ---------------- putting pieces into a mesh ----------------

## one of parts.gd's primitives, painted `hex`: where, how big, turned how (as a node's position, scale and rotation)
static func _put(st: SurfaceTool, kind: String, hex: int, pos: Vector3, scl: Vector3, rot := Vector3.ZERO) -> void:
	if not _prims.has(kind):
		_prims[kind] = Parts.mesh(kind).surface_get_arrays(0)
	var a: Array = _prims[kind]
	var b := Basis.from_euler(rot) * Basis.from_scale(scl)
	var nb := b.inverse().transposed()
	var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ns: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	st.set_color(Parts.col(hex))
	for k in ix:
		st.set_normal((nb * ns[k]).normalized())
		st.add_vertex(b * vs[k] + pos)

## the body's radius at a height (chara.gd _r, at build 1), at one of its twelve edges
static func _r(y: float) -> float:
	return 0.44 - (y - 0.245) * 0.18667

## ...and at any angle round it (0: the front, towards the right hand): it has twelve flat sides
static func _r_at(y: float, ang: float) -> float:
	var sector := fposmod(ang, TAU / 12.0) - TAU / 24.0
	return _r(y) * (cos(TAU / 24.0) / cos(sector))

## a piece lying on the body's side at `ang` round it and `y` up it; `roll` turns it in its own plane
static func _on_body(st: SurfaceTool, kind: String, hex: int, ang: float, y: float, scl: Vector3, roll := 0.0, lift := 0.012) -> void:
	var r := _r_at(y, ang) + lift
	_put(st, kind, hex, Vector3(sin(ang) * r, y, cos(ang) * r), scl, Vector3(-SLOPE, ang, roll))

## a piece on the head: `yaw` round it from the front, `pitch` up from its middle
static func _on_head(st: SurfaceTool, kind: String, hex: int, yaw: float, pitch: float, scl: Vector3, lift := 0.0, roll := 0.0) -> void:
	var b := Basis.from_euler(Vector3(-pitch, yaw, 0.0))
	_put(st, kind, hex, HEAD + b * Vector3(0, 0, HEAD_R + lift), scl, Vector3(-pitch, yaw, roll))

## A sheet turned round the figure's axis: `profile` is [radius, height] from one edge to the other, from the angle a0
## to a1 (0: the front), flat-faced, with both its sides.
static func _sweep(st: SurfaceTool, hex: int, profile: Array, a0: float, a1: float, segs: int, at := Vector3.ZERO) -> void:
	st.set_color(Parts.col(hex))
	for s in range(segs):
		var b0 := lerpf(a0, a1, float(s) / segs)
		var b1 := lerpf(a0, a1, float(s + 1) / segs)
		for k in range(profile.size() - 1):
			var p0: Vector2 = profile[k]
			var p1: Vector2 = profile[k + 1]
			var q := [at + Vector3(sin(b0) * p0.x, p0.y, cos(b0) * p0.x), at + Vector3(sin(b1) * p0.x, p0.y, cos(b1) * p0.x),
				at + Vector3(sin(b1) * p1.x, p1.y, cos(b1) * p1.x), at + Vector3(sin(b0) * p1.x, p1.y, cos(b0) * p1.x)]
			var nrm: Vector3 = ((q[2] as Vector3) - (q[0] as Vector3)).cross((q[1] as Vector3) - (q[0] as Vector3))
			if nrm.length_squared() < 0.0000001:
				nrm = ((q[3] as Vector3) - (q[0] as Vector3)).cross((q[2] as Vector3) - (q[0] as Vector3))
			nrm = nrm.normalized()
			for t: int in [0, 1, 2, 0, 2, 3]:
				st.set_normal(nrm)
				st.add_vertex(q[t])
			for t: int in [0, 2, 1, 0, 3, 2]:
				st.set_normal(-nrm)
				st.add_vertex(q[t])

## a flat ring facing the front, upright: from r0 to r1 round `centre`, from the angle a0 to a1 (0: straight up), with
## both its sides and a scalloped edge
static func _fan(st: SurfaceTool, hex: int, centre: Vector3, r0: float, r1: float, a0: float, a1: float, segs: int) -> void:
	st.set_color(Parts.col(hex))
	for s in range(segs):
		var b0 := lerpf(a0, a1, float(s) / segs)
		var b1 := lerpf(a0, a1, float(s + 1) / segs)
		var bm := (b0 + b1) / 2.0
		var q := [centre + Vector3(sin(b0) * r0, cos(b0) * r0, 0), centre + Vector3(sin(b1) * r0, cos(b1) * r0, 0),
			centre + Vector3(sin(b1) * r1, cos(b1) * r1, 0), centre + Vector3(sin(bm) * r1 * 1.07, cos(bm) * r1 * 1.07, 0), centre + Vector3(sin(b0) * r1, cos(b0) * r1, 0)]
		for t: int in [0, 1, 2, 0, 2, 3, 0, 3, 4]:
			st.set_normal(Vector3(0, 0, 1))
			st.add_vertex(q[t])
		for t: int in [0, 2, 1, 0, 3, 2, 0, 4, 3]:
			st.set_normal(Vector3(0, 0, -1))
			st.add_vertex(q[t])

## a hoop round the body from y0 to y1, `extra` out from it (its twelve sides over the body's)
static func _hoop(st: SurfaceTool, hex: int, y0: float, y1: float, extra: float, a0 := 0.0, a1 := TAU) -> void:
	_sweep(st, hex, [Vector2(_r(y1) + extra, y1), Vector2(_r(y0) + extra, y0)], a0, a1, int(round((a1 - a0) / (TAU / 12.0))))

## the valona: the starched lace collar over the shoulders, `gap` open at the front (radians to each side); `out` how
## far it comes out over them (0.52 a Pecado's, down to the chest; less a Danzante's, whose jacket shows under it)
static func _valona(st: SurfaceTool, gap: float, out := 0.52) -> void:
	var low := 1.0 - (out - 0.3) * 0.95
	_sweep(st, LACE, [Vector2(0.3, 1.0), Vector2(0.37, 0.975), Vector2(out, low)], gap, TAU - gap, 12)
	_sweep(st, WHITE, [Vector2(out, low), Vector2(out + 0.015, low - 0.025)], gap, TAU - gap, 12)        # its edge of lace
	var mid := (0.37 + out) / 2.0 + 0.024
	for k in range(12):                                                                               # (the lace's holes)
		var a := gap + (TAU - gap * 2.0) * (float(k) + 0.5) / 12.0
		_put(st, "box", 0xcfd6dc, Vector3(sin(a) * mid, low + (out - mid) * 1.2 + 0.03, cos(a) * mid), Vector3(0.03, 0.03, 0.012), Vector3(-0.68, a, 0.78))

## a ruff: a ribbon gathered round a pole at `y`, `r` across, its edge going in and out and up and down, in two
## colours by turns and with both its sides
static func _ruff(st: SurfaceTool, hex_a: int, hex_b: int, y: float, r: float, turn: float) -> void:
	var n := 12
	var top := Vector3(0, y + r * 0.45, 0)
	for k in range(n):
		var a0 := turn + k * TAU / n
		var a1 := turn + (k + 1) * TAU / n
		var r0 := r * (1.0 if k % 2 == 0 else 0.72)
		var r1 := r * (1.0 if (k + 1) % 2 == 0 else 0.72)
		var p0 := Vector3(sin(a0) * r0, y + (0.0 if k % 2 == 0 else r * 0.22), cos(a0) * r0)
		var p1 := Vector3(sin(a1) * r1, y + (0.0 if (k + 1) % 2 == 0 else r * 0.22), cos(a1) * r1)
		var nrm := (p1 - top).cross(p0 - top).normalized()
		st.set_color(Parts.col(hex_a if k % 2 == 0 else hex_b))
		for v: Vector3 in [top, p0, p1]:
			st.set_normal(nrm)
			st.add_vertex(v)
		for v: Vector3 in [top, p1, p0]:
			st.set_normal(-nrm)
			st.add_vertex(v)

## a jacket's or a blouse's sleeve, from the hand up towards the shoulder, and its white cuff (the hand is at the
## origin; `side` -1 the right hand, at -x); `before`: of a hand held out before the body, so back towards it
static func _sleeve(st: SurfaceTool, side: float, hex: int, before := false) -> void:
	if before:
		_put(st, "cyl", hex, Vector3(-side * 0.02, 0.06, -0.15), Vector3(0.064, 0.25, 0.064), Vector3(-1.15, 0, side * 0.15))
		_put(st, "cyl", LACE, Vector3(0.0, 0.015, -0.045), Vector3(0.068, 0.03, 0.068), Vector3(-1.15, 0, side * 0.15))
		return
	_put(st, "cyl", hex, Vector3(-side * 0.068, 0.17, -0.01), Vector3(0.064, 0.27, 0.064), Vector3(0, 0, side * 0.42))
	_put(st, "cyl", LACE, Vector3(-side * 0.012, 0.045, 0.0), Vector3(0.068, 0.03, 0.068), Vector3(0, 0, side * 0.42))

# ---------------- the bodies ----------------

## the white trousers of a Danzante, from the knee to the hip: ribbons crossed in diamonds at the knee, lace at the hems
static func _trousers(st: SurfaceTool, n: int, bells := false) -> void:
	var ca: int = CINTAS[n % 6]
	var cb: int = CINTAS[(n + 2) % 6]
	var cc: int = CINTAS[(n + 4) % 6]
	_hoop(st, WHITE, 0.245, 0.52, 0.01)
	_hoop(st, LACE, 0.245, 0.29, 0.024)
	_hoop(st, ca, 0.462, 0.482, 0.017)
	_hoop(st, cb, 0.332, 0.352, 0.017)
	for k in range(12):                                   # the diamonds: two ribbons crossed on each of the body's sides
		var a := TAU / 24.0 + k * TAU / 12.0
		_on_body(st, "box", ca if k % 2 == 0 else cc, a, 0.407, Vector3(0.018, 0.235, 0.008), 1.1, 0.016)
		_on_body(st, "box", cb if k % 2 == 0 else ca, a, 0.407, Vector3(0.018, 0.235, 0.008), -1.1, 0.02)
		if bells:                                         # (the Pecadilla's little bells under the knee)
			_on_body(st, "ball", GOLD, a, 0.305, Vector3(0.017, 0.017, 0.014), 0.0, 0.03)

## A Danzante: white trousers, a black jacket open on the white shirt, the valona over the shoulders, a silk ribbon
## down the chest, a white handkerchief in a point from the left hip to the knee. `make`: "cordel" has a hemp rope
## across the chest, "tambor" the drum hung before him.
static func _danzante_body(st: SurfaceTool, n: int, make: String) -> void:
	var cc: int = CINTAS[(n + 4) % 6]
	_trousers(st, n)
	_on_body(st, "box", WHITE, 0.0, 0.68, Vector3(0.075, 0.3, 0.02))                # the shirt, where the jacket opens
	for k in range(3):                                                            # ...and the jacket's buttons beside it
		_on_body(st, "ball", GOLD, 0.2, 0.58 + k * 0.07, Vector3(0.013, 0.013, 0.01), 0.0, 0.004)
	_valona(st, 0.0, 0.46)
	for side: float in [-1.0, 1.0]:                       # the ribbon of silk, its two ends down the chest
		_on_body(st, "box", cc, side * 0.19, 0.72, Vector3(0.04, 0.2, 0.012), side * -0.2, 0.024)
	# the handkerchief at the left hip (+x): flat on the side, its point at the knee
	_on_body(st, "cone", 0xd3d8de, 0.98, 0.425, Vector3(0.12, 0.37, 0.012), PI, 0.022)
	_on_body(st, "cone", LACE, 0.98, 0.435, Vector3(0.105, 0.33, 0.014), PI, 0.03)
	if make == "cordel":
		for k in range(7):
			var t := k / 6.0
			_on_body(st, "box", ROPE if k % 2 == 0 else 0xa58648, lerpf(-0.75, 1.0, t), lerpf(0.86, 0.53, t), Vector3(0.028, 0.15, 0.024), -1.05, 0.03)
		_on_body(st, "ring", ROPE, 1.05, 0.5, Vector3(0.07, 0.03, 0.07), 0.0, 0.05)
	elif make == "tambor":
		var at := Vector3(0.12, 0.6, 0.5)
		var turn := Vector3(0.95, 0.0, 0.0)                # (its skin looks up and forward)
		var ax := Basis.from_euler(turn) * Vector3.UP
		_put(st, "cyl", 0xb07a3a, at, Vector3(0.21, 0.26, 0.21), turn)
		for e: float in [-1.0, 1.0]:
			_put(st, "cyl", 0xf0e6cf, at + ax * e * 0.132, Vector3(0.2, 0.012, 0.2), turn)
			_put(st, "cyl", RED, at + ax * e * 0.118, Vector3(0.222, 0.03, 0.222), turn)
		for k in range(8):                                # its cords, in zigzag from rim to rim
			var a := k * TAU / 8.0
			var side := Basis.from_euler(turn) * Vector3(sin(a) * 0.214, 0.0, cos(a) * 0.214)
			_put(st, "box", 0xf0e6cf, at + side, Vector3(0.012, 0.22, 0.008), turn + Vector3(0, 0, 0.0))
		_on_body(st, "box", 0x5a3a22, -0.2, 0.74, Vector3(0.035, 0.34, 0.012), 0.5, 0.03)     # its strap, over the shoulder

## The Capitán and the Alcalde: Danzantes in short black breeches, a sash (red the one, blue the other) knotted at
## the left, the same jacket, valona and ribbon.
static func _officer_body(st: SurfaceTool, alcalde: bool) -> void:
	var sash: int = BLUE if alcalde else RED
	_on_body(st, "box", WHITE, 0.0, 0.76, Vector3(0.075, 0.2, 0.02))
	_valona(st, 0.0, 0.46)
	for side: float in [-1.0, 1.0]:
		_on_body(st, "box", CINTAS[1] if alcalde else CINTAS[2], side * 0.19, 0.76, Vector3(0.04, 0.16, 0.012), side * -0.2, 0.024)
		for k in range(3):                                # the breeches' gold buttons
			_on_body(st, "ball", GOLD, side * (PI / 2.0 + 0.12), 0.3 + k * 0.075, Vector3(0.02, 0.02, 0.012), 0.0, 0.004)
	_hoop(st, sash, 0.545, 0.665, 0.016)
	_on_body(st, "ball", sash, 1.25, 0.6, Vector3(0.07, 0.065, 0.05), 0.0, 0.03)
	for k in range(2):
		_on_body(st, "box", sash, 1.25 + k * 0.2, 0.42 - k * 0.03, Vector3(0.06, 0.3, 0.014), -0.08 + k * 0.2, 0.03)
	_hoop(st, LACE, 0.245, 0.27, 0.014)                   # (the breeches' hems)

## The Madama: a man dressed as a woman, in a hooped skirt the colour of saffron over white petticoats, a white
## blouse and the valona.
static func _madama_body(st: SurfaceTool) -> void:
	_sweep(st, SAFFRON, [Vector2(0.37, 0.67), Vector2(0.5, 0.61), Vector2(0.64, 0.43), Vector2(0.7, 0.2)], 0.0, TAU, 16)
	_sweep(st, 0xb9780f, [Vector2(0.683, 0.3), Vector2(0.701, 0.24)], 0.0, TAU, 16)          # a band near its hem
	_sweep(st, 0xb9780f, [Vector2(0.598, 0.5), Vector2(0.618, 0.47)], 0.0, TAU, 16)
	_sweep(st, LACE, [Vector2(0.69, 0.2), Vector2(0.655, 0.13)], 0.0, TAU, 16)                # the petticoat under it
	for k in range(12):                                   # little flowers embroidered on it
		var a := (k + 0.5) * TAU / 12.0
		var r: float = 0.662 if k % 2 == 0 else 0.572
		_put(st, "ball", LACE if k % 3 != 0 else 0xf2a6c0, Vector3(sin(a) * r, 0.37 if k % 2 == 0 else 0.53, cos(a) * r), Vector3(0.024, 0.024, 0.012), Vector3(0, a, 0))
	_hoop(st, 0xb9780f, 0.645, 0.7, 0.014)                # its waist
	_valona(st, 0.0, 0.46)
	for side: float in [-1.0, 1.0]:
		_on_body(st, "box", RED, side * 0.19, 0.76, Vector3(0.04, 0.14, 0.012), side * -0.2, 0.024)

## A Pecado: black from the shoulders to the knee, gold buttons down the sides, a sash knotted at the left with its
## ends hanging, wool pompoms (madroños) on cords down the front of the legs, a ribbon crossed on the chest, the
## valona open at the front. The Pecado Mayor ("pecado_mayor"): the same all in black, the sash blue and the ribbon
## violet, the pompoms at the hips. El de la Correa ("correa"): as the Pecado Mayor, in red.
static func _pecado_body(st: SurfaceTool, n: int, make: String) -> void:
	var mayor := make == "pecado_mayor"
	var sash: int = BLUE if mayor else RED
	var ribbon: int = VIOLET if mayor else RED
	_on_body(st, "box", WHITE, 0.0, 0.8, Vector3(0.13, 0.3, 0.02))                 # the white shirt
	for side: float in [-1.0, 1.0]:
		_on_body(st, "box", ribbon, side * 0.17, 0.79, Vector3(0.055, 0.3, 0.014), side * 0.5, 0.024)      # the ribbon crossed on the chest
		for k in range(3):                                # the breeches' gold buttons
			_on_body(st, "ball", GOLD, side * (PI / 2.0 + 0.12), 0.3 + k * 0.075, Vector3(0.02, 0.02, 0.012), 0.0, 0.004)
		_on_body(st, "ball", CINTAS[(n + (1 if side > 0.0 else 3)) % 6], side * 0.42, 0.262, Vector3(0.036, 0.03, 0.022), 0.0, 0.008)      # the garters' rosettes
	_valona(st, 0.5)
	_hoop(st, sash, 0.555, 0.685, 0.016)
	_on_body(st, "ball", sash, 1.25, 0.62, Vector3(0.07, 0.065, 0.05), 0.0, 0.03)                    # its knot, at the left (+x)
	for k in range(2):
		_on_body(st, "box", sash, 1.25 + k * 0.2, 0.44 - k * 0.03, Vector3(0.06, 0.3, 0.014), -0.08 + k * 0.2, 0.03)
	# the madroños: from the sash, a cord down the front of each leg (at the hips, the Pecado Mayor's) and its bunch
	# of wool pompoms at the end
	var out: float = 0.95 if make != "pecado" else 0.5
	for side: float in [-1.0, 1.0]:
		var a := side * out
		_on_body(st, "box", 0x4a3a30, a, 0.475, Vector3(0.01, 0.17, 0.008), 0.0, 0.03)
		for k in range(5):
			var hex: int = ([BLUE, VIOLET, 0x2b2b33, BLUE, VIOLET][k]) if mayor else CINTAS[(n + int(side + 1.0) + k * 2) % 6]
			var da: float = [0.0, -0.09, 0.09, -0.045, 0.045][k]
			var y: float = [0.39, 0.345, 0.345, 0.285, 0.285][k]
			_on_body(st, "ball", hex, a + da, y, Vector3(0.04, 0.04, 0.036), 0.0, 0.04)

## The gunman, in hunting clothes: a white shirt, its sleeves and collar showing, under a black waistcoat cut short
## at the waist and open down the front; black shorts to over the knee, the bare knee, and black stockings below it;
## and across his chest the strap of the leather pouch he carries his cartridges in, at his left hip.
static func _gunman_body(st: SurfaceTool) -> void:
	_hoop(st, BLACK, 0.64, 0.955, 0.014, 0.27, TAU - 0.27)                         # the waistcoat: the shirt shows between its fronts...
	_hoop(st, LACE, 0.93, 0.995, 0.024)                                            # ...and at the collar, over it
	for side: float in [-1.0, 1.0]:
		_on_body(st, "cone", LACE, side * 0.2, 0.945, Vector3(0.07, 0.09, 0.012), side * 0.5 + PI, 0.03)      # (its points)
	for k in range(3):                                                            # the waistcoat's buttons
		_on_body(st, "ball", 0x8a8f98, 0.33, 0.69 + k * 0.08, Vector3(0.014, 0.014, 0.01), 0.0, 0.022)
	_hoop(st, 0x5a3a22, 0.555, 0.595, 0.014)                                       # a belt, under the shirt's waist
	_on_body(st, "box", 0xb9a04a, 0.0, 0.575, Vector3(0.05, 0.05, 0.016), 0.0, 0.028)
	_hoop(st, BLACK, 0.385, 0.556, 0.01)                                           # the shorts
	_hoop(st, 0x2e2e36, 0.385, 0.405, 0.014)                                       # (their hems)
	_hoop(st, int(look("escopetero")["skin"]), 0.325, 0.386, 0.004)                # the knee
	_hoop(st, BLACK, 0.245, 0.326, 0.008)                                          # the stockings
	for k in range(7):                                                            # the pouch's strap, from the right shoulder down to the left hip
		var f := k / 6.0
		_on_body(st, "box", 0x7a4a26, lerpf(-0.5, 0.95, f), lerpf(0.94, 0.6, f), Vector3(0.05, 0.1, 0.014), 0.62, 0.03)
	_on_body(st, "box", 0x8a5a30, 1.15, 0.5, Vector3(0.2, 0.17, 0.07), 0.0, 0.05)  # the pouch
	_on_body(st, "box", 0x6b4424, 1.15, 0.555, Vector3(0.21, 0.07, 0.076), 0.0, 0.052)      # its flap
	_on_body(st, "ball", 0xb9a04a, 1.15, 0.515, Vector3(0.016, 0.016, 0.012), 0.0, 0.092)

## A double-barrelled shotgun, held by its grip (the hand is at the origin, the barrels go up from it). `open`: broken
## open at its hinge, the barrels dropped forward.
static func _shotgun(st: SurfaceTool, open: bool) -> void:
	_put(st, "box", 0x6b4424, Vector3(0, -0.2, -0.035), Vector3(0.04, 0.36, 0.085), Vector3(0.16, 0, 0))       # the stock
	_put(st, "box", 0x5a3a22, Vector3(0, -0.375, -0.062), Vector3(0.044, 0.03, 0.11), Vector3(0.16, 0, 0))     # its butt
	_put(st, "box", 0x3a3d44, Vector3(0, 0.03, 0), Vector3(0.046, 0.16, 0.062))                               # the action
	var hinge := Vector3(0, 0.11, 0.012)
	var turn := Basis.from_euler(Vector3(0.78 if open else 0.0, 0, 0))
	for side: float in [-1.0, 1.0]:
		_put(st, "cyl", 0x2c2e33, hinge + turn * Vector3(side * 0.018, 0.365, 0), Vector3(0.017, 0.73, 0.017), Vector3(0.78 if open else 0.0, 0, 0))
		if open:                                             # the cartridges' brass, at the breech
			_put(st, "cyl", 0xc9a23a, hinge + turn * Vector3(side * 0.018, 0.012, 0), Vector3(0.014, 0.03, 0.014), Vector3(0.78, 0, 0))
	_put(st, "box", 0x6b4424, hinge + turn * Vector3(0, 0.17, 0.026), Vector3(0.048, 0.24, 0.03), Vector3(0.78 if open else 0.0, 0, 0))      # the fore-end

## La Pecadilla: a Danzante from the waist down, with little bells under the knee; black from there up, a blue
## ribbon on the chest, the valona open at the front.
static func _pecadilla_body(st: SurfaceTool) -> void:
	_trousers(st, 1, true)
	_on_body(st, "box", WHITE, 0.0, 0.8, Vector3(0.11, 0.3, 0.02))
	for side: float in [-1.0, 1.0]:
		_on_body(st, "box", 0x8fc0ea, side * 0.17, 0.77, Vector3(0.05, 0.32, 0.014), side * 0.42, 0.024)
	_on_body(st, "ball", GOLD, 0.0, 0.6, Vector3(0.035, 0.035, 0.02), 0.0, 0.03)
	_valona(st, 0.5)

# ---------------- the heads ----------------

## What stays on the head whether the mask is up or down: the garvineta (the white band on the forehead), the cloth
## down the back (the serenero), and for the Pecados the frill of lace round the face and the cloth flowers on top.
static func _head(st: SurfaceTool, make: String, n: int) -> void:
	_sweep(st, WHITE, [Vector2(0.445, 1.655), Vector2(0.476, 1.56)], 0.0, TAU, 18)
	var back := PI
	if make == "danzante":
		# a pale embroidered cloth, down the back to the waist
		_sweep(st, PALE[n % 3], [Vector2(0.2, 1.87), Vector2(0.42, 1.74), Vector2(0.53, 1.5), Vector2(0.535, 1.3), Vector2(0.5, 1.08), Vector2(0.47, 0.86), Vector2(0.48, 0.7)], back - 1.2, back + 1.2, 8)
		for k in range(5):
			var a := back + (k - 2) * 0.2
			_put(st, "ball", CINTAS[(n + k) % 6], Vector3(sin(a) * 0.482, 0.86 + absf(k - 2) * 0.05, cos(a) * 0.482), Vector3(0.03, 0.03, 0.02), Vector3(0, a, 0))
		return
	if make == "madama":
		# a white toca over the head, to the shoulders, and a bow on it
		_sweep(st, LACE, [Vector2(0.2, 1.87), Vector2(0.42, 1.74), Vector2(0.53, 1.5), Vector2(0.54, 1.3), Vector2(0.52, 1.1), Vector2(0.55, 0.96)], back - 1.45, back + 1.45, 10)
		_on_head(st, "ball", RED, -0.9, 0.62, Vector3(0.07, 0.07, 0.03), 0.04)
		_on_head(st, "ball", GOLD, -0.9, 0.62, Vector3(0.028, 0.028, 0.024), 0.06)
		return
	var mayor := make == "pecado_mayor"
	var cloth: int = SERENEROS[n % SERENEROS.size()]
	match make:
		"pecado_mayor":
			cloth = BLACK
		"correa":
			cloth = 0xb81f1b
		"pecadilla":
			cloth = 0x2a2a33
	# a mantle of silk, each their own colour, down the back to behind the knees
	_sweep(st, cloth, [Vector2(0.2, 1.87), Vector2(0.42, 1.74), Vector2(0.53, 1.5), Vector2(0.54, 1.3), Vector2(0.52, 1.05), Vector2(0.5, 0.8), Vector2(0.5, 0.55), Vector2(0.53, 0.3)], back - 1.3, back + 1.3, 8)
	if make == "pecado":                                  # its embroidery, by hand: a gold chalice with its host, or a bunch of flowers tied with a bow; little flowers under it
		if n % 2 == 0:
			_put(st, "cone", GOLD, Vector3(0, 1.06, -0.532), Vector3(0.075, 0.13, 0.012), Vector3(PI, 0, 0))     # the cup (a cone, its point down)
			_put(st, "box", GOLD, Vector3(0, 0.92, -0.528), Vector3(0.022, 0.17, 0.012))
			_put(st, "ball", GOLD, Vector3(0, 0.93, -0.528), Vector3(0.032, 0.026, 0.012))
			_put(st, "cone", GOLD, Vector3(0, 0.8, -0.522), Vector3(0.07, 0.06, 0.012))
			_put(st, "ball", WHITE, Vector3(0, 1.2, -0.544), Vector3(0.04, 0.04, 0.01))
		else:
			for k in range(3):
				var lean := (k - 1) * 0.5
				_put(st, "box", 0x3c8f3a, Vector3(sin(lean) * 0.08, 0.98, -0.528), Vector3(0.014, 0.26, 0.01), Vector3(0, 0, -lean))
				_put(st, "ball", [0x8a4fc0, 0xe0b030, 0xe86aa6][k], Vector3(sin(lean) * 0.2, 1.11, -0.54), Vector3(0.05, 0.05, 0.014))
			_put(st, "ball", 0x2f7fd0, Vector3(-0.045, 0.86, -0.524), Vector3(0.045, 0.028, 0.012))
			_put(st, "ball", 0x2f7fd0, Vector3(0.045, 0.86, -0.524), Vector3(0.045, 0.028, 0.012))
		for side: float in [-1.0, 1.0]:
			var a := back + side * 0.4
			_put(st, "ball", [0xe86aa6, 0xd8321e, 0x8a4fc0][n % 3], Vector3(sin(a) * 0.505, 0.62, cos(a) * 0.505), Vector3(0.05, 0.05, 0.02), Vector3(0, a, 0))
			_put(st, "ball", GOLD, Vector3(sin(a) * 0.518, 0.62, cos(a) * 0.518), Vector3(0.022, 0.022, 0.014), Vector3(0, a, 0))
	else:                                                 # Maltese crosses, white: three, or the Pecadilla's one
		var ys := [1.22, 0.86, 0.5]
		var zs := [0.545, 0.515, 0.516]
		for k in range(3):
			if make != "pecadilla" or k == 1:
				_maltese(st, WHITE, Vector3(0, float(ys[k]), -float(zs[k])), 0.11 if make != "pecadilla" else 0.15)
	# the frill of white lace round the face, behind the mask
	_fan(st, LACE, HEAD + Vector3(0, 0.02, 0.1), 0.4, 0.6, -2.2, 2.2, 14)
	# cloth flowers and bows on top
	var tops: Array = [BLUE, VIOLET, LACE, BLUE, VIOLET, BLACK, LACE] if mayor else [CINTAS[n % 6], CINTAS[(n + 1) % 6], CINTAS[(n + 2) % 6], CINTAS[(n + 3) % 6], CINTAS[(n + 4) % 6], CINTAS[(n + 5) % 6], LACE]
	if make == "pecadilla":
		tops = [0xf2c230, 0xf2a6c0, LACE, 0xf2c230, 0xf2a6c0, LACE, 0xf2c230]
	for k in range(7):
		var yaw := (k - 3) * 0.27
		_on_head(st, "ball", tops[k], yaw, 1.02 + (0.14 if k % 2 == 0 else 0.0), Vector3(0.085, 0.085, 0.07), 0.035)
	_on_head(st, "ball", 0xf2c230 if not mayor else LACE, -0.95, 0.52, Vector3(0.11, 0.11, 0.035), 0.05)       # a big cloth flower at the side
	_on_head(st, "ball", GOLD if not mayor else BLUE, -0.95, 0.52, Vector3(0.045, 0.045, 0.03), 0.08)

## a Maltese cross lying on the back (facing -z): four arms that widen outwards
static func _maltese(st: SurfaceTool, hex: int, at: Vector3, size: float) -> void:
	for k in range(4):
		var roll := k * PI / 2.0
		var b := Basis.from_euler(Vector3(0, 0, roll))
		_put(st, "cone", hex, at + b * Vector3(0, size * 0.5, 0), Vector3(size * 0.42, size, 0.012), Vector3(0, 0, roll + PI))

# ---------------- the masks (made about the middle of the head) ----------------

## The red mask of both brotherhoods: lacquered, with black hair, brows, moustache and beard spotted white and red.
## "nariz", a Danzante's: a big arched nose. "cuernos", a Pecado's: a short straight one and two little horns, each
## with its bow (the periquetes). "chata", the Madama's and the Pecadilla's: flat-nosed, round-eyed, a mouth of teeth.
static func _red_mask(st: SurfaceTool, make: String) -> void:
	_put(st, "head", RED, Vector3(0, -0.02, 0.33), Vector3(0.86, 0.92, 0.48))
	match make:
		"cuernos":
			_put(st, "ball", RED, Vector3(0, -0.03, 0.6), Vector3(0.062, 0.115, 0.07))
			for side: float in [-1.0, 1.0]:
				_put(st, "cone", 0xa91915, Vector3(side * 0.305, 0.47, 0.4), Vector3(0.078, 0.31, 0.078), Vector3(0.25, 0, side * -0.45))
				for e: float in [-1.0, 1.0]:              # its bow: two loops and their knot
					_put(st, "ball", CINTAS[(1 if side > 0.0 else 3) + (0 if e > 0.0 else 1)], Vector3(side * 0.29 + e * 0.062, 0.435 + e * side * 0.02, 0.462), Vector3(0.058, 0.04, 0.02), Vector3(0, 0, e * 0.5))
				_put(st, "ball", LACE, Vector3(side * 0.29, 0.435, 0.474), Vector3(0.022, 0.022, 0.016))
		"chata":
			_put(st, "ball", RED, Vector3(0, -0.03, 0.578), Vector3(0.05, 0.06, 0.03))
		_:                                                # the nose: out, round and down like a hook
			for k in range(11):
				var th := k * 0.2
				var r := lerpf(0.1, 0.042, k / 10.0)
				_put(st, "ball", RED, Vector3(0, 0.07 - 0.21 * (1.0 - cos(th)), 0.54 + 0.21 * sin(th)), Vector3(r * 0.9, r, r))
	var flat := make == "chata"
	for side: float in [-1.0, 1.0]:
		_put(st, "ball", 0x120c0c, Vector3(side * 0.18, 0.1, 0.535), Vector3(0.062, 0.062 if flat else 0.042, 0.02), Vector3(0, side * 0.4, 0))            # the eyes: two holes
		_put(st, "ball", BLACK, Vector3(side * 0.18, 0.21 if flat else 0.2, 0.515), Vector3(0.105, 0.03, 0.022), Vector3(0, side * 0.4, side * -0.22))   # the brows
		_put(st, "ball", WHITE, Vector3(side * 0.16, 0.213 if flat else 0.203, 0.538), Vector3.ONE * 0.016)
		if not flat:
			_put(st, "ball", BLACK, Vector3(side * 0.12, -0.2, 0.55), Vector3(0.11, 0.032, 0.022), Vector3(0, side * 0.25, side * 0.3))    # the moustache
			_put(st, "ball", WHITE, Vector3(side * 0.14, -0.205, 0.572), Vector3.ONE * 0.016)
	_put(st, "ball", BLACK, Vector3(0, 0.37, 0.33), Vector3(0.36, 0.1, 0.2))                               # the hair
	for k in range(5):                                    # its spots, white and red
		var x := (k - 2) * 0.11
		_put(st, "ball", WHITE if k % 2 == 0 else 0xe8452f, Vector3(x, 0.385, 0.33 + 0.2 * sqrt(1.0 - pow(x / 0.36, 2.0)) - 0.004), Vector3.ONE * 0.02)
	if flat:                                              # the mouth: a black line of white teeth
		_put(st, "ball", BLACK, Vector3(0, -0.215, 0.545), Vector3(0.19, 0.04, 0.022))
		for k in range(6):
			var x := (k - 2.5) * 0.058
			_put(st, "ball", WHITE, Vector3(x, -0.215, 0.566 - x * x * 0.3), Vector3.ONE * 0.017)
		return
	_put(st, "ball", BLACK, Vector3(0, -0.4, 0.38), Vector3(0.2, 0.11, 0.15))                              # the beard
	for k in range(3):
		var x := (k - 1) * 0.09
		_put(st, "ball", WHITE if k % 2 == 1 else 0xe8452f, Vector3(x, -0.39, 0.38 + 0.15 * sqrt(1.0 - pow(x / 0.2, 2.0)) - 0.002), Vector3.ONE * 0.018)

## The Pecado Mayor's: a pig's head in black lacquer, its snout out, as dark as the rest, with its two nostrils; under
## the snout the mouth wide open, a red oval round a dark inside; the ears up.
static func _pig_mask(st: SurfaceTool) -> void:
	var dark := 0x141418
	_put(st, "head", dark, Vector3(0, -0.02, 0.33), Vector3(0.86, 0.92, 0.48))
	_put(st, "ball", dark, Vector3(0, 0.03, 0.63), Vector3(0.19, 0.135, 0.25), Vector3(-0.15, 0, 0))        # the snout
	_put(st, "cyl", 0x26262d, Vector3(0, 0.068, 0.868), Vector3(0.13, 0.03, 0.095), Vector3(PI / 2.0 - 0.15, 0, 0))      # its end
	for side: float in [-1.0, 1.0]:
		_put(st, "ball", 0x050506, Vector3(side * 0.05, 0.072, 0.886), Vector3(0.027, 0.036, 0.012))       # the nostrils
		_put(st, "cone", dark, Vector3(side * 0.27, 0.4, 0.26), Vector3(0.1, 0.24, 0.045), Vector3(0, 0, side * -0.55))   # the ears
		_put(st, "ball", 0x2e2e36, Vector3(side * 0.2, 0.15, 0.52), Vector3(0.07, 0.045, 0.02), Vector3(0, side * 0.45, side * -0.25))   # the eyes' hollows
	_put(st, "ball", 0xcf231d, Vector3(0, -0.215, 0.6), Vector3(0.215, 0.135, 0.075))                      # the mouth: its red lips...
	_put(st, "ball", 0x1c0707, Vector3(0, -0.215, 0.648), Vector3(0.158, 0.085, 0.04))                     # ...and the dark inside
	_put(st, "ball", dark, Vector3(0, -0.37, 0.5), Vector3(0.17, 0.07, 0.15))                              # the chin

# ---------------- what is held ----------------

## a pole from `foot` up `long`, painted in bands of `cols`
static func _pole(st: SurfaceTool, foot: float, long: float, cols: Array, bands := 8, thick := 0.022) -> void:
	for k in range(bands):
		_put(st, "cyl", cols[k % cols.size()], Vector3(0, foot + long * (float(k) + 0.5) / bands, 0), Vector3(thick, long / bands, thick))

## The plume of a staff from `base` up: tiers of gathered ribbon of every colour, bushy, wider than a hand is long
## and narrower as they go up, a tuft of loops on top; and under it long ribbons that hang, `fall` long.
static func _plume(st: SurfaceTool, cols: Array, n: int, base: float, wide: float, fall: float) -> void:
	var m := cols.size()
	for k in range(8):                                    # the long ribbons, spread a little as they fall
		var a := k * TAU / 8.0 + 0.2
		_put(st, "box", cols[(n + k * 2) % m], Vector3(sin(a) * (0.045 + fall * 0.05), base - fall / 2.0 + 0.03, cos(a) * (0.045 + fall * 0.05)), Vector3(0.05, fall, 0.008), Vector3(-0.1, a, 0))
	for k in range(6):
		var r := lerpf(wide, wide * 0.5, k / 5.0)
		var y := base + k * 0.105
		_put(st, "ball", cols[(n + k * 2 + 1) % m], Vector3(0, y + r * 0.22, 0), Vector3(r * 0.62, r * 0.3, r * 0.62))
		_ruff(st, cols[(n + k) % m], cols[(n + k + 3) % m], y, r, k * 0.26)
		_ruff(st, cols[(n + k + 2) % m], cols[(n + k + 4) % m], y + 0.04, r * 0.8, k * 0.26 + 0.26)
	for k in range(5):                                    # ...and the tuft
		var a := k * TAU / 5.0
		_put(st, "ball", cols[(n + k + 2) % m], Vector3(sin(a) * 0.06, base + 0.68 + (0.05 if k % 2 == 0 else 0.0), cos(a) * 0.06), Vector3(0.06, 0.09, 0.06))

## A Pecado's staff, taller than they are: painted wood, and at its top the plume over its long ribbons, a third of
## the pole. The Pecado Mayor's: a little taller than him, in blue, its plume and ribbons dark, blue and violet.
## Made with the hand that holds it at the origin, its foot on the ground.
static func _vara(st: SurfaceTool, n: int, mayor: bool) -> void:
	var foot := -0.78
	var long := 1.75 if mayor else 2.15
	if mayor:
		_pole(st, foot, long, [BLUE, 0x2a3a9a])
		_plume(st, [0x26262b, BLUE, VIOLET, 0x8a1c2a, 0x2a3a9a, 0xb48ad8], 0, foot + long - 0.02, 0.33, 0.6)
		return
	_pole(st, foot, long, [CINTAS[(n + 3) % 6], BLACK, CINTAS[(n + 1) % 6], BLACK])
	_plume(st, CINTAS, n, foot + long - 0.02, 0.4, 0.72)

## The short staffs. The Capitán's: a metre and a half, with ribbons and a pike's point. The Alcalde's: bare. The
## Pecadilla's: topped with a ball of ribbons and little bells.
static func _short_vara(st: SurfaceTool, make: String) -> void:
	var foot := -0.78
	match make:
		"capitan":
			_pole(st, foot, 1.5, [0x7a2a1c, 0x6a4a2e], 6)
			_put(st, "cone", 0xb9bcc2, Vector3(0, foot + 1.59, 0), Vector3(0.035, 0.18, 0.012))
			for k in range(6):
				var a := k * TAU / 6.0
				_put(st, "box", CINTAS[k], Vector3(sin(a) * 0.05, foot + 1.26, cos(a) * 0.05), Vector3(0.04, 0.46, 0.008), Vector3(-0.1, a, 0))
			_put(st, "ball", RED, Vector3(0, foot + 1.5, 0), Vector3(0.05, 0.04, 0.05))
		"alcalde":
			_pole(st, foot, 1.5, [WOOD, 0x76553a], 6)
			_put(st, "ball", GOLD, Vector3(0, foot + 1.51, 0), Vector3(0.03, 0.03, 0.03))
		_:
			_pole(st, foot, 1.3, [WOOD, 0x76553a], 5)
			for k in range(9):                            # the ball of ribbons...
				var a := k * 2.4
				var up := (k % 3 - 1) * 0.07
				_put(st, "ball", CINTAS[k % 6], Vector3(sin(a) * 0.07, foot + 1.36 + up, cos(a) * 0.07), Vector3(0.085, 0.07, 0.085), Vector3(0.3, a, 0.2))
			_ruff(st, CINTAS[0], CINTAS[1], foot + 1.24, 0.17, 0.0)
			for k in range(4):                            # ...and its bells
				var a := k * TAU / 4.0 + 0.5
				_put(st, "ball", GOLD, Vector3(sin(a) * 0.12, foot + 1.22, cos(a) * 0.12), Vector3.ONE * 0.022)

## A Danzante's sonaja: a hoop with a handle, no skin to it, gold jingles round it and ribbons hanging.
static func _sonaja(st: SurfaceTool, n: int) -> void:
	_put(st, "cyl", WOOD, Vector3(0, 0.06, 0.03), Vector3(0.018, 0.2, 0.018))
	_put(st, "ring", 0x8a5a2e, Vector3(0, 0.33, 0.03), Vector3(0.18, 0.11, 0.18), Vector3(PI / 2.0, 0, 0))
	for k in range(8):
		var a := k * TAU / 8.0 + 0.39
		_put(st, "cyl", GOLD, Vector3(sin(a) * 0.152, 0.33 + cos(a) * 0.152, 0.03), Vector3(0.04, 0.02, 0.04), Vector3(PI / 2.0, 0, 0))
	for k in range(4):
		_put(st, "box", CINTAS[(n + k * 2) % 6], Vector3((k - 1.5) * 0.045, 0.02, 0.05), Vector3(0.03, 0.34, 0.006), Vector3(0, 0, (k - 1.5) * 0.14))
