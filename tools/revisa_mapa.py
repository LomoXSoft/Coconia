"""Checks a baked town without Godot, and draws it from above.

    python tools/revisa_mapa.py            (the town of tools/pueblo.py; exit code 1 if a check fails)

  - godot/data/<town>/map.json against the game's own godot/data/map.json (the reference: Madridejos, as it came from
    Matritellus): the same keys with the same kinds of values, no NaN or infinity anywhere, every index in range, the
    streets one network, everything inside the map's bounds, the relief under all of it and zero at the origin;
  - campo.json and sierras.json, if they are there, against the map and against the reference's;
  - tools/<town>_vista.png (the whole map) and tools/<town>_vista_pueblo.png (the town, with its street names):
    relief, fields, streets, buildings, trees and named places;
  - tools/datos/<town>/informe_mapa.md: what whoever joins the map to the game needs (size, counts, what is empty,
    a house to start in, named places, the roads out of town, the streets by name).
"""
import collections, json, math, os, re, sys, zipfile
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from shapely.geometry import Polygon, LineString, Point
from shapely.ops import unary_union

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pueblo

REF = os.path.join(HERE, '..', 'godot', 'data', 'map.json')
REF_SIERRAS = os.path.join(HERE, '..', 'godot', 'data', 'sierras.json')
SLUG = os.path.basename(os.path.normpath(pueblo.SALIDA))
fails, notes = [], []

def check(ok, what, detail=''):
    print('%s  %s%s' % ('ok   ' if ok else 'FALLA', what, (' -- ' + detail) if detail else ''))
    if not ok: fails.append(what + ((' -- ' + detail) if detail else ''))
    return ok

def load(path):
    bad = []
    d = json.load(open(path, encoding='utf-8'), parse_constant=lambda s: bad.append(s) or 0.0)
    return d, bad

def kind(v):
    return 'num' if isinstance(v, (int, float)) and not isinstance(v, bool) else type(v).__name__

def numbers(v):
    if isinstance(v, dict):
        for q in v.values(): yield from numbers(q)
    elif isinstance(v, list):
        for q in v: yield from numbers(q)
    elif isinstance(v, float):
        yield v

# ---------------------------------------------------------------- the checks
def revisa():
    m, bad = load(pueblo.MAP)
    ref, _ = load(REF)
    print('mapa:       %s (%d KB)' % (os.path.normpath(pueblo.MAP), os.path.getsize(pueblo.MAP) // 1024))
    print('referencia: %s' % os.path.normpath(REF))
    check(not bad, 'sin NaN ni infinitos en el JSON', ', '.join(sorted(set(bad))))
    check(all(math.isfinite(v) for v in numbers(m)), 'todos los números son finitos')
    # keys and kinds
    own = set(pueblo.P.PLACES)                   # (the frames of the town's own places: the game's scripts for them read what the town's file gives)
    extra = set(m) - set(ref)
    check(set(ref) <= set(m) and extra <= own, 'las claves de la referencia (%d)%s' % (len(ref), ' y los lugares propios del pueblo' if own else ''),
          'faltan %s; sobran %s' % (sorted(set(ref) - set(m)), sorted(extra - own)) if not (set(ref) <= set(m) and extra <= own) else ', '.join(sorted(extra)))
    wrong = ['%s: %s, no %s' % (k, kind(m[k]), kind(ref[k])) for k in ref if k in m and kind(m[k]) != kind(ref[k])]
    check(not wrong, 'cada clave del mismo tipo que en la referencia', '; '.join(wrong))
    def inner(a, b, path, out):                  # a list's items (or a dict's values) of the same kinds as the reference's
        if isinstance(b, list) and b and isinstance(a, list) and a:
            ka, kb = {kind(q) for q in a}, {kind(q) for q in b}
            if not ka <= kb: out.append('%s: %s, no %s' % (path, sorted(ka), sorted(kb)))
            elif kb == {'dict'}:
                keys = set().union(*[set(q) for q in b])
                extra = set().union(*[set(q) for q in a]) - keys
                if extra: out.append('%s: claves de más %s' % (path, sorted(extra)))
                need = set.intersection(*[set(q) for q in b]) - set.intersection(*[set(q) for q in a])
                if need: out.append('%s: faltan claves %s' % (path, sorted(need)))
        elif isinstance(b, dict) and isinstance(a, dict) and a:
            for k in b:
                if k in a and kind(a[k]) != kind(b[k]): out.append('%s.%s: %s, no %s' % (path, k, kind(a[k]), kind(b[k])))
            if set(a) - set(b): out.append('%s: claves de más %s' % (path, sorted(set(a) - set(b))))
    deep = []
    for k in ref:
        if k in m and k not in own: inner(m[k], ref[k], k, deep)
    check(not deep, 'listas y marcos con la misma forma por dentro', '; '.join(deep))
    check(set(m['relief']) == set(ref['relief']), 'el relieve con las mismas claves', str(sorted(m['relief'])))
    empty = sorted(k for k in ref if k in m and isinstance(m[k], (dict, list)) and not m[k] and ref[k])
    notes.append(('vacias', empty))
    # sizes and indices
    n = len(m['nodes']) // 2
    b = m['bounds']
    check(len(m['nodes']) % 2 == 0 and len(m['clr']) == n, 'un hueco libre (clr) por nodo', '%d nodos, %d clr' % (n, len(m['clr'])))
    check(all(len(r['p']) > 1 and all(0 <= i < n for i in r['p']) for r in m['roads']), 'las calles apuntan a nodos que existen')
    check(all(set(r) <= {'w', 'k', 'h', 'n', 'p', 'ow', 'paved', 'narrow'} and {'w', 'k', 'h', 'n', 'p'} <= set(r) for r in m['roads']), 'cada calle con sus campos (w, k, h, n, p)')
    check(len(m['walls']) == len(m['wall_y']) == 7 + len(m['looks']), 'un grupo de muros por estilo de fachada (7 + looks)',
          '%d grupos, %d looks; la referencia %d y %d' % (len(m['walls']), len(m['looks']), len(ref['walls']), len(ref['looks'])))
    check(all(len(w) % 7 == 0 and len(w) // 7 == len(y) for w, y in zip(m['walls'], m['wall_y'])), 'muros de 7 números y una cota por muro')
    check(all(len(q) == 7 for q in m['roofs_gable']) and all(len(q) >= 8 and len(q) % 2 == 0 for q in m['roofs_flat']), 'tejados bien formados')
    check(all(len(q) >= 6 and len(q) % 2 == 0 for q in m['outlines']), 'contornos de manzana bien formados')
    check(all(len(t) in (3, 4) for t in m['trees']), 'árboles de 3 o 4 números')
    check(all(a['k'] in (0, 1, 2, 3, 4, 5) and len(a['p']) >= 6 and len(a['p']) % 2 == 0 for a in m['areas']), 'parcelas con tipo conocido y contorno')
    R = m['relief']
    check(len(R['h']) == R['nx'] * R['nz'], 'la rejilla del relieve completa', '%d x %d' % (R['nx'], R['nz']))
    check(R['x0'] <= b[0] and R['z0'] <= b[2] and R['x0'] + (R['nx'] - 1) * R['g'] >= b[1] and R['z0'] + (R['nz'] - 1) * R['g'] >= b[3], 'el relieve cubre todo el mapa')
    H = np.array(R['h'], float).reshape(R['nz'], R['nx']) / 100.0
    def h(x, z):
        fx = min(max((x - R['x0']) / R['g'], 0), R['nx'] - 1.001); fz = min(max((z - R['z0']) / R['g'], 0), R['nz'] - 1.001)
        i, j = int(fx), int(fz); fx -= i; fz -= j
        a_, b_, c_, d_ = H[j, i], H[j, i + 1], H[j + 1, i + 1], H[j + 1, i]
        return a_ + fx * (b_ - a_) + fz * (c_ - b_) if fx >= fz else a_ + fz * (d_ - a_) + fx * (c_ - d_)
    z0 = getattr(pueblo.P, 'ZERO', (0.0, 0.0))
    check(abs(h(*z0)) < 0.02, 'cota cero en el origen (la puerta del ayuntamiento)', '%.3f m' % h(*z0))
    # bounds
    def out_of(xs, zs, pad=0.0):
        return sum(1 for x, z in zip(xs, zs) if not (b[0] - pad <= x <= b[1] + pad and b[2] - pad <= z <= b[3] + pad))
    used = sorted({i for r in m['roads'] for i in r['p']})
    check(out_of([m['nodes'][2 * i] for i in used], [m['nodes'][2 * i + 1] for i in used]) == 0, 'las calles dentro de los límites')
    check(out_of([t[0] for t in m['trees']], [t[1] for t in m['trees']]) == 0, 'los árboles dentro de los límites')
    check(out_of([p['x'] for p in m['pois']], [p['z'] for p in m['pois']]) == 0, 'los lugares con nombre dentro de los límites')
    check(all(out_of(a['p'][0::2], a['p'][1::2]) == 0 for a in m['areas']), 'las parcelas dentro de los límites')
    PAD = 60.0                                   # a building whose middle is inside may reach past the edge: the relief goes that far
    wx = [v for w in m['walls'] for v in w[0::7] + w[2::7]]; wz = [v for w in m['walls'] for v in w[1::7] + w[3::7]]
    check(out_of(wx, wz, PAD) == 0, 'los muros dentro de los límites (hasta %d m fuera, donde aún hay relieve)' % PAD, '%d fuera' % out_of(wx, wz, PAD))
    check(all(out_of(q[0::2], q[1::2], PAD) == 0 for q in m['outlines']), 'las manzanas dentro de los límites (lo mismo)')
    check(out_of([q[0] for q in m['roofs_gable']], [q[1] for q in m['roofs_gable']], PAD) == 0, 'los tejados dentro de los límites (lo mismo)')
    # one network of streets
    par = list(range(n))
    def find(a):
        while par[a] != a:
            par[a] = par[par[a]]; a = par[a]
        return a
    for r in m['roads']:
        for a_, b_ in zip(r['p'], r['p'][1:]): par[find(a_)] = find(b_)
    def length(r): return sum(math.dist(m['nodes'][2 * a_:2 * a_ + 2], m['nodes'][2 * b_:2 * b_ + 2]) for a_, b_ in zip(r['p'], r['p'][1:]))
    nets = collections.defaultdict(float)
    for r in m['roads']: nets[find(r['p'][0])] += length(r)
    total = sum(nets.values()); main = max(nets.values())
    check(len(nets) == 1, 'las calles forman una sola red', '%d redes; la principal %.1f %% de %.1f km' % (len(nets), 100 * main / total, total / 1000))
    cars = collections.defaultdict(float)
    par = list(range(n))
    for r in m['roads']:
        if r['k'] == 0:
            for a_, b_ in zip(r['p'], r['p'][1:]): par[find(a_)] = find(b_)
    for r in m['roads']:
        if r['k'] == 0: cars[find(r['p'][0])] += length(r)
    check(len(cars) == 1, 'las calles de coches (k 0), por sí solas, una sola red', '%d redes; la principal %.1f %% de %.1f km' % (len(cars), 100 * max(cars.values()) / sum(cars.values()), sum(cars.values()) / 1000))
    # houses: a house listed in "houses" is drawn only by casas.gd from a spec; a town without specs must list none
    if not pueblo.P.HOUSES:
        check(m['houses'] == [], 'ninguna casa a mano: todas salen por el camino automático', '%d en "houses"' % len(m['houses']))
    else:
        # the map draws no wall and no roof of a house built by hand, so each must be whole here and have its line in the game
        want, got = set(pueblo.P.HOUSES), [q.get('id') for q in m['houses']]
        check(set(got) == want and len(got) == len(want), 'las casas a mano del pueblo, todas en el mapa y una vez', '%d en el fichero del pueblo y calles.json, %d en el mapa%s' % (
            len(want), len(got), ('; faltan: ' + ', '.join(sorted(want - set(got)))) if want - set(got) else ''))
        badh = []
        for q in m['houses']:
            hd = pueblo.P.HOUSES.get(q.get('id'))
            okh = set(q) == set(ref['houses'][0]) and hd is not None and len(q['pieces']) >= 1
            if okh:
                (lx, lz), (rx, rz) = hd['front']
                ln_ = math.dist((lx, lz), (rx, rz))
                okh = (math.dist(q['o'], (lx, lz)) < 0.02 and abs(q['len'] - ln_) < 0.02 and abs(math.hypot(*q['u']) - 1) < 1e-3 and q['h'] == hd['h']
                       and math.dist((q['o'][0] + q['u'][0] * q['len'], q['o'][1] + q['u'][1] * q['len']), (rx, rz)) < 0.05)
                fronts = 0.0
                for pc in q['pieces']:
                    okh = okh and set(pc) == {'ring', 'edges'} and len(pc['ring']) >= 6 and len(pc['ring']) % 2 == 0 and all(len(e) == 6 for e in pc['edges'])
                    okh = okh and Polygon(list(zip(pc['ring'][0::2], pc['ring'][1::2]))).is_valid
                    fronts += sum(math.dist(e[0:2], e[2:4]) for e in pc['edges'] if e[5] == 1)
                okh = okh and fronts > 0.5 * ln_            # (what of it gives on to its street: without it the game has no front to draw)
                okh = okh and abs(q['base'] - h(*q['o'])) < 3.0     # (its floor near the ground at its front)
            if not okh: badh.append(str(q.get('id')))
        check(not badh, 'cada casa a mano entera: frente, altura, piezas y suelo', ', '.join(badh) if badh else '%d casas' % len(m['houses']))
        # ...and its line: casas.gd builds a house from a function of its own (_<id>), its SPECS or scripts/casas_calles.gd;
        # with none of them it draws nothing, and the house is a hole in the street that cannot be walked into
        gd = os.path.join(HERE, '..', 'godot', 'scripts')
        src = ''.join(open(os.path.join(gd, f), encoding='utf-8').read() for f in ('casas.gd', 'casas_calles.gd') if os.path.exists(os.path.join(gd, f)))
        bare = sorted(i for i in got if i and not re.search(r'(?m)^\s*"%s"\s*:|^func _%s\(' % (re.escape(i), re.escape(i)), src))
        check(not bare, 'cada casa a mano con su línea en el juego (sin ella no se dibuja: un hueco en la calle)', ('sin línea: ' + ', '.join(bare)) if bare else '%d casas' % len(got))
    # the places built by hand: a frame each, their ground inside the map and free of the map's trees; and of the plots a
    # script of the game's raises, no wall and no roof in the map, and the plot still inside a block
    if own:
        badp = []
        shapes = {}
        for k in sorted(own):
            f = m.get(k)
            if not isinstance(f, dict) or not f: badp.append(k + ': sin marco'); continue
            rings = ([f['ring']] if 'ring' in f else []) + [q['ring'] for q in f.get('parts', [])]
            if not all(len(r) >= 6 and len(r) % 2 == 0 and all(b[0] <= x <= b[1] and b[2] <= z <= b[3] for x, z in zip(r[0::2], r[1::2])) for r in rings):
                badp.append(k + ': un contorno mal formado o fuera del mapa'); continue
            if rings: shapes[k] = unary_union([Polygon(list(zip(r[0::2], r[1::2]))).buffer(0) for r in rings])
            if 'u' in f and abs(math.hypot(*f['u']) - 1) > 1e-3: badp.append(k + ': u no es un vector unidad')
            if 'parts' in f and 'o' in f:
                box = Polygon([(f['o'][0] + f['u'][0] * s_ + f['v'][0] * t_, f['o'][1] + f['u'][1] * s_ + f['v'][1] * t_) for s_, t_ in ((0, 0), (f['len'], 0), (f['len'], f['wid']), (0, f['wid']))])
                if not box.buffer(0.1).contains(shapes[k]): badp.append(k + ': el rectángulo no contiene la parcela')
        check(not badp, 'cada lugar a mano con su marco: %s' % ', '.join(sorted(own)), '; '.join(badp))
        inside_ = [(k, t[:2]) for k, g in shapes.items() if pueblo.P.PLACES[k].get('no_trees') for t in m['trees'] if g.contains(Point(t[0], t[1]))]
        check(not inside_, 'ningún árbol del mapa dentro de los lugares a mano', str(inside_[:5]))
    if pueblo.P.BARE_BUILDINGS:
        cat_ = catastro()
        bare = unary_union([Polygon(utm_to_game(cat_[rc]['utm'])).buffer(0) for rc in pueblo.P.BARE_BUILDINGS if rc in cat_])
        near = bare.buffer(0.3)                  # (a wall of it: both its ends on the plot. A taller neighbour's party wall would count too: none so far)
        nw = sum(1 for st in m['walls'] for o in range(0, len(st), 7) if near.contains(LineString([(st[o], st[o + 1]), (st[o + 2], st[o + 3])])))
        nr = sum(1 for q in m['roofs_gable'] if bare.contains(Point(q[0], q[1]))) + sum(1 for q in m['roofs_flat'] if bare.contains(Polygon(list(zip(q[2::2], q[3::2]))).representative_point()))
        blocks_ = unary_union([Polygon(list(zip(o[0::2], o[1::2]))).buffer(0) for o in m['outlines']])
        check(nw == 0 and nr == 0 and not bare.is_empty and blocks_.buffer(0.5).contains(bare), 'las parcelas que levanta el juego (%s): sin muros ni tejados del mapa, y siguen siendo manzana' % ', '.join(sorted(pueblo.P.BARE_BUILDINGS)),
              '%d muros, %d tejados' % (nw, nr))
    # campo.json
    if os.path.exists(pueblo.CAMPO):
        c, badc = load(pueblo.CAMPO)
        by = {2: [a for a in m['areas'] if a['k'] == 2], 3: [a for a in m['areas'] if a['k'] == 3]}
        okc = not badc and len(c['parcelas']) == len(by[2]) + len(by[3])
        for p in c['parcelas']:
            a = by.get(p['k'], [])[p['i']] if p['i'] < len(by.get(p['k'], [])) else None
            okc = okc and a is not None and Polygon(list(zip(a['p'][0::2], a['p'][1::2]))).buffer(1.0).contains(Point(*p['c']))
            okc = okc and all(math.isfinite(v) for v in p['o'] + p['b1'] + p['b2']) and abs(p['b1'][0] * p['b2'][1] - p['b1'][1] * p['b2'][0]) > 0.5
        check(okc, 'campo.json casa con las viñas y olivares del mapa', '%d parcelas, %d en el mapa' % (len(c['parcelas']), len(by[2]) + len(by[3])))
        check(any(len(t) == 4 for t in m['trees']), 'los olivos del mapa están en sus rejillas (cuarto número)')
        notes.append(('campo', collections.Counter((p['planta'], p['src']) for p in c['parcelas'])))
    else:
        notes.append(('campo', None))
    # sierras.json
    if os.path.exists(pueblo.SIERRAS):
        s, bads = load(pueblo.SIERRAS); rs, _ = load(REF_SIERRAS)
        check(not bads and set(s) == set(rs) and all(kind(s[k]) == kind(rs[k]) for k in rs), 'sierras.json con las claves y tipos de la referencia')
        check(s['x0'] < b[0] and s['x1'] > b[1] and s['z0'] < b[2] and s['z1'] > b[3], 'sierras.json rodea el mapa', '%.0f km a cada lado' % ((s['x1'] - s['x0']) / 2000))
        notes.append(('hitos', collections.Counter(q[0] for q in s['hitos'])))
    return m, ref, h

# ---------------------------------------------------------------- the pictures
def font(size):
    for f in ('C:/Windows/Fonts/segoeui.ttf', 'C:/Windows/Fonts/arial.ttf', '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'):
        if os.path.exists(f): return ImageFont.truetype(f, size)
    return ImageFont.load_default()

AREA_COL = {0: (150, 196, 120), 1: (120, 180, 130), 2: (176, 190, 128), 3: (160, 172, 118), 4: (214, 200, 158), 5: (120, 170, 220)}
AREA_NAME = {0: 'parque', 1: 'pista deportiva', 2: 'viña', 3: 'olivar', 4: 'labor', 5: 'agua'}

def vista(m, box, scale, path, names):
    """box: xmin, xmax, zmin, zmax in metres; scale: pixels per metre"""
    x0, x1, z0, z1 = box
    W, Hh = int((x1 - x0) * scale), int((z1 - z0) * scale)
    R = m['relief']
    G = np.array(R['h'], float).reshape(R['nz'], R['nx']) / 100.0
    # the relief: tint by height, shaded from the north-west
    gz, gx = np.gradient(G, R['g'])
    shade = np.clip(0.86 + 1.5 * (-gx - gz) / math.sqrt(2), 0.62, 1.0)
    t = np.clip((G - G.min()) / max(1e-6, G.max() - G.min()), 0, 1)[..., None]
    low, high = np.array([226, 222, 196.0]), np.array([190, 160, 120.0])
    rgb = np.clip((low + (high - low) * t) * shade[..., None], 0, 255).astype('uint8')
    full = Image.fromarray(rgb).resize((int((R['nx'] - 1) * R['g'] * scale), int((R['nz'] - 1) * R['g'] * scale)), Image.BICUBIC)
    im = Image.new('RGB', (W, Hh), (230, 226, 200))
    im.paste(full, (int((R['x0'] - x0) * scale), int((R['z0'] - z0) * scale)))
    d = ImageDraw.Draw(im, 'RGBA')
    def P(x, z): return ((x - x0) * scale, (z - z0) * scale)
    for a in m['areas']:
        d.polygon([P(x, z) for x, z in zip(a['p'][0::2], a['p'][1::2])], fill=AREA_COL[a['k']] + (150,), outline=(110, 120, 80, 200))
    # contour lines every 5 m (10 m on the whole map), from the grid
    step = 5.0 if scale >= 1.5 else 10.0
    big = np.asarray(Image.fromarray(G.astype('float32')).resize(full.size, Image.BILINEAR))
    lv = np.floor(big / step)
    edge = np.zeros(big.shape, bool)
    edge[:-1, :] |= lv[:-1, :] != lv[1:, :]; edge[:, :-1] |= lv[:, :-1] != lv[:, 1:]
    lines = Image.new('RGBA', full.size, (0, 0, 0, 0))
    lines.putalpha(Image.fromarray((edge * 70).astype('uint8')))
    im.paste((120, 90, 60), (int((R['x0'] - x0) * scale), int((R['z0'] - z0) * scale)), lines)
    d = ImageDraw.Draw(im, 'RGBA')
    for tr in m['trees']:
        x, z = P(tr[0], tr[1]); r = max(1.0, 1.6 * scale)
        d.ellipse([x - r, z - r, x + r, z + r], fill=((96, 120, 70, 220) if tr[2] == 1 else (40, 110, 50, 230) if tr[2] == 0 else (20, 70, 40, 240)))
    nodes = m['nodes']
    order = {'track': 0, 'path': 0, 'footway': 0, 'pedestrian': 1, 'service': 1}
    for casing in (True, False):
        for r in sorted(m['roads'], key=lambda r: order.get(r['h'], 2 + r['w'])):
            pts = [P(nodes[2 * i], nodes[2 * i + 1]) for i in r['p']]
            w = max(1, int(round(r['w'] * scale)))
            if r['k'] == 1: col = (150, 110, 70, 255) if casing else (205, 175, 130, 255)
            elif r['k'] == 2: col = (130, 130, 130, 255) if casing else (235, 225, 205, 255)
            elif r['h'] in ('motorway', 'motorway_link'): col = (90, 60, 60, 255) if casing else (228, 130, 110, 255)
            elif r['h'] in ('primary', 'secondary', 'secondary_link', 'tertiary', 'tertiary_link'): col = (110, 90, 40, 255) if casing else (250, 226, 140, 255)
            else: col = (110, 110, 110, 255) if casing else (255, 255, 255, 255)
            d.line(pts, fill=col, width=w + 2 if casing else w, joint='curve')
    for q in m['roofs_flat']:
        d.polygon([P(x, z) for x, z in zip(q[2::2], q[3::2])], fill=(176, 108, 84, 255) if q[1] != 5 else (150, 150, 160, 255))
    for cx, cz, ln, wd, ang, _top, _c in m['roofs_gable']:
        ux, uz = math.cos(ang) * ln / 2, math.sin(ang) * ln / 2; vx, vz = -math.sin(ang) * wd / 2, math.cos(ang) * wd / 2
        d.polygon([P(cx + ux + vx, cz + uz + vz), P(cx - ux + vx, cz - uz + vz), P(cx - ux - vx, cz - uz - vz), P(cx + ux - vx, cz + uz - vz)], fill=(190, 104, 74, 255))
        d.line([P(cx + ux, cz + uz), P(cx - ux, cz - uz)], fill=(120, 60, 40, 255), width=1)
    for q in m['houses']:                       # the houses built by hand: no roof of theirs is in the map, so their plots, in blue
        for pc in q['pieces']:
            d.polygon([P(x, z) for x, z in zip(pc['ring'][0::2], pc['ring'][1::2])], fill=(92, 128, 196, 255))
            for e in pc['edges']:
                if e[5] == 1: d.line([P(e[0], e[1]), P(e[2], e[3])], fill=(255, 235, 90, 255), width=max(2, int(round(0.5 * scale))))
    for q in m['outlines']:
        pts = [P(x, z) for x, z in zip(q[0::2], q[1::2])]
        d.line(pts + pts[:1], fill=(70, 40, 30, 255), width=1)
    for k in pueblo.P.PLACES:                   # the places built by hand: their ground and their plots, in purple
        f = m.get(k) or {}
        for r in ([f['ring']] if 'ring' in f else []) + [q['ring'] for q in f.get('parts', [])]:
            pts = [P(x, z) for x, z in zip(r[0::2], r[1::2])]
            d.line(pts + pts[:1], fill=(150, 40, 170, 255), width=max(1, int(round(0.4 * scale))))
    f_small, f_mid, f_big = font(max(10, int(6.5 * scale + 4))), font(max(12, int(8 * scale + 5))), font(max(20, int(14 * scale + 12)))
    def label(x, z, s, f, fill=(20, 20, 20, 255), anchor='mm'):
        px, pz = P(x, z)
        d.text((px, pz), s, font=f, fill=fill, anchor=anchor, stroke_width=2, stroke_fill=(255, 255, 255, 230))
    if names:
        best = {}
        for r in m['roads']:
            if not r['n']: continue
            L = sum(math.dist(nodes[2 * a:2 * a + 2], nodes[2 * b:2 * b + 2]) for a, b in zip(r['p'], r['p'][1:]))
            if L > best.get(r['n'], (0, None))[0]: best[r['n']] = (L, r)
        for name, (L, r) in best.items():
            i = r['p'][len(r['p']) // 2]
            if x0 < nodes[2 * i] < x1 and z0 < nodes[2 * i + 1] < z1:
                label(nodes[2 * i], nodes[2 * i + 1], re.sub(r'^(Calle|Avenida|Travesía|Plaza|Camino|Carril|Cuesta|Glorieta) (de la |de las |del |de los |de )?', lambda q: {'Calle': '', 'Avenida': 'Av. ', 'Travesía': 'Tr. ', 'Plaza': 'Pl. ', 'Camino': 'Cº ', 'Carril': 'Carril ', 'Cuesta': 'Cuesta ', 'Glorieta': 'Gta. '}[q.group(1)], name), f_small, (60, 60, 60, 255))
    for p in m['pois']:
        if not (x0 < p['x'] < x1 and z0 < p['z'] < z1): continue
        px, pz = P(p['x'], p['z'])
        d.ellipse([px - 4, pz - 4, px + 4, pz + 4], fill=(200, 30, 30, 255), outline=(255, 255, 255, 255))
        s = p['n'] if len(p['n']) < 34 else p['n'][:32] + '…'
        d.text((px + 7, pz), s, font=f_mid, fill=(150, 20, 20, 255) if p['t'] != 'locality' else (90, 70, 30, 255), anchor='lm', stroke_width=2, stroke_fill=(255, 255, 255, 230))
    # the origin, the scale, the north and what it is
    ox, oz = P(0, 0)
    d.line([(ox - 9, oz), (ox + 9, oz)], fill=(0, 0, 200, 255), width=3); d.line([(ox, oz - 9), (ox, oz + 9)], fill=(0, 0, 200, 255), width=3)
    bar = 500 if (x1 - x0) > 2500 else 100
    bx, bz = 30, Hh - 40
    d.rectangle([bx - 12, bz - 34, bx + bar * scale + 12, bz + 16], fill=(255, 255, 255, 215))
    d.line([(bx, bz), (bx + bar * scale, bz)], fill=(0, 0, 0, 255), width=4)
    d.text((bx + bar * scale / 2, bz - 16), '%d m' % bar, font=f_mid, fill=(0, 0, 0, 255), anchor='mm')
    d.rectangle([W - 70, 12, W - 14, 96], fill=(255, 255, 255, 215))
    d.polygon([(W - 42, 20), (W - 54, 60), (W - 30, 60)], fill=(0, 0, 0, 255)); d.text((W - 42, 78), 'N', font=f_mid, fill=(0, 0, 0, 255), anchor='mm')
    title = '%s — map.json visto desde arriba (%d × %d m; cruz azul: origen, la puerta del ayuntamiento)' % (pueblo.NOMBRE, x1 - x0, z1 - z0)
    tw = d.textlength(title, font=f_big)
    d.rectangle([12, 10, 28 + tw, 22 + f_big.size + 8], fill=(255, 255, 255, 215))
    d.text((20, 14), title, font=f_big, fill=(0, 0, 0, 255))
    im.save(path, optimize=True)
    print('vista: %s (%d x %d px, %d KB)' % (os.path.normpath(path), W, Hh, os.path.getsize(path) // 1024))

# ---------------------------------------------------------------- the report
def town_box(m):
    """the built-up town: the biggest cluster of blocks less than 70 m from one another"""
    blocks = [Polygon(list(zip(q[0::2], q[1::2]))).buffer(0) for q in m['outlines']]
    u = unary_union([p.buffer(35.0) for p in blocks])
    g = max(getattr(u, 'geoms', [u]), key=lambda q: q.area).buffer(-35.0)
    inside = [p for p in blocks if g.buffer(36.0).contains(p.representative_point())]
    return g.bounds, len(inside), len(blocks)

def catastro():
    zf = zipfile.ZipFile(pueblo.CATASTRO_ZIP)
    def read(suffix): return zf.read([n for n in zf.namelist() if n.endswith(suffix)][0]).decode('utf-8')
    sys.path.insert(0, HERE)
    out = {}
    for mm in re.finditer(r'<bu-ext2d:Building gml:id="ES\.SDGC\.BU\.([^"]+)">(.*?)</bu-ext2d:Building>', read('.building.gml'), re.S):
        u = re.search(r'<bu-ext2d:currentUse>([^<]*)<', mm.group(2)); y = re.search(r'<bu-core2d:beginning>(\d{4})', mm.group(2))
        ring = re.search(r'<gml:posList[^>]*>([^<]+)</gml:posList>', mm.group(2))
        v = np.array(ring.group(1).split(), dtype=float).reshape(-1, 2)
        out[mm.group(1)] = {'use': u.group(1) if u else '', 'year': int(y.group(1)) if y else 0, 'utm': v, 'floors': 0}
    for mm in re.finditer(r'<bu-ext2d:BuildingPart gml:id="ES\.SDGC\.BU\.([^"]+)">(.*?)</bu-ext2d:BuildingPart>', read('.buildingpart.gml'), re.S):
        fl = re.search(r'numberOfFloorsAboveGround>(\d+)<', mm.group(2))
        bid = mm.group(1).split('_')[0]
        if bid in out and fl: out[bid]['floors'] = max(out[bid]['floors'], int(fl.group(1)))
    return out

def utm_to_game(v):
    """UTM 30N -> the game's metres, by the straight-line fit bake_godot.py's relief uses (good to centimetres over a town)"""
    c = [(pueblo.unproj(x, z), (x, z)) for x in (pueblo.BOUNDS[0], pueblo.BOUNDS[1]) for z in (pueblo.BOUNDS[2], pueblo.BOUNDS[3])]
    A = np.array([list(pueblo.ll_to_utm30(la, lo)) + [1.0] for (la, lo), _ in c])
    cx = np.linalg.lstsq(A, np.array([q[1][0] for q in c]), rcond=None)[0]; cz = np.linalg.lstsq(A, np.array([q[1][1] for q in c]), rcond=None)[0]
    return np.column_stack([v[:, 0] * cx[0] + v[:, 1] * cx[1] + cx[2], v[:, 0] * cz[0] + v[:, 1] * cz[1] + cz[2]])

def start_houses(m, cat, h, n=3):
    """houses to start in: lived in, two storeys, a plain plot of 80-260 m2 with a front of 6 m or more on a named street for
    cars, the nearest to the origin. For each: reference, middle, the middle of its front, and a spot in the street before it."""
    nodes = m['nodes']
    streets = [(r, LineString([(nodes[2 * i], nodes[2 * i + 1]) for i in r['p']])) for r in m['roads'] if r['k'] == 0 and r['n'] and r['h'] in ('residential', 'living_street', 'tertiary', 'secondary')]
    res = []
    for rc, bd in cat.items():
        if bd['use'] != '1_residential' or bd['floors'] != 2: continue
        g = utm_to_game(bd['utm'])
        p = Polygon(g).buffer(0)
        if p.is_empty or not (80 <= p.area <= 260): continue
        c = p.centroid
        if math.hypot(c.x, c.y) > 260: continue
        best = None
        ring = list(p.exterior.coords)
        for (ax, az), (bx, bz) in zip(ring, ring[1:]):
            L = math.hypot(bx - ax, bz - az)
            if L < 6.0: continue
            mid = Point((ax + bx) / 2, (az + bz) / 2)
            r, ln = min(streets, key=lambda q: q[1].distance(mid))
            dist = ln.distance(mid)
            if dist > r['w'] / 2 + 4.0: continue
            if best is None or L > best[0]: best = (L, mid, r, ln, dist)
        if best is None: continue
        L, mid, r, ln, dist = best
        on = ln.interpolate(ln.project(mid))
        k = max(0.0, (dist - 1.2)) / max(dist, 1e-6)          # 1.2 m out of the door, towards the middle of the street
        spot = (mid.x + (on.x - mid.x) * (1 - k), mid.y + (on.y - mid.y) * (1 - k))
        res.append({'rc': rc, 'año': bd['year'], 'm2': round(p.area), 'centro': [round(c.x, 1), round(c.y, 1)], 'frente': [round(mid.x, 1), round(mid.y, 1)],
                    'frente_m': round(L, 1), 'calle': r['n'], 'ante_la_puerta': [round(spot[0], 1), round(spot[1], 1)], 'cota': round(h(*spot), 2),
                    'del_origen_m': round(math.hypot(c.x, c.y))})
    return sorted(res, key=lambda q: q['del_origen_m'])[:n]

def exits(m):
    """the roads for cars that run off the map: where, which way, and what OpenStreetMap calls them"""
    osm = json.load(open(pueblo.OSM, encoding='utf-8'))['elements']
    at = {e['id']: e for e in osm if e['type'] == 'node'}
    b = pueblo.BOUNDS
    out = []
    for w in osm:
        t = w.get('tags', {})
        if w['type'] != 'way' or t.get('highway') not in ('motorway', 'primary', 'secondary', 'tertiary', 'unclassified', 'residential'): continue
        pts = [pueblo.proj(at[i]['lat'], at[i]['lon']) for i in w['nodes']]
        for p, q in zip(pts, pts[1:]):
            if pueblo.inside(*p) != pueblo.inside(*q):
                i_, o_ = (p, q) if pueblo.inside(*p) else (q, p)
                f = 1.0                           # (where it crosses the edge, as bake_godot.py's _edge_point)
                for lo, hi, a_, b_ in ((b[0], b[1], i_[0], o_[0]), (b[2], b[3], i_[1], o_[1])):
                    if b_ < lo: f = min(f, (lo - a_) / (b_ - a_))
                    elif b_ > hi: f = min(f, (hi - a_) / (b_ - a_))
                e = (i_[0] + (o_[0] - i_[0]) * f, i_[1] + (o_[1] - i_[1]) * f)
                side = 'O' if e[0] <= b[0] + 0.5 else 'E' if e[0] >= b[1] - 0.5 else 'N' if e[1] <= b[2] + 0.5 else 'S'
                out.append({'vía': t.get('ref') or t.get('name') or t['highway'], 'tipo': t['highway'], 'nombre': t.get('name', ''), 'borde': side,
                            'x': round(e[0]), 'z': round(e[1]), 'sentido único': t.get('oneway') == 'yes' or t['highway'] == 'motorway'})
    signs = sorted({'%s → %s' % ((t.get('destination:ref') or t.get('ref') or t.get('highway')).replace(';', ' / '), t['destination'].replace(';', ', '))
                    for t in (w.get('tags', {}) for w in osm if w['type'] == 'way') if t.get('destination') and t.get('highway')})
    rivers = []
    edge = Polygon([(b[0], b[2]), (b[1], b[2]), (b[1], b[3]), (b[0], b[3])])
    for w in osm:
        t = w.get('tags', {})
        if w['type'] == 'way' and t.get('waterway'):
            ln = LineString([pueblo.proj(at[i]['lat'], at[i]['lon']) for i in w['nodes']])
            cut = ln.intersection(edge)
            if cut.length > 1.0:
                near = ln.interpolate(ln.project(Point(0, 0)))
                rivers.append((t.get('name', t['waterway']), cut.length, ln.distance(Point(0, 0)), near.x, near.y))
    return sorted(out, key=lambda q: (q['vía'], q['borde'], q['x'])), signs, rivers

def informe(m, ref, h):
    b = m['bounds']
    (tx0, tz0, tx1, tz1), n_in, n_blocks = town_box(m)
    cat = cat_all = catastro()
    used = {i for r in m['roads'] for i in r['p']}
    named = sorted({r['n'] for r in m['roads'] if r['n']})
    inb = 0
    for rc, bd in cat_all.items():
        g = utm_to_game(bd['utm'])
        if pueblo.inside(g[:, 0].mean(), g[:, 1].mean()): inb += 1
    L = []
    L.append('# %s — informe del mapa horneado\n' % pueblo.NOMBRE)
    L.append('Generado por `tools/revisa_mapa.py` a partir de `godot/data/%s/map.json`. Coordenadas de juego en metros: x al este, z al sur, origen en la puerta del ayuntamiento (lat %.6f, lon %.6f).\n' % (SLUG, pueblo.LAT0, pueblo.LON0))
    L.append('## Tamaño\n')
    L.append('- Mapa (`bounds`): x %d a %d, z %d a %d → **%d × %d m**.' % (b[0], b[1], b[2], b[3], b[1] - b[0], b[3] - b[2]))
    L.append('- Casco urbano (manzanas a menos de 70 m unas de otras): x %.0f a %.0f, z %.0f a %.0f → **%.0f × %.0f m**, centro en (%.0f, %.0f). El ayuntamiento queda al suroeste del centro.' % (tx0, tx1, tz0, tz1, tx1 - tx0, tz1 - tz0, (tx0 + tx1) / 2, (tz0 + tz1) / 2))
    R = m['relief']; Hs = np.array(R['h']) / 100.0
    L.append('- Relieve: rejilla de %d × %d cotas cada %g m, de %.1f a %.1f m sobre la puerta del ayuntamiento (factor ×%g sobre el real).' % (R['nx'], R['nz'], R['g'], Hs.min(), Hs.max(), pueblo.P.RELIEF))
    L.append('\n## Recuentos\n')
    L.append('| | %s | referencia (Madridejos) |\n|---|---|---|' % pueblo.NOMBRE)
    rows = [('nodos', len(m['nodes']) // 2, len(ref['nodes']) // 2), ('tramos de calle', len(m['roads']), len(ref['roads'])),
            ('— de coches (k 0)', sum(r['k'] == 0 for r in m['roads']), sum(r['k'] == 0 for r in ref['roads'])),
            ('— caminos de tierra (k 1)', sum(r['k'] == 1 for r in m['roads']), sum(r['k'] == 1 for r in ref['roads'])),
            ('— peatonales (k 2)', sum(r['k'] == 2 for r in m['roads']), sum(r['k'] == 2 for r in ref['roads'])),
            ('— de sentido único', sum(1 for r in m['roads'] if r.get('ow')), sum(1 for r in ref['roads'] if r.get('ow'))),
            ('calles con nombre', len(named), len({r['n'] for r in ref['roads'] if r['n']})),
            ('km de calles y caminos', round(sum(math.dist(m['nodes'][2 * a:2 * a + 2], m['nodes'][2 * c:2 * c + 2]) for r in m['roads'] for a, c in zip(r['p'], r['p'][1:])) / 1000, 1),
             round(sum(math.dist(ref['nodes'][2 * a:2 * a + 2], ref['nodes'][2 * c:2 * c + 2]) for r in ref['roads'] for a, c in zip(r['p'], r['p'][1:])) / 1000, 1)),
            ('edificios del Catastro dentro del mapa', inb, ''), ('partes de edificio levantadas (tejados)', len(m['roofs_gable']) + len(m['roofs_flat']), len(ref['roofs_gable']) + len(ref['roofs_flat'])),
            ('— a dos aguas / planos', '%d / %d' % (len(m['roofs_gable']), len(m['roofs_flat'])), '%d / %d' % (len(ref['roofs_gable']), len(ref['roofs_flat']))),
            ('muros dibujados', sum(len(w) for w in m['walls']) // 7, sum(len(w) for w in ref['walls']) // 7), ('manzanas (contornos)', len(m['outlines']), len(ref['outlines'])),
            ('casas a mano (`houses`)', len(m['houses']), len(ref['houses'])), ('árboles', len(m['trees']), len(ref['trees'])),
            ('— olivos', sum(t[2] == 1 for t in m['trees']), sum(t[2] == 1 for t in ref['trees'])),
            ('parcelas: viñas / olivares / labor / parques / pistas / agua', ' / '.join(str(sum(a['k'] == k for a in m['areas'])) for k in (2, 3, 4, 0, 1, 5)), ' / '.join(str(sum(a['k'] == k for a in ref['areas'])) for k in (2, 3, 4, 0, 1, 5))),
            ('lugares con nombre (`pois`)', len(m['pois']), len(ref['pois']))]
    L += ['| %s | %s | %s |' % q for q in rows]
    L.append('\n## Claves de `map.json` respecto a la referencia\n')
    empty = dict(notes).get('vacias', [])
    L.append('Están todas las claves de la referencia, con el mismo tipo. **Vacías aquí y con contenido en Madridejos** (%d): %s.' % (len(empty), ', '.join('`%s`' % k for k in empty)))
    L.append('\n- Los marcos de lugares hechos a mano van como `{}` («no está en este pueblo»), incluido `townhall`: el ayuntamiento es un edificio automático más y el origen (0, 0) es su puerta.')
    L.append('- `walls` y `wall_y` tienen **%d** listas (7 estilos de fachada + `looks`, que va vacío); en Madridejos son %d.' % (len(m['walls']), len(ref['walls'])))
    if m['houses']:
        L.append('- `houses` trae %d casas hechas a mano (abajo): el mapa no dibuja ni sus muros ni su tejado, las dibuja el juego con su línea de `casas_calles.gd`.' % len(m['houses']))
    else:
        L.append('- `houses` va vacío: ninguna casa está descrita a mano, todas se dibujan por el camino automático.')
    L.append('- `towers` va vacío: no se inventa ningún campanario.')
    if pueblo.P.PLACES:
        L.append('\n## Lugares hechos a mano (marcos propios del pueblo)\n')
        L.append('Los construyen scripts del juego; el mapa les dice dónde. Un punto del rectángulo de un marco es `o + s·u + t·v`, con `s` de 0 a `len` y `t` de 0 a `wid`.\n')
        for k in sorted(pueblo.P.PLACES):
            f = m.get(k) or {}
            L.append('- `%s`: %s%s%s' % (k, ', '.join('`%s` %s' % (a, json.dumps(v, ensure_ascii=False)) for a, v in f.items() if a not in ('parts', 'ring')),
                                         ('; %d partes del Catastro (plantas %s)' % (len(f['parts']), ', '.join(str(q['floors']) for q in f['parts']))) if 'parts' in f else '',
                                         ('; contorno de %d puntos' % (len(f['ring']) // 2)) if 'ring' in f else ''))
        if pueblo.P.BARE_BUILDINGS:
            L.append('\nParcelas que levanta el juego y de las que el mapa no dibuja ni muros ni tejado, pero que siguen siendo manzana (`outlines`, `clr`): %s.' % ', '.join('`%s`' % q for q in sorted(pueblo.P.BARE_BUILDINGS)))
    if m['houses']:
        L.append('\n## Casas hechas a mano (`houses`)\n')
        L.append('El frente va de su extremo izquierdo al derecho mirando la casa desde la calle; «alto» es el de sus muros hasta el alero; «suelo» es la cota a la que se asienta.\n')
        L.append('| casa | referencia catastral | frente: de (x, z) a (x, z) | largo | alto | suelo | piezas |\n|---|---|---|---|---|---|---|')
        for q in m['houses']:
            hd = pueblo.P.HOUSES.get(q['id'], {})
            L.append('| `%s` | `%s` | %.2f, %.2f a %.2f, %.2f | %.2f m | %.1f m | %.2f | %d |' % (
                q['id'], hd.get('rc'), q['o'][0], q['o'][1], q['o'][0] + q['u'][0] * q['len'], q['o'][1] + q['u'][1] * q['len'], q['len'], q['h'], q['base'], len(q['pieces'])))
    L.append('\n## Casa para empezar (candidatas)\n')
    L.append('Viviendas de dos plantas del Catastro, con solar sencillo y fachada a una calle con nombre, las más cercanas al origen. «Ante la puerta» es un punto en la calle, a 1,2 m de la fachada.\n')
    L.append('| referencia catastral | año | m² | centro (x, z) | fachada (x, z) | calle | ante la puerta (x, z) | cota |\n|---|---|---|---|---|---|---|---|')
    for q in start_houses(m, cat, h):
        L.append('| `%s` | %d | %d | %.1f, %.1f | %.1f, %.1f (%.1f m) | %s | %.1f, %.1f | %.2f |' % (q['rc'], q['año'], q['m2'], *q['centro'], *q['frente'], q['frente_m'], q['calle'], *q['ante_la_puerta'], q['cota']))
    L.append('\n## Lugares con nombre (`pois`, de OpenStreetMap)\n')
    L.append('Los nombres son los reales de OpenStreetMap: los de bares, tiendas, bancos y negocios hay que cambiarlos por ficticios antes de enseñarlos en el juego.\n')
    L.append('| nombre | tipo | x | z |\n|---|---|---|---|')
    for p in sorted(m['pois'], key=lambda p: (p['t'] == 'locality', p['t'], p['n'])):
        L.append('| %s | %s | %.1f | %.1f |' % (p['n'], p['t'] or '—', p['x'], p['z']))
    L.append('\n## Carreteras que salen del mapa\n')
    L.append('| vía | tipo | nombre | borde | cruza en (x, z) | sentido único |\n|---|---|---|---|---|---|')
    ex, signs, rivers = exits(m)
    for q in ex:
        L.append('| %s | %s | %s | %s | %d, %d | %s |' % (q['vía'], q['tipo'], q['nombre'] or '—', q['borde'], q['x'], q['z'], 'sí' if q['sentido único'] else 'no'))
    if signs:
        L.append('\nDestinos que OpenStreetMap pone en los carteles de los enlaces: %s.' % '; '.join(signs))
    L.append('\n## Ríos y arroyos (OpenStreetMap)\n')
    L.append('`map.json` no tiene ríos (el formato solo conoce el agua de las piscinas, `areas` k 5): no se dibujan. Para saber dónde están:\n')
    for name, ln_, d_, x_, z_ in rivers:
        L.append('- %s: %.0f m dentro del mapa; pasa a %.0f m del ayuntamiento, por (%.0f, %.0f).' % (name, ln_, d_, x_, z_))
    if not rivers: L.append('- Ninguno dentro del mapa.')
    L.append('\n## Calles con nombre (%d)\n' % len(named))
    L.append(', '.join(named) + '.')
    L.append('')
    out = os.path.join(pueblo.DATOS, 'informe_mapa.md')
    open(out, 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
    print('informe: %s' % os.path.normpath(out))
    return (tx0, tx1, tz0, tz1)

def main():
    m, ref, h = revisa()
    tb = informe(m, ref, h)
    b = m['bounds']
    vista(m, (b[0], b[1], b[2], b[3]), 1.0, os.path.join(HERE, '%s_vista.png' % SLUG), False)
    pad = 90
    vista(m, (math.floor(tb[0] - pad), math.ceil(tb[1] + pad), math.floor(tb[2] - pad), math.ceil(tb[3] + pad)), 2.5, os.path.join(HERE, '%s_vista_pueblo.png' % SLUG), True)
    print('\n%s: %d fallo%s' % ('COMPROBACIÓN SUPERADA' if not fails else 'COMPROBACIÓN FALLIDA', len(fails), '' if len(fails) == 1 else 's'))
    for f in fails: print('  -', f)
    sys.exit(1 if fails else 0)

if __name__ == '__main__':
    main()
