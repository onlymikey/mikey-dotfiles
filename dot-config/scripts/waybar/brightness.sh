#!/usr/bin/env bash
set -euo pipefail

# brightnessctl output example: "Current brightness: 50% (500)"
pct="$(brightnessctl -m | awk -F',' '{print $4}' | sed 's/%//')"
pct="${pct:-0}"

# Pick a nice icon (Font Awesome)
icon=""
if   (( pct >= 80 )); then icon=""
elif (( pct >= 40 )); then icon=""
else                       icon=""
fi

tooltip="Brightness: ${pct}%\nScroll to adjust"
echo "{\"text\":\"${icon}  ${pct}%\",\"tooltip\":\"${tooltip}\"}"
