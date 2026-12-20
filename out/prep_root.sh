#!/bin/bash
R=/home/yao14/gauguin/ubuntu/root
echo "=== sources ==="
ls $R/etc/apt/sources.list.d/ 2>/dev/null
grep -v '^#' $R/etc/apt/sources.list 2>/dev/null | grep -v '^$' | head -4
echo "=== units ==="
ls $R/usr/lib/systemd/system/ 2>/dev/null | grep -E 'wpa_supplicant|ssh\.service|rc-local' | head -5
ls $R/lib/systemd/system/ 2>/dev/null | grep -E 'wpa_supplicant|ssh\.service|rc-local' | head -5
echo "=== wifi/ssh bins ==="
ls $R/usr/sbin/sshd $R/usr/bin/amixer $R/usr/bin/python3 $R/usr/sbin/wpa_supplicant $R/sbin/ifup $R/usr/sbin/iw 2>&1 | head -8
echo "=== networkd ==="
ls $R/etc/systemd/network/
cat $R/etc/systemd/network/10-usb.network 2>/dev/null | head -12
echo "=== size ==="
du -sh $R 2>/dev/null
ls -la $R/root 2>/dev/null | head -5
