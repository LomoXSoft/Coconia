"""Downloads the town's buildings from the Spanish Catastro's INSPIRE service ((c) Dirección General del Catastro): the
zip of its municipality (GML: buildings, building parts, other constructions), as the town's file names it.

    python tools/fetch_catastro.py      ->  tools/datos/<town>/catastro/A.ES.SDGC.BU.<code>.zip

The zip is data: bake_godot.py reads the GML inside it as text and nothing in it is ever run. It is kept in the
repository (the Catastro renews these files twice a year, and the houses' references and shapes come from this one).
"""
import io, os, subprocess, sys, zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pueblo

def main():
    raw = subprocess.run(['curl', '-sS', '--fail', '--max-time', '180', '-A', pueblo.UA, pueblo.P.CATASTRO_URL], check=True, capture_output=True).stdout
    names = zipfile.ZipFile(io.BytesIO(raw)).namelist()          # (raises if what came is not a zip)
    need = [s for s in ('.building.gml', '.buildingpart.gml') if not any(n.endswith(s) for n in names)]
    if need:
        raise SystemExit('the zip has no %s: not kept (%s)' % (', '.join(need), names))
    os.makedirs(os.path.dirname(pueblo.CATASTRO_ZIP), exist_ok=True)
    open(pueblo.CATASTRO_ZIP, 'wb').write(raw)
    print(os.path.basename(pueblo.CATASTRO_ZIP), len(raw) // 1024, 'KB:', ', '.join(names))

if __name__ == '__main__':
    main()
