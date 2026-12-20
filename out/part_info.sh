#!/bin/bash
ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 '
echo "=== uname ==="; uname -a
echo "=== lsblk ==="
lsblk -b -o NAME,SIZE,TYPE,PARTLABEL 2>/dev/null | head -50
echo "=== by-partlabel boot / userdata ==="
ls -la /dev/disk/by-partlabel/boot /dev/disk/by-partlabel/userdata 2>&1
echo "=== block size ==="
cat /sys/class/block/sde55/size 2>/dev/null; cat /sys/class/block/sda35/size 2>/dev/null
echo "=== tune2fs ==="
tune2fs -l /dev/sda35 2>/dev/null | grep -iE "block count|block size|filesystem volume|state"
echo "=== df ==="
df -h / /tmp
echo "=== python ==="
python3 --version
echo PART_INFO_DONE
'
echo RC=$?
