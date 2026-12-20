#!/bin/bash
echo "=== $(date +%T) ping ==="
ping -c 3 -W 2 192.168.0.56 2>&1 | tail -2
for i in 1 2 3; do
  echo "--- try $i $(date +%T) ---"
  OUT=$(timeout 30 ssh -o ConnectTimeout=10 -o BatchMode=yes -o ServerAliveInterval=5 root@192.168.0.56 \
    'echo SSH_ALIVE; date +%T; uptime; free -m | head -2; ps -eo pid,pcpu,pmem,comm --sort=-pcpu | head -6; pgrep -fa "ninja|meson|cc1" | head -2; ls -la /usr/local/bin/hexagonrpcd* 2>/dev/null' 2>&1)
  RC=$?
  echo "$OUT" | head -20
  echo "rc=$RC"
  if echo "$OUT" | grep -q SSH_ALIVE; then echo GOT_SSH; break; fi
  sleep 15
done
echo RETRY2_DONE
