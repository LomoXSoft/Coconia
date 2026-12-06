r"""The planting grid of every vineyard and olive grove, read off the aerial photo (PNOA, © IGN, CC BY 4.0).

The user, 6 Dec 2026: «Los olivares y las viñas tienen las plantaciones en cuadrículas, lo verás si tienes las fotos
aéreas, perfectamente perpendiculares y paralelas, entre un terreno y otro solo cambia la inclinación de esta cuadrícula».

For each area of map.json of kind 2 (vineyard) or 3 (orchard: the olive groves) it fetches the photo of the plot
(tools/campo/ign/, kept), looks at its 2-D spectrum inside the plot (drawn in a little from the edge) for the two
strongest peaks about 90° apart in the right band of spacings (vines 1.9-4 m, olives 4.5-13 m), refines them and reads
from their phases where the plants stand. The grid is kept as an origin and two steps: o + i·b1 + j·b2.
Where the photo shows no clear grid (bare, young or trellised plots), the plot's own outline gives the turn (its
smallest enclosing rectangle) and the usual spacing (vines 2.8 m, olives 7 m), and "src" says "linde".

    python tools/campo/rejillas.py            -> godot/data/campo.json (and a line per plot)
    python tools/campo/rejillas.py --ver N..  -> tools/campo/ver_<k>_<i>.jpg: the grid's points over the photo
"""
import io, json, math, os, sys, urllib.request, zlib
import numpy as np
from PIL import Image, ImageDraw
from shapely.geometry import Polygon

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
MAP = os.path.join(ROOT, 'godot', 'data', 'map.json')
OUT = os.path.join(ROOT, 'godot', 'data', 'campo.json')
LAT0, LON0 = 39.4690, -3.5335                     # (as tools/fetch_ortho.py)
KX = math.cos(math.radians(LAT0)) * 111320.0
KZ = 110574.0
KIND = {2: dict(name='viña', mpp=0.3, inset=4.0, planta='cepa'),
        3: dict(name='olivar', mpp=0.4, inset=5.0, planta='olivo')}
# what grows there, read off the photo: trees first (a grid of 4.5-13 m), then vines (1.9-4 m). OpenStreetMap's
# "vineyard" is often rows of olives or almonds (the photos, 6 Dec 2026): trees there only on a very clear grid (bare
# ploughed plots give weak ones). Its "orchard" (the olive groves) is trusted: trees only, or its outline.
PLANTS = [('olivo', (4.5, 13.0), 7.0), ('cepa', (1.9, 4.0), 2.8)]
PEAK = 7.0                                        # a peak this many times the band's median, or it is no grid
TREES_IN_VINES = 20.0                             # (and this, for trees on a plot OpenStreetMap calls a vineyard)
# by hand, after looking at every plot's grid over its photo (ver_*.jpg): "k_i": {planta, peak (to read the photo
# with), or none: the plot's outline and the usual step; planta 'nada' = bare ground, nothing planted}
FIX = {
    '2_8': {'planta': 'nada'},                    # a bare ploughed plot (read as trees)
    '2_64': {'planta': 'nada'},                   # grass
    '2_37': {'planta': 'olivo', 'peak': 5},       # young trees on ~7 m (read as vines at 3.3 m)
    '2_101': {'planta': 'olivo', 'peak': 4},      # a row of olives the photo read missed (2_100 is trellised vines)
}

def fetch(path, x0, z0, x1, z1, mpp):
    if os.path.exists(path):
        return
    lon0, lon1 = LON0 + x0 / KX, LON0 + x1 / KX
    lat1, lat0 = LAT0 - z0 / KZ, LAT0 - z1 / KZ
    w, h = int(round((x1 - x0) / mpp)), int(round((z1 - z0) / mpp))
    url = ('https://www.ign.es/wms-inspire/pnoa-ma?SERVICE=WMS&VERSION=1.3.0&REQUEST=GetMap&LAYERS=OI.OrthoimageCoverage&STYLES='
           '&CRS=EPSG:4326&BBOX=%.7f,%.7f,%.7f,%.7f&WIDTH=%d&HEIGHT=%d&FORMAT=image/jpeg' % (lat0, lon0, lat1, lon1, w, h))
    data = urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'map-tool/1.0'}), timeout=90).read()
    if data[:2] != b'\xff\xd8':
        raise SystemExit('not an image: ' + data[:200].decode('utf8', 'replace'))
    open(path, 'wb').write(data)

def dft(v, ys, xs, k):
    """the plot's spectrum at one frequency k = (cycles/px across, cycles/px down)"""
    return np.sum(v * np.exp(-2j * np.pi * (k[0] * xs + k[1] * ys)))

def refine(v, ys, xs, k, d):
    best = (abs(dft(v, ys, xs, k)), k)
    for _ in range(3):
        k0 = best[1]
        for a in np.linspace(-d, d, 7):
            for b in np.linspace(-d, d, 7):
                kk = (k0[0] + a, k0[1] + b)
                m = abs(dft(v, ys, xs, kk))
                if m > best[0]:
                    best = (m, kk)
        d /= 3.0
    return best[1]

def outline_grid(poly, step):
    r = poly.minimum_rotated_rectangle
    c = list(r.exterior.coords)
    e = max([(c[1][0] - c[0][0], c[1][1] - c[0][1]), (c[2][0] - c[1][0], c[2][1] - c[1][1])], key=lambda q: math.hypot(*q))
    a = math.atan2(e[1], e[0])
    b1 = (step * math.cos(a), step * math.sin(a))
    b2 = (-b1[1], b1[0])
    o = poly.representative_point()
    return [o.x, o.y], b1, b2

def grid(k, i, poly):
    """[(o, b1, b2, q, plant) or None, photo, frame]"""
    K = KIND[k]
    x0, z0, x1, z1 = poly.bounds
    x0, z0, x1, z1 = math.floor(x0) - 2, math.floor(z0) - 2, math.ceil(x1) + 2, math.ceil(z1) + 2
    mpp = K['mpp'] if max(x1 - x0, z1 - z0) / K['mpp'] < 1800 else max(x1 - x0, z1 - z0) / 1800.0
    path = os.path.join(HERE, 'ign', 'p%d_%03d.jpg' % (k, i))
    fetch(path, x0, z0, x1, z1, mpp)
    im = Image.open(path).convert('L')
    W, H = im.size
    sx, sz = (x1 - x0) / W, (z1 - z0) / H
    inner = poly.buffer(-K['inset'])
    if inner.is_empty or inner.area < 400:
        return None, path, (x0, z0, sx, sz)
    mask = Image.new('L', (W, H), 0)
    for g in getattr(inner, 'geoms', [inner]):
        ImageDraw.Draw(mask).polygon([((x - x0) / sx, (z - z0) / sz) for x, z in g.exterior.coords], fill=1)
    mk = np.asarray(mask, bool)
    a = np.asarray(im, float)
    v = np.where(mk, a - a[mk].mean(), 0.0)
    F = np.fft.fft2(v)
    fy = np.fft.fftfreq(H)[:, None]
    fx = np.fft.fftfreq(W)[None, :]
    f = np.hypot(fx / sx, fy / sz)                 # cycles per metre
    with np.errstate(divide='ignore'):
        per = np.where(f > 0, 1.0 / f, 1e9)
    ang = np.degrees(np.arctan2(fy / sz, fx / sx))     # direction of each frequency, in metres
    half = (fy > 0) | ((fy == 0) & (fx > 0))
    found = None
    fix = FIX.get('%d_%d' % (k, i), {})
    for plant, rng, _step in PLANTS:
        band = (per >= rng[0]) & (per <= rng[1]) & half
        if band.sum() < 20 or fix.get('none') or (fix.get('planta', plant) != plant) or (k == 3 and plant != 'olivo' and 'planta' not in fix):
            continue
        need = fix.get('peak', TREES_IN_VINES if (k == 2 and plant == 'olivo') else PEAK)
        M = np.abs(F) * band
        med = np.median(np.abs(F)[band])
        j1 = np.unravel_index(np.argmax(M), M.shape)
        r1 = M[j1] / med
        a1 = ang[j1]
        near = band & (np.abs(((ang - a1 - 90.0) + 90.0) % 180.0 - 90.0) < 5.0)
        M2 = np.abs(F) * near
        j2 = np.unravel_index(np.argmax(M2), M2.shape)
        r2 = M2[j2] / med
        if r1 >= need and r2 >= need:
            found = (plant, j1, j2, r1, r2)
            break
    if found is None:
        return None, path, (x0, z0, sx, sz)
    plant, j1, j2, r1, r2 = found
    ys, xs = np.nonzero(mk)
    vv = v[ys, xs]
    st = max(1, len(vv) // 250000)              # (a quarter of a million pixels is plenty)
    ys, xs, vv = ys[::st], xs[::st], vv[::st]
    ks = []
    for j in (j1, j2):
        k0 = (fx[0, j[1]], fy[j[0], 0])
        ks.append(refine(vv, ys, xs, k0, 0.6 / max(W, H)))
    # the plants are the dark spots: where 2π k·x + φ = π for both waves
    A = np.array([ks[0], ks[1]])
    ph = [np.angle(dft(vv, ys, xs, kk)) for kk in ks]
    rhs = np.array([(math.pi - ph[0]) / (2 * math.pi), (math.pi - ph[1]) / (2 * math.pi)])
    p = np.linalg.solve(A, rhs)                    # (px across, px down)
    o = [x0 + p[0] * sx, z0 + p[1] * sz]
    # the steps: the dual of the two waves (in metres)
    Km = np.array([[ks[0][0] / sx, ks[0][1] / sz], [ks[1][0] / sx, ks[1][1] / sz]])
    B = np.linalg.inv(Km)                          # columns: b1, b2
    b1, b2 = [B[0, 0], B[1, 0]], [B[0, 1], B[1, 1]]
    return (o, b1, b2, round(float(min(r1, r2)), 1), plant), path, (x0, z0, sx, sz)

def main():
    m = json.load(open(MAP, encoding='utf8'))
    os.makedirs(os.path.join(HERE, 'ign'), exist_ok=True)
    ver = [a for a in sys.argv[1:] if a != '--ver']
    show = '--ver' in sys.argv
    plots = []
    n = {2: 0, 3: 0}
    for a in m['areas']:
        k = a['k']
        if k not in KIND:
            continue
        i = n[k]
        n[k] += 1
        poly = Polygon(list(zip(a['p'][0::2], a['p'][1::2]))).buffer(0)
        if show and ver and ('%d_%d' % (k, i)) not in ver:
            continue
        g, path, fr = grid(k, i, poly)
        c = poly.representative_point()
        if FIX.get('%d_%d' % (k, i), {}).get('planta') == 'nada':
            g = None
        if g is None:
            plant = FIX.get('%d_%d' % (k, i), {}).get('planta', KIND[k]['planta'])
            o, b1, b2 = outline_grid(poly, dict((a, s) for a, _r, s in PLANTS).get(plant, 7.0))
            src, q = 'linde', 0
        else:
            o, b1, b2, q, plant = g
            src = 'foto'
        fruit = 1                                  # every plot with its fruit (the user, 6 Dec 2026: «Todas con fruto»)
        plots.append({'k': k, 'i': i, 'c': [round(c.x, 1), round(c.y, 1)], 'o': [round(o[0], 2), round(o[1], 2)],
                      'b1': [round(b1[0], 3), round(b1[1], 3)], 'b2': [round(b2[0], 3), round(b2[1], 3)],
                      'planta': plant, 'src': src, 'q': q, 'fruto': fruit})
        e = plots[-1]
        print('%s %3d  %-5s %-5s  %5.2f x %5.2f m  %6.1f°  q %5.1f  %7d m²' % (KIND[k]['name'], i, src, plant, math.hypot(*e['b1']),
              math.hypot(*e['b2']), math.degrees(math.atan2(e['b1'][1], e['b1'][0])), q, poly.area))
        if show:
            im = Image.open(path).convert('RGB')
            d = ImageDraw.Draw(im)
            x0, z0, sx, sz = fr
            d.line([((x - x0) / sx, (z - z0) / sz) for x, z in poly.exterior.coords], fill=(255, 255, 0), width=2)
            R = math.hypot(*poly.bounds[2:]) + 1e4
            span = int(max(poly.bounds[2] - poly.bounds[0], poly.bounds[3] - poly.bounds[1]) / min(math.hypot(*b1), math.hypot(*b2))) + 2
            for ii in range(-span, span + 1):
                for jj in range(-span, span + 1):
                    x = o[0] + ii * b1[0] + jj * b2[0]
                    z = o[1] + ii * b1[1] + jj * b2[1]
                    if poly.bounds[0] <= x <= poly.bounds[2] and poly.bounds[1] <= z <= poly.bounds[3]:
                        px, pz = (x - x0) / sx, (z - z0) / sz
                        d.ellipse([px - 1.5, pz - 1.5, px + 1.5, pz + 1.5], outline=(255, 0, 0))
            im.save(os.path.join(HERE, 'ver_%d_%d.jpg' % (k, i)), quality=85)
    if not show:
        json.dump({'nota': 'rejillas de plantación por parcela (tools/campo/rejillas.py): o + i·b1 + j·b2, en metros',
                   'parcelas': plots}, open(OUT, 'w', encoding='utf8'), ensure_ascii=False, indent=0)
        print('foto', sum(p['src'] == 'foto' for p in plots), '| linde', sum(p['src'] == 'linde' for p in plots), '->', OUT)

if __name__ == '__main__':
    main()
