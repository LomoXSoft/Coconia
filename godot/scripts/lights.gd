extends Node3D
## The town after dark. Iron lanterns on brackets up the house fronts (there is one every few doors, as in any
## Manchego village), the lamp posts of the plaza, and the glow in front of the shops, the garage and the terrazas.
##
## There are a couple of thousand lanterns and only so many real lights the renderer can afford, so the lantern
## glass simply glows, and a small pool of real lights is kept on whichever lanterns are nearest to you.
##
## (The user, 5 Dec 2026: «Las farolas se encienden según te acercas y se apagan según te alejas. Queda horrible y rompe
## la inmersión». So a real light never jumps: it goes down where it is, moves in the dark and comes up again on its new
## lantern; the furthest of the pool are dimmed by distance, so that the one handed over is all but dark already; and a
## lantern only takes the light of one clearly further off, so nothing flickers on the edge. The lamp posts' glass is
## drawn as far as their posts are, and past where their glass is no longer drawn a soft glow stands for it.)

const Parts = preload("res://scripts/parts.gd")

const POOL := 16               # real lights shared out among the nearest lanterns (32 until 17 Nov 2026: the night cost 8 ms more than the day)
const POOL_LOW := 10           # ...of which a phone, or Muy baja, uses this many (the mobile renderer takes 8 a mesh anyway)
const FADE_IN := 0.6           # seconds a real light takes to come up on its lantern...
const FADE_OUT := 0.35         # ...and to go down where it was before it moves
const STEAL := 0.85            # a lantern takes the light of another only if that one is further off than itself by this much
const JUMP := 40.0             # (moved further than this between two looks -- a door, a cut -- the lights are put straight there)
const HEAD_FAR := 220.0        # how far a lamp post's head (its glass, hat, corners) is drawn: as far as its shaft (Parts.thin)
const CELL := 48.0
const WARM := Color(1.0, 0.8, 0.5)
const WARM2 := Color(1.0, 0.68, 0.38)      # (luz.gd level 2: warmer, like a sodium lamp or a bulb)

var game
var night := 0.0
var spots: Array = []          # Vector3: where each lantern hangs
var _grid := {}                # Vector2i -> Array of indices into spots
var _pool: Array = []          # OmniLight3D
var _shop: Array = []          # [OmniLight3D, energy when fully dark]
var _glass: StandardMaterial3D
var _t := 0.0
var level := 0                 # the light's level (luz.gd)
var _lamp_of := {}             # spot index -> [its body, its glass, standing]: a lamp that can be knocked down (world.lamp_bodies)
# the pool, light by light
var _spot := PackedInt32Array()      # the lantern it is on (-1: none; also its meta "spot")
var _goal := PackedInt32Array()      # the lantern it is on its way to (-1: none): it moves there once it is dark
var _k := PackedFloat32Array()       # how far up it is (0 dark .. 1 full)
var _edge := PackedFloat32Array()    # its share by distance: 1 near you, 0 at the edge of what the pool covers
var _base := 0.0                     # a light's energy at full (set_night)
var _reach := 30.0                   # how far off the furthest lantern the pool covers is (smoothed towards _reach_goal)
var _reach_goal := 30.0
var _picked := Vector2(INF, INF)     # where the last share-out was made
var _snap := true                    # the next share-out puts the lights straight where they go (they were out)
# the lamp posts (add_lamp)
var _lamps: Array = []               # their spot indices
var _heads: Array = []               # the pieces of the knockable ones' heads (MeshInstance3D): drawn as far as their posts
var _glow: MultiMeshInstance3D       # a soft glow over each, past where its own glass is drawn
var _glow_mat: ShaderMaterial
var _glow_of := {}                   # spot index -> its glow's instance
var _glow_dirty := false
var _far_seen := Vector2(-1, -1)     # (Parts.draw, Parts.detail) last put to the heads and the glow

## a soft round glow that always faces the camera, a few pixels wide however far off, and fading in only past where the
## lamp's own glass stops being drawn (near0..near1); one draw call for all of them. An instance scaled to nothing is a
## lamp knocked down.
const GLOW_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.8, 0.5);
uniform float power = 0.0;
uniform float near0 = 12.0;
uniform float near1 = 22.0;
varying float fade;
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz;
	vec3 to_cam = CAMERA_POSITION_WORLD - c;
	float d = length(to_cam);
	float s = length(MODEL_MATRIX[0].xyz) * max(0.9, d * 0.005);
	c += to_cam / max(d, 0.001) * 0.6;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, vec4(c, 1.0));
	fade = smoothstep(near0, near1, d);
}
void fragment() {
	float a = clamp(1.0 - length(UV - vec2(0.5)) * 2.0, 0.0, 1.0);
	ALBEDO = tint * power;
	ALPHA = a * a * fade;
}
"""

func setup(game_) -> void:
	game = game_
	_glass = StandardMaterial3D.new()
	_glass.albedo_color = Color(0.93, 0.9, 0.8)
	_glass.emission_enabled = true
	_glass.emission = WARM
	_glass.emission_energy_multiplier = 0.0
	_lanterns()
	for i in range(POOL):
		var l := OmniLight3D.new()
		l.light_color = WARM
		l.omni_range = 17.0
		l.omni_attenuation = 1.0
		l.shadow_enabled = false
		l.light_energy = 0.0
		l.visible = false
		l.distance_fade_enabled = true
		l.distance_fade_begin = 85.0
		l.distance_fade_length = 25.0
		l.position = Vector3(0, -1000, 0)
		l.set_meta("spot", -1)
		add_child(l)
		_pool.append(l)
	_spot.resize(POOL)
	_spot.fill(-1)
	_goal.resize(POOL)
	_goal.fill(-1)
	_k.resize(POOL)
	_k.fill(0.0)
	_edge.resize(POOL)
	_edge.fill(0.0)

func _add_spot(p: Vector3) -> void:
	spots.append(p)
	var key := Vector2i(int(floor(p.x / CELL)), int(floor(p.z / CELL)))
	if not _grid.has(key):
		_grid[key] = []
	_grid[key].append(spots.size() - 1)

## one lantern every so often along every house front that looks onto a street
func _lanterns() -> void:
	var taken := {}
	var places: Array = []         # [Vector3 position, heading]
	for style in range(MapData.walls.size()):
		if style == 4:
			continue                # (warehouses go without)
		var w: Array = MapData.walls[style]
		for i in range(0, w.size(), 7):
			var a := Vector2(w[i], w[i + 1])
			var b := Vector2(w[i + 2], w[i + 3])
			var length := a.distance_to(b)
			if length < 5.0 or a.length() > 1500.0:
				continue
			var n := Vector2(b.y - a.y, -(b.x - a.x)) / length          # outwards (the rings are counter-clockwise)
			var mid := (a + b) / 2.0
			var out := mid + n * 3.0                                   # (so each side of a street gets its own)
			var cell := Vector2i(int(floor(out.x / 13.0)), int(floor(out.y / 13.0)))
			if taken.has(cell):
				continue
			if MapData.road_edge_dist(mid + n * 2.5) > 5.5:
				continue            # a back wall, a yard: nobody to light the way for
			taken[cell] = true
			var h: float = minf(float(w[i + 4]) - 0.7, 3.5)
			var street: float = MapData.height(mid + n * 0.62)
			if style < MapData.wall_y.size():               # (never over the eaves, though, where the street runs high against the house)
				h = minf(h, float(MapData.wall_y[style][i / 7]) + float(w[i + 4]) - 0.5 - street)
			h += street
			places.append([Vector3(mid.x + n.x * 0.62, h, mid.y + n.y * 0.62), atan2(n.x, n.y)])
	var iron := MultiMesh.new()
	iron.transform_format = MultiMesh.TRANSFORM_3D
	iron.mesh = BoxMesh.new()
	iron.instance_count = places.size() * 2
	var glass := MultiMesh.new()
	glass.transform_format = MultiMesh.TRANSFORM_3D
	glass.mesh = BoxMesh.new()
	glass.instance_count = places.size()
	for k in range(places.size()):
		var at: Vector3 = places[k][0]
		var turn := Basis(Vector3.UP, places[k][1])
		iron.set_instance_transform(k * 2, Transform3D(turn * Basis.from_scale(Vector3(0.06, 0.06, 0.66)), at + turn * Vector3(0, 0.36, -0.3)))      # the bracket
		iron.set_instance_transform(k * 2 + 1, Transform3D(turn * Basis.from_scale(Vector3(0.4, 0.07, 0.4)), at + Vector3(0, 0.27, 0)))               # the cap
		glass.set_instance_transform(k, Transform3D(turn * Basis.from_scale(Vector3(0.3, 0.46, 0.3)), at))
		_add_spot(at + turn * Vector3(0, -0.1, 0.7))
	for pair in [[iron, Parts.mat(0x24262b)], [glass, _glass]]:
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = pair[0]
		mi.material_override = pair[1]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)

## a lamp post somebody else has built (the plaza): it joins the lanterns. With its body (props.gd has it as street
## furniture) it is dark while it is knocked down, its glass too, and lit again once it is put back (the user, 1 Dec 2026:
## "destructibles y que se apaguen al romperlas")
## Its head (the glass, and what is round it up the post) is drawn as far as the post is: Parts.thin would have put the
## small glass out of sight at 25 to 42 m, and a lit lantern popped on and off as you came and went (the user, 5 Dec
## 2026). Every lamp post gets a glow too, for past where its glass is drawn.
func add_lamp(p: Vector3, body: Node3D = null, glass: Array = []) -> void:
	_add_spot(p)
	var i := spots.size() - 1
	_lamps.append(i)
	_glow_dirty = true
	if body != null:
		_lamp_of[i] = [body, glass, true]
		# its glass, and the biggest other piece up there (the lantern's hat, the disc's shell): the rest of the head --
		# corners, rim, collars, a draw call each -- goes as Parts.thin says, too small to miss
		var hat: MeshInstance3D = null
		var big := 0.0
		for c in body.get_children():
			if c is MeshInstance3D and (c as MeshInstance3D).mesh != null and (c as MeshInstance3D).position.y > 2.8 and not glass.has(c):
				var sz: Vector3 = (c as MeshInstance3D).mesh.get_aabb().size * (c as MeshInstance3D).scale.abs()
				if sz.x * sz.z > big:                    # (by its footprint: the widest, not the longest -- a corner post is long)
					big = sz.x * sz.z
					hat = c
		for gm in glass:
			if gm is MeshInstance3D:
				_head(gm)
		if hat != null:
			_head(hat)

## a piece of a lamp post's head: drawn as far as the post (a range of its own, no "far0", so Parts.thin/retune leave it)
func _head(mi: MeshInstance3D) -> void:
	if mi.has_meta("far0"):
		mi.remove_meta("far0")
	mi.visibility_range_end = HEAD_FAR * Parts.draw
	mi.visibility_range_end_margin = 4.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # (as Parts.thin does for anything this small)
	_heads.append(mi)
	_far_seen = Vector2(-1, -1)

## the graphics options have changed (or the lamps): the heads and the glow put to them
func _retune_far() -> void:
	var key := Vector2(Parts.draw, Parts.detail)
	if key == _far_seen:
		return
	_far_seen = key
	for mi in _heads:
		if is_instance_valid(mi):
			(mi as MeshInstance3D).visibility_range_end = HEAD_FAR * Parts.draw      # (0: no limit, as the option says)
	if _glow_mat != null:
		# where a small glass (under 0.7 m: 60 m, times the options) stops being drawn, a little before
		var x: float = 60.0 * Parts.draw * Parts.detail * 0.55 if Parts.draw > 0.0 else 40.0
		_glow_mat.set_shader_parameter("near0", x * 0.55)
		_glow_mat.set_shader_parameter("near1", x)

## the lamp posts' glow: one multimesh for all of them
func _build_glow() -> void:
	_glow_dirty = false
	if _glow == null:
		_glow_mat = ShaderMaterial.new()
		var sh := Shader.new()
		sh.code = GLOW_SHADER
		_glow_mat.shader = sh
		_glow = MultiMeshInstance3D.new()
		_glow.material_override = _glow_mat
		_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_glow.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		_glow.extra_cull_margin = 16.0
		_glow.visible = false
		add_child(_glow)
		_far_seen = Vector2(-1, -1)
		set_night(night)
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = quad
	mm.instance_count = _lamps.size()
	_glow_of.clear()
	for k in range(_lamps.size()):
		var i: int = _lamps[k]
		_glow_of[i] = k
		mm.set_instance_transform(k, _glow_at(i, standing(i)))
	_glow.multimesh = mm

func _glow_at(i: int, lit: bool) -> Transform3D:
	return Transform3D(Basis() if lit else Basis.from_scale(Vector3.ZERO), spots[i])

## whether the lantern at spot i stands (one that cannot be knocked down always does)
func standing(i: int) -> bool:
	var e = _lamp_of.get(i)
	if e == null:
		return true
	var b = e[0]
	return is_instance_valid(b) and b.visible and (not (b is RigidBody3D) or b.freeze)

## the glass of a lamp knocked down goes dark; put back, it is lit as before
func _watch_broken() -> void:
	for i in _lamp_of:
		var e: Array = _lamp_of[i]
		var up := standing(i)
		if up == bool(e[2]):
			continue
		e[2] = up
		if _glow != null and _glow.multimesh != null and _glow_of.has(i):
			_glow.multimesh.set_instance_transform(int(_glow_of[i]), _glow_at(i, up))
		for gm in e[1]:
			if not is_instance_valid(gm):
				continue
			if up:
				gm.material_override = gm.get_meta("lit_mat", null)
			else:
				gm.set_meta("lit_mat", gm.material_override)
				gm.material_override = Parts.mat(0x55524a)

## a light that belongs to a place: a shop window, the garage door, a terraza
func add_shop(p: Vector3, colour := WARM, reach := 13.0, energy := 2.2) -> void:
	var l := OmniLight3D.new()
	l.position = p
	l.light_color = colour
	l.omni_range = reach
	l.omni_attenuation = 1.2
	l.shadow_enabled = false
	l.light_energy = 0.0
	l.visible = false
	l.distance_fade_enabled = true
	l.distance_fade_begin = 110.0
	l.distance_fade_length = 30.0
	add_child(l)
	_shop.append([l, energy])

## how far the night has fallen (0..1): the lanterns come on with it
func set_night(n: float) -> void:
	night = n
	var on := smoothstep(0.12, 0.55, n)
	var hot := level >= 2
	_glass.emission = WARM2 if hot else WARM
	_glass.emission_energy_multiplier = on * (4.6 if hot else 3.2)
	Parts.mat(0xfff1c4).emission_enabled = on > 0.0              # the glass of the plaza's lamp posts
	Parts.mat(0xfff1c4).emission = WARM2 if hot else WARM
	Parts.mat(0xfff1c4).emission_energy_multiplier = on * (4.2 if hot else 3.0)
	for s in _shop:
		(s[0] as OmniLight3D).visible = on > 0.01
		(s[0] as OmniLight3D).light_energy = float(s[1]) * on * (1.3 if hot else 1.0)
	var was := _base
	_base = (4.0 if hot else 3.0) * (on if on > 0.01 else 0.0)
	if was <= 0.0 and _base > 0.0:
		_snap = true                 # (they come on: straight on the lanterns nearest to you, nothing to fade over)
	for l in _pool:
		(l as OmniLight3D).light_color = WARM2 if hot else WARM
		(l as OmniLight3D).omni_range = 18.5 if hot else 17.0
	_apply()
	if _glow_mat != null:
		_glow.visible = on > 0.01
		_glow_mat.set_shader_parameter("tint", WARM2 if hot else WARM)
		_glow_mat.set_shader_parameter("power", on * (1.5 if hot else 1.2))

## every frame at night: each real light up or down (on its way to another lantern it goes dark first), dimmed by how
## far its lantern is; now and then: the share-out (_choose)
func tick(dt: float, around: Vector2) -> void:
	_t -= dt
	if _t <= 0.0:
		_t = 0.4
		_watch_broken()
		_retune_far()
		if _glow_dirty:
			_build_glow()
		if night < 0.1:
			_snap = true
		else:
			_choose(around)
	if night < 0.1:
		return
	_fade(dt, around)

## how many of the pool are used: fewer on a phone or at Muy baja (its far neighbours fewer: settings.gd "gente" 0)
func _cap() -> int:
	return POOL_LOW if OS.has_feature("mobile") or int(Settings.data.get("gente", 1)) == 0 else POOL

func _put(j: int, s: int) -> void:
	var l: OmniLight3D = _pool[j]
	_spot[j] = s
	l.set_meta("spot", s)
	l.position = spots[s]

## out at once (its lantern knocked down, or not wanted any more): dark, far under the ground
func _release(j: int) -> void:
	var l: OmniLight3D = _pool[j]
	_spot[j] = -1
	_goal[j] = -1
	_k[j] = 0.0
	_edge[j] = 0.0
	l.set_meta("spot", -1)
	l.position = Vector3(0, -1000, 0)
	l.visible = false
	l.light_energy = 0.0

## each light at its energy: full times how far up it is (eased) times its share by distance
func _apply() -> void:
	for j in range(_pool.size()):
		var l: OmniLight3D = _pool[j]
		var kk: float = _k[j]
		var e: float = _base * kk * kk * (3.0 - 2.0 * kk) * _edge[j]
		var vis := e > 0.01
		if l.visible != vis:
			l.visible = vis
		if vis and absf(l.light_energy - e) > 0.004:
			l.light_energy = e

func _fade(dt: float, around: Vector2) -> void:
	_reach = lerpf(_reach, _reach_goal, 1.0 - exp(-2.0 * dt))
	var r0 := _reach * 0.65
	for j in range(_pool.size()):
		if _goal[j] >= 0:
			_k[j] = move_toward(_k[j], 0.0, dt / FADE_OUT)
			if _k[j] <= 0.0:                     # dark now: over to its new lantern
				_put(j, _goal[j])
				_goal[j] = -1
		elif _spot[j] >= 0:
			_k[j] = move_toward(_k[j], 1.0, dt / FADE_IN)
		if _spot[j] >= 0:
			var p: Vector3 = spots[_spot[j]]
			_edge[j] = 1.0 - smoothstep(r0, _reach, Vector2(p.x, p.z).distance_to(around))
		else:
			_edge[j] = 0.0
	_apply()

## the share-out: the lanterns nearest to where you are want a light. One already on (or on its way to) one of them
## stays; one that is not goes down and over to a lantern still without, but only if its own is clearly further off
## than that one (STEAL), so that two lanterns at about the same distance do not swap it back and forth
func _choose(around: Vector2) -> void:
	var cap := _cap()
	var near: Array = []
	var cx := int(floor(around.x / CELL))
	var cz := int(floor(around.y / CELL))
	for ax in range(-2, 3):
		for az in range(-2, 3):
			var l = _grid.get(Vector2i(cx + ax, cz + az))
			if l == null:
				continue
			for i: int in l:
				if not standing(i):
					continue
				var p: Vector3 = spots[i]
				near.append([Vector2(p.x, p.z).distance_squared_to(around), i])
	near.sort_custom(func(a, b): return a[0] < b[0])
	var n := mini(cap, near.size())
	if n > 0:                                    # (the pool's reach: out to the last lantern it covers; with lanterns to
		var last: float = sqrt(float(near[n - 1][0]))      # spare round you nobody competes, and the edge can lie further)
		_reach_goal = maxf(last * (1.0 if near.size() > cap else 1.3), 12.0)
	var wanted := {}
	var d2 := {}
	for k in range(near.size()):
		d2[near[k][1]] = near[k][0]
		if k < n:
			wanted[near[k][1]] = true
	var snap := _snap or around.distance_to(_picked) > JUMP
	_snap = false
	_picked = around
	for j in range(_pool.size()):                # (one on a lamp knocked down goes out at once; a phone's share of the pool)
		if snap or j >= cap or (_spot[j] >= 0 and not standing(_spot[j])):
			_release(j)
		elif _goal[j] >= 0 and not standing(_goal[j]):
			_goal[j] = -1
	if snap:                                     # the lights were out, or you have jumped: straight where they go, the
		for k in range(n):                       # nearest on the first of the pool
			_put(k, near[k][1])
			_k[k] = 1.0
		_reach = _reach_goal
		_fade(0.0, around)
		return
	var covered := {}
	var spare: Array = []                        # [how far its lantern is (squared; INF: none, or out of the count), j]
	for j in range(cap):
		var c: int = _goal[j] if _goal[j] >= 0 else _spot[j]
		if c >= 0 and wanted.has(c) and not covered.has(c):
			covered[c] = true
		else:
			spare.append([float(d2.get(c, INF)), j])
	spare.sort_custom(func(a, b): return a[0] > b[0])
	for k in range(n):
		var s: int = near[k][1]
		if covered.has(s):
			continue
		if spare.is_empty() or float(spare[0][0]) * STEAL * STEAL <= float(near[k][0]):
			break                                # (the furthest left is not clearly further off: leave things as they are)
		var j: int = spare.pop_front()[1]
		if _k[j] <= 0.0:                         # dark already: there now
			_put(j, s)
			_goal[j] = -1
		else:
			_goal[j] = s                         # down first, then over (_fade)

## the light's level (luz.gd): 2 is warmer and stronger. (Shadows on the two nearest lanterns were tried, 1 Dec 2026:
## five more milliseconds a frame at night on the user's card, for a cozy low-poly game not worth it: left out.)
func set_level(lv: int) -> void:
	level = lv
	set_night(night)
