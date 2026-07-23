#!/usr/bin/env bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVICE_NAME="spinal-agent.service"
SERVICE_SOURCE="$REPO_DIR/configs/$SERVICE_NAME"
SYSTEM_SERVICE="/etc/systemd/system/$SERVICE_NAME"
LOG_FILE="${SPINAL_AGENT_LOG_FILE:-$REPO_DIR/logs/spinal_agent.log}"

if [[ $# -gt 0 ]]; then
  echo "Device selection is configured in configs/$SERVICE_NAME." >&2
  exit 1
fi

if [[ ! -r "$SERVICE_SOURCE" ]]; then
  echo "Service definition not found: $SERVICE_SOURCE" >&2
  exit 1
fi

if ! sudo cmp -s "$SERVICE_SOURCE" "$SYSTEM_SERVICE"; then
  sudo install -m 0644 "$SERVICE_SOURCE" "$SYSTEM_SERVICE"
  sudo systemctl daemon-reload
fi

sudo systemctl start "$SERVICE_NAME"
sudo systemctl is-active --quiet "$SERVICE_NAME"
AGENT_PID="$(sudo systemctl show "$SERVICE_NAME" --property=MainPID --value)"

echo "spinal agent started (pid $AGENT_PID, device /dev/flight_controller)"
echo "log: $LOG_FILE"
