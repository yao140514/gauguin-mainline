#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 挂载 persist (sda23) 只读 ==="
mkdir -p /mnt/probe23
mount -o ro /dev/sda23 /mnt/probe23 2>&1 && {
  echo "--- 顶层 ---"; ls -la /mnt/probe23 | head -30
  echo "--- sensors 相关 ---"; find /mnt/probe23 -maxdepth 5 -iname "*sensor*" -o -maxdepth 5 -iname "*registry*" 2>/dev/null | head -30
  echo "--- 全部文件数 ---"; find /mnt/probe23 | wc -l
  umount /mnt/probe23
} || echo PERSIST_MOUNT_FAIL
echo "=== super (sda33) LP 元数据探测 ==="
dd if=/dev/sda33 bs=4096 skip=1 count=4 status=none | hexdump -C | head -12
echo "=== 分区表里 sda 全部 PARTLABEL ==="
lsblk -o NAME,SIZE,PARTLABEL /dev/sda | head -40
echo PROBE_PERSIST_DONE
' 2>&1
echo RC=$?
