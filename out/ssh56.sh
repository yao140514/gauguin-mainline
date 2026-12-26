#!/bin/bash
SSH="ssh -o ConnectTimeout=6 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@192.168.0.56"
for i in 1 2 3 4 5; do
  out=$(timeout 10 $SSH 'uptime; free -h | head -2; df -h / | tail -1; systemctl is-active wdt-feed; ps -eo pid,stat,pcpu,etime,comm | grep -E "tar|sshd" | head -8' 2>&1)
  rc=$?
  echo "=== try $i rc=$rc ==="
  echo "$out" | tail -12
  if [ $rc -eq 0 ]; then break; fi
  sleep 5
done
