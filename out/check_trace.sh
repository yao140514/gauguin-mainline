#!/bin/sh
# 查看 dmesg 里的 Call trace 上下文
echo "=== uptime ==="
uptime
echo "=== call trace context ==="
dmesg | grep -n -B12 -A25 'Call trace' | head -80
echo "=== dmesg tail ==="
dmesg | tail -20
echo "=== pstore again ==="
ls -la /sys/fs/pstore/ 2>&1 | tail -5
