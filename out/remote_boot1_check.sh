#!/bin/bash
echo "=== boot -1 errors (priority <=4) ==="
journalctl -b -1 -p 4 --no-pager 2>/dev/null | tail -25
echo "=== boot -1 kernel errors ==="
journalctl -b -1 -k --no-pager 2>/dev/null | grep -iE "oom|stall|BUG|panic|crash|failed|error|watchdog" | grep -v "watchdog did not stop" | tail -20
echo "=== boot -1 wdt-feed ==="
journalctl -b -1 -u wdt-feed --no-pager 2>/dev/null | tail -8
echo "=== current mem ==="
free -m | head -3
echo REMOTE_BOOT1_DONE
