#!/bin/sh
# Apply Cudy LT500E v1 (board R42) support to a fresh OpenWrt checkout.
#
#   git clone https://github.com/openwrt/openwrt.git
#   cd openwrt
#   sh /path/to/this-repo/apply.sh
#
# Idempotent: safe to run twice.
set -e
here=$(cd "$(dirname "$0")" && pwd)

[ -f target/linux/ramips/image/mt76x8.mk ] || {
  echo "ERROR: run this from the root of an OpenWrt checkout." >&2; exit 1; }

# 1) device tree
cp "$here/target/linux/ramips/dts/mt7628an_cudy_lt500e-v1.dts" \
   target/linux/ramips/dts/
echo "[+] dts installed"

# 2) image recipe (insert after the lt400e entry)
mk=target/linux/ramips/image/mt76x8.mk
if grep -q "cudy_lt500e-v1" "$mk"; then
  echo "[=] mt76x8.mk already has lt500e-v1"
else
  awk '1; /^TARGET_DEVICES \+= cudy_lt400e-v1$/{
    print "";
    print "define Device/cudy_lt500e-v1";
    print "  IMAGE_SIZE := 15872k";
    print "  DEVICE_VENDOR := Cudy";
    print "  DEVICE_MODEL := LT500E";
    print "  DEVICE_VARIANT := v1";
    print "  DEVICE_PACKAGES := kmod-usb2 kmod-usb-ohci kmod-mt76x2 \\";
    print "\tkmod-usb-net-cdc-ether kmod-usb-net-qmi-wwan uqmi \\";
    print "\tkmod-usb-serial-option kmod-usb-acm";
    print "  SUPPORTED_DEVICES += cudy,lt500e";
    print "endef";
    print "TARGET_DEVICES += cudy_lt500e-v1";
  }' "$mk" > "$mk.tmp" && mv "$mk.tmp" "$mk"
  echo "[+] mt76x8.mk patched"
fi

# 3) LAN/WAN switch map (insert before the default case)
net=target/linux/ramips/base-files/etc/board.d/02_network
if [ -f "$net" ] && ! grep -q "cudy,lt500e-v1)" "$net"; then
  awk '
    /^ramips_setup_interfaces\(\)/ {inf=1}
    inf==1 && /^\t\*\)/ && done!=1 {
      print "\tcudy,lt500e-v1)";
      print "\t\tucidef_add_switch \"switch0\" \\";
      print "\t\t\t\"0:lan\" \"1:lan\" \"2:lan\" \"4:lan\" \"3:wan\" \"6@eth0\"";
      print "\t\t;;";
      done=1
    }
    {print}
  ' "$net" > "$net.tmp" && mv "$net.tmp" "$net"
  echo "[+] 02_network switch case added"
else
  echo "[=] 02_network unchanged (missing or already patched)"
fi

echo
echo "Done. Next:"
echo "  ./scripts/feeds update -a && ./scripts/feeds install -a"
echo "  make menuconfig   # MediaTek Ralink MIPS > MT76x8 > Cudy LT500E v1"
echo "  make -j\$(nproc)"
