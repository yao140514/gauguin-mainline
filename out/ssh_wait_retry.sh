#!/bin/bash
for i in 1 2 3; do
  echo "--- try $i $(date +%T) ---"
  sleep 25
  timeout 25 ssh -o ConnectTimeout=8 -o BatchMode=yes -o ServerAliveInterval=5 root@192.168.0.56 \
    'echo SSH_ALIVE; uptime; free -m | head -2; ps -eo pid,pcpu,pmem,comm --sort=-pcpu | head -8; pgrep -fa "ninja|meson|cc1" | head -3; ls -la /usr/local/bin/hexagonrpcd* 2>/dev/null' 2>&1 | head -20
  RC=$?
  echo "rc=$RC"
  [ $RC -eq 0 ] && break
done
echo WAIT_RETRY_DONE
