extends Node3D
## Matritellus — main game: world setup, player, cars, villagers, camera and the day/mission flow.

const Parts = preload("res://scripts/parts.gd")
const Chara = preload("res://scripts/chara.gd")
const NpcS = preload("res://scripts/npc.gd")
const FiltrosS = preload("res://scripts/filtros.gd")      # the screen filters: the 90s console, the old TV, both (23 Nov 2026)
const CarS = preload("res://scripts/car.gd")
const WorldS = preload("res://scripts/world.gd")
const HudS = preload("res://scripts/hud.gd")
const Missions = preload("res://scripts/missions.gd")
const PropsS = preload("res://scripts/props.gd")
const PoliceS = preload("res://scripts/police.gd")
const Creator = preload("res://scripts/creator.gd")
const IntroS = preload("res://scripts/intro.gd")
const TrafficS = preload("res://scripts/traffic.gd")
const TowS = preload("res://scripts/tow.gd")
const FolkS = preload("res://scripts/folk.gd")
const HenryS = preload("res://scripts/henry.gd")
const KebabS = preload("res://scripts/kebab.gd")
const ClientesS = preload("res://scripts/clientes.gd")
const ComidaS = preload("res://scripts/comida.gd")
const SabotajeS = preload("res://scripts/sabotaje.gd")
const RegistroS = preload("res://scripts/registro.gd")
const PintadasS = preload("res://scripts/pintadas.gd")
const GachaS = preload("res://scripts/gacha.gd")
const GachaSitiosS = preload("res://scripts/gacha_sitios.gd")
const AcerasAltasS = preload("res://scripts/aceras_altas.gd")
const CuartelCocheS = preload("res://scripts/cuartel_coche.gd")
const NinosS = preload("res://scripts/ninos.gd")
const ChismesS = preload("res://scripts/chismes.gd")
const PadronS = preload("res://scripts/padron.gd")
const CartasS = preload("res://scripts/cartas.gd")
const RayaS = preload("res://scripts/raya.gd")
const MotinS = preload("res://scripts/motin.gd")
const FelicianoS = preload("res://scripts/feliciano.gd")
const FoskiS = preload("res://scripts/foski.gd")
const PochiS = preload("res://scripts/pochi.gd")
const EdutS = preload("res://scripts/edut.gd")
const VasileS = preload("res://scripts/vasile.gd")
const RufianoS = preload("res://scripts/rufiano.gd")
const PaseosS = preload("res://scripts/paseos.gd")
const MapaVistasS = preload("res://scripts/mapa_vistas.gd")
const ComunidadS = preload("res://scripts/comunidad.gd")
const AceiteSaltosS = preload("res://scripts/aceite_saltos.gd")
const ApartesS = preload("res://scripts/apartes.gd")
const RutaS = preload("res://scripts/ruta.gd")
const PerrosS = preload("res://scripts/perros.gd")
const RondasS = preload("res://scripts/rondas.gd")
const DerrapeS = preload("res://scripts/derrape.gd")
const TironesS = preload("res://scripts/tirones.gd")
const LimiteS = preload("res://scripts/limite.gd")
const LlamadasS = preload("res://scripts/llamadas.gd")
const MarcasS = preload("res://scripts/marcas.gd")
const EntradasS = preload("res://scripts/entradas.gd")
const ZonasS = preload("res://scripts/zonas.gd")
const RecressS = preload("res://scripts/recress.gd")
const RallyS = preload("res://scripts/rally.gd")
const TokkenS = preload("res://scripts/tokken.gd")
const AjedrezS = preload("res://scripts/ajedrez_humano.gd")
const CalentarS = preload("res://scripts/calentar.gd")
const GarageS = preload("res://scripts/garage.gd")
const PuenteS = preload("res://scripts/puente.gd")
const PasarelaS = preload("res://scripts/pasarela.gd")
const SkyS = preload("res://scripts/sky.gd")
const LuzS = preload("res://scripts/luz.gd")
const SierrasS = preload("res://scripts/sierras.gd")
const LightsS = preload("res://scripts/lights.gd")
const MenuS = preload("res://scripts/menu.gd")
const BoxingS = preload("res://scripts/boxing.gd")
const VipShopS = preload("res://scripts/vipshop.gd")
const CasaS = preload("res://scripts/casa_dentro.gd")
const CaballeteS = preload("res://scripts/caballete.gd")
const PickupsS = preload("res://scripts/pickups.gd")
const InventarioS = preload("res://scripts/inventario.gd")
const TomasaS = preload("res://scripts/tomasa.gd")
const PiliS = preload("res://scripts/pili.gd")
const LutoS = preload("res://scripts/luto.gd")
const FiestaS = preload("res://scripts/fiesta.gd")
const ArreglosS = preload("res://scripts/arreglos.gd")
const ActualizaS = preload("res://scripts/actualiza.gd")
const FondoCasaS = preload("res://scripts/fondo_casa.gd")
const TrabajosS = preload("res://scripts/trabajos.gd")
const JaviS = preload("res://scripts/javi.gd")
const MaxiS = preload("res://scripts/maxi.gd")
const LuciaS = preload("res://scripts/lucia.gd")
const EstanqueraS = preload("res://scripts/estanquera.gd")
const ManuelaS = preload("res://scripts/manuela.gd")
const FatimaS = preload("res://scripts/fatima.gd")
const DaliaS = preload("res://scripts/dalia.gd")
const TaquillaS = preload("res://scripts/taquilla.gd")
const RopaIcon = preload("res://scripts/ropa_icono.gd")
const TiendasRopaS = preload("res://scripts/tiendas_ropa.gd")
const KokeS = preload("res://scripts/koke.gd")
const XandroS = preload("res://scripts/xandro.gd")
const EcoS = preload("res://scripts/eco.gd")
const CacasS = preload("res://scripts/cacas.gd")
const ApuestasS = preload("res://scripts/apuestas.gd")
const TenisS = preload("res://scripts/tenis.gd")
const EscenasS = preload("res://scripts/escenas.gd")
const RescateS = preload("res://scripts/rescate.gd")
const MarcianoS = preload("res://scripts/marciano.gd")
const SopissGenteS = preload("res://scripts/sopiss_gente.gd")
const AzafranS = preload("res://scripts/azafran.gd")
const SemaforosS = preload("res://scripts/semaforos.gd")
const FumarS = preload("res://scripts/fumar.gd")
const CoopNetS = preload("res://scripts/coop_net.gd")
const CoopLocalS = preload("res://scripts/coop_local.gd")
const CoopUiS = preload("res://scripts/coop_ui.gd")
const CoopLobbyS = preload("res://scripts/coop_lobby.gd")

## A whole day lasts 48 minutes of play: two minutes an hour. The day of the week moves on at midnight.
const DAY_SECONDS := 48.0 * 60.0
const VIP_PRICE := 605

## a handy hour for each part of the day (tests and screenshots jump to these; the game itself just lets time run)
const CLOCK_HOURS := {"morning": 9.5, "noon": 13.0, "afternoon": 17.25, "evening": 20.0, "night": 23.0}

## Screen-space ink: a dark line wherever depth or surface direction changes sharply (silhouettes, wall corners,
## eaves), so characters and buildings stand out from what is behind them. Fades out with distance.
const OUTLINE_SHADER := "
shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D normal_tex : hint_normal_roughness_texture, filter_nearest, repeat_disable;
uniform float width = 1.25;
void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}
float lin(vec2 uv, mat4 inv) {
	vec4 v = inv * vec4(uv * 2.0 - 1.0, texture(depth_tex, uv).r, 1.0);
	return -v.z / v.w;
}
void fragment() {
	vec2 px = width / VIEWPORT_SIZE;
	mat4 inv = INV_PROJECTION_MATRIX;
	float d0 = lin(SCREEN_UV, inv);
	float dl = lin(SCREEN_UV - vec2(px.x, 0.0), inv);
	float dr = lin(SCREEN_UV + vec2(px.x, 0.0), inv);
	float du = lin(SCREEN_UV - vec2(0.0, px.y), inv);
	float dd = lin(SCREEN_UV + vec2(0.0, px.y), inv);
	float nearest = min(d0, min(min(dl, dr), min(du, dd)));
	float bend = abs(dl + dr - 2.0 * d0) + abs(du + dd - 2.0 * d0);       // zero on flat surfaces, large at a step
	float e_depth = smoothstep(0.02, 0.06, bend / nearest);
	vec3 n0 = texture(normal_tex, SCREEN_UV).rgb;
	float turn = distance(n0, texture(normal_tex, SCREEN_UV - vec2(px.x, 0.0)).rgb) + distance(n0, texture(normal_tex, SCREEN_UV + vec2(px.x, 0.0)).rgb)
		+ distance(n0, texture(normal_tex, SCREEN_UV - vec2(0.0, px.y)).rgb) + distance(n0, texture(normal_tex, SCREEN_UV + vec2(0.0, px.y)).rgb);
	float e_normal = smoothstep(0.8, 1.5, turn);
	float e = max(e_depth, e_normal) * (1.0 - smoothstep(45.0, 120.0, nearest));
	ALBEDO = vec3(0.0);                          // black (it was a dark brown, which by night came out lighter than what it outlined: the user, 15 Nov 2026)
	ALPHA = e * 0.8;
}
"

const REPAIR_MAX := 25          # a wreck costs this much to mend; less damage, less money

## what a garage charges for this car: the percentage of damage divided by four (0 to 25 euros)
static func repair_price(c) -> int:
	return clampi(roundi((1.0 - float(c.hp) / float(c.spec["hp"])) * 100.0 / 4.0), 0, REPAIR_MAX)
const ON_FOOT_MASK := 1 | 2 | 8 | 16 | 32      # world, cars, trees, street furniture, debris

## The light through the day, as key frames: [hour, sun colour, sun energy, sky top, horizon, ambient].
## Sun + ambient on a whitewashed wall has to stay near 1.4 or the whole town burns out to plain white.
## Between 6.6 and 21.0 the light is the sun, moving east to west; outside that it is the moon, which stays put.
const SUNRISE := 6.6
const SUNSET := 21.0
const SKY := [
	[0.0, Color(0.55, 0.66, 1.0), 0.28, Color(0.02, 0.03, 0.1), Color(0.09, 0.11, 0.22), 0.62],
	[5.6, Color(0.55, 0.66, 1.0), 0.28, Color(0.02, 0.03, 0.1), Color(0.09, 0.11, 0.22), 0.62],
	[6.6, Color(1.0, 0.6, 0.42), 0.04, Color(0.26, 0.32, 0.56), Color(0.94, 0.62, 0.46), 0.38],
	[7.6, Color(1.0, 0.8, 0.6), 0.6, Color(0.3, 0.55, 0.93), Color(0.98, 0.82, 0.68), 0.42],
	[9.5, Color(1.0, 0.93, 0.8), 0.85, Color(0.2, 0.5, 0.95), Color(0.78, 0.87, 0.96), 0.46],
	[13.0, Color(1.0, 1.0, 0.96), 0.95, Color(0.12, 0.41, 0.92), Color(0.6, 0.79, 0.97), 0.5],
	[17.25, Color(1.0, 0.9, 0.72), 0.9, Color(0.17, 0.45, 0.9), Color(0.86, 0.84, 0.78), 0.46],
	[20.0, Color(1.0, 0.58, 0.32), 0.85, Color(0.32, 0.3, 0.58), Color(1.0, 0.6, 0.38), 0.4],
	[21.0, Color(1.0, 0.5, 0.32), 0.04, Color(0.16, 0.16, 0.36), Color(0.6, 0.34, 0.3), 0.4],
	[22.0, Color(0.55, 0.66, 1.0), 0.28, Color(0.02, 0.03, 0.1), Color(0.09, 0.11, 0.22), 0.62],
	[24.0, Color(0.55, 0.66, 1.0), 0.28, Color(0.02, 0.03, 0.1), Color(0.09, 0.11, 0.22), 0.62],
]

var world
var hud
var props
var police
var traffic
var money := 0
var checkpoint: Dictionary      # where you come back to after being caught
var save_prefix := "user://matritellus_save_"     # three slots: ..._1.json, ..._2.json, ..._3.json (..._chavisca_1.json... for that mode)
## The Modo Chavisca (the user, 23 Nov 2026: "Un modo con sus guardados aparte sin misiones, sin heat level, sin azafrán.
## Solo dar vueltas por el pueblo y hablar con los NPCs"): chosen on the main menu, its saves apart (_slot_path).
var chavisca := false
var coop := false
var coop_mgr = null
var coop_local = null
var coop_ui = null
var coop_lobby = null
var _coop_editing_char := false
var _coop_editing_slot := 1
var _coop_char_slot := 2
var _coop_after_char := ""
var _coop_pending_arg := ""
var _coop_split_total := 0
var _coop_split_devs: Array = []
var _home_pavement := Vector2.ZERO      # (where a Modo Chavisca game puts you: in front of your door)

func police_off() -> bool:
	if coop and coop_mgr != null:
		return not bool(coop_mgr.cfg.get("police", false))
	return chavisca

func _coop_knocked(vel2: Vector2, vy0 := 3.4, spin0 := 6.5, kind := "bat") -> void:
	if in_car != null or player == null or player.is_knocked() or player.knock_cool > 0.0:
		return
	player.knock_launch(vel2, vy0, spin0)
	if hud != null:
		hud.toast(Loc.t("coop_ouch"), 2.0)
	if kind == "car":
		Sfx.noise(0.15, -14.0)
		Sfx.beep(500.0, 0.25, 2, -12.0, 500.0)
		shake = maxf(shake, 0.35)
	else:
		Sfx.beep(140.0, 0.14, 2, -6.0, -70.0)
		Sfx.noise(0.12, -9.0)
		shake = maxf(shake, 0.25)
var clock := 9.0                # the hour of the day, 0..24
var weekday := 0                # 0 = Monday … 6 = Sunday
var unlocked := {}              # minigames you can play from the log: {"box": levels open}
var stats := {}                 # odds and ends for the log (fights won...)
var _sky_t := 0.0
var _crowd_t := 0.0
var _apart_t := 0
var _npc_tick := 0
var _doze_t := 0.0
## (--timing) a line every 5 s while playing: where you are and the most 2D items drawn in one frame since the last line
## (the Lite's crash on a phone, 6 Dec 2026: the GL 2D renderer starts a second buffer past 16384 items in a frame)
var _beat_on: bool = OS.get_cmdline_user_args().has("--timing")
var _beat_t := 5.0
var _beat_max := 0
var _beat_calls := 0
var _map_tick := 0
var tow                         # breakdowns and the tow truck (tow.gd)
var folk                        # the neighbours you know and how far they trust you (folk.gd)
var sky_fx                      # clouds, birds, moon and stars (sky.gd)
var sierras                     # the mountains on the horizon (sierras.gd)
var lights                      # lanterns, shop lights (lights.gd)
var taller                      # Talleres Valdeacero: the garage the tow truck knows (one of `garages`)
var garages: Array = []         # the garages you drive into (garage.gd)
var at_shop = null              # the repair point you are standing in (props.repairs entry)
var mending = null              # a car being mended behind the shutter: {garage, car, cost, t, clank}
var bridge                      # the old bridge over the Arroyuelo Medio (puente.gd)
var pasarela                    # the red-and-white steel one that is let down when it rains (pasarela.gd)
var raining := false            # a shower: now and then, for a while
var rain := 0.0                 # how hard, 0..1 (it comes on and goes off over a few seconds)
var _rain_left := 0.0           # seconds until the weather thinks again
var _rain_fx: CPUParticles3D
var protesters: Array = []      # the neighbours at the demonstration by it (gone once that mission is over and you are far away)
var _protest_over := false
var _chant_t := 4.0
var firmas = null               # collecting signatures: {got, need, asked: {who: said yes?}, plan: [yes/no, in order], until, dawn}
const DAWN_AT := 6.5            # when night ends and when it falls, as the day's label has it (moment_of)
const NIGHT_AT := 21.5
var autopilot = null            # the Edison driving itself: its entry in traffic.gd, or null
var _auto_t := 0.0
var cam_fixed = null            # [where from, looking at]: the camera stays put (while the shutter is down)
## The stick on foot under a camera of its own (the user, 1 Dec 2026: «La cámara fija cuando entras a un sitio sigue
## manteniendo los controles como si la cámara no hubiese cambiado ... un poco contraintuitivo»). Inside a place
## (entradas.camera: high in a corner, on the slant) and before the shutter (cam_fixed) up, down and the sides are the
## screen's: the way that camera looks, flat. Taken when you push the stick and kept while you hold it the same way
## (`_walk_yaw`), so that the camera sliding after you does not bend your path; taken again when you let go or turn it
## round more than 60 degrees. Everywhere else the walk follows cam_yaw, as before.
var view_fixed := false         # the last frame's camera was one of those (_update_camera)
var _walk_yaw := 0.0
var _walk_in := Vector2.ZERO

## which way is up the screen on the ground where you stand (a yaw as cam_yaw's: forward is (sin, cos)): the floor a
## little above your feet on the screen, from your feet (with a camera high up and on the slant, the way it looks is not
## that: off the middle of the picture the lines on the floor lean); else the way the camera looks, flat
func view_yaw() -> float:
	var feet: Vector3 = player.global_position
	if not cam.is_position_behind(feet):
		var s: Vector2 = cam.unproject_position(feet) + Vector2(0.0, -48.0)
		var hit = Plane(Vector3.UP, feet.y).intersects_ray(cam.project_ray_origin(s), cam.project_ray_normal(s))
		if hit != null:
			var g := Vector2((hit as Vector3).x - feet.x, (hit as Vector3).z - feet.z)
			if g.length() > 0.01:
				return atan2(g.x, g.y)
	var b: Basis = cam.global_transform.basis
	var f := Vector2(-b.z.x, -b.z.z)
	if f.length() < 0.25:                    # (looking nearly straight down: the top of the screen)
		f = Vector2(b.y.x, b.y.z)
	return atan2(f.x, f.y) if f.length() > 0.001 else cam_yaw
const SCENE_REACH := 450.0       # how far from a scene's camera its people are kept drawn and moving (the NPC tick)
var scene_cast := 0              # how many of them that frame (the self-test)
var guide_door := false         # the guide leads to a shop's door, the person inside it (_guide_target: the maps draw a door)
var _bug_note := ""             # under PAUSA once a report is written from it (report_bug)
var _pause_shot: Image = null    # the picture as the pause came up (a bug report from the pause: report_bug)
var side = null                 # the side mission under way, if any: {id, who, stage: fetch | bring, t: seconds left}
var day_n := 0                  # days since the game began (the day of the week only tells you so much)
var _turbo_on := false
var at_garage := false          # standing at a garage with something to mend: the horn says "go on, then"
var _horn_cool := 0.0
var _turbo_look := 0.0
var _mg := {}                   # a minigame started from the log: where and how to put you back afterwards
var phone_call = null           # {npc, lines, ring, on}: the phone is ringing, or you are on it
var boxing
var _choice := {}               # {title, options: [[text, Callable], ...]}: a decision on the wall menu
var recalls: Array = []         # phone calls you said no to: {npc, kind: "step" | "ham"}. They ring again when you finish another mission, or you ring them
var _recall_t := 0.0            # seconds until whoever is owed a call tries again
var _step_flag := ""            # per-step state (e.g. "vip_retry": you lost the fight and have to ask again)
var _tags_done := false
var kebab                       # Kebab Luis, on its plot in the Calle de los Segadores (kebab.gd)
var clientes                    # whoever comes in off the street to eat there (clientes.gd)
var derrape                     # tyres squealing and the marks they leave (derrape.gd)
var _arrow_beat := 0.0          # the phase of the guide arrow's bob, run on its own (see _physics_process)
var motin                       # the roast ham riot outside La Cocina de Henry, and the minigame it is (motin.gd)
var foski                       # Foski, up and down the Calle del Florido (foski.gd)
var pochi                       # El Pochi, his cousin, round the same streets (pochi.gd)
var edut                        # Eduț Chelulb, "the Romanian" of the Calle del Socorro and El Cerro (edut.gd)
var vasile                      # Vasile Ciobanu, "El Rumano", round the old centre, asleep on a bench at night (vasile.gd)
var rufiano                     # Rufiano El Cupones, in the coupon kiosk of the Calle Real (rufiano.gd, in real_banco.gd's kiosk)
var mapa_vistas = MapaVistasS.new()      # the big map's two views: misiones, vecinos (mapa_vistas.gd)
var aceite_saltos = AceiteSaltosS.new()      # the oil run's trailers and bins on the Arroyuelo Alto (aceite_saltos.gd)
var apartes = ApartesS.new()                 # the sets off the map, there only while you are in them (apartes.gd)
var comunidad = ComunidadS.new()        # the guide in the pause menu: neighbours, places, counters (comunidad.gd)
var paseos = PaseosS.new()      # the unique NPCs out for a walk when nothing keeps them at a spot, shop people with their shop shut (paseos.gd)
var feliciano                   # Feliciano, at every roast ham riot, by the Poor Clares' convent the rest of the week (feliciano.gd)
var ruta                        # the walkers in tracksuits along the «ruta del colesterol», the old Madrid–Cádiz road (ruta.gd)
var perros                      # five roaming dogs of three breeds (galgo, mastin, chucho) strolling the pavements (perros.gd)
var near_dog = null
var rondas                      # the rounds of the neighbours with a name of their own, when they have no mission for you (rondas.gd)
var sabotaje                    # Don Luis's side mission: the delivery lorry and the other three kebabs (sabotaje.gd)
var pintadas                    # La Chiki's: the walls of the peñas (pintadas.gd)
var gacha                       # the gumball machines and the figures that come out of them (gacha.gd)
var cuartel_coche               # the Tricornios' car always parked at their barracks' door (cuartel_coche.gd)
var ninos                       # the little ones in the nursery yards, and every child at play shouting (ninos.gd)
var chismes                     # what the town says about the missions you finish (chismes.gd)
var cartas                      # letters sent from Correa, its two clerks, and the calls the day after (cartas.gd)
var padron                      # the Padrón Municipal after the creator: your name, the tile on your house, who calls you by it (padron.gd)
var first_person := false       # (no longer: indoors it was through your own eyes until 16 Nov 2026; now a fixed camera, entradas.gd)
var cine_lock := false          # a scene of a side mission is playing: your hands are off, the town goes on
var comida                      # eating, and what comes of eating too much (comida.gd)
var home_spot := Vector2.ZERO   # the pavement in front of your own door
var vip                         # the V.I.P. shop: shopfront, inside and ring (vipshop.gd)
var casa                        # inside your house, Calle de Alemania 5: the bed and the wardrobe (casa_dentro.gd)
var caballete                   # the easel with your peña's graffiti, by you in the creator (caballete.gd)
var _armario_was: Array = []    # what you had on when you opened the wardrobe (Volver puts it back)
var _armario_back := "play"     # the phase before it was opened
var armario_row := 1
var indoors := false            # inside the shop (a set built away from the town)
var vip_crowd: Array = []       # the neighbours who turn up for a fight
var _door_cool := 0.0
var slot := 0                   # the save slot this game lives in
var save_si := 0                # the step a save would resume from (start of the current mission)
var menu                        # the wall-styled menu (main menu, settings, pause...)
var _menu_root := "main"        # where "back" from the settings leads
var _title_pan := 1.0           # 0..1: the camera gliding in over the town when the title appears
var _input_lock := 0.0
var _terraza_d := 999.0
var _terraza_t := 0.0
var near_steal = null           # a traffic car close and slow enough to steal
var talk_npc = null             # who you are talking to (talk_to), while the talk lasts
var _talk_with = null           # who the talk's shot is set up for (_talk_camera)
var _talk_side := 1.0
var _talk_room := 1.0            # how much of the way out to its place the talk camera can go (a wall behind it: 0..1)
var _fly_i := -1
var _fly_t := 0.0
var _fly_shots: Array = []
var outline: MeshInstance3D
var luz_fx                      # the light's level: 0 as it always was, 1 more depth, 2 sun rays and warmer lamps (luz.gd)
var look_sel: Array = Creator.defaults()
var story_i := 0
var creator_row := 0
var creator_tab := 0            # which page of the character creator: 0 Lustre, 1 Pintas
var _face := 0.0                # which way the player faces during character creation
var _title_center := Vector2.ZERO
var cam: Camera3D
var sun: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial

var player
var cars: Array = []
var npcs: Array = []
var named := {}
var flowers: Array = []
var places := {}
var paca_car
var in_car = null

var phase := "title"          # title | play | failed | ending | end | free
var paused := false
var steps: Array = Missions.STEPS
var si := -1
var moment := "morning"
var timer := 0.0
var bottles := 0
var saffron := 0
var bumped := 0
var pc := 0                     # Puntos Cívicos: earned doing people favours, spent on changing the town
var dwell := 2.0                # seconds you have to stay inside a mission's circle before it counts (not the moment you clip its edge)
var _inside_t := 0.0
var _josefa_no := false         # you turned down her errand (the next time she only asks)
var retries := 0
var delivery_time := 0.0
var delivered := 0

var cam_yaw := PI
var cam_pitch := 0.62           # camera elevation in radians: free, driven by the mouse
var cam_zoom := 1.0
var _punch_cool := 0.0
var _whisper_t := 12.0
var _recent_whispers: Array = []
var _recent_generic: Array = []
var _look_idle := 9.0             # seconds since the mouse last moved the camera
var _face_turn := 0.0           # how far the player has turned the character in the creator
var cam_pos := Vector3.ZERO
var cam_look := Vector3.ZERO
var shake := 0.0
var pull := 1.0
var dragging := false
var dlg = null                # {name, lines, i, shown, voice, on_done, cool}
var target = null             # Vector2 or null
var target_npc = null
var target_follow = null        # somebody the target goes after as they move (Tía Paca for the inheritance, who waits for an errand), or null
var near_npc = null
var near_car = null
var near_tag = null             # a rival peña's graffiti within reach
var beacon: Node3D
var arrow: Node3D
var arrow_body: Node3D          # the arrow itself (the node above also carries the distance)
var arrow_mat: ShaderMaterial
var arrow_rim: StandardMaterial3D
var arrow_far: Label3D
var map_open := false
var _nitro_latch := false               # on a touch screen, the Turbo button tapped once: on till the nitro runs out (or tapped again)
var time := 0.0
var _route_t := 0.0
var _street_t := 0.0
var _start: Dictionary

var tirones = null              # the hitch log: tirones.gd
var limite                      # the edge of the map: limite.gd
var llamadas                    # the switchboard: who rings you, and when they try again (llamadas.gd)
var marcas                      # who has a mission for you: photo on the map, green arrow over the head (marcas.gd)
var pickups                     # 3D floating spinning glowing item pickups (pickups.gd)
var inventario                  # Animal Crossing-style pocket inventory (inventario.gd)
var tomasa                      # Tomasa Malvora & los chinos del Arroyuelo shopkeeper (tomasa.gd)
var pili                        # La Pili, her bacaladitos and La Pescadera at the Merkocarry (pili.gd)
var luto                        # the old people in mourning going round the cemetery (luto.gd)
var fiesta                      # the night crowd of the Sala Cavernas KAE, at its door and inside (fiesta.gd)
var arreglos                    # places restored with Puntos Cívicos before their doors: the old bullring (arreglos.gd)
var actualiza                   # is there a newer version out? asked when the game is opened (actualiza.gd)
var marciano                    # Marciano, across from the café: the eighties and the ruta del bacalao (marciano.gd)
var sopiss_gente                # the people inside Seguros Sopiss, seen and heard through the glass (sopiss_gente.gd)
var azafran                     # the four saffron sellers at the real saffron shops' doors (azafran.gd)
var semaforos                   # the traffic lights of the crossroads: their cycle, and the town's cars stopping (semaforos.gd)
var tiendas_ropa                # the clothes and accessories shops: shut to you until Josefa's Vizum (tiendas_ropa.gd)
var koke                        # Koke el Kokas: his call after the Vizum, his fleet on the fairground, the taxi run (koke.gd)
var xandro                      # Xandro: street races from Talleres Xandro, unlocked after Koke (xandro.gd)
var eco                         # El Ecoletas, under the town hall's arches after Xandro's first race: the masks (eco.gd)
var cacas                       # the dog muck he has you pick up afterwards (cacas.gd)
var apuestas                    # Julianito El Cuartos at the campo nuevo and his bets on the football, after Koke's call (apuestas.gd, futbol.gd)
var tenis                       # Solterón and Futuro Divorciado playing tennis on a court of the campo nuevo (tenis.gd)
var escenas                     # little scenes with a camera of their own: fades, shots, a talk over them (escenas.gd)
var rescate                     # "Estoy atascado" on the pause menu: 112, the helicopter, the health centre (rescate.gd)
var maxi                        # Maxi, the clerk of the MaxiPrecio: its clothes at 20 € into your wardrobe (maxi.gd)
var lucia                       # Lucía Garra, the drugstore Garra's assistant on the Calle Real (lucia.gd)
var estanquera                  # La Estanquera of the Calle de la Palma, and her tobacco (estanquera.gd)
var manuela                     # Manuela Moreno, the clerk of the Pisacastaña: its shoes at 20 € (manuela.gd)
var fatima                      # Fátima Corsa, the optician of the Óptica Corsa: its glasses at 20 € (fatima.gd)
var dalia                       # Dalia (Calia, later), the optician of the Óptica Calia on the Teniente Infante (dalia.gd, Pretil's set)
var taquilla                    # the ticket seller at the bus station's window, a placeholder (taquilla.gd)
var javi                        # Javi of the Asador de pollos: his roast-chicken orders on Tuesdays and Sundays (javi.gd)
var trabajos                    # paid work, over and over: El de las faenas on the square, and Henry's orders (trabajos.gd)
var fondo_casa                  # the house you inherit, a "de fondo" line: the tax debt, the cash machine, Edmundo Monedero (fondo_casa.gd)
var fumar                       # a pitillo: six hours up in smoke, looking at the sky (fumar.gd)
# Driving camera modes: 0 = third person, 1 = first person (driver POV), 2 = GTA cinematic
var car_cam := 0
var _fp_yaw := 0.0
var _fp_pitch := 0.0
## On foot through your own eyes (the user, 2 Dec 2026: «Se podría añadir primera persona como cambio de cámara en modo
## peatón también? ... para el que le guste, puede ser muy inmersiva»): the camera key (V, the pad's left on the cross,
## the phone's Cámara) swaps it with the camera behind you, and it is remembered (Settings "foot_cam"). The look is
## cam_yaw and _fp_pitch; your body is drawn only in its shadow (_fp_body). Talks, the riot, a fall or a faint, inside
## a place and the standby shots go back to seeing you (foot_fp()).
var foot_cam := 0
var _fp_drawn := false          # (this frame's camera was through your eyes)
var _fp_hidden := false         # (your body is drawn only in its shadow)
var _fp_eye_y := 0.0
## Through your own eyes there is no HUD and no arrow (the user, 2 Dec 2026: «Yo quitaría la interfaz en primera
## persona y no mostraría la flecha de dirección en post de la inmersión (no está pensado como modo de juego
## principal)»), and no standby shots: still for FP_HINT_SECS, a line at the foot breathes slowly, «Pulsa [botón] para
## salir del modo primera persona» («quiero que sea un modo que usen para andar de chill por el mapa»).
const FP_HINT_SECS := 5.0
var _fp_ui_off := false         # (the HUD put away for it)
var _fp_still := 0.0
var _fp_moving := false         # (this frame's walk: you were going somewhere)
## the sway of the walk through your own eyes (the user, 2 Dec 2026: «añadir un leve movimiento de cámara al moverse,
## como si estuvieses andando»): two dips a stride, the head a little from side to side and a touch of roll, more when
## running; it fades in and out as you start and stop
var _fp_step := 0.0             # the stride's phase (radians: a whole turn is two steps)
var _fp_sway := 0.0             # 0 standing .. 1 walking
var _cine_pos := Vector3.ZERO
var _cine_t := 0.0
var _cine_style := 0
var _cine_blocked_t := 0.0
var _cine_ready := false
# Stunt-jump air slow-motion + cinematic camera
var air_cine := false
var _air_cine_pos := Vector3.ZERO
var _air_land_t := 0.0
var _air_side := 1.0
var entradas                    # the green arrows into the small shops, and back out (entradas.gd)
var zonas                       # the gates to the zones off the map (the cemetery), on foot or car and all (zonas.gd)
var recress                     # "Un torneo en los Galaxy Recress", the Civismo line's second mission (recress.gd)
var rally
var tokken                      # Tokken 9, the fighting game on the Recress's machines (tokken.gd): the phase "tokken" is its own
var ajedrez                     # (ajedrez) the mayor's chess mission and the game on the square's boards (ajedrez_humano.gd): the phase "ajedrez"
var inside_of = null            # which set you are inside when `indoors`: V.I.P. (vip) or the Recress (recress.sala)
## Smoothed between ticks only near you or the camera (30 Nov 2026, measured on the phone's renderer: the physics
## interpolation of every neighbour, each with its dozens of pieces, and every car took half a frame -- 46 fps with it,
## 87 without). Past these a neighbour moving 5 cm a tick, or a car, is not seen to step; the car you drive always is.
const SMOOTH_NPC := 30.0
const SMOOTH_CAR := 60.0
static func smooth(node: Node, on: bool) -> void:
	var mode := Node.PHYSICS_INTERPOLATION_MODE_INHERIT if on else Node.PHYSICS_INTERPOLATION_MODE_OFF
	if node.physics_interpolation_mode != mode:
		node.physics_interpolation_mode = mode
		if on:
			node.reset_physics_interpolation()      # (from where it is now, not a glide from where it was last smoothed)

var medidor                     # the meter in a corner (medidor.gd), made the first time the graphics are set
var npc_hide_d2 := 185.0 * 185.0 # neighbours past this (squared, from you or the camera) hidden and not moved: settings' "gente"
var npc_far_d2 := 55.0 * 55.0    # and past this moved a quarter as often
var probe_far_still := false    # (--perfil --motor: the far neighbours' steps worked out but not taken)
## (the optimisation pass of 3 Dec 2026) a neighbour far off or hidden is looked at only on the ticks it would be moved
## on anyway (one in four), not every tick to find out it is still far; false: as before, for the self-test to compare
var lean_npcs := true
## (the same pass) a neighbour's pieces merged into a mesh or two for each part that moves (chara.gd _merge_pieces);
## false: in pieces, as before, for the self-test to compare
var merge_npcs := true
var prof = null                 # for hunting hitches (selftest --tirones): {part: the most milliseconds it took in one tick since last asked}
var prof_sum = null             # for the meter (medidor.gd): {part: all its milliseconds since last asked}
var _prof_t := 0

## (profiling) the time since the last mark goes down against `part`
func _mark(part: String) -> void:
	if prof == null and prof_sum == null:
		return
	var now := Time.get_ticks_usec()
	var ms := (now - _prof_t) / 1000.0
	if prof != null:
		prof[part] = maxf(float(prof.get(part, 0.0)), ms)
	if prof_sum != null:
		prof_sum[part] = float(prof_sum.get(part, 0.0)) + ms
	_prof_t = now

var _booted := false            # everything is built and the game can run
var _warming := false           # the shaders are being made behind the loading screen (calentar.gd)
var _boot: CanvasLayer          # what is on the screen meanwhile: noughts and crosses with the mayor, on black (raya.gd)
var raya                        # (that game, while it is up)
## A long step of the loading (the people: _setup_places_and_actors) stops now and then for a frame so that the board
## answers (the user, 29 Nov 2026: more moments in the load to play in). Everything but the loading screen is paused
## for that frame: what the step has built so far does not run half made.
const BREATH_MS := 150
var _win_t := 0                 # (ms) the last frame the board had
var _win_max := 0               # (--timing: the longest the board waited, and in which step)
var _win_max_at := ""
var _win_step := ""

func _boot_breath() -> void:
	if _boot == null or Time.get_ticks_msec() - _win_t < BREATH_MS:
		return
	_boot_gap()
	var keep: Array = []                         # (the music, the sounds and the pad's reading go on through that frame:
	for n in [Ambience, Sfx, Controls]:          # no stutter in what plays over the load, no pad step lost)
		keep.append(n.process_mode)
		n.process_mode = Node.PROCESS_MODE_ALWAYS
	var was := get_tree().paused
	get_tree().paused = true
	await get_tree().process_frame
	get_tree().paused = was
	for k in 3:
		[Ambience, Sfx, Controls][k].process_mode = keep[k]
	_win_t = Time.get_ticks_msec()

func _boot_gap() -> void:
	var gap: int = Time.get_ticks_msec() - _win_t
	if _win_t > 0 and gap > _win_max:
		_win_max = gap
		_win_max_at = _win_step
var _boot_menu                  # MenuS shown on _boot when an update is found before loading the town
var _boot_continue := false

## Building the town takes a good many seconds. It is done a piece at a time with a frame drawn between pieces, so
## that the window answers from the first moment and shows the studio's logo instead of freezing white.
func _ready() -> void:
	var timing: bool = OS.get_cmdline_user_args().has("--timing")
	var t_all := Time.get_ticks_msec()
	var warmed: int = preload("res://scripts/texturas.gd").warm()      # (the photographs the last start needed, read on the other cores meanwhile)
	if timing:
		print("boot: %d textures asked for ahead" % warmed)
	_boot = CanvasLayer.new()
	_boot.layer = 60
	_boot.process_mode = Node.PROCESS_MODE_ALWAYS      # (the board goes on while the rest is paused: _boot_breath)
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_boot.add_child(black)
	# (the studio's logo is no longer here: it comes up after, in the intro, all the same -- the user, 17 Nov 2026. In
	# its place, noughts and crosses with the mayor to pass the time: raya.gd)
	raya = RayaS.new()
	_boot.add_child(raya)
	var bar := ProgressBar.new()                 # how far along it is, small, under the logo
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.custom_minimum_size = Vector2(260, 6)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.position = Vector2(-130, -90)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(1, 1, 1, 0.12)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("f2b632")
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", fill)
	_boot.add_child(bar)
	# over the bar, "Loading..." (the user, 15 November 2026: "Cargando" over it, the chores under it), and in the
	# corner the version of the game installed
	var loading := Label.new()
	loading.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	loading.position = Vector2(-300, -122)
	loading.size = Vector2(600, 28)
	loading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loading.add_theme_font_size_override("font_size", 20)
	loading.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	loading.text = Loc.t("loading")
	_boot.add_child(loading)
	var version := Label.new()
	version.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	version.position = Vector2(-220, -40)
	version.size = Vector2(200, 24)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	version.add_theme_font_size_override("font_size", 15)
	version.add_theme_color_override("font_color", Color(1, 1, 1, 0.45))
	version.text = "v" + String(ProjectSettings.get_setting("application/config/version", "?"))
	_boot.add_child(version)
	# under it, what is being done in the meantime: work of the fields of La Mancha, a new one every little while
	var doing := Label.new()
	doing.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	doing.position = Vector2(-300, -76)
	doing.size = Vector2(600, 30)
	doing.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	doing.add_theme_font_size_override("font_size", 18)
	doing.add_theme_color_override("font_color", Color(1, 1, 1, 0.72))
	var chores: Array = (Loc.t("loading_chores") as Array).duplicate()
	chores.shuffle()
	var chore_i := 0
	var chore_t := Time.get_ticks_msec()
	doing.text = String(chores[0])
	_boot.add_child(doing)
	add_child(_boot)
	await get_tree().process_frame
	await get_tree().process_frame
	var testing := OS.get_cmdline_user_args().has("--selftest")
	var is_trailer := OS.get_cmdline_user_args().has("--trailer") or has_node("TrailerDirector")
	actualiza = ActualizaS.new()
	add_child(actualiza)
	actualiza.setup(self)
	# A new install: its language first, on a screen of its own, before anything else is said (the user, 1 Dec 2026:
	# "antes de siquiera detectar la nueva versión, ver si es una instalación nueva y pedir seleccionar idioma")
	if Settings.fresh and not is_trailer and not preparing:
		raya.visible = false
		bar.visible = false
		doing.visible = false
		loading.visible = false
		await _pick_language()
		loading.visible = true
		chores = (Loc.t("loading_chores") as Array).duplicate()
		chores.shuffle()
		doing.text = String(chores[0])
		loading.text = Loc.t("loading")
		raya.visible = true
		bar.visible = true
		doing.visible = true
	if not testing and not is_trailer and not preparing:      # (never while the installer prepares the town: it would ask to install itself)
		raya.visible = false
		bar.visible = false
		doing.visible = false
		loading.text = Loc.t("upd_checking")
		await get_tree().process_frame
		actualiza.check()
		var t_chk := Time.get_ticks_msec()
		while actualiza.state == "asking" and Time.get_ticks_msec() - t_chk < int(ActualizaS.BOOT_WAIT * 1000.0):
			await get_tree().process_frame
		if actualiza.available():
			loading.visible = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			_boot_menu = MenuS.new()
			_boot_menu.builder = _menu_page
			_boot.add_child(_boot_menu)
			actualiza.offered = true
			_boot_continue = false
			_boot_menu.open("update")
			if Touch.on:
				Touch._context_tick()
			while not _boot_continue:
				await get_tree().process_frame
			_boot_menu.queue_free()
			_boot_menu = null
			if Touch.on:
				Touch._context_tick()
		raya.visible = true
		bar.visible = true
		doing.visible = true
		loading.visible = true
		loading.text = Loc.t("loading")
	var steps_todo: Array = [["sky", _setup_sky], ["world", func():
		world = WorldS.new()
		add_child(world)]]
	var worker = WorldS.new()                    # (only to ask it for the list: the steps themselves are the real world's)
	var names: Array = worker.build_steps().map(func(st): return st[0])
	worker.free()
	for k in range(names.size()):
		steps_todo.append([names[k], func(): return world.build_steps()[k][1].call()])
	steps_todo.append_array([["actors", _setup_places_and_actors], ["markers", _setup_markers], ["props", func():
		checkpoint = _start
		props = PropsS.new()
		add_child(props)
		props.setup(self, world)
		for gar in garages:
			props.add_garage(gar)], ["lights", _setup_lights], ["the rest", _boot_rest], ["traffic cars", func(): traffic.prewarm()]])
	# Nothing of the town is drawn while it is being built (the user's phone, 16 Nov 2026: 0.0.11 died on the loading
	# screen). The black loading screen hid it, but every frame the graphics card was still sent the whole town as far
	# as it had got, every piece at its fullest -- small pieces are only kept from far away once it is all up (thin,
	# below) -- and with the streets added since 0.0.10 one such frame took a phone's graphics card so long that its
	# driver gave it up ("Vulkan device was lost") and the game with it. The 3D comes back on once everything is built.
	get_viewport().disable_3d = true
	var done_n := 0
	for st in steps_todo:
		var t0 := Time.get_ticks_msec()
		_win_step = st[0]
		while (await st[1].call()) == true:      # (a step done a slice at a time -- the houses -- says true until it is done:
			_boot_gap()
			await get_tree().process_frame       # a frame between slices, so that the loading screen goes on answering)
			_win_t = Time.get_ticks_msec()
		done_n += 1
		bar.value = 100.0 * done_n / steps_todo.size()
		if Time.get_ticks_msec() - chore_t > 1400:          # (no faster than a line can be read)
			chore_t = Time.get_ticks_msec()
			chore_i = (chore_i + 1) % chores.size()
			doing.text = String(chores[chore_i])
		if done_n == 6 and OS.get_cmdline_user_args().has("--foto-carga"):     # (a picture of it, for whoever is checking)
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://shots/carga.png")
		if timing:                                   # (with what memory it holds by then: a phone runs out where a PC does not)
			print("boot: %-14s %5d ms   memory %5.0f MB   video %5.0f MB%s" % [st[0], Time.get_ticks_msec() - t0,
				Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
				proc_mem()])
		_boot_gap()
		await get_tree().process_frame
		_win_t = Time.get_ticks_msec()
	if timing:
		print("boot: all of it     %5d ms" % (Time.get_ticks_msec() - t_all))
		print("boot: the longest wait for the board %d ms (in %s)" % [_win_max, _win_max_at])
		if OS.get_cmdline_user_args().has("--mundo-huella"):
			world.write_fingerprints(self)
		var obra = load("res://scripts/obra.gd")
		print("boot: the places built by hand gave the physics %d solids in %d ms" % [obra.n_solids, obra.t_solids / 1000])
	var thinned := 0 if OS.get_cmdline_user_args().has("--todo") else Parts.thin(self)      # (--todo: everything drawn from any distance, as it was, to compare)
	if timing:
		print("boot: %d small pieces will not be drawn from far away" % thinned)
	# Apply the player's graphics settings (on phones: Low — no MSAA/SSAO/Glow, 60 m shadows, occluders, scaled 3D,
	# shorter draw distance) BEFORE turning 3D back on, whether CalentarS runs or not. Otherwise, from the 2nd launch
	# onwards, CalentarS is skipped and _settle_pipelines() draws the whole town with desktop defaults (4x MSAA, SSAO,
	# Glow, 140 m 4-split shadows, native resolution, no occluders), crashing Android GPUs at 100 % loading.
	_warming = true
	apply_graphics()
	cam_pos = Vector3(_start["p"].x, 60, _start["p"].y + 80)
	cam.global_position = cam_pos
	cam.look_at(MapData.at(_start["p"], 1.0), Vector3.UP)
	get_viewport().disable_3d = false
	if CalentarS.needed():                       # the first time on this graphics card: its shaders made now, not while playing
		var t_warm := Time.get_ticks_msec()
		var warm = CalentarS.new()
		add_child(warm)
		await warm.run(self, func(line: String): doing.text = line)
		warm.queue_free()
		bar.value = 100.0
		if timing:
			print("boot: shaders made  %5d ms" % (Time.get_ticks_msec() - t_warm))
	_warming = false
	if not Settings.testing and DisplayServer.get_name() != "headless":
		await _settle_pipelines(func(line: String): doing.text = line)
	_booted = true
	_boot.queue_free()
	_boot = null
	raya = null
	_boot_done()

## Since Godot 4.4 the graphics card's pipelines for what is in the scene are made in the background as it comes in, and
## the town comes in all at once at the end of the loading. Waited for here, behind the loading screen, until no more
## are being made (a second without one, half a minute at most): the user, 17 Nov 2026, "la primera vez después de una
## instalación va a tirones, las siguientes veces va algo mejor" -- they were being made in the first minutes of play.
## The next times they come out of the disk cache, and this is over in a second or two.
const PIPELINES := [RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH,
	RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE, RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW,
	RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION]
static func pipelines_made() -> int:
	var n := 0
	for k in PIPELINES:
		n += RenderingServer.get_rendering_info(k)
	return n

func _settle_pipelines(say: Callable) -> void:
	var t0 := Time.get_ticks_msec()
	var last := -1
	var since := Time.get_ticks_msec()
	var shown := false
	while Time.get_ticks_msec() - t0 < 30000:
		await get_tree().process_frame
		var n := pipelines_made()
		if n != last:
			last = n
			since = Time.get_ticks_msec()
		elif Time.get_ticks_msec() - since > 1000:
			break
		if not shown and Time.get_ticks_msec() - t0 > 1500:     # (only if it is taking a while: the first time)
			say.call(Loc.t("loading_warm"))
			shown = true
	if OS.get_cmdline_user_args().has("--timing"):
		print("boot: pipelines     %5d ms (%d made by then)" % [Time.get_ticks_msec() - t0, last])

## The graphics options (settings.gd), put into effect: called when the game is up and each time one of them changes.
func apply_graphics() -> void:
	if not _booted and not _warming:
		return
	var d: Dictionary = Settings.data
	if medidor == null and hud != null:          # (the meter in a corner, Avanzados → Medidor: medidor.gd)
		medidor = preload("res://scripts/medidor.gd").new()
		medidor.G = self
		add_child(medidor)
	var few: bool = int(d.get("gente", 1)) == 0  # (Muy baja: the neighbours a long way off hidden and moved in jumps sooner)
	npc_hide_d2 = (120.0 if few else 185.0) ** 2
	npc_far_d2 = (35.0 if few else 55.0) ** 2
	if Settings.lite:                            # (Matritellus Lite: hidden inside its fog, and in jumps sooner still)
		npc_hide_d2 = 100.0 ** 2
		npc_far_d2 = 30.0 ** 2
	var vp := get_viewport()
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][int(d["aa"])]
	var scale: float = Settings.SCALES[int(d["scale"])] / 100.0
	# full screen: the resolution chosen is what the 3D is drawn at (a phone is always full screen, whatever "window"
	# says: windowed, the 3D went at the screen's own 2800 px and High lost a phone's graphics card, 1 Dec 2026)
	if (int(d["window"]) != 0 or Settings.gamescope() or OS.has_feature("mobile")) and not Settings.testing:
		var tall := maxf(1.0, float(DisplayServer.screen_get_size().y))
		scale *= minf(1.0, float((Settings.RESOLUTIONS[int(d["res"])] as Vector2i).y) / tall)
	var ups: int = mini(int(d["upscale"]), Settings.upscalers() - 1)       # (a phone: bilinear alone)
	var dyn: bool = bool(d["dynres"])
	_base_scale = scale
	if not dyn:
		_dyn_k = 1.0
	vp.scaling_3d_mode = [Viewport.SCALING_3D_MODE_BILINEAR, Viewport.SCALING_3D_MODE_FSR, Viewport.SCALING_3D_MODE_FSR2][ups] \
		if (scale < 0.99 or dyn or ups == 2) else Viewport.SCALING_3D_MODE_BILINEAR       # (FSR 2 also smooths the edges at full size)
	vp.scaling_3d_scale = clampf(scale * _dyn_k, 0.5, 1.0)
	vp.mesh_lod_threshold = 2.5 if bool(d["lod"]) else 0.0      # (0: every mesh at its fullest, however far)
	vp.use_occlusion_culling = bool(d["occlusion"])
	if bool(d["occlusion"]):
		_make_occluders()
	vp.texture_mipmap_bias = [1.5, 0.5, 0.0][int(d["textures"])]
	env.ssao_enabled = bool(d["ssao"])
	env.glow_enabled = bool(d["glow"])
	env.adjustment_brightness = Settings.BRIGHT[clampi(int(d.get("bright", 6)), 0, Settings.BRIGHT.size() - 1)]      # (the screen's own: settings.gd)
	var sh := int(d["shadows"])
	sun.shadow_enabled = sh > 0
	if sh > 0:
		sun.directional_shadow_max_distance = [0.0, 60.0, 100.0, 140.0][sh]
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if sh == 1 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		if sh == 1 and OS.has_feature("mobile"):    # (a phone at Low: one split, 40 m -- the town drawn once more for the
			sun.directional_shadow_max_distance = 40.0       # shadows, not twice to 60 m: they were a third of its frame; 1 Dec 2026)
			sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		RenderingServer.directional_shadow_atlas_set_size([1024, 1024, 2048, 4096][sh], true)
	cam.fov = float(d["fov"])
	var draw: float = Settings.DRAW[int(d["draw"])]
	var near_only: bool = draw > 0.0 and draw < 1.0
	cam.far = 900.0 if near_only else 1600.0
	env.fog_density = 0.0009 if near_only else 0.0003          # (the haze hides where the town stops being drawn)
	env.fog_sky_affect = 0.12
	if sierras != null:
		sierras.visible = not bool(d.get("silent", false))
	if bool(d.get("silent", false)):         # "Modo Silent Hill" (the user, 15 November 2026): for the humblest machines,
		draw = 0.3                           # next to nothing drawn beyond a street or two, and a thick fog all round
		cam.far = 170.0                      # to hide where it stops
		env.fog_density = 0.022
		env.fog_sky_affect = 1.0
	elif Settings.lite:                          # Matritellus Lite (settings.gd lite): the town drawn to 175 m, a fog from
		cam.far = 175.0                          # 90 m that is whole at 170, and the hills away (beyond it all)
		env.fog_mode = Environment.FOG_MODE_DEPTH
		env.fog_depth_begin = 90.0
		env.fog_depth_end = 170.0
		env.fog_depth_curve = 1.0
		env.fog_density = 1.0
		env.fog_sky_affect = 1.0
		if sierras != null:
			sierras.visible = false
	var fx: float = [0.0, 0.4, 1.0][int(d["fx"])]
	var near_k: float = Parts.LOD_NEAR if bool(d["lod"]) else 1.0
	if draw != Parts.draw or fx != Parts.fx or near_k != Parts.detail:
		Parts.draw = draw
		Parts.fx = fx
		Parts.detail = near_k
		Parts.retune(self)
		for n in npcs:
			n.fade_cap = -1.0                    # (their fading far off put back on by the next tick: chara.gd fade_far)
	if traffic != null:
		traffic.max_cars = TrafficS.MAX_CARS if int(d["traffic"]) == 1 else 6      # (light: 6; it was 8 of 14 until 17 Nov 2026)
	# the screen filter (filtros.gd): the 90s console draws the 3D small, LINES rows, with no smoothing of edges
	var fm := clampi(int(d.get("filtro", 0)), 0, 3)
	d["filtro"] = fm
	if filtros == null:
		filtros = FiltrosS.new()
		filtros.G = self
		add_child(filtros)
	filtros.set_mode(fm)
	if FiltrosS.small(fm):
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = clampf(FiltrosS.LINES / maxf(1.0, float(get_window().size.y)), 0.25, 1.0)
		env.fog_density = maxf(env.fog_density, 0.0016)          # (a little closer, as then)
	# the light (luz.gd, the user, 1 Dec 2026): 0 as it always was, 1 more depth for every machine, 2 sun rays and warmer
	# lamps (Media and up; a phone 1 at most). The self-test keeps 0, the pictures it is compared with, unless --luz=N.
	if luz_fx != null:
		var lv: int = clampi(int(d.get("luz", 2)), 0, 2)
		if Settings.testing:
			lv = 0
			for arg in OS.get_cmdline_user_args():
				if arg.begins_with("--luz="):
					lv = clampi(int(arg.substr(6)), 0, 2)
		if OS.has_feature("mobile"):
			lv = mini(lv, 1)
		luz_fx.fog_base = env.fog_density
		luz_fx.silent = bool(d.get("silent", false)) or Settings.lite      # (Lite: its depth fog kept as it is, as the Silent Hill's)
		luz_fx._was_on = true                     # (the fog and the glow set afresh either way)
		luz_fx.set_level(lv)
		_apply_sky()
	if coop_local != null and coop_local.active:
		coop_local.sync_viewport_settings()

## Dynamic resolution (the user, 14 November 2026): once a second, if the frames are falling short of what they
## should be (the cap, or the screen's own rate with vsync, or 60), the 3D is drawn a step smaller; with room to
## spare it goes back up, never past the scale chosen. FSR (or bilinear, if that is what was chosen) brings it up.
var _base_scale := 1.0
var _dyn_k := 1.0                    # how much of the chosen scale is being drawn now
var _dyn_next := 0
var filtros                          # the screen filter (filtros.gd), made by apply_graphics
func _dynres() -> void:
	if not bool(Settings.data["dynres"]) or Settings.testing or FiltrosS.small(int(Settings.data.get("filtro", 0))):
		return
	var now := Time.get_ticks_msec()
	if now < _dyn_next:
		return
	_dyn_next = now + 1000
	var cap: int = Settings.FPS_CAPS[int(Settings.data["fps"])]
	var want: float = float(cap) if cap > 0 else (DisplayServer.screen_get_refresh_rate() if bool(Settings.data["vsync"]) else 60.0)
	want = clampf(want if want > 0.0 else 60.0, 30.0, 144.0)
	var fps := Engine.get_frames_per_second()
	var was := _dyn_k
	if fps < want * 0.9:
		_dyn_k = maxf(0.6, _dyn_k - 0.08)
	elif fps >= want * 0.98:
		_dyn_k = minf(1.0, _dyn_k + 0.04)
	if _dyn_k != was:
		get_viewport().scaling_3d_scale = clampf(_base_scale * _dyn_k, 0.5, 1.0)
		if coop_local != null and coop_local.active:
			coop_local.sync_viewport_settings()

## Occlusion culling (the user, 14 November 2026): the town's walls, each a little inside itself, stand in for what
## hides what -- whatever is behind a row of houses (people, cars, trees, the houses' own pieces) is not drawn.
## Made once, the first time it is switched on.
var occluders: OccluderInstance3D
func _make_occluders() -> void:
	if occluders != null:
		return
	var verts := PackedVector3Array()
	var idx := PackedInt32Array()
	for style in range(MapData.walls.size()):
		var w: Array = MapData.walls[style]
		var wy: Array = MapData.wall_y[style] if style < MapData.wall_y.size() else []
		for i in range(w.size() / 7):
			var o := i * 7
			var a := Vector2(w[o], w[o + 1])
			var b := Vector2(w[o + 2], w[o + 3])
			var h: float = w[o + 4]
			var length := a.distance_to(b)
			if length < 2.5 or h < 2.8:
				continue                             # (a stub, or a wall too low to hide much)
			var along := (b - a) / length
			var inward := Vector2(along.y, -along.x) * -0.15          # (the wall's outside is (dz, -dx): a hand's breadth in from it)
			a += along * 0.25 + inward
			b -= along * 0.25 - inward
			var base: float = wy[i] if i < wy.size() else 0.0
			var foot := maxf(base, maxf(MapData.height(a), MapData.height(b))) + 0.3
			var top := base + h - 0.35
			if top - foot < 1.5:
				continue
			var k := verts.size()
			verts.append_array([Vector3(a.x, foot, a.y), Vector3(b.x, foot, b.y), Vector3(b.x, top, b.y), Vector3(a.x, top, a.y)])
			idx.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
	var shape := ArrayOccluder3D.new()
	shape.set_arrays(verts, idx)
	occluders = OccluderInstance3D.new()
	occluders.occluder = shape
	add_child(occluders)

func _boot_rest() -> void:
	police = PoliceS.new()
	add_child(police)
	police.setup(self)
	traffic = TrafficS.new()
	add_child(traffic)
	traffic.setup(self)
	tow = TowS.new()
	add_child(tow)
	tow.setup(self)
	folk = FolkS.new()
	folk.setup(self)
	boxing = BoxingS.new()
	add_child(boxing)
	boxing.setup(self)
	comida = ComidaS.new()
	add_child(comida)
	comida.setup(self)
	hud = HudS.new()
	add_child(hud)
	hud.play_ui.visible = false
	set_time(9.0)
	menu = MenuS.new()
	hud.root.add_child(menu)
	coop_mgr = CoopNetS.new()
	add_child(coop_mgr)
	coop_mgr.setup(self)
	coop_local = CoopLocalS.new()
	add_child(coop_local)
	coop_local.setup(self)
	coop_ui = CoopUiS.new()
	hud.root.add_child(coop_ui)
	coop_ui.setup(self)
	coop_lobby = CoopLobbyS.new()
	hud.root.add_child(coop_lobby)
	coop_lobby.setup(self)
	inventario = InventarioS.new()
	hud.root.add_child(inventario)
	inventario.setup(self)
	Controls.device_changed.connect(_on_device)
	hud.creator_pick.connect(func(what: String):
		if phase == "creator":
			_creator_input(what)
		elif phase == "armario":
			_armario_input(what))
	menu.builder = _menu_page

func _boot_done() -> void:
	preload("res://scripts/texturas.gd").remember()          # (which photographs this start needed: the next one reads them ahead)
	if preparing:                                # the installer's run: the town built once, its caches written, and away
		print("preparar: houses' cache %s, %d MB" % [world.lotes.cache_state, int(world.lotes.cache_bytes / 1048576)])
		get_tree().quit(0 if not String(world.lotes.cache_state).begins_with("broken") else 2)
		return
	MapData.built_refresh()                      # (what hand-built places lay near the ground, for the cars on the earth: behind the loading screen)
	apply_graphics()
	_boot_stats = stats.duplicate(true)          # (what the town's building left in them: _leave_game puts it back)
	_boot_unlocked = unlocked.duplicate(true)
	var testing := OS.get_cmdline_user_args().has("--selftest")
	cam_pos = Vector3(_start["p"].x, 60, _start["p"].y + 80)
	if not testing and (OS.get_cmdline_user_args().has("--trailer") or has_node("TrailerDirector")):
		save_prefix = "user://selftest_save_"
		phase = "trailer"
		menu.close()
		if not has_node("TrailerDirector"):
			add_child(load("res://scripts/trailer.gd").new())
		return
	if testing:
		save_prefix = "user://selftest_save_"         # never touch the real saves
		if coop_mgr != null:
			coop_mgr.ephemeral_profile = true
		phase = "title"
		menu.open("main")
		add_child(load("res://scripts/selftest.gd").new())
		return
	if FileAccess.file_exists("user://matritellus_save.json") and not FileAccess.file_exists(_slot_path(0)):
		DirAccess.copy_absolute("user://matritellus_save.json", _slot_path(0))      # a save from before there were slots
	if Settings.intro_seen:
		_after_intro()
	else:                        # the studio logo first, then the title
		phase = "intro"
		var intro = IntroS.new()
		intro.finished.connect(_after_intro)
		add_child(intro)

## the logo has faded to black: fade up on the town with the camera gliding in, then a flash and the menu
## After the loading screen, calmly (the user, 14 November 2026; the menu used to be in your face in an instant): the
## town from the air out of the black; the name fading in, in a joined-up hand; a few seconds on, at the foot of the
## screen, "press any button"; pressed, the name fades out, and only then the main menu fades in.
const TITLE_NAME_AT := 0.6                   # seconds after the town is there, the name begins to come in
const TITLE_PRESS_AT := 2.6                  # seconds after that, the line at the foot
var _title_seq_tw: Tween = null

func _cancel_title_seq(reset_hud := true) -> void:
	if _title_seq_tw != null:
		_title_seq_tw.kill()
		_title_seq_tw = null
	if reset_hud and hud != null:
		hud.title_reset()

func _after_intro() -> void:
	Settings.intro_seen = true
	_cancel_title_seq(true)
	phase = "title_in"
	_title_pan = 0.0
	hud.fade.modulate.a = 1.0
	var tw := create_tween()
	_title_seq_tw = tw
	tw.tween_property(hud.fade, "modulate:a", 0.0, 1.5)
	tw.tween_interval(TITLE_NAME_AT)
	tw.tween_callback(func():
		if phase != "title_in":
			return
		hud.title_name_in())
	tw.tween_interval(TITLE_PRESS_AT)
	tw.tween_callback(func():
		if phase != "title_in":
			return
		phase = "press"
		_input_lock = 0.2
		hud.title_press_in(Touch.on))

## any button pressed over the name: it goes, and the menu comes
func _title_go() -> void:
	_cancel_title_seq(false)
	phase = "title_out"
	Sfx.beep(196.0, 0.5, 1, -12.0)
	hud.title_out()
	var tw := create_tween()
	tw.tween_interval(0.7)
	tw.tween_callback(func():
		phase = "title"
		_input_lock = 0.35
		menu.open(_first_page())
		menu.modulate.a = 0.0
		create_tween().tween_property(menu, "modulate:a", 1.0, 0.6))

## the page the menu opens on: the main one, or, the first time, the word that a newer version is out
func _first_page() -> String:
	if actualiza != null and actualiza.available() and not actualiza.offered:
		actualiza.offered = true
		return "update"
	return "main"

## the active menu: the pre-boot update gate on _boot if open, otherwise the normal main/pause menu
## The language picker of a new install (_boot): the three, each in its own words, the system's own chosen to start
## with (Spanish for the languages of Spain). Settings saved on choosing, so it is never asked again.
var lang_picked := ""            # (the self-test: what was chosen, and from what)
var lang_offer: Array = []
func _pick_language() -> void:
	Loc.cjk_glyphs()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var os_lang := OS.get_locale_language()
	var first: String = "es" if os_lang in ["es", "ca", "gl", "eu", "ast"] else ("ja" if os_lang == "ja" else "en")
	_boot_menu = MenuS.new()
	_boot_menu.builder = _menu_page
	_boot.add_child(_boot_menu)
	_boot_continue = false
	_boot_menu.open("lang_pick")
	_boot_menu.sel = Loc.LANGS.find(first)
	_boot_menu.rebuild()
	if Touch.on:
		Touch._context_tick()
	if Settings.testing:                         # (the self-test: a look, then English chosen as a player would)
		for k in range(8):
			await get_tree().process_frame
		if DisplayServer.get_name() != "headless":      # (no frame is drawn there to take)
			await RenderingServer.frame_post_draw
			var dir := ProjectSettings.globalize_path("res://../logs")
			get_viewport().get_texture().get_image().save_png(dir + "/idioma_eleccion.png")
		lang_offer = [first, _boot_menu.sel, _boot_menu._items.map(func(it): return String(it.get("text", "")))]
		_boot_menu._items[1]["do"].call()
	while not _boot_continue:
		await get_tree().process_frame
	_boot_menu.queue_free()
	_boot_menu = null
	if Touch.on:
		Touch._context_tick()

func _lang_chosen(to: String) -> void:
	lang_picked = to
	Settings.fresh = false                       # (before it is saved: so it is never asked again)
	_set_lang(to)
	_boot_continue = true

func _active_menu():
	return _boot_menu if (_boot_menu != null and is_instance_valid(_boot_menu)) else menu

## GitHub has answered that a newer version is out (actualiza.gd): said at once if you are at the main menu
func update_found() -> void:
	if _booted and phase == "title" and menu.visible and menu.page == "main":
		menu.open(_first_page())

func update_changed() -> void:
	var m = _active_menu()
	if m != null and m.visible and m.page in ["update", "update_dl", "main"]:
		if m.page == "update_dl" and actualiza != null and actualiza.dl_state in ["ready", "error"]:
			m.open("update_dl")
		else:
			m.rebuild()

func update_progress() -> void:
	if actualiza == null:
		return
	var m = _active_menu()
	if m != null and m.visible and m.page == "update_dl":
		m.set_progress(actualiza.progress_ratio(), actualiza.progress_text())

func _update_go() -> void:
	actualiza.go()
	_active_menu().open("update_go")

func _update_now() -> void:
	actualiza.start_download()
	_active_menu().open("update_dl")

func _update_dismiss() -> void:
	if _boot_menu != null:
		_boot_continue = true
	else:
		menu.open("main")

func _update_cancel() -> void:
	actualiza.cancel_download()
	_active_menu().open("update")

func _update_install() -> void:
	actualiza.apply_and_restart()

# ================= setup =================
func _setup_sky() -> void:
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.ground_bottom_color = Color(0.55, 0.47, 0.33)
	sky_mat.energy_multiplier = 1.12
	sky_mat.sky_curve = 0.1                 # the deep blue comes further down towards the roofs
	sky_fx = SkyS.new()
	add_child(sky_fx)
	sky_fx.setup(self)
	sierras = SierrasS.new()
	add_child(sierras)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.fog_enabled = true
	env.fog_density = 0.0003
	env.fog_sky_affect = 0.12             # (left at 1 the haze paints the whole sky the colour of the horizon)
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.8                 # room above white: lit walls and white vans keep their shading
	env.ssao_enabled = true                 # soft contact shadows in corners, under eaves, around feet
	env.ssao_radius = 1.6
	env.ssao_intensity = 1.8
	env.glow_enabled = true
	env.glow_intensity = 0.22           # gentle: white vans should not glow like saints
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.35
	env.adjustment_enabled = true           # a touch more colour, like a storybook
	env.adjustment_saturation = 1.18
	env.adjustment_contrast = 1.04
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 140.0
	sun.light_cull_mask = 0xFFFFF & ~(1 << 10)        # render layer 11 is indoors (the shop set): no sun in there
	sun.shadow_blur = 1.6
	add_child(sun)
	cam = Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.3
	cam.far = 1600.0
	add_child(cam)
	cam.make_current()
	# a thin dark outline around everything, drawn from the depth and normal buffers
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	quad.flip_faces = true
	var osh := Shader.new()
	# (Forward+ only: a phone's renderer has no normal buffer, and the shader failed there and drew nothing -- not
	# even made there since 1 Dec 2026, Sistemas, so it costs no compile at boot nor a full-screen pass)
	var inked := RenderingServer.get_current_rendering_method() == "forward_plus"
	if inked:
		osh.code = OUTLINE_SHADER
	var omat := ShaderMaterial.new()
	omat.shader = osh
	outline = MeshInstance3D.new()
	outline.mesh = quad
	outline.material_override = omat
	outline.extra_cull_margin = 16384.0
	outline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	outline.visible = inked
	cam.add_child(outline)
	luz_fx = LuzS.new()
	add_child(luz_fx)
	luz_fx.setup(self)

func apply_moment(m: String, _instant := true) -> void:
	set_time(CLOCK_HOURS[m])

## put the clock at this hour and light the town accordingly
func set_time(hours: float) -> void:
	clock = fposmod(hours, 24.0)
	_apply_sky()

static func moment_of(h: float) -> String:
	if h < 6.5 or h >= 21.5:
		return "night"
	if h < 12.0:
		return "morning"
	if h < 15.5:
		return "noon"
	if h < 19.5:
		return "afternoon"
	return "evening"

func _apply_sky() -> void:
	var k := 0
	while k < SKY.size() - 2 and clock >= SKY[k + 1][0]:
		k += 1
	var a: Array = SKY[k]
	var b: Array = SKY[k + 1]
	var t := clampf((clock - a[0]) / maxf(0.001, b[0] - a[0]), 0.0, 1.0)
	var top: Color = (a[3] as Color).lerp(b[3], t)
	var hor: Color = (a[4] as Color).lerp(b[4], t)
	if clock >= SUNRISE and clock <= SUNSET:
		var d := (clock - SUNRISE) / (SUNSET - SUNRISE)
		# Up in the east, over the south at midday, down in the west. (The light shines down the lamp's -z; the map's x is
		# east and its z south. It was lerpf(-100, 100): the sun came up in the west and set in the east -- found by the
		# Petril session against the convent's photos, the user, 14 November 2026.)
		sun.rotation_degrees = Vector3(-maxf(3.0, 72.0 * sin(d * PI)), lerpf(100.0, -100.0, d), 0.0)
	else:
		sun.rotation_degrees = Vector3(-48.0, 150.0, 0.0)              # the moon
	sun.light_color = (a[1] as Color).lerp(b[1], t)
	sun.light_energy = lerpf(a[2], b[2], t)
	sky_mat.sky_top_color = top
	sky_mat.sky_horizon_color = hor
	sky_mat.ground_horizon_color = hor
	# shade takes its colour from the sky; by day much of it is the white of the town's own walls bouncing back, so
	# white render in the shade still reads white (the user's rule), while the night stays blue
	var day := smoothstep(SUNRISE - 0.3, SUNRISE + 1.2, clock) * (1.0 - smoothstep(SUNSET - 1.2, SUNSET + 0.3, clock))
	env.ambient_light_color = hor.lerp(top, 0.25).lerp(Color.WHITE, lerpf(0.35, 0.72, day))
	env.ambient_light_energy = lerpf(a[5], b[5], t)
	env.fog_light_color = hor
	if luz_fx != null:                           # level 1-2: their own palette, shade in two tones, haze (luz.gd); 0 and indoors: as above
		var th: Array = luz_fx.apply(clock, day)
		if th.size() == 2:
			top = th[0]
			hor = th[1]
	world.set_clock(clock)
	moment = moment_of(clock)
	# overhead: clouds change colour, the moon and the stars come out; down here the lamps come on
	sky_fx.update(clock, top, hor)
	sierras.paint(top, hor, sky_fx.night)
	var dark: float = sky_fx.night
	if clock < SUNRISE or clock > SUNSET:        # the night light comes from wherever the moon is
		var from: Vector3 = sky_fx.moon_dir()
		if from != Vector3.ZERO:
			from.y = maxf(from.y, 0.42)
			sun.global_basis = Basis.looking_at(-from.normalized(), Vector3.UP)
	# most windows are lit in the evening; by the small hours only the odd one
	var awake := 0.62 if clock > 12.0 else lerpf(0.12, 0.3, smoothstep(5.0, 6.5, clock))
	if clock > 23.0:
		awake = lerpf(0.62, 0.2, (clock - 23.0))
	world.set_night(smoothstep(0.1, 0.6, dark), awake)
	if lights != null:
		lights.set_night(dark)
		_car_lights(dark > 0.2)

## headlights: whoever is driving has them on after dark, and throws light on the road; parked cars are dark
func _car_lights(on: bool) -> void:
	for c in cars:
		c.set_lights(on and c == in_car, true)
	for e in traffic.list:
		e["car"].set_lights(on, true)
	for e in police.cops:
		e["car"].set_lights(on, true)

## the lamps of the town, and a light for every place that stays open: shops, the garage, the terrazas
func _setup_lights() -> void:
	lights = LightsS.new()
	add_child(lights)
	lights.setup(self)
	if luz_fx != null:
		lights.set_level(luz_fx.level)
	for p in world.lamp_spots:
		lights.add_lamp(p)
	for e in world.lamp_bodies:                  # (the ones that can be knocked down: dark while they are, world.gd)
		var lb: RigidBody3D = e["body"]
		if props != null:
			props.adopt(lb, Vector2(lb.global_position.x, lb.global_position.z), "farola", float(e.get("rad", 0.45)), float(e.get("heat", 5.0)))
		lights.add_lamp(e["at"], lb, e.get("glass", []))
	var front := func(at: Vector2, tall: float) -> Vector3:
		return MapData.at(at, tall)
	lights.add_shop(front.call(vip.out_spawn, 2.4), Color(0.85, 0.92, 1.0), 12.0, 2.4)          # V.I.P.: cold shop-window light
	lights.add_shop(front.call(places["henry"]["p"].lerp(named["henry"].p, 0.6), 2.6), Color(1.0, 0.82, 0.5), 12.0, 2.6)
	for lp in kebab.lamps:
		lights.add_shop(lp, Color(1.0, 0.8, 0.5), 9.0, 1.8)
	for gar in garages:
		lights.add_shop(front.call(gar.mouth + gar.out * 3.5, gar.door_h), Color(0.95, 0.97, 1.0), 16.0, 2.4)
	lights.add_shop(front.call(MapData.coop_point(float(MapData.coop.get("gate", 114.0)), 13.0), 4.5), Color(1.0, 0.9, 0.7), 20.0, 2.6)
	lights.add_shop(front.call(places["kiosk"]["p"], 3.0), Color(1.0, 0.8, 0.5), 14.0, 2.2)
	for t in props.terrazas:                     # the bars: strings of bulbs over the tables
		lights.add_shop(front.call(t["p"], 2.8), Color(1.0, 0.76, 0.42), 11.0, 2.3)

## time goes by: two minutes an hour
func _advance_clock(dt: float) -> void:
	if coop and coop_mgr != null and int(coop_mgr.cfg.get("clock_speed", 1)) == 0:
		_sky_t -= dt
		if _sky_t <= 0.0:
			_sky_t = 0.25
			_apply_sky()
			hud.obj_tag.text = _tag()
		return
	if saffron_day >= 0 and day_n != saffron_day:
		_spread_saffron()                        # (a new day: the streets' saffron somewhere else)
	clock += dt * 24.0 / DAY_SECONDS
	if clock >= 24.0:
		clock -= 24.0
		weekday = (weekday + 1) % 7
		day_n += 1
		if kebab != null:
			kebab.seat_day(day_n)             # (another table has people at it today)
	_sky_t -= dt
	if _sky_t <= 0.0:
		_sky_t = 0.25
		_apply_sky()
		hud.obj_tag.text = _tag()

func _perp(u: Vector2) -> Vector2:
	return Vector2(-u.y, u.x)

## a parked car's make, in the town's mix: the village runs on Pandas, Z15s and tractors
static func _park_make() -> String:
	var roll := randf()
	if roll >= 0.22 and roll < 0.36:
		return "cuatrolatas"
	if roll >= 0.36 and roll < 0.63:
		return "z15"
	if roll >= 0.63 and roll < 0.77:
		return "tractor"
	if roll >= 0.77 and roll < 0.84:
		return "yondir"
	if roll >= 0.84 and roll < 0.89:
		return "tunero"
	if roll >= 0.89 and roll < 0.96:
		return "edison"
	if roll >= 0.96:
		return "julietta"
	return "panda"

## Parked cars where you are (the user, 5 Dec 2026: "tuve que hacer la misión casi entera andando porque no encontré
## ningún coche aparcado"): those of the load were all there would ever be, and every one taken or towed was gone for
## good. With fewer than PARK_NEAR within PARK_R of you, one more is parked out of sight 70-150 m off; past
## PARK_EXTRA_MAX of these, the furthest one nobody sees is taken away for it.
const PARK_NEAR := 6
const PARK_R := 160.0
const PARK_EXTRA_MAX := 24
var _park_t := 4.0
var _park_extra: Array = []
func _park_topup(pp: Vector2) -> void:
	if indoors or not (phase == "play" or phase == "free") or cine_lock or coop:      # (co-op: the cars are shared as they were made)
		return
	var near := 0
	for c in cars:
		if is_instance_valid(c) and c != in_car and c.p.distance_squared_to(pp) < PARK_R * PARK_R:
			near += 1
			if near >= PARK_NEAR:
				return
	_park_extra = _park_extra.filter(func(c): return is_instance_valid(c) and cars.has(c))
	if _park_extra.size() >= PARK_EXTRA_MAX:
		var old = null
		var od := 300.0 * 300.0
		for c in _park_extra:
			var d2: float = c.p.distance_squared_to(pp)
			if c != in_car and not c.running and d2 > od and not sees(c.p):
				od = d2
				old = c
		if old == null:
			return
		cars.erase(old)
		_park_extra.erase(old)
		old.queue_free()
	for k in range(6):
		var ang := randf() * TAU
		var r := MapData.nearest_road(pp + Vector2(cos(ang), sin(ang)) * randf_range(70.0, 150.0))
		if r.is_empty() or not MapData.drivable(r["seg"]):
			continue
		var at: Vector2 = r["p"]
		if at.distance_to(pp) < 60.0 or sees(at) or at.distance_to(PuenteS.AT) < 50.0:
			continue
		if cars.any(func(c): return is_instance_valid(c) and c.p.distance_to(at) < 9.0):
			continue
		if MapData.garages.any(func(d): return Vector2(d["m"][0], d["m"][1]).distance_to(at) < 20.0):
			continue
		if world.sin_muebles.any(func(q): return q is Rect2 and (q as Rect2).has_point(at)):
			continue
		var nc = _park_near(at, 0.0, _park_make(), 0)
		if nc != null:
			if sees(nc.p):                       # (it ended up in view after all: not out of thin air)
				cars.erase(nc)
				nc.queue_free()
				continue
			_park_extra.append(nc)
			return

func _park_near(pos: Vector2, shift: float, kind: String, hex: int):
	var r := MapData.nearest_road(pos)
	var u: Vector2 = r["u"]
	var flip := 1.0 if randf() < 0.5 else -1.0
	var side: float = minf(r["seg"].hw - 1.25, maxf(0.0, MapData.side_room(r) - 1.7))     # tuck in against the kerb, if the street has room
	# Where the room was measured is not where the car ends up: `shift` metres on, the street may have narrowed, or
	# bent away altogether (past the end of this stretch there may be the house on the corner). A car is never left
	# standing in a wall -- the physics would throw it out on to its side. If it does not fit there it is tried
	# against the other kerb, nearer the middle, in the middle; then the same the other way along the street, and at
	# the spot itself.
	var half: float = float(CarS.SPECS[kind]["wid"]) / 2.0 + 0.2
	var reach: float = float(CarS.SPECS[kind]["len"]) * 0.42
	var fits := func(at: Vector2) -> bool:
		for k in [-1.0, 0.0, 1.0]:
			if MapData.room_at(at + u * reach * k) < half:
				return false
		return true
	var spot: Vector2 = r["p"] + u * shift + _perp(u) * side * flip
	if not fits.call(spot):
		var found := false
		for along in [shift, -shift, 0.0]:
			for other in [side * flip, -side * flip, side * flip * 0.5, -side * flip * 0.5, 0.0]:
				var alt: Vector2 = r["p"] + u * float(along) + _perp(u) * float(other)
				if not found and fits.call(alt):
					spot = alt
					found = true
		if not found:
			spot = r["p"]
	var c = CarS.new()
	add_child(c)
	c.setup(kind, hex, spot, atan2(u.x, u.y) + (0.0 if flip > 0.0 else PI))
	c.park()
	cars.append(c)
	return c

## the standard kinds of anonymous neighbour: index into Loc "generic_names" -> voice profile
const NEIGHBOURS_LITE := 48     # (Matritellus Lite: half of them; settings.gd lite)
const NEIGHBOURS := 96          # anonymous neighbours in all; the ones out walking keep turning up wherever you are
const NEIGHBOUR_VOICES := ["adult_m", "adult_m", "old_m", "old_f", "adult_m", "old_m", "adult_f", "adult_f", "old_f", "kid"]
## Weighted street mix (indices into NEIGHBOUR_VOICES, 24 slots dividing 96 evenly): 50 % elderly (25 % old_m, 25 % old_f),
## 25 % adult_m, 16.7 % adult_f, 8.3 % kid (the user, 26 Nov 2026: more elderly folks in town).
const NEIGHBOUR_MIX := [0, 1, 2, 2, 3, 3, 4, 5, 6, 7, 8, 9, 0, 1, 2, 3, 4, 5, 5, 6, 7, 8, 8, 9]

## Picks the next stretch of pavement for a strolling neighbour: on to a neighbouring junction along one side of
## the street. They cut the corner 4-5 m short of each junction, which is where the zebra crossings are painted,
## and now and then they simply cross over.
func _walker_plan(n) -> void:
	var a: int = n.wb if n.wb >= 0 else MapData.nearest_node(n.p)
	var opts := MapData.neighbours(a)
	if not n.beat.is_empty():                    # one who keeps to a street: on along it, and back at its ends
		if not n.beat.has(a):                    # (knocked off it: back to the nearest point of it)
			var near_b := -1
			for i in n.beat:
				if near_b < 0 or MapData.nodes[i].distance_to(n.p) < MapData.nodes[near_b].distance_to(n.p):
					near_b = i
			n.wa = -1
			n.wb = near_b
			n.wpts = [MapData.nodes[near_b]]
			n.wi = 0
			return
		opts = opts.filter(func(o): return n.beat.has(o))
	if a < 0 or opts.is_empty():
		n.walker = false
		return
	var b: int = opts.pick_random()
	if opts.size() > 1:
		while b == n.wa:
			b = opts.pick_random()
	if randf() < 0.07:
		n.wside = -n.wside
	n.wa = a
	n.wb = b
	var s = MapData.seg_between(a, b)
	var from: Vector2 = MapData.nodes[a]
	var to: Vector2 = MapData.nodes[b]
	var d := to - from
	var length := maxf(d.length(), 0.01)
	var u := d / length
	var room: float = minf(float(MapData.clr[a]), float(MapData.clr[b]))
	var off: float = clampf(MapData.fitted_hw(s) + 0.9, 0.9, maxf(0.9, room - 0.55)) * n.wside
	var inset := minf(4.6, length * 0.3)
	n.wpts = MapData.walk_line(from, to, off, inset)     # (round a terrace on the street: MapData.sin_paso)
	n.wi = 0

## a look that matches a standard voice: grey hair for the old, buns and long hair for the women, small for kids
func _neighbour_look(voice: String) -> Dictionary:
	var shirts := [0xd9643a, 0x3b5fa8, 0x7fb069, 0xe6c229, 0xef8fa9, 0x2a9d8f, 0x9d4edd, 0xf4f1e8, 0xef7f1a, 0x8a6a48, 0x8d99ae, 0x26262b, 0xb23a3a, 0x4f7d8f]
	# (the user, 23 Nov 2026: dark or black skin, one in twenty; 26 Nov 2026: less ultra-pale skin 0xfbd7b5 -> ~10.6 %)
	var skin: int = ([0xc98e5f, 0x8d5a3b, 0x5e3a26] if randf() < 0.05 else [0xf6c9a0, 0xf6c9a0, 0xf6c9a0, 0xe9b58c, 0xe9b58c, 0xe9b58c, 0xd49a6a, 0xd49a6a, 0xfbd7b5]).pick_random()
	var o := {"shirt": shirts.pick_random(), "skin": skin, "hat_color": shirts.pick_random()}
	var old := voice.begins_with("old")
	o["hair"] = [0xd9d9de, 0xe8e8ea, 0xb9b3a8, 0xb4b4ba, 0x9a9aa0, 0x7d7d84].pick_random() if old else [0x2a1c14, 0x2a1c14, 0x5a3a22, 0x5a3a22, 0xb5651d, 0x111111, 0xd9a441, 0xb5451b].pick_random()
	o["build"] = [0.86, 0.94, 1.0, 1.0, 1.08, 1.2].pick_random()
	o["scale"] = randf_range(0.93, 1.06)
	o["eyes"] = ([0, 1, 4, 5, 7] if voice == "kid" else ([0, 0, 1, 3, 5, 7] if voice == "adult_f" else ([0, 0, 2, 5, 6] if voice == "old_f" else ([0, 0, 2, 2, 6, 8] if voice == "old_m" else [0, 0, 0, 2, 3, 4, 6, 8])))).pick_random()
	o["eye_color"] = [0x2a1c14, 0x2a1c14, 0x111111, 0x2f6bb5, 0x3f7d4a, 0xb9812e, 0x7d8a96].pick_random()
	if voice == "adult_f" and randf() < 0.55:
		o["lashes"] = [1, 1, 2, 3].pick_random()
	elif voice == "old_f" and randf() < 0.25:
		o["lashes"] = 1
	o["kerchief"] = Creator.KERCHIEFS.pick_random()
	if randf() < (0.5 if old else 0.22):
		if voice == "old_f":
			o["glasses"] = [1, 1, 2, 4, 8].pick_random()
		elif voice == "old_m":
			o["glasses"] = [1, 1, 2, 2, 4, 7].pick_random()
		elif voice == "adult_f":
			o["glasses"] = [1, 2, 5, 5, 6, 7, 8].pick_random()
		else:
			o["glasses"] = [1, 2, 2, 5, 5, 6, 7].pick_random()
	match voice:
		"kid":                                   # a zagal or a zagala, half and half (the user, 2 Dec 2026: "No es lo mismo un zagal que una zagala"): "nina" in the look, for the name (generic_name)
			o["scale"] = randf_range(0.6, 0.74)
			o["nina"] = randf() < 0.5
			if o["nina"]:                        # long hair, a ponytail, pigtails, a bob, plaits, buns (chara.gd: 2, 5, 7, 9, 12; 16 two buns, 21 high ponytail, 22 long plait, 24 bob, 25 low pigtails)
				o["hat"] = ["", "", "", "", "diadema"].pick_random()
				o["hair_style"] = [2, 5, 5, 7, 7, 9, 12, 16, 21, 22, 24, 25].pick_random()
			else:
				o["hat"] = ["", "", "", "cap", "beisbol", "beisbol_atras"].pick_random()
				o["hair_style"] = [0, 0, 3, 6, 11, 36, 36, 37, 38, 38, 39, 39, 41, 42, 42, 43, 44, 45].pick_random()
			o["top"] = [0, 19, 4, 4, 5, 12, 18].pick_random()
			o["shoe_type"] = [0, 0, 5, 5].pick_random()
			o["shoes"] = [0x1b1b1f, 0xf8f8f8, 0xb23a3a, 0x3b5fa8, 0x3f7d4a].pick_random()
			o["brows"] = [0, 3].pick_random()
		"adult_f":
			o["hair_style"] = [2, 2, 1, 5, 5, 9, 9, 11, 12, 4, 7, 39, 42, 44].pick_random()
			o["top"] = [0, 0, 1, 3, 4, 8, 12, 16, 19, 22, 22].pick_random()
			o["hat"] = ["", "", "", "", "straw", "pamela", "diadema"].pick_random()
			o["shoe_type"] = [0, 2, 5, 8, 9, 9, 12].pick_random()
			o["shoes"] = [0x4a3424, 0x1b1b1f, 0xf8f8f8, 0xb23a3a, 0xef8fa9].pick_random()
			o["brows"] = 0
			if randf() < 0.65:
				o["earrings"] = [1, 2, 2, 4, 5, 6, 7].pick_random()
			if randf() < 0.4:
				o["pendant"] = [1, 2, 4, 5, 5].pick_random()
			if randf() < 0.08:
				o["hair"] = [0x3b6fd9, 0xe86aa6].pick_random()
		"old_f":
			o["hair_style"] = [1, 1, 9, 9, 11, 0].pick_random()
			o["scale"] = randf_range(0.86, 0.96)
			o["top"] = [7, 7, 7, 16, 16, 1, 0].pick_random()
			o["shoe_type"] = [2, 9, 9, 11, 13].pick_random()
			o["shoes"] = [0x1b1b1f, 0x4a3424, 0x4a3424].pick_random()
			o["brows"] = 0
			if randf() < 0.28:                            # traditional Manchego headscarf reserved for elderly women NPCs
				o["hat"] = "panoleta"
				o["hat_color"] = [0xf2efe6, 0x1b1b1f, 0x2c4a7a].pick_random()      # (the user, 23 Nov 2026: white, black or blue)
			if randf() < 0.75:
				o["earrings"] = [1, 5, 5].pick_random()
			if randf() < 0.55:
				o["pendant"] = [2, 3, 3, 4, 9].pick_random()
			# La Pili's pieces, now and then (the user, 25 Nov 2026: "Sí, alguna"): the mop of curls;
			# a cardigan over a dress with a print (random canas removed from NPC pool: the user, 26 Nov 2026)
			if randf() < 0.14:
				o["hair_style"] = Chara.MATA
			if randf() < 0.16:
				o["top"] = Chara.REBECA_VESTIDO
				o["shirt2"] = [0x2b3352, 0x2b3352, 0x1b1b1f, 0x3a2a40, 0x24402e].pick_random()
				o["estampado"] = [1, 1, 2, 0].pick_random()
		"old_m":
			o["hat"] = ["beret", "beret", "parpusa", "straw", "", "cap"].pick_random()
			o["hair_style"] = [0, 10, 10, 3, 37, 40, 40, 43, 44].pick_random()
			o["face"] = [0, 1, 1, 2, 4, 4, 5, 6, 7].pick_random()
			o["brows"] = 1
			o["top"] = [1, 1, 3, 6, 6, 13, 15, 0].pick_random()
			o["shoe_type"] = [1, 2, 6, 13, 13].pick_random()
			o["shoes"] = [0x4a3424, 0x1b1b1f].pick_random()
			if randf() < 0.2:
				o["pendant"] = [2, 3, 9].pick_random()
			if randf() < 0.22:                           # grey temples / grey fade with dark top hair (like Don Luis: 26 Nov 2026)
				o["hair"] = [0x2a1c14, 0x3a2a22, 0x5a3a22].pick_random()
				o["canas"] = 4
		_:
			o["hat"] = ["", "", "", "cap", "cap", "beisbol", "straw"].pick_random()
			o["hair_style"] = [0, 0, 3, 3, 8, 8, 4, 6, 5, 10, 11, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45].pick_random()
			o["face"] = [0, 0, 0, 1, 2, 3, 5, 5, 7, 8].pick_random()
			o["brows"] = [0, 1, 1, 2].pick_random()
			o["top"] = [0, 0, 1, 2, 3, 4, 5, 12, 14, 18, 23].pick_random()
			o["shoe_type"] = [0, 1, 5, 5, 6, 10, 13].pick_random()
			o["shoes"] = [0x4a3424, 0x1b1b1f, 0xf8f8f8, 0x3b5fa8].pick_random()
			if randf() < 0.12:
				o["earrings"] = [3, 3, 8, 9].pick_random()
			if randf() < 0.28:
				o["pendant"] = [1, 1, 3, 5, 5].pick_random()
			if randf() < 0.07:
				o["hair"] = null
			elif randf() < 0.10:                         # occasional mature man with grey temples / grey fade
				o["canas"] = 4
	if o.get("hat", "") == "cap" and randf() < 0.55:     # the cap the bank gives away: half the province has one
		o["hat_color"] = 0x1f8a55
		o["emblem"] = 0xf2c230
	if voice != "kid" and randf() < 0.05:                # 5 % of non-kid neighbours carry a lit cigarette
		o["smoke"] = true
	# the toquilla and the mandil (the user, 25 Nov 2026: "Para las ancianas habría que añadir de ropa posible una
	# toquilla (negra para el cementerio, de colores fuera) y para todas las mujeres no niñas un posible mandil"): a
	# coloured shawl on some of the old women, a gingham apron on some women, more of the old ones (chara.gd _layers)
	if voice == "old_f" and randf() < 0.18:
		o["toquilla"] = [0x6a2433, 0x4a3a5e, 0x2b3352, 0x7a7d80, 0xe6dfcf, 0xb08a4a, 0x8a5a3a, 0x3f5e45].pick_random()
	if randf() < float({"old_f": 0.22, "adult_f": 0.08}.get(voice, 0.0)):
		o["mandil"] = [0x2f5fb8, 0x2f5fb8, 0xd23b3b, 0xe87aa8, 0x2f9a4a, 0x26262b, 0x6a4fb0].pick_random()
	# the Manchegan shopping trolley (the user, 25 Nov 2026: "probabilidad del 20% en mujeres y del 5% en hombres" of
	# the old ones): tartan, mostly the red of the user's photo; "Más colores" (the user, 25 Nov 2026): other tartans,
	# and one in four plain or with flowers (chara.gd _carrito)
	if randf() < float({"old_f": 0.2, "old_m": 0.05}.get(voice, 0.0)):
		o["carro"] = true
		o["carro_color"] = [0xb8202a, 0xb8202a, 0xb8202a, 0xa01c2c, 0x2a3f7a, 0x2f5a36, 0x2a2a2e, 0x6a4030, 0x6a3a8a, 0x7a7d80, 0xc8a040, 0x3a7a9a].pick_random()
		var cut := randf()
		if cut < 0.13:
			o["carro_dibujo"] = "liso"
		elif cut < 0.25:
			o["carro_dibujo"] = "flores"
	_clean_npc_look(o)
	return o

## Prevents conflicting random layer combinations on anonymous town NPCs (keeping full freedom in the Creator).
static func _clean_npc_look(o: Dictionary) -> void:
	var top_id: int = int(o.get("top", 0))
	var pend: int = int(o.get("pendant", 0))
	var hair_st: int = int(o.get("hair_style", 0))
	var face_id: int = int(o.get("face", 0))
	if int(o.get("toquilla", -1)) >= 0:
		if top_id in [12, 14, 20]:
			o["top"] = 7
			top_id = 7
		if pend in [5, 8, 9]:
			o["pendant"] = 0
			pend = 0
	if int(o.get("mandil", -1)) >= 0:
		if top_id in [12, 14, 20]:
			o["top"] = 1
			top_id = 1
		if pend == 8:
			o["pendant"] = 0
			pend = 0
	if top_id in [12, 13, 14, 20]:
		if hair_st in [2, 9, 15, 20, 22, 28, 29, 30]:
			o["hair_style"] = 5
		if face_id == 6:
			o["face"] = 2
			face_id = 2
	if face_id in [2, 6, 8, 9, 10] and pend in [5, 6, 7, 9, 10, 11, 12]:
		o["pendant"] = 0

## an anonymous neighbour standing at an exact spot (used by terrazas); still = they stay put
## a look for somebody driving a car: a neighbour's, with the voice they would have if they got out
func driver_look() -> Dictionary:
	var kind := randi() % NEIGHBOUR_VOICES.size()
	while NEIGHBOUR_VOICES[kind] == "kid":         # (children do not drive: the user, 17 Nov 2026)
		kind = randi() % NEIGHBOUR_VOICES.size()
	var o := _neighbour_look(NEIGHBOUR_VOICES[kind])
	o["voice_i"] = kind
	o.erase("carro")                               # (the trolley does not drive)
	return o

## Uniformed driver for police / Guardia Civil patrol cars (Pitufo: blue uniform + blue cap; Tricornio: clone of Ramírez).
func officer_look(kind: String) -> Dictionary:
	if kind == "tricornio":
		var base: Dictionary = named["ramirez"].look_data.duplicate() if named.has("ramirez") else {"face": 1, "top": 1, "build": 1.12, "shirt": 0x3f6b45, "hair": 0x2a1c14, "hat": "tricorn"}
		base["voice_i"] = 0
		return base
	return {
		"face": randi_range(0, 6),
		"top": 1,
		"shirt": 0x2456b8,
		"hair": [0x2a1c14, 0x5a3a22, 0x111111, 0x7b5b38, 0xb8b8c0].pick_random(),
		"hair_style": randi_range(0, 5),
		"hat": "cap",
		"hat_color": 0x2456b8,
		"voice_i": 0,
	}

## An anonymous neighbour's name (the user, 2 Dec 2026: "Necesitamos más nombres para NPC aleatorios, se repiten
## enseguida. Que sean manchegos/de pueblo/clásico mote rural"): one of Loc "nombres_<voice>" (the old kinds of
## "generic_names" and the town's nicknames), dealt out of a shuffled deck so nobody shares one until the deck runs out;
## kept as an index (npc.name_i), so it follows the language. The mourners (luto.gd) keep theirs; somebody known, their own.
var _name_deck := {}            # Loc key: indices still to deal
func generic_name(n) -> String:
	if n.id != "" or not String(n.display_name).is_valid_int():
		return n.shown_name()
	var kind := int(n.display_name)
	var key: String = "nombres_" + String(n.voice)
	if n.voice == "kid" and bool(n.look_data.get("nina", false)):
		key = "nombres_kid_f"                    # (a zagala)
	if kind < 0 or kind >= NEIGHBOUR_VOICES.size() or not Loc.TX.has(key):
		var old: Array = Loc.t("generic_names")
		return String(old[kind]) if kind >= 0 and kind < old.size() else n.shown_name()
	var pool: Array = Loc.t(key)
	if n.name_i < 0 or n.name_i >= pool.size():
		var deck: Array = _name_deck.get(key, [])
		if deck.is_empty():
			deck = range(pool.size())
			deck.shuffle()
		n.name_i = int(deck.pop_back())
		_name_deck[key] = deck
	return String(pool[n.name_i])

## (with `look`: that very person -- the driver of a car, getting out of it)
func spawn_neighbour(p: Vector2, still := false, look: Dictionary = {}):
	var kind: int = int(look["voice_i"]) if look.has("voice_i") else int(NEIGHBOUR_MIX.pick_random())
	var n = _make_npc("", look if not look.is_empty() else _neighbour_look(NEIGHBOUR_VOICES[kind]), NEIGHBOUR_VOICES[kind], p)
	n.lines_key = "generic"
	n.line_i = randi() % 1000
	n.display_name = str(kind)       # index into Loc "generic_names"
	n.still = still
	return n

const MILLER_AT := Vector2(-279.5, -735.9)     # Tío Gerardo, in the mill's yard a few steps from its door (molino.gd)

## Dolores Fuertes D'Varriga (the user, 16 November 2026): an old lady forever going up and down the Calle de la
## Amargura, who complains, to whoever stops her, about whoever gave a street a name like that. She keeps to that
## street (her `beat`: its nodes), at an old lady's pace.
const DOLORES_STREET := "Calle de la Amargura"
func _add_dolores() -> void:
	var beat := {}
	var mid := Vector2.ZERO
	for r in MapData.roads:
		if String(r["n"]) == DOLORES_STREET and int(r["k"]) == 0:
			var p: PackedInt32Array = r["p"]
			for i in p:
				beat[int(i)] = true
			mid = MapData.nodes[p[p.size() / 2]]
	if beat.is_empty():
		return
	var d = _add_npc("dolores", {"top": 7, "shirt": 0x2f2f36, "hair": 0xd8b25e, "hat": "bun", "earrings": 1, "pendant": 3, "glasses": 1, "brows": 0, "scale": 0.88, "build": 1.12}, "old_f", mid, 2.0)      # (a dark flowery housecoat, a little cross; dyed blonde since 23 Nov 2026, the user)
	d.walker = true
	d.beat = beat
	d.wspeed = 0.85

## Niño Negro Gordo de Pueblo (the user, 16 November 2026): a bonny boy with very dark skin who talks of nothing but the
## pool and its salchipapas, his bike, and the sandwiches he likes and why (Loc "nino_negro"). He stands by the square's
## playground, just outside its fence on the side of the square, looking in.
const NINO_NEGRO_LOOK := {"top": 0, "shirt": 0x3b8fd9, "skin": 0x4a2c1c, "hair": 0x111111, "hair_style": 3, "brows": 0, "eyes": 1,
	"eye_color": 0x2a1c14, "build": 1.45, "scale": 0.74, "shoe_type": 0, "shoes": 0xf4f1e8, "hat": ""}
func _add_nino_negro() -> void:
	if world == null or world.plaza == null:
		return
	var pl = world.plaza
	var play := Vector2(pl.PLAY.x, pl.PLAY.y)
	var out: Vector2 = -play.normalized()                     # (towards the middle of the square)
	var lp: Vector2 = play + out * (float(pl.PLAY_R) + 1.4)
	var at: Vector2 = pl.spot(lp.x, lp.y)
	var look_to: Vector2 = pl.spot(play.x, play.y)
	var n = _make_npc("nino_negro", NINO_NEGRO_LOOK, "kid", at)
	var to: Vector2 = look_to - at
	n.h = atan2(to.x, to.y)
	n.still = true

## what somebody you have just walked past may mutter about you: matched to sex and age (plus mission gossip)
func whisper_pool(n) -> Array:
	var v: String = String(n.voice)
	var fem_s: bool = v.ends_with("_f")
	var base: Array = []
	if v == "kid":
		base = Loc.t("whisper_kid")
	elif v.begins_with("old"):
		if randf() < 0.7:
			base = Loc.t("whisper_old") + Loc.t("whisper_old_f" if fem_s else "whisper_old_m")
		else:
			base = Loc.t("whisper") + Loc.t("whisper_f" if fem_s else "whisper_m")
	else:
		base = Loc.t("whisper") + Loc.t("whisper_f" if fem_s else "whisper_m")
	var resolved: Array = Loc.speaker(base, fem_s)
	return padron.whispers(resolved) + chismes.whispers()

## Don Luis's own: his red apron with its bib and its strings (on him, and on his figure out of a gumball machine:
## gacha.gd; the grey at his temples now comes from his grey fade in look["fade_color"])
func dress_luis(c) -> void:
	c._acc("box", 0xb5202a, Vector3(0.0, 0.5, c._r(0.5) + 0.03), Vector3(0.62, 0.66, 0.04))
	c._acc("box", 0xb5202a, Vector3(0.0, 0.88, c._r(0.88) + 0.03), Vector3(0.36, 0.22, 0.04))
	for sx in [-1.0, 1.0]:
		c._acc("box", 0xb5202a, Vector3(sx * 0.16, 0.99, c._r(0.99) - 0.02), Vector3(0.04, 0.1, 0.12))

func _add_npc(id: String, look: Dictionary, voice: String, pos: Vector2, shift := 0.0):
	var r := MapData.nearest_road(pos, true)
	var u: Vector2 = r["u"]
	var side := 1.0 if (pos - r["p"]).dot(_perp(u)) >= 0.0 else -1.0
	return _make_npc(id, look, voice, r["p"] + u * shift + _perp(u) * minf(r["seg"].hw + 1.1, maxf(1.0, MapData.side_room(r) - 0.7)) * side)

func _make_npc(id: String, look: Dictionary, voice: String, at: Vector2):
	var n = NpcS.new()
	n.merge_ok = merge_npcs                      # (their pieces merged: chara.gd _merge_pieces)
	add_child(n)
	n.setup(look)
	n.look_data = look
	n.id = id
	n.voice = voice
	n.collision_layer = 0          # nothing bumps into villagers physically; cars send them flying in code
	# The street furniture too (the yellow works fences...), and a ball round the head as wide as the head and its hat:
	# the body's capsule is narrower than they are, and they went into fences and put their heads into the fronts of the
	# houses (the user, 3 Dec 2026: «lo vecinos clippean mucho en objetos y si se acercan a fachadas»).
	n.collision_mask = 1 | 8 | 16
	n.head_ball()
	n.p = at
	n.home = n.p
	n.h = randf() * TAU
	n.t = randf() * 3.0
	n.sync()
	npcs.append(n)
	if id != "":
		n.name_key = "n_" + id
		n.lines_key = id
		named[id] = n
	return n

## The old bridge over the Calle del Arroyuelo Medio (puente.gd), Alberto, who is fighting to keep it standing, and
## La Chiki, who came along because she had nothing else on.
func _setup_bridge() -> void:
	bridge = PuenteS.new()
	bridge.build(self, world)
	pasarela = PasarelaS.new()
	pasarela.build(self)
	var here: Dictionary = MapData.nearest_road(bridge.spot(0.0, -5.0))
	places["bridge"] = here
	var alberto = _make_npc("alberto", {"pendant": 5, "top": 3, "shirt": 0xb23a3a, "hair": 0x111111, "hair_style": 15, "barba3": 1, "face": 0, "brows": 1, "hat": "cap", "hat_color": 0x1f8a55, "emblem": 0xf2c230},
		"adult_m", bridge.spot(bridge.open * (bridge.hw + 1.45), -3.6))      # (behind his table of signatures, facing the bed: the user, 5 Dec 2026, "da la misión desde el suelo y clippeado, en vez de al lado de la mesa"; he was 0.5 m from the pavement's edge)
	alberto.still = true
	alberto.h = atan2(-bridge.across.x * bridge.open, -bridge.across.y * bridge.open)
	alberto.sync()
	# La Chiki: long dark hair, clear round glasses, hoops, a black leather jacket over whatever she had on. On the
	# bridge itself, leaning on nothing, looking at her nails.
	# (her look, as the user gave it on 12 November: a big blue half-zip sweatshirt with a white band, leopard-print
	# trousers, slides over black socks, dark hair tied up anyhow)
	var chiki = _make_npc("chiki", {"shirt": 0x3a5fc0, "skin": 0xe9b58c, "hair": 0x1c1612, "hair_style": 1, "top": 10,
		"brows": 1, "eye_color": 0x2a1c14, "shoe_type": 8, "shoes": 0x3a3d40, "socks": 0x1b1b1f, "build": 1.0}, "adult_f", bridge.spot(-bridge.open * 0.9, 0.8))
	chiki.still = true
	chiki.h = atan2(-bridge.u.x, -bridge.u.y) + 0.5
	chiki.sync()
	_protest_spawn()

## The demonstration: a knot of neighbours in the street on the near side of the bridge. Some mean it (placards,
## slogans), some have come to see who else came.
func _protest_spawn() -> void:
	if not protesters.is_empty():
		return
	bridge.dress(true)
	var texts: Array = Loc.t("placards")
	var boards := [0xf4f1e8, 0xf2e2a0, 0xf4f1e8, 0xe6d3c0, 0xf4f1e8, 0xdfe9d2]
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var back := atan2(-bridge.u.x, -bridge.u.y)      # facing up the street, the bridge behind them
	var k := 0
	for row in range(3):
		for col in range(3):
			var n = spawn_neighbour(bridge.spot((col - 1) * bridge.hw * 0.58 + rng.randf_range(-0.3, 0.3), -7.6 - row * 1.9 + rng.randf_range(-0.4, 0.4)), true)
			n.set_meta("protest", "serious")
			n.h = back + rng.randf_range(-0.35, 0.35)
			if k % 3 != 1:
				n.vis.add_child(PuenteS.placard(texts[k % (texts.size() - 1)], boards[k % boards.size()]))
			n.sync()
			protesters.append(n)
			k += 1
	for i in range(4):                               # the ones who came to look: on the pavement, a step back
		var sx: float = bridge.open
		var n2 = spawn_neighbour(bridge.spot(sx * (bridge.kerb() - 0.1 + (i % 2) * 0.5), -8.5 - i * 1.4), true)
		n2.set_meta("protest", "gossip")
		n2.h = back + PI - sx * 0.6
		if i == 0:
			n2.vis.add_child(PuenteS.placard(texts[-1], 0xf4f1e8))
		n2.sync()
		protesters.append(n2)

## Slogans while it lasts; and once the mission is over, the first time you are far away and not looking, they all
## go home (Alberto and La Chiki stay: you know them now).
func _protest_tick(dt: float, pp: Vector2) -> void:
	if bridge == null:
		return
	if not _protest_over and si > _idx("alberto_back") and phase != "title" and phase != "prologue":
		_protest_over = true
	if _protest_over:
		if (not protesters.is_empty() or bridge.dressing != null) and pp.distance_to(bridge.p) > 140.0 and not sees(bridge.p, 400.0):
			for n in protesters:
				npcs.erase(n)
				if is_instance_valid(n):
					n.queue_free()
			protesters.clear()
			bridge.dress(false)
		return
	if protesters.is_empty():                        # (a new game after an old one: they are back)
		_protest_spawn()
	_chant_t -= dt
	if _chant_t <= 0.0 and pp.distance_to(bridge.p) < 45.0 and dlg == null:
		_chant_t = randf_range(3.5, 7.0)
		var loud: Array = protesters.filter(func(n): return n.get_meta("protest") == "serious" and not n.is_barking() and n.voice != "goat")
		if not loud.is_empty():
			loud.pick_random().bark(Loc.t("protest_chant").pick_random(), 2.6)

# ---------------- signatures ----------------
## the hour of the game counted from its first midnight (so "before nightfall" is a number to compare with)
func _now_h() -> float:
	return day_n * 24.0 + clock

## the next time the clock says `hour` after `after`
func _next_time(hour: float, after: float) -> float:
	var t := floorf(after / 24.0) * 24.0 + hour
	return t if t > after else t + 24.0

## Alberto's errand: `need` signatures before the light changes -- before nightfall if it is day, before dawn if it
## is night. (With hardly any of that light left, less than five hours of the game's clock, you get the next
## stretch as well.) Each one you ask signs with a chance of FIRMA_CHANCE (the user, 30 Nov 2026: "en la mision de
## firmas pondría que tienes un 30% de probabilidades de conseguir que te firmen"; until then a drawn plan of three noes
## among the first seven). ("plan" stays, empty, for the old saves that read it.)
var firma_chance := 0.3                  # (a var: the test sets it)

func _firma_yes() -> bool:
	return randf() < firma_chance

func _firmas_begin(s: Dictionary) -> void:
	var need := int(s.get("need", 5))
	var plan: Array = []
	var when: Array = firmas_deadline()
	firmas = {"got": 0, "need": need, "asked": {}, "plan": plan, "until": when[1], "dawn": when[0]}
	_firmas_show()

## [before dawn?, until when] if the signatures were asked for now: the same for Alberto's words and the errand itself
func firmas_deadline() -> Array:
	var dawn: bool = moment_of(clock) == "night"
	var until := _next_time(DAWN_AT if dawn else NIGHT_AT, _now_h())
	if until - _now_h() < 5.0:
		dawn = not dawn
		until = _next_time(DAWN_AT if dawn else NIGHT_AT, until)
	return [dawn, until]

## Alberto says only the one that holds now -- "antes de que anochezca" or "antes de que amanezca" -- not the rule for
## both (the user, 17 Nov 2026: "Esto es una mecánica del juego, no debería ser un diálogo")
func firmas_plazo(lines: Array) -> Array:
	var said: String = Loc.t("firmas_plazo_dawn" if firmas_deadline()[0] else "firmas_plazo_dusk")
	return lines.map(func(l): return String(l).replace("{plazo}", said))

func _firmas_show() -> void:
	if firmas != null:
		hud.set_objective(_tag(), Loc.t("obj_firmas_night" if firmas["dawn"] else "obj_firmas_day") % [firmas["got"], firmas["need"]])

func _firmas_late() -> void:
	firmas = null
	stats["firmas_fail"] = int(stats.get("firmas_fail", 0)) + 1
	Sfx.beep(196.0, 0.5, 3, -10.0, -80.0)
	begin_step(_idx("alberto"))
	hud.toast(Loc.t("t_firmas_late"), 5.0)

## You ask somebody to sign. Those at the demonstration signed long ago and say so; anybody else answers once, yes
## or no as the plan has it, in their own words if they are somebody and from the common stock if they are not.
func _ask_signature(n) -> void:
	var who: String = generic_name(n)
	var fem: bool = n.voice.ends_with("_f")
	if n.id == "alberto" or n.id == "chiki":
		say(who, Loc.t("firma_" + n.id), n.voice)
		return
	if n.has_meta("protest"):
		say(who, Loc.speaker(Loc.t("firma_protest_" + String(n.get_meta("protest"))).pick_random(), fem), n.voice)
		return
	var key: int = n.get_instance_id()
	var asked: Dictionary = firmas["asked"]
	if asked.has(key):
		say(who, Loc.speaker(Loc.t("firma_again_si" if asked[key] else "firma_again_no").pick_random(), fem), n.voice)
		return
	var yes: bool = _firma_yes()
	var nth: int = asked.values().count(yes)             # how many have said the same before (so the stock lines do not repeat)
	asked[key] = yes
	var line
	if n.id != "":
		line = Loc.t(("firma_si_" if yes else "firma_no_") + n.id)
	elif n.voice == "kid":
		line = Loc.t("firma_si_kid" if yes else "firma_no_kid")
	else:
		var stock: Array = Loc.t("firma_si" if yes else "firma_no")
		line = stock[nth % stock.size()]
	say(who, Loc.speaker(line, fem), n.voice, _signed.bind(yes))

func _signed(yes: bool) -> void:
	if firmas == null:
		return
	if not yes:
		Sfx.beep(233.0, 0.18, 1, -14.0, -40.0)
		return
	firmas["got"] += 1
	Sfx.jingle([659, 880], 0.08)
	_firmas_show()
	if firmas["got"] >= firmas["need"]:
		hud.toast(Loc.t("t_firmas_all"), 4.0)
		firmas = null
		_complete_step()
	else:
		hud.toast(Loc.t("t_firma") % [firmas["got"], firmas["need"]], 2.4)

## the signatures are handed over: the mission is done, and from now on Alberto and La Chiki are people you know
## ...and Alberto pays you in something new: Puntos Cívicos. One for each signature and five more for the ones he has
## collected himself: ten, which is what it costs to make the bridge the town's (the next step). Whatever side
## missions you had already done are paid now as well.
func firmas_done() -> void:
	folk.meet("chiki")
	_protest_over = true
	money += 10                                  # (the ten euros out of his mother's tin)
	var need: int = int(steps[_idx("firmas")].get("need", 5))
	var owed: int = int(stats.get("pc_owed", 0))
	stats.erase("pc_owed")
	stats["pc_on"] = true
	pc += need + 5 + owed
	_refresh_counts()
	Sfx.jingle([659, 784, 1047, 1319], 0.1)
	var a = named["alberto"]
	var lines: Array = (Loc.t("alberto_pc") as Array).duplicate()
	if owed > 0:
		lines.append(Loc.t("alberto_pc_owed") % owed)
	lines.append(Loc.t("alberto_pc_go"))
	say(a.shown_name(), lines, a.voice, func():
		_complete_step()
		get_tree().create_timer(4.0).timeout.connect(func(): hud.toast(Loc.t("t_unlocked"), 4.5)))

## Every saffron flower -- the town's, and those hidden in special places by the hand-built sets -- floats, turns and
## has the halo of all that is picked up (pickups.gd dress; the user, 21 Nov 2026)
## The saffron of the streets. There are two kinds of saffron (the user, 23 Nov 2026, through Pretil: "Y internamente vamos
## a tener dos azafranes. Los escondidos que solo aparecen una vez por juego. Y los públicos que aparecerán
## aleatoriamente como hasta ahora y se regenerán cada 24 horas in-game en sitios diferentes"):
##   - the hidden ones are those with "hidden" (the special places'): one each per game, kept in stats.saffron_hidden
##     (_take_flower), and left alone here;
##   - the public ones are SAFFRON_N about the pavements and the residential streets. Each new day of the game
##     (day_n: at midnight, waking up, or a game loaded) all of them are spread again, those nobody picked too, and
##     somewhere else (SAFFRON_AWAY m or more from yesterday's).
const SAFFRON_N := 40
const SAFFRON_AWAY := 15.0
var saffron_day := -1           # the day the public ones were last spread

func _spread_saffron() -> void:          # (in the Modo Chavisca: the old ones taken away, no new ones)
	saffron_day = day_n
	var before: Array = []
	for i in range(flowers.size() - 1, -1, -1):
		if flowers[i].get("hidden", false):
			continue
		before.append(flowers[i]["p"])
		if is_instance_valid(flowers[i]["node"]):
			flowers[i]["node"].queue_free()
		flowers.remove_at(i)
	near_flower = -1
	if chavisca:
		return
	var spots := MapData.segs.filter(func(s): return s.road["k"] != 0 or s.road["h"] == "residential")
	var made := 0
	var tries := 0
	while made < SAFFRON_N and tries < SAFFRON_N * 30:
		tries += 1
		var s = spots.pick_random()
		var u: Vector2 = (s.b - s.a).normalized()
		var fp: Vector2 = s.a + _perp(u) * minf(s.hw + 1.0, maxf(0.8, float(MapData.clr[s.na]) - 0.6)) * (1.0 if randf() < 0.5 else -1.0)
		if before.any(func(q): return (q as Vector2).distance_squared_to(fp) < SAFFRON_AWAY * SAFFRON_AWAY):
			continue
		var g := Node3D.new()
		g.add_child(Parts.part("cyl", 0x5f9c4a, Vector3(0, 0.3, 0), Vector3(0.03, 0.6, 0.03)))
		for k in range(5):
			g.add_child(Parts.part("ball", 0x9b5de5, Vector3(cos(k * 1.257) * 0.12, 0.66, sin(k * 1.257) * 0.12), Vector3(0.11, 0.2, 0.11)))
		g.add_child(Parts.part("ball", 0xe63946, Vector3(0, 0.74, 0), Vector3(0.05, 0.13, 0.05)))
		g.position = Vector3(fp.x, MapData.foot(fp) + 0.15, fp.y) if AcerasAltasS.on(fp) else MapData.at(fp, 0.15)      # (on a high pavement, aceras_altas.gd: on its floor, not sunk under it)
		add_child(g)
		if pickups != null:
			pickups.dress(g)
		flowers.append({"node": g, "p": fp})
		made += 1

func _dress_flowers() -> void:
	if pickups == null:
		return
	for f in flowers:
		if is_instance_valid(f["node"]):
			pickups.dress(f["node"])

## the inherited house: a real street on the south-east edge of town, with a building right beside it
## The house you inherit is Calle de Alemania, 5 (casas.gd builds it: Catastro has the plot as bare ground, so it is
## ours to invent); Josefa lives across the street, at no. 12.
const HOME_DOOR := Vector2(36.7, -208.4)        # in front of its door
const JOSEFA_DOOR := Vector2(43.4, -204.6)      # in front of hers
func _pick_home() -> Dictionary:
	if MapData.houses.any(func(hd): return hd["id"] == "alemania_5"):
		return MapData.nearest_road(HOME_DOOR)
	var want := Vector2(640, 686)
	var best = null
	var bd := 1e12
	for s in MapData.segs:
		if s.road["h"] != "residential" or not MapData.drivable(s) or s.a.distance_to(s.b) < 18.0:
			continue
		var r: float = s.a.length()
		var room: float = float(MapData.clr[s.na])
		if r < 800.0 or r > 1150.0 or room < 3.0 or room > 7.0:
			continue
		var d: float = s.a.distance_squared_to(want)
		if d < bd:
			bd = d
			best = s
	if best == null:
		return MapData.nearest_road(MapData.poi("Divino Salvador"))
	return MapData.nearest_road((best.a + best.b) / 2.0)

## The door of your house takes you in (the user, 16 November 2026: "La puerta de nuestra casa pasará a ser un acceso a
## interiores"): its room is a set of its own (casa_dentro.gd), with the green arrow at the door (entradas.gd). Where
## the door is comes from the house as it is built (casas.gd: the front runs from its "o" along "u", the door a fifth of
## the way along; outwards is to the street).
func _build_casa() -> void:
	var hd = null
	for h in MapData.houses:
		if h["id"] == "alemania_5":
			hd = h
	if hd == null:
		return
	var o := Vector2(float(hd["o"][0]), float(hd["o"][1]))
	var u := Vector2(float(hd["u"][0]), float(hd["u"][1])).normalized()
	var n := Vector2(-u.y, u.x)                                  # (to the street: where the road in front of it is)
	if n.dot((_start["p"] as Vector2) - o) < 0.0:
		n = -n
	var door: Vector2 = o + u * float(hd["len"]) * 0.2
	casa = CasaS.new()
	casa.build(self, world, door - n * 0.3, door + n * 1.4, atan2(n.x, n.y))

func _setup_places_and_actors() -> void:
	var church := MapData.poi("Divino Salvador")
	var coop: Vector2 = MapData.coop_point(MapData.coop.get("gate", 114.0), 0.0)        # on the avenue, in front of the cooperative's green gate
	var kiosk := MapData.poi("Kiosko")
	var plaza := MapData.poi("Plaza del Ayuntamiento")
	var townhall := MapData.poi("Ayuntamiento de")
	var tanatorio := MapData.poi("Tanatorio")
	var ferial := MapData.poi("Recinto Ferial")
	var mill := MapData.poi("Molino")
	_title_center = church
	_start = _pick_home()
	var su: Vector2 = _start["u"]
	places = {"coop": MapData.nearest_road(coop), "kiosk": MapData.nearest_road(kiosk), "tanatorio": MapData.nearest_road(tanatorio), "home": _start}
	var yard: Dictionary = places["coop"].duplicate()          # the pallet just inside the cooperative's gate
	var cu := Vector2(MapData.coop["u"][0], MapData.coop["u"][1]) if not MapData.coop.is_empty() else Vector2(0, -1)
	yard["p"] = MapData.coop_point(float(MapData.coop.get("gate", 114.0)), 17.5)
	yard["u"] = Vector2(-cu.y, cu.x)
	places["coop_yard"] = yard

	player = Chara.new()
	foot_cam = clampi(int(Settings.data.get("foot_cam", 0)), 0, 1)       # (through your own eyes on foot, if you left it so)
	player.set_down = true               # (out in the street: on a pavement the figure goes down to it, chara.gd _sink)
	add_child(player)
	player.setup(Creator.look(look_sel))
	player.collision_layer = 4
	player.collision_mask = ON_FOOT_MASK
	player.car_floor = car_floor_at              # (the player can stand on a car: chara.gd _stand)
	var home_side := -1.0 if (HOME_DOOR - (_start["p"] as Vector2)).dot(_perp(su)) < 0.0 else 1.0       # on the pavement in front of your own door
	player.p = _start["p"] + _perp(su) * home_side * minf(_start["seg"].hw + 1.0, maxf(1.0, MapData.side_room(_start) - 0.7))
	_home_pavement = player.p
	home_spot = player.p
	cam_yaw = atan2(su.x, su.y)
	_face = atan2(su.x, su.y)          # character creation looks along the street, where there is always room

	paca_car = _park_near(_start["p"], 9.0, "z15", 0xf4f4f0)
	_paca_boot = [paca_car.p, paca_car.h]        # (where it is put back when you go back to the title: _leave_game)
	_park_near(church, 9.0, "panda", 0x6fb7e6)
	_park_near(coop, -12.0, "panda", 0xf3e2b3)
	_park_near(mill, 6.0, "tractor", 0x3f8fd0)
	_park_near(ferial, 4.0, "tunero", 0x7d3fc4)
	_park_near(plaza, 14.0, "panda", 0x6fb7e6)
	_park_near(tanatorio, 10.0, "z15", 0xf4f4f0)
	var car_cols := [0x6fb7e6, 0x6fb7e6, 0xd9643a, 0x7fb069, 0xe6c229, 0xf4f4f0, 0xb23a3a, 0x8d99ae]
	var res := MapData.segs.filter(func(s): return MapData.drivable(s) and s.a.length() < 1150.0)
	_park_near(coop, 16.0, "yondir", 0)
	_park_near(townhall, -9.0, "edison", 0xf4f4f0)
	_park_near(plaza, -22.0, "julietta", 0xd42027)
	for i in range(68):                 # a proper mix: the village runs on Pandas, Z15s and tractors (each make in its own colours)
		var at: Vector2 = res.pick_random().a
		if at.distance_to(_start["p"]) < 40.0:   # not on the doorstep of the house: that is where the story starts
			continue
		if cars.any(func(c): return c.p.distance_to(at) < 9.0):      # nor on top of another car
			continue
		if MapData.garages.any(func(d): return Vector2(d["m"][0], d["m"][1]).distance_to(at) < 20.0):      # nor across a garage door
			continue
		if at.distance_to(PuenteS.AT) < 50.0:        # nor in the middle of the demonstration
			continue
		if world.sin_muebles.any(func(r): return r is Rect2 and (r as Rect2).has_point(at)):      # nor in a hand-built car park (world.sin_muebles: its own cars in its bays)
			continue
		_park_near(at, 2.0, _park_make(), 0)

	var paca = _add_npc("paca", {"glasses": 2, "top": 7, "earrings": 5, "shirt": 0x7b5ea7, "hair": 0xd9d9de, "hat": "bun", "scale": 0.92}, "old_f", player.p)
	paca.p = player.p + su * 3.5
	paca.home = paca.p
	paca.still = true
	await _boot_breath()
	var loli = _make_npc("loli", {"top": 5, "hair_style": 15, "earrings": 1, "shirt": 0x7d8f3a, "hair": 0x2a1c14, "hat": "cap", "hat_color": 0x1f8a55, "emblem": 0xf2c230}, "adult_f", MapData.coop_point(float(MapData.coop.get("gate", 114.0)) - 4.9, 8.2))      # on the pavement, by the gate
	loli.still = true
	await _boot_breath()
	var eus = _add_npc("eusebio", {"face": 4, "top": 1, "build": 1.2, "shirt": 0xffffff, "hair": 0x2a1c14, "skin": 0xe9b58c}, "adult_m", places["kiosk"]["p"], -5.0)
	eus.still = true
	_add_npc("anselmo", {"glasses": 1, "hair_style": 10, "shirt": 0x222226, "hair": 0xcfcfd4, "hat": "collar"}, "priest", church, -8.0)
	_add_npc("ramirez", {"face": 1, "top": 1, "build": 1.12, "shirt": 0x3f6b45, "hair": 0x2a1c14, "hat": "tricorn"}, "adult_m", townhall)
	await _boot_breath()
	var maruja = _add_npc("maruja", {"earrings": 2, "pendant": 4, "top": 1, "shirt": 0xef8fa9, "hair": 0xb5651d, "hat": "bun"}, "adult_f", plaza, 7.0)
	maruja.still = true
	await _boot_breath()
	var ven = _add_npc("venancio", {"glasses": 4, "build": 0.86, "shirt": 0x2b2b33, "hair": 0x111111, "hat": "tophat", "skin": 0xeadfd6}, "undertaker", places["tanatorio"]["p"], 5.0)
	ven.still = true
	await _boot_breath()
	_add_dolores()
	await _boot_breath()
	_add_nino_negro()
	await _boot_breath()
	feliciano = FelicianoS.new()
	feliciano.setup(self)
	await _boot_breath()
	foski = FoskiS.new()
	foski.setup(self)
	await _boot_breath()
	pochi = PochiS.new()
	pochi.setup(self)
	edut = EdutS.new()
	edut.setup(self)
	await _boot_breath()
	paseos.setup(self)
	mapa_vistas.setup(self)
	comunidad.setup(self)
	aceite_saltos.setup(self)
	apartes.setup(self)
	vasile = VasileS.new()
	vasile.setup(self)
	await _boot_breath()
	rufiano = RufianoS.new()
	rufiano.setup(self)
	ruta = RutaS.new()
	ruta.setup(self)
	await _boot_breath()
	perros = PerrosS.new()
	perros.setup(self)
	var genaro_look :={"face": 6, "top": 6, "brows": 1, "shirt": 0x8a6a48, "hair": 0xe0e0e0, "hat": "beret", "skin": 0xe2ab80}
	if world != null and world.molino != null:      # (the mill built by hand: in its yard, where the curved path ends, facing the red door; Pretil)
		var miller = _make_npc("genaro", genaro_look, "old_m", MILLER_AT)
		var to_door: Vector2 = world.molino.door - MILLER_AT
		miller.h = atan2(to_door.x, to_door.y)
		miller.still = true
	else:                                            # (an old map: by the wall, on the street)
		_add_npc("genaro", genaro_look, "old_m", mill + Vector2(0, 9), 3.0)
	_add_npc("kevin", {"top": 4, "hair_style": 6, "shirt": 0xf2b632, "hair": 0x2a1c14, "scale": 0.68}, "kid", ferial)
	_add_npc("goat", {"shirt": 0xf4f1e8, "skin": 0xf4f1e8, "hair": null, "hat": "horns", "shoes": 0x3a3a3a, "scale": 0.8}, "goat", mill + Vector2(30, 20), -6.0)

	# day 2: Josefa lives a few doors along from Tía Paca; the V.I.P. shop is at Calle de Santa Ana 14
	await _boot_breath()
	var josefa = _add_npc("josefa", {"glasses": 1, "top": 7, "pendant": 3, "earrings": 5, "shirt": 0x4f7d8f, "hair": 0xe8e8ea, "hair_style": 1, "scale": 0.9, "brows": 0, "hat": "panoleta", "hat_color": 0x1b1b1f}, "old_f", JOSEFA_DOOR if _start["p"].distance_to(HOME_DOOR) < 12.0 else _start["p"] - su * 16.0, 0.0)
	josefa.still = true
	await _boot_breath()
	vip = VipShopS.new()
	add_child(vip)
	vip.build()
	_build_casa()
	places["vip"] = MapData.nearest_road(vip.out_spawn)
	await _boot_breath()
	var fonsi = _make_npc("vip", {"glasses": 2, "top": 2, "shirt": 0x2f6bb5, "hair": 0x2a1c14, "face": 1, "brows": 1, "hat": "cap", "hat_color": 0x26262b}, "adult_m", vip.keeper_spot)
	fonsi.still = true
	fonsi.h = PI
	_setup_bridge()
	var henry = HenryS.new()                     # La Cocina de Henry, on the Calle de la Palma
	add_child(henry)
	henry.build()
	places["henry"] = MapData.nearest_road(henry.door)
	await _boot_breath()
	var cook = _make_npc("henry", {"shirt": 0xf4f1e8, "hair": 0x2a1c14, "face": 2, "brows": 1, "hat": "chef", "top": 1, "build": 1.14}, "adult_m", henry.spot)
	cook.still = true
	await _boot_breath()
	kebab = KebabS.new()                         # Kebab Luis, and Don Luis at his stove in an apron
	add_child(kebab)
	kebab.build(world, self)
	places["kebab"] = MapData.nearest_road(kebab.spot((kebab.GATE.x + kebab.GATE.y) / 2.0, 1.0))
	GachaSitiosS.add(self)                       # more gumball machines, the Tele Dürum's own, round the town (gacha_sitios.gd)
	# Don Luis, after a friend of the user's: stout ("hermoso"), dark hair pulled into a man bun going grey at the sides, a full beard,
	# black rectangular glasses, a black T-shirt under the red apron
	await _boot_breath()
	var luis = _make_npc("luis", {"shirt": 0x1c1b1f, "hair": 0x3a2c22, "canas": 4, "hair_style": 41, "face": 2, "brows": 2, "beard": 2, "glasses": 7, "top": 0, "build": 1.3, "skin": 0xf0c4a0}, "adult_m", kebab.keeper)
	luis.still = true
	luis.h = kebab.facing
	dress_luis(luis)
	luis.sync()
	await _boot_breath()
	clientes = ClientesS.new()
	clientes.setup(self, kebab)
	await _boot_breath()
	sabotaje = SabotajeS.new()
	add_child(sabotaje)
	sabotaje.setup(self)
	await _boot_breath()
	pintadas = PintadasS.new()
	add_child(pintadas)
	pintadas.setup(self)
	await _boot_breath()
	gacha = GachaS.new()
	add_child(gacha)
	gacha.setup(self)
	await _boot_breath()
	cuartel_coche = CuartelCocheS.new()
	add_child(cuartel_coche)
	cuartel_coche.setup(self)
	await _boot_breath()
	ninos = NinosS.new()
	add_child(ninos)
	ninos.setup(self)
	await _boot_breath()
	chismes = ChismesS.new()
	add_child(chismes)
	chismes.setup(self)
	await _boot_breath()
	padron = PadronS.new()                       # (it goes into the HUD when its sheet comes up: padron.open)
	padron.setup(self)
	await _boot_breath()
	cartas = CartasS.new()                       # (the same: into the HUD when a letter's sheet comes up)
	cartas.setup(self)
	cartas.add_clerks()                          # Diurno and Nocturno Correa behind the post office's first window
	await _boot_breath()
	motin = MotinS.new()
	add_child(motin)
	motin.setup(self)
	await _boot_breath()
	derrape = DerrapeS.new()
	add_child(derrape)
	derrape.setup(self)
	await _boot_breath()
	limite = LimiteS.new()
	add_child(limite)
	limite.setup(self)
	await _boot_breath()
	llamadas = LlamadasS.new()
	add_child(llamadas)
	llamadas.setup(self)
	await _boot_breath()
	marcas = MarcasS.new()
	add_child(marcas)
	marcas.setup(self)
	await _boot_breath()
	entradas = EntradasS.new()
	add_child(entradas)
	entradas.setup(self)
	await _boot_breath()
	zonas = ZonasS.new()
	add_child(zonas)
	zonas.setup(self)
	MapData.built_roots = [world, zonas]      # (cars on the drawn earth: MapData.drawn_depth)
	await _boot_breath()
	recress = RecressS.new()
	add_child(recress)
	recress.setup(self)
	await _boot_breath()
	luto = LutoS.new()                           # (before the rounds: the cemetery's spots for the unique ones are its)
	luto.setup(self)
	await _boot_breath()
	fiesta = FiestaS.new()                       # (the party hall's night crowd; the rounds send the unique ones there too)
	fiesta.setup(self)
	await _boot_breath()
	arreglos = ArreglosS.new()
	arreglos.setup(self)
	await _boot_breath()
	rondas = RondasS.new()                       # (after recress and all places/named NPCs are built so every leisure zone exists)
	rondas.setup(self)
	await _boot_breath()
	pickups = PickupsS.new()
	add_child(pickups)
	pickups.setup(self)
	if perros != null:
		perros.spawn_vet_pickups()
	await _boot_breath()
	tomasa = TomasaS.new()
	tomasa.setup(self)
	await _boot_breath()
	pili = PiliS.new()
	pili.setup(self)
	await _boot_breath()
	fondo_casa = FondoCasaS.new()
	fondo_casa.setup(self)
	await _boot_breath()
	trabajos = TrabajosS.new()
	trabajos.setup(self)
	await _boot_breath()
	javi = JaviS.new()
	javi.setup(self)
	await _boot_breath()
	maxi = MaxiS.new()
	maxi.setup(self)
	lucia = LuciaS.new()
	lucia.setup(self)
	estanquera = EstanqueraS.new()
	estanquera.setup(self)
	await _boot_breath()
	manuela = ManuelaS.new()
	manuela.setup(self)
	await _boot_breath()
	fatima = FatimaS.new()
	fatima.setup(self)
	dalia = DaliaS.new()
	dalia.setup(self)
	await _boot_breath()
	taquilla = TaquillaS.new()
	taquilla.setup(self)
	await _boot_breath()
	tiendas_ropa = TiendasRopaS.new()
	tiendas_ropa.setup(self)
	await _boot_breath()
	koke = KokeS.new()
	koke.setup(self)
	await _boot_breath()
	marciano = MarcianoS.new()
	marciano.setup(self)
	await _boot_breath()
	sopiss_gente = SopissGenteS.new()
	sopiss_gente.setup(self)
	await _boot_breath()
	azafran = AzafranS.new()
	azafran.setup(self)
	await _boot_breath()
	semaforos = SemaforosS.new()
	semaforos.setup(self)
	await _boot_breath()
	fumar = FumarS.new()
	fumar.setup(self)
	await _boot_breath()
	rally = RallyS.new()
	add_child(rally)
	rally.setup(self)
	await _boot_breath()
	tokken = TokkenS.new()
	add_child(tokken)
	tokken.setup(self)
	await _boot_breath()
	ajedrez = AjedrezS.new()
	add_child(ajedrez)
	ajedrez.setup(self)
	if not OS.get_cmdline_user_args().has("--tirones"):      # the hitch log (tirones.gd); the self-test's own hitch hunt times the parts itself
		tirones = TironesS.new()
		add_child(tirones)
		tirones.setup(self)
	for def in MapData.garages:                  # Talleres Valdeacero on the Paseo del Cristo, Errejota Taller on the Villacañas road
		var gar = GarageS.new()
		add_child(gar)
		gar.build(def)
		garages.append(gar)
		if gar.id == "valdeacero":
			taller = gar
	await _boot_breath()
	xandro = XandroS.new()
	xandro.setup(self)
	await _boot_breath()
	eco = EcoS.new()
	eco.setup(self)
	await _boot_breath()
	cacas = CacasS.new()
	cacas.setup(self)
	await _boot_breath()
	escenas = EscenasS.new()
	escenas.setup(self)
	await _boot_breath()
	rescate = RescateS.new()
	rescate.setup(self)
	add_child(rescate)
	await _boot_breath()
	apuestas = ApuestasS.new()
	apuestas.setup(self)
	tenis = TenisS.new()
	tenis.setup(self)
	for spot in vip.crowd_spots:                  # the neighbours who turn up whenever there is a fight
		var fan = spawn_neighbour(spot, true)
		fan.away = true
		fan.visible = false
		vip_crowd.append(fan)

	# anonymous neighbours, each with one of the standard voices and a look to match
	var walk := MapData.segs.filter(func(s): return (s.road["h"] == "residential" or s.road["h"] == "tertiary") and (s.a + Vector2(50, 0)).length() < 850.0)
	for i in range(NEIGHBOURS_LITE if Settings.lite else NEIGHBOURS):
		var kind: int = NEIGHBOUR_MIX[i % NEIGHBOUR_MIX.size()]
		var n = _add_npc("", _neighbour_look(NEIGHBOUR_VOICES[kind]), NEIGHBOUR_VOICES[kind], walk.pick_random().a, randf_range(-4.0, 4.0))
		n.lines_key = "generic"
		n.line_i = randi() % 1000
		n.display_name = str(kind)       # index into Loc "generic_names"
		n.walker = i % 6 != 0            # most of them are out for a walk; a few just stand about
		n.wside = 1.0 if randf() < 0.5 else -1.0
		n.wspeed = randf_range(1.05, 1.5) * (0.8 if NEIGHBOUR_VOICES[kind].begins_with("old") else 1.0)

	# saffron flowers (the collectible): only on foot
	_spread_saffron()
	call_deferred("_dress_flowers")

func _setup_markers() -> void:
	beacon = Node3D.new()
	beacon.add_child(Parts.holo_beacon(Color(0.32, 0.95, 0.16, 0.44), 4.5, 68.0, 1.0))         # green: what you are after is always green (the user, 16 Nov 2026; against the sky a bluer one went teal)
	beacon.visible = false
	add_child(beacon)
	# The guide: a great fat arrow over your head that cannot keep still, pointing the way down the street, and tipping
	# down to point AT the place when you are nearly on it. Under it, how far there is to go.
	arrow = Node3D.new()
	arrow_body = Node3D.new()
	arrow.add_child(arrow_body)
	var shape := PackedVector2Array([Vector2(-0.34, -1.0), Vector2(0.34, -1.0), Vector2(0.34, 0.1), Vector2(0.86, 0.1), Vector2(0.0, 1.15), Vector2(-0.86, 0.1), Vector2(-0.34, 0.1)])      # (x across, z along: it points +z)
	var thick := 0.42
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face in [1.0, -1.0]:                     # top and bottom
		st.set_normal(Vector3(0, face, 0))
		for tri in [[0, 1, 2], [0, 2, 6], [5, 3, 4]]:
			var order: Array = tri if face > 0.0 else [tri[0], tri[2], tri[1]]
			for k in order:
				st.set_uv(Vector2(0.5 + shape[k].x * 0.5, (shape[k].y + 1.0) / 2.15))
				st.add_vertex(Vector3(shape[k].x, face * thick / 2.0, shape[k].y))
	for k in range(shape.size()):                # the sides
		var p0: Vector2 = shape[k]
		var p1: Vector2 = shape[(k + 1) % shape.size()]
		var out := Vector2(p1.y - p0.y, -(p1.x - p0.x)).normalized()
		st.set_normal(Vector3(out.x, 0, out.y))
		for v in [[p0, 0.5], [p1, -0.5], [p1, 0.5], [p0, 0.5], [p0, -0.5], [p1, -0.5]]:
			st.set_uv(Vector2(0.5 + (v[0] as Vector2).x * 0.5, ((v[0] as Vector2).y + 1.0) / 2.15))
			st.add_vertex(Vector3((v[0] as Vector2).x, float(v[1]) * thick, (v[0] as Vector2).y))
	var amesh := st.commit()
	var ash := Shader.new()
	ash.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled;\nuniform vec3 hot : source_color = vec3(0.62, 1.0, 0.42);\nuniform vec3 cool : source_color = vec3(0.08, 0.58, 0.2);\nuniform float hurry = 0.0;\nuniform float see = 1.0;\nvoid fragment() {\n\tfloat run = fract(UV.y * 2.0 - TIME * (1.6 + hurry * 2.4));\n\tfloat band = smoothstep(0.0, 0.12, run) * smoothstep(0.55, 0.43, run);\n\tvec3 c = mix(cool, hot, UV.y);\n\tc = mix(c, vec3(0.9, 1.0, 0.86), band * 0.55);\n\tc *= 0.86 + 0.14 * abs(NORMAL.y);\n\tALBEDO = c;\n\tALPHA = see;\n}\n"
	arrow_mat = ShaderMaterial.new()
	arrow_mat.shader = ash
	arrow_mat.render_priority = 1                # (drawn after its black rim, always: both are see-through, and in the wrong order the arrow came out black)
	var amain := MeshInstance3D.new()
	amain.mesh = amesh
	amain.material_override = arrow_mat
	amain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arrow_body.add_child(amain)
	var rim := StandardMaterial3D.new()          # its black outline: the same arrow a size bigger, seen from inside
	rim.albedo_color = Color(0.12, 0.08, 0.05)
	rim.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rim.cull_mode = BaseMaterial3D.CULL_FRONT
	rim.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	arrow_rim = rim
	var ahull := MeshInstance3D.new()
	ahull.mesh = amesh
	ahull.material_override = rim
	ahull.scale = Vector3(1.14, 1.3, 1.09)
	ahull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arrow_body.add_child(ahull)
	arrow_far = Label3D.new()
	arrow_far.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	arrow_far.font_size = 64
	arrow_far.pixel_size = 0.0075
	arrow_far.outline_size = 20
	arrow_far.modulate = Color(1.0, 0.95, 0.7)
	arrow_far.outline_modulate = Color(0.12, 0.08, 0.05)
	arrow_far.no_depth_test = true
	arrow_far.position = Vector3(0, -1.25, 0)
	arrow.add_child(arrow_far)
	arrow.visible = false
	add_child(arrow)

# ================= menus / flow =================
# ---------- menus ----------
func _goto(id: String) -> void:
	_active_menu().open(id)

func _open_settings(from: String) -> void:
	_menu_root = from
	menu.open("settings")

func _set_lang(to: String) -> void:
	Settings.data["lang"] = to
	Settings.apply()
	Settings.save()
	if si >= 0 and si < steps.size() and steps[si].has("obj") and phase != "title":
		hud.set_objective(_tag(), _coop_obj_text() if coop else Loc.t("obj_chavisca" if chavisca else steps[si]["obj"]))
		_refresh_counts()

## the next (or previous) way of scaling the 3D up, of those there are here
func _step_upscale(by: int) -> void:
	var n: int = Settings.upscalers()
	Settings.data["upscale"] = (mini(int(Settings.data["upscale"]), n - 1) + by + n) % n
	Settings.apply()
	Settings.save()

func _do_rebind(keycode: int, action: String) -> void:
	Controls.rebind(action, keycode)
	Settings.save()

func _start_rebind(action: String) -> void:
	menu.capture = _do_rebind.bind(action)

func _reset_keys() -> void:
	Controls.reset()
	Settings.save()

func _plain(text: String, size := 17) -> Dictionary:
	return {"text": text, "plain": true, "size": size}

## everything the menu shows, page by page (see menu.gd)
func _menu_page(id: String) -> Dictionary:
	var items: Array = []
	var back := {"text": Loc.t("m_back"), "do": _goto.bind("main")}
	match id:
		"main":                                  # the two ways to play, each with its own saves (the user, 23 Nov 2026: "en vez de
			# Continuar y Nueva partida estas dos opciones estarán dentro de Modo Historia. Debajo de modo historia estará
			# Modo Chavisca")
			if actualiza != null and actualiza.available():      # (a newer version is out: its line stays here, whatever you answered)
				if actualiza.dl_state == "ready":
					items.append({"text": Loc.t("menu_update_ready") % actualiza.latest, "do": _goto.bind("update_dl")})
				else:
					items.append({"text": Loc.t("menu_update") % actualiza.latest, "do": _goto.bind("update")})
			items.append({"text": Loc.t("menu_story"), "do": _open_mode.bind(false)})
			items.append({"text": Loc.t("menu_chavisca"), "do": _open_mode.bind(true)})
			items.append({"text": Loc.t("menu_coop"), "do": _goto.bind("coop")})
			items.append({"text": Loc.t("m_settings"), "do": _open_settings.bind("main")})
			items.append({"text": Loc.t("m_howto"), "do": _goto.bind("howto")})
			items.append({"text": Loc.t("m_credits"), "do": _goto.bind("credits")})
			items.append({"text": Loc.t("m_quit"), "do": _quit_app})
			return {"title": "", "sub": Loc.t("m_place"), "crest": true, "items": items, "foot": Loc.t("m_foot")}      # (no name on its plaque: it has just faded in and out over the town, the user, 14 Nov 2026)
		"lang_pick":                             # a new install: which language (_pick_language)
			var names := {"es": "Español (manchego)", "en": "English", "ja": "日本語"}
			for code in Loc.LANGS:
				items.append({"text": names.get(code, code), "do": _lang_chosen.bind(code)})
			return {"title": "Idioma · Language · 言語", "items": items, "foot": "",
				"back": func(): _lang_chosen(Loc.LANGS[clampi(_active_menu().sel, 0, Loc.LANGS.size() - 1)])}     # (back: the one it is on)
		"update":                                # a newer version is out (actualiza.gd)
			var sub_txt: String = Loc.t("upd_sub") % [actualiza.latest, actualiza.mine]
			if actualiza.asset_size > 0:
				sub_txt += "  (%d MB)" % maxi(1, int(round(actualiza.asset_size / 1048576.0)))
			if actualiza.can_auto_update():
				if actualiza.dl_state == "ready":
					items.append({"text": Loc.t("upd_install"), "do": _update_install})
					items.append({"text": Loc.t("upd_no"), "do": _update_dismiss})
				else:
					items.append({"text": Loc.t("upd_now"), "do": _update_now})
					items.append({"text": Loc.t("upd_no"), "do": _update_dismiss})
			else:
				items.append({"text": Loc.t("upd_yes"), "do": _update_go})
				items.append({"text": Loc.t("upd_no"), "do": _update_dismiss})
			return {"title": Loc.t("upd_title"), "sub": sub_txt, "items": items, "back": _update_dismiss, "foot": Loc.t("m_foot")}
		"update_dl":                             # downloading, verifying, ready to install, or failed
			if actualiza.dl_state == "ready":
				items.append({"text": Loc.t("upd_install"), "do": _update_install})
				items.append({"text": Loc.t("upd_later"), "do": _update_dismiss})
				return {"title": Loc.t("upd_ready_title"), "sub": Loc.t("upd_ready_sub") % actualiza.latest, "items": items, "back": _update_dismiss, "foot": Loc.t("m_foot")}
			if actualiza.dl_state == "error":
				items.append({"text": Loc.t("upd_retry"), "do": _update_now})
				items.append({"text": Loc.t("upd_browser"), "do": _update_go})
				items.append({"text": Loc.t("m_back"), "do": _update_dismiss})
				return {"title": Loc.t("upd_err_title"), "sub": actualiza.dl_error, "items": items, "back": _update_dismiss, "foot": Loc.t("m_foot")}
			items.append({"progress": actualiza.progress_ratio(), "text": actualiza.progress_text()})
			items.append({"text": Loc.t("upd_cancel"), "do": _update_cancel})
			return {"title": Loc.t("upd_dl_title") % actualiza.latest, "sub": Loc.t("upd_dl_sub"), "items": items, "back": _update_cancel, "foot": Loc.t("m_foot")}
		"update_go":                             # its download is open in the browser
			items.append({"text": Loc.t("upd_quit"), "do": _quit_app})
			items.append({"text": Loc.t("upd_stay"), "do": _update_dismiss})
			return {"title": Loc.t("upd_go_title"), "sub": Loc.t("upd_go_sub") % actualiza.latest, "items": items, "back": _update_dismiss, "foot": Loc.t("m_foot")}
		"story", "chavisca":                     # Continuar (with a save of that mode) and Nueva partida
			if _any_save():
				items.append({"text": Loc.t("menu_continue"), "do": _goto.bind("slots")})
			items.append({"text": Loc.t("menu_new"), "do": _menu_new})
			items.append(back)
			return {"title": Loc.t("menu_story_t" if id == "story" else "menu_chavisca_t"), "sub": Loc.t("menu_story_sub" if id == "story" else "menu_chavisca_sub"),
				"items": items, "back": "main", "foot": Loc.t("m_foot")}
		"slots":
			for i in range(3):
				if _load_slot(i) == null:
					items.append(_plain(_slot_label(i), 22))
				else:
					items.append({"text": _slot_label(i), "do": _continue.bind(i), "face": Creator.look(Creator.clean(_load_slot(i).get("look")))})
			var to_mode := {"text": Loc.t("m_back"), "do": _goto.bind(_mode_page())}
			items.append(to_mode)
			return {"title": Loc.t("m_saves"), "items": items, "back": _mode_page(), "foot": Loc.t("m_foot")}
		"newslot":
			for i in range(3):
				items.append({"text": _slot_label(i), "do": _new_game.bind(i)})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind(_mode_page())})
			return {"title": Loc.t("m_overwrite"), "sub": Loc.t("m_overwrite_sub"), "items": items, "back": _mode_page(), "foot": Loc.t("m_foot")}
		"graphics", "graphics_adv":                  # everything that costs frames, one row each: the five everybody touches on
			# "graphics", the rest under Avanzados (the user, 23 Nov 2026: "Vamos a dejar Calidad, Resolución, Ventana,
			# Brillo y Filtro. Las demás opciones dentro de \"Avanzados\"")
			var adv: bool = id == "graphics_adv"
			var d: Dictionary = Settings.data
			var res: Vector2i = Settings.RESOLUTIONS[int(d["res"])]
			var cap: int = Settings.FPS_CAPS[int(d["fps"])]
			var row := func(label: String, value: String, key: String, count: int) -> Dictionary:
				return {"text": Loc.t(label), "value": value, "size": 19, "left": Settings.step.bind(key, -1, count), "right": Settings.step.bind(key, 1, count)}
			var pick := func(key: String, names: String) -> String:
				return (Loc.t(names) as Array)[int(d[key])]
			var flip := func(label: String, key: String) -> Dictionary:
				return {"text": Loc.t(label), "value": Loc.t("s_yes") if d[key] else Loc.t("s_no"), "size": 19, "left": Settings.toggle.bind(key), "right": Settings.toggle.bind(key)}
			if not adv:
				var now: int = Settings.preset()
				if Settings.lite:                  # (Matritellus Lite: Muy baja, always -- nothing to turn)
					items.append({"text": Loc.t("s_preset"), "value": "Lite", "size": 26})
				else:
					items.append({"text": Loc.t("s_preset"), "value": (Loc.t("s_presets") as Array)[now] if now >= 0 else Loc.t("s_custom"), "size": 26,
						"left": Settings.step_preset.bind(-1), "right": Settings.step_preset.bind(1)})
				items.append(row.call("s_res", "%d × %d" % [res.x, res.y], "res", Settings.RESOLUTIONS.size()))
				items.append(row.call("s_screen", pick.call("window", "s_windows"), "window", 3))
				items.append(row.call("s_bright", "%d %%" % roundi(Settings.BRIGHT[int(d.get("bright", 6))] * 100.0), "bright", Settings.BRIGHT.size()))
				items.append(row.call("s_filtro", pick.call("filtro", "s_filtro_v"), "filtro", 4))
				for it in items:
					it["size"] = 26                  # (five rows: the big painted letters, like the other pages)
				items.append({"text": Loc.t("s_advanced"), "do": _goto.bind("graphics_adv")})
				items.append({"text": Loc.t("m_back"), "do": _goto.bind("settings")})
				return {"title": Loc.t("s_graphics").to_upper(), "items": items, "back": "settings", "foot": Loc.t("m_foot_set")}
			if Settings.lite:                      # (Matritellus Lite: only what is not the graphics' own, which stay Muy baja)
				items.append(flip.call("s_vsync", "vsync"))
				items.append(row.call("s_fps", Loc.t("s_nolimit") if cap == 0 else str(cap), "fps", Settings.FPS_CAPS.size()))
				items.append(row.call("s_fisica", pick.call("fisica", "s_fisica_v"), "fisica", 2))
				items.append(flip.call("s_medidor", "medidor"))
				items.append({"text": Loc.t("m_back"), "do": _goto.bind("graphics"), "size": 21})
				return {"title": Loc.t("s_advanced").to_upper(), "items": items, "back": "graphics", "foot": Loc.t("m_foot_set")}
			items.append(flip.call("s_vsync", "vsync"))
			items.append(row.call("s_fps", Loc.t("s_nolimit") if cap == 0 else str(cap), "fps", Settings.FPS_CAPS.size()))
			items.append(row.call("s_shadows", pick.call("shadows", "s_shadow_v"), "shadows", 4))
			items.append(row.call("s_textures", pick.call("textures", "s_low_high"), "textures", 3))
			items.append(row.call("s_draw", pick.call("draw", "s_draw_v"), "draw", 4))
			items.append(row.call("s_fx", pick.call("fx", "s_fx_v"), "fx", 3))
			items.append(row.call("s_aa", pick.call("aa", "s_aa_v"), "aa", 3))
			items.append(flip.call("s_ssao", "ssao"))
			items.append(flip.call("s_glow", "glow"))
			items.append(row.call("s_luz", pick.call("luz", "s_luz_v"), "luz", 3))
			items.append(row.call("s_scale", "%d %%" % Settings.SCALES[int(d["scale"])], "scale", Settings.SCALES.size()))
			items.append(flip.call("s_dynres", "dynres"))
			var ups: int = mini(int(d["upscale"]), Settings.upscalers() - 1)
			if Settings.upscalers() > 1:                  # (a phone has bilinear alone: no row to turn)
				items.append({"text": Loc.t("s_upscale"), "value": (Loc.t("s_upscale_v") as Array)[ups], "size": 19,
					"left": _step_upscale.bind(-1), "right": _step_upscale.bind(1)})
			items.append(flip.call("s_lod", "lod"))
			items.append(flip.call("s_occlusion", "occlusion"))
			items.append(flip.call("s_silent", "silent"))
			items.append(row.call("s_traffic", pick.call("traffic", "s_traffic_v"), "traffic", 2))
			items.append(row.call("s_gente", pick.call("gente", "s_gente_v"), "gente", 2))
			items.append(row.call("s_fisica", pick.call("fisica", "s_fisica_v"), "fisica", 2))
			items.append(flip.call("s_medidor", "medidor"))
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("graphics"), "size": 21})
			return {"title": Loc.t("s_advanced").to_upper(), "items": items, "back": "graphics", "foot": Loc.t("m_foot_set"), "window": 14}
		"settings":                                  # three pages: the graphics, the sound, and the playing itself (the user, 14 November 2026)
			items.append({"text": Loc.t("s_graphics"), "do": _goto.bind("graphics")})
			items.append({"text": Loc.t("s_sound"), "do": _goto.bind("sound")})
			items.append({"text": Loc.t("s_gameplay"), "do": _goto.bind("gameplay")})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind(_menu_root)})
			return {"title": Loc.t("m_settings").to_upper(), "items": items, "back": _menu_root, "foot": Loc.t("m_foot_set")}
		"sound":
			var d: Dictionary = Settings.data
			for vol in [["s_master", "master"], ["s_music", "music"], ["s_sfx", "sfx"]]:
				items.append({"text": Loc.t(vol[0]), "value": "%d / 10" % int(d[vol[1]]), "left": Settings.step.bind(vol[1], -1, 11), "right": Settings.step.bind(vol[1], 1, 11)})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("settings")})
			return {"title": Loc.t("s_sound").to_upper(), "items": items, "back": "settings", "foot": Loc.t("m_foot_set")}
		"gameplay":
			var d: Dictionary = Settings.data
			var li: int = maxi(0, Loc.LANGS.find(String(d["lang"])))    # (es → en → ja, round and round)
			var nl: int = Loc.LANGS.size()
			items.append({"text": Loc.t("s_lang"), "value": Loc.t("s_lang_" + String(d["lang"])),
				"left": _set_lang.bind(Loc.LANGS[(li - 1 + nl) % nl]), "right": _set_lang.bind(Loc.LANGS[(li + 1) % nl])})
			items.append({"text": Loc.t("s_fov"), "value": "%d°" % int(d["fov"]),
				"left": Settings.nudge.bind("fov", -5, Settings.FOV[0], Settings.FOV[1]), "right": Settings.nudge.bind("fov", 5, Settings.FOV[0], Settings.FOV[1])})
			items.append({"text": Loc.t("s_controls"), "do": _goto.bind("controls")})
			items.append({"text": Loc.t("s_dev"), "value": Loc.t("s_yes") if d.get("dev", false) else Loc.t("s_no"),
				"left": Settings.toggle.bind("dev"), "right": Settings.toggle.bind("dev")})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("settings")})
			return {"title": Loc.t("s_gameplay").to_upper(), "items": items, "back": "settings", "foot": Loc.t("m_foot_set")}
		"dev":                                       # the developer's tools (dev_* below)
			var yes := func(on: bool) -> String: return Loc.t("s_yes") if on else Loc.t("s_no")
			items.append({"text": Loc.t("dev_fps"), "value": yes.call(hud.fps_label.visible), "left": _dev_fps, "right": _dev_fps, "size": 21})
			items.append({"text": Loc.t("dev_hud"), "value": yes.call(dev_hud_key), "left": _dev_hud_key, "right": _dev_hud_key, "size": 21})
			items.append({"text": Loc.t("dev_money"), "do": _dev_money, "size": 21})
			items.append({"text": Loc.t("dev_pc"), "do": _dev_pc, "size": 21})
			items.append({"text": Loc.t("dev_minigames"), "do": _dev_minigames, "size": 21})
			items.append({"text": Loc.t("dev_heat"), "value": yes.call(not dev_no_heat), "left": _dev_heat, "right": _dev_heat, "size": 21})
			items.append({"text": Loc.t("dev_trust"), "value": yes.call(dev_trust), "left": _dev_trust_toggle, "right": _dev_trust_toggle, "size": 21})
			items.append({"text": Loc.t("dev_hour"), "do": _dev_hour, "size": 21})
			items.append({"text": Loc.t("dev_mission"), "do": _goto.bind("dev_missions"), "size": 21})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause"), "size": 21})
			return {"title": Loc.t("m_dev").to_upper(), "items": items, "back": "pause", "foot": Loc.t("m_foot")}
		"dev_missions":
			items.append(_plain(Loc.t("dev_sec_main"), 15))
			for m in Missions.main_missions():
				items.append({"text": Loc.t(m["title"]), "do": _dev_jump.bind(int(m["first"])), "size": 19})
			for group in DEV_OTHERS:                 # every other mission (the user, 21 Nov 2026: "que incluya todas las misiones")
				items.append(_plain(Loc.t(group[0]), 15))
				for e in group[1]:
					items.append({"text": Loc.t(e[1]), "do": _dev_side.bind(e[0]), "size": 19})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("dev"), "size": 19})
			return {"title": Loc.t("dev_mission").to_upper(), "items": items, "back": "dev", "foot": Loc.t("m_foot"), "window": 14}
		"controls":
			for a in Controls.REBINDABLE:
				items.append({"text": Loc.t("k_" + a), "value": Controls.key_name(a), "do": _start_rebind.bind(a), "size": 22})
			items.append({"text": Loc.t("k_reset"), "do": _reset_keys, "size": 22})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("gameplay"), "size": 22})
			items.append(_plain(Loc.t("k_pad"), 14))
			return {"title": Loc.t("k_title"), "sub": Loc.t("k_sub"), "items": items, "back": "gameplay", "foot": ""}
		"howto":
			for line in Loc.t("howto"):
				var text: String = line
				for a in Controls.REBINDABLE:
					text = text.replace("<" + a + ">", Controls.key_name(a))
				items.append(_plain(text, 16))
			items.append(back)
			return {"title": Loc.t("howto_title"), "items": items, "back": "main"}
		"credits":
			for line in Loc.t("credits"):
				items.append(_plain(line, 16))
			items.append(back)
			return {"title": Loc.t("credits_title"), "crest": true, "items": items, "back": "main"}
		"choice":
			var opts: Array = _choice.get("options", [])
			for k in range(opts.size()):
				if (opts[k][1] as Callable).is_valid():
					items.append({"text": opts[k][0], "do": _choose.bind(k)})
				else:
					items.append(_plain(opts[k][0], 20))
			return {"title": _choice.get("title", ""), "items": items, "foot": Loc.t("m_foot")}
		"log", "log_side", "log_bg", "log_games":
			return _agenda_page(id)
		"com_folk", "com_places", "log_gacha", "log_radio", "com_misc":
			return _comunidad_page(id)
		"log_folk":                              # (the Agenda's old neighbours' page: in the Comunidad since 30 Nov 2026)
			return _comunidad_page("com_folk")
		"minijuegos":
			items.append_array(_minigame_items())
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause")})
			return {"title": Loc.t("m_minigames").to_upper(), "items": items, "back": "pause", "foot": Loc.t("m_foot")}
		"pause":
			items.append({"text": Loc.t("m_resume"), "do": _close_pause})
			if coop:
				var is_split: bool = coop_local != null and coop_local.active
				items.append({"text": Loc.t("m_minigames"), "do": _goto.bind("minijuegos")})
				if not is_split:
					var p_cnt: int = 1 + (coop_mgr.peers.size() if coop_mgr != null else 0)
					items.append({"text": Loc.t("coop_players_btn") % [p_cnt, CoopNetS.MAX_PEERS], "do": _goto.bind("coop_players")})
					items.append({"text": Loc.t("coop_chat_btn"), "do": _goto.bind("coop_chat")})
				items.append({"text": Loc.t("coop_cfg_btn"), "do": _goto.bind("coop_cfg")})
				if comunidad.has_agenda():
					items.append({"text": Loc.t("m_comunidad"), "do": _goto.bind("com_folk")})
				items.append({"text": Loc.t("m_settings"), "do": _open_settings.bind("pause")})
				if Settings.data.get("dev", false):
					items.append({"text": Loc.t("m_dev"), "do": _goto.bind("dev")})
				if rescate != null and rescate.can():
					items.append({"text": Loc.t("m_stuck"), "do": _stuck})
				items.append({"text": Loc.t("m_bug"), "do": report_bug})
				items.append({"text": Loc.t("coop_leave"), "do": _goto.bind("quit_confirm")})
				var csub := ""
				if is_split:
					csub = Loc.t("coop_split_badge")
				elif coop_mgr != null:
					csub = "%s: %s" % [Loc.t("coop_room_code"), coop_mgr.room_code if coop_mgr.room_code != "" else Loc.t("coop_offline")]
				if _bug_note != "":
					csub = _bug_note if csub == "" else (csub + "  ·  " + _bug_note)
				return {"title": Loc.t("m_pause"), "sub": csub, "items": items, "back": _close_pause, "foot": Loc.t("m_foot")}
			if chavisca:                         # (no Agenda in the Modo Chavisca: its minigames, on a page of their own)
				items.append({"text": Loc.t("m_minigames"), "do": _goto.bind("minijuegos")})
			else:
				items.append({"text": Loc.t("m_log"), "do": _goto.bind("log")})
			if comunidad.has_agenda():               # (Tía Paca's, from the first talk; in the Golismeo from the start: comunidad.gd)
				items.append({"text": Loc.t("m_comunidad"), "do": _goto.bind("com_folk")})
			items.append({"text": Loc.t("m_save"), "do": _pause_save})
			items.append({"text": Loc.t("m_settings"), "do": _open_settings.bind("pause")})
			if Settings.data.get("dev", false):
				items.append({"text": Loc.t("m_dev"), "do": _goto.bind("dev")})
			if rescate != null and rescate.can():     # (stuck somewhere: 112 and the helicopter, rescate.gd)
				items.append({"text": Loc.t("m_stuck"), "do": _stuck})
			items.append({"text": Loc.t("m_bug"), "do": report_bug})
			items.append({"text": Loc.t("m_quit"), "do": _goto.bind("quit_confirm")})
			return {"title": Loc.t("m_pause"), "sub": _bug_note, "items": items, "back": _close_pause, "foot": Loc.t("m_foot")}
		"coop":
			var csub := ""
			if coop_mgr.status == "connecting":
				csub = Loc.t("coop_connecting")
			elif coop_mgr.status == "error" and coop_mgr.status_msg != "":
				csub = coop_mgr.status_msg
			items.append({"text": Loc.t("coop_create_btn"), "do": _coop_enter_create})
			items.append({"text": Loc.t("coop_join_btn"), "do": _coop_enter_join})
			items.append({"text": Loc.t("coop_split_btn"), "do": _coop_open_local_lobby})
			items.append({"text": Loc.t("m_settings"), "do": _goto.bind("coop_settings")})
			items.append(back)
			return {"title": Loc.t("menu_coop_t"), "sub": csub, "items": items, "back": "main", "foot": Loc.t("m_foot")}
		"coop_split":
			var sp_n: int = coop_mgr.split_players
			if OS.get_name() == "Android":
				items.append(_plain(Loc.t("coop_split_android_warn"), 16))
			items.append({"text": Loc.t("coop_split_start") % sp_n, "do": _coop_start_split})
			items.append({"text": Loc.t("coop_split_count") % sp_n, "do": func():
				coop_mgr.split_players = 2 if coop_mgr.split_players >= 4 else (coop_mgr.split_players + 1)
				coop_mgr.save_profile()
				menu.rebuild()})
			items.append({"text": Loc.t("coop_p1_char_btn") % coop_mgr.profile_name, "do": _goto.bind("coop_char")})
			for s in range(2, sp_n + 1):
				var lbl: String = (Loc.t("coop_p2_char_btn") % coop_mgr.local_name(2)) if s == 2 else (Loc.t("coop_px_char_btn") % [s, coop_mgr.local_name(s)])
				items.append({"text": lbl, "do": (func(slot_i: int):
					_coop_char_slot = slot_i
					_goto("coop_char_p2" if slot_i == 2 else "coop_char_local")).bind(s)})
			items.append({"text": Loc.t("coop_cfg_btn"), "do": _goto.bind("coop_cfg")})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop")})
			var sp_sub: String = coop_local.devices_summary(sp_n) if coop_local != null else ""
			return {"title": Loc.t("coop_split_t"), "sub": sp_sub, "items": items, "back": "coop", "foot": Loc.t("m_foot")}
		"coop_host":
			var hsub: String = Loc.t("coop_create_sub")
			if coop_mgr.status == "connecting":
				hsub = Loc.t("coop_connecting")
			elif coop_mgr.status == "error" and coop_mgr.status_msg != "":
				hsub = coop_mgr.status_msg
			items.append({"text": Loc.t("coop_host_relay"), "do": _coop_host_relay_flow})
			items.append({"text": Loc.t("coop_host_lan"), "do": _coop_host_lan_flow})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop")})
			return {"title": Loc.t("coop_create_t"), "sub": hsub, "items": items, "back": "coop", "foot": Loc.t("m_foot")}
		"coop_join":
			var jsub: String = Loc.t("coop_join_sub")
			if coop_mgr.status == "connecting":
				jsub = Loc.t("coop_connecting")
			elif coop_mgr.status == "error" and coop_mgr.status_msg != "":
				jsub = coop_mgr.status_msg
			items.append({"text": Loc.t("coop_join_code"), "do": _coop_join_code})
			items.append({"text": Loc.t("coop_join_lan"), "do": func():
				coop_mgr.start_lan_scan()
				_goto("coop_lan")})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop")})
			return {"title": Loc.t("coop_join_t"), "sub": jsub, "items": items, "back": "coop", "foot": Loc.t("m_foot")}
		"coop_lan":
			var found: Array = coop_mgr.scan_lan_rooms()
			if found.is_empty():
				items.append(_plain(Loc.t("coop_lan_none"), 18))
			else:
				for rm in found:
					var lbl := "%s (%s · %d/%d)" % [rm["name"], rm["addr"], rm["players"], rm["max"]]
					items.append({"text": lbl, "do": _coop_join_direct.bind(rm["addr"])})
			items.append({"text": Loc.t("coop_refresh"), "do": func(): menu.rebuild()})
			items.append({"text": Loc.t("coop_direct_ip"), "do": _coop_join_ip_prompt})
			items.append({"text": Loc.t("m_back"), "do": func():
				coop_mgr.stop_lan_scan()
				_goto("coop_join")})
			var lan_sub: String = Loc.t("coop_lan_sub")
			if coop_mgr.status == "connecting":
				lan_sub = Loc.t("coop_connecting")
			elif coop_mgr.status == "error" and coop_mgr.status_msg != "":
				lan_sub = coop_mgr.status_msg
			return {"title": Loc.t("coop_join_lan").to_upper(), "sub": lan_sub, "items": items, "back": func():
				coop_mgr.stop_lan_scan()
				_goto("coop_join"), "foot": Loc.t("m_foot")}
		"coop_char":
			items.append({"text": Loc.t("coop_char_edit"), "do": func():
				_coop_after_char = "coop"
				_coop_edit_character(1)})
			var imports: Array = coop_mgr.import_slots()
			for imp in imports:
				items.append({"text": Loc.t("coop_char_import") % imp["label"], "do": _coop_import_char.bind(imp, 1)})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop")})
			return {"title": Loc.t("coop_char_t"), "sub": "%s: %s" % [Loc.t("coop_you"), coop_mgr.profile_name], "items": items, "back": "coop", "foot": Loc.t("m_foot")}
		"coop_char_p2", "coop_char_local":
			if id == "coop_char_p2":
				_coop_char_slot = 2
			var edit_slot: int = clampi(_coop_char_slot, 2, 4)
			items.append({"text": Loc.t("coop_char_edit"), "do": func():
				_coop_after_char = "coop_split"
				_coop_edit_character(edit_slot)})
			var imports2: Array = coop_mgr.import_slots()
			for imp2 in imports2:
				items.append({"text": Loc.t("coop_char_import") % imp2["label"], "do": _coop_import_char.bind(imp2, edit_slot)})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop_split")})
			var c_title: String = Loc.t("coop_char_p2_t") if edit_slot == 2 else (Loc.t("coop_char_px_t") % edit_slot)
			return {"title": c_title, "sub": "%s: %s" % [Loc.t("coop_you"), coop_mgr.local_name(edit_slot)], "items": items, "back": "coop_split", "foot": Loc.t("m_foot")}
		"coop_settings":
			items.append({"text": Loc.t("coop_cfg_btn"), "do": _goto.bind("coop_cfg")})
			items.append({"text": Loc.t("coop_relay_btn"), "do": _coop_edit_relay})
			items.append({"text": Loc.t("coop_relay_reset_btn"), "do": _coop_reset_relay})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("coop")})
			return {"title": Loc.t("coop_settings_t"), "sub": "Relay: %s" % coop_mgr.relay_url, "items": items, "back": "coop", "foot": Loc.t("m_foot")}
		"coop_cfg":
			var can_edit: bool = (not coop) or (coop_local != null and coop_local.active) or (coop_mgr != null and coop_mgr.is_host)
			var c: Dictionary = coop_mgr.cfg
			var hr_vals := [9.5, 13.0, 17.5, 22.5]
			var hr_names := ["coop_hr_0", "coop_hr_1", "coop_hr_2", "coop_hr_3"]
			var cur_hr := 0
			var best_hd := INF
			for hi in range(hr_vals.size()):
				var d := absf(float(c.get("hour", 10.0)) - float(hr_vals[hi]))
				if d < best_hd:
					best_hd = d
					cur_hr = hi
			if can_edit:
				items.append({"text": Loc.t("coop_cfg_police"), "value": Loc.t("s_on" if bool(c.get("police", false)) else "s_off"),
					"left": func(): _coop_toggle_cfg("police"), "right": func(): _coop_toggle_cfg("police")})
				items.append({"text": Loc.t("coop_cfg_ff"), "value": Loc.t("s_on" if bool(c.get("friendly_fire", true)) else "s_off"),
					"left": func(): _coop_toggle_cfg("friendly_fire"), "right": func(): _coop_toggle_cfg("friendly_fire")})
				items.append({"text": Loc.t("coop_cfg_clock"), "value": Loc.t("coop_clk_run" if int(c.get("clock_speed", 1)) == 1 else "coop_clk_stop"),
					"left": func(): _coop_cycle_clock(), "right": func(): _coop_cycle_clock()})
				items.append({"text": Loc.t("coop_cfg_hour"), "value": Loc.t(hr_names[cur_hr]),
					"left": func(): _coop_cycle_hour(hr_vals, -1), "right": func(): _coop_cycle_hour(hr_vals, 1)})
				items.append({"text": Loc.t("coop_cfg_rain"), "value": Loc.t("s_on" if bool(c.get("rain", false)) else "s_off"),
					"left": func(): _coop_toggle_cfg("rain"), "right": func(): _coop_toggle_cfg("rain")})
				items.append({"text": Loc.t("coop_cfg_money"), "value": Loc.t("s_on" if bool(c.get("free_money", true)) else "s_off"),
					"left": func(): _coop_toggle_cfg("free_money"), "right": func(): _coop_toggle_cfg("free_money")})
			else:
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_police"), Loc.t("s_on" if bool(c.get("police", false)) else "s_off")], 20))
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_ff"), Loc.t("s_on" if bool(c.get("friendly_fire", true)) else "s_off")], 20))
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_clock"), Loc.t("coop_clk_run" if int(c.get("clock_speed", 1)) == 1 else "coop_clk_stop")], 20))
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_hour"), Loc.t(hr_names[cur_hr])], 20))
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_rain"), Loc.t("s_on" if bool(c.get("rain", false)) else "s_off")], 20))
				items.append(_plain("%s: %s" % [Loc.t("coop_cfg_money"), Loc.t("s_on" if bool(c.get("free_money", true)) else "s_off")], 20))
			var cfg_back := "pause" if coop else "coop_settings"
			items.append({"text": Loc.t("m_back"), "do": _goto.bind(cfg_back)})
			return {"title": Loc.t("coop_cfg_t"), "sub": Loc.t("coop_cfg_host_only" if not can_edit else "coop_cfg_sub"), "items": items, "back": cfg_back, "foot": Loc.t("m_foot")}
		"coop_players":
			items.append(_plain("%s (%s)" % [coop_mgr.profile_name, Loc.t("coop_you")], 20))
			if coop_mgr.peers.is_empty():
				items.append(_plain(Loc.t("coop_no_peers"), 17))
			else:
				for pid in coop_mgr.peers:
					var pd: Dictionary = coop_mgr.peers[pid]
					var where_lbl := ""
					var pset := String(pd.get("set", ""))
					if pset != "":
						where_lbl = " (" + Loc.t(pset) + ")"
					items.append({"text": "%s%s — %s" % [pd["name"], where_lbl, Loc.t("coop_track_peer")], "do": func():
						select_mission("coop:" + str(pid), false)
						_close_pause()})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause")})
			return {"title": Loc.t("coop_players_t"), "sub": "%s: %s" % [Loc.t("coop_room_code"), coop_mgr.room_code], "items": items, "back": "pause", "foot": Loc.t("m_foot")}
		"coop_chat":
			for ck in CoopNetS.CHAT_KEYS:
				var line := String(Loc.t(ck))
				items.append({"text": line, "do": func():
					coop_mgr.send_chat(ck)                 # (the key: each game says it in its own language)
					_close_pause()})
			items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause")})
			return {"title": Loc.t("coop_chat_t"), "items": items, "back": "pause", "foot": Loc.t("m_foot")}
		"quit_confirm":                          # (going on first, the main menu next, quitting last: the user, 28 Nov 2026, "Volver al menú principal cierra el juego" -- the rows overlap, and the one over it was "Salir del juego")
			items.append({"text": Loc.t("m_quit_stay"), "do": _goto.bind("pause")})
			items.append({"text": Loc.t("m_quit_menu"), "do": _quit_to_menu})
			items.append({"text": Loc.t("m_quit_game"), "do": _quit_app})
			return {"title": Loc.t("m_quit").to_upper(), "sub": Loc.t("m_quit_confirm"), "items": items, "back": "pause", "foot": Loc.t("m_foot")}
	return {"title": "", "items": [back]}

## the story or the Modo Chavisca: from here on the saves are that mode's
func _open_mode(free: bool) -> void:
	chavisca = free
	menu.open(_mode_page())

func _mode_page() -> String:
	return "chavisca" if chavisca else "story"

func _coop_toggle_cfg(key: String) -> void:
	var nc: Dictionary = coop_mgr.cfg.duplicate()
	nc[key] = not bool(nc.get(key, false))
	coop_mgr.apply_cfg(nc, true)

func _coop_cycle_clock() -> void:
	var nc: Dictionary = coop_mgr.cfg.duplicate()
	nc["clock_speed"] = 0 if int(nc.get("clock_speed", 1)) == 1 else 1
	coop_mgr.apply_cfg(nc, true)

func _coop_cycle_hour(vals: Array, step: int) -> void:
	var cur := float(coop_mgr.cfg.get("hour", 10.0))
	var best := 0
	var bd := INF
	for i in range(vals.size()):
		var d := absf(cur - float(vals[i]))
		if d < bd:
			bd = d
			best = i
	var nxt: float = float(vals[posmod(best + step, vals.size())])
	coop_mgr.apply_hour_now(nxt)

## Co-op: where each player starts, spread along the pavement of your street instead of all on one spot (the user,
## 5 Dec 2026: «quitamos el ajuste de Alemania 5, que los jugadores spawneen en distintos puntos de la calle»):
## 0 is in front of your door, then COOP_SPREAD m one way, as far the other, twice as far one way...
const COOP_SPREAD := 9.0
func coop_street_spot(k: int) -> Vector2:
	if k <= 0:
		return _home_pavement
	var r := MapData.nearest_road(_home_pavement, true)
	if r.is_empty():
		return _home_pavement
	var u: Vector2 = r["u"]
	var off: float = COOP_SPREAD * float((k + 1) >> 1) * (1.0 if k % 2 == 1 else -1.0)
	return _pavement(_home_pavement + u * off)

func _coop_return_to_menu(page: String) -> void:
	_leave_game()
	_cancel_title_seq(true)
	phase = "title"
	_title_pan = 0.0
	hud.fade.modulate.a = 0.0
	menu.open(page)

func _coop_enter_create() -> void:
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_after_char = ""
	_coop_pending_arg = ""
	if coop_mgr != null and coop_mgr.status == "error":
		coop_mgr.status = ""
		coop_mgr.status_msg = ""
	menu.open("coop_host")

func _coop_enter_join() -> void:
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_after_char = ""
	_coop_pending_arg = ""
	if coop_mgr != null and coop_mgr.status == "error":
		coop_mgr.status = ""
		coop_mgr.status_msg = ""
	menu.open("coop_join")

func _coop_host_relay_flow() -> void:
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_pending_arg = ""
	_coop_after_char = "__host_relay__"
	_coop_edit_character(1)

func _coop_host_lan_flow() -> void:
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_pending_arg = ""
	_coop_after_char = "__host_lan__"
	_coop_edit_character(1)

func _coop_open_local_lobby() -> void:
	_cancel_title_seq(true)
	menu.close()
	coop_lobby.open(Controls.last_input_dev, _coop_lobby_start, _coop_lobby_cancel)

func _coop_lobby_start(devs: Array) -> void:
	if coop_mgr != null:
		coop_mgr.split_players = clampi(devs.size(), 2, 4)
	_coop_split_devs = devs.duplicate()
	_coop_split_total = devs.size()
	_coop_pending_arg = ""
	_coop_after_char = "__split_launch__"
	_coop_edit_character(1)

func _coop_lobby_cancel() -> void:
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_pending_arg = ""
	menu.open("coop")

func _coop_cancel_creator() -> void:
	var prev_after := _coop_after_char
	var was_split := _coop_split_total > 1
	_coop_editing_char = false
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_editing_slot = 1
	_coop_after_char = ""
	_coop_pending_arg = ""
	hud.hide_creator()
	_hide_easel()
	if was_split:
		_leave_game()
		_cancel_title_seq(true)
		phase = "title"
		_title_pan = 0.0
		hud.fade.modulate.a = 0.0
		_coop_open_local_lobby()
		return
	var back_page := "coop"
	if prev_after in ["__host_relay__", "__host_lan__"]:
		back_page = "coop_host"
	elif prev_after == "__join_code__":
		back_page = "coop_join"
	elif prev_after == "__join_direct__":
		back_page = "coop_lan"
	_coop_return_to_menu(back_page)

func _coop_host_relay() -> void:
	coop_mgr.host_relay(coop_mgr.relay_url, _coop_start_world)
	menu.rebuild()

func _coop_host_lan() -> void:
	var p: int = coop_mgr.host_direct(CoopNetS.DEFAULT_PORT, _coop_start_world)
	if p < 0:
		menu.rebuild()

func _coop_join_code() -> void:
	coop_ui.open(Loc.t("coop_join_t"), Loc.t("coop_code_hint"), coop_mgr.last_code, 8, true, func(code: String):
		if code == "":
			return
		_coop_split_total = 0
		_coop_split_devs = []
		_coop_pending_arg = code
		_coop_after_char = "__join_code__"
		_coop_edit_character(1))

func _coop_join_code_now(code: String) -> void:
	coop_mgr.join_relay(coop_mgr.relay_url, code, _coop_start_world)
	menu.rebuild()

func _coop_join_direct(addr: String) -> void:
	coop_mgr.stop_lan_scan()
	_coop_split_total = 0
	_coop_split_devs = []
	_coop_pending_arg = addr
	_coop_after_char = "__join_direct__"
	_coop_edit_character(1)

func _coop_join_direct_now(addr: String) -> void:
	coop_mgr.stop_lan_scan()
	coop_mgr.join_direct(addr, _coop_start_world)
	menu.rebuild()

func _coop_join_ip_prompt() -> void:
	coop_ui.open(Loc.t("coop_direct_ip"), Loc.t("coop_ip_hint"), coop_mgr.direct_ip, 64, false, func(addr: String):
		if addr == "":
			return
		_coop_join_direct(addr))

func _coop_edit_relay() -> void:
	coop_ui.open(Loc.t("coop_relay_btn"), Loc.t("coop_relay_hint"), coop_mgr.relay_url, 128, false, func(url: String):
		if url.strip_edges() == "":
			_coop_reset_relay()
			return
		coop_mgr.relay_url = CoopNetS._normalize_ws_url(url)
		coop_mgr.save_profile()
		menu.rebuild())

func _coop_reset_relay() -> void:
	coop_mgr.relay_url = CoopNetS.DEFAULT_RELAY_URL
	coop_mgr.save_profile()
	if hud != null:
		hud.toast(Loc.t("coop_relay_reset_ok"), 2.5, true)
	menu.rebuild()

func _coop_start_split(assigned_devs: Array = []) -> void:
	coop_mgr.disconnect_net()
	coop_mgr.is_host = true
	var use_devs: Array = assigned_devs if not assigned_devs.is_empty() else _coop_split_devs
	var cnt: int = clampi(use_devs.size() if not use_devs.is_empty() else coop_mgr.split_players, 2, 4)
	coop_mgr.split_players = cnt
	_coop_start_world()
	if coop_local != null:
		coop_local.start(cnt, use_devs)
	hud.set_objective(_tag(), _coop_obj_text())

func _coop_edit_character(slot := 1) -> void:
	_cancel_title_seq(true)
	_coop_editing_char = true
	_coop_editing_slot = slot
	menu.close()
	hud.ov_logo.visible = false
	hud.hide_overlay()
	hud.fade.modulate.a = 0.0
	look_sel = coop_mgr.local_look_sel(slot)
	_apply_look()
	_start_creator()

func _coop_import_char(slot_info: Dictionary, slot := 1) -> void:
	var nm := String(slot_info["name"]).substr(0, 16)
	var lk: Array = (slot_info["look"] as Array).duplicate()
	coop_mgr.set_local_profile(slot, nm, lk)
	hud.toast(Loc.t("coop_char_imported") % coop_mgr.local_name(slot), 3.0, true)
	menu.open("coop_split" if slot >= 2 else "coop")

func _coop_obj_text() -> String:
	if coop_local != null and coop_local.active:
		return "%s\n%s" % [(Loc.t("coop_split_badge") % coop_local.player_count), Loc.t("obj_coop_mode")]
	if coop_mgr != null and coop_mgr.room_code != "":
		return "%s: %s\n%s" % [Loc.t("coop_room_code"), coop_mgr.room_code, Loc.t("obj_coop_mode")]
	return Loc.t("obj_coop_mode")

func _coop_start_world() -> void:
	_cancel_title_seq(true)
	coop = true
	chavisca = true
	coop_mgr.active = true
	menu.close()
	hud.ov_logo.visible = false
	hud.hide_overlay()
	weekday = 0
	unlocked = {}
	stats = {}
	stats["nombre"] = coop_mgr.profile_name
	look_sel = coop_mgr.profile_look_sel.duplicate()
	_apply_look()
	padron.plaque()
	stats["armario"] = Creator.wardrobe_from(look_sel)
	day_n = 0
	folk.reset()
	comunidad.fresh(false)
	recalls = []
	comida.reset()
	set_time(float(coop_mgr.cfg.get("hour", 10.0)))
	start_game(_idx("tbc"))
	if coop_mgr.my_id > 1:                   # (online: each one who joins on their own spot of the street; the host at the door)
		player.p = coop_street_spot(((coop_mgr.my_id - 2) % 7) + 1)
		player.sync()
		player.reset_physics_interpolation()
	coop_mgr.register_cars()
	coop_mgr.apply_cfg(coop_mgr.cfg, false)
	coop_mgr.apply_house_state(5)            # (the house always as it ends up: no setting for it any more)
	coop_mgr.ensure_peer_avatars()
	if coop_mgr.is_host:
		coop_mgr.send_env(true)
	if coop_mgr.room_code != "":
		hud.toast(Loc.t("coop_room_ready") % coop_mgr.room_code, 5.0)
	else:
		hud.toast(Loc.t("coop_room_joined"), 4.0)

func _menu_new() -> void:
	for i in range(3):
		if _load_slot(i) == null:
			_new_game(i)
			return
	menu.open("newslot")           # all three taken: ask which one to overwrite

## The big map: the game stands still while it is open, and it is moved about and zoomed with the sticks -- the left
## moves it, the right zooms it (or WASD and the wheel; on a phone the stick and a drag on the right). The photos of who
## has a mission for you stay the same size however close it is (the user, 15 November 2026).
const MAP_ZOOM_MAX := 8.0
var map_pin = null              # your own marker on the big map (Vector2), or null
var track_pick := "auto"        # "auto" | "none" | "giver:<id>" | "npc:<id>" — mission (or neighbour) selected from the big map
var map_view := 0               # the big map's view: 0 misiones, 1 vecinos (mapa_vistas.gd); kept from one opening to the next
var _raw_beacon := false
var _map_mouse_was := Input.MOUSE_MODE_CAPTURED
var _track_off_at := ""         # the step the guide was switched off on (_step_key): the next one turns it back on
## The big map's list goes by the row picked: whatever is lit is what the arrow takes you to. "Poner marcador en la cruz"
## lets go of the list and leaves you free to move the cross where you like: Aceptar puts the marker there, Atrás goes
## back to the list (the user, 30 Nov 2026: "Yo haría que vaya solo por selección y si usar Poner marcador en cruz te
## quite la selección y te deje libre para poner el marcador donde quieras. Saldríamos de este modo con 'atrás'").
var map_marking := false

## which step of what you are doing now: the story's step and the errand's stage. The user (30 Nov 2026): "Si quitas del
## mapa el seguimiento de una misión, pasar al siguiente paso no la reactiva (Ej: quité el seguimiento de Maruja antes de
## aceptar su misión y luego el mapa no me mostraba el camino al tanatorio)": "Ninguna" lasts as long as the step does.
func _step_key() -> String:
	var k := "%d" % si
	if side != null:
		k += "|%s|%s|%s" % [side.get("id", ""), side.get("kind", ""), side.get("stage", "")]
	return k

func _track_wake() -> void:
	if track_pick == "none" and _step_key() != _track_off_at:
		track_pick = "auto"
		if hud != null:
			hud.bigmap.tracked_id = track_pick

func _guide_target():
	guide_door = false
	if track_pick == "none":
		return null
	if track_pick == "pin":                      # (your own marker on the big map)
		if map_pin != null:
			return map_pin
		track_pick = "auto"
	if track_pick.begins_with("giver:"):
		var gid := track_pick.substr(6)
		var n = named.get(gid)
		if n != null and is_instance_valid(n) and marcas != null and (n in marcas._list):
			var r = vip.door_out if gid == "vip" and vip != null else _reach(n.p)
			guide_door = r != n.p
			return r
		track_pick = "auto"
	if track_pick.begins_with("npc:"):            # (somebody picked in the Vecinos view: wherever they are now)
		var nb = named.get(track_pick.substr(4))
		if nb != null and is_instance_valid(nb) and not nb.away:
			var rn: Vector2 = mapa_vistas.where(nb)
			guide_door = rn != nb.p
			return rn
		track_pick = "auto"
	if track_pick.begins_with("coop:") and coop and coop_mgr != null:
		var cpid := int(track_pick.substr(5))
		if coop_mgr.peers.has(cpid):
			var pd: Dictionary = coop_mgr.peers[cpid]
			var pset := String(pd.get("set", ""))
			var cp: Vector2 = pd["p"] if pset == coop_mgr.my_set_id() else coop_mgr.set_pos_of(pset, pd["p"])
			guide_door = pset != "" and pset != coop_mgr.my_set_id()
			return cp
		track_pick = "auto"
	if track_pick == "casa":                      # (La herencia de la Eufrasia: the nearest cash machine, as you go)
		var atm = fondo_casa.nearest_atm(player.p if in_car == null else in_car.p) if fondo_casa != null and fondo_casa.trackable() else null
		if atm != null:
			var ra = _reach(atm)
			guide_door = ra != atm
			return ra
		track_pick = "auto"
	var r = _reach(target)
	guide_door = target != null and r != target
	return r

## A place inside a shop's set, off the map, seen from the town: the shop's door in the street (entradas.gd way_to;
## the Thursday ham for Edmundo at the bank sent you 2 km out into the fields). Indoors, the place itself.
func _reach(p):
	if p == null or indoors or entradas == null:
		return p
	return entradas.way_to(p)

func _follow_casa() -> void:
	select_mission("casa", false)
	hud.toast(Loc.t("t_casa_follow"), 3.0)

func _map_missions() -> Array:
	if map_view > 0:                             # (the Vecinos view: its people, mapa_vistas.gd)
		return mapa_vistas.rows(map_view)
	var out: Array = [{"id": "none", "label": Loc.t("map_track_none"), "p": null}]
	if side != null:
		var lbl := String(hud.obj_text.text) if hud != null and hud.obj_text.text != "" else String(Loc.t("map_track_active"))
		out.append({"id": "auto", "label": lbl, "p": _reach(target)})
	elif phase == "play" and target != null:
		var s: Dictionary = steps[si] if si >= 0 and si < steps.size() else {}
		var lbl := String(Loc.t(s["card"])) if s.has("card") else (String(hud.obj_text.text) if hud != null and hud.obj_text.text != "" else String(Loc.t("map_track_active")))
		out.append({"id": "auto", "label": lbl, "p": _reach(target)})
	if marcas != null:
		for n in marcas.givers():
			var np: Vector2 = vip.door_out if n.id == "vip" and vip != null else _reach(n.p)
			out.append({"id": "giver:" + n.id, "label": n.shown_name(), "p": np})
	if fondo_casa != null and fondo_casa.trackable():
		var atm = fondo_casa.nearest_atm(player.p if in_car == null else in_car.p)
		if atm != null:
			out.append({"id": "casa", "label": Loc.t("casa_title"), "p": _reach(atm)})
	if map_pin != null:
		out.append({"id": "pin", "label": Loc.t("map_pin"), "p": map_pin})
	if coop and coop_mgr != null:
		for pid in coop_mgr.peers:
			var pd: Dictionary = coop_mgr.peers[pid]
			var pset := String(pd.get("set", ""))
			var cp: Vector2 = pd["p"] if pset == coop_mgr.my_set_id() else coop_mgr.set_pos_of(pset, pd["p"])
			out.append({"id": "coop:" + str(pid), "label": String(pd["name"]), "p": cp})
	out.append({"id": "pin_here", "label": Loc.t("map_pin_here"), "p": null})
	return out

## your marker, where the big map's cross is (or where you clicked on it), and the arrow to it
func put_pin(at: Vector2) -> void:
	map_pin = at
	track_pick = ""                              # (so that select_mission takes it, not drops it)
	select_mission("pin")
	if map_open:
		hud.bigmap.missions = _map_missions()
		for i in range(hud.bigmap.missions.size()):
			if String(hud.bigmap.missions[i]["id"]) == "pin":
				hud.bigmap.map_sel = i
		hud.bigmap.queue_redraw()
	Sfx.beep(700.0, 0.05, 2, -16.0)

func select_mission(id: String, toggle := true, quiet := false) -> void:
	if id == "pin_here":
		if map_open:
			_map_mark(true)
		else:
			put_pin(hud.bigmap.cross())
		return
	if toggle and id == track_pick and id != "none":
		track_pick = "none"
	else:
		track_pick = id
	if track_pick == "none":
		_track_off_at = _step_key()
	var gt = _guide_target()
	beacon.visible = track_pick == "auto" and target != null and _raw_beacon
	if gt == null:
		MapData.clear_route()
	else:
		MapData.set_route_target(gt)
	if hud != null:
		hud.minimap.target = gt
		hud.bigmap.target = gt
		hud.minimap.target_door = guide_door
		hud.bigmap.target_door = guide_door
		hud.bigmap.tracked_id = track_pick
		var ms := _map_missions()
		hud.bigmap.missions = ms
		for i in range(ms.size()):
			if String(ms[i]["id"]) == track_pick:
				hud.bigmap.map_sel = i
				break
		hud.bigmap.queue_redraw()
		hud.minimap.queue_redraw()
		if quiet:
			pass
		elif track_pick == "none":
			hud.toast(Loc.t("t_track_off"), 2.2)
		else:
			var picked_lbl := ""
			for m in ms:
				if String(m["id"]) == track_pick:
					picked_lbl = String(m["label"])
					break
			if picked_lbl != "":
				hud.toast(Loc.t("t_track_on") % picked_lbl, 2.2)
	if not quiet:
		Sfx.beep(680.0 if track_pick != "none" else 420.0, 0.06, 1, -16.0)

## the marker's mode on the big map: the list let go, the cross yours to move (the stick or WASD; at any zoom)
func _map_mark(on: bool) -> void:
	map_marking = on
	var mm = hud.bigmap
	mm.marking = on
	if on:
		mm.map_sel = -1
		mm.zoom = maxf(mm.zoom, 2.0)             # (a closer look, to put it on the right street)
	else:
		mm.map_sel = 0
		for i in range(mm.missions.size()):
			if String(mm.missions[i]["id"]) == track_pick:
				mm.map_sel = i
				break
	mm.queue_redraw()
	Sfx.beep(560.0 if on else 440.0, 0.05, 1, -18.0)

## the keys while you move the cross: Aceptar puts the marker, Atrás (Esc, B) goes back to the list; the map's own key
## and Pausa still close the map. Everything else is the cross's.
func _map_mark_input(e: InputEvent) -> bool:
	if e.is_action_pressed("m_back"):
		_map_mark(false)
		return true
	if e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
		_map_mark(false)
		put_pin(hud.bigmap.cross())
		return true
	var click_at = null
	if e is InputEventScreenTouch and e.pressed:
		click_at = e.position
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		click_at = e.position
	if click_at != null and Touch.on and Touch.blocks_tap(click_at):
		click_at = null
	if click_at != null:
		var ri: int = hud.bigmap.row_at(click_at)    # (a row of the list: back to it, and that row taken)
		if ri >= 0 and ri < hud.bigmap.missions.size():
			var rid := String(hud.bigmap.missions[ri]["id"])
			if rid != "pin_here":
				_map_mark(false)
				hud.bigmap.map_sel = ri
				select_mission(rid, false)
			return true
		var w = hud.bigmap.world_at(click_at)
		if w != null:
			_map_mark(false)
			put_pin(w)
		return true
	if e.is_action_pressed("map") or e.is_action_pressed("pause"):
		return false
	return e is InputEventKey or e is InputEventJoypadButton or e is InputEventJoypadMotion

func _set_map(open: bool) -> void:
	if open == map_open:
		return
	map_open = open
	hud.bigmap.visible = open
	if map_marking:
		map_marking = false
		hud.bigmap.marking = false
	if open:                                     # (the shops' marks at once: the map's tick may not run while it is open)
		hud.bigmap.saffron_shops = azafran.marks() if azafran != null else []
		hud.bigmap.clothes_shops = tiendas_ropa.marks() if tiendas_ropa != null else []
	if not _coop_live_net():
		_hold_world(open)
	if open:
		Controls.menu_stick_on = true
		_map_mouse_was = Input.mouse_mode
		if not Touch.on:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var mm = hud.bigmap
		for key in ["center", "heading", "target", "cars", "cops", "repairs", "ramps", "givers", "blink", "spray", "race_route", "race_cars", "coop_players"]:
			mm.set(key, hud.minimap.get(key))
		mm.target = _guide_target()
		mm.target_door = guide_door
		mm.missions = _map_missions()
		mm.tracked_id = track_pick
		mm.map_sel = 0
		for i in range(mm.missions.size()):
			if String(mm.missions[i]["id"]) == track_pick:
				mm.map_sel = i
				break
		mm.zoom = 1.0
		mm.pan = Vector2.ZERO
		mm.view = map_view
		mm.people = mapa_vistas.marks(map_view) if map_view > 0 else []
		_trig_down = [Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > 0.3, Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.3]      # (opened with the pedal down: not a press)
		mm.queue_redraw()
	else:
		if not paused and not Touch.on:
			Input.mouse_mode = _map_mouse_was
	Touch._context_tick()

## the big map's view, one way or the other round them (mapa_vistas.gd); the list on the left is the view's
func set_map_view(v: int) -> void:
	map_view = posmod(v, MapaVistasS.VIEWS)
	var mm = hud.bigmap
	mm.view = map_view
	mm.people = mapa_vistas.marks(map_view) if map_view > 0 else []
	mm.missions = _map_missions()
	mm.map_sel = 0
	for i in range(mm.missions.size()):
		if String(mm.missions[i]["id"]) == track_pick:
			mm.map_sel = i
			break
	mm.queue_redraw()
	Sfx.beep(600.0 + 90.0 * map_view, 0.04, 1, -18.0)

func _map_zoom(by: float) -> void:
	var mm = hud.bigmap
	mm.zoom = clampf(mm.zoom * by, 1.0, MAP_ZOOM_MAX)
	if mm.zoom <= 1.001 and not map_marking:     # (moving the cross: it stays where you have put it)
		mm.pan = Vector2.ZERO                    # (all of it on the screen again: in the middle)
	mm.queue_redraw()

## the stick (and WASD) moves the map now: zoomed in, or moving the cross
func map_pans() -> bool:
	return hud.bigmap.zoom > 1.001 or map_marking

func _map_nav(dt: float) -> void:
	var mm = hud.bigmap
	var move := Input.get_vector("left", "right", "forward", "back", 0.25)
	var stick := Controls.look_stick()
	var drag: Vector2 = Touch.take_look() if Touch.on else Vector2.ZERO
	var zoom_by := -stick.y * dt * 2.2 - drag.y * 0.006
	if absf(zoom_by) > 0.0001:
		_map_zoom(exp(zoom_by))
	if move.length() > 0.05 and map_pans():
		var half := Vector2(MapData.xmax - MapData.xmin, MapData.zmax - MapData.zmin) / 2.0
		mm.pan = (mm.pan + move * dt * 900.0 / mm.zoom).clamp(-half, half)
		mm.queue_redraw()

# ---------- developer mode (the user, 15 November 2026): off unless switched on in Ajustes > Gameplay; its page is in
# the pause menu. Tools for trying the game out from inside it.
var dev_no_heat := false                # the police take no notice of anything
var dev_trust := false                  # +100 trust with whoever you talk to
var dev_hud_key := false                # developer option: Select (pad) / ºª (keyboard) toggles HUD
var hud_hidden := false
var _fps_was_on := false
const CAR_IDLE_SECS := 5.0
var _car_idle_t := 0.0
var _car_idle_on := false        # standing by: in a car (CAR_IDLE_SECS) or, with standby_on, on foot (FOOT_IDLE_SECS)
# Standing by on foot as in a car, and a camera of its own for both (the user, 28 Nov 2026: "estar quieto con el
# personaje también ... que la cámara se ponga en modo cinemático y cambie cada x segundos hasta que vuelvas a moverte")
const FOOT_IDLE_SECS := 6.0
const IDLE_CUT := 6.0            # how long a standby shot lasts before the next
var standby_on := not OS.get_cmdline_user_args().has("--selftest")     # (off in the self-test, which stands still a lot, but where it tests them)
var _idle_shot: Array = []       # [from_a, from_b]: the standby shot on screen, a slow glide from one to the other
var _idle_shot_t := 0.0
var _idle_style := 0

func _reset_car_idle() -> void:
	_car_idle_t = 0.0
	_idle_shot = []
	if _car_idle_on:
		_car_idle_on = false
		hud.set_car_idle(false)

## nothing on screen you have to keep an eye on (a clock running, the kebab man's temper, the speed limit): only then
## does standing still put you on standby
func _standby_calm() -> bool:
	return not hud.timer_slot.visible and not hud.suspicion_slot.visible and not hud.limit_slot.visible

## on foot: standing still for FOOT_IDLE_SECS, with nothing going on, does what sitting still in a car does
func _foot_idle_tick(dt: float, moving: bool, frozen: bool) -> void:
	_look_idle += dt
	var still: bool = standby_on and not moving and not frozen and not hud_hidden and (phase == "play" or phase == "free") and phone_call == null \
		and not indoors and _ask == null and comida.faint == null and not motin.busy() and player.on_car == null and _look_idle > 0.3 and not foot_fp() \
		and not Input.is_action_pressed("handbrake") and not Input.is_action_pressed("punch") and _standby_calm()
	if still:
		_car_idle_t += dt
		if not _car_idle_on and _car_idle_t >= FOOT_IDLE_SECS:
			_car_idle_on = true
			hud.set_car_idle(true, false, false, true)
	else:
		_reset_car_idle()

## the standby camera: a shot of you (or of the car) from round about, gliding slowly, and every IDLE_CUT seconds a
## cut to another, until you move
func _idle_camera(dt: float, pp: Vector2) -> void:
	cam.near = 0.3
	if in_car != null:
		in_car.set_driver_head_visible(true)
	var focus: Vector3 = (in_car.global_position + Vector3(0.0, 1.0, 0.0)) if in_car != null else Vector3(pp.x, _feet_y() + 1.35, pp.y)
	_idle_shot_t += dt
	if _idle_shot.is_empty() or _idle_shot_t >= IDLE_CUT:
		_idle_shot = _pick_idle_shot(focus, in_car.h if in_car != null else player.h)
		_idle_shot_t = 0.0
		cam_look = focus
	var k := smoothstep(0.0, 1.0, _idle_shot_t / IDLE_CUT)
	cam_pos = (_idle_shot[0] as Vector3).lerp(_idle_shot[1], k)
	cam_look = cam_look.lerp(focus, 1.0 - exp(-6.0 * dt))
	shake = maxf(0.0, shake - dt * 2.2)
	cam.position = cam_pos
	if cam.position.distance_to(cam_look) > 0.1:
		cam.look_at(cam_look)
	comida.tilt(cam)

## the next standby shot round `focus`, facing `h`: [from_a, from_b], kept clear of walls (scene_shot)
func _pick_idle_shot(focus: Vector3, h: float) -> Array:
	var f := Vector2(sin(h), cos(h))
	var r := Vector2(-f.y, f.x)
	var k := 2.3 if in_car != null else 1.0      # (a car is a bigger thing to frame)
	var gp := Vector2(focus.x, focus.z)
	var shots: Array = [                         # [ahead, to the side, height] where the glide starts and where it ends
		[[3.4, 1.8, 0.9], [2.8, 2.7, 1.1]],      # in front, low, a little to one side, turning slowly round
		[[-7.0, 6.0, 6.5], [-5.0, 7.5, 6.0]],    # high and wide, over the shoulder
		[[0.6, -4.6, 1.5], [-0.6, -4.2, 1.6]],   # side on
		[[-12.0, -7.0, 3.2], [-10.5, -8.5, 3.6]],    # far off: the street round you
		[[-2.6, 1.0, 0.45], [-3.1, 1.5, 0.55]],  # from the ground behind, looking up
	]
	_idle_style = (_idle_style + 1) % shots.size()
	var ends: Array = []
	for e in shots[_idle_style]:
		var q: Vector2 = gp + f * float(e[0]) * k + r * float(e[1]) * k
		ends.append(Vector3(q.x, MapData.height(q) + float(e[2]) + (k - 1.0) * 0.8, q.y))
	return scene_shot(focus, ends[0], ends[1], 0.45)
func _dev_fps() -> void:
	hud.fps_label.visible = not hud.fps_label.visible
	_fps_was_on = hud.fps_label.visible

func _dev_hud_key() -> void:
	dev_hud_key = not dev_hud_key
	if not dev_hud_key and hud_hidden:
		set_hud_hidden(false)

func _is_hud_toggle_event(e: InputEvent) -> bool:
	if not Settings.data.get("dev", false):
		return false
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode == KEY_QUOTELEFT or e.keycode in [KEY_QUOTELEFT, KEY_SECTION, 0xBA] or e.unicode in [0xBA, 0xAA]:
			return true
	if dev_hud_key and e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_BACK:
		return true
	return false

func set_hud_hidden(on: bool) -> void:
	if on == hud_hidden:
		return
	hud_hidden = on
	if on:
		_reset_car_idle()
		_fps_was_on = hud.fps_label.visible
		hud.play_ui.visible = false
		hud.fps_label.visible = false
		arrow.visible = false
		beacon.visible = false
	else:
		if phase in ["play", "free", "talking", "boxing"]:
			hud.play_ui.visible = true
		hud.fps_label.visible = _fps_was_on
		beacon.visible = track_pick == "auto" and target != null and _raw_beacon
	if Touch.on:
		Touch._context_tick()

func _dev_money() -> void:
	money += 10000                               # (10.000 since 21 Nov 2026: the house costs tens of thousands)
	comunidad.rebase()                           # (not earned)
	_refresh_counts()

## +50 P.C. (the user, 28 Nov 2026: "Añadir +50 P.C. en el modo desarrollador"); before Alberto has told you about them
## they are kept on account, as a side mission's are, and paid when he does
func _dev_pc() -> void:
	add_pc(50, true)
	Sfx.jingle([659, 880], 0.06)

func _dev_minigames() -> void:
	for id in Missions.MINIGAMES:
		_unlock(id)

func _dev_heat() -> void:
	dev_no_heat = not dev_no_heat
	if dev_no_heat:
		police.reset()

func _dev_trust_toggle() -> void:
	dev_trust = not dev_trust

func _dev_hour() -> void:
	set_time(fmod(clock + 3.0, 24.0))

## straight to the start of a mission of the story (from the developer's page)
func _dev_jump(first: int) -> void:
	_close_pause()
	_save(first)
	start_game(first)

## The developer's page lists every mission, not only the story's: [section, [[id, title key], ...]]
const DEV_OTHERS := [
	["dev_sec_side", [["menu", "josefa_menu_title"], ["luis", "luis_title"], ["jueves", "ham_title"], ["chiki", "chiki_title"],
		["recress", "rec_title"], ["ajedrez", "aj_title"], ["tomasa", "tomasa_title"], ["pili", "pili_title"], ["javi", "reg_javi"]]],
	["dev_sec_after", [["vizum", "reg_vizum"], ["koke", "mg_kokas"], ["xandro", "xandro_story_title"], ["eco", "eco_title"], ["cuartos", "mg_apuestas"]]],      # (the user, 28 Nov 2026: "Faltan misiones ... como la de el Cuartos o Koke")
	["dev_sec_bg", [["casa", "casa_title"], ["obras", "dev_obras"], ["azafran", "log_saffron_title"], ["cacas", "reg_cacas"]]],      # (every entry of the register has its jump: data/misiones.json "dev", tools/misiones.py checks it)
	["dev_sec_jobs", [["faenas", "n_faenas"], ["pedido", "faena_title_pedido"]]],
]

## Who has Josefa's errands for you (marcas.gd asks it, in the register's order: data/misiones.json "menu", script
## "game"): Josefa, while her menu is to be had; while hers or the Thursday ham is under way, whoever it has you see
## (Henry for the ham, then whoever it is for)
func givers(free_hands: bool) -> Array:
	var out: Array = []
	if free_hands and not stats.has("menu_done") and negocio("informatica") and named.has("josefa"):
		out.append(named["josefa"])
	if side != null and side.get("id", "") in ["menu", "ham"]:
		var stage: String = String(side.get("stage", ""))
		var who = named.get("henry") if stage == "fetch" else (null if stage == "bat" else named.get(String(side.get("who", ""))))
		if who != null:
			out.append(who)
	return out

## the stats of the story after the bridge (Koke, Xandro, El Ecoletas), cleared before a jump into it
const DEV_AFTER_KEYS := ["koke", "koke_ok", "koke_done_h", "koke_dia", "xandro_intro", "xandro_called", "xandro_paid", "xandro_won", "xandro_dia",
	"eco_seen", "eco_called", "eco_met", "eco_on", "eco_masks", "eco_done", "cuartos"]

## Straight to a mission off the story: the story done (free roam after the bridge), whatever that mission needs
## opened and not yet done, the time it wants, and you beside whoever gives it. Saved as it is, like a jump in the story.
func _dev_side(id: String) -> void:
	_close_pause()
	if in_car != null:
		_reset_car_idle()
		in_car.set_speed(Vector2.ZERO)
		_exit_car()
	if indoors:
		entradas.leave()
	side = null
	stats["puente"] = true
	if not stats.has("puente_h"):
		stats["puente_h"] = llamadas.now() - 3.0
	if not stats.has("casa"):                    # (the house's own line stays quiet unless it is the one asked for)
		stats["casa"] = {"st": "propia", "debe": 0, "estado": 0, "obra": -1, "obra_dia": -1, "offered": true}
	var rec: Dictionary = stats.get("recress", {"stage": "", "posters": []})
	var who := ""
	var day := 1                                 # a Tuesday: no ham, the shops and the bank open
	var hour := 11.0
	match id:
		"menu":
			stats.erase("menu_done")
			stats.erase("menu_seen")
			who = "josefa"
		"luis":
			stats["menu_done"] = true
			stats.erase("luis_done")
			who = "luis"
			hour = 13.0
		"jueves":
			stats["menu_done"] = true
			stats.erase("thu")
			day = 3
			hour = 8.5
		"chiki":
			for k in ["chiki_tags", "tags_done", "tag_hints", "tag_hint_day", "painted"]:
				stats.erase(k)
			who = "chiki"
		"recress":
			rec["stage"] = ""
			who = "alberto"
		"ajedrez":
			rec["stage"] = "hecho"
			stats.erase("ajedrez")
			who = "alcalde"
		"tomasa":
			stats["tomasa"] = ""
			who = "tomasa"
		"pili":
			stats["pili"] = ""
			stats["curro"] = true
			who = "pili"
		"casa":
			stats["casa"] = {"st": "paca", "debe": 0, "estado": 0, "obra": -1, "obra_dia": -1}
			who = "paca"
		"obras":
			stats["casa"] = {"st": "propia", "debe": 0, "estado": 0, "obra": -1, "obra_dia": -1, "offered": true}
			hour = 10.0
		"vizum":                                 # (the debt told and how to earn: Josefa rings with the Vizum as soon as you are in)
			for k in DEV_AFTER_KEYS + ["vizum", "vizum_h"]:
				stats.erase(k)
			stats["curro"] = true
			stats["casa"] = {"st": "deuda", "debe": fondo_casa.DEBT, "estado": 0, "obra": -1, "obra_dia": -1}
		"javi":                                  # (known, on a Tuesday, his shop open: an order of chicken behind his counter)
			stats["menu_done"] = true
			stats["javi"] = int(day_n)
			folk.meet("javi")
			who = "javi"
			hour = 13.0
		"azafran":                               # (beside the nearest saffron of the streets)
			pass
		"cacas":                                 # (El Ecoletas's masks done and his bags given: the day's dog muck out)
			for k in DEV_AFTER_KEYS + ["cacas_dia", "cacas_hoy"]:
				stats.erase(k)
			for k in ["koke_ok", "xandro_called", "xandro_intro", "xandro_won", "eco_called", "eco_met", "eco_done", "bolsas"]:
				stats[k] = true
			stats["menu_done"] = true
			stats["vizum"] = int(day_n)
			stats["koke"] = int(day_n)
			stats["koke_done_h"] = llamadas.now() - 5.0
			stats["eco_seen"] = llamadas.now() - 3.0
			unlocked["kokas"] = maxi(1, int(unlocked.get("kokas", 0)))
		"koke", "xandro", "eco", "cuartos":     # (after the bridge, one after the other: Josefa's Vizum, Koke's call, his taxi, Xandro's race, the Ecoletas)
			for k in DEV_AFTER_KEYS:
				stats.erase(k)
			stats["menu_done"] = true
			stats["vizum"] = int(day_n)
			stats["vizum_h"] = llamadas.now() - 2.0
			stats["koke"] = int(day_n)                       # (his call heard: the taxi is yours to take)
			folk.meet("koke")
			who = "koke"
			if id != "koke":                                 # (his run passed, and Xandro's number given)
				stats["koke_ok"] = true
				stats["koke_done_h"] = llamadas.now() - 5.0
				unlocked["kokas"] = maxi(1, int(unlocked.get("kokas", 0)))
				stats["xandro_called"] = true
				folk.meet("xandro")
				who = "xandro"
				hour = 13.0
			if id == "eco":                                  # (the first race won, his call heard)
				stats["xandro_intro"] = true
				stats["xandro_won"] = true
				stats["eco_seen"] = llamadas.now() - 3.0
				stats["eco_called"] = true
				folk.meet("ecoletas")
				who = "ecoletas"
				hour = 11.0
			if id == "cuartos":                              # (Koke's word of him heard: the bets open, a match at noon)
				unlocked["apuestas"] = maxi(1, int(unlocked.get("apuestas", 0)))
				folk.meet("cuartos")
				who = "cuartos"
				hour = 12.0
		"faenas":
			who = "faenas"
		"pedido":
			stats["menu_done"] = true
			who = "henry"
			hour = 13.0                                      # (his orders only with the kitchen open, 12:30-16:30: paseos.gd)
	stats["recress"] = rec
	weekday = day
	set_time(hour)
	var at := _idx("tbc")
	_save(at)
	start_game(at)
	_protest_over = true
	if rondas != null:                           # (everybody at their own spot at once: whoever gives it would go back to it from their rounds after you were put beside them -- Tía Paca, 633 m off)
		rondas.home_all()
	var spot: Vector2 = home_spot
	if id == "obras":                            # (Edmundo is in the bank: you at its arrow, outside)
		var bs = world.get("bancosancho")
		if bs != null:
			spot = entradas.spot(bs.banco, false) if bs.get("banco") != null else bs.bank_door
	elif id == "javi" and world.get("asador") != null and world.asador.get("dentro") != null:      # (Javi behind his counter, inside: you at the shop's arrow)
		spot = entradas.spot(world.asador.dentro, false)
		if javi != null:
			javi.tick(1.0)                           # (in behind his counter now, not at his next half-second)
	elif id == "azafran" or id == "cacas":
		var near = _dev_nearest(id)
		if near != null:
			var off2: Vector2 = (_pavement(near) - near)
			spot = near + (off2.normalized() * 1.4 if off2.length() > 0.3 else Vector2(1.4, 0.0))
	elif who != "" and named.has(who):
		var n = named[who]
		var off: Vector2 = (_pavement(n.p) - n.p)
		spot = n.p + (off.normalized() * 1.4 if off.length() > 0.3 else Vector2(1.4, 0.0))
	if in_car != null:                           # (continuing a game puts you in Paca's car: out, and on foot where it starts)
		in_car.set_speed(Vector2.ZERO)
		_exit_car()
	player.p = spot
	player.sync()
	cam_pos = MapData.at(spot - Vector2(sin(player.h), cos(player.h)) * 4.0, 2.2)
	if id == "jueves":
		_weekly_call()                           # (it rings now)
	if id == "vizum" and fondo_casa != null:
		fondo_casa.ring_vizum()                  # (it rings now)
	hud.toast(Loc.t("dev_side_done") % Loc.t(_dev_title(id)), 3.0)

## (the developer's jumps) the nearest saffron of the streets, or dog muck, to the house: where it is, or null
func _dev_nearest(id: String):
	var at: Array = []
	if id == "cacas" and cacas != null:
		if cacas.list.is_empty():
			cacas.spread()
		at = cacas.list.map(func(c): return c["p"])
	elif id == "azafran":
		if flowers.filter(func(f): return not f.get("hidden", false)).is_empty():
			_spread_saffron()
		at = flowers.filter(func(f): return not f.get("hidden", false)).map(func(f): return f["p"])
	var best = null
	for p in at:
		if best == null or (p as Vector2).distance_to(home_spot) < (best as Vector2).distance_to(home_spot):
			best = p
	return best

func _dev_title(id: String) -> String:
	for group in DEV_OTHERS:
		for e in group[1]:
			if e[0] == id:
				return e[1]
	return id

## (--timing) a release build counts no memory of its own (MEMORY_STATIC is 0 there): on Linux and Android the
## process's own figures, from /proc/self/status: what it has in RAM (rss) and what the phone put out to swap
static func proc_mem() -> String:
	if Performance.get_monitor(Performance.MEMORY_STATIC) > 0.0 or OS.get_name() not in ["Android", "Linux"]:
		return ""
	var out: Array = []                           # (read by cat: Android's FileAccess will not open /proc)
	if OS.execute("cat", ["/proc/%d/status" % OS.get_process_id()], out) != 0 or out.is_empty():
		return ""
	var got := {}
	for line in String(out[0]).split("\n"):
		for k in ["VmRSS", "VmSwap", "RssAnon", "RssFile"]:
			if line.begins_with(k + ":"):
				got[k] = int(line.split(":")[1].strip_edges().split(" ")[0]) / 1024
	return "   rss %d MB (anon %d, files %d)   swap %d MB" % [got.get("VmRSS", 0), got.get("RssAnon", 0), got.get("RssFile", 0), got.get("VmSwap", 0)]

func _coop_live_net() -> bool:
	return coop and coop_mgr != null and coop_mgr.connected

func _open_pause() -> void:
	_bug_note = ""
	_pause_shot = null                          # the frame before the menu: a bug report's picture (informe.gd). Not on a
	if not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":      # phone (it could not be reached there) nor headless
		_pause_shot = get_viewport().get_texture().get_image()
	paused = true
	Controls.menu_stick_on = true
	if not _coop_live_net():
		_hold_world(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	menu.open("pause")

func _close_pause() -> void:
	paused = false
	_pause_shot = null
	if not _coop_live_net():
		_hold_world(false)
	menu.close()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

## The pause stops the world, not just the game's own clock: the physics (the cars rolled on with whatever speed they
## had) and every sound of it, the radio and the engine included (the user, 14 November 2026). The menu's beeps sound.
func _hold_world(on: bool) -> void:
	if on:
		_stop_air_cine(true)
	PhysicsServer3D.set_active(not on)
	CarS.held = on                             # (nor do the cars push themselves meanwhile: car.gd held)
	Sfx.hold(on)
	Ambience.hold(on)

## "Informar de un fallo": the pause's line or F12 anywhere (informe.gd writes it; the text also goes to the clipboard)
func report_bug() -> void:
	var shot: Image = null                       # (none on a phone: the tester's own screenshot goes with the text)
	if paused and _pause_shot != null:
		shot = _pause_shot
	elif not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
		shot = get_viewport().get_texture().get_image()
	var r: Dictionary = Informe.make(self, shot)
	if paused and menu.visible:                  # (a toast would be under the menu: the words go under PAUSA instead)
		_bug_note = Informe.where_words(r)
		_goto("pause")
	else:
		hud.toast(Informe.where_words(r), 7.0)
	Sfx.jingle([659, 523], 0.08)

## "Estoy atascado": out of the pause, and the phone out (rescate.gd)
func _stuck() -> void:
	_close_pause()
	rescate.start()

func _pause_save() -> void:
	_save(save_si)
	hud.toast(Loc.t("t_saved"), 2.5, menu.visible)
	Sfx.jingle([523, 784], 0.1)

## Back to the main menu with the town as it is, not loaded again (the user, 28 Nov 2026: "si ya está el juego cargado,
## porqué necesita 30 segundos para volver?"; and on the Steam Machine the reload closed the game). Under black,
## everything a game leaves about is put away (_leave_game) and the title comes up as it does after the logo: the town
## from the air, the name, "press any button". Continuar and Nueva partida set all the rest, as they do after a boot.
func _quit_to_menu() -> void:
	_leave_game()
	_after_intro()

var game_run := 0                    # +1 each time a game is left for the title: a callback of the one before can see it
var _paca_boot: Array = []           # [where, heading] of Tía Paca's car when the town was built
var _boot_stats := {}
## `--preparar` (the installers, the user 29 Nov 2026: "No se puede descomprimir o algo el juego al instalar/actualizar
## para que no tenga que cargar todo cada vez que se abre?"): the game opens once, builds the town as any first start
## does -- the houses' meshes, the cut ground, the dry plants and the graphics card's shaders all kept on the disk --
## and closes before its title, without asking GitHub for a newer version and without touching a save. The first
## real start after installing then reads all that as every other start does.
var preparing := OS.get_cmdline_user_args().has("--preparar")
var _boot_unlocked := {}
## what the scene's reload used to undo: no scene, side job, chase, call, talk or riot going on; out of any car and any
## shop; the counters, the day and the clock as a boot leaves them; the HUD bare. Nothing is saved here.
func _leave_game() -> void:
	game_run += 1
	paused = false
	_pause_shot = null
	_bug_note = ""
	if coop_lobby != null and coop_lobby.active:
		coop_lobby.close()
	if coop_local != null and coop_local.active:
		coop_local.stop()
	if player != null:
		player.knock_clear()
	if coop_mgr != null and coop_mgr.active:
		coop_mgr.leave_room()
	coop = false
	chavisca = false
	_hold_world(false)
	menu.close()
	hud.fade.modulate.a = 1.0
	if map_open:
		_set_map(false)
	if inventario != null and inventario.open:
		inventario.close()
	if escenas != null:
		escenas.reset()
	if rescate != null:
		rescate.stop()
	if motin != null:
		motin.stop()
	if xandro != null:
		xandro.abort(true)
	if side != null:
		_side_drop()
	side = null
	if sabotaje != null and sabotaje.active():
		sabotaje.abort(true)
	if trabajos != null and trabajos.active():
		trabajos.abort()
	side = null
	dlg = null
	_ask = null
	_choice = {}
	phone_call = null
	player.phone = false
	cine_lock = false
	cam_fixed = null
	_mg = {}
	mending = null
	if autopilot != null:
		_autopilot_off("")
	_stop_air_cine(true)
	police.reset()
	police.muted = false
	limite.reset()
	llamadas.reset()
	comida.reset()
	tow.clear()
	derrape.clear()
	if cacas != null:
		cacas.clear()
	set_target(null, false)
	_drop_car()
	if paca_car != null and is_instance_valid(paca_car) and not _paca_boot.is_empty():
		paca_car.repair()
		paca_car.place(_paca_boot[0], _paca_boot[1])
		paca_car.park()
	indoors = false
	player.visible = true
	player.p = _home_pavement
	player.sync()
	player.reset_physics_interpolation()
	if rondas != null:
		rondas.home_all()
	# the game's own counters, as a boot leaves them (Continuar and Nueva partida set them again)
	stats = _boot_stats.duplicate(true)
	unlocked = _boot_unlocked.duplicate(true)
	money = 0; saffron = 0; bumped = 0; retries = 0; pc = 0; delivered = 0; delivery_time = 0.0
	day_n = 0
	weekday = 0
	recalls = []
	folk.reset()
	_tags_done = false                           # (the walls go back to their peñas for the next game: start_game)
	_step_flag = ""
	si = -1
	save_si = 0
	_protest_over = false
	firmas = null
	set_rain(false, 1e9)
	set_time(9.0)
	hud.quiet()
	hud.play_ui.visible = false
	hud.bare = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

## out of the car you are in, wherever it is (it is parked there, its engine off), on foot beside it
func _drop_car() -> void:
	if in_car == null:
		return
	_reset_car_idle()
	in_car.set_speed(Vector2.ZERO)
	in_car.set_rosary(false)
	in_car.seat({})
	in_car.park()
	in_car = null
	player.visible = true
	player.collision_layer = 4
	player.collision_mask = ON_FOOT_MASK
	hud.speed_slot.visible = false

func _quit_app() -> void:
	_hold_world(false)
	get_tree().quit()

# ---------- saving: three slots ----------
func _slot_path(i: int) -> String:
	return "%s%s%d.json" % [save_prefix, "chavisca_" if chavisca else "", i + 1]      # (the Modo Chavisca's saves apart)

func _load_slot(i: int):
	if not FileAccess.file_exists(_slot_path(i)):
		return null
	var d = JSON.parse_string(FileAccess.get_file_as_string(_slot_path(i)))
	return d if d is Dictionary and d.has("si") else null

func _any_save() -> bool:
	for i in range(3):
		if _load_slot(i) != null:
			return true
	return false

func _slot_label(i: int) -> String:
	var d = _load_slot(i)
	if d == null:
		return "%s %d — %s" % [Loc.t("m_slot"), i + 1, Loc.t("m_empty")]
	if chavisca:                                 # (no missions to name)
		return "%s %d — %s · %d €" % [Loc.t("m_slot"), i + 1, Loc.t("wd_%d" % (int(d.get("weekday", 0)) % 7)), int(d.get("money", 0))]
	var mission := ""
	for k in range(_saved_step(d), -1, -1):
		if steps[k].has("card"):
			mission = Loc.t(steps[k]["card"])
			break
	return "%s %d — %s · %s · %d €" % [Loc.t("m_slot"), i + 1, Loc.t("wd_%d" % (int(d.get("weekday", 0)) % 7)), mission, int(d.get("money", 0))]

## the step a save resumes from. Saves from before the missions were one chain counted steps per day: map those.
func _saved_step(d: Dictionary) -> int:
	var step := 0
	if not d.has("day"):
		step = clampi(int(d["si"]), 0, steps.size() - 1)
	else:
		var old: int = int(d["si"])
		var id := "paca"
		if int(d["day"]) == 0:
			id = "paca" if old < 3 else ("maruja" if old < 5 else "home")
		else:
			id = "call" if old < 4 else "alberto"
		step = Missions.index_of(id)
	var st = d.get("stats")
	if st is Dictionary:
		if st.has("puente") and step <= Missions.index_of("puente"):
			step = Missions.index_of("tbc")
		elif st.has("pc_on") and step <= Missions.index_of("alberto_back"):
			step = Missions.index_of("puente")
	return step

## writes the current slot; step is where a Continue would pick up (the start of a mission)
func _save(step: int) -> void:
	if coop:
		return
	save_si = step
	var data := {"day_n": day_n, "folk": folk.data, "weekday": weekday, "clock": clock, "unlocked": unlocked, "stats": stats, "si": step, "look": look_sel, "money": money, "saffron": saffron, "bumped": bumped, "retries": retries,
		"delivered": delivered, "delivery_time": delivery_time, "meals": [comida.day, comida.meals], "pc": pc, "chavisca": chavisca}
	var f := FileAccess.open(_slot_path(slot), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))

func _continue(from_slot: int) -> void:
	var d = _load_slot(from_slot)
	if d == null:
		return
	slot = from_slot
	weekday = int(d.get("weekday", 0)) % 7
	unlocked = d.get("unlocked", {})
	stats = d.get("stats", {})
	day_n = int(d.get("day_n", 0))
	folk.restore(d.get("folk", {}))
	folk.meet("paca")
	comunidad.loaded()                           # (a game from before the Comunidad: whoever it knew, met)
	menu.close()
	look_sel = Creator.clean(d.get("look"))
	_apply_look()
	padron.plaque()                              # ("Casa de ..." over your door, if the save has your name)
	money = int(d.get("money", 0))
	saffron = int(d.get("saffron", 0))
	bumped = int(d.get("bumped", 0))
	retries = int(d.get("retries", 0))
	delivered = int(d.get("delivered", 0))
	delivery_time = float(d.get("delivery_time", 0.0))
	pc = int(d.get("pc", 0))
	comida.reset()
	var ate = d.get("meals")
	if ate is Array and ate.size() == 2:
		comida.day = int(ate[0])
		comida.meals = int(ate[1])
	set_time(float(d.get("clock", 9.0)))
	start_game(_saved_step(d))

# ---------- new game: prologue -> character creation -> cutscene ----------
func _new_game(into_slot := -1) -> void:
	slot = maxi(into_slot, 0)
	menu.close()
	phase = "prologue"
	hud.ov_logo.visible = false
	hud.hide_overlay()
	hud.fade.modulate.a = 1.0
	story_i = 0
	if chavisca:                                 # (no story: straight to your character)
		_start_creator()
		return
	hud.show_story(Loc.t("prologue")[0], Loc.t("story_next"))

func _story_next() -> void:
	story_i += 1
	var lines: Array = Loc.t("prologue")
	if story_i < lines.size():
		hud.show_story(lines[story_i], Loc.t("story_next"))
		Sfx.beep(330.0, 0.06, 1, -18.0)
	else:
		hud.hide_story()
		_start_creator()

func _start_creator() -> void:
	_cancel_title_seq(true)
	phase = "creator"
	stats.erase("nombre")                        # (a new game: nobody on the Padrón yet, and no name over the door)
	padron.plaque()
	set_time(9.0)                                # (the light the story starts in: Monday morning, as the first mission will be)
	creator_row = 1
	creator_tab = 0
	_creator_first = 0
	var fo := get_viewport().gui_get_focus_owner()
	if fo != null:
		fo.release_focus()
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	create_tween().tween_property(hud.fade, "modulate:a", 0.0, 0.8)
	named["paca"].visible = false
	_refresh_creator()

## something that keeps your feet on the ground (a talk, a minigame)
func indoors_busy() -> bool:
	return dlg != null or frozen_now()

func frozen_now() -> bool:
	return phase != "play" and phase != "free"

## makes it rain, or stop (the weather itself decides now and then: _weather_tick)
func set_rain(on: bool, for_seconds := 240.0) -> void:
	raining = on
	_rain_left = for_seconds

## A shower now and then: one time in four that the weather thinks again, for two to five minutes. While it rains
## the drops come down round the camera and the steel bridge of the Arroyuelo Medio is let down across the street.
func _weather_tick(dt: float) -> void:
	if coop and coop_mgr != null:
		raining = bool(coop_mgr.cfg.get("rain", raining))
	else:
		_rain_left -= dt
		if _rain_left <= 0.0:
			raining = false                          # (no showers of its own for now: the user asked for the rain to be taken out. set_rain still makes it rain)
			_rain_left = randf_range(120.0, 300.0)
	rain = move_toward(rain, 1.0 if raining else 0.0, dt / 5.0)
	if _rain_fx == null:
		_rain_fx = CPUParticles3D.new()
		var drop := BoxMesh.new()
		drop.size = Vector3(0.025, 0.7, 0.025)
		var wet := StandardMaterial3D.new()
		wet.albedo_color = Color(0.78, 0.86, 0.95, 0.5)
		wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wet.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		drop.material = wet
		_rain_fx.mesh = drop
		_rain_fx.amount = 900
		_rain_fx.lifetime = 0.9
		_rain_fx.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		_rain_fx.emission_box_extents = Vector3(26.0, 0.5, 26.0)
		_rain_fx.direction = Vector3(0.08, -1.0, 0.0)
		_rain_fx.spread = 2.0
		_rain_fx.gravity = Vector3.ZERO
		_rain_fx.initial_velocity_min = 24.0
		_rain_fx.initial_velocity_max = 28.0
		_rain_fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_rain_fx.emitting = false
		add_child(_rain_fx)
		Parts.thin(_rain_fx)                     # (as many drops as the particles option allows)
	_rain_fx.emitting = rain > 0.05 and not indoors
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		_rain_fx.global_position = cam.global_position + Vector3(0.0, 14.0, 0.0)
	if pasarela != null:
		pasarela.tick(dt, raining)

## Whoever you are taking somewhere (a step's "passenger") follows you about on foot, a couple of paces behind, and
## rides beside you when you drive (_enter_car seats them; _exit_car lets them out).
func _passenger_tick(dt: float) -> void:
	if phase != "play" or si >= steps.size() or not steps[si].has("passenger") or dlg != null:
		return
	var n = named[steps[si]["passenger"]]
	if n.away or n.state == "fly" or n.state == "down":
		return
	if in_car != null and (in_car.vel.length() > 2.0 or n.p.distance_to(in_car.p) < 3.6):       # they get in beside you (and if you drove off first, they were quicker than they look)
		n.away = true
		n.visible = false
		in_car.seat(n.look, 1)
		return
	var to: Vector2 = (in_car.p if in_car != null else player.p) - n.p          # on foot they come after you; if you are waiting in the car, to the car
	var d := to.length()
	if d > 40.0 and in_car == null:                           # left far behind (a door, a fence): they turn up again
		n.p = player.p - Vector2(sin(player.h), cos(player.h)) * 1.8
		n.sync()
	elif d > 2.4:
		var sp := clampf(1.6 + (d - 2.4) * 1.4, 1.6, 7.5)
		n.walk(to / d, sp)
		n.h = lerp_angle(n.h, atan2(to.x, to.y), 1.0 - exp(-10.0 * dt))
		n.anim(true, dt, sp)
		n.sync()
	else:
		n.h = lerp_angle(n.h, atan2(to.x, to.y), 1.0 - exp(-6.0 * dt))
		n.anim(false, dt, 0.0)
		n.sync()
	n.home = n.p

## applies look_sel to the player model and to how people address them
func _apply_look() -> void:
	look_sel = Creator.clean(look_sel)
	player.set_look(Creator.look(look_sel))
	Loc.fem = look_sel[9] == 1

var _creator_first := 0             # the first of a page's rows the creator's panel shows
func _refresh_creator() -> void:
	_apply_look()
	var names: Array = Loc.t("c_names")
	var values: Array = Loc.t("c_values")
	var rows: Array = Creator.TABS[creator_tab]
	# (a page longer than the panel's rows -- Lustre, since La Pili's canas, eyebrow colour and nose, 25 Nov 2026 --
	# shows the rows round the cursor, moving only when the cursor goes past the top or the bottom)
	var room: int = hud.CREATOR_ROWS
	_creator_first = clampi(_creator_first, creator_row - room, creator_row - 1)
	_creator_first = clampi(_creator_first, 0, maxi(rows.size() - room, 0))
	var shown: Array = []
	for row in range(_creator_first, mini(rows.size(), _creator_first + room)):
		var i: int = rows[row]
		var off: bool = Creator.not_used(look_sel, i)       # (a cap's colour with no cap, a hairstyle with no hair...)
		shown.append({"name": names[i], "value": "—" if off else String(values[i][look_sel[i]]), "colour": Creator.swatch(i, look_sel[i]), "off": off})
	var more_up: int = _creator_first
	var more_dn: int = maxi(0, rows.size() - (_creator_first + room))
	var cr_title: String = ("%s · J%d/%d" % [Loc.t("c_title"), _coop_editing_slot, _coop_split_total]) if (_coop_editing_char and _coop_split_total > 1) else String(Loc.t("c_title"))
	hud.show_creator(cr_title, shown, Loc.t("c_tabs"), creator_tab, creator_row - 1 - _creator_first, more_up, more_dn)

## In the creator, the easel with the peña's graffiti (the user, 16 November 2026: "El grafiti debe salir también durante
## el selector de personaje. Quizás en un cuadro en un caballete al lado del personaje"): a step behind you and to the
## side the camera leaves free, its canvas turned to the camera. `at` is where you stand, `f` the way you face, `eye`
## the camera.
## No longer (the same day, it went into the wall behind you: "Que tal si ponemos el grafiti en la fachada de la casa,
## encima de la puerta"): the peña's logo is sprayed over your door for good (casa_dentro.gd _front_tag), and it is in
## sight in the creator. caballete.gd stays, unused. Here the front's logo only follows the peña being chosen, at once.
func _creator_easel(_at: Vector2, _f: Vector2, _eye: Vector2) -> void:
	if casa != null and casa.pena != int(look_sel[11]):
		casa.set_pena(int(look_sel[11]))

func _hide_easel() -> void:
	if caballete != null:
		caballete.visible = false

## puts the cursor of the character creator on this option, whichever page it is on
func creator_goto(option: int) -> void:
	var at: Array = Creator.where(option)
	creator_tab = at[0]
	creator_row = at[1]

## what: up | down | left | right | random | tab | tab_prev | accept | back
## The page turns only with the shoulder buttons or Tab ("tab", "tab_prev"), or going on and back (Siguiente, Volver);
## the arrows only ever go up and down the options and change them (the user, 16 November 2026: "solo quiero cambiar
## de pestaña con los gatillos de mando o las teclas asignadas del teclado o avanzando/retrocediendo en la creación").
## Rows count from 1.
func _creator_input(what: String) -> void:
	var rows: Array = Creator.TABS[creator_tab]
	var n := rows.size()
	creator_row = clampi(creator_row, 1, n)
	match what:
		"up":
			creator_row = (creator_row + n - 2) % n + 1
		"down":
			creator_row = creator_row % n + 1
		"scroll_up":
			if _creator_first <= 0:
				return
			_creator_first = maxi(0, _creator_first - 1)
			creator_row = clampi(creator_row, _creator_first + 1, _creator_first + hud.CREATOR_ROWS)
		"scroll_down":
			var max_first := maxi(0, n - hud.CREATOR_ROWS)
			if _creator_first >= max_first:
				return
			_creator_first = mini(max_first, _creator_first + 1)
			creator_row = clampi(creator_row, _creator_first + 1, mini(n, _creator_first + hud.CREATOR_ROWS))
		"left", "right":
			var opt: int = rows[creator_row - 1]
			var count: int = Creator.OPTIONS[opt]["values"].size()
			look_sel[opt] = (look_sel[opt] + (1 if what == "right" else count - 1)) % count
			while Creator.skipped(opt, look_sel[opt]):              # (what only the wardrobe has, or what is now an option of its own: not here)
				look_sel[opt] = (look_sel[opt] + (1 if what == "right" else count - 1)) % count
		"random":
			look_sel = Creator.random_tab(look_sel, creator_tab)
		"tab", "tab_prev":                       # the next page (or the one before), wherever the cursor is
			creator_tab = (creator_tab + (1 if what == "tab" else Creator.TABS.size() - 1)) % Creator.TABS.size()
			creator_row = clampi(creator_row, 1, Creator.TABS[creator_tab].size())
		"tab_0", "tab_1":                        # a finger on a tab (a touch screen has no shoulder buttons nor Tab: hud.gd)
			creator_tab = clampi(int(what.substr(4)), 0, Creator.TABS.size() - 1)
			creator_row = clampi(creator_row, 1, Creator.TABS[creator_tab].size())
		"accept":                                # Lustre: on to Pintas; Pintas: done
			if creator_tab == 0:
				creator_tab = 1
				creator_row = clampi(creator_row, 1, Creator.TABS[1].size())
			else:
				_finish_creator()
				return
		"back":                                  # Pintas: back to Lustre (or cancel back to co-op menu on Lustre)
			if creator_tab == 0:
				if _coop_editing_char:
					_coop_cancel_creator()
				return
			creator_tab = 0
			creator_row = clampi(creator_row, 1, Creator.TABS[0].size())
		_:
			if what.begins_with("row_prev_") or what.begins_with("row_next_") or what.begins_with("row_val_"):
				var next := what.begins_with("row_next_") or what.begins_with("row_val_")
				var prefix_len := 8 if what.begins_with("row_val_") else 9
				var target := _creator_first + int(what.substr(prefix_len)) + 1
				if target < 1 or target > n:
					return
				creator_row = target
				var opt: int = rows[creator_row - 1]
				if not Creator.not_used(look_sel, opt):
					var count: int = Creator.OPTIONS[opt]["values"].size()
					look_sel[opt] = (look_sel[opt] + (1 if next else count - 1)) % count
					while Creator.skipped(opt, look_sel[opt]):
						look_sel[opt] = (look_sel[opt] + (1 if next else count - 1)) % count
			elif what.begins_with("row_"):
				var target := _creator_first + int(what.substr(4)) + 1
				if target < 1 or target > n:
					return
				creator_row = target
			else:
				return
	Sfx.beep(520.0, 0.04, 1, -18.0)
	_refresh_creator()

func _finish_creator() -> void:
	hud.hide_creator()
	_hide_easel()
	money = 0; saffron = 0; bumped = 0; retries = 0; pc = 0
	padron.open(func():                          # (the town hall puts you on its roll first: your name. padron.gd)
		if _coop_editing_char:
			var slot_done := _coop_editing_slot
			coop_mgr.set_local_profile(slot_done, String(stats.get("nombre", coop_mgr.local_name(slot_done))).substr(0, 16), look_sel.duplicate())
			if _coop_after_char == "__split_launch__" and slot_done < _coop_split_total:
				_coop_edit_character(slot_done + 1)
				return
			var after := _coop_after_char
			var arg := _coop_pending_arg
			_coop_editing_char = false
			_coop_editing_slot = 1
			_coop_after_char = ""
			_coop_pending_arg = ""
			if after == "__split_launch__":
				var devs := _coop_split_devs.duplicate()
				_coop_split_total = 0
				_coop_start_split(devs)
				return
			_coop_split_total = 0
			if after == "__host_relay__":
				_coop_return_to_menu("coop_host")
				_coop_host_relay()
				return
			if after == "__host_lan__":
				_coop_return_to_menu("coop_host")
				_coop_host_lan()
				return
			if after == "__join_code__":
				_coop_return_to_menu("coop_join")
				_coop_join_code_now(arg)
				return
			if after == "__join_direct__":
				_coop_return_to_menu("coop_lan")
				_coop_join_direct_now(arg)
				return
			var next_page := after if after != "" else ("coop_split" if slot_done >= 2 else "coop")
			_coop_return_to_menu(next_page)
			return
		if chavisca:
			_start_chavisca_flyover()
			return
		_save(0)
		_start_flyover())

## every minigame open in the Modo Chavisca (the user, 23 Nov 2026: "Todos los minijuegos deberán estar desbloqueados,
## Recress, Ajedrez"): the boxing, the ham riot and the mayor's chess, the Galaxy Recress open with its Tokken 9, the
## chess mission done
func _chavisca_unlock() -> void:
	for mg in Missions.MINIGAMES:
		if int(unlocked.get(mg, 0)) < 1 and (coop or not Missions.MINIGAMES[mg].get("run", false)):      # (Koke's taxi: open in Co-op, never rings in Golismeo)
			unlocked[mg] = 1
	if String((stats.get("recress", {}) as Dictionary).get("stage", "")) != "hecho":
		stats["recress"] = {"stage": "hecho", "posters": []}
	if not stats.has("ajedrez"):
		stats["ajedrez"] = day_n
	if coop:
		stats["koke_ok"] = true
		stats["xandro_won"] = true
		stats["vizum"] = true
		if coop_mgr != null and bool(coop_mgr.cfg.get("free_money", true)):
			money = maxi(money, 9999)

## The Modo Chavisca's opening (the user, 23 Nov 2026: "una nueva cinemática introductoria para el modo Chavisca. Que
## hable de que hoy parece un día tranquilo. De que deberías ir a tomar el fresco, hablar con los vecinos. Que se
## encuadren varios de los edificios más complejos que hemos hecho"): the town crier over the hand-built places, one
## camera move a line, and down to your own door. CHAVISCA_SHOTS: [the world's field, the bearing the camera starts
## from and the one it ends at (degrees round the place, 0 = from the north... as atan2(x, z)), how far out (x its size)].
const CHAVISCA_SHOTS := [["petril", 200.0, 150.0, 2.2], ["plaza", 30.0, -20.0, 1.2], ["toros", 120.0, 70.0, 1.7],
	["molino", 250.0, 200.0, 2.4], ["almazara", 160.0, 110.0, 1.6], ["caridad", 300.0, 250.0, 1.2]]
func _start_chavisca_flyover() -> void:
	phase = "flyover"
	set_time(9.0)
	player.p = _home_pavement
	player.sync()
	named["paca"].visible = false
	hud.cine(true)
	_fly_shots = []
	for c in CHAVISCA_SHOTS:
		_fly_shots.append(_place_shot(world.get(c[0]) if world != null else null, deg_to_rad(c[1]), deg_to_rad(c[2]), c[3]))
	var u: Vector2 = _start["u"]                  # down the street to your door, as the story's fly-over ends
	var to_door: Vector2 = HOME_DOOR - (_start["p"] as Vector2)
	to_door = (to_door - u * to_door.dot(u)).normalized()
	var road_mid: Vector2 = _start["p"]
	var stand: Vector2 = road_mid - to_door * minf(1.9, MapData.room_at(road_mid - to_door * 2.0) + 1.0) - u * 6.0
	var high: Vector2 = road_mid - to_door * 16.0 - u * 85.0
	var aim: Vector2 = player.p + to_door * 0.6
	var gy: float = MapData.height(player.p)
	_fly_shots.append([Vector3(high.x, gy + 55.0, high.y), Vector3(stand.x, gy + 2.3, stand.y), Vector3(aim.x, gy + 1.5, aim.y)])
	_fly_i = -1
	say(Loc.t("n_narrator"), Loc.t("flyover_chavisca"), "old_m", func():
		hud.cine(false)
		_chavisca_begin())

## a camera move round one of the hand-built places: from bearing a0 to a1, coming in and down; over the church if
## the place is not there
func _place_shot(node, a0: float, a1: float, out: float) -> Array:
	var mid := Vector3(_title_center.x, MapData.height(_title_center), _title_center.y)
	var r := 40.0
	var tall := 12.0
	if node != null:
		var box := AABB()
		var first := true
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			var b: AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
			if b.size.x > 250.0 or b.size.z > 250.0:
				continue                         # (a ground under it all)
			box = b if first else box.merge(b)
			first = false
		if not first:
			var c := box.get_center()
			mid = Vector3(c.x, MapData.height(Vector2(c.x, c.z)), c.z)
			r = clampf(maxf(box.size.x, box.size.z) / 2.0, 10.0, 70.0)
			tall = clampf(box.end.y - mid.y, 4.0, 40.0)
	var d0 := Vector3(sin(a0), 0.0, cos(a0))
	var d1 := Vector3(sin(a1), 0.0, cos(a1))
	return [mid + d0 * r * out * 1.25 + Vector3.UP * (tall + r * 0.9), mid + d1 * r * out + Vector3.UP * (tall * 0.7 + r * 0.45),
		mid + Vector3.UP * tall * 0.4]

## The Modo Chavisca's start, after the Padrón: no fly-over, no Tía Paca; a clean game as the cutscene's end makes it,
## out on your own pavement at the end of the story (the "tbc" step: nothing to do), saved there.
func _chavisca_begin() -> void:
	weekday = 0
	unlocked = {}
	var nombre = stats.get("nombre")
	stats = {}
	if nombre != null:
		stats["nombre"] = nombre
	stats["armario"] = Creator.wardrobe_from(look_sel)
	day_n = 0
	folk.reset()
	comunidad.fresh(false)                       # (the Golismeo: everyone locked, the talks open them)
	recalls = []
	comida.reset()
	set_time(9.0)
	start_game(_idx("tbc"))
	_save(si)

## Before meeting Tía Paca: the camera drifts over the town while the town crier explains the place.
## One camera move per line; the last one comes down to the street where she is waiting.
func _start_flyover() -> void:
	phase = "flyover"
	var paca = named["paca"]
	paca.visible = true
	paca.p = player.p + (_start["u"] as Vector2) * 2.3
	paca.home = paca.p
	hud.cine(true)
	var church := _title_center
	var plaza := MapData.poi("Plaza del Ayuntamiento")
	var mill := MapData.poi("Molino")
	var bar: Vector2 = props.terrazas[1]["p"] if props.terrazas.size() > 1 else plaza
	var home: Vector2 = (player.p + paca.p) / 2.0
	var shot := func(c: Vector2, from: Vector2, h0: float, to: Vector2, h1: float, look_h: float) -> Array:
		var gy: float = MapData.height(c)
		return [Vector3(c.x + from.x, gy + h0, c.y + from.y), Vector3(c.x + to.x, gy + h1, c.y + to.y), Vector3(c.x, gy + look_h, c.y)]
	_fly_shots = [
		shot.call(church, Vector2(-150, 110), 95.0, Vector2(40, 90), 60.0, 8.0),
		shot.call(plaza, Vector2(45, 40), 26.0, Vector2(-30, 30), 15.0, 5.0),
		shot.call(bar, Vector2(13, 9), 6.5, Vector2(-9, 11), 4.0, 1.2),
		shot.call(mill, Vector2(60, 40), 22.0, Vector2(-45, 40), 14.0, 7.0),
		shot.call(home, Vector2(-70, -80), 55.0, Vector2(-7, -8), 4.5, 1.4),
	]
	if MapData.houses.any(func(hd): return hd["id"] == "alemania_5"):
		# The last one comes down the Calle de Alemania and stops across the street from the house you inherit: the two
		# of you on its pavement, its front behind you. (It used to end behind the houses, looking at a neighbour's back.)
		var along: Vector2 = _start["u"]
		var to_door: Vector2 = (HOME_DOOR - (_start["p"] as Vector2))
		to_door = (to_door - along * to_door.dot(along)).normalized()        # straight across the street, towards your door
		var road_mid: Vector2 = _start["p"]
		var across: float = minf(1.9, MapData.room_at(road_mid - to_door * 2.0) + 1.0)     # (not so far over that the neighbour at her door opposite gets into the picture)
		var stand: Vector2 = road_mid - to_door * across - along * 6.0
		var high: Vector2 = road_mid - to_door * 16.0 - along * 85.0
		var aim: Vector2 = home + to_door * 1.2
		_fly_shots[_fly_shots.size() - 1] = [Vector3(high.x, MapData.height(home) + 55.0, high.y), Vector3(stand.x, MapData.height(home) + 2.3, stand.y),
			Vector3(aim.x, MapData.height(home) + 1.7, aim.y)]
	_fly_i = -1
	say(Loc.t("n_narrator"), Loc.t("flyover"), "old_m", _start_cutscene)

func _start_cutscene() -> void:
	phase = "cutscene"
	var paca = named["paca"]
	for c in cars.duplicate():                   # nobody has left a car on the spot where you are standing
		if c != paca_car and (c.p.distance_to(player.p) < 13.0 or c.p.distance_to(paca.p) < 13.0):
			cars.erase(c)
			c.queue_free()
	for e in traffic.list.duplicate():
		if e["car"].p.distance_to(player.p) < 45.0:
			traffic.list.erase(e)
			e["car"].queue_free()
	hud.cine(true)
	say(paca.shown_name(), Loc.t("paca_cutscene"), paca.voice, _end_cutscene)

func _end_cutscene() -> void:
	hud.cine(false)
	weekday = 0
	unlocked = {}
	var nombre = stats.get("nombre")             # (your name, from the Padrón a moment ago: padron.gd)
	stats = {}
	if nombre != null:
		stats["nombre"] = nombre
	stats["armario"] = Creator.wardrobe_from(look_sel)      # (your wardrobe at home: what you chose in the creator, and your peña's neckerchief)
	day_n = 0
	folk.reset()
	folk.meet("paca")
	comunidad.fresh(true)
	recalls = []
	comida.reset()
	if azafran != null:                          # (the saffron sellers and the jobs: not until Tía Paca tells you)
		azafran.show()
	if trabajos != null:
		trabajos.place_giver()
	if escenas != null:                          # (a game started or loaded from the pause menu in the middle of a scene)
		escenas.reset()
	if xandro != null:
		xandro.restore()
	if eco != null:
		eco.restore()
		cacas.day = -1                           # (laid again for the game loaded)
	if apuestas != null:
		apuestas.restore()
	set_time(9.0)
	start_game(0)

## A talk with one of the town's own characters (the user, 23 Nov 2026: "las conversaciones con NPCs únicos deben ser
## cinemáticas [...] Salvo que sea una cinemática especial (recress galaxy, misión de Henry, ...)"). Since 25 Nov 2026 it
## is one steady shot of the two of you, not the over-the-shoulder cuts it began with (the user: "tapa un poco a los
## personajes y no deja ver bien el tuyo, creo que sería mejor un plano en el que ambos se viesen claramente"): the
## camera stands well off to one side of the two of you, almost square to the line between you (people here are a metre
## across: from further round one covers the other) and a little to your end of it, above your heads, so that both are
## seen whole and apart, side on, in the top of the picture over the bubble. It eases in from where the camera was and
## stays put for the whole talk. It is set for the 55 degrees the game opens with: with a wider view asked for in the
## settings it stands nearer, and with a wall behind it it stands nearer still and opens the view instead (_talk_fov). A special scene has its own camera (cam_fixed, cine_lock, the riot) and
## wins; so does a place with a set of its own (entradas.gd), and the car. Out to whichever side of the two has room.
const TALK_SIDE := 4.0           # how far out to the side of the two of you the camera stands, for two people 1.6 m apart or less
const TALK_BACK := 1.3           # ...and how far back towards your side
const TALK_UP := 2.6             # its height over the ground
const TALK_AIM := 0.65           # the height it looks at, between the two (low: the two of you sit high in the picture)
const TALK_FOV_MAX := 84.0       # how far the view opens when a wall keeps the camera near
var _talk_fov := 0.0             # the view the talk's shot asks for while it lasts (0: the one in the settings)
const TALK_EASE := 0.45          # seconds from the camera you had to this one
## People here are a metre across and you can walk up to 0.85 m from one: side on, one head would cover the other. So a
## talk begun nearer than TALK_APART opens with a step back from them, facing them, with the walk's own collisions (a
## wall behind you: you stay where you are, and after TALK_STEP_SECS you stop trying).
const TALK_APART := 1.65         # how far apart the two of you stand in the shot, at least
const TALK_STEP_SPEED := 2.6
const TALK_STEP_SECS := 0.6
var _talk_step_t := 0.0
func _talk_step(dt: float) -> Vector2:
	if _talk_with == null or _talk_with != talk_npc or not is_instance_valid(talk_npc) or _talk_step_t >= TALK_STEP_SECS:
		return Vector2.ZERO
	var away: Vector2 = player.p - talk_npc.p
	if away == Vector2.ZERO or away.length() >= TALK_APART:
		return Vector2.ZERO
	_talk_step_t += dt
	return away.normalized()

var _talk_t := 0.0
var _talk_from := Vector3.ZERO
var _talk_look0 := Vector3.ZERO
func _talk_camera() -> bool:
	_talk_fov = 0.0
	if talk_npc == null:
		_talk_with = null
		return false
	if not is_instance_valid(talk_npc) or (dlg == null and _ask == null):
		talk_npc = null
		_talk_with = null
		return false
	var n = talk_npc
	if n.id == "" or indoors or in_car != null or cine_lock or cam_fixed != null or not (phase == "play" or phase == "free" or phase == "talking") 			or (recress != null and recress.cine) or n.p.distance_to(player.p) > 6.0:
		return false
	var a: Vector2 = player.p
	var b: Vector2 = n.p
	var dir := (b - a).normalized()
	if dir == Vector2.ZERO:
		return false
	var right := Vector2(-dir.y, dir.x)
	var mid := (a + b) / 2.0
	var base_fov: float = float(Settings.data.get("fov", 55.0))
	var k: float = clampf(lerpf(1.0, a.distance_to(b) / 1.6, 0.6), 1.0, 2.2) * tan(deg_to_rad(27.5)) / tan(deg_to_rad(base_fov * 0.5))      # (further apart: the camera further off; a wider view: nearer)
	if _talk_with != n:                          # the talk begins: you turn to them, and the side with room is chosen once
		_talk_with = n
		_talk_t = 0.0
		_talk_step_t = 0.0
		_talk_from = cam.position
		_talk_look0 = cam.position - cam.global_transform.basis.z * maxf(2.0, cam.position.distance_to(MapData.at(mid, 1.0)))
		player.h = atan2(dir.x, dir.y)
		player.sync()
		var best := -1.0
		for sd in [1.0, -1.0]:
			var off: Vector2 = (right * sd * TALK_SIDE - dir * TALK_BACK) * k
			var free := _clear_to(mid, atan2(-off.x, -off.y), off.length(), TALK_UP * k)
			var near_now: float = 0.02 if (Vector2(cam.position.x, cam.position.z) - mid).dot(right * sd) > 0.0 else 0.0      # (as good both ways: the side the camera is on)
			if free + near_now > best:
				best = free + near_now
				_talk_side = sd
				_talk_room = free
				_talk_room_to = free
		_talk_check = 0.3
	_talk_check -= get_process_delta_time()
	if _talk_check <= 0.0:                       # (looked at again as the talk goes on: someone walking, or the first look
		_talk_check = 0.3                        # wrong; a wall now in the way: the other side, or nearer)
		var mine: float = _talk_free(mid, right, dir, k, _talk_side)
		if mine < 0.35:
			var other: float = _talk_free(mid, right, dir, k, -_talk_side)
			if other > mine + 0.25:
				_talk_side = -_talk_side
				mine = other
				_talk_t = 0.0
				_talk_from = cam.position
				_talk_look0 = cam_look
		_talk_room_to = mine
	_talk_room = move_toward(_talk_room, _talk_room_to, get_process_delta_time() * 3.0)      # (in and out smoothly, not in jumps)
	var room: float = maxf(_talk_room, 0.15)     # (was 0.4 at least: that put it behind the wall it had found)
	var out: Vector2 = (right * _talk_side * TALK_SIDE - dir * TALK_BACK) * k * room
	var gy: float = maxf(MapData.foot(a), MapData.foot(b))      # (the higher of the two: from the street below a pavement the shot looked up at a wall)
	var from := Vector3(mid.x + out.x, gy + TALK_AIM + (TALK_UP - TALK_AIM) * k * room, mid.y + out.y)
	if room < 0.98:                               # (a wall behind it: nearer, and the view opened by as much)
		_talk_fov = minf(TALK_FOV_MAX, rad_to_deg(2.0 * atan(tan(deg_to_rad(base_fov * 0.5)) / room)))
	var look := Vector3(mid.x, gy + TALK_AIM, mid.y)
	_talk_t = minf(1.0, _talk_t + get_process_delta_time() / TALK_EASE)
	var e: float = smoothstep(0.0, 1.0, _talk_t)
	cam.near = 0.1
	cam.position = _talk_from.lerp(from, e)
	cam_look = _talk_look0.lerp(look, e)
	cam.look_at(cam_look)
	cam_pos = cam.position
	return true

## close over-the-shoulder shots that swap sides with every line, Hit & Run style
func _cine_camera() -> void:
	var paca = named["paca"]
	var a: Vector2 = player.p
	var b: Vector2 = paca.p
	var dir := (b - a).normalized()
	var right := Vector2(-dir.y, dir.x)
	player.h = atan2(dir.x, dir.y)
	paca.h = player.h + PI
	player.sync()
	paca.sync()
	var line: int = dlg["i"] if dlg != null else 0
	var from: Vector2
	var look: Vector3
	# The camera stands well out to one side, level with the nearer character, and aims at a point between the two:
	# the listener sits on one side of the frame and the speaker on the other, instead of both stacked in the middle.
	var height := 1.62
	if line % 2 == 0:           # past the player (left of frame) to Paca (right of frame)
		from = a - dir * 0.6 + right * 1.75
		look = MapData.at(a + dir * 0.95, 1.2)
	else:                       # past Paca (right of frame) to the player (left of frame)
		from = b + dir * 0.6 + right * 1.75
		look = MapData.at(b - dir * 0.95, 1.2)
	cam.position = Vector3(from.x, MapData.height(a) + height, from.y)
	cam.look_at(look)
	cam_pos = cam.position
	cam_look = look

## a saffron flower picked by walking over it (the user, 23 Nov 2026: the one thing taken that way, and it no longer
## pays: it is sold to the saffron sellers, azafran.gd); one hidden in a special place counts once, and is kept
var near_flower := -1
func _take_flower(i: int) -> void:
	if i < 0 or i >= flowers.size() or chavisca:
		return
	if flowers[i].get("hidden", false):          # (the user, 21 Nov 2026: it counts once, saved)
		flowers[i]["gone"] = true
		flowers[i]["node"].visible = false
		var found: Array = stats.get("saffron_hidden", [])
		if not (String(flowers[i].get("id", "")) in found):
			found.append(String(flowers[i].get("id", "")))
		stats["saffron_hidden"] = found
		hud.toast(Loc.t("t_saffron_hidden") % [hidden_saffron()[0], hidden_saffron()[1]], 4.0)
	else:
		flowers[i]["node"].queue_free()
		flowers.remove_at(i)
		hud.toast(Loc.t("t_saffron").pick_random(), 2.0)
	near_flower = -1
	saffron += 1
	if azafran != null:
		azafran.picked()
	_refresh_counts()
	Sfx.jingle([880, 1175], 0.07)

## [found, all] of the saffron hidden in special places (flowers with "hidden": the silo's, Pretil's...)
func hidden_saffron() -> Array:
	var all: Array = flowers.filter(func(f): return f.get("hidden", false))
	var found: Array = stats.get("saffron_hidden", [])
	return [all.filter(func(f): return String(f.get("id", "")) in found).size(), all.size()]

## What the calendar leaf calls this time of day. The night runs to midnight; from midnight to dawn it is the
## madrugada, already of the next day -- with no clock on the screen, "night" alone after midnight left you not knowing
## which night it was (the user, 15 November 2026). Only the words: the game itself still calls it all "night".
func moment_name() -> String:
	return "late" if moment == "night" and clock < 12.0 else moment

## The calendar leaf: the day of the week and the clock, hours and minutes (the user, 21 Nov 2026: "En vez de
## mañana/tarde y tal vamos a mostrar el reloj in-game tal cual, solo horas y minutos"). The leaf still comes out by
## itself only when the part of the day changes (hud.day_key), not every minute.
func _tag() -> String:
	if hud != null:
		hud.day_key = "%d %s" % [weekday, moment_name()]
	return Loc.t("wd_%d" % weekday).to_upper() + " · " + clock_text()

func clock_text() -> String:
	var mins := int(floor(clock * 60.0)) % (24 * 60)
	return "%02d:%02d" % [mins / 60, mins % 60]

func start_game(from_step := 0) -> void:
	_cancel_title_seq(true)
	hud.ov_logo.visible = false
	hud.bare = chavisca and not coop             # (no calendar, slate or minimap in the Modo Chavisca; Co-op keeps minimap & clock)
	if chavisca:
		_chavisca_unlock()
	if not _tags_done:
		_tags_done = true
		pintadas.assign(look_sel[11])     # every wall back to the peña that painted it (not yours: pintadas.gd)
	limite.reset()
	llamadas.reset()
	gacha.close()                     # (a ball half out of a machine when another game is loaded: put away)
	recress.load_state()
	if tomasa != null:
		tomasa.restore()
	if pili != null:
		pili.restore()
	if fondo_casa != null:
		fondo_casa.restore()
	if azafran != null:
		azafran.show()
	if trabajos != null:
		trabajos.place_giver()
	if escenas != null:                          # (a game started or loaded from the pause menu in the middle of a scene)
		escenas.reset()
	if xandro != null:
		xandro.restore()
	if eco != null:
		eco.restore()
		cacas.day = -1                           # (laid again for the game loaded)
	if apuestas != null:
		apuestas.restore()
	for f in flowers:                            # the saffron hidden in special places: gone if this game has had it
		if f.get("hidden", false):
			f["gone"] = String(f.get("id", "")) in stats.get("saffron_hidden", []) or chavisca      # (none at all in the Modo Chavisca)
			if is_instance_valid(f["node"]):
				f["node"].visible = not f["gone"]
	if chavisca:
		_spread_saffron()                        # (the street's taken away)
	if stats.has("puente") and not stats.has("puente_h"):
		stats["puente_h"] = llamadas.now()        # (a game saved before this was kept: Alberto's call counts from now)
	hud.hide_overlay()
	hud.play_ui.visible = not hud_hidden
	hud.fade.modulate.a = 0.0
	phase = "play"
	indoors = false
	firmas = null
	_protest_over = from_step > _idx("alberto_back")
	if bridge != null:
		if from_step > _idx("alberto_back") and stats.has("obra_fuera"):
			bridge.set_works(false)
		elif from_step <= _idx("alberto_back") and not chavisca and bridge.auto:
			bridge.set_works(true)
	bridge.close_off(not stats.has("puente") and not chavisca)    # (fenced off until you unlock it; open in the Modo Chavisca)
	if fiesta != null:
		fiesta.begin()                           # (the Sala Cavernas: restored if this game paid for it, and always in the Modo Chavisca)
	if arreglos != null:
		arreglos.begin()                         # (and the old bullring the same)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED        # the mouse looks around from here on
	named["paca"].visible = true
	_refresh_counts()
	Sfx.jingle([523, 659, 784])
	if chavisca:                    # the Modo Chavisca: on foot, on your own pavement
		if in_car != null:
			in_car.set_speed(Vector2.ZERO)
			_exit_car()
		player.p = _home_pavement
		player.sync()
		checkpoint = places["home"]
	elif from_step == 0:
		named["paca"].bark(Loc.t("paca_call"), 6.0)
	else:                           # continuing: pick up in the car at the last place the story took you
		var at: Dictionary = places[steps[from_step - 1].get("place", "home")]
		checkpoint = at
		paca_car.place(at["p"], atan2(at["u"].x, at["u"].y))
		_enter_car(paca_car)
		cam_yaw = paca_car.h
	begin_step(from_step)

## The column of light is for where you have to get to with the car: something or somebody to drop, a run against the
## clock, a load to pick up. Going to see somebody, to be given something or hand it over is the green arrow over
## their head (marcas.gd), and no light (the user, 15 November 2026). Both green, as the guide arrow and the target on
## the map: green is what you are after (the user, 16 November 2026: "Así siempre el jugador sabrá que verde = objetivo").
func _by_car(s: Dictionary) -> bool:
	return s.get("type", "") == "deliver" or s.has("passenger") or s.get("by_car", false) or String(s.get("place", "")) == "coop_yard"

func set_target(p, with_beacon: bool) -> void:
	target = p
	target_follow = null
	_raw_beacon = with_beacon
	_track_wake()                                # (a new step: the guide back on, if you had switched it off on the last)
	var gt = _guide_target()
	beacon.visible = track_pick == "auto" and p != null and with_beacon and not hud_hidden
	if p != null:
		beacon.position = MapData.at(_reach(p))
	if gt == null:
		MapData.clear_route()
	else:
		MapData.set_route_target(gt)

func begin_step(i: int) -> void:
	si = i
	var s: Dictionary = steps[si]
	if s["type"] == "unlock" and stats.has("puente"):
		if i + 1 < steps.size():
			begin_step(i + 1)
		return
	target_npc = null
	_step_flag = ""
	_forget_call(String(s.get("npc", "")), "step")
	if s.has("card") or i == 0 or s["type"] in ["unlock", "tbc"]:      # the start of each mission, after handing in signatures, and post-bridge free roam are save points (and what the pause menu's Save writes)
		_save(i)
	if s.has("card") and not _is_offer(s):       # (a mission that is offered shows its card when you take it: _accept)
		hud.show_card(Loc.t(s["card"]), "")          # (the day is on the calendar leaf in the corner, and nowhere else)
	if s.has("obj"):
		hud.set_objective(_tag(), _coop_obj_text() if coop else Loc.t("obj_chavisca" if chavisca else s["obj"]))
	match s["type"]:
		"talk":
			target_npc = named[s["npc"]]
			set_target(_talk_target(s), false)
		"goto":
			set_target(vip.door_out if s.get("inside", false) else places[s["place"]]["p"], _by_car(s))
			if s["place"] == "coop_yard":
				checkpoint = places["coop"]
			# (whoever you are taking -- s["passenger"] -- walks at your heels and gets in when you do: _passenger_tick)
		"deliver":
			timer = s["time"]
			bottles = 6
			_show_bottles()
			hud.timer_slot.visible = true
			set_target(places[s["place"]]["p"], true)
			Sfx.jingle([392, 523, 659, 784])
			if in_car == null:
				hud.toast(Loc.t("t_onfoot"))
		"unlock":                        # the bridge, and what it costs
			set_target(bridge.p, false)
		"sign":                          # out collecting signatures: nowhere in particular to go
			set_target(null, false)
			_firmas_begin(s)
		"call":                          # the phone rings (llamadas.gd: if you do not pick up, they try again in an hour)
			set_target(null, false)
			llamadas.ring({"npc": s["npc"], "lines": s["lines"], "ring_first": 1.2, "valid": func(): return phase == "play" and si >= 0 and steps[si]["type"] == "call" and steps[si]["npc"] == s["npc"]})
		"tbc":                           # the end of the story built so far: no screen to say so any more, the side missions go on
			set_target(null, false)      # (the user, 21 Nov 2026: unlocking the bridge "ya no dé un aviso de todo hecho")
		"sleep":
			set_target(null, false)
			hud.set_objective(_tag(), Loc.t("obj_sleep"))
			var n2 = named[s["npc"]]
			if rondas != null and rondas.base.has(n2.id) and n2.p.distance_to(rondas.base[n2.id][0]) > 6.0:
				rondas.bring_home(n2)            # (still on her rounds: at your door to say goodnight, not talking from the church)
			say(n2.shown_name(), Loc.t(s["lines"]), n2.voice, _to_bed)
	if side != null:
		if in_mission():
			_side_drop()
		else:
			_side_show()

## the step's own dialogue has finished: move on, or hand over to the step's "then" hook
## where a step that has you talk to somebody sends you: to them -- or, if they are inside a shop of its own ("inside":
## Fonsi, in the V.I.P.), to its door until you are in
func _talk_target(s: Dictionary) -> Vector2:
	if s.get("inside", false) and not indoors:
		return vip.door_out
	return named[s["npc"]].p

func _after_step_talk() -> void:
	var s: Dictionary = steps[si]
	if s.has("then"):
		_step_flag = "busy"
		call(s["then"])
	else:
		_complete_step()

func _answer_call() -> void:
	phone_call["on"] = true
	player.phone = true
	var who = named[phone_call["npc"]]
	var side_call: bool = phone_call.get("side", false)
	var after = phone_call.get("after")
	if not phone_call.get("plain", false):
		folk.meet(phone_call["npc"])
	hud.phone(true, who.shown_name(), Loc.t("ph_talking"), who.look_data)
	Sfx.beep(880.0, 0.08, 1, -14.0)
	var said = phone_call["say"] if phone_call.has("say") else Loc.t(phone_call["lines"])
	var first: Array = llamadas.opening(phone_call)          # (kept waiting by an engaged line: they say so first)
	if not first.is_empty():
		said = first + (said if said is Array else [said])
	var kind: String = "ham" if side_call else "step"
	say(who.shown_name(), said, who.voice, func():
		if phone_call != null and phone_call.get("late", false):       # (you rang back about something that is over)
			_hang_up()
		elif phone_call != null and phone_call.get("plain", false):    # a call that asks nothing of you: they say it and hang up
			_hang_up()
			if after != null:
				after.call()
		elif side_call:                          # an errand asked over the phone: yes or no
			_offer(who, Loc.t("ham_title"), func():
				_hang_up()
				_forget_call(who.id, kind)
				if after != null:
					after.call(), true, kind)
		elif _is_offer(steps[si]):
			_offer(who, Loc.t(steps[si]["card"]), func():
				_hang_up()
				_forget_call(who.id, kind)
				_accept(_complete_step), true, kind)
		else:
			_hang_up()
			_complete_step())

## You have taken the mission of the step you are at: up goes its card, and on with it
func _accept(then: Callable) -> void:
	hud.show_card(Loc.t(steps[si]["card"]), "")
	then.call()

func _hang_up() -> void:
	player.phone = false
	phone_call = null
	hud.phone(false)
	Sfx.beep(440.0, 0.12, 1, -16.0)

# ---------------- every mission can be taken or turned down ----------------
## Is this step somebody offering you a mission? (the first step of one, given face to face or over the phone)
func _is_offer(s: Dictionary) -> bool:
	return s.has("card") and s.get("log", true) and s.get("type", "") in ["talk", "call"]

## They have said their piece: do you take it? Face to face it is Accept / Turn down; over the phone, Yes / No.
## Saying no gets you a nasty remark and "talk to me later" -- or, on the phone, another call once you have finished
## some other mission (or whenever you ring them yourself, from the Agenda).
func _offer(n, title: String, on_yes: Callable, by_phone := false, kind := "step", on_no = null) -> void:
	if chavisca:                                 # (no missions in the Modo Chavisca)
		return
	var back := "play" if phase == "talking" else phase
	_choice = {"offer": true, "title": title.to_upper(), "options": [
		[Loc.t("offer_si" if by_phone else "offer_accept"), func():
			phase = back
			on_yes.call()],
		[Loc.t("offer_no" if by_phone else "offer_reject"), _offer_no.bind(n, back, by_phone, kind, on_no)]]}
	phase = "talking"
	menu.open("choice")

func _offer_no(n, back: String, by_phone: bool, kind: String, on_no = null) -> void:
	phase = back
	var key: String = ("reject_call_" if by_phone else "reject_") + String(n.id)
	var lines = Loc.t(key) if Loc.TX.has(key) else Loc.t("reject_call" if by_phone else "reject").pick_random()
	Sfx.beep(196.0, 0.3, 3, -12.0, -60.0)
	say(n.shown_name(), Loc.speaker(lines, n.voice.ends_with("_f")), n.voice, func():
		if by_phone:
			_hang_up()
			_forget_call(n.id, kind)
			recalls.append({"npc": n.id, "kind": kind})
			if kind == "step":
				_step_flag = "declined"
				hud.set_objective(_tag(), Loc.t("obj_call_declined") % n.shown_name())
		elif on_no != null:                      # (a side mission: it keeps its own account of having been turned down)
			on_no.call()
		else:
			_step_flag = "declined"
			hud.set_objective(_tag(), Loc.t("obj_declined") % n.shown_name()))

func _forget_call(id: String, kind: String) -> void:
	recalls = recalls.filter(func(r): return not (r["npc"] == id and r["kind"] == kind))

## the ham is only wanted on a Thursday morning
func _ham_hours() -> bool:
	return weekday == 3 and clock >= 8.0 and clock < 12.0

## Somebody you said no to on the phone tries again (`dialled`: it is you ringing them).
func _recall(r: Dictionary, dialled := false) -> void:
	var who = named[r["npc"]]
	var fem: bool = who.voice.ends_with("_f")
	var ham: bool = r["kind"] == "ham"
	var call := {"npc": r["npc"], "lines": "", "say": [Loc.speaker(Loc.t("call_back" if dialled else "call_again").pick_random(), fem)]}
	if ham:
		call["side"] = true
		call["after"] = _ham_start.bind(r["npc"])
		if not _ham_hours() or side != null or in_mission():      # too late for that: they have eaten
			call["say"] = [Loc.speaker(Loc.t("call_late").pick_random(), fem)]
			call["late"] = true
			_forget_call(r["npc"], "ham")
	if not dialled:                              # they ring you: through the switchboard, like everybody (llamadas.gd)
		llamadas.ring(call)
		return
	call["ring"] = 0.4
	call["on"] = false
	phone_call = call
	hud.phone(true, who.shown_name(), Loc.t("ph_talking"), who.look_data)
	_answer_call()

## You have finished a mission: whoever is waiting for an answer rings again in a little while
func _mission_done() -> void:
	if not recalls.is_empty():
		_recall_t = 7.0

func _recall_tick(dt: float) -> void:
	if _recall_t <= 0.0:
		return
	_recall_t -= dt
	if _recall_t > 0.0:
		return
	if phone_call != null or dlg != null or menu.visible or indoors or not (phase == "play" or phase == "free"):
		_recall_t = 2.0                          # (not now: in a moment)
		return
	for r in recalls:
		if r["kind"] == "ham" and (not _ham_hours() or side != null or in_mission()):
			continue
		if r["kind"] == "step" and (in_mission() or side != null or steps[si].get("type", "") != "call"):
			continue
		_recall(r)
		return
	recalls = recalls.filter(func(r): return r["kind"] != "ham" or _ham_hours())

## from the Agenda: you ring them
func _call_back(r: Dictionary) -> void:
	if paused:
		_close_pause()
	menu.close()
	if phone_call != null or dlg != null or not (phase == "play" or phase == "free") or (r["kind"] == "step" and side != null):
		hud.toast(Loc.t("log_not_now"), 3.0)
		return
	_recall(r, true)

## With a mission under way Los Pitufos count everything at half (so that nobody has to drive like a saint in the
## middle of one), unless that mission says otherwise: a step's or a side mission's "heat" is what they count instead.
func heat_scale() -> float:
	if side != null:
		return float(side.get("heat", 0.5))
	if si < 0 or si >= steps.size() or not (phase == "play" or phase == "talking" or phase == "failed"):
		return 1.0
	if not in_mission():
		return 1.0
	return float(steps[si].get("heat", 0.5))

# ---------- day 1 hooks ----------
func _choose(i: int) -> void:
	if _ask != null:                             # (an answer in a talk's bubble, not the card: ask)
		_ask_pick(i)
		return
	var opt: Array = _choice["options"][i]
	menu.close()
	(opt[1] as Callable).call()

# ---------------- answers in a talk (the user, 16 Nov 2026) ----------------
## Somebody asks you something in a talk and you answer: what they say stays in the dialogue box and the answers come
## up in a small bubble over its right-hand corner, a hand at the one picked (the user, 16 November 2026, with a
## picture of Animal Crossing: "Las opciones de diálogo (no las de misión, sino como las del alcalde que sirven para
## distintos resultados según lo que escojas) no necesitan poner todo el zócalo para sacarlas. Basta con una burbuja
## encima del diálogo"). Up and down move the hand, accept takes the answer; a finger or the mouse on one takes it. An
## answer with no Callable is there but cannot be taken (not enough money for it). Mission offers keep the card
## (_offer: menu "choice"). `n`: whoever asks (the bubble's tail points at them), or null.
var _ask = null                  # {"options": [[text, Callable], ...], "sel": the one the hand is at}
func ask(n, who: String, line: String, options: Array) -> void:
	dlg = null
	var head = null
	if n != null and is_instance_valid(n) and n.visible:
		var h: Vector3 = n.global_position + Vector3(0, 1.55 * float(n.look_data.get("scale", 1.0)), 0)
		head = null if cam.is_position_behind(h) else cam.unproject_position(h)
	hud.set_dlg_point(head)
	hud.set_dlg_name(who, _speaker_colour(n if n != null else _speaker(who)))
	hud.dlg_text.text = Loc.rich(line)
	hud.dlg_text.visible_characters = -1
	hud.dlg_slot.visible = true
	hud.dlg_ready = false
	hud.set_prompt("")
	var first := 0
	while first < options.size() - 1 and not (options[first][1] as Callable).is_valid():
		first += 1
	_ask = {"options": options, "sel": first, "from": n, "mouse": Input.mouse_mode}
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE      # (the answers can be clicked; back as it was after)
	phase = "talking"
	hud.show_answers(options.map(func(o): return String(o[0])), options.map(func(o): return (o[1] as Callable).is_valid()), first, _ask_pick,
		func(k: int):
			if _ask != null:
				_ask["sel"] = k
				hud.set_answer(k))

func _ask_move(by: int) -> void:
	var opts: Array = _ask["options"]
	var k: int = _ask["sel"]
	for i in range(opts.size()):
		k = (k + by + opts.size()) % opts.size()
		if (opts[k][1] as Callable).is_valid():
			break
	_ask["sel"] = k
	hud.set_answer(k)
	Sfx.beep(520.0, 0.03, 1, -20.0)

func _ask_pick(k: int) -> void:
	if _ask == null:
		return
	var opt: Array = _ask["options"][k]
	if not (opt[1] as Callable).is_valid():
		Sfx.beep(196.0, 0.12, 1, -16.0)
		return
	if not paused:
		Input.mouse_mode = _ask["mouse"]
	_ask = null
	hud.hide_answers()
	hud.dlg_slot.visible = false
	Sfx.beep(660.0, 0.05, 1, -16.0)
	(opt[1] as Callable).call()

## Fonsi has named his price
func vip_bill() -> void:
	_vip_choice(false)

func _vip_choice(again: bool) -> void:
	var can_pay := money >= VIP_PRICE
	var options: Array = [[Loc.t("vip_pay") if can_pay else Loc.t("vip_pay_no") % money, _vip_pay if can_pay else Callable()],
		[Loc.t("vip_rematch") if again else Loc.t("vip_fight"), _vip_fight.bind(again)]]
	if again:
		options.append([Loc.t("vip_leave"), func(): phase = "play"])
	var fonsi = named.get("vip")
	ask(fonsi, fonsi.shown_name() if fonsi != null else "", Loc.t("ask_vip_again" if again else "ask_vip"), options)

func _vip_pay() -> void:
	money -= VIP_PRICE
	_refresh_counts()
	Sfx.jingle([784, 659, 523], 0.1)
	var f = named["vip"]
	say(f.shown_name(), Loc.t("vip_paid"), f.voice, func():
		phase = "play"
		_complete_step())

func _vip_fight(again: bool) -> void:
	var f = named["vip"]
	say(f.shown_name(), Loc.t("vip_again") if again else Loc.t("vip_challenge"), f.voice, _start_boxing)

func _blink() -> void:
	hud.fade.modulate.a = 1.0
	create_tween().tween_property(hud.fade, "modulate:a", 0.0, 0.6)

## through the shop door, one way or the other (`place`: V.I.P. or the Recress, whichever's door it is)
func _use_door(into: bool, place = null) -> void:
	if place == null:
		place = inside_of if inside_of != null else vip
	indoors = into
	inside_of = place if into else null
	_door_cool = 1.0
	_blink()
	Sfx.jingle([1319, 1047], 0.16)
	player.p = place.in_spawn if into else place.out_spawn
	player.h = 0.0 if into else place.out_h
	player.sync()
	cam_yaw = player.h
	var at: Vector2 = player.p
	cam_pos = Vector3(at.x - sin(cam_yaw) * 1.6, MapData.height(at) + 2.2, at.y - cos(cam_yaw) * 1.6)
	cam_look = MapData.at(at, 1.6)
	pull = 0.3

## into the back room: there is a ring, and the neighbours are already there
func _start_boxing(on_end = null) -> void:
	phase = "boxing"
	hud.set_prompt("")
	_blink()
	var f = named["vip"]
	player.p = vip.ring_me
	f.p = vip.ring_foe
	for n in vip_crowd:
		n.away = false
		n.visible = true
		n.p = n.home
	boxing.start(f, on_end if on_end != null else _box_over, vip.RING_H, vip_crowd)
	cam_pos = Vector3(player.p.x + 3.0, MapData.height(player.p) + 3.9, player.p.y - 2.5)

## a fight is over: keep the best score, and Fonsi thinks the better of you for turning up
func _fight_done(won: bool) -> void:
	var score: int = boxing.wins * 100 - boxing.losses * 40 + (int(boxing.hp) if won else 0)
	stats["box_best"] = maxi(int(stats.get("box_best", 0)), maxi(0, score))
	stats["box_fights"] = int(stats.get("box_fights", 0)) + 1
	folk.played("vip")
	if won and int(stats.get("box_pc", -1)) != day_n:        # a minigame: one Punto Cívico, the first win of each day
		stats["box_pc"] = day_n
		add_pc(1)

func _box_over(won: bool) -> void:
	var f = named["vip"]
	_fight_done(won)
	_leave_ring()
	player.p = vip.counter_front
	player.h = 0.0
	player.sync()
	cam_yaw = 0.0
	cam_pos = Vector3(player.p.x, MapData.height(player.p) + 2.4, player.p.y - 2.5)
	phase = "talking"
	if won:
		stats["box_wins"] = int(stats.get("box_wins", 0)) + 1
		say(f.shown_name(), Loc.t("vip_win"), f.voice, func():
			phase = "play"
			_unlock("box")
			_complete_step())
	else:
		say(f.shown_name(), Loc.t("vip_lose"), f.voice, func():
			phase = "play"
			_step_flag = "vip_retry")       # talk to him again to pay or ask for a rematch

func _unlock(id: String) -> void:
	if int(unlocked.get(id, 0)) < 1:
		unlocked[id] = 1
		hud.toast(Loc.t("mg_unlocked") % Loc.t(Missions.MINIGAMES[id]["title"]), 6.0)
		Sfx.jingle([659, 784, 1047, 1319], 0.1)

## Fonsi, once the phone business is settled: fancy a fight? (this is also how you open the minigame if you paid him)
func _vip_spar() -> void:
	var fonsi = named.get("vip")
	ask(fonsi, fonsi.shown_name() if fonsi != null else "", Loc.t("ask_vip_spar"), [[Loc.t("vip_spar"), func(): _vip_spar_go()], [Loc.t("vip_spar_no"), func(): phase = "play" if steps[si]["type"] != "tbc" else "free"]])

func _vip_spar_go() -> void:
	_mg = {"p": vip.counter_front, "indoors": true, "phase": "free" if steps[si]["type"] == "tbc" else "play"}
	phase = "play"
	_start_boxing(_minigame_over.bind(true))

## Josefa pays up: two thousand five hundred... pesetas
func josefa_reward() -> void:
	money += 2500
	_refresh_counts()
	hud.toast("+2500", 2.6)
	Sfx.jingle([523, 659, 784, 1047, 1319], 0.09)
	get_tree().create_timer(2.8).timeout.connect(func():
		money -= 2485
		_refresh_counts()
		hud.toast(Loc.t("t_pesetas"), 5.0)
		Sfx.beep(196.0, 0.5, 3, -12.0, -60.0)
		var j = named["josefa"]                 # ...and while she is at it, she has another errand for you
		say(j.shown_name(), Loc.t("josefa_bridge"), j.voice, func():
			_complete_step()
			get_tree().create_timer(5.0).timeout.connect(_negocio_new.bind("informatica"))))

## sleep is over: on to the next day
## the cooperative: Loli has the gate rolled open (the step that follows keeps it open, see "gate" in missions.gd)
func coop_open() -> void:
	hud.toast(Loc.t("t_gate"), 3.5)
	Sfx.noise(1.2, -14.0)
	Sfx.beep(70.0, 1.2, 3, -16.0, 25.0)
	_complete_step()

## which step of the chain has this id
func _idx(id: String) -> int:
	return Missions.index_of(id)

## a talk step may only be open on some days of the week, or between some hours
func _step_open(s: Dictionary) -> bool:
	if s.has("days") and not (weekday in s["days"]):
		return false
	if s.has("hours"):
		var h: Array = s["hours"]
		return (clock >= h[0] and clock < h[1]) if h[0] <= h[1] else (clock >= h[0] or clock < h[1])
	return true

func _complete_step() -> void:
	var s: Dictionary = steps[si]
	chismes.step_done(String(s["id"]))           # (the last step of a mission: the town will talk about it)
	if s.has("thanks"):
		folk.add(s["thanks"], 10)
	if s.has("toast"):
		hud.toast(Loc.t(s["toast"]))
	elif s.get("done", false):
		var pay: int = int(s.get("pay", 0)) + (delivered * 5 if s["type"] == "deliver" else 0)
		money += pay
		_refresh_counts()
		hud.stamp(Loc.t("stamp_done"))           # (and no notice as well: the stamp and the money going up on the slate say it all)
		Sfx.jingle([523, 659, 784, 1047], 0.12)
	if s.get("done", false):
		add_pc(int(s.get("pc", 5)))              # (a main mission: five, from Alberto's on)
		_mission_done()
	begin_step(si + 1)

func _arrive() -> void:
	var s: Dictionary = steps[si]
	checkpoint = places[s["place"]]
	phase = "talking"
	if s.has("npc"):
		folk.meet(s["npc"])
	if s.get("inside", false):          # up to the counter
		player.p = vip.counter_front
		player.h = 0.0
		player.sync()
	if in_car != null:
		in_car.set_speed(in_car.vel * 0.2)
	if s.has("passenger"):
		var n = named[s["passenger"]]
		if in_car != null:
			in_car.seat({}, 1)
		if not n.away and n.p.distance_to(player.p) < 6.0:        # (walked here with you: stays where they are)
			n.home = n.p
		n.away = false
		n.visible = true
		n.p = (_free_side(in_car) if in_car != null else player.p + Vector2(1.2, 0.6)) if n.p.distance_to(player.p) >= 6.0 or in_car != null else n.p
		n.home = n.p
		n.sync()
	var after := func():
		phase = "play"
		_after_step_talk()
	if s["type"] == "deliver":
		hud.timer_slot.visible = false
		delivery_time = s["time"] - timer
		delivered = bottles
		var keep := bottles
		bottles = 0
		_show_bottles()
		set_target(null, false)
		var first: String = Loc.t("eusebio_6") if keep == 6 else (Loc.t("eusebio_mid") % keep if keep >= 3 else Loc.t("eusebio_low") % keep)
		var e = named[s["npc"]]
		say(e.shown_name(), [first, Loc.t("eusebio_thanks")], e.voice, after)
	elif s.has("lines"):
		var n3 = named[s["npc"]]
		say(n3.shown_name(), Loc.t(s["lines"]), n3.voice, after)
	else:
		after.call()

func _fail(why: String) -> void:
	phase = "failed"
	retries += 1
	Sfx.noise(0.5, -8.0)
	Sfx.beep(220.0, 0.5, 3, -10.0, -150.0)
	hud.show_overlay(Loc.t("fail_%s_t" % why), "", Loc.t("fail_" + why), Loc.t("fail_retry"), 40)

func _retry() -> void:
	hud.hide_overlay()
	var c = in_car if in_car != null else paca_car
	if in_car == null:
		_enter_car(c)
	var a: Dictionary = places["coop_yard"]       # back to the pallet, nose to the gate
	c.repair()
	police.reset()
	c.place(a["p"], atan2(-a["u"].x, -a["u"].y))
	cam_yaw = c.h
	phase = "play"
	begin_step(si)

## Sleep has a cooldown of 24 game hours (the user, 21 Nov 2026), counted from when you went to bed: sleep at ten one
## night and you can again at ten the next. The story's bedtime is never held back.
const SLEEP_EVERY := 24.0

func _nap_ready() -> bool:
	if steps[si]["type"] == "sleep":
		return true
	return not stats.has("slept_h") or llamadas.now() - float(stats["slept_h"]) >= SLEEP_EVERY

## when you can sleep again, as the calendar leaf would say it ("LUNES · 22:00")
func _nap_when() -> String:
	var at: float = float(stats.get("slept_h", 0.0)) + SLEEP_EVERY
	var mins := int(floor(fmod(at, 24.0) * 60.0))
	var days_on := int(floor(at / 24.0)) - int(day_n)
	return Loc.t("wd_%d" % posmod(weekday + days_on, 7)).to_upper() + " · %02d:%02d" % [mins / 60, mins % 60]

## to bed: the screen goes dark and it is the next morning
func _go_to_sleep() -> void:
	stats["slept_h"] = llamadas.now()
	phase = "ending"
	set_target(null, false)
	var tw := create_tween()
	tw.tween_property(hud.fade, "modulate:a", 1.0, 1.4)
	tw.tween_interval(0.5)
	tw.tween_callback(_wake_up)

func _wake_up() -> void:
	if clock >= 5.0:                 # (after midnight it is already tomorrow)
		weekday = (weekday + 1) % 7
		day_n += 1
	set_time(8.0)
	police.reset()
	if in_car != null:
		_reset_car_idle()
		in_car.set_speed(Vector2.ZERO)
	phase = "play" if steps[si]["type"] != "tbc" else "free"
	create_tween().tween_property(hud.fade, "modulate:a", 0.0, 1.6)
	hud.obj_tag.text = _tag()
	Sfx.jingle([523, 659, 784, 1047], 0.12)
	if steps[si]["type"] == "sleep":
		_complete_step()
	else:
		_save(save_si)

## The story's bedtime: once Tía Paca has said her piece you go into the house and lie down in your bed (the user, 16
## November 2026, asked whether that should be so: "Sí"). The arrow leads to your door; inside it does not show.
## With no house to go into (an old map), the screen goes dark straight away as it did before.
func _to_bed() -> void:
	if casa == null:
		_go_to_sleep()
		return
	_step_flag = "bed"
	set_target(entradas.spot(casa, false), false)

## a nap at home whenever you like (not with a delivery on the roof): in your bed, inside the house (casa_dentro.gd;
## before 16 November 2026 it was anywhere in the street by your door). At bedtime in the story, the same bed.
func _can_nap() -> bool:
	if casa == null:
		return (phase == "play" or phase == "free") and in_car == null and not indoors and dlg == null and steps[si]["type"] != "deliver" and side == null \
			and steps[si]["type"] != "sleep" and player.p.distance_to(places["home"]["p"]) < 7.0 and comida.faint == null
	return (phase == "play" or phase == "free") and in_car == null and indoors and inside_of == casa and dlg == null and steps[si]["type"] != "deliver" \
		and side == null and (steps[si]["type"] != "sleep" or _step_flag == "bed") and casa.bed_near(player.p) and comida.faint == null

## in front of your wardrobe, at home
func _can_dress() -> bool:
	return casa != null and (phase == "play" or phase == "free") and in_car == null and indoors and inside_of == casa and dlg == null \
		and casa.wardrobe_near(player.p)

# ---------------- the wardrobe (the user, 16 November 2026) ----------------
## "El armario solo tendrá el lustre que selecciona el jugador en el creador de personaje + el pañuelo de la peña":
## what you chose in the creator's Pintas, each with taking it off where that can be done, and your peña's neckerchief
## (Creator.WARDROBE). What you own is stats["armario"]: option -> the values you have (clothes shops will add to it).
func armario_owned() -> Dictionary:
	if not stats.has("armario") or not (stats["armario"] is Dictionary):
		stats["armario"] = Creator.wardrobe_from(look_sel)
	var own: Dictionary = stats["armario"]
	for k in own.keys():                         # (whole numbers again, after a save: JSON keeps them as decimals)
		var vals: Array = []
		for v in own[k]:
			vals.append(int(v))
		own[k] = vals
	for opt in Creator.WARDROBE:                 # (something new in the wardrobe since this game was saved)
		if not own.has(str(opt)):
			own[str(opt)] = Creator.wardrobe_from(look_sel)[str(opt)]
		for v in Creator.WARDROBE_ONLY_VALUES.get(opt, []):      # (the peña's T-shirt, in a wardrobe from before it)
			var at: int = Creator.OPTIONS[opt]["values"].find(v)
			if at >= 0 and not ((own[str(opt)] as Array).has(at)):
				own[str(opt)].append(at)
	return own

func _open_armario() -> void:
	_armario_back = phase
	phase = "armario"
	_armario_was = look_sel.duplicate()
	armario_row = 1
	_face_turn = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE      # (its buttons can be clicked)
	player.p = casa.wardrobe_spot                    # (in front of it)
	entradas.visible = false                         # (the way out and the rest of the screen: not in the picture)
	hud.play_ui.visible = false
	hud.set_prompt("")
	Sfx.beep(392.0, 0.06, 2, -16.0)
	_refresh_armario()

## The clothes shop's fitting room (the MaxiPrecio, the user, 23 Nov 2026: "Que aquí se pueda comprar de momento toda la
## ropa (no zapatos ni complementos ni gorras) y vaya directa al armario del jugador, que de momento todo valga 20€"): the
## wardrobe's screen with one row, every garment there is. You try them on, buy what you like (it goes to your wardrobe
## at home: stats["armario"]) and leave as you came in. maxi.gd opens it.
const ROPA := 15                 # the creator's option for clothes (Creator.OPTIONS "top")
const ROPA_COLOUR := 2           # ...and for their colour ("shirt"): changed in the shop with LT / RT, Z / X or the row's arrows
var shop_ropa = null             # {"face", "side", "price", "who", "bought"} while it is open

## What the open shop sells, and the option for its colour: the clothes (the MaxiPrecio's Maxi) or the shoes (the
## Pisacastaña's Manuela, manuela.gd: the user, 23 Nov 2026, "Las dos opciones me gustan").
func _so() -> int:
	return int(shop_ropa.get("opt", ROPA)) if shop_ropa != null else ROPA

func _sc() -> int:
	return int(shop_ropa.get("col", ROPA_COLOUR)) if shop_ropa != null else ROPA_COLOUR

## no colour to choose: what the shop sells comes in its own (the optician's glasses: col -1), or this one takes none
func _col_off() -> bool:
	return _sc() < 0 or Creator.not_used(look_sel, _sc())

const GLASSES := 12              # the creator's option for glasses (Creator.OPTIONS "glasses"): the opticians' (fatima.gd)

## the garments a shop has: every one the creator offers (the peña's T-shirt only at home; no going barefoot)
func ropa_for_sale() -> Array:
	var out: Array = []
	var opt := _so()
	for i in range((Creator.OPTIONS[opt]["values"] as Array).size()):
		if not Creator.skipped(opt, i) and not (Creator.NOTHING.has(opt) and i == int(Creator.NOTHING[opt])) 				and not (shop_ropa != null and (shop_ropa.get("skip", []) as Array).has(i)):
			out.append(i)
	return out

## `spot` where you stand to try things on, `face` the way you look (the camera comes from there), `side` where it
## leans to; `who` the shop's clerk; `kind` what it sells if not the clothes: {opt, col, title, poor, bought, have, have_btn}
## (the creator's options for it and its colour, the screen's title, the clerk's lines when you cannot pay and when you
## buy, the words for one that is yours already)
func open_shop_ropa(spot: Vector2, face: float, side: Vector2, price: int, who, kind := {}) -> void:
	shop_ropa = {"face": face, "side": side.normalized() if side.length() > 0.01 else Vector2(-cos(face), sin(face)), "price": price, "who": who, "bought": 0,
		"opt": int(kind.get("opt", ROPA)), "col": int(kind.get("col", ROPA_COLOUR)), "title": String(kind.get("title", "arm_shop_title")),
		"poor": String(kind.get("poor", "maxi_poor")), "bought_line": String(kind.get("bought", "maxi_bought")),
		"have": String(kind.get("have", "arm_have")), "have_btn": String(kind.get("have_btn", "arm_have_btn")), "skip": kind.get("skip", []),
		"free": kind.get("free")}      # (a first one given: {stat, then, line}; Fátima's first pair)
	_armario_back = phase if phase != "talking" else "play"
	phase = "armario"
	_armario_was = look_sel.duplicate()
	armario_row = 1
	_face_turn = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	player.p = spot
	entradas.visible = false
	hud.play_ui.visible = false
	hud.set_prompt("")
	Sfx.beep(392.0, 0.06, 2, -16.0)
	_refresh_armario()
	_draw_ropa_icons()

## is this garment yours, in the colour you have on now? (the user, 23 Nov 2026: "así solo compras la del color que
## quieres": you buy it in that colour, and the colour goes into your wardrobe with it)
func _shop_owns(g: int) -> bool:
	var own: Dictionary = armario_owned()
	var sel := look_sel.duplicate()
	sel[_so()] = g
	var col_ok: bool = _sc() < 0 or Creator.not_used(sel, _sc()) or (own.get(str(_sc()), []) as Array).has(int(look_sel[_sc()]))
	return (own.get(str(_so()), []) as Array).has(g) and col_ok

## the fitting room's grid: the arrows and the stick about it, a click on a picture, accept buys, back leaves; the
## triggers (Z / X, the colour row's arrows) the colour
func _shop_input(what: String) -> void:
	var sale: Array = ropa_for_sale()
	var at: int = maxi(0, sale.find(int(look_sel[_so()])))
	var cols: int = hud.SHOP_COLS
	if what == "col_prev" or what == "col_next":
		if _col_off():
			return
		var nc: int = (Creator.OPTIONS[_sc()]["values"] as Array).size()
		look_sel[_sc()] = (int(look_sel[_sc()]) + (1 if what == "col_next" else nc - 1)) % nc
		Sfx.beep(600.0, 0.04, 1, -18.0)
		_refresh_armario()
		_draw_ropa_icons()
		return
	match what:
		"left":
			at = (at + sale.size() - 1) % sale.size()
		"right":
			at = (at + 1) % sale.size()
		"up":
			if at - cols >= 0:
				at -= cols
		"down":
			if at + cols < sale.size():
				at += cols
			elif at / cols < (sale.size() - 1) / cols:      # (nothing right under it on the last row: its last one)
				at = sale.size() - 1
		"accept":
			_shop_buy()
			return
		"back":
			_close_armario(false)
			return
		_:
			if not what.begins_with("pick_"):
				return
			at = clampi(int(what.substr(5)), 0, sale.size() - 1)
	if int(look_sel[_so()]) == int(sale[at]):
		return
	look_sel[_so()] = sale[at]
	Sfx.beep(520.0, 0.04, 1, -18.0)
	_refresh_armario()

## The grid's pictures: you, from the chest down to the knees, in each garment in your own colours, drawn a few at a time
## in little worlds of their own (as the saved games' photos are: portrait.gd) and kept while the colours are the same.
var _ropa_tex := {}
var _trig_down := [false, false]             # (the triggers held: one colour a press)
var _ropa_drawing := false
func _ropa_key(g: int) -> String:
	var sel: Array = look_sel.duplicate()
	sel[_so()] = g
	return _ropa_key_of(g, Creator.look(sel))

func _ropa_key_of(g: int, lk: Dictionary) -> String:
	return "%d|%d|%s|%s|%s|%s|%s|%s|%s|%s|%s" % [_so(), g, lk.get("shirt"), lk.get("shirt2"), lk.get("shirt3"), lk.get("skin"), lk.get("build"), lk.get("shoes"),
		lk.get("hair"), lk.get("hair_style"), lk.get("face")]      # (the last three for the optician's pictures: your face)

func _draw_ropa_icons() -> void:
	if _ropa_drawing:
		return
	_ropa_drawing = true
	var sale: Array = ropa_for_sale()
	var base: Array = look_sel.duplicate()
	var todo: Array = []
	for i in range(sale.size()):
		var sel: Array = base.duplicate()
		sel[_so()] = sale[i]
		var lk: Dictionary = Creator.look(sel)
		var key := _ropa_key_of(sale[i], lk)
		if not _ropa_tex.has(key):
			todo.append([i, key, lk])
	var batch := 6
	for b in range(0, todo.size(), batch):
		var vps: Array = []
		for t in todo.slice(b, b + batch):
			var vp: SubViewport = RopaIcon.viewport(t[2], Vector2i(224, 224), _so() != ROPA and _so() != GLASSES, _so() == GLASSES)      # (shoes: your feet; glasses: your face)
			add_child(vp)
			vps.append([vp, t])
		for k in range(4):
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		for pair in vps:
			var tex := ImageTexture.create_from_image((pair[0] as SubViewport).get_texture().get_image())
			_ropa_tex[pair[1][1]] = tex
			if shop_ropa != null:
				hud.shop_grid_icon(int(pair[1][0]), tex)
			(pair[0] as SubViewport).queue_free()
		if shop_ropa == null:
			break
	_ropa_drawing = false
	if shop_ropa != null and ((_sc() >= 0 and look_sel[_sc()] != base[_sc()]) or look_sel[21] != base[21] or look_sel[22] != base[22]):
		_draw_ropa_icons()                       # (the colour changed while they were drawn: those, now)

func _shop_buy() -> void:
	var sel: int = int(look_sel[_so()])
	var own: Dictionary = armario_owned()
	var have: Array = own.get(str(_so()), [])
	var who = shop_ropa["who"]
	if _shop_owns(sel):
		Sfx.beep(330.0, 0.05, 1, -18.0)
		return
	var price: int = int(shop_ropa["price"])
	if money < price:
		Sfx.beep(196.0, 0.12, 1, -16.0)
		hud.toast(Loc.t("t_ropa_poor") % price, 3.0)
		if who != null and is_instance_valid(who):
			who.bark(Loc.t(String(shop_ropa["poor"])).pick_random(), 3.0)
		return
	money -= price
	_refresh_counts()
	if not have.has(sel):
		have.append(sel)
	own[str(_so())] = have
	if not _col_off():
		var cols_have: Array = own.get(str(_sc()), [])
		if not cols_have.has(int(look_sel[_sc()])):
			cols_have.append(int(look_sel[_sc()]))    # (the colour too: yours from now on, in the wardrobe)
		own[str(_sc())] = cols_have
	shop_ropa["bought"] = int(shop_ropa["bought"]) + 1
	stats["ropa_comprada"] = int(stats.get("ropa_comprada", 0)) + 1
	Sfx.jingle([659, 784, 988], 0.07)
	hud.toast(Loc.t("t_ropa_armario") % String(Loc.t("c_values")[_so()][sel]), 3.5)
	var line := String(shop_ropa["bought_line"])
	var free = shop_ropa.get("free")
	if free != null:                             # the one given: taken, the rest at their price
		stats[String(free["stat"])] = day_n
		shop_ropa["price"] = int(free["then"])
		shop_ropa["free"] = null
		line = String(free["line"])
	if who != null and is_instance_valid(who):
		who.bark(Loc.t(line).pick_random(), 3.5)
	_refresh_armario()

func _refresh_armario() -> void:
	_apply_look()
	var own: Dictionary = armario_owned()
	var names: Array = Loc.t("c_names")
	var values: Array = Loc.t("c_values")
	if shop_ropa != null:                        # the shop: a picture of every garment, and what each costs
		var sel: int = int(look_sel[_so()])
		var sale: Array = ropa_for_sale()
		var cells: Array = []
		for g in sale:
			cells.append({"name": String(values[_so()][g]), "tag": Loc.t(String(shop_ropa["have"])) if _shop_owns(g) else Loc.t("arm_price") % int(shop_ropa["price"]),
				"icon": _ropa_tex.get(_ropa_key(g))})
		var buy: String = Loc.t(String(shop_ropa["have_btn"])) if _shop_owns(sel) else Loc.t("arm_buy") % int(shop_ropa["price"])
		var col := {} if _sc() < 0 else {"name": "%s: %s" % [Loc.t("arm_colour"), "—" if _col_off() else String(values[_sc()][look_sel[_sc()]])],
			"colour": null if _col_off() else Creator.swatch(_sc(), look_sel[_sc()])}      # (none at all: the glasses come in their own)
		hud.show_shop_grid(Loc.t(String(shop_ropa["title"])), cells, sale.find(sel), buy, Loc.t("arm_leave"), col)
		return
	var shown: Array = []
	for i in Creator.WARDROBE:
		var have: Array = own.get(str(i), [look_sel[i]])
		var off: bool = Creator.not_used(look_sel, i) or have.size() < 2
		shown.append({"name": names[i], "value": "—" if Creator.not_used(look_sel, i) else String(values[i][look_sel[i]]), "colour": Creator.swatch(i, look_sel[i]), "off": off})
	hud.show_wardrobe(Loc.t("arm_title"), shown, armario_row - 1)

## what: up | down | left | right | accept | back
func _armario_input(what: String) -> void:
	if shop_ropa != null:
		_shop_input(what)
		return
	var n: int = Creator.WARDROBE.size()
	armario_row = clampi(armario_row, 1, n)
	match what:
		"up":
			armario_row = (armario_row + n - 2) % n + 1
		"down":
			armario_row = armario_row % n + 1
		"left", "right":                         # only through what you have
			var opt: int = Creator.WARDROBE[armario_row - 1]
			var have: Array = armario_owned().get(str(opt), [look_sel[opt]])
			if have.size() < 2:
				return
			var at: int = maxi(0, have.find(look_sel[opt]))
			look_sel[opt] = int(have[(at + (1 if what == "right" else have.size() - 1)) % have.size()])
		"accept":
			_close_armario(true)
			return
		"back":
			_close_armario(false)
			return
		_:
			if what.begins_with("row_prev_") or what.begins_with("row_next_"):
				var next := what.begins_with("row_next_")
				var target := int(what.substr(9)) + 1
				if target < 1 or target > n:
					return
				armario_row = target
				var opt: int = Creator.WARDROBE[armario_row - 1]
				if not Creator.not_used(look_sel, opt):
					var have: Array = armario_owned().get(str(opt), [look_sel[opt]])
					if have.size() >= 2:
						var at: int = maxi(0, have.find(look_sel[opt]))
						look_sel[opt] = int(have[(at + (1 if next else have.size() - 1)) % have.size()])
			elif what.begins_with("row_"):
				var target := int(what.substr(4)) + 1
				if target < 1 or target > n:
					return
				armario_row = target
			else:
				return
	Sfx.beep(520.0, 0.04, 1, -18.0)
	_refresh_armario()

func _close_armario(keep: bool) -> void:
	var shop = shop_ropa
	shop_ropa = null
	if shop != null:
		keep = false                             # (out of the shop as you came in: what you bought waits in your wardrobe)
	if not keep:
		look_sel = _armario_was.duplicate()
	_apply_look()
	hud.hide_creator()
	phase = _armario_back
	entradas.visible = true
	hud.play_ui.visible = true
	if not Touch.on:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.h = PI / 2.0 if shop == null else float(shop["face"])      # (turned to the room, the wardrobe at your back)
	player.sync()
	_door_cool = 0.4
	Sfx.beep(660.0 if keep else 330.0, 0.06, 2, -16.0)
	if keep or (shop != null and int(shop["bought"]) > 0):
		_save(save_si)                           # (what you have on is kept; what you bought, too)
	if shop != null and shop["who"] != null and is_instance_valid(shop["who"]):
		shop["who"].bark(Loc.t("maxi_bye").pick_random(), 3.5)

func _stat_lines() -> Array:
	return ["%s:  %d" % [Loc.t("st_bumped"), bumped], "%s:  %d" % [Loc.t("st_saffron"), int(stats.get("azafran_cogido", saffron))], "%s:  %d" % [Loc.t("st_retries"), retries],
		"%s:  %d" % [Loc.t("st_broken"), props.broken_count], "%s:  %d €" % [Loc.t("st_money"), money]]

# ---------- the log, and the minigames you open along the way ----------
## The Agenda: six pages (main missions, side missions, minigames, neighbours, the figures out of the gumball machines,
## the radio). The first row turns the page.
## Misiones (the old Agenda's first four pages; the user, 30 Nov 2026: "que la Agenda se llame Misiones y solo dejamos
## eso ... Que Misiones tenga la interfaz del resto de opciones"): on the wall, like the rest of the menu
const MISIONES := ["log", "log_side", "log_bg", "log_games"]

## the minigames, each level a row to play it (the Agenda's page, and the Modo Chavisca's own page in the pause menu)
func _minigame_items() -> Array:
	var items: Array = []
	for mg in Missions.MINIGAMES:
		var info: Dictionary = Missions.MINIGAMES[mg]
		var open: int = int(unlocked.get(mg, 0))
		if open <= 0:
			items.append(_plain("???  ·  %s" % Loc.t("log_closed"), 17))
			items.append(_plain(Loc.t(info["unlock"]), 14))
			continue
		if in_mission() or side != null:
			items.append(_plain(Loc.t("log_not_now"), 14))
		if info.get("bets", false):              # (El Cuartos's bets: no levels; the count, and the next match)
			items.append({"text": Loc.t(info["title"]), "do": _play_minigame.bind(mg, 0), "size": 19})
			items.append(_plain(apuestas.record_line() if apuestas != null else "", 15))
			continue
		if info.get("run", false):               # (Koke's taxi: one run, no levels; its best shift)
			var best: Array = stats.get("kokas_best", [0, 0])
			items.append({"text": Loc.t(info["title"]), "do": _play_minigame.bind(mg, 0), "size": 19})
			items.append(_plain(Loc.t("log_kokas_best") % [int(best[0]), trabajos._eur(int(best[1]))], 15))
			continue
		var levels: Array = info["levels"]
		for lv in range(levels.size() if info.get("all_open", false) else mini(open, levels.size())):     # (ajedrez: every level at once, each with its own name)
			var foe: String = Loc.t(levels[lv]["name"]) if levels[lv].has("name") else named[levels[lv]["npc"]].shown_name()
			items.append({"text": Loc.t("log_level") % [Loc.t(info["title"]), lv + 1, foe], "do": _play_minigame.bind(mg, lv), "size": 19})
		items.append(_plain(Loc.t("log_best") % [int(stats.get(mg + "_wins", 0)), int(stats.get(mg + "_fights", 0)), int(stats.get(mg + "_best", 0))], 15))
		if not chavisca:
			items.append(_plain(Loc.t("log_opened") % Loc.t(info["unlock"]), 13))
	if coop and xandro != null:
		items.append({"text": Loc.t("xandro_coop_menu"), "do": _play_minigame.bind("xandro", 0), "size": 19})
	return items

## the missions' register (registro.gd, data/misiones.json): where each mission stands, for the Agenda
var _registro = null
func registro():
	if _registro == null:
		_registro = RegistroS.new(self)
	return _registro

func _agenda_page(id: String) -> Dictionary:
	var n: int = MISIONES.find(id)
	var titles := ["log_main", "log_side", "log_bg_title", "log_games"]
	var items: Array = [{"text": Loc.t("log_page") % [n + 1, MISIONES.size()], "value": Loc.t(titles[n]), "size": 20,
		"left": _goto.bind(MISIONES[(n + MISIONES.size() - 1) % MISIONES.size()]), "right": _goto.bind(MISIONES[(n + 1) % MISIONES.size()])}]
	match n:
		0:                                           # the story: the chain's missions as ever, then the rest of the register's (registro.gd)
			for m in RegistroS.de_tipo("historia"):
				if m.has("cadena"):
					var mm = RegistroS._chain(String(m["cadena"]))
					if mm == null:
						continue
					if si > mm["last"]:
						items.append(_plain("%s  ·  %s" % [Loc.t(mm["title"]), Loc.t("log_done")], 17))
					elif si >= mm["first"]:
						items.append(_plain("%s  ·  %s" % [Loc.t(mm["title"]), Loc.t("log_now")], 17))
						if steps[si].has("obj"):
							items.append(_plain("      " + Loc.t(steps[si]["obj"]), 14))
					else:
						items.append(_plain("???", 17))
				else:
					var st: String = registro().estado(m)
					items.append(_plain("%s  ·  %s" % [Loc.t(String(m["titulo"])), Loc.t("log_done" if st == "hecha" else "log_now")] if st != "" else "???", 17))
		1, 2:                                        # the errands; and "de fondo": what runs alongside the game all the time (the user, 21 Nov 2026)
			var tipos: Array = ["encargo", "trabajo"] if n == 1 else ["fondo"]
			var any := false
			for m in RegistroS.todas():
				if not (String(m["tipo"]) in tipos) or m.get("sinagenda", false):
					continue
				var line: Array = registro().linea(m)
				if not line.is_empty():
					if String(m["id"]) == "casa" and fondo_casa != null and fondo_casa.trackable():      # (to follow: the arrow to the nearest cash machine; the user, 5 Dec 2026)
						items.append({"text": "%s  ·  %s" % [line[0], line[1]], "do": _follow_casa})
					else:
						items.append(_plain("%s  ·  %s" % [line[0], line[1]], 17))
					any = true
			if n == 1:
				if not any:
					items.append(_plain(Loc.t("log_none"), 15))
				if negocio("restaurantes"):
					items.append(_plain(Loc.t("log_thu"), 14))
				var known: Array = Missions.BUSINESSES.keys().filter(func(b): return negocio(b)).map(func(b): return Loc.t(Missions.BUSINESSES[b]))
				if not known.is_empty():
					items.append(_plain(Loc.t("log_negocios") % " · ".join(known), 14))
				if pc_on():
					items.append(_plain(Loc.t("log_pc") % pc, 14))
			else:
				if not any:
					items.append(_plain(Loc.t("log_bg_none"), 15))
				items.append(_plain(Loc.t("log_bg_how"), 12))
		3:
			items.append_array(_minigame_items())
	items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause")})
	return {"title": Loc.t("m_log").to_upper(), "sub": _tag(), "items": items, "back": "pause", "foot": Loc.t("log_foot"), "window": 14}

# ---------- the Agenda (comunidad.gd; "la Comunidad" until the user renamed it, 30 Nov 2026): a key item Tía Paca gives
# you, in the notebook: Vecinos, Ubicaciones, Colección, Radio, Miscelánea ----------
const AGENDA := ["com_folk", "com_places", "log_gacha", "log_radio", "com_misc"]
const COMUNIDAD := AGENDA
const AGENDA_TABS := [Color("3b5fa8"), Color("d9643a"), Color("c94f7c"), Color("8a4fb8"), Color("5aa84f")]

## the Agenda, from the bag (inventario.gd, "Usar"): the pause menu on its first page
func open_agenda() -> void:
	if not menu.visible:
		_open_pause()
	menu.open("com_folk")
func _comunidad_page(id: String) -> Dictionary:
	var n: int = COMUNIDAD.find(id)
	var turn_l: Callable = _goto.bind(COMUNIDAD[(n + COMUNIDAD.size() - 1) % COMUNIDAD.size()])
	var turn_r: Callable = _goto.bind(COMUNIDAD[(n + 1) % COMUNIDAD.size()])
	var items: Array = [{"text": Loc.t("log_page") % [n + 1, COMUNIDAD.size()], "value": Loc.t(COMUNIDAD[n]), "size": 20, "left": turn_l, "right": turn_r}]
	match COMUNIDAD[n]:
		"com_folk":                                  # the neighbours: a card each, "???" and a black shape until you have talked to them
			for r in recalls:                        # somebody you said no to on the phone: ring them (from the Agenda's old page)
				if named.has(r["npc"]):
					items.append({"text": Loc.t("log_call_back") % named[r["npc"]].shown_name(), "do": _call_back.bind(r), "size": 19, "left": turn_l, "right": turn_r})
			items.append(_plain(Loc.t("com_folk_count") % [comunidad.count_met(), ComunidadS.roster().size()], 15))
			gacha._take_photos()                     # (their photos: the gumball figures', taken the first time either page is opened)
			for who in ComunidadS.roster():
				items.append(_folk_card(who, turn_l, turn_r))
			items.append(_plain(Loc.t("log_folk_how"), 12))
		"com_places":                                # the places: found on passing by
			var all: Array = comunidad.places()
			items.append(_plain(Loc.t("com_places_count") % [comunidad.count_places(), all.size()] + "  ·  " + Loc.t("com_place_how"), 15))
			var found: Array = all.filter(func(r): return comunidad.place_open(r[0]))      # (those found first; the rest "???")
			for row in found + all.filter(func(r): return not comunidad.place_open(r[0])):
				var open: bool = comunidad.place_open(row[0])
				items.append({"card": true, "text": comunidad.place_name(row) if open else "???", "locked": not open, "pic": false,
					"lines": [comunidad.place_street(row[0]) if open else ""], "left": turn_l, "right": turn_r})
		"log_gacha":                                 # the figures: everyone who can come out of a ball, in black until they have
			items.append(_plain(Loc.t("gacha_count") % [gacha.owned(), GachaS.FIGURES.size()], 17))
			items.append({"text": "", "grid": gacha.cells(), "cols": 8, "plain": true})
			items.append(_plain(Loc.t("log_gacha_how") % GachaS.PRICE, 12))
		"log_radio":                                 # the dial: every station, what it says it is and what it plays
			for k in range(Ambience.stations.size()):
				var st: Dictionary = Ambience.stations[k]
				var tunes: Array = []
				for path in st["tracks"]:
					var parts: Array = Ambience.song_parts(path)
					if parts[1] != "":
						tunes.append((String(parts[0]) + " — " if parts[0] != "" else "") + String(parts[1]))
				items.append({"text": st["name"], "logo": st["logo"], "sub": st["about"], "plain": true, "on": Ambience.station == k + 1, "on_text": Loc.t("log_radio_on"),
					"songs": "  ·  ".join(tunes) if not tunes.is_empty() else Loc.t("log_radio_none")})
			items.append(_plain(Loc.t("log_radio_how") % Controls.glyph("radio"), 12))
		"com_misc":                                  # the counters
			var pairs: Array = []
			for c in comunidad.counters():
				pairs.append([Loc.t(c[0]), c[1]])
			items.append({"text": "", "pairs": pairs, "plain": true})
	items.append({"text": Loc.t("m_back"), "do": _goto.bind("pause"), "left": turn_l, "right": turn_r})
	# (the radio's page is a long one: it does without the day over the title, to fit)
	return {"title": Loc.t("m_comunidad").to_upper(), "sub": "" if COMUNIDAD[n] == "log_radio" else _tag(), "items": items, "back": "pause",
		"foot": Loc.t("com_foot" if n == 0 else "log_foot"), "skin": "notebook", "tab": n, "tabs": AGENDA_TABS, "cover": Color("6b2a26"),
		"window": {"com_folk": 7, "com_places": 10}.get(COMUNIDAD[n], 0)}

## a neighbour's card: their figure's photo and name, where they go about and their trust; "???", a black shape and
## the hint (the street they have been seen on) until you have talked to them. Pressed, the map follows them.
func _folk_card(who: String, turn_l: Callable, turn_r: Callable) -> Dictionary:
	var known: bool = comunidad.met(who)
	var it := {"card": true, "tex": gacha.thumbs.get(who), "locked": not known, "left": turn_l, "right": turn_r}
	var lines: Array = []
	if known:
		it["text"] = comunidad.name_of(who)
		var where: String = comunidad.haunt(who)
		if where != "":
			lines.append(Loc.t("com_haunt") % where)
		lines.append_array(comunidad.kin(who))      # (their family, as the relationship tree has it: among those you have met)
		var t: int = folk.trust(who)
		it["trust"] = t / 100.0
		it["gold"] = folk.golden(who)
		it["value_text"] = str(t)
		var nb = named.get(who)
		if nb != null and is_instance_valid(nb) and not nb.away:
			it["do"] = select_mission.bind("npc:" + who)
			if track_pick == "npc:" + who:
				lines.append(Loc.t("com_following"))
	else:
		it["text"] = "???"
		var h: String = comunidad.hint(who)
		lines.append(Loc.t("com_hint") % h if h != "" else Loc.t("com_no_hint"))
	it["lines"] = lines
	return it

## a fight from the log (or from asking Fonsi): you are taken to the ring and put back where you were afterwards
func _play_minigame(id: String, _level: int) -> void:
	if paused:
		_close_pause()
	menu.close()
	if not (id in ["box", "jamon", "ajedrez", "kokas", "apuestas", "xandro"]) or dlg != null or not (phase == "play" or phase == "free" or phase == "talking") or steps[si]["type"] == "deliver" or in_mission() or side != null \
			or motin.busy() or comida.faint != null:
		hud.toast(Loc.t("log_not_now"), 3.0)
		if phase == "talking":
			phase = "play"
		return
	if id == "xandro":
		if phase == "talking":
			phase = "play" if steps[si]["type"] != "tbc" else "free"
		if xandro != null:
			xandro.open_coop_menu()
		return
	if id == "apuestas":                         # (El Cuartos: where he is, and the arrow to him if there is a match to bet on)
		if phase == "talking":
			phase = "play" if steps[si]["type"] != "tbc" else "free"
		apuestas.from_agenda()
		return
	if id == "kokas":                            # (Koke's taxi: to the yellow one, and in)
		if phase == "talking":
			phase = "play" if steps[si]["type"] != "tbc" else "free"
		_reset_car_idle()
		koke.from_agenda()
		return
	if in_car != null:
		_reset_car_idle()
		in_car.set_speed(Vector2.ZERO)
		_exit_car()
	if id == "jamon":                            # the riot outside Henry's, there and then (no Puntos Cívicos this way)
		indoors = false
		motin.replay()
		return
	if id == "ajedrez":                          # (ajedrez) taken to the square's board, and the side asked
		if phase == "talking":
			phase = "play" if steps[si]["type"] != "tbc" else "free"
		indoors = false
		ajedrez.from_agenda(_level)
		return
	_mg = {"p": player.p, "indoors": indoors, "phase": "free" if steps[si]["type"] == "tbc" else "play"}
	indoors = true
	_start_boxing(_minigame_over)

func _minigame_over(won: bool, unlock_box := false) -> void:
	_fight_done(won)
	_leave_ring()
	indoors = _mg["indoors"]
	player.p = _mg["p"]
	if _mg.has("heading"):     # Return facing the arcade cabinet, with the hall already in view.
		player.h = _mg.heading
		cam_yaw = _mg.yaw
		cam_pos = _mg.eye
		cam_look = _mg.look
		cam.position = cam_pos
		cam.look_at(cam_look)
	else:
		cam_pos = Vector3(player.p.x, MapData.height(player.p) + 3.0, player.p.y - 3.0)
	player.sync()
	phase = _mg["phase"]
	if won:
		stats["box_wins"] = int(stats.get("box_wins", 0)) + 1
	hud.toast(Loc.t("mg_won") if won else Loc.t("mg_lost"), 4.0)
	if won and unlock_box:
		_unlock("box")                          # include a first win at the counter in this same save
	_save(save_si)

## everybody out of the ring: the neighbours go home and Fonsi back behind his counter
func _leave_ring() -> void:
	_blink()
	for n in vip_crowd:
		n.away = true
		n.visible = false
	var f = named["vip"]
	f.p = f.home
	f.h = PI
	f.sync()

func _free_roam() -> void:
	hud.hide_overlay()
	hud.play_ui.visible = true
	create_tween().tween_property(hud.fade, "modulate:a", 0.0, 1.0)
	phase = "free"
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.set_objective(_tag(), Loc.t("obj_free"))

# ================= dialogue =================
## whoever goes by that name: somebody you know, or the neighbour you have just stopped (null if nobody is there)
func _speaker(who: String):
	for n in named.values():
		if n.shown_name() == who:
			return n
	if near_npc != null and is_instance_valid(near_npc) and near_npc.id == "" and generic_name(near_npc) == who:
		return near_npc
	return null

## the colour for a speaker's name tab: what they wear (hud.gd set_dlg_name); null for a voice with no figure
func _speaker_colour(n):
	if n == null or not is_instance_valid(n) or n.get("look_data") == null or not (n.look_data is Dictionary) or not n.look_data.has("shirt"):
		return null
	return Parts.col(int(n.look_data["shirt"]))

func say(who: String, lines, voice: String, on_done = null) -> void:
	var arr: Array = lines if lines is Array else [lines]
	arr = padron.by_name(arr, who)               # (your name instead of "hijo" or "hermosa", if they know it: padron.gd)
	dlg = {"lines": arr, "i": 0, "shown": 0.0, "voice": voice, "on_done": on_done, "cool": 0.25}
	dlg["from"] = _speaker(who)
	comunidad.said(dlg["from"])                  # (somebody beside you, not on the phone: in the Comunidad when it is over)
	hud.set_dlg_point(null)
	hud.set_dlg_name(who, _speaker_colour(dlg["from"]))
	hud.dlg_text.text = Loc.rich(arr[0])
	hud.dlg_text.visible_characters = 0
	hud.dlg_slot.visible = true
	hud.dlg_ready = false
	hud.set_prompt("")

func dialog_advance() -> void:
	if dlg == null or dlg["cool"] > 0.0:
		return
	var line: String = dlg["lines"][dlg["i"]]
	if dlg["shown"] < line.length():
		dlg["shown"] = float(line.length())
		hud.dlg_text.visible_characters = -1
		return
	dlg["i"] += 1
	dlg["shown"] = 0.0
	dlg["cool"] = 0.12
	if dlg["i"] >= dlg["lines"].size():
		var cb = dlg["on_done"]
		dlg = null
		hud.dlg_slot.visible = false
		comunidad.talk_over()
		if cb != null:
			cb.call()
	else:
		hud.dlg_text.text = Loc.rich(dlg["lines"][dlg["i"]])
		hud.dlg_text.visible_characters = 0

func _update_dialog(dt: float) -> void:
	if dlg == null:
		return
	# the tail of the bubble: at the phone if they are on the phone, at their head if they are standing there
	var from = dlg.get("from")
	if phone_call != null and phone_call.get("on", false):
		hud.set_dlg_point(hud.phone_point())
	elif from != null and is_instance_valid(from) and from.visible:
		var head: Vector3 = from.global_position + Vector3(0, 1.55 * float(from.look_data.get("scale", 1.0)), 0)
		hud.set_dlg_point(null if cam.is_position_behind(head) else cam.unproject_position(head))
	else:
		hud.set_dlg_point(null)
	dlg["cool"] -= dt
	var line: String = dlg["lines"][dlg["i"]]
	hud.dlg_ready = dlg["shown"] >= line.length()
	if dlg["shown"] >= line.length():
		return
	var before := int(dlg["shown"])
	var prof: String = dlg["voice"]
	var hush: bool = line.begins_with("~~")      # (a silence, not something said: no voice, and it takes its time -- Loc.rich)
	dlg["shown"] = minf(line.length(), dlg["shown"] + dt * Sfx.voice_speed(prof) * (0.3 if hush else 1.0))
	var now := int(dlg["shown"])
	if now != before:
		hud.dlg_text.visible_characters = now
		# the speaker "pronounces" the vowels; the last stretch of a question goes up
		var question := line.contains("?")
		for i in range(before, now):
			var ch := line.substr(i, 1)
			if hush or not Sfx.is_vowel(ch):
				continue
			var lift := 1.0
			if question and i > line.rfind("?") - 9 and i < line.rfind("?"):
				lift = 1.22
			var left := 0                      # vowels still to come: lets a voice shape the end of the line
			for j in range(i + 1, line.length()):
				if Sfx.is_vowel(line.substr(j, 1)):
					left += 1
					if left > 1:
						break
			Sfx.voice(ch, prof, lift, left + 1 if left < 2 else 0)

func talk_to(n, chat_only := false) -> void:
	comunidad.talked(n)                          # (in person: in the Comunidad once the talk is over, comunidad.gd)
	if vasile != null and vasile.asleep_talk(n):      # (Vasile asleep on his bench: a mumble, nothing more; vasile.gd)
		return
	var face := atan2(player.p.x - n.p.x, player.p.y - n.p.y)
	n.h = face
	talk_npc = n                                 # (one of the town's own: the talk is shot over the shoulder, _talk_camera)
	# hello: they know your face now, and it counts once a day (Alberto and La Chiki only once their mission is done)
	if n.id != "" and not ((n.id == "alberto" or n.id == "chiki") and si <= _idx("alberto_back") and phase == "play") and not (n.id == "luis" and not sabotaje.done()):
		folk.greet(n.id, day_n)
	if dev_trust and n.id != "":
		folk.add(n.id, 100)                      # (developer mode)
	if side != null and side["stage"] == "bring" and n.id == side["who"]:
		_side_over(true)
		return
	if trabajos != null and trabajos.hand_over(n):    # (an order of Henry's or Javi's, for them: before anything of their own)
		return
	if sopiss_gente != null and sopiss_gente.talk(n):     # (through the glass of the insurance office: an answer from inside)
		return
	if azafran != null and azafran.talk(n):          # (a saffron seller: what you have on you, sold)
		return
	player.h = face + PI
	var s: Dictionary = steps[si] if phase == "play" and si >= 0 else {}
	if chavisca:                                 # (the Modo Chavisca: only their talk; no errands, offers, sales, letters)
		if n.id == "vip" and not chat_only and vip != null and int(unlocked.get("box", 0)) > 0:
			_vip_spar()                          # (but Fonsi's ring: every minigame is open here)
			return
		if n.id == "cuartos" and not chat_only and apuestas != null and apuestas.talk(n):      # (and El Cuartos's bets)
			return
		if not chat_only and vasile != null and vasile.talk(n):      # (and Vasile's brick of wine)
			return
		if edut != null and edut.talk(n):         # (and Eduț's talks in turn, the truth at 100 of trust: edut.gd)
			return
		_chat(n, {})
		return
	if s.get("type", "") == "sign" and firmas != null:
		_ask_signature(n)
		return
	if paseos.out(n) and not (marcas != null and n in marcas._list):      # (after the signatures: out for a walk, their shop shut: only their talk, no shop in the street)
		var own: String = n.lines_key
		if Loc.t(own) is String:
			n.lines_key = "paseo_cerrao" if paseos.keeper(n) else "generic"      # (no talk of their own: "tengo cerrao", or a neighbour's)
		_chat(n, {})
		n.lines_key = own
		return
	if s.get("type", "") == "talk" and named[s["npc"]] == n and (_step_flag == "" or _step_flag == "declined"):
		if _step_open(s):
			var lines_key: String = s["lines"]
			if s["id"] == "alberto" and int(stats.get("firmas_fail", 0)) > 0:
				lines_key = "alberto_again"      # (not the whole speech again)
			var pitch = Loc.t(lines_key)
			if s["id"] == "alberto" and pitch is Array:
				pitch = firmas_plazo(pitch)
			if _step_flag == "declined":             # you said no before: no speech this time, only the question
				pitch = [Loc.t("offer_again").pick_random()]
				_step_flag = ""
			say(n.shown_name(), pitch, n.voice, _offer.bind(n, Loc.t(s["card"]), _accept.bind(_after_step_talk)) if _is_offer(s) else _after_step_talk)
		else:
			say(n.shown_name(), Loc.t("not_now"), n.voice)
		return
	if n.id == "vip" and _step_flag == "vip_retry":
		_vip_choice(true)
		return
	if n.id == "vip" and si > _idx("vip") and (phase == "play" or phase == "free"):
		if in_mission() or side != null:
			hud.toast(Loc.t("log_not_now"), 3.5)      # (and he gets on with his usual patter)
		else:
			_vip_spar()
			return
	if n.id == "alcalde" and not chat_only and (phase == "play" or phase == "free") and ajedrez.talk(n):      # (ajedrez) after the Recress, his chess
		return
	if n.id in ["alberto", "alcalde", "copista", "katakumba"] and not chat_only and (phase == "play" or phase == "free") and recress.talk(n):
		return
	if n.id == "repartidor":
		sabotaje.spoken(n)
		return
	if n.id in CartasS.CLERKS and not chat_only and (phase == "play" or phase == "free") and cartas.talk(n):      # Correa's clerks: talk, send a letter, leave
		return
	if n.id == "dolores" and folk.trust("dolores") >= 100 and not stats.has("dolores_delanno") and (phase == "play" or phase == "free"):
		stats["dolores_delanno"] = int(day_n)    # at a hundred of trust, once: where her surname came from (the user, 16 Nov 2026)
		say(n.shown_name(), Loc.t("dolores_delanno"), n.voice)
		return
	if n.id == "josefa" and not chat_only and (phase == "play" or phase == "free") and _josefa_job(n):
		return
	var eats: bool = negocio("restaurantes")     # (until Josefa has sent you to one, the restaurants are closed to you: they only chat)
	if n.id == "chiki" and not chat_only and (phase == "play" or phase == "free") and pintadas.talk(n):
		return
	if n.id == "luis" and eats and not chat_only and (phase == "play" or phase == "free") and sabotaje.talk(n):
		return
	if n.id in FOOD_SELLERS and eats and not chat_only and (phase == "play" or phase == "free"):
		_food_offer(n)
		return
	if n.id == "feliciano" and feliciano != null:   # (his Thursday, how far off it is, or the convent's bell: feliciano.gd)
		feliciano.talk(n)
		return
	if marciano != null and (phase == "play" or phase == "free") and marciano.talk(n):
		return
	if maxi != null and (phase == "play" or phase == "free") and maxi.talk(n):      # (maxi.gd: the MaxiPrecio's clerk)
		return
	if manuela != null and (phase == "play" or phase == "free") and manuela.talk(n):      # (manuela.gd: the Pisacastaña's clerk)
		return
	if fatima != null and (phase == "play" or phase == "free") and fatima.talk(n):        # (fatima.gd: the Óptica Corsa's optician)
		return
	if dalia != null and (phase == "play" or phase == "free") and dalia.talk(n):          # (dalia.gd: the Óptica Calia's optician)
		return
	if taquilla != null and (phase == "play" or phase == "free") and taquilla.talk(n):    # (taquilla.gd: the bus station's ticket seller)
		return
	if koke != null and (phase == "play" or phase == "free") and koke.talk(n):      # (koke.gd: Koke el Kokas, by his taxis)
		return
	if xandro != null and (phase == "play" or phase == "free") and xandro.talk(n):  # (xandro.gd: street races at Talleres Xandro)
		return
	if eco != null and (phase == "play" or phase == "free") and eco.talk(n):        # (eco.gd: El Ecoletas, and the masks for the old)
		return
	if apuestas != null and (phase == "play" or phase == "free") and apuestas.talk(n):      # (apuestas.gd: El Cuartos and his bets)
		return
	if tenis != null and (phase == "play" or phase == "free") and tenis.talk(n):            # (tenis.gd: the two on the tennis court)
		return
	if vasile != null and not chat_only and (phase == "play" or phase == "free") and vasile.talk(n):      # (vasile.gd: who he is, his brick of wine)
		return
	if edut != null and (phase == "play" or phase == "free") and edut.talk(n):     # (edut.gd: his talks in turn, the truth at 100 of trust)
		return
	if javi != null and (phase == "play" or phase == "free") and javi.talk(n):      # (javi.gd: Javi himself, and Josefa telling you about him)
		return
	if trabajos != null and (phase == "play" or phase == "free") and trabajos.talk(n):      # (trabajos.gd: El de las faenas, Henry's orders, handing one over)
		return
	if n.id in ["paca", "edmundo"] and fondo_casa != null and (phase == "play" or phase == "free") and fondo_casa.talk(n):
		return
	if n.id in ["tomasa", "chino"] and tomasa != null and (phase == "play" or phase == "free") and tomasa.talk(n):
		return
	if n.id in ["pili", "pescadera"] and pili != null and (phase == "play" or phase == "free") and pili.talk(n):
		return
	_chat(n, s)

## what they say when there is nothing else to it: their own lines (a step's, a mission's after it) or the common stock
func _chat(n, s: Dictionary) -> void:
	var who: String = generic_name(n)
	var key: String = n.lines_key
	match n.id:
		"paca": key = "paca_coop" if s.get("id", "") in ["loli", "load"] else ("paca_kiosk" if s.get("type", "") == "deliver" else "paca_idle")
		"loli": key = "loli_busy" if s.get("type", "") == "deliver" else "loli_idle"
		"eusebio": key = "eusebio_wait" if (si <= _idx("deliver") and phase == "play") or chavisca else "eusebio_done"
		"josefa": key = "josefa_no_more" if stats.has("menu_done") else "josefa_idle"
		"henry": key = "henry_idle"
		"luis": key = "luis_idle"
		"alberto": key = "alberto_after" if _protest_over and not chavisca else "alberto_idle"
		"chiki": key = "chiki_after" if _protest_over and not chavisca else "chiki_idle"
		"vip": key = "vip_idle"
	if key == "generic" and n.voice == "kid":
		key = "generic_kid"
	if n.has_meta("protest"):
		key = "protest_" + String(n.get_meta("protest"))
	var said = Loc.t(key)
	if n.id == "pochi" and pochi != null and not pochi.extra.is_empty():
		said = said + pochi.extra                      # (the user's own talks for him: pochi.OWN)
	if key == "generic":
		var v: String = String(n.voice)
		var sex_key := "generic_f" if v.ends_with("_f") else "generic_m"
		if v.begins_with("old"):
			var old_sex_key := "generic_old_f" if v.ends_with("_f") else "generic_old_m"
			said = Loc.t("generic_old") + Loc.t(old_sex_key) + said + Loc.t(sex_key)
		else:
			said = Loc.t(sex_key) + said
	if key == "generic" or key == "generic_kid":
		said = chismes.talk(said, n)                   # (what they say about the missions you have finished: chismes.gd)
	var data = Loc.speaker(said, n.voice.ends_with("_f"))      # men talk about their wives, women about their husbands
	if data[0] is Array:      # several dialogues: cycle through them, skipping lines heard recently
		if (key == "generic" or key == "generic_kid") and data.size() > 1:
			for _skip in range(data.size()):
				if not _recent_generic.has(String(data[n.line_i % data.size()][0])):
					break
				n.line_i += 1
		var chosen: Array = data[n.line_i % data.size()]
		n.line_i += 1
		if key == "generic" or key == "generic_kid":
			_recent_generic.append(String(chosen[0]))
			if _recent_generic.size() > 20:
				_recent_generic.pop_front()
		data = chosen
	say(who, data, n.voice)

# ---------------- Puntos Cívicos, and the businesses you get to know ----------------
## Has Alberto told you about Puntos Cívicos yet? (Until he has, none are counted and none are shown.)
func pc_on() -> bool:
	return stats.has("pc_on")

## Puntos Cívicos earned: 5 for a main mission, 3 for a side one (`errand`), 1 for a minigame. A side mission done
## before Alberto's explanation is not lost: it is kept on account and paid when he gives it.
func add_pc(n: int, errand := false) -> void:
	if n <= 0:
		return
	if not pc_on():
		if errand:
			stats["pc_owed"] = int(stats.get("pc_owed", 0)) + n
		return
	pc += n
	_refresh_counts()

## Do you know this kind of business yet? Until you do it is closed to you: nothing to buy there, no errands from it.
##   informatica    after the main mission of Josefa's phone (so far: V.I.P.)
##   restaurantes   after Josefa's first errand (La Cocina de Henry and the four kebab houses)
func negocio(id: String) -> bool:
	match id:
		"informatica":
			return phase == "free" or si > _idx("josefa_back")
		"restaurantes":
			return stats.has("menu_done")
	return false

func _negocio_new(id: String) -> void:
	hud.toast(Loc.t("t_negocio") % Loc.t(Missions.BUSINESSES[id]), 6.0)
	Sfx.jingle([659, 784, 1047, 1319], 0.1)

## Josefa's own line of errands (she knows every business in the town). The first: fetch her the day's menu from La
## Cocina de Henry -- for now, a roast ham to carry back to her. True if she had something to say about it.
func _josefa_job(n) -> bool:
	if stats.has("menu_done") or not negocio("informatica") or side != null or in_mission() or comida.faint != null:
		return false
	var pitch = [Loc.t("offer_again").pick_random()] if _josefa_no else Loc.t("josefa_menu")
	stats["menu_seen"] = true
	say(n.shown_name(), pitch, n.voice, func():
		_offer(n, Loc.t("josefa_menu_title"), _menu_start, false, "step", func(): _josefa_no = true))
	return true

func _menu_start() -> void:
	_josefa_no = false
	side = {"id": "menu", "who": "josefa", "stage": "fetch", "t": 0.0}
	hud.show_card(Loc.t("josefa_menu_title"), "")
	Sfx.jingle([392, 523, 659, 784])
	if pickups != null and named.has("josefa"):
		var jp: Vector2 = named["josefa"].p
		var dir: Vector2 = (player.p - jp).normalized() if player.p.distance_to(jp) > 0.2 else Vector2(0, 1)
		var bat: Dictionary = pickups.spawn("bate", jp + dir * 1.4, {"tag": "bate", "on_take": _bat_taken})      # (yours to swing from now on: has_bat)
		if not stats.has("bate"):                # first the bat off the ground, then to Henry's (the user, 29 Nov 2026)
			side["stage"] = "bat"
			side["bat_p"] = bat.get("p", jp)
	_side_show()

## Henry's bat picked up off the ground by Josefa: yours to swing, and the errand goes on to Henry's
func _bat_taken() -> void:
	stats["bate"] = true
	if side != null and side["id"] == "menu" and side["stage"] == "bat":
		side["stage"] = "fetch"
		side.erase("bat_p")
		_side_show()

# ---------------- the old bridge: yours for ten Puntos Cívicos ----------------
func _can_unlock() -> bool:
	return phase == "play" and si >= 0 and steps[si]["type"] == "unlock" and in_car == null and dlg == null and bridge.closed() and player.p.distance_to(bridge.p) < bridge.half + 3.5

func _unlock_bridge() -> void:
	var cost: int = int(steps[si].get("cost", 10))
	if pc < cost:
		hud.toast(Loc.t("t_puente_short") % [cost, pc], 4.0)
		Sfx.beep(220.0, 0.2, 1, -12.0)
		return
	pc -= cost
	stats["puente"] = true
	stats["puente_h"] = llamadas.now()
	_refresh_counts()
	bridge.close_off(false)
	Sfx.noise(0.5, -12.0)
	Sfx.jingle([523, 659, 784, 1047, 1319], 0.1)
	shake = 0.25
	hud.toast(Loc.t("t_puente_open"), 6.0)
	_complete_step()

## How fast you go on foot for how far the stick is pushed (0..1), on a pad or on a phone's stick: a stroll at the
## start of it, a brisk walk further out, and a run only with it pushed all the way (it ran at the slightest push:
## the user, 14 November 2026).
const RUN_TILT := 0.93
## A foot coming down at a run on bare earth kicks up a little dust (chara.gd, the run; the user, 30 Nov 2026). Not on
## a road, a pavement, a floor of a place or indoors. Two puffs that take turns, one for each foot.
var _dust: Array = []
var dust_puffs := 0                     # (how many have gone up: the self-test)
func on_earth(q: Vector2) -> bool:
	if indoors or absf(MapData.foot(q) - MapData.height(q)) > 0.03:
		return false
	return MapData.road_edge_dist(q) > 2.6 and MapData.sunk(q) <= 0.0

func _dust_make() -> void:
	if not _dust.is_empty():
		return
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 6
	mesh.rings = 3
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	mesh.material = m
	for k in range(4):                           # (two for the feet at a run, two for somebody landing: bigger)
		var e := CPUParticles3D.new()
		e.mesh = mesh
		e.amount = 6 if k < 2 else 12
		e.lifetime = 0.7
		e.one_shot = true
		e.explosiveness = 0.9
		e.local_coords = false
		e.direction = Vector3(0, 1, 0)
		e.spread = 70.0
		e.gravity = Vector3(0, 0.4, 0)
		e.initial_velocity_min = 0.5
		e.initial_velocity_max = 1.1 if k < 2 else 1.9
		e.scale_amount_min = 0.12
		e.scale_amount_max = 0.22 if k < 2 else 0.42
		var swell := Curve.new()
		swell.add_point(Vector2(0.0, 0.4))
		swell.add_point(Vector2(1.0, 1.0))
		e.scale_amount_curve = swell
		var fade := Gradient.new()
		fade.set_color(0, Color(0.74, 0.56, 0.38, 0.55))
		fade.set_color(1, Color(0.74, 0.56, 0.38, 0.0))
		e.color_ramp = fade
		e.emitting = false
		add_child(e)
		_dust.append(e)

## Somebody knocked over hitting the ground, on bare earth: a puff of dust (my idea 2, the user's yes, 30 Nov 2026).
## Only near enough to be seen.
var land_puffs := 0                     # (how many have gone up: the self-test)
func land_dust(q: Vector2, hard := true) -> void:
	if q.distance_squared_to(MapData.sunk_eye) > 70.0 * 70.0 or not on_earth(q):
		return
	_dust_make()
	var e: CPUParticles3D = _dust[2 + land_puffs % 2]
	e.amount = 12 if hard else 7
	e.global_position = Vector3(q.x, MapData.foot(q) + 0.05, q.y)
	e.restart()
	land_puffs += 1

func _run_dust(foot: int) -> void:
	if not on_earth(player.p):
		return
	_dust_make()
	var e: CPUParticles3D = _dust[0 if foot < 0 else 1]
	var side := Vector2(cos(player.h), -sin(player.h)) * 0.12 * float(foot)
	var at: Vector2 = player.p + Vector2(sin(player.h), cos(player.h)) * 0.25 + side
	e.global_position = Vector3(at.x, MapData.foot(at) + 0.05, at.y)
	e.restart()
	dust_puffs += 1

func stick_speed(tilt: float) -> float:
	if tilt >= RUN_TILT:
		return 9.0
	return lerpf(1.1, 3.8, clampf((tilt - 0.12) / (RUN_TILT - 0.17), 0.0, 1.0))

## Are you at the place a mission wants you at? Only once you have been inside its circle for `dwell` seconds on end.
func _stayed(inside: bool, dt: float) -> bool:
	if not inside:
		_inside_t = 0.0
		return false
	_inside_t += dt
	if _inside_t < dwell:
		return false
	_inside_t = 0.0
	return true

# ---------------- food ----------------
## Who sells you something to eat when you talk to them (for now; the price is comida.gd's PRICE, a provisional one)
const FOOD_SELLERS := ["luis", "henry"]
const MENU_PAY := 20            # what a roast ham delivered is worth, Josefa's menu or anybody's on a Thursday

func _food_offer(n) -> void:
	var back := phase
	var can: bool = money >= ComidaS.PRICE
	var buy: String = Loc.t("food_buy_" + n.id) % ComidaS.PRICE if can else Loc.t("food_buy_no_" + n.id) % [ComidaS.PRICE, money]
	var options: Array = [[buy, _food_buy.bind(n, back) if can else Callable()]]
	if n.id == "luis" and not sabotaje.done() and not sabotaje.active() and side == null and not in_mission() and paseos.on_duty("luis"):      # (his errand, if you have not done it, with the kebab open)
		options.append([Loc.t("food_job"), func():
			phase = back
			sabotaje.talk(n, true)])
	if n.id == "henry" and trabajos != null and trabajos.henry_can():      # (any day but Thursday: an order to take to somebody, trabajos.gd)
		options.append([Loc.t("food_pedido"), func():
			phase = back
			trabajos.henry_offer(n)])
	options.append([Loc.t("food_talk"), _food_chat.bind(n, back)])
	ask(n, n.shown_name(), Loc.t("ask_food_" + n.id) if Loc.TX.has("ask_food_" + n.id) else Loc.t("food_q_" + n.id), options)

func _food_buy(n, back: String) -> void:
	phase = back
	money -= ComidaS.PRICE
	_refresh_counts()
	Sfx.jingle([784, 659], 0.09)
	say(n.shown_name(), Loc.t("food_sold_" + n.id).pick_random(), n.voice, comida.eat)

func _food_chat(n, back: String) -> void:
	phase = back
	talk_to(n, true)

## where you come to after fainting: at the door of the health centre (salud.gd) -- or, in a town without one, in
## front of your own house, as it was until the centre was built
func faint_spot() -> Vector2:
	var centre = world.get("salud")
	if centre != null and centre.get("door") != null and (centre.door as Vector2) != Vector2.ZERO:
		return centre.door
	return home_spot

## the faint is over: you come to at the health centre, where they have brought you
func faint_wake(told := "") -> void:
	_drop_car()
	indoors = false
	var at: Vector2 = faint_spot()
	var out: Vector2 = (MapData.nearest_road(at)["p"] as Vector2) - at       # (facing the street, your back to the door)
	player.p = at
	player.h = atan2(out.x, out.y) if out.length() > 0.5 else atan2(_start["u"].x, _start["u"].y)
	player.sync()
	player.reset_physics_interpolation()
	cam_yaw = player.h
	cam_pos = Vector3(player.p.x - sin(cam_yaw) * 5.0, MapData.height(player.p) + 3.0, player.p.y - cos(cam_yaw) * 5.0)
	cam_look = MapData.at(player.p, 1.6)
	if told == "":                               # (the faint's own word; the helicopter's says its own: rescate.gd)
		hud.toast(Loc.t("t_faint_wake" if at == home_spot else "t_faint_salud"), 6.0)
		Sfx.jingle([392, 523, 659], 0.14)
	elif told != "-":
		hud.toast(told, 6.0)

# ================= cars =================
func _show_bottles() -> void:
	hud.set_bottles(bottles)
	for c in cars:
		c.show_bottles(bottles if c == in_car else 0)

func _refresh_counts() -> void:
	hud.counts.text = "%d €      %s  %d      %s  %d      %s  %d/%d" % [money, Loc.t("saffron"), saffron, Loc.t("bumped"), bumped,
		Loc.t("pintadas"), props.tags_owned(look_sel[11]), props.tags.size()]
	hud.set_counts(money, -1 if chavisca else saffron, pc if pc_on() else -1, props.tags_owned(look_sel[11]) if pintadas.unlocked() else -1, props.tags.size())

## The police's cars do not break down while they chase you (car.gd SPECS hp 9999), but one of theirs that you drive does,
## like any other (the user, 30 Nov 2026: "que el coche de los tricornios/pitufos se estropee igual si lo conduce el
## jugador"): its own spec, with the hp of a car of its size. And no garage will touch it (_can_garage).
const COP_DRIVEN_HP := {"tricornio": 150.0, "pitufo": 100.0}

static func cop_car(c) -> bool:
	return c != null and COP_DRIVEN_HP.has(c.kind)

func _enter_car(c) -> void:
	if player != null:
		player.knock_clear()
	_reset_car_idle()
	if cop_car(c) and float(c.spec["hp"]) > float(COP_DRIVEN_HP[c.kind]):
		var was: float = clampf(c.hp / float(c.spec["hp"]), 0.0, 1.0)
		c.spec = (c.spec as Dictionary).duplicate()
		c.spec["hp"] = COP_DRIVEN_HP[c.kind]
		c.hp = float(c.spec["hp"]) * was
	in_car = c
	c.doze(false)
	c.set_soap(true)                             # (it slides off walls it only grazes: car.gd _soap)
	cuartel_coche.entered(c)                     # (the Tricornios' own, from their door: stealing it, as in _steal)
	c.seat(Creator.look(look_sel))               # you, at the wheel
	c.set_driver_head_visible(car_cam != 1)
	c.set_rosary(true)                           # silver rosary hanging from the Z15 mirror while you ride
	_fp_yaw = 0.0
	_fp_pitch = 0.0
	_cine_ready = false
	_cine_t = 0.0
	_cine_blocked_t = 0.0
	cam.near = 0.05 if car_cam == 1 else 0.3
	if phase == "play" and si < steps.size() and steps[si].has("passenger"):
		var with_you = named[steps[si]["passenger"]]
		if with_you.visible and with_you.p.distance_to(c.p) < 14.0:       # ...and whoever you are taking, beside you
			with_you.away = true
			with_you.visible = false
			c.seat(with_you.look, 1)
	player.visible = false
	player.collision_layer = 0
	player.collision_mask = 0
	hud.speed_slot.visible = true
	hud.car_name.text = c.spec["name"]
	_autopilot_off("")
	hud.gauge.setup(c.spec, c.kind)
	Sfx.beep(180.0, 0.08)
	_show_bottles()
	_vehicle_context_changed()
	if koke != null:
		koke.entered(c)                          # (Koke's yellow taxi: the day's run starts as you sit in it, koke.gd)
	_first_drive(c)
	if coop and coop_mgr != null:
		coop_mgr._send_state_now()

## The first time you drive each make, a line about it (the user, 25 Nov 2026). Stats "conducidos": the makes driven.
func _first_drive(c) -> void:
	var kind: String = "z15" if c.kind == "kokas" else String(c.kind)
	var done: Array = stats.get("conducidos", [])
	if done.has(kind) or not Loc.TX.has("car_first_" + kind):
		return
	done.append(kind)
	stats["conducidos"] = done
	hud.toast(Loc.t("car_first_" + kind), 3.4)

func _vehicle_context_changed() -> void:
	_find_interaction()
	hud.set_prompt("")
	if Touch.on:
		Touch._context_tick()

func _exit_car() -> void:
	var c = in_car
	if c == null or mending != null:
		return
	if c.vel.length() > 3.0:
		hud.toast(Loc.t("t_stopfirst"), 1.6)
		return
	# Only a successful exit changes the driver, passengers and controls.
	_reset_car_idle()
	_stop_air_cine(true)
	_nitro_latch = false
	_autopilot_off("")
	c.set_driver_head_visible(true)
	c.set_rosary(false)
	cam.near = 0.3
	cam.fov = float(Settings.data["fov"])
	c.seat({})
	if coop and coop_local != null and coop_local.active:
		coop_local.exit_passengers_of(c)
	if not c.riders[1].is_empty() and not (coop and coop_mgr != null and coop_mgr.car_has_remote_passenger(c)):               # whoever came with you gets out too, on the other side
		c.seat({}, 1)
		if phase == "play" and si < steps.size() and steps[si].has("passenger"):
			var with_you = named[steps[si]["passenger"]]
			with_you.away = false
			with_you.visible = true
			with_you.p = c.p - Vector2(cos(c.h), -sin(c.h)) * 1.7
			with_you.home = with_you.p
			with_you.sync()
	at_garage = false
	player.p = _free_side(c)
	player.collision_layer = 4
	player.collision_mask = ON_FOOT_MASK
	player.h = c.h
	player.visible = true
	in_car = null
	c.park()
	c.set_soap(false)
	hud.speed_slot.visible = false
	_show_bottles()
	_vehicle_context_changed()
	Sfx.beep(140.0, 0.08)
	if coop and coop_mgr != null:
		coop_mgr._send_state_now()

func _crash(c, impact: float) -> void:
	shake = minf(1.0, impact / 14.0)
	Sfx.noise(0.25 + impact / 60.0, -14.0 + minf(8.0, impact * 0.5))
	if c == in_car and impact >= 3.5:
		Touch.unlock_gas()
	if c == in_car:
		_damage(c, (impact - 3.0) * 2.4)
	if c == in_car and phase == "play" and steps[si]["type"] == "deliver" and impact > 7.0:
		bottles -= mini(bottles, 2 if impact > 15.0 else 1)
		_show_bottles()
		Sfx.beep(1400.0, 0.2, 1, -10.0, -900.0)
		if bottles > 0:
			hud.toast(Loc.t("t_bottle").pick_random() % bottles)
		else:
			_fail("oil")

func _damage(c, amount: float) -> void:
	var was_ok: bool = not c.broken()
	c.damage(amount)
	if was_ok and c.broken():
		hud.toast(Loc.t("t_broken"), 4.0)
		Sfx.beep(160.0, 0.7, 3, -8.0, -100.0)

## caught by Los Pitufos: half your money gone, back to the last control point
func busted() -> void:
	_stop_air_cine(true)
	var lost := (money - money / 2) if money < 200 else 100          # half of what you carry, or a flat hundred once you carry 200
	money -= lost
	_refresh_counts()
	var was_elite: bool = police.elite
	police.reset()
	Sfx.noise(0.4, -8.0)
	Sfx.beep(200.0, 0.6, 3, -10.0, -120.0)
	var told: String = Loc.t("t_busted") % [Loc.t("who_tricornios") if was_elite else Loc.t("who_pitufos"), lost]
	if escenas != null and escenas.on:           # (caught again while a scene plays, the arrest's own among them: the money, no second scene)
		hud.toast(told, 5.0)
		return
	hud.fade.modulate.a = 1.0
	if not (phase == "play" and steps[si]["type"] == "deliver") and world != null and world.get("cuartel") != null \
			and is_instance_valid(world.cuartel) and escenas != null and not indoors:
		_arrest_scene(told)
		return
	create_tween().tween_property(hud.fade, "modulate:a", 0.0, 1.4)
	hud.toast(told, 5.0)
	if phase == "play" and steps[si]["type"] == "deliver":
		retries += 1
		_retry()
	else:
		var c = paca_car
		c.repair()
		if in_car != null and in_car != c:
			in_car.set_rosary(false)
			in_car.park()
			in_car = null
		c.place(checkpoint["p"], atan2(checkpoint["u"].x, checkpoint["u"].y))
		_enter_car(c)
		cam_yaw = c.h

## Caught, out of a delivery (the user, 28 Nov 2026: "cuando te detenga la policía fundido a negro y mejor reaparecer en
## la puerta del cuartel de los tricornios, con una pequeña cinemática de tu personaje saliendo y el tricornio mirándote
## y girando la cabeza en negación con desaprobación"). On black: out of whatever you were driving, Tía Paca's car
## parked before the barracks (as if they had brought it round), a Tricornio at the head of its steps. Then you come
## out of its glass doors and down the steps while he watches you go and shakes his head; black again, and you are on
## the pavement before it with your hands back. A delivery's catch still sends you back to its control point (_retry).
const CUARTEL_FLOOR := 0.77           # its ground floor over the avenue: the landing at the head of its steps (cuartel.gd FLOOR)
const ARREST_PATH := [[17.0, -1.3, "top"], [15.3, 0.6, "top"], [15.3, 1.3, "top"], [15.3, 2.5, 0.154], [15.3, 2.9, null], [15.3, 5.6, null]]
func _arrest_scene(told: String) -> void:
	comunidad.add("com_arrests")
	var q = world.cuartel
	escenas.hold()
	if in_car != null:
		in_car.set_speed(Vector2.ZERO)
		var was = in_car
		_exit_car()
		if in_car != null:                       # (it would not let you out: out you come all the same)
			in_car = null
			was.park()
		was.set_rosary(false)
	var c = paca_car
	c.repair()
	var spot = _arrest_bay(q)
	if spot != null:
		c.place(spot[0], spot[1])
		c.park()
	var top: float = float(q.level) + CUARTEL_FLOOR
	var pts: Array = []
	for a in ARREST_PATH:
		pts.append([q.spot(a[0], a[1]), top if a[2] is String else (float(q.level) + float(a[2]) if a[2] != null else null)])
	player.p = pts[0][0]
	var out_v: Vector2 = q.spot(15.3, 5.0) - q.spot(15.3, 0.0)
	out_v = out_v.normalized()
	player.h = atan2(out_v.x, out_v.y)
	player.sync()
	player.global_position.y = top
	var guard_at: Vector2 = q.spot(14.5, 0.55)
	var watch: Vector2 = q.spot(15.3, 3.4) - guard_at
	var guard = escenas.extra(officer_look("tricornio"), "adult_m", guard_at, atan2(watch.x, watch.y))
	escenas.pin_y(guard, top)
	pts.pop_front()
	var gy: float = MapData.foot(q.spot(15.3, 6.0))
	var at3 := func(x: float, z: float, y: float) -> Vector3:
		var m: Vector2 = q.spot(x, z)
		return Vector3(m.x, y, m.y)
	var shots: Array = [
		[at3.call(15.6, 11.5, gy + 1.7), at3.call(15.4, 9.5, gy + 1.6), at3.call(16.4, -0.5, top + 1.1), at3.call(15.4, 1.6, top + 0.8), 3.6],
		[at3.call(12.9, 3.6, gy + 1.5), at3.call(13.3, 3.1, gy + 1.6), at3.call(14.5, 0.55, top + 1.45), at3.call(14.5, 0.55, top + 1.5), 2.6],
		[at3.call(15.2, 13.5, gy + 2.2), at3.call(15.2, 12.0, gy + 2.0), at3.call(15.0, 2.0, gy + 1.2), at3.call(15.2, 3.4, gy + 1.0), 2.2],
	]
	escenas.fade(0.0, 0.7)
	escenas.walk_you(pts)
	escenas.play(shots, func():
		escenas.fade(1.0, 0.5, func():
			escenas.end()
			player.p = pts[pts.size() - 1][0]
			player.sync()
			cam_yaw = player.h
			escenas.fade(0.0, 0.8)
			hud.toast(told, 5.0)
			_show_step()))
	get_tree().create_timer(3.4).timeout.connect(func():
		if escenas.on and is_instance_valid(guard):
			escenas.shake(guard, 2.0))

## where her car is left before the barracks: a free parking bay before it, or the street's kerb nearest its steps
func _arrest_bay(q):
	for b in q.bays:
		var at: Vector2 = b["at"]
		if not cars.any(func(o): return o != paca_car and is_instance_valid(o) and o.p.distance_to(at) < 3.0):
			var to: Vector2 = b["to"]
			return [at, atan2(to.x, to.y)]
	var r: Dictionary = MapData.nearest_road(q.spot(15.3, 9.0))
	var u: Vector2 = r["u"]
	var side: float = maxf(0.0, float(r["seg"].hw) - 1.25)
	var near: Vector2 = r["p"] + _perp(u) * side * (1.0 if (q.door - r["p"]).dot(_perp(u)) >= 0.0 else -1.0)
	return [near, atan2(u.x, u.y)]

## a free spot beside the car (left if possible) for someone to step out onto
func _free_side(c) -> Vector2:
	var space := get_world_3d().direct_space_state
	for side in [1.0, -1.0]:
		var q: Vector2 = c.p + Vector2(cos(c.h), -sin(c.h)) * 1.7 * side
		var ray := PhysicsRayQueryParameters3D.create(MapData.at(c.p, 1.0), MapData.at(q, 1.0), 1 | 8)
		ray.exclude = [c.get_rid()]
		if space.intersect_ray(ray).is_empty():
			return q
	return c.p - Vector2(sin(c.h), cos(c.h)) * (c.off + 1.6)      # boxed in on both sides: get out behind

# ---------------- the Edison's autopilot ----------------
func _has_autopilot(c) -> bool:
	return c != null and c.spec.get("sound", "") == "electric"

## the same key as the nitro on other cars: on, and off again
func _toggle_autopilot() -> void:
	if autopilot != null:
		_autopilot_off("t_auto_off")
		return
	if police.chasing:
		hud.toast(Loc.t("t_auto_chase"), 3.0)
		Sfx.beep(220.0, 0.2, 1, -12.0)
		return
	var e: Dictionary = traffic.adopt(in_car, target)
	if e.is_empty():
		hud.toast(Loc.t("t_auto_lost"), 3.0)
		Sfx.beep(220.0, 0.2, 1, -12.0)
		return
	autopilot = e
	_auto_t = 0.0
	Sfx.jingle([784, 988, 1175], 0.07)
	hud.toast(Loc.t("t_auto_on") if target != null else Loc.t("t_auto_stroll"), 3.5)

func _autopilot_off(why: String) -> void:
	if autopilot == null:
		return
	traffic.release(autopilot)
	autopilot = null
	if why != "":
		Sfx.jingle([988, 784], 0.07)
		hud.toast(Loc.t(why), 3.0)

## hands on anything and it lets go; at the door of where you were going, it stops and says so
func _autopilot_tick(dt: float, hands: bool) -> void:
	if autopilot == null:
		return
	var c = autopilot["car"]
	if in_car != c or not traffic.list.has(autopilot):
		_autopilot_off("")
	elif hands:
		_autopilot_off("t_auto_off")
	elif police.chasing:
		_autopilot_off("t_auto_chase")
	elif c.flipped() or float(autopilot.get("idle", 0.0)) > 12.0 or int(autopilot["tries"]) >= 5:
		_autopilot_off("t_auto_stuck")
	elif target != null and (target as Vector2).distance_to(c.p) < 13.0:
		_autopilot_off("t_auto_here")
		c.set_speed(c.vel * 0.3)
	elif target != null:
		_auto_t -= dt
		if _auto_t <= 0.0 and (autopilot.get("route", []) as Array).size() < 2:      # keep it pointed at wherever the errand is now
			_auto_t = 2.0
			autopilot["route"] = traffic.route_nodes(MapData.nodes[autopilot["b"]], target).slice(1)

## the station has gone on to its next tune: say what it is, if you are in the car listening
func _song_changed(st: Dictionary) -> void:
	if in_car != null and not police.chasing and (phase == "play" or phase == "free"):
		hud.radio_card(st)

## The horn. At a garage it is how you say "mend it": you have seen the price, and it is only charged now.
func honk() -> void:
	if in_car == null or _horn_cool > 0.0:
		return
	_horn_cool = 0.06                            # (press it again and it starts again: sfx.gd horn cuts the last one short)
	if coop and coop_mgr != null:
		coop_mgr.send_horn(in_car)
	var deep: bool = in_car.spec.get("tractor", false) or in_car.kind == "grua"
	if not Sfx.horn(in_car.kind):                # (each make its own recorded horn; the old beeps only if there is none)
		Sfx.beep(300.0 if deep else 415.0, 0.34, 0, -11.0)
		Sfx.beep(240.0 if deep else 330.0, 0.34, 0, -11.0)
	for n in npcs:                               # whoever is in front of the bonnet jumps
		if n.visible and not n.away and n.state == "idle" and not n.is_barking() and n.voice != "goat":
			var to: Vector2 = n.p - in_car.p
			if to.length() < 9.0 and to.normalized().dot(Vector2(sin(in_car.h), cos(in_car.h))) > 0.6:
				n.bark(Loc.t("honked").pick_random(), 2.2)
				break
	if at_garage and mending == null and _can_garage(in_car, at_shop):
		var cost := mini(money, _service_price(in_car))
		_just_mended_shop = at_shop
		at_garage = false
		var gar = at_shop.get("garage") if at_shop != null else null
		if gar == null:                          # at the kerb: done on the spot
			_mended(in_car, cost)
			return
		mending = {"garage": gar, "car": in_car, "cost": cost, "t": 0.0, "clank": 0.3}      # indoors: down comes the shutter first
		gar.busy = true
		cam_fixed = gar.view()
		Sfx.noise(0.6, -15.0)

var _just_mended_shop = null
const CAR_FLOWER_R := 2.2          # a flower this near the car's middle is under it
var _cop_refused = null          # the garage that has just said no to a police car (once each time you pull in)

static func jump_prize(metres: float) -> int:
	return ceili(metres * 0.5 - 0.0001)

func _can_garage(c, shop) -> bool:
	if shop == null or mending != null or shop == _just_mended_shop or cop_car(c):
		return false
	return c.hp < c.spec["hp"] or police.heat > 0.0 or police.chasing or shop.has("garage")

func _service_price(c) -> int:
	var p := repair_price(c)
	return p if c.hp < c.spec["hp"] else maxi(p, 10)

func _mended(c, cost: int) -> void:
	var had_heat: bool = police.heat > 0.0 or police.chasing
	money -= cost
	c.repair()
	c.repaint()
	if had_heat:
		police.reset()
	_refresh_counts()
	Sfx.jingle([523, 784], 0.1)
	if had_heat:
		hud.toast(Loc.t("t_repair_heat") % cost if cost > 0 else Loc.t("t_repair_heat_free"), 3.8)
	else:
		hud.toast(Loc.t("t_repair") % cost if cost > 0 else Loc.t("t_repair_free"), 3.5)

## The garages you drive into: the shutter goes up when you come, and comes down while they mend the car.
func _garages_tick(dt: float, pp: Vector2) -> void:
	for gar in garages:
		if pp.distance_squared_to(gar.mouth) > 120.0 * 120.0 and gar.open <= 0.0 and not gar.busy:
			continue
		gar.want_open = pp.distance_to(gar.mouth) < (26.0 if in_car != null else 12.0) or gar.holds(pp, 0.0)
		var blocked := false
		for c in cars:
			if gar.in_doorway(c.p, c.spec["len"]):
				blocked = true
		if in_car != null and gar.in_doorway(in_car.p, in_car.spec["len"]):
			blocked = true
		gar.tick(dt, blocked)
	if mending == null:
		return
	var at = mending["garage"]
	if in_car != mending["car"]:                 # (a checkpoint, a fight, anything that takes you out of the car)
		at.busy = false
		mending = null
		cam_fixed = null
		return
	if at.open > 0.0:                            # still coming down
		return
	mending["t"] += dt
	mending["clank"] -= dt
	if mending["clank"] <= 0.0:                  # hammering, a rattle gun, somebody swearing at a nut
		mending["clank"] = randf_range(0.16, 0.42)
		if randf() < 0.3:
			Sfx.noise(0.22, -15.0)
		else:
			Sfx.beep(randf_range(620.0, 1150.0), 0.05, 1, -15.0)
	if mending["t"] >= 2.6:
		_mended(mending["car"], mending["cost"])
		at.busy = false
		mending = null
		cam_fixed = null
		Sfx.noise(0.6, -15.0)

## The turbo: flames, a shaking camera, a dial that goes much further round... and if one of Los Pitufos on its beat
## sees you with it lit, that is a chase.
func _turbo(c, dt: float) -> void:
	# the key for the car's party trick shows beside the dial while it can be used: nitro in the bottle, or an autopilot
	hud.gauge.key = Controls.glyph("run")
	hud.gauge.key_show = (c.spec.has("turbo") and not c.burnt and not c.boosting and c.nitro > 0.2) or (_has_autopilot(c) and autopilot == null and not police.chasing)
	hud.gauge.key_hot = c.spec.has("turbo") and c.nitro >= 0.999
	hud.gauge.auto = 0 if autopilot == null else (1 if target != null else 2)
	if c.spec.has("turbo"):
		hud.gauge.nitro = c.nitro
		hud.gauge.boost = c.boosting
		if c.burnt and not hud.gauge.burnt:          # burnt out: a cough, a word, and wait
			Sfx.noise(0.5, -9.0)
			Sfx.beep(220.0, 0.4, 3, -12.0, -120.0)
			hud.toast(Loc.t("t_nitro_burnt").pick_random(), 3.0)
		elif hud.gauge.burnt and not c.burnt:
			Sfx.jingle([660, 880], 0.07)
			hud.toast(Loc.t("t_nitro_back"), 2.2)
		hud.gauge.burnt = c.burnt
	if not c.boosting:
		_turbo_on = false
		return
	if not _turbo_on:
		_turbo_on = true
		Sfx.beep(300.0, 0.5, 3, -11.0, 900.0)
		Sfx.noise(0.3, -12.0)
	shake = maxf(shake, 0.07)
	_turbo_look -= dt
	if _turbo_look <= 0.0:
		_turbo_look = 0.2
		for e in traffic.list:
			if e["car"].kind == "pitufo" and not police.muted and not police_off() and police._can_see(e["car"], c.p):
				traffic.list.erase(e)
				police.spotted(e["car"], c.p)
				break

## After a rise in the heat for knocking things over with the car (street furniture, a terrace, a tree), KNOCK_GRACE
## seconds in which knocking over more adds none: one slip at the wheel through a row of things is one offence, not a
## call to the Pitufos (the user, 30 Nov 2026: «El Heat-level sube muy rápido si atropeyas varios objetos muy seguido
## por un despiste. Yo pondría 0.5 segundos de gracia entre subida y subida»). The damage, the noise and the toasts stay.
const KNOCK_GRACE := 0.5
var _knock_grace := 0.0

## hit = props.sweep(): [things knocked over, trees felled, their heat, a terrace]
func _knock_heat(hit: Array, dt: float) -> void:
	_knock_grace = maxf(0.0, _knock_grace - dt)
	if (int(hit[0]) > 0 or int(hit[1]) > 0) and _knock_grace <= 0.0:
		police.add_heat(float(hit[2]) + 9.0 * int(hit[1]))
		_knock_grace = KNOCK_GRACE

## whether the road MapData.road_edge_dist last found (road_hit) is a dirt track: kind 1 in the map (the tracks Street
## View shows asphalted are kind 0 there). Cars keep 90 % of their top speed on it (car.gd top_share).
func _dirt_hit() -> bool:
	var s = MapData.road_hit
	return s != null and int(s.road["k"]) == 1

## whether the spot p is on a dirt track (the same as the car is told)
func on_dirt(p: Vector2) -> bool:
	return MapData.road_edge_dist(p) < 1.6 and _dirt_hit()

func _drive_car(c, dt: float, thr: float, steer: float, hand: bool) -> void:
	if xandro != null and xandro.countdown_hold(c, thr):
		c.drive(0.0, steer, true, true, dt)
		return
	if autopilot == null:                        # (on autopilot the car is driven from traffic.gd, like the neighbours')
		var on_road: bool = MapData.road_edge_dist(c.p) < 1.6
		c.drive(thr, steer, hand, on_road, dt, on_road and _dirt_hit())
	# street furniture and trees give way (and the neighbours notice)
	var hit: Array = props.sweep(c)
	_knock_heat(hit, dt)
	if hit[0] > 0:
		_damage(c, 0.7 * hit[0])
		Sfx.noise(0.18, -12.0)
		if hit[3]:
			hud.toast(Loc.t("t_terraza").pick_random(), 2.6)
		elif randf() < 0.5:
			hud.toast(Loc.t("t_prop").pick_random(), 2.2)
	if hit[1] > 0:
		_damage(c, 6.0 * hit[1])
		shake = 0.4
		Sfx.noise(0.35, -8.0)
		hud.toast(Loc.t("t_tree").pick_random(), 2.5)
	# landed a jump? Half a euro a metre, rounded up (the user, 30 Nov 2026: "que los saltos den dinero, a 0.5€ por metro
	# redondeado a la alta")
	if c.last_air > 0.0:
		var flown: float = c.air_from.distance_to(c.p)
		if c.last_air > 0.45 and flown > 4.0:
			var prize := jump_prize(flown)
			money += prize
			_refresh_counts()
			hud.toast(Loc.t("t_jump_paid") % [int(flown), prize], 3.0)
			Sfx.jingle([659, 784, 1047], 0.08)
			shake = 0.3
		c.last_air = 0.0
	# a saffron flower under the wheels: taken as you drive over it (the user, 30 Nov 2026: "que los azafranes cuando vas
	# en coche y pases por encima se recogan automáticamente")
	if (phase == "play" or phase == "free") and dlg == null and not chavisca:
		for i in range(flowers.size()):
			if not flowers[i].get("gone", false) and flowers[i]["p"].distance_squared_to(c.p) < CAR_FLOWER_R * CAR_FLOWER_R:
				_take_flower(i)
				break
	# taller / gasolinera
	var shop = props.repair_at(c, dt)
	if shop == null:
		_just_mended_shop = null
		_cop_refused = null
	elif cop_car(c) and shop != _cop_refused:    # a police car at the garage: not on your life
		_cop_refused = shop
		hud.toast(Loc.t("t_garage_cop").pick_random(), 3.8)
		Sfx.beep(260.0, 0.12, 2, -14.0)
	at_shop = shop
	var could: bool = _can_garage(c, shop)
	if could and not at_garage:              # just pulled in: they tell you the price, and how to say yes
		hud.toast(Loc.t("t_garage_ask") % _service_price(c), 4.5)
		Sfx.beep(660.0, 0.07, 1, -16.0)
	at_garage = could
	if c.last_impact > 0.0:
		if c.crash_cool <= 0.0:
			_crash(c, c.last_impact)
			c.crash_cool = 0.35
		c.last_impact = 0.0
	# villagers: fast = they fly, slow = they get nudged aside
	var v: float = c.vel.length()
	for o in [c.off, -c.off]:
		var q: Vector2 = c.p + Vector2(sin(c.h), cos(c.h)) * o
		for n in npcs:
			if n.away or n.state == "fly" or n.state == "down":
				continue
			var nv: Vector2 = n.p - q
			if nv.length_squared() > (c.r + 0.5) * (c.r + 0.5):
				continue
			if v > 4.5:
				n.state = "fly"
				n.vel = c.vel * 0.9 + nv
				n.vy = 5.0 + v * 0.35
				n.spin = randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0)
				bumped += 1
				folk.hurt(n.id, day_n)
				side_bump()
				police.add_heat(22.0)
				_refresh_counts()
				shake = 0.35
				if phase == "play" and steps[si].has("passenger"):
					hud.toast(Loc.t("t_maruja_bump").pick_random(), 3.5)
				Sfx.noise(0.15, -14.0)
				Sfx.beep(500.0, 0.25, 2, -12.0, 500.0)
				n.bark(_hit_line("car", n), 3.5)
			else:
				n.p = q + nv.normalized() * (c.r + 0.55)
				if v > 1.0 and not n.is_barking():
					n.bark(Loc.t("shove").pick_random(), 1.8)
	if coop and coop_mgr != null and bool(coop_mgr.cfg.get("friendly_fire", true)) and not indoors:
		var local_set := String(coop_mgr.my_set_id())
		for o in [c.off, -c.off]:
			var q: Vector2 = c.p + Vector2(sin(c.h), cos(c.h)) * o
			for pid in coop_mgr.peers:
				var pd: Dictionary = coop_mgr.peers[pid]
				if String(pd.get("set", "")) != local_set or int(pd.get("seat", -1)) >= 0:
					continue
				var pv: Vector2 = (pd["p"] as Vector2) - q
				if pv.length_squared() <= (c.r + 0.5) * (c.r + 0.5) and v > 4.5:
					coop_mgr.send_player_hit(int(pid), c.vel * 0.9 + pv, 5.0 + v * 0.35, randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0), "car")
					shake = maxf(shake, 0.3)
					Sfx.noise(0.15, -14.0)
					Sfx.beep(500.0, 0.25, 2, -12.0, 500.0)
		if coop_local != null and coop_local.active:
			coop_local.check_car_hits(c, v, 1)
	if perros != null:
		perros.check_car(c, true)

## Vehicles on a job (the tow truck called out, Los Pitufos and the Tricornios after you, one day the ambulance) stop
## for nobody: whoever is in the road goes flying, or is shoved aside if it is going slowly. Not your doing: no heat,
## no grudge (the user's idea, 13 November 2026). The neighbour has a word to say about it all the same.
var duty_flung := 0                              # how many they have sent flying (for the tests)

func _duty_hits() -> void:
	var duty: Array = []
	for e in traffic.list:
		if traffic.on_duty(e):
			duty.append(e["car"])
	if police.chasing:
		for e in police.cops:
			duty.append(e["car"])
	for c in duty:
		if not is_instance_valid(c) or c == in_car:
			continue
		var v: float = c.vel.length()
		if v < 0.5:
			continue
		for o in [c.off, -c.off]:
			var q: Vector2 = c.p + Vector2(sin(c.h), cos(c.h)) * o
			for n in npcs:
				if n.away or not n.visible or n.state == "fly" or n.state == "down" or n.state == "busy" or n.state == "kebab":
					continue
				var nv: Vector2 = n.p - q
				if nv.length_squared() > (c.r + 0.5) * (c.r + 0.5):
					continue
				if v > 4.5:
					n.state = "fly"
					n.vel = c.vel * 0.9 + nv
					n.vy = 5.0 + v * 0.35
					n.spin = randf_range(6.0, 14.0) * (1.0 if randf() < 0.5 else -1.0)
					duty_flung += 1
					if n.p.distance_squared_to(player.p) < 60.0 * 60.0:
						Sfx.noise(0.15, -16.0)
						Sfx.beep(500.0, 0.25, 2, -14.0, 500.0)
					n.bark(Loc.speaker(Loc.t("ouch_duty").pick_random(), n.voice.ends_with("_f")), 3.5)
				else:
					n.p = q + nv.normalized() * (c.r + 0.55)
		if perros != null:
			perros.check_car(c, false)

# ================= input =================
func _unhandled_input(e: InputEvent) -> void:
	if _booted and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F12:
		report_bug()                             # (any time, the menus too: informe.gd)
		get_viewport().set_input_as_handled()
		return
	if not _booted or menu.visible or _input_lock > 0.0:
		return
	if phase == "press":                         # the name over the town: any key, button, click or touch to begin
		if (e is InputEventKey and e.pressed and not e.echo) or (e is InputEventMouseButton and e.pressed) \
				or (e is InputEventJoypadButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
			_title_go()
		return
	if phase == "title_out":
		return
	if padron != null and padron.active and phase != "creator":      # the Padrón's sheet over a game (a letter's signature: cartas.gd)
		padron.input(e)
		return
	if cartas != null and cartas.writing:        # writing a letter at Correa: the sheet's keys (cartas.gd)
		cartas.input(e)
		return
	if inventario != null and inventario.open:   # Animal Crossing-style pocket inventory (inventario.gd)
		inventario.input(e)
		return
	if _ask != null:                             # answering somebody in a talk: the bubble's keys (ask)
		if e.is_action_pressed("m_up", true):
			_ask_move(-1)
		elif e.is_action_pressed("m_down", true):
			_ask_move(1)
		elif e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
			_ask_pick(int(_ask["sel"]))
		return
	if phase == "rally":
		return
	if phase == "boxing":                        # the ring receives its controls before the HUD (boxing._input)
		return
	if phase == "ajedrez":                       # (ajedrez) a game of chess on the square: its own keys, mouse and fingers
		ajedrez.input(e)
		return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			dragging = e.pressed
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP:
			if map_open:
				_map_zoom(1.18)
			elif phase == "creator":
				_creator_input("scroll_up")
			else:
				cam_zoom = maxf(0.55, cam_zoom - 0.08)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if map_open:
				_map_zoom(1.0 / 1.18)
			elif phase == "creator":
				_creator_input("scroll_down")
			else:
				cam_zoom = minf(1.7, cam_zoom + 0.08)
	elif e is InputEventMouseMotion:
		if (phase == "creator" or phase == "armario") and dragging:
			_face_turn += e.relative.x * 0.012
		elif (phase == "play" or phase == "free" or phase == "talking") and not paused and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			if in_car != null and car_cam == 1 and not air_cine:
				_fp_yaw = clampf(_fp_yaw - e.relative.x * 0.0035, -1.25, 1.25)
				_fp_pitch = clampf(_fp_pitch - e.relative.y * 0.003, -0.35, 0.45)
			elif foot_fp():                      # (through your own eyes: you turn, and look up and down)
				cam_yaw -= e.relative.x * 0.0035
				_fp_pitch = clampf(_fp_pitch - e.relative.y * 0.003, -1.2, 1.1)
			else:
				# free look: the mouse orbits the camera in any direction
				cam_yaw -= e.relative.x * 0.004
				cam_pitch = clampf(cam_pitch + e.relative.y * 0.004, -0.3, 1.5)
			_look_idle = 0.0
		return
	var accept: bool = e.is_action_pressed("m_accept") or e.is_action_pressed("interact")
	match phase:
		"intro", "title", "title_in", "press", "title_out", "ending", "smoke":
			return
		"prologue":
			if accept:
				_story_next()
			return
		"creator":
			if padron.active:                        # (the Padrón's sheet is up: its own keys)
				padron.input(e)
				return
			for dir in ["up", "down", "left", "right"]:
				if e.is_action_pressed("m_" + dir, true):
					_creator_input(dir)
					return
			if e is InputEventKey:
				if e.is_action_pressed("left", true):
					_creator_input("left")
					return
				elif e.is_action_pressed("right", true):
					_creator_input("right")
					return
			if e.is_action_pressed("radio") or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_Y):
				_creator_input("random")
			elif e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_TAB:
				_creator_input("tab_prev" if e.shift_pressed else "tab")
			elif e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
				_creator_input("tab_prev" if e.button_index == JOY_BUTTON_LEFT_SHOULDER else "tab")
			elif e.is_action_pressed("m_accept"):
				_creator_input("accept")
			elif e.is_action_pressed("m_back"):
				_creator_input("back")
			return
		"armario":                               # the wardrobe at home: up and down its rows, left and right through what you have
			if shop_ropa != null:                # (a shop: the triggers, or Z / X, the colour of what you try on)
				if e is InputEventJoypadMotion and (e.axis == JOY_AXIS_TRIGGER_LEFT or e.axis == JOY_AXIS_TRIGGER_RIGHT):
					var right: bool = e.axis == JOY_AXIS_TRIGGER_RIGHT
					if e.axis_value > 0.6 and not _trig_down[int(right)]:
						_trig_down[int(right)] = true
						_armario_input("col_next" if right else "col_prev")
					elif e.axis_value < 0.3:
						_trig_down[int(right)] = false
					return
				if e is InputEventKey and e.pressed and not e.echo and (e.physical_keycode == KEY_Z or e.physical_keycode == KEY_X):
					_armario_input("col_next" if e.physical_keycode == KEY_X else "col_prev")
					return
			for dir in ["up", "down", "left", "right"]:
				if e.is_action_pressed("m_" + dir, true):
					_armario_input(dir)
					return
			if e is InputEventKey:
				if e.is_action_pressed("left", true):
					_armario_input("left")
					return
				elif e.is_action_pressed("right", true):
					_armario_input("right")
					return
			if e.is_action_pressed("m_accept") or e.is_action_pressed("interact"):
				_armario_input("accept")
			elif e.is_action_pressed("m_back") or e.is_action_pressed("pause"):
				_armario_input("back")
			return
		"flyover", "cutscene":
			if accept:
				dialog_advance()
			return
		"failed":
			if accept:
				_retry()
			return
		"end":
			if e.is_action_pressed("handbrake") or e.is_action_pressed("m_back") or e.is_action_pressed("m_accept"):
				_free_roam()
			return
		"tokken":
			tokken.input(e)
			return
	if map_open and map_marking and _map_mark_input(e):
		return
	if e.is_action_pressed("pause"):
		if map_open:
			_set_map(false)
		else:
			_open_pause()
		return
	if _is_hud_toggle_event(e) and not map_open and (phase == "play" or phase == "free" or phase == "talking"):
		set_hud_hidden(not hud_hidden)
		get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("map"):
		_set_map(not map_open)
		return
	if e.is_action_pressed("cam_mode") and in_car != null and not map_open and dlg == null and not cine_lock and (phase == "play" or phase == "free"):
		cycle_car_cam()
		return
	if e.is_action_pressed("cam_mode") and in_car == null and not indoors and not map_open and dlg == null and not cine_lock and (phase == "play" or phase == "free"):
		set_foot_cam(1 - foot_cam, true)
		return
	if e.is_action_pressed("inventory") and in_car == null and not map_open and dlg == null and not cine_lock and not motin.busy() and (phase == "play" or phase == "free"):
		inventario.toggle()
		return
	if map_open:
		var mm = hud.bigmap
		if e.is_action_pressed("m_back"):
			_set_map(false)
			return
		# the views: the triggers (one press each), Z / X, or the arrows left and right (mapa_vistas.gd)
		if e is InputEventJoypadMotion and (e.axis == JOY_AXIS_TRIGGER_LEFT or e.axis == JOY_AXIS_TRIGGER_RIGHT):
			var right: bool = e.axis == JOY_AXIS_TRIGGER_RIGHT
			if e.axis_value > 0.6 and not _trig_down[int(right)]:
				_trig_down[int(right)] = true
				set_map_view(map_view + (1 if right else -1))
			elif e.axis_value < 0.3:
				_trig_down[int(right)] = false
			return
		if e is InputEventKey and e.pressed and not e.echo and (e.physical_keycode == KEY_Z or e.physical_keycode == KEY_X):
			set_map_view(map_view + (1 if e.physical_keycode == KEY_X else -1))
			return
		if (e is InputEventKey or e is InputEventJoypadButton) and (e.is_action_pressed("m_left") or e.is_action_pressed("m_right")):      # (not the stick's steps: it moves the map)
			set_map_view(map_view + (1 if e.is_action_pressed("m_right") else -1))
			return
		var step := -1 if e.is_action_pressed("m_up", true) else (1 if e.is_action_pressed("m_down", true) else 0)
		# (the stick's own steps -- InputEventAction, from controls.gd -- while it is moving the map, zoomed in: the map's,
		# not the list's; the D-pad still goes up and down the list. The user, 30 Nov 2026: "el joystick izquierdo en mando
		# mueve el mapa y cambia la 'seguir misión' a la vez cuando usas arriba o abajo")
		if step != 0 and e is InputEventAction and map_pans():
			return
		if step != 0 and not mm.missions.is_empty():     # (the row lit is the one followed: no Aceptar needed)
			mm.map_sel = posmod(mm.map_sel + step, mm.missions.size())
			Sfx.beep(520.0, 0.03, 1, -20.0)
			var sid := String(mm.missions[mm.map_sel]["id"])
			if sid != "pin_here":
				select_mission(sid, false, true)
			mm.queue_redraw()
			return
		if (e.is_action_pressed("m_accept") or e.is_action_pressed("interact")) and mm.map_sel >= 0 and mm.map_sel < mm.missions.size():
			select_mission(String(mm.missions[mm.map_sel]["id"]), false)
			return
		var click_at = null
		if e is InputEventScreenTouch and e.pressed:
			click_at = e.position
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			click_at = e.position
		if click_at != null and Touch.on and Touch.blocks_tap(click_at):
			click_at = null                       # (a finger on Seleccionar or Cerrar is the button's: no marker under it)
		if click_at != null:
			var ti: int = mm.tab_at(click_at)      # (a view's tab)
			if ti >= 0:
				set_map_view(ti)
				return
			var ri: int = mm.row_at(click_at)
			if ri >= 0 and ri < mm.missions.size():
				mm.map_sel = ri
				select_mission(String(mm.missions[ri]["id"]), false)
				return
			var gid: String = mm.giver_at(click_at)
			if gid != "":
				select_mission(gid if gid.begins_with("npc:") else "giver:" + gid, false)
				return
			var w = mm.world_at(click_at)        # anywhere else on the town: your marker there
			if w != null:
				put_pin(w)
				return
		return
	if dlg != null:
		if accept:
			dialog_advance()
		return
	if e.is_action_pressed("punch"):
		if in_car == null and (phase == "play" or phase == "free"):
			_punch()
	elif e.is_action_pressed("interact"):
		interact()
	elif e.is_action_pressed("horn") and in_car != null:
		honk()
	elif e.is_action_released("horn"):
		Sfx.horn_up()                            # (let go: the horn stops, once it has sounded a moment: sfx.gd)
	elif e.is_action_pressed("handbrake") and in_car == null and not e.is_echo() and (phase == "play" or phase == "free") and not indoors_busy():
		if player.hop():
			Sfx.beep(330.0, 0.07, 1, -20.0, 520.0)
	elif e.is_action_pressed("run") and Touch.on and in_car != null and in_car.spec.has("turbo") and not e.is_echo():
		_nitro_latch = not _nitro_latch          # on a phone a tap lights it, and it burns till the bottle is empty (a thumb cannot hold it and the pedal)
	elif e.is_action_pressed("run") and _has_autopilot(in_car) and not e.is_echo() and (phase == "play" or phase == "free") and mending == null:
		_toggle_autopilot()
	elif e.is_action_pressed("radio") and in_car != null:
		var flip = koke.radio_flip() if koke != null else null       # (Koke's cars: Koka y Ná or Traktor, koke.gd)
		var tuned: Dictionary = flip if flip != null else Ambience.next_station()
		if not Ambience.song_changed.is_connected(_song_changed):
			Ambience.song_changed.connect(_song_changed)
		hud.radio_card(tuned)
		if tuned.is_empty():
			hud.toast(Loc.t("t_radio_off"), 2.2)
		Sfx.beep(900.0, 0.04, 4, -18.0)

## a cutscene on screen: the black bars down, a scene of escenas.gd, or the camera taken (cine_lock)
func in_cutscene() -> bool:
	return cine_lock or (escenas != null and escenas.on) or (hud != null and hud.cine_on)      # (not while the bars slide away)

func interact() -> void:
	if motin.busy():                             # (nothing else to do until it is over)
		return
	if apuestas != null and apuestas.futbol != null and apuestas.futbol.film and apuestas.futbol.skip():
		return                                   # (a match being filmed: straight to the result)
	if in_cutscene():                            # (the user, 30 Nov 2026: "hay que bloquear el botón de acción durante las
		return                                   #  cinemáticas, puedo hablar con personajes que tengo cerca mientras duran")
	if phone_call != null and not phone_call["on"]:
		_answer_call()
	elif zonas.here() != null:                 # (zonas) before a zone's gate, on foot or stopped in a car: to the other gate
		zonas.go()
	elif in_car != null:
		_exit_car()
	elif coop and coop_mgr != null and coop_mgr.riding_as_passenger != null:
		coop_mgr.exit_passenger()
	elif sabotaje.can_act():
		sabotaje.act()
	elif tomasa != null and tomasa.can_buy():
		tomasa.buy()
	elif perros != null and perros.can_buy():
		perros.buy()
	elif vasile != null and vasile.can_buy():          # a pack of Don Sifón at the shops (vasile.gd)
		vasile.buy()
	elif estanquera != null and estanquera.can_buy():  # tobacco at the estanco of the Palma (estanquera.gd)
		estanquera.buy()
	elif perros != null and perros.rodolfo_near():      # Rodolfo, the clinic's cocker: hello, a biscuit (perros.gd)
		perros.rodolfo_act()
	elif recress.shop_near(player.p) != null:
		recress.stick(recress.shop_near(player.p))
	elif recress.can_play(player.p):
		recress.play()
	elif recress.at_hit_vip(player.p):
		_mg = {"p": player.p, "indoors": indoors, "phase": phase, "heading": player.h,
			"yaw": cam_yaw, "eye": cam_pos, "look": cam_look}
		_start_boxing(_minigame_over)
	elif recress.at_rally(player.p):
		rally.start()
	elif recress.at_machine(player.p):
		recress.free_play(player.p)
	elif pickups != null and pickups.near(player.p) != null:      # something to pick up: only with the action button (21 Nov 2026)
		pickups.take(pickups.near(player.p))
	elif near_flower >= 0 and in_car == null and (phase == "play" or phase == "free") and dlg == null:
		_take_flower(near_flower)
	elif fondo_casa != null and fondo_casa.atm_near(player.p) != null:      # (a cash machine: fondo_casa.gd)
		fondo_casa.use_atm(fondo_casa.atm_near(player.p))
	elif gacha.near(player.p) != null:
		gacha.play(gacha.near(player.p))
	elif entradas.exit_here() != null:           # on the green arrow by a set's door, inside: out (entradas.gd)
		entradas.leave()
	elif entradas.enter_here() != null:          # on the green arrow by a set's door, outside: in (entradas.gd)
		entradas.enter()
	elif _can_dress():                           # at home, in front of the wardrobe
		_open_armario()
	elif ajedrez.on_board(player.p):             # (ajedrez) on one of the square's chessboards: a game
		ajedrez.offer()
	elif _can_unlock():
		_unlock_bridge()
	elif fiesta != null and fiesta.can_fix():    # before the worn Sala Cavernas: have it restored with Puntos Cívicos (fiesta.gd)
		fiesta.fix()
	elif arreglos != null and arreglos.can_fix():      # ...or before the ruined bullring (arreglos.gd)
		arreglos.fix()
	elif near_npc != null:
		talk_to(near_npc)
	elif near_dog != null and perros != null:
		if perros.can_feed(near_dog):
			perros.feed(near_dog)
		else:
			perros.pet(near_dog)
	elif near_car != null:
		if comida.faint != null:
			hud.toast(Loc.t("t_faint_car"), 2.5)
		elif coop and coop_mgr != null and coop_mgr.car_has_remote_driver(near_car):
			coop_mgr.enter_passenger(near_car)
		elif near_steal != null:
			_steal(near_steal)
		elif near_car.flipped():
			_push_car(near_car)
		elif koke != null and koke.refuses(near_car):      # (Koke's yellow taxi: only for the day's run, koke.gd)
			pass
		else:
			_enter_car(near_car)
	elif near_tag != null:
		_paint(near_tag)
	elif _can_nap():
		if _nap_ready():
			_go_to_sleep()
		else:
			hud.toast(Loc.t("t_nap_wait") % _nap_when(), 3.5)
			Sfx.beep(196.0, 0.12, 1, -14.0)

## Take a car off a neighbour who is driving it: the driver ends up on the ground, anybody watching has
## something to say, and Los Pitufos take a very dim view (three quarters of the bar in one go).
func _steal(e: Dictionary) -> void:
	comunidad.add("com_steals")
	var c = e["car"]
	traffic.list.erase(e)
	police.cops.erase(e)                # (it may be one of theirs, in the middle of chasing you)
	cars.append(c)
	if c.kind == "pitufo" or c.kind == "tricornio":      # of all the cars to take: that is a chase, there and then
		police.add_heat(100.0, true)             # (all of it, mission or not)
	var driver = spawn_neighbour(_free_side(c), false, c.riders[0])
	c.seat({})
	driver.state = "down"
	driver.floor_now(true)
	driver.fall_t -= 1.0                       # (a moment longer on the ground than after a fall)
	driver.t = driver.down_for() + 1.0
	driver.sync()
	driver.bark(Loc.speaker(Loc.t("robbed").pick_random(), driver.voice.ends_with("_f")), 3.5)
	police.add_heat(75.0)
	Sfx.noise(0.2, -10.0)
	var shouted := 0
	for n in npcs:
		if shouted >= 3:
			break
		if n == driver or n.away or not n.visible or n.state == "fly" or n.state == "down" or n.voice == "goat":
			continue
		if n.p.distance_to(player.p) < 26.0:
			n.bark(Loc.t("witness_rare") if randf() < 0.06 else Loc.t("witness").pick_random(), 3.6 + shouted * 0.6)
			shouted += 1
	_enter_car(c)

func _paint(t: Dictionary) -> void:
	var mine: int = look_sel[11]
	var was: int = t["owner"]
	props.paint(t, mine)
	pintadas.on_paint(props.tags.find(t), was)
	player.punch = 0.28
	Sfx.noise(0.6, -14.0)
	Sfx.beep(2400.0, 0.5, 4, -22.0)
	police.add_heat(4.0)
	_refresh_counts()
	hud.toast(Loc.t("t_paint").pick_random() % Creator.PENAS[mine], 3.0)

## three shoves put a flipped car back on its wheels
func _push_car(c) -> void:
	c.pushes += 1
	player.punch = 0.28
	var to: Vector2 = (c.p - player.p).normalized()
	player.h = atan2(to.x, to.y)
	Sfx.noise(0.12, -10.0)
	Sfx.beep(110.0, 0.12, 2, -8.0, -30.0)
	c.apply_torque_impulse(Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * c.mass * 0.8)
	if c.pushes >= 3:
		c.place(c.p, c.h)
		c.pushes = 0
		hud.toast(Loc.t("t_righted"), 3.0)
		Sfx.jingle([392, 523], 0.1)

## left click on foot: a swing that knocks street furniture loose, shoves neighbours and thumps cars
func _punch() -> void:
	if motin.busy():                             # (in the riot the swing is the bat's, and it is counted there)
		return                                  # motin._input watches both edges of punch
	if has_bat():
		_bat_swing()
		return
	if _punch_cool > 0.0:
		return
	_punch_cool = 0.38
	player.punch = 0.28
	var dir := Vector2(sin(player.h), cos(player.h))
	var at: Vector2 = player.p + dir * 0.9
	Sfx.beep(190.0, 0.07, 4, -16.0)
	var hit: Array = props.punch(at, dir)
	if hit[0] > 0:
		police.add_heat(hit[1])
		Sfx.noise(0.15, -11.0)
	for n in npcs:
		if n.away or n.state == "fly" or n.state == "down" or not n.visible:
			continue
		if n.p.distance_to(at) < 1.05:
			n.shove(dir * 0.7)
			folk.hurt(n.id, day_n)
			n.home = n.p if not n.still else n.home
			n.bark(Loc.t("shove").pick_random(), 1.8)
			police.add_heat(6.0)
			Sfx.noise(0.1, -12.0)
	for c in cars:
		if c.p.distance_to(at) < c.off + 1.3:
			c.apply_central_impulse(Vector3(dir.x, 0.15, dir.y) * c.mass * 0.5)
			Sfx.beep(90.0, 0.15, 2, -8.0, -25.0)

## At first a hit is a little shove; once Josefa's errand is done (the roast ham, won from Henry's riot) you keep the
## bat he gave you, and the hit is the bat's: out it comes, a swing, and whoever is in front of you goes to the
## ground (the user, 14 November 2026). They get up again in a moment, as from a car.
const BAT_REACH := 1.8
const BAT_LANDS := 0.4                           # seconds into the swing that it gets there (chara.gd BAT_SWING: across the front)
## (the user, 21 Nov 2026: "El golpe con bate estará disponible desde que lo recoges del suelo": from when you pick it
## up at Josefa's, not only once her errand is done)
func has_bat() -> bool:
	return coop or stats.has("bate") or bool(stats.get("menu_done", false))

func _bat_swing() -> void:
	if _punch_cool > 0.0:
		return
	_punch_cool = 0.8
	player.swing_bat()
	if coop and coop_mgr != null:
		coop_mgr.send_bat_swing()
	Sfx.noise(0.2, -17.0)                        # (the whoosh)
	get_tree().create_timer(BAT_LANDS).timeout.connect(_bat_lands)

## Up again after a fall (my idea 3, the user's yes, 30 Nov 2026): with you near, half of them turn round and give
## you a mouthful; the rest put a hand to the small of the back (chara.gd rub_t).
func _after_fall(n) -> void:
	if n.voice == "goat":
		return
	if n.p.distance_to(player.p) < 22.0 and randf() < 0.5:
		var to: Vector2 = player.p - n.p
		n.h = atan2(to.x, to.y)
		n.bark(Loc.speaker(Loc.t("risen").pick_random(), n.voice.ends_with("_f")), 3.2)
	else:
		n.rub_t = n.RUB_FOR

func _hit_line(kind: String, n) -> String:
	var key := "hit_both"
	if kind == "car":
		if n.voice.begins_with("old") and randf() < 0.45:
			key = "ouch_old"
		else:
			key = "hit_car" if randf() < 0.55 else "hit_both"
	elif kind == "bat":
		key = "hit_bat" if randf() < 0.55 else "hit_both"
	return Loc.speaker(Loc.t(key).pick_random(), n.voice.ends_with("_f"))

func _bat_lands() -> void:
	if in_car != null or not (phase == "play" or phase == "free"):
		return
	var dir := Vector2(sin(player.h), cos(player.h))
	var at: Vector2 = player.p + dir * 1.0
	var hit: Array = props.punch(at, dir)
	if hit[0] > 0:
		police.add_heat(hit[1])
		Sfx.noise(0.15, -10.0)
	var floored := 0
	for n in npcs:
		if n.away or n.state == "fly" or n.state == "down" or not n.visible:
			continue
		var to: Vector2 = n.p - player.p
		if to.length() > BAT_REACH or to.length() < 0.01 or to.normalized().dot(dir) < 0.25:
			continue
		n.state = "fly"                          # a short flight, and down (the falling is the npc tick's, as for a car)
		n.vel = dir * 3.2 + to.normalized() * 1.2
		n.vy = 3.4
		n.spin = randf_range(5.0, 8.0) * (1.0 if randf() < 0.5 else -1.0)
		folk.hurt(n.id, day_n)
		if not n.still:
			n.home = n.p
		n.bark(_hit_line("bat", n), 2.2)
		police.add_heat(12.0)
		floored += 1
	if floored > 0:
		Sfx.beep(140.0, 0.12, 2, -6.0, -70.0)    # (the thwack)
		Sfx.noise(0.12, -9.0)
		shake = 0.2
	for c in cars:
		if c.p.distance_to(at) < c.off + 1.5:
			c.apply_central_impulse(Vector3(dir.x, 0.15, dir.y) * c.mass * 0.8)
			Sfx.beep(90.0, 0.18, 2, -6.0, -25.0)
	if coop and coop_mgr != null and bool(coop_mgr.cfg.get("friendly_fire", true)):
		for pid in coop_mgr.peers:
			var pd: Dictionary = coop_mgr.peers[pid]
			if String(pd.get("set", "")) != coop_mgr.my_set_id() or int(pd.get("seat", -1)) >= 0:
				continue
			var p_to: Vector2 = (pd["p"] as Vector2) - player.p
			if p_to.length() <= BAT_REACH and p_to.length() >= 0.01 and p_to.normalized().dot(dir) >= 0.25:
				coop_mgr.send_player_hit(int(pid), dir * 3.2 + p_to.normalized() * 1.2, 3.4, randf_range(5.0, 8.0) * (1.0 if randf() < 0.5 else -1.0), "bat")
				Sfx.beep(140.0, 0.12, 2, -6.0, -70.0)
				shake = 0.2
		if coop_local != null and coop_local.active:
			if coop_local.hit_from_bat(player.p, dir, 1):
				shake = maxf(shake, 0.2)

const CAR_FIRST := 3.0                           # metres: a car this close is got into, whoever is standing by
func _find_interaction() -> void:
	near_npc = null
	near_dog = null
	near_car = null
	near_tag = null
	near_steal = null
	if in_car != null:
		return
	if perros != null and not indoors:
		near_dog = perros.near(player.p)
	var bd := 3.2 * 3.2
	for n in npcs:
		if n.away or n.state == "fly" or n.state == "down":
			continue
		var d: float = n.p.distance_squared_to(player.p)
		if d < bd:
			bd = d; near_npc = n
	if target_npc != null and target_npc.p.distance_squared_to(player.p) < 4.5 * 4.5:
		near_npc = target_npc           # the quest giver wins ties
	if near_npc != null and near_npc != target_npc:
		# a car right beside you wins over a neighbour to talk to: with somebody close by you could not get in at all
		# (the user, 15 November 2026). Not over the one the story wants you to talk to.
		for c in cars:
			if c.p.distance_squared_to(player.p) < CAR_FIRST * CAR_FIRST:
				near_npc = null
				break
	if near_npc == null:
		bd = 16.0
		for c in cars:
			var d2: float = c.p.distance_squared_to(player.p)
			if d2 < bd:
				bd = d2; near_car = c
	if near_npc == null and near_car == null:      # a neighbour's car, stopped or crawling, right beside you
		for e in traffic.list + police.cops:
			var tc = e["car"]
			if sabotaje != null and sabotaje.is_lorry(tc):      # (Don Luis's delivery lorry: not to be taken, sabotaje.gd)
				continue
			if tc.p.distance_to(player.p) < 3.6 and tc.vel.length() < 5.0 and not tc.flipped():
				near_car = tc
				near_steal = e
				break
	if near_npc == null and near_car == null:
		near_tag = props.tag_near(player.p, look_sel[11]) if pintadas.unlocked() else null     # (seen, but not to be painted until La Chiki has told you)

func _key(k: int) -> bool:
	return Input.is_physical_key_pressed(k)

# ================= main loop =================
## which music should be playing, and the sounds of the town
func _update_audio(dt: float) -> void:
	var track := ""
	var db := -10.0
	match phase:
		"intro":
			pass
		"title_in", "press", "title_out", "title":
			track = "entrada"; db = -9.0             # (one of the radio's tunes, a different one each time: ambience.gd)
		"prologue", "creator":                  # (the entry tune is the title's: it stops the moment you choose New game or Continue)
			track = "lofi"; db = -22.0
		"flyover", "cutscene":
			track = "lofi"; db = -20.0
		"boxing":
			track = "fight"; db = -8.0
		"tokken":
			track = "fight"; db = -12.0
		_:
			if police.chasing:                      # the chase track drowns out the radio for as long as it lasts
				track = "chase"; db = -8.0
			elif in_car != null:
				if Ambience.station > 0:
					track = "radio_%d" % Ambience.station; db = -14.0
			else:
				track = "lofi"; db = -23.0          # on foot: there to keep you company, not to be listened to
				if zonas != null and zonas.hush():  # (at night in the cemetery, none: only the wind now and then, zonas.gd)
					track = ""
	if recress != null and recress.music()[0] != "" and (phase == "play" or phase == "free" or phase == "talking"):
		track = recress.music()[0] if recress.music()[0] != "none" else ""
		db = recress.music()[1]
	if indoors and inside_of != null and inside_of.get("own_music") == true and (phase == "play" or phase == "free" or phase == "talking"):
		track = ""                              # (a set with loudspeakers of its own plays its own music: the Sala Cavernas, cuevas_dentro.gd)
	if not paused and not map_open:              # (paused, what was playing waits where it was: a new station waits for the end of the pause)
		Ambience.music(track, db)
	_terraza_t -= dt
	if _terraza_t <= 0.0:
		_terraza_t = 0.5
		_terraza_d = 999.0
		var ear: Vector2 = player.p
		for t in props.terrazas:
			_terraza_d = minf(_terraza_d, (t["p"] as Vector2).distance_to(ear))
	var in_world: bool = phase in ["play", "free", "talking", "failed", "flyover", "cutscene", "boxing", "ajedrez"] and not paused and not map_open
	Ambience.town(dt, moment, _terraza_d, in_world and not (zonas != null and zonas.hush()))      # (no crickets nor dogs there either)

## The game's tick, timed as a whole while something is timing it (the hitch log, the meter, selftest --tirones):
## tick_us adds up its microseconds, for those that read it.
var tick_us := 0
func _physics_process(delta: float) -> void:
	if prof == null and prof_sum == null:
		_tick_game(delta)
		return
	var t0 := Time.get_ticks_usec()
	_tick_game(delta)
	tick_us += Time.get_ticks_usec() - t0

func _tick_game(delta: float) -> void:
	if not _booted:
		return
	if phase == "trailer":
		return
	var dt := minf(delta, 0.05)
	_refresh_others()
	if coop_mgr != null and (coop or coop_mgr.is_busy()):
		coop_mgr.tick(dt)
	apartes.tick(dt)                 # (every phase: a scene or a picture may put you or the camera in a set)
	_prof_t = Time.get_ticks_usec()
	hud.tally_pin("pause", paused and menu.visible)       # (the money, the saffron and the P.C. over the pause menu: hud.gd)
	if world.lotes != null and world.lotes.fine_stream:     # (a phone: the houses' small pieces near the camera only, lotes.gd)
		var vc := get_viewport().get_camera_3d()
		world.lotes.stream(vc.global_position if vc != null else cam.global_position)
	if phase == "rally":
		rally.tick(dt)
		return
	_update_audio(dt)
	if phase == "tokken":           # at a machine in the Recress: the town waits (nothing of it is drawn meanwhile)
		tokken.tick(dt)
		return
	if phase == "ajedrez":          # (ajedrez) a game on the square's board: the town waits, drawn as it was (ajedrez_humano.gd runs itself)
		_advance_clock(dt)          # ...but not the clock: a game of chess is a long one, and can take a whole day (the user, 16 Nov 2026)
		sky_fx.tick(dt, cam.global_position, player.p)
		if lights != null:
			lights.tick(dt, Vector2(cam.global_position.x, cam.global_position.z).lerp(player.p, 0.7))
		return
	_mark("audio")
	sky_fx.tick(dt, cam.global_position, player.p)
	_mark("sky")
	if lights != null:
		lights.tick(dt, Vector2(cam.global_position.x, cam.global_position.z).lerp(player.p, 0.7))
	_mark("lights")
	_input_lock = maxf(0.0, _input_lock - dt)
	_dynres()
	if map_open:
		_reset_car_idle()
		_map_nav(dt)
		if not _coop_live_net():
			return
	if paused:
		_reset_car_idle()
		if not _coop_live_net():
			return
	time += dt
	world.mill_blades.rotation.z += dt * 0.6
	if phase in ["title", "intro", "title_in", "press", "title_out"]:
		if phase != "intro":
			_title_pan = minf(1.0, _title_pan + dt / 3.0)
		var k := smoothstep(0.0, 1.0, _title_pan)       # glide in from high and far to the slow orbit
		var c0: Vector2 = _title_center
		var a := time * 0.12
		# (Matritellus Lite: much closer, inside its fog, which starts at 90 m -- the user, 5 Dec 2026: "se podría hacer
		# más zoom? Que un poco feo ver tanta niebla nada más abrir el juego")
		var radius := lerpf(170.0, 52.0, k) if Settings.lite else lerpf(430.0, 120.0, k)
		var gy0: float = MapData.height(c0)
		var up := lerpf(90.0, 24.0, k) if Settings.lite else lerpf(230.0, 55.0, k)
		cam.position = Vector3(c0.x + sin(a) * radius, gy0 + up, c0.y + cos(a) * radius)
		cam.look_at(Vector3(c0.x, gy0 + lerpf(30.0, 6.0, k), c0.y))
		return
	if phase == "flyover":
		_update_dialog(dt)
		var line: int = dlg["i"] if dlg != null else _fly_shots.size() - 1
		if line != _fly_i:
			_fly_i = line
			_fly_t = 0.0
		_fly_t += dt
		var sh: Array = _fly_shots[mini(line, _fly_shots.size() - 1)]
		var g := 1.0 - pow(1.0 - minf(1.0, _fly_t / 9.0), 2.0)
		cam.position = (sh[0] as Vector3).lerp(sh[1], g)
		cam.look_at(sh[2])
		cam_pos = cam.position
		cam_look = sh[2]
		var under := Vector2(cam.position.x, cam.position.z)      # the town carries on underneath
		_update_npcs(dt, Vector2(sh[2].x, sh[2].z))
		traffic.tick(dt, under, false)
		return
	if phase == "prologue" or phase == "selfshot":      # (selfshot: the test run is holding the camera still for a picture)
		return
	if phase == "creator" or phase == "armario":          # the character stands in the street, turning slowly, camera close in front
		# (at the wardrobe, the same: you in front of it, turned to the room, the camera a few steps off towards the door)
		var face: float = _face if phase == "creator" else (float(shop_ropa["face"]) if shop_ropa != null else PI / 2.0)
		var f := Vector2(sin(face), cos(face))
		var at: Vector2 = player.p
		var side: Vector2 = ((_start["p"] as Vector2) - at).normalized() if phase == "creator" else (shop_ropa["side"] if shop_ropa != null else Vector2(0.0, -1.0))      # towards the middle of the street
		# Q / E, the pad's lower triggers (LT / RT), the right stick, dragging the mouse, or a finger dragged across the
		# character or the right of a touch screen (touch.gd) turn the character
		var turn := float(Input.is_physical_key_pressed(KEY_E)) - float(Input.is_physical_key_pressed(KEY_Q))
		if shop_ropa == null:                    # (in a shop's fitting room the triggers change the colour)
			turn += Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
		turn += Controls.look_stick().x
		_face_turn += clampf(turn, -1.0, 1.0) * 2.6 * dt
		_face_turn += Touch.take_look().x * 0.012
		var feet_at: Vector3 = player.global_position
		if not cam.is_position_behind(feet_at):
			hud.creator_turn_at(cam.unproject_position(feet_at), cam.unproject_position(feet_at + Vector3.UP * 1.75))
		player.h = face + _face_turn
		MapData.sunk_hold_at = Engine.get_process_frames()      # (on the room's own floor, or a shop's: nobody is set down to a pavement here)
		player.sync()
		player.anim(false, dt, 0.0)
		var eye := at + f * 3.6 + side * 1.1
		var aim := at + Vector2(f.y, -f.x) * 1.75            # aim to the character's screen-right: they stand left of centre, clear of the panel (bigger since 16 Nov 2026)
		var floor_y: float = MapData.height(at) if phase == "creator" else (player.global_position.y if shop_ropa != null else MapData.foot(at))
		cam.position = Vector3(eye.x, floor_y + 1.45, eye.y)
		cam.look_at(Vector3(aim.x, floor_y + 1.0, aim.y))
		if phase == "creator" and not padron.active:     # (not behind the Padrón's sheet: it went with the creator)
			_creator_easel(at, f, eye)
		return
	if phase == "smoke":            # a pitillo: the camera up at the sky while six hours go by (fumar.gd)
		fumar.tick(dt)
		return
	if phase == "cutscene":
		_update_dialog(dt)
		traffic.tick(dt, player.p, false)        # the town goes on behind you (and drives round the two of you)
		player.anim(false, dt, 0.0)
		named["paca"].anim(false, dt, 0.0)
		_cine_camera()
		return
	if phase == "boxing":           # the fight has its own rules and its own camera
		_update_npcs(dt, player.p)
		boxing.tick(dt, Input.is_action_pressed("back") or Input.is_action_pressed("box_guard"))
		if phase != "boxing":       # the result has already restored the camera and player position
			return
		var bd: Vector2 = boxing.direction()
		# behind and above your left shoulder, so you see your own back low in the frame and all of him over it
		var eye: Vector2 = player.p - bd * 2.5 + Vector2(-bd.y, bd.x) * -3.0
		var ring_y: float = MapData.height(player.p)
		var want_pos := Vector3(eye.x, ring_y + 3.5 + boxing.lift, eye.y)
		cam_pos = cam_pos.lerp(want_pos, 1.0 - exp(-6.0 * dt))
		shake = maxf(0.0, shake - dt * 2.2)
		cam.position = cam_pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * shake
		cam_look = Vector3(player.p.x + bd.x * 1.6, ring_y + 1.2 + boxing.lift, player.p.y + bd.y * 1.6)
		cam.look_at(cam_look)
		cam_yaw = atan2(bd.x, bd.y)
		return
	var frozen: bool = dlg != null or _ask != null or (cartas != null and cartas.writing) or (padron != null and padron.active) or (inventario != null and inventario.open) or phase == "failed" or phase == "ending" or phase == "end" or menu.visible or paused or map_open or (player != null and player.is_knocked()) or comida.blackout or cine_lock
	_mark("start of the tick")
	comida.tick(dt)
	if phase == "play" or phase == "free" or phase == "talking":
		_advance_clock(dt)
	_mark("food and clock")
	world.coop.gate_open = coop or ((phase == "play" or phase == "talking" or phase == "failed") and steps[si].get("gate", false))
	world.coop.tick(dt)
	if phone_call != null and not phone_call["on"] and not frozen:      # how long they will put up with you not answering
		if phone_call.has("left"):
			phone_call["left"] -= dt
			if phone_call["left"] <= 0.0:        # they give up, and try again in an hour (llamadas.gd)
				folk.missed_call(phone_call["npc"])
				hud.toast(Loc.t("t_missed") % named[phone_call["npc"]].shown_name(), 4.0)
				hud.phone(false)
				var gone: Dictionary = phone_call
				phone_call = null
				if not gone.get("late", false):
					llamadas.missed(gone)
	if phone_call != null and not phone_call["on"]:        # ring ring
		phone_call["ring"] -= dt
		if phone_call["ring"] <= 0.0:
			phone_call["ring"] = 2.4
			for k in range(2):
				get_tree().create_timer(k * 0.45).timeout.connect(Sfx.beep.bind(1250.0, 0.32, 1, -11.0))
				get_tree().create_timer(k * 0.45 + 0.16).timeout.connect(Sfx.beep.bind(1050.0, 0.12, 1, -13.0))
	var ix := 0.0 if frozen else Input.get_axis("left", "right")
	var iy := 0.0 if frozen else Input.get_axis("back", "forward")
	if in_car != null and not frozen:               # gamepad triggers accelerate and brake
		iy = clampf(iy + Input.get_action_strength("accel") - Input.get_action_strength("brake"), -1.0, 1.0)
	var cl := 0.0 if frozen else Input.get_axis("cam_right", "cam_left")
	var swipe: Vector2 = Touch.take_look()          # a finger dragged on the right of a touch screen turns the camera as a mouse does
	if swipe != Vector2.ZERO and not frozen:
		if in_car != null and car_cam == 1 and not air_cine:
			_fp_yaw = clampf(_fp_yaw - swipe.x * Touch.LOOK_PER_PX * 0.85, -1.25, 1.25)
			_fp_pitch = clampf(_fp_pitch - swipe.y * Touch.LOOK_PER_PX * 0.7, -0.35, 0.45)
		elif foot_fp():
			cam_yaw -= swipe.x * Touch.LOOK_PER_PX * 0.85
			_fp_pitch = clampf(_fp_pitch - swipe.y * Touch.LOOK_PER_PX * 0.7, -1.2, 1.1)
		else:
			cam_yaw -= swipe.x * Touch.LOOK_PER_PX
			cam_pitch = clampf(cam_pitch + swipe.y * Touch.LOOK_PER_PX * 0.8, -0.3, 1.5)
		_look_idle = 0.0
	var stick := Controls.look_stick()
	if stick != Vector2.ZERO and not frozen:        # right stick: look around
		if in_car != null and car_cam == 1 and not air_cine:
			_fp_yaw = clampf(_fp_yaw - stick.x * 2.4 * dt, -1.25, 1.25)
			_fp_pitch = clampf(_fp_pitch - stick.y * 1.5 * dt, -0.35, 0.45)
		elif foot_fp():
			cam_yaw -= stick.x * 2.6 * dt
			_fp_pitch = clampf(_fp_pitch - stick.y * 1.6 * dt, -1.2, 1.1)
		else:
			cam_yaw -= stick.x * 2.8 * dt
			cam_pitch = clampf(cam_pitch + stick.y * 1.8 * dt, -0.3, 1.5)
		_look_idle = 0.0

	# --- player / car ---
	var speed := 0.0
	var ph := 0.0
	if in_car != null:
		var c = in_car
		if _nitro_latch and (c.burnt or c.nitro <= 0.0 or not c.spec.has("turbo")):
			_nitro_latch = false                     # (a tap on a phone's Turbo lasts till the bottle is empty)
		c.turbo = not frozen and c.spec.has("turbo") and (Input.is_action_pressed("run") or _nitro_latch)
		if mending != null:                      # up on the jack: hands off
			iy = 0.0
			ix = 0.0
			cl = 0.0
		_autopilot_tick(dt, iy != 0.0 or ix != 0.0 or Input.is_action_pressed("handbrake"))
		_drive_car(c, dt, iy, -ix + cl, frozen or mending != null or Input.is_action_pressed("handbrake"))
		_turbo(c, dt)
		hud.speed_slot.visible = (car_cam == 0) and not hud._split_hud     # the dial only with the camera behind the car: not from the driver's seat (the dashboard has its own) nor with the cinematic one (the user, 29 Nov 2026)
		player.p = c.p
		ph = c.h
		speed = c.vel.length()
		var rev: bool = c.vel.dot(Vector2(sin(c.h), cos(c.h))) < -1.5
		if _look_idle > 1.2:       # the chase camera swings back behind the car once you stop looking around
			cam_yaw = lerp_angle(cam_yaw, c.h + (PI if rev else 0.0), 1.0 - exp(-(2.0 if rev else 4.0) * dt))
		hud.gauge.value = speed * 3.6
		hud.gauge.queue_redraw()
		if c.flipped() and not c.flip_told:
			c.flip_told = true
			hud.toast(Loc.t("t_flipped"), 4.0)
		_look_idle += dt
		# stationary in vehicle > 5 s: hide gameplay HUD, and on non-touch show all vehicle controls
		var car_parked: bool = not frozen and not hud_hidden and (phase == "play" or phase == "free") and mending == null and autopilot == null and phone_call == null and _standby_calm() and absf(iy) < 0.05 and absf(ix) < 0.05 and not Input.is_action_pressed("handbrake") and not c.turbo and speed < 0.35
		if car_parked:
			_car_idle_t += dt
			if not _car_idle_on and _car_idle_t >= CAR_IDLE_SECS:
				_car_idle_on = true
				hud.set_car_idle(true, c.spec.has("turbo"), _has_autopilot(c))
		else:
			_reset_car_idle()
	elif coop and coop_mgr != null and coop_mgr.riding_as_passenger != null:
		var rc = coop_mgr.riding_as_passenger
		if not is_instance_valid(rc):
			coop_mgr.exit_passenger()
		else:
			player.p = rc.p
			ph = rc.h
			speed = rc.vel.length()
			if _look_idle > 1.2:
				cam_yaw = lerp_angle(cam_yaw, rc.h, 1.0 - exp(-4.0 * dt))
			_look_idle += dt
	elif escenas != null and escenas.walks_you():      # a scene walking you somewhere (escenas.gd): its legs, not yours
		escenas.lead(dt)
		ph = player.h
	elif player.is_knocked():
		player.knock_tick(dt, land_dust)
		ph = player.h
	else:
		cam_yaw += cl * 2.2 * dt
		var move_in := Vector2.ZERO if frozen else Input.get_vector("left", "right", "back", "forward", 0.25)
		var walk_yaw := cam_yaw
		if view_fixed:                           # a camera of its own: the screen's up, down and sides (see view_fixed)
			if move_in.length() < 0.2 or _walk_in.dot(move_in.normalized()) < 0.5:
				_walk_yaw = view_yaw()
				_walk_in = move_in.normalized() if move_in.length() >= 0.2 else Vector2.ZERO
			walk_yaw = _walk_yaw
		var f := Vector2(sin(walk_yaw), cos(walk_yaw))
		var mv := f * move_in.y + Vector2(-f.y, f.x) * move_in.x      # (-f.y, f.x) is screen-right
		var moving := mv.length() > 0.0
		if moving:
			if Controls.pad:                     # on a pad the stick says how fast: a little is a stroll, all the way is a run (no button)
				speed = stick_speed(minf(1.0, mv.length()))
			else:                                # (a key is all or nothing: there, running is its own key)
				speed = 9.0 if Input.is_action_pressed("run") else 5.2
			mv = mv.normalized()
		var step_back := _talk_step(dt)          # a talk begun nose to nose: a step back from them (_talk_camera)
		if step_back != Vector2.ZERO:
			mv = step_back
			speed = TALK_STEP_SPEED
			moving = true
		if comida.faint != null:                 # stuffed to fainting: the legs go where they like, and now and then from under you
			var reel: Array = comida.stagger(mv, speed, dt)
			mv = reel[0]
			speed = reel[1]
			moving = mv != Vector2.ZERO and not comida.down()
		if motin.floored():                      # knocked down in the riot: nowhere to go until you are up
			mv = Vector2.ZERO
			speed = 0.0
			moving = false
		if moving and step_back == Vector2.ZERO:     # (the step back in a talk is taken facing them)
			player.h = lerp_angle(player.h, atan2(mv.x, mv.y), 1.0 - exp(-14.0 * dt))
		_ride_car()                              # standing on a car that moves: it carries you
		player.walk(mv, speed)             # real collisions: slides along walls, cars and trees
		_ride_keep()
		if Input.is_action_pressed("handbrake") and not frozen:
			player.hop_more(dt)                  # (held: the jump goes higher)
		for n in npcs:
			if n.away or n.state == "fly":
				continue
			var dv2: Vector2 = player.p - n.p
			var d3 := dv2.length()
			if d3 < 0.85 and d3 > 0.0:
				player.p = n.p + dv2 / d3 * 0.85
		ph = player.h
		player.sync()
		player.anim(moving, dt, speed)
		_fp_moving = moving
		if player.step_foot != 0:
			_run_dust(player.step_foot)
		_foot_idle_tick(dt, moving, frozen)      # (standing still: standby, as in a car)
		comida.pose(player)
		motin.pose(player)
		near_flower = -1                         # (a saffron flower underfoot: taken just by walking over it, the one thing that is)
		for i in range(flowers.size()):
			if not flowers[i].get("gone", false) and flowers[i]["p"].distance_squared_to(player.p) < 1.6:
				near_flower = i
				break
		if near_flower >= 0 and (phase == "play" or phase == "free") and dlg == null and _ask == null:
			_take_flower(near_flower)
	# --- the doors into a place with a set of its own (the V.I.P., the Recress, the Papelería Rocas): a green arrow
	# before each, and stepping on it takes you in, or back out (entradas.gd). (The V.I.P.'s door still swings open.)
	_mark("player and car")
	_door_cool -= dt
	vip.tick(dt, in_car == null and not indoors and player.p.distance_to(vip.door_out) < 5.5)
	entradas.tick(dt)
	zonas.tick(dt)
	_mark("doors and arrows")
	var pp: Vector2 = player.p
	var map_p: Vector2 = ((inside_of if inside_of != null else vip).out_spawn) if indoors else pp      # where you are as far as the map is concerned
	_update_npcs(dt, pp)
	_mark("neighbours")
	if (phase == "play" or phase == "talking" or phase == "free") and not indoors:
		var stopped: bool = recress.cine or mending != null or (frozen and not (cine_lock and dlg == null and not menu.visible))      # (in a scene the town goes on, except the Recress street scenes and inside a garage)
		police.tick(dt, pp, in_car.vel if in_car != null else Vector2.ZERO, in_car, stopped, iy != 0.0)
		traffic.tick(dt, pp, stopped)
		_mark("traffic")
		_mark("police")
		tow.tick(dt, pp, stopped)
		_duty_hits()
		_weekly_call()
		_mark("tow")
	_garages_tick(dt, pp)
	_protest_tick(dt, pp)
	_recall_tick(dt)
	llamadas.tick(dlg == null and not menu.visible and (not indoors or (casa != null and inside_of == casa)) and not cine_lock and (phase == "play" or phase == "free") and comida.faint == null and not motin.busy())      # (at home the phone rings too: you wake up in your room, and Tía Paca rings)
	if cartas != null:
		cartas.tick(dt)                          # (letters: the clerks' shifts, and the calls of the ones that have arrived)
	_mark("garages, calls")
	marcas.tick(dt, pp)
	_mark("mission markers")
	if pickups != null:
		pickups.tick(dt, pp)
	if tomasa != null:
		tomasa.tick(dt, pp)
	if pili != null:
		pili.tick(dt, pp)
	if luto != null:
		luto.tick(dt)
	if fiesta != null:
		fiesta.tick(dt)
	if fondo_casa != null:
		fondo_casa.tick(dt)
	if trabajos != null:
		trabajos.tick(dt, pp)
	if javi != null:
		javi.tick(dt)
	if maxi != null:
		maxi.tick(dt)
	if lucia != null:
		lucia.tick(dt)
	if estanquera != null:
		estanquera.tick(dt)
	if manuela != null:
		manuela.tick(dt)
	if fatima != null:
		fatima.tick(dt)
	if dalia != null:
		dalia.tick(dt)
	if taquilla != null:
		taquilla.tick(dt)
	if koke != null:
		koke.tick(dt)
	if xandro != null:
		xandro.tick(dt)
	if eco != null:
		eco.tick(dt)
	if apuestas != null:
		apuestas.tick(dt)
	if tenis != null:
		tenis.tick(dt)
	if sopiss_gente != null:
		sopiss_gente.tick(dt, pp)
	if azafran != null:
		azafran.tick(dt, pp)
	if semaforos != null:
		semaforos.tick(dt)
	recress.tick(dt, pp)
	_mark("side lines")
	sabotaje.tick(dt, pp)
	_mark("sabotage")
	if cacas != null:
		cacas.tick(dt, pp)
	motin.tick(dt, pp)
	if feliciano != null:
		feliciano.tick(dt)
	if foski != null:
		foski.tick(dt)
	if pochi != null:
		pochi.tick(dt)
	if vasile != null:
		vasile.tick(dt)
	if rufiano != null:
		rufiano.tick(dt)
	paseos.tick(dt)
	if ruta != null:
		ruta.tick(dt)
	if perros != null:
		perros.tick(dt)
	if rondas != null:
		rondas.tick(dt)
	derrape.tick(dt, pp)
	limite.tick(dt, pp, frozen or indoors or not (phase == "play" or phase == "free"))
	_mark("garages, missions")

	# --- day steps ---
	if side != null and (phase == "play" or phase == "free") and not frozen:
		_side_tick(dt, pp)

	if target_follow != null:
		if is_instance_valid(target_follow) and target != null:
			target = target_follow.p
		else:
			target_follow = null
	if phase == "play" and side == null:
		var s: Dictionary = steps[si]
		if s["type"] == "talk":
			target = _talk_target(s)
		elif s["type"] == "goto" and _step_flag == "" and (indoors if s.get("inside", false) else _stayed(target != null and pp.distance_to(target) < 7.5, dt)):      # (through a shop's door is arriving; a circle in the street wants two seconds)
			_arrive()
		elif s["type"] == "sign" and firmas != null and dlg == null and _now_h() >= float(firmas["until"]):
			_firmas_late()
		elif s["type"] == "deliver":
			timer -= dt
			var t := maxf(0.0, timer)
			hud.timer_label.text = "%d:%02d" % [int(t) / 60, int(t) % 60]
			hud.timer_label.add_theme_color_override("font_color", Color("ff7b5c") if t < 20.0 else hud.CREAM)
			if t < 10.0 and int(t) != int(t + dt):
				Sfx.beep(880.0, 0.07)
			if _stayed(pp.distance_to(target) < 8.0, dt):
				_arrive()
			elif timer <= 0.0:
				_fail("time")

	_mark("story step")
	_passenger_tick(dt)
	_weather_tick(dt)
	_mark("weather")
	# --- GPS + guide arrow ---
	var guide = _guide_target()
	_route_t -= dt
	if _route_t <= 0.0:
		_route_t = 0.5
		if guide != null:
			MapData.set_route_target(guide)
			MapData.update_route(map_p)
		else:
			MapData.clear_route()
	if track_pick == "pin" and guide != null and (guide as Vector2).distance_to(pp) < 7.0:
		map_pin = null                           # (there: the marker is taken away)
		track_pick = "none"
		select_mission("none")
		hud.toast(Loc.t("t_pin_there"), 3.0)
		guide = null
	arrow.visible = guide != null and (phase == "play" or side != null or track_pick.begins_with("giver:") or track_pick == "pin" or track_pick == "casa") and not indoors and dlg == null and not cine_lock and not hud_hidden and not _car_idle_on and not foot_fp()      # (not while somebody is talking, nor in a scene, nor when deselected on map, nor when HUD hidden / parked idle)
	if guide != null:
		# Straight at the place itself, walls or no walls: the minimap already shows the streets (the user, 15 November
		# 2026; it used to point down the next street of the route, nose up to the sky)
		var aim: Vector2 = guide
		var left: float = (guide as Vector2).distance_to(pp)
		var close: float = clampf(1.0 - (left - 8.0) / 30.0, 0.0, 1.0)       # 0 a street away .. 1 on top of it
		var beat: float = 4.2 + close * 5.0                                  # it gets excited as you arrive
		_arrow_beat += dt * beat                 # (sin(time * beat) jumped about whenever `beat` changed, that is, whenever you moved)
		arrow.position = Vector3(pp.x, _feet_y() + (4.1 if in_car != null else 2.75) + absf(sin(_arrow_beat)) * (0.22 + close * 0.2) * (1.0 if in_car != null else 0.5), pp.y)
		arrow_body.rotation.y = lerp_angle(arrow_body.rotation.y, atan2(aim.x - pp.x, aim.y - pp.y), 1.0 - exp(-8.0 * dt))
		# Its nose at a point a metre above the place, from where the arrow floats: nearly level a street away, and never
		# at the ground in front of you (it tipped 54 degrees down from 8 m off, at a spot two metres ahead; the user,
		# 25 Nov 2026: "que apunte como un metro más arriba del objetivo, a veces sale mirando hacia el suelo")
		var nose: float = clampf(atan2(_feet_y() + (4.1 if in_car != null else 2.75) - (MapData.height(aim) + 1.0), maxf(left, 0.5)), -0.6, 1.1)
		arrow_body.rotation.x = lerpf(arrow_body.rotation.x, nose + sin(_arrow_beat) * 0.05, 1.0 - exp(-6.0 * dt))
		arrow_body.rotation.z = sin(_arrow_beat * 0.5) * 0.1
		var pulse: float = 1.0 + 0.1 * sin(_arrow_beat * 2.0)
		arrow_body.scale = Vector3(1.5 / pulse, 1.5, 1.5 * pulse) * (0.72 if in_car != null else 0.34)        # (at the wheel: smaller and half seen through, out of the way of the road)
		arrow_far.scale = Vector3.ONE * (1.0 if in_car != null else 0.55)       # (its distance, in proportion)
		arrow_far.position.y = -1.25 if in_car != null else -0.62
		arrow_mat.set_shader_parameter("hurry", close)
		arrow_mat.set_shader_parameter("see", 0.5 if in_car != null else 1.0)
		arrow_rim.albedo_color.a = 0.45 if in_car != null else 1.0
		arrow_far.text = ("%d m" % int(round(left / 5.0) * 5.0)) if left >= 12.0 else ""      # (on top of it: the arrow pointing down says enough)

	_mark("route and arrow")
	var real_dt: float = minf(delta / maxf(Engine.time_scale, 0.05), 0.05)
	if escenas != null:
		escenas.tick(real_dt)                    # (after everybody has moved: its camera, and who stands where it says)
	_update_air_cine(real_dt)
	_update_camera(real_dt if (air_cine or car_cam == 2) else dt, pp, speed, cl)
	if coop and coop_local != null and coop_local.active:
		coop_local.tick(dt)
	_fp_body(_fp_drawn)
	_fp_ui(_fp_drawn, dt)
	_mark("camera")

	# --- HUD ---
	_find_interaction()
	_mark("what is near")
	var pr := ""
	if not frozen:
		if in_car != null:
			pr = Loc.t("p_out") if speed < 3.0 else ""
			if zonas.here() != null:             # (zonas) stopped before a zone's gate: the button takes you through, and the
				pr = zonas.prompt()              #  prompt does not fade with the parked car's HUD
				_reset_car_idle()
			if mending != null:
				pr = Loc.t("p_mending")
			elif at_garage:
				var sp := _service_price(in_car)
				pr = Loc.t("p_repair") % sp if money >= sp else Loc.t("p_repair_tab") % [sp, money]
			elif in_car.hp < in_car.spec["hp"] or police.heat > 0.0 or police.chasing:
				for gar in garages:              # at the door with a dented or wanted car: they do not work in the street
					if pp.distance_to(gar.mouth) < 16.0 and not gar.holds(pp, 0.0):
						pr = Loc.t("p_garage_in")
		elif coop and coop_mgr != null and coop_mgr.riding_as_passenger != null:
			pr = Loc.t("coop_exit_car")
		elif zonas.here() != null:               # (zonas) before a zone's gate on foot
			pr = zonas.prompt()
		elif recress.shop_near(pp) != null:
			pr = Loc.t("p_rec_poster")
		elif recress.at_hit_vip(pp):
			pr = Loc.t("p_hit_vip")
		elif recress.at_rally(pp):
			pr = Loc.t("r9_play")
		elif recress.can_play(pp) or recress.at_machine(pp):
			pr = Loc.t("p_rec_play")
		elif pickups != null and pickups.near(pp) != null:
			pr = pickups.prompt(pickups.near(pp))
		elif near_flower >= 0 and in_car == null:
			pr = Loc.t("p_coger") % Loc.t("inv_n_azafran")
		elif fondo_casa != null and fondo_casa.atm_near(pp) != null:
			pr = fondo_casa.atm_prompt()
		elif gacha.near(pp) != null:
			pr = gacha.prompt()
		elif entradas.exit_here() != null:
			pr = Loc.t("p_salir")
		elif entradas.enter_here() != null:
			pr = Loc.t("p_entrar")
		elif entradas.shut_here() != null:     # (entradas) at the door of a shut shop: "Cerrao. Vuelve más tarde"
			pr = entradas.shut_text()
		elif _can_dress():
			pr = Loc.t("p_armario")
		elif ajedrez.on_board(pp):               # (ajedrez) on the square's chessboard: a game
			pr = Loc.t("p_aj_play")
		elif near_npc != null:
			pr = Loc.t("p_talk")                 # (who it is you can see: the tag hangs over their head)
		elif near_dog != null:
			pr = Loc.t("p_feed") if (perros != null and perros.can_feed(near_dog)) else Loc.t("p_pet")
		elif near_car != null:
			if coop and coop_mgr != null and coop_mgr.car_has_remote_driver(near_car):
				pr = Loc.t("coop_ride_along")
			elif near_steal != null or (near_car == cuartel_coche.car and near_car != null):      # (theirs, at their door: that is stealing)
				pr = Loc.t("p_steal")
			else:
				pr = Loc.t("p_push") % (near_car.pushes + 1) if near_car.flipped() else Loc.t("p_drive")
		elif near_tag != null:
			pr = Loc.t("p_paint")
		elif _can_nap():
			pr = Loc.t("p_nap") if _nap_ready() else Loc.t("p_nap_wait") % _nap_when()
	var about = null                             # who or what the prompt is about: a neighbour, a car... or nobody but you
	if not frozen and in_car == null and gacha.near(pp) == null and not ajedrez.on_board(pp) and entradas.enter_here() == null and entradas.exit_here() == null and entradas.shut_here() == null:     # (at a door or gumball machine or chessboard, prompt is about that)
		if near_npc != null:
			about = near_npc
		elif near_dog != null:
			about = near_dog["root"]
		elif near_car != null:
			about = near_car
	if motin.busy():                             # (in the riot there is nothing to press but the bat)
		pr = ""
		about = null
	if not frozen and sabotaje.can_act():
		pr = sabotaje.prompt()
		about = null
	var buy_tab: bool = not frozen and in_car == null and tomasa != null and tomasa.can_buy()
	if buy_tab:
		pr = tomasa.buy_prompt()
		about = null
	var buy_vet: bool = not frozen and in_car == null and not buy_tab and perros != null and perros.can_buy()
	if buy_vet:
		pr = perros.buy_prompt()
		about = null
	var buy_vino: bool = not frozen and in_car == null and not buy_tab and not buy_vet and vasile != null and vasile.can_buy()
	if buy_vino:
		pr = vasile.buy_prompt()
		about = null
	var buy_est: bool = not frozen and in_car == null and not buy_tab and not buy_vet and not buy_vino and estanquera != null and estanquera.can_buy()
	if buy_est:
		pr = estanquera.buy_prompt()
		about = null
	var by_rodolfo: bool = not frozen and in_car == null and not buy_tab and not buy_vet and not buy_vino and not buy_est and perros != null and perros.rodolfo_near()
	if by_rodolfo:
		pr = perros.rodolfo_prompt()
		about = null
	if not frozen and _can_unlock():
		pr = Loc.t("p_puente") % int(steps[si].get("cost", 10))
		about = null
	if not frozen and near_npc == null and fiesta != null and fiesta.can_fix():
		pr = fiesta.fix_prompt()
		about = null
	if not frozen and near_npc == null and arreglos != null and arreglos.can_fix():
		pr = arreglos.prompt()
		about = null
	if phone_call != null and not phone_call["on"] and not frozen:
		pr = Loc.t("p_answer")
		about = null
	if police.bust_t > 0.4:
		pr = Loc.t("t_bust_count") % int(ceil(police.BUST_SECONDS - police.bust_t))
		about = null
	var hang = null
	var under: bool = about == null
	if pr != "":                                 # (indoors too, now that you are seen in there: entradas.gd's camera)
		var spot: Vector3
		if buy_tab:
			spot = tomasa.buy_spot()
			under = false
		elif buy_vet:
			spot = perros.buy_spot()
			under = false
		elif buy_vino:
			spot = vasile.buy_spot()
			under = false
		elif buy_est:
			spot = estanquera.buy_spot()
			under = false
		elif by_rodolfo and perros.rodolfo_head() != null:
			spot = perros.rodolfo_head()
			under = false
		elif about == null:
			spot = in_car.global_position if in_car != null else player.global_position
		elif about == near_npc:
			spot = about.global_position + Vector3(0, 2.3 * float(about.look_data.get("scale", 1.0)), 0)
		elif near_dog != null and about == near_dog["root"]:
			spot = about.global_position + Vector3(0, 1.35, 0)
		else:
			spot = about.global_position + Vector3(0, 2.1, 0)
		if coop_local != null and coop_local.active:
			hud.prompt_bounds = coop_local.cell_rect_px(1)
			hang = coop_local.project_in_cell(1, spot)
		elif not cam.is_position_behind(spot):
			hang = cam.unproject_position(spot)
	hud.set_prompt(pr.replace("((", "(").replace("))", ")"), hang, under)      # (a pad's button already comes in brackets: "(A)")
	hud.set_heat(police.heat, police.chasing, time, police.elite)
	if in_car != null and not indoors:           # the edges of the screen: speed, fire, and a windscreen that has seen better days
		var kmh: float = in_car.vel.length() * 3.6
		var frail: float = in_car.hp / float(in_car.spec["hp"])
		hud.fx.feed(clampf((kmh - 85.0) / 80.0, 0.0, 1.0), 1.0 if in_car.boosting else 0.0, clampf((0.4 - frail) / 0.4, 0.0, 1.0))
	else:
		hud.fx.feed(0.0, 0.0, 0.0)
	if in_car != null:
		hud.set_hp(in_car.hp / in_car.spec["hp"])
	_street_t -= dt
	if _street_t <= 0.0:
		_street_t = 0.4
		var on: bool = MapData.road_edge_dist(map_p) < 6.0 and MapData.road_hit != null and MapData.road_hit.road["n"] != ""
		if on:
			hud.show_street(MapData.road_hit.road["n"])
	if phase == "play" or phase == "talking" or phase == "free":
		comunidad.tick(dt, map_p)
	aceite_saltos.tick(dt)
	_update_dialog(dt)
	_map_tick += 1
	if _map_tick % 3 == 0:                       # twenty times a second is plenty for a map
		var mm = hud.bigmap if map_open else hud.minimap
		mm.center = map_p
		mm.heading = ph
		mm.spin = cam_yaw
		mm.target = guide
		mm.target_door = guide_door
		mm.cars = cars.map(func(c): return c.p)
		mm.cops = police.cops.map(func(e): return e["car"].p)
		mm.repairs = props.repairs.map(func(e): return e["p"])
		mm.ramps = props.ramps.map(func(e): return e["p"])
		mm.spray = pintadas.hinted()
		mm.saffron_shops = azafran.marks() if azafran != null else []
		mm.clothes_shops = tiendas_ropa.marks() if tiendas_ropa != null else []
		mm.coop_players = coop_mgr.map_marks() if (coop and coop_mgr != null) else []
		mm.blink = int(time * 5.0) % 2 == 0
		if map_open and map_view > 0:            # (their faces: the photos come a few at a time)
			mm.people = mapa_vistas.marks(map_view)
		mm.queue_redraw()
	_mark("hud and map")
	if _beat_on and _booted:
		var vp := get_viewport()
		var items := vp.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_OBJECTS_IN_FRAME)
		if items > _beat_max:
			_beat_max = items
			_beat_calls = vp.get_render_info(Viewport.RENDER_INFO_TYPE_CANVAS, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
		_beat_t -= dt
		if _beat_t <= 0.0:
			_beat_t = 5.0
			print("latido: %.0f s, at (%.0f, %.0f), 2D items in a frame up to %d (%d draw calls), video %d MB, %d fps" % [Time.get_ticks_msec() / 1000.0, map_p.x, map_p.y,
				_beat_max, _beat_calls, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576, Engine.get_frames_per_second()])
			_beat_max = 0
	_doze_t -= dt
	if _doze_t <= 0.0:
		_doze_t = 0.5
		_doze_cars(pp)
	_park_t -= dt
	if _park_t <= 0.0:
		_park_t = 3.0
		_park_topup(pp)
	Sfx.engine(in_car != null, speed, absf(iy), String(in_car.spec.get("sound", "car")) if in_car != null else "car", in_car.kind if in_car != null else "")
	_mark("dozing cars, engine")
	_punch_cool -= dt
	_horn_cool -= dt

## Standing on something (chara.gd _stand): the first solid thing under a spot of the map, looking down from a little
## over the feet -- a car's roof, bonnet or boot (car.gd _stepped), the stone parapet of the Petril, a low wall, a step
## (the user, 17 Nov 2026: "subirme a un capó de un salto", "saltar ... en la barandilla de piedra del pretil. Pero el
## personaje siempre se cae"). [the car, if it is one (or null), the height of its top there], or null.
## (Looked for under the middle of the feet and four spots round it: on the edge of a narrow wall, or half over it, the
## body is still held up by it.)
const UNDER_FOOT := [Vector2.ZERO, Vector2(0.25, 0.0), Vector2(-0.25, 0.0), Vector2(0.0, 0.25), Vector2(0.0, -0.25)]
func car_floor_at(q: Vector2, feet: float):
	var space := get_world_3d().direct_space_state
	var best = null
	for off in UNDER_FOOT:
		var at: Vector2 = q + off
		var rq := PhysicsRayQueryParameters3D.create(Vector3(at.x, feet + Chara.CAR_STEP + 0.05, at.y), Vector3(at.x, feet - 6.0, at.y), 1 | 2)
		rq.exclude = [player.get_rid()]
		var hit := space.intersect_ray(rq)
		if hit.is_empty():
			continue
		var y: float = float((hit["position"] as Vector3).y)
		if best == null or y > float(best[1]):
			var col = hit["collider"]
			best = [col if col != null and col.has_method("top_at") else null, y]
	return best

## while you stand on a car, it carries you: however far it has moved and turned since the last tick, so do you
var _ride = null                 # [the car, where it was, its heading] while you stand on one
func _ride_car() -> void:
	var c = player.on_car
	if _ride == null or c == null or not is_instance_valid(c) or _ride[0] != c:
		return
	var moved: Transform3D = c.global_transform * (_ride[1] as Transform3D).affine_inverse()
	var to: Vector3 = moved * player.global_position
	player.global_position = Vector3(to.x, player.global_position.y, to.z)
	player.h += angle_difference(float(_ride[2]), c.h)

func _ride_keep() -> void:
	var c = player.on_car
	_ride = [c, c.global_transform, c.h] if c != null and is_instance_valid(c) else null

## keyboard swapped for a pad, or back: everything on screen that names a button is written again
func _on_device() -> void:
	if phase == "boxing":
		hud.box_help()
	if _car_idle_on:
		hud.refresh_car_hints()
	if menu.visible:
		menu.rebuild()
	match phase:
		"prologue":
			hud.rt(hud.story_hint, Loc.t("story_next"))
		"talking":
			if cartas != null and cartas.writing:
				cartas.refresh()
			if padron.active:
				padron.refresh()
		"creator":
			if padron.active:
				padron.refresh()
			else:
				_refresh_creator()
		"failed":
			hud.rt(hud.ov_foot, Loc.t("fail_retry"))
		"end":
			hud.rt(hud.ov_foot, Loc.t("end_keys"))

## can the camera see this spot right now? (in frame, not too far, nothing built in the way)
func sees(p: Vector2, reach := 240.0) -> bool:
	var at := MapData.at(p, 1.2)
	if not other_cams.is_empty():                # (split screen: any cell's camera, each with its own frustum)
		for c in other_cams:
			if c.global_position.distance_to(at) <= reach and c.is_position_in_frustum(at) \
					and get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(c.global_position, at, 1)).is_empty():
				return true
		return false
	if cam.global_position.distance_to(at) > reach or not cam.is_position_in_frustum(at):
		return false
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(cam.global_position, at, 1)).is_empty()

## a neighbour's trust has moved: say so
func trust_changed(id: String, by: int, now: int, gold: bool) -> void:
	var who: String = folk_name(id)
	if gold:
		hud.toast(Loc.t("t_trust_gold") % who, 6.0)
		Sfx.jingle([784, 988, 1175, 1568, 1976], 0.1)
		return
	# How much more (or less) they trust you: a number that rises from over their head, green or red, and is gone.
	# (If they are not there to hang it on -- somebody on the phone, somebody streets away -- the old line of text.)
	var n = named.get(id)
	var head = perros.rodolfo_head() if id == PerrosS.RODOLFO and perros != null and perros.rodolfo_near() else null
	if head != null:
		float_number_at(head, by)                # (Rodolfo, over his head on the counter)
	elif n != null and is_instance_valid(n) and n.visible and not n.away and n.p.distance_to(player.p) < 40.0:
		float_number(n, by)
	else:
		hud.toast(Loc.t("t_trust") % [who, ("+%d" % by) if by > 0 else str(by), now], 3.0)

var floats: Array = []          # the numbers in the air just now (Label3D)

## the name a neighbour you know goes by (Rodolfo, the clinic's cocker, is in folk.gd with no NPC of his own)
func folk_name(id: String) -> String:
	if named.has(id):
		return named[id].shown_name()
	if id == PerrosS.RODOLFO:
		return Loc.t("rodolfo_name")
	return id

func float_number(n, by: int) -> void:
	float_number_at(n.global_position + Vector3(0, (3.15 if n.is_barking() else 2.45) * float(n.look_data.get("scale", 1.0)), 0), by)      # (over whatever they are shouting)

func float_number_at(at: Vector3, by: int) -> void:
	var l := Label3D.new()
	l.text = ("+%d" % by) if by > 0 else ("−%d" % -by)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font_size = 96
	l.pixel_size = 0.006
	l.outline_size = 22
	l.modulate = Color("35f06a") if by > 0 else Color("ff3b30")
	l.outline_modulate = Color("1a120c")
	l.position = at
	add_child(l)
	floats.append(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y + 0.9, 1.5).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.5).set_delay(1.0)
	tw.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.5).set_delay(1.0)
	tw.tween_callback(func():
		floats.erase(l)
		l.queue_free())

## Are you in the middle of a main mission (started and not yet finished)? The main story comes first: while this
## is true there are no side missions, no events and no minigames.
func in_mission() -> bool:
	if phase == "free" or steps[si]["type"] == "tbc":
		return false
	for m in Missions.main_missions():
		if si >= m["first"] and si <= m["last"]:
			return si > m["first"]
	return false

## The story after the main chain (Koke, Xandro, El Ecoletas: data/misiones.json) when its next step is to go and see somebody: ["Ve a ver a ...",
## where they are]; once they have rung you, for those who ring (Koke and Xandro: their call is what opens it; El
## Ecoletas rings if you have not been to him two hours after he turns up, or you have found him first). The user, 28
## Nov 2026: "que salga el objetivo 've a ver a...' cuando el próximo objetivo de historia sea ver a alguien. Pero solo
## después de la llamada si tienen llamada de activación". [] otherwise: the day's leaf as before.
func _story_visit() -> Array:
	if chavisca or si < Missions.index_of("tbc"):
		return []
	if koke != null and not koke.passed():
		if koke.called() and stats.has("koke_brief") and koke.car != null and is_instance_valid(koke.car) and in_car != koke.car:      # (his rules heard: to the yellow Z15 itself, the only one that starts the run; the user, 5 Dec 2026. The third: the target goes with it)
			return [Loc.t("obj_koke_coche"), koke.car.p, koke.car]
		return [Loc.t("obj_ver_koke"), koke.n.p] if koke.called() and koke.n != null and is_instance_valid(koke.n) else []
	if xandro != null and not xandro.mission_won():
		var rung_x: bool = bool(stats.get("xandro_called", false)) or bool(stats.get("xandro_intro", false))      # (rung, or met already)
		return [Loc.t("obj_ver_xandro"), xandro.n.p] if rung_x and xandro.n != null and is_instance_valid(xandro.n) else []
	if eco != null and not eco.done():
		var rung_e: bool = bool(stats.get("eco_called", false)) or eco.met()
		var off: bool = not eco.unlocked() or bool(stats.get("eco_on", false)) or eco.n == null or not is_instance_valid(eco.n)
		return [] if off or not rung_e else [Loc.t("obj_ver_eco"), eco.n.p]
	return []

## The story is not over, and nobody is there to go and see yet: its next step is a call still to come (after the bridge:
## Josefa's Vizum, Koke's taxi, Xandro's race, El Ecoletas; each rings by itself). The sheet said "Hay más gente en el
## pueblo que te necesita" there as if the story were done (the user, 2 Dec 2026, second pass of the register).
func _story_waits() -> bool:
	if si < Missions.index_of("tbc"):
		return false
	for m in RegistroS.de_tipo("historia"):
		if not registro().hecha(m):
			return true
	return false

## the main story has started up again: whatever else you were doing is dropped
func _side_drop() -> void:
	if side["id"] == "luis":
		sabotaje.abort(true)
		return
	if side["id"] == "recress":
		recress.abort()
		return
	if side["id"] == "tomasa":
		tomasa.abort()
		return
	if side["id"] == "pili":
		pili.abort()
		return
	if side["id"] == "trabajo":
		trabajos.abort()
		return
	if side["id"] == "eco":
		eco.abort()
		return
	var what: String = side["id"]
	side = null
	police.muted = false
	hud.timer_slot.visible = false
	hud.toast(Loc.t("t_side_dropped" if what == "ham" else "t_side_dropped_menu"), 4.0)

## Every Thursday morning one of the neighbours you know rings you: they are starving, and there is a roast ham waiting
## at La Cocina de Henry. Three minutes to fetch it and bring it to them. Every neighbour you run over on the way adds
## three seconds, and Los Pitufos take no notice of anything until it is over.
func _weekly_call() -> void:
	if chavisca:
		return
	if weekday != 3 or clock < 8.0 or clock >= 12.0 or int(stats.get("thu", -1)) == day_n or side != null or police.chasing or in_mission() or not negocio("restaurantes"):
		return
	if phone_call != null or indoors or dlg != null or menu.visible or not (phase == "play" or phase == "free") or (steps[si]["type"] in ["call", "deliver", "sleep"] and _step_flag != "declined") \
			or (phase == "play" and steps[si]["type"] == "tbc"):
		return
	var who: Array = folk.ids().filter(func(id): return id != "goat" and id != "henry" and named.has(id))
	if who.is_empty():
		return
	stats["thu"] = day_n
	var id: String = who.pick_random()
	llamadas.ring({"npc": id, "lines": "ham_call", "side": true, "after": _ham_start.bind(id),
		"valid": func(): return _ham_hours() and side == null and not in_mission() and int(stats.get("thu", -1)) == day_n})

func _ham_start(who: String) -> void:
	side = {"id": "ham", "who": who, "stage": "fetch", "t": 0.0}
	stats["ham_seen"] = true
	police.muted = true
	hud.show_card(Loc.t("ham_title"), "")
	Sfx.jingle([392, 523, 659, 784])
	_side_show()

## what the side mission wants of you right now: objective and GPS
func _side_show() -> void:
	if side == null:
		return
	if side["id"] == "luis":
		sabotaje.show()
		return
	if side["id"] == "recress":
		recress.show()
		return
	if side["id"] == "tomasa":
		tomasa.show()
		return
	if side["id"] == "pili":
		pili.show()
		return
	if side["id"] == "trabajo":
		trabajos.show()
		return
	if side["id"] == "eco":
		eco.show()
		return
	var menu_job: bool = side["id"] == "menu"
	if side["stage"] == "bat":                   # (Josefa's errand: the bat at her feet first)
		hud.set_objective(_tag(), Loc.t("obj_menu_bat"))
		set_target(side.get("bat_p", named["josefa"].p), false)
		return
	if side["stage"] == "fetch":
		hud.set_objective(_tag(), Loc.t("obj_menu_fetch" if menu_job else "obj_ham_fetch"))
		set_target(places["henry"]["p"], false)          # (the ham is handed to you: the green arrow over Henry, marcas.gd)
	else:
		var who = named[side["who"]]
		hud.set_objective(_tag(), Loc.t("obj_menu_bring" if menu_job else "obj_ham_bring") % entradas.name_where(who))      # (and in which shop: entradas.gd)
		set_target(vip.door_out if side["who"] == "vip" else who.p, false)
		if side["who"] != "vip":
			target_follow = who

## The calendar leaf written again, when what it says at the end of the story's steps has changed (fondo_casa.gd: the
## inheritance beginning). Nothing while an errand or a step of the story has the leaf.
func leaf_refresh() -> void:
	if side == null and si >= 0 and (phase == "play" or phase == "free") and (phase == "free" or steps[si]["type"] == "tbc"):
		_show_step()

## ...and what the main story wants, once the side mission is out of the way
func _show_step() -> void:
	var s: Dictionary = steps[si]
	if phase == "free" or s["type"] == "tbc":
		var casa_leaf: String = fondo_casa.leaf() if fondo_casa != null and not chavisca else ""      # (the bridge leads on to the inheritance: fondo_casa.gd)
		var visit: Array = _story_visit() if casa_leaf == "" and side == null else []
		if not visit.is_empty():                 # the story's next step is to go and see somebody: who, and the arrow to them
			set_target(visit[1], false)
			if visit.size() > 2:
				target_follow = visit[2]         # (Koke's yellow Z15, wherever it is: _story_visit)
			hud.set_objective(_tag(), visit[0])
			return
		set_target(named["paca"].p if casa_leaf != "" and fondo_casa.stage() == "paca" and named.has("paca") else null, false)
		if casa_leaf != "" and fondo_casa.stage() == "paca" and named.has("paca"):
			target_follow = named["paca"]        # (the target goes with her as the rounds take her home: _process)
		var waits: bool = casa_leaf == "" and side == null and not chavisca and _story_waits()      # (a call still to come: "estate al teléfono")
		hud.set_objective(_tag(), _coop_obj_text() if coop else (Loc.t("obj_chavisca") if chavisca else (casa_leaf if casa_leaf != "" else Loc.t("obj_espera" if waits else "obj_free"))))
		return
	if s.has("obj"):
		hud.set_objective(_tag(), Loc.t(s["obj"]))
	match s["type"]:
		"talk":
			set_target(_talk_target(s), false)
		"goto":
			set_target(vip.door_out if s.get("inside", false) else places[s["place"]]["p"], _by_car(s))
		"unlock":
			set_target(bridge.p, false)
		"sign":
			set_target(null, false)
			_firmas_show()
		_:
			set_target(null, false)

## somebody got in the way of the ham: three more seconds
## (the Thursday ham used to be against the clock, and this bought three seconds: it has no clock now)
func side_bump() -> void:
	pass

func _side_tick(dt: float, pp: Vector2) -> void:
	if side["id"] == "luis" or side["id"] == "recress" or side["id"] == "tomasa" or side["id"] == "pili" or side["id"] == "trabajo" or side["id"] == "eco":
		return
	if side["stage"] == "bat":                   # (nothing at Henry's until you have the bat: _bat_taken)
		return
	if side["stage"] == "fetch":
		if motin.in_the_way():                   # there is a crowd after the same ham: it has to be fought for (motin.gd)
			return
		if _stayed(pp.distance_to(places["henry"]["p"]) < 8.0, dt):
			ham_loaded()
	else:
		var there: bool = indoors if side["who"] == "vip" else _stayed(pp.distance_to(named[side["who"]].p) < 6.5, dt)
		if there:
			_side_over(true)

## the ham is yours: now to whoever is waiting for it
func ham_loaded() -> void:
	if side == null or side["stage"] != "fetch":
		return
	side["stage"] = "bring"
	folk.meet("henry")
	if in_car != null:
		in_car.set_speed(in_car.vel * 0.3)
	named["henry"].bark(Loc.t("henry_ham").pick_random(), 4.0)
	hud.toast(Loc.t("t_ham_loaded"), 3.0)
	Sfx.jingle([659, 784, 1047], 0.09)
	_side_show()

func _side_over(won: bool) -> void:
	var who: String = side["who"]
	var n = named[who]
	var menu_job: bool = side["id"] == "menu"
	side = null
	police.muted = false
	hud.timer_slot.visible = false
	if won and menu_job:                         # Josefa's errand: now you know the restaurants of the town
		if in_car != null:
			in_car.set_speed(in_car.vel * 0.2)
		stats["menu_done"] = true
		chismes.mission_over("menu")
		money += MENU_PAY
		_refresh_counts()
		hud.stamp(Loc.t("stamp_done"))
		Sfx.jingle([523, 659, 784, 1047], 0.12)
		folk.add(who, 10)
		add_pc(3, true)
		_mission_done()
		say(n.shown_name(), Loc.t("josefa_menu_done"), n.voice, func():      # (the bat is yours, she says: no toast, the user 29 Nov 2026)
			_negocio_new("restaurantes"))
	elif won:
		stats["ham_done"] = int(stats.get("ham_done", 0)) + 1
		if in_car != null:
			in_car.set_speed(in_car.vel * 0.2)
		money += MENU_PAY                        # (twenty euros for a ham delivered)
		_refresh_counts()
		hud.stamp(Loc.t("stamp_done"))
		Sfx.jingle([523, 659, 784, 1047], 0.12)
		folk.add(who, 10)
		add_pc(3, true)                          # (a side mission: three)
		_mission_done()
		say(n.shown_name(), Loc.speaker(Loc.t("ham_thanks"), n.voice.ends_with("_f")), n.voice)
	else:
		stats["ham_cold"] = int(stats.get("ham_cold", 0)) + 1
		hud.toast(Loc.t("t_ham_cold") % n.shown_name(), 5.0)
		Sfx.beep(220.0, 0.5, 3, -10.0, -150.0)
	_show_step()

## a spot on the pavement beside the street nearest to pos
func _pavement(pos: Vector2) -> Vector2:
	# (the street right there, found through the map's grid; only if there is none within reach, the slow search of
	# every street in town -- which, done each time a neighbour was moved nearer to you, was a hitch four times a second)
	if MapData.road_edge_dist(pos) < 20.0 and MapData.road_hit != null:
		var sg = MapData.road_hit
		var su: Vector2 = (sg.b - sg.a).normalized()
		var on: Vector2 = MapData.seg_point(sg, pos)
		var sd := 1.0 if (pos - on).dot(_perp(su)) >= 0.0 else -1.0
		var room: float = minf(float(MapData.clr[sg.na]), float(MapData.clr[sg.nb]))
		return MapData.off_paso(on + _perp(su) * minf(sg.hw + 1.1, maxf(1.0, room - 0.7)) * sd, on)
	var r := MapData.nearest_road(pos, true)
	var u: Vector2 = r["u"]
	var side := 1.0 if (pos - r["p"]).dot(_perp(u)) >= 0.0 else -1.0
	return MapData.off_paso(r["p"] + _perp(u) * minf(r["seg"].hw + 1.1, maxf(1.0, MapData.side_room(r) - 0.7)) * side, r["p"])

## The streets around you are never empty: a neighbour out for a walk who has been left far behind turns up again
## a couple of streets away from wherever you are now. Returns how many were moved.
func _keep_crowd_near(pp: Vector2, at_most := 1) -> int:
	var moved := 0
	for n in npcs:
		if n.id != "" or not n.walker or n.away or n.still or (n.state != "idle" and n.state != "walk") or not n.beat.is_empty():
			continue                             # (one who keeps to a street keeps to it: the walkers of the ruta del colesterol, ruta.gd)
		if n.p.distance_squared_to(pp) < 210.0 * 210.0 or others_d2(n.p) < 210.0 * 210.0:
			continue
		var centre: Vector2 = pp if others.is_empty() else ([pp] + others)[randi() % (others.size() + 1)]      # (round whichever player)
		var spot = MapData.random_node_near(centre, 95.0, 180.0)
		if spot == null:
			return moved
		if (spot as Vector2).distance_squared_to(pp) < 95.0 * 95.0 or others_d2(spot as Vector2) < 95.0 * 95.0:
			continue                             # (not under another player's nose)
		n.p = _pavement((spot as Vector2) + Vector2(randf() - 0.5, randf() - 0.5) * 8.0)
		n.home = n.p
		n.wpts = []
		n.wa = -1
		n.wb = -1
		n.wi = 0
		n.wstuck = 0.0
		n.reset_physics_interpolation()
		moved += 1
		if moved >= at_most:
			break
	return moved

## People do not walk through each other: any two standing in the same spot are eased apart (those who have a
## place to be, like the ones the story needs, stay put and the other steps aside).
func _keep_apart(pp: Vector2) -> void:
	var near: Array = []
	for n in npcs:
		if n.visible and not n.away and (n.state == "idle" or n.state == "walk") and n.p.distance_squared_to(pp) < 55.0 * 55.0:
			near.append(n)
	for i in range(near.size()):
		var a = near[i]
		for k in range(i + 1, near.size()):
			var b = near[k]
			var gap: Vector2 = b.p - a.p
			var d2 := gap.length_squared()
			if d2 > 0.6084 or d2 < 0.0001:       # 0.78 m apart is enough
				continue
			var d := sqrt(d2)
			var push: Vector2 = gap / d * (0.78 - d)
			if a.still and b.still:
				continue
			if a.still:
				b.shove(push)
			elif b.still:
				a.shove(-push)
			else:
				a.shove(-push * 0.5)
				b.shove(push * 0.5)

## The other players on this screen (local split-screen, players 2..4) and the cameras of every cell: refreshed once a
## tick, empty when you play alone, so it costs nothing then. The town was alive only round player 1 -- neighbours hidden
## or moved in jumps, walkers whisked off, parked cars asleep, "nobody is looking" -- whatever player 2 was in front
## of (the review of 0.4.0, 5 Dec 2026; the user: «poneos con los demás avisos»).
var others: Array = []
var other_cams: Array = []
func _refresh_others() -> void:
	if others.is_empty() and other_cams.is_empty() and not (coop and coop_local != null and coop_local.active):
		return
	others.clear()
	other_cams.clear()
	if not (coop and coop_local != null and coop_local.active):
		return
	if coop_local._cam1 != null and is_instance_valid(coop_local._cam1):
		other_cams.append(coop_local._cam1)
	for s in coop_local.slots:
		var q: Vector2 = coop_local._slot_pos(s)
		if q != Vector2.ZERO:                    # (a slot with nobody in it)
			others.append(q)
		var sc = s.get("cam")
		if sc != null and is_instance_valid(sc):
			other_cams.append(sc)

## the nearest of the other players to this spot, squared (INF alone)
func others_d2(p: Vector2) -> float:
	var best := INF
	for q in others:
		best = minf(best, p.distance_squared_to(q))
	return best

## is this in the picture of any cell of the split screen?
func in_other_view(at: Vector3) -> bool:
	for c in other_cams:
		if c.is_position_in_frustum(at):
			return true
	return false

func _update_npcs(dt: float, pp: Vector2) -> void:
	_apart_t -= 1
	if _apart_t <= 0:
		_apart_t = 2
		_keep_apart(pp)
	_crowd_t -= dt
	if _crowd_t <= 0.0:
		_crowd_t = 0.25
		_keep_crowd_near(pp)
	clientes.tick(dt, pp)                        # (the ones having a kebab at Don Luis's are walked about from there)
	# now and then somebody you have just walked past mutters about you
	_whisper_t -= dt
	if _whisper_t <= 0.0 and in_car == null and dlg == null:
		_whisper_t = 1.0
		var facing := Vector2(sin(player.h), cos(player.h))
		for n in npcs:
			if n.away or not n.visible or n.state == "fly" or n.state == "down" or n.is_barking() or n.voice == "goat":
				continue
			var to: Vector2 = n.p - pp
			if to.length() < 7.0 and to.length() > 1.5 and to.normalized().dot(facing) < -0.35:
				var pool: Array = whisper_pool(n)
				var fresh: Array = pool.filter(func(w): return not _recent_whispers.has(w))
				var line: String = String((fresh if not fresh.is_empty() else pool).pick_random())
				_recent_whispers.append(line)
				if _recent_whispers.size() > 15:
					_recent_whispers.pop_front()
				n.bark(line, 3.0)
				_whisper_t = randf_range(9.0, 17.0)
				break
	# Neighbours a long way off are moved a quarter as often (in bigger steps), without the leg-work and without
	# bumping into things: at that distance nobody can tell, and there are a lot of them.
	_npc_tick += 1
	var eye_cam := get_viewport().get_camera_3d()       # (whose feet on a pavement are worth setting down on it: chara.gd _sink)
	MapData.sunk_eye = Vector2(eye_cam.global_position.x, eye_cam.global_position.z) if eye_cam != null else pp
	MapData.sunk_eye_at = Engine.get_process_frames()
	# In a scene (a side mission's, the story's cutscenes, a talk), whoever is in its picture is never hidden nor moved in
	# jumps, however far from you and from the camera: proposal 3 of 28 Nov 2026 ("Venga y 2 y 3 también"), after the
	# mayor and his wife went missing from the Recress's night scene. Up to SCENE_REACH from the camera; the two you
	# talk with always (in a plain talk only those two: the rest of the town keeps its savings). Their distance stays
	# their own -- who turns the head to you goes by it -- only what is hidden and how often they move does not.
	var scene_on: bool = cine_lock or phase == "cutscene" or phase == "flyover"
	scene_cast = 0
	var fade_at := sqrt(npc_hide_d2)
	for i in range(npcs.size()):
		var n = npcs[i]
		if n.away:
			continue
		n.tick_bark(dt)
		if n.far_skip and (i + _npc_tick) % 4 != 0:
			continue
		# (from you, or from the camera when it is nearer: in a scene you may be parked in a set 2 km off while the camera
		# films somebody in the town, the mayor and his wife outside the Recress, who were hidden; a tester, 28 Nov 2026)
		var d2: float = minf(n.p.distance_squared_to(pp), n.p.distance_squared_to(MapData.sunk_eye))
		if not others.is_empty():                # (or from another player on this screen)
			d2 = minf(d2, others_d2(n.p))
		var pinned: bool = d2 > 25.0 and ((talk_npc != null and (n == talk_npc or n == _talk_with)) or (scene_on and eye_cam != null
				and n.p.distance_squared_to(MapData.sunk_eye) < SCENE_REACH * SCENE_REACH and eye_cam.is_position_in_frustum(Vector3(n.p.x, MapData.height(n.p) + 1.0, n.p.y))))
		if pinned:                               # (in the scene's picture: drawn, every frame, arms and legs too)
			scene_cast += 1
		n.far_skip = lean_npcs and not pinned and d2 > npc_far_d2 and n.state != "fly" and n.state != "down"
		var cap: float = 0.0 if pinned else fade_at      # (fading in far off, not popping on: chara.gd fade_far)
		if n.fade_cap != cap:
			n.fade_far(cap)
		smooth(n, pinned or d2 < SMOOTH_NPC * SMOOTH_NPC)
		if d2 > npc_hide_d2 and n.state != "fly" and not pinned:
			if n.visible:
				n.visible = false
			continue
		if n.aparte != null and not bool(n.aparte["shown"]):      # (in a set off the map that you are not in: away, and still; apartes.gd)
			if n.visible:
				n.visible = false
			continue
		if not n.visible:
			n.visible = true
		var far: bool = d2 > npc_far_d2 and n.state != "fly" and n.state != "down" and not pinned
		if far and (i + _npc_tick) % 4 != 0:
			continue
		var ndt: float = dt * 4.0 if far else dt
		# How much of them moves (the user's 2K at 30-odd fps, 16 Nov 2026): arms, legs and head only for those in the
		# picture (or right by you); past 30 m one tick in three, in bigger steps; the standing bob only within 15 m.
		var shown: bool = not far and (pinned or d2 < 64.0 or cam.is_position_in_frustum(Vector3(n.p.x, n.global_position.y + 1.0, n.p.y))
				or (not other_cams.is_empty() and in_other_view(Vector3(n.p.x, n.global_position.y + 1.0, n.p.y))))
		var mid: bool = d2 > 30.0 * 30.0 and not pinned
		var limbs: bool = shown and (not mid or (i + _npc_tick) % 3 == 0)
		var adt: float = ndt * (3.0 if mid else 1.0)
		var bob: bool = d2 < 15.0 * 15.0 or cine_lock      # (in a scene the camera may be anywhere: everyone breathes)
		if n.state == "fly":                     # (turning about the waist, and a bounce or two: npc.gd, the user, 30 Nov 2026)
			n.vy -= 22.0 * ndt
			n.y += n.vy * ndt
			n.fly_tick(ndt)
			if n.shove(n.vel * ndt):          # bounced off a wall
				n.vel *= -0.3
			if n.y <= 0.0 and n.vy < 0.0:
				n.y = 0.0
				land_dust(n.p, n.vy < -3.0)
				if n.vy < -3.0:
					n.vy *= -0.4
					n.vel *= 0.55
					n.spin *= 0.6
					Sfx.noise(0.08, -20.0)
				else:
					n.lie_down()
					n.t = n.down_for(n.fall_up)
		elif n.state == "kebab" or n.state == "busy":
			if n.scene_idle and limbs:          # (posed by a scene, and alive: chara.gd idle_tick)
				n.idle_tick(adt)
		elif n.state == "down":                  # (on the ground, then rolled over, a push up on the hands, and up: npc.gd)
			n.t -= ndt
			if n.down_tick(ndt):
				n.state = "idle"
				n.t = 1.0
				_after_fall(n)
				n.wpts = []                 # walkers work out a new route from wherever they landed
				n.wa = -1
				n.wb = -1
				if not n.still:
					n.home = n.p
		else:
			var d_p: float = pp.distance_to(n.p)
			var talking: bool = (dlg != null and dlg.get("from") == n) or (_ask != null and _ask.get("from") == n)
			if talking:                          # (whoever you are talking to stands and faces you, even mid-walk or away from their spot: the user, 5 Dec 2026; the walk carries on afterwards)
				n.h = lerp_angle(n.h, atan2(pp.x - n.p.x, pp.y - n.p.y), 1.0 - exp(-6.0 * ndt))
				if limbs:
					n.anim(false, adt, 0.0, bob)
			elif n.still and n.p.distance_to(n.home) > 0.6:      # mission people walk back to their spot
				var back: Vector2 = (n.home - n.p).normalized()
				var was_at: Vector2 = n.p
				_step(n, back, 1.6, far, ndt)
				n.h = lerp_angle(n.h, atan2(back.x, back.y), 1.0 - exp(-8.0 * ndt))
				n.wstuck = n.wstuck + ndt if n.p.distance_to(was_at) < 1.6 * ndt * 0.3 else 0.0
				if n.wstuck > 1.5:            # (their spot is closer to a wall or a counter than the head lets them walk: put there)
					n.wstuck = 0.0
					n.p = n.home
					n.reset_physics_interpolation()
				if limbs:
					n.anim(true, adt, 0.0, bob)
			elif n.still or (dlg != null and dlg.get("from") == n):      # those with a place to keep, and whoever you are talking to, stand
				if d_p < 9.0:
					n.h = lerp_angle(n.h, atan2(pp.x - n.p.x, pp.y - n.p.y), 1.0 - exp(-6.0 * ndt))
				if limbs:
					n.anim(false, adt, 0.0, bob)
			elif n.walker:
				if n.wpts.is_empty():
					_walker_plan(n)
				if n.walker and not n.wpts.is_empty():
					var goal: Vector2 = n.wpts[n.wi]
					var gv: Vector2 = goal - n.p
					if gv.length() < 0.7:
						n.wi += 1
						n.wtries = 0
						if n.wi >= n.wpts.size():
							_walker_plan(n)
					else:
						var gd := gv.normalized()
						var was: Vector2 = n.p
						_step(n, gd, n.wspeed, far, ndt)
						n.h = lerp_angle(n.h, atan2(gd.x, gd.y), 1.0 - exp(-8.0 * ndt))
						n.wstuck = n.wstuck + ndt if n.p.distance_to(was) < n.wspeed * ndt * 0.3 else 0.0
						if n.wstuck > 1.5:          # walked into something and going nowhere
							n.wstuck = 0.0
							n.wtries += 1
							if n.wtries == 1:       # forget this corner, make for the next point
								n.wi += 1
								if n.wi >= n.wpts.size():
									_walker_plan(n)
							elif n.wtries == 2:     # no good either: turn round and go back along the other pavement
								var back: int = n.wa
								n.wa = n.wb
								n.wb = back
								n.wside = -n.wside
								_walker_plan(n)
							else:                   # boxed in: out onto the pavement of the nearest street, and start again
								n.wtries = 0
								n.p = _pavement(n.p)
								n.wpts = []
								n.wa = -1
								n.wb = -1
					if limbs:
						n.anim(true, adt, 0.0, bob)
			elif n.state == "walk":
				var dv: Vector2 = n.tgt - n.p
				n.t -= ndt
				if dv.length() < 0.3 or n.t <= 0.0:
					n.state = "idle"
					n.t = randf_range(1.5, 5.0)
					n.wstuck = 0.0
				elif not far:              # (far off, moved with nothing to stop them, they ended up inside the houses: they wait)
					var dir := dv.normalized()
					var was_at: Vector2 = n.p
					_step(n, dir, 1.3, far, ndt)
					n.h = lerp_angle(n.h, atan2(dir.x, dir.y), 1.0 - exp(-8.0 * ndt))
					n.wstuck = n.wstuck + ndt if n.p.distance_to(was_at) < 1.3 * ndt * 0.3 else 0.0
					if n.wstuck > 0.5:     # up against something: off somewhere else, not stood looking at it
						n.wstuck = 0.0
						n.tgt = _potter_goal(n, true)
						n.t = 6.0
				if limbs:
					n.anim(true, adt, 0.0, bob)
			else:
				n.t -= ndt
				if limbs:
					n.anim(false, adt, 0.0, bob)
				if n.t <= 0.0:
					n.state = "walk"
					n.t = 6.0
					n.wstuck = 0.0
					n.tgt = _potter_goal(n)
		# Whoever you go by turns their head to look at you, and goes on with what they were doing: nobody stops in the
		# street (or in the middle of the road) to stare. The head turns as far as a neck does; the body is its own affair.
		if shown and not mid and n.voice != "goat":
			n.look_at_spot(pp if d2 < 81.0 and (n.state == "idle" or n.state == "walk") else null, ndt)
		n.sync()

## Where a neighbour pottering about one spot goes next: a few steps from it, with nothing in the way there and for a
## metre past it (they walked straight at walls and stood facing them a good while; the user, 3 Dec 2026: «los NPCs
## muchas veces caminan directos a paredes y se quedan de cara a ellos un buen rato»). `turn`: they have just walked
## into something; failing all else they go back the way they came.
const POTTER_MASK := 1 | 8 | 16
func _potter_goal(n, turn := false) -> Vector2:
	var space := get_world_3d().direct_space_state
	var from := Vector3(n.p.x, MapData.foot(n.p) + 1.0, n.p.y)
	var best := Vector2.INF
	var best_d := 0.0
	for k in range(6):
		var q: Vector2 = n.home + Vector2.from_angle(randf() * TAU) * randf_range(2.0, 9.0)
		var way: Vector2 = q - n.p
		var d: float = way.length()
		if d < 1.0:
			continue
		var u: Vector2 = way / d
		var to := Vector3(q.x + u.x, MapData.foot(q) + 1.0, q.y + u.y)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, POTTER_MASK))
		if hit.is_empty():
			return q
		var free: float = from.distance_to(hit["position"]) - 1.4       # (stopping short of it, the head clear)
		if free > best_d:
			best_d = free
			best = n.p + u * free
	if best_d >= 1.5:
		return best
	for k in range(6):                       # (home is past a wall -- a house front between: somewhere free round where it
		var u2 := Vector2.from_angle(randf() * TAU)          # stands, not "home" into the wall, 5 Dec 2026, `choques`)
		var q2: Vector2 = n.p + u2 * randf_range(2.0, 5.0)
		if space.intersect_ray(PhysicsRayQueryParameters3D.create(from, Vector3(q2.x + u2.x, MapData.foot(q2) + 1.0, q2.y + u2.y), POTTER_MASK)).is_empty():
			return q2
	var back: Vector2 = Vector2(-sin(n.h), -cos(n.h)) if turn else (n.home - n.p)
	if back.length() < 0.1:
		back = Vector2.from_angle(randf() * TAU)
	return n.p + back.normalized() * 1.5

## one step for a neighbour: properly, sliding along walls, or (far away) just moved
func _step(n, dir: Vector2, speed: float, far: bool, ndt: float) -> void:
	if far:
		if not probe_far_still:
			n.p = n.p + dir * speed * ndt
	else:
		n.walk(dir, speed)

## Parked cars far from you are taken out of the physics (see car.gd doze): there are dozens of them and each one
## costs four wheels' worth of work sixty times a second.
func _doze_cars(pp: Vector2) -> void:
	for c in cars:
		if coop and coop_mgr != null and (coop_mgr.is_car_remote_controlled(c) or coop_mgr.riding_as_passenger == c):
			continue
		if coop and coop_local != null and coop_local.active and coop_local.owns_car(c):
			if c.dozing:
				c.doze(false)
			smooth(c, true)
			continue
		if c == in_car:
			if c.dozing:
				c.doze(false)
			smooth(c, true)
			continue
		var d2: float = minf(c.p.distance_squared_to(pp), others_d2(c.p))      # (or from another player on this screen)
		smooth(c, minf(d2, c.p.distance_squared_to(MapData.sunk_eye)) < SMOOTH_CAR * SMOOTH_CAR)
		if c.dozing:
			if d2 < 62.0 * 62.0:
				c.doze(false)
		elif d2 > 75.0 * 75.0 and not c.running and c.vel.length_squared() < 0.05 and not c.flipped() and c.awake_t <= 0.0:
			c.doze(true)

## how high whoever the camera follows is standing: the car you drive, or your own feet
func _feet_y() -> float:
	if in_car != null:
		return in_car.global_position.y
	if coop and coop_mgr != null and coop_mgr.riding_as_passenger != null and is_instance_valid(coop_mgr.riding_as_passenger):
		return coop_mgr.riding_as_passenger.global_position.y
	return player.global_position.y

## how much of the way back to its ideal spot the camera can go before a building blocks the view (0..1)
var _talk_check := 0.0
var _talk_room_to := 1.0
## how much of the way out to the talk camera's place on side `sd` is clear (as at the start of a talk)
func _talk_free(mid: Vector2, right: Vector2, dir: Vector2, k: float, sd: float) -> float:
	var off: Vector2 = (right * sd * TALK_SIDE - dir * TALK_BACK) * k
	return _clear_to(mid, atan2(-off.x, -off.y), off.length(), TALK_UP * k)

func _clear_to(pp: Vector2, yaw: float, dist: float, height: float) -> float:
	var gy := _feet_y()
	var from := Vector3(pp.x, gy + 1.6, pp.y)
	var to := Vector3(pp.x - sin(yaw) * dist, gy + height, pp.y - cos(yaw) * dist)
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
	if hit.is_empty():
		return 1.0
	return clampf((from.distance_to(hit["position"]) - 0.7) / from.distance_to(to), 0.0, 1.0)

## In a scene (a camera put somewhere), whoever the camera ends up too close to is not drawn: the heads here are a metre
## across, and from inside one, or a hand's breadth from it, you see nothing else (the user's idea, 13 November 2026).
## Only the model goes (they are still there for everything else), and only those hidden here are shown again.
const CAM_TOO_CLOSE := 0.85                  # metres from the middle of a head (half a metre of head, and a bit)
var _cam_hid: Array = []

## In the riot, those between the camera and you are not hidden but seen through (the user, 21 Nov 2026: "Que durante
## la riña del jamón los NPCs detrás de ti salgan transparentes, no invisibles"): their figure at GHOST of the way to clear.
const GHOST := 0.68
var _cam_ghost: Array = []

func _ghost(n, on: bool) -> void:
	if not is_instance_valid(n) or n.get("vis") == null:
		return
	if not n.has_meta("ghost_meshes"):
		n.set_meta("ghost_meshes", n.vis.find_children("*", "GeometryInstance3D", true, false))
	for m in n.get_meta("ghost_meshes"):
		if is_instance_valid(m):
			(m as GeometryInstance3D).transparency = GHOST if on else 0.0

func _clear_lens(on: bool, hide_player := true) -> void:
	if not hide_player or not on:                # (the riot's see-through ones: cleared whenever the riot's camera is not on)
		_ghost_lens(on and not hide_player)
	if not hide_player:
		for n in _cam_hid:                       # (anyone a scene before had hidden: back, the riot sees through instead)
			if is_instance_valid(n):
				n.vis.visible = true
		_cam_hid = []
		return
	if not on and _cam_hid.is_empty():
		return
	var close: Array = []
	if on:
		var c: Vector3 = cam.global_position
		var eye := Vector2(c.x, c.z)
		var to_player: Vector2 = player.p - eye
		var direction := to_player.normalized()
		var distance := to_player.length()
		var scan := 2.0 if hide_player else 5.0
		for n in (npcs + [player] if hide_player else npcs):
			if not is_instance_valid(n) or not n.visible:
				continue
			var ld = n.get("look_data")
			var tall: float = float(ld.get("scale", 1.0)) if ld is Dictionary else 1.0
			var at: Vector3 = n.global_position
			if absf(c.x - at.x) > scan or absf(c.z - at.z) > scan:
				continue
			if not hide_player:
				# Big hats can cover the whole avatar even when the lens is outside the head.
				var offset := Vector2(at.x, at.z) - eye
				var depth := offset.dot(direction)
				if depth >= -0.55 and depth < distance - 0.25 and absf(offset.cross(direction)) < tall * 0.95:
					close.append(n)
					continue
			if c.distance_to(at + Vector3(0.0, 1.38 * tall, 0.0)) < CAM_TOO_CLOSE * tall or c.distance_to(at + Vector3(0.0, 0.62 * tall, 0.0)) < 0.75 * tall:
				close.append(n)
	var still: Array = []
	for n in _cam_hid:                           # those hidden here: still too close, or shown again
		if not is_instance_valid(n):
			continue
		if n in close:
			still.append(n)
		else:
			n.vis.visible = true
	for n in close:
		if not (n in still) and n.vis.visible:
			n.vis.visible = false
			still.append(n)
	_cam_hid = still

## the riot's camera over your shoulder: whoever stands between it and you, seen through
func _ghost_lens(on: bool) -> void:
	var close: Array = []
	if on:
		var c: Vector3 = cam.global_position
		var eye := Vector2(c.x, c.z)
		var to_player: Vector2 = player.p - eye
		var direction := to_player.normalized()
		var distance := to_player.length()
		for n in npcs:
			if not is_instance_valid(n) or not n.visible:
				continue
			var at: Vector3 = n.global_position
			if absf(c.x - at.x) > 5.0 or absf(c.z - at.z) > 5.0:
				continue
			var ld = n.get("look_data")
			var tall: float = float(ld.get("scale", 1.0)) if ld is Dictionary else 1.0
			var offset := Vector2(at.x, at.z) - eye
			var depth := offset.dot(direction)
			if depth >= -0.55 and depth < distance - 0.25 and absf(offset.cross(direction)) < tall * 0.95:
				close.append(n)
	for n in _cam_ghost:
		if not (n in close):
			_ghost(n, false)
	for n in close:
		if not (n in _cam_ghost):
			_ghost(n, true)
	_cam_ghost = close

const CINE_MAX_DIST := 36.0             # GTA cinematic cam jumps if car gets further than this
const CINE_MIN_TIME := 5.0              # ...or at least 5 seconds have elapsed on the current shot
const AIR_SLOW_SCALE := 0.38            # slow-motion factor during airborne car jumps

## on foot: 0 behind you, 1 through your own eyes (see foot_cam)
func set_foot_cam(mode: int, notify := false) -> void:
	foot_cam = posmod(mode, 2)
	_fp_pitch = 0.0
	if foot_cam == 1 and player != null:
		cam_yaw = player.h                       # (looking the way you face)
		_fp_eye_y = -1000.0
	if notify:
		Settings.data["foot_cam"] = foot_cam
		Settings.save()
		Sfx.beep(720.0 + foot_cam * 120.0, 0.04, 1, -18.0)
		if not hud_hidden:
			hud.toast(Loc.t("cam_mode_%d" % foot_cam), 2.0)

## through your own eyes right now: on foot, outside, and nothing that wants you seen
func foot_fp() -> bool:
	return foot_cam == 1 and in_car == null and not (coop and coop_mgr != null and coop_mgr.riding_as_passenger != null) and not indoors and player != null and not player.is_knocked() and not motin.fighting() \
		and not motin.floored() and comida.faint == null and phone_call == null and _ask == null

## through your own eyes: the HUD and the objective's marks away, and the line at the foot once you stand still
func _fp_ui(on: bool, dt: float) -> void:
	if on:
		if not _fp_ui_off:
			_fp_ui_off = true
			beacon.visible = false
		if hud.play_ui.visible:                  # (kept away: other things put it back as they finish)
			hud.play_ui.visible = false
		var calm: bool = _look_idle > 0.3 and not _fp_moving and not paused and not menu.visible and not map_open \
			and dlg == null and (phase == "play" or phase == "free") and not Input.is_action_pressed("handbrake")
		_fp_still = (_fp_still + dt) if calm else 0.0
		hud.fp_hint(_fp_still >= FP_HINT_SECS, Loc.t("fp_salir"))
		return
	_fp_still = 0.0
	hud.fp_hint(false)
	if _fp_ui_off:
		_fp_ui_off = false
		if not hud_hidden:
			if phase in ["play", "free", "talking", "boxing"]:
				hud.play_ui.visible = true
			beacon.visible = track_pick == "auto" and target != null and _raw_beacon

## your body drawn only in its shadow (through your own eyes), or back as it was
func _fp_body(hide: bool) -> void:
	if hide == _fp_hidden or player == null:
		return
	_fp_hidden = hide
	_fp_shadow_only(player.vis, hide)

func _fp_shadow_only(n: Node, on: bool) -> void:
	for c in n.get_children():
		if c is GeometryInstance3D:
			if on:
				c.set_meta("fp_cs", c.cast_shadow)
				if c.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				else:
					c.visible = false
					c.set_meta("fp_hid", true)
			else:
				if c.has_meta("fp_cs"):
					c.cast_shadow = c.get_meta("fp_cs")
					c.remove_meta("fp_cs")
				if c.has_meta("fp_hid"):
					c.visible = true
					c.remove_meta("fp_hid")
		_fp_shadow_only(c, on)

func cycle_car_cam() -> void:
	set_car_cam((car_cam + 1) % 3, true)

func set_car_cam(mode: int, notify := false) -> void:
	car_cam = posmod(mode, 3)
	_fp_yaw = 0.0
	_fp_pitch = 0.0
	_cine_ready = false
	_cine_t = 0.0
	_cine_blocked_t = 0.0
	if in_car != null:
		in_car.set_driver_head_visible(car_cam != 1 or air_cine)
	cam.near = 0.05 if (car_cam == 1 and in_car != null and not air_cine) else 0.3
	if notify:
		Sfx.beep(720.0 + car_cam * 120.0, 0.04, 1, -18.0)
		if not hud_hidden:
			hud.toast(Loc.t("cam_mode_%d" % car_cam), 2.0)

func _stop_air_cine(instant := false) -> void:
	air_cine = false
	_air_land_t = 0.0
	if instant:
		Engine.time_scale = 1.0
		if cam != null:
			cam.fov = float(Settings.data.get("fov", 55.0))
	if in_car != null and is_instance_valid(in_car):
		in_car.set_driver_head_visible(car_cam != 1)
		if cam != null:
			cam.near = 0.05 if car_cam == 1 else 0.3

func _update_air_cine(real_dt: float) -> void:
	var can_air: bool = in_car != null and not indoors and not paused and not menu.visible and not map_open \
		and mending == null and dlg == null and not cine_lock and cam_fixed == null and (phase == "play" or phase == "free")
	if not can_air:
		if air_cine or Engine.time_scale < 0.999:
			_stop_air_cine(true)
		return
	var c = in_car
	var ground_y: float = MapData.foot(c.p)
	var air_h: float = c.global_position.y - ground_y
	var launched: bool = c.airborne() and not c.flipped() and (
		(c._ramp_cool > 0.0 and c.air_time >= 0.12 and air_h >= 0.65) or
		(c.air_time >= 0.22 and air_h >= 1.15 and (c.vel.length() >= 7.0 or c.linear_velocity.y > 1.8)))
	if not air_cine:
		if launched:
			air_cine = true
			_air_land_t = 0.0
			_air_side = -_air_side
			_air_cine_pos = _pick_air_cine_spot(c)
			c.set_driver_head_visible(true)
			cam.near = 0.3
	else:
		if not c.airborne() or c.vel.length() < 2.0:
			_air_land_t += real_dt
			if _air_land_t >= 0.22 or c.vel.length() < 1.5:
				air_cine = false
				c.set_driver_head_visible(car_cam != 1)
				cam.near = 0.05 if car_cam == 1 else 0.3
		else:
			_air_land_t = 0.0
			if _air_cine_pos.distance_to(c.global_position) > 36.0:
				_air_cine_pos = _pick_air_cine_spot(c)
	var want_scale: float = AIR_SLOW_SCALE if air_cine else 1.0
	if absf(Engine.time_scale - want_scale) > 0.002:
		Engine.time_scale = move_toward(Engine.time_scale, want_scale, real_dt * (3.5 if air_cine else 4.8))
	else:
		Engine.time_scale = want_scale
	var base_fov: float = float(Settings.data.get("fov", 55.0))
	var want_fov: float = base_fov - 8.0 if air_cine else (_talk_fov if _talk_fov > 0.0 else base_fov)
	if absf(cam.fov - want_fov) > 0.05:
		cam.fov = lerpf(cam.fov, want_fov, 1.0 - exp(-6.0 * real_dt))
	else:
		cam.fov = want_fov

func _cam_spot_clear(from: Vector3, to: Vector3) -> Vector3:
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))
	if hit.is_empty():
		return to
	var dist := from.distance_to(to)
	if dist < 0.1:
		return to
	var frac := clampf((from.distance_to(hit["position"]) - 0.8) / dist, 0.22, 1.0)
	return from.lerp(to, frac)

## A scene's camera that glides from about `want_a` to about `want_b` looking at `at`, with no house between it and what
## it shows (the user, 21 Nov 2026: "La cámara de la Chiki cuando te enseña los grafitis y la de Alberto cuando enseña el
## pueblo muchas veces acaba clippeada entre edificios y no se ve el objetivo"). The two places are tried as they are,
## then turned round `at` a little either way, and a little higher; each end is pulled in short of the first wall
## between it and `at`. The first pair, in that order, that keeps at least `keep` of the distance at both ends and has
## nothing across the glide is the one: straight on from closer beats from the side further off, which in a narrow
## street looked along the wall and hardly showed the painting on it. If none does, the pair that stands furthest out.
## Each place keeps its height over its own ground. [from_a, from_b]
func scene_shot(at: Vector3, want_a: Vector3, want_b: Vector3, keep := 0.45) -> Array:
	var space := get_world_3d().direct_space_state
	var best: Array = [want_a, want_b]
	var best_m := -1.0
	for pass_keep in [keep, keep * 0.6]:         # (a second pass a little closer, higher up, before settling for the furthest)
		for turn in ([0.0, 0.4, -0.4, 0.8, -0.8] if pass_keep == keep else [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2]):      # (side-on only as a last resort)
			for lift in ([0.0, 3.0] if pass_keep == keep else [0.0, 3.0, 6.0]):
				var a := _shot_turned(at, want_a, turn, lift)
				var b := _shot_turned(at, want_b, turn, lift)
				var fa := _shot_clear(space, at, a)
				var fb := _shot_clear(space, at, b)
				var a2 := _shot_room(space, at.lerp(a, fa), at)
				var b2 := _shot_room(space, at.lerp(b, fb), at)
				var glide := _shot_open(space, a2, b2)
				if fa >= pass_keep and fb >= pass_keep and glide:
					return [a2, b2]
				if not glide:
					b2 = a2.lerp(at, 0.12)               # (the glide would cross a corner: a slow push in instead)
				var m := minf(at.distance_to(a2), at.distance_to(b2))
				if m > best_m + 0.5:
					best_m = m
					best = [a2, b2]
	return best

func _shot_turned(at: Vector3, want: Vector3, turn: float, lift: float) -> Vector3:
	var flat := Vector2(want.x - at.x, want.z - at.z).rotated(turn)
	var p := Vector2(at.x, at.z) + flat
	return Vector3(p.x, MapData.height(p) + (want.y - MapData.height(Vector2(want.x, want.z))) + lift, p.y)

## how much of the way from `at` out to `to` is clear of houses and walls (1 = all of it; short of a wall, 0.6 m off it)
func _shot_clear(space: PhysicsDirectSpaceState3D, at: Vector3, to: Vector3) -> float:
	var d := at.distance_to(to)
	if d < 0.5:
		return 1.0
	var dir := (to - at) / d
	var start := at + dir * 0.4                  # (off the wall the thing shown is painted on)
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(start, to, 1))
	if hit.is_empty():                           # (and back the other way: a face turned only to the camera, a board, a
		hit = space.intersect_ray(PhysicsRayQueryParameters3D.create(to, start, 1))      # rail, is not hit from the wall's side)
	if hit.is_empty():
		return 1.0
	return clampf((at.distance_to(hit["position"]) - 0.6) / d, 0.0, 1.0)

## a camera place moved off a wall right beside it (in an alley, a wall filled half the picture), if from there it
## still sees `at`
func _shot_room(space: PhysicsDirectSpaceState3D, p: Vector3, at: Vector3) -> Vector3:
	var look := Vector2(at.x - p.x, at.z - p.z)
	if look.length() < 0.5:
		return p
	var right := Vector2(-look.y, look.x).normalized()
	var q := p
	for side in [1.0, -1.0]:
		var to: Vector3 = q + Vector3(right.x, 0.0, right.y) * float(side) * 1.8
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(q, to, 1))
		if not hit.is_empty():
			q -= Vector3(right.x, 0.0, right.y) * float(side) * (1.8 - q.distance_to(hit["position"]))
	if q != p and _shot_clear(space, at, q) < 1.0:
		return p
	return q

## nothing between two camera places, looked at both ways (a ray that starts inside a house does not see its walls)
func _shot_open(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> bool:
	if a.distance_to(b) < 0.05:
		return true
	return space.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)).is_empty() \
		and space.intersect_ray(PhysicsRayQueryParameters3D.create(b, a, 1)).is_empty()

func _pick_air_cine_spot(c) -> Vector3:
	var dir2: Vector2 = c.vel.normalized() if c.vel.length() > 1.5 else Vector2(sin(c.h), cos(c.h))
	var right2 := Vector2(-dir2.y, dir2.x) * _air_side
	var focus: Vector3 = c.global_position + Vector3(0.0, 0.9, 0.0)
	for mult in [1.0, -1.0]:
		var cand2: Vector2 = c.p + dir2 * 11.5 + right2 * (7.5 * mult)
		var gy: float = MapData.height(cand2)
		var cand := Vector3(cand2.x, maxf(gy + 1.5, c.global_position.y - 0.4), cand2.y)
		var cleared := _cam_spot_clear(focus, cand)
		if cleared.distance_to(focus) >= 4.5:
			cleared.y = maxf(cleared.y, MapData.height(Vector2(cleared.x, cleared.z)) + 0.8)
			return cleared
	var fallback: Vector3 = c.global_position - Vector3(dir2.x * 9.0, -2.2, dir2.y * 9.0)
	fallback.y = maxf(fallback.y, MapData.height(Vector2(fallback.x, fallback.z)) + 1.0)
	return fallback

func _pick_cine_spot(c) -> Vector3:
	var spd: float = c.vel.length()
	var dir2: Vector2 = c.vel.normalized() if spd > 2.0 else Vector2(sin(c.h), cos(c.h))
	var right2 := Vector2(-dir2.y, dir2.x)
	var focus: Vector3 = c.global_position + Vector3(0.0, 1.1, 0.0)
	var lead: float = clampf(spd * 1.45, 11.0, 26.0)
	# Strategic GTA-style roadside/corner/low/high camera angles
	var presets: Array = [
		[lead, 5.4, 2.0],               # roadside ahead-right: car rockets past
		[lead * 0.92, -5.4, 2.2],       # roadside ahead-left
		[lead * 0.85, 8.2, 7.2],        # high sweeping street corner
		[lead * 0.68, -4.2, 0.95],      # dramatic low-angle kerbside
	]
	for tries in range(presets.size()):
		var p_idx: int = (_cine_style + tries) % presets.size()
		var pr: Array = presets[p_idx]
		var cand2: Vector2 = c.p + dir2 * float(pr[0]) + right2 * float(pr[1])
		var gy: float = MapData.height(cand2)
		var cand := Vector3(cand2.x, gy + float(pr[2]), cand2.y)
		var cleared := _cam_spot_clear(focus, cand)
		if cleared.distance_to(focus) >= 4.2:
			cleared.y = maxf(cleared.y, MapData.height(Vector2(cleared.x, cleared.z)) + 0.65)
			_cine_style = (p_idx + 1) % presets.size()
			return cleared
	_cine_style = (_cine_style + 1) % presets.size()
	var fb2: Vector2 = c.p - dir2 * 10.5 + right2 * 4.5
	return Vector3(fb2.x, MapData.height(fb2) + 3.2, fb2.y)

func _update_camera(dt: float, pp: Vector2, speed: float, _cl: float) -> void:
	_fp_drawn = false
	view_fixed = cam_fixed != null
	if cam_fixed != null:                        # standing outside, watching the shutter
		cam.near = 0.3
		cam_pos = cam_pos.lerp(cam_fixed[0], 1.0 - exp(-3.5 * dt))
		cam_look = cam_look.lerp(cam_fixed[1], 1.0 - exp(-6.0 * dt))
		cam.position = cam_pos
		if cam.position.distance_to(cam_look) > 0.1:
			cam.look_at(cam_look)
		_clear_lens(true)
		return
	if motin.fighting():                         # the riot: close in over your right shoulder
		cam.near = 0.3
		var mf := Vector2(sin(cam_yaw), cos(cam_yaw))
		var hand_side := Vector2(mf.y, -mf.x)
		var over: Vector2 = pp - mf * 3.8 + hand_side * 1.35
		var my := _feet_y()
		var pivot := Vector3(pp.x, my + 1.6, pp.y)
		var arm := pp - over
		var room := _clear_to(pp, atan2(arm.x, arm.y), arm.length(), 2.55)
		var desired := pivot.lerp(Vector3(over.x, my + 2.55, over.y), room)
		var candidate := cam_pos.lerp(desired, 1.0 - exp(-9.0 * dt))
		var behind := pp - Vector2(candidate.x, candidate.z)
		var clear := _clear_to(pp, atan2(behind.x, behind.y), behind.length(), candidate.y - my)
		cam_pos = pivot.lerp(candidate, clear)
		cam_look = cam_look.lerp(Vector3(pp.x + mf.x * 3.5, my + 1.25, pp.y + mf.y * 3.5), 1.0 - exp(-12.0 * dt))
		shake = maxf(0.0, shake - dt * 2.2)
		cam.position = cam_pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * shake
		cam.look_at(cam_look)
		_clear_lens(true, false)
		motin.face_bars(cam)
		return
	_clear_lens(false)
	# Inside anywhere enclosed (a set of its own -- the V.I.P., the Recress, the Papelería Rocas -- or Kebab Luis's
	# house): a fixed camera, high in a corner and at an angle, closer when you talk to somebody (entradas.gd; the user,
	# 16 November 2026: better than seeing through your own eyes, which it was from 13 November: the whole place is in
	# sight). `first_person` stays false.
	if first_person:
		first_person = false
		player.vis.visible = true
	if entradas.camera(dt, pp):
		view_fixed = true
		cam.near = 0.3
		shake = maxf(0.0, shake - dt * 2.2)
		comida.tilt(cam)
		return
	if _talk_camera():
		return
	if _car_idle_on and standby_on:              # standing by (in a car or on foot): shots of you from round about
		_idle_camera(dt, pp)
		return
	# --- Stunt-jump airborne slow-motion cinematic camera ---
	if in_car != null and air_cine:
		cam.near = 0.3
		var car_focus: Vector3 = in_car.global_position + Vector3(0.0, 0.75, 0.0)
		var drift: Vector3 = Vector3(in_car.linear_velocity.x, 0.0, in_car.linear_velocity.z) * (dt * 0.14)
		_air_cine_pos += drift
		_air_cine_pos.y = maxf(_air_cine_pos.y, MapData.height(Vector2(_air_cine_pos.x, _air_cine_pos.z)) + 0.85)
		cam_pos = _air_cine_pos
		cam_look = cam_look.lerp(car_focus, 1.0 - exp(-14.0 * dt)) if cam_look.distance_to(car_focus) < 30.0 else car_focus
		shake = maxf(0.0, shake - dt * 2.2)
		cam.position = cam_pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (shake * 0.4)
		if cam.position.distance_to(cam_look) > 0.1:
			cam.look_at(cam_look)
		comida.tilt(cam)
		return
	# --- Driving Mode 1: First-person POV (inside car, driver's head hidden, view from above shoulders) ---
	if in_car != null and car_cam == 1:
		cam.near = 0.05
		in_car.set_driver_head_visible(false)
		if _look_idle > 1.4:
			var rec := 1.0 - exp(-4.5 * dt)
			_fp_yaw = lerpf(_fp_yaw, 0.0, rec)
			_fp_pitch = lerpf(_fp_pitch, 0.0, rec)
		var pov: Transform3D = in_car.driver_pov()
		var look_b := Basis(Vector3.UP, _fp_yaw) * Basis(Vector3.RIGHT, _fp_pitch)
		var fp_b := (pov.basis * look_b).orthonormalized()
		shake = maxf(0.0, shake - dt * 2.2)
		var jitter := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (shake * 0.09)
		cam.global_transform = Transform3D(fp_b, pov.origin + jitter)
		cam_pos = pov.origin
		cam_look = pov.origin - fp_b.z * 8.0
		comida.tilt(cam)
		return
	# --- Driving Mode 2: GTA-style strategic cinematic camera ---
	if in_car != null and car_cam == 2:
		cam.near = 0.3
		in_car.set_driver_head_visible(true)
		var car_3d: Vector3 = in_car.global_position + Vector3(0.0, 0.95, 0.0)
		_cine_t += dt
		if _cine_ready:
			var los := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(_cine_pos, car_3d, 1))
			_cine_blocked_t = (_cine_blocked_t + dt) if not los.is_empty() else 0.0
		if not _cine_ready or _cine_pos.distance_to(car_3d) > CINE_MAX_DIST or _cine_t >= CINE_MIN_TIME or _cine_blocked_t > 0.4:
			_cine_pos = _pick_cine_spot(in_car)
			_cine_ready = true
			_cine_t = 0.0
			_cine_blocked_t = 0.0
			cam_pos = _cine_pos
			cam_look = car_3d
		else:
			cam_pos = _cine_pos
			var vel_lead: Vector3 = Vector3(in_car.linear_velocity.x, 0.0, in_car.linear_velocity.z) * 0.14
			cam_look = cam_look.lerp(car_3d + vel_lead, 1.0 - exp(-10.0 * dt))
		shake = maxf(0.0, shake - dt * 2.2)
		cam.position = cam_pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (shake * 0.25)
		if cam.position.distance_to(cam_look) > 0.1:
			cam.look_at(cam_look)
		comida.tilt(cam)
		return
	# --- On foot through your own eyes (foot_cam 1) ---
	if foot_fp():
		_fp_drawn = true
		cam.near = 0.05
		var head: Vector3 = player.vis.global_transform * Vector3(0.0, 1.42, 0.0)      # (the head at rest: the sway is ours, below)
		var fwd := Vector3(sin(cam_yaw), 0.0, cos(cam_yaw))
		var eye: Vector3 = head + fwd * 0.14       # (the eyes, a little before the middle of the head)
		_fp_eye_y = eye.y if absf(_fp_eye_y - eye.y) > 0.8 else lerpf(_fp_eye_y, eye.y, 1.0 - exp(-16.0 * dt))      # (kerbs and steps, softened)
		eye.y = _fp_eye_y
		var walking: bool = _fp_moving and speed > 0.5 and player._hop <= 0.0 and player._drop <= 0.0     # (not in the air; is_on_floor never says yes here: walk() puts the feet down itself)
		_fp_sway = lerpf(_fp_sway, 1.0 if walking else 0.0, 1.0 - exp(-(7.0 if walking else 4.0) * dt))
		if walking:
			_fp_step = fmod(_fp_step + dt * speed * 1.2, TAU * 64.0)
		elif _fp_sway < 0.02:
			_fp_step = 0.0
		var amp: float = _fp_sway * clampf(speed / 5.2, 0.6, 1.45) if walking else _fp_sway
		var side := Vector3(fwd.z, 0.0, -fwd.x)
		eye += Vector3.UP * (-absf(sin(_fp_step)) * 0.06 + 0.03) * amp + side * sin(_fp_step) * 0.026 * amp
		var b := (Basis(Vector3.UP, cam_yaw + PI) * Basis(Vector3.RIGHT, _fp_pitch + sin(_fp_step * 2.0) * 0.006 * amp)
			* Basis(Vector3.FORWARD, sin(_fp_step) * 0.014 * amp)).orthonormalized()
		shake = maxf(0.0, shake - dt * 2.2)
		cam.global_transform = Transform3D(b, eye + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * (shake * 0.08))
		cam_pos = eye
		cam_look = eye - b.z * 8.0
		comida.tilt(cam)
		return
	# --- Default Mode 0: Third-person orbit camera ---
	cam.near = 0.3
	var cam_car = in_car if in_car != null else (coop_mgr.riding_as_passenger if (coop and coop_mgr != null and coop_mgr.riding_as_passenger != null and is_instance_valid(coop_mgr.riding_as_passenger)) else null)
	if in_car != null:
		in_car.set_driver_head_visible(true)
	var dist := ((10.5 + speed * 0.12) if cam_car != null else (4.4 if indoors else 7.5)) * cam_zoom
	var flat := dist * cos(cam_pitch)
	var height := maxf(0.45, 1.6 + dist * sin(cam_pitch))
	# if a building is in the way, slide in along the same line rather than jumping somewhere else
	var clear := _clear_to(pp, cam_yaw, flat, height)
	pull += (maxf(0.12, clear) - pull) * (1.0 - exp(-8.0 * dt))
	var gy := _feet_y()
	var want := Vector3(pp.x - sin(cam_yaw) * flat * pull, gy + 1.6 + (height - 1.6) * pull, pp.y - cos(cam_yaw) * flat * pull)
	if not indoors:                              # never under the hill behind you
		want.y = maxf(want.y, MapData.height(Vector2(want.x, want.z)) + 0.5)
	cam_pos = cam_pos.lerp(want, 1.0 - exp(-(9.0 if cam_car != null else 7.0) * dt))
	cam_look = cam_look.lerp(Vector3(pp.x, gy + 1.6, pp.y), 1.0 - exp(-14.0 * dt))
	shake = maxf(0.0, shake - dt * 2.2)
	cam.position = cam_pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * shake
	if cam.position.distance_to(cam_look) > 0.1:
		cam.look_at(cam_look)
	comida.tilt(cam)
