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
const SERENEROS := [0xd9a520, 0x3f7fd0, 0xcf5a8a, 0x3a9a6a, 0xe07a2a]             # the Pecados' cloths, each their own
const ROLES := ["danzante", "pecado", "pecado_mayor"]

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
static func look(role: String, n := 0) -> Dictionary:
	var skins := [0xf6c9a0, 0xe9b98c, 0xf2c4a0, 0xdca87c]
	var o := {"shirt": BLACK, "skin": skins[n % skins.size()], "shoes": BLACK, "socks": BLACK, "hair": null,
		"top": 0, "build": 1.0, "scale": 1.0, "face": 0, "brows": 0, "eyes": 0, "nose": 0, "glasses": 0, "earrings": 0, "pendant": 0, "hat": ""}
	if role == "danzante":
		o["shoes"] = WHITE
		o["socks"] = WHITE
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
## (careta_up lifts it), "vara": the staff in the right hand or null, "vara_mano": where that hand holds it (hold()),
## "mano_d", "mano_i": what each hand holds or null}
## (The figure looks along +z, so its right hand is the one at -x: chara.gd's `_hl`, whatever that is called.)
static func dress(fig, role: String, n := 0) -> Dictionary:
	var out := {"role": role, "n": n, "careta": null, "vara": null, "vara_mano": null, "mano_d": null, "mano_i": null}
	_wear(fig.inner, _mesh(role, n, "cuerpo"), Vector3.ZERO, false)
	_wear(fig.neck, _mesh(role, n, "cabeza"), Vector3.ZERO, false)
	var mask := _wear(fig.neck, _mesh(role, 0, "careta"), HEAD, true)
	mask.name = "careta"
	out["careta"] = mask
	if role == "danzante":
		out["mano_d"] = _hold(fig._hl, _mesh(role, n, "sonaja"))
		out["mano_i"] = _hold(fig._hr, _mesh(role, 0, "panuelo"))
		careta_up(out, true)
	else:
		out["vara_mano"] = Vector3(-fig._hx - 0.05, 0.78, 0.14)
		out["vara"] = _hold(fig._hl, _mesh(role, n, "vara"))
		out["mano_d"] = out["vara"]
		fig._hl.position = out["vara_mano"]
	Parts.thin(fig.vis)
	return out

## After the figure's own animation (chara.gd anim) has put its hands where they swing: the hand that holds the staff
## goes back to where the staff stands. Whoever moves one of them calls this each time.
static func hold(fig) -> void:
	var worn: Dictionary = fig.get_meta("fiesta", {})
	if worn.get("vara_mano") != null and not (fig._hl.position as Vector3).is_equal_approx(worn["vara_mano"]):
		fig._hl.position = worn["vara_mano"]

## the mask up on the forehead, or down over the face
static func careta_up(worn: Dictionary, up: bool) -> void:
	var mask: Node3D = worn["careta"]
	if mask != null:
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

static func _mesh(role: String, n: int, part: String) -> Mesh:
	var key := "%s|%d|%s" % [role, n, part]
	if _made.has(key):
		return _made[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match part:
		"cuerpo":
			if role == "danzante":
				_danzante_body(st, n)
			else:
				_pecado_body(st, n, role == "pecado_mayor")
		"cabeza":
			_head(st, role, n)
		"careta":
			if role == "pecado_mayor":
				_pig_mask(st)
			else:
				_red_mask(st, role == "pecado")
		"vara":
			_vara(st, n, role == "pecado_mayor")
		"sonaja":
			_sonaja(st, n)
		"panuelo":
			_put(st, "cone", WHITE, Vector3(0, -0.2, 0), Vector3(0.1, 0.34, 0.014), Vector3(0, 0, PI))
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

## the valona: the starched lace collar over the shoulders, `gap` open at the front (radians to each side)
static func _valona(st: SurfaceTool, gap: float) -> void:
	_sweep(st, LACE, [Vector2(0.3, 1.0), Vector2(0.37, 0.975), Vector2(0.52, 0.79)], gap, TAU - gap, 12)
	_sweep(st, WHITE, [Vector2(0.52, 0.79), Vector2(0.535, 0.765)], gap, TAU - gap, 12)                   # its edge of lace
	for k in range(12):                                                                               # (the lace's holes)
		var a := gap + (TAU - gap * 2.0) * (float(k) + 0.5) / 12.0
		_put(st, "box", 0xcfd6dc, Vector3(sin(a) * 0.468, 0.842, cos(a) * 0.468), Vector3(0.03, 0.03, 0.012), Vector3(-0.68, a, 0.78))

# ---------------- the bodies ----------------

## A Danzante: white trousers with ribbons crossed in diamonds at the knee and lace at the hems, a black jacket, the
## valona, a silk ribbon on the chest, a white handkerchief in a point at the left side.
static func _danzante_body(st: SurfaceTool, n: int) -> void:
	var ca: int = CINTAS[n % 6]
	var cb: int = CINTAS[(n + 2) % 6]
	var cc: int = CINTAS[(n + 4) % 6]
	_hoop(st, WHITE, 0.245, 0.58, 0.01)
	_hoop(st, LACE, 0.245, 0.29, 0.024)
	_hoop(st, ca, 0.462, 0.482, 0.017)
	_hoop(st, cb, 0.332, 0.352, 0.017)
	for k in range(12):                                   # the diamonds: two ribbons crossed on each of the body's sides
		var a := TAU / 24.0 + k * TAU / 12.0
		_on_body(st, "box", ca if k % 2 == 0 else cc, a, 0.407, Vector3(0.018, 0.235, 0.008), 1.1, 0.016)
		_on_body(st, "box", cb if k % 2 == 0 else ca, a, 0.407, Vector3(0.018, 0.235, 0.008), -1.1, 0.02)
	_on_body(st, "box", WHITE, 0.0, 0.7, Vector3(0.1, 0.2, 0.02))                  # the shirt, where the jacket opens
	_valona(st, 0.0)
	for side: float in [-1.0, 1.0]:                       # the ribbon of silk, its two ends down the chest
		_on_body(st, "box", cc, side * 0.26, 0.69, Vector3(0.062, 0.22, 0.012), side * -0.24, 0.02)
	_put(st, "cone", WHITE, Vector3(_r(0.5) + 0.03, 0.5, 0.04), Vector3(0.012, 0.32, 0.1), Vector3(0, 0, PI))      # the handkerchief at the left side (+x)

## A Pecado: black from the shoulders to the knee, gold buttons down the sides, a sash knotted at the left with its
## ends hanging, cords of wool pompoms down the front, a ribbon crossed on the chest, the valona open at the front.
## The Pecado Mayor: the same all in black, the sash and the ribbon blue and violet, pompoms at the hips.
static func _pecado_body(st: SurfaceTool, n: int, mayor: bool) -> void:
	var sash: int = BLUE if mayor else RED
	var ribbon: int = VIOLET if mayor else RED
	_on_body(st, "box", WHITE, 0.0, 0.8, Vector3(0.13, 0.3, 0.02))                 # the white shirt
	for side: float in [-1.0, 1.0]:
		_on_body(st, "box", ribbon, side * 0.17, 0.79, Vector3(0.055, 0.3, 0.014), side * 0.5, 0.024)      # the ribbon crossed on the chest
		for k in range(3):                                # the breeches' gold buttons
			_on_body(st, "ball", GOLD, side * (PI / 2.0 + 0.12), 0.3 + k * 0.075, Vector3(0.02, 0.02, 0.012), 0.0, 0.004)
		_on_body(st, "ball", CINTAS[(n + (1 if side > 0.0 else 3)) % 6], side * 0.42, 0.275, Vector3(0.04, 0.04, 0.025), 0.0, 0.008)      # the garters' rosettes
	_valona(st, 0.5)
	_hoop(st, sash, 0.555, 0.685, 0.016)
	_on_body(st, "ball", sash, 1.25, 0.62, Vector3(0.07, 0.065, 0.05), 0.0, 0.03)                    # its knot, at the left (+x)
	for k in range(2):
		_on_body(st, "box", sash, 1.25 + k * 0.2, 0.44 - k * 0.03, Vector3(0.06, 0.3, 0.014), -0.08 + k * 0.2, 0.03)
	var cords: Array = [-PI / 2.0 + 0.5, PI / 2.0 - 0.5] if mayor else [-0.3, 0.3]            # the pompoms: at the hips, or down the front
	for ci in range(cords.size()):
		var a: float = cords[ci]
		_on_body(st, "box", 0x3a2a22, a, 0.47, Vector3(0.012, 0.2, 0.01), 0.0, 0.024)
		for k in range(4):
			var hex: int = ([BLUE, VIOLET, BLACK, BLUE][k]) if mayor else CINTAS[(n + ci * 3 + k * 2) % 6]
			_on_body(st, "ball", hex, a + (0.07 if k % 2 == 0 else -0.07), 0.47 - k * 0.062, Vector3(0.05, 0.05, 0.045), 0.0, 0.05)

# ---------------- the heads ----------------

## What stays on the head whether the mask is up or down: the garvineta (the white band on the forehead), the cloth
## down the back (the serenero), and for the Pecados the frill of lace round the face and the cloth flowers on top.
static func _head(st: SurfaceTool, role: String, n: int) -> void:
	_sweep(st, WHITE, [Vector2(0.445, 1.655), Vector2(0.476, 1.56)], 0.0, TAU, 18)
	var back := PI
	if role == "danzante":
		# a pale embroidered cloth, down the back to the waist
		_sweep(st, CREAM, [Vector2(0.2, 1.87), Vector2(0.42, 1.74), Vector2(0.53, 1.5), Vector2(0.535, 1.3), Vector2(0.5, 1.08), Vector2(0.47, 0.86), Vector2(0.48, 0.7)], back - 1.2, back + 1.2, 8)
		for k in range(5):
			var a := back + (k - 2) * 0.2
			_put(st, "ball", CINTAS[(n + k) % 6], Vector3(sin(a) * 0.482, 0.86 + absf(k - 2) * 0.05, cos(a) * 0.482), Vector3(0.03, 0.03, 0.02), Vector3(0, a, 0))
		return
	var mayor := role == "pecado_mayor"
	var cloth: int = BLACK if mayor else SERENEROS[n % SERENEROS.size()]
	# a mantle of silk, each their own colour, down the back to behind the knees
	_sweep(st, cloth, [Vector2(0.2, 1.87), Vector2(0.42, 1.74), Vector2(0.53, 1.5), Vector2(0.54, 1.3), Vector2(0.52, 1.05), Vector2(0.5, 0.8), Vector2(0.5, 0.55), Vector2(0.53, 0.3)], back - 1.3, back + 1.3, 8)
	if mayor:                                             # three Maltese crosses, white
		var ys := [1.22, 0.86, 0.5]
		var zs := [0.545, 0.515, 0.516]
		for k in range(3):
			_maltese(st, WHITE, Vector3(0, float(ys[k]), -float(zs[k])), 0.11)
	else:                                                 # its embroidery: a cross in gold between two flowers
		_put(st, "box", GOLD, Vector3(0, 0.98, -0.525), Vector3(0.035, 0.24, 0.012))
		_put(st, "box", GOLD, Vector3(0, 1.02, -0.525), Vector3(0.15, 0.035, 0.012))
		for side: float in [-1.0, 1.0]:
			var a := back + side * 0.4
			_put(st, "ball", LACE, Vector3(sin(a) * 0.505, 0.62, cos(a) * 0.505), Vector3(0.05, 0.05, 0.02), Vector3(0, a, 0))
			_put(st, "ball", RED, Vector3(sin(a) * 0.518, 0.62, cos(a) * 0.518), Vector3(0.022, 0.022, 0.014), Vector3(0, a, 0))
	# the frill of white lace round the face, behind the mask
	_fan(st, LACE, HEAD + Vector3(0, 0.02, 0.1), 0.4, 0.6, -2.2, 2.2, 14)
	# cloth flowers and bows on top
	var tops: Array = [BLUE, VIOLET, LACE, BLUE, VIOLET, BLACK, LACE] if mayor else [CINTAS[n % 6], CINTAS[(n + 1) % 6], CINTAS[(n + 2) % 6], CINTAS[(n + 3) % 6], CINTAS[(n + 4) % 6], CINTAS[(n + 5) % 6], LACE]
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
## A Danzante's has a big arched nose; a Pecado's a short straight one and two little horns with bows (periquetes).
static func _red_mask(st: SurfaceTool, pecado: bool) -> void:
	_put(st, "head", RED, Vector3(0, -0.02, 0.33), Vector3(0.86, 0.92, 0.48))
	if pecado:
		_put(st, "ball", RED, Vector3(0, -0.03, 0.6), Vector3(0.062, 0.115, 0.07))
		for side: float in [-1.0, 1.0]:
			_put(st, "cone", RED, Vector3(side * 0.24, 0.43, 0.3), Vector3(0.06, 0.2, 0.06), Vector3(0, 0, side * -0.38))
			_put(st, "ball", CINTAS[1 if side > 0.0 else 3], Vector3(side * 0.2, 0.36, 0.36), Vector3(0.05, 0.035, 0.03), Vector3(0, 0, side * 0.5))
			_put(st, "ball", CINTAS[5 if side > 0.0 else 2], Vector3(side * 0.3, 0.37, 0.33), Vector3(0.05, 0.035, 0.03), Vector3(0, 0, side * -0.5))
	else:                                                 # the nose: out, round and down like a hook
		for k in range(11):
			var th := k * 0.2
			var r := lerpf(0.1, 0.042, k / 10.0)
			_put(st, "ball", RED, Vector3(0, 0.07 - 0.21 * (1.0 - cos(th)), 0.54 + 0.21 * sin(th)), Vector3(r * 0.9, r, r))
	for side: float in [-1.0, 1.0]:
		_put(st, "ball", 0x120c0c, Vector3(side * 0.18, 0.1, 0.535), Vector3(0.062, 0.042, 0.02), Vector3(0, side * 0.4, 0))            # the eyes: two holes
		_put(st, "ball", BLACK, Vector3(side * 0.18, 0.2, 0.515), Vector3(0.105, 0.03, 0.022), Vector3(0, side * 0.4, side * -0.22))   # the brows
		_put(st, "ball", BLACK, Vector3(side * 0.12, -0.2, 0.55), Vector3(0.11, 0.032, 0.022), Vector3(0, side * 0.25, side * 0.3))    # the moustache
		_put(st, "ball", WHITE, Vector3(side * 0.16, 0.203, 0.538), Vector3.ONE * 0.016)
		_put(st, "ball", WHITE, Vector3(side * 0.14, -0.205, 0.572), Vector3.ONE * 0.016)
	_put(st, "ball", BLACK, Vector3(0, 0.37, 0.33), Vector3(0.36, 0.1, 0.2))                               # the hair
	_put(st, "ball", BLACK, Vector3(0, -0.4, 0.38), Vector3(0.2, 0.11, 0.15))                              # the beard
	for k in range(5):                                    # their spots, white and red
		var x := (k - 2) * 0.11
		_put(st, "ball", WHITE if k % 2 == 0 else 0xe8452f, Vector3(x, 0.385, 0.33 + 0.2 * sqrt(1.0 - pow(x / 0.36, 2.0)) - 0.004), Vector3.ONE * 0.02)
	for k in range(3):
		var x := (k - 1) * 0.09
		_put(st, "ball", WHITE if k % 2 == 1 else 0xe8452f, Vector3(x, -0.39, 0.38 + 0.15 * sqrt(1.0 - pow(x / 0.2, 2.0)) - 0.002), Vector3.ONE * 0.018)

## The Pecado Mayor's: a pig's head in black lacquer, its snout out and turned up, the mouth open and red, the ears up.
static func _pig_mask(st: SurfaceTool) -> void:
	var dark := 0x141418
	_put(st, "head", dark, Vector3(0, -0.02, 0.33), Vector3(0.86, 0.92, 0.48))
	_put(st, "ball", dark, Vector3(0, -0.01, 0.62), Vector3(0.175, 0.125, 0.27), Vector3(-0.2, 0, 0))       # the snout
	_put(st, "cyl", 0x9a1c1a, Vector3(0, 0.045, 0.875), Vector3(0.115, 0.03, 0.085), Vector3(PI / 2.0 - 0.2, 0, 0))      # its end, red
	for side: float in [-1.0, 1.0]:
		_put(st, "ball", dark, Vector3(side * 0.04, 0.05, 0.893), Vector3(0.02, 0.026, 0.012))             # the nostrils
		_put(st, "cone", dark, Vector3(side * 0.27, 0.4, 0.26), Vector3(0.1, 0.24, 0.045), Vector3(0, 0, side * -0.55))   # the ears
		_put(st, "ball", 0x2e2e36, Vector3(side * 0.2, 0.13, 0.52), Vector3(0.07, 0.045, 0.02), Vector3(0, side * 0.45, side * -0.25))   # the eyes' hollows
	_put(st, "ball", 0xb8201c, Vector3(0, -0.14, 0.6), Vector3(0.14, 0.05, 0.22), Vector3(-0.1, 0, 0))      # the mouth, open
	_put(st, "ball", dark, Vector3(0, -0.24, 0.55), Vector3(0.15, 0.075, 0.2))                             # the lower jaw

# ---------------- what is held ----------------

## A Pecado's staff, taller than they are: painted wood, and at its top a plume of ribbons and rosettes in tiers over
## long ribbons that hang. The Pecado Mayor's: a little taller than him, blue, covered in black and blue ribbons.
## Made with the hand that holds it at the origin, its foot on the ground.
static func _vara(st: SurfaceTool, n: int, mayor: bool) -> void:
	var foot := -0.78
	var tall := 2.2 if mayor else 2.72
	var pole_top := tall - (0.1 if mayor else 0.55)
	var bands := 8
	for k in range(bands):                                # the pole, painted in bands
		var hex: int = (BLUE if k % 2 == 0 else 0x2a3a9a) if mayor else ([CINTAS[(n + 3) % 6], BLACK, CINTAS[(n + 1) % 6], BLACK][k % 4])
		_put(st, "cyl", hex, Vector3(0, foot + pole_top * (float(k) + 0.5) / bands, 0), Vector3(0.022, pole_top / bands, 0.022))
	if mayor:
		for k in range(11):                               # tufts of ribbon all the way up its top half
			var y := foot + 1.2 + k * 0.095
			var a := k * 2.4
			_put(st, "ball", [BLACK, BLUE, 0x26262b, VIOLET][k % 4], Vector3(sin(a) * 0.035, y, cos(a) * 0.035), Vector3(0.1, 0.065, 0.1), Vector3(0.3, a, 0.2))
		for k in range(4):
			var a := k * TAU / 4.0 + 0.4
			_put(st, "box", BLUE if k % 2 == 0 else BLACK, Vector3(sin(a) * 0.05, foot + 0.9, cos(a) * 0.05), Vector3(0.055, 0.6, 0.008), Vector3(0.05, a, 0))
		return
	var base := foot + pole_top - 0.02
	for k in range(6):                                    # the long ribbons that hang under the plume
		var a := k * TAU / 6.0
		_put(st, "box", CINTAS[(n + k) % 6], Vector3(sin(a) * 0.075, base - 0.3, cos(a) * 0.075), Vector3(0.06, 0.62, 0.008), Vector3(0.1, a, 0))
	for k in range(7):                                    # the plume: tiers of gathered ribbon, smaller as they go up
		var r := lerpf(0.21, 0.1, float(k) / 6.0)
		_put(st, "ball", CINTAS[(n + k * 5) % 6], Vector3(0, base + 0.03 + k * 0.078, 0), Vector3(r, 0.05, r))
	for k in range(5):                                    # ...and a tuft of loops on top
		var a := k * TAU / 5.0
		_put(st, "ball", CINTAS[(n + k + 2) % 6], Vector3(sin(a) * 0.05, base + 0.6 + (0.04 if k % 2 == 0 else 0.0), cos(a) * 0.05), Vector3(0.05, 0.075, 0.05))

## A Danzante's sonaja: a hoop with a handle, no skin to it, gold jingles round it and ribbons hanging.
static func _sonaja(st: SurfaceTool, n: int) -> void:
	_put(st, "cyl", WOOD, Vector3(0, 0.05, 0), Vector3(0.016, 0.16, 0.016))
	_put(st, "ring", WOOD, Vector3(0, 0.25, 0), Vector3(0.13, 0.1, 0.13), Vector3(PI / 2.0, 0, 0))
	for k in range(6):
		var a := k * TAU / 6.0 + 0.5
		_put(st, "cyl", GOLD, Vector3(sin(a) * 0.11, 0.25 + cos(a) * 0.11, 0), Vector3(0.028, 0.012, 0.028), Vector3(PI / 2.0, 0, 0))
	for k in range(3):
		_put(st, "box", CINTAS[(n + k * 2) % 6], Vector3((k - 1) * 0.035, -0.02, 0.012), Vector3(0.025, 0.26, 0.006), Vector3(0, 0, (k - 1) * 0.16))
