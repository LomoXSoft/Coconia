"""The Corpus documentary: under a minute of the Pecados y Danzantes filmed as a television report (the game's
selftest --documental-corpus, godot/scripts/documental_corpus.gd), wide (16:9) and upright (9:16), 1080p at 60.

    python tools/make_documental_corpus.py --preview        a still or two of each shot in both forms, and a sheet of
                                                            each: logs/documental_corpus/preview_16x9.jpg, _9x16.jpg
    python tools/make_documental_corpus.py                  record both and cut them
    python tools/make_documental_corpus.py --solo=16x9      only one of them (or --solo=9x16)
    python tools/make_documental_corpus.py --tramo=18,23    only that stretch of the film (a trial; it is not cut)
    python tools/make_documental_corpus.py --preview --planos=08c,10   only the stills of the shots whose names begin so
    python tools/make_documental_corpus.py --cut            cut again from what is already recorded

The frames and the sound go to logs/documental_corpus/ (not in the repository); the films, to X:/Coconia_videos/
(outside it: no video goes into the repository).

The sound is the game's own, as it is heard from where each shot's camera is: Godot records it (--write-movie) in
step with the frames, a sixtieth of a second of sound for each. Under it all the way, low, a rumble of drums made
here (bed()): nothing recorded, nobody's to credit.
"""
import math
import os
import re
import struct
import subprocess
import sys
import time
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = "C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe"
FFMPEG = "C:/Users/luis_/AppData/Local/Microsoft/WinGet/Links/ffmpeg.exe"
OUT = os.path.join(ROOT, "logs", "documental_corpus")
FILMS = "X:/Coconia_videos"
FPS = 60
FORMS = {"16x9": {"size": (1920, 1080), "window": "960x540", "args": []},
         "9x16": {"size": (1080, 1920), "window": "540x960", "args": ["--vertical"]}}


def wait_for_godot(limit=600):
    """Godot is shared with other sessions: wait for it to be free, ten minutes at most."""
    t0 = time.time()
    while time.time() - t0 < limit:
        out = subprocess.run(["tasklist"], capture_output=True, text=True, errors="replace").stdout.lower()
        if "godot" not in out:
            return
        time.sleep(5)
    print("Godot still busy after %d s: going on all the same" % limit)


def run_godot(cmd, log_p, timeout, label):
    """Runs it with a time limit, and stops at once on a script that does not parse (Godot hangs on those)."""
    os.makedirs(os.path.dirname(log_p), exist_ok=True)
    wait_for_godot()
    with open(log_p, "w", encoding="utf-8", errors="replace", buffering=1) as log:
        proc = subprocess.Popen(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace")
        t0 = time.time()
        bad = []
        for line in proc.stdout:
            log.write(line)
            if "Parse Error:" in line or "Failed to load script" in line:
                bad.append(line.strip())
                if len(bad) >= 3:
                    proc.kill()
                    break
            if time.time() - t0 > timeout:
                proc.kill()
                raise RuntimeError("%s timed out after %d s (see %s)" % (label, timeout, log_p))
        rc = proc.wait()
    if bad:
        raise RuntimeError("%s: script error:\n%s" % (label, "\n".join(bad)))
    if rc != 0:
        raise RuntimeError("%s failed (exit %d): see %s" % (label, rc, log_p))


def base_cmd(form, window=True):
    return [GODOT, "--path", os.path.join(ROOT, "godot"), "--resolution", FORMS[form]["window"]]


def preview(forms, planos=""):
    from PIL import Image, ImageDraw
    pdir = os.path.join(OUT, "preview")
    os.makedirs(pdir, exist_ok=True)
    for form in forms:
        for f in os.listdir(pdir):
            if f.startswith("p_%s_" % form) and (not planos or any(f.startswith("p_%s_%s" % (form, p)) for p in planos.split(","))):
                os.remove(os.path.join(pdir, f))
        cmd = base_cmd(form) + ["--fixed-fps", "30", "--", "--selftest", "--documental-corpus", "--preview"] + FORMS[form]["args"]
        if planos:
            cmd.append("--planos=" + planos)
        run_godot(cmd, os.path.join(OUT, "preview_%s.log" % form), 900, "preview " + form)
        names = sorted(f for f in os.listdir(pdir) if f.startswith("p_%s_" % form))
        tall = form == "9x16"
        cols = 8 if tall else 5
        w, h = (270, 480) if tall else (480, 270)
        rows = (len(names) + cols - 1) // cols
        sheet = Image.new("RGB", (cols * w, rows * h), (28, 28, 28))
        draw = ImageDraw.Draw(sheet)
        for i, n in enumerate(names):
            im = Image.open(os.path.join(pdir, n)).convert("RGB").resize((w, h))
            x, y = (i % cols) * w, (i // cols) * h
            sheet.paste(im, (x, y))
            label = n[len("p_%s_" % form):-4]
            draw.rectangle((x, y, x + 7 * len(label) + 8, y + 14), fill=(0, 0, 0))
            draw.text((x + 4, y + 1), label, fill=(255, 255, 255))
        out = os.path.join(OUT, "preview_%s.jpg" % form)
        sheet.save(out, quality=88)
        print("preview %s: %d stills -> %s" % (form, len(names), out))


def record(form, tramo=""):
    avi = os.path.join(OUT, "sound_%s.avi" % form)
    if os.path.exists(avi):
        os.remove(avi)
    cmd = base_cmd(form) + ["--write-movie", avi, "--fixed-fps", str(FPS), "--", "--selftest", "--documental-corpus", "--grabar"] + FORMS[form]["args"]
    if tramo:
        cmd.append("--tramo=" + tramo)
    run_godot(cmd, os.path.join(OUT, "record_%s.log" % form), 3 * 3600, "record " + form)


def marks(form):
    """Where in Godot's own recording the film's first frame is, and which frames of the film were recorded."""
    text = open(os.path.join(OUT, "record_%s.log" % form), encoding="utf-8", errors="replace").read()
    m0 = re.search(r"DOC FRAME0 (\d+) (\d+)", text)
    m1 = re.search(r"DOC FRAMES (\d+) (\d+)", text)
    if not m0 or not m1:
        raise RuntimeError("the recording of %s did not finish: see its log" % form)
    return int(m0.group(1)), int(m1.group(1)), int(m1.group(2))


def sound(form):
    """The game's sound for the frames recorded, cut out of Godot's recording: logs/.../sound_<form>.wav"""
    drawn, first, last = marks(form)
    wav = os.path.join(OUT, "sound_%s.wav" % form)
    start = max(0.0, (drawn - 1) / FPS)
    subprocess.run([FFMPEG, "-y", "-v", "error", "-i", os.path.join(OUT, "sound_%s.avi" % form), "-vn", "-ss", "%.4f" % start,
                    "-t", "%.4f" % ((last - first) / FPS), "-ar", "48000", "-ac", "2", "-c:a", "pcm_s16le", wav], check=True)
    return wav, first, last


def bed(seconds, path):
    """A rumble of drums, low and far: three skins on a turning pattern of twelve, and a deep one under them."""
    rate = 48000
    n = int(seconds * rate)
    x = [0.0] * n
    beat = 60.0 / 104.0 / 2.0                      # (quavers at 104 to the minute)
    skins = {"deep": (62.0, 44.0, 0.30, 1.0), "low": (92.0, 70.0, 0.20, 0.55), "mid": (128.0, 100.0, 0.14, 0.4)}
    pattern = ["deep", "", "low", "low", "", "mid", "deep", "", "low", "", "mid", "low"]
    seed = 7
    k = 0
    t = 0.0
    while t < seconds:
        name = pattern[k % len(pattern)]
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        if name:
            f0, f1, die, amp = skins[name]
            amp *= 0.8 + 0.4 * (seed % 1000) / 1000.0
            if (k // len(pattern)) % 4 == 3 and k % len(pattern) >= 9:
                amp *= 1.35                           # (a push into every fourth turn)
            i0 = int((t + ((seed >> 10) % 7 - 3) * 0.002) * rate)
            ph = 0.0
            for i in range(int(die * 5.0 * rate)):
                if i0 + i >= n or i0 + i < 0:
                    break
                tt = i / rate
                ph += (f1 + (f0 - f1) * math.exp(-tt / (die * 0.5))) / rate
                x[i0 + i] += math.sin(ph * 2.0 * math.pi) * math.exp(-tt / die) * amp * min(1.0, tt / 0.004)
        k += 1
        t += beat
    peak = max(1e-6, max(abs(v) for v in x))
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(b"".join(struct.pack("<h", int(v / peak * 22000)) for v in x))
    return path


def cut(form):
    os.makedirs(FILMS, exist_ok=True)
    w, h = FORMS[form]["size"]
    wav, first, last = sound(form)
    long = (last - first) / FPS
    drums = bed(long, os.path.join(OUT, "bed.wav"))
    mp4 = os.path.join(FILMS, "coconia_corpus_documental_%s_1080p60.mp4" % form)
    fdir = os.path.join(OUT, "frames_%s" % form)
    fc = (f"[1:a]afade=t=in:d=0.4,afade=t=out:st={long - 2.0}:d=2.0[nat];"
          f"[2:a]lowpass=f=420,volume=0.16,afade=t=in:d=1.5,afade=t=out:st={long - 2.4}:d=2.4,pan=stereo|c0=c0|c1=c0[bed];"
          f"[nat][bed]amix=inputs=2:normalize=0,alimiter=limit=0.95[a];"
          f"[0:v]scale={w}:{h}:flags=lanczos,fade=t=in:d=0.4,fade=t=out:st={long - 0.6}:d=0.6,format=yuv420p[v]")
    subprocess.run([FFMPEG, "-y", "-v", "error", "-framerate", str(FPS), "-start_number", str(first), "-i", os.path.join(fdir, "f_%05d.jpg"),
                    "-i", wav, "-i", drums, "-filter_complex", fc, "-map", "[v]", "-map", "[a]", "-t", "%.3f" % long,
                    "-c:v", "libx264", "-crf", "17", "-preset", "medium", "-profile:v", "high", "-level", "5.1",
                    "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-movflags", "+faststart", mp4], check=True)
    print("cut %s: %s (%.1f s, %.1f MB)" % (form, mp4, long, os.path.getsize(mp4) / 1048576.0))


if __name__ == "__main__":
    solo = ""
    tramo = ""
    planos = ""
    for a in sys.argv[1:]:
        if a.startswith("--planos="):
            planos = a[9:]
        if a.startswith("--solo="):
            solo = a[7:]
        if a.startswith("--tramo="):
            tramo = a[8:]
    forms = [solo] if solo in FORMS else ["16x9", "9x16"]
    if "--preview" in sys.argv:
        preview(forms, planos)
    else:
        for form in forms:
            if "--cut" not in sys.argv:
                record(form, tramo)
            if tramo:
                wav, first, last = sound(form)
                print("recorded %s frames %d to %d; its sound: %s" % (form, first, last, wav))
            else:
                cut(form)
