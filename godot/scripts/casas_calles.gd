extends RefCounted
## Whole streets of houses built by hand (casas.gd), each described in a line or two: the short form that
## casas.gd `_unpack` explains. Coconia: none yet for Camuñas (the tables of Madridejos stay in Matritellus,
## scripts/casas_calles.gd); a house of the map (MapData.houses) with its id in HOUSES is built from its line.

const ADOSADOS := {}       # id -> "L" / "R": the terraced houses of one design (casas.gd _adosado)
const ROSAS := {}          # id -> [side, ...]: (casas.gd _rosa)
const CIERRES := {}        # id -> the stretches of a plot's fence (casas.gd _cierre)
const HILERA21 := {}       # id -> "L" / "R": (casas.gd _hilera21)

const HOUSES := {         # id -> [roof, the front in the short form, ...]
	# Zona 1 (referencias/zona1/LEEME.md): the Calle Cristo, from Street View first (the user, 7 Dec 2026)
	"cristo_1": ["tiles", "wall=e9d9ab plinth=1.0:e4e2dc | win .32 1.0 1.0 1.3 g=bars | door .72 1.3 2.4 k=curtain c=8a7a62", "wall=e9d9ab h=1.5 | win .25,.85 0.45 0.35 0.45 g=bars"],      # one tall floor and a loft (cámara): cream render over a white skirting, a barred window, the door in a white surround behind a brown curtain, two small barred vents high up
}
