"""Run two real Godot headless instances simultaneously over the WebSocket co-op relay.

Starts a local WebSocket relay (from tools/coop_relay.py) on an ephemeral port
unless --relay=ws://... is provided, then launches two isolated Godot processes
(Host and Client, each with its own APPDATA/LOCALAPPDATA temp directory) running
`--selftest --coop-live` concurrently and verifies that both pass with 0 errors.

Usage:
    python tools/test_coop_live.py [--timeout 240] [--relay ws://127.0.0.1:8765]
"""

import argparse
import asyncio
import datetime
import os
import shutil
import subprocess
import sys
import tempfile
import threading
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if ROOT not in sys.path:
    sys.path.insert(0, ROOT)

from tools.coop_relay import RelayServer  # noqa: E402

GODOT = "C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe"


class LocalRelayThread:
    def __init__(self) -> None:
        self.url: str = ""
        self._ready = threading.Event()
        self._stop_evt: asyncio.Event | None = None
        self._loop: asyncio.AbstractEventLoop | None = None
        self._err: Exception | None = None
        self._thread = threading.Thread(target=self._run, daemon=True)

    def start(self) -> str:
        self._thread.start()
        if not self._ready.wait(timeout=10.0):
            raise RuntimeError("Local relay failed to start within 10s")
        if self._err is not None:
            raise self._err
        return self.url

    def stop(self) -> None:
        if self._loop is not None and self._stop_evt is not None and not self._loop.is_closed():
            self._loop.call_soon_threadsafe(self._stop_evt.set)
        self._thread.join(timeout=3.0)

    def _run(self) -> None:
        async def runner() -> None:
            relay = RelayServer()
            server = await asyncio.start_server(relay.handle_client, "127.0.0.1", 0)
            sock = server.sockets[0]
            port = sock.getsockname()[1]
            self.url = f"ws://127.0.0.1:{port}"
            self._stop_evt = asyncio.Event()
            self._ready.set()
            async with server:
                await self._stop_evt.wait()

        loop = asyncio.new_event_loop()
        self._loop = loop
        asyncio.set_event_loop(loop)
        try:
            loop.run_until_complete(runner())
        except Exception as exc:
            self._err = exc
            self._ready.set()
        finally:
            loop.close()


def run_instance(role: str, relay_url: str, sync_file: str, appdata_dir: str, log_path: str,
                 timeout: float, out: dict) -> None:
    env = os.environ.copy()
    env["APPDATA"] = appdata_dir
    env["LOCALAPPDATA"] = appdata_dir
    cmd = [
        GODOT, "--headless", "--path", os.path.join(ROOT, "godot"), "--fixed-fps", "60",
        "--", "--selftest", "--coop-live",
        f"--role={role}",
        f"--relay={relay_url}",
        f"--sync-file={sync_file}",
    ]
    oks = 0
    fails: list[str] = []
    errors: list[str] = []
    result = ""
    parse_error = False
    t0 = time.time()

    with open(log_path, "w", encoding="utf-8", errors="replace") as log:
        proc = subprocess.Popen(
            cmd,
            cwd=ROOT,
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        assert proc.stdout is not None
        try:
            while True:
                if time.time() - t0 > timeout:
                    break
                line = proc.stdout.readline()
                if not line:
                    if proc.poll() is not None:
                        break
                    time.sleep(0.05)
                    continue
                log.write(line)
                log.flush()
                s = line.rstrip()
                if s.startswith("  ok"):
                    oks += 1
                elif s.startswith("  FAIL"):
                    fails.append(s.strip())
                elif "SCRIPT ERROR" in s:
                    if s not in errors:
                        errors.append(s)
                    if "Parse Error" in s:
                        parse_error = True
                        break
                elif (" OK (" in s or " FAILED (" in s) and s.split(" ")[0].isupper():
                    result = s
        finally:
            if proc.poll() is None:
                subprocess.run(["taskkill", "/T", "/F", "/PID", str(proc.pid)], capture_output=True)
            proc.wait()

    took = time.time() - t0
    if parse_error:
        result = "PARSE ERROR: stopped at once"
    elif not result:
        result = f"NO RESULT (timeout or stopped after {took:.0f}s)"
    out[role] = {
        "ok": oks,
        "fails": fails,
        "errors": errors,
        "result": result,
        "took": took,
        "log": os.path.relpath(log_path, ROOT),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="Two-instance simultaneous WebSocket co-op test")
    ap.add_argument("--relay", default="", help="Optional external ws:// or wss:// relay URL")
    ap.add_argument("--timeout", type=float, default=240.0)
    args = ap.parse_args()

    os.makedirs(os.path.join(ROOT, "logs"), exist_ok=True)
    stamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    tmp_root = tempfile.mkdtemp(prefix="matritellus_coop_live_")
    host_app = os.path.join(tmp_root, "host_appdata")
    client_app = os.path.join(tmp_root, "client_appdata")
    os.makedirs(host_app, exist_ok=True)
    os.makedirs(client_app, exist_ok=True)
    sync_file = os.path.join(tmp_root, "room_sync.json")

    local_relay: LocalRelayThread | None = None
    relay_url = args.relay.strip()
    try:
        if not relay_url:
            local_relay = LocalRelayThread()
            relay_url = local_relay.start()
        print(f"Relay: {relay_url}", flush=True)

        results: dict = {}
        t_host = threading.Thread(
            target=run_instance,
            args=("host", relay_url, sync_file, host_app,
                  os.path.join(ROOT, "logs", f"coop_live_host_{stamp}.log"), args.timeout, results),
        )
        t_client = threading.Thread(
            target=run_instance,
            args=("client", relay_url, sync_file, client_app,
                  os.path.join(ROOT, "logs", f"coop_live_client_{stamp}.log"), args.timeout, results),
        )
        t_host.start()
        t_client.start()
        t_host.join()
        t_client.join()
    finally:
        if local_relay is not None:
            local_relay.stop()
        shutil.rmtree(tmp_root, ignore_errors=True)

    exit_code = 0
    for role in ("host", "client"):
        r = results.get(role, {"result": "MISSING", "ok": 0, "fails": ["no output"], "errors": [], "took": 0.0, "log": ""})
        print(f"[{role.upper()}] {r['result']}  |  {r['ok']} ok, {len(r['fails'])} failed  |  {r['took']:.0f} s  |  {r['log']}")
        for f in r["fails"]:
            print("  " + f[:400])
        for e in r["errors"][:10]:
            print("  " + e[:300])
        if r["fails"] or r["errors"] or " OK (" not in r["result"]:
            exit_code = 1
    return exit_code


if __name__ == "__main__":
    sys.exit(main())
