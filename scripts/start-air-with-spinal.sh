#!/usr/bin/env bash
[ -n "${BASH_VERSION:-}" ] || exec bash "$0" "$@"
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

"$REPO_DIR/scripts/start-spinal-agent.sh"
"$REPO_DIR/scripts/start-spinal-openhd-telemetry-bridge.sh"
exec "$REPO_DIR/scripts/start-air-openhd.sh" "$@"
