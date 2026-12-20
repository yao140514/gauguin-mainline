#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== sde 分区表 ==="
lsblk -o NAME,SIZE,FSTYPE,PARTLABEL /dev/sde 2>/dev/null
echo "=== sdf ==="
lsblk -o NAME,SIZE,FSTYPE,PARTLABEL /dev/sdf 2>/dev/null
echo "=== /mnt ==="
ls -la /mnt 2>/dev/null
ls /mnt/* 2>/dev/null | head -30
echo "=== boot 脚本里 flash_boot_dd ==="
cat /root/flash_boot_dd.sh 2>/dev/null | head -30
echo FIND_PERSIST_DONE
' 2>&1
echo RC=$?
