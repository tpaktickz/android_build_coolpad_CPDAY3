#!/bin/bash
set -e
cd /home/550W/Documents/deepseek-harness/default-workspace/los24
export JAVA_HOME=$PWD/prebuilts/jdk/jdk21/linux-x86
export PATH=$JAVA_HOME/bin:$PATH
export MKE2FS_CONFIG=/home/550W/Documents/deepseek-harness/default-workspace/state/mke2fs.conf
export LD_LIBRARY_PATH=/home/550W/Documents/deepseek-harness/default-workspace/state/sysroot-ncurses5/lib/x86_64-linux-gnu
source build/envsetup.sh
lunch lineage_CPDAY3 cp2a userdebug
m -j16 systemimage productimage bootimage
