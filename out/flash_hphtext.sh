#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"

echo "=== 1. scp boot img ==="
$SCP $WS/out/boot-apps78-hphtext.img root@192.168.0.56:/root/boot-apps78-hphtext.img

echo "=== 2. backup + flash + verify ==="
$SSH root@192.168.0.56 '
BOOT=/dev/disk/by-partlabel/boot
SZ=$(stat -c %s /root/boot-apps78-hphtext.img)
echo "IMG_SIZE=$SZ"
echo "sha256 img: $(sha256sum /root/boot-apps78-hphtext.img)"
part=$(readlink -f $BOOT); echo "part=$part size=$(cat /sys/class/block/$(basename $part)/size)"
BK=/root/boot-sde55-backup-1219-2020.img
dd if=$BOOT of=$BK bs=4M 2>/dev/null
echo "backup: $(ls -la $BK) $(sha256sum $BK | cut -d" " -f1)"
dd if=/root/boot-apps78-hphtext.img of=$BOOT bs=4M conv=fsync 2>&1 | tail -1
sync
echo "verify:"
cmp -n $SZ /root/boot-apps78-hphtext.img $BOOT && echo VERIFY_OK || echo VERIFY_FAIL
'

echo "=== 3. reboot ==="
$SSH root@192.168.0.56 'sync; reboot' 2>&1 | tail -2 || true

echo "=== 4. wait ssh back ==="
for i in $(seq 1 40); do
  sleep 3
  OUT=$(ssh -o ConnectTimeout=3 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 'uname -a' 2>/dev/null) && { echo "BACK: $OUT"; break; }
  echo "wait $i ..."
done

echo "=== 5. post reboot check ==="
$SSH root@192.168.0.56 '
uname -a
uptime
ls /dev/snd 2>&1 | tr "\n" " "; echo
aplay -l 2>&1 | head -4
dmesg | grep -iE "wcd937x|rx_macro|soundwire" | tail -8
amixer -c 0 cget name="RX HPH Mode" 2>&1 | tail -2
'
echo FLASH_HPHTEXT_DONE
