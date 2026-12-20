#!/bin/bash
echo "=== 设备 sda 大分区探测 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
for p in /dev/sda32 /dev/sda33 /dev/sda30 /dev/sda31 /dev/sda18 /dev/sda23 /dev/sda13; do
  echo "--- $p ---"
  blkid -p $p 2>/dev/null
  dd if=$p bs=64 count=1 status=none | hexdump -C | head -2
done
echo "=== 尝试挂载 sda33 ==="
mkdir -p /mnt/probe33
mount -o ro /dev/sda33 /mnt/probe33 2>&1 && { ls /mnt/probe33 | head; umount /mnt/probe33; } || echo MOUNT33_FAIL
'
echo "=== WSL los24 里找 sensor 配置 ==="
find /home/yao14/gauguin/los24 /home/yao14/gauguin/lineage24 -maxdepth 6 \( -iname "sns_reg*" -o -iname "*sensor*json" -o -ipath "*sensors/config*" -o -iname "registry" \) 2>/dev/null | head -20
ls /home/yao14/gauguin/los24/device/xiaomi 2>/dev/null
ls /home/yao14/gauguin/los24/vendor 2>/dev/null | head -20
echo FIND_VENDOR_DONE
