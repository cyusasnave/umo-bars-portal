import re, sys, json
en = json.load(open(sys.argv[1]))
lower = {k.lower(): (k, v) for k, v in en.items()}
files = sys.argv[2:]
seen = []
for f in files:
    src = open(f).read()
    for m in re.finditer(r'translate\(\s*(["`\'])(.*?)\1', src, re.S):
        k = m.group(2)
        if k not in seen:
            seen.append(k)
for k in seen:
    hit = lower.get(k.lower())
    print(f"{k!r} -> {hit[1]!r}" if hit else f"{k!r} -> MISSING")
