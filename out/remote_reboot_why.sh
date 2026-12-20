#!/bin/bash
echo "=== uptime ==="; uptime
echo "=== boots ==="
journalctl --list-boots 2>/dev/null | tail -5
echo "=== previous boot tail ==="
journalctl -b -1 -n 40 --no-pager 2>/dev/null | tail -35
echo "=== services ==="
for s in wdt-feed wpa-wlan0 ssh NetworkManager; do printf "%-16s %s\n" "$s" "$(systemctl is-active $s 2>&1)"; done
echo "=== current dmesg tail ==="
dmesg | tail -8
echo REMOTE_REBOOT_WHY_DONE
