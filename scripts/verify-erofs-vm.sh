#!/bin/sh
# Verify that the 4.14 EROFS backport can actually READ a LineageOS erofs
# system.img (mounting is not enough: a stale LZ4 decoder mounts fine and then
# fails every decompression with "z_erofs_lz4_decompress: failed to decompress").
#
# Usage: verify-erofs-vm.sh <system.img> [qemu-kernel-Image]
# Needs: qemu-system-aarch64, simg2img, a 4.14 arm64 Image with the erofs
# backport (out/kernel-erofs or state/vmtest/Image-4.14.186-lz4fixed).
set -eu
IMG=${1:?system.img}
KERNEL=${2:-$(dirname "$0")/../../../state/vmtest/Image-4.14.186-lz4fixed}
HERE=$(cd "$(dirname "$0")" && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

simg2img "$IMG" "$TMP/sys.raw"

mkdir -p "$TMP/ir"
cd "$TMP/ir"
cpio -idm < /dev/null 2>/dev/null || true
cat > init <<'INIT'
#!/bin/busybox sh
/bin/busybox --install -s /bin
mount -t proc proc /proc
mount -t sysfs sys /sys
mount -t devtmpfs dev /dev 2>/dev/null
mkdir -p /mnt/e
mount -t erofs -o ro /dev/vda /mnt/e || { echo EROFS_MOUNT_FAIL; poweroff -f; }
echo EROFS_MOUNT_OK
find /mnt/e -type f -print0 | sort -z | xargs -0 sha256sum > /tmp/sums 2>/tmp/err
echo "hashed=$(wc -l < /tmp/sums) errors=$(wc -l < /tmp/err)"
grep -c "failed to decompress" /proc/kmsg 2>/dev/null || true
tar -cf /dev/null -C /mnt/e . && echo TAR_OK || echo TAR_FAIL
poweroff -f
INIT
chmod +x init
find . -print0 | cpio --null -o -H newc 2>/dev/null | gzip -9 > "$TMP/ir.gz"

timeout 400 qemu-system-aarch64 -M virt -cpu cortex-a57 -smp 4 -m 3072 \
    -kernel "$KERNEL" -initrd "$TMP/ir.gz" \
    -append "console=ttyAMA0,115200 rdinit=/init" \
    -drive file="$TMP/sys.raw",format=raw,if=none,id=d0,readonly=on \
    -device virtio-blk-device,drive=d0 -nographic 2>&1 |
    grep -E "EROFS_MOUNT_OK|EROFS_MOUNT_FAIL|hashed=|TAR_OK|TAR_FAIL|failed to decompress"
