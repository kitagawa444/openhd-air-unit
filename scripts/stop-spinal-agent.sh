#!/usr/bin/env bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
set -euo pipefail

sudo systemctl stop spinal-openhd-telemetry-bridge.service 2>/dev/null || true
sudo systemctl stop spinal-agent.service
echo "spinal agent stopped"
