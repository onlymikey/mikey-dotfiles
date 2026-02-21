#!/usr/bin/env bash
set -euo pipefail

# Cycle: balanced -> performance -> power-saver -> balanced ...
# Requires: powerprofilesctl (power-profiles-daemon)
current="$(powerprofilesctl get 2>/dev/null || true)"

case "$current" in
  balanced)     next="performance" ;;
  performance)  next="power-saver" ;;
  power-saver)  next="balanced" ;;
  *)            next="balanced" ;; # fallback
esac

powerprofilesctl set "$next"

# Optional: desktop notification (won't open a terminal)
command -v notify-send >/dev/null 2>&1 && notify-send "Power profile" "Switched to: $next" -t 1200
