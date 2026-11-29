import sys

p = sys.argv[1]
s = open(p).read()

def rep(a, b, n=1):
    global s
    assert s.count(a) == n, (a[:100], s.count(a))
    s = s.replace(a, b)

css = '''.band{background-color:#2563EB;background-image:radial-gradient(120% 90% at 50% 0%,rgba(255,255,255,0.12) 0%,rgba(255,255,255,0) 60%);border-bottom-left-radius:50% 16px;border-bottom-right-radius:50% 16px}
.tbtn>.c{transition:transform 120ms cubic-bezier(0.2,0.8,0.2,1),background-color 200ms ease,box-shadow 200ms ease,color 200ms ease}
.tbtn.bare>.c{background-color:rgba(255,255,255,0);color:#FFFFFF;box-shadow:0 0 0 1px rgba(15,23,42,0),0 1px 2px rgba(15,23,42,0)}
.glass{background:rgba(10,30,90,0.22);-webkit-backdrop-filter:blur(24px) saturate(1.6);backdrop-filter:blur(24px) saturate(1.6);box-shadow:inset 0 1px 0 rgba(255,255,255,0.22),inset 0 0 0 1px rgba(255,255,255,0.14)}
.gseg{height:44px;border-radius:14px;padding:4px;display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:2px;box-sizing:border-box}
.gseg button{border:0;border-radius:10px;background:transparent;font-size:15px;line-height:20px;font-weight:500;color:rgba(255,255,255,0.86);transition:background-color 150ms ease,color 150ms ease}
.gseg button.on{background:#FFFFFF;color:#1D4ED8;font-weight:600;box-shadow:0 1px 3px rgba(15,23,42,0.18)}
.pchip{height:44px;border:0;border-radius:22px;padding:0 12px 0 4px;display:flex;align-items:center;gap:8px;font-size:15px;line-height:20px;color:#FFFFFF;white-space:nowrap;box-shadow:inset 0 1px 0 rgba(255,255,255,0.28),inset 0 0 0 1px rgba(255,255,255,0.18),0 6px 16px rgba(15,23,42,0.14);transition:transform 120ms cubic-bezier(0.2,0.8,0.2,1);-webkit-tap-highlight-color:transparent}
.pchip:active{transform:scale(0.97)}
.pchip-ic{width:36px;height:36px;border-radius:18px;background:#FFFFFF;color:#2563EB;display:flex;align-items:center;justify-content:center;box-shadow:0 1px 2px rgba(15,23,42,0.14)}
.pchip-ic .ms{font-size:20px;font-variation-settings:'FILL' 1,'wght' 400,'GRAD' 0,'opsz' 20}
.gbtn{position:relative;flex-shrink:0;width:44px;height:44px;border:0;border-radius:22px;color:#FFFFFF;display:flex;align-items:center;justify-content:center;transition:transform 120ms cubic-bezier(0.2,0.8,0.2,1)}
.gbtn:active{transform:scale(0.95)}
.gbtn.on{background:#FFFFFF;color:#1D4ED8}
.gchip{height:40px;border:0;border-radius:20px;background:rgba(255,255,255,0.18);color:#FFFFFF;padding:0 8px 0 14px;display:flex;align-items:center;gap:4px;font-size:15px;line-height:20px;font-weight:600;white-space:nowrap;box-shadow:inset 0 0 0 1px rgba(255,255,255,0.22)}
.gchip .ms{font-size:18px}
'''
rep('.ochip{', css + '.ochip{')

a = s.index('  <div class="scroll topfade"')
b = s.index('    <sc-if value="{{ isLoading }}"')
tile = s[s.index('<span aria-hidden="true" style="flex-shrink: 0; width: 40px; height: 40px; margin-right: 10px;'):]
tile = tile[:tile.index('</svg></span>') + len('</svg></span>')]
tile = tile.replace('background: linear-gradient(90deg, #3B82F6, #1D4ED8); box-shadow: 0 4px 12px rgba(37,99,235,0.25), inset 0 1px 0 rgba(255,255,255,0.18); color: #FFFFFF;',
                    'background: #FFFFFF; box-shadow: 0 4px 12px rgba(15,23,42,0.18); color: #2563EB;').replace('margin-right: 10px; ', '')
header = '''  <div class="scroll" onScroll="{{ onScroll }}" style="position: absolute; inset: 0; overflow-y: auto; padding-bottom: 128px; box-sizing: border-box; display: flex; flex-direction: column">
    <div class="band" style="padding: 54px 16px 56px 16px; display: flex; flex-direction: column; gap: 14px">
      <sc-if value="{{ notSearching }}" hint-placeholder-val="{{ true }}">
        <div style="height: 52px; display: flex; align-items: center; gap: 12px; padding-right: 148px">
          ''' + tile + '''
          <h1 style="margin: 0; font-size: 34px; line-height: 41px; font-weight: 700; letter-spacing: -0.022em; color: #FFFFFF">Orders</h1>
        </div>
      </sc-if>
      <sc-if value="{{ searching }}" hint-placeholder-val="{{ false }}">
        <div class="a-fade" style="height: 52px; display: flex; align-items: center; gap: 8px">
          <label class="search" style="flex: 1; background: #FFFFFF; box-shadow: 0 4px 12px rgba(15,23,42,0.12)"><span class="ms" aria-hidden="true" style="font-size: 22px">search</span><input type="search" enterkeyhint="search" aria-label="{{ searchPlaceholder }}" placeholder="{{ searchPlaceholder }}" value="{{ q }}" onInput="{{ onSearch }}"><sc-if value="{{ hasQ }}" hint-placeholder-val="{{ false }}"><button type="button" onClick="{{ clearSearch }}" aria-label="Clear search" style="width: 36px; height: 36px; border: 0; background: transparent; display: flex; align-items: center; justify-content: center; color: #64748B"><span class="ms fill" aria-hidden="true" style="font-size: 20px">cancel</span></button></sc-if></label>
          <button type="button" onClick="{{ closeSearch }}" style="height: 44px; border: 0; background: transparent; padding: 0 4px; color: #FFFFFF; font-size: 17px; font-weight: 500">Cancel</button>
        </div>
      </sc-if>

      <div role="tablist" aria-label="Orders" class="gseg glass">
        <sc-for list="{{ tabs }}" as="t" hint-placeholder-count="3"><button type="button" role="tab" aria-selected="{{ t.sel }}" onClick="{{ t.pick }}" class="{{ t.cls }}">{{ t.label }}</button></sc-for>
      </div>

      <div style="display: flex; gap: 8px; align-items: center">
        <button type="button" onClick="{{ openPeriod }}" aria-label="{{ periodAria }}" class="pchip glass tnum"><span class="pchip-ic" aria-hidden="true"><span class="ms">calendar_month</span></span><span style="font-weight: 700">{{ periodName }}</span><span style="color: #DBEAFE">{{ periodSpan }}</span><span class="ms" aria-hidden="true" style="font-size: 20px">expand_more</span></button>
        <sc-if value="{{ isClosed }}" hint-placeholder-val="{{ false }}">
          <button type="button" onClick="{{ openFilter }}" aria-label="{{ filterAria }}" class="{{ filterCls }}" style="margin-left: auto"><span class="ms" aria-hidden="true" style="font-size: 22px">tune</span><sc-if value="{{ hasFilters }}" hint-placeholder-val="{{ false }}"><span class="badge tnum" aria-hidden="true" style="position: absolute; top: -4px; right: -4px; box-shadow: 0 0 0 2px #2563EB">{{ filterCount }}</span></sc-if></button>
        </sc-if>
      </div>

      <sc-if value="{{ hasFilters }}" hint-placeholder-val="{{ false }}">
        <div style="display: flex; flex-wrap: wrap; gap: 8px; align-items: center">
          <sc-for list="{{ appliedChips }}" as="c" hint-placeholder-count="2"><button type="button" onClick="{{ c.remove }}" aria-label="{{ c.aria }}" class="gchip">{{ c.label }}<span class="ms" aria-hidden="true">close</span></button></sc-for>
          <button type="button" onClick="{{ clearFilters }}" style="height: 40px; border: 0; background: transparent; padding: 0 8px; color: #FFFFFF; font-size: 15px; font-weight: 600; text-decoration: underline; text-underline-offset: 3px">Clear all</button>
        </div>
      </sc-if>
    </div>

    <div style="position: relative; margin-top: -40px; padding: 0 16px; display: flex; flex-direction: column">
'''
s = s[:a] + header + s[b:]

# states sit inside the lifted container
rep('''      <div role="status" aria-label="Loading orders" style="margin-top: 24px; display: flex; flex-direction: column; gap: 8px">
        <div class="sk" style="width: 150px; height: 12px; margin-left: 4px"></div>
        <div class="card" style="overflow: hidden">''', '''      <div role="status" aria-label="Loading orders" style="display: flex; flex-direction: column; gap: 8px">
        <div class="card" style="overflow: hidden">''')
rep('<div class="card" style="margin-top: 24px; padding: 28px 24px;', '<div class="card" style="padding: 28px 24px;')
rep('<div style="margin-top: 56px; padding: 0 24px; display: flex; flex-direction: column; align-items: center; gap: 10px; text-align: center">',
    '<div class="card" style="padding: 32px 24px; display: flex; flex-direction: column; align-items: center; gap: 10px; text-align: center">')
rep('<div style="margin-top: 20px; display: flex; flex-direction: column; gap: 16px">', '<div style="display: flex; flex-direction: column; gap: 16px">')

# close the lifted container before the end of the scroll view
end = '''    </sc-if>
  </div>

  <nav aria-label="Main"'''
rep(end, '''    </sc-if>
    </div>
  </div>

  <sc-if value="{{ notSearching }}" hint-placeholder-val="{{ true }}">
    <div style="position: absolute; top: 54px; right: 8px; height: 52px; display: flex; align-items: center; z-index: 3">
      <button type="button" onClick="{{ openSearch }}" aria-label="Search" class="{{ topCls }}"><span class="c"><span class="ms" aria-hidden="true" style="font-variation-settings: 'FILL' 0, 'wght' 600, 'GRAD' 0, 'opsz' 24">search</span></span></button>
      <button type="button" onClick="{{ openClients }}" aria-label="Clients" class="{{ topCls }}"><span class="c"><span class="ms" aria-hidden="true" style="font-size: 23px; font-variation-settings: 'FILL' 1, 'wght' 500, 'GRAD' 0, 'opsz' 24">group</span></span></button>
      <button type="button" onClick="{{ openExport }}" aria-label="{{ exportLabel }}" class="{{ topCls }}"><span class="c"><span class="ms" aria-hidden="true" style="font-variation-settings: 'FILL' 0, 'wght' 600, 'GRAD' 0, 'opsz' 24">ios_share</span></span></button>
    </div>
  </sc-if>

  <nav aria-label="Main"''')

# state + values
rep("      q: v === 'search' ? 'Kevin' : '',", "      q: v === 'search' ? 'Kevin' : '', searchOpen: v === 'search', scrolled: false,")
rep("      onSearch: (e) => this.setState({ q: e.target.value }), clearSearch: () => this.setState({ q: '' }),",
    "      onSearch: (e) => this.setState({ q: e.target.value }), clearSearch: () => this.setState({ q: '' }),\n"
    "      searching: s.searchOpen, notSearching: !s.searchOpen, openSearch: () => this.setState({ searchOpen: true }), closeSearch: () => this.setState({ searchOpen: false, q: '' }),\n"
    "      onScroll: (e) => { const on = e.target.scrollTop > 110; if (on !== this.state.scrolled) this.setState({ scrolled: on }); }, topCls: s.scrolled ? 'tbtn' : 'tbtn bare',")
rep("filterCls: fCount ? 'ochip on' : 'ochip',", "filterCls: fCount ? 'gbtn on' : 'gbtn glass',")
rep("const tabs = [['open', 'Open'], ['paid', 'Paid'], ['closed', 'Closed']].map(([id, label]) => ({ label, sel: s.tab === id ? 'true' : 'false', cls: s.tab === id ? 'on' : '',",
    "const tabs = [['open', 'Open'], ['paid', 'Paid'], ['closed', 'Closed']].map(([id, label]) => ({ label, sel: s.tab === id ? 'true' : 'false', cls: s.tab === id ? 'on' : '',")
open(p, 'w').write(s)
print('ok')
