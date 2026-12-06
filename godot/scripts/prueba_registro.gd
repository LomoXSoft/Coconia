extends RefCounted
## The self-test's mode `registro` (selftest.gd hooks it in): the missions' register (data/misiones.json, registro.gd)
## against the real game. tools/misiones.py checks the file against the scripts' text; this checks the objects: every
## "fn:" it names is there and answers, every entry says where it stands without an error, and the Agenda's story
## page follows the story along the way, the stretch after the bridge included (herencia, the Vizum, Koke...).

var T          # the self-test
var g          # the game

func run(test) -> void:
	T = test
	g = T.g
	var R = g.registro()
	var all: Array = R.todas()
	T._check(all.size() >= 30 and R.una("koke").get("tipo", "") == "historia", "the register is read: %d entries, Koke's run in the story" % all.size())
	# every fn: of a condition: the member is there and has the method
	var missing: Array = []
	for f in R.funciones():
		var o = g.get(String(f[1]))
		if o == null or not o.has_method(String(f[2])):
			missing.append("%s: %s.%s" % f)
	T._check(missing.is_empty(), "every fn: the register names is a real method of a real member of the game %s" % ("" if missing.is_empty() else str(missing)))
	# every entry, fresh: where it stands and its Agenda line, without an error
	var states := {}
	for m in all:
		states[m["id"]] = R.estado(m)
		if String(m["tipo"]) in ["encargo", "trabajo", "fondo"]:
			R.linea(m)
	T._check(states.get("aceite", "x") in ["ahora", ""] and states.get("koke", "x") == "" and states.get("herencia", "x") == "" and states.get("eco", "x") == "",
		"a new game: the first mission is the only one of the story under way, the rest not come to you yet (%s)" % str(states))
	# the story page along the story, with the stats as each step leaves them
	var si_was: int = g.si
	var keep := {}
	for k in ["puente", "puente_h", "curro", "koke_done_h", "xandro_intro", "eco_called", "vizum", "koke", "koke_ok", "xandro_called", "xandro_won", "eco_seen", "eco_done"]:
		keep[k] = g.stats.get(k)
	var had_casa: bool = g.stats.has("casa")
	var casa_was = g.fondo_casa.data().duplicate() if g.fondo_casa != null else {}
	g.si = g.Missions.index_of("tbc")
	var seen: Array = []
	seen.append(_story())
	g.fondo_casa.data()["st"] = "paca"                 # (Tía Paca has rung about the house)
	seen.append(_story())
	g.stats["curro"] = true
	seen.append(_story())
	g.fondo_casa.data()["st"] = "deuda"                # (the debt told: the leaf is not Tía Paca's any more)
	var sheets: Array = [_sheet()]                     # the day's sheet, waiting for Josefa's call
	g.stats["vizum"] = int(g.day_n)
	seen.append(_story())
	g.stats["koke"] = int(g.day_n)
	seen.append(_story())
	g.stats["koke_ok"] = true
	seen.append(_story())
	sheets.append(_sheet())                            # ...waiting for Xandro's
	g.stats["xandro_won"] = true
	g.stats["eco_done"] = true
	sheets.append(_sheet())                            # the story all done
	var now: String = Loc.t("log_now")
	var done: String = Loc.t("log_done")
	var herencia: String = Loc.t("reg_herencia")
	var vizum: String = Loc.t("reg_vizum")
	var koke: String = Loc.t("koke_story_title")
	T._check(_has(seen[0], Loc.t("d1_m2"), done) and _unseen(seen[0], herencia) and _unseen(seen[0], koke),
		"the bridge done: it says so, and what comes after is still ??? (%s)" % str(seen[0]))
	T._check(_has(seen[1], herencia, now) and _unseen(seen[1], vizum), "Tía Paca has rung about the house: «%s» under way, the Vizum still ???" % herencia)
	T._check(_has(seen[2], herencia, done) and _has(seen[2], vizum, now) and _unseen(seen[2], koke), "the debt told and how to earn: that done, Josefa's Vizum next")
	T._check(_has(seen[3], vizum, done) and _unseen(seen[3], koke), "the Vizum done: Koke not yet (he rings an hour later)")
	T._check(_has(seen[4], koke, now), "Koke has rung: his run under way on the story page")
	T._check(_has(seen[5], koke, done) and _unseen(seen[5], Loc.t("eco_title")), "Koke's run passed: done, and El Ecoletas still ??? behind Xandro")
	var espera: String = Loc.t("obj_espera")
	T._check(sheets[0] == espera and sheets[1] == espera and sheets[2] == Loc.t("obj_free"),
		"the day's sheet after the bridge: «estate al teléfono» while a call of the story is to come, the town at large once it is all done (%s)" % str(sheets))
	# the arrows and the map: marcas.gd asks the scripts in the register's order, El Cuartos after the Recress (never the arrow's own)
	var order: Array = g.RegistroS.marcadores()
	T._check(order == ["game", "sabotaje", "recress", "apuestas", "ajedrez", "tomasa", "pili", "pintadas", "koke", "xandro", "eco", "javi", "trabajos", "fondo_casa"],
		"marcas.gd's order comes from the register: Josefa's errands and the ham, Don Luis, then as it was by hand (%s)" % str(order))
	var who: Array = g.marcas.givers()
	T._check(who.all(func(n): return n != null and is_instance_valid(n)), "marcas.gd's givers() through the register: %d with something for you, none gone" % who.size())
	# the errands' page: Josefa's line done, the Thursday ham with its count (no other mode reads these two)
	var menu_was = g.stats.get("menu_done")
	var ham_was = [g.stats.get("ham_seen"), g.stats.get("ham_done")]
	g.stats["menu_done"] = true
	g.stats["ham_seen"] = true
	g.stats["ham_done"] = 2
	var side_lines: Array = g._agenda_page("log_side")["items"].map(func(it): return String(it.get("text", "")))
	T._check(_has(side_lines, Loc.t("josefa_menu_title"), done) and _has(side_lines, Loc.t("ham_title"), Loc.t("log_ham") % 2),
		"the errands' page: Josefa's menu done, the ham «%s» (%s)" % [Loc.t("log_ham") % 2, str(side_lines)])
	for pair in [["menu_done", menu_was], ["ham_seen", ham_was[0]], ["ham_done", ham_was[1]]]:
		if pair[1] == null:
			g.stats.erase(pair[0])
		else:
			g.stats[pair[0]] = pair[1]
	# the other pages draw, whatever the state
	for page in ["log_side", "log_bg"]:
		var items: Array = g._agenda_page(page)["items"]
		T._check(items.size() >= 2, "the Agenda's page %s draws from the register (%d lines)" % [page, items.size()])
	# as it was
	g.si = si_was
	for k in keep:
		if keep[k] == null:
			g.stats.erase(k)
		else:
			g.stats[k] = keep[k]
	if g.fondo_casa != null:
		var d: Dictionary = g.fondo_casa.data()
		d.clear()
		d.merge(casa_was)
		if not had_casa:
			g.stats.erase("casa")             # (no {"st": ""} left behind: with puente_h, Tía Paca would ring in the next checks)
	g.leaf_refresh()

## what the day's sheet says, drawn afresh
func _sheet() -> String:
	g._show_step()
	return String(g.hud.obj_text.text)

## the story page's lines, as text
func _story() -> Array:
	var out: Array = []
	for it in g._agenda_page("log")["items"]:
		out.append(String(it.get("text", "")))
	return out

func _has(lines: Array, title: String, state: String) -> bool:
	return lines.has("%s  ·  %s" % [title, state])

func _unseen(lines: Array, title: String) -> bool:
	return not lines.any(func(l): return String(l).begins_with(title + "  ·"))
