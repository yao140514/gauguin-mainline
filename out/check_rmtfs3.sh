#!/bin/sh
# 检查 rmtfs 配置与 modem 分区（只读）
echo "=== rmtfs unit ==="
cat /etc/systemd/system/rmtfs.service 2>/dev/null
echo "=== /boot ==="
ls -la /boot/ 2>/dev/null | head -20
echo "=== partlabels ==="
ls /dev/disk/by-partlabel/ 2>/dev/null | grep -iE 'modem|fs1|fs2' 
ls -la /dev/disk/by-partlabel/modem_fs1 /dev/disk/by-partlabel/modem_fs2 2>&1
echo "=== mounts ==="
mount | grep -iE 'boot|modem' | head
echo "=== rmtfs cmdline ==="
tr '\0' ' ' < /proc/$(pgrep -f '^/usr.*rmtfs' | head -1)/cmdline 2>/dev/null; echo
