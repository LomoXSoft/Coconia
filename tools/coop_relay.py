"""Lightweight WebSocket relay server for Matritellus co-op (stdlib only).

Usage:
    python tools/coop_relay.py --host 0.0.0.0 --port 8765

Protocol (JSON text frames):
    Client -> Server:
        {"t":"host","ver":"...","name":"...","look":{...},"cfg":{...}}
        {"t":"join","code":"XXXX","ver":"...","name":"...","look":{...}}
        {"t":"msg","to":0|peer_id,"ev":"...","d":{...}}
        {"t":"cfg","cfg":{...}}
        {"t":"ping"}
    Server -> Client:
        {"t":"hosted","code":"XXXX","id":1}
        {"t":"joined","code":"XXXX","id":N,"host":1,"cfg":{...},"peers":[...]}
        {"t":"peer_join","peer":{...}}
        {"t":"msg","from":sender_id,"to":0|peer_id,"ev":"...","d":{...}}
        {"t":"cfg","cfg":{...}}
        {"t":"peer_left","id":N}
        {"t":"closed","reason":"..."}
        {"t":"error","code":"...","msg":"..."}
        {"t":"pong"}
"""

import argparse
import asyncio
import base64
import hashlib
import json
import random
import struct
import sys
from typing import Dict, Optional

WS_GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"
CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
MAX_PEERS = 4
MAX_PAYLOAD = 256 * 1024


class Peer:
    def __init__(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
        self.reader = reader
        self.writer = writer
        self.room_code: str = ""
        self.peer_id: int = 0
        self.name: str = ""
        self.look: dict = {}
        self.ver: str = ""
        self.closed = False

    def info(self) -> dict:
        return {"id": self.peer_id, "name": self.name, "look": self.look, "ver": self.ver}

    async def send_json(self, obj: dict) -> None:
        if self.closed:
            return
        data = json.dumps(obj, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
        frame = encode_ws_frame(0x1, data)
        try:
            self.writer.write(frame)
            await self.writer.drain()
        except Exception:
            self.closed = True


class Room:
    def __init__(self, code: str, host: Peer, cfg: dict) -> None:
        self.code = code
        self.host_id = host.peer_id
        self.cfg = cfg if isinstance(cfg, dict) else {}
        self.peers: Dict[int, Peer] = {host.peer_id: host}
        self.next_id = 2

    def allocate_id(self) -> Optional[int]:
        if len(self.peers) >= MAX_PEERS:
            return None
        pid = self.next_id
        while pid in self.peers:
            pid += 1
        self.next_id = pid + 1
        return pid


def encode_ws_frame(opcode: int, payload: bytes) -> bytes:
    header = bytearray([0x80 | (opcode & 0x0F)])
    n = len(payload)
    if n < 126:
        header.append(n)
    elif n < 65536:
        header.append(126)
        header.extend(struct.pack("!H", n))
    else:
        header.append(127)
        header.extend(struct.pack("!Q", n))
    return bytes(header) + payload


async def read_ws_frame(reader: asyncio.StreamReader) -> Optional[tuple]:
    try:
        b1, b2 = await reader.readexactly(2)
    except asyncio.IncompleteReadError:
        return None
    fin = (b1 & 0x80) != 0
    opcode = b1 & 0x0F
    masked = (b2 & 0x80) != 0
    length = b2 & 0x7F
    if length == 126:
        length = struct.unpack("!H", await reader.readexactly(2))[0]
    elif length == 127:
        length = struct.unpack("!Q", await reader.readexactly(8))[0]
    if length > MAX_PAYLOAD:
        raise ValueError("Payload too large")
    mask = await reader.readexactly(4) if masked else b""
    payload = bytearray(await reader.readexactly(length))
    if masked:
        for i in range(length):
            payload[i] ^= mask[i & 3]
    return fin, opcode, bytes(payload)


async def read_ws_message(reader: asyncio.StreamReader) -> Optional[tuple]:
    chunks = bytearray()
    msg_opcode = None
    while True:
        frame = await read_ws_frame(reader)
        if frame is None:
            return None
        fin, opcode, payload = frame
        if opcode in (0x8, 0x9, 0xA):
            return opcode, payload
        if opcode != 0x0:
            msg_opcode = opcode
        chunks.extend(payload)
        if len(chunks) > MAX_PAYLOAD:
            raise ValueError("Message too large")
        if fin:
            return (msg_opcode if msg_opcode is not None else 0x1), bytes(chunks)


async def handshake(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> bool:
    raw = await asyncio.wait_for(reader.readuntil(b"\r\n\r\n"), timeout=10.0)
    lines = raw.decode("utf-8", errors="replace").split("\r\n")
    headers = {}
    for line in lines[1:]:
        if ":" in line:
            k, v = line.split(":", 1)
            headers[k.strip().lower()] = v.strip()
    key = headers.get("sec-websocket-key", "")
    if not key:
        writer.write(b"HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: 20\r\n\r\nMatritellus WS Relay")
        await writer.drain()
        return False
    accept = base64.b64encode(hashlib.sha1((key + WS_GUID).encode("ascii")).digest()).decode("ascii")
    resp = (
        "HTTP/1.1 101 Switching Protocols\r\n"
        "Upgrade: websocket\r\n"
        "Connection: Upgrade\r\n"
        f"Sec-WebSocket-Accept: {accept}\r\n\r\n"
    )
    writer.write(resp.encode("ascii"))
    await writer.drain()
    return True


class RelayServer:
    def __init__(self) -> None:
        self.rooms: Dict[str, Room] = {}

    def _new_code(self) -> str:
        for _ in range(128):
            code = "".join(random.choice(CODE_ALPHABET) for _ in range(4))
            if code not in self.rooms:
                return code
        return "".join(random.choice(CODE_ALPHABET) for _ in range(6))

    async def handle_client(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
        peer = Peer(reader, writer)
        try:
            ok = await handshake(reader, writer)
            if not ok:
                writer.close()
                return
            while not peer.closed:
                msg = await read_ws_message(reader)
                if msg is None:
                    break
                opcode, payload = msg
                if opcode == 0x8:
                    break
                if opcode == 0x9:
                    writer.write(encode_ws_frame(0xA, payload))
                    await writer.drain()
                    continue
                if opcode != 0x1:
                    continue
                try:
                    obj = json.loads(payload.decode("utf-8"))
                except Exception:
                    await peer.send_json({"t": "error", "code": "bad_json", "msg": "Invalid JSON"})
                    continue
                if isinstance(obj, dict):
                    await self._dispatch(peer, obj)
        except (asyncio.IncompleteReadError, ConnectionResetError, TimeoutError, ValueError):
            pass
        finally:
            await self._disconnect(peer)
            peer.closed = True
            try:
                writer.close()
            except Exception:
                pass

    async def _dispatch(self, peer: Peer, obj: dict) -> None:
        t = str(obj.get("t", ""))
        if t == "ping":
            await peer.send_json({"t": "pong"})
            return
        if t == "host":
            if peer.room_code:
                await self._disconnect(peer)
            code = self._new_code()
            peer.room_code = code
            peer.peer_id = 1
            peer.name = str(obj.get("name", "Host"))[:24]
            peer.look = obj.get("look", {}) if isinstance(obj.get("look"), dict) else {}
            peer.ver = str(obj.get("ver", ""))[:24]
            room = Room(code, peer, obj.get("cfg", {}))
            self.rooms[code] = room
            await peer.send_json({"t": "hosted", "code": code, "id": 1})
            return
        if t == "join":
            if peer.room_code:
                await self._disconnect(peer)
            code = str(obj.get("code", "")).strip().upper()
            room = self.rooms.get(code)
            if room is None:
                await peer.send_json({"t": "error", "code": "no_room", "msg": "Sala no encontrada"})
                return
            pid = room.allocate_id()
            if pid is None:
                await peer.send_json({"t": "error", "code": "full", "msg": "Sala llena"})
                return
            peer.room_code = code
            peer.peer_id = pid
            peer.name = str(obj.get("name", f"Vecino {pid}"))[:24]
            peer.look = obj.get("look", {}) if isinstance(obj.get("look"), dict) else {}
            peer.ver = str(obj.get("ver", ""))[:24]
            existing = [p.info() for p in room.peers.values()]
            room.peers[pid] = peer
            await peer.send_json({
                "t": "joined",
                "code": code,
                "id": pid,
                "host": room.host_id,
                "cfg": room.cfg,
                "peers": existing,
            })
            join_note = {"t": "peer_join", "peer": peer.info()}
            for other_id, other in list(room.peers.items()):
                if other_id != pid:
                    await other.send_json(join_note)
            return
        room = self.rooms.get(peer.room_code)
        if room is None or peer.peer_id not in room.peers:
            return
        if t == "cfg":
            if peer.peer_id != room.host_id:
                return
            cfg = obj.get("cfg", {})
            if isinstance(cfg, dict):
                room.cfg = cfg
                pkt = {"t": "cfg", "cfg": cfg}
                for other_id, other in list(room.peers.items()):
                    if other_id != peer.peer_id:
                        await other.send_json(pkt)
            return
        if t == "msg":
            to_id = int(obj.get("to", 0))
            pkt = {"t": "msg", "from": peer.peer_id, "to": to_id, "ev": str(obj.get("ev", "")), "d": obj.get("d", {})}
            if to_id > 0:
                target = room.peers.get(to_id)
                if target is not None and target.peer_id != peer.peer_id:
                    await target.send_json(pkt)
            else:
                for other_id, other in list(room.peers.items()):
                    if other_id != peer.peer_id:
                        await other.send_json(pkt)

    async def _disconnect(self, peer: Peer) -> None:
        if not peer.room_code:
            return
        room = self.rooms.get(peer.room_code)
        code = peer.room_code
        pid = peer.peer_id
        peer.room_code = ""
        peer.peer_id = 0
        if room is None:
            return
        room.peers.pop(pid, None)
        if pid == room.host_id or not room.peers:
            self.rooms.pop(code, None)
            closed_pkt = {"t": "closed", "reason": "host_left"}
            for other in list(room.peers.values()):
                other.room_code = ""
                other.peer_id = 0
                await other.send_json(closed_pkt)
                try:
                    other.writer.close()
                except Exception:
                    pass
            return
        left_pkt = {"t": "peer_left", "id": pid}
        for other in list(room.peers.values()):
            await other.send_json(left_pkt)


async def main_async(host: str, port: int) -> None:
    relay = RelayServer()
    server = await asyncio.start_server(relay.handle_client, host, port)
    addrs = ", ".join(str(s.getsockname()) for s in (server.sockets or []))
    print(f"Matritellus coop relay listening on {addrs}", flush=True)
    async with server:
        await server.serve_forever()


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description="Matritellus WebSocket co-op relay")
    ap.add_argument("--host", default="0.0.0.0")
    ap.add_argument("--port", type=int, default=8765)
    args = ap.parse_args()
    try:
        asyncio.run(main_async(args.host, args.port))
    except KeyboardInterrupt:
        sys.exit(0)
