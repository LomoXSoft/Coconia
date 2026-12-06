"""The missions' register (godot/data/misiones.json), checked against the scripts, and drawn.

    python tools/misiones.py            checks it; writes guion/misiones_registro.html (the graph and a row per mission)
    python tools/misiones.py --solo     checks it, writes nothing

What it checks (the user, 2 Dec 2026: a single register, so that missions stop getting tangled):
  - ids are unique, the kinds known, every "necesita" names an entry, there are no loops, and every entry can be
    reached from those that need nothing (by the edges the register declares: not proven in play);
  - every title / txt key is in loc.gd; every "cadena" is a card of missions.gd STEPS; every "juego:" a MINIGAMES id;
  - every "stat:key" is assigned somewhere in the scripts (G.stats["key"] = ... / stats["key"] = ...);
  - every "fn:member.method": the member is a var of game.gd and some script has that func (the self-test, mode
    `registro`, checks the real objects have it);
  - every errand, job, "de fondo" line and story entry off the chain says which dev-menu jumps (game.gd DEV_OTHERS)
    lead to it ("dev"), and every jump belongs to one;
  - every entry with a "script" has a "marca" (marcas.gd asks them in that order), unrepeated; the script is a var of
    game.gd and its file has func givers(.
It reads godot/scripts/*.gd only (never anything else in godot/data). Exit code 1 if anything fails.
"""
import html
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPTS = ROOT / "godot" / "scripts"
REG = ROOT / "godot" / "data" / "misiones.json"
OUT = ROOT / "guion" / "misiones_registro.html"
KINDS = ["historia", "encargo", "fondo", "trabajo", "juego", "sistema"]
CONDS = ["abierta", "hecha", "ahora", "ve"]


def terms(cond: str) -> list:
    out = []
    for alt in cond.split(" | "):
        for t in alt.split():
            out.append(t.lstrip("!"))
    return out


def main() -> int:
    reg = json.loads(REG.read_text(encoding="utf-8"))
    ms = reg["misiones"]
    src = {p.name: p.read_text(encoding="utf-8", errors="replace") for p in sorted(SCRIPTS.glob("*.gd"))}
    code = "\n".join(t for n, t in src.items() if n != "selftest.gd")
    loc = src["loc.gd"]
    bad = []
    sin_salto = []

    ids = [m["id"] for m in ms]
    by = {m["id"]: m for m in ms}
    for i in sorted(set(i for i in ids if ids.count(i) > 1)):
        bad.append("id repetido: %s" % i)
    for m in ms:
        mid = m["id"]
        if m.get("tipo") not in KINDS:
            bad.append("%s: tipo desconocido %r" % (mid, m.get("tipo")))
        if not isinstance(m.get("golismeo", True), bool):
            bad.append("%s: golismeo %r no es true/false" % (mid, m["golismeo"]))
        for n in m.get("necesita", []):
            if n not in by:
                bad.append("%s: necesita %r, que no está" % (mid, n))
        for k in ["titulo", "txt"]:
            if k in m and not re.search(r'^\t"%s":' % re.escape(m[k]), loc, re.M):
                bad.append("%s: %s %r no está en loc.gd" % (mid, k, m[k]))
        if "cadena" in m and not re.search(r'"card": "%s"' % re.escape(m["cadena"]), src["missions.gd"]):
            bad.append("%s: cadena %r no es una tarjeta de missions.gd" % (mid, m["cadena"]))
        for k in CONDS:
            for t in terms(m.get(k, "")):
                kind, _, arg = t.partition(":")
                if kind == "stat":
                    if not re.search(r'stats\["%s"\]\s*=(?!=)' % re.escape(arg), code):
                        bad.append("%s: %s usa stat:%s, que ningún script asigna" % (mid, k, arg))
                elif kind == "juego":
                    if not re.search(r'^\t"%s": \{' % re.escape(arg), src["missions.gd"], re.M):
                        bad.append("%s: juego:%s no está en MINIGAMES" % (mid, arg))
                elif kind == "fn":
                    member, _, method = arg.partition(".")
                    if not re.search(r'^var %s\b' % re.escape(member), src["game.gd"], re.M):
                        bad.append("%s: fn:%s, game.gd no tiene var %s" % (mid, arg, member))
                    if not re.search(r'^func %s\(' % re.escape(method), code, re.M):
                        bad.append("%s: fn:%s, ningún script tiene func %s" % (mid, arg, method))
                elif kind in ["step", "negocio", "lado", "fase"]:
                    pass
                else:
                    bad.append("%s: %s, término desconocido %r" % (mid, k, t))
    # loops, and what cannot be reached
    state = {}

    def visit(i, path):
        if state.get(i) == 1:
            bad.append("bucle: %s" % " → ".join(path + [i]))
            return
        if state.get(i) == 2:
            return
        state[i] = 1
        for n in by[i].get("necesita", []):
            if n in by:
                visit(n, path + [i])
        state[i] = 2
    for i in by:
        visit(i, [])
    reach = {i for i in by if not by[i].get("necesita")}
    grew = True
    while grew:
        grew = False
        for i, m in by.items():
            if i not in reach and all(n in reach for n in m.get("necesita", [])):
                reach.add(i)
                grew = True
    for i in by:
        if i not in reach:
            bad.append("%s: no se llega desde el principio (por lo que dice el registro)" % i)
    # the map's givers: marcas.gd asks the scripts in the register's "marca" order (registro.gd marcadores())
    if "RegistroS.marcadores()" not in src["marcas.gd"]:
        bad.append("marcas.gd ya no recorre RegistroS.marcadores()")
    marcas = [m for m in ms if "marca" in m]
    for m in marcas:
        x = m.get("script", "")
        if not isinstance(m["marca"], int):
            bad.append("%s: marca %r no es un número" % (m["id"], m["marca"]))
        if not x:
            bad.append("%s: tiene marca y no script" % m["id"])
            continue
        if x == "game":                     # (game.gd itself: Josefa's errands and the Thursday ham)
            if not re.search(r'^func givers\(', src["game.gd"], re.M):
                bad.append("%s: game.gd no tiene func givers(" % m["id"])
            continue
        var = re.search(r'^var %s\b.*$' % re.escape(x), src["game.gd"], re.M)
        if not var:
            bad.append("%s: script %s, game.gd no tiene var %s" % (m["id"], x, x))
            continue
        files = [x + ".gd"] + re.findall(r'\(([a-z_]+\.gd)\)', var.group(0))   # its own file, or the one game.gd's comment names
        if not any(re.search(r'^func givers\(', src.get(g, ""), re.M) for g in files):
            bad.append("%s: ni %s tiene func givers(" % (m["id"], " ni ".join(files)))
    # the developer's page (game.gd DEV_OTHERS): every errand, job, "de fondo" line and story entry off the chain says
    # which of its jumps lead to it ("dev"; [] for none yet), and every jump belongs to some entry
    block = re.search(r'^const DEV_OTHERS := \[(.*?)^\]', src["game.gd"], re.M | re.S)
    jumps = re.findall(r'\[\[?"([a-z_]+)", "[a-z_]+"\]', block.group(1)) if block else []
    if not jumps:
        bad.append("game.gd: no encuentro DEV_OTHERS")
    used = set()
    for m in ms:
        if m["tipo"] in ["encargo", "trabajo", "fondo"] or (m["tipo"] == "historia" and "cadena" not in m):
            if "dev" not in m:
                bad.append("%s: le falta \"dev\" (los saltos del menú de desarrollo; [] si no tiene)" % m["id"])
        for j in m.get("dev", []):
            used.add(j)
            if j not in jumps:
                bad.append("%s: dev %r no está en DEV_OTHERS" % (m["id"], j))
    for j in jumps:
        if j not in used:
            bad.append("DEV_OTHERS: el salto %r no es de ninguna entrada" % j)
    sin_salto[:] = [m["id"] for m in ms if m.get("dev") == []]
    nums = [m["marca"] for m in marcas]
    for k in sorted(set(k for k in nums if nums.count(k) > 1)):
        bad.append("marca %s repetida" % k)
    for m in ms:
        if m.get("script") and "marca" not in m:
            bad.append("%s: tiene script y no marca (marcas.gd no le preguntará)" % m["id"])

    if bad:
        print("REGISTRO FAILED (%d)" % len(bad))
        for b in bad:
            print("  " + b)
        return 1
    counts = {k: sum(1 for m in ms if m["tipo"] == k) for k in KINDS}
    if sin_salto:
        print("  (sin salto en el menú de desarrollo: %s)" % ", ".join(sin_salto))
    print("REGISTRO OK: %d entradas (%s); todas se alcanzan, sin bucles" % (len(ms), ", ".join("%s %d" % kv for kv in counts.items())))
    if "--solo" not in sys.argv:
        draw(ms)
        print("  " + str(OUT.relative_to(ROOT)))
    return 0


def draw(ms: list) -> None:
    def tit(m):
        t = re.search(r'^\t"%s": \{"es": "([^"]*)"' % re.escape(m["titulo"]),
                      (SCRIPTS / "loc.gd").read_text(encoding="utf-8"), re.M)
        return t.group(1) if t else m["titulo"]
    names = {m["id"]: tit(m) for m in ms}
    lines = ["flowchart LR"]
    for k in KINDS:
        lines.append("  classDef %s fill:var(--%s),stroke:#333,color:#111" % (k, k))
    for m in ms:
        label = names[m["id"]].replace('"', "'")
        lines.append('  %s["%s"]:::%s' % (m["id"].replace("ñ", "n"), label, m["tipo"]))
    for m in ms:
        for n in m.get("necesita", []):
            lines.append("  %s --> %s" % (n.replace("ñ", "n"), m["id"].replace("ñ", "n")))
    rows = []
    for k in KINDS:
        for m in [m for m in ms if m["tipo"] == k]:
            rows.append("<tr class='%s'><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>" % (
                k, html.escape(names[m["id"]]), k, html.escape(m.get("da", "")),
                html.escape(", ".join(names.get(n, n) for n in m.get("necesita", [])) or "—"),
                html.escape(m.get("cuando", "")), html.escape(m.get("premio", ""))))
    page = """<!doctype html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Registro de misiones</title>
<style>
:root{--historia:#f4c27a;--encargo:#9cc9f0;--fondo:#b9e0a5;--trabajo:#e6e6e6;--juego:#d8b4f0;--sistema:#f0d8b4;--bg:#fbf8f2;--fg:#222}
body{background:var(--bg);color:var(--fg);font:15px/1.4 system-ui,sans-serif;margin:0;padding:16px}
h1{font-size:22px;margin:0 0 4px} p{margin:4px 0 12px;color:#555}
.graf{overflow-x:auto;background:#fff;border:1px solid #ddd;border-radius:8px;padding:8px}
table{border-collapse:collapse;width:100%;margin-top:16px;font-size:14px} td,th{border-bottom:1px solid #ddd;padding:6px;text-align:left;vertical-align:top}
""" + "".join("tr.%s td:first-child{border-left:6px solid var(--%s)}" % (k, k) for k in KINDS) + """
</style></head><body>
<h1>Registro de misiones</h1>
<p>Generado por <code>tools/misiones.py</code> desde <code>godot/data/misiones.json</code>: no lo edites a mano. Una flecha va de lo que hace falta a lo que abre. Colores: historia, encargo, de fondo, trabajo, juego, sistema.</p>
<div class="graf"><pre class="mermaid">
""" + html.escape("\n".join(lines)) + """
</pre></div>
<table><tr><th>Misión</th><th>Tipo</th><th>La da</th><th>Necesita</th><th>Cuándo</th><th>Premio</th></tr>
""" + "\n".join(rows) + """
</table>
<script src="https://cdnjs.cloudflare.com/ajax/libs/mermaid/10.9.1/mermaid.min.js"></script>
<script>
const cs = getComputedStyle(document.documentElement);
document.querySelectorAll('pre.mermaid').forEach(p => { p.textContent = p.textContent.replace(/var\\(--([a-z]+)\\)/g, (_, k) => cs.getPropertyValue('--' + k).trim()); });
mermaid.initialize({startOnLoad: true, theme: 'base', flowchart: {useMaxWidth: false}});
</script>
</body></html>
"""
    OUT.write_text(page, encoding="utf-8")


if __name__ == "__main__":
    sys.exit(main())
