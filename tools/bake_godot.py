"""Bakes a town's map for the game: streets, land use and named places from OpenStreetMap, the real footprint of every
building from the Spanish Catastro, and the lie of the land from the IGN's elevation model.

  python tools/bake_godot.py        ->  godot/data/<town>/map.json

The town is the one tools/pueblo.py gives (tools/pueblos/<name>.py: origin, bounds, and every correction made by hand).
Inputs (tools/datos/<town>/, fetched by fetch_osm.py, fetch_catastro.py and fetch_mdt.py):
  osm.json                             OpenStreetMap (ODbL, (c) OpenStreetMap contributors)
  catastro/A.ES.SDGC.BU.<code>.zip     INSPIRE Buildings ((c) Dirección General del Catastro)
  ign/mdt05_utm.npz                    the 5 m elevation model (MDT05, (c) Instituto Geográfico Nacional, CC BY 4.0)
and, if it is there, godot/data/<town>/campo.json (tools/campo/rejillas.py: the planting grid of every grove, which
needs a first map.json: bake, run it, bake again).
Nothing is read from godot/scripts and nothing is written outside godot/data/<town>/.
Needs: pip install shapely numpy
"""
import json, math, os, random, re, sys, zipfile, zlib
import numpy as np
import shapely
from shapely.geometry import Polygon, LineString, Point
from shapely.geometry.polygon import orient
from shapely.ops import unary_union
from shapely.strtree import STRtree

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pueblo
P = pueblo.P                                      # the town's own file: every table below comes from it (empty if it has none)

random.seed(7)
LAT0, LON0, KX, KZ = pueblo.LAT0, pueblo.LON0, pueblo.KX, pueblo.KZ
BOUNDS = pueblo.BOUNDS                            # xmin, xmax, zmin, zmax in metres
FLOOR_H = 3.1
proj, inside = pueblo.proj, pueblo.inside
def r1(v): return round(float(v), 1)
def r2(v): return round(float(v), 2)

def utm30_to_local(e, n):
    """ETRS89 / UTM zone 30N (EPSG:25830) -> the game's local metres. Vectorised."""
    a, f, k0 = 6378137.0, 1 / 298.257222101, 0.9996
    e2 = f * (2 - f); ep2 = e2 / (1 - e2)
    m = n / k0
    mu = m / (a * (1 - e2 / 4 - 3 * e2 ** 2 / 64 - 5 * e2 ** 3 / 256))
    e1 = (1 - math.sqrt(1 - e2)) / (1 + math.sqrt(1 - e2))
    p1 = (mu + (3 * e1 / 2 - 27 * e1 ** 3 / 32) * np.sin(2 * mu) + (21 * e1 ** 2 / 16 - 55 * e1 ** 4 / 32) * np.sin(4 * mu)
          + (151 * e1 ** 3 / 96) * np.sin(6 * mu) + (1097 * e1 ** 4 / 512) * np.sin(8 * mu))
    s, c, t = np.sin(p1), np.cos(p1), np.tan(p1)
    n1 = a / np.sqrt(1 - e2 * s * s); t1 = t * t; c1 = ep2 * c * c
    rr = a * (1 - e2) / (1 - e2 * s * s) ** 1.5
    d = (e - 500000.0) / (n1 * k0)
    lat = p1 - (n1 * t / rr) * (d ** 2 / 2 - (5 + 3 * t1 + 10 * c1 - 4 * c1 ** 2 - 9 * ep2) * d ** 4 / 24
                                + (61 + 90 * t1 + 298 * c1 + 45 * t1 ** 2 - 252 * ep2 - 3 * c1 ** 2) * d ** 6 / 720)
    lon = math.radians(-3.0) + (d - (1 + 2 * t1 + c1) * d ** 3 / 6 + (5 - 2 * c1 + 28 * t1 - 3 * c1 ** 2 + 8 * ep2 + 24 * t1 ** 2) * d ** 5 / 120) / c
    return (np.degrees(lon) - LON0) * KX, -(np.degrees(lat) - LAT0) * KZ

# ====================== OpenStreetMap: streets, land use, POIs ======================
osm = json.load(open(pueblo.OSM, encoding='utf-8'))
els = osm['elements']
onodes = {e['id']: e for e in els if e['type'] == 'node'}
ways = [e for e in els if e['type'] == 'way']
WIDTH = {'motorway': 14, 'motorway_link': 8, 'trunk': 12, 'trunk_link': 8, 'primary': 11, 'primary_link': 8, 'secondary': 10, 'secondary_link': 8,
         'tertiary': 9, 'tertiary_link': 7,
         'residential': 7.5, 'unclassified': 7.5, 'living_street': 7, 'service': 5, 'track': 4, 'path': 2.5, 'footway': 2.5, 'pedestrian': 6}
KIND = {'track': 1, 'path': 2, 'footway': 2, 'pedestrian': 2}   # 0 asphalt, 1 dirt, 2 footpath
# Ways of the map's source that are not there (DROP_WAYS: OpenStreetMap way ids): their points are still numbered (so no
# other street's change), but they make no street.
DROP_WAYS = set(P.DROP_WAYS)

nid, npts, roads = {}, [], []
def node_index(i):
    if i not in nid:
        nid[i] = len(npts); npts.append(proj(onodes[i]['lat'], onodes[i]['lon']))
    return nid[i]
# One-way streets as the map's source has them (the user, 16 November 2026: the traffic was being put right street by
# street): "ow": 1 on a street that is driven only in the order of its points. OSM's oneway=-1 is turned round so that
# it reads the same; a roundabout is one way unless it says otherwise. Footpaths and tracks never are.
def one_way(t, h):
    if KIND.get(h, 0) != 0 or t.get('oneway') == 'no': return 0
    if t.get('oneway') in ('yes', 'true', '1'): return 1
    if t.get('oneway') == '-1': return -1
    return 1 if t.get('junction') in ('roundabout', 'circular') else 0
# A street that leaves the map is drawn up to the map's very edge, on a point of its own there (TO_THE_EDGE; without it
# the street stops at its last point inside, as Matritellus' map does, which on a long straight road may be far short).
TO_THE_EDGE = bool(P.TO_THE_EDGE)
def _edge_point(p, q):
    """where the stretch from p (inside the map) to q (outside) crosses the edge"""
    t = 1.0
    for lo, hi, a, b in ((BOUNDS[0], BOUNDS[1], p[0], q[0]), (BOUNDS[2], BOUNDS[3], p[1], q[1])):
        if b < lo: t = min(t, (lo - a) / (b - a))
        elif b > hi: t = min(t, (hi - a) / (b - a))
    return (p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)
for w in ways:
    t = w.get('tags', {}); h = t.get('highway')
    if h not in WIDTH: continue
    if t.get('area') == 'yes' and not getattr(P, 'AREAS_AS_STREETS', False): continue      # (a square drawn as an area is no street)
    if w['id'] in DROP_WAYS:
        for i in w['nodes']:
            if inside(*proj(onodes[i]['lat'], onodes[i]['lon'])): node_index(i)
        continue
    ow = one_way(t, h)
    run, prev = [], None
    for i in w['nodes'] + [None]:
        q = proj(onodes[i]['lat'], onodes[i]['lon']) if i is not None else None
        ins = q is not None and inside(*q)
        if TO_THE_EDGE and q is not None and prev is not None and ins != prev[1]:      # the street crosses the edge of the map here
            e = _edge_point(prev[0], q) if prev[1] else _edge_point(q, prev[0])
            if math.dist(e, prev[0] if prev[1] else q) > 2.0:
                npts.append(e)
                if ins: run = [len(npts) - 1]
                else: run.append(len(npts) - 1)
        if ins:
            run.append(node_index(i))
        else:
            if len(run) > 1:
                roads.append({'w': WIDTH[h], 'k': KIND.get(h, 0), 'h': h, 'n': t.get('name', ''), 'p': run[::-1] if ow < 0 else run})
                if ow: roads[-1]['ow'] = 1
            run = []
        prev = (q, ins) if q is not None else None
print('one way (OpenStreetMap): %d stretches' % sum(1 for r in roads if r.get('ow')))
# Streets the map's source names wrongly or not at all, by where they run (their two ends, within a few metres):
# RENAME: [((ax, az), (bx, bz), name), ...]
for (ax, az), (bx, bz), name in P.RENAME:
    hit = [r for r in roads if min(math.dist(npts[r['p'][0]], (ax, az)) + math.dist(npts[r['p'][-1]], (bx, bz)), math.dist(npts[r['p'][0]], (bx, bz)) + math.dist(npts[r['p'][-1]], (ax, az))) < 8.0]
    for r in hit: r['n'] = name
    print('street renamed: %s (%d stretch%s)' % (name, len(hit), '' if len(hit) == 1 else 'es'))
# Streets whose name the map's source spells wrong, wherever it runs: SPELLING: {wrong: right}
SPELLING = dict(P.SPELLING)
for r in roads:
    if r.get('n') in SPELLING: r['n'] = SPELLING[r['n']]
print('streets spelt right: %d stretches' % sum(1 for r in roads if r.get('n') in SPELLING.values()))
# Streets the map's source draws metres off where they run, redrawn through the given points (the first and last move
# the street's own end points; a shared end only slides along the street it joins). New middle points are numbered
# after every other, so no other street's numbers change. A point written ('at', x, z) is one the street has already,
# kept as it is. RESHAPE: [(name, (ax, az), (bx, bz), [points]), ...]
for name, a, b, pts in P.RESHAPE:
    for r in roads:
        if r['n'] != name or len(r['p']) < 2: continue
        e0, e1 = r['p'][0], r['p'][-1]
        if math.dist(npts[e0], a) < 4.0 and math.dist(npts[e1], b) < 4.0: na, nb = e0, e1
        elif math.dist(npts[e1], a) < 4.0 and math.dist(npts[e0], b) < 4.0: na, nb = e1, e0
        else: continue
        if pts[0][0] != 'at': npts[na] = pts[0]
        if pts[-1][0] != 'at': npts[nb] = pts[-1]
        mid = []
        for q in pts[1:-1]:
            if q[0] == 'at':
                i = min(range(len(npts)), key=lambda k: math.dist(npts[k], q[1:]))
                assert math.dist(npts[i], q[1:]) < 1.0, ('no point of the map there', q)
                mid.append(i); continue
            mid.append(len(npts)); npts.append(q)
        r['p'] = [na] + mid + [nb] if e0 == na else [nb] + mid[::-1] + [na]
        print('reshaped: %s through %d points' % (name, len(pts)))
# Streets the map's source has not got at all. Their points are numbered after every other, so no other street's
# numbers change; a point "on" a street is a new point on its line, put into that street between the two it falls
# between; ('at', x, z) is a point the map has already.
# EXTRA_WAYS: [{'h': highway, 'n': name, 'from': (x, z) | 'from_on': (street, (x, z)), 'pts': [...], 'to_on': (street, (x, z))}, ...]
def _node_near(x, z):
    i = min(range(len(npts)), key=lambda k: math.dist(npts[k], (x, z)))
    assert math.dist(npts[i], (x, z)) < 1.0, ('no point of the map there', x, z, npts[i])
    return i
def _node_on(name, x, z):
    best = None
    for r in roads:
        if r['n'] != name: continue
        for k, (i, j) in enumerate(zip(r['p'], r['p'][1:])):
            (ax, az), (bx, bz) = npts[i], npts[j]
            l2 = (bx - ax) ** 2 + (bz - az) ** 2
            t = ((x - ax) * (bx - ax) + (z - az) * (bz - az)) / l2 if l2 else 0.0
            if not 0.02 < t < 0.98: continue
            q = (ax + (bx - ax) * t, az + (bz - az) * t)
            if best is None or math.dist(q, (x, z)) < best[0]: best = (math.dist(q, (x, z)), r, k, q)
    assert best and best[0] < 2.0, ('not on that street', name, x, z, best and best[0])
    npts.append(best[3]); best[1]['p'].insert(best[2] + 1, len(npts) - 1)
    return len(npts) - 1
for e in P.EXTRA_WAYS:
    run = [_node_near(*e['from']) if 'from' in e else _node_on(*e['from_on'][:1], *e['from_on'][1])]
    for q in e['pts']:
        if q[0] == 'at': run.append(_node_near(q[1], q[2])); continue
        npts.append(q); run.append(len(npts) - 1)
    if 'to_on' in e: run.append(_node_on(e['to_on'][0], *e['to_on'][1]))
    roads.append({'w': WIDTH[e['h']], 'k': KIND.get(e['h'], 0), 'h': e['h'], 'n': e['n'], 'p': run})
    print('a street the source has not got: %d points, %.0f m' % (len(run), sum(math.dist(npts[a], npts[b]) for a, b in zip(run, run[1:]))))
# Stretches that are paved, not asphalt (empedrado.gd lays them). "paved" on a street: 1 setts down the middle and brick
# at the sides, closed to traffic; 2 grey pavers from wall to wall, closed to traffic; 3 setts and brick, open to
# traffic. One closed to traffic becomes a footpath (k 2: no traffic, no asphalt, no kerbs) but keeps a car street's
# corridor, so no house moves.
# PAVED_FROM: [(street, (x, z) of the node where the paving starts, (x, z) towards which it runs, 1 | 2), ...]
def _mean(s): return (sum(npts[i][0] for i in s) / len(s), sum(npts[i][1] for i in s) / len(s))
for name, at, toward, kind in P.PAVED_FROM:
    for r in [r for r in roads if r['n'] == name and r['k'] == 0 and not r.get('paved')]:
        ps = [npts[i] for i in r['p']]
        j = min(range(len(ps)), key=lambda q: math.dist(ps[q], at))
        if math.dist(ps[j], at) > 3.0: continue
        a, b = r['p'][:j + 1], r['p'][j:]
        paved, rest = (a, b) if math.dist(_mean(a), toward) < math.dist(_mean(b), toward) else (b, a)
        if len(paved) < 2: continue
        new = dict(r, p=paved, k=2, h='pedestrian', paved=kind); new.pop('ow', None)
        if len(rest) > 1:
            r['p'] = rest; roads.append(new)
        else:
            r.clear(); r.update(new)
        print('paved (%d) and closed to traffic: %s, %d nodes' % (kind, name, len(paved)))
# ...and stretches paved between two nodes (the parts of the street whose middle lies between them):
# PAVED_SPANS: [(street, (x, z), (x, z), 1 | 2), ...]
for name, at0, at1, kind in P.PAVED_SPANS:
    _l2 = (at1[0] - at0[0]) ** 2 + (at1[1] - at0[1]) ** 2
    for r in [r for r in roads if r['n'] == name and r['k'] == 0 and not r.get('paved')]:
        cuts = sorted({j for j, i in enumerate(r['p']) if 0 < j < len(r['p']) - 1 and min(math.dist(npts[i], at0), math.dist(npts[i], at1)) < 3.0})
        pieces, s = [], 0
        for j in cuts + [len(r['p']) - 1]:
            pieces.append(r['p'][s:j + 1]); s = j
        keep = []
        for piece in pieces:
            c = _mean(piece)
            t = ((c[0] - at0[0]) * (at1[0] - at0[0]) + (c[1] - at0[1]) * (at1[1] - at0[1])) / _l2
            if 0.0 <= t <= 1.0:
                new = dict(r, p=piece, k=2, h='pedestrian', paved=kind); new.pop('ow', None)
                roads.append(new)
                print('paved (%d) and closed to traffic: %s, %d nodes' % (kind, name, len(piece)))
            else:
                keep.append(piece)
        if len(keep) == len(pieces): continue
        r['p'] = keep[0] if keep else []
        for piece in keep[1:]:
            roads.append(dict(r, p=piece))
roads[:] = [r for r in roads if len(r['p']) > 1]
# Tracks in the map's source that are asphalt: a stretch whose middle lies within a metre of one of these lines becomes
# a street (k 0, residential) at its own width; a track only partly paved is cut where it changes.
# ASPHALT_TRACKS: [[(x, z), ...], ...]
ASPHALT_TRACKS = [LineString(l) for l in P.ASPHALT_TRACKS]
_paved_n = 0
for r in [r for r in roads if r['k'] == 1]:
    flags = [any(l.distance(Point((npts[a][0] + npts[b][0]) / 2, (npts[a][1] + npts[b][1]) / 2)) < 1.0 for l in ASPHALT_TRACKS) for a, b in zip(r['p'], r['p'][1:])]
    if not any(flags): continue
    runs, start = [], 0
    for i in range(1, len(flags) + 1):
        if i == len(flags) or flags[i] != flags[start]:
            runs.append((flags[start], r['p'][start:i + 1])); start = i
    first, orig = True, dict(r)
    for paved, piece in runs:
        q = dict(orig, p=piece, k=0, h='residential') if paved else dict(orig, p=piece)
        if first: r.clear(); r.update(q); first = False
        else: roads.append(q)
        _paved_n += paved
print('tracks that are asphalt: %d stretches' % _paved_n)
# ...and unnamed alleys paved in grey setts from wall to wall and closed to traffic ("paved": 2), with a service road's
# narrow corridor ("narrow"). PAVED_ALLEYS: [((x, z), (x, z)), ...]: an unnamed road, by its two ends
for a_, b_ in P.PAVED_ALLEYS:
    for r in roads:
        if r['n'] or r['k'] != 0 or r.get('paved'): continue
        ps = [npts[i] for i in r['p']]
        if min(math.dist(ps[0], a_), math.dist(ps[-1], a_)) < 3.0 and min(math.dist(ps[0], b_), math.dist(ps[-1], b_)) < 3.0:
            r.update(k=2, h='pedestrian', paved=2, narrow=1)
            r.pop('ow', None)
            print('alley paved in grey pavers and closed to traffic: %d nodes' % len(ps))
# A point put on a street where the map's source has none (for a paving to stop at, say): SPLIT_AT: [(street, x, z), ...]
for name, x, z in P.SPLIT_AT: _node_on(name, x, z)
# ...and streets paved in setts and brick, all at one level, that cars still drive ("paved": 3: traffic, parked cars,
# the same corridor). PAVED_STREETS: [(street, the node where its paving ends, the end it is paved to), ...]
for name, at, end in P.PAVED_STREETS:
    _hit = False
    for r in [r for r in roads if r['n'] == name and r['k'] == 0 and not r.get('paved')]:
        ps = [npts[i] for i in r['p']]
        j = min(range(len(ps)), key=lambda q: math.dist(ps[q], at))
        if math.dist(ps[j], at) > 3.0: continue
        a, b = r['p'][:j + 1], r['p'][j:]
        da = min(math.dist(npts[i], end) for i in a); db = min(math.dist(npts[i], end) for i in b)
        paved, rest = (a, b) if da < db else (b, a)
        if len(paved) < 2 or min(da, db) > 3.0: continue
        if len(rest) > 1:
            r['p'] = rest
            roads.append(dict(r, p=paved, paved=3))
        else:
            r['paved'] = 3
        print('paved, open to traffic: %s, %d nodes' % (name, len(paved))); _hit = True
    assert _hit, 'PAVED_STREETS: no stretch of %s runs from %s to %s' % (name, at, end)
# ...and streets of concrete, not asphalt, that are car streets like any other in all else (their kind, their width,
# their corridor, their traffic): only what the roadway is made of changes, and the game draws it. "paved": 4 concrete
# with a pattern, 5 plain grey concrete. CONCRETE_STREETS: {the street's name: 4 | 5}, for every stretch of that name.
CONCRETE_STREETS = dict(P.CONCRETE_STREETS)
for _n, _kind in CONCRETE_STREETS.items():
    assert _kind in (4, 5), 'CONCRETE_STREETS: %s is given %s, neither 4 nor 5' % (_n, _kind)
    assert any(r['n'] == _n and r['k'] == 0 and not r.get('paved') for r in roads), 'CONCRETE_STREETS: no car street is called %s' % _n
for r in roads:
    if r['n'] in CONCRETE_STREETS and r['k'] == 0 and not r.get('paved'): r['paved'] = CONCRETE_STREETS[r['n']]
print('streets of concrete: %d, %d stretches' % (len(CONCRETE_STREETS), sum(r.get('paved') in (4, 5) for r in roads)))
# Places closed to traffic (a fairground, a market): the unnamed car roads of the given kinds whose middle lies inside
# become footpaths as wide as streets (k 2: no traffic, no parked cars, no lines) with a car street's corridor.
# PEDESTRIAN_ZONES: [([(x, z), ...], paved, (highway, ...)), ...]
def _half_point(r):
    ps = [npts[i] for i in r['p']]
    L = sum(math.dist(a, b) for a, b in zip(ps, ps[1:]))
    t = L / 2.0
    for a, b in zip(ps, ps[1:]):
        d = math.dist(a, b)
        if d >= t and d > 0:
            return Point(a[0] + (b[0] - a[0]) * t / d, a[1] + (b[1] - a[1]) * t / d)
        t -= d
    return Point(ps[-1])
_closed = 0
for _ring, _kind, _hs in P.PEDESTRIAN_ZONES:
    _zone = Polygon(_ring)
    for r in roads:
        if r['k'] == 0 and not r.get('n') and r['h'] in _hs and not r.get('paved') and _zone.contains(_half_point(r)):
            r.update(k=2, h='pedestrian', paved=_kind)
            r.pop('ow', None)
            _closed += 1
print('zones closed to traffic: %d roads' % _closed)
# Dirt tracks the map's source has not got, added last of all so that no street or point of the map before them moves:
# each from a point the map already has (within a metre), then free points.
# LATE_TRACKS: [{'from': (x, z), 'pts': [(x, z), ...], 'to': (x, z)}, ...]
LATE_TRACKS = list(P.LATE_TRACKS)
for e in LATE_TRACKS:
    run = [_node_near(*e['from'])]
    for q in e['pts']:
        npts.append(q); run.append(len(npts) - 1)
    if 'to' in e: run.append(_node_near(*e['to']))
    roads.append({'w': WIDTH['track'], 'k': KIND['track'], 'h': 'track', 'n': '', 'p': run})
print('dirt tracks added by hand: %d, %.0f m' % (len(LATE_TRACKS), sum(math.dist(npts[a], npts[b]) for r in roads[len(roads) - len(LATE_TRACKS):] for a, b in zip(r['p'], r['p'][1:]))))
# A street narrower or wider than its kind makes it (WIDTH: a residential street is 7.5 m, room for two lanes, and the
# game paints a broken line down the middle of a roadway of 6.6 m or more where the houses leave it that much).
# WIDTHS: {the street's name: metres}, for every stretch of that name.
WIDTHS = dict(P.WIDTHS)
for _n in WIDTHS: assert any(r['n'] == _n for r in roads), 'WIDTHS: no street is called %s' % _n
for r in roads:
    if r['n'] in WIDTHS: r['w'] = WIDTHS[r['n']]
print('streets given a width of their own: %d' % len(WIDTHS))
# A street driven one way only that the map's source does not say so of. ONE_WAY: [(street, (x, z), (x, z)), ...]: the
# stretch of that street between two of its points (each within a metre), driven only from the first to the second.
# The stretch becomes a street entry of its own ("ow": 1, its points in that order); what is left of it stays as it was.
ONE_WAY = list(P.ONE_WAY)
for _name, _a, _b in ONE_WAY:
    _done = False
    for _k, r in enumerate(roads):
        if r['n'] != _name or r['k'] != 0: continue
        _ja = [j for j, i in enumerate(r['p']) if math.dist(npts[i], _a) < 1.0]; _jb = [j for j, i in enumerate(r['p']) if math.dist(npts[i], _b) < 1.0]
        if not _ja or not _jb or _ja[0] == _jb[0]: continue
        _lo, _hi = min(_ja[0], _jb[0]), max(_ja[0], _jb[0])
        _mid = r['p'][_lo:_hi + 1]
        _pieces = ([dict(r, p=r['p'][:_lo + 1])] if _lo > 0 else []) + [dict(r, p=_mid if _ja[0] < _jb[0] else _mid[::-1], ow=1)] + ([dict(r, p=r['p'][_hi:])] if _hi < len(r['p']) - 1 else [])
        roads[_k:_k + 1] = _pieces; _done = True
        break
    assert _done, 'ONE_WAY: no stretch of %s runs from %s to %s' % (_name, _a, _b)
print('one way (by hand): %d stretches' % len(ONE_WAY))
# Stretches joined to nothing else inside the map (a track that only meets the rest beyond its edge, a path drawn loose):
# nobody can get to them, so they make no street. Their points stay numbered. (DROP_ISLANDS = False keeps them.)
def _networks():
    par = {}
    def find(a):
        while par.setdefault(a, a) != a:
            par[a] = par[par[a]]; a = par[a]
        return a
    for r in roads:
        for a, b in zip(r['p'], r['p'][1:]): par[find(a)] = find(b)
    nets = {}
    for k, r in enumerate(roads): nets.setdefault(find(r['p'][0]), []).append(k)
    def length(ks): return sum(math.dist(npts[a], npts[b]) for k in ks for a, b in zip(roads[k]['p'], roads[k]['p'][1:]))
    return sorted(nets.values(), key=length, reverse=True), length
_nets, _len = _networks()
for _ks in _nets[1:]:
    print('  loose from the rest: %d stretch%s, %.0f m, %s, near (%.0f, %.0f)' % (len(_ks), '' if len(_ks) == 1 else 'es', _len(_ks),
          '/'.join(sorted({roads[k]['n'] or roads[k]['h'] for k in _ks})), *npts[roads[_ks[0]]['p'][0]]))
_drop = {k for _ks in _nets[1:] for k in _ks} if getattr(P, 'DROP_ISLANDS', True) else set()
print('streets: %d stretches in %d networks; the main one has %.0f m of %.0f m; %d loose stretches %s' % (len(roads), len(_nets), _len(_nets[0]),
      sum(_len(ks) for ks in _nets), sum(len(ks) for ks in _nets[1:]), 'dropped' if _drop or len(_nets) == 1 else 'kept'))
roads[:] = [r for k, r in enumerate(roads) if k not in _drop]
def poly_of(w): return [proj(onodes[i]['lat'], onodes[i]['lon']) for i in w['nodes']]

# the corridor every street is guaranteed to keep free of buildings (centre lines drift a little from reality)
def corridor_half(r): return (1.9 if r.get('narrow') else 2.4) if r.get('paved') else 1.0 if r['k'] == 2 else 1.5 if r['k'] == 1 else 1.9 if r['h'] == 'service' else 2.4
corridor = unary_union([LineString([npts[i] for i in r['p']]).buffer(corridor_half(r), quad_segs=3) for r in roads])
road_lines = [LineString([npts[i] for i in r['p']]) for r in roads]
road_tree = STRtree(road_lines)
def road_dist(x, z):
    i = road_tree.nearest(Point(x, z)); return road_lines[i].distance(Point(x, z)), roads[i]

# ====================== Catastro: building parts ======================
zf = zipfile.ZipFile(pueblo.CATASTRO_ZIP)
def read(suffix):
    name = [n for n in zf.namelist() if n.endswith(suffix)][0]
    return zf.read(name).decode('utf-8')
use_of, year_of = {}, {}
for m in re.finditer(r'<bu-ext2d:Building gml:id="ES\.SDGC\.BU\.([^"]+)">(.*?)</bu-ext2d:Building>', read('.building.gml'), re.S):
    u = re.search(r'<bu-ext2d:currentUse>([^<]*)<', m.group(2)); y = re.search(r'<bu-core2d:beginning>(\d{4})', m.group(2))
    use_of[m.group(1)] = u.group(1) if u else ''; year_of[m.group(1)] = int(y.group(1)) if y else 0
raw = []   # (building part id, floors, ring as Nx2 array in UTM)
for m in re.finditer(r'<bu-ext2d:BuildingPart gml:id="ES\.SDGC\.BU\.([^"]+)">(.*?)</bu-ext2d:BuildingPart>', read('.buildingpart.gml'), re.S):
    fl = re.search(r'numberOfFloorsAboveGround>(\d+)<', m.group(2))
    floors = int(fl.group(1)) if fl else 0
    if floors < 1: continue                       # yards, pools, basements only
    for ring in re.findall(r'<gml:exterior>.*?<gml:posList[^>]*>([^<]+)</gml:posList>', m.group(2), re.S):
        v = np.array(ring.split(), dtype=float).reshape(-1, 2)
        if len(v) >= 4: raw.append((m.group(1), floors, v))

# OSM tells us which footprints are churches / named public buildings
churches, named = [], []
for w in ways:
    t = w.get('tags', {})
    if 'building' not in t or len(w['nodes']) < 4: continue
    p = Polygon(poly_of(w)).buffer(0)
    if t.get('amenity') == 'place_of_worship' or t['building'] in ('church', 'chapel', 'cathedral'): churches.append(p)
    elif t.get('name') or t.get('amenity') in ('townhall', 'school', 'police'): named.append(p)
church_u, named_u = unary_union(churches), unary_union(named)

# Ground that hand-built places keep for themselves: no generic building is raised from a Catastro part whose middle
# lies in one of these (CLEAR_ZONES: [[(x, z), ...], ...]), nor from the plots listed in DROP_BUILDINGS (references).
clear_zones = [Polygon(q).buffer(0) for q in P.CLEAR_ZONES] if hasattr(P, 'CLEAR_ZONES') else []
DROP_BUILDINGS = set(P.DROP_BUILDINGS)
# The plots a script of the game's own raises (BARE_BUILDINGS: references): the map draws no wall and no roof of them,
# but they stay what they are for everything else -- a block to bump into, what narrows the streets round it, what
# hides a neighbour's wall.
BARE_BUILDINGS = set(P.BARE_BUILDINGS)

# The places built by hand that the game's scripts look up in map.json (PLACES in the town's file: key -> frame). A
# frame is given whole, or the bake fills it in from the sources:
#   'rc': <Catastro reference>   -> 'parts': [{'ring': [x, z, ...], 'floors': n}, ...], the plot as the Catastro draws it,
#        and, if the frame gives no 'o', the rectangle that holds it: 'o' its corner to the north-west, 'u' along its long
#        side (eastwards), 'v' across it (southwards), 'len' and 'wid'. A point of it is o + s u + t v. With
#        'names': {name: (x, z), ...} the part that holds each point also says its 'name' (the Catastro gives none).
#   'osm_way': <id>              -> 'ring': [x, z, ...] of that way of OpenStreetMap's; of a four-cornered one, also its
#        middle ('x', 'z'), its 'side' (the mean of the four) and 'u', the run of its two faces nearest to west-east.
#   'no_trees': True             -> no tree of the map inside it;   'block': True -> it narrows the streets and keeps
#        trees off as a building does (it is no block of the map's: nothing of it is in "outlines").
def _ring_of(p): return [r2(v) for xy in list(p.exterior.coords)[:-1] for v in xy]
place_frames, place_no_trees, place_blocks = {}, [], []
for _key, _f in dict(P.PLACES).items():
    _f = dict(_f); _shape = None
    if 'rc' in _f:
        _ps = [(_floors, orient(Polygon(np.column_stack(utm30_to_local(_v[:, 0], _v[:, 1]))).buffer(0), 1.0)) for _pid, _floors, _v in raw if _pid.split('_')[0] == _f['rc']]
        assert _ps, 'PLACES %s: the Catastro has no part of %s' % (_key, _f['rc'])
        _f['parts'] = [{'ring': _ring_of(_g), 'floors': _floors} for _floors, _g in _ps]
        for _name, _at in _f.pop('names', {}).items():          # ('names': {name: (x, z)} -- the part that holds that point is called so)
            _hit = [k for k, (_fl, _g) in enumerate(_ps) if _g.contains(Point(_at))]
            assert len(_hit) == 1 and 'name' not in _f['parts'][_hit[0]], 'PLACES %s: %s at %s is in %d parts of %s' % (_key, _name, _at, len(_hit), _f['rc'])
            _f['parts'][_hit[0]]['name'] = _name
        _shape =unary_union([_g.buffer(0.05, join_style=2) for _fl, _g in _ps]).buffer(-0.05, join_style=2)
        if 'o' not in _f:
            _c = list(_shape.minimum_rotated_rectangle.exterior.coords)[:4]
            _e = [(_c[(k + 1) % 4][0] - _c[k][0], _c[(k + 1) % 4][1] - _c[k][1]) for k in range(4)]
            _u = max(_e, key=lambda q: math.hypot(*q)); _ul = math.hypot(*_u); _u = (_u[0] / _ul, _u[1] / _ul)
            if _u[0] < 0 or (_u[0] == 0 and _u[1] < 0): _u = (-_u[0], -_u[1])
            _vv = (-_u[1], _u[0])
            _s = [q[0] * _u[0] + q[1] * _u[1] for q in _c]; _t = [q[0] * _vv[0] + q[1] * _vv[1] for q in _c]
            _f.update({'o': [r2(min(_s) * _u[0] + min(_t) * _vv[0]), r2(min(_s) * _u[1] + min(_t) * _vv[1])], 'u': [round(_u[0], 4), round(_u[1], 4)],
                       'v': [round(_vv[0], 4), round(_vv[1], 4)], 'len': r2(max(_s) - min(_s)), 'wid': r2(max(_t) - min(_t))})
    if 'osm_way' in _f:
        _w = [w for w in ways if w['id'] == _f['osm_way']]
        assert _w, 'PLACES %s: OpenStreetMap\'s download has no way %s' % (_key, _f['osm_way'])
        _pts = poly_of(_w[0])
        if _pts[0] == _pts[-1]: _pts = _pts[:-1]
        _shape = Polygon(_pts).buffer(0)
        _f['ring'] = [r2(v) for q in _pts for v in q]
        if len(_pts) == 4:
            _e = [(_pts[(k + 1) % 4][0] - _pts[k][0], _pts[(k + 1) % 4][1] - _pts[k][1]) for k in range(4)]
            _ux, _uz = 0.0, 0.0
            for _q in _e:                          # (the two faces nearest to west-east, as one run pointing east)
                _l = math.hypot(*_q)
                if abs(_q[0]) >= abs(_q[1]): _ux += _q[0] / _l * (1 if _q[0] > 0 else -1); _uz += _q[1] / _l * (1 if _q[0] > 0 else -1)
            _l = math.hypot(_ux, _uz)
            _f.update({'x': r2(sum(q[0] for q in _pts) / 4), 'z': r2(sum(q[1] for q in _pts) / 4), 'side': r2(sum(math.hypot(*q) for q in _e) / 4),
                       'u': [round(_ux / _l, 4), round(_uz / _l, 4)]})
    if _f.pop('no_trees', False):
        assert _shape is not None, 'PLACES %s: no_trees needs a plot or a way' % _key
        place_no_trees.append(_shape)
    if _f.pop('block', False):
        assert _shape is not None, 'PLACES %s: block needs a plot or a way' % _key
        place_blocks.append(_shape)
    place_frames[_key] = _f
    print('place', _key, {k: v for k, v in _f.items() if k not in ('parts', 'ring')}, '| %d parts' % len(_f['parts']) if 'parts' in _f else '', '| ring of %d' % (len(_f['ring']) // 2) if 'ring' in _f else '')

# Garages (garaje.gd): a door on a real front with a bay cut into the building behind it. Each: the two ends of the
# front (a, b), a point of the street it gives on to, how far the door's middle is from the front's (door), the bay's
# width (w: 0 = the whole front) and depth (d), and "strip": whatever Catastro has stuck on the front goes too.
# GARAGES: [{'id': name, 'a': (x, z), 'b': (x, z), 'street': (x, z), 'door': m, 'w': m, 'd': m}, ...]
GARAGES = list(P.GARAGES)
garages, garage_bays, garage_mouths = [], [], []
for gd in GARAGES:
    (ax, az), (bx, bz) = gd['a'], gd['b']
    L = math.hypot(bx - ax, bz - az)
    nx, nz = -(bz - az) / L, (bx - ax) / L
    mx, mz = (ax + bx) / 2, (az + bz) / 2
    if (gd['street'][0] - mx) * nx + (gd['street'][1] - mz) * nz < 0: nx, nz = -nx, -nz
    ux, uz = nz, -nx                                   # to the right of somebody looking at the front from the street
    w = gd['w'] or L; d = gd['d']
    cx, cz = mx + ux * gd['door'], mz + uz * gd['door']
    def at(s, o, cx=cx, cz=cz, ux=ux, uz=uz, nx=nx, nz=nz): return (cx + ux * s + nx * o, cz + uz * s + nz * o)
    bay = Polygon([at(-w / 2, 0.3), at(w / 2, 0.3), at(w / 2, -d), at(-w / 2, -d)])
    if gd.get('strip'):                                # ...and whatever Catastro has stuck on the front of the building goes too
        s0, s1 = sorted(((ax - cx) * ux + (az - cz) * uz, (bx - cx) * ux + (bz - cz) * uz))
        bay = bay.union(Polygon([at(s0, 0.08), at(s1, 0.08), at(s1, gd['strip']), at(s0, gd['strip'])]))
    garage_bays.append(bay)
    garage_mouths.append(Polygon([at(-w / 2 - 2, 0), at(w / 2 + 2, 0), at(w / 2 + 2, 12), at(-w / 2 - 2, 12)]))
    sa, sb = (ax - cx) * ux + (az - cz) * uz, (bx - cx) * ux + (bz - cz) * uz
    garages.append({'id': gd['id'], 'm': [r2(cx), r2(cz)], 'n': [round(nx, 4), round(nz, 4)], 'w': r2(w), 'd': r2(d),
                    'left': r2(-min(sa, sb)), 'right': r2(max(sa, sb))})

# Blocks of flats in facing brick (style 6) by their reference; houses drawn after a real one ("looks": a facade style
# of their own, 7 + its place in LOOK_NAMES), by reference or part and, if need be, by number of floors.
BRICK_BLOCKS = set(P.BRICK_BLOCKS)
LOOKS = dict(P.LOOKS)
LOOK_NAMES = list(P.LOOK_NAMES)
N_STYLES = 7 + len(LOOK_NAMES)

# Houses built by hand (casas.gd), each from its spec: {'rc': reference, 'floors': n, 'front': ((x, z), (x, z)), 'h': m}
# and the options described below. A house listed here is no longer drawn by the map (no walls, no roof): only the
# game's own builder draws it. A town with none leaves every house to the automatic prisms.
HOUSES = {k: dict(v) for k, v in P.HOUSES.items()}
# "strip": <m> on a house: the lower parts of its plot that lie within that many metres of its front line (thin strips
# Catastro draws along a front: an overhang, a step) are dropped instead of standing as little houses against the front
STRIP_RC = {hd['rc']: name for name, hd in HOUSES.items() if hd.get('strip') and hd.get('rc')}
# "shift": [dx, dz] on a house: every part of its plot moved that far on the map before anything else is done with it,
# where Catastro draws a whole row metres away from where it stands (the south half of the Calle de las Terradas, 8 m
# too far south against the orthophoto and Street View; Texturas, 23 November 2026)
SHIFT_RC = {hd['rc']: tuple(hd['shift']) for name, hd in HOUSES.items() if hd.get('shift') and hd.get('rc')}
# "with": [<reference>, ...] on a house: other plots it takes in whole, where one building stands on several and
# Catastro has one inside another's front (Calle de Roma 8 wraps round no. 10): one front, not two laid over each other
def house_of(bid, floors, p=None):
    for name, hd in HOUSES.items():
        if (hd['rc'] == bid or bid in hd.get('with', ())) and (floors == hd['only'] if 'only' in hd else floors >= hd['floors']):
            if p is not None and 'reach' in hd and LineString(hd['front']).distance(p) > hd['reach']:
                continue                    # (out of this one's reach: a through plot's other front may be another entry's)
            return name
    return None
def house_frame(hd):
    (lx, lz), (rx, rz) = hd['front']
    ln = math.hypot(rx - lx, rz - lz)
    ux, uz = (rx - lx) / ln, (rz - lz) / ln
    return (lx, lz), (ux, uz), (-uz, ux), ln          # left end, along the front to the right, out into the street, length

def look_of(pid, floors):
    v = LOOKS.get(pid, LOOKS.get(pid.split('_')[0]))
    if isinstance(v, dict) and 'look' not in v: v = v.get(floors, v.get(max(v)) if floors > max(v) else None)
    if v is None: return None
    return v if isinstance(v, dict) else {'look': v}

parts = []   # dicts: poly, h, floors, style, tint, roofc, bid (and look, for the houses drawn after the real ones)
look_groups = {}
hand_groups = {}
def add_part(g, bid, floors, look=None, hand=None):
    if g.geom_type != 'Polygon' or g.area < 5: return
    g = orient(Polygon(g.exterior).simplify(0.5 if look else 0.3 if hand else 0.25), 1.0)
    if g.is_empty or g.area < 5 or not g.is_valid: return
    crc = zlib.crc32(bid.encode())
    use = use_of.get(bid, '')
    c = g.representative_point()
    if any(q.contains(c) for q in clear_zones): return           # (ground a hand-built place keeps for itself)
    floors_c = min(floors, 5)
    if look: style, h = 7 + LOOK_NAMES.index(look['look']), floors_c * FLOOR_H + 0.5
    elif church_u.contains(c): style, h = 5, max(12.0, floors_c * 4.0)
    elif named_u.contains(c) or use == '4_3_publicServices': style, h = 5, floors_c * 3.6 + 0.8
    elif use in ('2_agriculture', '3_industrial'): style, h = 4, max(5.5, floors_c * 3.4)
    else: style, h = crc % 4, floors_c * FLOOR_H + 0.5 + ((crc >> 8) % 7) * 0.08
    if bid in BRICK_BLOCKS and floors_c >= 3: style, h = 6, floors_c * 3.0 + 0.9      # (its low outbuildings stay ordinary)
    if hand: h = HOUSES[hand]['h']
    parts.append({'poly': g, 'h': h, 'floors': floors_c, 'style': style, 'tint': (crc >> 4) % 9, 'roofc': (crc >> 12) % 5, 'bid': bid, 'look': look, 'hand': hand, 'bare': bid in BARE_BUILDINGS})

for pid, floors, v in raw:
    bid = pid.split('_')[0]
    x, z = utm30_to_local(v[:, 0], v[:, 1])
    if not inside(x.mean(), z.mean()): continue
    p = Polygon(np.column_stack([x, z])).buffer(0)
    if p.is_empty: continue
    if bid in SHIFT_RC: p = shapely.affinity.translate(p, *SHIFT_RC[bid])
    if p.intersects(corridor): p = p.difference(corridor)
    for gi, bay in enumerate(garage_bays):
        if p.intersects(bay):
            was = p.area
            p = p.difference(bay).buffer(-0.3, join_style=2).buffer(0.3, join_style=2)      # (no slivers left standing)
            print('garage', GARAGES[gi]['id'], 'cuts part', bid, 'floors', floors, 'area %.0f -> %.0f' % (was, p.area))
    if bid in DROP_BUILDINGS: continue        # (built by hand: nothing of the plot is raised)
    hand = house_of(bid, floors, p)
    if hand and 'reach' in HOUSES[hand] and LineString(HOUSES[hand]['front']).distance(p) > HOUSES[hand]['reach']:
        hand = None                         # ("reach": <m> -- a block of a deep plot farther than that behind the front stays an ordinary part:
                                            #  up the hill at the back, it would lift the floor of the whole house; Travesía del Santo 8)
    if hand is None and bid in STRIP_RC:    # (a strip stuck on the front of a hand-built house: see "strip")
        sd_ = HOUSES[STRIP_RC[bid]]
        o_, u_, n_, ln_ = house_frame(sd_)
        q_ = p.representative_point()
        s_ = (q_.x - o_[0]) * u_[0] + (q_.y - o_[1]) * u_[1]
        d_ = (q_.x - o_[0]) * n_[0] + (q_.y - o_[1]) * n_[1]
        if -0.5 < s_ < ln_ + 0.5 and abs(d_) < sd_['strip']:
            continue
    if hand:                                # (it stays a part: it is still a block to bump into, a roof on the map, a neighbour that hides walls; only its own walls and roof are not drawn)
        hd = HOUSES[hand]
        if 'porch' in hd:
            o_, u_, n_, _ln = house_frame(hd)
            a0, a1, deep = hd['porch']
            at_ = lambda s, d: (o_[0] + u_[0] * s + n_[0] * d, o_[1] + u_[1] * s + n_[1] * d)
            p = p.difference(Polygon([at_(a0, 1.0), at_(a1, 1.0), at_(a1, -deep), at_(a0, -deep)]))
        if 'clear' in hd:                   # "clear": <m> -- what of the plot lies in front of its front, this far out, goes
            o_, u_, n_, ln_ = house_frame(hd)     # (where the map's street runs over the real fronts: the house stands at the kerb)
            at_ = lambda s, d: (o_[0] + u_[0] * s + n_[0] * d, o_[1] + u_[1] * s + n_[1] * d)
            p = p.difference(Polygon([at_(-1.0, hd['clear']), at_(ln_ + 1.0, hd['clear']), at_(ln_ + 1.0, 0.0), at_(-1.0, 0.0)]))
        hand_groups.setdefault(hand, [bid, floors, []])[2].append(p)
        continue
    look = look_of(pid, floors)
    if look:                                # (the parts of one house that share a look and a height become one piece: one front, not two halves)
        look_groups.setdefault((bid, look['look'], min(floors, 5)), [look, []])[1].append(p)
        continue
    for g in (p.geoms if p.geom_type == 'MultiPolygon' else [p]):
        add_part(g, bid, floors)
for name, hd in HOUSES.items():           # "fill": [[from, to, deep], ...] -- ground behind a front that Catastro leaves out of the plot's
    if hd.get('fill') and name in hand_groups:      # parts (its front drawn metres back from the street, a porch under the floor above): a
        o_, u_, n_, ln_ = house_frame(hd)           # box of the house there, metres along its front and back from it (Calle de las Delicias 3)
        for a0, a1, deep in hd['fill']:
            pts = [(o_[0] + u_[0] * s + n_[0] * d, o_[1] + u_[1] * s + n_[1] * d) for s, d in ((a0, 0.0), (a1, 0.0), (a1, -deep), (a0, -deep))]
            hand_groups[name][2].append(Polygon(pts))
for name, hd in HOUSES.items():           # the ones that are not in Catastro at all: a box behind their front, as deep as they say
    if hd['rc'] is None:
        o_, u_, n_, ln_ = house_frame(hd)
        at_ = lambda s, d: (o_[0] + u_[0] * s + n_[0] * d, o_[1] + u_[1] * s + n_[1] * d)
        hand_groups[name] = ['HAND_' + name, hd['floors'], [Polygon([at_(0, 0), at_(ln_, 0), at_(ln_, -hd['deep']), at_(0, -hd['deep'])])]]
# The body reaches the front. A front is a line of its own (a whole row is laid on one straight line, a corner follows
# its street), and Catastro's plot seldom ends exactly on it. Where the plot stopped short of the line by more than the
# game takes for the front itself (0.6 m: casas.gd, _on_front), the game drew the plot's edge as a second front behind
# the first, which stood loose before it ("fachadas dobles", 25 November 2026). So the plot of a house drawn from its
# spec grows forward to its line wherever it lies less than FRONT_REACH behind it -- what "fill" does by hand -- but
# never over its own porch, another described house, or the roadway of the map's street (FRONT_ROAD from its line: a
# front that runs into it is a front drawn wrong, and tools/casas/frentes_al_solar.py takes it back to its plot in
# calles.json, and its neighbours with it -- MATRI_FRONTS=<file> makes this bake write what that tool reads). Left as they are: the houses whose gap
# is under FRONT_TOL all along; the ones built by a function of their own (terraces behind their gardens); the ones
# with "strip" (a yard wall on the street, the house back behind it) or "grow": 0; and a recess deeper than FRONT_SURE
# that takes only a part of the front (a porch, a stair, a yard: it may be real, and is listed).
FRONT_REACH, FRONT_SURE, FRONT_TOL, FRONT_ROAD = 3.0, 1.9, 0.5, 2.1
_own_build = set(getattr(P, 'OWN_BUILD', ()))      # (the houses a function of their own builds: the town's file names them)
def _sweep(g, vx, vz):
    """every point of g carried along (vx, vz): g, g moved, and what each of its edges sweeps on the way"""
    res = []
    for q in (g.geoms if hasattr(g, 'geoms') else [g]):
        if q.geom_type != 'Polygon' or q.is_empty: continue
        c = list(q.exterior.coords)
        res.append(q); res.append(Polygon([(x + vx, z + vz) for x, z in c]))
        for (ax, az), (bx, bz) in zip(c, c[1:]):
            s = Polygon([(ax, az), (bx, bz), (bx + vx, bz + vz), (ax + vx, az + vz)])
            if s.area > 1e-4: res.append(s.buffer(0))
    return unary_union([q for q in res if q.is_valid and not q.is_empty])
_whole = {name: shapely.make_valid(unary_union([shapely.make_valid(q).buffer(0.2, join_style=2) for q in g[2]]).buffer(-0.2, join_style=2)) for name, g in hand_groups.items()}
_names = list(_whole); _tree = STRtree([_whole[k] for k in _names])
_roadway = unary_union([LineString([npts[i] for i in r['p']]) for r in roads if len(r['p']) > 1]).buffer(FRONT_ROAD)
front_grown, front_left, front_road, front_pull = [], [], [], {}
for name in _names:
    hd = HOUSES[name]
    if name in _own_build or hd['rc'] is None or hd.get('strip') or hd.get('grow') == 0: continue
    o_, u_, n_, ln_ = house_frame(hd)
    at_ = lambda s, d: (o_[0] + u_[0] * s + n_[0] * d, o_[1] + u_[1] * s + n_[1] * d)
    def _gap(reach):
        slab = Polygon([at_(0.0, 0.0), at_(ln_, 0.0), at_(ln_, -reach), at_(0.0, -reach)])
        near = _whole[name].intersection(slab)
        if near.is_empty: return near
        g = shapely.make_valid(_sweep(near, n_[0] * reach, n_[1] * reach)).intersection(slab).difference(_whole[name])
        if 'porch' in hd:
            a0, a1, deep = hd['porch']
            g = g.difference(Polygon([at_(a0, 1.0), at_(a1, 1.0), at_(a1, -deep), at_(a0, -deep)]))
        for j in _tree.query(g):
            if _names[j] != name and _whole[_names[j]].intersects(g): g = g.difference(_whole[_names[j]].buffer(0.05, join_style=2))
        return g
    _run = lambda g, d: g.intersection(LineString([at_(0.0, -d), at_(ln_, -d)])).length
    gap = _gap(FRONT_REACH)
    if gap.is_empty: continue
    if os.environ.get('MATRI_FRONTS') and not ('porch' in hd or 'fill' in hd or 'clear' in hd):
        # the line the plot really has along this front: through the two points of its outline farthest apart along
        # it that leave nothing of the plot more than a hand's breadth ahead of the line, which is then moved out to touch
        near = _whole[name].intersection(Polygon([at_(0.0, 0.0), at_(ln_, 0.0), at_(ln_, -FRONT_SURE), at_(0.0, -FRONT_SURE)]))
        sd = [((x - o_[0]) * u_[0] + (z - o_[1]) * u_[1], (x - o_[0]) * n_[0] + (z - o_[1]) * n_[1])
              for q in (near.geoms if hasattr(near, 'geoms') else [near]) if q.geom_type == 'Polygon' for x, z in q.exterior.coords]
        sd = sorted(set((round(p, 3), round(q, 3)) for p, q in sd))
        best = None
        for i0 in range(len(sd)):
            for i1 in range(len(sd) - 1, i0, -1):
                span = sd[i1][0] - sd[i0][0]
                if span < 0.6 * ln_ or (best and span <= best[0]): break
                k = (sd[i1][1] - sd[i0][1]) / span
                lift = max(d - (sd[i0][1] + k * (p - sd[i0][0])) for p, d in sd)
                if lift <= 0.15: best = (span, sd[i0][1] + lift - k * sd[i0][0], k)
        if best:
            d0 = min(0.0, best[1]); d1 = min(0.0, best[1] + best[2] * ln_)
            if max(-d0, -d1) >= 0.25: front_pull[name] = [[r2(v) for v in at_(0.0, d0)], [r2(v) for v in at_(ln_, d1)], round(-d0, 2), round(-d1, 2), bool(gap.intersects(_roadway) and gap.intersection(_roadway).area >= 0.5)]
    if _run(gap, FRONT_TOL) < 0.3: continue      # (the plot's edge is the front, near enough: as it was)
    far = _run(gap, FRONT_SURE)
    if 0.15 * ln_ < far < 0.85 * ln_:
        gap = _gap(FRONT_SURE); front_left.append((name, round(far, 1), round(ln_, 1)))
        if gap.is_empty or _run(gap, FRONT_TOL) < 0.3: continue
    if gap.intersects(_roadway):
        front_road.append((name, round(gap.intersection(_roadway).area, 1)))
        gap = gap.difference(_roadway)
    pcs = [q for q in (gap.geoms if hasattr(gap, 'geoms') else [gap]) if q.geom_type == 'Polygon' and q.area > 0.02]
    if not pcs: continue
    deep = max(-((x - o_[0]) * n_[0] + (z - o_[1]) * n_[1]) for q in pcs for x, z in q.exterior.coords)
    for q in pcs: hand_groups[name][2].append(q.buffer(0.02, join_style=2))
    front_grown.append((name, round(sum(q.area for q in pcs), 1), round(_run(gap, FRONT_TOL), 1), round(deep, 2)))
print('fronts: %d plots grown to their front line, %.0f m2 (%d by more than 1.6 m)' % (len(front_grown), sum(q[1] for q in front_grown), sum(1 for q in front_grown if q[3] > 1.6)))
print('fronts: a deep recess over a part of the front left alone (review):', ' '.join('%s(%.1f/%.1f)' % q for q in front_left))
print('fronts: the line of the front runs into the roadway, not grown there (review):', ' '.join('%s(%.1f)' % q for q in front_road))
if os.environ.get('MATRI_FRONTS'): json.dump({'grown': front_grown, 'left': front_left, 'road': front_road, 'pull': front_pull}, open(os.environ['MATRI_FRONTS'], 'w'))
for hand, (bid, floors, pieces) in hand_groups.items():
    u = unary_union([q.buffer(0.2, join_style=2) for q in pieces]).buffer(-0.2, join_style=2)
    for g in (u.geoms if u.geom_type == 'MultiPolygon' else [u]):
        add_part(g, bid, floors, None, hand)
for (bid, name, floors), (look, pieces) in look_groups.items():
    u = unary_union([q.buffer(0.2, join_style=2) for q in pieces]).buffer(-0.2, join_style=2)
    n0 = len(parts)
    for g in (u.geoms if u.geom_type == 'MultiPolygon' else [u]):
        add_part(g, bid, floors, look)
    print('look', name, bid, 'floors', floors, ': %d parts -> %d pieces, %.0f m2' % (len(pieces), len(parts) - n0, sum(q['poly'].area for q in parts[n0:])))

# ====================== relief ======================
# The real lie of the land, from the IGN's elevation model: smoothed (the model served is stepped to the metre),
# exaggerated so that it is felt at the wheel, and a level terrace under every hand-built place. Stored as a grid of
# heights; inside a square the ground is two flat triangles split along the diagonal from its (x0, z0) corner to its
# (x1, z1) corner -- world.gd and map_data.gd do the same. Height zero is the map's origin (ZERO in the town's file).
RELIEF = float(P.RELIEF)      # times the real thing (2.5 where the country is flat; the town's file says)
GRID = 12.0           # metres between heights
SMOOTH = 25.0         # metres of blur
EDGE = 60.0           # the grid runs this far past the map
BLEND = 40.0          # a terrace eases back into the slope over this distance
_d = np.load(pueblo.MDT05)
dem, dem_x0, dem_y0, dem_cell = _d['z'].astype(float), float(_d['x0']), float(_d['y0']), float(_d['cell'])
def _blur(g, s):
    r = int(s * 3); k = np.exp(-0.5 * (np.arange(-r, r + 1) / s) ** 2); k /= k.sum()
    p = np.pad(g, r, mode='edge')
    p = np.apply_along_axis(lambda v: np.convolve(v, k, mode='valid'), 1, p)
    return np.apply_along_axis(lambda v: np.convolve(v, k, mode='valid'), 0, p)
dem = _blur(dem, SMOOTH / dem_cell)
dem_rows, dem_cols = dem.shape
_E = np.array([dem_x0, dem_x0 + dem_cols * dem_cell, dem_x0, dem_x0 + dem_cols * dem_cell, dem_x0 + dem_cols * dem_cell / 2])
_N = np.array([dem_y0, dem_y0, dem_y0 + dem_rows * dem_cell, dem_y0 + dem_rows * dem_cell, dem_y0 + dem_rows * dem_cell / 2])
_lx, _lz = utm30_to_local(_E, _N)                       # over 7 km the map's metres are a straight-line function of UTM, near enough
_A = np.column_stack([_E, _N, np.ones(5)])
_cx = np.linalg.lstsq(_A, _lx, rcond=None)[0]; _cz = np.linalg.lstsq(_A, _lz, rcond=None)[0]
_inv = np.linalg.inv(np.array([[_cx[0], _cx[1]], [_cz[0], _cz[1]]]))
def dem_at(x, z):
    en = _inv @ np.vstack([(np.asarray(x, float) - _cx[2]).ravel(), (np.asarray(z, float) - _cz[2]).ravel()])
    col = (en[0] - dem_x0) / dem_cell - 0.5; row = (dem_y0 + dem_rows * dem_cell - en[1]) / dem_cell - 0.5
    c0 = np.clip(np.floor(col).astype(int), 0, dem_cols - 2); r0 = np.clip(np.floor(row).astype(int), 0, dem_rows - 2)
    fc = np.clip(col - c0, 0, 1); fr = np.clip(row - r0, 0, 1)
    v = dem[r0, c0] * (1 - fc) * (1 - fr) + dem[r0, c0 + 1] * fc * (1 - fr) + dem[r0 + 1, c0] * (1 - fc) * fr + dem[r0 + 1, c0 + 1] * fc * fr
    return v.reshape(np.shape(x))
_pad = EDGE + GRID + 3 * SMOOTH                         # the model must hold the map, the grid's edge past it and the blur
for _x in (BOUNDS[0] - _pad, BOUNDS[1] + _pad):
    for _z in (BOUNDS[2] - _pad, BOUNDS[3] + _pad):
        _en = _inv @ np.array([_x - _cx[2], _z - _cz[2]])
        _col, _row = (_en[0] - dem_x0) / dem_cell, (dem_y0 + dem_rows * dem_cell - _en[1]) / dem_cell
        assert 0 <= _col <= dem_cols and 0 <= _row <= dem_rows, ('the elevation model does not hold the map: fetch_mdt.py with a wider MDT_UTM', _x, _z)
assert np.isfinite(dem).all(), 'the elevation model has holes'
rx0, rz0 = BOUNDS[0] - EDGE, BOUNDS[2] - EDGE
rnx = int(math.ceil((BOUNDS[1] + EDGE - rx0) / GRID)) + 1
rnz = int(math.ceil((BOUNDS[3] + EDGE - rz0) / GRID)) + 1
RX, RZ = np.meshgrid(rx0 + np.arange(rnx) * GRID, rz0 + np.arange(rnz) * GRID)
RH = dem_at(RX, RZ) * RELIEF
rpts = shapely.points(RX, RZ)
def hfun(x, z):
    """height of the ground at map points (arrays or numbers), exactly as the game will have it"""
    fx = np.clip((np.asarray(x, float) - rx0) / GRID, 0, rnx - 1.001); fz = np.clip((np.asarray(z, float) - rz0) / GRID, 0, rnz - 1.001)
    i = np.floor(fx).astype(int); j = np.floor(fz).astype(int); fx = fx - i; fz = fz - j
    a, b, c, d = RH[j, i], RH[j, i + 1], RH[j + 1, i + 1], RH[j + 1, i]
    return np.where(fx >= fz, a + fx * (b - a) + fz * (c - b), a + fz * (d - a) + fx * (c - d))
# The bed of an old stream that a street now runs along, cut a little deeper: a broad, shallow dip whose banks rise
# gently past the first row of houses; where the bed starts and where it leaves town it fades out, not ends in a pit.
# STREAMS: [{'name': part of the streets' name, 'deep': m, 'half': m}, ...]
for _st in P.STREAMS:
    _bed = [r for r in roads if _st['name'] in r['n']]
    if not _bed:
        print('stream: no street named like "%s": no bed cut' % _st['name']); continue
    arroyo = unary_union([LineString([npts[i] for i in r['p']]) for r in _bed])
    _da = shapely.distance(rpts, arroyo)
    _ends = {}
    for r in _bed:
        for i in (r['p'][0], r['p'][-1]): _ends[i] = _ends.get(i, 0) + 1
    _fade = np.ones_like(RH)
    for i, n in _ends.items():
        if n == 1:
            f = np.clip(np.hypot(RX - npts[i][0], RZ - npts[i][1]) / 110.0, 0, 1)
            _fade = np.minimum(_fade, f * f * (3 - 2 * f))
    RH -= _st.get('deep', 2.3) * _fade * 0.5 * (1 + np.cos(np.pi * np.clip(_da / _st.get('half', 46.0), 0, 1)))
RH -= float(hfun(*getattr(P, 'ZERO', (0.0, 0.0))))      # the map's origin (the door of the town hall) is height zero
pads = []
pad_list = []       # (polygon, height) of the terraces made so far
def terrace(poly, h=None):
    """levels the ground under a hand-built place (and a little way round it, so no facet of the grid tilts inside it).
    An earlier terrace is never disturbed; one too close to an earlier one to have a level of its own takes that one's."""
    d = shapely.distance(rpts, poly)
    if h is None: h = float(hfun(poly.centroid.x, poly.centroid.y))
    for q, qh in pad_list:
        if poly.distance(q) < 3 * GRID + BLEND * 0.5: h = qh
    keep = np.zeros_like(RH)
    for q, qh in pad_list:
        if qh != h: keep = np.maximum(keep, np.clip(1.0 - (shapely.distance(rpts, q) - 1.5 * GRID) / GRID, 0, 1))
    w = np.clip(1.0 - (d - 1.5 * GRID) / BLEND, 0, 1); w = w * w * (3 - 2 * w) * (1 - keep)
    RH[:] = RH * (1 - w) + h * w
    pads.append(h); pad_list.append((poly, h))
def frame_rect(o, u, n, s0, s1, d0, d1):
    return Polygon([(o[0] + u[0] * s + n[0] * d, o[1] + u[1] * s + n[1] * d) for s, d in ((s0, d0), (s1, d0), (s1, d1), (s0, d1))])
for gdef, mouth in zip(garages, garage_mouths):       # the garages: the bay and its forecourt
    n = gdef['n']; terrace(frame_rect(gdef['m'], (n[1], -n[0]), n, -gdef['left'] - 3, gdef['right'] + 3, -gdef['d'] - 2, 13))
# ...and round spots levelled by hand (a terrace bar's tables, a film set): TERRACES: [(x, z, radius), ...]
for cx_, cz_, rad in P.TERRACES:
    terrace(Point(cx_, cz_).buffer(rad))
for p in parts:     # every building stands level: its floor a little above the middle of the ground it covers
    c = np.asarray(p['poly'].exterior.coords)
    hs = hfun(c[:, 0], c[:, 1])
    p['base'] = float(hs.min() + 0.6 * (hs.max() - hs.min()))
    p['range'] = float(hs.max() - hs.min())
_rng = np.array([p['range'] for p in parts]); _ar = np.array([p['poly'].area for p in parts])
print('buildings on a slope: ground under them differs by >0.6 m: %d, >1 m: %d, >1.5 m: %d, >2 m: %d, >3 m: %d (of %d); those >1.5 m cover %.0f m2 on average'
      % ((_rng > 0.6).sum(), (_rng > 1).sum(), (_rng > 1.5).sum(), (_rng > 2).sum(), (_rng > 3).sum(), len(parts), _ar[_rng > 1.5].mean() if (_rng > 1.5).any() else 0))
print('relief %d x %d heights, %.1f to %.1f m | terraces %s' % (rnx, rnz, RH.min(), RH.max(), [round(h, 1) for h in pads]))
_gz, _gx = np.gradient(RH, GRID)
print('slopes (%%): median %.1f, 90%% under %.1f, 99%% under %.1f, steepest %.1f' % tuple(list(np.percentile(np.hypot(_gx, _gz) * 100, [50, 90, 99])) + [float(np.hypot(_gx, _gz).max() * 100)]))

# A wall is hidden or shown whole, by what stands just outside its middle (below). Where a neighbour buries only a
# part of a long wall, that is wrong for the rest of it. At each of these points the wall of the generic building that
# passes through it is cut in two, and each half is then asked on its own. WALL_CUTS: [(x, z), ...]
WALL_CUTS = list(P.WALL_CUTS)
for _q in WALL_CUTS:
    _cut = 0
    for p in parts:
        if p.get('hand'): continue
        c = list(p['poly'].exterior.coords)
        for k, ((x1, z1), (x2, z2)) in enumerate(zip(c[:-1], c[1:])):
            l2 = (x2 - x1) ** 2 + (z2 - z1) ** 2
            if l2 < 4.0: continue
            t = ((_q[0] - x1) * (x2 - x1) + (_q[1] - z1) * (z2 - z1)) / l2
            if not 1.0 < t * math.sqrt(l2) < math.sqrt(l2) - 1.0: continue
            m = (x1 + (x2 - x1) * t, z1 + (z2 - z1) * t)
            if math.dist(m, _q) > 0.15: continue
            p['poly'] = Polygon(c[:k + 1] + [m] + c[k + 1:-1], [list(h.coords) for h in p['poly'].interiors]); _cut += 1
            break
    print('a wall cut in two at (%.1f, %.1f): %d' % (_q[0], _q[1], _cut))
    assert _cut == 1, ('one wall should pass through there', _q, _cut)
# "cuts": [[x, z], ...] on a described house in calles.json: the same, for its own walls (the block above leaves
# described houses alone). A row that steps back house by house shows a metre or two of the side of each one that
# stands forward; the rest of that side is buried by the next house, and the side, asked whole by its middle, was
# hidden all along, a slot open to the sky between the two (the 1988 row of the Calle del Levante, Texturas, 29 Nov).
# Each point is where the house behind meets that side: the start of its front.
for _p in parts:
    _h = _p.get('hand')
    if not _h or _h not in HOUSES or not HOUSES[_h].get('cuts'): continue
    for _q in HOUSES[_h]['cuts']:
        c = list(_p['poly'].exterior.coords); _cut = 0
        for k, ((x1, z1), (x2, z2)) in enumerate(zip(c[:-1], c[1:])):
            l2 = (x2 - x1) ** 2 + (z2 - z1) ** 2
            if l2 < 1.0: continue
            t = ((_q[0] - x1) * (x2 - x1) + (_q[1] - z1) * (z2 - z1)) / l2
            if not 0.5 < t * math.sqrt(l2) < math.sqrt(l2) - 0.5: continue
            m = (x1 + (x2 - x1) * t, z1 + (z2 - z1) * t)
            if math.dist(m, _q) > 0.4: continue
            _p['poly'] = Polygon(c[:k + 1] + [m] + c[k + 1:-1], [list(h.coords) for h in _p['poly'].interiors]); _cut = 1
            break
        print('a wall of %s cut in two at (%.1f, %.1f): %d' % (_h, _q[0], _q[1], _cut))

polys = [p['poly'] for p in parts]
tree = STRtree(polys)
heights = np.array([p['base'] + p['h'] for p in parts])

# ---- walls: drop the ones buried inside a neighbour that is at least as tall ----
ex1, ez1, ex2, ez2, eown = [], [], [], [], []
for i, p in enumerate(parts):
    c = np.asarray(p['poly'].exterior.coords)
    for (x1, z1), (x2, z2) in zip(c[:-1], c[1:]):
        if math.hypot(x2 - x1, z2 - z1) < 0.3: continue
        ex1.append(x1); ez1.append(z1); ex2.append(x2); ez2.append(z2); eown.append(i)
ex1, ez1, ex2, ez2, eown = map(np.array, (ex1, ez1, ex2, ez2, eown))
dx, dz = ex2 - ex1, ez2 - ez1; ln = np.hypot(dx, dz)
probe = shapely.points((ex1 + ex2) / 2 + dz / ln * 0.25, (ez1 + ez2) / 2 - dx / ln * 0.25)   # just outside each wall (rings are CCW)
ei, pi = tree.query(probe, predicate='within')
hidden = np.zeros(len(ex1), dtype=bool)
ok = (pi != eown[ei]) & (heights[pi] >= heights[eown[ei]] - 0.25)
hidden[ei[ok]] = True
# Now that we know which walls show: a house takes its level from the street it faces, so that its door meets the
# pavement, whatever the ground does behind. (Then the walls are sorted out again, since the heights have moved.)
_mx, _mz = (ex1 + ex2) / 2 + dz / ln * 2.5, (ez1 + ez2) / 2 - dx / ln * 2.5
_near = road_tree.nearest(shapely.points(_mx, _mz))
_rd = shapely.distance(shapely.points(_mx, _mz), np.array(road_lines, dtype=object)[_near])
_front = (~hidden) & (ln > 2.0) & (_rd < np.array([roads[i]['w'] for i in _near]) / 2 + 5.0)
# A house built by hand on a square may have no street near enough for that (the square is ground, not a line): what of
# it lies on the front its own entry gives is its front all the same, and sets its level.
for k in np.nonzero((~hidden) & (ln > 2.0) & (~_front))[0]:
    _hd = HOUSES.get(parts[int(eown[k])].get('hand') or '')
    if not _hd or 'front' not in _hd: continue
    _fl = LineString(_hd['front'])
    if _fl.distance(Point(ex1[k], ez1[k])) < 0.6 and _fl.distance(Point(ex2[k], ez2[k])) < 0.6: _front[k] = True
_by_part = {}
for k in np.nonzero(_front)[0]:
    _by_part.setdefault(int(eown[k]), []).append(k)
_moved = 0
for i, ks in _by_part.items():
    # "base_from": [street, ...] on a house: only its walls on those streets set its level (rro_19, on the corner of the
    # Calle Rollo once that lane was redrawn, took it from a side wall on the lane, uphill, and stood 0.9 m above its door)
    _only = HOUSES.get(parts[i].get('hand') or '', {}).get('base_from')
    if _only:
        ks = [k for k in ks if roads[_near[k]]['n'] in _only] or ks
    xs = np.concatenate([np.linspace(ex1[k], ex2[k], 5) for k in ks]); zs = np.concatenate([np.linspace(ez1[k], ez2[k], 5) for k in ks])
    hs = hfun(xs, zs)
    base = float(hs.min() + 0.9 * (hs.max() - hs.min()))      # near the top of its stretch of street: a door may need a step up to it, but is never dug in
    if abs(base - parts[i]['base']) > 0.05: _moved += 1
    parts[i]['base'] = base
    parts[i]['front_range'] = float(hs.max() - hs.min())
# Where a street runs lower than its houses, on a raised pavement each side (arroyo.gd builds them): the houses on that
# stretch go up to meet them. RAISED: [{'line': [(x, z), ...], 'h0': m, 'h1': m}, ...]: its centre line and how high the
# pavements stand over the street at its two ends.
RAISED = list(getattr(P, 'RAISED', []))
_raised_n = 0
for st in RAISED:
    sl = LineString(st['line'])
    for i, ks in _by_part.items():
        mids = [Point((ex1[k] + ex2[k]) / 2, (ez1[k] + ez2[k]) / 2) for k in ks]
        best = min(mids, key=lambda q: q.distance(sl))
        if best.distance(sl) > 9.0: continue
        s_ = sl.project(best)
        if s_ < 0.5 or s_ > sl.length - 0.5: continue
        parts[i]['base'] += st['h0'] + (st['h1'] - st['h0']) * s_ / sl.length
        _raised_n += 1
print('raised pavements: %d houses lifted to meet them' % _raised_n)
# High pavements (aceras.gd): a stretch of one side of a street whose pavement stands above the roadway, and the houses
# along it stand level with it. ACERAS_ALTAS: [(street | None, 'E' | 'W' | 'N' | 'S', (x, z), (x, z), height, {options}), ...]
# options: 'fronts' (how far the floor goes at each point), 'deep', 'reach', 'steps', 'street' (a name for an unnamed one).
ACERAS_ALTAS = list(P.ACERAS_ALTAS)
def _first_wall(c, n, rings=()):
    """How far from a spot, going the way n, the first wall of a house stands (None: none within 16 m). `rings`: the
    plots of places built by hand, which are not among the houses' walls."""
    sx, sz = ex2 - ex1, ez2 - ez1
    den = n[0] * sz - n[1] * sx
    with np.errstate(divide='ignore', invalid='ignore'):
        t = ((ex1 - c[0]) * sz - (ez1 - c[1]) * sx) / den
        u = ((ex1 - c[0]) * n[1] - (ez1 - c[1]) * n[0]) / den
    ok = (np.abs(den) > 1e-9) & (t > 1.0) & (t < 16.0) & (u >= 0.0) & (u <= 1.0)
    hits = [float(t[ok].min())] if ok.any() else []
    for ring in rings:
        for (ax, az), (bx, bz) in zip(ring, ring[1:] + ring[:1]):
            d_ = n[0] * (bz - az) - n[1] * (bx - ax)
            if abs(d_) < 1e-9: continue
            t_ = ((ax - c[0]) * (bz - az) - (az - c[1]) * (bx - ax)) / d_
            u_ = ((ax - c[0]) * n[1] - (az - c[1]) * n[0]) / d_
            if 1.0 < t_ < 16.0 and 0.0 <= u_ <= 1.0: hits.append(float(t_))
    return min(hits) if hits else None
aceras = []
_aceras_n = 0
for _item in ACERAS_ALTAS:
    _name, _side, _a, _b, _h = _item[:5]
    _opt = _item[5] if len(_item) > 5 else {}
    _segs = []                                  # (a, b, node of a, node of b) for every stretch of that street
    _roads = [r for r in roads if r['n'] == _name and r['k'] == 0]
    if _name is None:                           # (a street with no name: the one that passes nearest to both spots)
        _mid = ((_a[0] + _b[0]) / 2, (_a[1] + _b[1]) / 2)
        def _off(r):
            l_ = LineString([npts[j] for j in r['p']])
            return l_.distance(Point(_a)) + l_.distance(Point(_b)) + l_.distance(Point(_mid))
        _roads = sorted([r for r in roads if r['k'] == 0 and len(r['p']) > 1], key=_off)[:1]
        _name = _opt.get('street', '')
    for r in _roads:
        for j in range(len(r['p']) - 1):
            _segs.append((r['p'][j], r['p'][j + 1]))
    if not _segs: continue
    def _near_seg(q):                               # where a spot falls on the street: (segment, fraction, point)
        best = None
        for ia, ib in _segs:
            (ax, az), (bx, bz) = npts[ia], npts[ib]
            L2 = (bx - ax) ** 2 + (bz - az) ** 2
            f = 0.0 if L2 < 1e-6 else max(0.0, min(1.0, ((q[0] - ax) * (bx - ax) + (q[1] - az) * (bz - az)) / L2))
            p_ = (ax + (bx - ax) * f, az + (bz - az) * f)
            d = math.dist(p_, q)
            if best is None or d < best[0]: best = (d, (ia, ib), f, p_)
        return best
    _ka, _kb = _near_seg(_a), _near_seg(_b)
    from shapely.ops import linemerge as _linemerge
    _line = _linemerge([LineString([npts[ia], npts[ib]]) for ia, ib in _segs])     # (the street as one line)
    if _line.geom_type != 'LineString': _line = min(_line.geoms, key=lambda g: g.distance(Point(_a)))
    _s0, _s1 = sorted((_line.project(Point(_ka[3])), _line.project(Point(_kb[3]))))
    _pts = []
    _n = max(2, int(round((_s1 - _s0) / 1.5)) + 1)
    for k in range(_n):
        s_ = _s0 + (_s1 - _s0) * k / (_n - 1)
        c_ = _line.interpolate(s_)
        _, (ia, ib), f, _p = _near_seg((c_.x, c_.y))
        (ax, az), (bx, bz) = npts[ia], npts[ib]
        t_ = np.array([bx - ax, bz - az]); t_ = t_ / max(1e-6, np.linalg.norm(t_))
        n_ = np.array([-t_[1], t_[0]])
        want = {'E': (1, 0), 'W': (-1, 0), 'N': (0, -1), 'S': (0, 1)}[_side]
        if n_[0] * want[0] + n_[1] * want[1] < 0: n_ = -n_
        top = float(hfun(np.array([_p[0]]), np.array([_p[1]]))[0]) + _h
        _pts.append([r2(_p[0]), r2(_p[1]), r2(float(n_[0])), r2(float(n_[1])), r2(top), int(ia), int(ib), r2(f)])
    if _opt.get('fronts'):                      # a ninth number at each point: how far from the middle of the street its floor goes
        _far = [_first_wall((q[0], q[1]), (q[2], q[3]), []) for q in _pts]
        if 'deep' in _opt: _far = [v if (v is not None and v <= _opt['deep']) else None for v in _far]     # (a wall seen down a gap between two houses is no front)
        _known = [k for k, v in enumerate(_far) if v is not None]
        if _known:                              # (where there is no front, a gap between two houses, as far as beside it)
            _far = np.interp(range(len(_far)), _known, [_far[k] for k in _known])
            for q, v in zip(_pts, _far): q.append(r2(float(v) + 0.5))
    aceras.append({'street': _name, 'side': _side, 'h': _h, 'w': float(_roads[0]['w']), 'pts': _pts})
    if _opt.get('steps'): aceras[-1]['steps'] = [[r2(x_), r2(z_)] for x_, z_ in _opt['steps']]
    # the houses along it: their fronts on this side, between its ends, go up to its floor
    _sl = LineString([(q[0], q[1]) for q in _pts])
    for i, ks in _by_part.items():
        tops = []
        for k in ks:
            m_ = Point((ex1[k] + ex2[k]) / 2, (ez1[k] + ez2[k]) / 2)
            s_ = _sl.project(m_)
            if s_ < 0.3 or s_ > _sl.length - 0.3: continue
            c_ = _sl.interpolate(s_)
            j_ = min(len(_pts) - 2, int(s_ / _sl.length * (len(_pts) - 1)))
            off = (m_.x - c_.x) * _pts[j_][2] + (m_.y - c_.y) * _pts[j_][3]
            if not (1.0 < off < _opt.get('reach', 12.0)): continue
            tops.append(np.interp(s_, [_sl.project(Point(q[0], q[1])) for q in _pts], [q[4] for q in _pts]))
        if tops and max(tops) > parts[i]['base']:
            parts[i]['base'] = float(max(tops))
            _aceras_n += 1
print('high pavements: %d stretches, %d parts of houses set level with them' % (len(aceras), _aceras_n))
_fr = np.array([p.get('front_range', 0.0) for p in parts])
print('houses that face a street: %d (%d took a new level from it); the street falls >0.6 m along the front of %d, >1 m of %d, >1.5 m of %d' % (len(_by_part), _moved, (_fr > 0.6).sum(), (_fr > 1).sum(), (_fr > 1.5).sum()))
heights = np.array([p['base'] + p['h'] for p in parts])
hidden = np.zeros(len(ex1), dtype=bool)
ok = (pi != eown[ei]) & (heights[pi] >= heights[eown[ei]] - 0.25)
hidden[ei[ok]] = True
walls = [[] for _ in range(N_STYLES)]   # per facade style: x1, z1, x2, z2, height, floors, tint
wall_y = [[] for _ in range(N_STYLES)]  # ...and for each of those walls, the level its building stands at
hand_edges = {}
for k in range(len(ex1)):
    if parts[eown[k]].get('hand'):
        hand_edges.setdefault(int(eown[k]), []).append([r2(ex1[k]), r2(ez1[k]), r2(ex2[k]), r2(ez2[k]), int(hidden[k]), int(_front[k])])
for k in np.nonzero(~hidden)[0]:
    p = parts[eown[k]]
    if p.get('hand') or p.get('bare'): continue
    st = p['style']
    lk = p.get('look')
    if lk and 'short' in lk and ln[k] < lk['short'][1]: st = 7 + LOOK_NAMES.index(lk['short'][0])      # (its short ends have a front of their own)
    walls[st] += [r2(ex1[k]), r2(ez1[k]), r2(ex2[k]), r2(ez2[k]), r2(p['h']), p['floors'], p['tint']]
    wall_y[st].append(r2(p['base']))
for i, name in enumerate(LOOK_NAMES):
    print('look %-16s %2d walls, %5.1f m of them' % (name, len(wall_y[7 + i]), sum(math.hypot(walls[7 + i][o + 2] - walls[7 + i][o], walls[7 + i][o + 3] - walls[7 + i][o + 1]) for o in range(0, len(walls[7 + i]), 7))))

# ---- roofs: a gable where the part is a decent rectangle, otherwise a flat tiled slab ----
roofs_gable, roofs_flat = [], []
houses = []
for name, hd in HOUSES.items():
    mine = [p for p in parts if p.get('hand') == name]
    if not mine: continue
    o_, u_, n_, ln_ = house_frame(hd)
    pieces = [{'ring': [r2(v) for xy in list(p['poly'].exterior.coords)[:-1] for v in xy], 'edges': hand_edges.get(i, [])} for i, p in enumerate(parts) if p.get('hand') == name]
    houses.append({'id': name, 'o': [r2(o_[0]), r2(o_[1])], 'u': [round(u_[0], 4), round(u_[1], 4)], 'len': r2(ln_), 'h': hd['h'],
                   'base': r2(max(p['base'] for p in mine)), 'pieces': pieces})
    print('house', name, 'front %.2f m, floor at %.2f' % (ln_, houses[-1]['base']), '(%d parts)' % len(mine))
for p in parts:
    if p.get('hand') or p.get('bare'): continue
    g = p['poly']; rect = g.minimum_rotated_rectangle
    rc = np.asarray(rect.exterior.coords)
    a, b = rc[1] - rc[0], rc[2] - rc[1]
    la, lb = float(np.hypot(*a)), float(np.hypot(*b))
    if p['style'] not in (4, 6) and la > 3 and lb > 3 and g.area / (la * lb) > 0.86 and min(la, lb) < 15:
        long_v = a if la >= lb else b
        roofs_gable.append([r2(rect.centroid.x), r2(rect.centroid.y), r2(max(la, lb)), r2(min(la, lb)), round(math.atan2(long_v[1], long_v[0]), 3), r2(p['base'] + p['h']), p['roofc']])
    else:
        roofs_flat.append([r2(p['base'] + p['h']), p['roofc'] if p['style'] not in (4, 6) else 5] + [r2(v) for xy in list(g.exterior.coords)[:-1] for v in xy])

# ---- collision: outline of every block, as seen from the street ----
blocks = unary_union([p.buffer(0.05) for p in polys])
blocks = [g for g in (blocks.geoms if blocks.geom_type == 'MultiPolygon' else [blocks])]
blocks.sort(key=lambda g: (round(g.bounds[0], 2), round(g.bounds[1], 2)))      # (west to east: the union's own order changes with what is in the town)
outlines = []
for g in blocks:
    # (from its lowest corner round: the simplifying keeps the point a ring starts at, and where the union starts each
    #  ring changes with what else is in the town -- a house built by hand a street away moved these outlines centimetres)
    ring = Polygon(g.exterior).normalize().simplify(0.3)
    if ring.geom_type == 'Polygon' and ring.area > 3: outlines.append([r2(v) for xy in list(ring.exterior.coords)[:-1] for v in xy])
block_list = [Polygon(g.exterior) for g in blocks]
# What a hand-built place stands on, where the map raises nothing: not a block of the map's, but it does narrow its
# streets and keep trees off. EXTRA_BLOCKS: [[(x, z), ...], ...]
block_list.extend(Polygon(q).buffer(0) for q in getattr(P, 'EXTRA_BLOCKS', []))
block_list.extend(place_blocks)                  # (the places that ask for it: PLACES, 'block')
block_tree = STRtree(block_list)
def building_dist(x, z):
    i = block_tree.nearest(Point(x, z)); return block_list[i].distance(Point(x, z))
clr = [r1(min(30.0, building_dist(x, z))) for x, z in npts]      # free half-width of the street at each node

# A bell tower of the game's own on a church that has no model yet: the OpenStreetMap buildings whose name holds one of
# TOWER_NAMES (none: no tower is made up).
towers = []
for w in ways:
    t = w.get('tags', {})
    if t.get('building') and len(w['nodes']) > 3 and any(q in t.get('name', '') for q in P.TOWER_NAMES):
        c = Polygon(poly_of(w)).buffer(0).centroid; towers.append([r1(c.x), r1(c.y)])

# ====================== land use + trees ======================
areas, trees = [], []   # area kinds: 0 park 1 pitch 2 vineyard 3 orchard 4 farmland 5 water; tree kinds: 0 round 1 olive 2 cypress
_old_dice = []          # the olives of the old 11 m grid: still thrown (and shuffled) so the dice of everything after come out as before
# No tree is planted where a hand-built place plants its own: NO_TREE_ZONES: [[(x, z), ...], ...]
no_tree = [Polygon(q).buffer(0) for q in P.NO_TREE_ZONES] + place_no_trees
def tree_ok(x, z, road_margin):
    if any(q.contains(Point(x, z)) for q in no_tree): return False
    d, r = road_dist(x, z)
    return d > r['w'] / 2 + road_margin and building_dist(x, z) > 2.0
for w in ways:
    t = w.get('tags', {})
    if 'highway' in t or 'building' in t or w['nodes'][0] != w['nodes'][-1]: continue
    lu, le = t.get('landuse'), t.get('leisure'); k = None
    if le in ('park', 'garden', 'playground', 'recreation_ground') or lu in ('grass', 'recreation_ground', 'meadow'): k = 0
    elif le in ('pitch', 'sports_centre'): k = 1
    elif le == 'swimming_pool': k = 5
    elif lu == 'vineyard': k = 2
    elif lu == 'orchard': k = 3
    elif lu == 'farmland': k = 4
    if k is None: continue
    pl = poly_of(w)
    if len(pl) < 4 or not all(inside(*q) for q in pl): continue
    areas.append({'k': k, 'p': [r1(v) for q in pl[:-1] for v in q]})
    if k in (0, 3):
        g = Polygon(pl).buffer(0); step = 13 if k == 0 else 11
        x0, z0, x1, z1 = g.bounds; x = x0
        while x < x1:
            z = z0
            while z < z1:
                px, pz = x + random.uniform(-2.5, 2.5), z + random.uniform(-2.5, 2.5)
                if g.contains(Point(px, pz)) and tree_ok(px, pz, 3): (trees if k == 0 else _old_dice).append([r1(px), r1(pz), 0 if k == 0 else 1])
                z += step
            x += step
random.shuffle(_old_dice)
# The olives stand on each grove's own planting grid, read off the aerial photo (tools/campo/rejillas.py ->
# godot/data/<town>/campo.json: o + i*b1 + j*b2 in metres). Every orchard (k 3), and the vineyards the photo shows are
# olives (k 2, "olivo"). Each olive carries its plot's fruit (0/1) as a fourth number: world.gd hangs olives on those
# (campo.gd's olive_fruit). No dice are thrown here: the random stream after this point is the one it always was.
# rejillas.py needs a map.json first: until campo.json is there (or if it no longer fits the map's plots) the olives of
# the old 11 m grid stand in for them.
_by_k = {2: [], 3: []}
for _ai, _a in enumerate(areas):
    if _a['k'] in _by_k: _by_k[_a['k']].append(_ai)
_grid_olives, _campo = [], None
if os.path.exists(pueblo.CAMPO):
    _campo = json.load(open(pueblo.CAMPO, encoding='utf-8'))['parcelas']
    for _pc in _campo:
        _ok = _pc['k'] in _by_k and _pc['i'] < len(_by_k[_pc['k']])
        if _ok:
            _a = areas[_by_k[_pc['k']][_pc['i']]]
            _ok = Polygon([(_a['p'][q], _a['p'][q + 1]) for q in range(0, len(_a['p']), 2)]).buffer(1.0).contains(Point(*_pc['c']))
        if not _ok:
            print('WARNING: campo.json does not fit the map (plot %s %s): run tools/campo/rejillas.py again and bake again' % (_pc['k'], _pc['i']))
            _campo = None; break
    if _campo is not None and len(_campo) != len(_by_k[2]) + len(_by_k[3]):
        print('WARNING: campo.json has %d plots and the map %d: run tools/campo/rejillas.py again and bake again' % (len(_campo), len(_by_k[2]) + len(_by_k[3])))
        _campo = None
if _campo is None:
    print('olives on the old 11 m grid: %d (no campo.json for this map yet)' % len(_old_dice))
    trees = trees + _old_dice
else:
    for _pc in _campo:
        if _pc['planta'] != 'olivo': continue
        _a = areas[_by_k[_pc['k']][_pc['i']]]
        _ring = [(_a['p'][q], _a['p'][q + 1]) for q in range(0, len(_a['p']), 2)]
        g = Polygon(_ring).buffer(0)
        (ox, oz), (ax, az), (bx, bz) = _pc['o'], _pc['b1'], _pc['b2']
        det = ax * bz - az * bx
        ij = [(((px - ox) * bz - (pz - oz) * bx) / det, ((pz - oz) * ax - (px - ox) * az) / det) for px, pz in _ring]
        i0, i1 = math.floor(min(u for u, _ in ij)), math.ceil(max(u for u, _ in ij))
        j0, j1 = math.floor(min(v for _, v in ij)), math.ceil(max(v for _, v in ij))
        for i in range(i0, i1 + 1):
            for j in range(j0, j1 + 1):
                px, pz = ox + i * ax + j * bx, oz + i * az + j * bz
                if g.contains(Point(px, pz)) and tree_ok(px, pz, 3): _grid_olives.append([r1(px), r1(pz), 1, int(_pc['fruto'])])
    print('olives on their groves\' grids: %d (the old 11 m grid had %d)' % (len(_grid_olives), len(_old_dice)))
    trees = trees + _grid_olives
# A few street trees where a street is wide enough to have them. STREET_TREES: (xmin, xmax, zmin, zmax, tries): the box
# of the town itself; not given, the box that holds nineteen in twenty of its buildings, 520 tries per km2.
_st = P.STREET_TREES
if _st is None:
    _c = np.array([(q.centroid.x, q.centroid.y) for q in polys])
    _x0, _x1 = np.percentile(_c[:, 0], [2.5, 97.5]); _z0, _z1 = np.percentile(_c[:, 1], [2.5, 97.5])
    _st = (float(_x0), float(_x1), float(_z0), float(_z1), int(round(520 * (_x1 - _x0) * (_z1 - _z0) / 1e6)))
    print("street trees: no box given, taken from the buildings (it moves when they change: fix it in the town's file) STREET_TREES =", repr(_st))
for _ in range(_st[4]):
    x, z = random.uniform(_st[0], _st[1]), random.uniform(_st[2], _st[3])
    d, r = road_dist(x, z)
    if r['k'] == 0 and r['w'] / 2 + 0.8 < d < r['w'] / 2 + 2.5 and building_dist(x, z) > 2.5 and not any(q.contains(Point(x, z)) for q in no_tree): trees.append([r1(x), r1(z), random.choice([0, 0, 2])])

trees = [t for t in trees if not any(m.contains(Point(t[0], t[1])) for m in garage_mouths)]      # nothing growing in a garage doorway
# Trees taken out one by one (NO_TREES: [(x, z), ...]) and planted by hand (EXTRA_TREES: [[x, z, kind], ...])
trees = [t for t in trees if not any(abs(t[0] - x) < 0.6 and abs(t[1] - z) < 0.6 for x, z in P.NO_TREES)]
trees += [list(t) for t in P.EXTRA_TREES]

# Named places, as the map's source has them and inside the map: a point, or the middle of an outline. Not the town's
# own name, nor rivers (a line), nor streets.
pois = []
for e in els:
    t = e.get('tags', {})
    if e['type'] not in ('node', 'way') or 'name' not in t or 'highway' in t or 'waterway' in t: continue
    if t.get('place') in ('village', 'town', 'city') or not t['name'].strip(' -'): continue
    if e['type'] == 'node': x, z = proj(e['lat'], e['lon'])
    else:
        pl = poly_of(e); x = sum(q[0] for q in pl) / len(pl); z = sum(q[1] for q in pl) / len(pl)
    if not inside(x, z): continue
    pois.append({'n': t['name'], 't': t.get('amenity') or t.get('shop') or t.get('man_made') or t.get('leisure') or t.get('tourism') or t.get('historic')
                 or t.get('office') or t.get('place') or t.get('building') or '', 'x': r1(x), 'z': r1(z)})

# The frames of the places built by hand that the game's scripts look up in map.json (they came with the game from
# Matritellus): an empty one means "not in this town", and so they all are unless the town's file gives one (PLACES).
PLACE_KEYS = ('townhall', 'coop', 'church', 'salud', 'petril', 'molino', 'toros', 'puente', 'calasanz', 'caridad', 'santaana', 'mercamona',
              'masahorro', 'noche', 'merkocarry', 'correos', 'cultura', 'sebastian', 'cristobal', 'polideportivo', 'estacion', 'veterinario',
              'cristoprado', 'residencia', 'colegio', 'cuartel', 'almazara', 'rize', 'cuevas', 'travesia', 'sorpasso')
places = {k: {} for k in PLACE_KEYS}
places.update(place_frames)                      # (as worked out above, with the buildings)

out = {'bounds': list(BOUNDS), 'nodes': [r1(v) for q in npts for v in q], 'clr': clr, 'roads': roads, 'areas': areas, 'trees': trees, 'pois': pois,
       'walls': walls, 'roofs_gable': roofs_gable, 'roofs_flat': roofs_flat, 'outlines': outlines, 'towers': towers, 'garages': garages}
out.update(places)
out.update({'aceras': aceras, 'raised': [{'line': [list(q) for q in st['line']], 'h0': st['h0'], 'h1': st['h1']} for st in RAISED],
            'wall_y': wall_y, 'looks': LOOK_NAMES, 'houses': houses,
            'relief': {'g': GRID, 'x0': rx0, 'z0': rz0, 'nx': rnx, 'nz': rnz, 'h': [int(round(v * 100)) for v in RH.ravel()]}})
assert np.isfinite(RH).all() and all(math.isfinite(v) for v in out['nodes']), 'a height or a point of the map is not a number'
path = pueblo.MAP
assert os.path.normcase(os.path.abspath(path)) != os.path.normcase(os.path.abspath(os.path.join(HERE, '..', 'godot', 'data', 'map.json'))), 'not over the game\'s own map.json'
os.makedirs(os.path.dirname(path), exist_ok=True)
with open(path, 'w', encoding='utf-8') as f:
    json.dump(out, f, ensure_ascii=False, separators=(',', ':'))

res_clr = sorted(clr[i] for r in roads if r['h'] == 'residential' for i in r['p'])
print('parts', len(parts), 'of', len(raw), '| walls', sum(len(w) for w in walls) // 7, 'hidden', int(hidden.sum()),
      '| gable roofs', len(roofs_gable), 'flat', len(roofs_flat), '| blocks', len(outlines), 'outline pts', sum(len(o) for o in outlines) // 2)
print('trees', len(trees), '| pois', len(pois), '| towers', towers, '| bytes', os.path.getsize(path), '->', os.path.normpath(path))
print('residential street half-clearance (m): min %.1f  10%% %.1f  median %.1f  90%% %.1f' % (res_clr[0], res_clr[len(res_clr) // 10], res_clr[len(res_clr) // 2], res_clr[len(res_clr) * 9 // 10]))
