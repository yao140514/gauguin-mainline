#!/bin/bash
sleep 25
for i in $(seq 1 16); do
  OUT=$(timeout 12 ssh -o ConnectTimeout=4 -o BatchMode=yes root@192.168.0.56 'echo OK; up=$(cut -d" " -f1 /proc/uptime); echo "up=$up wcd=$(dmesg | grep -ci wcd937) load=$(cut -d" " -f1-3 /proc/loadavg)"; tail -3 /root/audio_guard.log 2>/dev/null | tr "\n" ";"' 2>/dev/null)
  if echo "$OUT" | grep -q "^OK"; then
    echo "[$(date +%T)] $(echo "$OUT" | tail -n +2 | tr '\n' ' ')"
  else
    echo "[$(date +%T)] no-ssh"
  fi
  sleep 12
done
echo WATCH_AUDIO_V4_DONE
