# OpenWrt support for Cudy LT500E v1

OpenWrt device support for the Cudy LT500E v1 (board R42), based on Cudy's GPL
release `GPL_cudy_openwrt_MT7628_MT7621_20250724`.

## Hardware
| | |
|---|---|
| SoC   | MediaTek MT7628AN |
| RAM   | 128 MiB DDR2 |
| Flash | 16 MiB SPI-NOR |
| Wi-Fi | 2.4 GHz (MT7628) + 5 GHz 802.11ac (MT7613BE, PCIe) |
| WWAN  | Quectel EC200A 4G/LTE Cat.4 (USB) |
| Eth   | 4x 10/100 Mbps (1x WAN/LAN + 3x LAN) |

## Contents
- `patches/0001-ramips-mt76x8-add-support-for-Cudy-LT500E-v1.patch` —
  device support for OpenWrt `main` (device tree, image recipe, LED and
  network defaults).
- `.github/workflows/build.yml` — builds the firmware with GitHub Actions and
  publishes the images under **Releases**.

## Firmware images
Prebuilt images are attached to each entry under **Releases**:
- `openwrt-ramips-mt76x8-cudy_lt500e-v1-initramfs-kernel.bin`
- `openwrt-ramips-mt76x8-cudy_lt500e-v1-squashfs-sysupgrade.bin`

## Build from source
```sh
git clone https://github.com/openwrt/openwrt.git
cd openwrt
git am /path/to/patches/0001-ramips-mt76x8-add-support-for-Cudy-LT500E-v1.patch
./scripts/feeds update -a && ./scripts/feeds install -a
make menuconfig    # MediaTek Ralink MIPS > MT76x8 > Cudy LT500E v1
make -j$(nproc)
```

## Installation

### Web UI (Cudy intermediate firmware) | Simple
1. In the stock web UI, flash the Cudy OpenWrt intermediate firmware for the LT500E (if you have).
2. After reboot, flash `...squashfs-sysupgrade.bin` from the intermediate firmware's web UI.

### Serial console (U-Boot TFTP)
1. Connect a 3.3 V USB-TTL adapter to the board UART (115200 8N1).
2. Interrupt U-Boot and load `...initramfs-kernel.bin` via TFTP into RAM.
3. Boot it and run `sysupgrade` with `...squashfs-sysupgrade.bin`.

### Recovery
Serve the stock firmware as `recovery.bin` from a TFTP server at 192.168.88.1/24,
hold Reset while powering on, and release it after the transfer.
