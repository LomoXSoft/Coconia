"""The caches that go inside a package (godot/scripts/envio.gd), made just before it is exported.

    python tools/caches_envio.py dist/_android/godot --movil     the Android copy: ground, dry plants and houses
    python tools/caches_envio.py godot                           the computer's: ground and dry plants
    python tools/caches_envio.py godot --casas                   ...and its houses too (to try the houses' path on a computer)
    python tools/caches_envio.py dist/_android_lite/godot --movil --lite     Coconia Lite's (the Compatibility renderer)

The user, 5 Dec 2026: "la instalación tanto en PC como en android es rapidísima pero la carga muy lenta. No se podrían
"instalar" más cosas y quitarlas de la carga?". A phone's first start cut the ground to the relief, grew the dry plants
and built every house before anything could be played; these come made now, in res://envio/, and the game copies them
to user:// the first time (envio.gd).

How: a new mark (envio/sello.txt) is written first; then the game is run once from that very project with `--preparar`
(the installers' run: the town built, its caches written, and away) and `--cache-envio`, so the houses are built afresh
and written to user://casas_envio.cache under the mark (lotes.gd ship_key), not over the game's own casas.cache. With
--movil the run is the phone's: the mobile renderer and `--mallas-movil` (packed meshes, as lotes.gd makes them on a
phone). The ground and the plants are the game's own caches in user://, which that run has just checked against the map
(or made). If anything fails, envio/ is emptied and the tool stops with an error: a package never ships an old cache.

envio/ is never in the history (.gitignore): it is made again for each package.
"""
import hashlib, os, pathlib, shutil, subprocess, sys, time
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
GODOT = 'C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe'
USER = pathlib.Path(os.environ.get('APPDATA', '')) / 'Godot' / 'app_userdata' / 'Coconia'
SCRIPTS = ["casas", "casas_calles", "lotes", "parts", "texturas", "tela", "map_data", "world", "matojos", "envio"]


def make(project: pathlib.Path, movil: bool, casas: bool = False, lite: bool = False) -> None:
    casas = casas or movil
    project = project.resolve()
    out = project / 'envio'
    if out.exists():
        shutil.rmtree(out)
    out.mkdir()
    h = hashlib.md5()
    for s in SCRIPTS:
        h.update((project / 'scripts' / (s + '.gd')).read_bytes())
    town = re.search(r'const DATA := "res://([^"]+)"', (project / 'scripts' / 'map_data.gd').read_text(encoding='utf8')).group(1)
    h.update((project / town / 'map.json').read_bytes())      # the town the game reads (MapData.DATA)
    kind = 'lite' if lite else 'movil' if movil else 'pc'
    sello = '%s-%s-%s' % (time.strftime('%Y%m%d%H%M%S'), kind, h.hexdigest()[:12])
    (out / 'sello.txt').write_text(sello + '\n', encoding='utf8', newline='\n')
    made = USER / 'casas_envio.cache'
    if made.exists():
        made.unlink()
    args = [GODOT, '--path', str(project), '--resolution', '1280x720']
    args += ['--rendering-method', 'gl_compatibility'] if lite else ['--rendering-method', 'mobile'] if movil else []
    args += ['--', '--preparar', '--timing'] + (['--cache-envio'] if casas else []) + (['--mallas-movil'] if movil else [])     # (the computer's houses are not shipped but with --casas)
    t0 = time.time()
    try:
        r = subprocess.run(args, cwd=str(project), capture_output=True, text=True, encoding='utf8', errors='replace', timeout=900)
        log = r.stdout + r.stderr
        code = r.returncode
    except subprocess.TimeoutExpired:
        log, code = 'timed out', -1
    (ROOT / 'logs').mkdir(exist_ok=True)
    (ROOT / 'logs' / ('caches_envio_%s.log' % kind)).write_text(log, encoding='utf8')
    said = [l for l in log.splitlines() if l.startswith('preparar:')]
    try:
        if code != 0 or not said or 'broken' in said[-1] or (casas and 'written' not in said[-1]):
            raise RuntimeError('the run failed (%s, exit %s): see logs/caches_envio_*.log' % (said[-1] if said else 'no preparar line', code))
        for name in ('ground.cache', 'matojos.cache'):
            if not (USER / name).exists():
                raise RuntimeError('no %s in %s' % (name, USER))
            shutil.copy2(USER / name, out / name)
        if casas:
            if not made.exists():
                raise RuntimeError('no casas_envio.cache was written')
            shutil.move(str(made), str(out / 'casas.cache'))
    except Exception:
        shutil.rmtree(out, ignore_errors=True)
        raise
    if made.exists():
        made.unlink()
    sizes = ', '.join('%s %.1f MB' % (p.name, p.stat().st_size / 1048576) for p in sorted(out.iterdir()) if p.suffix == '.cache')
    print('caches_envio: %s in %.0f s: %s (mark %s)' % (out, time.time() - t0, sizes, sello))


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    make(pathlib.Path(sys.argv[1]), '--movil' in sys.argv[2:], '--casas' in sys.argv[2:], '--lite' in sys.argv[2:])
