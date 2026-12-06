#!/bin/sh
# DANGEROUS: flashes a CPDAY3 through fastbootd.
# Usage: flash.sh <product-out> [vendor.img]
set -eu
OUT=${1:?product out}
VENDOR=${2:-}

adb reboot bootloader
fastboot reboot fastboot
fastboot flash system "$OUT/system.img"
fastboot flash product "$OUT/product.img"
[ -n "$VENDOR" ] && fastboot flash vendor "$VENDOR"
# boot must be a TWRP ramdisk with a valid AVB footer; keep a backup first.
fastboot reboot bootloader
fastboot erase misc
fastboot reboot
