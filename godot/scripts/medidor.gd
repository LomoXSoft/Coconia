extends Node
## The meter (Gráficos → Avanzados → Medidor, 30 Nov 2026): what a frame costs, in a corner, for whoever plays on a
## phone that cannot keep up -- the user's Realme at 8 to 12 frames driving, frozen for seconds. Twice a second:
##   the frames, the physics ticks a second and how many of them each frame had to run (at the cap, the game slows down),
##   one tick's milliseconds, the drawing's on the processor and on the graphics card, the draw calls,
##   and the three parts of the game's tick that took longest (game.gd _mark).
## Only while it is on does the drawing get timed (RenderingServer's measuring) and the tick's parts get added up
## (G.prof_sum: the hitch log, tirones.gd, keeps G.prof for itself).

var G                                            # game.gd
var label: Label
var _t := 0.0
var _frames := 0
var _ticks0 := 0
var _phys := 0.0
var _tick0 := 0
var _cpu := 0.0
var _gpu := 0.0
var _on := false

func _ready() -> void:
	label = Label.new()
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(0.75, 1.0, 0.7))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 5)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.set_anchors_preset(Control.PRESET_TOP_RIGHT)      # (on the right, below the money: the calendar leaf is on the left)
	label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	label.offset_right = -12.0
	label.offset_top = 150.0
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.0, 0.0, 0.0, 0.5)
	back.set_corner_radius_all(6)
	back.content_margin_left = 8; back.content_margin_right = 8; back.content_margin_top = 4; back.content_margin_bottom = 4
	label.add_theme_stylebox_override("normal", back)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.visible = false
	G.hud.root.add_child(label)
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(dt: float) -> void:
	var want: bool = bool(Settings.data.get("medidor", false)) and not G.hud_hidden
	if want != _on:
		_on = want
		label.visible = want
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), want)
		G.prof_sum = {} if want else null       # (its own record: the hitch log, tirones.gd, has G.prof)
		if want:
			_restart()
	if not _on:
		return
	var vp := get_viewport().get_viewport_rid()
	_frames += 1
	_phys = maxf(_phys, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)      # (the engine's: the worst tick of the last second)
	_cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
	_gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
	_t += dt
	if _t < 0.5:
		return
	var n := float(maxi(1, _frames))
	var ticks: float = float(Engine.get_physics_frames() - _ticks0) / n
	var parts := []
	var nt := float(maxi(1, Engine.get_physics_frames() - _ticks0))
	if G.prof_sum is Dictionary:                 # (milliseconds a tick, on average)
		var sums: Dictionary = G.prof_sum
		var ks: Array = sums.keys()
		ks.sort_custom(func(a, b): return float(sums[a]) > float(sums[b]))
		for k in ks.slice(0, 3):
			parts.append("%s %.1f" % [k, float(sums[k]) / nt])
		G.prof_sum = {}
	var cap: bool = ticks >= float(Engine.max_physics_steps_per_frame) - 0.05
	var game_ms: float = float(G.tick_us - _tick0) / 1000.0 / nt       # (game.gd's whole tick, on average)
	var en: bool = Loc.base() == "en"
	var fmt: String = ("%d FPS · physics %d/s · %.1f ticks a frame%s\ngame %.1f ms a tick (worst %.1f) · drawing %.1f ms · GPU %.1f ms · %d draw calls\n%s" if en
		else "%d FPS · física %d/s · %.1f pasos por fotograma%s\njuego %.1f ms por paso (peor %.1f) · dibujo %.1f ms · gráfica %.1f ms · %d llamadas\n%s")
	label.text = (fmt % [
		roundi(_frames / _t), Engine.physics_ticks_per_second, ticks, (" (at the cap)" if en else " (al tope)") if cap else "",
		game_ms, _phys, _cpu / n, _gpu / n, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		", ".join(parts)]).strip_edges()      # (no third line when no part of the tick was timed: a menu, a scene)
	_restart()

func _restart() -> void:
	_t = 0.0
	_frames = 0
	_phys = 0.0
	_cpu = 0.0
	_gpu = 0.0
	_ticks0 = Engine.get_physics_frames()
	_tick0 = G.tick_us
