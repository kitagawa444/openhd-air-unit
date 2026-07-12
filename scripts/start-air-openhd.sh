#!/usr/bin/env bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CARD="${1:-${OPENHD_CARD:-wlan2}}"
INSTALLED_BIN="/usr/local/bin/openhd"
LOG_FILE="${OPENHD_LOG_FILE:-$REPO_DIR/logs/openhd_air_live.log}"
RUN_AS_USER="${SUDO_USER:-${USER:-khadas}}"

if RUN_AS_HOME="$(getent passwd "$RUN_AS_USER" | cut -d: -f6)"; then
  :
else
  RUN_AS_HOME="/home/$RUN_AS_USER"
fi

BUILD_BIN="$RUN_AS_HOME/wifi/OpenHD/build/openhd"

run_root() {
  if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
    "$@"
  else
    sudo "$@"
  fi
}

if [[ -x "$BUILD_BIN" ]]; then
  OPENHD_BIN="$BUILD_BIN"
elif [[ -x "$INSTALLED_BIN" ]]; then
  OPENHD_BIN="$INSTALLED_BIN"
else
  echo "openhd binary not found in $BUILD_BIN or $INSTALLED_BIN" >&2
  exit 1
fi

mkdir -p "$(dirname "$LOG_FILE")"

run_root pkill -f 'openhd -a' 2>/dev/null || true
run_root systemctl restart openhd-sys-utils.service
run_root nmcli con delete ohd_wifi_hotspot 2>/dev/null || true
run_root nmcli dev set "$CARD" managed no || true
run_root ip link set "$CARD" down
run_root iw dev "$CARD" set type monitor
run_root ip link set "$CARD" up
run_root iwconfig "$CARD" channel 36

cd "$(dirname "$OPENHD_BIN")"
if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
  exec "./$(basename "$OPENHD_BIN")" -a 2>&1 | tee "$LOG_FILE"
else
  exec sudo "./$(basename "$OPENHD_BIN")" -a 2>&1 | tee "$LOG_FILE"
fi
