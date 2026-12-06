"""The mountains on the horizon: the IGN's 200 m elevation model (MDT200, EPSG:4258, (c) Instituto Geográfico Nacional,
CC BY 4.0) for some 50 km each way round the town (tools/pueblo.py), written into godot/data/<town>/sierras.json for
godot/scripts/sierras.gd, which draws from it the outline of the hills round as seen from wherever the camera is.

    python tools/sierras.py      ->  tools/datos/<town>/ign/mdt200_ll.asc (the download, kept)  +  godot/data/<town>/sierras.json

On top of the ridges, the landmarks seen from the town: the windmills and castles that OpenStreetMap has inside the
boxes the town's file gives (HITOS_BOXES; the download is kept in tools/datos/<town>/ign/hitos_osm.json), as "hitos":
[kind, x, z] in the game's metres.

A lat/long grid is used because the game's own map is a straight scaling of lat/long (pueblo.proj), so its rows and
columns are the game's own axes. The heights go in as half floats (1 m steps above 1024 m, finer below), base64.
"""
import base64, io, json, os, subprocess, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pueblo, fetch_osm

LAT0, LON0, KX, KZ = pueblo.LAT0, pueblo.LON0, pueblo.KX, pueblo.KZ
DLAT, DLON = pueblo.P.SIERRAS_SPAN                # degrees each way: ~50 km
URL = ('https://servicios.idee.es/wcs-inspire/mdt?SERVICE=WCS&VERSION=2.0.1&REQUEST=GetCoverage&COVERAGEID=Elevacion4258_200'
       '&SUBSET=lat(%.4f,%.4f)&SUBSET=long(%.4f,%.4f)&FORMAT=application/asc' % (LAT0 - DLAT, LAT0 + DLAT, LON0 - DLON, LON0 + DLON))

def landmarks():
    boxes = getattr(pueblo.P, 'HITOS_BOXES', [])
    if not boxes:
        return []
    if not os.path.exists(pueblo.HITOS):
        els, asked = [], []
        for s, w, n, e in boxes:
            q = ('[out:json][timeout:60];(nwr["man_made"="windmill"](%.4f,%.4f,%.4f,%.4f);nwr["historic"="castle"](%.4f,%.4f,%.4f,%.4f););out center tags;'
                 % (s, w, n, e, s, w, n, e))
            d, url = fetch_osm.from_overpass(q)
            if d is None:                           # (no Overpass: the whole box from the main API, and its centres worked out here)
                d, url = fetch_osm.from_api(s, w, n, e)
                q = url
                at = {x['id']: x for x in d['elements'] if x['type'] == 'node'}
                for x in d['elements']:
                    if x['type'] == 'way':
                        ps = [at[i] for i in x['nodes'] if i in at]
                        if ps: x['center'] = {'lat': sum(p['lat'] for p in ps) / len(ps), 'lon': sum(p['lon'] for p in ps) / len(ps)}
            asked.append(q)
            els += [x for x in d['elements'] if x.get('tags', {}).get('man_made') == 'windmill' or x.get('tags', {}).get('historic') == 'castle']
        os.makedirs(os.path.dirname(pueblo.HITOS), exist_ok=True)
        json.dump({'consulta': asked, 'elements': els}, open(pueblo.HITOS, 'w', encoding='utf-8', newline='\n'), ensure_ascii=False)
    out = []
    for e in json.load(open(pueblo.HITOS, encoding='utf-8'))['elements']:
        c = e.get('center', e)
        t = e.get('tags', {})
        if 'lat' not in c:
            continue
        kind = 'molino' if t.get('man_made') == 'windmill' else ('castillo' if t.get('historic') == 'castle' and 'man_made' not in t else '')   # (not a palace's tower down in the town)
        if kind:
            out.append([kind, round((c['lon'] - LON0) * KX, 1), round(-(c['lat'] - LAT0) * KZ, 1)])
    return sorted(out)

def main():
    cache = pueblo.MDT200
    if not os.path.exists(cache):
        raw = subprocess.run(['curl', '-sS', '--fail', '--max-time', '300', '-A', pueblo.UA, URL], check=True, capture_output=True).stdout
        if b'ncols' not in raw:
            raise SystemExit('not a grid: ' + raw[:300].decode('utf8', 'replace'))
        os.makedirs(os.path.dirname(cache), exist_ok=True)
        open(cache, 'wb').write(raw)
    raw = open(cache, 'rb').read()
    text = raw[raw.index(b'ncols'):].decode('ascii', 'replace').split('\n')
    head = {}
    k = 0
    while text[k].split() and text[k].split()[0][0].isalpha():
        a, b = text[k].split()[:2]; head[a.lower()] = float(b); k += 1
    z = np.loadtxt(io.StringIO('\n'.join(text[k:k + int(head['nrows'])]))).astype('float32')   # row 0 = north
    rows, cols = z.shape
    lon0 = head['xllcorner']; lon1 = lon0 + cols * head['dx']
    lat0 = head['yllcorner']; lat1 = lat0 + rows * head['dy']
    out = {
        'source': 'MDT200 (c) Instituto Geografico Nacional, CC BY 4.0',
        'w': cols, 'h': rows,
        # the game's local metres of the grid's west, north, east and south edges (x east, z south)
        'x0': round((lon0 - LON0) * KX, 1), 'z0': round(-(lat1 - LAT0) * KZ, 1),
        'x1': round((lon1 - LON0) * KX, 1), 'z1': round(-(lat0 - LAT0) * KZ, 1),
        'hitos': landmarks(),
        'hm': base64.b64encode(z.astype('<f2').tobytes()).decode('ascii'),
    }
    os.makedirs(pueblo.SALIDA, exist_ok=True)
    json.dump(out, open(pueblo.SIERRAS, 'w', encoding='utf-8', newline='\n'))
    print('sierras.json', z.shape, 'from %.0f to %.0f m' % (z.min(), z.max()), '%d hitos' % len(out['hitos']),
          '%.0f KB' % (os.path.getsize(pueblo.SIERRAS) / 1024))

if __name__ == '__main__':
    main()
