#!/bin/bash
set -e
R=/home/yao14/gauguin/ubuntu/root
sudo rm -rf $R/root/ssc-build $R/tmp/* 2>/dev/null || true
sudo rm -rf $R/var/cache/apt/archives/*.deb $R/var/cache/apt/*.bin 2>/dev/null || true
sudo du -sh $R
for f in usr/libexec/iio-sensor-proxy usr/local/bin/ssccli usr/bin/monitor-sensor usr/bin/phosh usr/bin/phoc usr/bin/nmcli usr/bin/wireplumber usr/bin/pipewire; do [ -e $R/$f ] && echo "YES $f" || echo "no $f"; done
grep -n 'fastrpc-adsp' $R/usr/lib/udev/rules.d/80-iio-sensor-proxy.rules | head -2
ls $R/etc/systemd/system/graphical.target.wants/ 2>/dev/null
ls -la $R/etc/systemd/system/default.target 2>/dev/null
IMG=/home/yao14/gauguin/ubuntu/root-45g.img
OUT=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/ubuntu-rootfs-4608m-1219c.img
sudo rm -f $IMG
sudo mke2fs -F -t ext4 -L userdata -d $R $IMG 4608M > /tmp/mkfs.log 2>&1
tail -2 /tmp/mkfs.log
sudo e2fsck -fn $IMG 2>&1 | tail -1
sudo chown yao14:yao14 $IMG 2>/dev/null || true
sha256sum $IMG
cp $IMG $OUT
ls -la $OUT
echo MKIMG4_DONE
