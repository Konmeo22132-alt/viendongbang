'use strict';
// May chu cho Salient: phat ban web va chuyen tiep tran dau qua WebSocket, chung MOT cong TCP.
// Khong can cai them gi ngoai Node.js 18 tro len. Chay: node may_chu.js   (doi cong: CONG=20123 node may_chu.js)
const http = require('http'), fs = require('fs'), path = require('path'), crypto = require('crypto');
const PORT = +(process.env.CONG || process.env.PORT || 8080), HOST = process.env.DIA_CHI || '0.0.0.0', WEB = path.join(__dirname, 'web');
const PROXY = process.env.SAU_PROXY === '1'; // chi bat khi chay sau Cloudflare Tunnel hoac nginx, de lay IP that cua nguoi choi
const MAX_MSG = 1 << 20, MAX_ROOMS = +(process.env.SO_PHONG || 200), HOLD = 150e3, PER_IP = 24, RATE = 1.5e6;
const AB = 'ACDEFGHJKMNPQRTUVWXY34679'; // bo cac chu de nham: B8 I1 L O0 S5 Z2
const rooms = new Map(), socks = new Set(), byIp = new Map(); let nid = 2;
const TYPE = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.wasm': 'application/wasm', '.pck': 'application/octet-stream', '.png': 'image/png', '.jpg': 'image/jpeg', '.svg': 'image/svg+xml', '.json': 'application/json', '.webmanifest': 'application/manifest+json', '.ico': 'image/x-icon' };
const log = (...a) => console.log(new Date().toISOString().slice(0, 19).replace('T', ' '), ...a);

// ---------- phat file
const srv = http.createServer((q, r) => {
  let u; try { u = decodeURIComponent(new URL(q.url, 'http://x').pathname); } catch { r.writeHead(400).end(); return; }
  r.setHeader('X-Content-Type-Options', 'nosniff');
  if (u === '/tinh-trang') { r.writeHead(200, { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' }); r.end(JSON.stringify({ phong: rooms.size, nguoi: socks.size, ram_mb: Math.round(process.memoryUsage().rss / 1048576) })); return; }
  if (q.method !== 'GET' && q.method !== 'HEAD') { r.writeHead(405).end(); return; }
  if (u.endsWith('/')) u += 'index.html';
  const f = path.normalize(path.join(WEB, u)); const e = path.extname(f);
  if (u.includes('\0') || !f.startsWith(WEB + path.sep) || !TYPE[e]) { r.writeHead(404).end('Khong co trang nay'); return; }
  const ae = String(q.headers['accept-encoding'] || ''); const opt = [];
  if (/\bbr\b/.test(ae)) opt.push(['.br', 'br']);
  if (/\bgzip\b/.test(ae)) opt.push(['.gz', 'gzip']);
  opt.push(['', '']);
  const next = () => {
    const o = opt.shift(); if (!o) { r.writeHead(404).end('Khong co trang nay'); return; }
    fs.stat(f + o[0], (er, st) => {
      if (er || !st.isFile()) return next();
      const tag = '"' + st.size.toString(36) + '-' + Math.floor(st.mtimeMs).toString(36) + o[1] + '"';
      const H = { 'Content-Type': TYPE[e], 'Vary': 'Accept-Encoding', 'ETag': tag, 'Cache-Control': 'no-cache' }; // hoi lai moi lan, khong doi thi 304
      if (q.headers['if-none-match'] === tag || q.headers['if-none-match'] === 'W/' + tag) { r.writeHead(304, H).end(); return; }
      H['Content-Length'] = st.size; if (o[1]) H['Content-Encoding'] = o[1];
      r.writeHead(200, H); if (q.method === 'HEAD') { r.end(); return; }
      const s = fs.createReadStream(f + o[0]); s.on('error', () => r.destroy()); r.on('close', () => s.destroy()); s.pipe(r);
    });
  }; next();
});

// ---------- WebSocket
class WS {
  constructor(s, ip) { this.s = s; this.ip = ip; this.buf = []; this.n = 0; this.frag = []; this.fn = 0; this.op = 0; this.alive = true; this.room = null; this.role = ''; this.open = true; this.q = RATE; this.qt = Date.now(); this.ctl = 40; }
  frame(op, d) {
    if (!this.open) return;
    const l = d.length; let h;
    if (l < 126) h = Buffer.from([0x80 | op, l]);
    else if (l < 65536) { h = Buffer.alloc(4); h[0] = 0x80 | op; h[1] = 126; h.writeUInt16BE(l, 2); }
    else { h = Buffer.alloc(10); h[0] = 0x80 | op; h[1] = 127; h.writeUInt32BE(0, 2); h.writeUInt32BE(l, 6); }
    this.s.cork(); this.s.write(h); this.s.write(d); this.s.uncork();
    if (this.s.writableLength > 8 << 20) this.kill(); // ben nhan tac qua lau
  }
  json(o) { this.frame(1, Buffer.from(JSON.stringify(o))); }
  kill() { if (this.open) { this.open = false; this.s.destroy(); gone(this); } }
  data(b) {
    this.buf.push(b); this.n += b.length;
    for (;;) {
      if (this.n < 2 || !this.open) return;
      if (this.buf.length > 1) this.buf = [Buffer.concat(this.buf)];
      const a = this.buf[0], fin = a[0] & 0x80, op = a[0] & 15; let l = a[1] & 127, o = 2;
      if (a[0] & 0x70 || !(a[1] & 0x80)) return this.kill(); // may khach luon phai che (mask)
      if (l === 126) { if (this.n < 4) return; l = a.readUInt16BE(2); o = 4; }
      else if (l === 127) { if (this.n < 10) return; if (a.readUInt32BE(2)) return this.kill(); l = a.readUInt32BE(6); o = 10; }
      if (l > MAX_MSG || (op & 8 && (l > 125 || !fin))) return this.kill();
      if (this.n < o + 4 + l) return;
      const k = a.subarray(o, o + 4), d = Buffer.from(a.subarray(o + 4, o + 4 + l)); for (let i = 0; i < l; i++) d[i] ^= k[i & 3];
      this.buf = [a.subarray(o + 4 + l)]; this.n = this.buf[0].length;
      if (op === 8) { this.frame(8, d.subarray(0, 2)); return this.kill(); }
      if (op === 9) { this.frame(10, d); continue; }
      if (op === 10) { this.alive = true; continue; }
      if (op === 1 || op === 2) { if (this.fn) return this.kill(); this.op = op; } else if (op !== 0 || !this.fn) return this.kill();
      this.frag.push(d); this.fn += 1; this.fl = (this.fl || 0) + l; if (this.fl > MAX_MSG) return this.kill();
      if (!fin) continue;
      const m = this.frag.length > 1 ? Buffer.concat(this.frag) : d; this.frag = []; this.fn = 0; this.fl = 0; this.alive = true;
      const t = Date.now(); this.q = Math.min(RATE * 2, this.q + (t - this.qt) / 1000 * RATE) - m.length; this.ctl = Math.min(40, this.ctl + (t - this.qt) / 1000 * 4); this.qt = t;
      if (this.q < 0) { log('qua tai, cat', this.ip); return this.kill(); }
      if (this.op === 2) relay(this, m);
      else { if (--this.ctl < 0) return this.kill(); let j; try { j = JSON.parse(m.toString()); } catch { return this.kill(); } if (j && typeof j === 'object') control(this, j); }
    }
  }
}
const other = w => w.room && (w.role === 'h' ? w.room.g : w.room.h);
function relay(w, m) { // byte dau: 0 goi quan trong, 1/2 do tre, 3 goi bo duoc khi duong truyen tac
  const o = other(w); if (!o || !m.length) return;
  if (m[0] === 3 && o.s.writableLength > 48 << 10) return;
  o.frame(2, m);
}
const clean = (s, n) => String(s ?? '').replace(/[\u0000-\u001f\u007f<>]/g, '').trim().slice(0, n);
const same = (a, b) => { a = Buffer.from(String(a ?? '')); b = Buffer.from(b); return a.length === b.length && crypto.timingSafeEqual(a, b); };
function control(w, j) {
  if (j.t === 'list') { const l = []; for (const [c, r] of rooms) if (r.pub && r.h && !r.g && !r.key2 && l.length < 20) l.push({ c, n: r.name, v: r.ver, m: r.map }); w.json({ t: 'rooms', l }); return; }
  if (j.t === 'p') { w.json({ t: 'p', k: j.k }); return; }
  if (j.t === 'info' && w.role === 'h' && w.room) { w.room.map = clean(j.map, 8); w.room.pub = !!j.pub; return; }
  if (j.t === 'bye' && w.role === 'g' && w.room) { w.room.key2 = ''; w.kill(); return; } // roi han: phong mo lai ngay
  if (w.room) return;
  if (j.t === 'host') {
    let c = clean(j.code, 5), r = c && rooms.get(c);
    if (r) { // chu phong noi lai
      if (!same(j.key, r.key)) { w.json({ t: 'err', m: 'phong' }); return; }
      const old = r.h; r.h = w; w.room = r; w.role = 'h'; if (old && old !== w) { old.room = null; old.kill(); }
      r.dead = 0; w.json({ t: 'room', code: c, key: r.key }); if (r.g) { const g = r.g; r.g = null; g.room = null; g.json({ t: 'out' }); }
      return;
    }
    if (rooms.size >= MAX_ROOMS) { w.json({ t: 'err', m: 'dong' }); return; }
    if (!c || !/^[A-Z0-9]{5}$/.test(c) || !j.key) do { c = Array.from(crypto.randomBytes(5), b => AB[b % AB.length]).join(''); } while (rooms.has(c));
    r = { code: c, key: crypto.randomBytes(12).toString('hex'), key2: '', name: clean(j.name, 20) || 'Phòng', ver: j.ver | 0, map: clean(j.map, 8), pub: j.pub !== false, h: w, g: null, dead: 0 };
    rooms.set(c, r); w.room = r; w.role = 'h'; w.json({ t: 'room', code: c, key: r.key }); log('mo phong', c, 'tong', rooms.size); return;
  }
  if (j.t === 'join') {
    const r = rooms.get(clean(j.code, 5).toUpperCase()); if (!r) { w.json({ t: 'err', m: 'khong' }); return; }
    if ((j.ver | 0) !== r.ver) { w.json({ t: 'err', m: 'ban' }); return; }
    const mine = r.key2 && same(j.key, r.key2);
    if (r.g || r.key2) { if (!mine) { w.json({ t: 'err', m: 'day' }); return; } }
    if (!r.h) { w.json({ t: 'err', m: 'vang' }); return; }
    if (r.g) { const old = r.g; r.g = null; old.room = null; old.kill(); r.h.json({ t: 'out' }); }
    r.g = w; w.room = r; w.role = 'g'; r.key2 = r.key2 || crypto.randomBytes(12).toString('hex'); const id = nid = nid >= 2e9 ? 2 : nid + 1;
    w.json({ t: 'ok', id, key: r.key2 }); r.h.json({ t: 'in', id }); return;
  }
}
function gone(w) {
  socks.delete(w); const k = (byIp.get(w.ip) || 1) - 1; k > 0 ? byIp.set(w.ip, k) : byIp.delete(w.ip);
  const r = w.room; if (!r) return; w.room = null;
  if (w.role === 'h') { if (r.h === w) { r.h = null; r.dead = Date.now(); } } else if (r.g === w) { r.g = null; r.left = Date.now(); }
  const o = w.role === 'h' ? r.g : r.h; if (o) { o.json({ t: 'out' }); if (w.role === 'h') { r.g = null; o.room = null; } }
}
srv.on('upgrade', (q, s) => {
  const key = q.headers['sec-websocket-key']; const ip = (PROXY && String(q.headers['cf-connecting-ip'] || q.headers['x-forwarded-for'] || '').split(',')[0].trim()) || s.remoteAddress || '?';
  if (!/^\/ws\/?(\?|$)/.test(q.url) || !key || q.headers['sec-websocket-version'] !== '13') { s.end('HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n'); return; }
  if ((byIp.get(ip) || 0) >= PER_IP || socks.size > MAX_ROOMS * 4) { s.end('HTTP/1.1 429 Too Many Requests\r\nConnection: close\r\n\r\n'); return; }
  s.write('HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: ' + crypto.createHash('sha1').update(key + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').digest('base64') + '\r\n\r\n');
  s.setNoDelay(true); s.setTimeout(0); byIp.set(ip, (byIp.get(ip) || 0) + 1);
  const w = new WS(s, ip); socks.add(w); s.on('data', b => w.data(b)); s.on('error', () => w.kill()); s.on('close', () => w.kill()); s.on('end', () => w.kill());
});
setInterval(() => { // giu duong ham mo va don phong chet
  const t = Date.now();
  for (const w of [...socks]) { if (!w.alive) { w.kill(); continue; } w.alive = false; w.frame(9, Buffer.alloc(0)); }
  for (const [c, r] of rooms) {
    if (!r.h && t - r.dead > HOLD) { rooms.delete(c); if (r.g) r.g.kill(); log('dong phong', c, 'con', rooms.size); }
    else if (!r.g && r.key2 && t - (r.left || t) > HOLD) r.key2 = ''; // nguoi cu khong quay lai: mo cho nguoi moi
  }
}, 20e3);
process.on('SIGTERM', () => process.exit(0));
process.on('uncaughtException', e => log('loi', e.stack || e));
srv.listen(PORT, HOST, () => log('dang chay o cong ' + PORT + (fs.existsSync(path.join(WEB, 'index.html')) ? '' : ' (chua co ban web trong thu muc web)')));
