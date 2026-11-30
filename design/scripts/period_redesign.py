import re, sys

p = sys.argv[1]
s = open(p).read()

def rep(a, b, n=1):
    global s
    assert s.count(a) == n, (a[:80], s.count(a))
    s = s.replace(a, b)

# --- CSS
css_anchor = '.shead{height:52px;'
css = '''.ptiles{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px}
.ptile{position:relative;min-height:60px;border:0;border-radius:14px;background:#F1F5F9;padding:10px 14px;display:flex;flex-direction:column;justify-content:center;align-items:flex-start;gap:2px;text-align:left;color:#0F172A;transition:transform 120ms cubic-bezier(0.2,0.8,0.2,1),background-color 150ms ease;-webkit-tap-highlight-color:transparent}
.ptile:active{transform:scale(0.97)}
.ptl{font-size:16px;line-height:21px;font-weight:600}
.pts{font-size:13px;line-height:18px;color:#475569}
.ptk{position:absolute;top:10px;right:10px;font-size:20px;color:#2563EB;opacity:0}
.ptile.on{background:#EFF6FF;box-shadow:inset 0 0 0 1.5px #2563EB}
.ptile.on .ptl,.ptile.on .pts{color:#1D4ED8}
.ptile.on .ptk{opacity:1}
.rcard{border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1px #E9ECF1;overflow:hidden}
.rcard.on{box-shadow:inset 0 0 0 1.5px #2563EB}
.rrow{width:100%;min-height:52px;border:0;background:transparent;padding:0 12px 0 16px;display:flex;align-items:center;gap:12px;font-size:17px;line-height:22px;color:#0F172A;text-align:left}
.dpill{height:34px;border-radius:8px;background:#F1F5F9;padding:0 11px;display:flex;align-items:center;font-size:17px;color:#0F172A}
.dpill.on{color:#2563EB}
.wheel{position:relative;height:180px;display:flex;padding:0 12px;border-top:1px solid #E9ECF1;overflow:hidden}
.wband{position:absolute;left:12px;right:12px;top:72px;height:36px;border-radius:8px;background:#F1F5F9}
.wcol{position:relative;display:flex;flex-direction:column}
.wcell{height:36px;border:0;background:transparent;padding:0 8px;line-height:36px;white-space:nowrap;font-variant-numeric:tabular-nums;transition:font-size 120ms ease,color 120ms ease}
'''
rep(css_anchor, css + css_anchor)

# --- markup: replace period + range sheets
i = s.index('  <sc-if value="{{ isPeriod }}"')
j = s.index('  <sc-if value="{{ isBreakdown }}"')
wheel = '''<div class="wheel" role="group" aria-label="{{ wheelAria }}">
              <div class="wband" aria-hidden="true"></div>
              <div class="wcol" style="width: 64px; align-items: flex-end"><sc-for list="{{ wheelDays }}" as="w" hint-placeholder-count="5"><button type="button" onClick="{{ w.pick }}" aria-hidden="{{ w.hide }}" class="wcell" style="font-size: {{ w.fs }}; color: {{ w.fg }}; transform: {{ w.tf }}">{{ w.t }}</button></sc-for></div>
              <div class="wcol" style="flex: 1; min-width: 0; align-items: flex-start; padding-left: 8px"><sc-for list="{{ wheelMonths }}" as="w" hint-placeholder-count="5"><button type="button" onClick="{{ w.pick }}" aria-hidden="{{ w.hide }}" class="wcell" style="font-size: {{ w.fs }}; color: {{ w.fg }}; transform: {{ w.tf }}">{{ w.t }}</button></sc-for></div>
              <div class="wcol" style="width: 84px; align-items: flex-start"><sc-for list="{{ wheelYears }}" as="w" hint-placeholder-count="5"><button type="button" onClick="{{ w.pick }}" aria-hidden="{{ w.hide }}" class="wcell" style="font-size: {{ w.fs }}; color: {{ w.fg }}; transform: {{ w.tf }}">{{ w.t }}</button></sc-for></div>
            </div>'''
markup = '''  <sc-if value="{{ isPeriod }}" hint-placeholder-val="{{ false }}">
    <div role="dialog" aria-label="Period" class="sheet a-sheet">
      <div class="grab"><span></span></div>
      <div class="shead"><span class="stitle">Period</span><button type="button" class="xbtn" aria-label="Close" onClick="{{ closeSheet }}"><span><span class="ms" aria-hidden="true" style="font-size: 20px">close</span></span></button></div>
      <div class="scroll" style="flex: 0 1 auto; min-height: 0; overflow-y: auto; padding: 4px 16px {{ periodPadB }} 16px; display: flex; flex-direction: column; gap: 24px">
        <div role="radiogroup" aria-label="Quick periods" class="ptiles">
          <sc-for list="{{ presets }}" as="p" hint-placeholder-count="8">
            <button type="button" role="radio" aria-checked="{{ p.checked }}" onClick="{{ p.pick }}" class="{{ p.cls }}"><span class="ptl">{{ p.label }}</span><span class="pts tnum">{{ p.span }}</span><span class="ms fill ptk" aria-hidden="true">check_circle</span></button>
          </sc-for>
        </div>
        <section aria-label="Custom range" style="display: flex; flex-direction: column; gap: 8px">
          <div class="sech caps" style="padding: 0 4px"><span>Custom range</span></div>
          <div class="{{ rangeCardCls }}">
            <button type="button" onClick="{{ editFrom }}" aria-expanded="{{ fromOpen }}" aria-label="{{ fromAria }}" class="rrow"><span style="flex: 1">From</span><span class="{{ fromPillCls }}">{{ fromText }}</span></button>
            <sc-if value="{{ fromOpenB }}" hint-placeholder-val="{{ false }}">
            ''' + wheel + '''
            </sc-if>
            <button type="button" onClick="{{ editTo }}" aria-expanded="{{ toOpen }}" aria-label="{{ toAria }}" class="rrow" style="border-top: 1px solid #E9ECF1"><span style="flex: 1">To</span><span class="{{ toPillCls }}">{{ toText }}</span></button>
            <sc-if value="{{ toOpenB }}" hint-placeholder-val="{{ false }}">
            ''' + wheel + '''
            </sc-if>
          </div>
        </section>
      </div>
      <sc-if value="{{ showApply }}" hint-placeholder-val="{{ false }}">
        <div style="padding: 12px 16px 34px 16px; flex-shrink: 0">
          <button type="button" onClick="{{ applyRange }}" class="tnum" style="width: 100%; height: 56px; border: 0; border-radius: 16px; background: #2563EB; color: #FFFFFF; font-size: 17px; font-weight: 600">{{ rangeCta }}</button>
        </div>
      </sc-if>
    </div>
  </sc-if>

'''
s = s[:i] + markup + s[j:]

# --- constructor
rep("    const sheet = props.openSheet && props.openSheet !== 'none' ? props.openSheet : null;",
    "    let sheet = props.openSheet && props.openSheet !== 'none' ? props.openSheet : null;\n"
    "    const period = v === 'range' ? 'last7' : 'today';\n"
    "    let range = { ...this.presetRange(period), rEdit: null, rDirty: false };\n"
    "    if (sheet === 'range') { sheet = 'period'; range = { rFrom: { y: 2026, m: 11, d: 3 }, rTo: { y: 2026, m: 11, d: 9 }, rEdit: 'from', rDirty: true }; }")
rep("      sheet, period: v === 'range' ? 'last7' : 'today', biz: 'khl', lang: 'en',",
    "      sheet, period, biz: 'khl', lang: 'en',")
rep("      month: 10, rStart: sheet === 'range' ? 1103 : null, rEnd: sheet === 'range' ? 1109 : null, custom: null,",
    "      custom: null, ...range,")

# --- presets map
rep("      return { label: p[1], span: p[2], checked: on ? 'true' : 'false', checkOpacity: on ? '1' : '0', weight: on ? '600' : '400', sep: i === 0 ? '0' : '1px solid #E9ECF1', pick: () => this.pickPeriod(p[0]) };",
    "      return { label: p[1], span: p[2], checked: on ? 'true' : 'false', cls: on ? 'ptile on' : 'ptile', pick: () => this.pickPeriod(p[0]) };")

# --- wheel computation replaces the old month grid
a = s.index('    const months = [')
b = s.index('    const rangeLabel = ')
b = s.index('\n', b) + 1
wheel_js = '''    const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    const MON3 = MONTHS.map((x) => x.slice(0, 3));
    const MAXK = 20261128;
    const fmtPill = (o) => o.d + ' ' + MON3[o.m - 1] + ' ' + o.y;
    const fmtShort = (o) => o.d + '/' + o.m + (o.y !== 2026 ? '/' + o.y : '');
    const field = s.rEdit === 'to' ? 'rTo' : 'rFrom';
    const cur = s[field];
    const look = (off) => off === 0 ? ['21px', '#0F172A', 'none'] : Math.abs(off) === 1 ? ['19px', '#64748B', 'scaleY(0.9)'] : ['17px', '#94A3B8', 'scaleY(0.78)'];
    const cell = (t, off, future, pick) => { const l = look(off); return { t, fs: l[0], fg: future && off !== 0 ? '#CBD5E1' : l[1], tf: l[2], hide: off === 0 ? 'false' : 'true', pick }; };
    const offs = [-2, -1, 0, 1, 2];
    const dimC = this.dim(cur.y, cur.m);
    const wheelDays = offs.map((o) => { const d = ((cur.d - 1 + o) % dimC + dimC) % dimC + 1; return cell(String(d), o, this.ymd({ y: cur.y, m: cur.m, d }) > MAXK, () => this.setDate(field, { d })); });
    const wheelMonths = offs.map((o) => { const m = ((cur.m - 1 + o) % 12 + 12) % 12 + 1; return cell(MONTHS[m - 1], o, cur.y * 100 + m > 202611, () => this.setDate(field, { m })); });
    const wheelYears = offs.map((o) => { const y = cur.y + o; return y < 2024 ? { t: '', fs: '17px', fg: 'transparent', tf: 'none', hide: 'true', pick: () => {} } : cell(String(y), o, y > 2026, () => this.setDate(field, { y })); });
    const f = s.rFrom, t = s.rTo;
    const nDays = Math.round((new Date(t.y, t.m - 1, t.d) - new Date(f.y, f.m - 1, f.d)) / 86400000) + 1;
    const rangeLabel = this.ymd(f) === this.ymd(t) ? fmtShort(f) : fmtShort(f) + ' – ' + fmtShort(t);
'''
s = s[:a] + wheel_js + s[b:]

# --- return values
rep("isPeriod: s.sheet === 'period', isRange: s.sheet === 'range', ", "isPeriod: s.sheet === 'period', ")
rep("      bd, presets, customWeight: s.period === 'custom' ? '600' : '400', customSpan: s.period === 'custom' && s.custom ? s.custom.label : 'Pick dates',\n",
    "      bd, presets,\n"
    "      periodPadB: s.rDirty ? '8px' : '34px', showApply: s.rDirty, rangeCardCls: s.period === 'custom' && !s.rDirty ? 'rcard on' : 'rcard',\n"
    "      fromText: fmtPill(f), toText: fmtPill(t), fromOpenB: s.rEdit === 'from', toOpenB: s.rEdit === 'to', fromOpen: s.rEdit === 'from' ? 'true' : 'false', toOpen: s.rEdit === 'to' ? 'true' : 'false',\n"
    "      fromPillCls: s.rEdit === 'from' ? 'dpill tnum on' : 'dpill tnum', toPillCls: s.rEdit === 'to' ? 'dpill tnum on' : 'dpill tnum',\n"
    "      fromAria: 'From, ' + fmtPill(f), toAria: 'To, ' + fmtPill(t), wheelAria: (s.rEdit === 'to' ? 'To' : 'From') + ' date',\n"
    "      wheelDays, wheelMonths, wheelYears,\n"
    "      editFrom: () => this.setState({ rEdit: s.rEdit === 'from' ? null : 'from' }), editTo: () => this.setState({ rEdit: s.rEdit === 'to' ? null : 'to' }),\n")
lines = s.split('\n')
def drop_line(prefix):
    global lines
    k = [n for n, l in enumerate(lines) if l.startswith(prefix)]
    assert len(k) == 1, (prefix, len(k))
    del lines[k[0]]
drop_line('      monthTitle: mo.title, days,')
drop_line('      rangeHint: lo == null')
s = '\n'.join(lines)
s = re.sub(r"      rangeCta: lo == null[^\n]*\n",
           "      rangeCta: 'Show ' + rangeLabel + ' · ' + (nDays === 1 ? '1 day' : nDays + ' days'),\n", s)
rep("      openPeriod: () => this.setState({ sheet: 'period' }), openRange: () => this.setState({ sheet: 'range' }), backToPeriod: () => this.setState({ sheet: 'period' }),\n",
    "      openPeriod: () => this.setState({ sheet: 'period', rEdit: null, rDirty: false, ...(s.period === 'custom' && s.custom ? { rFrom: s.custom.from, rTo: s.custom.to } : this.presetRange(s.period)) }),\n")
rep("      prevMonth: () => this.setState({ month: 9 }), nextMonth: () => this.setState({ month: 10 }),\n", "")
rep("      applyRange: () => { if (lo == null) return; this.setState({ period: 'custom', custom: { label: rangeLabel, days: nDays }, sheet: null }); },",
    "      applyRange: () => this.setState({ period: 'custom', custom: { label: rangeLabel, days: nDays, from: f, to: t }, sheet: null, rEdit: null, rDirty: false, refreshed: true }),")

# --- helpers
a = s.index('  pickDay(k) {')
b = s.index('  pickPeriod(id) {')
helpers = '''  ymd(o) { return o.y * 10000 + o.m * 100 + o.d; }
  dim(y, m) { return new Date(y, m, 0).getDate(); }
  presetRange(id) {
    const r = { today: [[2026, 11, 28], [2026, 11, 28]], yesterday: [[2026, 11, 27], [2026, 11, 27]], last7: [[2026, 11, 22], [2026, 11, 28]], last30: [[2026, 10, 30], [2026, 11, 28]], month: [[2026, 11, 1], [2026, 11, 28]], lastMonth: [[2026, 10, 1], [2026, 10, 31]], year: [[2026, 1, 1], [2026, 11, 28]], lastYear: [[2025, 1, 1], [2025, 12, 31]] }[id] || [[2026, 11, 28], [2026, 11, 28]];
    const o = (a) => ({ y: a[0], m: a[1], d: a[2] });
    return { rFrom: o(r[0]), rTo: o(r[1]) };
  }
  setDate(field, patch) {
    const s = this.state;
    const MAX = { y: 2026, m: 11, d: 28 }, MIN = { y: 2024, m: 1, d: 1 };
    let o = { ...s[field], ...patch };
    o.d = Math.min(o.d, this.dim(o.y, o.m));
    if (this.ymd(o) > this.ymd(MAX)) o = { ...MAX };
    if (this.ymd(o) < this.ymd(MIN)) o = { ...MIN };
    const next = { [field]: o, rDirty: true };
    if (field === 'rFrom' && this.ymd(o) > this.ymd(s.rTo)) next.rTo = { ...o };
    if (field === 'rTo' && this.ymd(o) < this.ymd(s.rFrom)) next.rFrom = { ...o };
    this.setState(next);
  }
'''
s = s[:a] + helpers + s[b:]
assert 'rStart' not in s and 'isRange' not in s and 'openRange' not in s and 'monthTitle' not in s, 'leftovers'
open(p, 'w').write(s)
print('ok')
