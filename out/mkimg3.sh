#!/bin/bash
set -e
R=/home/yao14/gauguin/ubuntu/root
IMG=/home/yao14/gauguin/ubuntu/root-3g-b.img
OUT=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/ubuntu-rootfs-3g-1219b.img
sudo rm -rf $R/tmp/* 2>/dev/null || true
sudo rm -f $IMG
sudo mke2fs -F -t ext4 -L userdata -d $R $IMG 3072M > /tmp/mkfs.log 2>&1
tail -2 /tmp/mkfs.log
sudo e2fsck -fn $IMG 2>&1 | tail -1
sudo chown yao14:yao14 $IMG 2>/dev/null || true
sha256sum $IMG
cp $IMG $OUT
ls -la $OUT
echo MKIMG3_DONE
