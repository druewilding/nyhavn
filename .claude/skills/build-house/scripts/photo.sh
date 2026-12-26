#!/bin/bash
# Look closely at a reference photo (macOS, uses sips). Coordinates are photo pixels.
#   photo.sh crop   <image> <x> <y> <width> <height> <scale> <out.png>
#   photo.sh colour <image> <x> <y>     average colour of a 12px square, as rgb()
set -euo pipefail

cut_out() { # image x y width height out
  local image_width image_height
  image_width=$(sips -g pixelWidth "$1" | awk '/pixelWidth/ {print $2}')
  image_height=$(sips -g pixelHeight "$1" | awk '/pixelHeight/ {print $2}')
  # sips silently crops from the wrong place when the crop reaches the edge
  if (($2 + $4 >= image_width || $3 + $5 >= image_height)); then
    echo "Crop must end before the edge of the photo (${image_width}x${image_height})" >&2
    exit 1
  fi
  # sips ignores an offset of 0 0 and crops from the middle, so start one pixel in
  local y=$3
  if (($2 == 0 && $3 == 0)); then y=1; fi
  sips -c "$5" "$4" --cropOffset "$y" "$2" "$1" --out "$6" >/dev/null
}

case "${1:-}" in
  crop)
    cut_out "$2" "$3" "$4" "$5" "$6" "$8"
    sips -z $(($6 * $7)) $(($5 * $7)) "$8" >/dev/null
    echo "$8"
    ;;
  colour)
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    cut_out "$2" "$3" "$4" 12 12 "$tmp/a.png"
    sips -s format bmp -z 1 1 "$tmp/a.png" --out "$tmp/a.bmp" >/dev/null
    python3 -c '
import sys
d = open(sys.argv[1], "rb").read()
o = int.from_bytes(d[10:14], "little")
print(f"rgb({d[o + 2]}, {d[o + 1]}, {d[o]})")' "$tmp/a.bmp"
    ;;
  *)
    sed -n '2,4p' "$0"
    exit 1
    ;;
esac
