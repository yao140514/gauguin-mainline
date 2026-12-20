#!/bin/sh
# 重启后检查：声音卡、崩溃痕迹
echo "=== uptime ==="
uptime
echo "=== cards ==="
cat /proc/asound/cards 2>/dev/null
echo "=== dmesg tail (crash?) ==="
dmesg | tail -15
echo "=== asoc/codec errors ==="
dmesg | grep -iE 'wcd|swr|soundwire|asoc|macro|faul|Oops|panic|BUG' | tail -20
echo "=== pstore ==="
ls /sys/fs/pstore/ 2>/dev/null
