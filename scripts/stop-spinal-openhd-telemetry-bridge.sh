#!/usr/bin/env bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
set -euo pipefail

sudo systemctl stop spinal-openhd-telemetry-bridge.service
echo "spinal OpenHD telemetry bridge stopped"
