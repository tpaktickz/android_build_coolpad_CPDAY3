#!/bin/sh
# Wait for the CPDAY3 to show up on ANY of the three transports.
# Usage: wait-device.sh <fastboot|fastbootd|recovery|device|any> [timeout_seconds]
#
# ALWAYS polls fastboot, adb and USB at once: this device drops between
# preloader (0e8d:2000), BROM (0e8d:0003), fastboot (0e8d:201c) and adb
# without any predictable order, so a listener that only watches adb will
# declare the device dead while it is sitting in the bootloader.
set -u
WANT=${1:-any}
LIMIT=${2:-180}
i=0
while [ "$i" -lt "$LIMIT" ]; do
    fb=$(timeout 5 fastboot devices 2>/dev/null | awk 'NF{print $1; exit}')
    ad=$(timeout 5 adb devices 2>/dev/null | awk 'NR>1 && NF{print $1" "$2; exit}')
    usb=$(lsusb 2>/dev/null | grep -iE '0e8d:(0003|2000|201c|2008)' | sed 's/.*ID //;s/ .*//' | paste -sd, -)
    case "$WANT" in
        fastboot)  [ -n "$fb" ] && { echo "FASTBOOT $fb"; exit 0; } ;;
        fastbootd) [ -n "$fb" ] && { echo "FASTBOOT $fb (check is-userspace)"; exit 0; } ;;
        recovery|device)
            case "$ad" in
                *" $WANT") echo "ADB $ad"; exit 0 ;;
            esac ;;
        any) [ -n "$fb$ad" ] && { echo "FOUND fastboot='$fb' adb='$ad' usb='$usb'"; exit 0; } ;;
    esac
    [ $((i % 10)) -eq 0 ] && echo "  ... ${i}s fastboot='$fb' adb='$ad' usb='$usb'"
    i=$((i + 3))
    sleep 3
done
echo "TIMEOUT after ${LIMIT}s (fastboot='$fb' adb='$ad' usb='$usb')" >&2
exit 1
