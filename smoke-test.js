// C:\Users\johnt\ai-saas-ideas\smoke-test.js
const fs = require('fs'), path = require('path'), { spawn, spawnSync } = require('child_process');
const ROOT = __dirname;
const kits = fs.readdirSync(ROOT, { withFileTypes: true })
  .filter(d => d.isDirectory() && /^\d{2}-/.test(d.name)).map(d => d.name).sort();
const sleep = ms => new Promise(r => setTimeout(r, ms));
let donor = null;

function deps(k) {
  const nm = path.join(ROOT, k, 'node_modules');
  if (fs.existsSync(nm)) return true;
  if (donor) {
    fs.cpSync(path.join(ROOT, donor, 'node_modules'), nm, { recursive: true });
    return true;
  }
  const r = spawnSync('npm install --no-audit --no-fund', {
    cwd: path.join(ROOT, k), stdio: 'inherit', shell: true,
  });
  if (r.status === 0) { donor = k; return true; }
  console.log('  npm exit status:', r.status, 'error:', r.error && r.error.message);
  return false;
}

function fields(k) {
  const s = fs.readFileSync(path.join(ROOT, k, 'server.js'), 'utf8');
  const m = s.match(/const fields\s*=\s*(\{[^\n]*?\});/);
  if (!m) throw new Error('fields not found');
  return JSON.parse(m[1]);
}

async function run(k, port, body) {
  const c = spawn(process.execPath, ['server.js'], {
    cwd: path.join(ROOT, k),
    env: { ...process.env, PORT: String(port), DATABASE_URL: './db.sqlite' },
    stdio: ['ignore', 'ignore', 'pipe'],
  });
  let err = '';
  c.stderr.on('data', d => err += d);
  try {
    for (let i = 0; i < 40; i++) {
      try {
        const r = await fetch(`http://127.0.0.1:${port}/run`, {
          method: 'POST', headers: { 'content-type': 'application/json' },
          body: JSON.stringify(body),
        });
        const t = (await r.text()).trim();
        if (!r.ok) return { ok: 0, msg: `HTTP ${r.status}: ${t.slice(0, 80)}` };
        if (!t || /NaN|Infinity|undefined/.test(t)) return { ok: 0, msg: `bad: ${t.slice(0, 80)}` };
        return { ok: 1, msg: t.replace(/\s+/g, ' ').slice(0, 60) };
      } catch { await sleep(250); }
    }
    return { ok: 0, msg: 'no start: ' + err.slice(0, 120) };
  } finally { try { c.kill(); } catch {} }
}

(async () => {
  let fail = 0;
  for (let i = 0; i < kits.length; i++) {
    const k = kits[i];
    let r;
    try {
      if (!deps(k)) r = { ok: 0, msg: 'npm install failed' };
      else r = await run(k, 3100 + i, fields(k));
    } catch (e) { r = { ok: 0, msg: e.message }; }
    console.log(`${r.ok ? 'PASS' : 'FAIL'}  ${k}  ${r.msg}`);
    if (!r.ok) fail++;
    if (i === 0 && r.msg === 'npm install failed') {
      console.log('\nStopping: first install failed, nothing else can run.');
      process.exit(1);
    }
  }
  console.log(`\n${kits.length - fail}/${kits.length} passed`);
  process.exit(fail ? 1 : 0);
})();