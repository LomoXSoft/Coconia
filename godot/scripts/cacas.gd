extends RefCounted
## Dog muck about the town (the user, 28 Nov 2026): opened by El Ecoletas once his masks are handed out (eco.gd: "que la
## gente le gusta mucho tener animales pero luego no tienen cuidado de donde cagan"). Like the public saffron (game.gd
## _spread_saffron): N of them about the pavements and the residential streets, laid again somewhere else each new day
## of the game, and taken just by walking over them, +1 Punto Cívico each. Not spinning in the air as the saffron does
## ("quedaría muy poco estético tener mierdas flotando"): flat on the ground, with the stink rising off them in wavy
## green lines and three flies going round, both drawn by the card (two little shaders: nothing to tick). Never in the
## Modo Golismeo. G.stats["cacas"]: how many you have picked up; "cacas_dia" the day they were laid and "cacas_hoy"
## how many of that day's are taken, so that a game loaded the same day lays only the ones still about.

const Parts = preload("res://scripts/parts.gd")
const N := 18
const AWAY := 15.0              # metres from yesterday's at least
const PICK := 1.0               # walk this close and it is taken
const SEEN := 55.0              # drawn this far from the camera
const HOUSES := 6.0             # in the town: a house's wall within this of it (not a track between fields)

const SMELL := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
varying float ph;
void vertex() {
	ph = MODEL_MATRIX[3].x * 0.37 + MODEL_MATRIX[3].z * 0.61;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float up = 1.0 - UV.y;
	float a = 0.0;
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float x0 = 0.28 + fi * 0.22 + sin(ph + fi) * 0.03;
		float wav = x0 + sin(up * 10.0 - TIME * 3.2 + fi * 2.1 + ph) * 0.06 * (0.4 + up);
		float line = smoothstep(0.04, 0.014, abs(UV.x - wav));
		float fade = smoothstep(0.0, 0.18, up) * (1.0 - smoothstep(0.5, 0.98, up));
		float puff = 0.55 + 0.45 * sin(up * 5.0 - TIME * 2.4 + fi * 1.7 + ph);
		a = max(a, line * fade * puff);
	}
	ALBEDO = vec3(0.56, 0.72, 0.22);
	ALPHA = a * 0.75;
}
"""
const FLIES := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
varying float ph;
void vertex() {
	ph = MODEL_MATRIX[3].x * 0.53 + MODEL_MATRIX[3].z * 0.29;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float a = 0.0;
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float t = TIME * (2.3 + fi * 0.8) + fi * 2.1 + ph;
		vec2 p = vec2(0.5, 0.5) + vec2(cos(t) * (0.3 - fi * 0.05), sin(t * 1.37 + fi) * 0.26);
		p += vec2(sin(TIME * 19.0 + fi * 5.0 + ph), cos(TIME * 15.0 + fi * 3.0)) * 0.014;
		a = max(a, smoothstep(0.04, 0.022, length(UV - p)));
	}
	ALBEDO = vec3(0.04, 0.04, 0.05);
	ALPHA = a;
}
"""

var G
var list: Array = []            # [{node, p}]
var day := -1                   # the day they were last laid
var _smell: ShaderMaterial
var _flies: ShaderMaterial

func setup(game) -> void:
	G = game

## with El Ecoletas's reusable bags in your backpack (the user, 28 Nov 2026: "que el Ecoletas te dé el objeto clave,
## bolsas reutilizables, que desbloquee recoger mierdas")
func on() -> bool:
	return G != null and not G.chavisca and bool(G.stats.get("bolsas", false))

## El Ecoletas has just asked you: out they come
func opened() -> void:
	spread()
	G.hud.toast(Loc.t("t_cacas_on"), 6.0)

func spread() -> void:
	day = int(G.day_n)
	var before: Array = list.map(func(c): return c["p"])
	clear()
	if not on():
		return
	var spots: Array = MapData.segs.filter(func(s): return s.road["k"] != 0 or s.road["h"] == "residential")
	if spots.is_empty():
		return
	if int(G.stats.get("cacas_dia", -1)) != day:
		G.stats["cacas_dia"] = day
		G.stats["cacas_hoy"] = 0
	var want: int = maxi(0, N - int(G.stats.get("cacas_hoy", 0)))
	var made := 0
	var tries := 0
	while made < want and tries < N * 30:
		tries += 1
		var s = spots.pick_random()
		if s.a.distance_to(s.b) < 8.0:
			continue
		# on the pavement, in the middle stretch of a street (not by the corners and their zebra crossings): just past the
		# kerb, where the dogs are walked, and only where the houses leave room for it
		var u: Vector2 = (s.b - s.a).normalized()
		var side := Vector2(-u.y, u.x) * (1.0 if randf() < 0.5 else -1.0)
		var mid: Vector2 = s.a.lerp(s.b, randf_range(0.3, 0.7))
		var off: float = s.hw + randf_range(0.45, 0.9)
		var fp: Vector2 = mid + side * off
		if MapData.room_at(mid) < off + 0.45 or MapData.road_edge_dist(fp) < 0.3 or MapData.room_at(fp) > HOUSES:
			continue
		if before.any(func(q): return (q as Vector2).distance_squared_to(fp) < AWAY * AWAY):
			continue
		if list.any(func(c): return (c["p"] as Vector2).distance_squared_to(fp) < 400.0):
			continue
		var node := _make()
		node.position = Vector3(fp.x, MapData.foot(fp), fp.y)
		node.rotation.y = randf() * TAU
		G.add_child(node)
		list.append({"node": node, "p": fp})
		made += 1

func clear() -> void:
	for c in list:
		if is_instance_valid(c["node"]):
			c["node"].queue_free()
	list.clear()

## one of them: a brown swirl flat on the ground, the stink and the flies over it
func _make() -> Node3D:
	if _smell == null:
		_smell = ShaderMaterial.new()
		_smell.shader = Shader.new()
		_smell.shader.code = SMELL
		_flies = ShaderMaterial.new()
		_flies.shader = Shader.new()
		_flies.shader.code = FLIES
	var g := Node3D.new()
	# (the size of a dog's, for figures with heads half a metre round: a hand's breadth and a half across)
	for part in [[Vector3(0.0, 0.02, 0.0), Vector3(0.15, 0.05, 0.13), 0x5a3a1c], [Vector3(0.01, 0.055, 0.006), Vector3(0.105, 0.045, 0.092), 0x63401f],
			[Vector3(0.018, 0.088, 0.01), Vector3(0.064, 0.038, 0.056), 0x5a3a1c], [Vector3(0.026, 0.113, 0.013), Vector3(0.026, 0.03, 0.023), 0x6b4524]]:
		var mi = Parts.part("ball", part[2], part[0], part[1])
		mi.visibility_range_end = SEEN
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.add_child(mi)
	for fx in [[_smell, Vector2(0.4, 0.58), 0.4], [_flies, Vector2(0.6, 0.45), 0.3]]:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = fx[1]
		q.mesh = qm
		q.material_override = fx[0]
		q.position = Vector3(0.0, fx[2], 0.0)
		q.visibility_range_end = SEEN * 0.6
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.add_child(q)
	return g

func tick(_dt: float, pp: Vector2) -> void:
	if not on():
		if not list.is_empty():
			clear()
		return
	if day != int(G.day_n):
		spread()
	if G.in_car != null or G.dlg != null or not (G.phase == "play" or G.phase == "free") or G.indoors:
		return
	for i in range(list.size()):
		if (list[i]["p"] as Vector2).distance_squared_to(pp) < PICK * PICK:
			_take(i)
			return

func _take(i: int) -> void:
	var c: Dictionary = list[i]
	if is_instance_valid(c["node"]):
		c["node"].queue_free()
	list.remove_at(i)
	G.stats["cacas"] = int(G.stats.get("cacas", 0)) + 1
	G.stats["cacas_hoy"] = int(G.stats.get("cacas_hoy", 0)) + 1
	G.add_pc(1, true)
	G.hud.toast(Loc.t("t_caca").pick_random(), 2.4)
	Sfx.noise(0.12, -16.0)
	Sfx.jingle([523, 659], 0.06)
