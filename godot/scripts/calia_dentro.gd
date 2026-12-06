extends "res://scripts/optica_dentro.gd"
## The inside of the optician "Óptica Calia" of the Calle del Teniente Infante (tinf_optica.gd builds its corner block).
## The user, 5 December 2026: «Que se pueda entrar y vendan gafas. La dependienta se llamará Dalia, lleva bata blanca y
## gafas y pelo negro lacio...» The Óptica Corsa's set (optica_dentro.gd: counter, new and vintage frames, the tower of
## sunglasses, the mirror where you try them on, the room where your eyes are tested), built again far out in the
## fields in the Calia's navy, with its own pictures (tools/optica/calia.py -> assets/calia/). The same spots for the
## one behind the counter: clerk_spot, probador_spot... (Dalia is Sistemas's to make, as Fátima is).
##
## The hidden saffron (the user, 5 Dec 2026: «Azafrán dentro»): not behind the eye chart as at the Corsa's, but on the
## floor between the little round table where you try glasses on and the wall, behind the table as you come in, a
## little of its purple showing past its top ("id": "calia").

const CALIA_AT := Vector2(-500.0, -1550.0)      # where the set is: 236 m from the nearest street, 308 m from the nearest
                                                # tree of the map, 367 m from the nearest other set (the Vivero's)

func _init() -> void:
	spot0 = CALIA_AT
	tint = 0x14284a
	wall_tint = Color(0.08, 0.15, 0.3)
	dir = "res://assets/calia/"
	saffron_id = "calia"

## (the eye room asks for it behind its chart: here it goes under the try-on table instead)
func _saffron(_at: Vector3) -> void:
	super(Vector3(-2.86, 0.0, 6.32))
