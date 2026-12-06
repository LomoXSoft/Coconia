"""Merge a batch of Japanese texts into godot/scripts/loc_ja.gd (guion/japanese_style.md).

    python tools/ja_merge.py batch.json [batch2.json ...]     # {"key": value, ...}
    python tools/ja_merge.py --check                          # only check what loc_ja.gd has
    python tools/ja_merge.py --dry batch.json                 # check a batch (with what loc_ja.gd has), write nothing

Every key must exist in loc.gd's TX, have exactly the shape of its "en" (outer and inner lengths), and keep the
English's %-formats in the same order, its <button> tokens and its {calle}-style tokens. {a|b} and [[a|b]] pairs may
be left out. loc_ja.gd is written in loc.gd's key order, with CRLF like loc.gd.
"""
import ast, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOC = ROOT / 'godot/scripts/loc.gd'
JA = ROOT / 'godot/scripts/loc_ja.gd'


def literal(src: str, start: str):
    i = src.index(start) + len(start)
    out, depth, k, instr = [], 0, i, None
    while True:
        c = src[k]
        if instr:
            out.append(c)
            if c == '\\':
                out.append(src[k + 1]); k += 2; continue
            if c == instr:
                instr = None
        elif c in '"\'':
            instr = c; out.append(c)
        elif c == '#':
            while src[k] != '\n':
                k += 1
            continue
        else:
            out.append(c)
            if c in '{[':
                depth += 1
            elif c in '}]':
                depth -= 1
                if depth == 0:
                    break
        k += 1
    return ast.literal_eval(''.join(out))


def strings(v):
    if isinstance(v, str):
        return [v]
    return [x for i in v for x in strings(i)]


FMT = re.compile(r'%(?:\.\d+)?[sdf%]')
BTN = re.compile(r'<[a-z_]+>')
TOK = re.compile(r'\{(?:calle|ruta|nota|pena|quien|[a-z_]+)\}')


def problems(key, ja, en):
    out = []
    if type(ja) != type(en):
        return ['%s: %s where the English is %s' % (key, type(ja).__name__, type(en).__name__)]
    if isinstance(en, list):
        if len(ja) != len(en):
            return ['%s: %d items where the English has %d' % (key, len(ja), len(en))]
        for i, (a, b) in enumerate(zip(ja, en)):
            out += problems('%s[%d]' % (key, i), a, b)
        return out
    if FMT.findall(ja) != FMT.findall(en):
        out.append('%s: formats %s, English %s' % (key, FMT.findall(ja), FMT.findall(en)))
    if sorted(BTN.findall(ja)) != sorted(BTN.findall(en)):
        out.append('%s: buttons %s, English %s' % (key, BTN.findall(ja), BTN.findall(en)))
    if sorted(TOK.findall(ja)) != sorted(TOK.findall(en)):
        out.append('%s: tokens %s, English %s' % (key, TOK.findall(ja), TOK.findall(en)))
    if '«' in ja or '»' in ja:
        out.append('%s: «» in Japanese (use 「」)' % key)
    if re.search(r'ロリ(?![ー])', ja.replace('ローリ', '')):
        out.append('%s: ロリ (Loli is ローリ)' % key)
    return out


def main():
    src = LOC.read_text(encoding='utf-8')
    tx = literal(src, 'const TX := ')
    order = [k for k in re.findall(r'^\t"([A-Za-z0-9_]+)": \{', src, re.M) if k in tx]
    have = literal(JA.read_text(encoding='utf-8'), 'const JA := ') if JA.exists() else {}
    for f in [a for a in sys.argv[1:] if not a.startswith('--')]:
        have.update(json.loads(Path(f).read_text(encoding='utf-8')))
    bad = []
    for k, v in have.items():
        if k not in tx or not isinstance(tx[k], dict) or 'en' not in tx[k]:
            bad.append('%s: not a key of loc.gd' % k)
        else:
            bad += problems(k, v, tx[k]['en'])
    if bad:
        print('\n'.join(bad))
        sys.exit(1)
    if '--check' not in sys.argv and '--dry' not in sys.argv:
        lines = ['## Japanese texts ("ja"): written to guion/japanese_style.md, merged by tools/ja_merge.py (which checks',
                 '## their shape against the English). A key that is not here shows the English.',
                 'extends RefCounted', '', 'const JA := {']
        for k in order:
            if k in have:
                lines.append('\t%s: %s,' % (json.dumps(k), json.dumps(have[k], ensure_ascii=False)))
        lines.append('}')
        JA.write_text('\r\n'.join(lines) + '\r\n', encoding='utf-8', newline='')
    n = sum(len(strings(v)) for v in have.values())
    total = sum(len(strings(tx[k]['en'])) for k in order if isinstance(tx[k], dict) and 'en' in tx[k])
    print('ok: %d keys, %d of %d lines in Japanese' % (len(have), n, total))


main()
