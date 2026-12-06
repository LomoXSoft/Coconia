"""Builds Matritellus 0.4.0 Multiplayer Trailer ("Hasta que llegan los colegas", 50 s) in 16:9 and 9:16.

Audio mix:
  - 0.0 -> 8.3 s: radio3 El Mancheguito (calm village intro)
  - 8.3 -> 50.0 s: radio2 Piedra Lisa o Calcetín (abrupt comedy drop onto car hit)

Usage:
  python tools/make_trailer_coop.py --preview         # fast preview JPGs (16:9 + 9:16) in logs/trailer_coop/preview/
  python tools/make_trailer_coop.py                   # full 1080p@60 render + mux (16:9 and 9:16)
  python tools/make_trailer_coop.py --solo=16x9       # only 16:9 (or --solo=9x16)
  python tools/make_trailer_coop.py --4k              # 4K UHD (3840x2160 / 2160x3840)
  python tools/make_trailer_coop.py --cut             # re-mux MP4s from existing frames
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = "C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe"
FFMPEG = "C:/Users/luis_/AppData/Local/Microsoft/WinGet/Links/ffmpeg.exe"
FFPROBE = "C:/Users/luis_/AppData/Local/Microsoft/WinGet/Links/ffprobe.exe"

OUT_DIR = os.path.join(ROOT, "logs", "trailer_coop")
FPS = 60
DURATION = 50.0
DROP_AT = 8.30

SONG_CALM = os.path.join(ROOT, "godot", "radio", "radio3", "01_Agrupación Musical Ignacio y Amigos - El Mancheguito.ogg")
SONG_ROCK = os.path.join(ROOT, "godot", "radio", "radio2", "07_Cinco Dedos Muerte Puño - Piedra Lisa o Calcetín.ogg")

FORMS = {
    "16x9": {"size_1080": (1920, 1080), "size_4k": (3840, 2160), "args": [], "frames": "frames_16x9"},
    "9x16": {"size_1080": (1080, 1920), "size_4k": (2160, 3840), "args": ["--vertical"], "frames": "frames_9x16"},
}


def _run_godot(cmd: list, log_p: str, timeout: int, label: str) -> None:
    os.makedirs(os.path.dirname(log_p), exist_ok=True)
    with open(log_p, "w", encoding="utf-8", errors="replace", buffering=1) as log:
        proc = subprocess.Popen(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace")
        import time
        t0 = time.time()
        parse_err = []
        assert proc.stdout is not None
        for line in proc.stdout:
            log.write(line)
            if "Parse Error:" in line or "Failed to load script" in line:
                parse_err.append(line.strip())
                if len(parse_err) >= 3:
                    proc.kill()
                    raise RuntimeError("%s parse error:\n%s" % (label, "\n".join(parse_err)))
            if time.time() - t0 > timeout:
                proc.kill()
                raise RuntimeError("%s timed out after %ds (see %s)" % (label, timeout, log_p))
        rc = proc.wait()
        if parse_err:
            raise RuntimeError("%s parse error:\n%s" % (label, "\n".join(parse_err)))
        if rc != 0:
            raise RuntimeError("%s failed (exit %d). See %s" % (label, rc, log_p))


def run_preview(solo: str = "") -> None:
    os.makedirs(os.path.join(OUT_DIR, "preview"), exist_ok=True)
    targets = [solo] if solo in FORMS else ["16x9", "9x16"]
    for form in targets:
        cmd = [GODOT, "--path", os.path.join(ROOT, "godot"), "--fixed-fps", "30", "--", "--selftest", "--trailer-coop", "--preview"] + FORMS[form]["args"]
        log_p = os.path.join(OUT_DIR, "preview_%s.log" % form)
        _run_godot(cmd, log_p, 600, "Preview " + form)
        print("Preview %s OK -> %s" % (form, os.path.join(OUT_DIR, "preview")))


def record_form(form: str, use_4k: bool) -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    extra = ["--4k"] if use_4k else []
    cmd = [GODOT, "--path", os.path.join(ROOT, "godot"), "--fixed-fps", str(FPS), "--", "--selftest", "--trailer-coop", "--grabar"] + extra + FORMS[form]["args"]
    log_p = os.path.join(OUT_DIR, "record_%s.log" % form)
    _run_godot(cmd, log_p, 5400, "Record " + form)


def cut_form(form: str, use_4k: bool) -> str:
    w, h = FORMS[form]["size_4k"] if use_4k else FORMS[form]["size_1080"]
    tag = "4k60" if use_4k else "1080p60"
    mp4 = os.path.join(OUT_DIR, "matritellus_0.4.0_coop_%s_%s.mp4" % (form, tag))
    fdir = os.path.join(OUT_DIR, FORMS[form]["frames"])
    rock_dur = DURATION - DROP_AT
    fc = (
        f"[1:a]atrim=0:{DROP_AT},asetpts=PTS-STARTPTS,afade=t=in:d=0.6,afade=t=out:st={DROP_AT - 0.12}:d=0.12,volume=0.95[acalm];"
        f"[2:a]atrim=1.32:{1.32 + rock_dur},asetpts=PTS-STARTPTS,afade=t=in:d=0.05,afade=t=out:st={rock_dur - 3.2}:d=3.2,volume=1.0[arock];"
        f"[acalm][arock]concat=n=2:v=0:a=1[a];"
        f"[0:v]scale={w}:{h}:flags=lanczos,fade=t=in:d=0.45,fade=t=out:st={DURATION - 0.8}:d=0.8,format=yuv420p[v]"
    )
    cmd = [
        FFMPEG, "-y", "-v", "error",
        "-framerate", str(FPS), "-i", os.path.join(fdir, "f_%05d.jpg"),
        "-i", SONG_CALM, "-i", SONG_ROCK,
        "-filter_complex", fc, "-map", "[v]", "-map", "[a]",
        "-t", str(DURATION),
        "-c:v", "libx264", "-crf", "17", "-preset", "medium", "-profile:v", "high", "-level", "5.1",
        "-c:a", "aac", "-b:a", "192k", "-ar", "48000",
        "-movflags", "+faststart", mp4,
    ]
    subprocess.run(cmd, check=True)
    size_mb = os.path.getsize(mp4) / 1048576.0
    print("Cut OK: %s (%.1f MB)" % (mp4, size_mb))
    return mp4


if __name__ == "__main__":
    solo = ""
    use_4k = "--4k" in sys.argv
    cut_only = "--cut" in sys.argv
    preview_mode = "--preview" in sys.argv
    for a in sys.argv[1:]:
        if a.startswith("--solo="):
            solo = a[7:]

    if preview_mode:
        run_preview(solo)
    else:
        targets = [solo] if solo in FORMS else ["16x9", "9x16"]
        for form in targets:
            if not cut_only:
                record_form(form, use_4k)
            cut_form(form, use_4k)
