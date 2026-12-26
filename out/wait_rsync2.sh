#!/bin/bash
D=/home/yao14/gauguin/tmp/rootfs_unpack
L=/home/yao14/gauguin/tmp/rsync_root2.log
for i in $(seq 1 14); do
  if grep -q 'RSYNC_DONE\|RSYNC_GIVEUP' "$L" 2>/dev/null; then
    echo "FINISHED: $(grep -E 'RSYNC_DONE|RSYNC_GIVEUP' "$L" | tail -1)"
    break
  fi
  sz=$(sudo du -sm "$D" 2>/dev/null | cut -f1)
  echo "$(date +%H:%M:%S) size=${sz}M last=$(tail -1 "$L" | cut -c1-80)"
  sleep 30
done
echo "--- rc lines ---"
grep -E 'attempt .* rc=|RSYNC_DONE|RSYNC_GIVEUP' "$L" | tail -4
