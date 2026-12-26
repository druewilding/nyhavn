#!/bin/bash
# Screenshot the page in headless Chrome (macOS).
#   screenshot.sh <out.png> [width] [height] [pixel ratio]
set -euo pipefail
root=$(cd "$(dirname "$0")/../../../.." && pwd)
profile=$(mktemp -d)
trap 'rm -rf "$profile"' EXIT
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --disable-gpu \
  --hide-scrollbars --user-data-dir="$profile" --window-size="${2:-1500},${3:-1200}" \
  --force-device-scale-factor="${4:-1}" --screenshot="$1" "file://$root/index.html" 2>/dev/null
echo "$1"
