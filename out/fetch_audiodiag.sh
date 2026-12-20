#!/bin/bash
sleep 40
for i in 1 2 3 4; do
  OUT=$(timeout 15 ssh -o ConnectTimeout=6 -o BatchMode=yes root@192.168.0.56 'echo SSH_OK; date +%T; uptime; wc -l /root/audiodiag.log 2>/dev/null; tail -25 /root/audiodiag.log 2>/dev/null' 2>&1)
  if echo "$OUT" | grep -q SSH_OK; then
    echo "=== SSH OK try $i ==="
    echo "$OUT" | head -45
    break
  else
    echo "=== SSH fail try $i ($(date +%T)) ==="
    echo "$OUT" | head -2
    sleep 20
  fi
done
echo "=== 拉取日志到 WSL ==="
timeout 25 scp -o ConnectTimeout=8 root@192.168.0.56:/root/audiodiag.log /home/yao14/gauguin/tmp/audiodiag-varb.log 2>&1 | tail -1
ls -la /home/yao14/gauguin/tmp/audiodiag-varb.log 2>/dev/null
echo FETCH_AUDIODIAG_DONE
