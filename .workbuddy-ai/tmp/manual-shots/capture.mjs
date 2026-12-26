import { spawn } from 'node:child_process';
import { mkdirSync, writeFileSync, existsSync, rmSync } from 'node:fs';
import { setTimeout as sleep } from 'node:timers/promises';

const CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
const OUT = 'D:/project/fleetms/docs/manual-cn/shots';
const PROFILE = 'D:/project/fleetms/.workbuddy-ai/tmp/chrome-profile-shots';
const PORT = 9333;
const BASE = 'http://localhost:5173';
const ORG = 'kabwe-haulage';

mkdirSync(OUT, { recursive: true });
if (existsSync(PROFILE)) rmSync(PROFILE, { recursive: true, force: true });

const chrome = spawn(CHROME, [
  '--headless=new', `--remote-debugging-port=${PORT}`, `--user-data-dir=${PROFILE}`,
  '--window-size=1440,900', '--hide-scrollbars', '--disable-gpu', '--no-first-run',
  '--no-default-browser-check', '--disable-extensions', '--force-device-scale-factor=1', 'about:blank'
], { stdio: 'ignore' });

async function waitDevtools() {
  for (let i = 0; i < 60; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/version`);
      if (r.ok) return;
    } catch {}
    await sleep(300);
  }
  throw new Error('devtools not ready');
}
await waitDevtools();

const target = await (await fetch(`http://127.0.0.1:${PORT}/json/new?about:blank`, { method: 'PUT' })).json();
const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });

let seq = 0;
const pending = new Map();
const listeners = new Map();
ws.onmessage = (ev) => {
  const msg = JSON.parse(ev.data);
  if (msg.id && pending.has(msg.id)) {
    const { resolve, reject } = pending.get(msg.id);
    pending.delete(msg.id);
    msg.error ? reject(new Error(JSON.stringify(msg.error))) : resolve(msg.result);
  } else if (msg.method) {
    const arr = listeners.get(msg.method) || [];
    arr.forEach(fn => fn(msg.params));
  }
};
function send(method, params = {}) {
  const id = ++seq;
  ws.send(JSON.stringify({ id, method, params }));
  return new Promise((resolve, reject) => pending.set(id, { resolve, reject }));
}
function once(method, timeout = 15000) {
  return new Promise((resolve) => {
    const fn = (p) => {
      listeners.set(method, (listeners.get(method) || []).filter(x => x !== fn));
      clearTimeout(t);
      resolve(p);
    };
    const t = setTimeout(() => resolve(null), timeout);
    listeners.set(method, [...(listeners.get(method) || []), fn]);
  });
}

await send('Page.enable');
await send('Runtime.enable');
await send('Emulation.setDeviceMetricsOverride', { width: 1440, height: 900, deviceScaleFactor: 1, mobile: false });

async function goto(url, wait = 1400) {
  const loaded = once('Page.loadEventFired', 15000);
  await send('Page.navigate', { url });
  await loaded;
  await sleep(wait);
}
async function evaluate(expression, awaitPromise = false) {
  const r = await send('Runtime.evaluate', { expression, awaitPromise, returnByValue: true });
  if (r.exceptionDetails) throw new Error(r.exceptionDetails.text + ' ' + (r.exceptionDetails.exception?.description || ''));
  return r.result?.value;
}
async function shot(name) {
  const r = await send('Page.captureScreenshot', { format: 'png', fromSurface: true });
  const buf = Buffer.from(r.data, 'base64');
  writeFileSync(`${OUT}/${name}.png`, buf);
  console.log('saved', name, buf.length);
}
async function clickText(text) {
  return evaluate(`(() => {
    const b = [...document.querySelectorAll('button, a')].find(el => (el.textContent || '').trim() === ${JSON.stringify(text)});
    if (b) { b.click(); return true; }
    return false;
  })()`);
}
let API_TOKEN = '';
async function nodeLogin() {
  const r = await fetch(`${BASE}/api/v1/sign-in`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: 'manager@kabwehaulage.example', password: 'password1234' })
  });
  API_TOKEN = (await r.json()).token;
}
await nodeLogin();
async function apiGet(path) {
  const r = await fetch(`${BASE}${path}`, { headers: {
    Authorization: `Bearer ${API_TOKEN}`, 'x-organization': ORG, Accept: 'application/json'
  }});
  const text = await r.text();
  try { return JSON.parse(text); } catch { console.log('apiGet non-json', path, text.slice(0, 80)); return null; }
}

// ---------- public pages ----------
await goto(`${BASE}/sign-in`, 1800);
await shot('01-sign-in');

await goto(`${BASE}/register`, 1500);
await shot('02-register');

await goto(`${BASE}/forgot-password`, 1500);
await shot('03-forgot-password');

// ---------- login ----------
await goto(`${BASE}/sign-in`, 1500);
await evaluate(`(() => {
  const set = (el, v) => {
    const setter = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
    setter.call(el, v);
    el.dispatchEvent(new Event('input', { bubbles: true }));
  };
  set(document.querySelector('#auth-email'), 'manager@kabwehaulage.example');
  set(document.querySelector('#auth-password'), 'password1234');
  document.querySelector('button[type=submit]').click();
  return true;
})()`);
await sleep(3500);
console.log('after login:', await evaluate('location.pathname'), 'token?', await evaluate(`!!localStorage.getItem('fleetms.token')`));

const O = `${BASE}/o/${ORG}`;

// dashboard & overview
await goto(O, 2200);
await shot('05-dashboard');

await goto(`${O}/calendar`, 1600);
await shot('06-calendar');

await goto(`${O}/notifications`, 1600);
await shot('07-notifications');

await goto(`${O}/reports`, 1800);
await shot('08-reports-maintenance');
await goto(`${O}/reports/cost-of-ownership`, 1600);
await shot('09-reports-ownership');
await goto(`${O}/reports/fuel`, 1600);
await shot('10-reports-fuel');
await goto(`${O}/reports/roster`, 1600);
await shot('11-reports-roster');

// fleet
await goto(`${O}/vehicles`, 1800);
await shot('12-vehicles');
await goto(`${O}/vehicles/new`, 1400);
await shot('13-vehicle-new');

const vehiclesDoc = await apiGet('/api/v1/vehicles?page%5Bsize%5D=5');
const vehicleId = vehiclesDoc?.data?.[0]?.id;
console.log('vehicleId', vehicleId);
if (vehicleId) {
  await goto(`${O}/vehicles/${vehicleId}`, 1800);
  await shot('14-vehicle-detail');
}

await goto(`${O}/vehicles/import`, 1400);
await shot('15-vehicle-import');

await goto(`${O}/assignments`, 1600);
await shot('16-assignments');
await goto(`${O}/renewals`, 1600);
await shot('17-renewals');
await goto(`${O}/vehicle-groups`, 1500);
await shot('18-vehicle-groups');

// maintenance
await goto(`${O}/work-orders`, 1800);
await shot('19-work-orders');
const woDoc = await apiGet('/api/v1/work-orders?page%5Bsize%5D=5');
const woId = woDoc?.data?.[0]?.id;
if (woId) {
  await goto(`${O}/work-orders/${woId}`, 1800);
  await shot('20-work-order-detail');
}
await goto(`${O}/service-tasks`, 1500);
await shot('21-service-tasks');
await goto(`${O}/service-groups`, 1500);
await shot('22-service-groups');
await goto(`${O}/service-reminders`, 1600);
await shot('23-service-reminders');
await goto(`${O}/vendors`, 1500);
await shot('24-vendors');

// operations
await goto(`${O}/issues`, 1800);
await shot('25-issues');
const issueDoc = await apiGet('/api/v1/issues?page%5Bsize%5D=5');
const issueId = issueDoc?.data?.[0]?.id;
if (issueId) {
  await goto(`${O}/issues/${issueId}`, 1800);
  await shot('26-issue-detail');
}
await goto(`${O}/fuel`, 1600);
await shot('27-fuel');
await goto(`${O}/expenses`, 1600);
await shot('28-expenses');
await goto(`${O}/drivers`, 1500);
await shot('29-drivers');
await goto(`${O}/contacts`, 1500);
await shot('30-contacts');

// inspections
await goto(`${O}/inspection-forms`, 1600);
await shot('31-inspection-forms');
const formDoc = await apiGet('/api/v1/inspection-forms?page%5Bsize%5D=5');
const formId = formDoc?.data?.[0]?.id;
console.log('formId', formId);
if (formId) {
  await goto(`${O}/inspection-forms/${formId}`, 1800);
  await shot('32-inspection-form-detail');
  await goto(`${O}/inspection-forms/${formId}/build`, 2000);
  await shot('33-form-builder');
}
await goto(`${O}/inspections`, 1700);
await shot('34-inspections');
const inspDoc = await apiGet('/api/v1/inspections?page%5Bsize%5D=5');
const inspId = inspDoc?.data?.[0]?.id;
if (inspId) {
  await goto(`${O}/inspections/${inspId}`, 1800);
  await shot('35-inspection-detail');
}
await goto(`${O}/inspection-schedules`, 1600);
await shot('36-inspection-schedules');
await goto(`${O}/inspection-assignments`, 1600);
await shot('37-inspection-assignments');

// inventory
await goto(`${O}/parts`, 1600);
await shot('38-parts');
await goto(`${O}/part-stock`, 1600);
await shot('39-part-stock');
await goto(`${O}/inventory-locations`, 1500);
await shot('40-inventory-locations');

// settings
await goto(`${O}/settings`, 2000);
await shot('41-settings-profile');
await goto(`${O}/organization-settings`, 1800);
await shot('42-settings-org');
await goto(`${O}/users`, 1800);
await shot('43-settings-users');
await goto(`${O}/settings`, 1800);
if (await clickText('角色')) { await sleep(1200); await shot('44-settings-roles'); }
if (await clickText('标签')) { await sleep(1200); await shot('45-settings-tags'); }
if (await clickText('外观')) { await sleep(1200); await shot('46-settings-appearance'); }
await goto(`${O}/billing`, 1500);
await shot('47-settings-billing');

// workspaces & admin
await goto(`${BASE}/orgs`, 1600);
await shot('48-orgs');
await goto(`${BASE}/orgs/new`, 1500);
await shot('49-orgs-new');
await goto(`${BASE}/admin`, 1600);
await shot('50-admin');

ws.close();
chrome.kill();
console.log('DONE');
process.exit(0);
