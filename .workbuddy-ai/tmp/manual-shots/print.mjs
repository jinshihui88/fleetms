import { spawn } from 'node:child_process';
import { writeFileSync, mkdirSync, existsSync, rmSync } from 'node:fs';
import { setTimeout as sleep } from 'node:timers/promises';

const CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const PROFILE = 'D:/project/fleetms/.workbuddy-ai/tmp/chrome-profile-pdf';
const PORT = 9334;
const HTML = 'file:///D:/project/fleetms/docs/manual-cn/manual.html';
const OUT = process.argv[2] || 'D:/project/fleetms/docs/manual-cn/manual.pdf';

if (existsSync(PROFILE)) rmSync(PROFILE, { recursive: true, force: true });
mkdirSync('D:/project/fleetms/.workbuddy-ai/tmp', { recursive: true });

const chrome = spawn(CHROME, [
  '--headless=new', `--remote-debugging-port=${PORT}`, `--user-data-dir=${PROFILE}`,
  '--window-size=1240,1754', '--hide-scrollbars', '--disable-gpu', '--no-first-run',
  '--no-default-browser-check', '--disable-extensions', '--allow-file-access-from-files', 'about:blank'
], { stdio: 'ignore' });

for (let i = 0; i < 60; i++) {
  try { const r = await fetch(`http://127.0.0.1:${PORT}/json/version`); if (r.ok) break; } catch {}
  await sleep(300);
}
const target = await (await fetch(`http://127.0.0.1:${PORT}/json/new?about:blank`, { method: 'PUT' })).json();
const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
let seq = 0; const pending = new Map(); const listeners = new Map();
ws.onmessage = (ev) => {
  const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)) {
    const { resolve, reject } = pending.get(m.id); pending.delete(m.id);
    m.error ? reject(new Error(JSON.stringify(m.error))) : resolve(m.result);
  } else if (m.method) (listeners.get(m.method) || []).forEach(fn => fn(m.params));
};
const send = (method, params = {}) => new Promise((resolve, reject) => {
  const id = ++seq; pending.set(id, { resolve, reject }); ws.send(JSON.stringify({ id, method, params }));
});
const once = (method, timeout = 30000) => new Promise((resolve) => {
  const fn = (p) => { listeners.set(method, (listeners.get(method) || []).filter(x => x !== fn)); clearTimeout(t); resolve(p); };
  const t = setTimeout(() => resolve(null), timeout);
  listeners.set(method, [...(listeners.get(method) || []), fn]);
});

await send('Page.enable');
await send('Runtime.enable');
const loaded = once('Page.loadEventFired');
await send('Page.navigate', { url: HTML });
await loaded;
await sleep(800);

// wait for all images to finish loading / decoding
for (let i = 0; i < 40; i++) {
  const r = await send('Runtime.evaluate', {
    expression: `(async () => {
      const imgs = [...document.images];
      await Promise.all(imgs.map(img => img.complete ? img.decode().catch(()=>{}) : new Promise(res => { img.onload = () => img.decode().catch(()=>{}).then(res); img.onerror = res; })));
      return { total: imgs.length, broken: imgs.filter(i => !i.naturalWidth).map(i => i.getAttribute('src')) };
    })()`, awaitPromise: true, returnByValue: true
  });
  const v = r.result?.value;
  if (v && v.total > 0) { console.log('images', v.total, 'broken', v.broken); break; }
  await sleep(300);
}

const headerTemplate = `
<div style="width:100%; padding:0 18mm; font-family:'Microsoft YaHei','SimSun',sans-serif; font-size:8px; color:#5a6785; display:flex; justify-content:space-between; align-items:flex-end; -webkit-print-color-adjust:exact;">
  <span>车辆档案与资质管理系统 V1.0 用户操作手册</span>
  <span>第 <span class="pageNumber"></span> 页　共 <span class="totalPages"></span> 页</span>
</div>`;
const footerTemplate = `
<div style="width:100%; font-family:'Microsoft YaHei','SimSun',sans-serif; font-size:8px; color:#7a869e; text-align:center; -webkit-print-color-adjust:exact;">
  — <span class="pageNumber"></span> / <span class="totalPages"></span> —
</div>`;

const pdf = await send('Page.printToPDF', {
  printBackground: true,
  paperWidth: 8.27, paperHeight: 11.69,
  marginTop: 0.8, marginBottom: 0.72, marginLeft: 0.71, marginRight: 0.71,
  displayHeaderFooter: true,
  headerTemplate, footerTemplate,
  preferCSSPageSize: false,
  generateTaggedPDF: true,
  transferMode: 'ReturnAsBase64'
});
const buf = Buffer.from(pdf.data, 'base64');
writeFileSync(OUT, buf);
console.log('PDF written', OUT, buf.length);

ws.close(); chrome.kill(); process.exit(0);
