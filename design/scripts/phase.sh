#!/bin/bash
# usage: phase.sh <board> <name> <seconds>
cd "$(dirname "$0")/.."
B=$1; N=$2; T=$3
mkdir -p preview/c9
node scripts/render_static.js umo-canvas9/project/$B preview/c9/$N.html "" ../blobs "" >/dev/null || exit 1
python3 - "$N" "$T" <<'PY'
import sys
p='preview/c9/%s.html'%sys.argv[1]; s=open(p).read()
css='<style>*,*::before,*::after{animation-play-state:paused!important;animation-delay:-%ss!important}</style>'%sys.argv[2]
s=s.replace('</head>',css+'</head>',1) if '</head>' in s else css+s
open(p,'w').write(s)
PY
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --user-data-dir=preview/chrome-prof --hide-scrollbars --window-size=393,852 --virtual-time-budget=3000 --screenshot=preview/c9/$N.png "file://$PWD/preview/c9/$N.html" >/dev/null 2>&1
