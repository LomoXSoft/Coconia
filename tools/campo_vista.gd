extends SceneTree
## A look at campo.gd's olives and vines without the game (6 Dec 2026): a grove with today's olive ("ball", left) and
## the new crown (right), every tree turned at random as world.gd does; then a stretch of vineyard rows.
## Godot_v4.7.2-stable_win64_console.exe --path godot -s ../tools/campo_vista.gd   (with a window: it waits for frames)
## Writes godot/shots/campo_olivos.png and godot/shots/campo_vinas.png.
const Campo = preload("res://scripts/campo.gd")
const Parts = preload("res://scripts/parts.gd")

var _cams: Array = []
var _frame := 0
var _shot := 0
const NAMES := ["campo_olivos", "campo_vinas", "campo_vinas_cerca", "campo_aceitunas"]

func _initialize() -> void:
	var root3 := Node3D.new()
	root.add_child(root3)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = ProceduralSkyMaterial.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	root3.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.shadow_enabled = true
	root3.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.79, 0.61, 0.4)
	gm.roughness = 1.0
	ground.material_override = gm
	root3.add_child(ground)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	# the grove: rows 7 m apart, the old olive on the left (x < 0), the new on the right
	var leaf := StandardMaterial3D.new()
	leaf.albedo_color = Color.html("93a070")
	leaf.roughness = 1.0
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color.html("7a5536")
	var crown := Campo.olive_crown()
	for i in range(-4, 4):
		for j in range(0, 5):
			var x := i * 7.0 + 3.5 + rng.randf_range(-0.6, 0.6)
			var z := -j * 7.0 + rng.randf_range(-0.6, 0.6)
			var s := rng.randf_range(0.6, 1.0)
			var ang := rng.randf() * TAU
			var th := 1.3
			var t := MeshInstance3D.new()
			t.mesh = Parts.mesh("cyl")
			t.material_override = bark
			t.transform = Transform3D(Basis.from_scale(Vector3(0.28, th + 0.4, 0.28)), Vector3(x, th / 2.0 - 0.2, z))
			root3.add_child(t)
			var c := MeshInstance3D.new()
			c.mesh = Parts.mesh("ball") if x < 0.0 else crown
			c.material_override = leaf
			c.transform = Transform3D(Basis(Vector3.UP, ang) * Basis.from_scale(Vector3(2.0, 1.35, 2.0) * s), Vector3(x, 1.2 + 1.2 * s, z))
			root3.add_child(c)
	# the vineyard: a square grid of 2.8 m turned 20°, as campo.gd lays a plot; the far half with grapes
	var vm := StandardMaterial3D.new()
	vm.vertex_color_use_as_albedo = true
	vm.vertex_color_is_srgb = true
	vm.cull_mode = BaseMaterial3D.CULL_DISABLED
	vm.roughness = 1.0
	var meshes := [Campo.vine_mesh(0), Campo.vine_mesh(1), Campo.vine_mesh(2), Campo.vine_mesh(0, true), Campo.vine_mesh(1, true), Campo.vine_mesh(2, true)]
	var b1 := Vector3(cos(0.35), 0, sin(0.35)) * 2.8
	var b2 := Vector3(-b1.z, 0, b1.x)
	for i in range(-14, 15):
		for j in range(-6, 12):
			var p := Vector3(0, 0, 47) + b1 * i + b2 * j
			var sc := rng.randf_range(0.82, 1.15)
			var mi := MeshInstance3D.new()
			mi.mesh = meshes[rng.randi() % 3 + (3 if p.z > 47.0 else 0)]
			mi.material_override = vm
			mi.transform = Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc, sc)), p)
			root3.add_child(mi)
	# olives with fruit: the far half of the new ones wear their dark points (their own material, the crown's transform)
	var dark := StandardMaterial3D.new()
	dark.vertex_color_use_as_albedo = true
	dark.vertex_color_is_srgb = true
	dark.roughness = 0.6
	var fruit := Campo.olive_fruit()
	for c in root3.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).mesh == crown and c.position.z < -10.0:
			var fm := MeshInstance3D.new()
			fm.mesh = fruit
			fm.material_override = dark
			fm.transform = c.transform
			root3.add_child(fm)
	for spec in [[Vector3(0, 6, 14), Vector3(0, 1.5, -10)], [Vector3(-6, 4.5, 32), Vector3(6, 0, 52)], [Vector3(2.0, 1.4, 49.5), Vector3(4, 0.4, 54)], [Vector3(5.5, 2.6, -9), Vector3(10.5, 2.0, -15)]]:
		var cam := Camera3D.new()
		cam.fov = 64
		root3.add_child(cam)
		cam.look_at_from_position(spec[0], spec[1])
		_cams.append(cam)
	_cams[0].current = true
	root.size = Vector2i(1280, 720)

func _process(_delta: float) -> bool:
	_frame += 1
	if _frame % 20 == 0:
		var img := root.get_texture().get_image()
		img.save_png("res://shots/%s.png" % NAMES[_shot])
		print("wrote ", NAMES[_shot])
		_shot += 1
		if _shot >= _cams.size():
			return true
		_cams[_shot].current = true
	return false
