const express = require('express');
const Database = require('better-sqlite3');
try { process.loadEnvFile(); } catch {}
const title = "Break-even check for farmers market vendors";
const fields = {"stall_fee": 40, "travel": 25, "price": 8, "unit_cost": 3};
const run = v => { return v.price>v.unit_cost?`Sell ${Math.ceil((v.stall_fee+v.travel)/(v.price-v.unit_cost))} units to break even`:'Price must exceed unit cost' };
const db = new Database(process.env.DATABASE_URL || './db.sqlite');
db.exec('CREATE TABLE IF NOT EXISTS history (id INTEGER PRIMARY KEY, input TEXT, output TEXT)');
const app = express();
app.use(express.json({ limit: '10kb' }));
app.get('/', (req, res) => res.send(`<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${title}</title>
<body style="font:16px system-ui;max-width:32rem;margin:2rem auto;padding:0 1rem"><h1>${title}</h1><form id="f">${Object.entries(fields).map(([k, d]) => `<label>${k.replaceAll('_', ' ')}<input name="${k}" value="${d}" style="display:block;width:100%;margin:4px 0 12px"></label>`).join('')}<button>Calculate</button></form><pre id="o" style="white-space:pre-wrap"></pre>
<script>f.onsubmit=async e=>{e.preventDefault();const r=await fetch('/run',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify(Object.fromEntries(new FormData(f)))});o.textContent=await r.text()}</script>`));
app.post('/run', (req, res) => {
  const v = {};
  for (const [k, d] of Object.entries(fields)) {
    const x = req.body?.[k];
    v[k] = typeof d === 'number' ? Number(x) : String(x ?? '');
    if (typeof d === 'number' && (x === '' || !(v[k] >= 0))) return res.status(400).type('text').send(`Enter 0 or more for ${k}`);
  }
  const out = run(v);
  if (/NaN|Infinity/.test(out)) return res.status(400).type('text').send('Check for zero values');
  db.prepare('INSERT INTO history (input, output) VALUES (?, ?)').run(JSON.stringify(v), out);
  res.type('text').send(out);
});
app.listen(process.env.PORT || 3000, () => console.log(`http://localhost:${process.env.PORT || 3000}`));
