#!/bin/bash
H=192.168.0.47
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@$H"
echo "=== save clean shadow ==="
$SSH 'cat /etc/shadow' > /home/yao14/gauguin/tmp/rootfs-clean-shadow
wc -l /home/yao14/gauguin/tmp/rootfs-clean-shadow
grep -E "^(root|gauguin):" /home/yao14/gauguin/tmp/rootfs-clean-shadow | cut -c1-24
echo "=== boot -1 stall clues ==="
$SSH 'journalctl -b -1 --no-pager 2>/dev/null | grep -nE "watchdog: BUG|soft lockup|rcu|Call trace|hung|oom|Out of memory|Internal error|Unable to handle|Synchronous Abort|SError|panic" | head -25'
echo "=== boot -1 before call trace ==="
$SSH 'journalctl -b -1 --no-pager 2>/dev/null | grep -B14 "Call trace" | head -36'
echo SCAN_STALL_DONE
