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
