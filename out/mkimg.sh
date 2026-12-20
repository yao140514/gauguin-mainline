#!/bin/bash
set -e
R=/home/yao14/gauguin/ubuntu/root
for d in proc sys dev/pts dev; do sudo umount $R/$d 2>/dev/null || true; done
sudo rm -rf $R/tmp/* 2>/dev/null || true
echo "== size =="
sudo du -sh $R
echo "== ssh host keys =="
ls $R/etc/ssh/ssh_host_* 2>/dev/null | head -3 || echo NO_HOSTKEYS
echo "== fstab =="
cat $R/etc/fstab 2>/dev/null
echo "== enables =="
ls -la $R/etc/systemd/system/multi-user.target.wants/ 2>/dev/null | awk '{print $9,$10,$11}' | head -12
echo "== done check =="
ls $R/usr/sbin/sshd $R/usr/bin/amixer $R/usr/bin/python3 $R/etc/wpa_supplicant/wpa_supplicant-wlan0.conf $R/etc/systemd/network/20-wlan0.network $R/root/.ssh/authorized_keys 2>&1
