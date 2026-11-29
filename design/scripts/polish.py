import re, sys, glob, os

def rep(s, a, b, n=1):
    assert s.count(a) == n, (a[:90], s.count(a))
    return s.replace(a, b)

TILE_CSS = '.mtile{flex-shrink:0;width:32px;height:32px;border-radius:9px;display:flex;align-items:center;justify-content:center}\n.mtile .ms{font-size:20px}\n.avatar{flex-shrink:0;width:36px;height:36px;border-radius:18px;background:#F4F4F5;color:#3F3F46;display:flex;align-items:center;justify-content:center;font-size:13px;line-height:16px;font-weight:700;letter-spacing:0.02em}\n'

def tile(icon, bg, fg):
    return f'<span class="mtile" aria-hidden="true" style="background: {bg}; color: {fg}"><span class="ms">{icon}</span></span>'

def home(s):
    s = rep(s, '.row{', TILE_CSS + '.row{')
    # hero: icon tile beside the label, like the portal's TOTAL card
    s = rep(s, '<span style="font-size: 15px; line-height: 20px; font-weight: 600; color: #52525B">Total sales</span>',
            '<span style="display: flex; align-items: center; gap: 10px">' + tile('trending_up', '#ECFDF3', '#15803D') + '<span style="font-size: 15px; line-height: 20px; font-weight: 600; color: #52525B">Total sales</span></span>', 2)
    s = rep(s, 'class="row"><span style="flex: 1">Paid</span>', 'class="row" style="min-height: 56px">' + tile('account_balance_wallet', '#ECFDF3', '#15803D') + '<span style="flex: 1">Paid</span>')
    s = rep(s, 'class="row" style="border-top: 1px solid #E4E4E7"><span style="flex: 1">Credits</span>', 'class="row" style="min-height: 56px; border-top: 1px solid #E4E4E7">' + tile('credit_card', '#FFFBEB', '#B45309') + '<span style="flex: 1">Credits</span>')
    s = rep(s, '<div class="row" style="border-top: 1px solid #E4E4E7; padding-right: 44px"><span style="flex: 1">Credit payments</span>',
            '<div class="row" style="min-height: 56px; border-top: 1px solid #E4E4E7; padding-right: 44px">' + tile('handshake', '#EFF6FF', '#2563EB') + '<span style="flex: 1">Credit payments</span>')
    # servers: initials avatar leads each row
    s = rep(s, 'class="row" style="min-height: 64px; padding-right: 8px">\n                  <span style="flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px"><span style="display: flex; gap: 8px; align-items: baseline"><span style="flex: 1; min-width: 0; font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ v.name }}</span>',
            'class="row" style="min-height: 68px; padding-right: 8px">\n                  <span class="avatar" aria-hidden="true">{{ v.initials }}</span>\n                  <span style="flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px"><span style="display: flex; gap: 8px; align-items: baseline"><span style="flex: 1; min-width: 0; font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis">{{ v.name }}</span>')
    s = rep(s, '<div class="a-fade" style="padding: 0 44px 12px 16px; display: flex; flex-direction: column; gap: 6px">',
            '<div class="a-fade" style="padding: 0 44px 12px 64px; display: flex; flex-direction: column; gap: 6px">')
    # period button fills its row, as on Orders
    s = rep(s, '<div style="display: flex; padding-top: 8px">\n        <button type="button" onClick="{{ openPeriod }}" aria-label="{{ periodAria }}" class="pchip tnum">',
            '<div style="display: flex; padding-top: 8px">\n        <button type="button" onClick="{{ openPeriod }}" aria-label="{{ periodAria }}" class="pchip tnum" style="flex: 1; min-width: 0">')
    s = rep(s, '<span class="ms" aria-hidden="true" style="font-size: 20px; color: #FFFFFF; margin-left: -2px">expand_more</span>',
            '<span class="ms" aria-hidden="true" style="font-size: 20px; color: #FFFFFF; margin-left: auto">expand_more</span>')
    return s

def orders(s):
    # two-line grid: title + amount, then meta + status, so the meta gets the full width
    s = rep(s, '.orow{', '.ogrid{flex:1;min-width:0;display:grid;grid-template-columns:minmax(0,1fr) auto;column-gap:12px;row-gap:3px;align-items:baseline}\n.ogrid .om{grid-column:1}\n.ogrid .ochipcell{grid-column:2;justify-self:end;align-self:center}\n.orow{')
    old = '''              <span class="ol"><span class="ot">{{ r.title }}</span><span class="om tnum">{{ r.meta }}</span><sc-if value="{{ r.earlier }}" hint-placeholder-val="{{ false }}">'''
    i = s.index(old)
    j = s.index('<span class="ms chev" aria-hidden="true">chevron_right</span>', i)
    earlier = s[s.index('<sc-if value="{{ r.earlier }}"', i):s.index('</sc-if></span>', i) + len('</sc-if>')]
    new = ('              <span class="ogrid"><span class="ot">{{ r.title }}</span><span class="amt">{{ r.amount }}</span>'
           '<span class="om tnum">{{ r.meta }}</span><span class="ochipcell"><sc-if value="{{ r.hasChip }}" hint-placeholder-val="{{ true }}"><span class="chip" style="background: {{ r.chipBg }}; color: {{ r.chipFg }}">{{ r.chip }}</span></sc-if></span>'
           + earlier.replace('align-self: flex-start; margin-top: 4px; display: flex;', 'grid-column: 1 / -1; justify-self: start; margin-top: 3px; display: flex;') + '</span>\n              ')
    s = s[:i] + new + s[j:]
    return s

def sync(folder, skip):
    h = re.search(r'<helmet>.*?</helmet>', open(os.path.join(folder, 'Main.dc.html')).read(), re.S).group(0)
    n = 0
    for f in glob.glob(os.path.join(folder, '*.dc.html')):
        if os.path.basename(f) in skip: continue
        t = open(f).read(); t2 = re.sub(r'<helmet>.*?</helmet>', lambda m: h, t, count=1, flags=re.S)
        if t2 != t:
            open(f, 'w').write(t2); n += 1
    return n

root = sys.argv[1]
c2 = os.path.join(root, 'umo-canvas2/project'); c3 = os.path.join(root, 'umo-canvas3/project')
for path, fn in [(os.path.join(c2, 'Main.dc.html'), home), (os.path.join(c3, 'Main.dc.html'), orders)]:
    src = open(path).read()
    out = fn(src)
    assert len(out) > 1000
    open(path, 'w').write(out)
print('c2 synced', sync(c2, {'Main.dc.html', 'Specs.dc.html', 'ChangePassword.dc.html'}))
print('c3 synced', sync(c3, {'Main.dc.html', 'Specs.dc.html'}))
