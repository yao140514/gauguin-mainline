#!/bin/bash
for i in 1 2 3; do
  if ping -c 1 -W 1 192.168.0.56 >/dev/null 2>&1; then echo -n "PING_OK "; else echo -n "PING_FAIL "; fi
done
echo
timeout 8 ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56 'echo DEVUP=$(cut -d" " -f1 /proc/uptime); dmesg | tail -12; date' 2>&1 | tail -15
echo "--- local rsync log ---"
tail -2 /home/yao14/gauguin/tmp/rsync_root.log
ls -la --time-style=+%H:%M /home/yao14/gauguin/tmp/rootfs_unpack/usr/lib/firefox/ 2>/dev/null | grep -E 'libxul'
date +%H:%M:%S
