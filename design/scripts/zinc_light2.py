import re, sys, glob, os

NEUTRAL = {
    '#0F172A': '#09090B', '#334155': '#3F3F46', '#475569': '#52525B', '#64748B': '#71717A',
    '#8190A5': '#A1A1AA', '#94A3B8': '#A1A1AA', '#CBD5E1': '#D4D4D8', '#E2E8F0': '#E4E4E7',
    '#E9ECF1': '#E4E4E7', '#EEF2F6': '#F4F4F5', '#EEF1F5': '#F4F4F5', '#EBEEF3': '#F4F4F5',
    '#F1F5F9': '#F4F4F5', '#F8FAFC': '#FAFAFA', '#F7F8FA': '#EEF1F9', '#556378': '#71717A', '#5E6E84': '#71717A',
}
RGB = {'15,23,42': '9,9,11', '10,26,86': '9,9,11', '10,30,90': '9,9,11'}
CARD_SHADOW = '0 1px 2px rgba(9,9,11,0.06),0 4px 14px rgba(9,9,11,0.05)'

def neutral(s):
    slots = None
    m = re.search(r"const SLOTS = \[.*?\];", s)
    if m:
        slots = m.group(0).replace("['#475569', '#F1F5F9']", "['#52525B', '#F4F4F5']")
        s = s.replace(m.group(0), '@@SLOTS@@')
    s = re.sub(r'#[0-9A-Fa-f]{6}\b', lambda m: NEUTRAL.get(m.group(0).upper(), m.group(0)), s)
    s = re.sub(r'rgba\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,', lambda m: 'rgba(' + RGB.get(f'{m.group(1)},{m.group(2)},{m.group(3)}', f'{m.group(1)},{m.group(2)},{m.group(3)}') + ',', s)
    if slots:
        s = s.replace('@@SLOTS@@', slots)
    return s

def sub1(s, pat, new, flags=0):
    s2, n = re.subn(pat, lambda m: new, s, count=1, flags=flags)
    assert n == 1, pat
    return s2

def rep(s, a, b):
    assert s.count(a) == 1, a[:80]
    return s.replace(a, b)

def home(s):
    s = neutral(s)
    s = sub1(s, r'\.band\{[^}]*\}', '.band{padding-bottom:20px}')
    s = sub1(s, r'\.lift\{[^}]*\}', '.lift{position:relative;margin-top:0}')
    s = sub1(s, r'\.card\{box-shadow:[^}]*\}', '.card{box-shadow:' + CARD_SHADOW + '}')
    s = s.replace('box-shadow:0 1px 2px rgba(9,9,11,0.04);transition:transform 120ms', 'box-shadow:' + CARD_SHADOW + ';transition:transform 120ms')
    s = rep(s, 'font-weight: 600; color: #EFF6FF">Welcome to</span>', 'font-weight: 600; color: #52525B">Welcome to</span>')
    s = re.sub(r'(letter-spacing: -0\.022em; color: )#FFFFFF(">\{\{ bizName \}\})', r'\1#09090B\2', s, count=1)
    s = rep(s, "topCls: s.scrolled ? 'tbtn' : 'tbtn bare',", "topCls: 'tbtn',")
    return s

def orders(s):
    s = neutral(s)
    s = sub1(s, r'\.band\{[^}]*\}', '.band{background:transparent}')
    s = sub1(s, r'\.card\{[^}]*\}', '.card{background:#FFFFFF;border-radius:16px;border:1px solid #E4E4E7;box-shadow:' + CARD_SHADOW + '}')
    s = sub1(s, r'\.gseg\{[^}]*\}', '.gseg{height:44px;display:grid;grid-template-columns:repeat(3,minmax(0,1fr));box-shadow:inset 0 -1px 0 #E4E4E7}')
    s = sub1(s, r'\.gseg button\{[^}]*\}', '.gseg button{position:relative;border:0;background:transparent;font-size:16px;line-height:20px;font-weight:500;color:#52525B;transition:color 150ms ease}')
    s = sub1(s, r'\.gseg button\.on\{[^}]*\}', '.gseg button.on{color:#2563EB;font-weight:700}')
    s = sub1(s, r'\.gseg button\.on::after\{[^}]*\}', ".gseg button.on::after{content:'';position:absolute;left:20px;right:20px;bottom:0;height:3px;border-radius:3px 3px 0 0;background:#2563EB}")
    s = sub1(s, r'\.gchip\{[^}]*\}', '.gchip{height:40px;border:0;border-radius:10px;background:#EFF6FF;color:#1D4ED8;padding:0 8px 0 12px;display:flex;align-items:center;gap:4px;font-size:15px;line-height:20px;font-weight:600;white-space:nowrap;box-shadow:inset 0 0 0 1px #BFDBFE}')
    s = rep(s, 'letter-spacing: -0.022em; color: #FFFFFF">Orders</h1>', 'letter-spacing: -0.022em; color: #09090B">Orders</h1>')
    s = rep(s, 'padding: 0 8px; color: #FFFFFF; font-size: 15px; font-weight: 600; text-decoration: underline; text-underline-offset: 3px">Clear all', 'padding: 0 8px; color: #2563EB; font-size: 15px; font-weight: 600">Clear all')
    s = rep(s, "topCls: s.scrolled ? 'tbtn' : 'tbtn bare',", "topCls: 'tbtn',")
    s = sub1(s, r'\.btn\.sec\{[^}]*\}', '.btn.sec{background:#FFFFFF;color:#1D4ED8;box-shadow:inset 0 0 0 1px #E4E4E7}')
    return s

def sync(folder, skip):
    main = open(os.path.join(folder, 'Main.dc.html')).read()
    h = re.search(r'<helmet>.*?</helmet>', main, re.S).group(0)
    n = 0
    for f in glob.glob(os.path.join(folder, '*.dc.html')):
        if os.path.basename(f) in skip: continue
        t = open(f).read(); t2 = re.sub(r'<helmet>.*?</helmet>', lambda m: h, t, count=1, flags=re.S)
        if t2 != t:
            open(f, 'w').write(t2); n += 1
    return n

root = sys.argv[1]
c2 = os.path.join(root, 'umo-canvas2/project'); c3 = os.path.join(root, 'umo-canvas3/project')
for path, fn in [(os.path.join(c2, 'Main.dc.html'), home), (os.path.join(c2, 'ChangePassword.dc.html'), neutral), (os.path.join(c3, 'Main.dc.html'), orders)]:
    src = open(path).read()
    out = fn(src)
    open(path, 'w').write(out)
print('c2 synced', sync(c2, {'Main.dc.html', 'Specs.dc.html', 'ChangePassword.dc.html'}))
print('c3 synced', sync(c3, {'Main.dc.html', 'Specs.dc.html'}))
