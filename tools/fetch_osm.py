"""Downloads the town's streets, land use, buildings and named places from OpenStreetMap (ODbL, (c) OpenStreetMap
contributors): everything inside the box the town's file gives (OSM_BOX), every way whole.

    python tools/fetch_osm.py      ->  tools/datos/<town>/osm.json   (the shape of an Overpass JSON answer)

The query is kept in the file itself ("consulta") and beside it (osm_consulta.txt). Overpass is asked first, one mirror
after another; if none answers, the main API's map call is used instead (XML, turned into the same shape). The file is
kept in the repository: the map numbers its points in the order of this file, so a new download may renumber them.
"""
import json, os, subprocess, sys, time
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pueblo

OVERPASS = ['https://overpass-api.de/api/interpreter', 'https://overpass.kumi.systems/api/interpreter',
            'https://overpass.private.coffee/api/interpreter']
API = 'https://api.openstreetmap.org/api/0.6/map?bbox=%.5f,%.5f,%.5f,%.5f'      # west, south, east, north

def curl(args):
    r = subprocess.run(['curl', '-sS', '--fail', '--max-time', '180', '-A', pueblo.UA] + args, capture_output=True)
    if r.returncode != 0:
        raise RuntimeError(r.stderr.decode('utf8', 'replace').strip()[:200])
    return r.stdout

def from_overpass(query):
    for url in OVERPASS:
        try:
            raw = curl(['--data-urlencode', 'data=' + query, url])
            d = json.loads(raw.decode('utf8'))
            if d.get('elements'):
                return d, url
            print('  empty answer from', url)
        except Exception as e:
            print('  no answer from %s: %s' % (url, e))
        time.sleep(2)
    return None, None

def from_api(s, w, n, e):
    url = API % (w, s, e, n)
    root = ET.fromstring(curl([url]))
    els = []
    for el in root:
        if el.tag not in ('node', 'way', 'relation'):
            continue
        d = {'type': el.tag, 'id': int(el.get('id'))}
        if el.tag == 'node':
            d['lat'] = float(el.get('lat')); d['lon'] = float(el.get('lon'))
        elif el.tag == 'way':
            d['nodes'] = [int(q.get('ref')) for q in el.findall('nd')]
        else:
            d['members'] = [{'type': q.get('type'), 'ref': int(q.get('ref')), 'role': q.get('role')} for q in el.findall('member')]
        tags = {q.get('k'): q.get('v') for q in el.findall('tag')}
        if tags:
            d['tags'] = tags
        els.append(d)
    return {'version': 0.6, 'generator': root.get('generator', 'OpenStreetMap API'),
            'osm3s': {'copyright': 'The data included in this document is from www.openstreetmap.org. The data is made available under ODbL.'},
            'elements': els}, url

def main():
    s, w, n, e = pueblo.P.OSM_BOX
    query = '[out:json][timeout:120];(way(%.5f,%.5f,%.5f,%.5f);>;node(%.5f,%.5f,%.5f,%.5f););out body qt;' % (s, w, n, e, s, w, n, e)
    d, url = from_overpass(query)
    asked = query
    if d is None:
        d, url = from_api(s, w, n, e)
        asked = url
    els = d['elements']
    nodes = {q['id'] for q in els if q['type'] == 'node'}
    ways = [q for q in els if q['type'] == 'way']
    missing = sum(1 for q in ways for i in q['nodes'] if i not in nodes)
    if missing:
        raise SystemExit('%d points of ways are not in the answer: not kept' % missing)
    d['consulta'] = {'url': url, 'query': asked, 'box': [s, w, n, e], 'when': time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())}
    os.makedirs(pueblo.DATOS, exist_ok=True)
    with open(pueblo.OSM, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(d, f, ensure_ascii=False, separators=(',', ':'))
    with open(os.path.join(pueblo.DATOS, 'osm_consulta.txt'), 'w', encoding='utf-8', newline='\n') as f:
        f.write('%s\n%s\n' % (url, asked))
    print('osm.json: %d nodes, %d ways, %d relations, %d KB, from %s' % (len(nodes), len(ways), sum(1 for q in els if q['type'] == 'relation'),
          os.path.getsize(pueblo.OSM) // 1024, url))

if __name__ == '__main__':
    main()
