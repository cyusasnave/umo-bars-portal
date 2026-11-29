#!/bin/bash
# usage: shotc.sh <canvasNum> <board> <name> [propsJson]
cd "$(dirname "$0")/.."
C=$1; B=$2; N=$3; PR=${4:-}
mkdir -p preview/nav
node scripts/render_static.js umo-canvas$C/project/$B preview/nav/$N.html "" ../blobs "$PR" >/dev/null || exit 1
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --user-data-dir=preview/chrome-prof --hide-scrollbars --window-size=393,852 --virtual-time-budget=6000 --screenshot=preview/nav/$N.png "file://$PWD/preview/nav/$N.html" >/dev/null 2>&1
