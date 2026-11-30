// Renders a .dc.html board to static HTML for a given state, for visual checks only.
const fs = require('fs');
const [,, file, outFile, stateJson, blobDir, propsJson] = process.argv;
const PROPS = propsJson ? JSON.parse(propsJson) : {};
global.DCLogic = class { constructor(p) { this.props = p; } setState(o) { Object.assign(this.state, o); } };
global.document = { getElementById: () => null };
global.setTimeout = () => 0; global.setInterval = () => 0;
const src = fs.readFileSync(file, 'utf8');
const m = src.match(/<script type="text\/x-dc"[^>]*>([\s\S]*?)<\/script>/);
const C = eval('(' + m[1] + ')');
const c = new C(PROPS);
if (stateJson) Object.assign(c.state, JSON.parse(stateJson));
const vals = c.renderVals();
const helmet = (src.match(/<helmet>([\s\S]*?)<\/helmet>/) || [, ''])[1];
let body = src.match(/<\/helmet>([\s\S]*?)<\/x-dc>/)[1];
const get = (scope, path) => path.split('.').reduce((o, k) => (o == null ? undefined : o[k]), scope);
function findClose(s, tag, from) {
  const re = new RegExp(`<${tag}[\\s>]|</${tag}>`, 'g'); re.lastIndex = from; let depth = 1, mm;
  while ((mm = re.exec(s))) { if (mm[0].startsWith('</')) { if (--depth === 0) return mm.index; } else depth++; }
  return -1;
}
function render(s, scope) {
  let out = '', i = 0;
  const re = /<sc-(if|for)\b([^>]*)>/g; let mm;
  while ((mm = re.exec(s))) {
    out += fill(s.slice(i, mm.index), scope);
    const tag = 'sc-' + mm[1], start = mm.index + mm[0].length, close = findClose(s, tag, start);
    const inner = s.slice(start, close);
    const attr = (n) => { const a = mm[2].match(new RegExp(n + '="\\{\\{\\s*([\\w.$]+)\\s*\\}\\}"')); return a && a[1]; };
    if (mm[1] === 'if') { if (get(scope, attr('value'))) out += render(inner, scope); }
    else { const list = get(scope, attr('list')) || []; const as = mm[2].match(/as="(\w+)"/)[1]; for (const it of list) out += render(inner, Object.assign(Object.create(scope), { [as]: it })); }
    i = close + tag.length + 3; re.lastIndex = i;
  }
  return out + fill(s.slice(i), scope);
}
function fill(s, scope) {
  return s.replace(/\{\{\s*([\w.$]+)\s*\}\}/g, (_, k) => { const v = get(scope, k); return typeof v === 'function' || v == null ? '' : String(v); })
          .replace(/\son[A-Z]\w*="[^"]*"/g, '');
}
let html = render(body, vals).replace(/\/_blob\/(\w+)/g, (_, id) => blobDir + '/' + id);
const headPart = src.split('<body>')[0];
const path = require('path');
const linked = [...headPart.matchAll(/<link rel="stylesheet" href="([^"]+)">/g)].map((m) => '<style>' + fs.readFileSync(path.join(path.dirname(file), m[1]), 'utf8') + '</style>').join('');
fs.writeFileSync(outFile, `<!doctype html><html><head><meta charset="utf-8">${linked}${helmet}</head><body>${html}</body></html>`);
console.log('wrote', outFile);
