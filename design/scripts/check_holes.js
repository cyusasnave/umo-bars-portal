const fs = require('fs');
global.DCLogic = class { constructor(p) { this.props = p; } setState(o) { Object.assign(this.state, o); } };
global.document = { getElementById: () => null };
let bad = 0;
for (const f of fs.readdirSync('.').filter((x) => x.endsWith('.dc.html'))) {
  const s = fs.readFileSync(f, 'utf8');
  const m = s.match(/<script type="text\/x-dc"[^>]*>([\s\S]*?)<\/script>/);
  if (!m) continue;
  let C; try { C = eval('(' + m[1] + ')'); } catch (e) { console.log(f, 'SCRIPT ERROR', e.message); bad++; continue; }
  const c = new C({}); let v;
  try { v = c.renderVals(); } catch (e) { console.log(f, 'RENDER ERROR', e.message); bad++; continue; }
  const markup = s.slice(0, m.index);
  const holes = new Set([...markup.matchAll(/\{\{\s*([A-Za-z_$][\w$]*)\s*\}\}/g)].map((x) => x[1]));
  const loopVars = new Set([...markup.matchAll(/as="(\w+)"/g)].map((x) => x[1]));
  const missing = [...holes].filter((h) => !(h in v) && !loopVars.has(h) && h !== 'true' && h !== 'false');
  const single = [...markup.matchAll(/value="\{ \w+ \}"/g)].length;
  if (missing.length || single) { console.log(f, 'missing:', missing.join(', '), single ? 'SINGLE-BRACE ' + single : ''); bad++; }
}
console.log(bad ? 'problems: ' + bad : 'all boards ok');
process.exit(0);
