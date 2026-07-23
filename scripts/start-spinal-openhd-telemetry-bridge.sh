#!/usr/bin/env bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVICE_NAME="spinal-openhd-telemetry-bridge.service"
SERVICE_SOURCE="$REPO_DIR/configs/$SERVICE_NAME"
SYSTEM_SERVICE="/etc/systemd/system/$SERVICE_NAME"
LOG_FILE="$REPO_DIR/logs/spinal_openhd_telemetry_bridge.log"

if ! sudo cmp -s "$SERVICE_SOURCE" "$SYSTEM_SERVICE"; then
  sudo install -m 0644 "$SERVICE_SOURCE" "$SYSTEM_SERVICE"
  sudo systemctl daemon-reload
fi

sudo systemctl start "$SERVICE_NAME"
sudo systemctl is-active --quiet "$SERVICE_NAME"

for _ in {1..50}; do
  [[ -L /tmp/openhd_fc_uart ]] && break
  sleep 0.1
done

if [[ ! -L /tmp/openhd_fc_uart ]]; then
  echo "Telemetry bridge started but /tmp/openhd_fc_uart was not created." >&2
  exit 1
fi

BRIDGE_PID="$(sudo systemctl show "$SERVICE_NAME" --property=MainPID --value)"

echo "spinal OpenHD telemetry bridge started (pid $BRIDGE_PID)"
echo "PTY: /tmp/openhd_fc_uart"
echo "log: $LOG_FILE"
