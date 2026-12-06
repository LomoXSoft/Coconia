extends RefCounted
## Shared primitive meshes and flat-colour materials for the low-poly look.

static var _mats := {}
static var _meshes := {}

static func col(hex: int) -> Color:
	return Color(((hex >> 16) & 255) / 255.0, ((hex >> 8) & 255) / 255.0, (hex & 255) / 255.0)

static func mat(hex: int) -> StandardMaterial3D:
	if not _mats.has(hex):
		var m := StandardMaterial3D.new()
		m.albedo_color = col(hex)
		m.roughness = 1.0
		m.rim_enabled = true            # a soft light edge, for the rounded toy-like look
		m.rim = 0.35
		m.rim_tint = 0.6
		_mats[hex] = m
	return _mats[hex]

static func mesh(kind: String) -> Mesh:
	if _meshes.has(kind):
		return _meshes[kind]
	var m: Mesh
	match kind:
		"body":
			var c := CylinderMesh.new(); c.top_radius = 0.3; c.bottom_radius = 0.44; c.height = 0.75; c.radial_segments = 12; c.rings = 1; m = c
		"head":
			var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 18; s.rings = 10; m = s
		"ball":
			var s2 := SphereMesh.new(); s2.radius = 1.0; s2.height = 2.0; s2.radial_segments = 12; s2.rings = 6; m = s2
		"dome":
			var hs := SphereMesh.new(); hs.radius = 1.0; hs.height = 1.0; hs.is_hemisphere = true; hs.radial_segments = 20; hs.rings = 8; m = hs
		"cone":
			var c2 := CylinderMesh.new(); c2.top_radius = 0.0; c2.bottom_radius = 1.0; c2.height = 1.0; c2.radial_segments = 10; c2.rings = 1; m = c2
		"ring":         # a hoop lying flat (earrings, thick glasses, neckerchiefs)
			var t := TorusMesh.new(); t.inner_radius = 0.68; t.outer_radius = 1.0; t.rings = 18; t.ring_segments = 6; m = t
		"ring_thin":    # the same in wire (thin glasses, chains, steering wheels)
			var t2 := TorusMesh.new(); t2.inner_radius = 0.87; t2.outer_radius = 1.0; t2.rings = 18; t2.ring_segments = 5; m = t2
		"cyl":
			var c3 := CylinderMesh.new(); c3.top_radius = 1.0; c3.bottom_radius = 1.0; c3.height = 1.0; c3.radial_segments = 14; c3.rings = 1; m = c3
		"olive":        # an olive's crown, lumpy and open in the middle, in the "ball"'s frame (campo.gd; load, not preload: it preloads this)
			m = load("res://scripts/campo.gd").olive_crown()
		"olive_fruit":  # its olives, drawn with the crown's own transform (campo.gd; world.gd's trees with fruit)
			m = load("res://scripts/campo.gd").olive_fruit()
		_:
			m = BoxMesh.new()
	_meshes[kind] = m
	return m

## one coloured primitive: kind, colour, position, scale
static func part(kind: String, hex: int, pos: Vector3, scl: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh(kind)
	mi.material_override = mat(hex)
	mi.position = pos
	mi.scale = scl
	return mi

## a texture from the project: the imported resource if there is one, otherwise read straight from the file
static func texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	var img := Image.load_from_file(path)
	return ImageTexture.create_from_image(img) if img != null else null

## Small things are not drawn from far away, and the smallest cast no shadow. The town is built of thousands of
## little boxes -- window bars, door knobs, flower pots, the buttons on a shirt -- and each is a draw call of its own,
## twice over with the sun's shadow: from across a square nobody can see them, but the graphics card was being sent
## every one. `scale`: how much bigger the node's parents make it (the walk keeps count on the way down).
## Returns how many pieces it set a limit on.
## (`draw` and `fx` are the graphics options: how much further or nearer than that, 0 for no limit; how many of the
## particles of rain and smoke are drawn, 0 for none. retune() puts what is already built to whatever they are now.)
static var draw := 1.0
static var fx := 1.0
## (and `detail`, the automatic LOD option: the small pieces -- the ones drawn no further than 110 m -- are drawn
## this much as far, the bigger ones as before)
const LOD_NEAR := 0.7
static var detail := 1.0

static func _range(n: GeometryInstance3D, far: float) -> void:
	n.set_meta("far0", far)
	var k: float = detail if far <= 110.0 else 1.0
	n.visibility_range_end = far * draw * k if draw > 0.0 else 0.0
	n.visibility_range_end_margin = 4.0

static func _puffs(p: CPUParticles3D) -> void:
	if not p.has_meta("amount0"):
		p.set_meta("amount0", p.amount)
		p.set_meta("mesh0", p.mesh)
	var want := maxi(1, roundi(int(p.get_meta("amount0")) * fx))
	if p.amount != want:
		p.amount = want
	p.mesh = p.get_meta("mesh0") if fx > 0.0 else null

## the graphics options have changed: everything already built is put to them
static func retune(root: Node) -> void:
	if root is GeometryInstance3D and root.has_meta("far0"):
		_range(root, float(root.get_meta("far0")))
	elif root is CPUParticles3D:
		_puffs(root)
	for c in root.get_children():
		retune(c)

static func thin(root: Node, scale := Vector3.ONE) -> int:
	var done := 0
	var here := scale
	if root is Node3D:
		here = scale * (root as Node3D).scale.abs()
	if root is VehicleWheel3D:
		return done
	if root is CPUParticles3D:
		_puffs(root)
	if root is Label3D:
		if not root.has_meta("far0"):
			_range(root, 90.0)
		done += 1
	elif root is MeshInstance3D and (root as MeshInstance3D).mesh != null and ((root as MeshInstance3D).visibility_range_end == 0.0 or root.has_meta("far0")):
		var mi := root as MeshInstance3D
		var size: Vector3 = mi.mesh.get_aabb().size * here
		var longest := maxf(size.x, maxf(size.y, size.z))
		var far := 0.0
		if longest < 0.3:
			far = 32.0
		elif longest < 0.7:
			far = 60.0
		elif longest < 1.6:
			far = 110.0
		elif longest < 4.0:
			far = 220.0
		if far > 0.0:
			_range(mi, far)
			done += 1
		if longest < 0.7:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in root.get_children():
		done += thin(c, here)
	return done

## Holographic mission / checkpoint beacon: rotating helical ribs, ascending scanlines, ground ring and smooth sky fade.
const HOLO_BEACON_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform vec4 base_color : source_color = vec4(0.32, 0.95, 0.16, 0.44);
uniform float height = 68.0;
uniform float rot_speed = 1.1;

varying float v_h;
varying float v_ang;

void vertex() {
	v_h = clamp((VERTEX.y + height * 0.5) / max(height, 0.001), 0.0, 1.0);
	v_ang = atan(VERTEX.x, VERTEX.z);
}

void fragment() {
	float sky_fade = pow(clamp(1.0 - v_h, 0.0, 1.0), 1.35) * smoothstep(1.0, 0.72, v_h);
	float base_ring = exp(-v_h * 16.0) * 0.95;
	float beams = 0.45 + 0.55 * sin(v_ang * 6.0 - TIME * rot_speed * 2.5 + v_h * 7.5);
	float scan = 0.80 + 0.20 * sin(v_h * height * 2.2 - TIME * 4.5);
	float pulse = pow(0.5 + 0.5 * sin(v_h * 14.0 - TIME * 2.2), 5.0) * 0.55;
	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float fresnel = mix(0.45, 1.22, pow(1.0 - ndotv, 1.6));
	ALBEDO = base_color.rgb * (1.08 + base_ring * 0.65 + pulse * 0.6);
	ALPHA = clamp(base_color.a * (sky_fade * fresnel * beams * scan + base_ring * 0.8 + pulse * sky_fade * 0.6), 0.0, 0.94) * smoothstep(1.0, 0.82, v_h);
}
"""
static var _holo_shader: Shader

static func holo_beacon(col: Color, rad: float, tall: float, rot_speed := 1.1) -> MeshInstance3D:
	if _holo_shader == null:
		_holo_shader = Shader.new()
		_holo_shader.code = HOLO_BEACON_SHADER
	var cm := CylinderMesh.new()
	cm.top_radius = rad
	cm.bottom_radius = rad
	cm.height = tall
	cm.radial_segments = 32
	cm.rings = 8
	cm.cap_top = false
	cm.cap_bottom = false
	var mat := ShaderMaterial.new()
	mat.shader = _holo_shader
	mat.set_shader_parameter("base_color", col)
	mat.set_shader_parameter("height", tall)
	mat.set_shader_parameter("rot_speed", rot_speed)
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position.y = tall * 0.5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## The pieces under `holder` that never move against it, as a mesh or a few (one for each way of being drawn: casting
## a shadow or not, as far off as thin() left it), a surface for each material, instead of a node each. The optimisation pass of 3 Dec 2026 (the user: «Vamos
## con el trafico», then «Sigue con los vecinos»): what a car or a neighbour cost was mostly how many pieces moved with
## it each tick (and the engine smoothed each one between ticks): --perfil --motor coches, by turns. The same triangles
## and materials, so it looks the same (--conductor, --vecinos-malla: pixel by pixel). Not merged: what moves or shows
## and hides on its own (`stop`, and everything under it), what is hidden now, what is not a plain mesh (smoke, a
## see-through or half-transparent piece). The merged pieces go; one that held something kept leaves a plain node
## in its place to hold it. Returns how many pieces were merged (0: fewer than two, nothing done).
static var probe_us := {}       # (--vecinos-malla: where the time goes)
static func merge_under(holder: Node3D, stop: Array = []) -> int:
	var t0 := Time.get_ticks_usec()
	var groups := {}
	var order: Array = []
	var merged: Array = []
	var todo: Array = [[holder, Transform3D.IDENTITY]]
	while not todo.is_empty():
		var it: Array = todo.pop_back()
		for c in (it[0] as Node).get_children():
			if not (c is Node3D) or stop.has(c) or not (c as Node3D).visible:
				continue
			var cx: Transform3D = (it[1] as Transform3D) * (c as Node3D).transform
			if c is MeshInstance3D and _flat_ok(c):
				merged.append([c, cx])
			elif c is VisualInstance3D:
				continue
			todo.append([c, cx])
	if merged.size() < 2:
		return 0
	var t1 := Time.get_ticks_usec()
	for m in merged:
		_flat_add(groups, order, m[0], m[1])
	var t2 := Time.get_ticks_usec()
	var meshes := {}                            # how it is drawn -> ArrayMesh
	for key in order:
		var gr: Array = groups[key]
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = gr[0]
		arr[Mesh.ARRAY_NORMAL] = gr[1]
		if gr[5]:
			arr[Mesh.ARRAY_TEX_UV] = gr[2]
		if gr[6]:
			arr[Mesh.ARRAY_COLOR] = gr[3]
		arr[Mesh.ARRAY_INDEX] = gr[4]
		var how: Array = key.slice(1)
		if not meshes.has(how):
			meshes[how] = ArrayMesh.new()
		var am: ArrayMesh = meshes[how]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(am.get_surface_count() - 1, key[0])
	for how in meshes:
		var mi := MeshInstance3D.new()
		mi.name = "merged"
		mi.mesh = meshes[how]
		mi.cast_shadow = how[0]
		mi.visibility_range_end = how[1]
		mi.visibility_range_end_margin = how[2]
		mi.visibility_range_fade_mode = how[3]
		if how[4] > 0.0:
			mi.set_meta("far0", how[4])
		holder.add_child(mi)
	for k in range(merged.size() - 1, -1, -1):  # (the ones further down first)
		var c: MeshInstance3D = merged[k][0]
		var up: Node = c.get_parent()
		up.remove_child(c)
		if c.get_child_count() > 0:              # (something kept under it: a plain node in its place holds it)
			var keep := Node3D.new()
			keep.transform = c.transform
			for k2 in c.get_children():
				c.remove_child(k2)
				keep.add_child(k2)
			up.add_child(keep)
			keep.name = c.name
		c.free()
	var t3 := Time.get_ticks_usec()
	probe_us["walk"] = int(probe_us.get("walk", 0)) + t1 - t0
	probe_us["add"] = int(probe_us.get("add", 0)) + t2 - t1
	probe_us["build"] = int(probe_us.get("build", 0)) + t3 - t2
	return merged.size()

static func _flat_ok(mi: MeshInstance3D) -> bool:
	if mi.mesh == null or mi.material_overlay != null or mi.transparency > 0.0 or mi.skin != null:
		return false
	if mi.mesh is ArrayMesh:
		for s in range(mi.mesh.get_surface_count()):
			if (mi.mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				return false
	elif not (mi.mesh is PrimitiveMesh):
		return false
	for s in range(mi.mesh.get_surface_count()):
		var m := _flat_mat(mi, s)
		if m is BaseMaterial3D and ((m as BaseMaterial3D).normal_enabled or (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or (m as BaseMaterial3D).uv1_triplanar):
			return false
		if m != null and not (m is BaseMaterial3D):
			return false
	return true

static func _flat_mat(mi: MeshInstance3D, s: int) -> Material:
	if mi.material_override != null:
		return mi.material_override
	if mi.get_surface_override_material(s) != null:
		return mi.get_surface_override_material(s)
	return mi.mesh.surface_get_material(s)

static var _flat_arrays := {}
static func _flat_add(groups: Dictionary, order: Array, mi: MeshInstance3D, xf: Transform3D) -> void:
	var how := [mi.cast_shadow, mi.visibility_range_end, mi.visibility_range_end_margin, mi.visibility_range_fade_mode, float(mi.get_meta("far0", 0.0))]
	var nxf := Transform3D(xf.basis.inverse().transposed(), Vector3.ZERO)      # (normals: not stretched with the piece; their length does not matter)
	var flip := xf.basis.determinant() < 0.0
	for s in range(mi.mesh.get_surface_count()):
		var mat := _flat_mat(mi, s)
		var key := [mat] + how                   # (drawn the same way: a shadow or none, as far off)
		if not groups.has(key):
			groups[key] = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array(), false, false]
			order.append(key)
		var gr: Array = groups[key]
		# (read back from the graphics card once for each mesh: the town's 254 neighbours read 1586 meshes, 162 of
		# them different -- shared spheres, boxes, brows, clothes. Kept to a few hundred: never more than that)
		var ck := [mi.mesh, s]
		if not _flat_arrays.has(ck):
			if _flat_arrays.size() >= 600:
				_flat_arrays.clear()
			_flat_arrays[ck] = mi.mesh.surface_get_arrays(s)
		var a: Array = _flat_arrays[ck]
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n: int = vs.size()
		var ns = a[Mesh.ARRAY_NORMAL]
		var uv = a[Mesh.ARRAY_TEX_UV]
		var col = a[Mesh.ARRAY_COLOR]
		var idx = a[Mesh.ARRAY_INDEX]
		# (taken out of the group while they grow, so that they grow where they are and are not copied each time)
		var pv: PackedVector3Array = gr[0]
		var pn: PackedVector3Array = gr[1]
		var pu: PackedVector2Array = gr[2]
		var pc: PackedColorArray = gr[3]
		var pi: PackedInt32Array = gr[4]
		gr[0] = null
		gr[1] = null
		gr[2] = null
		gr[3] = null
		gr[4] = null
		var base: int = pv.size()
		pv.append_array(xf * vs)
		if ns != null and (ns as PackedVector3Array).size() == n:
			pn.append_array(nxf * (ns as PackedVector3Array))
		else:
			var up := PackedVector3Array()
			up.resize(n)
			up.fill(Vector3.UP)
			pn.append_array(up)
		if uv != null and (uv as PackedVector2Array).size() == n:
			pu.append_array(uv)
			gr[5] = true
		else:
			pu.resize(base + n)
		if col != null and (col as PackedColorArray).size() == n:
			pc.append_array(col)
			gr[6] = true
		else:
			var white := PackedColorArray()
			white.resize(n)
			white.fill(Color.WHITE)
			pc.append_array(white)
		var ix: PackedInt32Array
		if idx == null or (idx as PackedInt32Array).is_empty():
			ix = PackedInt32Array(range(n))
		else:
			ix = idx
		var at: int = pi.size()
		pi.append_array(ix)
		var m: int = ix.size() - ix.size() % 3
		if flip:
			for i in range(0, m, 3):
				pi[at + i] = base + ix[i]
				pi[at + i + 1] = base + ix[i + 2]
				pi[at + i + 2] = base + ix[i + 1]
		elif base > 0:
			for i in range(m):
				pi[at + i] += base
		if m < ix.size():
			pi.resize(at + m)
		gr[0] = pv
		gr[1] = pn
		gr[2] = pu
		gr[3] = pc
		gr[4] = pi
