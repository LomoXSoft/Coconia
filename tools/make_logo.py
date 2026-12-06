"""Draws the Coconia crest and writes godot/icon.png (512), godot/assets/logo.png (1024) and godot/icon.ico.

Our own drawing, in the style of the Matritellus crest (ink outline, gold border, flat warm colours, the name on a
ribbon), of what the crest of Camuñas carries: the eight-pointed cross, the horned mask of the Pecados and the
saffron flowers at the foot. The real one (referencias/camunas/escudo_real.png) is only the reference.

  pip install pillow
  python tools/make_logo.py
"""
import math, os
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
S = 4                      # supersampling
W = 1024 * S
img = Image.new('RGBA', (W, W), (0, 0, 0, 0))
d = ImageDraw.Draw(img)
def P(x, y): return (x * S, y * S)
def poly(pts, **kw): d.polygon([P(*p) for p in pts], **kw)

INK = (62, 42, 28, 255); GOLD = (232, 178, 58, 255); STONE = (245, 232, 200, 255)
RED = (196, 66, 50, 255); STRAW = (247, 214, 108, 255); SKY = (120, 186, 226, 255)
SILVER = (244, 242, 234, 255); SHADE = (203, 206, 210, 255)
MASK = (214, 62, 46, 255); BEAD = (252, 250, 244, 255)
PETAL = (150, 104, 196, 255); PETAL_D = (116, 76, 164, 255); THREAD = (226, 74, 40, 255); LEAF = (58, 140, 78, 255)

# --- shield outline: flat top, straight sides, rounded point (the same one as Matritellus's) ---
def shield(inset):
    pts = [(152 + inset, 96 + inset), (872 - inset, 96 + inset), (872 - inset, 520)]
    for i in range(0, 41):
        t = i / 40
        pts.append((512 + (360 - inset) * math.cos(t * math.pi / 2), 520 + (340 - inset) * math.sin(t * math.pi / 2)))
    for i in range(40, -1, -1):
        t = i / 40
        pts.append((512 - (360 - inset) * math.cos(t * math.pi / 2), 520 + (340 - inset) * math.sin(t * math.pi / 2)))
    pts.append((152 + inset, 520))
    return pts

poly(shield(-14), fill=INK)
poly(shield(0), fill=GOLD)
poly(shield(21), fill=INK)                                  # a thin ink line, so the straw half does not melt into the gold
mask = Image.new('L', (W, W), 0)
ImageDraw.Draw(mask).polygon([P(*p) for p in shield(27)], fill=255)
field = Image.new('RGBA', (W, W), (0, 0, 0, 0))
f = ImageDraw.Draw(field)
def fpoly(pts, col): f.polygon([P(*p) for p in pts], fill=col)
def fline(a, b, col, w): f.line([P(*a), P(*b)], fill=col, width=int(w * S))
def fdot(x, y, r, col): f.ellipse([P(x - r, y - r), P(x + r, y + r)], fill=col)

f.rectangle([P(0, 0), P(512, 1024)], fill=RED)             # left: red
f.rectangle([P(512, 0), P(1024, 1024)], fill=STRAW)        # right: straw yellow

# --- the foot: a blue point rising between the two halves ---
APEX = (512, 596)
def foot_side(sign):
    return [(512 + sign * 400 * t, APEX[1] + 300 * t ** 1.55) for t in [i / 30 for i in range(31)]]
left, right = foot_side(-1), foot_side(1)
fpoly(left[::-1] + right + [(1024, 1024), (0, 1024)], SKY)

# --- left: the eight-pointed cross, each arm with a lit and a shaded half ---
CX, CY, R = 345, 372, 146
def arm(a):
    ca, sa = math.cos(a), math.sin(a)
    def tp(u, v): return (CX + u * ca - v * sa, CY + u * sa + v * ca)   # u along the arm, v across it
    tip_l, tip_r, notch = tp(R, -R * 0.40), tp(R, R * 0.40), tp(R * 0.70, 0)
    fpoly([(CX, CY), tip_l, notch], SILVER)
    fpoly([(CX, CY), notch, tip_r], SHADE)
for k in range(4):
    arm(math.radians(-90 + 90 * k))

# --- right: the horned mask ---
MX, MY = 692, 400
horns = Image.new('L', (W, W), 0)
h = ImageDraw.Draw(horns)
h.ellipse([P(MX - 118, 168), P(MX + 118, 404)], fill=255)   # a crescent open to the sky
h.ellipse([P(MX - 86, 120), P(MX + 86, 322)], fill=0)
h.rectangle([P(MX - 40, 120), P(MX + 40, 250)], fill=0)
field.paste(Image.new('RGBA', (W, W), INK), (0, 0), horns)
for sgn in (-1, 1):                                         # beads up each horn
    for a, r in ((187, 7.5), (168, 8), (150, 8)):
        ang = math.radians(a)
        x = MX + sgn * abs(math.cos(ang)) * 102
        y = 286 - math.sin(ang) * 108 if a < 180 else 286 + abs(math.sin(ang)) * 108
        fdot(x, y, r, BEAD)
f.ellipse([P(MX - 102, MY - 122), P(MX + 102, MY + 142)], fill=INK)       # the fringe round the face
f.ellipse([P(MX - 84, MY - 78), P(MX + 84, MY + 98)], fill=MASK)          # the face
for a in list(range(-130, -49, 16)) + list(range(50, 131, 16)):           # beads on the fringe, brow and chin
    ang = math.radians(a)
    fdot(MX + math.cos(ang) * 78, MY + 10 + math.sin(ang) * 113, 8.5, BEAD)
for sgn in (-1, 1):                                         # eyes
    fdot(MX + sgn * 36, MY - 22, 23, INK)
    fdot(MX + sgn * 36 - 7, MY - 30, 6, BEAD)
f.rounded_rectangle([P(MX - 11, MY - 34), P(MX + 11, MY + 34)], radius=9 * S, outline=INK, width=7 * S)   # the long nose
f.rectangle([P(MX - 11, MY - 40), P(MX + 11, MY - 22)], fill=MASK)        # open at the top, between the eyes
f.chord([P(MX - 50, MY + 18), P(MX + 50, MY + 82)], 0, 180, fill=INK)     # a wide grin
fpoly([(MX - 26, MY + 50), (MX - 14, MY + 50), (MX - 20, MY + 64)], BEAD) # two fangs
fpoly([(MX + 14, MY + 50), (MX + 26, MY + 50), (MX + 20, MY + 64)], BEAD)

# --- the foot: saffron flowers, lilac with their three red threads ---
ROOT = (512, 836)
def blade(a, length, col, w):
    fline(ROOT, (ROOT[0] + math.cos(a) * length, ROOT[1] + math.sin(a) * length), col, w)
def petal(x, y, a, length, half, col):
    ca, sa = math.cos(a), math.sin(a)
    pts = []
    for i in range(0, 25):                                   # a pointed leaf shape
        t = i / 24
        v = half * math.sin(t * math.pi) ** 0.8 * (1 - 0.35 * t)
        pts.append((t * length, v))
    pts += [(u, -v) for u, v in pts[::-1]]
    fpoly([(x + u * ca - v * sa, y + u * sa + v * ca) for u, v in pts], col)
def flower(a, stem, size):
    x, y = ROOT[0] + math.cos(a) * stem, ROOT[1] + math.sin(a) * stem
    fline(ROOT, (x, y), LEAF, 7)
    for da in (-0.52, 0.52):
        petal(x, y, a + da, size, size * 0.30, PETAL_D)
    for da in (-0.22, 0.0, 0.22):
        tx, ty = x + math.cos(a + da) * size * 1.16, y + math.sin(a + da) * size * 1.16
        fline((x, y), (tx, ty), THREAD, 6)
        fdot(tx, ty, 5, THREAD)
    petal(x, y, a, size * 0.84, size * 0.30, PETAL)
for deg, length in ((-158, 150), (-22, 150), (-124, 120), (-56, 120)):   # leaves first, behind
    blade(math.radians(deg), length * 0.55, LEAF, 6)
for deg, stem, size in ((-141, 128, 62), (-39, 128, 62), (-116, 108, 66), (-64, 108, 66), (-90, 96, 72)):
    flower(math.radians(deg), stem, size)
f.pieslice([P(ROOT[0] - 34, ROOT[1] - 16), P(ROOT[0] + 34, ROOT[1] + 30)], 180, 360, fill=LEAF)   # the tuft they grow from

# --- gold lines between the three parts ---
fline((512, 90), APEX, GOLD, 10)
for side in (left, right):
    f.line([P(*p) for p in side], fill=GOLD, width=10 * S, joint='curve')
fdot(APEX[0], APEX[1], 5, GOLD)
img.paste(field, (0, 0), mask)

# --- ribbon with the name ---
poly([(112, 846), (912, 846), (880, 900), (912, 956), (112, 956), (144, 900)], fill=INK)
poly([(128, 858), (896, 858), (868, 900), (896, 944), (128, 944), (156, 900)], fill=STONE)
font = None
for name in ('arialbd.ttf', 'segoeuib.ttf', 'DejaVuSans-Bold.ttf'):
    try:
        font = ImageFont.truetype(name, 62 * S); break
    except OSError:
        pass
txt = 'COCONIA'
if font:
    box = d.textbbox((0, 0), txt, font=font)
    d.text(((W - (box[2] - box[0])) / 2 - box[0], 901 * S - (box[3] - box[1]) / 2 - box[1]), txt, font=font, fill=INK)

out = img.resize((1024, 1024), Image.LANCZOS)
os.makedirs(os.path.join(HERE, '..', 'godot', 'assets'), exist_ok=True)
out.save(os.path.join(HERE, '..', 'godot', 'assets', 'logo.png'))
out.resize((512, 512), Image.LANCZOS).save(os.path.join(HERE, '..', 'godot', 'icon.png'))
out.save(os.path.join(HERE, '..', 'godot', 'icon.ico'), sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (16, 16)])
print('logo written')
