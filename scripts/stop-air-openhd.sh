#!/usr/bin/env bash
set -euo pipefail

sudo pkill -f '/openhd -a' 2>/dev/null || true
sudo pkill -x openhd 2>/dev/null || true
sudo nmcli con delete ohd_wifi_hotspot 2>/dev/null || true
