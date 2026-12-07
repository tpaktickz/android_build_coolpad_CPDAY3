#!/bin/sh
# Flash a complete CPDAY3 LOS 24 image set in one shot via fastbootd.
#
# This is the "works even when fastbootd is broken" path: instead of flashing
# three logical partitions individually (which requires a working fastbootd and
# a resize of vendor_a), it writes one whole super.img built with lpmake and
# flashes it as a single physical partition. The bootloader always knows how to
# write a physical partition.
#
# Usage: flash-super.sh <super.img> <boot.img>
#   super.img  super image with system_a/vendor_a/product_a (see make-super.sh)
#   boot.img   AVB-signed 88 MiB boot image (boot is also the recovery)
#
# The device must be in the bootloader (adb reboot bootloader, or hold
# volume-down while plugging USB). After flashing, the device boots normally;
# to return to TWRP run rescue.sh.
set -eu
SUPER=${1:?super.img}
BOOT=${2:?boot.img (88 MiB, AVB signed)}
HERE=$(cd "$(dirname "$0")" && pwd)

echo "== bootloader"
"$HERE/wait-device.sh" fastboot 120

echo "== flashing super (this writes ~8 GiB, be patient)"
fastboot flash super "$SUPER"

echo "== flashing boot + wiping user data"
fastboot flash boot "$BOOT"
fastboot erase userdata
fastboot erase metadata
fastboot erase misc
fastboot reboot
"$HERE/wait-device.sh" any 300 || true
echo "== done; first boot formats userdata as f2fs and loads SELinux permissive"
