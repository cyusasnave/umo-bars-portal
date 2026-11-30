import os, json

OUT = os.path.join(os.path.dirname(__file__), '..', 'umo-canvas9', 'project')
E = 'cubic-bezier(0.2,0.8,0.2,1)'
EI = 'cubic-bezier(0.4,0,1,1)'
SP = 'cubic-bezier(0.2,1.35,0.4,1)'
LIN = 'linear'
LOGO = '/_blob/190c78f80b9f420b8dec8e0d7f498af1'
DEMOS = []


def kf(name, steps):
    parts = []
    for st in steps:
        pct, css = st[0], st[1]
        ease = st[2] if len(st) > 2 else None
        body = css + (';animation-timing-function:' + ease if ease else '')
        parts.append('%s{%s}' % (pct if isinstance(pct, str) else ('%g%%' % pct), body))
    return '@keyframes %s{%s}\n' % (name, ''.join(parts))


def anim(name, L):
    return 'animation:%s %gs linear infinite' % (name, L)


def finger(name, L, pts):
    """pts: list of (pct, x, y, opacity, scale)"""
    steps = []
    for p, x, y, o, s in pts:
        steps.append((p, 'left:%dpx;top:%dpx;opacity:%g;transform:scale(%g)' % (x, y, o, s)))
    return kf(name, steps), '<span class="finger" aria-hidden="true" style="%s"></span>' % anim(name, L)


def topbar(title, right=''):
    # Orders is pushed from the Inventory tab, so it has a back button instead of the Umo mark
    lead = ('<span class="navback" style="margin-left: -2px"><span><span class="ms" aria-hidden="true">chevron_left</span></span></span>' if title == 'Orders'
            else '<img src="%s" alt="Umo" style="display: block; height: 40px; width: auto">' % LOGO)
    return ('<div class="topbar">%s'
            '<h1 style="margin: 0; text-align: center; font-size: 19px; line-height: 24px; font-weight: 600; letter-spacing: -0.01em">%s</h1>'
            '<span style="display: flex; justify-content: flex-end">%s</span></div>') % (lead, title, right)


TABS = [('home', 'Home'), ('inventory_2', 'Inventory'), ('account_balance_wallet', 'Finance'), ('shield_person', 'Admin'), ('bar_chart', 'Reports')]


def nav(active, styles=None):
    styles = styles or {}
    active = 'Inventory' if active == 'Orders' else active
    out = ['<nav aria-label="Main" class="nav" style="z-index: 6">']
    for icon, label in TABS:
        on = label == active
        st = styles.get(label, ('', ''))
        out.append('<span class="btab%s" style="%s"><span class="ms%s" aria-hidden="true" style="%s">%s</span>%s</span>' % (
            ' on' if on and not st[0] else '', st[0], ' fill' if on and not st[1] else '', st[1], icon, label))
    out.append('</nav>')
    return ''.join(out)


def row(title, meta, amount, extra_style='', chip=''):
    return ('<div class="orow" style="border-top: 1px solid #E4E4E7; %s"><span class="ogrid"><span class="oline"><span class="ot" style="flex: 1; min-width: 0">%s</span><span class="amt">%s</span></span>'
            '<span class="om tnum">%s</span>%s</span><span class="ms chev" aria-hidden="true">chevron_right</span></div>') % (extra_style, title, amount, meta, chip)


ORDERS = [('Kalisa’s table', 'No. 1058 · Jean · 6 items', 'RWF 14,500'), ('Table 4', 'No. 1057 · Claudine · 4 items', 'RWF 4,400'),
          ('Bar · Eric’s friends', 'No. 1055 · Eric · 8 items', 'RWF 15,000'), ('Terrace 2', 'No. 1052 · Jean · 5 items', 'RWF 9,500'),
          ('Mugisha’s group', 'No. 1031 · Claudine · 10 items', 'RWF 26,000')]


def orders_card(rows=ORDERS, first_style=''):
    html = '<div class="card" style="overflow: hidden">'
    for i, r in enumerate(rows):
        html += row(r[0], r[1], r[2], ('border-top: 0; ' if i == 0 else '') + (first_style if i == 0 else ''))
    return html + '</div>'


def segs(active='Open'):
    return ('<div class="gseg" style="margin: 0 -4px">' + ''.join('<span class="%s" style="display: flex; align-items: center; justify-content: center">%s</span>' % ('on' if s == active else '', s) for s in ['Open', 'Paid', 'Closed'])
            + '</div>')


def page(title, css, body, L):
    return '''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>%s</title>
<script src="./support.js"></script>
<link rel="stylesheet" href="motion.css">
</head>
<body>
<x-dc>
<helmet>
<link href="https://fonts.googleapis.com/css2?family=Inter:opsz,wght@14..32,400..800&family=Material+Symbols+Rounded:opsz,wght,FILL,GRAD@24,400..500,0..1,0&display=swap" rel="stylesheet">
<style>
body{margin:0}
%s</style>
</helmet>
<div class="screen">
  <div aria-hidden="true" class="shape1"></div>
  <div aria-hidden="true" class="shape2"></div>
%s
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview":{"width":393,"height":852}}'>
class Component extends DCLogic {
  renderVals() { return {}; }
}
</script>
</body>
</html>
''' % (title, css, body)


def demo(file, title, L, css, body):
    DEMOS.append((file, title))
    open(os.path.join(OUT, file), 'w').write(page(title, css, body, L))


# ---------- D01 push and back ----------
L = 6
css = ''
css += kf('pA', [(0, 'transform:translateX(0)'), (20, 'transform:translateX(0)', E), (25, 'transform:translateX(-30%)'), (66, 'transform:translateX(-30%)', LIN), (76, 'transform:translateX(-10.5%)', E), (80, 'transform:translateX(0)'), (100, 'transform:translateX(0)')])
css += kf('pDim', [(0, 'opacity:0'), (20, 'opacity:0', E), (25, 'opacity:1'), (66, 'opacity:1', LIN), (76, 'opacity:0.35', E), (80, 'opacity:0'), (100, 'opacity:0')])
css += kf('pB', [(0, 'transform:translateX(100%)'), (20, 'transform:translateX(100%)', E), (25, 'transform:translateX(0)'), (66, 'transform:translateX(0)', LIN), (76, 'transform:translateX(65%)', E), (80, 'transform:translateX(100%)'), (100, 'transform:translateX(100%)')])
css += kf('pRow', [(0, 'background-color:rgba(226,232,240,0)'), (14, 'background-color:rgba(226,232,240,0)'), (15, 'background-color:rgba(226,232,240,1)'), (22, 'background-color:rgba(226,232,240,1)'), (24, 'background-color:rgba(226,232,240,0)'), (100, 'background-color:rgba(226,232,240,0)')])
fk, fh = finger('pF', L, [(0, 200, 205, 0, 1), (11, 200, 205, 0, 1), (12, 200, 205, 1, 1), (15, 200, 205, 1, 0.82), (19, 200, 205, 1, 1), (22, 200, 205, 0, 1), (64, 14, 430, 0, 1), (66, 14, 430, 1, 1), (76, 270, 430, 1, 1), (78, 270, 430, 0, 1), (100, 270, 430, 0, 1)])
css += fk
body = '''  <div class="layer" style="%s">
    <div style="position: absolute; inset: 0; padding: 124px 16px 0 16px; display: flex; flex-direction: column; gap: 14px">%s%s</div>
    %s
    <div style="position: absolute; inset: 0; background: rgba(15,23,42,0.08); opacity: 0; %s"></div>
  </div>
  <div class="layer" style="background: #EEF1F9; box-shadow: -10px 0 28px rgba(15,23,42,0.10); transform: translateX(100%%); %s">
    <div aria-hidden="true" class="shape1"></div>
    <div style="position: absolute; inset: 0; padding: 114px 16px 0 16px; display: flex; flex-direction: column; gap: 14px">
      <div style="padding: 0 4px; display: flex; flex-direction: column; gap: 8px"><h1 style="margin: 0; font-size: 34px; line-height: 41px; font-weight: 700; letter-spacing: -0.022em">Kalisa’s table</h1><span style="display: flex; gap: 6px"><span class="chip" style="background: #EFF6FF; color: #1D4ED8">Open</span><span class="tnum" style="font-size: 15px; color: #52525B">No. 1058 · Jean · 21:14</span></span></div>
      <div class="card" style="padding: 16px; display: flex; flex-direction: column; gap: 2px"><span class="tnum" style="font-size: 34px; line-height: 41px; font-weight: 700"><span style="font-size: 20px; font-weight: 600; color: #52525B">RWF</span> 14,500</span><span style="font-size: 15px; color: #52525B">6 items · not paid yet</span></div>
      <div class="card" style="overflow: hidden">%s%s%s</div>
    </div>
    <div class="pushbar"><span class="navback"><span><span class="ms" aria-hidden="true">chevron_left</span></span></span></div>
  </div>
  %s
  %s
''' % (anim('pA', L), topbar('Orders', '<span class="wbtn"><span class="ms" aria-hidden="true">group</span></span>'), segs(),
       '<div style="position: absolute; left: 16px; right: 16px; top: 180px"><div class="card" style="overflow: hidden">' + row(ORDERS[0][0], ORDERS[0][1], ORDERS[0][2], 'border-top: 0; ' + anim('pRow', L)) + ''.join(row(*r) for r in ORDERS[1:]) + '</div></div>',
       anim('pDim', L), anim('pB', L),
       '<div class="kv tnum"><span>2 × Primus 72cl</span><span>RWF 3,000</span></div>', '<div class="kv tnum" style="border-top: 1px solid #E4E4E7"><span>2 × Brochettes</span><span>RWF 6,000</span></div>', '<div class="kv tnum" style="border-top: 1px solid #E4E4E7"><span>2 × Fanta</span><span>RWF 2,000</span></div>',
       nav('Orders'), fh)
demo('Push.dc.html', 'Push and back', L, css, body)

# ---------- D02 tab switch ----------
L = 6
css = ''
css += kf('tH', [(0, 'opacity:1;transform:translateY(0)'), (25, 'opacity:1;transform:translateY(0)', EI), (26.25, 'opacity:0;transform:translateY(0)'), (71.25, 'opacity:0;transform:translateY(6px)', E), (73.75, 'opacity:1;transform:translateY(0)'), (100, 'opacity:1;transform:translateY(0)')])
css += kf('tO', [(0, 'opacity:0;transform:translateY(6px)'), (26.25, 'opacity:0;transform:translateY(6px)', E), (28.75, 'opacity:1;transform:translateY(0)'), (70, 'opacity:1;transform:translateY(0)', EI), (71.25, 'opacity:0;transform:translateY(0)'), (100, 'opacity:0;transform:translateY(0)')])
css += kf('tHc', [(0, 'color:#2563EB;font-weight:600'), (25, 'color:#2563EB;font-weight:600', E), (27.5, 'color:#64748B;font-weight:500'), (70, 'color:#64748B;font-weight:500', E), (72.5, 'color:#2563EB;font-weight:600'), (100, 'color:#2563EB;font-weight:600')])
css += kf('tOc', [(0, 'color:#64748B;font-weight:500'), (25, 'color:#64748B;font-weight:500', E), (27.5, 'color:#2563EB;font-weight:600'), (70, 'color:#2563EB;font-weight:600', E), (72.5, 'color:#64748B;font-weight:500'), (100, 'color:#64748B;font-weight:500')])
css += kf('tHi', [(0, "font-variation-settings:'FILL' 1,'wght' 400,'GRAD' 0,'opsz' 24"), (25, "font-variation-settings:'FILL' 1,'wght' 400,'GRAD' 0,'opsz' 24", E), (27.5, "font-variation-settings:'FILL' 0,'wght' 400,'GRAD' 0,'opsz' 24"), (70, "font-variation-settings:'FILL' 0,'wght' 400,'GRAD' 0,'opsz' 24", E), (72.5, "font-variation-settings:'FILL' 1,'wght' 400,'GRAD' 0,'opsz' 24"), (100, "font-variation-settings:'FILL' 1,'wght' 400,'GRAD' 0,'opsz' 24")])
css += kf('tOi', [(0, "font-variation-settings:'FILL' 0,'wght' 400,'GRAD' 0,'opsz' 24"), (25, "font-variation-settings:'FILL' 0,'wght' 400,'GRAD' 0,'opsz' 24", E), (27.5, "font-variation-settings:'FILL' 1,'wght' 400,'GRAD' 0,'opsz' 24"), (70, "font-variation-settings:'FILL' 1,'wght' 400,'GRAD' 0,'opsz' 24", E), (72.5, "font-variation-settings:'FILL' 0,'wght' 400,'GRAD' 0,'opsz' 24"), (100, "font-variation-settings:'FILL' 0,'wght' 400,'GRAD' 0,'opsz' 24")])
fk, fh = finger('tF', L, [(0, 120, 798, 0, 1), (22, 120, 798, 0, 1), (23, 120, 798, 1, 1), (25, 120, 798, 1, 0.82), (27, 120, 798, 1, 1), (29, 120, 798, 0, 1), (67, 40, 798, 0, 1), (68, 40, 798, 1, 1), (70, 40, 798, 1, 0.82), (72, 40, 798, 1, 1), (74, 40, 798, 0, 1), (100, 40, 798, 0, 1)])
css += fk
QPLUS = '<span class="qplus" aria-hidden="true"><span class="ms">add</span></span>'
INV_ROWS = [('receipt_long', 'Orders', '5 open'), ('inventory_2', 'Products', ''), ('shopping_cart', 'Purchases', ''), ('assignment_return', 'Supplier returns', ''), ('fact_check', 'Stock adjustments', ''), ('heart_broken', 'Damages', ''), ('report', 'Thefts and losses', '')]


def inventory_hub():
    qa = ''.join('<span class="qa" style="flex: 0 0 calc(25%% - 3px)"><span class="qa-c"><span class="ms" aria-hidden="true">%s</span>%s</span><span class="qa-t"><span>%s</span><span>%s</span></span></span>' % (i, QPLUS, 'Record' if t == 'damage' else 'New', t)
                 for i, t in [('inventory_2', 'product'), ('shopping_cart', 'purchase'), ('fact_check', 'adjustment'), ('heart_broken', 'damage')])
    rows = ''.join('<div class="row" style="border-top: %s; min-height: 56px"><span class="mtile" aria-hidden="true" style="background: #F4F4F5; color: #3F3F46"><span class="ms">%s</span></span><span class="ot" style="flex: 1; min-width: 0">%s</span>%s<span class="ms chev" aria-hidden="true">chevron_right</span></div>'
                   % ('0' if k == 0 else '1px solid #E4E4E7', i, t, '<span class="tnum" style="font-size: 15px; color: #52525B">%s</span>' % n if n else '') for k, (i, t, n) in enumerate(INV_ROWS))
    return '<div style="display: flex; justify-content: center; gap: 4px">%s</div><div class="card" style="margin-top: 18px; overflow: hidden">%s</div>' % (qa, rows)


FIGS = [('trending_up', '#15803D', 'Total sales', 'RWF 1,284,500'), ('account_balance_wallet', '#15803D', 'Paid', 'RWF 1,113,000'), ('credit_card', '#B45309', 'Credits', 'RWF 213,500'), ('handshake', '#2563EB', 'Credit payments', 'RWF 42,000')]


def sales_card(title='Today’s sales', figs=FIGS, extra=''):
    chev = lambda l: '<span class="ms fchev" aria-hidden="true">chevron_right</span>' if l in ('Total sales', 'Paid', 'Credits') else ''
    g = ''.join('<div class="fig"><span class="l"><span class="ms" aria-hidden="true" style="color: %s">%s</span>%s%s</span><span class="v">%s</span></div>' % (c, i, l, chev(l), v) for i, c, l, v in figs)
    return ('<section class="card"><div style="padding: 18px 20px 14px 20px"><h2 class="h2" style="font-size: 20px; line-height: 25px">%s</h2></div>'
            '<div aria-hidden="true" style="margin: 0 16px; border-top: 1.5px dashed #D4D8E3"></div>'
            '<div class="tnum" style="padding: 12px; display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 6px 4px">%s</div>%s</section>') % (title, g, extra)


body = '''  <div class="layer" style="%s">
    %s
    <div style="position: absolute; inset: 0; padding: 124px 16px 0 16px; display: flex; flex-direction: column; gap: 16px">
      <div style="text-align: center; font-size: 26px; line-height: 32px; letter-spacing: -0.02em">Good evening, <b>Aimable</b></div>
      <span class="periodbtn tnum" style="align-self: flex-end">Today · Sat 28/11<span class="ms" aria-hidden="true">expand_more</span></span>
      %s
    </div>
  </div>
  <div class="layer" style="opacity: 0; %s">
    %s
    <div style="position: absolute; inset: 0; padding: 132px 16px 0 16px; display: flex; flex-direction: column">%s</div>
  </div>
  %s
  %s
''' % (anim('tH', L), topbar('Home', '<span class="wbtn"><span class="ms" aria-hidden="true">settings</span></span>'), sales_card(),
       anim('tO', L), topbar('Inventory'), inventory_hub(),
       nav('Home', {'Home': (anim('tHc', L), anim('tHi', L)), 'Inventory': (anim('tOc', L), anim('tOi', L))}), fh)
demo('TabSwitch.dc.html', 'Switching tabs', L, css, body)

# ---------- D03 sheet ----------
L = 7
css = ''
css += kf('sScrim', [(0, 'opacity:0'), (10, 'opacity:0', E), (13.5, 'opacity:1'), (70, 'opacity:1', LIN), (75, 'opacity:0.62', EI), (78.5, 'opacity:0'), (100, 'opacity:0')])
css += kf('sSheet', [(0, 'transform:translateY(100%)'), (10, 'transform:translateY(100%)', E), (15, 'transform:translateY(45%)'), (38, 'transform:translateY(45%)', LIN), (46, 'transform:translateY(0)'), (70, 'transform:translateY(0)', LIN), (75, 'transform:translateY(30%)', EI), (78.5, 'transform:translateY(100%)'), (100, 'transform:translateY(100%)')])
fk, fh = finger('sF', L, [(0, 356, 192, 0, 1), (7, 356, 192, 0, 1), (8, 356, 192, 1, 1), (10, 356, 192, 1, 0.82), (12, 356, 192, 0, 1), (35, 196, 431, 0, 1), (37, 196, 431, 1, 1), (38, 196, 431, 1, 1), (46, 196, 76, 1, 1), (48, 196, 76, 0, 1), (68, 196, 76, 0, 1), (69, 196, 76, 1, 1), (70, 196, 76, 1, 1), (75, 196, 312, 1, 1), (76.5, 196, 330, 0, 1), (100, 196, 330, 0, 1)])
css += fk


def chips(label, opts, on):
    return ('<section style="display: flex; flex-direction: column; gap: 8px"><div class="sech caps"><span>%s</span></div><div class="qchips" style="margin: 0; padding: 2px 0; flex-wrap: wrap">' % label
            + ''.join('<span class="opt%s">%s%s</span>' % (' on' if o == on else '', '<span class="ms" aria-hidden="true">check</span>' if o == on else '', o) for o in opts) + '</div></section>')


body = '''  <div class="layer">
    %s
    <div style="position: absolute; inset: 0; padding: 124px 16px 0 16px; display: flex; flex-direction: column; gap: 14px">
      %s
      <div style="display: flex; gap: 8px; align-items: center"><span class="search" style="flex: 1; min-width: 0"><span class="ms" aria-hidden="true" style="font-size: 22px">search</span><span style="color: #71717A; font-size: 17px">Search tab, number or server</span></span><span class="gbtn"><span class="ms" aria-hidden="true">tune</span></span></div>
      %s
    </div>
  </div>
  %s
  <div class="scrim" style="opacity: 0; z-index: 7; %s"></div>
  <div class="sheet" style="top: 64px; max-height: none; z-index: 8; transform: translateY(100%%); %s">
    <div class="grab"><span></span></div>
    <div class="shead"><span class="stitle">Filter orders</span><span class="xbtn"><span><span class="ms" aria-hidden="true" style="font-size: 20px">close</span></span></span></div>
    <div class="sbody" style="gap: 22px">%s%s%s
      <span class="btn pri" style="margin-top: 6px">Show 24 orders</span>
    </div>
  </div>
  %s
''' % (topbar('Orders', '<span class="wbtn"><span class="ms" aria-hidden="true">group</span></span>'), segs(), orders_card(ORDERS[:4]), nav('Orders'),
       anim('sScrim', L), anim('sSheet', L), chips('Server', ['Any', 'Jean', 'Claudine', 'Eric'], 'Jean'), chips('Payment mode', ['Any', 'Cash', 'MoMo', 'Card'], 'Any'), chips('Category', ['Any', 'Bar', 'Kitchen', 'Soft drinks'], 'Any'), fh)
demo('Sheet.dc.html', 'Sheet: open, expand, close', L, css, body)

# ---------- D04 full-screen form ----------
L = 7
css = ''
css += kf('fForm', [(0, 'transform:translateY(100%)'), (12, 'transform:translateY(100%)', E), (17, 'transform:translateY(0)'), (72, 'transform:translateY(0)', EI), (75.6, 'transform:translateY(100%)'), (100, 'transform:translateY(100%)')])
css += kf('fKbd', [(0, 'transform:translateY(100%)'), (31, 'transform:translateY(100%)', E), (34.6, 'transform:translateY(0)'), (60, 'transform:translateY(0)', EI), (63.6, 'transform:translateY(100%)'), (100, 'transform:translateY(100%)')])
css += kf('fCta', [(0, 'transform:translateY(0)'), (31, 'transform:translateY(0)', E), (34.6, 'transform:translateY(-291px)'), (60, 'transform:translateY(-291px)', EI), (63.6, 'transform:translateY(0)'), (100, 'transform:translateY(0)')])
css += kf('fFocus', [(0, 'box-shadow:inset 0 0 0 1px #A1A1AA'), (30, 'box-shadow:inset 0 0 0 1px #A1A1AA', E), (32, 'box-shadow:inset 0 0 0 2px #2563EB'), (60, 'box-shadow:inset 0 0 0 2px #2563EB', E), (62, 'box-shadow:inset 0 0 0 1px #A1A1AA'), (100, 'box-shadow:inset 0 0 0 1px #A1A1AA')])
vals = ['amount', '1', '18', '185', '1,850', '18,500']
times = [0, 38, 41, 44, 47, 50]
amt_spans = ''
for i, v in enumerate(vals):
    a = times[i]; b = times[i + 1] if i + 1 < len(vals) else 100.0
    name = 'fV%d' % i
    st = [(0, 'opacity:%d' % (1 if i == 0 else 0))]
    if i > 0:
        st.append((a - 0.01, 'opacity:0')); st.append((a, 'opacity:1'))
    if b < 100:
        st.append((b - 0.01, 'opacity:1')); st.append((b, 'opacity:0'))
    st.append((100, 'opacity:%d' % (1 if b >= 100 else 0)))
    css += kf(name, st)
    amt_spans += '<span style="position: absolute; left: 0; top: 0; %s%s">%s</span>' % ('color: #A1A1AA; ' if i == 0 else '', anim(name, L), v)
css += kf('fL1', [(0, 'opacity:1'), (50, 'opacity:1', E), (52, 'opacity:0'), (100, 'opacity:0')])
css += kf('fL2', [(0, 'opacity:0'), (50, 'opacity:0', E), (52, 'opacity:1'), (100, 'opacity:1')])
fk, fh = finger('fF', L, [(0, 60, 186, 0, 1), (9, 60, 186, 0, 1), (10, 60, 186, 1, 1), (12, 60, 186, 1, 0.82), (14, 60, 186, 0, 1), (27, 196, 232, 0, 1), (28, 196, 232, 1, 1), (30, 196, 232, 1, 0.82), (32, 196, 232, 0, 1), (36, 67, 635, 0, 1), (37, 67, 635, 1, 1), (38, 67, 635, 1, 0.85), (40, 196, 743, 1, 1), (41, 196, 743, 1, 0.85), (43, 196, 689, 1, 1), (44, 196, 689, 1, 0.85), (46, 196, 797, 1, 1), (47, 196, 797, 1, 0.85), (49, 196, 797, 1, 1), (50, 196, 797, 1, 0.85), (52, 196, 797, 0, 1), (56, 358, 583, 0, 1), (57, 358, 583, 1, 1), (59, 358, 583, 1, 0.82), (61, 358, 583, 0, 1), (68, 42, 82, 0, 1), (69, 42, 82, 1, 1), (71, 42, 82, 1, 0.82), (73, 42, 82, 0, 1), (100, 42, 82, 0, 1)])
css += fk
QA = [('north_east', 'Payment', 'made'), ('south_west', 'Payment', 'received'), ('sync_alt', 'Money', 'transfer'), ('account_balance', 'New', 'account')]
qa = ''.join('<span class="qa"><span class="qa-c"><span class="ms" aria-hidden="true">%s</span></span><span class="qa-t"><span>%s</span><span>%s</span></span></span>' % q for q in QA)
KS = 'height: 48px; background: #FFFFFF; border-radius: 6px; display: flex; align-items: center; justify-content: center; font-size: 24px; color: #0F172A; box-shadow: 0 1px 0 rgba(0,0,0,0.25)'
keys = ''.join('<span style="%s">%s</span>' % (KS, k) for k in ['1', '2', '3', '4', '5', '6', '7', '8', '9']) + '<span></span><span style="%s">0</span><span style="%s; background: transparent; box-shadow: none"><span class="ms" aria-hidden="true">backspace</span></span>' % (KS, KS)
body = '''  <div class="layer">
    %s
    <div style="position: absolute; inset: 0; padding: 132px 16px 0 16px; display: flex; flex-direction: column; gap: 30px">
      <div style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 4px">%s</div>
      <div style="display: flex; flex-direction: column; gap: 10px"><h2 class="h2" style="padding-left: 4px">Payments</h2><div class="card" style="overflow: hidden"><div class="row" style="min-height: 56px"><span class="mtile" style="background: #F4F4F5; color: #3F3F46"><span class="ms" aria-hidden="true">north_east</span></span><span class="ot" style="flex: 1">Payments made</span><span class="ms chev" aria-hidden="true">chevron_right</span></div><div class="row" style="min-height: 56px; border-top: 1px solid #E4E4E7"><span class="mtile" style="background: #F4F4F5; color: #3F3F46"><span class="ms" aria-hidden="true">south_west</span></span><span class="ot" style="flex: 1">Payments received</span><span class="ms chev" aria-hidden="true">chevron_right</span></div></div></div>
    </div>
  </div>
  %s
  <div class="layer" style="z-index: 7; background: #EEF1F9; transform: translateY(100%%); box-shadow: 0 -10px 30px rgba(15,23,42,0.10); %s">
    <div style="position: absolute; left: 0; right: 0; top: 54px; height: 56px; padding: 0 16px; display: grid; grid-template-columns: 90px minmax(0, 1fr) 90px; align-items: center"><span style="color: #2563EB; font-size: 17px">Cancel</span><span style="text-align: center; font-size: 17px; font-weight: 600">Payment made</span><span></span></div>
    <div style="position: absolute; inset: 0; padding: 124px 16px 0 16px; display: flex; flex-direction: column; gap: 14px">
      <div class="mfld" style="%s"><span class="ml">Amount</span><span class="mrow"><span class="mcur">RWF</span><span class="tnum" style="position: relative; flex: 1; height: 28px; font-size: 20px; line-height: 28px; font-weight: 600">%s</span></span></div>
      <div class="pick"><span class="ms" aria-hidden="true" style="font-size: 22px; color: #71717A">account_balance_wallet</span><span style="flex: 1; display: flex; flex-direction: column; gap: 2px"><span class="pl">Paid from</span><span class="pv">Cash</span><span class="pb">RWF 1,200,000</span></span><span class="ms chev" aria-hidden="true">chevron_right</span></div>
      <div class="pick"><span class="ms" aria-hidden="true" style="font-size: 22px; color: #71717A">calendar_today</span><span style="flex: 1; display: flex; flex-direction: column; gap: 2px"><span class="pl">Date</span><span class="pv">Today · Sat 28/11</span></span><span class="ms chev" aria-hidden="true">chevron_right</span></div>
    </div>
    <div class="stickybar" style="position: absolute; left: 0; right: 0; bottom: 0; %s"><span class="btn pri" style="position: relative"><span style="%s">Save payment</span><span class="tnum" style="position: absolute; %s">Save payment · RWF 18,500</span></span></div>
    <div style="position: absolute; left: 0; right: 0; bottom: 0; height: 291px; background: #D1D5DB; z-index: 8; transform: translateY(100%%); %s"><div style="height: 44px; background: #F3F4F6; display: flex; align-items: center; justify-content: flex-end; padding: 0 16px; color: #2563EB; font-size: 17px; font-weight: 600; box-shadow: inset 0 0.5px 0 #C7CBD1">Done</div><div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 6px; padding: 6px 6px 30px 6px; box-sizing: border-box; width: 100%%">%s</div></div>
  </div>
  %s
''' % (topbar('Finance'), qa, nav('Finance'), anim('fForm', L), anim('fFocus', L), amt_spans, anim('fCta', L), anim('fL1', L), anim('fL2', L), anim('fKbd', L), keys, fh)
demo('FullScreenForm.dc.html', 'Full-screen form and keyboard', L, css, body)

# ---------- D05 large title ----------
L = 6
css = ''
css += kf('lC', [(0, 'transform:translateY(0)'), (20, 'transform:translateY(0)', 'cubic-bezier(0.25,0.6,0.3,1)'), (45, 'transform:translateY(-180px)'), (70, 'transform:translateY(-180px)', 'cubic-bezier(0.25,0.6,0.3,1)'), (85, 'transform:translateY(0)'), (100, 'transform:translateY(0)')])
css += kf('lBig', [(0, 'opacity:1'), (28, 'opacity:1', LIN), (34, 'opacity:0'), (76, 'opacity:0', LIN), (82, 'opacity:1'), (100, 'opacity:1')])
css += kf('lSmall', [(0, 'opacity:0;transform:translateY(4px)'), (32, 'opacity:0;transform:translateY(4px)', E), (35, 'opacity:1;transform:translateY(0)'), (74, 'opacity:1;transform:translateY(0)', EI), (77, 'opacity:0;transform:translateY(4px)'), (100, 'opacity:0;transform:translateY(4px)')])
css += kf('lFade', [(0, 'opacity:0'), (24, 'opacity:0', E), (28, 'opacity:1'), (80, 'opacity:1', E), (84, 'opacity:0'), (100, 'opacity:0')])
fk, fh = finger('lF', L, [(0, 196, 620, 0, 1), (18, 196, 620, 0, 1), (20, 196, 620, 1, 1), (45, 196, 440, 1, 1), (47, 196, 440, 0, 1), (68, 196, 360, 0, 1), (70, 196, 360, 1, 1), (85, 196, 540, 1, 1), (87, 196, 540, 0, 1), (100, 196, 540, 0, 1)])
css += fk
PM = [('Staff wages', 'PM-0412 · Bank of Kigali · 10:05', 'RWF 210,000'), ('Water bill', 'PM-0411 · MoMo · 09:12', 'RWF 35,000'), ('Cleaning supplies', 'PM-0409 · Cash · 16:48', 'RWF 42,000'), ('Ice and lemons', 'PM-0408 · Cash · 15:20', 'RWF 18,500'), ('Generator fuel', 'PM-0407 · Cash · 11:02', 'RWF 32,000'), ('Gas refill', 'PM-0405 · MoMo · 09:40', 'RWF 24,000'), ('Security', 'PM-0402 · Cash · 08:15', 'RWF 15,000'), ('Napkins', 'PM-0401 · Cash · 08:02', 'RWF 6,000')]
body = '''  <div class="layer">
    <div style="position: absolute; left: 16px; right: 16px; top: 114px; display: flex; flex-direction: column; gap: 14px; %s">
      <h1 class="bigtitle" style="%s">Payments made</h1>
      <span class="periodbtn tnum">This week · 29/11 – 5/12<span class="ms" aria-hidden="true">expand_more</span></span>
      <div class="card" style="overflow: hidden">%s</div>
    </div>
    <div class="topfade" style="opacity: 0; %s"></div>
    <div class="pushbar"><span class="navback"><span><span class="ms" aria-hidden="true">chevron_left</span></span></span><span style="position: absolute; left: 0; right: 0; text-align: center; font-size: 17px; font-weight: 600; pointer-events: none; opacity: 0; %s">Payments made</span><span class="wbtn" style="margin-right: 8px"><span class="ms" aria-hidden="true">add</span></span></div>
  </div>
  %s
  %s
''' % (anim('lC', L), anim('lBig', L), ''.join(row(t, m, a, 'border-top: 0' if i == 0 else '') for i, (t, m, a) in enumerate(PM)), anim('lFade', L), anim('lSmall', L), nav('Finance'), fh)
demo('LargeTitle.dc.html', 'Large title on scroll', L, css, body)

# ---------- D06 loading + pull to refresh ----------
L = 7
css = ''
css += kf('dSk', [(0, 'opacity:1'), (8.5, 'opacity:0.5', 'ease-in-out'), (17, 'opacity:1', 'ease-in-out'), (25.5, 'opacity:0.5', 'ease-in-out'), (34, 'opacity:1', 'ease-in-out'), (35, 'opacity:1', E), (38, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
rows_html = ''
for i, r in enumerate(ORDERS):
    s = 35 + i * 0.43
    css += kf('dR%d' % i, [(0, 'opacity:0;transform:translateY(6px)'), (s, 'opacity:0;transform:translateY(6px)', E), (s + 2.86, 'opacity:1;transform:translateY(0)'), (99.9, 'opacity:1;transform:translateY(0)'), (100, 'opacity:0;transform:translateY(6px)')])
    rows_html += '<div style="%s">%s</div>' % (anim('dR%d' % i, L), row(r[0], r[1], r[2], 'border-top: 0' if i == 0 else ''))
css += kf('dPull', [(0, 'transform:translateY(0)'), (58, 'transform:translateY(0)', LIN), (66, 'transform:translateY(72px)'), (80, 'transform:translateY(72px)', E), (84.3, 'transform:translateY(0)'), (100, 'transform:translateY(0)')])
css += kf('dSpin', [(0, 'opacity:0;transform:rotate(0deg) scale(0.6)'), (59, 'opacity:0;transform:rotate(0deg) scale(0.6)', E), (64, 'opacity:1;transform:rotate(180deg) scale(1)', LIN), (82, 'opacity:1;transform:rotate(1260deg) scale(1)', E), (84.3, 'opacity:0;transform:rotate(1350deg) scale(0.6)'), (100, 'opacity:0;transform:rotate(1350deg) scale(0.6)')])
fk, fh = finger('dF', L, [(0, 196, 300, 0, 1), (56, 196, 300, 0, 1), (58, 196, 300, 1, 1), (66, 196, 372, 1, 1), (67.5, 196, 372, 0, 1), (100, 196, 372, 0, 1)])
css += fk
sk = ''.join('<div style="height: 71px; box-sizing: border-box; padding: 16px; border-top: %s; display: flex; flex-direction: column; gap: 9px"><span style="display: flex; justify-content: space-between"><span style="width: %dpx; height: 14px; border-radius: 7px; background: #E4E7EC"></span><span style="width: 80px; height: 14px; border-radius: 7px; background: #E4E7EC"></span></span><span style="width: %dpx; height: 12px; border-radius: 6px; background: #EEF0F3"></span></div>' % ('0' if i == 0 else '1px solid #F1F3F6', 130 - i * 9, 180 - i * 12) for i in range(5))
body = '''  <div class="layer">
    %s
    <span style="position: absolute; left: 50%%; top: 150px; width: 28px; height: 28px; margin-left: -14px; border-radius: 14px; border: 3px solid #CBD5E1; border-top-color: #2563EB; box-sizing: border-box; z-index: 2; opacity: 0; %s"></span>
    <div style="position: absolute; inset: 0; padding: 124px 16px 0 16px; display: flex; flex-direction: column; gap: 14px; %s">
      %s
      <div style="position: relative">
        <div class="card" style="overflow: hidden">%s</div>
        <div class="card" style="position: absolute; left: 0; right: 0; top: 0; overflow: hidden; %s">%s</div>
      </div>
    </div>
  </div>
  %s
  %s
''' % (topbar('Orders', '<span class="wbtn"><span class="ms" aria-hidden="true">group</span></span>'), anim('dSpin', L), anim('dPull', L), segs(), rows_html, anim('dSk', L), sk, nav('Orders'), fh)
demo('Loading.dc.html', 'Loading and pull to refresh', L, css, body)

# ---------- D07 figures change ----------
L = 6
css = ''
FIGS2 = ['RWF 986,000', 'RWF 842,500', 'RWF 143,500', 'RWF 28,000']
figs_html = ''
for i, (ic, col, lab, v1) in enumerate(FIGS):
    s = 22 + i * 0.5
    css += kf('gO%d' % i, [(0, 'opacity:1;transform:translateY(0)'), (s, 'opacity:1;transform:translateY(0)', EI), (s + 1.67, 'opacity:0;transform:translateY(-4px)'), (70 + i * 0.5, 'opacity:0;transform:translateY(4px)', E), (72.17 + i * 0.5 + 0.5, 'opacity:1;transform:translateY(0)'), (100, 'opacity:1;transform:translateY(0)')])
    css += kf('gN%d' % i, [(0, 'opacity:0;transform:translateY(4px)'), (s + 1.67, 'opacity:0;transform:translateY(4px)', E), (s + 4.17, 'opacity:1;transform:translateY(0)'), (68 + i * 0.5, 'opacity:1;transform:translateY(0)', EI), (69.67 + i * 0.5, 'opacity:0;transform:translateY(-4px)'), (100, 'opacity:0;transform:translateY(-4px)')])
    figs_html += ('<div class="fig"><span class="l"><span class="ms" aria-hidden="true" style="color: %s">%s</span>%s</span><span class="v" style="position: relative; display: block; height: 26px"><span style="position: absolute; left: 0; top: 0; %s">%s</span><span style="position: absolute; left: 0; top: 0; opacity: 0; %s">%s</span></span></div>'
                  % (col, ic, lab, anim('gO%d' % i, L), v1, anim('gN%d' % i, L), FIGS2[i]))
css += kf('gA', [(0, 'opacity:1'), (21, 'opacity:1', EI), (22.5, 'opacity:0'), (69, 'opacity:0', E), (71.5, 'opacity:1'), (100, 'opacity:1')])
css += kf('gB', [(0, 'opacity:0'), (22.5, 'opacity:0', E), (25, 'opacity:1'), (67.5, 'opacity:1', EI), (69, 'opacity:0'), (100, 'opacity:0')])
fk, fh = finger('gF', L, [(0, 300, 196, 0, 1), (16, 300, 196, 0, 1), (17, 300, 196, 1, 1), (19, 300, 196, 1, 0.82), (21, 300, 196, 0, 1), (100, 300, 196, 0, 1)])
css += fk
body = '''  <div class="layer">
    %s
    <div style="position: absolute; inset: 0; padding: 124px 16px 0 16px; display: flex; flex-direction: column; gap: 16px">
      <div style="text-align: center; font-size: 26px; line-height: 32px; letter-spacing: -0.02em">Good evening, <b>Aimable</b></div>
      <span class="periodbtn tnum" style="align-self: flex-end; position: relative; width: 240px; justify-content: flex-end"><span style="position: absolute; right: 26px; %s">Today · Sat 28/11</span><span style="position: absolute; right: 26px; opacity: 0; %s">Yesterday · Fri 27/11</span><span class="ms" aria-hidden="true">expand_more</span></span>
      <section class="card"><div style="padding: 18px 20px 14px 20px; position: relative; height: 25px"><h2 class="h2" style="position: absolute; font-size: 20px; line-height: 25px; %s">Today’s sales</h2><h2 class="h2" style="position: absolute; font-size: 20px; line-height: 25px; opacity: 0; %s">Yesterday’s sales</h2></div><div aria-hidden="true" style="margin: 0 16px; border-top: 1.5px dashed #D4D8E3"></div><div class="tnum" style="padding: 12px; display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 6px 4px">%s</div></section>
    </div>
  </div>
  %s
  %s
''' % (topbar('Home', '<span class="wbtn"><span class="ms" aria-hidden="true">settings</span></span>'), anim('gA', L), anim('gB', L), anim('gA', L), anim('gB', L), figs_html, nav('Home'), fh)
demo('FiguresChange.dc.html', 'Figures change with the period', L, css, body)

# ---------- D08 list changes ----------
L = 7
css = ''
css += kf('nPill', [(0, 'opacity:0;transform:translateY(-16px)'), (12, 'opacity:0;transform:translateY(-16px)', E), (15.6, 'opacity:1;transform:translateY(0)'), (29, 'opacity:1;transform:translateY(0)', EI), (31, 'opacity:0;transform:translateY(0) scale(0.96)'), (100, 'opacity:0;transform:translateY(-16px)')])
css += kf('nIns', [(0, 'height:0;opacity:0'), (30, 'height:0;opacity:0', E), (32.9, 'height:142px;opacity:1'), (99.9, 'height:142px;opacity:1'), (100, 'height:0;opacity:0')])
css += kf('nFlash', [(0, 'background-color:rgba(219,234,254,1)'), (33, 'background-color:rgba(219,234,254,1)', 'ease-out'), (52, 'background-color:rgba(219,234,254,0)'), (100, 'background-color:rgba(219,234,254,0)')])
css += kf('nDel', [(0, 'height:71px;opacity:1'), (62, 'height:71px;opacity:1', EI), (65.6, 'height:0;opacity:0'), (99.9, 'height:0;opacity:0'), (100, 'height:71px;opacity:1')])
css += kf('nToast', [(0, 'opacity:0;transform:translateY(12px)'), (64, 'opacity:0;transform:translateY(12px)', E), (66.9, 'opacity:1;transform:translateY(0)'), (92, 'opacity:1;transform:translateY(0)', EI), (94.9, 'opacity:0;transform:translateY(0)'), (100, 'opacity:0;transform:translateY(12px)')])
fk, fh = finger('nF', L, [(0, 196, 252, 0, 1), (26, 196, 252, 0, 1), (27, 196, 252, 1, 1), (29, 196, 252, 1, 0.82), (31, 196, 252, 0, 1), (100, 196, 252, 0, 1)])
css += fk
NEW = [('Rooftop 3', 'No. 1061 · Eric · 3 items', 'RWF 7,500'), ('Kamanzi’s table', 'No. 1060 · Jean · 2 items', 'RWF 5,000')]
ins = ''.join(row(t, m, a, 'border-top: 0' if i == 0 else '') for i, (t, m, a) in enumerate(NEW))
lst = ''.join('<div style="overflow: hidden; %s">%s</div>' % (anim('nDel', L) if r[0] == 'Terrace 2' else '', row(r[0], r[1], r[2])) for r in ORDERS[:4])
body = '''  <div class="layer">
    %s
    <div style="position: absolute; inset: 0; padding: 124px 16px 0 16px; display: flex; flex-direction: column; gap: 14px">
      %s
      <span class="periodbtn tnum">Today · Sat 28/11<span class="ms" aria-hidden="true">expand_more</span></span>
      <div class="card" style="overflow: hidden"><div style="overflow: hidden; %s"><div style="%s">%s</div></div>%s</div>
    </div>
    <span style="position: absolute; left: 50%%; top: 232px; transform: translateX(-50%%); z-index: 3"><span style="display: flex; align-items: center; gap: 6px; height: 36px; padding: 0 14px; border-radius: 18px; background: #2563EB; color: #FFFFFF; font-size: 15px; font-weight: 600; box-shadow: 0 2px 6px rgba(15,23,42,0.16), 0 8px 20px rgba(15,23,42,0.10); opacity: 0; %s"><span class="ms" aria-hidden="true" style="font-size: 18px">arrow_upward</span>2 new orders</span></span>
  </div>
  <div role="status" class="toast tab" style="opacity: 0; %s"><span class="ms fill" aria-hidden="true" style="font-size: 22px; color: #4ADE80">check_circle</span><span style="flex: 1; font-size: 15px; line-height: 20px; font-weight: 500">Terrace 2 was paid · moved to Paid</span></div>
  %s
  %s
''' % (topbar('Orders', '<span class="wbtn"><span class="ms" aria-hidden="true">group</span></span>'), segs(), anim('nIns', L), anim('nFlash', L), ins, lst.replace('border-top: 1px solid #E4E4E7; ', 'border-top: 1px solid #E4E4E7; ', 1), anim('nPill', L), anim('nToast', L), nav('Orders'), fh)
demo('ListChanges.dc.html', 'New rows and removed rows', L, css, body)

# ---------- D09 expand ----------
L = 6
css = ''
css += kf('xCh', [(0, 'height:0;opacity:0'), (15, 'height:0;opacity:0', E), (18.3, 'height:153px;opacity:1'), (65, 'height:153px;opacity:1', E), (68.3, 'height:0;opacity:0'), (100, 'height:0;opacity:0')])
css += kf('xRot', [(0, 'transform:rotate(0deg)'), (15, 'transform:rotate(0deg)', E), (18.3, 'transform:rotate(180deg)'), (65, 'transform:rotate(180deg)', E), (68.3, 'transform:rotate(0deg)'), (100, 'transform:rotate(0deg)')])
fk, fh = finger('xF', L, [(0, 196, 278, 0, 1), (12, 196, 278, 0, 1), (13, 196, 278, 1, 1), (15, 196, 278, 1, 0.82), (17, 196, 278, 0, 1), (62, 196, 278, 0, 1), (63, 196, 278, 1, 1), (65, 196, 278, 1, 0.82), (67, 196, 278, 0, 1), (100, 196, 278, 0, 1)])
css += fk


def lrow(name, amt, indent=16, weight=500, sep=True, extra=''):
    return '<div style="display: flex; align-items: center; gap: 10px; min-height: 50px; padding: 0 14px 0 %dpx; %s font-size: 16px; %s"><span style="flex: 1; font-weight: %d">%s</span><span class="tnum" style="font-weight: %d">%s</span>%s</div>' % (indent, 'border-top: 1px solid #E4E4E7;' if sep else '', '', weight, name, weight, amt, extra)


chev = '<span class="ms" aria-hidden="true" style="font-size: 22px; color: #71717A; %s">expand_more</span>'
body = '''  <div class="layer">
    <div style="position: absolute; inset: 0; padding: 114px 16px 0 16px; display: flex; flex-direction: column; gap: 14px">
      <div style="padding: 0 4px; display: flex; flex-direction: column; gap: 8px"><h1 style="margin: 0; font-size: 34px; line-height: 41px; font-weight: 700; letter-spacing: -0.022em">Balance sheet</h1><span class="chip" style="align-self: flex-start; background: #ECFDF3; color: #166534"><span class="ms" aria-hidden="true">check</span>Balanced · as of Sat 28/11</span></div>
      <div class="card" style="overflow: hidden">
        <div style="display: flex; align-items: center; min-height: 54px; padding: 0 16px; font-size: 17px; font-weight: 700"><span style="flex: 1">Assets</span><span class="tnum">RWF 4,820,000</span></div>
        %s
        <div style="overflow: hidden; background: #FAFAFA; %s">%s%s%s</div>
        %s
      </div>
      <div class="card" style="overflow: hidden"><div style="display: flex; align-items: center; min-height: 54px; padding: 0 16px; font-size: 17px; font-weight: 700"><span style="flex: 1">Liabilities</span><span class="tnum">RWF 1,210,000</span></div>%s</div>
    </div>
    <div class="pushbar"><span class="navback"><span><span class="ms" aria-hidden="true">chevron_left</span></span></span></div>
  </div>
  %s
  %s
''' % (lrow('Current assets', 'RWF 2,140,000', extra=chev % anim('xRot', L)), anim('xCh', L), lrow('Cash', 'RWF 1,200,000', 32, 400), lrow('MoMo', 'RWF 640,000', 32, 400), lrow('Stock on hand', 'RWF 300,000', 32, 400),
       lrow('Fixed assets', 'RWF 2,680,000', extra=chev % ''), lrow('Supplier loans', 'RWF 1,210,000', extra=chev % ''), nav('Reports'), fh)
demo('Expand.dc.html', 'Expand and collapse', L, css, body)

# ---------- D10 controls ----------
L = 8
css = ''
css += kf('cSeg', [(0, 'transform:translateX(0)'), (10, 'transform:translateX(0)', E), (13.1, 'transform:translateX(100%)'), (100, 'transform:translateX(100%)')])
css += kf('cSegO', [(0, 'color:#2563EB;font-weight:600'), (10, 'color:#2563EB;font-weight:600', E), (12, 'color:#52525B;font-weight:500'), (100, 'color:#52525B;font-weight:500')])
css += kf('cSegP', [(0, 'color:#52525B;font-weight:500'), (10, 'color:#52525B;font-weight:500', E), (12, 'color:#2563EB;font-weight:600'), (100, 'color:#2563EB;font-weight:600')])
css += kf('cChip', [(0, 'background-color:#F4F4F5;color:#09090B;box-shadow:inset 0 0 0 0 #2563EB'), (30, 'background-color:#F4F4F5;color:#09090B;box-shadow:inset 0 0 0 0 #2563EB', E), (31.9, 'background-color:#EFF6FF;color:#1D4ED8;box-shadow:inset 0 0 0 1.5px #2563EB'), (100, 'background-color:#EFF6FF;color:#1D4ED8;box-shadow:inset 0 0 0 1.5px #2563EB')])
css += kf('cChipK', [(0, 'max-width:0;opacity:0'), (30, 'max-width:0;opacity:0', E), (31.9, 'max-width:20px;opacity:1'), (100, 'max-width:20px;opacity:1')])
css += kf('cTrack', [(0, 'background-color:#E4E4E7'), (48, 'background-color:#E4E4E7', E), (50.5, 'background-color:#2563EB'), (100, 'background-color:#2563EB')])
css += kf('cKnob', [(0, 'transform:translateX(0)'), (48, 'transform:translateX(0)', E), (50.5, 'transform:translateX(20px)'), (100, 'transform:translateX(20px)')])
css += kf('cBtn', [(0, 'transform:scale(1);background-color:#2563EB'), (66, 'transform:scale(1);background-color:#2563EB', E), (67.25, 'transform:scale(0.97);background-color:#1D4ED8'), (71, 'transform:scale(0.97);background-color:#1D4ED8', E), (72.9, 'transform:scale(1);background-color:#2563EB'), (100, 'transform:scale(1);background-color:#2563EB')])
css += kf('cPA', [(0, 'opacity:1'), (86, 'opacity:1', E), (87.5, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
css += kf('cPB', [(0, 'opacity:0'), (86, 'opacity:0', E), (87.5, 'opacity:1'), (99.9, 'opacity:1'), (100, 'opacity:0')])
css += kf('cWheel', [(0, 'transform:translateY(0)'), (84, 'transform:translateY(0)', E), (86.5, 'transform:translateY(-36px)'), (99.9, 'transform:translateY(-36px)'), (100, 'transform:translateY(0)')])
fk, fh = finger('cF', L, [(0, 196, 146, 0, 1), (8, 196, 146, 0, 1), (9, 196, 146, 1, 1), (10, 196, 146, 1, 0.82), (12, 196, 146, 0, 1), (28, 133, 234, 0, 1), (29, 133, 234, 1, 1), (30, 133, 234, 1, 0.82), (32, 133, 234, 0, 1), (46, 336, 298, 0, 1), (47, 336, 298, 1, 1), (48, 336, 298, 1, 0.82), (50, 336, 298, 0, 1), (64, 196, 370, 0, 1), (65, 196, 370, 1, 1), (67, 196, 370, 1, 0.82), (71, 196, 370, 1, 0.82), (73, 196, 370, 0, 1), (82, 196, 590, 0, 1), (83, 196, 590, 1, 1), (86.5, 196, 554, 1, 1), (88, 196, 554, 0, 1), (100, 196, 554, 0, 1)])
css += fk
cells = ['Thu 26', 'Fri 27', 'Sat 28', 'Sun 29', 'Mon 30', 'Tue 1']
wheel = ''.join('<span style="height: 36px; display: flex; align-items: center; justify-content: center; font-size: 19px; color: #3F3F46">%s</span>' % c for c in cells)
body = '''  <div class="layer">
    %s
    <div style="position: absolute; inset: 0; padding: 124px 16px 0 16px; display: flex; flex-direction: column; gap: 16px">
      <div style="position: relative; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); height: 44px; box-shadow: inset 0 -1px 0 #E4E4E7; font-size: 16px"><span style="display: flex; align-items: center; justify-content: center; %s">Open</span><span style="display: flex; align-items: center; justify-content: center; %s">Paid</span><span style="display: flex; align-items: center; justify-content: center; color: #52525B">Closed</span><span style="position: absolute; left: 0; bottom: 0; width: 33.333%%; height: 3px; %s"><span style="display: block; margin: 0 20px; height: 3px; border-radius: 3px 3px 0 0; background: #2563EB"></span></span></div>
      <section style="display: flex; flex-direction: column; gap: 8px"><div class="sech caps"><span>Payment mode</span></div><div style="display: flex; gap: 8px"><span class="opt">Cash</span><span class="opt" style="%s"><span class="ms" aria-hidden="true" style="overflow: hidden; display: inline-block; %s">check</span>MoMo</span><span class="opt">Card</span></div></section>
      <div class="card" style="padding: 0 16px"><div style="display: flex; align-items: center; min-height: 56px; font-size: 17px"><span style="flex: 1">Print the slip after paying</span><span class="tgl" style="%s"><span style="%s"></span></span></div></div>
      <span class="btn pri" style="%s">Receive RWF 9,500</span>
      <div class="rcard"><div class="rrow"><span style="flex: 1">Date</span><span class="dpill tnum on" style="position: relative; width: 150px; justify-content: center"><span style="position: absolute; %s">Sat 28 Nov 2026</span><span style="position: absolute; opacity: 0; %s">Sun 29 Nov 2026</span></span></div><div class="wheel" style="height: 180px; position: relative; overflow: hidden"><div class="wband" aria-hidden="true"></div><div style="position: absolute; left: 0; right: 0; top: -2px; display: flex; flex-direction: column; %s">%s</div></div></div>
    </div>
  </div>
  %s
  %s
''' % (topbar('Orders'), anim('cSegO', L), anim('cSegP', L), anim('cSeg', L), anim('cChip', L), anim('cChipK', L), anim('cTrack', L), anim('cKnob', L), anim('cBtn', L), anim('cPA', L), anim('cPB', L), anim('cWheel', L), wheel, nav('Orders'), fh)
demo('Controls.dc.html', 'Controls: tabs, chips, switch, press, wheel', L, css, body)

# ---------- D11 feedback ----------
L = 7
css = ''
css += kf('eFld', [(0, 'box-shadow:inset 0 0 0 1px #A1A1AA'), (12, 'box-shadow:inset 0 0 0 1px #A1A1AA', E), (14.1, 'box-shadow:inset 0 0 0 2px #B91C1C'), (30, 'box-shadow:inset 0 0 0 2px #B91C1C', E), (32, 'box-shadow:inset 0 0 0 2px #2563EB'), (50, 'box-shadow:inset 0 0 0 2px #2563EB', E), (52, 'box-shadow:inset 0 0 0 1px #A1A1AA'), (100, 'box-shadow:inset 0 0 0 1px #A1A1AA')])
css += kf('eErr', [(0, 'opacity:0;transform:translateY(-4px);max-height:0'), (12, 'opacity:0;transform:translateY(-4px);max-height:0', E), (14.1, 'opacity:1;transform:translateY(0);max-height:24px'), (35, 'opacity:1;transform:translateY(0);max-height:24px', E), (37.1, 'opacity:0;transform:translateY(-4px);max-height:0'), (100, 'opacity:0;transform:translateY(-4px);max-height:0')])
css += kf('eTxt', [(0, 'opacity:0'), (34, 'opacity:0', E), (35.5, 'opacity:1'), (99.9, 'opacity:1'), (100, 'opacity:0')])
css += kf('ePh', [(0, 'opacity:1'), (34, 'opacity:1', E), (35, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
css += kf('eLbl', [(0, 'opacity:1'), (50, 'opacity:1', E), (51.4, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
css += kf('eSpin', [(0, 'opacity:0;transform:rotate(0deg)'), (50, 'opacity:0;transform:rotate(0deg)', LIN), (51.4, 'opacity:1;transform:rotate(60deg)', LIN), (58, 'opacity:1;transform:rotate(720deg)', LIN), (58.1, 'opacity:0;transform:rotate(720deg)'), (100, 'opacity:0;transform:rotate(720deg)')])
css += kf('eSheet', [(0, 'transform:translateY(0)'), (58, 'transform:translateY(0)', EI), (61.6, 'transform:translateY(100%)'), (99.9, 'transform:translateY(100%)'), (100, 'transform:translateY(0)')])
css += kf('eScrim', [(0, 'opacity:1'), (58, 'opacity:1', EI), (61.6, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
css += kf('eToast', [(0, 'opacity:0;transform:translateY(12px)'), (62, 'opacity:0;transform:translateY(12px)', E), (64.9, 'opacity:1;transform:translateY(0)'), (92, 'opacity:1;transform:translateY(0)', EI), (94.9, 'opacity:0;transform:translateY(0)'), (100, 'opacity:0;transform:translateY(12px)')])
fk, fh = finger('eF', L, [(0, 196, 790, 0, 1), (9, 196, 790, 0, 1), (10, 196, 790, 1, 1), (12, 196, 790, 1, 0.82), (14, 196, 790, 0, 1), (27, 196, 640, 0, 1), (28, 196, 640, 1, 1), (30, 196, 640, 1, 0.82), (32, 196, 640, 0, 1), (47, 196, 790, 0, 1), (48, 196, 790, 1, 1), (50, 196, 790, 1, 0.82), (52, 196, 790, 0, 1), (100, 196, 790, 0, 1)])
css += fk
SUP = [('Bralirwa', '0788 100 200 · 14 purchases'), ('Inyange Industries', '0788 300 400 · 9 purchases'), ('Kigali Meat Supply', '0722 515 600 · 21 purchases')]
body = '''  <div class="layer">
    <div style="position: absolute; inset: 0; padding: 114px 16px 0 16px; display: flex; flex-direction: column; gap: 14px">
      <h1 class="bigtitle">Suppliers</h1>
      <div class="card" style="overflow: hidden">%s</div>
    </div>
    <div class="pushbar"><span class="navback"><span><span class="ms" aria-hidden="true">chevron_left</span></span></span><span class="wbtn" style="margin-right: 8px"><span class="ms" aria-hidden="true">add</span></span></div>
  </div>
  %s
  <div class="scrim" style="z-index: 7; %s"></div>
  <div class="sheet" style="z-index: 8; %s">
    <div class="grab"><span></span></div>
    <div class="shead"><span class="stitle">New supplier</span><span class="xbtn"><span><span class="ms" aria-hidden="true" style="font-size: 20px">close</span></span></span></div>
    <div class="sbody" style="gap: 14px">
      <div style="display: flex; flex-direction: column; gap: 6px"><div class="fld" style="%s"><span class="fld-body"><span class="fld-lbl" style="top: 8px; font-size: 12px; line-height: 16px; font-weight: 600">Name</span><span style="position: absolute; left: 0; bottom: 8px; font-size: 17px; line-height: 24px; color: #A1A1AA; %s">e.g. Bralirwa</span><span style="position: absolute; left: 0; bottom: 8px; font-size: 17px; line-height: 24px; font-weight: 500; opacity: 0; %s">Inyange Industries</span></span></div><span role="alert" class="help err" style="overflow: hidden; %s"><span class="ms" aria-hidden="true">error</span>Name is required.</span></div>
      <div class="fld"><span class="ms fld-ic" aria-hidden="true">call</span><span class="fld-body"><span class="fld-lbl" style="top: 8px; font-size: 12px; line-height: 16px; font-weight: 600">Phone number · optional</span><span style="position: absolute; left: 0; bottom: 8px; font-size: 17px; line-height: 24px; font-weight: 500">0788 300 400</span></span></div>
    </div>
    <div class="sfoot"><span class="btn pri" style="position: relative"><span style="%s">Add supplier</span><span style="position: absolute; width: 22px; height: 22px; border-radius: 11px; border: 2.5px solid rgba(255,255,255,0.4); border-top-color: #FFFFFF; box-sizing: border-box; opacity: 0; %s"></span></span></div>
  </div>
  <div role="status" class="toast tab" style="opacity: 0; z-index: 9; %s"><span class="ms fill" aria-hidden="true" style="font-size: 22px; color: #4ADE80">check_circle</span><span style="flex: 1; font-size: 15px; line-height: 20px; font-weight: 500">Supplier added successfully.</span></div>
  %s
''' % (''.join('<div class="orow" style="%s"><span class="ogrid"><span class="ot">%s</span><span class="om tnum">%s</span></span><span class="ms chev" aria-hidden="true">chevron_right</span></div>' % ('' if i == 0 else 'border-top: 1px solid #E4E4E7', n, m) for i, (n, m) in enumerate(SUP)),
       nav('Inventory'), anim('eScrim', L), anim('eSheet', L), anim('eFld', L), anim('ePh', L), anim('eTxt', L), anim('eErr', L), anim('eLbl', L), anim('eSpin', L), anim('eToast', L), fh)
demo('Feedback.dc.html', 'Errors, saving and toasts', L, css, body)

# ---------- D12 passcode ----------
L = 8
css = ''
seq1 = [('1', 92, 498, 10), ('2', 196, 498, 15), ('3', 300, 498, 20), ('4', 92, 584, 25)]
seq2 = [('2', 196, 498, 45), ('5', 196, 584, 50), ('8', 196, 670, 55), ('0', 196, 756, 60)]
dots = ''
for i in range(4):
    a = seq1[i][3]; b = seq2[i][3]
    css += kf('qD%d' % i, [(0, 'background-color:rgba(15,23,42,0);transform:scale(1)'), (a, 'background-color:rgba(15,23,42,0);transform:scale(1)', SP), (a + 3.1, 'background-color:rgba(15,23,42,1);transform:scale(1)'), (28, 'background-color:rgba(15,23,42,1);transform:scale(1)', E), (29, 'background-color:rgba(15,23,42,0);transform:scale(1)'), (b, 'background-color:rgba(15,23,42,0);transform:scale(1)', SP), (b + 3.1, 'background-color:rgba(15,23,42,1);transform:scale(1)'), (100, 'background-color:rgba(15,23,42,1);transform:scale(1)')])
    dots += '<span style="width: 14px; height: 14px; border-radius: 7px; box-shadow: inset 0 0 0 2px #0F172A; %s"></span>' % anim('qD%d' % i, L)
css += kf('qShake', [(0, 'transform:translateX(0)'), (27, 'transform:translateX(0)'), (27.95, 'transform:translateX(-10px)'), (28.9, 'transform:translateX(9px)'), (29.85, 'transform:translateX(-6px)'), (30.8, 'transform:translateX(4px)'), (31.75, 'transform:translateX(0)'), (100, 'transform:translateX(0)')])
css += kf('qErr', [(0, 'opacity:0'), (28, 'opacity:0', E), (30, 'opacity:1'), (44, 'opacity:1', E), (46, 'opacity:0'), (100, 'opacity:0')])
css += kf('qSheet', [(0, 'transform:translateY(0)'), (63, 'transform:translateY(0)', EI), (66.1, 'transform:translateY(100%)'), (99.9, 'transform:translateY(100%)'), (100, 'transform:translateY(0)')])
css += kf('qScrim', [(0, 'opacity:1'), (63, 'opacity:1', EI), (66.1, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
css += kf('qToast', [(0, 'opacity:0;transform:translateY(12px)'), (67, 'opacity:0;transform:translateY(12px)', E), (69.5, 'opacity:1;transform:translateY(0)'), (92, 'opacity:1;transform:translateY(0)', EI), (94.5, 'opacity:0;transform:translateY(0)'), (100, 'opacity:0;transform:translateY(12px)')])
css += kf('qRow', [(0, 'height:71px;opacity:1'), (66.1, 'height:71px;opacity:1', EI), (69.6, 'height:0;opacity:0'), (99.9, 'height:0;opacity:0'), (100, 'height:71px;opacity:1')])
pts = [(0, 92, 498, 0, 1)]
key_css = {}
for k, x, y, t in seq1 + seq2:
    pts += [(t - 1.5, x, y, 0 if (k, t) in [('1', 10), ('2', 45)] else 1, 1), (t - 1, x, y, 1, 1), (t, x, y, 1, 0.82), (t + 1.2, x, y, 1, 1)]
    key_css.setdefault(k, []).append(t)
    if (k, t) in [('4', 25), ('0', 60)]:
        pts.append((t + 2.5, x, y, 0, 1))
pts.append((100, 196, 756, 0, 1))
pts = sorted(pts, key=lambda p: p[0])
fk, fh = finger('qF', L, pts)
css += fk
keyhtml = ''
KP = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'del']
for k in KP:
    if k == '':
        keyhtml += '<span></span>'; continue
    st = ''
    if k in key_css:
        steps = [(0, 'background-color:#F1F5F9')]
        for t in key_css[k]:
            steps += [(t - 0.01, 'background-color:#F1F5F9'), (t, 'background-color:#CBD5E1'), (t + 1.25, 'background-color:#CBD5E1', E), (t + 3, 'background-color:#F1F5F9')]
        steps.append((100, 'background-color:#F1F5F9'))
        css += kf('qK' + k, steps)
        st = anim('qK' + k, L)
    if k == 'del':
        keyhtml += '<span class="mkey" style="background: transparent"><span class="ms" aria-hidden="true" style="font-size: 28px">backspace</span></span>'
    else:
        keyhtml += '<span class="mkey" style="%s">%s</span>' % (st, k)
PU = [('P-0045', 'Bralirwa · 48 items · Sat 28/11', 'RWF 412,000'), ('P-0044', 'Inyange Industries · 24 items · Fri 27/11', 'RWF 96,000'), ('P-0042', 'Kigali Meat Supply · 36 items · Thu 26/11', 'RWF 180,000'), ('P-0041', 'Bralirwa · 60 items · Wed 25/11', 'RWF 515,000')]
plist = ''.join('<div style="overflow: hidden; %s">%s</div>' % (anim('qRow', L) if r[0] == 'P-0042' else '', row(r[0], r[1], r[2], 'border-top: 0' if i == 0 else '')) for i, r in enumerate(PU))
body = '''  <div class="layer">
    <div style="position: absolute; inset: 0; padding: 114px 16px 0 16px; display: flex; flex-direction: column; gap: 14px">
      <h1 class="bigtitle">Purchases</h1>
      <div class="card" style="overflow: hidden">%s</div>
    </div>
    <div class="pushbar"><span class="navback"><span><span class="ms" aria-hidden="true">chevron_left</span></span></span></div>
  </div>
  %s
  <div class="scrim" style="z-index: 7; %s"></div>
  <div class="sheet" style="z-index: 8; top: 300px; align-items: center; padding: 0 24px; gap: 0; %s">
    <div class="grab" style="align-self: stretch"><span></span></div>
    <span style="margin-top: 6px; font-size: 22px; line-height: 28px; font-weight: 700; letter-spacing: -0.02em">Delete purchase P-0042?</span>
    <span style="margin-top: 6px; font-size: 15px; line-height: 20px; color: #52525B; text-align: center">Stock for 3 products goes down by 36 units. Enter your passcode.</span>
    <div style="margin-top: 16px; display: flex; gap: 18px; %s">%s</div>
    <span style="margin-top: 8px; min-height: 20px; font-size: 15px; line-height: 20px; color: #B91C1C; opacity: 0; %s">Wrong passcode. Please try again.</span>
    <div style="position: absolute; left: 0; right: 0; top: 162px; display: grid; grid-template-columns: repeat(3, 72px); justify-content: center; column-gap: 32px; row-gap: 14px">%s</div>
  </div>
  <div role="status" class="toast tab" style="opacity: 0; z-index: 9; %s"><span class="ms fill" aria-hidden="true" style="font-size: 22px; color: #4ADE80">check_circle</span><span style="flex: 1; font-size: 15px; line-height: 20px; font-weight: 500">Purchase deleted successfully.</span></div>
  %s
''' % (plist, nav('Inventory'), anim('qScrim', L), anim('qSheet', L), anim('qShake', L), dots, anim('qErr', L), keyhtml, anim('qToast', L), fh)
demo('Passcode.dc.html', 'Passcode: wrong, then right', L, css, body)

# ---------- D13 money saved ----------
L = 7
css = ''
css += kf('mLbl', [(0, 'opacity:1'), (12, 'opacity:1', E), (13.4, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
css += kf('mSpin', [(0, 'opacity:0;transform:rotate(0deg)'), (12, 'opacity:0;transform:rotate(0deg)', LIN), (13.4, 'opacity:1;transform:rotate(60deg)', LIN), (34, 'opacity:1;transform:rotate(1080deg)', LIN), (35, 'opacity:0;transform:rotate(1120deg)'), (100, 'opacity:0;transform:rotate(1120deg)')])
css += kf('mForm', [(0, 'opacity:1'), (34, 'opacity:1', EI), (35.5, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
css += kf('mOk', [(0, 'opacity:0'), (35, 'opacity:0', E), (37, 'opacity:1'), (99.9, 'opacity:1'), (100, 'opacity:0')])
css += kf('mCircle', [(0, 'transform:scale(0.8)'), (35, 'transform:scale(0.8)', SP), (40, 'transform:scale(1)'), (100, 'transform:scale(1)')])
css += kf('mCheck', [(0, 'stroke-dashoffset:40'), (37, 'stroke-dashoffset:40', E), (42.7, 'stroke-dashoffset:0'), (100, 'stroke-dashoffset:0')])
css += kf('mText', [(0, 'opacity:0;transform:translateY(8px)'), (39, 'opacity:0;transform:translateY(8px)', E), (42, 'opacity:1;transform:translateY(0)'), (100, 'opacity:1;transform:translateY(0)')])
css += kf('mSheet', [(0, 'transform:translateY(0)'), (62, 'transform:translateY(0)', EI), (65.6, 'transform:translateY(100%)'), (99.9, 'transform:translateY(100%)'), (100, 'transform:translateY(0)')])
css += kf('mScrim', [(0, 'opacity:1'), (62, 'opacity:1', EI), (65.6, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
css += kf('mBtn', [(0, 'opacity:1'), (34.5, 'opacity:1', EI), (36, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
css += kf('mIns', [(0, 'height:0;opacity:0'), (65, 'height:0;opacity:0', E), (67.9, 'height:71px;opacity:1'), (99.9, 'height:71px;opacity:1'), (100, 'height:0;opacity:0')])
css += kf('mFlash', [(0, 'background-color:rgba(219,234,254,1)'), (68, 'background-color:rgba(219,234,254,1)', 'ease-out'), (88, 'background-color:rgba(219,234,254,0)'), (100, 'background-color:rgba(219,234,254,0)')])
fk, fh = finger('mF', L, [(0, 196, 790, 0, 1), (9, 196, 790, 0, 1), (10, 196, 790, 1, 1), (12, 196, 790, 1, 0.82), (14, 196, 790, 0, 1), (100, 196, 790, 0, 1)])
css += fk
body = '''  <div class="layer">
    <div style="position: absolute; inset: 0; padding: 114px 16px 0 16px; display: flex; flex-direction: column; gap: 14px">
      <h1 class="bigtitle">Payments made</h1>
      <div class="card" style="overflow: hidden"><div style="overflow: hidden; %s"><div style="%s">%s</div></div>%s</div>
    </div>
    <div class="pushbar"><span class="navback"><span><span class="ms" aria-hidden="true">chevron_left</span></span></span></div>
  </div>
  %s
  <div class="scrim" style="z-index: 7; %s"></div>
  <div class="sheet" style="z-index: 8; top: 360px; %s">
    <div class="grab"><span></span></div>
    <div style="position: relative; flex: 1">
      <div style="position: absolute; inset: 0; display: flex; flex-direction: column; %s">
        <div class="shead"><span class="stitle">Save this payment?</span></div>
        <div style="padding: 0 16px; display: flex; flex-direction: column; gap: 12px">
          <span class="tnum" style="font-size: 34px; line-height: 41px; font-weight: 700"><span style="font-size: 20px; font-weight: 600; color: #52525B">RWF</span> 18,500</span>
          <div class="card" style="overflow: hidden; box-shadow: inset 0 0 0 1px #E4E4E7"><div class="kv"><span style="color: #52525B">For</span><span>Ice and lemons</span></div><div class="kv tnum" style="border-top: 1px solid #E4E4E7"><span style="color: #52525B">From</span><span>Cash</span></div><div class="kv tnum" style="border-top: 1px solid #E4E4E7"><span style="color: #52525B">Cash after</span><span>RWF 1,200,000 → RWF 1,181,500</span></div></div>
        </div>
      </div>
      <div style="position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 14px; padding-bottom: 60px; opacity: 0; %s">
        <span style="width: 76px; height: 76px; border-radius: 38px; background: #15803D; display: flex; align-items: center; justify-content: center; %s"><svg width="40" height="40" viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12.5l4.5 4.5L19 7.5" fill="none" stroke="#FFFFFF" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" style="stroke-dasharray: 40; stroke-dashoffset: 40; %s"></path></svg></span>
        <span style="display: flex; flex-direction: column; align-items: center; gap: 4px; %s"><span style="font-size: 22px; line-height: 28px; font-weight: 700">Payment saved</span><span class="tnum" style="font-size: 15px; color: #52525B">RWF 18,500 from Cash · PM-0413</span></span>
      </div>
    </div>
    <div class="sfoot" style="%s"><span class="btn pri" style="position: relative"><span class="tnum" style="%s">Save payment · RWF 18,500</span><span style="position: absolute; width: 22px; height: 22px; border-radius: 11px; border: 2.5px solid rgba(255,255,255,0.4); border-top-color: #FFFFFF; box-sizing: border-box; opacity: 0; %s"></span></span></div>
  </div>
  %s
''' % (anim('mIns', L), anim('mFlash', L), row('Ice and lemons', 'PM-0413 · Cash · just now', 'RWF 18,500', 'border-top: 0'), ''.join(row(t, m, a) for t, m, a in PM[:4]),
       nav('Finance'), anim('mScrim', L), anim('mSheet', L), anim('mForm', L), anim('mOk', L), anim('mCircle', L), anim('mCheck', L), anim('mText', L), anim('mBtn', L), anim('mLbl', L), anim('mSpin', L), fh)
demo('MoneySaved.dc.html', 'Money saved: sending, then done', L, css, body)

# ---------- D14 splash ----------
L = 5
css = ''
css += kf('zLet', [(0, 'opacity:0;transform:scale(0.94)'), (1, 'opacity:1;transform:scale(0.94)', SP), (18, 'opacity:1;transform:scale(1)'), (30, 'opacity:1;transform:scale(1)', EI), (35, 'opacity:0;transform:scale(1)'), (100, 'opacity:0;transform:scale(0.94)')])
css += kf('zSun', [(0, 'transform:translateY(34%)'), (3, 'transform:translateY(34%)', SP), (21, 'transform:translateY(0)'), (100, 'transform:translateY(0)')])
css += kf('zHor', [(0, 'opacity:0;transform:scaleX(0)'), (1, 'opacity:0;transform:scaleX(0)', E), (4, 'opacity:1;transform:scaleX(0.3)', E), (10, 'opacity:1;transform:scaleX(1)'), (100, 'opacity:1;transform:scaleX(1)')])
css += kf('zMark', [(0, 'opacity:1'), (30, 'opacity:1', EI), (35, 'opacity:0'), (99.9, 'opacity:0'), (100, 'opacity:1')])
css += kf('zWel', [(0, 'opacity:0'), (30, 'opacity:0', E), (35, 'opacity:1'), (95, 'opacity:1', EI), (100, 'opacity:0')])
css += kf('zRise', [(0, 'opacity:0;transform:translateY(12px)'), (34, 'opacity:0;transform:translateY(12px)', E), (43, 'opacity:1;transform:translateY(0)'), (95, 'opacity:1;transform:translateY(0)'), (100, 'opacity:0;transform:translateY(0)')])
body = '''  <div class="layer" style="background: #3751B2; color: #FFFFFF">
    <div role="img" aria-label="Umo" style="position: absolute; left: 96px; top: 350px; width: 200px; height: 151px; %s">
      <div style="position: absolute; left: 0; top: 0; width: 200px; height: 134px; overflow: hidden"><img src="/_blob/72eccde95733c0022fc597b347d00d40" alt="" style="position: absolute; left: 0; top: 0; width: 200px; height: 151px; %s"></div>
      <img src="/_blob/d645c57e5b794b8e06300fdab89548e4" alt="" style="position: absolute; inset: 0; width: 200px; height: 151px; transform-origin: 50%% 90%%; %s">
      <img src="/_blob/b1b92e451dc4f0ea4eb06a13a0231b62" alt="" style="position: absolute; inset: 0; width: 200px; height: 151px; transform-origin: 50%% 60%%; %s">
    </div>
    <div style="position: absolute; inset: 0; opacity: 0; %s">
      <div style="position: absolute; left: 24px; right: 24px; bottom: 210px; display: flex; flex-direction: column; gap: 12px; %s"><span style="font-size: 44px; line-height: 46px; font-weight: 800; letter-spacing: -0.04em">Your bar, in your pocket.</span><span style="font-size: 17px; line-height: 24px; color: rgba(255,255,255,0.85)">Sales, stock, money and reports for your business, wherever you are.</span></div>
      <div style="position: absolute; left: 24px; right: 24px; bottom: 60px; display: flex; flex-direction: column; gap: 12px; %s"><span style="height: 56px; border-radius: 16px; background: #EFBE35; color: #0F172A; display: flex; align-items: center; justify-content: center; font-size: 17px; font-weight: 700">Get started</span><span style="height: 44px; display: flex; align-items: center; justify-content: center; font-size: 17px; font-weight: 600">I have an account</span></div>
    </div>
  </div>
''' % (anim('zMark', L), anim('zSun', L), anim('zHor', L), anim('zLet', L), anim('zWel', L), anim('zRise', L), anim('zRise', L))
demo('Splash.dc.html', 'Splash to welcome', L, css, body)

json.dump(DEMOS, open(os.path.join(OUT, '..', 'demos.json'), 'w'))
print(len(DEMOS))
