#!/usr/bin/env bash
# git-branch-compare-setup.sh
# Creates git-branch-compare.html and git-branch-compare.php in the current
# directory, optionally creates add-all.sh (asks first), then adds the created
# files to .gitignore (creates it, or appends at the bottom).
set -euo pipefail

HTML_FILE="git-branch-compare.html"
PHP_FILE="git-branch-compare.php"
ADD_ALL_FILE="add-all.sh"
CREATED=("$HTML_FILE" "$PHP_FILE")

cat > "$HTML_FILE" <<'HTML_EOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Branch Compare</title>
<style>
:root{
  --bg:#f6f8fa;--panel:#fff;--text:#1f2328;--muted:#656d76;--border:#d0d7de;
  --add-bg:#e6ffec;--add-hl:#abf2bc;--del-bg:#ffebe9;--del-hl:#ffc1ba;
  --empty:#f6f8fa;--hunk:#ddf4ff;--accent:#0969da;
  --mono:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;
}
@media (prefers-color-scheme:dark){:root{
  --bg:#0d1117;--panel:#161b22;--text:#e6edf3;--muted:#8b949e;--border:#30363d;
  --add-bg:#12261e;--add-hl:#1f6f3a;--del-bg:#2d1618;--del-hl:#8e2a30;
  --empty:#0d1117;--hunk:#12233a;--accent:#58a6ff;
}}
*{box-sizing:border-box}
html,body{height:100%;margin:0}
body{background:var(--bg);color:var(--text);font:14px/1.45 system-ui,-apple-system,Segoe UI,sans-serif;display:flex;flex-direction:column}
.bar{display:flex;flex-wrap:wrap;gap:8px;align-items:center;padding:10px 14px;background:var(--panel);border-bottom:1px solid var(--border)}
.bar .sp{flex:1}
select,input,button{font:inherit;color:var(--text);background:var(--panel);border:1px solid var(--border);border-radius:6px;padding:5px 9px}
select{max-width:220px}
button{cursor:pointer}
button:hover:not(:disabled){border-color:var(--accent)}
button:disabled,select:disabled{opacity:.45;cursor:not-allowed}
button.primary{background:var(--accent);border-color:var(--accent);color:#fff}
.seg{display:inline-flex}
.seg button{border-radius:0}
.seg button:first-child{border-radius:6px 0 0 6px}
.seg button:last-child{border-radius:0 6px 6px 0;border-left:0}
.seg button.on,.tabs button.on{background:var(--accent);border-color:var(--accent);color:#fff}
label.chk{display:flex;gap:5px;align-items:center;color:var(--muted)}
.main{flex:1;display:flex;min-height:0}
aside{width:310px;min-width:200px;border-right:1px solid var(--border);background:var(--panel);display:flex;flex-direction:column}
aside input{margin:8px 10px;width:calc(100% - 20px)}
.tabs{display:flex;gap:4px;padding:8px 10px 0;align-items:center}
.tabs .sp{flex:1}
.tabs button{padding:3px 9px;font-size:13px}
.chips{display:flex;gap:4px;padding:0 10px}
.chips button{padding:1px 8px;font:600 11px var(--mono)}
.chips button.off{opacity:.35}
#summary{padding:0 12px 8px;color:var(--muted);font-size:12px}
#list{overflow:auto;flex:1}
#list a{display:flex;gap:8px;align-items:center;padding:5px 12px;color:var(--text);text-decoration:none;font-size:13px;border-top:1px solid transparent}
#list a:hover{background:var(--bg)}
#list .nm{flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;direction:rtl;text-align:left}
#commits{display:none;overflow:auto;flex:1}
#commits a{display:flex;flex-direction:column;padding:6px 12px;color:var(--text);text-decoration:none;border-top:1px solid var(--border);font-size:13px}
#commits a:hover,#commits a.on{background:var(--bg)}
#commits small{color:var(--muted)}
#commits .sha{font:11px var(--mono);color:var(--accent)}
.badge{display:inline-block;width:18px;text-align:center;border-radius:4px;font:600 11px var(--mono);color:#fff;padding:1px 0}
.A{background:#2da44e}.M{background:#bf8700}.D{background:#cf222e}.R{background:#8250df}
.st{font:12px var(--mono);white-space:nowrap}.st .p{color:#2da44e}.st .m{color:#cf222e}
.warnb{color:#bf8700;font:600 12px var(--mono);white-space:nowrap}
#diff{flex:1;overflow:auto;padding:14px}
.msg{color:var(--muted);text-align:center;margin:60px 20px}
.msg.err{color:#cf222e}
details.file{background:var(--panel);border:1px solid var(--border);border-radius:8px;margin-bottom:14px;overflow:hidden}
details.file>summary{cursor:pointer;padding:8px 12px;display:flex;gap:10px;align-items:center;position:sticky;top:-14px;background:var(--panel);z-index:2;border-bottom:1px solid transparent}
details.file[open]>summary{border-bottom-color:var(--border)}
summary .path{font:13px var(--mono);flex:1;word-break:break-all}
.mini{padding:1px 7px;font-size:11px;color:var(--muted)}
a.mini{border:1px solid var(--border);border-radius:6px;text-decoration:none}
table.d{width:100%;border-collapse:collapse;table-layout:fixed;font:12px/1.5 var(--mono)}
table.d td{padding:0 8px;vertical-align:top;white-space:pre-wrap;word-break:break-all}
td.ln{width:50px;text-align:right;color:var(--muted);user-select:none;border-right:1px solid var(--border);padding:0 6px}
table.split td.cd+td.ln{border-left:1px solid var(--border)}
td.add{background:var(--add-bg)}td.del{background:var(--del-bg)}td.empty{background:var(--empty)}
td.ln.add{background:var(--add-bg)}td.ln.del{background:var(--del-bg)}td.ln.empty{background:var(--empty)}
td.add mark{background:var(--add-hl)}td.del mark{background:var(--del-hl)}
td.cd.warn{box-shadow:inset 3px 0 0 #bf8700}
mark{color:inherit;border-radius:2px}
tr.hh td{background:var(--hunk);color:var(--muted);padding:3px 10px}
.bin{padding:14px;color:var(--muted)}
dialog{background:var(--panel);color:var(--text);border:1px solid var(--border);border-radius:10px;width:min(720px,92vw);padding:16px}
dialog::backdrop{background:#0008}
dialog textarea{width:100%;height:260px;font:12px var(--mono);background:var(--bg);color:var(--text);border:1px solid var(--border);border-radius:6px;padding:8px;resize:vertical}
dialog .row{display:flex;gap:8px;margin-top:10px;align-items:center}
kbd{font:12px var(--mono);border:1px solid var(--border);border-radius:4px;padding:0 5px;background:var(--bg)}
@media (max-width:800px){aside{display:none}}
</style>
</head>
<body>

<div class="bar">
  <select id="src" title="What to compare">
    <option value="branch">Branch compare</option>
    <option value="all">Uncommitted (vs HEAD)</option>
    <option value="staged">Staged only</option>
    <option value="unstaged">Unstaged only</option>
  </select>
  <select id="base" title="Base branch"></select>
  <button id="swap" title="Swap sides">⇄</button>
  <select id="head" title="Compare branch"></select>
  <select id="mode" title="Diff type">
    <option value="...">Changes on compare branch (A...B)</option>
    <option value="..">Direct difference (A..B)</option>
  </select>
  <select id="ctx" title="Context lines">
    <option value="3">3 lines context</option>
    <option value="10">10 lines</option>
    <option value="99999">Full file</option>
  </select>
  <label class="chk"><input type="checkbox" id="ws"> ignore whitespace</label>
  <button class="primary" id="go">Compare</button>
  <span class="sp"></span>
  <button id="copyDiff" title="Copy the raw diff">Copy diff</button>
  <button id="dl" title="Download as .diff">Download</button>
  <div class="seg">
    <button id="vSplit">Split</button><button id="vUni">Unified</button>
  </div>
  <button id="paste">Paste diff…</button>
  <button id="helpBtn" title="Keyboard shortcuts">?</button>
</div>

<div class="main">
  <aside>
    <div class="tabs">
      <button id="tFiles" class="on">Files</button>
      <button id="tComm">Commits</button>
      <span class="sp"></span>
      <button id="expand" title="Expand all">+</button>
      <button id="collapse" title="Collapse all">−</button>
    </div>
    <input id="filter" placeholder="Filter files…  ( / )">
    <div class="chips" id="chips">
      <button data-s="A"><span class="badge A">A</span></button>
      <button data-s="M"><span class="badge M">M</span></button>
      <button data-s="D"><span class="badge D">D</span></button>
      <button data-s="R"><span class="badge R">R</span></button>
    </div>
    <div id="summary"></div>
    <div id="list"></div>
    <div id="commits"></div>
  </aside>
  <section id="diff"><div class="msg">Pick two branches and press <b>Compare</b>.</div></section>
</div>

<dialog id="dlg">
  <h3 style="margin-top:0">Paste or load a diff</h3>
  <p style="color:var(--muted);margin-top:0">Run <code>git diff main...my-branch &gt; changes.diff</code> and load it here. Works without the PHP helper.</p>
  <textarea id="raw" placeholder="diff --git a/file b/file …"></textarea>
  <div class="row">
    <input type="file" id="file" accept=".diff,.patch,.txt">
    <span style="flex:1"></span>
    <button id="close">Cancel</button>
    <button class="primary" id="render">Render</button>
  </div>
</dialog>

<dialog id="help">
  <h3 style="margin-top:0">Keyboard shortcuts</h3>
  <p><kbd>j</kbd> / <kbd>k</kbd> next / previous file &nbsp; <kbd>s</kbd> split ⇄ unified &nbsp; <kbd>/</kbd> filter files &nbsp; <kbd>?</kbd> this help</p>
  <p style="color:var(--muted)"><b style="color:#bf8700">⚠</b> marks added lines containing <code>dd()</code>, <code>dump()</code>, <code>var_dump()</code>, <code>print_r()</code>, <code>console.log()</code>, <code>debugger</code>, <code>TODO</code>, <code>FIXME</code> or merge-conflict markers.</p>
  <div class="row"><span style="flex:1"></span><button id="helpClose" class="primary">Close</button></div>
</dialog>

<script>
const API = 'git-branch-compare.php';   // change if you put the PHP file elsewhere
const $ = s => document.querySelector(s);
const esc = s => s.replace(/[&<>"]/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;'}[c]));
const store = {
  get(k, d) { try { const v = localStorage.getItem('gbc.' + k); return v === null ? d : v; } catch { return d; } },
  set(k, v) { try { localStorage.setItem('gbc.' + k, v); } catch {} }
};
// added lines worth a second look before you commit/merge
const DEBUG = /\b(dd|dump|var_dump|print_r|console\.log|ray)\s*\(|\bdebugger\b|\bTODO\b|\bFIXME\b|^(<{7}|={7}|>{7})/;

let files = [], view = store.get('view', 'split'), raw = '', repoRoot = '', last = null;
const hidden = new Set();
let cur = -1;

async function api(params) {
  const r = await fetch(API + '?' + new URLSearchParams(params));
  let j; try { j = await r.json(); } catch { throw new Error('Backend not reachable. Open this page through PHP (e.g. php -S localhost:8080) or use "Paste diff…".'); }
  if (!r.ok || j.error) throw new Error(j.error || r.statusText);
  return j;
}

function msg(html, err) { $('#diff').innerHTML = `<div class="msg${err ? ' err' : ''}">${html}</div>`; }
const ws = () => $('#ws').checked ? 1 : 0;

/* ---------- settings ---------- */
function save() {
  ['src', 'base', 'head', 'mode', 'ctx'].forEach(k => store.set(k, $('#' + k).value));
  store.set('ws', ws());
}
function syncSrc() {
  const b = $('#src').value === 'branch';
  ['base', 'head', 'mode', 'swap'].forEach(i => $('#' + i).disabled = !b);
}

async function init() {
  $('#src').value = store.get('src', 'branch');
  $('#mode').value = store.get('mode', '...');
  $('#ctx').value = store.get('ctx', '3');
  $('#ws').checked = store.get('ws', '0') === '1';
  setView(view); syncSrc();
  try {
    const j = await api({ action: 'branches' });
    repoRoot = j.root || '';
    const opts = j.branches.map(b => `<option>${esc(b)}</option>`).join('');
    $('#base').innerHTML = opts; $('#head').innerHTML = opts;
    const def = ['main', 'master', 'origin/main', 'origin/master', 'develop'].find(b => j.branches.includes(b));
    if (def) $('#base').value = def;
    if (j.current) $('#head').value = j.current;
    const sb = store.get('base', ''), sh = store.get('head', '');
    if (j.branches.includes(sb)) $('#base').value = sb;
    if (j.branches.includes(sh)) $('#head').value = sh;
    document.title = 'Branch Compare – ' + j.repo;
    if (sb) compare();   // restore last session
  } catch (e) { msg(esc(e.message), true); }
}

/* ---------- loading diffs ---------- */
function setLast(fn) { last = fn; }
async function run() {
  if (!last) return;
  msg('Loading diff…');
  try { load((await last()).diff); } catch (e) { msg(esc(e.message), true); }
}

async function compare() {
  const src = $('#src').value, base = $('#base').value, head = $('#head').value;
  save();
  if (src === 'branch') {
    if (!base || !head) return;
    setLast(() => api({ action: 'diff', src, base, head, mode: $('#mode').value, ctx: $('#ctx').value, ws: ws() }));
    loadCommits(base, head);
  } else {
    setLast(() => api({ action: 'diff', src, ctx: $('#ctx').value, ws: ws() }));
    $('#commits').innerHTML = ''; $('#tComm').textContent = 'Commits';
  }
  await run();
}

async function loadCommits(base, head) {
  try {
    const j = await api({ action: 'log', base, head });
    $('#commits').innerHTML =
      `<a href="#" data-all="1" class="on"><b>All changes</b><small>↑${j.ahead} ahead · ↓${j.behind} behind</small></a>` +
      j.commits.map(c => `<a href="#" data-sha="${esc(c.sha)}"><span class="sha">${esc(c.short)}</span><span>${esc(c.subject)}</span><small>${esc(c.author)} · ${esc(c.when)}</small></a>`).join('');
    $('#tComm').textContent = `Commits (${j.commits.length})`;
  } catch { $('#commits').innerHTML = ''; }
}

/* ---------- diff parsing ---------- */
function parseDiff(text) {
  const out = []; let f = null, h = null, o = 0, n = 0;
  for (const line of text.split('\n')) {
    if (line.startsWith('diff --git ')) {
      const m = line.match(/^diff --git a\/(.*) b\/(.*)$/);
      f = { oldPath: m ? m[1] : '', newPath: m ? m[2] : '', status: 'M', hunks: [], add: 0, del: 0, warn: 0, binary: false };
      out.push(f); h = null; continue;
    }
    if (!f) continue;
    const hm = line.match(/^@@ -(\d+)(?:,\d+)? \+(\d+)(?:,\d+)? @@(.*)$/);
    if (hm) { o = +hm[1]; n = +hm[2]; h = { head: line, lines: [] }; f.hunks.push(h); continue; }
    if (!h) {
      if (line.startsWith('new file mode')) f.status = 'A';
      else if (line.startsWith('deleted file mode')) f.status = 'D';
      else if (line.startsWith('rename from ')) { f.status = 'R'; f.oldPath = line.slice(12); }
      else if (line.startsWith('rename to ')) f.newPath = line.slice(10);
      else if (/^(Binary files|GIT binary patch)/.test(line)) f.binary = true;
      continue;
    }
    const c = line[0], t = line.slice(1);
    if (c === '+') { const w = DEBUG.test(t); h.lines.push({ t: '+', text: t, n: n++, w }); f.add++; if (w) f.warn++; }
    else if (c === '-') { h.lines.push({ t: '-', text: t, o: o++ }); f.del++; }
    else if (c === ' ') h.lines.push({ t: ' ', text: t, o: o++, n: n++ });
  }
  return out;
}

function load(text) {
  raw = text; files = parseDiff(text); cur = -1;
  const add = files.reduce((a, f) => a + f.add, 0), del = files.reduce((a, f) => a + f.del, 0);
  const warn = files.reduce((a, f) => a + f.warn, 0);
  $('#summary').innerHTML = `${files.length} files changed, +${add} −${del}` +
    (warn ? ` · <span class="warnb" title="Added lines with debug code, TODO/FIXME or conflict markers">⚠ ${warn}</span>` : '');
  $('#list').innerHTML = files.map((f, i) => `
    <a href="#f${i}" data-i="${i}">
      <span class="badge ${f.status}">${f.status}</span>
      <span class="nm" title="${esc(f.newPath)}">&lrm;${esc(f.newPath)}</span>
      ${f.warn ? `<span class="warnb">⚠${f.warn}</span>` : ''}
      <span class="st"><span class="p">+${f.add}</span> <span class="m">−${f.del}</span></span>
    </a>`).join('');
  renderFiles();
}

/* ---------- rendering ---------- */
function hl(a, b) {
  const m = Math.min(a.length, b.length); let p = 0, s = 0;
  while (p < m && a[p] === b[p]) p++;
  while (s < m - p && a[a.length - 1 - s] === b[b.length - 1 - s]) s++;
  if (p + s === 0) return [esc(a), esc(b)];
  const w = t => esc(t.slice(0, p)) + (t.length - p - s > 0 ? '<mark>' + esc(t.slice(p, t.length - s)) + '</mark>' : '') + esc(t.slice(t.length - s));
  return [w(a), w(b)];
}

function splitRows(lines) {
  const rows = []; let i = 0;
  while (i < lines.length) {
    const l = lines[i];
    if (l.t === ' ') { rows.push({ l, r: l }); i++; continue; }
    const d = [], a = [];
    while (i < lines.length && lines[i].t === '-') d.push(lines[i++]);
    while (i < lines.length && lines[i].t === '+') a.push(lines[i++]);
    for (let k = 0; k < Math.max(d.length, a.length); k++) rows.push({ l: d[k], r: a[k] });
  }
  return rows;
}

function tableFor(f) {
  if (f.binary && !f.hunks.length) return '<div class="bin">Binary file not shown.</div>';
  if (!f.hunks.length) return '<div class="bin">No content changes (mode change or empty file).</div>';
  let h = '';
  if (view === 'split') {
    h = '<table class="d split"><colgroup><col style="width:50px"><col><col style="width:50px"><col></colgroup>';
    for (const hk of f.hunks) {
      h += `<tr class="hh"><td colspan="4">${esc(hk.head)}</td></tr>`;
      for (const { l, r } of splitRows(hk.lines)) {
        let lc = l ? esc(l.text) : '', rc = r ? esc(r.text) : '';
        if (l && r && l.t === '-' && r.t === '+') [lc, rc] = hl(l.text, r.text);
        const lk = l ? (l.t === '-' ? 'del' : '') : 'empty', rk = r ? (r.t === '+' ? 'add' : '') : 'empty';
        const wk = r && r.w ? ' warn' : '';
        h += `<tr><td class="ln ${lk}">${l ? l.o : ''}</td><td class="cd ${lk}">${lc}</td>` +
             `<td class="ln ${rk}">${r ? r.n : ''}</td><td class="cd ${rk}${wk}">${rc}</td></tr>`;
      }
    }
  } else {
    h = '<table class="d"><colgroup><col style="width:50px"><col style="width:50px"><col></colgroup>';
    for (const hk of f.hunks) {
      h += `<tr class="hh"><td colspan="3">${esc(hk.head)}</td></tr>`;
      for (const l of hk.lines) {
        const k = l.t === '+' ? 'add' : l.t === '-' ? 'del' : '';
        h += `<tr><td class="ln ${k}">${l.o ?? ''}</td><td class="ln ${k}">${l.n ?? ''}</td><td class="cd ${k}${l.w ? ' warn' : ''}">${l.t === ' ' ? ' ' : l.t}${esc(l.text)}</td></tr>`;
      }
    }
  }
  return h + '</table>';
}

function editorUrl(path) {
  return 'vscode://file/' + (repoRoot + '/' + path).replace(/\\/g, '/').replace(/^\/+/, '');
}

function renderFiles() {
  if (!files.length) return msg('No differences found.');
  const big = files.length > 25;
  $('#diff').innerHTML = files.map((f, i) => {
    const name = f.status === 'R' ? `${esc(f.oldPath)} → ${esc(f.newPath)}` : esc(f.newPath);
    return `<details class="file" id="f${i}" data-i="${i}" ${big ? '' : 'open'}>
      <summary><span class="badge ${f.status}">${f.status}</span><span class="path">${name}</span>
      ${f.warn ? `<span class="warnb" title="Debug code / TODO / conflict markers in added lines">⚠ ${f.warn}</span>` : ''}
      <button class="mini" data-copy="${esc(f.newPath)}" title="Copy path">copy</button>
      ${f.status !== 'D' && repoRoot ? `<a class="mini" href="${esc(editorUrl(f.newPath))}" title="Open in VS Code">open</a>` : ''}
      <span class="st"><span class="p">+${f.add}</span> <span class="m">−${f.del}</span></span></summary>
      <div class="body"></div></details>`;
  }).join('');
  document.querySelectorAll('details.file').forEach(d => {
    const fill = () => { const b = d.querySelector('.body'); if (d.open && !b.dataset.done) { b.innerHTML = tableFor(files[d.dataset.i]); b.dataset.done = 1; } };
    d.addEventListener('toggle', fill); fill();
  });
  applyFilter();
}

function applyFilter() {
  const q = $('#filter').value.toLowerCase();
  files.forEach((f, i) => {
    const show = !hidden.has(f.status) && f.newPath.toLowerCase().includes(q);
    const a = document.querySelector(`#list a[data-i="${i}"]`), d = document.getElementById('f' + i);
    if (a) a.style.display = show ? '' : 'none';
    if (d) d.style.display = show ? '' : 'none';
  });
}

function step(dir) {
  const vis = files.map((_, i) => i).filter(i => { const d = document.getElementById('f' + i); return d && d.style.display !== 'none'; });
  if (!vis.length) return;
  const p = vis.indexOf(cur);
  const n = vis[Math.max(0, Math.min(vis.length - 1, p < 0 ? (dir > 0 ? 0 : vis.length - 1) : p + dir))];
  cur = n; const d = document.getElementById('f' + n); d.open = true; d.scrollIntoView({ block: 'start' });
}

async function copy(text, btn) {
  try {
    await navigator.clipboard.writeText(text);
    const o = btn.textContent; btn.textContent = '✓'; setTimeout(() => btn.textContent = o, 900);
  } catch {}
}

function setView(v) {
  view = v; store.set('view', v);
  $('#vSplit').classList.toggle('on', v === 'split'); $('#vUni').classList.toggle('on', v === 'uni');
  if (files.length) renderFiles();
}

function showTab(t) {
  const f = t === 'files';
  $('#tFiles').classList.toggle('on', f); $('#tComm').classList.toggle('on', !f);
  $('#list').style.display = f ? '' : 'none';
  $('#commits').style.display = f ? 'none' : 'block';
}

/* ---------- events ---------- */
$('#go').onclick = compare;
$('#src').onchange = () => { syncSrc(); compare(); };
$('#swap').onclick = () => { const a = $('#base').value; $('#base').value = $('#head').value; $('#head').value = a; };
['ctx', 'ws'].forEach(id => $('#' + id).onchange = () => { save(); run(); });
$('#vSplit').onclick = () => setView('split');
$('#vUni').onclick = () => setView('uni');
$('#filter').oninput = applyFilter;
$('#chips').onclick = e => {
  const b = e.target.closest('button'); if (!b) return;
  const s = b.dataset.s; hidden.has(s) ? hidden.delete(s) : hidden.add(s);
  b.classList.toggle('off', hidden.has(s)); applyFilter();
};
$('#tFiles').onclick = () => showTab('files');
$('#tComm').onclick = () => showTab('commits');
$('#expand').onclick = () => document.querySelectorAll('details.file').forEach(d => d.open = true);
$('#collapse').onclick = () => document.querySelectorAll('details.file').forEach(d => d.open = false);
$('#list').onclick = e => {
  const a = e.target.closest('a'); if (!a) return; e.preventDefault();
  cur = +a.dataset.i; const d = document.getElementById('f' + a.dataset.i); d.open = true; d.scrollIntoView({ block: 'start' });
};
$('#commits').onclick = e => {
  const a = e.target.closest('a'); if (!a) return; e.preventDefault();
  if (a.dataset.all) return compare();
  document.querySelectorAll('#commits a').forEach(x => x.classList.toggle('on', x === a));
  const sha = a.dataset.sha;
  setLast(() => api({ action: 'commit', sha, ctx: $('#ctx').value, ws: ws() }));
  showTab('files'); run();
};
$('#diff').addEventListener('click', e => {
  const b = e.target.closest('[data-copy]');
  if (b) { e.preventDefault(); copy(b.dataset.copy, b); }
});
$('#copyDiff').onclick = e => raw && copy(raw, e.currentTarget);
$('#dl').onclick = () => {
  if (!raw) return;
  const a = document.createElement('a');
  a.href = URL.createObjectURL(new Blob([raw], { type: 'text/plain' }));
  a.download = 'changes.diff'; a.click(); URL.revokeObjectURL(a.href);
};
$('#paste').onclick = () => $('#dlg').showModal();
$('#close').onclick = () => $('#dlg').close();
$('#render').onclick = () => { last = null; load($('#raw').value); $('#dlg').close(); };
$('#file').onchange = async e => { const f = e.target.files[0]; if (f) $('#raw').value = await f.text(); };
$('#helpBtn').onclick = () => $('#help').showModal();
$('#helpClose').onclick = () => $('#help').close();
document.addEventListener('keydown', e => {
  if (/INPUT|TEXTAREA|SELECT/.test(e.target.tagName) || e.metaKey || e.ctrlKey || e.altKey) return;
  if (e.key === 'j') step(1);
  else if (e.key === 'k') step(-1);
  else if (e.key === 's') setView(view === 'split' ? 'uni' : 'split');
  else if (e.key === '/') { e.preventDefault(); $('#filter').focus(); }
  else if (e.key === '?') $('#help').showModal();
});

init();
</script>
</body>
</html>
HTML_EOF

cat > "$PHP_FILE" <<'PHP_EOF'
<?php
/**
 * git-branch-compare.php - tiny read-only git helper for git-branch-compare.html
 * DEV TOOL ONLY: delete both files before deploying to production.
 *
 * Actions: branches | diff (branch / all / staged / unstaged) | log | commit
 */
header('Content-Type: application/json');

// Only allow requests from your own machine. Set true ONLY if you know what you're doing.
const ALLOW_REMOTE = false;

if (!ALLOW_REMOTE && !in_array($_SERVER['REMOTE_ADDR'] ?? '', ['127.0.0.1', '::1'], true)) {
    http_response_code(403);
    echo json_encode(['error' => 'Local access only']);
    exit;
}

function repoRoot(): ?string {
    $d = __DIR__;
    while (!file_exists($d . '/.git')) {
        $p = dirname($d);
        if ($p === $d) return null;
        $d = $p;
    }
    return $d;
}

function git(string $root, array $args): array {
    $p = proc_open(array_merge(['git', '-C', $root], $args), [1 => ['pipe', 'w'], 2 => ['pipe', 'w']], $pipes);
    if (!is_resource($p)) return [1, '', 'Cannot run git'];
    $out = stream_get_contents($pipes[1]);
    $err = stream_get_contents($pipes[2]);
    fclose($pipes[1]); fclose($pipes[2]);
    return [proc_close($p), $out, $err];
}

function okRef($r): bool {
    return is_string($r) && $r !== '' && $r[0] !== '-' && strpos($r, '..') === false
        && preg_match('#^[A-Za-z0-9._/@^~+-]+$#', $r);
}

function fail(string $msg, int $code = 400): void {
    http_response_code($code);
    echo json_encode(['error' => $msg]);
    exit;
}

/** Shared diff flags: no color/ext-diff, rename detection, context, whitespace. */
function diffFlags(): array {
    $ctx = max(0, min(99999, (int)($_GET['ctx'] ?? 3)));
    $flags = ['--no-color', '--no-ext-diff', '-M', '-U' . $ctx];
    if (($_GET['ws'] ?? '') === '1') $flags[] = '-w';
    return $flags;
}

$root = repoRoot();
if (!$root) fail('No .git folder found above ' . __DIR__, 500);

$action = $_GET['action'] ?? '';

/* ---- list branches ---- */
if ($action === 'branches') {
    [, $out] = git($root, ['for-each-ref', '--format=%(refname:short)', 'refs/heads', 'refs/remotes']);
    $branches = array_values(array_filter(array_map('trim', explode("\n", $out)),
        fn($b) => $b !== '' && !preg_match('#/HEAD$#', $b) && $b !== 'origin'));
    [, $cur] = git($root, ['rev-parse', '--abbrev-ref', 'HEAD']);
    echo json_encode([
        'branches' => $branches,
        'current'  => trim($cur),
        'repo'     => basename($root),
        'root'     => $root,
    ]);
    exit;
}

/* ---- diff: branch vs branch, or uncommitted changes ---- */
if ($action === 'diff') {
    $src = $_GET['src'] ?? 'branch';
    $args = array_merge(['diff'], diffFlags());

    if ($src === 'all')           { $args[] = 'HEAD'; }      // staged + unstaged vs HEAD
    elseif ($src === 'staged')    { $args[] = '--cached'; }
    elseif ($src === 'unstaged')  { /* plain git diff */ }
    elseif ($src === 'branch') {
        $base = $_GET['base'] ?? '';
        $head = $_GET['head'] ?? '';
        if (!okRef($base) || !okRef($head)) fail('Invalid branch name');
        $dots = ($_GET['mode'] ?? '...') === '..' ? '..' : '...';
        $args[] = $base . $dots . $head;
    } else {
        fail('Unknown diff source');
    }
    $args[] = '--';

    [$code, $out, $err] = git($root, $args);
    if ($code !== 0) fail(trim($err) ?: 'git diff failed', 500);
    echo json_encode(['diff' => $out]);
    exit;
}

/* ---- commits on head that are not on base, plus ahead/behind counts ---- */
if ($action === 'log') {
    $base = $_GET['base'] ?? '';
    $head = $_GET['head'] ?? '';
    if (!okRef($base) || !okRef($head)) fail('Invalid branch name');

    [$code, $out, $err] = git($root, [
        'log', '--no-color', '-n', '300',
        '--format=%H%x1f%h%x1f%an%x1f%ar%x1f%s',
        $head, '^' . $base, '--',
    ]);
    if ($code !== 0) fail(trim($err) ?: 'git log failed', 500);

    $commits = [];
    foreach (explode("\n", trim($out)) as $line) {
        if ($line === '') continue;
        [$sha, $short, $author, $when, $subject] = array_pad(explode("\x1f", $line), 5, '');
        $commits[] = compact('sha', 'short', 'author', 'when', 'subject');
    }

    [$c2, $cnt] = git($root, ['rev-list', '--left-right', '--count', $base . '...' . $head, '--']);
    $behind = $ahead = 0;
    if ($c2 === 0) [$behind, $ahead] = array_map('intval', preg_split('/\s+/', trim($cnt)) + [0, 0]);

    echo json_encode(['commits' => $commits, 'ahead' => $ahead, 'behind' => $behind]);
    exit;
}

/* ---- diff of a single commit ---- */
if ($action === 'commit') {
    $sha = $_GET['sha'] ?? '';
    if (!preg_match('/^[0-9a-fA-F]{4,64}$/', $sha)) fail('Invalid commit');
    $args = array_merge(['show', '-m', '--first-parent', '--format='], diffFlags(), [$sha, '--']);
    [$code, $out, $err] = git($root, $args);
    if ($code !== 0) fail(trim($err) ?: 'git show failed', 500);
    echo json_encode(['diff' => $out]);
    exit;
}

fail('Unknown action');
PHP_EOF

# ------------------------------------------------------------------
# Optional: add-all.sh
# ------------------------------------------------------------------
want_add_all="n"
if [ -e /dev/tty ] && [ -r /dev/tty ]; then
  read -r -p "Do you want to add $ADD_ALL_FILE? [y/N] " want_add_all < /dev/tty || want_add_all="n"
fi

case "$want_add_all" in
  y|Y|yes|YES)
    cat > "$ADD_ALL_FILE" <<'ADDALL_EOF'
#!/usr/bin/env bash
# add-all.sh
# Scans the repo for changed files (shown in red), lets you pick a commit type
# (feat / chore / fix) or type your own message, then stages and commits the
# files ONE BY ONE:
#
#   <type>: modified file <filename>
#   <type>: added file <filename>        (new / untracked files)
#   <type>: deleted file <filename>
#   <type>: renamed file <old> -> <new>
#
# Or, with the "manual" choice, the message is whatever you type, e.g.
#   chore: added something explanation
#
# Usage: bash add-all.sh [-t feat|chore|fix|ask|manual] [-y] [-n]
#   -t TYPE  preselect the type; "ask" = choose for every file,
#            "manual" = type your own message for every file
#   -y       don't ask for confirmation
#   -n       dry run: list what would be committed, change nothing
#   -h       help
set -uo pipefail

usage() { sed -n '2,/^set -/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; }

ASSUME_YES=0
DRY_RUN=0
TYPE=""
while getopts "t:ynh" opt; do
  case "$opt" in
    t) case "$OPTARG" in feat|chore|fix|ask|manual) TYPE="$OPTARG" ;; *) echo "Invalid type: $OPTARG (use feat, chore, fix, ask or manual)" >&2; exit 1 ;; esac ;;
    y) ASSUME_YES=1 ;;
    n) DRY_RUN=1 ;;
    h) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done

if [ -t 1 ]; then
  RED=$'\033[31m'; GRN=$'\033[32m'; CYN=$'\033[36m'; DIM=$'\033[2m'; RST=$'\033[0m'
else
  RED=""; GRN=""; CYN=""; DIM=""; RST=""
fi

ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "Not inside a git repository." >&2; exit 1; }
cd "$ROOT" || exit 1

# ---------------------------------------------------------------- scan
LABELS=(); PATHS=(); OLDS=(); DESCS=()
skipped=0

while IFS= read -r -d '' entry; do
  xy="${entry:0:2}"
  path="${entry:3}"
  old=""

  # renames/copies carry the original path as the next NUL-separated entry
  if [[ "$xy" == *R* || "$xy" == *C* ]]; then
    IFS= read -r -d '' old
  fi

  case "$xy" in
    DD|AU|UD|UA|DU|AA|UU)
      echo "${DIM}skipping unresolved merge conflict: $path${RST}" >&2
      skipped=$((skipped + 1)); continue ;;
  esac

  if   [[ "$xy" == "??" ]];                then label="added";    desc="added file $path"
  elif [[ "$xy" == *D* ]];                 then label="deleted";  desc="deleted file $path"
  elif [[ "$xy" == *R* ]];                 then label="renamed";  desc="renamed file $old -> $path"
  elif [[ "$xy" == *A* || "$xy" == *C* ]]; then label="added";    desc="added file $path"
  else                                          label="modified"; desc="modified file $path"
  fi

  LABELS+=("$label"); PATHS+=("$path"); OLDS+=("$old"); DESCS+=("$desc")
done < <(git status --porcelain -z --untracked-files=all)

total=${#PATHS[@]}
if [ "$total" -eq 0 ]; then
  echo "Nothing to commit, working tree clean."
  exit 0
fi

echo "Changed files ($total):"
for i in "${!PATHS[@]}"; do
  if [ -n "${OLDS[$i]}" ]; then shown="${OLDS[$i]} -> ${PATHS[$i]}"; else shown="${PATHS[$i]}"; fi
  printf '%s  %-9s %s%s\n' "$RED" "${LABELS[$i]}" "$shown" "$RST"
done
echo

if [ "$DRY_RUN" -eq 1 ]; then
  echo "Dry run: nothing was staged or committed."
  exit 0
fi

# ---------------------------------------------------------------- type selection
# pick MODE PROMPT -> sets CHOSEN.
#   MODE all : feat / chore / fix / ask / manual
#   MODE file: feat / chore / fix / manual / skip
CHOSEN=""
pick() {
  local mode="$1" prompt="$2" ans
  while true; do
    read -r -p "$prompt" ans || { echo; echo "Cancelled."; exit 1; }
    case "$(printf '%s' "$ans" | tr '[:upper:]' '[:lower:]')" in
      1|feat|feat:)   CHOSEN="feat";  return 0 ;;
      2|chore|chore:) CHOSEN="chore"; return 0 ;;
      3|fix|fix:)     CHOSEN="fix";   return 0 ;;
      4|a|ask)        [ "$mode" = all ] && { CHOSEN="ask"; return 0; } ;;
      5|m|manual)     CHOSEN="manual"; return 0 ;;
      s|skip)         [ "$mode" = file ] && { CHOSEN="skip"; return 0; } ;;
    esac
    echo "  Please choose a valid option."
  done
}

if [ -z "$TYPE" ]; then
  echo "Commit type:"
  echo "  ${CYN}1)${RST} feat:   a new feature"
  echo "  ${CYN}2)${RST} chore:  maintenance, config, tooling"
  echo "  ${CYN}3)${RST} fix:    a bug fix"
  echo "  ${CYN}4)${RST} ask for each file"
  echo "  ${CYN}5)${RST} manual: type my own commit message for each file"
  pick all "Select [1-5]: "
  TYPE="$CHOSEN"
  echo
fi

if [ "$ASSUME_YES" -ne 1 ]; then
  case "$TYPE" in
    ask)    what="with a type you pick per file" ;;
    manual) what="with a message you type per file" ;;
    *)      what="as \"$TYPE:\"" ;;
  esac
  read -r -p "Stage and commit $total file(s) one by one $what? [y/N] " ans
  case "$ans" in y|Y|yes|YES) ;; *) echo "Cancelled."; exit 0 ;; esac
  echo
fi

# ---------------------------------------------------------------- add + commit one by one
ok=0; failed=0; declined=0
for i in "${!PATHS[@]}"; do
  n=$((i + 1))
  paths=("${PATHS[$i]}")
  [ -n "${OLDS[$i]}" ] && paths+=("${OLDS[$i]}")

  ftype="$TYPE"
  if [ "$TYPE" = ask ]; then
    echo "${RED}[$n/$total] ${DESCS[$i]}${RST}"
    pick file "  type  1) feat  2) chore  3) fix  m) manual message  s) skip : "
    ftype="$CHOSEN"
    if [ "$ftype" = skip ]; then
      echo "  ${DIM}skipped${RST}"; declined=$((declined + 1)); continue
    fi
  elif [ "$TYPE" = manual ]; then
    echo "${RED}[$n/$total] ${DESCS[$i]}${RST}"
  fi

  if [ "$ftype" = manual ]; then
    read -r -p "  message (e.g. \"chore: added something explanation\", empty = skip): " custom \
      || { echo; echo "Cancelled."; exit 1; }
    if [ -z "${custom//[[:space:]]/}" ]; then
      echo "  ${DIM}skipped${RST}"; declined=$((declined + 1)); continue
    fi
    msg="$custom"
  else
    msg="$ftype: ${DESCS[$i]}"
  fi

  printf '[%d/%d] %s ... ' "$n" "$total" "$msg"
  # for a rename the old path is already staged (git mv), so only add the new one
  if git add -A -- "${PATHS[$i]}" >/dev/null 2>&1 \
     && git commit -q -m "$msg" -- "${paths[@]}" >/dev/null 2>&1; then
    echo "${GRN}done${RST}"
    ok=$((ok + 1))
  else
    echo "${RED}failed${RST}"
    failed=$((failed + 1))
  fi
done

echo
echo "Committed: $ok   Failed: $failed   Skipped by you: $declined   Skipped (conflicts): $skipped"
[ "$failed" -eq 0 ]
ADDALL_EOF
    chmod +x "$ADD_ALL_FILE"
    CREATED+=("$ADD_ALL_FILE")
    ;;
  *)
    echo "Skipping $ADD_ALL_FILE"
    ;;
esac

# ------------------------------------------------------------------
# .gitignore
# ------------------------------------------------------------------
touch .gitignore
if [ -s .gitignore ] && [ -n "$(tail -c1 .gitignore)" ]; then
  printf '\n' >> .gitignore
fi
for f in "${CREATED[@]}"; do
  if grep -qxF "$f" .gitignore; then
    echo ".gitignore already contains $f (skipped)"
  else
    printf '%s\n' "$f" >> .gitignore
    echo "Added $f to .gitignore"
  fi
done

echo
echo "Created: ${CREATED[*]}"
echo "Run it with:  php -S localhost:8080   then open http://localhost:8080/$HTML_FILE"