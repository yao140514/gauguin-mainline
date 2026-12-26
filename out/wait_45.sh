#!/bin/bash
for i in $(seq 1 20); do
  if ping -c 1 -W 1 192.168.0.45 >/dev/null 2>&1; then
     echo "PING_OK $i"
     timeout 12 ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.45 'date; uptime; ls -la /home/gauguin/rootfs.img 2>/dev/null; ps auxww | grep e2image | grep -v grep | head -2' 2>&1 | tail -6
     exit 0
  fi
  sleep 4
done
echo STILL_DEAD
