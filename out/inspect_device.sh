#!/bin/sh
# 查看设备最近文件与启动日志（只读）
echo "=== /root imgs ==="
ls -lat /root/*.img 2>/dev/null | head -15
echo "=== /root scripts ==="
ls -lat /root/*.sh 2>/dev/null | head -10
echo "=== uptime ==="
uptime
echo "=== kernel build ==="
cat /proc/version
echo "=== dmesg head ==="
dmesg | head -4
echo "=== rmtfs used? ==="
dmesg | grep -iE 'rmtfs|qcom_rproc|glink|smem' | head -15
echo "=== remoteproc dir ==="
ls /sys/kernel/debug/remoteproc/remoteproc0/
