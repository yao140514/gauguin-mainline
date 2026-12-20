#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
$SCP $WS/out/boot-apps80-clshfsm.img root@192.168.0.56:/root/boot-clshfsm.img
$SSH root@192.168.0.56 '
BOOT=/dev/disk/by-partlabel/boot
SZ=$(stat -c %s /root/boot-clshfsm.img)
echo "IMG_SIZE=$SZ sha=$(sha256sum /root/boot-clshfsm.img | cut -d" " -f1)"
BK=/root/boot-sde55-backup-1219-2030.img
dd if=$BOOT of=$BK bs=4M 2>/dev/null
dd if=/root/boot-clshfsm.img of=$BOOT bs=4M conv=fsync 2>&1 | tail -1
sync
cmp -n $SZ /root/boot-clshfsm.img $BOOT && echo VERIFY_OK || echo VERIFY_FAIL
'
$SSH root@192.168.0.56 'sync; reboot' 2>&1 | tail -2 || true
for i in $(seq 1 40); do
  sleep 3
  OUT=$(ssh -o ConnectTimeout=3 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 'uname -a' 2>/dev/null) && { echo "BACK: $OUT"; break; }
  echo "wait $i"
done
$SCP $WS/out/lohifi_snap.sh root@192.168.0.56:/tmp/lohifi_snap.sh
echo "=== snap run ==="
$SSH root@192.168.0.56 'sh /tmp/lohifi_snap.sh' | grep -E "pre-play|i=(1|2|3|43|44|45) |post-play|^3008|LOHIFI_SNAP_DONE"
echo "=== CLSH3 dmesg ==="
$SSH root@192.168.0.56 'dmesg | grep CLSH3 | tail -30'
echo FLASH_CLSHFSM_DONE
