#!/bin/bash
SSH="ssh -o ConnectTimeout=4 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56"
for i in $(seq 1 22); do
  up=$(timeout 6 $SSH 'cut -d" " -f1 /proc/uptime; dmesg | tail -4' 2>/dev/null)
  if [ -n "$up" ]; then
    echo "UP at $(date +%H:%M:%S)"
    echo "$up"
    break
  fi
  echo "$(date +%H:%M:%S) wait $i (dev not back)"
  sleep 14
done
echo "--- rsync log tail ---"
grep -E 'attempt .* rc=|RSYNC_DONE|RSYNC_GIVEUP' /home/yao14/gauguin/tmp/rsync_root.log | tail -4
tail -1 /home/yao14/gauguin/tmp/rsync_root.log | cut -c1-100
