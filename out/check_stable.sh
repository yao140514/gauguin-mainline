#!/bin/sh
# 回滚后稳定性确认
echo "=== uptime ==="
uptime
echo "=== boots recent ==="
journalctl --list-boots 2>&1 | tail -4
echo "=== cards ==="
cat /proc/asound/cards 2>/dev/null
echo "=== last reboot reason (prev boot tail) ==="
journalctl -b -1 --no-pager -n 5 2>&1 | tail -5
echo "=== wlan ==="
ip -br link show wlan0 | head -2
