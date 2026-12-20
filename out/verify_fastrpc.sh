#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== uptime ==="
uptime
echo "=== /dev/fastrpc* ==="
ls -la /dev/fastrpc* 2>&1
ls /sys/class/misc 2>/dev/null | grep -i fastrpc
echo "=== dmesg fastrpc ==="
dmesg | grep -iE "fastrpc" | head -20
echo "=== dmesg sensor_process crash ==="
dmesg | grep -cE "sensor_process.*crash"
dmesg | grep -E "sensor_process" | tail -3
echo "=== qrtr node5 ==="
qrtr-lookup 2>/dev/null | awk "\$4==5" | head -25
echo VERIFY_FASTRPC_DONE
' 2>&1
echo RC=$?
echo "=== clone 状态 ==="
ls /home/yao14/gauguin/hexagonrpcd 2>/dev/null | head -10
pgrep -fa "git clone" | head -3 || echo "clone finished/absent"
