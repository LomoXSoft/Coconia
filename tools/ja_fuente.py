"""Trim the Japanese font to what Japanese text needs (guion/japanese_style.md).

    python tools/ja_fuente.py SOURCE.woff2

SOURCE is the full Noto Sans CJK (Blender 4.5: datafiles/fonts/Noto Sans CJK Regular.woff2, OFL). Kept: ASCII and
Latin-1, general punctuation, every character of JIS X 0208 (kana, the jōyō kanji and the rest of levels 1 and 2, full-width
forms), the half-width katakana, and anything loc_ja.gd uses beyond that. A fixed set, so the next batch of
translations does not hit a missing character. The Japanese forms of the kanji are made the default (see below). Writes godot/assets/fuentes/NotoSansCJK-Regular.woff2 (then --import).
Needs fonttools and brotli (pip).
"""
import sys
from pathlib import Path
from fontTools import subset
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'godot/assets/fuentes/NotoSansCJK-Regular.woff2'

chars = set(range(0x20, 0x7F)) | set(range(0xA0, 0x180)) | set(range(0x2000, 0x2070)) | set(range(0x2190, 0x21A0))
chars |= set(range(0x3000, 0x3100)) | set(range(0xFF00, 0xFFF0)) | {0x20AC, 0x2116, 0x2122, 0x25B2, 0x25BC, 0x25C0, 0x25B6, 0x2605, 0x2606, 0x266A, 0x30FB}
for hi in range(0x81, 0xF0):                          # every double-byte Shift_JIS code: JIS X 0208
    for lo in range(0x40, 0xFD):
        try:
            chars.add(ord(bytes([hi, lo]).decode('shift_jis')))
        except (UnicodeDecodeError, TypeError):
            pass
ja = (ROOT / 'godot/scripts/loc_ja.gd').read_text(encoding='utf-8')
chars |= {ord(c) for c in ja if ord(c) > 0x7F}

font = TTFont(sys.argv[1])
# The font is Noto Sans CJK "SC": by default its kanji have the Chinese forms, and the Japanese ones come from its
# "locl" for Japanese, which Godot's text does not ask for. So the Japanese forms are made the default ones: every
# character the Japanese locl changes points straight at its Japanese glyph.
gsub = font['GSUB'].table
loclj = set()
for sr in gsub.ScriptList.ScriptRecord:
    for lr in sr.Script.LangSysRecord:
        if lr.LangSysTag.strip() == 'JAN':
            for fi in lr.LangSys.FeatureIndex:
                fr = gsub.FeatureList.FeatureRecord[fi]
                if fr.FeatureTag == 'locl':
                    loclj |= set(fr.Feature.LookupListIndex)
jp = {}
for li in loclj:
    lk = gsub.LookupList.Lookup[li]
    for st in lk.SubTable:
        if lk.LookupType == 7:
            st = st.ExtSubTable
        if hasattr(st, 'mapping'):
            jp.update(st.mapping)
moved = 0
for t in font['cmap'].tables:
    if t.isUnicode():
        for cp, g in list(t.cmap.items()):
            if g in jp:
                t.cmap[cp] = jp[g]
                moved += 1
opts = subset.Options()
opts.flavor = 'woff2'
opts.layout_features = ['*']                          # (locl: the Japanese forms; vert, palt…)
opts.name_IDs = ['*']
opts.name_languages = ['*']
opts.notdef_outline = True
sub = subset.Subsetter(opts)
sub.populate(unicodes=sorted(chars))
sub.subset(font)
font.flavor = 'woff2'
font.save(str(OUT))
print('%d characters asked, %d in the font, %d set to their Japanese form, %.1f MB' % (len(chars), len(font.getBestCmap()), moved, OUT.stat().st_size / 1e6))
