"""Puts a whole street of houses into tools/datos/<town>/casas/calles.json, for bake_godot.py to take them out of the ordinary
houses and hand them to casas.gd. Each must have been gathered first with tools/house_data.py.

    python tools/house_street.py "Calle Real" real 14:4292708VJ5649S 15:4192008VJ5649S ...
    python tools/house_street.py "" labradores --line=-770,-418;-860,-487 1:...      (a street the map has no name for)
    python tools/house_street.py --zona=plaza_ryc plaza 8:0745802VJ6604N ...         (the houses of a square)
    python tools/house_street.py --activa cristo_3 cristo_5 ...                      (these stop waiting; --activa todas)
    python tools/house_street.py --lista                                             (what calles.json holds, as a table)

"real" is the prefix of the names (real_14, real_15...); each house is given as number:reference. The front is worked
out as tools/house_fronts.py does: the longest straight run of walls that look at the street. With --zona=<key> it is
the run that looks into that place of the map instead (the ring of map.json's frame <key>: a square has no centre line;
--margen=8 lets in a house that stands back from the square's edge, up to that many metres, where the usual is 4).
The height of the walls is a guess from the storeys (3.6, 6.4, 9.3, 12.3 m), to be corrected by hand in calles.json
where the photo says otherwise ("h"), as is "floors" (which parts are taken: those with at least that many storeys).

--espera: the houses given are put in waiting ("espera": true). A house that waits is in calles.json, with its front
for whoever writes its line in the game, but the bake leaves it as the map's own automatic house: casas.gd draws
nothing of a house that has no line yet, and the map draws nothing of a house that is in HOUSES. --activa ends the wait.
"""
import json, math, os, sys
from shapely.geometry import Polygon, Point, LineString

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pueblo
HEIGHT = {1: 3.6, 2: 6.4, 3: 9.3, 4: 12.3, 5: 15.2}
PATH = os.path.join(pueblo.CASAS, 'calles.json')

def runs_of(d, line, others, reach=11.0, zone=None, edge=4.0):
    """the straight runs of walls of the house `d` that look at the street `line` (every stretch of it; `others`: the
    other streets' lines; `reach`: how far from the middle of the street a front may stand -- a wide street, an old
    stream bed, needs more than the usual 11 m), or into `zone` (a polygon: a square) when one is given (`edge`: how far
    from the square's edge a front may stand; past the usual 4 m it is a house set back, which looks towards the square
    from behind its own yard). The longest first:
    each (left, right, length, the storeys most of it has, the fewest, how far it bulges off its line)"""
    parts = [p for p in d['parts'] if p['floors'] >= 1]
    cands = []
    for p in parts:
        for w in p['walls']:
            if w['len'] < 0.6: continue
            mid = Point((w['a'][0] + w['b'][0]) / 2, (w['a'][1] + w['b'][1]) / 2)
            look = Point(mid.x + w['out'][0] * 2.5, mid.y + w['out'][1] * 2.5)
            if zone is not None:
                if zone.exterior.distance(mid) > edge: continue                                # it must look into the square, from its edge
                if not zone.contains(look) and (edge <= 4.0 or zone.distance(look) > zone.distance(mid) - 1.5): continue
            else:
                if line.distance(look) > line.distance(mid) or others.distance(look) < line.distance(look): continue      # it must look at this street, and at no other first
                s = line.project(mid); a = line.interpolate(max(0, s - 1)); b = line.interpolate(min(line.length, s + 1))
                sd = ((b.x - a.x) / a.distance(b), (b.y - a.y) / a.distance(b))
                wd = ((w['b'][0] - w['a'][0]) / w['len'], (w['b'][1] - w['a'][1]) / w['len'])
                if abs(wd[0] * sd[0] + wd[1] * sd[1]) < 0.8 or line.distance(mid) > reach: continue
            probe = Point(mid.x + w['out'][0] * 0.4, mid.y + w['out'][1] * 0.4)       # (a thin strip of the same house in front of it? then it is not the front)
            if any(Polygon(q['ring']).contains(probe) for q in parts): continue
            cands.append((tuple(w['a']), tuple(w['b']), w['out'], p['floors'], w['len']))
    # a front is a straight run of those walls (a house on a corner, or with a step in it, has several: casas.gd gives
    # the others a plain row of windows)
    out, left_over = [], list(cands)
    while left_over:
        best = None
        for seed in left_over:
            (ax, az), (bx, bz), l = seed[0], seed[1], seed[4]
            dx, dz = (bx - ax) / l, (bz - az) / l
            off = lambda q: abs((q[0] - ax) * -dz + (q[1] - az) * dx)
            grp = [c for c in left_over if off(c[0]) < 0.5 and off(c[1]) < 0.5]
            tot = sum(c[4] for c in grp)
            if best is None or tot > best[0]: best = (tot, grp)
        left_over = [c for c in left_over if c not in best[1]]
        pts, outs, storeys = [], [], []
        for a_, b_, o_, f_, l_ in best[1]:
            pts += [a_, b_]; outs.append(o_); storeys.append((l_, f_))
        ox, oz = sum(o[0] for o in outs) / len(outs), sum(o[1] for o in outs) / len(outs)
        ux, uz = oz, -ox
        pts.sort(key=lambda q: q[0] * ux + q[1] * uz)
        left, right = pts[0], pts[-1]
        ln = math.dist(left, right)
        if ln < 0.6: continue
        by = {}
        for l, f in storeys: by[f] = by.get(f, 0) + l
        bulge = max(abs((q[0] - left[0]) * -(right[1] - left[1]) / ln + (q[1] - left[1]) * (right[0] - left[0]) / ln) for q in pts)
        out.append((left, right, ln, max(by, key=by.get), min(by), bulge, best[0]))
    out.sort(key=lambda q: -q[6])
    return [q[:6] for q in out]

def front_of(d, street, line, others, reach=11.0, zone=None, edge=4.0):
    """the front: the longest of those runs (tools/house_fronts.py uses this too)"""
    r = runs_of(d, line, others, reach, zone, edge)
    return r[0] if r else None

def lista(out):
    """every house of calles.json: who it is in the Catastro, its front, and what else of it gives on to a street"""
    print('| casa | referencia | dirección del Catastro | año | plantas de sus partes | plantas del frente | frente: de (x, z) a (x, z) | largo | alto | estado | otras caras a calle |')
    print('|---|---|---|---|---|---|---|---|---|---|---|')
    key = lambda kv: (kv[0].rsplit('_', 1)[0], int('0' + ''.join(c for c in kv[0].rsplit('_', 1)[-1] if c.isdigit())), kv[0])
    from shapely.ops import unary_union
    game = json.load(open(pueblo.MAP, encoding='utf8'))
    N = game['nodes']
    rows = [(r, LineString([(N[i * 2], N[i * 2 + 1]) for i in r['p']])) for r in game['roads'] if len(r['p']) > 1]
    blocks = unary_union([Polygon(list(zip(o[0::2], o[1::2]))).buffer(0) for o in game['outlines']])
    for name, hd in sorted(out.items(), key=key):
        try:
            d = json.load(open(os.path.join(pueblo.CASAS, hd['rc'], 'datos.json'), encoding='utf8'))
        except FileNotFoundError:
            print('| `%s` | `%s` | (sin ficha) |' % (name, hd['rc'])); continue
        (lx, lz), (rx, rz) = hd['front']
        ln = math.dist((lx, lz), (rx, rz))
        ux, uz = (rx - lx) / ln, (rz - lz) / ln
        on_front = lambda q: abs((q[0] - lx) * -uz + (q[1] - lz) * ux) < 0.6 and -0.6 < (q[0] - lx) * ux + (q[1] - lz) * uz < ln + 0.6
        # the other faces: the straight runs of its walls that look at a street (as the front is found), the front left
        # out, and so are those with another building right before them (a wall on a yard inside the block)
        other = []
        for st in sorted({w['street'] for p in d['parts'] for w in p['walls'] if w['street']}):
            mine = [l for r, l in rows if r['n'] == st]
            if not mine: continue
            rest = unary_union([l for r, l in rows if r['n'] != st and r['k'] == 0])
            for left, right, rl, storeys, lowest, bulge in runs_of(d, unary_union(mine), rest):
                if rl < 2.0 or (on_front(left) and on_front(right)): continue
                vx, vz = (right[0] - left[0]) / rl, (right[1] - left[1]) / rl           # (runs go left to right as seen from outside: outwards is (-vz, vx))
                ahead = LineString([((left[0] + right[0]) / 2 - vz * 0.5, (left[1] + right[1]) / 2 + vx * 0.5), ((left[0] + right[0]) / 2 - vz * 3.0, (left[1] + right[1]) / 2 + vx * 3.0)])
                if blocks.intersects(ahead): continue
                other.append('%s %.1f m' % (st, rl))
        # the storeys of the front: those of the walls that lie on it, by how much of it each takes
        by = {}
        for p in d['parts']:
            for w in p['walls']:
                if p['floors'] >= 1 and w['len'] >= 0.6 and on_front(w['a']) and on_front(w['b']): by[p['floors']] = by.get(p['floors'], 0) + w['len']
        storeys = ', '.join('%d en %.1f m' % (f, l) for f, l in sorted(by.items(), key=lambda q: -q[1])) if len(by) > 1 else ''.join(str(f) for f in by)
        r = d['record']
        print('| `%s` | `%s` | %s | %s | %s | %s | %.2f, %.2f a %.2f, %.2f | %.2f m | %.1f m | %s | %s |' % (
            name, hd['rc'], r['address'].split(' 45720')[0].replace(' CAMUÑAS (TOLEDO)', ''), r['year'], ', '.join(str(p['floors']) for p in d['parts']), storeys or '?',
            lx, lz, rx, rz, ln, hd['h'], 'en espera' if hd.get('espera') else 'en el mapa', '; '.join(other) or '—'))

def main():
    args = sys.argv[1:]
    out = json.load(open(PATH, encoding='utf8')) if os.path.exists(PATH) else {}
    def save():
        os.makedirs(pueblo.CASAS, exist_ok=True)
        json.dump(out, open(PATH, 'w', encoding='utf8', newline='\n'), indent=1)
        print('->', PATH, len(out), 'houses,', sum(1 for q in out.values() if q.get('espera')), 'of them waiting')
    if args and args[0] == '--lista':
        return lista(out)
    if args and args[0] == '--activa':
        names = list(out) if args[1:] == ['todas'] else args[1:]
        for n in names:
            if n not in out: sys.exit('no such house in calles.json: ' + n)
            out[n].pop('espera', None)
        return save()
    wait = '--espera' in args
    if wait: args.remove('--espera')
    reach, zone, given, edge = 11.0, None, None, 4.0
    game = json.load(open(pueblo.MAP, encoding='utf8'))
    for a in list(args):
        if a.startswith('--reach='): reach = float(a[8:]); args.remove(a)
        elif a.startswith('--margen='): edge = float(a[9:]); args.remove(a)       # (with --zona: a house set back from the square's edge)
        elif a.startswith('--zona='):
            ring = game[a[7:]]['ring']; zone = Polygon(list(zip(ring[0::2], ring[1::2]))).buffer(0); args.remove(a)
            args.insert(0, '')              # (no street to name)
        elif a.startswith('--line='):       # --line=x,z;x,z : a street the map has no name for, by where it runs (its two ends, near enough)
            given = LineString([tuple(float(v) for v in q.split(',')) for q in a[7:].split(';')]); args.remove(a)
    street, prefix = args[0], args[1]
    N = game['nodes']
    from shapely.ops import unary_union
    rows = [(r, LineString([(N[i * 2], N[i * 2 + 1]) for i in r['p']])) for r in game['roads'] if len(r['p']) > 1]
    is_mine = (lambda r, l: l.hausdorff_distance(given) < 6.0) if given is not None else (lambda r, l: r['n'] == street)
    line = unary_union([l for r, l in rows if is_mine(r, l)])                 # (every stretch of it, in one piece or several)
    others = unary_union([l for r, l in rows if not is_mine(r, l) and r['k'] == 0])
    for item in args[2:]:
        num, rc = item.split(':')
        name = '%s_%s' % (prefix, num)
        try:
            d = json.load(open(os.path.join(pueblo.CASAS, rc, 'datos.json'), encoding='utf8'))
        except FileNotFoundError:
            print('%-12s %s: not gathered yet' % (name, rc)); continue
        runs = runs_of(d, line, others, reach, zone, edge)
        if not runs:
            print('%-12s %s: nothing of it stands on %s' % (name, rc, street or 'that place')); continue
        left, right, ln, storeys, lowest, bulge = runs[0]
        keep = out.get(name, {})
        out[name] = {'rc': rc, 'floors': keep.get('floors', lowest), 'front': [list(left), list(right)], 'h': keep.get('h', HEIGHT.get(storeys, 15.2))}
        if wait or keep.get('espera'): out[name]['espera'] = True
        photo = os.path.exists(os.path.join(pueblo.CASAS, rc, 'fachada.jpg'))
        more = '  + other runs: ' + ', '.join('%.1f m' % q[2] for q in runs[1:] if q[2] >= 2.0) if any(q[2] >= 2.0 for q in runs[1:]) else ''
        print('%-12s %s  %5.2f m  %d storeys (lowest on the street %d)  off the line %.2f m  %s  %s%s%s' % (
            name, rc, ln, storeys, lowest, bulge, 'photo' if photo else 'NO PHOTO', d['record']['year'], '  WAITING' if out[name].get('espera') else '', more))
    save()

if __name__ == '__main__':
    main()
