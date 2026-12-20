#!/bin/bash
echo "=== uptime / load ==="
uptime; cat /proc/loadavg
echo "=== asoc cards ==="
cat /proc/asound/cards 2>/dev/null
echo "=== dmesg errors (rcu/ufs/oops/warn) ==="
dmesg | grep -iE "rcu|stall|ufshcd.*(error|timeout)|call trace|BUG:|WARNING:" | tail -15
echo "=== aplay leftover ==="
pgrep -af aplay || echo "no aplay"
echo "=== audio dmesg ==="
dmesg | grep -iE "wcd|swr|soundwire|q6afe|q6asm" | tail -15
