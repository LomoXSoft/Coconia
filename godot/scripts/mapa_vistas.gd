extends RefCounted
## The big map's two views (the user, 30 Nov 2026: "Deberíamos añadir otra pestaña al mapa que se pueda cambiar con
## gatillos, la vista normal que es la que tenemos, la de personajes que tienen misiones/encargos/minijuegos. Y la vista
## vecinal, que incluya a todos los NPCs únicos (Dolores, Vasile, Tomasa, Pochi, Foski...)", and then: the one we had
## already is the missions/errands/minigames one):
##   0 Misiones: as it was (the missions to track, who has one for you now, the shops, the cars...).
##   1 Vecinos: every neighbour with a name who is out in the town (not those put away), the goat left out; whoever has
##     something for you right now with a green arrow over the face.
## Changed with the pad's triggers (LT / RT), Z / X or ← / → on the keyboard, or a click or a tap on their tabs (game.gd
## set_map_view). In Vecinos the town is drawn bare (no shops, cars or Pitufos) under their faces, and the list on the
## left is theirs: picked, or their face clicked, the arrow takes you to them ("npc:<id>", game.gd _guide_target).

const VIEWS := 2
const NOT_NEIGHBOURS := ["goat"]
const PHOTOS_A_GO := 3          # new photos asked for at a time (a SubViewport each: marcas.gd photo), not 48 at once

var G

func setup(game) -> void:
	G = game

## who shows in a view, by name
func people(view: int) -> Array:
	var out: Array = []
	if view != 1:
		return out
	for id in G.named:
		if id in NOT_NEIGHBOURS:
			continue
		var n = G.named[id]
		if n != null and is_instance_valid(n) and not bool(n.away):
			out.append(n)
	# (those you have not met, after the rest and in no telling order: not by their names -- comunidad.gd)
	out.sort_custom(func(a, b):
		var ka: bool = not shaded(a)
		var kb: bool = not shaded(b)
		if ka != kb:
			return ka
		if not ka:
			return String(a.id).hash() < String(b.id).hash()
		return String(a.shown_name()).naturalnocasecmp_to(String(b.shown_name())) < 0)
	return out

## the name shown for them: "???" until you have talked to them (the user, 30 Nov 2026: "Sale una silueta"); everybody
## with a name, not only the Agenda's own (the user, 30 Nov 2026: "en el selector del mapa de vecinos salen la de la
## copistería, la de la taquilla y la Pescadera con su foto aunque no las conozco todavía"). Talking to any of them in
## person meets them (comunidad.gd said / talked / talk_over), the same as the Agenda's.
func shaded(n) -> bool:
	return not G.comunidad.met(String(n.id))

func label(n) -> String:
	return "???" if shaded(n) else String(n.shown_name())

## where they are on the town's plan (inside a shop's set, far off the plan, at its door: as marcas.gd does)
func where(n) -> Vector2:
	if String(n.id) == "vip" and G.get("vip") != null:
		return G.vip.door_out
	return G._reach(n.p)

func now_for_you(n) -> bool:
	return G.marcas != null and n in G.marcas._list

## the faces on the big map: [where, photo (or null while it is taken), id, something for you now, name, not met yet
## (drawn as a black shape: minimap.gd)]
func marks(view: int) -> Array:
	var out: Array = []
	var budget := PHOTOS_A_GO
	for n in people(view):
		var tex = null
		if G.marcas != null:
			tex = G.marcas.photos.get(String(n.id))
			if tex == null and budget > 0 and not G.marcas._making.has(String(n.id)):
				budget -= 1
				tex = G.marcas.photo(n)
		out.append([where(n), tex, String(n.id), now_for_you(n), label(n), shaded(n)])
	return out

## the list on the left of the big map in Vecinos: none, then each of them
func rows(view: int) -> Array:
	var out: Array = [{"id": "none", "label": Loc.t("map_track_none"), "p": null}]
	for n in people(view):
		out.append({"id": "npc:" + String(n.id), "label": label(n), "p": where(n)})
	return out
