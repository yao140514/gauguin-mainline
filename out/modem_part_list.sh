#!/bin/bash
# 查看原厂 modem 分区（/dev/sde48）内容
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== blkid / file ==="
blkid /dev/sde48 2>&1
file -s /dev/sde48 2>&1
echo "=== 挂载尝试 ==="
mkdir -p /mnt/modempart
mount -o ro /dev/sde48 /mnt/modempart 2>&1 && echo MOUNT_OK || echo MOUNT_FAIL
ls -la /mnt/modempart 2>/dev/null | head -40
find /mnt/modempart -maxdepth 2 2>/dev/null | head -60
echo PART_LIST_DONE
' 2>&1
echo "SCRIPT_RC=$?"
