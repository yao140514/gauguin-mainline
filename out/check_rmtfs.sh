#!/bin/sh
# 检查 rmtfs 服务与 ADSP 崩溃规律（只读）
echo "=== rmtfs processes ==="
ps w 2>/dev/null | grep -iE 'rmtfs|qrtr|pd-mapper|tqftpserv' | grep -v grep
echo "=== systemd rmtfs ==="
systemctl status rmtfs 2>&1 | head -8
systemctl is-active rmtfs pd-mapper tqftpserv 2>&1
echo "=== all crash lines ==="
dmesg | grep -iE 'crash #|stalled|fatal error' | head -20
echo "=== dmesg timestamps (uptime) ==="
uptime
echo "=== crash count now ==="
cat /sys/kernel/debug/remoteproc/remoteproc0/crash 2>&1
echo "=== memory nodes ==="
ls /proc/device-tree/reserved-memory/ 2>/dev/null
echo "=== rmtfs node ==="
cat /proc/device-tree/reserved-memory/rmtfs@efe01000/compatible 2>/dev/null; echo
cat /proc/device-tree/reserved-memory/rmtfs@efe01000/qcom,client-id 2>/dev/null | od -An -tu4
