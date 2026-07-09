#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CARD="${1:-${OPENHD_CARD:-wlan2}}"
BUILD_BIN="$HOME/wifi/OpenHD/build/openhd"
INSTALLED_BIN="/usr/local/bin/openhd"
LOG_FILE="${OPENHD_LOG_FILE:-$REPO_DIR/logs/openhd_air_live.log}"

if [[ -x "$BUILD_BIN" ]]; then
  OPENHD_BIN="$BUILD_BIN"
elif [[ -x "$INSTALLED_BIN" ]]; then
  OPENHD_BIN="$INSTALLED_BIN"
else
  echo "openhd binary not found in $BUILD_BIN or $INSTALLED_BIN" >&2
  exit 1
fi

mkdir -p "$(dirname "$LOG_FILE")"

sudo pkill -f '/openhd -a' 2>/dev/null || true
sudo systemctl restart openhd-sys-utils.service
sudo nmcli con delete ohd_wifi_hotspot 2>/dev/null || true
sudo nmcli dev set "$CARD" managed no || true
sudo ip link set "$CARD" down
sudo iw dev "$CARD" set type monitor
sudo ip link set "$CARD" up
sudo iwconfig "$CARD" channel 36

cd "$(dirname "$OPENHD_BIN")"
exec sudo "./$(basename "$OPENHD_BIN")" -a 2>&1 | tee "$LOG_FILE"
