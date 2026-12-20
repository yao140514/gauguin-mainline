#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== ssccli -v proximity（过滤 Qrtr 噪声） ==="
timeout 20 ssccli -v --sensor proximity --timeout 6 2>&1 | grep -viE "Qrtr-DEBUG|added server|created new node" | head -40
echo "=== crash 总数 ==="
dmesg | grep -cE "sensor_process.*crash"
echo "=== sensorspd 最近 ==="
journalctl -u hexagonrpcd-adsp-sensorspd --since "-1min" --no-pager | tail -6
echo PROX_DIAG_DONE
'
echo RC=$?
