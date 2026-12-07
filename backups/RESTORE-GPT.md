# CPDAY3 原厂 GPT 备份与恢复

备份内容（2026-12-07，改 96MB boot 前从 TWRP 读出）：

- `cpday3-gpt-primary-34sectors.bin`：LBA 0..33（保护 MBR + 主 GPT header + 128 项分区表），sha256 `7e9d409c...`
- `cpday3-gpt-primary-34sectors.bin`：LBA 122142686..122142719（备份分区表 + 备份 header），sha256 `483abf1e...`

## 用 mtkclient 恢复（设备进 BROM：关机，按住音量+/-再插 USB）

```bash
cd sources/mtkclient
PY=../state/mtkvenv/bin/python
sudo $PY mtk.py wo 0 17408 \
  ../android_build_coolpad_CPDAY3/backups/cpday3-gpt-primary-34sectors.bin --skipwdt
sudo $PY mtk.py wo 62537055232 17408 \
  ../android_build_coolpad_CPDAY3/backups/cpday3-gpt-backup-34sectors.bin --skipwdt
sudo $PY mtk.py reset --skipwdt   # 然后拔插 USB / 长按电源
```

注意：tail 文件从 LBA 122142686 开始，不是 122142687；偏移 122142686*512 = 62537055232。

## 用 TWRP 恢复（能进 recovery 时）

```bash
adb push cpday3-gpt-primary-34sectors.bin /tmp/gpt_head.bin
adb push cpday3-gpt-backup-34sectors.bin  /tmp/gpt_tail.bin
adb shell 'dd if=/tmp/gpt_head.bin of=/dev/block/mmcblk0 bs=512 conv=notrunc; \
           dd if=/tmp/gpt_tail.bin of=/dev/block/mmcblk0 bs=512 seek=122142686 conv=notrunc; sync'
```

## 当前已改成的布局（2026-12-07）

- `boot_a`：LBA 823296..1019903，96MB（原 32MB）
- `vendor_boot_a`：已从 GPT 删除（原 64MB 全零，未使用）
- 96MB boot 镜像：`state/artifacts/boot-twrp-96.img`（TWRP + SHA256_RSA2048 footer，partition_size 100663296）

## 88MB boot / 8MB vendor_boot 布局（2026-12-07 实测 LK 接受）
- boot_a: LBA 823296..1003519 (88MiB), vendor_boot_a: 1003520..1019903 (8MiB)
- boot_b: LBA 1576960..1757183 (88MiB), vendor_boot_b: 1757184..1773567 (8MiB)
- dtbo_a/b 起点不变 (1019904 / 1773568)
- boot 镜像 footer: `avbtool add_hash_footer --partition_size 92274688`
- 恢复主表: `dd if=gpt-88mb-primary.bin of=/dev/block/mmcblk0 bs=512 seek=0 conv=notrunc`
- 恢复备表: `dd if=gpt-88mb-backup.bin of=/dev/block/mmcblk0 bs=512 skip=33 seek=122142719 count=1 conv=notrunc` + entries `skip=0 seek=122142687 count=32`
- LK 会查 `boot` 与 `vendor_boot`；vendor_boot 不能删（无 NULL 检查），可缩到 8MiB。
