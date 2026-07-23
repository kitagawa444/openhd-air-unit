# Versions

## Installed Components

- OpenHD backend build binary: `~/wifi/OpenHD/build/openhd`
- Installed OpenHD backend binary: `/usr/local/bin/openhd`
- OpenHD backend build banner: `2.7.1-evo`
- OpenHD-SysUtils binary: `/usr/local/bin/openhd_sys_utils`
- DKMS module: `rtl88x2bu/5.13.1-git`
- txrx.key sha256: `4e832f0c7c367d8eaab552c3d7bd80cef6edd04a3eba03f427618d1043f98781`

## ROS 2 Flight-Controller Bridge

- ROS 2 distribution: Humble
- Workspace: `~/ros2/aerial_robot_base_ws`
- Serial device: `/dev/flight_controller` -> `/dev/ttyUSB0`
- Transport: micro-ROS serial at `921600` baud
- Launch entry point: `ros2 launch spinal agent_launch.py dev:=/dev/flight_controller`
- Service definition: [configs/spinal-agent.service](../configs/spinal-agent.service)
- ROS-to-MAVLink service definition: [configs/spinal-openhd-telemetry-bridge.service](../configs/spinal-openhd-telemetry-bridge.service)
- OpenHD FC UART PTY: `/tmp/openhd_fc_uart`

## Upstream Repositories

### OpenHD

- Path: `~/wifi/OpenHD`
- URL: `https://github.com/OpenHD/OpenHD.git`
- Branch checked out: `2.7-evo`
- Commit: `f07729b35e273fe3612e1aade030a7a86350d1ac`
- Local source edits: none

### OpenHD-SysUtils

- Path: `~/wifi/OpenHD-SysUtils`
- URL: `https://github.com/OpenHD/OpenHD-SysUtils.git`
- Branch checked out: `main`
- Commit: `33e096ce447238af4786b1d75dd5b79e1cee91ae`

### rtl88x2bu-ohd

- Path: `~/wifi/rtl88x2bu-ohd`
- URL: `https://github.com/OpenHD/rtl88x2bu.git`
- Branch checked out: `master`
- Commit: `111d1f2417e9f1c5eeeaee481e1e50f7a16cac74`
- Local source edits: `Makefile`, `include/rtw_version.h`, `os_dep/linux/ioctl_cfg80211.c`
- Patch snapshot: [patches/rtl88x2bu-ohd-khadas-5.15.patch](../patches/rtl88x2bu-ohd-khadas-5.15.patch)
