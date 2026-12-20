#!/bin/bash
set -e
R=/home/yao14/gauguin/ubuntu/root
IMG=/home/yao14/gauguin/ubuntu/root-3g.img
OUT=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/ubuntu-rootfs-3g-1219.img
echo "== enables check =="
ls -la $R/etc/systemd/system/multi-user.target.wants/ | grep -E 'wpa-wlan0|wdt-feed|ssh\.service|networkd' || true
ls -la $R/etc/systemd/system/sockets.target.wants/ 2>/dev/null | grep networkd || true
echo "== mke2fs =="
sudo rm -f $IMG
sudo mke2fs -F -t ext4 -L userdata -d $R $IMG 3072M > /tmp/mkfs.log 2>&1
tail -2 /tmp/mkfs.log
sudo e2fsck -fn $IMG 2>&1 | tail -2
sudo chown yao14:yao14 $IMG 2>/dev/null || true
sha256sum $IMG
cp $IMG $OUT
ls -la $OUT
