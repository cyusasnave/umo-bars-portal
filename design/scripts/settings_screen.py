import re, sys

p = sys.argv[1]
s = open(p).read()

def rep(a, b, n=1):
    global s
    assert s.count(a) == n, (a[:90], s.count(a))
    s = s.replace(a, b)

# motion for a pushed screen
rep('.a-sheet{animation:uSheet 350ms cubic-bezier(0.2,0.8,0.2,1) both}',
    '.a-sheet{animation:uSheet 350ms cubic-bezier(0.2,0.8,0.2,1) both}\n.a-push{animation:uPush 300ms cubic-bezier(0.2,0.8,0.2,1) both}')
rep('@keyframes uSheet{0%{transform:translateY(100%)}100%{transform:none}}',
    '@keyframes uSheet{0%{transform:translateY(100%)}100%{transform:none}}\n@keyframes uPush{0%{transform:translateX(100%)}100%{transform:none}}')
rep('@media (prefers-reduced-motion: reduce){.a-sheet{animation:uFade 200ms ease both}',
    '@media (prefers-reduced-motion: reduce){.a-sheet,.a-push{animation:uFade 200ms ease both}')

# gear button replaces the avatar; both top buttons share the bare-then-circle look
rep('aria-label="{{ bellLabel }}" class="{{ cartClass }}">', 'aria-label="{{ bellLabel }}" class="{{ topCls }}">')
rep('<button type="button" onClick="{{ openAccount }}" aria-label="Account, Aimable Nkurunziza" class="tbtn"><span class="c ini">AN</span></button>',
    '<button type="button" onClick="{{ openSettings }}" aria-label="Settings" class="{{ topCls }}"><span class="c"><span class="ms" aria-hidden="true">settings</span></span></button>')

# lift the account sheet body out and turn it into a pushed screen
a = s.index('  <sc-if value="{{ isAccount }}"')
b = s.index('  <sc-if value="{{ isBusiness }}"')
block = s[a:b]
s = s[:a] + s[b:]
body_start = block.index('        <div style="padding: 12px 4px 0 4px; display: flex; align-items: center; gap: 14px">')
body_end = block.rindex('      </div>\n    </div>\n  </sc-if>')
body = block[body_start:body_end]
screen = '''  <sc-if value="{{ isSettings }}" hint-placeholder-val="{{ false }}">
    <div role="region" aria-label="Settings" class="a-push" style="position: absolute; inset: 0; z-index: 4; background: #F7F8FA; display: flex; flex-direction: column">
      <div style="height: 54px; flex-shrink: 0"></div>
      <div style="height: 48px; padding: 0 8px; display: flex; align-items: center; flex-shrink: 0">
        <button type="button" onClick="{{ closeSettings }}" aria-label="Back to Home" class="tbtn"><span class="c"><span class="ms" aria-hidden="true">chevron_left</span></span></button>
      </div>
      <div class="scroll" style="flex: 1; min-height: 0; overflow-y: auto; padding: 4px 16px 48px 16px; display: flex; flex-direction: column; gap: 20px">
        <h1 style="margin: 0; padding: 0 4px; font-size: 34px; line-height: 41px; font-weight: 700; letter-spacing: -0.022em">Settings</h1>
''' + body + '''      </div>
    </div>
  </sc-if>

'''
t = s.index('  <sc-if value="{{ hasToast }}"')
s = s[:t] + screen + s[t:]

# sub-sheets: title + close instead of "< Account"
for title in ['Switch business', 'Language']:
    pat = re.compile(r'      <div class="shead" style="padding-left: 4px">\n        <button type="button" onClick="\{\{ openAccount \}\}"[^\n]*Account</button>\n        <span class="stitle" style="text-align: center">' + title + r'</span>\n        <span style="width: 96px"></span>\n      </div>')
    s, n = pat.subn('      <div class="shead"><span class="stitle">' + title + '</span><button type="button" class="xbtn" aria-label="Close" onClick="{{ closeSheet }}"><span><span class="ms" aria-hidden="true" style="font-size: 20px">close</span></span></button></div>', s)
    assert n == 1, title

# sign-out alert cancel stays on Settings
rep('<button type="button" onClick="{{ openAccount }}" style="height: 48px; border: 0; background: transparent; color: #2563EB; font-size: 17px; font-weight: 500; border-right: 1px solid #E9ECF1">Cancel</button>',
    '<button type="button" onClick="{{ cancelSignOut }}" style="height: 48px; border: 0; background: transparent; color: #2563EB; font-size: 17px; font-weight: 500; border-right: 1px solid #E9ECF1">Cancel</button>')

# state
rep("    if (sheet === 'range') {", "    let screen = null;\n    if (sheet === 'account') { screen = 'settings'; sheet = null; }\n    if (['business', 'language', 'passcode'].indexOf(sheet) >= 0) screen = 'settings';\n    if (sheet === 'range') {")
rep("      sheet, period, biz: 'khl', lang: 'en',", "      sheet, screen, period, biz: 'khl', lang: 'en',")

# values
rep("cartClass: s.scrolled ? 'tbtn' : 'tbtn bare',", "topCls: s.scrolled ? 'tbtn' : 'tbtn bare',")
rep("      isAccount: s.sheet === 'account', isBusiness:", "      isSettings: s.screen === 'settings', isBusiness:")
rep("openAccount: () => this.setState({ sheet: 'account', overlay: null }),",
    "openSettings: () => this.setState({ screen: 'settings', sheet: null, overlay: null }), closeSettings: () => this.setState({ screen: null, sheet: null }), cancelSignOut: () => this.setState({ overlay: null }),")
rep("    if (x.id === this.state.biz) { this.setState({ sheet: 'account' }); return; }",
    "    if (x.id === this.state.biz) { this.setState({ sheet: null }); return; }")
rep("    this.setState({ sheet: null, switching: true, biz: x.id, open: { mode: null, server: null } });",
    "    this.setState({ sheet: null, screen: null, switching: true, biz: x.id, open: { mode: null, server: null } });")
rep("    this.setState({ lang: id, sheet: 'account', toast:", "    this.setState({ lang: id, sheet: null, toast:")

assert 'openAccount' not in s and 'isAccount' not in s and 'cartClass' not in s, 'leftovers'
open(p, 'w').write(s)
print('ok')
