#!/bin/sh
# DANGEROUS: flashes a CPDAY3 through fastbootd and the bootloader.
# Usage: flash.sh <product-out> [vendor.img] [boot.img]
#   product-out  directory holding system.img / product.img (los24 out)
#   vendor.img   vendor partition image (required for a first LOS 24 boot)
#   boot.img     AVB-signed boot image; the boot partition is also the
#                recovery partition on this device, so this must contain a
#                recovery (see pack-boot.sh)
#
# The device must already be in the bootloader; run `adb reboot bootloader`
# or hold volume-down while plugging in USB.
set -eu
OUT=${1:?product out}
VENDOR=${2:-}
BOOT=${3:-}
[ -n "$VENDOR" ] || { echo "vendor.img is required" >&2; exit 1; }
[ -n "$BOOT" ] || { echo "boot.img is required (boot is also recovery)" >&2; exit 1; }

echo "== fastbootd"
fastboot reboot fastboot
fastboot getvar is-userspace
fastboot flash system "$OUT/system.img"
fastboot flash product "$OUT/product.img"
fastboot flash vendor "$VENDOR"

echo "== bootloader: boot, userdata, misc"
fastboot reboot bootloader
fastboot flash boot "$BOOT"
# userdata is formatted by init on first boot (f2fs); metadata holds GSI state
fastboot erase userdata
fastboot erase metadata
fastboot erase misc
fastboot reboot
