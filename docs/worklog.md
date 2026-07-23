# Work Log

## Scope

Install OpenHD air on this Khadas VIM4 Ubuntu 22.04 device, configure the RTL88x2BU Wi-Fi adapter for monitor-mode OpenHD use, bring up the USB camera path, verify local backend startup, and capture the resulting setup in a standalone git repository.

## Actions Performed

### 1. Environment inspection

- Confirmed current user: `khadas`
- Confirmed host OS: Ubuntu 22.04.4 LTS
- Confirmed kernel: `5.15.119`
- Confirmed architecture: `aarch64`
- Confirmed this image uses air-role marker files at boot

### 2. OpenHD-specific Wi-Fi driver

- Cloned `rtl88x2bu-ohd`
- Patched it for the Khadas 5.15 cfg80211 backport interface mismatch
- Added `-Wno-error=implicit-fallthrough` so the module builds cleanly on this toolchain
- Built and installed DKMS package `rtl88x2bu/5.13.1-git`
- Added a blacklist file for competing `88x2bu` and `rtw88` modules
- Verified the USB adapter binds to `rtl88x2bu_ohd`

Local driver-source changes are captured in [patches/rtl88x2bu-ohd-khadas-5.15.patch](../patches/rtl88x2bu-ohd-khadas-5.15.patch).

### 3. OpenHD-SysUtils

- Cloned `OpenHD-SysUtils`
- Built `openhd_sys_utils`
- Installed it to `/usr/local/bin/openhd_sys_utils`
- Installed `openhd-sys-utils.service`

### 4. OpenHD backend

- Cloned `OpenHD` on branch `2.7-evo`
- Pulled submodules
- Built the Air backend binary
- Kept the OpenHD source tree itself unmodified
- Used a zero-byte `/usr/local/share/openhd/debug.txt` to enable verbose runtime logs

### 5. Air role and local configuration

Created or applied:

- Air role markers at `/boot/air.txt`, `/boot/openhd/air.txt`, and `/boot/OpenHD/air.txt`
- `hardware.conf` with `WIFI_WB_LINK_CARDS=wlan2`
- USB camera selection with `/dev/video0`
- `wifibroadcast_settings.json` fixed to `5180 MHz`, `20 MHz`, and `wb_air_mcs_index=2`
- `networking_settings.json` with `wifi_hotspot_mode=1`
- `air_camera_generic.json` with USB primary camera
- `USB_0.json` set to `640x480@30`, `h264`, `2000 kbit/s`, and `force_sw_encode=true`

### 6. Runtime tuning and investigation

- The first symptom that looked like a shutdown was not confirmed as a board poweroff; SSH loss over Wi-Fi made the session appear dead
- Observed `openhd -a` using high CPU on VIM4 during startup
- Reduced video settings and fixed the RF configuration to make startup more conservative
- Verified a standalone GStreamer pipeline using `v4l2src ! videoconvert ! x264enc` worked outside OpenHD
- Captured both successful and failing runtime logs for comparison

### 7. Helper scripts and repo capture

- Added start, stop, and inspection scripts under [scripts](../scripts)
- Copied the active local config files into [configs](../configs)
- Captured representative logs under [logs](../logs)
- Created this standalone air-side git repository

### 8. ROS 2 raw flight-controller bridge

- Confirmed `/dev/flight_controller` points to `/dev/ttyUSB0`
- Confirmed user `khadas` has `dialout` access to the serial device
- Used the existing `spinal` launch entry point `agent_launch.py`
- Rebuilt `spinal` with `colcon build --packages-select spinal --symlink-install`
- Added a systemd-managed micro-ROS agent using `/dev/flight_controller` at `921600` baud
- Added helper scripts to start, stop, and combine the ROS 2 bridge with the OpenHD air process
- Added a ROS-to-MAVLink telemetry bridge at `/tmp/openhd_fc_uart` for OpenHD
- Added a simulated IMU fallback so QOpenHD can test its artificial horizon before live IMU data is available

## Verification Results

### Current startup behavior

Observed in [logs/openhd_air_live.log](../logs/openhd_air_live.log):

- banner `2.7.1-evo`
- `Air Unit`
- `OpenHD was successfully started.`
- USB camera pipeline reaches `PLAYING`
- bitrate control reports `current:2000`

### Air markers and local settings

Verified:

- `/boot/air.txt` exists
- `/boot/openhd/air.txt` exists
- `/boot/OpenHD/air.txt` exists
- current OpenHD Wi-Fi card is `wlan2`
- current camera device is `/dev/video0`

### ROS 2 bridge

- `spinal-agent.service` is active and runs `ros2 launch spinal agent_launch.py dev:=/dev/flight_controller`
- micro-ROS agent has the serial device open
- During setup verification, the flight controller had not yet created a micro-ROS client session, so only `/parameter_events` and `/rosout` were visible; raw topics appear after the client connects
- Verified `ATTITUDE` and `HIGHRES_IMU` MAVLink frames are emitted through the OpenHD FC UART PTY when live IMU data is unavailable

### Residual issue still seen in some runs

Observed in [logs/openhd_air_live_nohotspot_fixed.log](../logs/openhd_air_live_nohotspot_fixed.log):

- `Restarting camera due to no frame after 10 seconds`
- repeated `Telemetry queue jam, dropped 32`
- very long pipeline recycle before the next camera attempt

## Current Status

The Air backend can start on this VIM4 with the conservative settings saved in this repository. The remaining instability is camera-pipeline related, not a confirmed system shutdown.

## Remaining Steps

- Link test against the Ground unit with matching `txrx.key`
- Confirm sustained video delivery under real RF conditions
- If camera restarts reappear often, investigate hardware encode or a different USB camera format
