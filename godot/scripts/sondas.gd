extends Node
## Probes for hunting where a frame goes (selftest --tirones, 30 Nov 2026). The engine's own monitors
## (TIME_PHYSICS_PROCESS, TIME_PROCESS) are the worst of each second, not a frame's: these time the frames themselves.
## Four nodes run first and last of every _physics_process and of every _process (by priority), so what lies between
## them is all the scripts' ticks, and what is left of the frame is the engine's own work (the physics step, moving
## what was moved, the drawing).

var phys_us := 0                 # all the _physics_process of the scene, added up
var proc_us := 0                 # all the _process
var ticks := 0
var frames := 0
var _p0 := 0
var _q0 := 0

class Edge extends Node:
	var S
	var first := true
	var physics := true
	func _physics_process(_d: float) -> void:
		if not physics:
			return
		if first:
			S._p0 = Time.get_ticks_usec()
		else:
			S.phys_us += Time.get_ticks_usec() - S._p0
			S.ticks += 1
	func _process(_d: float) -> void:
		if physics:
			return
		if first:
			S._q0 = Time.get_ticks_usec()
		else:
			S.proc_us += Time.get_ticks_usec() - S._q0
			S.frames += 1

func _ready() -> void:
	for physics in [true, false]:
		for first in [true, false]:
			var e := Edge.new()
			e.S = self
			e.first = first
			e.physics = physics
			e.process_mode = Node.PROCESS_MODE_ALWAYS
			if physics:
				e.process_physics_priority = -1000000 if first else 1000000
				e.set_process(false)
			else:
				e.process_priority = -1000000 if first else 1000000
				e.set_physics_process(false)
			add_child(e)

func reset() -> void:
	phys_us = 0
	proc_us = 0
	ticks = 0
	frames = 0
