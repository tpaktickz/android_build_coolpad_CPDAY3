#!/bin/bash
# Usage: build-los.sh <los-dir> <lunch-target> [make targets...]
set -eu
LOS=${1:?los dir}
LUNCH=${2:?lunch target}
shift 2
TARGETS=${*:-systemimage productimage bootimage}

export JAVA_HOME=${JAVA_HOME:-/usr/lib/jvm/java-11-openjdk}
export ANDROID_JAVA_HOME=$JAVA_HOME
export MKE2FS_CONFIG=$(cd "$(dirname "$0")" && pwd)/mke2fs.conf
# ncurses5 is needed by the RenderScript prebuilt clang of Android 11.
export LD_LIBRARY_PATH=/usr/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}

cd "$LOS"
source build/envsetup.sh
lunch "$LUNCH"
m -j"$(nproc)" $TARGETS
