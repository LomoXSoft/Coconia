"""Camuñas (Toledo): the town of Coconia. Read by tools/pueblo.py; every map tool takes the town from there.

Sources: OpenStreetMap (ODbL, (c) OpenStreetMap contributors), the Spanish Catastro's INSPIRE buildings ((c) Dirección
General del Catastro) and the IGN's elevation models and aerial photo ((c) Instituto Geográfico Nacional, CC BY 4.0).
"""
NOMBRE = 'Camuñas'
MUNICIPIO, PROVINCIA = 'CAMUÑAS', 'TOLEDO'        # as the Catastro's street services spell them
CATASTRO = '45034'                                # the Catastro's (and the INE's) code of the municipality
CATASTRO_URL = 'https://www.catastro.hacienda.gob.es/INSPIRE/Buildings/45/45034-CAMU%C3%91AS/A.ES.SDGC.BU.45034.zip'
SALIDA = 'camunas'                                # godot/data/camunas/

# The map's origin, game (0, 0): the door of the town hall. Taken from the data, once (6 Dec 2026), and fixed here, so that
# no later download moves the map: the building is OpenStreetMap's way 300710773 ("Ayuntamiento de Camuñas", Calle
# Grande 42) and the Catastro's 0647901VJ6604N (public services; CL GRANDE 42), whose outlines agree to 0.2 m. Its front
# is its east wall, 12.8 m long, the one on the Calle Grande and the Glorieta del Soriano; the origin is that wall's middle.
LAT0, LON0 = 39.427665, -3.459600
BOUNDS = (-1500, 1950, -1800, 1500)               # xmin, xmax, zmin, zmax in metres (x east, z south)

# The relief as it is, not exaggerated. Matritellus draws Madridejos' 2.5 times over, because that town is flat (its
# streets: half of them under 1.8 %, nine in ten under 5.1 %, once exaggerated). Camuñas climbs a hill: its real streets
# are already that steep (half under 2.2 %, nine in ten under 5.2 %, the steepest 8.8 %), and at 2.5 times one house in
# six would stand on a front that falls more than 1.5 m, on streets of 13 to 22 %. One number to change, then bake again.
RELIEF = 1.0

# What is downloaded (fixed boxes, so a change of origin or bounds needs no new download while they still hold the map)
OSM_BOX = (39.400, -3.490, 39.454, -3.422)        # south, west, north, east
MDT_UTM = (457000, 465000, 4360500, 4368500)      # UTM 30N metres: x0, x1, y0, y1

# The horizon (tools/sierras.py): the landmarks seen from the town are the windmills and the castle of Consuegra's Cerro
# Calderico, 13 km to the west, where OpenStreetMap has them (the same ones Matritellus shows from Madridejos).
HITOS_BOXES = [(39.43, -3.64, 39.48, -3.58)]      # south, west, north, east

# Where the few street trees are thrown: xmin, xmax, zmin, zmax and how many tries. The box the bake itself took from the
# buildings on 6 Dec 2026, fixed here to the last digit so that the same trees come out whatever is built by hand later
# (left to the bake, the box moves by centimetres with every house that changes, and every tree with it).
STREET_TREES = (-151.35098257899742, 777.0053364407481, -578.8050412045294, 295.2912974589763, 422)

# Zone 1, the first made by hand (referencias/zona1/LEEME.md): the church, the Plaza Ramón y Cajal and its clock tower.
# The game's own scripts build them; the map tells them where (tools/bake_godot.py says what it fills in of each frame).
#   church     the church of the Asunción, Catastro 0745106VJ6604N: its three parts with their storeys and the rectangle
#              that holds it. The map raises no wall and no roof of it, and keeps it as a block (BARE_BUILDINGS).
#              The Catastro names no part; whoever builds it knows them from the street (7 Dec 2026), and the frame
#              says so: "tower" the small one at the south-west corner (one storey in the Catastro: it is the belfry),
#              "crossing" the tall one of two storeys to the east, "nave" the body that holds them.
#   reloj      the Reloj Municipal, a tower that stands free in the square and has no plot in the Catastro: the outline
#              OpenStreetMap draws of it (way 300710775, 4.25 by 4.61 m), which lies on the tower in the IGN's aerial
#              photo (python tools/fetch_ortho.py zona1_reloj 116 128 148 158 0.04; 0.25 m a pixel: good to half a metre, and a tower 12 m
#              tall leans in such a photo). It narrows the street beside it and keeps trees off.
#   plaza_ryc  the square's paved ground as OpenStreetMap draws it (the outer way, 225985585, of the relation 3790887,
#              highway=pedestrian; the church stands inside it). Its east side is the line of the Calle Imperial.
#
# The Calle Cristo is a narrow street of one lane, with no line painted on it and narrow pavements of red and white tile
# (Street View, Nov 2024). OpenStreetMap has it as any residential street (7.5 m here, two lanes): by the plaza, where
# its houses stand 8 to 10 m apart, the game gave it a roadway of 6.8 m with a line down the middle. At 6 m it has none.
WIDTHS = {'Calle Cristo': 6.0}
# It is driven one way, from the plaza to the Calle Horno: a no-entry sign stands on the corner where the two streets
# part (Luis, 7 Dec 2026, from Street View of Nov 2024). OpenStreetMap does not say so. The last 13 m, from that corner
# to the crossing with the Calle Triunfo, are OpenStreetMap's Calle Cristo too, but the Calle Horno's traffic uses them
# both ways: they are left as they were.
ONE_WAY = [('Calle Cristo', (140.0, 143.0), (279.7, 51.7))]
# The Calle Imperial is paved in grey setts with red brick to the fronts, all at one level, between black bollards
# (Street View, Nov 2024; Luis, 7 Dec 2026: "toda la zona del reloj y la iglesia es peatonal empedrada"): its two
# stretches that OpenStreetMap has as a living street, from the Calle Veracruz to the Calle Horno (194 m) and on to
# the crossing at the Reloj (48 m). The 36 m that come up from the Calle Codo under the same name are a residential
# street in OpenStreetMap and stay asphalt.
PAVED_STREETS = [('Calle Imperial', (129.0, -90.2), (124.1, 98.2)), ('Calle Imperial', (124.1, 98.2), (140.0, 143.0))]
# The streets round the church are concrete, driven by cars (Luis and Street View, 7 Dec 2026): the Calle Tercia with
# a pattern, a strip of rectangular panels down its middle, some of them tinted red ochre (4); the Cuesta de la Iglesia
# and the Calle Salitrera plain grey (5). Each whole, as OpenStreetMap names it (80, 159 and 105 m): where each
# concrete ends has not been looked at in a photo.
CONCRETE_STREETS = {'Calle Tercia': 4, 'Calle Cuesta de la Iglesia': 5, 'Calle Salitrera': 5}
BARE_BUILDINGS = {'0745106VJ6604N'}
PLACES = {
    'church': {'rc': '0745106VJ6604N', 'no_trees': True, 'names': {'tower': (50.0, 180.0), 'crossing': (76.0, 173.5), 'nave': (60.0, 170.0)}},
    'reloj': {'osm_way': 300710775, 'block': True, 'no_trees': True},
    'plaza_ryc': {'osm_way': 225985585, 'no_trees': True},
}

# The houses built by hand (casas.gd) are not listed here: tools/house_street.py keeps them in
# tools/datos/camunas/casas/calles.json, which tools/pueblo.py reads into HOUSES. The first zone made by hand is the
# church, the Plaza Ramón y Cajal and the Calle Cristo (referencias/zona1/LEEME.md).
#
# Nothing else is corrected by hand yet: the other tables of tools/pueblo.py (streets renamed or redrawn, places built
# by hand beyond zone 1, terraces, trees) are empty. They go here as Luis asks.
