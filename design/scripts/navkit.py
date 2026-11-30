import re, sys

TABS = [('home', 'Home'), ('inventory_2', 'Inventory'), ('account_balance_wallet', 'Finance'), ('shield_person', 'Admin'), ('bar_chart', 'Reports')]
QPLUS_CSS = (".qplus{position:absolute;right:-3px;bottom:-3px;width:24px;height:24px;border-radius:12px;background:#2563EB;color:#FFFFFF;"
             "display:flex;align-items:center;justify-content:center;box-shadow:0 0 0 2.5px #EEF1F9}\n"
             ".qa-c .qplus .ms{font-size:18px;font-variation-settings:'FILL' 0,'wght' 600,'GRAD' 0,'opsz' 24}\n")
QPLUS = '<span class="qplus" aria-hidden="true"><span class="ms">add</span></span>'


def rep1(s, a, b, n=1):
    k = s.count(a)
    if k != n:
        sys.exit('expected %d of %r, found %d' % (n, a[:90], k))
    return s.replace(a, b)


def nav(s, active):
    """Swap every business tab bar in s for the new five tabs, keeping tag type and indent."""
    def one(m):
        head, body = m.group(1), m.group(2)
        ind = re.search(r'\n([ \t]*)<', body).group(1)
        close_ind = re.search(r'\n([ \t]*)$', body).group(1) if re.search(r'\n([ \t]*)$', body) else ''
        is_a = '<a href' in body
        out = []
        for icon, label in TABS:
            on = label == active
            cur = ' aria-current="page"' if on else ''
            cls = 'btab on' if on else 'btab'
            ic = '<span class="ms%s" aria-hidden="true">%s</span>' % (' fill' if on else '', icon)
            if is_a:
                out.append('%s<a href="#"%s class="%s">%s%s</a>' % (ind, cur, cls, ic, label))
            else:
                out.append('%s<button type="button"%s class="%s">%s%s</button>' % (ind, cur, cls, ic, label))
        return head + '\n' + '\n'.join(out) + '\n' + close_ind + '</nav>'
    s2, k = re.subn(r'(<nav aria-label="Main" class="nav"[^>]*>)(.*?)</nav>', one, s, flags=re.S)
    if not k:
        sys.exit('no tab bar found')
    return s2
