#!/usr/bin/env bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
set -euo pipefail

sudo pkill -f 'openhd -a' 2>/dev/null || true
sudo pkill -x openhd 2>/dev/null || true
sudo nmcli con delete ohd_wifi_hotspot 2>/dev/null || true
