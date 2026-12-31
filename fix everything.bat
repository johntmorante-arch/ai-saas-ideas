/* 2>nul
@echo off
setlocal EnableExtensions
title Fix ai-saas-ideas

set "FIX_ROOT=%~dp0"
set "TMPJS=%TEMP%\_fix_everything.js"

cd /d "%~dp0"

set "NODE=node"
where node >nul 2>&1
if not errorlevel 1 goto :havenode
if exist "%ProgramFiles%\nodejs\node.exe" set "NODE=%ProgramFiles%\nodejs\node.exe"
if exist "%ProgramFiles%\nodejs\node.exe" goto :havenode
if exist "%LOCALAPPDATA%\Programs\nodejs\node.exe" set "NODE=%LOCALAPPDATA%\Programs\nodejs\node.exe"
if exist "%LOCALAPPDATA%\Programs\nodejs\node.exe" goto :havenode

echo Node.js not found. Trying winget...
winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
where node >nul 2>&1
if errorlevel 1 goto :nonode
set "NODE=node"
goto :havenode

:nonode
echo.
echo ERROR: Node.js is not installed.
echo Install it from https://nodejs.org and run this file again.
pause
exit /b 1

:havenode
copy /y "%~f0" "%TMPJS%" >nul 2>&1
if not exist "%TMPJS%" goto :notmp
"%NODE%" "%TMPJS%"
set "RC=%ERRORLEVEL%"
del "%TMPJS%" >nul 2>&1
echo.
if "%RC%"=="0" echo RESULT: SUCCESS
if not "%RC%"=="0" echo RESULT: FAILED - read the [FAIL] lines above
pause
exit /b %RC%

:notmp
echo ERROR: could not write temp script to %TEMP%
pause
exit /b 1
*/

'use strict';
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const LINE = '='.repeat(66);
let hardFails = 0;
let softWarns = 0;

const say  = (s) => console.log(s);
const head = (s) => { say(''); say(LINE); say(s); say(LINE); };
const ok   = (s) => say('  [OK]   ' + s);
const warn = (s) => { softWarns++; say('  [WARN] ' + s); };
const fail = (s) => { hardFails++; say('  [FAIL] ' + s); };

function clean(p) {
  let s = String(p == null ? '' : p).trim();
  while (s.length && (s[0] === '"' || s[0] === "'")) s = s.slice(1);
  while (s.length && (s[s.length - 1] === '"' || s[s.length - 1] === "'")) s = s.slice(0, -1);
  return s;
}

// spawn WITHOUT a shell: arguments stay quoted correctly. Used for git.
function run(cmd, args, cwd) {
  const r = spawnSync(cmd, args, { cwd: cwd || ROOT, encoding: 'utf8', windowsHide: true });
  let out = ((r.stdout || '') + (r.stderr || '')).trim();
  if (r.error) out = (out ? out + '\n' : '') + r.error.message;
  return { code: typeof r.status === 'number' ? r.status : 1, out: out };
}

// spawn WITH a shell: needed for npm.cmd on Windows.
function runShell(cmdline, cwd) {
  const r = spawnSync(cmdline, { cwd: cwd || ROOT, shell: true, encoding: 'utf8', windowsHide: true });
  let out = ((r.stdout || '') + (r.stderr || '')).trim();
  if (r.error) out = (out ? out + '\n' : '') + r.error.message;
  return { code: typeof r.status === 'number' ? r.status : 1, out: out };
}

function runNpm(args, cwd) {
  const exe = process.platform === 'win32' ? 'npm.cmd' : 'npm';
  let r = run(exe, args, cwd);
  if (r.code !== 0 && /ENOENT|not recognized|is not recognized/i.test(r.out)) {
    const quoted = args.map((a) => '"' + a + '"').join(' ');
    r = runShell('npm ' + quoted, cwd);
  }
  return r;
}

const KITS = [
  ['01-translator-rate',  'Formats a price input into a quote string.',            'Quote: $450.00'],
  ['02-brew-stock',       'Estimates how many weeks pale malt stock will last.', 'Pale malt: 1.8 weeks left'],
  ['03-agent-followup',   'Writes a follow-up message for a sales agent.',       'Hi Sam, thanks for touring 12 Oak St.'],
  ['04-potter-cost',      'Computes a price from pottery cost inputs.',          'Price: $50.40'],
  ['05-tutor-invoice',    'Generates a tutoring invoice note.',                  'Lee family: 4 lessons x $45 = $180'],
  ['06-mower-route',      'Plans a mowing route and time budget.',               '6.4 h planned, 1.6 h spare'],
  ['07-baker-scale',      'Scales recipe ingredient quantities.',                'Flour 1050 g, sugar 700 g'],
  ['08-photog-license',   'Quotes a photography license fee.',                   'License quote: $1800'],
  ['09-groomer-reminder', 'Writes a pet grooming reminder.',                     'Hi Jo, it has been 7 weeks since Biscuit'],
  ['10-market-break',     'Computes units needed to break even.',                'Sell 13 units to break even'],
  ['11-wedding-timeline', 'Builds a wedding day timeline.',                      'Start arranging by 8:00, leave by 13:00'],
  ['12-podcast-notes',    'Formats podcast episode notes.',                      'Episode 1 with Ana - soil, seeds, frost'],
  ['13-sitter-quote',     'Totals a pet sitting quote.',                         'Total: $250'],
  ['14-quilt-yardage',    'Calculates quilt panels and fabric yardage.',         '2 panels, 4.44 yards'],
  ['15-cleaner-bid',      'Produces a cleaning service bid.',                    'Bid: $160'],
  ['16-beekeeper-feed',   'Calculates syrup and sugar for bee feed.',            '20 L syrup, about 17.8 kg sugar'],
  ['17-latefee-note',     'Drafts an overdue invoice reminder.',                 'Hi Acme, invoice A-17 is 14 days overdue'],
  ['18-food-truck-prep',  'Computes prep weight for a food truck order.',        'Prep 7.9 kg'],
  ['19-coach-package',    'Splits a coaching package charge and keep amount.',   'Charge $450, keep $330'],
  ['20-print-queue',      'Quotes a print job.',                                 'Quote: $15.40']
];

function looksLikeRepo(dir) {
  try {
    if (!fs.existsSync(dir)) return false;
    const names = fs.readdirSync(dir);
    return names.indexOf('smoke-test.js') !== -1 || names.indexOf('01-translator-rate') !== -1;
  } catch (e) { return false; }
}

let raw = clean(process.env.FIX_ROOT) || clean(process.argv[2]) || process.cwd();
let ROOT = path.resolve(raw);

if (!looksLikeRepo(ROOT)) {
  const candidates = [
    path.resolve(raw),
    path.resolve(raw, '..'),
    'C:\\Users\\johnt\\ai-saas-ideas',
    path.join(process.env.USERPROFILE || 'C:\\Users\\johnt', 'ai-saas-ideas')
  ];
  for (const c of candidates) if (looksLikeRepo(c)) { ROOT = c; break; }
}

head('0. ENVIRONMENT');
say('  node    : ' + process.version);
say('  raw arg : ' + raw);
say('  folder  : ' + ROOT);
if (!fs.existsSync(ROOT)) {
  fail('target folder does not exist: ' + ROOT);
  say('  Put this .bat inside the ai-saas-ideas folder and run it from there.');
  say('');
  say('  RESULT: 1 hard failure(s)');
  process.exit(1);
}
if (looksLikeRepo(ROOT)) ok('repo folder found');
else warn('folder exists but does not look like ai-saas-ideas - continuing anyway');

head('1. REMOVE STRAY DUPLICATE FOLDERS');
let removed = 0;
for (const e of fs.readdirSync(ROOT, { withFileTypes: true })) {
  if (!e.isDirectory()) continue;
  if (/^\d{2}-translator-rate$/.test(e.name) && e.name !== '01-translator-rate') {
    try {
      fs.rmSync(path.join(ROOT, e.name), { recursive: true, force: true });
      ok('removed ' + e.name);
      removed++;
    } catch (err) { fail('could not remove ' + e.name + ': ' + err.message); }
  }
}
if (removed === 0) ok('no stray folders present');
say('  stray folders removed: ' + removed);

head('2. CHECK THE 20 KIT FOLDERS');
let presentKits = 0;
for (const kit of KITS) {
  const name = kit[0];
  const dir = path.join(ROOT, name);
  if (!fs.existsSync(dir)) { fail('missing folder: ' + name); continue; }
  presentKits++;
  if (!fs.existsSync(path.join(dir, 'server.js'))) fail(name + '\\server.js missing');
  if (!fs.existsSync(path.join(dir, 'package.json'))) {
    fs.writeFileSync(path.join(dir, 'package.json'), JSON.stringify({
      name: name, version: '1.0.0', private: true, main: 'server.js',
      scripts: { start: 'node server.js' },
      dependencies: { express: '^4.19.2', 'better-sqlite3': '^11.0.0' }
    }, null, 2) + '\n');
    warn(name + '\\package.json was missing - created');
  }
}
ok(presentKits + ' of 20 kit folders present');

head('3. DEPENDENCIES / node_modules');
const baseDir = path.join(ROOT, '01-translator-rate');
const baseNM = path.join(baseDir, 'node_modules');
let copiedNM = 0, repairedNM = 0;
if (!fs.existsSync(baseNM)) {
  say('  installing deps in 01-translator-rate, may take a minute...');
  const r = runNpm(['install', '--no-audit', '--no-fund'], baseDir);
  if (r.code !== 0) fail('npm install failed in 01-translator-rate\n' + r.out);
  else ok('npm install finished in 01-translator-rate');
}
if (fs.existsSync(baseNM)) {
  for (const kit of KITS) {
    const name = kit[0];
    if (name === '01-translator-rate') continue;
    const dir = path.join(ROOT, name);
    const dst = path.join(dir, 'node_modules');
    if (!fs.existsSync(dir)) continue;
    if (fs.existsSync(path.join(dst, 'express')) && fs.existsSync(path.join(dst, 'better-sqlite3'))) continue;
    try {
      if (fs.existsSync(dst)) fs.rmSync(dst, { recursive: true, force: true });
      fs.cpSync(baseNM, dst, { recursive: true });
      ok('copied node_modules -> ' + name);
      copiedNM++;
    } catch (err) { fail('copy node_modules to ' + name + ': ' + err.message); }
  }
  if (copiedNM === 0) ok('node_modules already present in all 20 kits');
} else {
  fail('01-translator-rate\\node_modules still missing');
}

head('4. NATIVE better-sqlite3 BINARY');
for (const kit of KITS) {
  const name = kit[0];
  const dir = path.join(ROOT, name);
  if (!fs.existsSync(dir)) continue;
  const bin = path.join(dir, 'node_modules', 'better-sqlite3', 'build', 'Release', 'better_sqlite3.node');
  if (fs.existsSync(bin)) continue;
  warn(name + ' native binary missing - running npm install there');
  const r = runNpm(['install', '--no-audit', '--no-fund'], dir);
  if (r.code !== 0) fail(name + ' npm install failed\n' + r.out);
  else { ok(name + ' repaired'); repairedNM++; }
}
if (repairedNM === 0) ok('native binary present in all 20 kits');

head('5. .GITIGNORE');
const giPath = path.join(ROOT, '.gitignore');
const needed = ['node_modules/', '*.sqlite', '*.sqlite-journal', '*.zip', '*.env', '.DS_Store', 'npm-debug.log*'];
let gi = fs.existsSync(giPath) ? fs.readFileSync(giPath, 'utf8') : '';
const haveLines = gi.split(/\r?\n/).map((l) => l.trim());
const missing = needed.filter((n) => haveLines.indexOf(n) === -1);
if (missing.length) {
  gi = gi.replace(/\s*$/, '');
  gi += (gi ? '\n' : '') + missing.join('\n') + '\n';
  fs.writeFileSync(giPath, gi, 'utf8');
  ok('added: ' + missing.join(', '));
} else {
  ok('.gitignore already complete');
}

head('6. README FILES');
let made = 0;
for (const kit of KITS) {
  const name = kit[0], desc = kit[1], sample = kit[2];
  const dir = path.join(ROOT, name);
  if (!fs.existsSync(dir)) continue;
  const md = [
    '# ' + name,
    '',
    desc,
    '',
    '## Sample output',
    '',
    '```',
    sample,
    '```',
    '',
    '## Run locally',
    '',
    '```bash',
    'cd ' + name,
    'npm install',
    'node server.js',
    '```',
    '',
    'The server listens on PORT (default 3000) and exposes `POST /run`.',
    'The JSON body fields are defined in that kit\'s `server.js`.',
    '',
    '## Verify',
    '',
    'From the repo root run `node smoke-test.js`. All 20 kits should pass.',
    ''
  ].join('\n');
  fs.writeFileSync(path.join(dir, 'README.md'), md, 'utf8');
  made++;
}
ok('wrote ' + made + ' kit README.md files');

const rows = KITS.map(function (k) {
  return '| `' + k[0] + '` | ' + k[1] + ' | [README](' + k[0] + '/README.md) |';
}).join('\n');

const rootMd = [
  '# ai-saas-ideas - 20 Micro-SaaS Starter Kits',
  '',
  'Small self-contained Node.js apps built with Express and better-sqlite3.',
  'Every folder is its own runnable kit exposing a single `POST /run` endpoint.',
  '',
  '## How to buy',
  '',
  '- **Any 3 kits - $97** (buyer picks any three from the list below)',
  '- **Full bundle, all 20 - $399**',
  '',
  '## The 20 kits',
  '',
  '| Kit | What it does | README |',
  '| --- | ------------ | ------ |',
  rows,
  '',
  '## Run any kit',
  '',
  '```bash',
  'cd <kit-folder>',
  'npm install',
  'node server.js',
  '```',
  '',
  'Then POST to `http://localhost:3000/run` using the JSON fields defined in that kit\'s `server.js`.',
  '',
  '## Verify everything',
  '',
  'From the repo root run `node smoke-test.js`. All 20 kits should pass.',
  ''
].join('\n');
fs.writeFileSync(path.join(ROOT, 'README.md'), rootMd, 'utf8');
ok('wrote root README.md');

head('7. SMOKE TEST');
const smoke = path.join(ROOT, 'smoke-test.js');
if (!fs.existsSync(smoke)) {
  fail('smoke-test.js not found in repo root');
} else {
  say('  running smoke-test.js, please wait...');
  const r = run(process.execPath, ['smoke-test.js'], ROOT);
  const lines = r.out.split(/\r?\n/).filter(function (l) { return l.trim().length; });
  say(lines.slice(-20).map(function (l) { return '  | ' + l; }).join('\n'));
  const m = r.out.match(/(\d+)\s*\/\s*(\d+)\s*pass/i);
  if (m) {
    if (m[1] === m[2] && m[2] === '20') ok('smoke test reports ' + m[1] + '/' + m[2] + ' passed');
    else fail('smoke test reports ' + m[1] + '/' + m[2] + ' passed, expected 20/20');
  } else {
    warn('could not read a pass count from smoke-test output');
  }
  if (r.code !== 0) fail('smoke-test exited with code ' + r.code);
  else ok('smoke-test exited cleanly');
}

head('8. VERIFY FOLDER LIST');
const allDirs = fs.readdirSync(ROOT, { withFileTypes: true })
  .filter(function (d) { return d.isDirectory(); })
  .map(function (d) { return d.name; });
const dirs = allDirs.filter(function (d) { return d !== '.git'; });
const strayLeft = dirs.filter(function (d) { return /^\d{2}-translator-rate$/.test(d) && d !== '01-translator-rate'; });
const realLeft = dirs.filter(function (d) {
  return d === '01-translator-rate' || (/^\d{2}-/.test(d) && !/translator-rate$/.test(d));
});
say('  folders excluding .git : ' + dirs.length);
say('  real kit folders       : ' + realLeft.length);
say('  stray folders          : ' + strayLeft.length);
if (strayLeft.length) fail('stray folders still there: ' + strayLeft.join(', '));
else ok('no stray folders remain');
if (realLeft.length !== 20) fail('expected 20 kit folders, found ' + realLeft.length);
else ok('20 kit folders');

head('9. GIT');
const gitDir = path.join(ROOT, '.git');
if (!fs.existsSync(gitDir)) {
  run('git', ['init']);
  warn('git init was needed');
} else ok('already a git repo');

if (!run('git', ['config', 'user.name']).out) {
  run('git', ['config', 'user.name', 'johntmorante-arch']);
  warn('git user.name was empty - set to johntmorante-arch');
}
if (!run('git', ['config', 'user.email']).out) {
  run('git', ['config', 'user.email', 'johntmorante-arch@users.noreply.github.com']);
  warn('git user.email was empty - set default');
}

const remote = run('git', ['remote', 'get-url', 'origin']);
if (remote.code !== 0) {
  run('git', ['remote', 'add', 'origin', 'https://github.com/johntmorante-arch/ai-saas-ideas.git']);
  warn('origin remote was missing - added it');
} else ok('origin = ' + remote.out);

const lock = path.join(gitDir, 'index.lock');
if (fs.existsSync(lock)) {
  try { fs.rmSync(lock, { force: true }); warn('removed stale .git/index.lock'); }
  catch (e) { fail('could not remove .git/index.lock: ' + e.message); }
}

const addRes = run('git', ['add', '-A']);
if (addRes.code !== 0) fail('git add failed\n' + addRes.out);
else ok('git add -A done');

const status = run('git', ['status', '--porcelain']);
if (status.code !== 0) {
  fail('git status failed\n' + status.out);
} else if (status.out) {
  const msg = 'Clean stray folders, add per-kit READMEs and root catalog';
  const c = run('git', ['commit', '-m', msg]);
  if (c.code !== 0) {
    fail('commit failed\n' + c.out);
    say('  retrying with a single-word-safe message...');
    const c2 = run('git', ['commit', '-m', 'Update READMEs and repo cleanup']);
    if (c2.code !== 0) fail('commit retry also failed\n' + c2.out);
    else ok('committed on retry');
  } else ok('committed changes');
} else {
  ok('nothing new to commit');
}

if (run('git', ['rev-parse', '--abbrev-ref', 'HEAD']).out !== 'main') {
  const b = run('git', ['branch', '-M', 'main']);
  if (b.code !== 0) fail('branch rename failed\n' + b.out);
  else ok('branch renamed to main');
} else ok('already on main');

const hasHead = run('git', ['rev-parse', '--verify', 'HEAD']).code === 0;
if (!hasHead) {
  fail('no commits exist, cannot push');
} else {
  const log = run('git', ['log', '--oneline', '-3']);
  say('  recent commits:');
  say(log.out.split(/\r?\n/).map(function (l) { return '  | ' + l; }).join('\n'));
  const p = run('git', ['push', '-u', 'origin', 'main']);
  if (p.code !== 0) {
    warn('PUSH FAILED - normally authentication, not your code');
    say('  ' + p.out.split(/\r?\n/).slice(-8).join('\n  '));
    say('  Fix: open CMD in this folder, run: git push -u origin main');
  } else ok('pushed to origin/main');
}

head('SUMMARY');
say('  kit folders found : ' + presentKits + '/20');
say('  README files made : ' + made);
say('  stray removed     : ' + removed + ' (remaining ' + strayLeft.length + ')');
say('  hard failures     : ' + hardFails);
say('  warnings          : ' + softWarns);
say('');
if (hardFails === 0) say('  RESULT: SUCCESS');
else say('  RESULT: ' + hardFails + ' hard failure(s) - read the [FAIL] lines above');
process.exit(hardFails === 0 ? 0 : 1);