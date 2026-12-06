extends RefCounted
## The houses built by hand (casas.gd), merged block by block: one mesh for each material in each square of the town,
## not one for each material in each house.
##
## The user, 17 Nov 2026, on a Steam Machine: "te pones en cualquier punto del pueblo y mueves la cámara 360°: habrá zonas
## con muchos fps pero otras caerán a los 30 y pocos". Turning round at nine spots (selftest --giro), the worst ways
## round -- across the town from its edge -- had some 27,000 meshes in the picture, 26,000 of them the houses' pieces
## (a house is a mesh for each material it has: walls, roof, frames, bars, doors...), and the processor took 50 ms a
## frame only to send them to the graphics card. Shadows, MSAA, SSAO, the people and the cars made no difference.
##
## A house hands its pieces over here instead of making its meshes (casas.gd, at the end of build). Everything of one
## material in one square of CELL metres becomes ONE mesh; the plain colours (Parts.mat: a colour, rough, with a rim
## of light) all become one mesh too, the colour carried in each corner. A square is made into meshes as soon as its
## last house is built (world.gd _houses), so what the houses were made from does not pile up while loading (on a
## phone it closed the game once: casas.gd, 16 Nov 2026).
##
## The houses themselves stay as they were -- their nodes, collisions, signs, cloth, the tile with your name -- only
## their meshes are here. `--casas-sueltas` builds them each with its own meshes, as before (and `--casas-suma`, which
## adds up the houses' own geometry, needs that).

const Parts = preload("res://scripts/parts.gd")
const Tex = preload("res://scripts/texturas.gd")
const CELL := 128.0                # the plain colours, where nearly all the triangles are: squares small enough to leave out of the picture
const CELL_BIG := 512.0           # the rest -- painted walls, brick, wood, each colour and way round its own mesh -- few triangles, many meshes
## On a phone, the plain colours' meshes packed (Sistemas, 28 Nov 2026; the user: lower the video memory "solo para
## android", where a phone's video memory is its RAM and the town's houses took 1.25 GB of it): ARRAY_FLAG_COMPRESS_
## ATTRIBUTES keeps each corner's place in 16 bits across the mesh's box -- a square of CELL metres, steps of 2 mm --
## and its normal smaller, some a third less memory. Only the small squares (col, colf): the big ones would step by
## 8 mm, on painted and photo walls and on the pavements MapData reads back (slabs_add). `--mallas-movil` tries it on
## a computer. (In the cache's fingerprint: a cache of one kind is never read as the other.)
static var packed: bool = OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--mallas-movil")
## ...and there, the small pieces (colf: bars, rods, knobs, drawn no further than FINE_FAR) kept on the graphics card
## only near the camera (Sistemas, 28 Nov 2026; the user: "Si, quitaselas cuando están lejos en android"). They were
## some 360 MB of it, 112 squares; packed in memory (zstd) they are 56. Each square's mesh is read back from the card
## as soon as it is made and let go of; stream() (game.gd, every frame, a check every FINE_EVERY ms) puts it back on
## the card when the camera comes within FINE_IN metres of where it starts being drawn, and lets go of it again
## FINE_OUT past it. With the draw distance at "no limit" every square stays on the card. The unpacking and packing
## are done by the WorkerThreadPool; a square the camera is already inside (a jump, a cut to another place) is
## unpacked there and then.
static var fine_stream: bool = packed and not OS.get_cmdline_user_args().has("--finos-todos")     # (--finos-todos: all on the card, to compare)
const FINE_IN := 60.0
const FINE_OUT := 140.0
const FINE_EVERY := 150
var _fine := {}                   # square -> {"mi": its MeshInstance3D, "c": its box's centre, "z": packed, "rs": unpacked size, "s": unpacked, waiting, "task": its WorkerThreadPool task or -1}
var _fine_next := 0
var fine_on := 0                  # of them, on the card now (the self-test)
var _last := {}                  # square ("s:x:y" small, "b:x:y" big) -> the last house in it (its index in MapData.houses)

var world: Node3D
var _cells := {}                  # square -> {group key -> Group}
var _mats := {}                   # group key -> the material its mesh is drawn with (the first house's: all the same)
var _col_mat: StandardMaterial3D  # the plain colours, all in one
var made := 0                     # meshes made (the self-test, --timing)
var houses := 0                   # houses handed over
var stats := {}                   # (--timing) kind of material -> [meshes, triangles]

## Kept from one run to the next (the user, 26 Nov 2026: "El juego tarda muchísimo en cargar para lo que es"): the
## meshes as the graphics card takes them, each packed on its own, in user://casas.cache, under a fingerprint of all
## they are made from (the map, the scripts that draw houses, the textures chosen, the version). With a cache that
## fits, `dry` is true: the houses still make their nodes, signs and cloth, and say which materials they use, but
## draw no pieces (casas.gd), and each square's meshes are read when its last house is built. With none, the meshes
## are made as ever and written as they are made. The self-test builds the real thing (world.gd) unless told
## `--cache-casas`; phones keep it too since 1 Dec 2026 (tools/cache_casas_check.py --window --movil).
const CACHE := "user://casas.cache"
const CACHE_MARK := "MATRITELLUS-CASAS-1"
const CACHE_SCRIPTS := ["casas", "casas_calles", "lotes", "parts", "texturas", "tela", "map_data"]
## The package may bring it made (envio.gd; Android, 5 Dec 2026): tools/caches_envio.py runs the game with `--preparar
## --cache-envio`, which builds the houses afresh and writes them to user://casas_envio.cache under ship_key() instead
## of cache_key() (an exported game's scripts are compiled, the editor's are not: their fingerprints never meet). A game
## whose own cache does not fit copies the shipped one in once, and reads either fingerprint from then on.
const Envio = preload("res://scripts/envio.gd")
static var envio_out: bool = OS.get_cmdline_user_args().has("--cache-envio")
static func cache_path() -> String:
	return "user://casas_envio.cache" if envio_out else Envio.user_path("casas.cache")
var dry := false                  # the meshes come from the cache
var mat_keep := {}                # a house's material key -> its material, made once for the town (casas.gd _tool)
var cache_state := "off"          # "off", "read", "writing", "written", or "broken: ..." (--timing, the self-test)
var t_cache := 0                  # microseconds spent reading or writing it
var cache_bytes := 0
var _in: FileAccess
var _index := {}                  # square -> [where each of its meshes is in the file]
var _out: FileAccess
var _out_index := {}
var _read := {}                   # squares already read
var _houses := {}                 # house id -> {"v": what its building left in its variables, "k": its materials' keys}: those that are
var replayed := 0                 # nothing but their pieces (casas.gd build), and how many were not worked out this time

func keeping() -> bool:
	return _out != null

func keep_house(id: String, vars: Dictionary, keys: Array) -> void:
	_houses[id] = {"v": vars, "k": keys}

## what was kept of a house that is nothing but its pieces (null: build it)
func house(id: String):
	var h = _houses.get(id)
	if h != null:
		replayed += 1
	return h

static func cache_key() -> String:
	if envio_out:
		return ship_key()
	var parts: Array = [CACHE_MARK, str(ProjectSettings.get_setting("application/config/version", "")), str(Engine.get_version_info().get("string", "")),
		RenderingServer.get_current_rendering_method(), FileAccess.get_md5(MapData.data_file("map.json")), str(CELL), str(CELL_BIG), "packed" if packed else "plain"]
	for s in CACHE_SCRIPTS:                       # (an exported game has them compiled: .gdc)
		var p := "res://scripts/%s.gd" % s
		parts.append(FileAccess.get_md5(p) + FileAccess.get_md5(p + "c"))
	Tex.pick("render")
	parts.append(str(Tex._picks))
	if not OS.has_feature("editor"):              # (and the game's own files: a rebuilt game is another game)
		var exe := OS.get_executable_path()
		if exe != "" and FileAccess.file_exists(exe):
			parts.append("%d:%d" % [FileAccess.get_modified_time(exe), FileAccess.get_modified_time(exe.get_basename() + ".pck")])
		# (Android: no game file beside a .pck to date; the version and the compiled scripts above tell one package from another)
	return "|".join(parts)

## the shipped cache's fingerprint: the package's mark (envio.gd) and what a game can tell of itself ("" with no mark)
static func ship_key() -> String:
	if Envio.sello() == "":
		return ""
	Tex.pick("render")
	return "|".join([CACHE_MARK, "envio", Envio.sello(), str(ProjectSettings.get_setting("application/config/version", "")),
		str(Engine.get_version_info().get("string", "")), RenderingServer.get_current_rendering_method(),
		FileAccess.get_md5(MapData.data_file("map.json")), str(CELL), str(CELL_BIG), "packed" if packed else "plain", str(Tex._picks)])

## before the houses are built: is there a cache for this town as it is? If not, one is begun
func cache_begin(use: bool) -> void:
	if not use:
		return
	var t0 := Time.get_ticks_usec()
	var key := cache_key()
	if not envio_out:                             # (making the package's: always built afresh)
		var keys: Array = [key]
		var sk := ship_key()
		if sk != "":
			keys.append(sk)
		_open_cache(keys)
		if not dry and Envio.fetch("casas.cache"):
			_open_cache(keys)
	if not dry:
		_out = FileAccess.open(cache_path() + ".tmp", FileAccess.WRITE)
		if _out != null:
			_out.store_var({"key": key})
			cache_state = "writing"
	t_cache += Time.get_ticks_usec() - t0

func _open_cache(keys: Array) -> void:
	var f := FileAccess.open(cache_path(), FileAccess.READ)
	if f != null and f.get_length() > 32:
		var head = f.get_var()
		if head is Dictionary and String(head.get("key", "")) in keys:
			f.seek(f.get_length() - 8)
			var at := f.get_64()
			if at > 0 and at < f.get_length() - 8:
				f.seek(at)
				var idx = f.get_var()
				if idx is Dictionary and String(idx.get("mark", "")) == CACHE_MARK and idx.get("cells") is Dictionary:
					_in = f
					_index = idx["cells"]
					_houses = idx.get("houses", {})
					cache_bytes = f.get_length()
					dry = true
					cache_state = "read"

## a mesh just made, into the cache as the graphics card has it
func _keep(cell: String, mi: MeshInstance3D, gk, turn: float, tris: int) -> void:
	var t0 := Time.get_ticks_usec()
	var raw := var_to_bytes({"name": String(mi.name), "gk": gk, "turn": turn, "tris": tris, "s": mi.mesh.get("_surfaces")})
	var z := raw.compress(FileAccess.COMPRESSION_ZSTD)
	if not _out_index.has(cell):
		_out_index[cell] = []
	_out_index[cell].append(_out.get_position())
	_out.store_32(z.size())
	_out.store_32(raw.size())
	_out.store_buffer(z)
	t_cache += Time.get_ticks_usec() - t0

## a square's meshes, out of the cache
func _flush_cached(cell: String) -> void:
	if _read.has(cell) or _in == null:
		return
	_read[cell] = true
	var t0 := Time.get_ticks_usec()
	for at in _index.get(cell, []):
		_in.seek(int(at))
		var zs := _in.get_32()
		var rs := _in.get_32()
		var zbuf := _in.get_buffer(zs)
		var rec = bytes_to_var(zbuf.decompress(rs, FileAccess.COMPRESSION_ZSTD))
		if not (rec is Dictionary) or not rec.has("s"):
			cache_state = "broken: a mesh of %s could not be read" % cell
			continue
		var gk = rec["gk"]
		if not (gk is String and (gk == "col" or gk == "colf")) and not _mats.has(gk):
			cache_state = "broken: no house of %s gave the material of %s" % [cell, str(gk)]
			continue
		var am := ArrayMesh.new()
		am.set("_surfaces", rec["s"])
		var mi := MeshInstance3D.new()
		mi.mesh = am
		_place(cell, mi, gk, float(rec["turn"]), int(rec["tris"]))
		if fine_stream and gk is String and gk == "colf":
			_fine_hold(cell, mi, zbuf, rs)                # (the record as the cache has it, packed already)
	t_cache += Time.get_ticks_usec() - t0

## a square's mesh into the town: its material, how far it is drawn from, its name, the way it is turned
func _place(cell: String, mi: MeshInstance3D, gk, turn: float, tris: int) -> void:
	var colour: bool = gk is String and (gk == "col" or gk == "colf")
	mi.material_override = _col_mat if colour else _mats[gk]
	if gk is String and gk == "colf":
		Parts._range(mi, FINE_FAR)                # (the draw distance option goes for it as for the town's other small things)
	mi.name = "lote_%s_%s" % [cell.replace(":", "_"), str(gk).replace("@", "_")]
	mi.rotation.y = turn
	if packed and colour:                         # (a phone: the plain colours' pieces -- sills, bars, frames -- cast no shadow;
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # the walls do. The shadows were a third of its frame)
	world.add_child(mi)
	made += 1
	if str(gk).get_slice("@", 0) == "acera":           # (the houses' own pavements: nobody's figure is set down on them, MapData.sunk)
		MapData.slabs_add(mi.mesh, Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO))
	var base_key: String = str(gk).get_slice("@", 0)
	var kind: String = base_key if colour else (base_key.left(1) if base_key.substr(1).is_valid_int() else base_key)
	if not stats.has(kind):
		stats[kind] = [0, 0]
	stats[kind][0] += 1
	stats[kind][1] += tris

const TURN_STEP := 0.002          # radians: houses turned the same way to within this share a mesh of photo-textured pieces (brick: two centimetres over ten metres)
const PLASTER_STEP := 0.05        # ...and of painted plaster, which has no lines to be seen out of true: within 3 degrees
const WOOD_STEP := 0.01          # ...and of wood (doors, shutters: a couple of metres; half a degree is two centimetres across one)
class Group:
	var turn := 0.0                   # how the mesh is turned (the houses' own way round, for pieces whose texture follows it)
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var col := PackedColorArray()
	var has_uv := false
	var has_col := false

func _init(w: Node3D) -> void:
	world = w
	_col_mat = StandardMaterial3D.new()
	_col_mat.vertex_color_use_as_albedo = true
	_col_mat.vertex_color_is_srgb = true          # (Parts.col is a colour as it is seen, as albedo_color takes it)
	_col_mat.roughness = 1.0
	_col_mat.rim_enabled = true
	_col_mat.rim = 0.35
	_col_mat.rim_tint = 0.6

static func _ids(p: Vector2) -> Array:
	return ["s:%d:%d" % [floori(p.x / CELL), floori(p.y / CELL)], "b:%d:%d" % [floori(p.x / CELL_BIG), floori(p.y / CELL_BIG)]]

## before the houses are built: which house is the last of each square
func plan(list: Array) -> void:
	_last.clear()
	for i in range(list.size()):
		var o: Array = list[i]["o"]
		for id in _ids(Vector2(o[0], o[1])):
			_last[id] = i

## house i is built: the squares it was the last of are made into meshes
func built(i: int, casa: Node3D) -> void:
	for id in _ids(Vector2(casa.position.x, casa.position.z)):
		if int(_last.get(id, -1)) == i:
			flush(id)

## what may be merged: not the cloth that moves (tela.gd: its own shader, told where you are)
func takes(key) -> bool:
	return not (key is String and (key == "tela"))

## a house's pieces of one material (casas.gd Acc), in the house's own frame
## `fine`: its thin and small pieces (casas.gd box: bars, rods, knobs), which go into a mesh drawn only near (FINE_FAR)
const FINE_FAR := 120.0
func add(casa: Node3D, key, m: Material, acc, fine := false) -> void:
	if acc.v.is_empty() and not (dry and acc.used):
		return
	var plain: bool = key is int and m == Parts.mat(int(key))
	var tinted := _tinted(key, m)                 # painted plaster or wood of any colour: one mesh, the colour in its corners
	var cell: String = _ids(Vector2(casa.position.x, casa.position.z))[0 if plain else 1]
	if not _cells.has(cell):
		_cells[cell] = {}
	var groups: Dictionary = _cells[cell]
	var gk = ("colf" if fine else "col") if plain else key
	# A photo texture laid on by the house's own axes (texturas.gd mat: triplanar, local) only looks as it did if the
	# mesh keeps those axes: those pieces merge only with houses turned exactly the same way, in a mesh turned so.
	var turn := 0.0
	var local: bool = m is BaseMaterial3D and (m as BaseMaterial3D).uv1_triplanar and not (m as BaseMaterial3D).uv1_world_triplanar
	if local:
		var step: float = PLASTER_STEP if (tinted.size() > 0 and tinted[0] == "r") else (WOOD_STEP if tinted.size() > 0 else TURN_STEP)
		turn = snappedf(casa.rotation.y, step)
		gk = "%s@%d" % [str(key) if tinted.is_empty() else String(tinted[0]), roundi(turn / step)]
	if dry:                                       # (its pieces are in the cache: only what they are drawn with is wanted of it)
		if not plain and not _mats.has(gk):
			_mats[gk] = m if tinted.is_empty() else _tint_mat(String(tinted[0]), m as StandardMaterial3D)
		return
	if not groups.has(gk):
		groups[gk] = Group.new()
		groups[gk].turn = turn
		if not plain and not _mats.has(gk):
			_mats[gk] = m if tinted.is_empty() else _tint_mat(String(tinted[0]), m as StandardMaterial3D)
	var g: Group = groups[gk]
	var xf: Transform3D = casa.transform
	if local:
		xf = Transform3D(Basis(Vector3.UP, -turn), Vector3.ZERO) * xf
	var at := g.v.size()
	g.v.append_array(xf * acc.v)
	g.n.append_array(Transform3D(xf.basis, Vector3.ZERO) * acc.n)
	if acc.has_uv:
		if not g.has_uv:                          # (the ones before had none: nought for them)
			g.uv.resize(at)
			g.uv.fill(Vector2.ZERO)
			g.has_uv = true
		g.uv.append_array(acc.uv)
	elif g.has_uv:
		var pad := PackedVector2Array()
		pad.resize(acc.v.size())
		pad.fill(Vector2.ZERO)
		g.uv.append_array(pad)
	if plain or not tinted.is_empty():
		var c := PackedColorArray()
		c.resize(acc.v.size())
		c.fill(Parts.col(int(key)) if plain else tinted[1])
		g.col.append_array(c)
		g.has_col = true

## Painted plaster ("render", "r" + its colour) and wood ("w" + its colour) wearing their photo texture (casas.gd _tool):
## each colour was a material of its own, the same in all but the colour. ["r" or "w", the colour] for those, [] else.
func _tinted(key, m: Material) -> Array:
	if not (key is String) or not (m is StandardMaterial3D) or (m as StandardMaterial3D).albedo_texture == null:
		return []
	var k: String = key
	if k == "render" and Tex.pick("render") != "":
		return ["r", Color(1.0, 0.995, 0.975)]
	if k.length() > 1 and k.substr(1).is_valid_int():
		if k.begins_with("r") and Tex.pick("render") != "":
			return ["r", Parts.col(int(k.substr(1)))]
		if k.begins_with("w") and Tex.pick("wood") != "":
			return ["w", Parts.col(int(k.substr(1)))]
	return []

## The material those are drawn with: what casas.gd makes for each colour (texturas.gd mat: the photo laid on by the
## house's own axes, its relief and its shading; for plaster, a fifth as bright again in the shade -- emission --, for
## wood a soft rim of light), only the colour comes from each corner. The colour is worked out as Godot does a
## material's own (sRGB to linear), so that it comes out the same.
const TINT_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
uniform float tint_k = 1.0;
uniform vec3 glow_k = vec3(0.0);
uniform float emission_energy = 0.0;
uniform sampler2D texture_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool use_normal = false;
uniform sampler2D texture_normal : hint_roughness_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float normal_scale = 1.0;
uniform bool use_ao = false;
uniform sampler2D texture_ao : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 ao_channel = vec4(1.0, 0.0, 0.0, 0.0);
uniform float ao_light_affect = 0.0;
uniform float roughness = 1.0;
uniform float specular = 0.5;
uniform float rim = 0.0;
uniform float rim_tint = 0.0;
uniform vec3 uv1_scale = vec3(1.0);
uniform float uv1_blend_sharpness = 1.0;
varying vec3 uv1_triplanar_pos;
varying vec3 uv1_power_normal;
varying vec3 tint;

vec3 lin(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return c;      // (Matritellus Lite: the Compatibility renderer lights the colours as they are seen and never turns them back at the end: as a texture, as they are; 5 Dec 2026)
#else
	return mix(pow((c + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
#endif
}

vec4 triplanar_texture(sampler2D p_sampler, vec3 p_weights, vec3 p_triplanar_pos) {
	vec4 samp = vec4(0.0);
	samp += texture(p_sampler, p_triplanar_pos.xy) * p_weights.z;
	samp += texture(p_sampler, p_triplanar_pos.xz) * p_weights.y;
	samp += texture(p_sampler, p_triplanar_pos.zy * vec2(-1.0, 1.0)) * p_weights.x;
	return samp;
}

void vertex() {
	TANGENT = vec3(0.0, 0.0, -1.0) * abs(NORMAL.x);
	TANGENT += vec3(1.0, 0.0, 0.0) * abs(NORMAL.y);
	TANGENT += vec3(1.0, 0.0, 0.0) * abs(NORMAL.z);
	TANGENT = normalize(TANGENT);
	BINORMAL = vec3(0.0, 1.0, 0.0) * abs(NORMAL.x);
	BINORMAL += vec3(0.0, 0.0, -1.0) * abs(NORMAL.y);
	BINORMAL += vec3(0.0, 1.0, 0.0) * abs(NORMAL.z);
	BINORMAL = normalize(BINORMAL);
	uv1_power_normal = pow(abs(NORMAL), vec3(uv1_blend_sharpness));
	uv1_triplanar_pos = VERTEX * uv1_scale;
	uv1_power_normal /= dot(uv1_power_normal, vec3(1.0));
	uv1_triplanar_pos *= vec3(1.0, -1.0, 1.0);
	tint = COLOR.rgb;
}

void fragment() {
	vec4 albedo_tex = triplanar_texture(texture_albedo, uv1_power_normal, uv1_triplanar_pos);
	ALBEDO = lin(tint * tint_k) * albedo_tex.rgb;
	METALLIC = 0.0;
	SPECULAR = specular;
	ROUGHNESS = roughness;
	if (use_normal) {
		NORMAL_MAP = triplanar_texture(texture_normal, uv1_power_normal, uv1_triplanar_pos).rgb;
		NORMAL_MAP_DEPTH = normal_scale;
	}
	if (emission_energy > 0.0) {
		EMISSION = lin(tint * glow_k) * albedo_tex.rgb * emission_energy;
	}
	if (use_ao) {
		AO = dot(triplanar_texture(texture_ao, uv1_power_normal, uv1_triplanar_pos), ao_channel);
		AO_LIGHT_AFFECT = ao_light_affect;
	}
	RIM = rim;
	RIM_TINT = rim_tint;
}
"""
static var _tint_shader: Shader
func _tint_mat(kind: String, m: StandardMaterial3D) -> ShaderMaterial:
	if _tint_shader == null:
		_tint_shader = Shader.new()
		_tint_shader.code = TINT_SHADER
	var sm := ShaderMaterial.new()
	sm.shader = _tint_shader
	sm.set_shader_parameter("texture_albedo", m.albedo_texture)
	sm.set_shader_parameter("use_normal", m.normal_enabled and m.normal_texture != null)
	sm.set_shader_parameter("texture_normal", m.normal_texture)
	sm.set_shader_parameter("normal_scale", m.normal_scale)
	sm.set_shader_parameter("use_ao", m.ao_enabled and m.ao_texture != null)
	sm.set_shader_parameter("texture_ao", m.ao_texture)
	sm.set_shader_parameter("ao_light_affect", m.ao_light_affect)
	sm.set_shader_parameter("roughness", m.roughness)
	sm.set_shader_parameter("specular", m.metallic_specular)
	sm.set_shader_parameter("uv1_scale", m.uv1_scale)
	sm.set_shader_parameter("uv1_blend_sharpness", m.uv1_triplanar_sharpness)
	if kind == "r":                               # (casas.gd: albedo the colour x 1.1; emission the colour, less green and blue, x 0.2, by the texture)
		sm.set_shader_parameter("tint_k", 1.1)
		sm.set_shader_parameter("glow_k", Vector3(1.0, 0.97, 0.9))
		sm.set_shader_parameter("emission_energy", m.emission_energy_multiplier if m.emission_enabled else 0.0)
	else:                                         # (wood: the colour x 1.15, a rim of light)
		sm.set_shader_parameter("tint_k", 1.15)
		sm.set_shader_parameter("rim", m.rim if m.rim_enabled else 0.0)
		sm.set_shader_parameter("rim_tint", m.rim_tint)
	return sm

## the square's meshes, made; what they were made from, gone
func flush(cell: String) -> void:
	if dry:
		_flush_cached(cell)
		return
	if not _cells.has(cell):
		return
	var groups: Dictionary = _cells[cell]
	_cells.erase(cell)
	for gk in groups:
		var g: Group = groups[gk]
		if g.v.is_empty():
			continue
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = g.v
		arrays[Mesh.ARRAY_NORMAL] = g.n
		if g.has_uv:
			arrays[Mesh.ARRAY_TEX_UV] = g.uv
		if g.has_col:
			arrays[Mesh.ARRAY_COLOR] = g.col
		var mi := MeshInstance3D.new()
		if gk is String and gk == "tiles" and Tex.pick("tiles") != "" and g.has_uv:
			var st := SurfaceTool.new()               # (a normal map on its own UVs needs tangents, as in casas.gd)
			st.create_from_arrays(arrays)
			st.generate_tangents()
			mi.mesh = st.commit()
		else:
			var flags: int = Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES if packed and cell.begins_with("s:") else 0
			if packed and not (gk is String and gk == "colf"):
				mi.mesh = _lean(arrays, flags)
			else:
				var am := ArrayMesh.new()
				am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
				mi.mesh = am
		_place(cell, mi, gk, g.turn, g.v.size() / 3)
		if _out != null:
			_keep(cell, mi, gk, g.turn, g.v.size() / 3)
		if fine_stream and gk is String and gk == "colf":
			_fine_hold(cell, mi, PackedByteArray(), 0)

## a square's small pieces off the card, kept packed (`z`: the packed record already, from the cache; empty: read back now)
func _fine_hold(cell: String, mi: MeshInstance3D, z: PackedByteArray, rs: int) -> void:
	var e := {"mi": mi, "c": mi.mesh.get_aabb().get_center(), "z": z, "rs": rs, "s": null, "task": -1}
	_fine[cell] = e
	if z.is_empty():                              # (read back from the card: the only way to have it as the card takes it)
		# (no more than FINE_PENDING read back and waiting to be packed: while the town is built nothing else would let
		# go of them, and all of them at once are the very memory this is to spare)
		while _fine_pending.size() >= FINE_PENDING:
			_fine_reap(_fine_pending.pop_front())
		e["s"] = mi.mesh.get("_surfaces")
		e["task"] = WorkerThreadPool.add_task(_fine_pack.bind(e))
		_fine_pending.append(e)
	mi.mesh = null

const FINE_PENDING := 4
var _fine_pending: Array = []
func _fine_reap(e: Dictionary) -> void:
	if int(e["task"]) >= 0:
		WorkerThreadPool.wait_for_task_completion(int(e["task"]))
		e["task"] = -1

func _fine_pack(e: Dictionary) -> void:           # (a worker thread: nobody else touches `e` till its task is over)
	var raw := var_to_bytes(e["s"])
	e["s"] = null
	e["z"] = raw.compress(FileAccess.COMPRESSION_ZSTD)
	e["rs"] = raw.size()

func _fine_unpack(e: Dictionary) -> void:         # (a worker thread too, or there and then)
	var v = bytes_to_var((e["z"] as PackedByteArray).decompress(int(e["rs"]), FileAccess.COMPRESSION_ZSTD))
	e["s"] = v.get("s") if v is Dictionary else v  # (from the cache: its whole record)

func _fine_put(e: Dictionary) -> void:
	var am := ArrayMesh.new()
	am.set("_surfaces", e["s"])
	e["s"] = null
	(e["mi"] as MeshInstance3D).mesh = am
	fine_on += 1

## (a phone) a square's mesh indexed -- each corner kept once for the faces that share it: some 40 % fewer corners, in
## memory and for the graphics card to work out -- and with lighter versions of itself for far off, which the engine
## picks by how much a step of them would show on screen (game.gd: mesh_lod_threshold). A wall square of 66 000
## triangles has versions of 18 000, 6 500 and 2 900. (The user, 1 Dec 2026, of the phone's cuts: «Aplicalos».) Done
## once: the cache keeps the result. Not the small pieces (colf), drawn only near: they would add half the time.
func _lean(arrays: Array, flags: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.create_from_arrays(arrays)
	st.index()
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, null, "", flags)
	im.generate_lods(25.0, 60.0, [])
	return im.get_mesh()

## the camera is at `eye`: the small pieces near it onto the card, those far off let go of
func stream(eye: Vector3, now := false) -> void:
	if _fine.is_empty():
		return
	var t := Time.get_ticks_msec()
	if t < _fine_next and not now:
		return
	_fine_next = t + FINE_EVERY
	_fine_pending.clear()                         # (the town is built: stream() itself waits for the tasks from now on)
	var puts := 0                                 # (at "no limit", every square at once: a few each time, not a freeze)
	var started := 0
	for cell in _fine:
		var e: Dictionary = _fine[cell]
		if int(e["task"]) >= 0:
			if not WorkerThreadPool.is_task_completed(int(e["task"])):
				continue
			WorkerThreadPool.wait_for_task_completion(int(e["task"]))
			e["task"] = -1
		var mi: MeshInstance3D = e["mi"]
		if not is_instance_valid(mi):
			continue
		var r: float = mi.visibility_range_end        # (0: drawn from any distance -- every one kept on the card)
		var d: float = eye.distance_to(e["c"])        # (visibility ranges go by the distance to the box's centre)
		if mi.mesh == null:
			if not (r <= 0.0 or d < r + FINE_IN):
				e["s"] = null                         # (unpacked for nothing: the camera went off again)
			elif now or (r > 0.0 and d < r + 8.0):    # in the picture already, or about to: there and then
				if e["s"] == null:
					_fine_unpack(e)
				_fine_put(e)
			elif e["s"] != null:
				if puts < 3:
					_fine_put(e)
					puts += 1
			elif started < 3:
				e["task"] = WorkerThreadPool.add_task(_fine_unpack.bind(e))
				started += 1
		elif r > 0.0 and d > r + FINE_OUT:
			mi.mesh = null
			fine_on -= 1

func flush_all() -> void:
	for cell in _cells.keys():
		flush(cell)
	while not _fine_pending.is_empty():           # (the small pieces' last squares packed before the game goes on)
		_fine_reap(_fine_pending.pop_front())
	if dry:
		for cell in _index:                       # (none should be left: every square is read when its last house is built)
			_flush_cached(String(cell))
		if _in != null:
			_in.close()
			_in = null
		if cache_state.begins_with("broken"):     # (never again from this one: the next run builds the town and keeps it anew)
			push_warning("The houses' cache is " + cache_state)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(cache_path()))
	elif _out != null:
		var t0 := Time.get_ticks_usec()
		var at := _out.get_position()
		_out.store_var({"mark": CACHE_MARK, "cells": _out_index, "made": made, "houses": _houses})
		_out.store_64(at)
		cache_bytes = _out.get_position()
		var whole: bool = _out.get_error() == OK      # (a full disk: better none than half of one)
		_out.close()
		_out = null
		var d := DirAccess.open("user://")
		var name := cache_path().get_file()
		if d != null and not whole:
			d.remove(name + ".tmp")
			cache_state = "broken: could not be written whole"
		elif d != null:
			if d.file_exists(name):
				d.remove(name)
			cache_state = "written" if d.rename(name + ".tmp", name) == OK else "broken: could not be put in its place"
		t_cache += Time.get_ticks_usec() - t0
