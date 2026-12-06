extends RefCounted
## Whole streets of houses built by hand (casas.gd), each described in a line or two: the short form that
## casas.gd `_unpack` explains. Coconia: none yet for Camuñas (the tables of Madridejos stay in Matritellus,
## scripts/casas_calles.gd); a house of the map (MapData.houses) with its id in HOUSES is built from its line.

const ADOSADOS := {}       # id -> "L" / "R": the terraced houses of one design (casas.gd _adosado)
const ROSAS := {}          # id -> [side, ...]: (casas.gd _rosa)
const CIERRES := {}        # id -> the stretches of a plot's fence (casas.gd _cierre)
const HILERA21 := {}       # id -> "L" / "R": (casas.gd _hilera21)

const HOUSES := {}         # id -> [roof, the front in the short form, ...]
