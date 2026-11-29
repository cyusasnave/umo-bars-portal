import re, sys, glob, os

SHADOW = '0 1px 3px rgba(16,24,40,0.10),0 1px 2px rgba(16,24,40,0.06)'
BORDER = '#E5E7EB'

def css_rule(s, sel, fn):
    pat = re.escape(sel) + r'\{([^}]*)\}'
    m = re.search(pat, s)
    assert m, sel
    return s[:m.start()] + sel + '{' + fn(m.group(1)) + '}' + s[m.end():]

def setprop(body, prop, val):
    if re.search(r'(^|;)' + re.escape(prop) + r':', body):
        return re.sub(r'(^|;)' + re.escape(prop) + r':[^;]*', lambda m: m.group(1) + prop + ':' + val, body, count=1)
    return body + ';' + prop + ':' + val

def card_like(body, radius='8px', border=True):
    body = setprop(body, 'border-radius', radius)
    if border and 'border:1px solid' in body:
        body = re.sub(r'border:1px solid #[0-9A-Fa-f]{6}', 'border:1px solid ' + BORDER, body)
    body = setprop(body, 'box-shadow', SHADOW) if 'box-shadow' in body or border else body
    return body

def common(s):
    s = s.replace('border-radius: 16px', 'border-radius: 8px').replace('border-radius: 14px', 'border-radius: 8px')
    return s

def home(s):
    s = css_rule(s, '.card', lambda b: card_like(b) if 'background' in b else b)
    s = re.sub(r'\.card\{box-shadow:[^}]*\}', '.card{box-shadow:' + SHADOW + '}', s, count=1)
    s = css_rule(s, '.pmcard', lambda b: card_like(b))
    s = css_rule(s, '.pchip', lambda b: setprop(b, 'border-radius', '8px'))
    s = css_rule(s, '.pchip-ic', lambda b: setprop(b, 'border-radius', '4px'))
    s = css_rule(s, '.ptile', lambda b: setprop(b, 'border-radius', '8px'))
    s = css_rule(s, '.rcard', lambda b: setprop(b, 'border-radius', '8px'))
    return common(s)

def orders(s):
    s = css_rule(s, '.card', lambda b: card_like(b))
    s = css_rule(s, '.search', lambda b: setprop(setprop(b, 'border-radius', '8px'), 'box-shadow', '0 0 0 1px ' + BORDER + ',' + SHADOW))
    s = css_rule(s, '.sqbtn', lambda b: setprop(setprop(b, 'border-radius', '8px'), 'box-shadow', '0 0 0 1px ' + BORDER + ',' + SHADOW))
    s = css_rule(s, '.gbtn', lambda b: setprop(b, 'border-radius', '8px'))
    s = css_rule(s, '.pchip', lambda b: setprop(b, 'border-radius', '8px'))
    s = css_rule(s, '.pchip-ic', lambda b: setprop(b, 'border-radius', '4px'))
    s = css_rule(s, '.gchip', lambda b: setprop(b, 'border-radius', '8px'))
    s = css_rule(s, '.ptile', lambda b: setprop(b, 'border-radius', '8px'))
    s = css_rule(s, '.rcard', lambda b: setprop(b, 'border-radius', '8px'))
    s = css_rule(s, '.btn', lambda b: setprop(b, 'border-radius', '8px'))
    s = css_rule(s, '.fld', lambda b: setprop(b, 'border-radius', '8px'))
    return common(s)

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
for path, fn in [(os.path.join(c2, 'Main.dc.html'), home), (os.path.join(c3, 'Main.dc.html'), orders)]:
    src = open(path).read()
    out = fn(src)
    assert len(out) > 1000
    open(path, 'w').write(out)
print('c2 synced', sync(c2, {'Main.dc.html', 'Specs.dc.html', 'ChangePassword.dc.html'}))
print('c3 synced', sync(c3, {'Main.dc.html', 'Specs.dc.html'}))
