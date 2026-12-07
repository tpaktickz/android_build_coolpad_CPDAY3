# LOS 24.2 bring-up notes (2026-12-07)

## Source tree
- `los24/` from TUNA `lineage-24.2`, `repo sync` finished successfully.
- `.repo` ~29G; worktree ~101G before pruning.
- `lunch lineage_CPDAY3 cp2a userdebug` (new AOSP lunch format: product + release + variant).
- Bundled JDK: `prebuilts/jdk/jdk21/linux-x86`.

## Fixes applied
- Removed `BOARD_BUILD_SYSTEM_ROOT_IMAGE` (obsolete in this branch).
- `TARGET_2ND_ARCH_VARIANT := armv8-a` (armv8-2a is only valid for the primary 64-bit arch).
- `prebuilts/clang/host/linux-x86/clang-r596125` **is required** by `prebuilts/clang/host/linux-x86/Android.bp` (NDK libc++/builtins); do not prune it.
- `cts/` and `external/deqp/` must stay checked out: `packages/modules/*/tests` and `external/deqp-deps` reference `cts_defaults` / `deqp_and_deps_defaults`; Soong scans their Android.bp.

## First build status
`m -j16 systemimage productimage bootimage` currently stops at Soong analysis. After restoring cts/deqp the `cts_defaults` errors should be gone; next run will show the next failure. No image has been produced yet.

## Disk cleanup
- Deleted `cpday3/unpacked`, `sources/ref-kernel-mt6768-los18`, 18.1 artifacts.
- Pruned unused clang versions (r584948b, r547379, r563880c), emulator/RBE prebuilts, and test externals (cronet/opencl/swiftshader/google-cloud-java). Some of these may need to be restored if the build references them.
- `cpday3/originsystemback/super.bin` compressed to `super.bin.gz` (2.9G); restore with `gzip -dc super.bin.gz > super.bin` before flashing stock super.

## TWRP
Android 11 → Android 15/16 is a large jump. The current TWRP (AOSP 12-based ramdisk + old prebuilt kernel) will very likely need to be rebuilt for LOS 24 (new minimal manifest, matching recovery/AVB). Keep `state/boot-current.img` as fallback.

## 2026-12-08: EROFS/F2FS, recovery-as-boot, device state

### Kernel (4.14.186)
- EROFS backported from the 4.19 LineageOS kernel (`fs/erofs`, LZ4HC support)
  and verified in a vanilla 4.14.186 QEMU guest: `mkfs.erofs -zlz4hc` image
  mounts read-only, `mkfs.f2fs` image mounts read-write.
- `drivers/misc/mediatek/emi/Makefile` lost
  `obj-$(CONFIG_MTK_EMI) += $(MTK_PLATFORM)/` in the earlier tree cleanup; the
  full `Image.gz` link fails with "emi/built-in.o: No such file" until that
  line is restored.
- `k69v1_64_defconfig` needs explicit `CONFIG_LITTLE_CPU_MASK` /
  `CONFIG_BIG_CPU_MASK`, otherwise the non-interactive `oldconfig` aborts.
- `CONFIG_SECURITY_SELINUX_DEVELOP=y` is required, because the boot command
  line passes `androidboot.selinux=permissive` and init calls
  `security_setenforce(false)`; without it init fatally reboots.
- Commit `cf30afaf4` on `android_kernel_coolpad_CPDAY3` master.

### Why recovery-as-boot
The LK always injects `androidboot.force_normal_boot=1`.  LineageOS' init then
`SwitchRoot`s to `/first_stage_ramdisk` before first-stage mount, so a plain
system-as-root boot ramdisk ends up with an empty root.  Building with
`BOARD_USES_RECOVERY_AS_BOOT := true` puts `system/bin/recovery` and the real
init into the same ramdisk and matches how TWRP was used before.

The recovery ramdisk root is `recovery/root`, so the fstab copy must use
`$(TARGET_COPY_OUT_RECOVERY)/root/first_stage_ramdisk/fstab.mt6768`;
`$(TARGET_COPY_OUT_RECOVERY)/first_stage_ramdisk/...` silently never lands.

### Partition layout
- `boot_a`/`boot_b` were grown to 88 MiB and `vendor_boot_a`/`vendor_boot_b`
  shrunk to 8 MiB (both slots) to fit a recovery ramdisk.  The LK accepts it;
  GPT backups and restore instructions are in `backups/RESTORE-GPT.md`.
- `system` is EROFS+LZ4HC, `userdata` is F2FS, `system_ext` lives inside
  `/system/system_ext` (the device has no such logical partition).

### Vendor partition
Stock vendor stays, but must be repacked:
- `/vendor/etc/fstab.mt6768`: erofs system, f2fs data, no `avb`,
  `encryptable`, `resize` or `reservedsize` (new libfstab rejects them and the
  whole file fails to parse, aborting first-stage mount);
- `/vendor/etc/selinux/plat_sepolicy_vers.txt` = `30.0` and the stock
  `vendor_sepolicy.cil` is kept (313 genfscon rules), with
  `precompiled_sepolicy*` removed so policy is compiled from split CIL;
- ICU and libxml2 libraries copied from the stock VNDK APEX into
  `/vendor/lib{64}` (tagged `u:object_r:vendor_file:s0`) for the MTK audio HAL.

### 闪存步骤的两个硬约束（2026-12-08 补）

1. **vendor 要先扩容再刷。** 重打包的 vendor 镜像 405,059,412 B 已经大于原厂
   `vendor_a` 的 399,773,696 B，直接 `fastboot flash vendor` 会失败。必须先在
   fastbootd 里 `fastboot resize-logical-partition vendor_a 536870912`
   （`flash.sh` 已内置）。512 MiB 之后 MAIN 组用量
   4,822,376,448 B 仍远小于 `BOARD_MAIN_SIZE` 8,587,837,440 B。
2. **所有等待都要三路轮询。** 这台机器会在 preloader(0e8d:2000)、BROM(0e8d:0003)、
   fastboot(0e8d:201c)、adb 之间无规律跳变。`scripts/wait-device.sh` 每次同时看
   `fastboot devices`、`adb devices`、`lsusb`，`flash.sh` 已在每次 reboot 后调用它；
   单独盯 adb 会把还在 bootloader 的设备误判为掉线。
