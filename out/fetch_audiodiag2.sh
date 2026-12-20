#!/bin/bash
sleep 75
echo "=== $(date +%T) 拉取日志 ==="
timeout 25 scp -o ConnectTimeout=8 root@192.168.0.56:/root/audiodiag.log /home/yao14/gauguin/tmp/audiodiag-varb2.log 2>&1 | tail -1
ls -la /home/yao14/gauguin/tmp/audiodiag-varb2.log 2>/dev/null
echo "=== load 轨迹 ==="
grep -E "^\[|load=" /home/yao14/gauguin/tmp/audiodiag-varb2.log 2>/dev/null | tail -40
echo FETCH2_DONE
