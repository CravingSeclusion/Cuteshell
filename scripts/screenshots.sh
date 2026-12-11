#!/usr/bin/env bash
# Capture the README screenshots. Run it on an empty workspace with cuteshell running.
set -euo pipefail
out="$(cd "$(dirname "$0")/.." && pwd)/screenshots"
mkdir -p "$out"
call() { qs ipc -c cuteshell call "$@" >/dev/null; }
shot() { sleep 1.4; grim "$out/$1.png"; }

call shell close
shot desktop
panels="launcher calendar control session media"
for panel in $panels; do
    call shell open "$panel"
    shot "$panel"
done
call shell close
call shell lockPreview
shot lock
call shell lockPreview
echo "saved to $out"
