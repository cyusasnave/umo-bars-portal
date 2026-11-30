import re, sys, os
os.chdir(sys.argv[1])

CSS = r"""
.fld{position:relative;display:flex;align-items:center;gap:12px;height:60px;padding:0 16px;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1px #8190A5,0 1px 2px rgba(15,23,42,0.06);box-sizing:border-box;cursor:text;flex-shrink:0;transition:box-shadow 150ms ease}
.fld:focus-within,.fld.focus{box-shadow:inset 0 0 0 2px #2563EB,0 1px 2px rgba(15,23,42,0.06)}
.fld.err,.fld.err:focus-within{box-shadow:inset 0 0 0 2px #B91C1C,0 1px 2px rgba(15,23,42,0.06)}
.fld.has-act{padding-right:4px}
.fld-ic{flex-shrink:0;width:24px;font-size:22px;text-align:center;color:#64748B;transition:color 150ms ease}
.fld:focus-within .fld-ic,.fld.focus .fld-ic{color:#2563EB}
.fld.err .fld-ic{color:#B91C1C}
.fld-body{position:relative;flex:1;min-width:0;align-self:stretch}
.fld-in{position:absolute;left:0;right:0;bottom:10px;width:100%;height:24px;margin:0;padding:0;border:0;outline:none;background:transparent;font-family:inherit;font-size:17px;line-height:24px;font-weight:500;color:#0F172A}
.fld-in::placeholder{color:transparent;font-weight:400;font-size:17px}
.fld-in:focus::placeholder{color:#5E6E84}
.fld-lbl{position:absolute;left:0;right:0;top:19px;font-size:17px;line-height:22px;font-weight:400;color:#5E6E84;pointer-events:none;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;transition:top 150ms cubic-bezier(0.2,0.8,0.2,1),font-size 150ms cubic-bezier(0.2,0.8,0.2,1),color 150ms ease}
.fld-in:focus~.fld-lbl,.fld-in:not(:placeholder-shown)~.fld-lbl{top:9px;font-size:12px;line-height:16px;font-weight:600;color:#475569}
.fld:focus-within .fld-lbl{color:#1D4ED8}
.fld.err .fld-lbl{color:#B91C1C}
.fld-act{flex-shrink:0;width:48px;height:48px;border:0;border-radius:24px;background:transparent;display:flex;align-items:center;justify-content:center;color:#475569}
.fld-act .ms{font-size:22px}
.fld-ok{flex-shrink:0;font-size:22px;color:#15803D}
.grp{display:flex;flex-direction:column;border-radius:16px;background:#FFFFFF;box-shadow:inset 0 0 0 1px #8190A5,0 1px 2px rgba(15,23,42,0.06)}
.grp>.fld{border-radius:0;box-shadow:none}
.grp>.fld:first-child{border-radius:16px 16px 0 0}
.grp>.fld:last-child{border-radius:0 0 16px 16px}
.grp>.fld+.fld::before{content:'';position:absolute;left:52px;right:0;top:0;height:1px;background:#CBD5E1}
.grp>.fld:focus-within{box-shadow:inset 0 0 0 2px #2563EB;border-radius:16px;z-index:1}
.grp>.fld:focus-within::before,.grp>.fld:focus-within+.fld::before{opacity:0}
.help{display:flex;gap:6px;align-items:flex-start;padding:0 4px;font-size:13px;line-height:18px;color:#475569}
.help .ms{flex-shrink:0;font-size:16px;line-height:18px}
.help.err{color:#B91C1C;font-weight:500}
.intro{display:flex;flex-direction:column;gap:8px}
.intro-ic{width:52px;height:52px;margin-bottom:12px;border-radius:16px;background:#3751B2;color:#FFFFFF;display:flex;align-items:center;justify-content:center;box-shadow:0 1px 2px rgba(30,42,110,0.14),0 8px 20px rgba(30,42,110,0.12)}
.intro-ic .ms{font-size:28px}
.intro h1,.intro h2{margin:0;font-size:30px;line-height:34px;font-weight:700;letter-spacing:-0.03em}
.intro p{margin:0;font-size:17px;line-height:24px;color:#475569}
.fld.lg{height:auto;min-height:112px;padding:12px 16px;gap:14px}
.fld.lg .fld-ic{font-size:32px;width:32px}
.fld.lg .fld-body{display:flex;flex-direction:column-reverse;justify-content:center;gap:4px}
.fld.lg .fld-body .fld-in{position:static;height:auto;font-size:34px;line-height:42px}
.fld.lg .fld-body .fld-lbl{position:static;font-size:23px;line-height:28px;font-weight:600;color:#475569}
.fld.lg .fld-ok{font-size:32px}
.intro.lg .intro-ic{width:72px;height:72px;border-radius:22px}
.intro.lg .intro-ic .ms{font-size:40px}
.intro.lg h1{font-size:44px;line-height:50px}
.intro.lg p{font-size:29px;line-height:36px}
"""

FIELD_ICON = {'Phone number': 'smartphone', 'Password': 'lock', 'New password': 'lock', 'Type it again': 'lock', 'First name': 'person', 'Last name': '',
              'Business name': 'storefront', 'TIN or registration number': 'badge', 'Address': 'location_on', 'Business phone': 'call', 'Email': 'mail',
              'MoMo pay code': 'qr_code_2', 'MoMo account name': 'person'}
ERR_HOLE = {('SignIn', 'Phone number'): 'phoneCls', ('SignUp', 'Phone number'): 'phoneCls', ('Recovery', 'Phone number'): 'phoneCls',
            ('SignUp', 'Type it again'): 'confCls', ('FirstSignIn', 'Type it again'): 'confCls', ('Recovery', 'Type it again'): 'confCls',
            ('Setup', 'TIN or registration number'): 'tinCls', ('Setup', 'Email'): 'emailCls'}
INTRO_ICON = {'Sign in': 'login', "What's your name?": 'person', 'Your phone number': 'smartphone', 'Choose a password': 'password', 'Choose your password': 'password',
              'Choose a new password': 'password', 'Check your messages': 'sms', 'Forgot your password?': 'lock_reset', 'Contact and payments': 'contact_phone',
              'Your businesses': 'storefront', 'Choose a plan': 'workspace_premium', '{{ reviewTitle }}': 'fact_check'}

def fix_input(tag):
    tag = re.sub(r'\s+style="[^"]*"', '', tag)
    if re.search(r'\bclass="', tag):
        tag = re.sub(r'\bclass="([^"]*)"', r'class="fld-in \1"', tag, count=1)
    else:
        tag = tag.replace('<input ', '<input class="fld-in" ', 1)
    if 'placeholder=' not in tag:
        tag = tag.replace('<input ', '<input placeholder=" " ', 1)
    return tag

def field(board, m):
    style, inner = m.group(1), m.group(2)
    lm = re.search(r'<span style="font-size: (?:12|23)px; line-height: (?:16|28)px; font-weight: 600; color: #475569">(.*?)</span>', inner)
    im = re.search(r'<input [^>]*>', inner)
    if not lm or not im:
        return m.group(0)
    label = lm.group(1)
    icon = FIELD_ICON.get(label)
    if icon is None:
        print('  no icon for', board, label); icon = 'edit'
    rest = inner[im.end():]
    trailing = ''
    ok = re.search(r'<sc-if value="\{\{ (\w+) \}\}" hint-placeholder-val="\{\{ (true|false) \}\}"><span class="ms fill" aria-hidden="true" style="[^"]*">check_circle</span></sc-if>', rest)
    if ok:
        trailing += f'<sc-if value="{{{{ {ok.group(1)} }}}}" hint-placeholder-val="{{{{ {ok.group(2)} }}}}"><span class="ms fill fld-ok" aria-hidden="true">check_circle</span></sc-if>'
    elif re.search(r'<span class="ms fill" aria-hidden="true" style="[^"]*">check_circle</span>', rest):
        trailing += '<span class="ms fill fld-ok" aria-hidden="true">check_circle</span>'
    bm = re.search(r'<button type="button"([^>]*?)style="[^"]*">\s*<span class="ms" aria-hidden="true" style="[^"]*">(.*?)</span>\s*</button>', rest)
    act = False
    if bm:
        act = True
        attrs = bm.group(1).strip()
        trailing += f'<button type="button" class="fld-act" {attrs}><span class="ms" aria-hidden="true">{bm.group(2)}</span></button>'
    cls = ['fld']
    if act: cls.append('has-act')
    if 'min-height: 112px' in style: cls.append('lg')
    if '2px #2563EB' in style: cls.append('focus')
    if '2px #B91C1C' in style: cls.append('err')
    hole = ERR_HOLE.get((board, label))
    if hole: cls.append('{{ ' + hole + ' }}')
    ic = f'<span class="ms fld-ic" aria-hidden="true">{icon}</span>' if icon else '<span class="fld-ic" aria-hidden="true"></span>'
    return f'<label class="{" ".join(cls)}">{ic}<span class="fld-body">{fix_input(im.group(0))}<span class="fld-lbl">{label}</span></span>{trailing}</label>'

def intro(m):
    ind, t = m.group('ind'), m.group('t')
    icon = INTRO_ICON.get(t)
    if not icon:
        return m.group(0)
    p = ''
    if m.group('p') is not None:
        pc = ' class="tnum"' if m.group('pc') else ''
        p = f'\n{ind}  <p{pc}>{m.group("p")}</p>'
    return f'{ind}<div class="intro">\n{ind}  <span class="intro-ic" aria-hidden="true"><span class="ms">{icon}</span></span>\n{ind}  <h1>{t}</h1>{p}\n{ind}</div>'

INTRO_RE = re.compile(r'(?P<ind>[ ]*)<div style="display: flex; flex-direction: column; gap: 8px">\n[ ]*<h1 style="margin: 0; font-size: 30px; line-height: 34px; font-weight: 700; letter-spacing: -0.03em">(?P<t>.*?)</h1>(?:\n[ ]*<p (?P<pc>class="tnum" )?style="margin: 0; font-size: 15px; line-height: 20px; color: #475569">(?P<p>.*?)</p>)?\n[ ]*</div>')
H2_RE = re.compile(r'<h2 style="margin: 0; font-size: 30px; line-height: 34px; font-weight: 700; letter-spacing: -0.03em">(.*?)</h2>')
FIELD_RE = re.compile(r'<label style="((?:height: 64px|min-height: 112px)[^"]*)">(.*?)</label>', re.S)

boards = ['SignIn', 'SignUp', 'FirstSignIn', 'Recovery', 'Setup', 'SignInSE', 'SignInAndroid', 'SignInLargeText', 'ErrorStates', 'Unlock']
for b in boards:
    p = b + '.dc.html'; s = open(p, encoding='utf-8').read()
    i = s.index('</style>'); s = s[:i] + CSS.strip() + '\n' + s[i:]
    n0 = len(FIELD_RE.findall(s))
    s = FIELD_RE.sub(lambda m: field(b, m), s)
    s = INTRO_RE.sub(intro, s)
    if b == 'ErrorStates':
        s = H2_RE.sub(lambda m: f'<div class="intro"><span class="intro-ic" aria-hidden="true"><span class="ms">{INTRO_ICON.get(m.group(1), "info")}</span></span><h2>{m.group(1)}</h2></div>', s)
    s = s.replace('value="{ phoneErrShown }" hint-placeholder-val="{ false }"', 'value="{{ phoneErrShown }}" hint-placeholder-val="{{ false }}"')
    s = re.sub(r'<span ((?:id="[^"]*" )?(?:role="alert" )?)style="display: flex; gap: 6px; align-items: flex-start; padding: 0 4px; font-size: 15px; line-height: 20px; color: #B91C1C"><span class="ms" aria-hidden="true" style="font-size: 20px">error</span>',
               r'<span \1class="help err"><span class="ms" aria-hidden="true">error</span>', s)
    s = s.replace('<span style="display: flex; gap: 8px; align-items: center; font-size: 15px; line-height: 20px; color: {{ r.color }}"><span class="ms" aria-hidden="true" style="font-size: 20px">{{ r.icon }}</span>',
                  '<span class="help" style="color: {{ r.color }}"><span class="ms" aria-hidden="true">{{ r.icon }}</span>')
    s = s.replace('<span aria-live="polite" style="padding: 0 4px; font-size: 15px; line-height: 20px; color: #475569">{{ namePreview }}</span>', '<span aria-live="polite" class="help">{{ namePreview }}</span>')
    s = re.sub(r'style="padding: 0 4px; display: flex; gap: 6px; align-items: flex-start; font-size: 15px; line-height: 20px; color: (\{\{ \w+ \}\})"', r'class="help" style="color: \1"', s)
    s = s.replace('<span class="ms" aria-hidden="true" style="font-size: 18px; line-height: 20px">error</span>', '<span class="ms" aria-hidden="true">error</span>')
    s = s.replace('<span style="padding: 0 4px; font-size: 15px; line-height: 20px; color: #475569">Printed on receipts so clients can pay you by MoMo.</span>', '<span class="help">Printed on receipts so clients can pay you by MoMo.</span>')
    open(p, 'w', encoding='utf-8').write(s)
    print(b, 'fields', n0, 'left', len(FIELD_RE.findall(s)), 'intros', s.count('class="intro"'))
