// Cloudflare Worker + Durable Object WebSocket relay for Matritellus co-op.
// Deploy with: wrangler deploy --config tools/coop_relay_wrangler.toml

import { DurableObject } from "cloudflare:workers";

const CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
const MAX_PEERS = 4;

function randomCode() {
  let s = "";
  const bytes = new Uint8Array(4);
  crypto.getRandomValues(bytes);
  for (let i = 0; i < 4; i++) {
    s += CODE_ALPHABET[bytes[i] % CODE_ALPHABET.length];
  }
  return s;
}

export class RoomDO extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    this.ctx = ctx;
    this.env = env;
    this.peers = new Map(); // ws -> {id, name, look, ver}
    this.byId = new Map();  // id -> ws
    this.hostId = 0;
    this.nextId = 2;
    this.cfg = {};
  }

  async fetch(request) {
    if (request.headers.get("Upgrade") !== "websocket") {
      return new Response("Matritellus RoomDO", { status: 200 });
    }
    const url = new URL(request.url);
    const code = (url.searchParams.get("code") || "").toUpperCase();
    const pair = new WebSocketPair();
    const client = pair[0];
    const server = pair[1];
    server.accept();

    server.addEventListener("message", (evt) => {
      let obj;
      try {
        obj = JSON.parse(String(evt.data));
      } catch {
        this._send(server, { t: "error", code: "bad_json", msg: "Invalid JSON" });
        return;
      }
      if (!obj || typeof obj !== "object") return;
      this._onMessage(server, code, obj);
    });

    const cleanup = () => this._onClose(server);
    server.addEventListener("close", cleanup);
    server.addEventListener("error", cleanup);

    return new Response(null, { status: 101, webSocket: client });
  }

  _send(ws, obj) {
    try {
      ws.send(JSON.stringify(obj));
    } catch {
      this._onClose(ws);
    }
  }

  _onMessage(ws, roomCode, obj) {
    const t = String(obj.t || "");
    if (t === "ping") {
      this._send(ws, { t: "pong" });
      return;
    }
    if (t === "host") {
      if (this.hostId !== 0 && this.byId.has(this.hostId)) {
        this._send(ws, { t: "error", code: "exists", msg: "Sala ocupada" });
        return;
      }
      this.hostId = 1;
      this.nextId = 2;
      this.cfg = (obj.cfg && typeof obj.cfg === "object") ? obj.cfg : {};
      const info = {
        id: 1,
        name: String(obj.name || "Host").slice(0, 24),
        look: (obj.look && typeof obj.look === "object") ? obj.look : {},
        ver: String(obj.ver || "").slice(0, 24),
      };
      this.peers.set(ws, info);
      this.byId.set(1, ws);
      this._send(ws, { t: "hosted", code: roomCode, id: 1 });
      return;
    }
    if (t === "join") {
      if (this.hostId === 0 || !this.byId.has(this.hostId)) {
        this._send(ws, { t: "error", code: "no_room", msg: "Sala no encontrada" });
        return;
      }
      if (this.peers.size >= MAX_PEERS) {
        this._send(ws, { t: "error", code: "full", msg: "Sala llena" });
        return;
      }
      let pid = this.nextId;
      while (this.byId.has(pid)) pid++;
      this.nextId = pid + 1;
      const info = {
        id: pid,
        name: String(obj.name || `Vecino ${pid}`).slice(0, 24),
        look: (obj.look && typeof obj.look === "object") ? obj.look : {},
        ver: String(obj.ver || "").slice(0, 24),
      };
      const existing = Array.from(this.peers.values());
      this.peers.set(ws, info);
      this.byId.set(pid, ws);
      this._send(ws, {
        t: "joined",
        code: roomCode,
        id: pid,
        host: this.hostId,
        cfg: this.cfg,
        peers: existing,
      });
      for (const [otherWs, otherInfo] of this.peers.entries()) {
        if (otherInfo.id !== pid) {
          this._send(otherWs, { t: "peer_join", peer: info });
        }
      }
      return;
    }

    const me = this.peers.get(ws);
    if (!me) return;

    if (t === "cfg") {
      if (me.id !== this.hostId) return;
      if (obj.cfg && typeof obj.cfg === "object") {
        this.cfg = obj.cfg;
        for (const [otherWs, otherInfo] of this.peers.entries()) {
          if (otherInfo.id !== me.id) {
            this._send(otherWs, { t: "cfg", cfg: this.cfg });
          }
        }
      }
      return;
    }

    if (t === "msg") {
      const toId = Number(obj.to || 0);
      const pkt = {
        t: "msg",
        from: me.id,
        to: toId,
        ev: String(obj.ev || ""),
        d: obj.d ?? {},
      };
      if (toId > 0) {
        const target = this.byId.get(toId);
        if (target && target !== ws) this._send(target, pkt);
      } else {
        for (const [otherWs, otherInfo] of this.peers.entries()) {
          if (otherInfo.id !== me.id) this._send(otherWs, pkt);
        }
      }
    }
  }

  _onClose(ws) {
    const info = this.peers.get(ws);
    if (!info) return;
    this.peers.delete(ws);
    this.byId.delete(info.id);
    if (info.id === this.hostId) {
      this.hostId = 0;
      for (const otherWs of Array.from(this.peers.keys())) {
        this._send(otherWs, { t: "closed", reason: "host_left" });
        try {
          otherWs.close(1000, "host_left");
        } catch {}
      }
      this.peers.clear();
      this.byId.clear();
    } else {
      for (const otherWs of Array.from(this.peers.keys())) {
        this._send(otherWs, { t: "peer_left", id: info.id });
      }
    }
  }
}

export default {
  async fetch(request, env) {
    if (request.headers.get("Upgrade") !== "websocket") {
      return new Response("Matritellus WebSocket Relay OK", { status: 200 });
    }
    const url = new URL(request.url);
    const paramCode = (url.searchParams.get("code") || "").trim().toUpperCase();
    if (paramCode) {
      const id = env.ROOMS.idFromName(paramCode);
      const stub = env.ROOMS.get(id);
      return stub.fetch(request);
    }

    // No ?code= in query: client sends {"t":"host",...} or {"t":"join","code":"XXXX",...} first.
    const pair = new WebSocketPair();
    const client = pair[0];
    const server = pair[1];
    server.accept();

    let upstream = null;
    let connecting = false;
    const queue = [];

    const connectRoom = async (roomCode, firstMsg) => {
      connecting = true;
      const id = env.ROOMS.idFromName(roomCode);
      const stub = env.ROOMS.get(id);
      const roomUrl = new URL(request.url);
      roomUrl.searchParams.set("code", roomCode);
      const resp = await stub.fetch(roomUrl.toString(), {
        headers: { Upgrade: "websocket" },
      });
      upstream = resp.webSocket;
      if (!upstream) {
        server.close(1011, "room_connect_failed");
        return;
      }
      upstream.accept();
      upstream.addEventListener("message", (e) => {
        try { server.send(e.data); } catch {}
      });
      upstream.addEventListener("close", (e) => {
        try { server.close(e.code || 1000, e.reason || ""); } catch {}
      });
      upstream.send(firstMsg);
      while (queue.length > 0) {
        upstream.send(queue.shift());
      }
    };

    server.addEventListener("message", async (evt) => {
      if (upstream) {
        try { upstream.send(evt.data); } catch {}
        return;
      }
      if (connecting) {
        queue.push(String(evt.data));
        return;
      }
      let obj;
      try {
        obj = JSON.parse(String(evt.data));
      } catch {
        server.send(JSON.stringify({ t: "error", code: "bad_json", msg: "Invalid JSON" }));
        return;
      }
      if (obj.t === "ping") {
        server.send(JSON.stringify({ t: "pong" }));
        return;
      }
      if (obj.t === "host") {
        const code = randomCode();
        await connectRoom(code, String(evt.data));
        return;
      }
      if (obj.t === "join") {
        const code = String(obj.code || "").trim().toUpperCase();
        if (!code) {
          server.send(JSON.stringify({ t: "error", code: "no_room", msg: "Falta código" }));
          return;
        }
        await connectRoom(code, String(evt.data));
        return;
      }
      queue.push(String(evt.data));
    });

    server.addEventListener("close", () => {
      if (upstream) {
        try { upstream.close(1000, "client_closed"); } catch {}
      }
    });

    return new Response(null, { status: 101, webSocket: client });
  },
};
