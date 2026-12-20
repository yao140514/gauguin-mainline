#!/bin/bash
# 等待设备重启后 SSH 回来
for i in $(seq 1 30); do
  sleep 5
  r=$(timeout 6 ssh -o ConnectTimeout=4 -o StrictHostKeyChecking=no root@192.168.0.56 "echo ALIVE; uptime" 2>/dev/null)
  if echo "$r" | grep -q ALIVE; then
    echo "attempt $i: $r"
    exit 0
  fi
  echo "attempt $i: no"
done
echo "TIMEOUT"
exit 1
