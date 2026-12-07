"""Builds the Android package: dist/Coconia.apk, signed with Coconia's own key (Luis, 7 Dec 2026: «Clave propia»;
0.0.1 went out signed with Matritellus's, so a phone with 0.0.1 must uninstall it once before a later version installs).

    python tools/make_apk.py X.Y.Z      (the version being released, e.g. 0.0.4)
    python tools/make_apk.py            (a test build: the version already in project.godot, or the last git tag)
    MATRI_LITE=1 python tools/make_apk.py ...   Coconia Lite, dist/Coconia-Lite.apk (tools/android_copia.py)

0. the version: X.Y.Z goes into godot/project.godot (application/config/version, where the game can read it) and into
   the Android preset, as the name the phone shows (version/name) and as the number that tells it which build is
   newer (version/code = X*10000 + Y*100 + Z, so 0.0.4 is 4 and 0.1.0 is 100: it must only ever go up);
1. Godot exports the "Android" preset (godot/export_presets.cfg), signed with coconia-release.keystore (alias coconia) in
   C:/Users/luis_/Fable/tools/android (its password is in coconia_keystore_pass.txt there, and is never printed) -- from
   the Android copy of the project (tools/android_copia.py, dist/_android/godot: its 3D textures VRAM compressed,
   since 28 Nov 2026), not from godot/ itself;
2. the radio stations (godot/radio, which Godot leaves out: the folder has a .gdignore) go into the package as
   assets/radio/..., together with a radio/index.json manifest, and every injected file is registered in
   assets/assets.sparsepck (Godot 4.7's sparse bundle PCK index) so res://radio works natively on Android;
3. the package is aligned and signed again, and the signature and radio index are checked.
"""
import hashlib, json, os, pathlib, re, struct, subprocess, sys, zipfile, zlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
AND = pathlib.Path('C:/Users/luis_/Fable/tools/android')
GODOT = 'C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe'
BT = AND / 'sdk' / 'build-tools' / '37.0.0'
# MATRI_PRUEBA=1: a test package for a phone on the desk (Sistemas, 1 Dec 2026), not for a release: it starts with --timing and
# writes the game's own log to its external folder, which adb can read (/sdcard/Android/data/<package>/files/godot.log).
PRUEBA = os.environ.get('MATRI_PRUEBA') == '1'
# MATRI_DEPURAR=1 (with MATRI_PRUEBA=1): Godot's debug template, which counts its own memory (MEMORY_STATIC is 0 in a
# release build): to tell the game's memory from the graphics driver's on a phone. Slower; never for a release.
DEPURAR = PRUEBA and os.environ.get('MATRI_DEPURAR') == '1'
# MATRI_LITE=1: a Lite package (Matritellus's, the user, 5 Dec 2026), a package of its own for the humblest phones: its own copy of the
# project (android_copia.py COPY_LITE: the Compatibility renderer, textures at half, the feature "lite", its own package name)
LITE = os.environ.get('MATRI_LITE') == '1'
OUT = ROOT / 'dist' / (('Coconia-Lite' if LITE else 'Coconia') + ('-depurar' if DEPURAR else '-prueba' if PRUEBA else '') + '.apk')
LOG_PATH = '/storage/emulated/0/Android/data/com.lomoxgames.coconia%s/files/godot.log' % ('.lite' if LITE else '')
env = dict(os.environ)
env['JAVA_HOME'] = str(AND / 'jdk-17.0.21+9')
KEYSTORE, ALIAS, PASS_FILE = AND / 'coconia-release.keystore', 'coconia', AND / 'coconia_keystore_pass.txt'
env['GODOT_ANDROID_KEYSTORE_RELEASE_PATH'] = str(KEYSTORE)
env['GODOT_ANDROID_KEYSTORE_RELEASE_USER'] = ALIAS
env['GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD'] = PASS_FILE.read_text().strip()
for _k in ('PATH', 'USER', 'PASSWORD'):                # (the debug template signs with the same key: the phone keeps its data)
    env['GODOT_ANDROID_KEYSTORE_DEBUG_' + _k] = env['GODOT_ANDROID_KEYSTORE_RELEASE_' + _k]

PROJECT = ROOT / 'godot' / 'project.godot'
PRESETS = ROOT / 'godot' / 'export_presets.cfg'


def _version() -> str:
    if len(sys.argv) > 1:
        return sys.argv[1].lstrip('v')
    m = re.search(r'^config/version="([^"]+)"', PROJECT.read_text(encoding='utf8'), re.M)
    if m:
        return m.group(1)
    tag = subprocess.run(['git', 'describe', '--tags', '--abbrev=0'], cwd=ROOT, capture_output=True, text=True).stdout.strip()
    return tag.lstrip('v') or '0.0.0'


VERSION = _version()
if not re.fullmatch(r'\d+\.\d+\.\d+', VERSION):
    sys.exit('the version must be X.Y.Z, not %r' % VERSION)
x, y, z = (int(n) for n in VERSION.split('.'))
CODE = max(1, x * 10000 + y * 100 + z)

text = PROJECT.read_text(encoding='utf8')            # the project: application/config/version
if re.search(r'^config/version=', text, re.M):
    new = re.sub(r'^config/version=.*$', 'config/version="%s"' % VERSION, text, flags=re.M)
else:
    new = text.replace('config/name="Coconia"\n', 'config/name="Coconia"\nconfig/version="%s"\n' % VERSION, 1)
    assert new != text, 'no config/name line in project.godot'
if new != text:
    PROJECT.write_text(new, encoding='utf8', newline='\n')

text = PRESETS.read_text(encoding='utf8')            # the Android preset only (the others have no version/code)
head, sep, rest = text.partition('name="Android"')
assert sep, 'no Android preset'
rest = re.sub(r'^version/code=.*$', 'version/code=%d' % CODE, rest, count=1, flags=re.M)
rest = re.sub(r'^version/name=.*$', 'version/name="%s"' % VERSION, rest, count=1, flags=re.M)
if head + sep + rest != text:
    PRESETS.write_text(head + sep + rest, encoding='utf8', newline='\n')

OUT.parent.mkdir(exist_ok=True)
sys.path.insert(0, str(ROOT / 'tools'))
import android_copia                                 # (after the version is written: the copy takes it from godot/)
COPY = android_copia.prepare(LITE)
import caches_envio                                  # (the ground, the dry plants and the houses made, inside the package: envio.gd)
caches_envio.make(COPY, True, lite=LITE)
_kept = {}
if PRUEBA:                                           # (only in the copy, and put back right after the export)
    LOGGING = ('\n\n[debug]\n\nfile_logging/enable_file_logging=true\nfile_logging/enable_file_logging.pc=true\n'
               'file_logging/log_path="%s"\n' % LOG_PATH)
    # (MATRI_ARGS: more of the game's own arguments, e.g. "--selftest --gpu-partes" to run a self-test mode on the phone)
    ARGS = 'command_line/extra_args="-- --timing%s"' % ((' ' + os.environ['MATRI_ARGS']) if os.environ.get('MATRI_ARGS') else '')
    def _presets(t: str) -> str:
        if re.search(r'^command_line/extra_args=', t, re.M):
            return re.sub(r'^command_line/extra_args=.*$', ARGS, t, count=1, flags=re.M)
        return t.replace('[preset.1.options]\n', '[preset.1.options]\n\n' + ARGS + '\n', 1)
    def _project(t: str) -> str:                     # (every line written out at once: a phone kills a game without warning)
        assert '[application]\n' in t
        return t.replace('[application]\n', '[application]\n\nrun/flush_stdout_on_print=true\n', 1).rstrip('\n') + LOGGING
    for name, change in (('project.godot', _project), ('export_presets.cfg', _presets)):
        f = COPY / name
        _kept[f] = f.read_text(encoding='utf8')
        f.write_text(change(_kept[f]), encoding='utf8', newline='\n')
else:
    ep = COPY / 'export_presets.cfg'
    orig_ep = ep.read_text(encoding='utf8')
    head_ep, sep_ep, rest_ep = orig_ep.partition('name="Android"')
    if sep_ep:
        new_rest_ep = re.sub(r'^exclude_filter="([^"]*)"', lambda m: 'exclude_filter="%s, scripts/selftest.gd"' % m.group(1) if m.group(1) else 'exclude_filter="scripts/selftest.gd"', rest_ep, count=1, flags=re.M)
        if new_rest_ep != rest_ep:
            _kept[ep] = orig_ep
            ep.write_text(head_ep + sep_ep + new_rest_ep, encoding='utf8', newline='\n')
r = subprocess.run([GODOT, '--headless', '--path', str(COPY), '--export-debug' if DEPURAR else '--export-release', 'Android', str(OUT)], env=env, capture_output=True, text=True, encoding='utf8', errors='replace')
for f, t in _kept.items():
    f.write_text(t, encoding='utf8', newline='\n')
if r.returncode != 0 or not OUT.exists():
    print(r.stdout[-3000:], r.stderr[-3000:]); sys.exit('export failed')

def _patch_sparsepck(data: bytes, extra: list) -> bytes:
    """Append sparse bundle entries (rel_path, content_bytes) to Godot 4's assets/assets.sparsepck index."""
    assert data[:4] == b'GDPC', 'unexpected sparsepck header'
    ver, _, _, _, flags = struct.unpack_from('<5I', data, 4)
    assert ver >= 3 and (flags & 0x4), 'unexpected sparsepck version/flags: v%d flags=0x%x' % (ver, flags)
    dir_off = struct.unpack_from('<Q', data, 32)[0]
    fcount = struct.unpack_from('<I', data, dir_off)[0]
    existing = set()
    off = dir_off + 4
    for _ in range(fcount):
        plen = struct.unpack_from('<I', data, off)[0]
        off += 4
        existing.add(data[off:off + plen].rstrip(b'\x00').decode('utf8', 'replace'))
        off += plen + 36
    assert off == len(data), 'sparsepck trailing bytes: %d' % (len(data) - off)
    out = bytearray(data)
    added = 0
    for rel, content in extra:
        if rel in existing:
            continue
        raw = rel.encode('utf8')
        padded = raw + b'\x00' * ((-len(raw)) % 4)
        out += struct.pack('<I', len(padded)) + padded
        out += struct.pack('<QQ', 0, len(content))
        out += hashlib.md5(content).digest()
        out += struct.pack('<I', 0)
        added += 1
    struct.pack_into('<I', out, dir_off, fcount + added)
    return bytes(out)


def _radio_manifest(radio: pathlib.Path) -> bytes:
    """Manifest of radio1..N and their sorted tracks so Android needs no DirAccess scan of the APK."""
    stations = []
    n = 1
    while (radio / ('radio%d' % n)).is_dir():
        d = radio / ('radio%d' % n)
        files = sorted(p.name for p in d.iterdir() if p.is_file() and p.suffix.lower() in ('.ogg', '.mp3', '.wav'))
        stations.append({'dir': 'radio%d' % n, 'files': files})
        n += 1
    return json.dumps({'stations': stations}, ensure_ascii=False, indent=2).encode('utf8')


tmp = OUT.with_name('_radio.apk')
radio = ROOT / 'godot' / 'radio'
radio_entries = []
for p in sorted(radio.rglob('*')):
    rel = p.relative_to(radio).as_posix()
    if p.is_file() and not rel.startswith('_reserva') and p.name not in ('.gdignore', 'LEEME.txt'):
        radio_entries.append(('radio/' + rel, p.read_bytes(), zipfile.ZIP_STORED if p.suffix.lower() in ('.ogg', '.mp3', '.png') else zipfile.ZIP_DEFLATED))
manifest_bytes = _radio_manifest(radio)
radio_entries.append(('radio/index.json', manifest_bytes, zipfile.ZIP_DEFLATED))

with zipfile.ZipFile(OUT) as zin, zipfile.ZipFile(tmp, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zout:
    sparse_found = False
    for it in zin.infolist():
        if it.filename.startswith('META-INF/'):
            continue
        raw = zin.read(it.filename)
        if it.filename == 'assets/assets.sparsepck':
            raw = _patch_sparsepck(raw, [(rel, content) for rel, content, _ in radio_entries])
            sparse_found = True
        ctype = it.compress_type
        if it.filename.startswith('assets/.godot/imported/') and it.filename.endswith('.ctex') and ctype == zipfile.ZIP_STORED:
            if len(zlib.compress(raw, 6)) < len(raw) * 0.92:
                ctype = zipfile.ZIP_DEFLATED
        zi = zipfile.ZipInfo(it.filename, date_time=it.date_time)
        zi.external_attr = it.external_attr
        zout.writestr(zi, raw, compress_type=ctype)
    assert sparse_found, 'assets/assets.sparsepck not found in exported APK'
    for rel, content, ctype in radio_entries:
        zout.writestr('assets/' + rel, content, compress_type=ctype)
n = len(radio_entries)
aligned = OUT.with_name('_aligned.apk')
subprocess.run([str(BT / 'zipalign.exe'), '-f', '-p', '4', str(tmp), str(aligned)], check=True)
signer = str(BT / 'apksigner.bat')
subprocess.run([signer, 'sign', '--v1-signing-enabled', 'false', '--ks', str(KEYSTORE), '--ks-key-alias', ALIAS,
                '--ks-pass', 'file:' + str(PASS_FILE), '--out', str(OUT), str(aligned)], env=env, check=True, shell=True)
subprocess.run([signer, 'verify', str(OUT)], env=env, check=True, shell=True)
# Verify every station and track from index.json is both in the APK and registered in assets.sparsepck
with zipfile.ZipFile(OUT) as zchk:
    names = set(zchk.namelist())
    sd = zchk.read('assets/assets.sparsepck')
    doff = struct.unpack_from('<Q', sd, 32)[0]
    fc = struct.unpack_from('<I', sd, doff)[0]
    indexed = set()
    pos = doff + 4
    for _ in range(fc):
        pl = struct.unpack_from('<I', sd, pos)[0]
        pos += 4
        indexed.add(sd[pos:pos + pl].rstrip(b'\x00').decode('utf8', 'replace'))
        pos += pl + 36
    assert pos == len(sd), 'corrupt sparsepck after patch'
    mf = json.loads(zchk.read('assets/radio/index.json').decode('utf8'))
    assert mf['stations'], 'no radio stations in index.json'
    assert 'radio/index.json' in indexed, 'radio/index.json missing from sparsepck'
    for st in mf['stations']:
        assert st['files'], 'empty station: ' + st['dir']
        for fn in st['files']:
            rel = 'radio/%s/%s' % (st['dir'], fn)
            assert ('assets/' + rel) in names and rel in indexed, 'missing radio track in APK/sparsepck: ' + rel
for f in (tmp, aligned, OUT.with_name(OUT.name + '.idsig')):
    if f.exists():
        f.unlink()
print('%s: version %s (code %d), %.0f MB, %d radio files (%d stations, sparsepck=%d), signed and verified' % (
    OUT, VERSION, CODE, OUT.stat().st_size / 2 ** 20, n, len(mf['stations']), fc))
