#!/usr/bin/env bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CARD="${1:-${OPENHD_CARD:-wlan2}}"
LOG_FILE="${OPENHD_LOG_FILE:-$REPO_DIR/logs/openhd_air_live.log}"

printf '%s\n' '--- systemctl openhd-sys-utils.service ---'
systemctl status openhd-sys-utils.service --no-pager -l || true
printf '\n%s\n' '--- systemctl spinal-agent.service ---'
systemctl status spinal-agent.service --no-pager -l || true
printf '\n%s\n' '--- systemctl spinal-openhd-telemetry-bridge.service ---'
systemctl status spinal-openhd-telemetry-bridge.service --no-pager -l || true
printf '\n%s\n' '--- iw dev ---'
iw dev
printf '\n%s\n' '--- iwconfig ---'
iwconfig 2>/dev/null || true
printf '\n%s\n' '--- lsmod ---'
lsmod | grep -E 'rtl88x2bu|rtw88|88x2bu' || true
printf '\n%s\n' '--- dkms status ---'
dkms status | grep rtl88x2bu || true
printf '\n%s\n' '--- active connections ---'
nmcli -t -f NAME,DEVICE,TYPE connection show --active || true
printf '\n%s\n' '--- device state ---'
nmcli device status || true
printf '\n%s\n' '--- selected card ---'
printf '%s\n' "$CARD"
printf '\n%s\n' '--- processes ---'
ps -eo pid,ppid,%cpu,%mem,cmd | grep -E 'openhd|openhd_sys_utils|micro_ros_agent|ros2 launch spinal' | grep -v grep || true
printf '\n%s\n' '--- UDP sockets ---'
ss -ulpn | grep -E '14550|14551|5600|58' || true
printf '\n%s\n' '--- txrx.key ---'
sha256sum /usr/local/share/openhd/txrx.key 2>/dev/null || true
printf '\n%s\n' '--- air markers ---'
ls -l /boot/air.txt /boot/openhd/air.txt /boot/OpenHD/air.txt 2>/dev/null || true
printf '\n%s\n' '--- log tail ---'
tail -n 60 "$LOG_FILE" 2>/dev/null || true
