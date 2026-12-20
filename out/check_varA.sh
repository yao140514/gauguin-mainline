#!/bin/sh
# 检查 macros_only 变体的运行状态
echo "=== uptime ==="
uptime
echo "=== cards ==="
cat /proc/asound/cards 2>/dev/null
echo "=== dmesg audio ==="
dmesg | grep -iE 'macro|soundwire|swr|wcd|asoc|snd' | tail -20
echo "=== top-like load ==="
ps aux --sort=-%cpu | head -8
echo "=== boots ==="
journalctl --list-boots 2>/dev/null | tail -2
