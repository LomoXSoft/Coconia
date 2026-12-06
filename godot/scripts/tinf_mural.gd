extends "res://scripts/obra.gd"
## The walled corner of the Calle del Teniente Infante and the Avenida de Castilla-La Mancha: a yard with no house of
## the map, between the brick block of the Teniente Infante (tinf_c18) and the block of the avenue (castilla_b038), shut
## to both streets by a low wall painted as a film strip along the Teniente Infante and black along the avenue, its
## corner cut off in a blue panel of the town's film club with two poster frames on it (the user, 5 December 2026:
## «Falta el muro con mural de la esquina»; and «En la esquina tiene normalmente dos carteles, podríamos hacer una
## versión vertical del cartel que estamos colgando para tener uno a pie de calle (ahora mismo "jornadas del azafrán")»).
##
## Sources: Street View, November 2024 (from the crossing and from the avenue): the wall's height, the chamfer, the
## black stretch, the green sheet-metal gate and the plain cracked render after it, the trees of heaven over the wall,
## the concrete electricity pole with its no-parking sign at the chamfer's avenue end; the user's two photos of the
## corner's blue panel. The map: the two houses' corners. Mine: every picture on the wall (tools/tinf_mural/mural.py,
## drawn anew and with no figures of people), the yard, the back wall.
##
## One of the panel's frames is the fair's poster: its cloth, its words and their colours are the banners'
## (data/pancarta.json; pancarta.gd), so Pancarta.cambiar() and an edit of the file change it with them all.
##
## Frame: the world's own (no turn, level 0): every piece is laid in town coordinates, each run of wall in its own.

const Pancarta = preload("res://scripts/pancarta.gd")
const ART := "res://assets/tinf_mural/"

const A := Vector2(28.36, 87.95)           # tinf_c18's north-west corner: the Teniente Infante's wall starts here...
const C := Vector2(12.86, 91.16)           # ...the two street lines meet here (cut off by the chamfer)...
const S := Vector2(17.93, 104.13)          # ...and the avenue's wall ends at castilla_b038's north-west corner
const CHAMFER := 2.17                      # how far back from C along each street the chamfer starts
const DEPTH := 0.24                        # the wall's thickness
const TALL := 2.2                          # its top over the pavement
const BASE := 0.1                          # the pictures start this high (a dark foot under them)
const COPE := 0.05                         # the coping's thickness (3 cm over each face)
const GATE := [4.86, 7.05]                 # the green gate along the avenue's run (from the chamfer)
const GATE_H := 2.12
const STEP := 2.0                          # the wall's top follows the ground every so many metres
const POSTER_TOP := 0.74                   # the frames' top under the panel's top (tools/tinf_mural/mural.py)
const POSTERS := [[-0.48, 0.62, 0.88], [0.48, 0.62, 0.88]]   # the fair's poster (TI side), the torn one: centre from the panel's middle, width, height
const HOUSE_B038 := "castilla_b038"
const HOUSE_C18 := "tinf_c18"
const B038_H := 9.3                        # castilla_b038's height (the map's)
const SKIN := [[Vector2(29.17, 102.43), Vector2(27.93, 100.16)], [Vector2(27.93, 100.16), S]]   # its walls the yard sees
const BACK := [Vector2(33.08, 101.62), Vector2(29.17, 102.43)]                                 # no house on this edge: a wall
const YARD_HOUSES := [Vector2(29.9, 96.33), Vector2(31.87, 95.92), Vector2(33.08, 101.62), Vector2(29.17, 102.43), Vector2(27.93, 100.16)]
const TREES := [[Vector2(20.5, 95.0), 1.1], [Vector2(25.5, 92.5), 0.9], [Vector2(22.0, 100.5), 1.0]]
const POLE_OUT := 0.3                      # the pole's middle out from the chamfer's avenue end
const POLE_H := 8.6
const SIGN_Y := 2.55                       # the sign's middle over the pavement
const TAG := "croquetilla"                 # a peña's tag on the gate (assets/penas)
const OPEN := -1.5                         # the gate's south leaf left ajar, swung in this far (radians, wide enough for a walker's 0.76 m; the user, 5 Dec 2026:
                                           # «podríamos dejarla entre abierta y que dentro en el solar esté el azafrán»)
const SAFFRON := Vector2(23.0, 101.0)      # the hidden saffron: in the yard, at the foot of the back tree
const PAVE := 1.0                          # the pavement laid along the Teniente Infante and round the chamfer (the user:
const PAVE_UP := 0.05                      #  «Mejor poner acera, pero que no prohíba el tráfico»): over the asphalt's edge,
const KERB := 0.15                         #  not solid, cars still go by; its floor this high, its kerb stones this wide
const C18_NE := Vector2(34.44, 86.69)      # tinf_c18's north-east corner: the pavement starts at its front
const MOSS_UP := 0.05
const MOSS_STEP := 0.7
const WEEDS := 36
const SEED_N := 20261205
const MOSS := 0x6b6e3e
const WEED_COLS := [0x56692c, 0x6f8034, 0x4a5a26, 0x8c8a4a, 0xa49a5c]
const BARK := 0x5a4c40
const BARK_D := 0x473b31
const RUST := 0x6b3a24
const SHEET := 0x5d7a68

var fits := false
var line := PackedVector2Array()           # A, C1, C2, S: the wall's street face
var outs: Array = []                       # each run's outward normal (to the street)
var runs := 0
var murals := 0
var posters := 0
var words: Array = []                      # the fair's poster's two lines
var gate := false
var tagged := false
var skins := 0
var back_wall := false
var trees := 0
var weeds := 0
var moss_tris := 0
var pole := Vector2.ZERO
var poles := 0
var signs := 0
var pavement := 0                          # stretches of the new pavement (the self-test)
var pave_edge: Array = []                  # [point of its kerb, run]: along its street side (the self-test)
var ajar := false
var saffron_spot := Vector2.INF
var stations: Array = []                   # [run, along, point, mitre, ground]
var _ring := PackedVector2Array()          # the yard

func _material(key) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material = null
	match (String(key) if key is String else ""):
		"mur_ti":
			m = _glow(_picture("ti.png"), 0.08)
		"mur_av":
			m = _glow(_picture("av.png"), 0.04)
		"mur_panel":
			m = _glow(_picture("panel.png"), 0.05)
		"roto":
			m = _glow(_picture("roto.png"), 0.1)
		"flor":
			m = _picture("flor.png", true)
		"senal":
			m = _glow(_picture("senal.png", true), 0.1)
		"senal_dorso":
			var sm := _picture("senal.png", true)
			sm.albedo_color = Color(0.38, 0.39, 0.4)
			m = sm
		"tag":
			var tm := StandardMaterial3D.new()
			tm.albedo_texture = load("res://assets/penas/%s.png" % TAG)
			tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			tm.alpha_scissor_threshold = 0.4
			tm.albedo_color = Color(0.92, 0.92, 0.92)
			tm.roughness = 0.9
			m = tm
		"pancarta":         # the fair's cloth, every banner's (pancarta.gd)
			m = Pancarta.tela()
		"revoque":          # the wall's back and the yard's side: worn grey-beige render
			m = Tex.mat("painted_plaster_wall", Color(0.8, 0.76, 0.68))
		"crema":            # the avenue's plain stretch: cream render, cracked
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.85, 0.68)), 0.08)
		"zocalo":           # the dark foot under the pictures
			m = Tex.mat("painted_plaster_wall", Color(0.26, 0.26, 0.27))
		"albardilla":       # the coping
			m = Tex.mat("granular_concrete", Color(0.62, 0.62, 0.6))
		"hormigon":         # the electricity pole
			m = Tex.mat("granular_concrete", Color(0.78, 0.77, 0.74))
		"encalado":         # the avenue block's side wall the yard sees: cream render
			m = _glow(Tex.mat("painted_plaster_wall", Color(0.93, 0.85, 0.66)), 0.1)
		"ladrillo":         # bare red brick (its foot, the back wall)
			var pk: String = Tex.pick("brick_orange")
			if pk != "":
				m = Tex.mat(pk, Color(0.86, 0.56, 0.46))
			else:
				var bm: StandardMaterial3D = W._tmat(0xffffff, "brick", 1.15)
				bm.albedo_color = Color(0.72, 0.38, 0.28)
				m = bm
		"acera_t":         # the new pavement's slabs: the houses' own (casas.gd _acera)
			m = W._tmat(0xdcd5c8, "pavement", 2.0)
		"musgo":
			var mm: StandardMaterial3D = W._tmat(MOSS, "grass", 1.4)
			mm.cull_mode = BaseMaterial3D.CULL_DISABLED
			m = mm
		"hoja":             # the trees of heaven's leaves, a fresher green than the olive's
			m = W._tmat(0x6f9446, "leaf", 1.6)
		_:
			return super(key)
	_mats[key] = m
	return m

## one of this place's pictures (tools/tinf_mural/mural.py), see-through round its shape if `cut`
func _picture(file: String, cut := false) -> StandardMaterial3D:
	var pm := StandardMaterial3D.new()
	pm.albedo_texture = load(ART + file)
	pm.roughness = 0.92
	if cut:
		pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		pm.alpha_scissor_threshold = 0.5
	return pm

func build(world) -> void:
	W = world
	level = 0.0
	W.add_child(self)
	var found := 0
	for hd in MapData.houses:
		var id := String(hd["id"])
		if id == HOUSE_C18 or id == HOUSE_B038:
			var raw: Array = hd["pieces"][0]["ring"]
			for i in range(0, raw.size(), 2):
				var p := Vector2(float(raw[i]), float(raw[i + 1]))
				if (id == HOUSE_C18 and p.distance_to(A) < 0.05) or (id == HOUSE_B038 and p.distance_to(S) < 0.05):
					found += 1
	fits = found == 2
	var c1 := C + (A - C).normalized() * CHAMFER
	var c2 := C + (S - C).normalized() * CHAMFER
	line = PackedVector2Array([A, c1, c2, S])
	for i in range(3):
		var d := (line[i + 1] - line[i]).normalized()
		outs.append(Vector2(-d.y, d.x))
	_stations()
	_muro()
	_portalon()
	_carteles()
	_poste()
	_medianeras()
	_fondo()
	_suelo()
	_acera()
	_azafran()
	_commit()

# ---------------- the wall's line ----------------
## where along the wall the pieces are cut: each run's ends, every STEP metres, the gate's sides; each with the way out
## (mitred at the two corners of the chamfer: pos = point + mitre * d) and the pavement's height in front of it
func _stations() -> void:
	for r in range(3):
		var a: Vector2 = line[r]
		var b: Vector2 = line[r + 1]
		var ln := a.distance_to(b)
		var cuts: Array = [0.0, ln]
		var n := maxi(1, int(ceil(ln / STEP)))
		for k in range(1, n):
			cuts.append(ln * k / n)
		if r == 2:
			cuts.append(float(GATE[0]))
			cuts.append(float(GATE[1]))
		cuts.sort()
		var o: Vector2 = outs[r]
		var last := -1.0
		for x: float in cuts:
			if x - last < 0.05:
				continue
			last = x
			var p := a.lerp(b, x / ln)
			var m := o
			if x < 0.001 and r > 0:
				m = _mitre(outs[r - 1], o)
			elif x > ln - 0.001 and r < 2:
				m = _mitre(o, outs[r + 1])
			var g := MapData.height(p + m.normalized() * 0.3)
			stations.append([r, x, p, m, g])
		runs += 1

## the way out at a corner between two runs, so that an offset d along it stays d from both runs' faces
func _mitre(na: Vector2, nb: Vector2) -> Vector2:
	return (na + nb) / (1.0 + na.dot(nb))

func _at(s: Array, d: float, y: float) -> Vector3:
	var p: Vector2 = (s[2] as Vector2) + (s[3] as Vector2) * d
	return Vector3(p.x, y, p.y)

func _in_gate(s0: Array, s1: Array) -> bool:
	return int(s0[0]) == 2 and float(s0[1]) >= float(GATE[0]) - 0.01 and float(s1[1]) <= float(GATE[1]) + 0.01

# ---------------- the wall ----------------
func _muro() -> void:
	home()
	var lens := [line[0].distance_to(line[1]), line[1].distance_to(line[2]), line[2].distance_to(line[3])]
	var keys := ["mur_ti", "mur_panel", "mur_av"]
	var done := {}
	for i in range(stations.size() - 1):
		var s0: Array = stations[i]
		var s1: Array = stations[i + 1]
		if int(s0[0]) != int(s1[0]):
			continue
		var r: int = s0[0]
		var o: Vector2 = outs[r]
		var nout := Vector3(o.x, 0, o.y)
		var g0: float = s0[4]
		var g1: float = s1[4]
		var t0 := g0 + TALL
		var t1 := g1 + TALL
		var x0: float = s0[1]
		var x1: float = s1[1]
		var hole := _in_gate(s0, s1)
		if not hole:
			# the street's face: the picture from BASE to the top, a dark foot under it; or the cream render past the gate
			if r == 2 and x0 >= float(GATE[1]) - 0.01:
				quad(_at(s0, 0, g0 - 0.8), _at(s1, 0, g1 - 0.8), _at(s1, 0, t1), _at(s0, 0, t0), "crema", nout)
			else:
				var span: float = float(GATE[0]) if r == 2 else float(lens[r])
				var u0 := x0 / span
				var u1 := x1 / span
				quad(_at(s0, 0, g0 + BASE), _at(s1, 0, g1 + BASE), _at(s1, 0, t1), _at(s0, 0, t0), keys[r], nout, [Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0), Vector2(u0, 0)])
				quad(_at(s0, 0, g0 - 0.8), _at(s1, 0, g1 - 0.8), _at(s1, 0, g1 + BASE), _at(s0, 0, g0 + BASE), "zocalo", nout)
				done[r] = true
			# the yard's face
			quad(_at(s1, -DEPTH, g1 - 0.8), _at(s0, -DEPTH, g0 - 0.8), _at(s0, -DEPTH, t0), _at(s1, -DEPTH, t1), "revoque", -nout)
		# the coping, over the gate too
		var oa := _at(s0, 0.03, t0)
		var ob := _at(s1, 0.03, t1)
		var ia := _at(s0, -DEPTH - 0.03, t0)
		var ib := _at(s1, -DEPTH - 0.03, t1)
		var up := Vector3(0, COPE, 0)
		quad(oa + up, ob + up, ib + up, ia + up, "albardilla", Vector3.UP)
		quad(oa, ob, ob + up, oa + up, "albardilla", nout)
		quad(ib, ia, ia + up, ib + up, "albardilla", -nout)
		quad(_at(s0, 0, t0), _at(s1, 0, t1), ob, oa, "albardilla", Vector3.DOWN)
		quad(ia, ib, _at(s1, -DEPTH, t1), _at(s0, -DEPTH, t0), "albardilla", Vector3.DOWN)
		pieces += 1
		# what stops walkers, cars and the camera
		var pts := [_flat(s0, 0.02), _flat(s1, 0.02), _flat(s1, -DEPTH - 0.02), _flat(s0, -DEPTH - 0.02)]
		if not hole:                             # (the gate's hole: its two leaves have solids of their own, _portalon)
			_prism(pts, minf(g0, g1) - 1.0, maxf(t0, t1) + COPE)
		MapData.keep_walk_clear(PackedVector2Array(pts))
	murals = done.size()
	# the cracks of the cream stretch: a few dark hairlines down from the coping
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED_N
	var a2: Vector2 = line[2]
	var u2: Vector2 = (line[3] - line[2]).normalized()
	var o2: Vector2 = outs[2]
	for k in range(4):
		var x := rng.randf_range(float(GATE[1]) + 0.4, a2.distance_to(line[3]) - 0.4)
		var p := a2 + u2 * x + o2 * 0.006
		var g := MapData.height(p + o2 * 0.3)
		var top := g + TALL - rng.randf_range(0.02, 0.3)
		var y := top
		var px := p
		for j in range(rng.randi_range(3, 6)):
			var q := px + u2 * rng.randf_range(-0.12, 0.12)
			var yy := y - rng.randf_range(0.12, 0.3)
			bar(Vector3(px.x, y, px.y), Vector3(q.x, yy, q.y), 0.008, 0.004, 0x6e6250)
			px = q
			y = yy

func _flat(s: Array, d: float) -> Vector2:
	return (s[2] as Vector2) + (s[3] as Vector2) * d

# ---------------- the green gate ----------------
## two leaves of green corrugated sheet in a rusty frame, set back in the wall; a peña's tag sprayed across them
func _portalon() -> void:
	var a: Vector2 = line[2]
	var u: Vector2 = (line[3] - line[2]).normalized()
	var p0 := a + u * float(GATE[0])
	var p1 := a + u * float(GATE[1])
	var gw := p0.distance_to(p1)
	var g := minf(MapData.height(p0 + outs[2] * 0.3), MapData.height(p1 + outs[2] * 0.3))
	var top := maxf(MapData.height(p0 + outs[2] * 0.3), MapData.height(p1 + outs[2] * 0.3)) + TALL - 0.01
	face(p0, p1, 0.0)
	# the hole's sides and the lintel over the gate
	quad(Vector3(0, g - 0.8, -DEPTH), Vector3(0, g - 0.8, 0), Vector3(0, top, 0), Vector3(0, top, -DEPTH), "revoque", Vector3(1, 0, 0))
	quad(Vector3(gw, g - 0.8, 0), Vector3(gw, g - 0.8, -DEPTH), Vector3(gw, top, -DEPTH), Vector3(gw, top, 0), "revoque", Vector3(-1, 0, 0))
	box(0.0, g + GATE_H, -DEPTH, gw, top - g - GATE_H, DEPTH, "crema")
	var z := -0.12
	var leaf := (gw - 0.06) / 2.0
	var frame := _xf
	for k in range(2):
		var lx := 0.02 + k * (leaf + 0.02)
		var hinge := Vector3(lx + leaf, 0.0, z + 0.01)
		_xf = frame if k == 0 else frame * Transform3D(Basis(Vector3.UP, OPEN), hinge) * Transform3D(Basis(), -hinge)
		var y0 := g - 0.02
		var lh := GATE_H - 0.02
		box(lx, y0, z, leaf, lh, 0.02, SHEET)                                  # the sheet
		var x := lx + 0.07
		while x < lx + leaf - 0.08:                                            # its ribs
			box(x, y0 + 0.06, z + 0.02, 0.035, lh - 0.12, 0.014, SHEET)
			x += 0.1
		box(lx - 0.005, y0 - 0.005, z - 0.005, leaf + 0.01, 0.055, 0.045, RUST)       # its rusty frame (a hair round the sheet)
		box(lx - 0.005, y0 + lh - 0.05, z - 0.005, leaf + 0.01, 0.055, 0.045, RUST)
		box(lx - 0.005, y0 + 0.05, z - 0.005, 0.05, lh - 0.1, 0.045, RUST)
		box(lx + leaf - 0.045, y0 + 0.05, z - 0.005, 0.05, lh - 0.1, 0.045, RUST)
		box(lx + leaf - 0.2 if k == 0 else lx + 0.12, y0 + 1.0, z + 0.04, 0.08, 0.12, 0.02, 0x3a3a3a)    # the bolt's plate
		# its solid, where the leaf stands (shut, or swung in)
		var c4: Array = []
		for q: Vector3 in [Vector3(lx, 0, z - 0.02), Vector3(lx + leaf, 0, z - 0.02), Vector3(lx + leaf, 0, z + 0.06), Vector3(lx, 0, z + 0.06)]:
			var w3: Vector3 = _xf * q
			c4.append(Vector2(w3.x, w3.z))
		_prism(c4, g - 1.0, g + GATE_H)
	_xf = frame
	gate = true
	ajar = true
	var tw := 0.92
	var th := 0.62
	var tx := 0.02 + (leaf - tw) / 2.0                                         # (on the shut leaf)
	var ty := g + 0.55
	var tz := z + 0.054                                                        # (1.4 cm over the frames)
	quad(Vector3(tx, ty, tz), Vector3(tx + tw, ty, tz), Vector3(tx + tw, ty + th, tz), Vector3(tx, ty + th, tz), "tag", Vector3(0, 0, 1), [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	tagged = true
	home()

# ---------------- the chamfer's panel ----------------
## its two frames: the fair's poster (the banners' cloth and words, a saffron flower) and an old one torn off
func _carteles() -> void:
	var a: Vector2 = line[1]
	var b: Vector2 = line[2]
	var ln := face(a, b, 0.0)
	var gm := (MapData.height(a + outs[1] * 0.3) + MapData.height(b + outs[1] * 0.3)) / 2.0
	for k in range(POSTERS.size()):
		var pp: Array = POSTERS[k]
		var cx: float = ln / 2.0 + float(pp[0])
		var pw: float = pp[1]
		var ph: float = pp[2]
		var y1 := gm + TALL - POSTER_TOP
		var y0 := y1 - ph
		var x0 := cx - pw / 2.0
		var x1 := cx + pw / 2.0
		var f := 0.03
		box(x0 - f, y0 - f, 0.0, pw + 2 * f, f, 0.025, 0xb8bcc0)               # the aluminium frame
		box(x0 - f, y1, 0.0, pw + 2 * f, f, 0.025, 0xb8bcc0)
		box(x0 - f, y0, 0.0, f, ph, 0.025, 0xb8bcc0)
		box(x1, y0, 0.0, f, ph, 0.025, 0xb8bcc0)
		var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		if k == 0:
			quad(Vector3(x0, y0, 0.012), Vector3(x1, y0, 0.012), Vector3(x1, y1, 0.012), Vector3(x0, y1, 0.012), "pancarta", Vector3(0, 0, 1))
			var fs := 0.44
			var fy := y0 + ph * 0.24
			quad(Vector3(cx - fs / 2, fy, 0.024), Vector3(cx + fs / 2, fy, 0.024), Vector3(cx + fs / 2, fy + fs, 0.024), Vector3(cx - fs / 2, fy + fs, 0.024), "flor", Vector3(0, 0, 1), uv)
			var px := 0.0008
			var room := int((pw - 0.08) / px)
			var l0 := _text(Pancarta.linea(0), Vector3(cx, y1 - 0.05, 0.03), 80, Pancarta.color(0), px)
			l0.vertical_alignment = VERTICAL_ALIGNMENT_TOP
			l0.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l0.width = room
			l0.double_sided = false
			var l1 := _text(Pancarta.linea(1), Vector3(cx, y0 + 0.05, 0.03), 34, Pancarta.color(1), px)
			l1.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l1.width = room
			l1.double_sided = false
			Pancarta.apunta(l0, 0)
			Pancarta.apunta(l1, 1)
			words = [l0, l1]
		else:
			quad(Vector3(x0, y0, 0.012), Vector3(x1, y0, 0.012), Vector3(x1, y1, 0.012), Vector3(x0, y1, 0.012), "roto", Vector3(0, 0, 1), uv)
		for sx: float in [x0 + 0.01, x1 - 0.03]:                               # (its screws)
			box(sx, y1 + 0.004, 0.025, 0.02, 0.02, 0.006, 0x8a8e92)
		posters += 1
	home()

# ---------------- the electricity pole ----------------
## a pole of precast concrete lattice: two flanges a little closer at the top, rungs between them, a cross-arm with
## three insulators; the no-parking sign on it facing up the avenue's pavement
func _poste() -> void:
	var o: Vector2 = outs[2]
	var u: Vector2 = (line[3] - line[2]).normalized()
	pole = line[2] + o * POLE_OUT
	var g := MapData.height(pole)
	var ax := Vector3(u.x, 0, u.y)
	var foot := Vector3(pole.x, g, pole.y)
	box_at(foot + Vector3(0, -0.05, 0), ax, 0.36, 0.2, 0.3, "hormigon")
	var tops: Array = []
	for side: float in [-1.0, 1.0]:
		var f0 := foot + ax * (0.1 * side) + Vector3(0, -0.2, 0)
		var f1 := foot + ax * (0.06 * side) + Vector3(0, POLE_H, 0)
		bar(f0, f1, 0.07, 0.07, "hormigon")
		tops.append(f1)
	var y := 0.35
	while y < POLE_H - 0.2:
		var t := y / POLE_H
		var w := lerpf(0.1, 0.06, t)
		bar(foot + ax * (-w) + Vector3(0, y, 0), foot + ax * w + Vector3(0, y, 0), 0.06, 0.04, "hormigon")
		y += 0.42
	var arm := Vector3(o.x, 0, o.y)
	var ay := foot + Vector3(0, POLE_H - 0.5, 0)
	bar(ay - arm * 0.6, ay + arm * 0.6, 0.08, 0.08, 0x5f6466)
	for k in [-0.5, 0.0, 0.5]:
		var at: Vector3 = ay + arm * k + Vector3(0, 0.04, 0)
		drum(at, 0.045, 0.03, 0.16, 0x7a6a58, 8)
	poles += 1
	# the sign: a disc on a bracket, facing south along the pavement (towards the traffic of that side)
	var sc := foot + Vector3(0, SIGN_Y, 0) + ax * 0.13
	_xf = Transform3D(Basis(-arm, Vector3.UP, ax), sc)
	box(-0.025, -0.25, -0.1, 0.05, 0.5, 0.1, 0x6a6e70)                         # its bracket (narrower than the rungs)
	var r := 0.3
	quad(Vector3(-r, -r, 0.012), Vector3(r, -r, 0.012), Vector3(r, r, 0.012), Vector3(-r, r, 0.012), "senal", Vector3(0, 0, 1), [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	quad(Vector3(r, -r, 0.004), Vector3(-r, -r, 0.004), Vector3(-r, r, 0.004), Vector3(r, r, 0.004), "senal_dorso", Vector3(0, 0, -1), [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	signs += 1
	home()
	var c := [pole + u * 0.2 + o * 0.12, pole + u * 0.2 - o * 0.12, pole - u * 0.2 - o * 0.12, pole - u * 0.2 + o * 0.12]
	_prism(c, g - 0.5, g + 3.0)
	MapData.keep_walk_clear(PackedVector2Array(c))

## a box standing on `foot` turned along `ax`: `w` along it, `d` across, `h` high
func box_at(foot: Vector3, ax: Vector3, w: float, d: float, h: float, key) -> void:
	var across := ax.cross(Vector3.UP).normalized()
	_xf = Transform3D(Basis(ax, Vector3.UP, across), foot)
	box(-w / 2.0, 0.0, -d / 2.0, w, h, d, key)
	home()

# ---------------- the pavement along the Teniente Infante ----------------
## The map draws the asphalt up to the wall on the Teniente Infante (and to tinf_c18's front), the avenue has its
## pavement: a strip of the houses' slabs PAVE wide from tinf_c18's corner along the wall and round the chamfer to the
## avenue's, a line of kerb stones at its edge. Nothing solid: walkers stand on it, cars still go by (their lane keeps
## to the middle of this street; the self-test measures it).
var strip_decks: Array = []                      # the pavement's tops people walk on (MapData.decks)

func _acera() -> void:
	home()
	var pts: Array = []                          # [the wall's foot, the way out (mitred at the chamfer), the ground, run]
	var o0: Vector2 = outs[0]
	var n := maxi(1, int(ceil(C18_NE.distance_to(A) / STEP)))
	for k in range(n):
		var p := C18_NE.lerp(A, float(k) / n)
		pts.append([p, o0, MapData.height(p + o0 * 0.3), 0])
	for st in stations:
		if int(st[0]) == 2:
			break
		var p: Vector2 = st[2]
		if (pts[-1][0] as Vector2).distance_to(p) < 0.02:
			continue
		pts.append([p, st[3], float(st[4]), int(st[0])])
	for i in range(pts.size() - 1):
		var a: Array = pts[i]
		var b: Array = pts[i + 1]
		var pa: Vector2 = a[0]
		var pb: Vector2 = b[0]
		var ma: Vector2 = a[1]
		var mb: Vector2 = b[1]
		var ya: float = float(a[2]) + PAVE_UP
		var yb: float = float(b[2]) + PAVE_UP
		var o: Vector2 = outs[int(b[3])]          # (the run this stretch lies along)
		var nout := Vector3(o.x, 0, o.y)
		var w0 := PAVE - KERB
		quad(_v(pa, ma, 0.0, ya), _v(pb, mb, 0.0, yb), _v(pb, mb, w0, yb), _v(pa, ma, w0, ya), "acera_t", Vector3.UP)
		quad(_v(pa, ma, w0, ya + 0.012), _v(pb, mb, w0, yb + 0.012), _v(pb, mb, PAVE, yb + 0.012), _v(pa, ma, PAVE, ya + 0.012), 0xb9b4a8, Vector3.UP)
		quad(_v(pb, mb, w0, yb), _v(pa, ma, w0, ya), _v(pa, ma, w0, ya + 0.012), _v(pb, mb, w0, yb + 0.012), 0xb9b4a8, -nout)
		quad(_v(pa, ma, PAVE, ya - 0.2), _v(pb, mb, PAVE, yb - 0.2), _v(pb, mb, PAVE, yb + 0.012), _v(pa, ma, PAVE, ya + 0.012), 0xa9a498, nout)
		pave_edge.append([pa + ma * PAVE, int(a[3])])
		pavement += 1
		# people walk on its top, not on the asphalt under it (Sistemas, 5 Dec 2026: the feet were 5 cm in the slab)
		var ring := PackedVector2Array([pa, pb, pb + mb * PAVE, pa + ma * PAVE])
		var mid := (pa + pb + pb + mb * PAVE + pa + ma * PAVE) / 4.0
		var run_len := maxf(0.01, pa.distance_to(pb))
		var dir := (pb - pa) / run_len
		var reach := run_len / 2.0 + PAVE + 0.5
		strip_decks.append({"o": mid, "poly": ring, "r2": reach * reach, "top": (ya + yb) / 2.0, "grad": dir * ((yb - ya) / run_len)})
	# its two ends, down to the road
	for e in [[pts[0], pts[1], -1.0], [pts[-1], pts[-2], -1.0]]:
		var p: Vector2 = e[0][0]
		var m: Vector2 = e[0][1]
		var d: Vector2 = ((e[1][0] as Vector2) - p).normalized() * float(e[2])
		var y: float = float(e[0][2]) + PAVE_UP + 0.012
		quad(_v(p, m, 0.0, y - 0.25), _v(p, m, PAVE, y - 0.25), _v(p, m, PAVE, y), _v(p, m, 0.0, y), 0xa9a498, Vector3(d.x, 0, d.y))
	pave_edge.append([(pts[-1][0] as Vector2) + (pts[-1][1] as Vector2) * PAVE, int(pts[-1][3])])
	MapData.decks = strip_decks + MapData.decks       # (a new array: MapData indexes its decks again)

func _v(p: Vector2, m: Vector2, d: float, y: float) -> Vector3:
	var q := p + m * d
	return Vector3(q.x, y, q.y)

# ---------------- the saffron in the yard ----------------
## behind the ajar gate, at the foot of the back tree: you have to go in to find it (the user, 5 Dec 2026)
func _azafran() -> void:
	var flower := Node3D.new()
	flower.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
	for k in range(5):
		flower.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
	flower.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
	flower.position = Vector3(SAFFRON.x, MapData.height(SAFFRON) + MOSS_UP - 0.08, SAFFRON.y)
	add_child(flower)
	saffron_spot = SAFFRON
	var game = W.get_parent()                           # (the game: the world is its child)
	if game != null and game.get("flowers") != null:
		(game.flowers as Array).append({"node": flower, "p": saffron_spot, "id": "mural", "hidden": true})      # (hidden: Sistemas keeps count of these)

# ---------------- the avenue block's walls the yard sees ----------------
## castilla_b038's side: cream render, the bare brick of an older wall along its foot
func _medianeras() -> void:
	var house := PackedVector2Array()
	for hd in MapData.houses:
		if String(hd["id"]) == HOUSE_B038:
			var raw: Array = hd["pieces"][0]["ring"]
			for i in range(0, raw.size(), 2):
				house.append(Vector2(float(raw[i]), float(raw[i + 1])))
	if house.size() < 3:
		return
	var foot := MapData.height(S)
	var top := foot + B038_H - 0.35
	for e in SKIN:
		var p: Vector2 = e[0]
		var q: Vector2 = e[1]
		var ln := p.distance_to(q)
		var d := (q - p) / ln
		var n := Vector2(-d.y, d.x)
		var e0 := p
		if Geometry2D.is_point_in_polygon((p + q) / 2.0 + n * 0.4, house):
			e0 = q
			d = -d
			n = -n
		_xf = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(n.x, 0, n.y)), Vector3(e0.x, 0.0, e0.y))
		var g0 := minf(MapData.height(p), MapData.height(q))
		quad(Vector3(0.0, g0 - 1.0, 0.03), Vector3(ln, g0 - 1.0, 0.03), Vector3(ln, top, 0.03), Vector3(0.0, top, 0.03), "encalado", Vector3(0, 0, 1))
		box(0.02, g0 - 0.6, 0.03, ln - 0.04, 0.6 + 2.6, 0.016, "ladrillo")
		box(0.02, g0 + 2.6, 0.03, ln - 0.04, 0.06, 0.04, "albardilla")
		skins += 1
		home()

## the yard's back edge between the two blocks has no house of the map: a wall of brick, three metres over the yard
func _fondo() -> void:
	var p: Vector2 = BACK[0]
	var q: Vector2 = BACK[1]
	var d := (q - p).normalized()
	var n := Vector2(-d.y, d.x)
	var mid := (A + S + C) / 3.0
	if n.dot(mid - p) < 0.0:
		n = -n
	var g := maxf(MapData.height(p), MapData.height(q))
	_xf = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(n.x, 0, n.y)), Vector3(p.x, 0.0, p.y))
	box(0.0, g - 1.5, 0.03, p.distance_to(q), 4.5, 0.22, "ladrillo")
	box(-0.02, g + 3.0, 0.01, p.distance_to(q) + 0.04, 0.06, 0.26, "albardilla")
	home()
	_prism([p + n * 0.03, q + n * 0.03, q + n * 0.25, p + n * 0.25], g - 2.0, g + 3.0)
	back_wall = true

# ---------------- the yard inside ----------------
func _suelo() -> void:
	# its outline: the wall's back face, then round the two blocks
	var inner: Array = []
	for s in stations:
		var p := _flat(s, -DEPTH)
		if inner.is_empty() or (inner[-1] as Vector2).distance_to(p) > 0.02:
			inner.append(p)
	inner.reverse()                              # (S's end first, then up the avenue, round the chamfer, down to A)
	for p: Vector2 in inner:
		_ring.append(p)
	for p: Vector2 in YARD_HOUSES:
		_ring.append(p)
	var shrunk: Array = Geometry2D.offset_polygon(_ring, -0.12)
	if not shrunk.is_empty() and _area(shrunk[0]) > _area(_ring):       # (the other way round: shrink it the other way)
		shrunk = Geometry2D.offset_polygon(_ring, 0.12)
	if shrunk.is_empty():
		return
	var ring: PackedVector2Array = shrunk[0]
	var pts := PackedVector2Array()
	for i in range(ring.size()):
		var a: Vector2 = ring[i]
		var b: Vector2 = ring[(i + 1) % ring.size()]
		var n := maxi(1, int(ceil(a.distance_to(b) / MOSS_STEP)))
		for k in range(n):
			pts.append(a.lerp(b, float(k) / n))
	var lo := Vector2(1e9, 1e9)
	var hi := Vector2(-1e9, -1e9)
	for q in ring:
		lo = lo.min(q)
		hi = hi.max(q)
	var y := lo.y + MOSS_STEP * 0.5
	while y < hi.y:
		var x := lo.x + MOSS_STEP * 0.5
		while x < hi.x:
			var c := Vector2(x, y)
			if Geometry2D.is_point_in_polygon(c, ring) and _off_ring(c, ring) > MOSS_STEP * 0.4:
				pts.append(c)
			x += MOSS_STEP
		y += MOSS_STEP
	var idx := Geometry2D.triangulate_delaunay(pts)
	for t in range(0, idx.size(), 3):
		var p0: Vector2 = pts[idx[t]]
		var p1: Vector2 = pts[idx[t + 1]]
		var p2: Vector2 = pts[idx[t + 2]]
		if not Geometry2D.is_point_in_polygon((p0 + p1 + p2) / 3.0, ring):
			continue
		var v0 := Vector3(p0.x, MapData.height(p0) + MOSS_UP, p0.y)
		var v1 := Vector3(p1.x, MapData.height(p1) + MOSS_UP, p1.y)
		var v2 := Vector3(p2.x, MapData.height(p2) + MOSS_UP, p2.y)
		if (v1 - v0).cross(v2 - v0).y < 0.0:
			var sw := v1
			v1 = v2
			v2 = sw
		tri(v0, v1, v2, "musgo", Vector3.UP)
		moss_tris += 1
	pieces += 1
	var keep: Array = []
	for tr in TREES:
		var t: Vector2 = tr[0]
		_arbol(t, float(tr[1]))
		keep.append(t)
		trees += 1
	keep.append(SAFFRON)
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED_N
	var tries := 0
	while weeds < WEEDS and tries < WEEDS * 40:
		tries += 1
		var c := Vector2(rng.randf_range(lo.x, hi.x), rng.randf_range(lo.y, hi.y))
		if not Geometry2D.is_point_in_polygon(c, ring) or _off_ring(c, ring) < 0.25:
			continue
		if _off_ring(c, ring) > 1.2 and rng.randf() < 0.5:
			continue
		if keep.any(func(k): return (k as Vector2).distance_to(c) < 0.9):
			continue
		_mata(c, rng)
		weeds += 1

func _area(r: PackedVector2Array) -> float:
	var a := 0.0
	for i in range(r.size()):
		a += r[i].cross(r[(i + 1) % r.size()])
	return absf(a) / 2.0

## how far a point is from the nearest side of a ring
func _off_ring(c: Vector2, ring: PackedVector2Array) -> float:
	var best := 1e9
	for i in range(ring.size()):
		var p := Geometry2D.get_closest_point_to_segment(c, ring[i], ring[(i + 1) % ring.size()])
		best = minf(best, p.distance_to(c))
	return best

## a tuft of weeds (tinf_solar.gd's)
func _mata(c: Vector2, rng: RandomNumberGenerator) -> void:
	var g := MapData.height(c) + MOSS_UP - 0.02
	var col: int = WEED_COLS[rng.randi() % WEED_COLS.size()]
	var tall := rng.randf_range(0.25, 0.7)
	var n := rng.randi_range(5, 8)
	for k in range(n):
		var a := TAU * k / n + rng.randf_range(-0.3, 0.3)
		var lean := rng.randf_range(0.08, 0.28)
		var h := tall * rng.randf_range(0.7, 1.15)
		bar(Vector3(c.x, g, c.y), Vector3(c.x + cos(a) * lean, g + h, c.y + sin(a) * lean), 0.035, 0.012, col, a)
	ball(Vector3(c.x, g + 0.04, c.y), 0.14, col, 0.45, 7, 3)
	if rng.randf() < 0.25:
		var hh := rng.randf_range(0.8, 1.3)
		var tip := Vector3(c.x + rng.randf_range(-0.08, 0.08), g + hh, c.y + rng.randf_range(-0.08, 0.08))
		bar(Vector3(c.x, g, c.y), tip, 0.025, 0.025, 0xa89a62)
		ball(tip, 0.06, 0x9a8a58, 1.0, 7, 4)

## a tree of heaven gone wild in the yard (tinf_solar.gd's tree, taller and lighter: it shows well over the wall)
func _arbol(f: Vector2, k := 1.0) -> void:
	var g := MapData.height(f)
	var turn := Basis(Vector3.UP, fposmod(f.x * 1.7 + f.y * 0.9, TAU))
	var segs: Array = [[Vector2(0, 0), 0.0, 0.22, 0.19], [Vector2(0.08, 0.05), 0.8, 0.19, 0.16], [Vector2(-0.04, 0.12), 1.6, 0.16, 0.14]]
	for s in segs:
		var o: Vector2 = s[0]
		drum(Vector3(f.x + o.x * k, g + (float(s[1]) - 0.3 * float(s[1] == 0.0)) * k, f.y + o.y * k), float(s[2]) * k, float(s[3]) * k, (0.85 + 0.3 * float(s[1] == 0.0)) * k, BARK if s != segs[1] else BARK_D, 9)
	var fork := Vector3(f.x - 0.04 * k, g + 2.4 * k, f.y + 0.12 * k)
	var limbs: Array = [Vector3(1.3, 2.0, 0.4), Vector3(-1.1, 2.3, 0.6), Vector3(0.2, 2.2, -1.2)]
	var tops: Array = []
	for l: Vector3 in limbs:
		var lt: Vector3 = turn * l * k
		var mid := fork + lt * 0.5 + turn * Vector3(0.15, 0.0, -0.1) * k
		var tip := fork + lt
		bar(fork, mid, 0.12 * k, 0.12 * k, BARK)
		bar(mid, tip, 0.08 * k, 0.08 * k, BARK_D)
		tops.append(tip)
	var clumps: Array = [[tops[0], 1.15], [tops[1], 1.25], [tops[2], 1.1], [fork + Vector3(0.1, 2.8, 0.0) * k, 1.3],
		[(tops[0] + tops[2]) / 2.0 + Vector3(0, 0.5, 0) * k, 1.0], [(tops[1] + tops[2]) / 2.0 + Vector3(0, 0.45, 0) * k, 0.95]]
	for c in clumps:
		var at: Vector3 = c[0]
		ball(at + Vector3(0, 0.25, 0) * k, float(c[1]) * k, "hoja", 0.6, 12, 7)
	var oct: Array = []
	for q in range(8):
		oct.append(f + Vector2(cos(TAU * q / 8.0), sin(TAU * q / 8.0)) * 0.22 * k)
	_prism(oct, g - 1.0, g + 2.2)
