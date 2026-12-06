r"""The project as the Android package is made from it: a copy of godot/ in dist/_android/godot whose 3D textures are
imported "VRAM compressed" (ETC2 on a phone) instead of lossless.

    python tools/android_copia.py          make or bring up to date the copy, and import it (make_apk.py calls it)
    python tools/android_copia.py --lite   the same for Matritellus Lite, in dist/_android_lite/godot (MATRI_LITE=1 make_apk.py)

Matritellus Lite (the user, 5 Dec 2026: "Vamos a probar a añadir una versión Lite con los puntos 1 a 4", "Si a todos"),
for the humblest phones, is a copy of its own, made as this one and then: its 3D textures at half their size on each side
(process/size_limit: a quarter of the memory again), the Compatibility renderer (OpenGL ES 3) in its project.godot, and
in its Android preset the feature "lite" (settings.gd: graphics at Muy baja always, fog at 170 m, fewer neighbours), a
package name of its own (com.lomoxgames.matritellus.lite: it installs beside the game, with its own saves) and the name
"Matritellus Lite". The normal package and godot/ are not touched.

Why (Sistemas, 28 Nov 2026; the user: "Bajar la memoria de vídeo en el móvil [...] solo para android. Steam Machine
ejecuta el juego bastante bien"): every texture of the game is imported lossless, so a graphics card keeps it as it
is, four bytes a pixel. On the computer and the Steam Machine that is fine and stays so (the shared godot/ folder is
never touched here: the other sessions' tests would reimport under their feet). On a phone the game took some 2.6 GB
of video memory -- a phone's video memory is its RAM -- 1.2 GB of it textures. Compressed, the 3D ones take a quarter.

Which textures: the lossless ones that make mipmaps (mipmaps/generate=true), the textures of 3D things (the photo
textures of the houses, the arcade machines, the cars...). Lettering, graffiti, pixel art and the menus' pictures
(no mipmaps) stay lossless: compression smudges sharp edges. So do the small and the thin ones (under MIN_SIDE pixels on
their shorter side: the cars' colour strips of 1x32, 256x64...), where 4x4 blocks would bleed one colour into the next and
nothing is saved. The photo sets' normal.jpg are told they are normal maps (compress/normal_map=1: headless, nothing
finds it out by itself).

How: robocopy mirrors godot/ (without shots/, the self-test's pictures, nor .godot/, the copy keeps its own cache, the
first time copied from godot/.godot so that only the changed textures are imported again). data/ is not copied: it is
a junction to godot/data. Then the copy's .import files are rewritten and Godot imports the copy (--import).

To throw the copy away: first `cmd /c rmdir dist\_android\godot\data` (the junction alone), then the rest. A deleting
that follows the junction (PowerShell's Remove-Item -Recurse, some file managers) would empty godot/data itself.
"""
import os, pathlib, re, shutil, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / 'godot'
COPY = ROOT / 'dist' / '_android' / 'godot'
COPY_LITE = ROOT / 'dist' / '_android_lite' / 'godot'
LITE_PACKAGE = 'com.lomoxgames.matritellus.lite'
GODOT = 'C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe'
MIN_SIDE = 128


def _sides(src: pathlib.Path) -> tuple:
    """the picture's shorter and longer sides in pixels ((0, 0) if it cannot be read)"""
    try:
        from PIL import Image
        with Image.open(src) as im:
            return min(im.size), max(im.size)
    except Exception:
        return 0, 0


def _side(src: pathlib.Path) -> int:
    return _sides(src)[0]


def _mirror(COPY: pathlib.Path) -> None:
    COPY.mkdir(parents=True, exist_ok=True)
    first = ROOT / 'dist' / '_android' / 'godot' / '.godot'        # (Lite: the Android copy's, already compressed)
    if not (first.exists() and COPY != first.parent):
        first = SRC / '.godot'
    if not (COPY / '.godot').exists() and first.exists():
        shutil.copytree(first, COPY / '.godot')                     # (the first time: the imports already made)
    # /MIR: the same files (and gone the ones gone); /XD: not the pictures, not the cache, not data (a junction)
    r = subprocess.run(['robocopy', str(SRC), str(COPY), '/MIR', '/XD', str(SRC / 'shots'), str(SRC / '.godot'), str(SRC / 'data'),
                        str(COPY / '.godot'), str(COPY / 'data'), '/XJ', '/NFL', '/NDL', '/NJH', '/NJS', '/NP', '/R:2', '/W:1'],
                       capture_output=True, text=True)
    if r.returncode >= 8:                                           # (robocopy: 0-7 are kinds of success)
        sys.exit('robocopy failed (%d): %s' % (r.returncode, r.stdout[-2000:]))
    data = COPY / 'data'
    if not data.exists():
        subprocess.run(['cmd', '/c', 'mklink', '/J', str(data), str(SRC / 'data')], check=True, capture_output=True)


def _flip(COPY: pathlib.Path, lite: bool = False) -> tuple:
    """the copy's lossless 3D textures to VRAM compressed (ETC2, Android only), and in Lite at half size; returns
    (flipped now, compressed in all)"""
    flipped = total = 0
    for imp in COPY.rglob('*.import'):
        rel = imp.relative_to(COPY).as_posix()
        if rel.startswith('data/') or rel.startswith('.godot/'):
            continue
        text = imp.read_text(encoding='utf8')
        if 'importer="texture"' not in text or 'mipmaps/generate=true' not in text:
            continue
        short, long_ = _sides(imp.with_suffix(''))
        if short < MIN_SIDE:                                # (left as godot/ has it: robocopy has just put it back)
            continue
        new = re.sub(r'^compress/mode=(?:0|3|4)$', 'compress/mode=2', text, flags=re.M)
        if lite:                                            # (half on each side, never under MIN_SIDE on the shorter)
            limit = max(long_ // 2, (long_ * MIN_SIDE + short - 1) // short)
            if limit < long_:
                if re.search(r'^process/size_limit=', new, re.M):
                    new = re.sub(r'^process/size_limit=\d+$', 'process/size_limit=%d' % limit, new, count=1, flags=re.M)
                else:
                    new = new.replace('[params]\n', '[params]\n\nprocess/size_limit=%d\n' % limit, 1)
        if imp.name == 'normal.jpg.import' and rel.startswith('assets/texturas/'):
            new = re.sub(r'^compress/normal_map=\d', 'compress/normal_map=1', new, flags=re.M)
        if 'compress/mode=2' in new:
            total += 1
        if new != text:
            imp.write_text(new, encoding='utf8', newline='\n')
            flipped += 1
    return flipped, total


def _lite(COPY: pathlib.Path) -> None:
    """the Lite copy's project and Android preset (robocopy has just put back godot/'s own)"""
    p = COPY / 'project.godot'
    t = p.read_text(encoding='utf8')
    assert '[rendering]\n' in t and 'renderer/rendering_method' not in t
    t = t.replace('[rendering]\n', '[rendering]\n\nrenderer/rendering_method="gl_compatibility"\nrenderer/rendering_method.mobile="gl_compatibility"\n', 1)
    p.write_text(t, encoding='utf8', newline='\n')
    p = COPY / 'export_presets.cfg'
    t = p.read_text(encoding='utf8')
    head, sep, rest = t.partition('name="Android"')
    assert sep
    nxt = rest.find('\n[preset.', rest.find('[preset.1.options]') + 1)
    body, tail = (rest, '') if nxt < 0 else (rest[:nxt], rest[nxt:])
    for key, val in (('custom_features', '"lite"'), ('package/unique_name', '"%s"' % LITE_PACKAGE), ('package/name', '"Matritellus Lite"')):
        body, n = re.subn(r'^%s=.*$' % re.escape(key), '%s=%s' % (key, val), body, count=1, flags=re.M)
        assert n == 1, key
    p.write_text(head + sep + body + tail, encoding='utf8', newline='\n')


def prepare(lite: bool = False) -> pathlib.Path:
    COPY = COPY_LITE if lite else globals()['COPY']
    _mirror(COPY)
    if lite:
        _lite(COPY)
    flipped, total = _flip(COPY, lite)
    r = subprocess.run([GODOT, '--headless', '--path', str(COPY), '--import'], capture_output=True, text=True, encoding='utf8', errors='replace')
    if r.returncode != 0:
        print(r.stdout[-3000:], r.stderr[-3000:])
        sys.exit('the Android copy could not be imported')
    print('android copy%s: %s, %d textures compressed%s (%d rewritten now)' % (' (Lite)' if lite else '', COPY, total, ' and halved' if lite else '', flipped))
    return COPY


if __name__ == '__main__':
    prepare('--lite' in sys.argv[1:])
