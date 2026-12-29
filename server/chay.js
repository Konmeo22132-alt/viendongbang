'use strict';
// Giu may chu Salient luon chay va tu len ban moi tu GitHub Releases. Chay: node chay.js   (tat tu len ban: TU_CAP_NHAT=0)
// Thu muc: ban/<so phien ban>/ chua tung ban, tep hien-tai ghi ban dang dung. Chi doi ban khi khong con phong nao mo.
const fs = require('fs'), path = require('path'), http = require('http'), crypto = require('crypto'), { spawn, execFileSync } = require('child_process'), { Readable } = require('stream'), { pipeline } = require('stream/promises');
const GOC = process.env.GOC || __dirname, NGUON = process.env.NGUON || 'https://github.com/Konmeo22132-alt/viendongbang/releases/latest/download/', PORT = +(process.env.CONG || 8080), NHIP = +(process.env.NHIP || 600) * 1e3;
const log = (...a) => console.log(new Date().toISOString().slice(0, 19).replace('T', ' '), '[chay]', ...a), wait = ms => new Promise(r => setTimeout(r, ms));
const HT = path.join(GOC, 'hien-tai'), dir = v => path.join(GOC, 'ban', v), hopLe = v => typeof v === 'string' && /^\d+(\.\d+){1,3}$/.test(v);
const cur = () => fs.readFileSync(HT, 'utf8').trim(), moi = (a, b) => { a = a.split('.').map(Number); b = b.split('.').map(Number); for (let i = 0; i < 4; i++) if ((a[i] || 0) !== (b[i] || 0)) return (a[i] || 0) > (b[i] || 0); return false; };
let con = null, dung = false, bo = new Set();
function mo() {
  const v = cur(); con = spawn(process.execPath, [path.join(dir(v), 'may_chu.js')], { stdio: 'inherit', env: { ...process.env, CONG: String(PORT) } }); log('mo ban', v);
  con.on('exit', c => { con = null; if (!dung) { log('may chu dung, ma', c); setTimeout(mo, 1500); } });
}
const hoi = () => new Promise(r => { const q = http.get({ host: '127.0.0.1', port: PORT, path: '/tinh-trang', timeout: 4000 }, s => { let t = ''; s.on('data', d => t += d); s.on('end', () => { try { r(JSON.parse(t)); } catch { r(null); } }); }); q.on('error', () => r(null)); q.on('timeout', () => q.destroy()); });
async function doi(v) { fs.writeFileSync(HT + '.tam', v); fs.renameSync(HT + '.tam', HT); if (con) con.kill('SIGTERM'); for (let i = 0; i < 12; i++) { await wait(1500); const t = await hoi(); if (t && con) return true; } return false; }
async function xem() {
  const r = await fetch(NGUON + 'ban.json', { signal: AbortSignal.timeout(20e3) }); if (!r.ok) throw Error('ban.json ' + r.status);
  const j = await r.json(), c = cur(); if (!hopLe(j.ver) || !/^[0-9a-f]{64}$/.test(j.web_sha256 || '') || !moi(j.ver, c) || bo.has(j.ver)) return;
  if (!fs.existsSync(path.join(dir(j.ver), 'may_chu.js'))) {
    log('tai ban', j.ver); const T = path.join(GOC, 'tam.tar.gz'), X = path.join(GOC, 'ban', 'dang-giai-nen'), s = await fetch(NGUON + 'Salient-may-chu.tar.gz', { signal: AbortSignal.timeout(900e3) }); if (!s.ok) throw Error('goi ' + s.status);
    await pipeline(Readable.fromWeb(s.body), fs.createWriteStream(T)); const h = crypto.createHash('sha256'); for await (const d of fs.createReadStream(T)) h.update(d);
    if (h.digest('hex') !== j.web_sha256) { fs.rmSync(T); throw Error('ma bam sai'); }
    fs.rmSync(X, { recursive: true, force: true }); fs.mkdirSync(X, { recursive: true }); execFileSync('tar', ['-xzf', T, '-C', X, '--strip-components=1', '--no-same-owner']); fs.rmSync(T);
    if (!fs.existsSync(path.join(X, 'web', 'index.html')) || !fs.existsSync(path.join(X, 'may_chu.js'))) throw Error('goi thieu tep');
    fs.renameSync(X, dir(j.ver));
  }
  const t = await hoi(); if (t && t.phong > 0) { log('cho', t.phong, 'phong choi xong roi doi sang', j.ver); return 'cho'; }
  if (await doi(j.ver)) { log('da len ban', j.ver); for (const v of fs.readdirSync(path.join(GOC, 'ban'))) if (hopLe(v) && v !== j.ver && v !== c) fs.rmSync(dir(v), { recursive: true, force: true }); }
  else { bo.add(j.ver); log('ban', j.ver, 'khong chay duoc, quay ve', c); await doi(c); }
}
for (const s of ['SIGTERM', 'SIGINT']) process.on(s, () => { dung = true; if (con) con.kill('SIGTERM'); setTimeout(() => process.exit(0), 300); });
mo(); if (process.env.TU_CAP_NHAT !== '0') (async () => { await wait(5e3); for (;;) { let k; try { k = await xem(); } catch (e) { log('chua cap nhat duoc:', e.message); } await wait(k === 'cho' ? Math.min(NHIP, 60e3) : NHIP); } })();
