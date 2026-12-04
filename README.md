# OpenWrt support for Cudy LT500E v1

OpenWrt device support for the Cudy LT500E v1 (board R42), based on Cudy's GPL
release `GPL_cudy_openwrt_MT7628_MT7621_20250724`.

Maintainer: Masud Rana

## Hardware
| | |
|---|---|
| SoC   | MediaTek MT7628AN |
| RAM   | 128 MiB DDR3 |
| Flash | 16 MiB SPI-NOR |
| Wi-Fi | 2.4 GHz (MT7628) + 5 GHz 802.11ac (MT7612E, PCIe) |
| WWAN  | USB LTE modem, 4G Cat.4 |
| Eth   | 4x 10/100 Mbps (1x WAN/LAN + 3x LAN) |
| MAC   | `bdinfo` partition @ 0xde00 |

## Files
```
target/linux/ramips/dts/mt7628an_cudy_lt500e-v1.dts
target/linux/ramips/image/mt76x8.mk.patch
target/linux/ramips/base-files/etc/board.d/02_network.snippet
apply.sh
```

## Build
```sh
git clone https://github.com/openwrt/openwrt.git
cd openwrt
sh /path/to/this-repo/apply.sh
./scripts/feeds update -a && ./scripts/feeds install -a
make menuconfig    # MediaTek Ralink MIPS > MT76x8 > Cudy LT500E v1
make -j$(nproc)
```
Images in `bin/targets/ramips/mt76x8/`:
- `openwrt-ramips-mt76x8-cudy_lt500e-v1-initramfs-kernel.bin`
- `openwrt-ramips-mt76x8-cudy_lt500e-v1-squashfs-sysupgrade.bin`

## Installation

### Web UI (Cudy intermediate firmware)
1. In the stock web UI, flash the Cudy OpenWrt intermediate firmware for the LT500E.
2. After reboot, flash `...squashfs-sysupgrade.bin` from the intermediate firmware's web UI.

### Serial console (U-Boot TFTP)
1. Connect a 3.3 V USB-TTL adapter to the board UART (115200 8N1).
2. Interrupt U-Boot and load `...initramfs-kernel.bin` via TFTP into RAM.
3. Boot it and run `sysupgrade` with `...squashfs-sysupgrade.bin`.

### Recovery
Serve the stock firmware as `recovery.bin` from a TFTP server at 192.168.88.1/24,
hold Reset while powering on, and release it after the transfer.
