#!/bin/sh
# Put the CPDAY3 back into a known state over BROM (mtkclient) when neither
# fastboot nor adb answers.
#
# Usage: rescue.sh <mtk.py> <venv-python> <artifacts-dir>
#   mtk.py         path to sources/mtkclient/mtk.py
#   venv-python    python from the venv that has pyusb/pyserial installed
#   artifacts-dir  directory holding twrp-88mb-rescue.img and
#                  misc-boot-recovery.img
#
# The phone must be off (or held at BROM by holding volume-up while plugging
# USB).  Every mtk.py call needs --skipwdt, otherwise the DA extension resets
# the link.
set -eu
MTK=${1:?mtk.py}
PY=${2:?venv python}
ART=${3:?artifacts dir}

echo "== writing TWRP rescue boot to boot_a"
"$PY" "$MTK" w boot_a "$ART/twrp-88mb-rescue.img" --skipwdt
echo "== asking the bootloader to boot recovery"
"$PY" "$MTK" w misc "$ART/misc-boot-recovery.img" --skipwdt
"$PY" "$MTK" reset --skipwdt
echo "wait for 'adb devices' to show 'recovery'"
