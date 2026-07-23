# openhd-air-unit

OpenHD air unit setup for a Khadas VIM4 on Ubuntu 22.04 without git submodules.

This repository tracks:

- local configuration files
- helper scripts
- install and verification notes
- captured runtime logs
- local driver patch needed for the Khadas 5.15 kernel
- Codex work log for this machine

This repository does not vendor upstream source trees. Those are kept separately in `~/wifi/` and pinned by commit hash in [docs/versions.md](docs/versions.md).

OpenHD source itself was not edited for this setup. Local source changes were made only in `rtl88x2bu-ohd`; see [patches/rtl88x2bu-ohd-khadas-5.15.patch](patches/rtl88x2bu-ohd-khadas-5.15.patch).

## Host

- Board: Khadas VIM4
- OS: Ubuntu 22.04.4 LTS
- Kernel: `5.15.119`
- Architecture: `aarch64`
- OpenHD air backend: `2.7.1-evo`
- USB Wi-Fi link card: `wlan2` with `rtl88x2bu_ohd`
- Camera: USB camera on `/dev/video0`

## Layout

- [configs](configs): local configuration files used for this setup
- [scripts](scripts): helper scripts to start, stop, and inspect the air unit
- [logs](logs): captured runtime logs
- [patches](patches): local source patch snapshot for the Wi-Fi driver
- [docs/versions.md](docs/versions.md): upstream repo URLs, branches, and pinned commits
- [docs/worklog.md](docs/worklog.md): Codex work summary and verification notes

## Start OpenHD Air

Run from a shell with sudo access:

```bash
~/openhd-air-unit/scripts/start-air-openhd.sh
```

Optional card override:

```bash
~/openhd-air-unit/scripts/start-air-openhd.sh wlan2
```

This script:

- restarts `openhd-sys-utils.service`
- disables NetworkManager management for the OpenHD card
- switches `wlan2` to monitor mode
- sets channel `36` / `5180 MHz`
- starts `~/wifi/OpenHD/build/openhd -a` when present, otherwise `/usr/local/bin/openhd -a`
- tees runtime logs into [logs/openhd_air_live.log](logs/openhd_air_live.log)

## Stop OpenHD Air

```bash
~/openhd-air-unit/scripts/stop-air-openhd.sh
```

## Start Raw Flight-Controller ROS 2 Bridge

The flight controller is exposed as `/dev/flight_controller` and the spinal
micro-ROS agent uses it at `921600` baud. The helper installs and starts a
`systemd` service, so it continues running after the terminal closes:

```bash
~/openhd-air-unit/scripts/start-spinal-agent.sh
```

The equivalent ROS command is:

```bash
source /opt/ros/humble/setup.bash
source ~/ros2/aerial_robot_base_ws/install/setup.bash
ros2 launch spinal agent_launch.py dev:=/dev/flight_controller
```

Start the agent and then OpenHD together with:

```bash
~/openhd-air-unit/scripts/start-air-with-spinal.sh
```

## QOpenHD Telemetry Bridge

`start-air-with-spinal.sh` also starts a ROS 2 to MAVLink bridge before OpenHD.
It sends the following data to QOpenHD through OpenHD's FC UART PTY:

- `HEARTBEAT` at 1 Hz
- `ATTITUDE` and `HIGHRES_IMU` at 20 Hz
- `SYS_STATUS` and `BATTERY_STATUS` at 2 Hz
- `GPS_RAW_INT` at 5 Hz
- `ESC_TELEMETRY_1_TO_4` at 2 Hz

Live ROS data from `/imu`, `/battery_voltage_status`, `/gps`, and `/esc_telem`
takes priority. If `/imu` is absent or older than two seconds, the bridge sends
a clearly test-only smooth roll/pitch motion (20 degree roll, 12 degree pitch)
so QOpenHD's artificial horizon visibly moves. Do not use the simulated values
for flight decisions.

Start or inspect only this bridge with:

```bash
~/openhd-air-unit/scripts/start-spinal-openhd-telemetry-bridge.sh
systemctl status spinal-openhd-telemetry-bridge.service --no-pager
```

The PTY consumed by OpenHD is `/tmp/openhd_fc_uart`; the bridge log is
`logs/spinal_openhd_telemetry_bridge.log`.

Stop only the ROS 2 agent with:

```bash
~/openhd-air-unit/scripts/stop-spinal-agent.sh
```

Check live raw topics after the flight controller connects:

```bash
source /opt/ros/humble/setup.bash
source ~/ros2/aerial_robot_base_ws/install/setup.bash
ros2 topic list -t
```

The agent log is written to `logs/spinal_agent.log`.

## Check State

```bash
~/openhd-air-unit/scripts/check-air-openhd.sh
```

This prints:

- `systemctl` state for `openhd-sys-utils.service`
- `iw dev`
- `iwconfig`
- loaded Wi-Fi driver modules
- active NetworkManager connections
- relevant OpenHD processes and UDP sockets
- active spinal micro-ROS agent process
- spinal ROS-to-OpenHD telemetry bridge service
- current `txrx.key` hash
- current air-role boot markers
- tail of the latest captured log

## Air Role Markers

This setup uses an empty `air.txt` marker copied to:

- `/boot/air.txt`
- `/boot/openhd/air.txt`
- `/boot/OpenHD/air.txt`

The empty marker file is also kept in [configs/air.txt](configs/air.txt).

## Logs

Included logs:

- [logs/openhd_air_live.log](logs/openhd_air_live.log): representative clean startup with `OpenHD was successfully started.`
- [logs/openhd_air_live_nohotspot_fixed.log](logs/openhd_air_live_nohotspot_fixed.log): diagnostic run showing `Restarting camera due to no frame after 10 seconds`

## txrx.key Check

Air-side hash:

```bash
sha256sum /usr/local/share/openhd/txrx.key
```

Compare that with the Ground unit. If the hashes differ, copy one side's key to the other before link testing.
