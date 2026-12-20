#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== ssccli proximity ==="
timeout 20 ssccli --sensor proximity --timeout 6 2>&1 | grep -v "Qrtr-DEBUG" | head -8
echo "rc=$?"
echo "=== ssccli accelerometer ==="
timeout 6 ssccli --sensor accelerometer --timeout 3 2>&1 | grep -v "Qrtr-DEBUG" | head -4
echo "=== ssccli light ==="
timeout 10 ssccli --sensor light --timeout 5 2>&1 | grep -v "Qrtr-DEBUG" | head -4
echo "=== sensorspd 日志尾部 ==="
journalctl -u hexagonrpcd-adsp-sensorspd --since "-2min" --no-pager | tail -8
echo "=== overlay ==="
find /var/lib/hexagonrpcd -maxdepth 6 | head -15
echo "=== monitor-sensor 5s ==="
timeout 5 monitor-sensor --accel --light --compass --proximity 2>&1 | head -12
echo "=== crash/load ==="
dmesg | grep -cE "sensor_process.*crash"; uptime
echo POST_OVERLAY_TEST_DONE
'
echo RC=$?
