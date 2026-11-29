#!/bin/bash
# usage: tall.sh <canvasNum> <board> <name> <height> [propsJson]  — full-length render of a 393-wide board
cd "$(dirname "$0")/.."
C=$1; B=$2; N=$3; H=$4; PR=${5:-}
mkdir -p preview/nav
node scripts/render_static.js umo-canvas$C/project/$B preview/nav/$N.html "" ../blobs "$PR" >/dev/null || exit 1
python3 - "$N" "$H" <<'PY'
import sys
n, h = sys.argv[1], sys.argv[2]
p = 'preview/nav/%s.html' % n
s = open(p).read()
css = '<style>div[style*="height: 852px"],.screen{height:%spx !important}</style>' % h
s = s.replace('</head>', css + '</head>', 1) if '</head>' in s else css + s
open(p, 'w').write(s)
PY
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --user-data-dir=preview/chrome-prof --hide-scrollbars --window-size=393,$H --virtual-time-budget=6000 --screenshot=preview/nav/$N.png "file://$PWD/preview/nav/$N.html" >/dev/null 2>&1
