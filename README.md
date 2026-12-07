# CPDAY3 build & flash helpers

Reproducible build/flash helpers for the Coolpad CPDAY3 (MT6769V/CB, mt6768)
LineageOS port.

- `scripts/build-los.sh <los-dir> <lunch-target> [targets...]`
  Sets the host workarounds (JDK 11, ncurses5, mke2fs config) and runs `m`.
- `scripts/flash.sh <product-out> <vendor.img> <boot.img>`
  Flashes system/product/vendor through fastbootd, then boot (which is also the
  recovery partition here), erases userdata/metadata/misc.  **Read it before
  running.**
- `scripts/pack-boot.sh <boot.img> <out.img>` — add the AVB hash footer the
  bootloader requires and pad to the 88 MiB partition.
- `scripts/rescue.sh` — over BROM: write the TWRP rescue boot, arm
  `boot-recovery` in misc and reset, for when adb/fastboot are both gone.
- `notes/bring-up-18.1.md` — what was changed and why (18.1 bring-up).
- `manifests/` — `repo manifest -r` snapshots for reproducible releases.
- `backups/` — GPT tables for the stock and 88 MiB layouts; see
  `RESTORE-GPT.md` before touching partitions.

Device/vendor/kernel/patches live in their own repositories; add
`android_local_manifests_coolpad_CPDAY3` to `.repo/local_manifests/`.
