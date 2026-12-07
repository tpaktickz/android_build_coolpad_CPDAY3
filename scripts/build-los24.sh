#!/bin/bash
# Build the CPDAY3 LineageOS 24 images.
# Usage: build-los24.sh [lineageos-tree] [targets...]
#   defaults: /path/to/los24  and  systemimage productimage bootimage
set -eu
ROOT=${1:-$(cd "$(dirname "$0")/../../.." && pwd)/los24}
shift || true
TARGETS=${*:-"systemimage productimage bootimage"}

export JAVA_HOME="$ROOT/prebuilts/jdk/jdk21/linux-x86"
export PATH="$JAVA_HOME/bin:$PATH"
# host mke2fs is newer than the prebuilt one used by apexer
export MKE2FS_CONFIG=${MKE2FS_CONFIG:-$(cd "$(dirname "$0")/.." && pwd)/scripts/mke2fs.conf}
# clang-3289846 (used for RenderScript) needs libncurses.so.5 on Arch
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH:-/usr/lib}
# Soong analysis needs more memory than the 31G box has
export GOGC=${GOGC:-40}
export GOMEMLIMIT=${GOMEMLIMIT:-20GiB}

cd "$ROOT"
source build/envsetup.sh
lunch lineage_CPDAY3 cp2a userdebug
m -j"${JOBS:-12}" $TARGETS
