import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from wheelkit import *

root = sys.argv[1]
C4 = os.path.join(root, 'umo-canvas4/project')
C5 = os.path.join(root, 'umo-canvas5/project')
T4 = (2026, 11, 28)
T5 = (2026, 11, 29)
RESET = "rg: { ...this.state.rg, edit: null, dirty: false }"


def period_file(path, today, label_from, label_to):
    s = open(path).read()
    s = replace_sheet_body(s, 'isPeriod', PERIOD_BODY)
    s = add_state(s, rg_init(today))
    s = s.replace("this.setState({ sheet: 'period' })", "this.setState({ sheet: 'period', " + RESET + " })")
    s = must(s, label_from, label_to)
    s = add_return(s, "rg: this.rangeVals({ active: s.period === 'custom' }),")
    s = add_helpers(s, today)
    open(path, 'w').write(s)


# Canvas 4 period filters
period_file(os.path.join(C4, 'Movements.dc.html'), T4,
            "periodLabel: per[1] + ' · ' + per[2],",
            "periodLabel: s.period === 'custom' ? s.customLabel : per[1] + ' · ' + per[2],")
period_file(os.path.join(C4, 'Returns.dc.html'), T4,
            "periodLabel: per[1] + (per[0] === 'all' ? '' : ' · ' + per[2]),",
            "periodLabel: s.period === 'custom' ? s.customLabel : per[1] + (per[0] === 'all' ? '' : ' · ' + per[2]),")
period_file(os.path.join(C4, 'Purchases.dc.html'), T4,
            "periodLabel: (isAll ? '' : 'Received ') + per[1] + (per[0] === 'all' ? '' : ' · ' + per[2]),",
            "periodLabel: (isAll ? '' : 'Received ') + (s.period === 'custom' ? s.customLabel : per[1] + (per[0] === 'all' ? '' : ' · ' + per[2])),")
# Canvas 5 voucher lists
period_file(os.path.join(C5, 'Vouchers.dc.html'), T5,
            "periodLabel: per[1] + (per[0] === 'all' ? '' : ' · ' + per[2]),",
            "periodLabel: s.period === 'custom' ? s.customLabel : per[1] + (per[0] === 'all' ? '' : ' · ' + per[2]),")


def date_sheet_file(path, today):
    s = open(path).read()
    s = replace_sheet_body(s, 'isDate', DATE_BODY)
    s = add_state(s, rg_init(today))
    s = must(s, "days: DAYS.map(", "days: DAYS.filter((d) => d[0] !== 'other').map(")
    s = must(s, "openDate: () => this.setState({ sheet: 'date' })", "openDate: () => this.setState({ sheet: 'date', " + RESET + " })")
    s = must(s, "dateText: day[0] === 'other' ? 'Pick a day' :", "dateText: s.day === 'custom' ? s.customLabel : day[0] === 'other' ? 'Pick a day' :")
    s = add_return(s, "rg: this.rangeVals({ single: true, active: s.day === 'custom', patch: { day: 'custom' }, ctaPrefix: 'Use ' }),")
    s = add_helpers(s, today)
    open(path, 'w').write(s)


date_sheet_file(os.path.join(C4, 'PurchaseForm.dc.html'), T4)
date_sheet_file(os.path.join(C5, 'VoucherForm.dc.html'), T5)


def toast_date_file(path, today):
    s = open(path).read()
    old_btn = '<button type="button" onClick="{{ pickDate }}" class="pick" aria-label="Date, Today, Sat 28/11. Change"><span class="ms" aria-hidden="true" style="font-size: 22px; color: #71717A">calendar_today</span><span style="flex: 1; display: flex; flex-direction: column; gap: 2px"><span class="pl">Date</span><span class="pv tnum">Today · Sat 28/11</span></span><span class="ms chev" aria-hidden="true">chevron_right</span></button>'
    new_btn = '<button type="button" onClick="{{ openDate }}" class="pick" aria-label="{{ dateAria }}"><span class="ms" aria-hidden="true" style="font-size: 22px; color: #71717A">calendar_today</span><span style="flex: 1; display: flex; flex-direction: column; gap: 2px"><span class="pl">Date</span><span class="pv tnum">{{ dateText }}</span></span><span class="ms chev" aria-hidden="true">chevron_right</span></button>'
    s = must(s, old_btn, new_btn)
    i = s.index('  <sc-if value="{{ hasToast }}"')
    s = s[:i] + '  <sc-if value="{{ showScrim }}" hint-placeholder-val="{{ false }}"><button type="button" aria-label="Close" onClick="{{ closeSheet }}" class="scrim a-fade"></button></sc-if>\n\n' + DATE_SHEET + '\n' + s[i:]
    s = add_state(s, rg_init(today, "sheet: null, day: 'today', "))
    s = must(s, "pickDate: () => this.showToast('Opens the phone’s date picker. Future dates can’t be picked.'),", "")
    s = add_return(s, """dateLabel: 'Date', dateText: s.day === 'custom' ? s.customLabel : ({ today: 'Today · Sat 28/11', yesterday: 'Yesterday · Fri 27/11', thu: 'Thursday · Thu 26/11' })[s.day], dateAria: 'Date, ' + (s.day === 'custom' ? s.customLabel : s.day) + '. Change',
      openDate: () => this.setState({ sheet: 'date', """ + RESET + """ }), isDate: s.sheet === 'date', showScrim: !!s.sheet, closeSheet: () => this.setState({ sheet: null }),
      days: [['today', 'Today', 'Sat 28/11'], ['yesterday', 'Yesterday', 'Fri 27/11'], ['thu', 'Thursday', 'Thu 26/11']].map((d) => ({ label: d[1], span: d[2], checked: s.day === d[0] ? 'true' : 'false', cls: s.day === d[0] ? 'ptile on' : 'ptile', pick: () => this.setState({ day: d[0], sheet: null }) })),
      rg: this.rangeVals({ single: true, active: s.day === 'custom', patch: { day: 'custom' }, ctaPrefix: 'Use ' }),""")
    s = add_helpers(s, today)
    open(path, 'w').write(s)


toast_date_file(os.path.join(C4, 'Removal.dc.html'), T4)
toast_date_file(os.path.join(C4, 'StockCount.dc.html'), T4)
print('ok')
