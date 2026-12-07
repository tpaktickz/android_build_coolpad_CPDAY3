#!/bin/bash
# Give a CPDAY3 boot.img the AVB hash footer the bootloader requires.
# avbtool pads the image up to the partition size in place, so work on a copy.
# Usage: pack-boot.sh <boot.img> <out.img> [partition_size]
set -eu
IN=${1:?boot.img}
OUT=${2:?output}
SIZE=${3:-92274688}          # 88 MiB, matches the repartitioned boot_a/b
KEY=${KEY:-$(cd "$(dirname "$0")/.." && pwd)/keys/testkey.pem}

[ -f "$KEY" ] || { echo "missing key: $KEY" >&2; exit 1; }
cp "$IN" "$OUT"
avbtool add_hash_footer --image "$OUT" --partition_size "$SIZE" \
    --partition_name boot --key "$KEY" --algorithm SHA256_RSA2048
ls -l "$OUT"
