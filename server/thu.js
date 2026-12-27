// Thu may chu: node thu.js (tu mo may chu rieng tren 127.0.0.1). Can Node 22 tro len vi dung WebSocket co san
const { spawn } = require('child_process'), net = require('net'), http = require('http');
const P = 18099, U = `ws://127.0.0.1:${P}/ws`; let bad = 0; const ok = (n, v) => { console.log((v ? 'ok   ' : 'HONG ') + n); if (!v) bad++; };
const wait = ms => new Promise(r => setTimeout(r, ms));
const run = () => spawn(process.execPath, [__dirname + '/may_chu.js'], { env: { ...process.env, CONG: P, DIA_CHI: '127.0.0.1' }, stdio: 'inherit' });
function cl() { const w = new WebSocket(U); w.binaryType = 'arraybuffer'; const c = { w, j: [], b: [], open: new Promise(r => { w.onopen = r; }), closed: false }; w.onclose = () => { c.closed = true; }; w.onerror = () => {}; w.onmessage = e => { typeof e.data === 'string' ? c.j.push(JSON.parse(e.data)) : c.b.push(new Uint8Array(e.data)); }; c.s = o => w.send(JSON.stringify(o)); c.get = async t => { for (let i = 0; i < 60; i++) { const k = c.j.findIndex(x => x.t === t); if (k >= 0) return c.j.splice(k, 1)[0]; await wait(25); } return null; }; return c; }
const get = (p, h = {}) => new Promise(r => { http.get({ host: '127.0.0.1', port: P, path: p, headers: h }, q => { q.resume(); r(q.statusCode); }); });
const raw = b => new Promise(r => { const s = net.connect(P, '127.0.0.1', () => { s.write('GET /ws HTTP/1.1\r\nHost: x\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: AAAAAAAAAAAAAAAAAAAAAA==\r\nSec-WebSocket-Version: 13\r\n\r\n'); setTimeout(() => s.write(b), 60); }); s.on('close', () => r(true)); s.on('error', () => r(true)); s.resume(); setTimeout(() => { s.destroy(); r(false); }, 1200); });
(async () => {
  let sv = run(); await wait(600);
  for (const p of ['/../may_chu.js', '/%2e%2e/may_chu.js', '/..%5cmay_chu.js', '/%00', '/khong.html', '/%']) ok('khong lo tep ' + p, [404, 400].includes(await get(p)));
  const h = cl(); await h.open; h.s({ t: 'host', ver: 6, name: '<b>An</b>', map: 'cat', pub: true }); const r = await h.get('room'); ok('mo phong ma 5 ky tu', r && /^[A-Z0-9]{5}$/.test(r.code));
  const x = cl(); await x.open; x.s({ t: 'list' }); const l = await x.get('rooms'); ok('hien trong danh sach, ten da loc', l.l.length === 1 && l.l[0].n === 'bAn/b');
  x.s({ t: 'join', code: r.code, ver: 5 }); ok('khac phien ban thi chan', (await x.get('err')).m === 'ban');
  x.s({ t: 'join', code: 'QQQQQ', ver: 6 }); ok('ma sai', (await x.get('err')).m === 'khong');
  x.s({ t: 'join', code: r.code.toLowerCase(), ver: 6 }); const o = await x.get('ok'); ok('vao phong', o && (await h.get('in')).id === o.id);
  const y = cl(); await y.open; y.s({ t: 'join', code: r.code, ver: 6 }); ok('phong day', (await y.get('err')).m === 'day');
  const big = new Uint8Array(200000).map((_, i) => i * 7); big[0] = 0; h.w.send(big); x.w.send(new Uint8Array([3, 9, 8])); await wait(300);
  ok('goi 200 KB di nguyen ven', x.b.length === 1 && x.b[0].length === 200000 && x.b[0].every((v, i) => v === big[i])); ok('goi nho chieu nguoc lai', h.b.length === 1 && h.b[0].join() === '3,9,8');
  y.w.close(); x.w.close(); ok('chu biet khach rot', !!(await h.get('out')));
  const z = cl(); await z.open; z.s({ t: 'join', code: r.code, ver: 6 }); ok('nguoi la khong chiem cho', (await z.get('err')).m === 'day');
  z.s({ t: 'join', code: r.code, ver: 6, key: o.key }); ok('khach cu vao lai', !!(await z.get('ok'))); await h.get('in');
  h.w.close(); ok('khach biet chu rot', !!(await z.get('out')));
  const h2 = cl(); await h2.open; h2.s({ t: 'host', code: r.code, key: 'sai', ver: 6 }); ok('khoa sai khong cuop duoc phong', (await h2.get('err')).m === 'phong');
  h2.s({ t: 'host', code: r.code, key: r.key, ver: 6 }); ok('chu noi lai phong cu', (await h2.get('room')).code === r.code);
  z.s({ t: 'join', code: r.code, ver: 6, key: o.key }); ok('khach noi lai', !!(await z.get('ok'))); z.s({ t: 'bye' }); await h2.get('out');
  y.closed = false; const n = cl(); await n.open; n.s({ t: 'join', code: r.code, ver: 6 }); ok('khach roi han thi nguoi moi vao duoc', !!(await n.get('ok')));
  ok('khung khong che bi cat', await raw(Buffer.from([0x82, 1, 5]))); ok('khung qua lon bi cat', await raw(Buffer.from([0x82, 0xff, 0, 0, 0, 0, 9, 0, 0, 0, 1, 2, 3, 4]))); ok('khong phai JSON bi cat', await raw(Buffer.from([0x81, 0x81, 0, 0, 0, 0, 123])));
  const f = cl(); await f.open; for (let i = 0; i < 200; i++) f.s({ t: 'list' }); await wait(400); ok('spam lenh bi cat', f.closed);
  const m = []; for (let i = 0; i < 40; i++) m.push(cl()); await wait(500); ok('gioi han so ket noi moi IP', m.some(c => c.closed) && m.some(c => !c.closed)); m.forEach(c => c.w.close()); await wait(200);
  ok('may chu con song', await get('/tinh-trang') === 200);
  sv.kill(); await wait(400); sv = run(); await wait(600); const h3 = cl(); await h3.open; h3.s({ t: 'host', code: r.code, key: r.key, ver: 6 }); ok('may chu khoi dong lai, chu giu ma cu', (await h3.get('room')).code === r.code);
  sv.kill(); console.log(bad ? 'CO ' + bad + ' LOI' : 'DAT HET'); process.exit(bad ? 1 : 0);
})();
