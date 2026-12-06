# CPDAY3 build & flash helpers

Reproducible build/flash helpers for the Coolpad CPDAY3 (MT6769V/CB, mt6768)
LineageOS port.

- `scripts/build-los.sh <los-dir> <lunch-target> [targets...]`
  Sets the host workarounds (JDK 11, ncurses5, mke2fs config) and runs `m`.
- `scripts/flash.sh <product-out> [--vendor <vendor.img>]`
  Flashes boot/system/product (+ optional vendor) through fastbootd, writes the
  disabled vbmeta, clears misc.  **Read it before running.**
- `notes/bring-up-18.1.md` — what was changed and why (18.1 bring-up).
- `manifests/` — `repo manifest -r` snapshots for reproducible releases.

Device/vendor/kernel/patches live in their own repositories; add
`android_local_manifests_coolpad_CPDAY3` to `.repo/local_manifests/`.
