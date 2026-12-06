"""The light's levels side by side (luz.gd; selftest --comparaluz): shots/luz_<hour>_<view>_<level>.png -> one strip per
hour and view, «actual | nivel 1 | nivel 2», into the folder given (default shots/luz_tiras)."""
import glob, os, re, sys
from PIL import Image, ImageDraw, ImageFont

root = os.path.join(os.path.dirname(__file__), "..", "godot", "shots")
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, "luz_tiras")
os.makedirs(out, exist_ok=True)
names = {0: "actual", 1: "nivel 1", 2: "nivel 2"}
groups = {}
for f in glob.glob(os.path.join(root, "luz_*_*_[012].png")):
    m = re.match(r"luz_(.+)_([a-z]+)_([012])\.png$", os.path.basename(f))
    if m:
        groups.setdefault((m.group(1), m.group(2)), {})[int(m.group(3))] = f
try:
    font = ImageFont.truetype("arial.ttf", 30)
except OSError:
    font = ImageFont.load_default()
for (hour, view), lv in sorted(groups.items()):
    if len(lv) < 3:
        continue
    ims = [Image.open(lv[k]).convert("RGB") for k in (0, 1, 2)]
    w, h = ims[0].size
    w2, h2 = w // 2, h // 2
    strip = Image.new("RGB", (w2 * 3 + 8, h2), (20, 20, 20))
    for k, im in enumerate(ims):
        strip.paste(im.resize((w2, h2), Image.LANCZOS), (k * (w2 + 4), 0))
        d = ImageDraw.Draw(strip)
        hh = float(hour.replace("h", "."))
        label = "%s · %d:%02d" % (names[k], int(hh), round((hh - int(hh)) * 60))
        d.rectangle([k * (w2 + 4) + 8, 8, k * (w2 + 4) + 18 + d.textlength(label, font=font), 48], fill=(0, 0, 0))
        d.text((k * (w2 + 4) + 13, 10), label, fill=(255, 255, 255), font=font)
    strip.save(os.path.join(out, "luz_%s_%s.jpg" % (hour, view)), quality=88)
    print("strip", hour, view)
