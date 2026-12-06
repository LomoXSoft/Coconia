"""The trailer: records the crane shot down the Calle Real frame by frame (selftest --cine --grabar, cine.gd) and puts
the song under it (the radio's «Las dos puertas»). In 4K, wide (16:9) and upright (9:16, for Instagram and TikTok).

    python tools/cine.py 0.3.2                  record both and cut them: logs/cine/matritellus_0.3.2_trailer_16x9_4k.mp4
                                                and logs/cine/matritellus_0.3.2_trailer_9x16_4k.mp4
    python tools/cine.py 0.3.2 --solo=16x9      only one of them (or --solo=9x16)
    python tools/cine.py 0.3.2 --cut            only cut again from the recordings already made
The version is the one the end card announces (the release the trailer comes out with).
"""
import subprocess, sys, os, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = "C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe"
FFMPEG = "C:/Users/luis_/AppData/Local/Microsoft/WinGet/Links/ffmpeg.exe"
OUT = os.path.join(ROOT, "logs", "cine")
LENGTH = 76.0
FPS = 60
FORMS = {"16x9": (3840, 2160, []), "9x16": (2160, 3840, ["--vertical"])}


def frames_dir(form):
    return os.path.join(OUT, "frames" if form == "16x9" else "frames_9x16")


def record(version, form):
    os.makedirs(OUT, exist_ok=True)
    cmd = [GODOT, "--path", os.path.join(ROOT, "godot"), "--fixed-fps", str(FPS), "--", "--selftest", "--cine", "--grabar",
           "--luz=2", "--4k", "--version=" + version] + FORMS[form][2]
    with open(os.path.join(ROOT, "logs", "cine_record_%s.log" % form), "w", encoding="utf-8") as log:
        r = subprocess.run(cmd, stdout=log, stderr=subprocess.STDOUT, timeout=4 * 3600)
    print("recorded", form, r.returncode, len(glob.glob(os.path.join(frames_dir(form), "f_*.jpg"))), "frames")


def cut(version, form):
    w, h, _ = FORMS[form]
    mp4 = os.path.join(OUT, "matritellus_%s_trailer_%s_4k.mp4" % (version, form))
    song = glob.glob(os.path.join(ROOT, "godot", "radio", "radio1", "04_*.ogg"))[0]
    end = LENGTH
    fc = (f"[1:a]atrim=0:{end},asetpts=PTS-STARTPTS,afade=t=in:d=1.0,afade=t=out:st={end - 4.5}:d=4.5[a];"
          f"[0:v]scale={w}:{h}:flags=lanczos,fade=t=in:d=1.5,fade=t=out:st={end - 1.5}:d=1.5,format=yuv420p[v]")
    cmd = [FFMPEG, "-y", "-v", "error", "-framerate", str(FPS), "-i", os.path.join(frames_dir(form), "f_%05d.jpg"), "-i", song, "-filter_complex", fc, "-map", "[v]", "-map", "[a]",
           "-t", str(end), "-c:v", "libx264", "-crf", "18", "-preset", "slow", "-profile:v", "high", "-level", "5.2", "-c:a", "aac", "-b:a", "192k",
           "-movflags", "+faststart", mp4]
    subprocess.run(cmd, check=True)
    print("cut", mp4, os.path.getsize(mp4) // 1048576, "MB")


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not args:
        sys.exit("say the version the card announces: python tools/cine.py 0.3.2")
    version = args[0]
    forms = list(FORMS)
    for a in sys.argv[1:]:
        if a.startswith("--solo="):
            forms = [a[7:]]
    for form in forms:
        if "--cut" not in sys.argv:
            record(version, form)
        cut(version, form)
