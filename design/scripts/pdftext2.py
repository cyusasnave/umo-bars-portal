import re, sys, zlib
data = open(sys.argv[1], 'rb').read()
streams = []
for m in re.finditer(rb'stream\r?\n(.*?)\r?\nendstream', data, re.S):
    try:
        streams.append(zlib.decompress(m.group(1)))
    except Exception:
        pass
# build cmaps from ToUnicode streams
cmap = {}
for d in streams:
    if b'beginbfchar' in d or b'beginbfrange' in d:
        for a, b in re.findall(rb'<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>', d):
            try:
                cmap[int(a, 16)] = bytes.fromhex(b.decode()).decode('utf-16-be', 'ignore')
            except Exception:
                pass
        for a, b, c in re.findall(rb'<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>', d):
            s, e, t = int(a, 16), int(b, 16), int(c, 16)
            for i in range(s, e + 1):
                cmap[i] = chr(t + i - s)
out = []
for d in streams:
    if b'BT' not in d:
        continue
    line = []
    for tok in re.findall(rb'<([0-9A-Fa-f]+)>|\((.*?)\)|(ET)|(T\*|Td|TD)', d, re.S):
        hx, lit, et, td = tok
        if hx:
            h = hx.decode()
            step = 4 if len(h) % 4 == 0 else 2
            line.append(''.join(cmap.get(int(h[i:i+step], 16), '') for i in range(0, len(h), step)))
        elif lit:
            line.append(lit.decode('latin1'))
        elif td:
            line.append(' ')
        elif et:
            line.append('\n')
    out.append(''.join(line))
txt = '\n'.join(out)
txt = re.sub(r'[ \t]+', ' ', txt)
print(txt[:5000])
