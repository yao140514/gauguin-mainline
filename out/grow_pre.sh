#!/bin/sh
echo "=== uname ==="; uname -a
echo "=== partition physical size (sda35=userdata) ==="
blockdev --getsize64 /dev/sda35 2>&1
echo "=== df / ==="; df -h / | tail -1
echo "=== tools ==="; which resize2fs dumpe2fs e2fsck
echo "=== fs info ==="
dumpe2fs -h /dev/sda35 2>/dev/null | grep -E "Block count|Block size|Free blocks|Filesystem features|Filesystem state" | head -8
echo "=== resize2fs dry ==="
resize2fs -P /dev/sda35 2>&1 | head -3
echo "=== lsblk userdata ==="
lsblk -b -o NAME,SIZE,FSTYPE,MOUNTPOINT 2>/dev/null | grep -E "NAME|sda35|sda1 " | head -6
echo GROW_PRE_DONE
