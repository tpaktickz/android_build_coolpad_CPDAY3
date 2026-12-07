#!/bin/sh
# Build a single super.img for the CPDAY3 from the three LOS 24 partition
# images. The device has no system_ext partition, so the super holds only
# system_a, vendor_a and product_a (slot _a; slot _b is left empty, as on the
# stock device which also only ships a real slot _a).
#
# Usage: make-super.sh <system.img> <vendor.img> <product.img> <super.img>
#
# The group size and device size match BOARD_SUPER_PARTITION_SIZE /
# BOARD_MAIN_SIZE in device/coolpad/CPDAY3/BoardConfig.mk.
set -eu
SYSTEM=${1:?system.img (erofs)}
VENDOR=${2:?vendor.img}
PRODUCT=${3:?product.img}
OUT=${4:?output super.img}

# Raw (de-sparsed) sizes; lpmake partitions must be described by raw bytes.
raw_size() { simg2img "$1" /dev/null 2>/dev/null; python3 - "$1" <<'PY'
import sys, struct, os
f = sys.argv[1]
with open(f, 'rb') as fh:
    magic = struct.unpack('<I', fh.read(4))[0]
if magic == 0xed26ff3a:
    with open(f, 'rb') as fh:
        hdr = fh.read(28)
    blk_sz = struct.unpack('<I', hdr[12:16])[0]
    total_blks = struct.unpack('<I', hdr[16:20])[0]
    print(total_blks * blk_sz)
else:
    print(os.path.getsize(f))
PY
}

SYS_SIZE=$(raw_size "$SYSTEM")
VEN_SIZE=$(raw_size "$VENDOR")
PROD_SIZE=$(raw_size "$PRODUCT")
echo "system=$SYS_SIZE vendor=$VEN_SIZE product=$PROD_SIZE"

lpmake \
    --device-size=8589934592 \
    --metadata-size=65536 \
    --metadata-slots=3 \
    --super-name=super \
    --block-size=4096 \
    --group=main_a:8587837440 \
    --partition=system_a:readonly:${SYS_SIZE}:main_a \
    --partition=vendor_a:readonly:${VEN_SIZE}:main_a \
    --partition=product_a:readonly:${PROD_SIZE}:main_a \
    -i system_a="$SYSTEM" \
    -i vendor_a="$VENDOR" \
    -i product_a="$PRODUCT" \
    --output="$OUT" \
    --sparse --virtual-ab

echo "== $OUT"
ls -l "$OUT"
echo "== verify metadata (needs the raw image; lpdump cannot read sparse)"
tmp=$(mktemp -u).raw
simg2img "$OUT" "$tmp"
lpdump "$tmp" | sed -n '1,40p'
rm -f "$tmp"
