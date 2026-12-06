extends RefCounted
## The story as data. STEPS is the chain of main missions, played in order; the clock and the day of the week
## run on their own (see game.gd), so a mission starts whenever you get to it.
##
## step keys:
##   id        a name for the step (the code and the tests refer to steps by id, never by number)
##   type      "talk" (speak to npc) | "goto" (reach place) | "deliver" (reach place before `time` runs out, carrying
##             bottles) | "call" (your phone rings; answering plays `lines` from `npc`) | "sleep" (bed: the game jumps
##             to the next morning) | "tbc" (what follows is not built yet: a "to be continued" screen, then free roam)
##             | "unlock" (walk up to the old bridge and spend `cost` Puntos Cívicos on it: game.gd, _unlock_bridge)
##             | "sign" (collect `need` signatures from neighbours before the light changes; `refusals` of the people
##             you ask before the last one say no, whoever they are: see game.gd, _ask_signature)
##   card      Loc key of a title card: the step is the start of a mission (and a save point)
##   log       false keeps a carded step out of the mission log (interludes such as going home)
##   obj       Loc key for the objective text
##   npc/lines who speaks (and what) when the step completes — or, for "talk", who you must talk to
##   then      name of a method on game.gd to run when the step's dialogue ends, instead of simply moving on
##             (that method is responsible for calling _complete_step when the step is really over)
##   inside    (goto) the place is a shop: you arrive by walking in through its door
##   gate      true while the cooperative's gate should stand open
##   passenger npc who rides along during the step and gets out at the destination
##   toast     Loc key shown when the step completes
##   done      true if completing this step finishes a mission
##   pay       euros earned when a mission step completes (deliveries also pay 5 € per bottle)
##   thanks    id of the neighbour the mission was for: finishing this step earns their trust (+10)
##   days      (talk) days of the week on which it can be done, 0 = Monday … 6 = Sunday
##   hours     (talk) [from, to]: the hours of the day between which it can be done
##   pc        Puntos Cívicos for finishing the mission (a "done" step), once Alberto has explained them: 5 unless this
##             says otherwise
##   cost      ("unlock") what it costs, in Puntos Cívicos, to unlock the thing the step is about (the old bridge)
##   heat      how much of every offence Los Pitufos count during this step. With a mission under way it is 0.5 unless
##             this says otherwise (game.gd, heat_scale)
##
## The first step of a mission (the one with the card) is an offer: after `lines` you are asked whether you take it --
## Accept / Turn down face to face, Yes / No if it comes by phone ("call"). See game.gd, _offer.
##
## Rule of thumb for writing more: two missions fill a day, three if the third one happens at night.

## Coconia has no story yet: the chain is its last step alone, the free roam ("tbc": nothing to do but the town).
## The engine that plays a chain is still in game.gd (begin_step and what follows), for when there is one to write.
const STEPS := [
	{"id": "tbc", "type": "tbc", "obj": "obj_free"},
]

## The kinds of mission there are (the user's scheme, 13 November 2026), and every one of them with who gives it, what
## it needs and where it stands: the register, data/misiones.json (registro.gd; since 2 Dec 2026 it takes over the
## tables of side lines and of the story after the chain that were here). Side errands pay 3 Puntos Cívicos, the
## story 5, a minigame 1 the first win of the day; jobs ("Trabajos", trabajos.gd) pay money only.

## The kinds of business you get to know, and who is in each so far
const BUSINESSES := {}

## minigames, unlocked as the story goes: {id: {title, unlock, levels: [{npc}]}}. None yet (their places are not built).
const MINIGAMES := {}

static func index_of(id: String) -> int:
	for i in range(STEPS.size()):
		if STEPS[i]["id"] == id:
			return i
	return -1

## the missions of the main chain, for the log: [{title: Loc key, first, last}]
static func main_missions() -> Array:
	var out: Array = []
	for i in range(STEPS.size()):
		var s: Dictionary = STEPS[i]
		if s["type"] == "tbc":                   # (what follows the chain is not the last mission's: the bridge is done when
			break                               # it is unlocked, not "under way" for ever -- 2 Dec 2026)
		if s.has("card"):
			if not out.is_empty() and out[-1]["last"] < 0:
				out[-1]["last"] = i - 1
			if s.get("log", true):
				out.append({"title": s["card"], "first": i, "last": -1})
			elif not out.is_empty() and out[-1]["last"] < 0:
				out[-1]["last"] = i - 1
	if not out.is_empty() and out[-1]["last"] < 0:
		out[-1]["last"] = (index_of("tbc") if index_of("tbc") >= 0 else STEPS.size()) - 1
	return out
