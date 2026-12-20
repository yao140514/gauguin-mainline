#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== overlay 内容 ==="
find /var/lib/hexagonrpcd/overlay -type f | head -20
for f in $(find /var/lib/hexagonrpcd/overlay -type f | head -5); do echo "--- $f ($(stat -c %s $f) bytes)"; head -c 300 "$f" | cat -v | head -5; echo; done
echo "=== 再试 ssccli proximity（ADSP 重启后） ==="
timeout 20 ssccli --sensor proximity --timeout 5 2>&1 | grep -v Qrtr | head -4
echo "=== sensorspd 日志 ==="
journalctl -u hexagonrpcd-adsp-sensorspd --since "-5min" --no-pager | tail -10
echo "=== crash/load ==="
dmesg | grep -cE "sensor_process.*crash"; uptime
echo OVERLAY_INSPECT_DONE
'
echo RC=$?
