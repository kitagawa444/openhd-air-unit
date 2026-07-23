#!/usr/bin/env bash
set -eo pipefail

ROS_SETUP="${ROS_SETUP:-/opt/ros/humble/setup.bash}"
SPINAL_WORKSPACE="${SPINAL_WORKSPACE:-/home/khadas/ros2/aerial_robot_base_ws}"
OPENHD_FC_UART="${OPENHD_FC_UART:-/tmp/openhd_fc_uart}"

if [[ ! -r "$ROS_SETUP" || ! -r "$SPINAL_WORKSPACE/install/setup.bash" ]]; then
  echo "ROS 2 or the spinal workspace is not installed at the configured paths." >&2
  exit 1
fi

source "$ROS_SETUP"
source "$SPINAL_WORKSPACE/install/setup.bash"

exec ros2 launch spinal openhd_telemetry_bridge.launch.py \
  output_mode:=pty \
  pty_path:="$OPENHD_FC_UART" \
  use_placeholder_defaults:=true \
  simulate_imu_when_missing:=true
