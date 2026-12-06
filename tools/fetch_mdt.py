"""Downloads the elevation model the relief is baked from: MDT05 (5 m grid, ETRS89 / UTM 30N), © Instituto Geográfico
Nacional, CC BY 4.0, from the IDEE coverage service, for the square of country round the town (MDT_UTM in its file).

    python tools/fetch_mdt.py      ->  tools/datos/<town>/ign/mdt05_utm.npz   (z: heights in metres, row 0 = north; x0, y0, cell)

Then python tools/bake_godot.py puts it in the map (see RELIEF there). The service's certificate chain is not in
Python's own store on this machine, so the download goes through curl, which uses the system's.
"""
import io, os, subprocess, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pueblo

def main():
    x0, x1, y0, y1 = pueblo.P.MDT_UTM
    need = pueblo.bounds_utm(220.0)                 # the map, the relief's edge past it and the blur
    if not (x0 <= need[0] and x1 >= need[1] and y0 <= need[2] and y1 >= need[3]):
        raise SystemExit('MDT_UTM %s does not hold the map and its edge %s' % ((x0, x1, y0, y1), tuple(round(v) for v in need)))
    url = ('https://servicios.idee.es/wcs-inspire/mdt?SERVICE=WCS&VERSION=2.0.1&REQUEST=GetCoverage&COVERAGEID=Elevacion25830_5'
           '&SUBSET=x(%d,%d)&SUBSET=y(%d,%d)&FORMAT=application/asc' % (x0, x1, y0, y1))
    raw = subprocess.run(['curl', '-sS', '--fail', '--max-time', '300', '-A', pueblo.UA, url], check=True, capture_output=True).stdout
    if b'ncols' not in raw:
        raise SystemExit('not a grid: ' + raw[:300].decode('utf8', 'replace'))
    text = raw[raw.index(b'ncols'):].decode('ascii', 'replace').split('\n')
    head = {}
    k = 0
    while text[k].split() and text[k].split()[0][0].isalpha():
        a, b = text[k].split()[:2]; head[a.lower()] = float(b); k += 1
    z = np.loadtxt(io.StringIO('\n'.join(text[k:k + int(head['nrows'])]))).astype('float32')
    nodata = head.get('nodata_value')
    if nodata is not None and (z == nodata).any():
        raise SystemExit('the grid has %d cells with no height' % int((z == nodata).sum()))
    cell = head.get('cellsize', head.get('dx'))
    os.makedirs(os.path.dirname(pueblo.MDT05), exist_ok=True)
    np.savez_compressed(pueblo.MDT05, z=z, x0=head['xllcorner'], y0=head['yllcorner'], cell=cell)
    print('mdt05_utm.npz', z.shape, 'from %.0f to %.0f m' % (z.min(), z.max()))

if __name__ == '__main__':
    main()
