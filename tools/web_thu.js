// web_thu.js url "ke hoach" : mo Edge/Chrome an voi ho so rieng, gia lap dien thoai nam ngang (M=pc: may tinh)
// ke hoach: wait:giay | tap:x,y | key:Escape | hold:x,y | drag:x,y,x2,y2 | pinch:x,y,r1,r2 | shot:ten | js:bieu thuc | until:chu nut   (cach nhau bang ;)
const { spawn } = require('child_process'), fs = require('fs'), os = require('os'), path = require('path');
const B = ['C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', 'C:/Program Files/Google/Chrome/Application/chrome.exe'].find(f => fs.existsSync(f));
const [url, plan] = process.argv.slice(2), pc = process.env.M === 'pc', SP = process.env.SP || os.tmpdir(), dir = fs.mkdtempSync(path.join(os.tmpdir(), 'vdb-web-'));
const W = +(process.env.W || (pc ? 1280 : 844)), H = +(process.env.H || (pc ? 720 : 390)), wait = s => new Promise(r => setTimeout(r, s * 1000));
const p = spawn(B, ['--headless=new', '--remote-debugging-port=0', '--user-data-dir=' + dir, '--mute-audio', '--no-first-run', '--no-default-browser-check', '--disable-extensions', '--ignore-gpu-blocklist', '--enable-gpu', '--use-angle=d3d11', '--disable-software-rasterizer', `--window-size=${W},${H}`, 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe'] });
const end = c => { try { require('child_process').execFileSync('taskkill', ['/PID', String(p.pid), '/T', '/F'], { stdio: 'ignore' }); } catch { } setTimeout(() => { try { fs.rmSync(dir, { recursive: true, force: true, maxRetries: 5 }); } catch { } process.exit(c); }, 700); };
setTimeout(() => { console.log('HET GIO'); end(1); }, (+process.env.T || 80) * 1000);
const T0 = Date.now(); let e = ''; p.stderr.on('data', async d => {
  e += d; const m = e.match(/ws:\/\/[^\s]+/); if (!m || p.on1) return; p.on1 = 1;
  const port = new URL(m[0]).port, L = await (await fetch(`http://127.0.0.1:${port}/json`)).json(), ws = new WebSocket(L.find(x => x.type === 'page').webSocketDebuggerUrl); let id = 0; const w = new Map();
  ws.onmessage = q => { const j = JSON.parse(q.data); if (j.id) { w.get(j.id)?.(j.result || j.error); w.delete(j.id); } else if (j.method === 'Runtime.consoleAPICalled') console.log(j.params.type + ':', j.params.args.map(a => a.value ?? a.description).join(' ').slice(0, 300)); else if (j.method === 'Runtime.exceptionThrown') console.log('NGOAI LE', JSON.stringify(j.params.exceptionDetails).slice(0, 400)); };
  await new Promise(r => ws.onopen = r); const C = (method, params = {}) => new Promise(r => { w.set(++id, r); ws.send(JSON.stringify({ id, method, params })); });
  await C('Runtime.enable'); await C('Page.enable');
  if (!pc) { await C('Emulation.setDeviceMetricsOverride', { width: W, height: H, deviceScaleFactor: +(process.env.DPR || 1.5), mobile: true, screenOrientation: { type: 'landscapePrimary', angle: 90 } }); await C('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 }); await C('Emulation.setEmitTouchEventsForMouse', { enabled: false }); }
  if (process.env.GL) await C('Page.addScriptToEvaluateOnNewDocument', { source: `(()=>{const P=WebGL2RenderingContext.prototype,S=window.GLT={},L=window.GLL=[];const src=new WeakMap(),att=new WeakMap(),bnd=new WeakMap(),tf=new WeakMap(),don=new WeakMap();window.SHD=[];for(const k of Object.getOwnPropertyNames(P)){const d=Object.getOwnPropertyDescriptor(P,k);if(typeof d.value!=='function')continue;const f=d.value;P[k]=function(...a){const t=performance.now(),r=f.apply(this,a),x=performance.now()-t;if(k==='shaderSource')src.set(a[0],a[1]);else if(k==='attachShader')(att.get(a[0])||att.set(a[0],[]).get(a[0])).push(a[1]);else if(k==='bindAttribLocation')(bnd.get(a[0])||bnd.set(a[0],[]).get(a[0])).push([a[1],a[2]]);else if(k==='transformFeedbackVaryings')tf.set(a[0],[a[1],a[2]]);else if(k==='linkProgram'){const q=(att.get(a[0])||[]).map(s=>src.get(s));SHD.push({v:q[0],f:q[1],b:bnd.get(a[0])||[],t:tf.get(a[0])||null,ms:0});don.set(a[0],SHD.length-1)}else if(k==='useProgram')window.CUR=a[0]&&don.get(a[0]);else if(k.startsWith('draw')&&CUR!=null)SHD[CUR].d=(SHD[CUR].d||0)+1;if(k==='getProgramParameter'&&don.has(a[0]))SHD[don.get(a[0])].ms+=x;const s=S[k]||(S[k]=[0,0]);s[0]++;s[1]+=x;if(x>400)console.log('GL',k,Math.round(x),'ms');return r}}})()` });
  await C('Page.addScriptToEvaluateOnNewDocument', { source: `window.WSS=[];{const W=WebSocket;window.WebSocket=class extends W{constructor(...a){super(...a);WSS.push(this)}}}` }); // de thu rot mang: js:WSS.at(-1).close()
  await C('Page.navigate', { url }); const js = async s => (await C('Runtime.evaluate', { expression: s, awaitPromise: true, returnByValue: true })).result?.value;
  const T = (type, P) => C('Input.dispatchTouchEvent', { type, touchPoints: P.map(([x, y], i) => ({ x, y, id: i })) }), M = (type, x, y) => C('Input.dispatchMouseEvent', { type, x, y, button: 'left', buttons: type === 'mouseReleased' ? 0 : 1, clickCount: 1 });
  console.log('card', await js(`(()=>{const g=document.createElement('canvas').getContext('webgl2'),e=g&&g.getExtension('WEBGL_debug_renderer_info');return e?g.getParameter(e.UNMASKED_RENDERER_WEBGL):'khong webgl'})()`));
  for (const s of plan.split(';')) {
    if (process.env.V) console.log(((Date.now() - T0) / 1000).toFixed(1), s);
    const i = s.indexOf(':'), k = s.slice(0, i).trim(), a = s.slice(i + 1), n = a.split(',').map(Number);
    if (k === 'wait') await wait(n[0]);
    else if (k === 'until') { for (let t = 0; t < 120; t++) { if (await js(`(document.getElementById('choi')||{textContent:''}).textContent.includes(${JSON.stringify(a)})`)) break; await wait(.25); } }
    else if (k === 'tap' || k === 'hold') { if (pc) { await M('mouseMoved', ...n); await M('mousePressed', ...n); await wait(.1); await M('mouseReleased', ...n); } else { await T('touchStart', [n]); await wait(k === 'hold' ? .8 : .12); await T('touchEnd', []); } await wait(.25); }
    else if (k === 'drag') { await T('touchStart', [[n[0], n[1]]]); for (let t = 1; t <= 10; t++) { await T('touchMove', [[n[0] + (n[2] - n[0]) * t / 10, n[1] + (n[3] - n[1]) * t / 10]]); await wait(.03); } await T('touchEnd', []); await wait(.2); }
    else if (k === 'pinch') { const f = r => [[n[0] - r, n[1]], [n[0] + r, n[1]]]; await T('touchStart', f(n[2])); for (let t = 1; t <= 10; t++) { await T('touchMove', f(n[2] + (n[3] - n[2]) * t / 10)); await wait(.03); } await T('touchEnd', []); await wait(.2); }
    else if (k === 'shot') { const r = await C('Page.captureScreenshot', { format: 'png' }); fs.writeFileSync(`${SP}/${a}.png`, Buffer.from(r.data, 'base64')); }
    else if (k === 'key') { const q = { key: a, code: a, windowsVirtualKeyCode: { Escape: 27, Enter: 13 }[a] || a.charCodeAt(0) }; await C('Input.dispatchKeyEvent', { type: 'keyDown', ...q }); await wait(.1); await C('Input.dispatchKeyEvent', { type: 'keyUp', ...q }); await wait(.3); }
    else if (k === 'fps') console.log('khung hinh/giay', await js(`new Promise(r=>{let n=0,t=performance.now();const f=()=>{n++;const d=performance.now()-t;d>${n[0] * 1000}?r((n*1000/d).toFixed(1)):requestAnimationFrame(f)};requestAnimationFrame(f)})`));
    else if (k === 'gl') console.log('GL', a, await js(`Object.entries(GLT).sort((a,b)=>b[1][1]-a[1][1]).slice(0,7).map(([k,v])=>k+' x'+v[0]+' '+Math.round(v[1])+'ms').join(' | ')`), await js(`for(const k in GLT)delete GLT[k]`) ?? '');
    else if (k === 'shd') { fs.writeFileSync(`${SP}/${a}.json`, await js('JSON.stringify(SHD)')); console.log('da ghi shader'); }
    else if (k === 'js') console.log('js', await js(a));
  }
  end(0);
});
