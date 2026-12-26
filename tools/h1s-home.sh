#!/usr/bin/env bash
# Change only Aerial's Home Guard on an already configured H1S. No package changes.
set -euo pipefail
case "${1:-}" in
  enable|restore|status) mode=$1 ;;
  *) echo "Usage: TV=<connected-adb-serial> $0 enable|restore|status" >&2; exit 2 ;;
esac
: "${TV:?Set TV to the serial shown by adb devices}"
tv() { adb -s "$TV" shell "$@" </dev/null | tr -d '\r'; }
guard=app.orchard.tv/app.orchard.tv.guard.HomeGuardService
short=app.orchard.tv/.guard.HomeGuardService
services() { tv settings get secure enabled_accessibility_services; }
fail() { echo "$1" >&2; exit 1; }

[[ $(tv getprop ro.build.display.id) == *guava_H1Pro* ]] || fail "Unexpected firmware. No changes made."
before=$(services)
if [[ $mode == status ]]; then
  echo "$before"
  tv dumpsys accessibility
  exit
fi
[[ $before =~ ^[a-zA-Z0-9_./:]+$ && $before != null ]] || fail "Cannot safely edit the existing service list."
if [[ $mode == enable ]]; then
  [[ $(tv pm path app.orchard.tv) == package:* ]] || fail "Install Aerial first."
  [[ $(tv settings get secure accessibility_enabled) == 1 ]] || fail "Enable accessibility first."
  case ":${before}:" in
    *":$guard:"*|*":$short:"*) after=$before ;;
    *) after="$before:$guard" ;;
  esac
else
  after=$(printf '%s\n' "$before" | tr ':' '\n' | awk -v g="$guard" -v s="$short" '$0 != g && $0 != s' | paste -sd ':' -)
fi
if [[ $before != "$after" ]]; then
  [[ $(services) == "$before" ]] || fail "Service list changed. Retry."
  tv "settings put secure enabled_accessibility_services '$after'"
  [[ $(services) == "$after" ]] || fail "Could not verify the new service list."
fi
echo "Configured services: $after"
