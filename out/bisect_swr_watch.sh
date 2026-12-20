#!/bin/bash
# variant B 重启后观察：每 2s 探测 ping + ssh uptime/load，记录 130 秒
START=$(date +%s)
LAST_BOOT=""
while [ $(( $(date +%s) - START )) -lt 130 ]; do
  ts=$(date +%T)
  if ping -c1 -W1 192.168.0.56 >/dev/null 2>&1; then
    out=$(ssh -o ConnectTimeout=3 -o BatchMode=yes root@192.168.0.56 'printf "%s|%s" "$(cut -d" " -f1 /proc/uptime)" "$(cut -d" " -f1-3 /proc/loadavg)"' 2>/dev/null)
    if [ -n "$out" ]; then
      echo "$ts PING_OK $out"
    else
      echo "$ts PING_OK SSH_PENDING"
    fi
  else
    echo "$ts PING_FAIL"
  fi
  sleep 2
done
echo "WATCH_DONE"
