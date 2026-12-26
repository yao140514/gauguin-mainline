#!/bin/bash
for i in 1 2 3; do
  if ping -c 2 -W 1 192.168.0.56 >/dev/null 2>&1; then echo "PING_OK"; else echo "PING_FAIL"; fi
  sleep 1
done
timeout 6 ssh -o ConnectTimeout=4 -o BatchMode=yes root@192.168.0.56 'uptime; cat /proc/uptime' 2>&1 | tail -3
stat -c '%s %y' /home/yao14/gauguin/tmp/pull_rootfs2.log
