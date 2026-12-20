#!/bin/bash
echo "=== uptime ==="; uptime
echo "=== boots ==="
journalctl --list-boots 2>/dev/null | tail -4
echo "=== prev boot tail (non-watchdog) ==="
journalctl -b -1 -n 200 --no-pager 2>/dev/null | grep -v "watchdog did not stop" | tail -15
echo "=== prev boot last timestamp ==="
journalctl -b -1 -n 1 --no-pager 2>/dev/null | tail -1
echo "=== current dmesg tail ==="
dmesg | tail -5
echo REMOTE_STATE_NOW_DONE
