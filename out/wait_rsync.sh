#!/bin/bash
L=/home/yao14/gauguin/tmp/rsync_root.log
D=/home/yao14/gauguin/tmp/rootfs_unpack
for i in $(seq 1 16); do
  if grep -q 'RSYNC_DONE\|RSYNC_GIVEUP' "$L" 2>/dev/null; then
    echo "FINISHED: $(grep -E 'RSYNC_DONE|RSYNC_GIVEUP|attempt .* rc=' "$L" | tail -2)"
    break
  fi
  sz=$(sudo du -sm "$D" 2>/dev/null | cut -f1)
  echo "$(date +%H:%M:%S) size=${sz}M last=$(tail -1 "$L" | cut -c1-90)"
  sleep 30
done
grep -E 'RSYNC_DONE|RSYNC_GIVEUP' "$L" | tail -1
