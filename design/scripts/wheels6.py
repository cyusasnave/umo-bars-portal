import re, sys, os

os.chdir(sys.argv[1])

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

RG_INIT = "rg: { from: { y: 2026, m: 11, d: 1 }, to: { y: 2026, m: 11, d: 29 }, edit: null, dirty: false }, customLabel: '', yearOpen: sheet === 'filter', "
YEAR_SET = "(v) => { const n = { ...this.state.draft }; if (v) n.year = v; else delete n.year; this.setState({ draft: n }); }"


def must(s, a, b, count=1):
    assert s.count(a) == count, (a[:80], s.count(a))
    return s.replace(a, b)


def common(s, rg_expr, extra_return=''):
    # period sheet body
    m = re.search(r'(<sc-if value="\{\{ isPeriod \}\}"[^\n]*\n.*?<div class="shead">.*?</div>\n      )<div class="sbody" style="padding-bottom: 34px">.*?\n  </sc-if>', s, re.S)
    assert m, 'period block'
    s = s[:m.start()] + m.group(1) + PERIOD_BODY + s[m.end():]
    if s.count('this.state = { ') == 1:
        s = must(s, 'this.state = { ', 'this.state = { ' + RG_INIT)
    else:
        s = must(s, 'this.state = {\n      ', 'this.state = {\n      ' + RG_INIT)
    s = s.replace("this.setState({ sheet: 'period' })", "this.setState({ sheet: 'period', rg: { ...this.state.rg, edit: null, dirty: false } })")
    s = must(s, 'presets: PER.map(', "presets: PER.filter((p) => p[0] !== 'custom').map(")
    s = must(s, '      hasToast: !!s.toast, toast: s.toast\n    };', '      rg: ' + rg_expr + ',' + extra_return + '\n      hasToast: !!s.toast, toast: s.toast\n    };')
    i = s.rindex('}\n</script>')
    s = s[:i] + HELPERS.lstrip('\n') + s[i:]
    return s


# ReportList
p = 'ReportList.dc.html'; s = open(p).read()
s = common(s, "this.rangeVals({ active: s.period === 'custom' })", " yw: this.yearVals(s.draft, (v) => this.setState({ draft: v || null })), isYearFilter: s.kind === 'business',")
s = must(s, "periodLabel: per[1] + (per[0] === 'all' ? '' : (per[0] === 'custom' ? '' : ' · ' + per[2])),", "periodLabel: per[0] === 'custom' ? s.customLabel : per[1] + (per[0] === 'all' ? '' : ' · ' + per[2]),")
a = '''      <div class="sbody" style="gap: 0; padding-bottom: 8px">
        <sc-for list="{{ fopts }}" as="o" hint-placeholder-count="5">'''
b = '''      <sc-if value="{{ isYearFilter }}" hint-placeholder-val="{{ false }}"><div class="sbody" style="gap: 22px">
        ''' + YEAR_SECTION + '''
      </div></sc-if>
      <sc-if value="{{ isProductFilter }}" hint-placeholder-val="{{ true }}"><div class="sbody" style="gap: 0; padding-bottom: 8px">
        <sc-for list="{{ fopts }}" as="o" hint-placeholder-count="5">'''
s = must(s, a, b)
a = '''          </button>
        </sc-for>
      </div>
      <div class="sfoot"><button type="button" onClick="{{ applyFilter }}"'''
b = '''          </button>
        </sc-for>
      </div></sc-if>
      <div class="sfoot"><button type="button" onClick="{{ applyFilter }}"'''
s = must(s, a, b)
open(p, 'w').write(s)

# ClientLoans
p = 'ClientLoans.dc.html'; s = open(p).read()
s = common(s, "this.rangeVals({ active: s.period === 'custom' })")
s = must(s, "periodLabel: per[1] + (per[0] === 'all' || per[0] === 'custom' ? '' : ' · ' + per[2]),", "periodLabel: per[0] === 'custom' ? s.customLabel : per[1] + (per[0] === 'all' ? '' : ' · ' + per[2]),")
open(p, 'w').write(s)

# ChargedLoans
p = 'ChargedLoans.dc.html'; s = open(p).read()
s = common(s, "this.rangeVals({ active: s.period === 'custom' })")
s = must(s, "periodLabel: per[1] + (per[0] === 'all' || per[0] === 'custom' ? '' : ' · ' + per[2]),", "periodLabel: per[0] === 'custom' ? s.customLabel : per[1] + (per[0] === 'all' ? '' : ' · ' + per[2]),")
open(p, 'w').write(s)

# Statement, TrialBalance: year wheel replaces the Year toggle row
for p, extra_label in [('Statement.dc.html', True), ('TrialBalance.dc.html', False)]:
    s = open(p).read()
    if extra_label:
        s = common(s, "this.rangeVals({ single: isBal, active: s.period === 'custom' })", " yw: this.yearVals(DF.year, " + YEAR_SET + "),")
        s = must(s, "periodLabel: isBal ?", "periodLabel: s.period === 'custom' ? (isBal ? 'As of ' + s.customLabel : s.customLabel) : isBal ?")
    else:
        s = common(s, "this.rangeVals({ active: s.period === 'custom' })", " yw: this.yearVals(DF.year, " + YEAR_SET + "),")
        s = must(s, "periodLabel: per[1] + (per[0] === 'all' || per[0] === 'custom' ? '' : ' · ' + per[2]),", "periodLabel: per[0] === 'custom' ? s.customLabel : per[1] + (per[0] === 'all' ? '' : ' · ' + per[2]),")
    s = must(s, "fgroups: [grp('year', 'Year', ['2026', '2025', '2024', '2023']), grp('category', 'Category', ['Bar', 'Soft drinks', 'Kitchen'])]", "fgroups: [grp('category', 'Category', ['Bar', 'Soft drinks', 'Kitchen'])]")
    s = must(s, '''      <div class="sbody" style="gap: 22px">
        <sc-for list="{{ fgroups }}"''', '''      <div class="sbody" style="gap: 22px">
        ''' + YEAR_SECTION + '''
        <sc-for list="{{ fgroups }}"''')
    open(p, 'w').write(s)

# GeneralLedger
p = 'GeneralLedger.dc.html'; s = open(p).read()
s = common(s, "this.rangeVals({ active: s[key] === 'custom', patch: { [key]: 'custom' } })", " yw: this.yearVals(DF.year, " + YEAR_SET + "),")
s = must(s, "const lab = (p) => p[1] + (p[0] === 'all' || p[0] === 'custom' ? '' : ' · ' + p[2]);", "const lab = (p) => p[0] === 'custom' ? s.customLabel : p[1] + (p[0] === 'all' ? '' : ' · ' + p[2]);")
s = must(s, "fgroups: [grp('year', 'Year', ['2026', '2025', '2024', '2023']), grp('category', 'Category', ['Bar', 'Soft drinks', 'Kitchen'])]", "fgroups: [grp('category', 'Category', ['Bar', 'Soft drinks', 'Kitchen'])]")
s = must(s, '''      <div class="sbody" style="gap: 22px">
        <sc-for list="{{ fgroups }}"''', '''      <div class="sbody" style="gap: 22px">
        ''' + YEAR_SECTION + '''
        <sc-for list="{{ fgroups }}"''')
open(p, 'w').write(s)

# ChargeForm: start and end dates as the From/To wheel card
p = 'ChargeForm.dc.html'; s = open(p).read()
a = '''      <div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px; opacity: {{ dateOpacity }}">
        <button type="button" onClick="{{ pickStart }}" class="pick" aria-disabled="{{ datesOff }}" aria-label="{{ startAria }}"><span style="flex: 1; display: flex; flex-direction: column; gap: 2px"><span class="pl">Start date</span><span class="pv tnum">{{ startText }}</span></span></button>
        <button type="button" onClick="{{ pickEnd }}" class="pick" aria-disabled="{{ datesOff }}" aria-label="{{ endAria }}"><span style="flex: 1; display: flex; flex-direction: column; gap: 2px"><span class="pl">End date</span><span class="pv tnum">{{ endText }}</span></span></button>
      </div>'''
b = RANGE_CARD.replace('{EXTRA}', ' style="opacity: {{ dateOpacity }}" aria-disabled="{{ datesOff }}"')
s = must(s, a, b)
s = must(s, 'this.state = {\n', 'this.state = {\n      ' + RG_INIT.replace("yearOpen: sheet === 'filter', ", '') + '\n')
s = must(s, "    const p = s.period ? P[s.period] : null;\n    const all = s.emp && p ? this.loans()[s.period] : [];",
         "    const p = s.period ? P[s.period] : null;\n    const dated = !!s.emp && (!!p || s.rg.dirty);\n    const all = dated ? this.loans()[s.period || 'this'] : [];")
s = must(s, "emptyIcon: s.emp && p ? 'task_alt' : 'person_search', emptyText: s.emp && p ?", "emptyIcon: dated ? 'task_alt' : 'person_search', emptyText: dated ?")
s = must(s, "const ready = !!s.emp && !!p && ticked.length > 0;", "const ready = dated && ticked.length > 0;")
s = must(s, "quick: [['last', 'Last month'], ['this', 'This month']].map(([k, label]) => ({ label, checked: s.period === k ? 'true' : 'false', cls: s.period === k ? 'opt on' : 'opt', pick: () => { if (s.emp) this.setState({ period: k, off: [] }); } })),",
         "quick: [['last', 'Last month'], ['this', 'This month']].map(([k, label]) => { const on = s.period === k && !s.rg.dirty; return { label, checked: on ? 'true' : 'false', cls: on ? 'opt on' : 'opt', pick: () => { if (s.emp) this.setState({ period: k, off: [], rg: { from: k === 'this' ? { y: 2026, m: 11, d: 1 } : { y: 2026, m: 10, d: 1 }, to: k === 'this' ? { y: 2026, m: 11, d: 30 } : { y: 2026, m: 10, d: 31 }, edit: null, dirty: false } }); } }; }),")
s = must(s, '      hasToast: !!s.toast, toast: s.toast\n    };', '''      rg: (() => { const r = this.rangeVals({ fromLabel: 'Start date', toLabel: 'End date' }); if (!s.emp) { r.editFrom = () => {}; r.editTo = () => {}; r.fromText = 'Pick a date'; r.toText = 'Pick a date'; r.fromOpen = false; r.toOpen = false; } return r; })(),
      hasToast: !!s.toast, toast: s.toast
    };''')
s = s.replace("emps: EMPS.map((n, i) => ({ name: n, on: s.emp === n, checked: s.emp === n ? 'true' : 'false', sep: sep(i), pick: () => this.setState({ emp: n, period: s.period || 'this', off: [], sheet: null }) })),",
              "emps: EMPS.map((n, i) => ({ name: n, on: s.emp === n, checked: s.emp === n ? 'true' : 'false', sep: sep(i), pick: () => this.setState({ emp: n, period: s.period || 'this', off: [], sheet: null, rg: { from: { y: 2026, m: 11, d: 1 }, to: { y: 2026, m: 11, d: 30 }, edit: null, dirty: false } }) })),")
s = s.replace("to: { y: 2026, m: 11, d: 29 }, edit: null, dirty: false }, customLabel: ''", "to: { y: 2026, m: 11, d: 30 }, edit: null, dirty: false }, customLabel: ''", 1)
i = s.rindex('}\n</script>')
s = s[:i] + HELPERS.lstrip('\n') + s[i:]
open(p, 'w').write(s)
print('ok')
