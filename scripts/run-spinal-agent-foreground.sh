#!/usr/bin/env bash
set -eo pipefail

ROS_SETUP="${ROS_SETUP:-/opt/ros/humble/setup.bash}"
SPINAL_WORKSPACE="${SPINAL_WORKSPACE:-/home/khadas/ros2/aerial_robot_base_ws}"
DEVICE="${SPINAL_DEVICE:-/dev/flight_controller}"
BAUDRATE="${SPINAL_BAUDRATE:-921600}"
VERBOSITY="${SPINAL_VERBOSITY:-6}"

if [[ ! -r "$ROS_SETUP" || ! -r "$SPINAL_WORKSPACE/install/setup.bash" ]]; then
  echo "ROS 2 or the spinal workspace is not installed at the configured paths." >&2
  exit 1
fi

if [[ ! -e "$DEVICE" ]]; then
  echo "Flight-controller device not found: $DEVICE" >&2
  exit 1
fi

source "$ROS_SETUP"
source "$SPINAL_WORKSPACE/install/setup.bash"

exec ros2 launch spinal agent_launch.py \
  dev:="$DEVICE" \
  baudrate:="$BAUDRATE" \
  verbosity:="$VERBOSITY"
