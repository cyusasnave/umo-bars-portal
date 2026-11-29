#!/bin/bash
# usage: shot5.sh <board> <name> [stateJson] [propsJson]
cd "$(dirname "$0")/.."
B=$1; N=$2; ST=${3:-}; PR=${4:-}
node scripts/render_static.js umo-canvas0/project/$B preview/c0w/$N.html "$ST" ../blobs "$PR" >/dev/null || exit 1
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --user-data-dir=preview/chrome-prof --hide-scrollbars --window-size=393,852 --virtual-time-budget=6000 --screenshot=preview/c0w/$N.png "file://$PWD/preview/c0w/$N.html" >/dev/null 2>&1
echo preview/c0w/$N.png
