import re

WCELL = '<button type="button" onClick="{{ w.pick }}" aria-hidden="{{ w.hide }}" class="wcell" style="font-size: {{ w.fs }}; color: {{ w.fg }}; transform: {{ w.tf }}">{{ w.t }}</button>'
WHEEL = ('<div class="wheel" role="group" aria-label="{{ rg.wheelAria }}"><div class="wband" aria-hidden="true"></div>'
         '<div class="wcol" style="width: 64px; align-items: flex-end"><sc-for list="{{ rg.days }}" as="w" hint-placeholder-count="5">' + WCELL + '</sc-for></div>'
         '<div class="wcol" style="flex: 1; min-width: 0; align-items: flex-start; padding-left: 8px"><sc-for list="{{ rg.months }}" as="w" hint-placeholder-count="5">' + WCELL + '</sc-for></div>'
         '<div class="wcol" style="width: 84px; align-items: flex-start"><sc-for list="{{ rg.years }}" as="w" hint-placeholder-count="5">' + WCELL + '</sc-for></div></div>')

RANGE_CARD = '''<div class="{{ rg.cardCls }}"{EXTRA}>
            <sc-if value="{{ rg.isRange }}" hint-placeholder-val="{{ true }}">
            <button type="button" onClick="{{ rg.editFrom }}" aria-expanded="{{ rg.fromExp }}" aria-label="{{ rg.fromAria }}" class="rrow"><span style="flex: 1">{{ rg.fromLabel }}</span><span class="{{ rg.fromPill }}">{{ rg.fromText }}</span></button>
            <sc-if value="{{ rg.fromOpen }}" hint-placeholder-val="{{ false }}">''' + WHEEL + '''</sc-if>
            </sc-if>
            <button type="button" onClick="{{ rg.editTo }}" aria-expanded="{{ rg.toExp }}" aria-label="{{ rg.toAria }}" class="rrow" style="border-top: {{ rg.toSep }}"><span style="flex: 1">{{ rg.toLabel }}</span><span class="{{ rg.toPill }}">{{ rg.toText }}</span></button>
            <sc-if value="{{ rg.toOpen }}" hint-placeholder-val="{{ false }}">''' + WHEEL + '''</sc-if>
          </div>'''

PERIOD_BODY = '''<div class="sbody" style="padding-bottom: {{ rg.padB }}; gap: 24px">
        <div role="radiogroup" aria-label="Quick periods" class="ptiles"><sc-for list="{{ presets }}" as="p" hint-placeholder-count="5"><button type="button" role="radio" aria-checked="{{ p.checked }}" onClick="{{ p.pick }}" class="{{ p.cls }}"><span class="ptl">{{ p.label }}</span><span class="pts tnum">{{ p.span }}</span><span class="ms fill ptk" aria-hidden="true">check_circle</span></button></sc-for></div>
        <section aria-label="{{ rg.title }}" style="display: flex; flex-direction: column; gap: 8px">
          <div class="sech caps" style="padding: 0 4px"><span>{{ rg.title }}</span></div>
          ''' + RANGE_CARD.replace('{EXTRA}', '') + '''
        </section>
      </div>
      <sc-if value="{{ rg.dirty }}" hint-placeholder-val="{{ false }}"><div style="padding: 12px 16px 34px 16px; flex-shrink: 0"><button type="button" onClick="{{ rg.apply }}" class="btn pri tnum" style="width: 100%">{{ rg.cta }}</button></div></sc-if>
    </div>
  </sc-if>'''

YEAR_SECTION = '''<section aria-label="Year" style="display: flex; flex-direction: column; gap: 10px">
          <div class="sech caps"><span>Year</span></div>
          <div class="rcard">
            <button type="button" onClick="{{ yw.toggle }}" aria-expanded="{{ yw.exp }}" aria-label="{{ yw.aria }}" class="rrow"><span style="flex: 1">Year</span><span class="{{ yw.pill }}">{{ yw.text }}</span></button>
            <sc-if value="{{ yw.open }}" hint-placeholder-val="{{ false }}"><div class="wheel" role="group" aria-label="Year"><div class="wband" aria-hidden="true"></div><div class="wcol" style="flex: 1; align-items: center"><sc-for list="{{ yw.cells }}" as="w" hint-placeholder-count="5">''' + WCELL + '''</sc-for></div></div></sc-if>
          </div>
        </section>'''

HELPERS = r'''
  ymd(o) { return o.y * 10000 + o.m * 100 + o.d; }
  dim(y, m) { return new Date(y, m, 0).getDate(); }
  setRange(field, patch) {
    const rg = this.state.rg;
    const MAX = { y: 2026, m: 11, d: 29 }, MIN = { y: 2024, m: 1, d: 1 };
    let o = { ...rg[field], ...patch };
    o.d = Math.min(o.d, this.dim(o.y, o.m));
    if (this.ymd(o) > this.ymd(MAX)) o = { ...MAX };
    if (this.ymd(o) < this.ymd(MIN)) o = { ...MIN };
    const next = { ...rg, [field]: o, dirty: true };
    if (field === 'from' && this.ymd(o) > this.ymd(rg.to)) next.to = { ...o };
    if (field === 'to' && this.ymd(o) < this.ymd(rg.from)) next.from = { ...o };
    this.setState({ rg: next });
  }
  wheelLook(t, off, future, pick) { const l = off === 0 ? ['21px', '#09090B', 'none'] : Math.abs(off) === 1 ? ['19px', '#71717A', 'scaleY(0.9)'] : ['17px', '#A1A1AA', 'scaleY(0.78)']; return { t, fs: l[0], fg: future && off !== 0 ? '#D4D4D8' : l[1], tf: l[2], hide: off === 0 ? 'false' : 'true', pick }; }
  wheelBlank() { return { t: '', fs: '17px', fg: 'transparent', tf: 'none', hide: 'true', pick: () => {} }; }
  rangeVals(opt) {
    const rg = this.state.rg;
    const single = !!opt.single;
    const MONTHS = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    const MON3 = MONTHS.map((x) => x.slice(0, 3));
    const fmtPill = (o) => o.d + ' ' + MON3[o.m - 1] + ' ' + o.y;
    const fmtShort = (o) => o.d + '/' + o.m + (o.y !== 2026 ? '/' + o.y : '');
    const field = rg.edit === 'from' ? 'from' : 'to';
    const cur = rg[field];
    const offs = [-2, -1, 0, 1, 2];
    const dimC = this.dim(cur.y, cur.m);
    const days = offs.map((o) => { const d = ((cur.d - 1 + o) % dimC + dimC) % dimC + 1; return this.wheelLook(String(d), o, this.ymd({ y: cur.y, m: cur.m, d }) > 20261129, () => this.setRange(field, { d })); });
    const months = offs.map((o) => { const m = ((cur.m - 1 + o) % 12 + 12) % 12 + 1; return this.wheelLook(MONTHS[m - 1], o, cur.y * 100 + m > 202611, () => this.setRange(field, { m })); });
    const years = offs.map((o) => { const y = cur.y + o; return y < 2024 ? this.wheelBlank() : this.wheelLook(String(y), o, y > 2026, () => this.setRange(field, { y })); });
    const f = rg.from, t = rg.to;
    const nDays = Math.round((new Date(t.y, t.m - 1, t.d) - new Date(f.y, f.m - 1, f.d)) / 86400000) + 1;
    const label = single ? fmtShort(t) : (this.ymd(f) === this.ymd(t) ? fmtShort(f) : fmtShort(f) + ' – ' + fmtShort(t));
    const fromL = opt.fromLabel || 'From', toL = single ? 'Date' : (opt.toLabel || 'To');
    const editField = (k) => () => this.setState({ rg: { ...this.state.rg, edit: this.state.rg.edit === k ? null : k } });
    return {
      title: single ? 'Pick a date' : 'Custom range', isRange: !single, fromLabel: fromL, toLabel: toL, toSep: single ? '0' : '1px solid #E4E4E7',
      cardCls: opt.active && !rg.dirty ? 'rcard on' : 'rcard',
      fromText: fmtPill(f), toText: fmtPill(t), fromOpen: rg.edit === 'from', toOpen: rg.edit === 'to', fromExp: rg.edit === 'from' ? 'true' : 'false', toExp: rg.edit === 'to' ? 'true' : 'false',
      fromPill: rg.edit === 'from' ? 'dpill tnum on' : 'dpill tnum', toPill: rg.edit === 'to' ? 'dpill tnum on' : 'dpill tnum',
      fromAria: fromL + ', ' + fmtPill(f), toAria: toL + ', ' + fmtPill(t), wheelAria: (rg.edit === 'from' ? fromL : toL) + ' date',
      days, months, years, editFrom: editField('from'), editTo: editField('to'),
      dirty: rg.dirty, padB: rg.dirty ? '8px' : '34px', label, nDays,
      cta: single ? 'Show as of ' + label : 'Show ' + label + ' · ' + nDays + (nDays === 1 ? ' day' : ' days'),
      apply: () => this.setState({ ...(opt.patch || { period: 'custom' }), customLabel: label, rg: { ...this.state.rg, edit: null, dirty: false }, sheet: null })
    };
  }
  yearVals(cur, set) {
    const YS = ['', '2026', '2025', '2024', '2023', '2022'];
    const idx = Math.max(0, YS.indexOf(cur || ''));
    const open = !!this.state.yearOpen;
    const cells = [-2, -1, 0, 1, 2].map((o) => { const i = idx + o; if (i < 0 || i >= YS.length) return this.wheelBlank(); const v = YS[i]; return this.wheelLook(v || 'Any year', o, false, () => set(v)); });
    return { open, exp: open ? 'true' : 'false', toggle: () => this.setState({ yearOpen: !open }), text: cur || 'Any year', pill: open ? 'dpill tnum on' : 'dpill tnum', aria: 'Year, ' + (cur || 'any year'), cells };
  }
'''


def helpers(today):
    y, m, d = today
    h = HELPERS.replace("const MAX = { y: 2026, m: 11, d: 29 }", "const MAX = { y: %d, m: %d, d: %d }" % (y, m, d))
    h = h.replace("> 20261129,", "> %d," % (y * 10000 + m * 100 + d)).replace("cur.y * 100 + m > 202611", "cur.y * 100 + m > %d" % (y * 100 + m))
    h = h.replace("const label = single ? fmtShort(t) :", "const WK = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];\n    const label = single ? WK[new Date(t.y, t.m - 1, t.d).getDay()] + ' ' + fmtShort(t) :")
    h = h.replace("cta: single ? 'Show as of ' + label :", "cta: single ? (opt.ctaPrefix || 'Show as of ') + label :")
    return h


def must(s, a, b, count=1):
    assert s.count(a) == count, (a[:90], s.count(a))
    return s.replace(a, b)


def rg_init(today, extra=''):
    y, m, d = today
    return "rg: { from: { y: %d, m: %d, d: 1 }, to: { y: %d, m: %d, d: %d }, edit: null, dirty: false }, customLabel: '', %s" % (y, m, y, m, d, extra)


def add_state(s, init):
    if s.count('this.state = { ') == 1:
        return must(s, 'this.state = { ', 'this.state = { ' + init)
    return must(s, 'this.state = {\n      ', 'this.state = {\n      ' + init)


def add_return(s, line):
    i = s.index('      hasToast: !!s.toast, toast: s.toast')
    assert s.count('      hasToast: !!s.toast, toast: s.toast') == 1
    return s[:i] + '      ' + line + '\n' + s[i:]


def add_helpers(s, today):
    i = s.rindex('}\n</script>')
    return s[:i] + helpers(today).lstrip('\n') + s[i:]


def replace_sheet_body(s, flag, body):
    m = re.search(r'(<sc-if value="\{\{ ' + flag + r' \}\}"[^\n]*\n.*?<div class="shead">.*?</div>\n      )<div class="sbody" style="padding-bottom: 34px">.*?\n  </sc-if>', s, re.S)
    assert m, flag
    return s[:m.start()] + m.group(1) + body + s[m.end():]


DATE_BODY = PERIOD_BODY.replace('aria-label="Quick periods"', 'aria-label="Quick dates"').replace('list="{{ presets }}"', 'list="{{ days }}"').replace('hint-placeholder-count="5"><button type="button" role="radio"', 'hint-placeholder-count="3"><button type="button" role="radio"', 1)

DATE_SHEET = """  <sc-if value="{{ isDate }}" hint-placeholder-val="{{ false }}">
    <div role="dialog" aria-label="{{ dateLabel }}" class="sheet a-sheet">
      <div class="grab"><span></span></div>
      <div class="shead"><span class="stitle">{{ dateLabel }}</span><button type="button" class="xbtn" aria-label="Close" onClick="{{ closeSheet }}"><span><span class="ms" aria-hidden="true" style="font-size: 20px">close</span></span></button></div>
      """ + DATE_BODY + "\n"
