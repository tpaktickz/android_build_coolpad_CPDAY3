# Kernel strategy for CPDAY3 / LineageOS 24

The CPDAY3 BSP is Linux 4.14.186; LineageOS 24's mt6768 trees are based on
4.19.325.  Two options were considered:

## A. Keep 4.14, backport only what userspace needs (preferred first try)

The current config already provides: SECCOMP + FILTER, BPF_SYSCALL,
CGROUP_BPF, PSI, MEMCG, BINDERFS, ASHMEM, ION, FUSE_FS, OVERLAY_FS,
FS_VERITY, DM_VERITY, AUDIT, KEYS, NAMESPACES (except USER_NS).

Missing relative to a modern Android kernel: USER_NS, pidfd_* syscalls,
clone3, openat2, io_uring, FUSE passthrough, DMA-BUF heaps (vendor uses ION).
Most of them have userspace fallbacks; boot with the existing image first and
only backport the syscall that actually fails (init/ART logs will name it).

## B. Port CPDAY3 to the 4.19.325 mt6768 kernel

Board support to bring over: k69v1_64_cpday3 dts + dtbo overlay, sp2508
camera driver, RT9471 charger, FM (fmlna) pinctrl, touch panel selection,
and the CPDAY3 defconfig.  Cleaner long-term, much larger initial effort.

## Build knobs used by the 18.1 bring-up

- `CONFIG_SECURITY_SELINUX_DEVELOP=y` so `androidboot.selinux=permissive`
  works (without it `security_setenforce(false)` returns EINVAL and init
  fatal-reboots).
- Boot image keeps the TWRP ramdisk; LK requires a valid AVB footer, so any
  repacked boot must be signed with `avbtool add_hash_footer`.
