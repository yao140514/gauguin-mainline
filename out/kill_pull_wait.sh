#!/bin/bash
kill 3263 3260 3252 2>/dev/null
sleep 1
pkill -f 'pull_rootfs2' 2>/dev/null
echo "killed local pull"
for i in $(seq 1 12); do
  sleep 5
  if timeout 5 ssh -o ConnectTimeout=4 -o BatchMode=yes root@192.168.0.56 'uptime' 2>/dev/null | grep -q 'load average'; then
    echo "SSH_UP at attempt $i"
    break
  else
    echo "attempt $i not ready"
  fi
done
timeout 8 ssh -o ConnectTimeout=4 -o BatchMode=yes root@192.168.0.56 'uptime; free -h | head -2; df -h / | tail -1; systemctl is-active wdt-feed; ls -la /dev/shm 2>/dev/null | head' 2>&1 | tail -8
