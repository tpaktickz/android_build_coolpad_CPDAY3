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
