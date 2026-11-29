import re, sys

p = sys.argv[1]
s = open(p).read()

def rep(a, b, n=1):
    global s
    assert s.count(a) == n, (a[:100], s.count(a))
    s = s.replace(a, b)

CSS = """.wbtn{position:relative;width:44px;height:44px;border:0;border-radius:22px;background:#FFFFFF;color:#09090B;box-shadow:0 0 0 1px #E5E7EB,0 2px 6px rgba(16,24,40,0.06);display:flex;align-items:center;justify-content:center;-webkit-tap-highlight-color:transparent}
.wbtn .ms{font-size:22px}
.wbtn:active{transform:scale(0.95)}
.rbadge{position:absolute;top:-3px;right:-3px;min-width:20px;height:20px;border-radius:10px;padding:0 5px;box-sizing:border-box;background:#EF4444;color:#FFFFFF;font-size:11px;line-height:20px;font-weight:700;text-align:center;box-shadow:0 0 0 2px #EEF1F9}
.qa{border:0;background:transparent;padding:0;display:flex;flex-direction:column;align-items:center;gap:8px;color:#09090B;-webkit-tap-highlight-color:transparent}
.qa-c{position:relative;width:64px;height:64px;border-radius:32px;background:#FFFFFF;color:#2563EB;box-shadow:0 0 0 1px #E5E7EB,0 4px 12px rgba(16,24,40,0.08);display:flex;align-items:center;justify-content:center;transition:transform 120ms cubic-bezier(0.2,0.8,0.2,1)}
.qa:active .qa-c{transform:scale(0.94)}
.qa-c .ms{font-size:28px}
.qbadge{position:absolute;top:-3px;right:-3px;min-width:20px;height:20px;border-radius:10px;padding:0 5px;box-sizing:border-box;background:#2563EB;color:#FFFFFF;font-size:11px;line-height:20px;font-weight:700;text-align:center;box-shadow:0 0 0 2px #EEF1F9}
.qa-t{display:flex;flex-direction:column;align-items:center;font-size:15px;line-height:19px;font-weight:600}
.qa-t span:last-child{font-size:14px;font-weight:500;color:#2563EB}
.h2{margin:0;font-size:24px;line-height:30px;font-weight:700;letter-spacing:-0.015em;color:#09090B}
.fig{border:0;background:transparent;border-radius:12px;padding:8px;display:flex;flex-direction:column;gap:4px;text-align:left;color:#09090B;-webkit-tap-highlight-color:transparent}
button.fig:active{background:#F4F4F5}
.fig .l{display:flex;align-items:center;gap:6px;font-size:14px;line-height:19px;color:#52525B}
.fig .l .ms{font-size:18px}
.fig .v{font-size:18px;line-height:24px;font-weight:700;white-space:nowrap}
.bcard{flex:0 0 300px;box-sizing:border-box;border:0;border-radius:20px;padding:18px 18px 16px 18px;color:#FFFFFF;display:flex;flex-direction:column;gap:14px;text-align:left;scroll-snap-align:start;box-shadow:0 6px 16px rgba(29,78,216,0.18);transition:transform 120ms cubic-bezier(0.2,0.8,0.2,1);-webkit-tap-highlight-color:transparent}
.bcard:active{transform:scale(0.98)}
.bcard-ic{width:36px;height:36px;border-radius:18px;background:rgba(255,255,255,0.16);display:flex;align-items:center;justify-content:center}
.bcard-ic .ms{font-size:20px}
.btab{border:0;background:transparent;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:3px;font-size:11px;line-height:13px;font-weight:500;color:#71717A}
.btab .ms{font-size:26px}
.btab.on{color:#2563EB;font-weight:700}
"""
rep('.row{', CSS + '.row{')

BLUE = """<div class="scroll" role="list" aria-label="{{ d.modesAria }}" style="margin: 0 -16px; padding: 0 16px 8px 16px; display: flex; gap: 12px; overflow-x: auto; scroll-snap-type: x mandatory; scroll-padding: 0 16px">
            <sc-for list="{{ d.modes }}" as="m" hint-placeholder-count="3">
              <button type="button" role="listitem" onClick="{{ m.open }}" aria-label="{{ m.colAria }}" class="bcard" style="background: {{ m.bg }}">
                <span style="display: flex; align-items: center; gap: 10px"><span class="bcard-ic"><span class="ms" aria-hidden="true">{{ m.icon }}</span></span><span style="flex: 1; min-width: 0; font-size: 17px; line-height: 22px; font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ m.name }}</span><span class="ms" aria-hidden="true" style="font-size: 22px; opacity: 0.85">chevron_right</span></span>
                <span class="tnum" style="font-size: 28px; line-height: 34px; font-weight: 700; letter-spacing: -0.02em">{{ m.amountText }}</span>
                <span class="tnum" style="display: flex; align-items: center; gap: 10px; font-size: 14px; line-height: 19px; color: rgba(255,255,255,0.92)"><span style="flex: 1; height: 6px; border-radius: 3px; background: rgba(255,255,255,0.24); overflow: hidden"><span style="display: block; height: 6px; border-radius: 3px; width: {{ m.share }}; background: #FFFFFF"></span></span>{{ m.share }} of paid</span>
              </button>
            </sc-for>
          </div>"""

# chart-only boards
a = s.index('        <section style="display: flex; flex-direction: column; gap: 10px" aria-label="By payment method">')
b = s.index('</section>', a) + len('</section>')
s = s[:a] + '        <section aria-label="Payment methods" style="display: flex; flex-direction: column; gap: 14px">\n          <h2 class="h2" style="padding: 0 4px">Payment methods</h2>\n          ' + BLUE + '\n        </section>' + s[b:]

# servers section to reuse
a = s.index('        <section style="display: flex; flex-direction: column; gap: 8px" aria-label="{{ serverTitle }}">')
b = s.index('</section>', a) + len('</section>')
servers = s[a:b].replace('<section style="display: flex; flex-direction: column; gap: 8px" aria-label="{{ serverTitle }}">', '<section aria-label="Servers" style="display: flex; flex-direction: column; gap: 14px">')
servers = servers.replace('<div class="sech caps"><span>{{ serverTitle }}</span></div>', '<h2 class="h2" style="padding: 0 4px">Servers</h2>')

offline = s[s.index('    <sc-if value="{{ isOffline }}"'):s.index('    <sc-if value="{{ isError }}"')]
error = s[s.index('    <sc-if value="{{ isError }}"'):s.index('    <sc-if value="{{ isNew }}"')]
for blk in (offline, error):
    pass
offline = offline.replace('<div class="lift" style="padding: 0 16px"><div class="card"', '<div><div class="card"')
error = error.replace('<div class="lift" style="padding: 0 16px"><div class="card"', '<div><div class="card"')

SALES = """<section class="card" aria-label="{{ salesTitle }}">
          <div style="padding: 16px 8px 12px 20px; display: flex; align-items: center; gap: 8px">
            <h2 class="h2" style="flex: 1; font-size: 20px; line-height: 25px">{{ salesTitle }}</h2>
            <button type="button" onClick="{{ toggleHide }}" aria-pressed="{{ hiddenStr }}" style="height: 44px; border: 0; background: transparent; color: #2563EB; display: flex; align-items: center; gap: 6px; padding: 0 8px; font-size: 15px; font-weight: 500">{{ hideText }}<span class="ms" aria-hidden="true" style="font-size: 24px">{{ eyeIcon }}</span></button>
          </div>
          <div aria-hidden="true" style="margin: 0 16px; border-top: 1.5px dashed #D4D8E3"></div>
          <div style="padding: 8px 12px 14px 12px; display: flex; flex-direction: column; gap: 4px">
            <button type="button" onClick="{{ openPeriod }}" aria-label="{{ periodAria }}" class="tnum" style="align-self: flex-start; height: 44px; border: 0; background: transparent; padding: 0 8px; color: #2563EB; display: flex; align-items: center; gap: 4px; font-size: 17px; font-weight: 700">{{ periodName }} · {{ periodSpan }}<span class="ms" aria-hidden="true" style="font-size: 20px; color: #71717A">expand_more</span></button>
            <div class="tnum" style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 6px 4px">
              FIGS
            </div>
          </div>
        </section>"""
FIGS_LIVE = """<button type="button" onClick="{{ openSales }}" aria-label="{{ salesAria }}" class="fig"><span class="l"><span class="ms" aria-hidden="true" style="color: #15803D">trending_up</span>Total sales</span><span class="v">{{ d.salesText }}</span></button>
              <button type="button" onClick="{{ openPaid }}" aria-label="{{ paidAria }}" class="fig"><span class="l"><span class="ms" aria-hidden="true" style="color: #15803D">account_balance_wallet</span>Paid</span><span class="v">{{ d.paidText }}</span></button>
              <button type="button" onClick="{{ openCredits }}" aria-label="{{ creditsAria }}" class="fig"><span class="l"><span class="ms" aria-hidden="true" style="color: #B45309">credit_card</span>Credits</span><span class="v">{{ d.creditText }}</span></button>
              <div class="fig"><span class="l"><span class="ms" aria-hidden="true" style="color: #2563EB">handshake</span>Credit payments</span><span class="v">{{ d.loanText }}</span></div>"""
FIGS_ZERO = """<div class="fig"><span class="l"><span class="ms" aria-hidden="true" style="color: #15803D">trending_up</span>Total sales</span><span class="v">RWF 0</span></div>
              <div class="fig"><span class="l"><span class="ms" aria-hidden="true" style="color: #15803D">account_balance_wallet</span>Paid</span><span class="v">RWF 0</span></div>
              <div class="fig"><span class="l"><span class="ms" aria-hidden="true" style="color: #B45309">credit_card</span>Credits</span><span class="v">RWF 0</span></div>
              <div class="fig"><span class="l"><span class="ms" aria-hidden="true" style="color: #2563EB">handshake</span>Credit payments</span><span class="v">RWF 0</span></div>"""

LOADING = """    <sc-if value="{{ isLoading }}" hint-placeholder-val="{{ false }}">
      <div role="status" aria-label="Loading figures" style="display: flex; flex-direction: column; gap: 32px">
        <div class="card" style="padding: 18px 20px; display: flex; flex-direction: column; gap: 16px">
          <div class="sk" style="width: 140px; height: 18px"></div>
          <div style="border-top: 1.5px dashed #D4D8E3"></div>
          <div class="sk" style="width: 150px; height: 16px"></div>
          <div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 18px 16px"><div class="sk" style="height: 38px"></div><div class="sk" style="height: 38px"></div><div class="sk" style="height: 38px"></div><div class="sk" style="height: 38px"></div></div>
        </div>
        <div style="display: flex; flex-direction: column; gap: 14px"><div class="sk" style="width: 180px; height: 22px; margin-left: 4px"></div><div class="sk" style="height: 136px; border-radius: 20px"></div></div>
      </div>
    </sc-if>
"""
NEW = """    <sc-if value="{{ isNew }}" hint-placeholder-val="{{ false }}">
      <div style="display: flex; flex-direction: column; gap: 32px">
        """ + SALES.replace('FIGS', FIGS_ZERO) + """
        <div class="card" style="padding: 28px 24px; display: flex; flex-direction: column; align-items: center; gap: 12px; text-align: center">
          <span class="ms" aria-hidden="true" style="font-size: 36px; color: #52525B">point_of_sale</span>
          <span style="font-size: 17px; line-height: 22px; font-weight: 600">No sales yet today</span>
          <span style="font-size: 15px; line-height: 20px; color: #52525B">Sales show up here as your servers ring them up on the POS: totals, payment methods and each server's takings.</span>
          <button type="button" style="margin-top: 4px; height: 48px; border: 0; border-radius: 12px; background: #2563EB; color: #FFFFFF; padding: 0 20px; font-size: 15px; font-weight: 600">Add your products</button>
        </div>
      </div>
    </sc-if>
"""
DATA = """    <sc-if value="{{ hasData }}" hint-placeholder-val="{{ true }}">
      <div style="display: flex; flex-direction: column; gap: 32px">
        """ + SALES.replace('FIGS', FIGS_LIVE) + """

        <section aria-label="Payment methods" style="display: flex; flex-direction: column; gap: 14px">
          <h2 class="h2" style="padding: 0 4px">Payment methods</h2>
          """ + BLUE + """
        </section>

""" + servers + """
      </div>
    </sc-if>
"""
SCROLL = """  <div aria-hidden="true" style="position: absolute; left: -120px; top: -60px; width: 420px; height: 420px; transform: rotate(32deg); background: #F4F6FC; border-radius: 48px"></div>
  <div aria-hidden="true" style="position: absolute; right: -170px; top: 220px; width: 360px; height: 360px; transform: rotate(28deg); background: #E8ECF7; border-radius: 48px"></div>
  <div class="scroll" onScroll="{{ onScroll }}" style="position: absolute; inset: 0; overflow-y: auto; padding: 116px 16px 124px 16px; box-sizing: border-box; display: flex; flex-direction: column">
    <div style="display: flex; flex-direction: column; align-items: center; gap: 2px; text-align: center">
      <h1 style="margin: 0; font-size: 26px; line-height: 32px; font-weight: 400; letter-spacing: -0.015em">{{ greeting }}, <b style="font-weight: 700">{{ firstName }}</b></h1>
      <button type="button" onClick="{{ bizTap }}" aria-label="{{ bizAria }}" style="height: 40px; border: 0; background: transparent; color: #2563EB; display: flex; align-items: center; gap: 2px; padding: 0 8px; font-size: 15px; font-weight: 600"><span class="ms" aria-hidden="true" style="font-size: 18px; margin-right: 4px">storefront</span>{{ bizName }}<sc-if value="{{ multiBiz }}" hint-placeholder-val="{{ true }}"><span class="ms" aria-hidden="true" style="font-size: 20px">expand_more</span></sc-if></button>
    </div>
    <nav aria-label="Quick actions" style="margin-top: 16px; display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 4px">
      <sc-for list="{{ quick }}" as="q" hint-placeholder-count="4"><button type="button" onClick="{{ q.go }}" aria-label="{{ q.aria }}" class="qa"><span class="qa-c"><span class="ms" aria-hidden="true">{{ q.icon }}</span><sc-if value="{{ q.hasCount }}" hint-placeholder-val="{{ false }}"><span class="qbadge tnum" aria-hidden="true">{{ q.count }}</span></sc-if></span><span class="qa-t"><span>{{ q.a }}</span><span>{{ q.b }}</span></span></button></sc-for>
    </nav>
    <div style="margin-top: 28px; display: flex; flex-direction: column">
""" + LOADING + offline + error + NEW + DATA + """    </div>
  </div>

"""
a = s.index('  <div class="scroll" onScroll="{{ onScroll }}"')
b = s.index('  <sc-if value="{{ topFade }}"')
s = s[:a] + SCROLL + s[b:]

# top bar
a = s.index('  <div style="position: absolute; top: 54px; right: 8px; height: 48px;')
b = s.index('  <sc-if value="{{ isSettings }}"')
TOP = """  <div style="position: absolute; left: 0; right: 0; top: 54px; height: 56px; padding: 0 16px; display: grid; grid-template-columns: 100px minmax(0, 1fr) 100px; align-items: center; z-index: 3">
    <button type="button" onClick="{{ openSettings }}" aria-label="Settings, Aimable Nkurunziza" style="width: 48px; height: 48px; border: 0; border-radius: 24px; background: #FFFFFF; box-shadow: inset 0 0 0 2px #2563EB; color: #1D4ED8; font-size: 16px; font-weight: 700">AN</button>
    <span style="text-align: center; font-size: 17px; line-height: 22px; font-weight: 600">Home</span>
    <span style="display: flex; justify-content: flex-end; gap: 8px">
      <sc-if value="{{ showBell }}" hint-placeholder-val="{{ true }}"><button type="button" onClick="{{ openStock }}" aria-label="{{ bellLabel }}" class="wbtn"><span class="ms" aria-hidden="true">remove_shopping_cart</span><span class="rbadge tnum" aria-hidden="true">{{ stockCount }}</span></button></sc-if>
      <button type="button" onClick="{{ openSettings }}" aria-label="Settings" class="wbtn"><span class="ms" aria-hidden="true">settings</span></button>
    </span>
  </div>

"""
s = s[:a] + TOP + s[b:]

# tab bar with Orders raised in the middle
a = s.index('  <nav aria-label="Main"')
b = s.index('</nav>', a) + len('</nav>')
NAV = """  <nav aria-label="Main" style="position: absolute; left: 0; right: 0; bottom: 0; height: 88px; background: #FFFFFF; box-shadow: 0 -1px 0 #E5E7EB; display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); padding: 8px 4px 26px 4px; box-sizing: border-box; z-index: 3">
    <button type="button" aria-current="page" class="btab on"><span class="ms fill" aria-hidden="true">home</span>Home</button>
    <button type="button" class="btab"><span class="ms" aria-hidden="true">inventory_2</span>Inventory</button>
    <button type="button" aria-label="Orders" class="btab" style="position: relative; justify-content: flex-end"><span style="position: absolute; top: -30px; width: 64px; height: 64px; border-radius: 32px; background: #2563EB; color: #FFFFFF; box-shadow: 0 0 0 5px #FFFFFF, 0 8px 18px rgba(37,99,235,0.35); display: flex; align-items: center; justify-content: center"><span class="ms" aria-hidden="true" style="font-size: 28px">receipt_long</span></span><span style="color: #2563EB; font-weight: 700">Orders</span></button>
    <button type="button" class="btab"><span class="ms" aria-hidden="true">account_balance_wallet</span>Finance</button>
    <button type="button" class="btab"><span class="ms" aria-hidden="true">bar_chart</span>Reports</button>
  </nav>"""
s = s[:a] + NAV + s[b:]
rep('bottom: 102px; min-height: 52px; border-radius: 16px; background: #09090B', 'bottom: 104px; min-height: 52px; border-radius: 16px; background: #09090B')

# JS
rep("switching: false, toast: null, overlay: null, refreshed: false, scrolled: false", "switching: false, toast: null, overlay: null, refreshed: false, scrolled: false, hidden: false")
rep("  money(n) { return 'RWF ' + Math.round(n).toLocaleString('en-US'); }\n  num(n) { return Math.round(n).toLocaleString('en-US'); }",
    "  money(n) { return this.hideFigs ? 'RWF ••••••' : 'RWF ' + Math.round(n).toLocaleString('en-US'); }\n  num(n) { return this.hideFigs ? '••••••' : Math.round(n).toLocaleString('en-US'); }\n  flash(t) { clearTimeout(this.t4); this.setState({ toast: t }); this.t4 = setTimeout(() => this.setState({ toast: null }), 2600); }")
rep("  renderVals() {\n    const s = this.state;\n", "  renderVals() {\n    const s = this.state;\n    this.hideFigs = !!s.hidden;\n")
rep("componentWillUnmount() { [this.t1, this.t2, this.t3].forEach(clearTimeout); }", "componentWillUnmount() { [this.t1, this.t2, this.t3, this.t4].forEach(clearTimeout); }")
rep("    const modes = raw.modes.map((m, i) => {\n      const slot = SLOTS[i % SLOTS.length];\n      return {\n",
    "    const CARDS = ['linear-gradient(135deg, #2563EB 0%, #1D4ED8 100%)', 'linear-gradient(135deg, #1E40AF 0%, #1E3A8A 100%)', 'linear-gradient(135deg, #3F3F46 0%, #27272A 100%)', 'linear-gradient(135deg, #1D4ED8 0%, #172554 100%)', 'linear-gradient(135deg, #52525B 0%, #3F3F46 100%)', 'linear-gradient(135deg, #27272A 0%, #18181B 100%)'];\n    const modes = raw.modes.map((m, i) => {\n      const slot = SLOTS[i % SLOTS.length];\n      return {\n        bg: CARDS[i % CARDS.length],\n")
rep("      salesNum: this.num(sales), paidText:", "      salesNum: this.num(sales), salesText: this.money(sales), paidText:")
rep("      hasToast: !!s.toast, toast: s.toast || '',",
    """      hasToast: !!s.toast, toast: s.toast || '',
      greeting: 'Good evening', firstName: 'Aimable',
      salesTitle: def[0] === 'today' ? 'Today’s sales' : (def[0] === 'yesterday' ? 'Yesterday’s sales' : 'Sales'),
      hiddenStr: s.hidden ? 'true' : 'false', hideText: s.hidden ? 'Show figures' : 'Hide figures', eyeIcon: s.hidden ? 'visibility' : 'visibility_off',
      toggleHide: () => this.setState({ hidden: !s.hidden }),
      salesAria: 'Total sales, ' + this.money(sales) + '. Show breakdown', paidAria: 'Paid, ' + this.money(raw.paid) + '. Show breakdown', creditsAria: 'Credits, ' + this.money(raw.creditTotal) + '. Show breakdown',
      bizAria: biz.name + (single ? '' : '. Switch business'), bizTap: () => { if (!single) this.setState({ sheet: 'business' }); },
      quick: [['local_bar', 'Open', 'tabs', '5', 'Open tabs, 5', 'Opens Orders › Open'], ['add_shopping_cart', 'New', 'purchase', '', 'New purchase', 'Opens a new purchase in Inventory'], ['payments', 'Payment', 'made', '', 'Record a payment made', 'Opens a new payment made in Finance'], ['handshake', 'Client', 'loans', '', 'Client loans', 'Opens Reports › Client loans']].map(([icon, a, b, count, aria, msg]) => ({ icon, a, b, count, hasCount: !!count, aria, go: () => this.flash(msg) })),""")
open(p, 'w').write(s)
print('ok', len(s))
