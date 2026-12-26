#!/bin/bash
pkill -f 'rsync_rootfs.sh' 2>/dev/null
sleep 1
pkill -f 'rsync -aH' 2>/dev/null
sleep 1
pkill -f 'nice -n 19 ionice -c 3 rsync' 2>/dev/null
sleep 1
echo "--- remaining rsync/ssh procs ---"
ps -eo pid,stat,cmd | grep -E 'rsync|ssh -i /home/yao14' | grep -v grep | head -8
echo "--- data kept ---"
sudo du -sm /home/yao14/gauguin/tmp/rootfs_unpack | cut -f1
grep -E 'attempt .* rc=|RSYNC_DONE|RSYNC_GIVEUP' /home/yao14/gauguin/tmp/rsync_root.log | tail -3
tail -1 /home/yao14/gauguin/tmp/rsync_root.log | cut -c1-100
