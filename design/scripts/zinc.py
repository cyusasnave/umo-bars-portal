import re, sys, glob, os

HEX = {
    '#2563EB': '#18181B', '#1D4ED8': '#18181B', '#3B82F6': '#3F3F46',
    '#EFF6FF': '#F4F4F5', '#DBEAFE': '#E4E4E7', '#1E2A6E': '#18181B',
    '#0F172A': '#09090B', '#334155': '#3F3F46', '#475569': '#52525B', '#64748B': '#71717A',
    '#8190A5': '#A1A1AA', '#94A3B8': '#A1A1AA', '#CBD5E1': '#D4D4D8', '#E2E8F0': '#E4E4E7',
    '#E9ECF1': '#E4E4E7', '#EEF2F6': '#F4F4F5', '#EEF1F5': '#F4F4F5', '#EBEEF3': '#F4F4F5',
    '#F1F5F9': '#F4F4F5', '#F8FAFC': '#FAFAFA', '#F7F8FA': '#F4F4F5', '#556378': '#71717A', '#5E6E84': '#71717A',
}
RGB = {'15,23,42': '9,9,11', '10,26,86': '9,9,11', '10,30,90': '9,9,11', '37,99,235': '24,24,27', '29,78,216': '24,24,27'}

def zinc(s, band):
    s, n = re.subn(r'\.band\{[^}]*\}', lambda m: band, s, count=1)
    slots = None
    m = re.search(r"const SLOTS = \[.*?\];", s)
    if m:
        slots = m.group(0).replace("['#475569', '#F1F5F9']", "['#52525B', '#F4F4F5']")
        s = s.replace(m.group(0), '@@SLOTS@@')
    s = re.sub(r'#[0-9A-Fa-f]{6}\b', lambda m: HEX.get(m.group(0).upper(), m.group(0)), s)
    s = re.sub(r'rgba\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,', lambda m: 'rgba(' + RGB.get(f'{m.group(1)},{m.group(2)},{m.group(3)}', f'{m.group(1)},{m.group(2)},{m.group(3)}') + ',', s)
    if slots:
        s = s.replace('@@SLOTS@@', slots)
    return s

def sync(folder, skip):
    main = open(os.path.join(folder, 'Main.dc.html')).read()
    h = re.search(r'<helmet>.*?</helmet>', main, re.S).group(0)
    n = 0
    for f in glob.glob(os.path.join(folder, '*.dc.html')):
        if os.path.basename(f) in skip: continue
        t = open(f).read(); t2 = re.sub(r'<helmet>.*?</helmet>', lambda m: h, t, count=1, flags=re.S)
        if t2 != t: open(f, 'w').write(t2); n += 1
    return n

root = sys.argv[1]
c2 = os.path.join(root, 'umo-canvas2/project'); c3 = os.path.join(root, 'umo-canvas3/project')
p = os.path.join(c2, 'Main.dc.html'); out = zinc(open(p).read(), '.band{background-color:#18181B;padding-bottom:72px}'); open(p, 'w').write(out)
p = os.path.join(c2, 'ChangePassword.dc.html'); out = zinc(open(p).read(), ''); open(p, 'w').write(out)
p = os.path.join(c3, 'Main.dc.html'); out = zinc(open(p).read(), '.band{background-color:#18181B}'); open(p, 'w').write(out)
print('c2 synced', sync(c2, {'Main.dc.html', 'Specs.dc.html', 'ChangePassword.dc.html'}))
print('c3 synced', sync(c3, {'Main.dc.html', 'Specs.dc.html'}))
