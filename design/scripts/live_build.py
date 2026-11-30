"""Assemble the Live app canvas from the module canvases (1-8).

Copies each module's prototype boards (and everything they link to or import)
into its own folder, swaps the cross-canvas placeholders for real links, and
writes the index. Run after any module canvas changes, then publish.
"""
import json, os, re, shutil, sys

ROOT = os.path.join(os.path.dirname(__file__), '..')
OUT = os.path.join(ROOT, 'umo-live', 'project')
MODS = [('auth', 1, 'Splash and sign in'), ('home', 2, 'Home and settings'), ('orders', 3, 'Orders'), ('inventory', 4, 'Inventory'),
        ('finance', 5, 'Finance'), ('reports', 6, 'Reports'), ('admin', 7, 'Administration'), ('staff', 8, 'Staff')]
BLOBS = json.load(open(os.path.join(ROOT, 'live_blobs.json'))) if os.path.exists(os.path.join(ROOT, 'live_blobs.json')) else {}
TABS = {'Home': '/home/Main.dc.html', 'Inventory': '/inventory/Main.dc.html', 'Finance': '/finance/Main.dc.html', 'Admin': '/admin/Main.dc.html', 'Reports': '/reports/Main.dc.html'}
HOME_BTN = 'margin-top: 8px; height: 48px; padding: 0 20px; border-radius: 14px; background: #2563EB; color: #FFFFFF; font-size: 15px; font-weight: 600; display: flex; align-items: center; text-decoration: none'


def sub1(s, pat, rep, n=1, flags=0, what=''):
    s2, k = re.subn(pat, rep, s, flags=flags)
    if (n is not None and k != n) or k == 0:
        sys.exit('patch failed (%s): %d matches for %s' % (what, k, pat[:80]))
    return s2


def button_to_link(s, start_pat, href, what):
    m = re.search(start_pat, s)
    if not m:
        sys.exit('patch failed (%s)' % what)
    end = s.index('</button>', m.end())
    tag = m.group(0)
    attrs = re.sub(r'^<button type="button"', '', tag[:-1])
    attrs = re.sub(r'\sonClick="\{\{[^}]*\}\}"', '', attrs)
    if 'style="' in attrs:
        attrs = attrs.replace('style="', 'style="text-decoration: none; display: flex; align-items: center; justify-content: center; ', 1) if 'class=' not in attrs else attrs.replace('style="', 'style="text-decoration: none; ', 1)
    else:
        attrs += ' style="text-decoration: none"'
    return s[:m.start()] + '<a href="%s"%s>' % (href, attrs) + s[m.end():end] + '</a>' + s[end + len('</button>'):]


def tab_links(s):
    def one(m):
        cur, on, inner = m.group(1) or '', m.group(2) or '', m.group(3)
        label = re.sub(r'<[^>]*>[^<]*</span>', '', inner).strip()
        return '<a href="%s"%s class="btab%s" style="text-decoration: none">%s</a>' % (TABS[label], cur, on, inner)
    i = s.index('<nav aria-label="Main"'); j = s.index('</nav>', i)
    block, k = re.subn(r'<button type="button"( aria-current="page")? class="btab( on)?">(.*?)</button>', one, s[i:j])
    if k != 5:
        sys.exit('tab bar patch failed: %d' % k)
    return s[:i] + block + s[j:]


def forgot(s):
    return re.sub(r'<button type="button" onClick="\{\{ forgotPasscode \}\}" style="([^"]*)">Forgot passcode\?</button>',
                  lambda m: '<a href="/auth/Unlock.dc.html" style="%s; display: flex; align-items: center; text-decoration: none">Forgot passcode?</a>' % m.group(1).replace('border: 0; background: transparent; ', ''), s)


def patch(mod, name, s):
    if mod == 'auth':
        if name in ('SignIn.dc.html', 'Unlock.dc.html', 'FirstSignIn.dc.html'):
            s = sub1(s, r'<a href="Main\.dc\.html" style="margin-top: 8px;[^"]*">[^<]*</a>', '<a href="/home/Main.dc.html" style="%s">Open Home</a>' % HOME_BTN, what=name)
            s = re.sub(r" It[’']s designed on Canvas 2\.", '', s)
            s = re.sub(r"Home opens next; it[’']s designed on Canvas 2\.", 'Home opens next.', s)
        if name == 'Setup.dc.html':
            s = sub1(s, r'Home opens here by itself', 'Your business is ready', what=name)
            s = sub1(s, r'<span style="font-size: 15px; line-height: 20px; color: #475569">Designed on Canvas 2\. No success screen or button in between\.</span>',
                     '<a href="/home/Main.dc.html" style="%s">Open Home</a>' % HOME_BTN, what=name)
    if mod == 'home' and name == 'Main.dc.html':
        s = tab_links(s)
        s = sub1(s, r'<button type="button" onClick="\{\{ q\.go \}\}" aria-label="\{\{ q\.aria \}\}" class="qa">(.*?)</button>', r'<a href="{{ q.href }}" aria-label="{{ q.aria }}" class="qa" style="text-decoration: none">\1</a>', flags=re.S, what='quick')
        s = sub1(s, r"go: \(\) => this\.flash\(msg\) \}\)\)", "go: () => this.flash(msg), href: ({ 'Open tabs, 5': '/orders/Main.dc.html', 'New purchase': '/inventory/PurchaseForm.dc.html', 'Record a payment made': '/finance/NewMade.dc.html', 'Client loans': '/reports/ClientLoans.dc.html' })[aria] }))", what='quick href')
        s = button_to_link(s, r'<button type="button" style="height: 48px; border: 0; border-radius: 14px; background: #EFF6FF; color: #1D4ED8; font-size: 15px; font-weight: 600; display: flex; align-items: center; justify-content: center; gap: 4px">(?=All client loans)', '/reports/ClientLoans.dc.html', 'client loans')
        s = button_to_link(s, r'<button type="button" style="height: 40px; border: 0; border-radius: 20px; background: #EFF6FF; color: #1D4ED8; padding: 0 14px; font-size: 15px; font-weight: 600; display: flex; align-items: center; gap: 4px">', '/inventory/PurchaseForm.dc.html', 'stock purchase')
        s = button_to_link(s, r'<button type="button" onClick="\{\{ lockNow \}\}" class="row"[^>]*>', '/auth/Unlock.dc.html', 'lock now')
        s = button_to_link(s, r'<button type="button" onClick="\{\{ signOut \}\}" style="[^"]*">', '/auth/Main.dc.html', 'sign out')
    if mod in ('orders', 'inventory', 'finance', 'reports', 'admin') and name == 'Main.dc.html':
        s = tab_links(s)
    if mod == 'orders' and name == 'Main.dc.html':
        s = button_to_link(s, r'<button type="button" onClick="\{\{ backToInventory \}\}" aria-label="Back to Inventory" class="navback" style="margin-left: -2px">', '/inventory/Main.dc.html', 'orders back')
    if mod == 'inventory' and name == 'Main.dc.html':
        s = sub1(s, r"\['Main\.dc\.html', 'receipt_long', 'Orders'", "['/orders/Main.dc.html', 'receipt_long', 'Orders'", what='orders row')
    if mod == 'staff' and name == 'Main.dc.html':
        s = button_to_link(s, r'<button type="button" onClick="\{\{ openSettings \}\}" aria-label="Settings" class="wbtn">', '/home/SheetAccount.dc.html', 'staff settings')
    if mod == 'staff' and name == 'PermissionTypes.dc.html':
        s = button_to_link(s, r'<button type="button" onClick="\{\{ back \}\}" aria-label="Back to Purchases" class="navback">', '/admin/PermSubject.dc.html', 'perm back')
    s = forgot(s)
    for old, new in BLOBS.items():
        s = s.replace('/_blob/' + old, '/_blob/' + new)
    return s


def refs(s):
    local = set(re.findall(r'href="([A-Za-z0-9_]+\.dc\.html)"', s)) | set(re.findall(r"'([A-Za-z0-9_]+\.dc\.html)'", s)) | set(n + '.dc.html' for n in re.findall(r'<dc-import name="([A-Za-z0-9_]+)"', s))
    cross = set(re.findall(r'href="/([a-z]+)/([A-Za-z0-9_]+\.dc\.html)"', s)) | set(re.findall(r"'/([a-z]+)/([A-Za-z0-9_]+\.dc\.html)'", s))
    return local, cross


def main():
    if os.path.exists(OUT):
        shutil.rmtree(OUT)
    os.makedirs(OUT)
    want = {m: set() for m, _, _ in MODS}
    srcmeta = {}
    for mod, c, _ in MODS:
        d = json.load(open(os.path.join(ROOT, 'umo-canvas%d' % c, 'project', 'canvas.json')))
        srcmeta[mod] = d['boards']
        want[mod] |= {k for k, v in d['boards'].items() if v.get('page') == 'flows'}
    for t in TABS.values():
        want[t.split('/')[1]].add(t.split('/')[2])
    done = {m: {} for m in want}
    changed = True
    while changed:
        changed = False
        for mod, c, _ in MODS:
            src = os.path.join(ROOT, 'umo-canvas%d' % c, 'project')
            for name in sorted(want[mod] - set(done[mod])):
                s = patch(mod, name, open(os.path.join(src, name)).read())
                done[mod][name] = s
                local, cross = refs(s)
                for l in local:
                    if l not in want[mod]:
                        want[mod].add(l); changed = True
                for cm, cn in cross:
                    if cn not in want[cm]:
                        want[cm].add(cn); changed = True
            if set(done[mod]) != want[mod]:
                changed = True
    used_blobs = set()
    for mod, c, _ in MODS:
        src = os.path.join(ROOT, 'umo-canvas%d' % c, 'project')
        os.makedirs(os.path.join(OUT, mod))
        for f in os.listdir(src):
            if f.endswith('.css'):
                s = open(os.path.join(src, f)).read()
                for old, new in BLOBS.items():
                    s = s.replace('/_blob/' + old, '/_blob/' + new)
                open(os.path.join(OUT, mod, f), 'w').write(s)
        for name, s in done[mod].items():
            open(os.path.join(OUT, mod, name), 'w').write(s)
            used_blobs |= set(re.findall(r'/_blob/([0-9a-f]{32})', s))
    boards = {'Main.dc.html': {'x': 0, 'y': 0, 'w': 393, 'h': 852, 'title': 'Start here', 'page': 'start', 'is_interactive': True}}
    order = ['Main.dc.html']
    pages = [{'id': 'start', 'name': 'Start'}]
    for mod, c, label in MODS:
        pages.append({'id': mod, 'name': label})
        names = sorted(done[mod], key=lambda n: (0 if n == 'Main.dc.html' else 1 if srcmeta[mod].get(n, {}).get('page') == 'flows' else 2, n))
        for i, n in enumerate(names):
            m = srcmeta[mod].get(n, {'w': 393, 'h': 852, 'title': n[:-8]})
            key = '%s/%s' % (mod, n)
            boards[key] = {'x': (i % 8) * 473, 'y': (i // 8) * 1272, 'w': m['w'], 'h': m['h'], 'title': m.get('title') or n[:-8], 'page': mod, 'is_interactive': True}
            order.append(key)
    idx = {'v': 3, 'createdOnFiles': {'v': 1, 'at': '2026-11-29T20:00:00Z'}, 'title': 'Umo Bars Portal · Live app',
           'launch': {'view': 'focused', 'file': 'Main.dc.html'}, 'pages': pages, 'boards': boards, 'order': order, 'notes': {}, 'designSystems': []}
    old = os.path.join(ROOT, 'umo-live', 'canvas.keep.json')
    if os.path.exists(old):
        idx['createdOnFiles'] = json.load(open(old))['createdOnFiles']
    json.dump(idx, open(os.path.join(OUT, 'canvas.json'), 'w'), indent=2, ensure_ascii=False)
    launcher = open(os.path.join(ROOT, 'umo-live', 'Main.src.html')).read()
    for old_id, new in BLOBS.items():
        launcher = launcher.replace('/_blob/' + old_id, '/_blob/' + new)
    open(os.path.join(OUT, 'Main.dc.html'), 'w').write(launcher)
    used_blobs |= set(re.findall(r'/_blob/([0-9a-f]{32})', launcher))
    json.dump(sorted(used_blobs), open(os.path.join(ROOT, 'umo-live', 'used_blobs.json'), 'w'))
    print({m: len(done[m]) for m in done}, 'boards', len(boards), 'blobs', len(used_blobs))


main()
