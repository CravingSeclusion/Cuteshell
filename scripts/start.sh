#!/usr/bin/env bash
# Stop any other Quickshell config (bars would fight over the same edges and shortcuts)
# and start cuteshell in the background.
set -euo pipefail
qs list --all --json 2>/dev/null | jq -r '.[] | select(.config_path | endswith("/cuteshell/shell.qml") | not) | .id' |
    while read -r id; do qs kill --id "$id" >/dev/null; done
qs kill -c cuteshell >/dev/null 2>&1 || true
exec qs -c cuteshell -d
