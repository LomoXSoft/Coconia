extends Node3D
## Light with more depth (the user, 1 Dec 2026: "La luz del juego la encuentro algo plana [...] rayos mañaneros, cálida y
## fuerte para luces, atardeceres rojizos. Tampoco quiero cargarme el rendimiento del juego" -- and then: "Haz los niveles
## uno y dos [...] Nivel 3 descartado, se supone que es un juego cozy low-poly, no puede ni debe ser demandante").
##
##   level 0  the light as it always was (game.gd SKY and _apply_sky): nothing here is touched
##   level 1  for every machine, phones too, at next to no cost:
##            - its own palette through the day (SKY below): a golden hazy morning, a hard white noon, a red-orange
##              sunset under a pink and purple sky, a blue hour either side of the night;
##            - the shade in two tones: less of the flat fill, a cool one from the sky above and a warm one bouncing up
##              off the sunlit street (a second sun, `bounce`, with no shadows and no sky disc);
##            - haze that glows towards the sun (the fog's sun scatter), thicker in the morning and at dusk;
##            - a wider halo round the sun when it is low; clouds with their bellies lit red at sunset (sky.gd).
##   level 2  on top of that (Gráficos Media and up; never on a phone):
##            - sun rays: a screen pass that smears the open sky towards the sun, so the roofs, the trees and the
##              chimneys cut shafts in the morning and evening haze (RAYS_SHADER, a quad like the ink outline);
##            - warmer, stronger lanterns and shop lights, and the glow on the bulbs (lights.gd).
## Indoors (the shop sets, layer 11) nothing changes at any level: the light there is level 0's.
## The rules of the old light still hold: sun + fill on a whitewashed wall near 1.4, white render in the shade white.

const SUNRISE := 6.6
const SUNSET := 21.0
## [hour, sun colour, sun energy, sky top, horizon, ambient energy] (as game.gd SKY)
const SKY := [
	[0.0, Color(0.52, 0.64, 1.0), 0.28, Color(0.015, 0.025, 0.09), Color(0.07, 0.09, 0.2), 0.6],
	[5.2, Color(0.52, 0.64, 1.0), 0.28, Color(0.015, 0.025, 0.09), Color(0.07, 0.09, 0.2), 0.6],
	[6.0, Color(0.6, 0.64, 0.95), 0.14, Color(0.1, 0.13, 0.33), Color(0.52, 0.44, 0.6), 0.48],         # the blue hour
	[6.6, Color(1.0, 0.52, 0.32), 0.08, Color(0.26, 0.31, 0.6), Color(1.0, 0.58, 0.44), 0.38],          # sunrise
	[7.5, Color(1.0, 0.72, 0.46), 0.9, Color(0.34, 0.52, 0.86), Color(1.0, 0.83, 0.64), 0.36],          # the golden morning
	[9.5, Color(1.0, 0.9, 0.74), 0.98, Color(0.22, 0.5, 0.93), Color(0.8, 0.86, 0.94), 0.4],
	[13.0, Color(1.0, 0.99, 0.95), 1.08, Color(0.1, 0.38, 0.9), Color(0.62, 0.78, 0.96), 0.42],         # hard white noon
	[17.25, Color(1.0, 0.87, 0.66), 1.02, Color(0.15, 0.42, 0.88), Color(0.88, 0.82, 0.72), 0.4],
	[19.5, Color(1.0, 0.62, 0.34), 0.98, Color(0.3, 0.36, 0.66), Color(1.0, 0.62, 0.4), 0.36],
	[20.4, Color(1.0, 0.42, 0.22), 0.84, Color(0.36, 0.26, 0.52), Color(1.0, 0.44, 0.3), 0.34],         # red sunset, purple overhead
	[21.0, Color(0.95, 0.32, 0.22), 0.05, Color(0.2, 0.16, 0.38), Color(0.8, 0.36, 0.38), 0.36],        # pink afterglow
	[21.7, Color(0.55, 0.62, 1.0), 0.18, Color(0.07, 0.09, 0.24), Color(0.3, 0.25, 0.44), 0.46],        # the blue hour
	[22.6, Color(0.52, 0.64, 1.0), 0.28, Color(0.015, 0.025, 0.09), Color(0.07, 0.09, 0.2), 0.6],
	[24.0, Color(0.52, 0.64, 1.0), 0.28, Color(0.015, 0.025, 0.09), Color(0.07, 0.09, 0.2), 0.6],
]
const BOUNCE_TINT := Color(1.0, 0.8, 0.58)       # the sunlit street and walls, ochre and white, throwing the sun back up
const BOUNCE_K := 0.3                            # its strength, of the sun's

## Sun rays: for each pixel, a few steps towards the sun on the screen, counting how many of them land on open sky
## (the depth buffer at the far plane). Added on top, warm; strongest near the sun, nothing with the sun behind you.
const RAYS_SHADER := "
shader_type spatial;
render_mode unshaded, blend_add, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec2 sun_uv = vec2(0.5);
uniform vec3 ray_col = vec3(1.0, 0.8, 0.5);
uniform float strength = 0.0;
const int STEPS = 20;
void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}
float open_sky(vec2 uv) {
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
		return 0.0;
	}
	return step(texture(depth_tex, uv).r, 0.0000001);      // (reversed depth: the sky is at 0)
}
void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 to_sun = sun_uv - uv;
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	vec2 stp = to_sun / float(STEPS);
	vec2 p = uv + stp * jitter;
	float acc = 0.0;
	float w = 1.0;
	float total = 0.0;
	for (int i = 0; i < STEPS; i++) {
		acc += open_sky(p) * w;
		total += w;
		w *= 0.94;
		p += stp;
	}
	acc /= total;
	float aspect = VIEWPORT_SIZE.x / max(1.0, VIEWPORT_SIZE.y);
	float d = length(to_sun * vec2(aspect, 1.0));
	float near_sun = exp(-d * 2.2);
	float here = 0.8 - 0.4 * open_sky(uv);                  // (on the open sky itself less: the halo is there already)
	ALBEDO = ray_col * acc * near_sun * here * strength;
	ALPHA = 1.0;
}
"

var G
var level := 0
var fog_base := 0.0003           # the fog the graphics options set (game.gd apply_graphics): scaled, never replaced
var silent := false              # the Modo Silent Hill: its own thick fog, no rays
var bounce: DirectionalLight3D
var rays: MeshInstance3D
var _rmat: ShaderMaterial
var _ray_strength := 0.0         # for the hour, before the camera is taken into account
var _ray_col := Color(1.0, 0.8, 0.5)
var _was_on := false             # (whether level 1-2 has the environment: to put level 0's back once)

func setup(game) -> void:
	G = game
	bounce = DirectionalLight3D.new()
	bounce.shadow_enabled = false
	bounce.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY      # (no second sun drawn in the sky)
	bounce.light_cull_mask = G.sun.light_cull_mask                # (not indoors, as the sun)
	bounce.light_specular = 0.0
	bounce.light_energy = 0.0
	bounce.visible = false
	add_child(bounce)
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	quad.flip_faces = true
	var sh := Shader.new()
	sh.code = RAYS_SHADER
	_rmat = ShaderMaterial.new()
	_rmat.shader = sh
	rays = MeshInstance3D.new()
	rays.mesh = quad
	rays.material_override = _rmat
	rays.extra_cull_margin = 16384.0
	rays.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rays.visible = false
	rays.layers = 1 << 19                     # (layer 20: the mirrors' cameras leave it out, car.gd)
	add_child(rays)

func set_level(lv: int) -> void:
	level = clampi(lv, 0, 2)
	if G.get("lights") != null:
		G.lights.set_level(level)
	if G.get("sky_fx") != null:
		G.sky_fx.set_level(level)

## a bell: 1 at `mid`, 0 from `half` hours either side
static func _bell(h: float, mid: float, half: float) -> float:
	var x := clampf(1.0 - absf(h - mid) / half, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)

## level 0, or indoors: the environment as game.gd left it (the fog back to the options' own, no scatter, no bounce)
func plain() -> void:
	bounce.visible = false
	_ray_strength = 0.0
	if _was_on:
		_was_on = false
		G.env.fog_density = fog_base
		G.env.fog_sun_scatter = 0.0
		G.env.glow_hdr_threshold = 1.35
		G.env.glow_intensity = 0.22
		G.sky_mat.sun_curve = 0.15
		G.sky_mat.sun_angle_max = 30.0

## the hour's light at level 1 and 2 (called by game.gd _apply_sky after its own, the sun already turned to where it is):
## returns the sky's top and horizon colours for the clouds and the sierras
func apply(clock: float, day: float) -> Array:
	if level <= 0 or bool(G.indoors):
		plain()
		return []
	_was_on = true
	var k := 0
	while k < SKY.size() - 2 and clock >= SKY[k + 1][0]:
		k += 1
	var a: Array = SKY[k]
	var b: Array = SKY[k + 1]
	var t := clampf((clock - a[0]) / maxf(0.001, b[0] - a[0]), 0.0, 1.0)
	var top: Color = (a[3] as Color).lerp(b[3], t)
	var hor: Color = (a[4] as Color).lerp(b[4], t)
	var sun_col: Color = (a[1] as Color).lerp(b[1], t)
	var sun_e: float = lerpf(a[2], b[2], t)
	G.sun.light_color = sun_col
	G.sun.light_energy = sun_e
	G.sky_mat.sky_top_color = top
	G.sky_mat.sky_horizon_color = hor
	G.sky_mat.ground_horizon_color = hor
	# the flat fill: cooler and less of it than level 0's (the warm part of the shade comes from the bounce)
	G.env.ambient_light_color = hor.lerp(top, 0.4).lerp(Color.WHITE, lerpf(0.35, 0.5, day))
	G.env.ambient_light_energy = lerpf(a[5], b[5], t)
	# the bounce: up off the sunlit ground towards the walls that turn their back on the sun
	var up_sun := clock > SUNRISE and clock < SUNSET
	bounce.visible = up_sun and day > 0.01
	if bounce.visible:
		var to_sun: Vector3 = G.sun.global_basis.z
		var flat := Vector3(to_sun.x, 0.0, to_sun.z)
		flat = flat.normalized() if flat.length() > 0.01 else Vector3.FORWARD
		var travel := (flat + Vector3.UP * 0.9).normalized()
		bounce.global_basis = Basis.looking_at(travel, flat)
		bounce.light_color = sun_col * BOUNCE_TINT
		bounce.light_energy = sun_e * BOUNCE_K * day
	# haze: thicker in the morning and at dusk, glowing towards the sun
	var morning := _bell(clock, 7.6, 2.0)
	var dusk := _bell(clock, 20.2, 1.6)
	var low := maxf(morning, dusk)
	if silent:
		G.env.fog_density = fog_base
		G.env.fog_sun_scatter = 0.0
	else:
		G.env.fog_density = fog_base * (1.0 + 2.4 * morning + 1.4 * dusk)
		G.env.fog_sun_scatter = 0.05 + 0.4 * low
	G.env.fog_light_color = hor.lerp(sun_col, 0.25 * low)
	# a wider halo round a low sun
	G.sky_mat.sun_curve = lerpf(0.15, 0.32, low)
	G.sky_mat.sun_angle_max = lerpf(30.0, 42.0, low)
	# level 2: the rays for the hour, and the bulbs blooming at night
	var night: float = G.sky_fx.night if G.get("sky_fx") != null else 0.0
	if level >= 2:
		_ray_strength = (0.1 + 0.42 * low) * (1.0 if up_sun else 0.0) * smoothstep(0.0, 0.25, sun_e)
		_ray_col = sun_col.lerp(Color(1.0, 0.86, 0.6), 0.3)
		G.env.glow_hdr_threshold = lerpf(1.35, 1.0, night)
		G.env.glow_intensity = lerpf(0.22, 0.32, night)
	else:
		_ray_strength = 0.0
		G.env.glow_hdr_threshold = 1.35
		G.env.glow_intensity = 0.22
	return [top, hor]

## every frame: where the sun is on the screen (the rays); off when there is nothing to draw
func _process(_dt: float) -> void:
	if rays == null or G == null:
		return
	var cam: Camera3D = get_viewport().get_camera_3d()
	var s := 0.0
	if level >= 2 and _ray_strength > 0.005 and not silent and not bool(G.indoors) and cam != null:
		var to_sun: Vector3 = G.sun.global_basis.z
		var facing := (-cam.global_basis.z).dot(to_sun)
		var far := cam.global_position + to_sun * 1000.0
		if facing > 0.0 and not cam.is_position_behind(far):
			var vs := get_viewport().get_visible_rect().size
			var uv := cam.unproject_position(far) / Vector2(maxf(1.0, vs.x), maxf(1.0, vs.y))
			var off := maxf(maxf(-uv.x, uv.x - 1.0), maxf(-uv.y, uv.y - 1.0))      # how far off the screen the sun is
			s = _ray_strength * smoothstep(0.0, 0.45, facing) * (1.0 - smoothstep(0.0, 0.6, off))
			_rmat.set_shader_parameter("sun_uv", uv)
	rays.visible = s > 0.003
	if rays.visible:
		rays.global_position = cam.global_position
		_rmat.set_shader_parameter("strength", s)
		_rmat.set_shader_parameter("ray_col", Vector3(_ray_col.r, _ray_col.g, _ray_col.b))
