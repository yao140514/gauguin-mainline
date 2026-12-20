#!/bin/sh
# 读取 pstore 里的崩溃日志
echo "=== uptime ==="
uptime
echo "=== pstore files ==="
ls -la /sys/fs/pstore/ 2>&1
for f in /sys/fs/pstore/*; do
	[ -f "$f" ] || continue
	echo "===== $f ====="
	head -c 30000 "$f" | tr -cd '\11\12\15\40-\176' | tail -120
done
echo "=== prev boot dmesg crash ==="
dmesg | grep -iE 'panic|Oops|BUG:|watchdog|Call trace|RIP:' | tail -20
