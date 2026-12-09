# CPDAY3 LineageOS 18.1 bring-up notes

Working system: LineageOS 18.1 (Android 11) on stock Android 11 vendor.

## Boot
- `boot` keeps a TWRP ramdisk (recovery-as-boot); TWRP is entered by writing
  `boot-recovery` at offset 0 of `misc` (512 KiB image).
- TWRP is **not** built from source any more. The prebuilt images in the
  harness workspace (`state/images/boot/`) are the only source: flashing
  `boot-current.img` is enough, and a new kernel only needs a repack of its
  ramdisk. The device tree `android_device_coolpad_CPDAY3_twrp` was deleted;
  the build recipe is archived in `state/re/twrp-build-recipe/`.
- The kernel is built out-of-tree from `CPDAY3-MT6768-kernel-source`
  (4.14.186) with `CONFIG_SECURITY_SELINUX_DEVELOP=y` so that
  `androidboot.selinux=permissive` works.
- LK verifies the boot AVB footer: repacked boot images must be signed
  (`avbtool add_hash_footer`), otherwise the device falls back to fastboot.

## Vendor
- Stock vendor grown from 384 MiB to 512 MiB.
- `vendor_sepolicy.cil`: all stock `genfscon` rules removed, one
  `(genfscon proc /ged ... proc_ged)` re-added with the needed allows.
- VNDK/ICU/XML libraries copied into `/vendor/lib*` because the LineageOS
  linker namespace does not expose the stock VNDK APEX.
- `audio.primary.mt6768.so` patched to skip `sscanf(NULL)` in
  `setNumSpkSupport()`.

## Known gaps
- SELinux is permissive (stock vendor policy vs LOS system policy).
- Calls/VoLTE: stock `ImsService` installed and bound, but crashes on
  `libmtk_vt_wrapper.so` / `libvcodec_cap.so`.
- SIM voice registration stays `OUT_OF_SERVICE` (data works).
