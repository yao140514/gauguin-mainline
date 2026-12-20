#!/bin/bash
# 在线 dd 刷 boot.img 到设备（/dev/disk/by-partlabel/boot，备份到 /root/boot-sde55-backup-cs35l41-*.img），然后重启等 SSH 回来
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
IMG="${1:-$WS/out/boot-145-cs35l41.img}"
export SSHOPT="-o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SCP="scp $SSHOPT"
SSH="ssh $SSHOPT"
DEV=root@192.168.0.56

$SCP "$IMG" $DEV:/root/boot-cs35l41.img || { echo SCP_FAIL; exit 1; }
$SSH $DEV '
BOOT=/dev/disk/by-partlabel/boot
SZ=$(stat -c %s /root/boot-cs35l41.img)
echo "IMG_SIZE=$SZ sha=$(sha256sum /root/boot-cs35l41.img | cut -d" " -f1)"
BK=/root/boot-sde55-backup-cs35l41-$(date +%m%d-%H%M).img
dd if=$BOOT of=$BK bs=4M 2>/dev/null
echo "BACKUP=$BK size=$(stat -c %s $BK)"
dd if=/root/boot-cs35l41.img of=$BOOT bs=4M conv=fsync 2>&1 | tail -1
sync
cmp -n $SZ /root/boot-cs35l41.img $BOOT && echo VERIFY_OK || echo VERIFY_FAIL
'
$SSH $DEV 'sync; reboot' 2>&1 | tail -2 || true
for i in $(seq 1 60); do
  sleep 3
  OUT=$($SSH -o ConnectTimeout=3 $DEV 'uname -a' 2>/dev/null) && { echo "BACK: $OUT"; break; }
  echo "wait $i"
done
echo FLASH_CS35L41_DONE
