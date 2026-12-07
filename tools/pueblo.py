"""One town = one configuration file (tools/pueblos/<name>.py). Every map tool reads the town from here: its name and
Catastro code, the map's origin and bounds, where its downloads are kept, where the game's data goes, and the tables of
corrections made by hand (all of them optional: a town that has none leaves them out).

    PUEBLO=camunas python tools/bake_godot.py        (camunas is the default)
    PUEBLO=C:/somewhere/else.py python tools/...     (a configuration file outside the repository)

What a town's file must give: NOMBRE, MUNICIPIO, PROVINCIA, CATASTRO, CATASTRO_URL, LAT0, LON0, BOUNDS, OSM_BOX, MDT_UTM.
The downloads go to tools/datos/<name>/ (data only: no code is ever kept or run from there) and the baked files to
godot/data/<SALIDA>/. A file may set DATOS_DIR and SALIDA_DIR itself (absolute paths).
"""
import importlib.util, json, math, os

HERE = os.path.dirname(os.path.abspath(__file__))
UA = 'map-tool/1.0'                               # how the tools name themselves to the map services: nothing of ours in it

_which = os.environ.get('PUEBLO', 'camunas')
_file = _which if _which.endswith('.py') else os.path.join(HERE, 'pueblos', _which + '.py')
_spec = importlib.util.spec_from_file_location('pueblo_cfg', _file)
P = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(P)

# Every table of corrections there is, empty. bake_godot.py says what each one holds.
_TABLAS = {
    # streets
    'DROP_WAYS': set(), 'RENAME': [], 'SPELLING': {}, 'RESHAPE': [], 'EXTRA_WAYS': [], 'SPLIT_AT': [], 'PAVED_FROM': [],
    'PAVED_SPANS': [], 'PAVED_STREETS': [], 'PAVED_ALLEYS': [], 'ASPHALT_TRACKS': [], 'PEDESTRIAN_ZONES': [],
    'LATE_TRACKS': [], 'WIDTHS': {}, 'ONE_WAY': [], 'CONCRETE_STREETS': {}, 'AREAS_AS_STREETS': False, 'DROP_ISLANDS': True, 'TO_THE_EDGE': True,
    # buildings and houses built by hand
    'GARAGES': [], 'BRICK_BLOCKS': set(), 'LOOKS': {}, 'LOOK_NAMES': [], 'HOUSES': {}, 'OWN_BUILD': set(),
    'DROP_BUILDINGS': set(), 'BARE_BUILDINGS': set(), 'CLEAR_ZONES': [], 'EXTRA_BLOCKS': [], 'WALL_CUTS': [], 'TOWER_NAMES': [], 'PLACES': {},
    # the ground
    'RELIEF': 2.5, 'ZERO': (0.0, 0.0), 'STREAMS': [], 'TERRACES': [], 'RAISED': [], 'ACERAS_ALTAS': [],
    # trees and fields
    'NO_TREE_ZONES': [], 'NO_TREES': [], 'EXTRA_TREES': [], 'STREET_TREES': None, 'CAMPO_FIX': {},
    # the horizon (tools/sierras.py)
    'HITOS_BOXES': [], 'SIERRAS_SPAN': (0.45, 0.58),
}
for _k, _v in _TABLAS.items():
    if not hasattr(P, _k): setattr(P, _k, _v)

NOMBRE = P.NOMBRE
LAT0, LON0 = P.LAT0, P.LON0                       # the map's origin: game (0, 0)
KX = math.cos(math.radians(LAT0)) * 111320.0      # metres per degree of longitude there
KZ = 110574.0                                     # ...and of latitude
BOUNDS = tuple(P.BOUNDS)                          # xmin, xmax, zmin, zmax in metres (x east, z south)

DATOS = getattr(P, 'DATOS_DIR', os.path.join(HERE, 'datos', os.path.splitext(os.path.basename(_file))[0]))
SALIDA = getattr(P, 'SALIDA_DIR', os.path.join(HERE, '..', 'godot', 'data', getattr(P, 'SALIDA', NOMBRE.lower())))
OSM = os.path.join(DATOS, 'osm.json')
CATASTRO_ZIP = os.path.join(DATOS, 'catastro', 'A.ES.SDGC.BU.%s.zip' % P.CATASTRO)
MDT05 = os.path.join(DATOS, 'ign', 'mdt05_utm.npz')
MDT200 = os.path.join(DATOS, 'ign', 'mdt200_ll.asc')
HITOS = os.path.join(DATOS, 'ign', 'hitos_osm.json')
FOTOS = os.path.join(HERE, 'campo', 'ign', os.path.basename(DATOS))      # aerial photos of the plots (.gitignore: tools/campo/ign/)
CASAS = os.path.join(DATOS, 'casas')                # what house_data.py gathers of each house built by hand
MAP = os.path.join(SALIDA, 'map.json')
CAMPO = os.path.join(SALIDA, 'campo.json')
SIERRAS = os.path.join(SALIDA, 'sierras.json')

# Whole streets of houses built by hand come from <casas>/calles.json, written by tools/house_street.py (the same fields
# as HOUSES in the town's file, which wins): none, and every house is one of the map's automatic ones.
_calles = os.path.join(CASAS, 'calles.json')
if os.path.exists(_calles):
    P.HOUSES = dict(P.HOUSES)
    for _name, _hd in json.load(open(_calles, encoding='utf-8')).items():
        if _hd.pop('espera', False): continue        # (it waits for its line in the game: still one of the map's automatic houses)
        if _name not in P.HOUSES:
            _hd['front'] = (tuple(_hd['front'][0]), tuple(_hd['front'][1]))
            P.HOUSES[_name] = _hd

def proj(la, lo):
    """latitude, longitude -> the game's metres (x east, z south)"""
    return ((lo - LON0) * KX, -(la - LAT0) * KZ)

def unproj(x, z):
    """the game's metres -> latitude, longitude"""
    return (LAT0 - z / KZ, LON0 + x / KX)

def inside(x, z, pad=0):
    return BOUNDS[0] - pad <= x <= BOUNDS[1] + pad and BOUNDS[2] - pad <= z <= BOUNDS[3] + pad

def ll_to_utm30(lat, lon):
    """latitude, longitude (ETRS89) -> UTM zone 30N metres (EPSG:25830)"""
    a, f, k0 = 6378137.0, 1 / 298.257222101, 0.9996
    e2 = f * (2 - f); ep2 = e2 / (1 - e2)
    la, lo = math.radians(lat), math.radians(lon) - math.radians(-3.0)
    s, c, t = math.sin(la), math.cos(la), math.tan(la)
    n = a / math.sqrt(1 - e2 * s * s); t2 = t * t; c2 = ep2 * c * c; A = lo * c
    m = a * ((1 - e2 / 4 - 3 * e2 ** 2 / 64 - 5 * e2 ** 3 / 256) * la - (3 * e2 / 8 + 3 * e2 ** 2 / 32 + 45 * e2 ** 3 / 1024) * math.sin(2 * la)
             + (15 * e2 ** 2 / 256 + 45 * e2 ** 3 / 1024) * math.sin(4 * la) - (35 * e2 ** 3 / 3072) * math.sin(6 * la))
    e = 500000.0 + k0 * n * (A + (1 - t2 + c2) * A ** 3 / 6 + (5 - 18 * t2 + t2 * t2 + 72 * c2 - 58 * ep2) * A ** 5 / 120)
    nn = k0 * (m + n * t * (A * A / 2 + (5 - t2 + 9 * c2 + 4 * c2 * c2) * A ** 4 / 24 + (61 - 58 * t2 + t2 * t2 + 600 * c2 - 330 * ep2) * A ** 6 / 720))
    return e, nn

def bounds_ll(pad=0.0):
    """the map's bounds, `pad` metres wider, as south, west, north, east"""
    n, w = unproj(BOUNDS[0] - pad, BOUNDS[2] - pad)
    s, e = unproj(BOUNDS[1] + pad, BOUNDS[3] + pad)
    return s, w, n, e

def bounds_utm(pad=0.0):
    """the UTM 30N square that holds the map's bounds, `pad` metres wider: x0, x1, y0, y1"""
    s, w, n, e = bounds_ll(pad)
    c = [ll_to_utm30(la, lo) for la in (s, n) for lo in (w, e)]
    return min(q[0] for q in c), max(q[0] for q in c), min(q[1] for q in c), max(q[1] for q in c)
