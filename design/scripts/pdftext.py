import re, sys, zlib
data = open(sys.argv[1], 'rb').read()
out = []
for m in re.finditer(rb'stream\r?\n(.*?)\r?\nendstream', data, re.S):
    s = m.group(1)
    try:
        d = zlib.decompress(s)
    except Exception:
        continue
    texts = re.findall(rb'\((.*?)\)\s*Tj|\[(.*?)\]\s*TJ', d, re.S)
    line = []
    for a, b in texts:
        if a:
            line.append(a.decode('latin1'))
        else:
            parts = re.findall(rb'\((.*?)\)', b)
            line.append(''.join(p.decode('latin1') for p in parts))
    if line:
        out.append(' | '.join(line))
print('\n'.join(out)[:6000])
