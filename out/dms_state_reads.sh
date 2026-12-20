#!/bin/bash
# 读取 DMS 的状态类信息（activation/user-lock/power-state/band-capabilities）
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== activation-state ==="
qmicli -p -d qrtr://0 --dms-get-activation-state 2>&1 | head -6
echo "=== user-lock-state ==="
qmicli -p -d qrtr://0 --dms-get-user-lock-state 2>&1 | head -8
echo "=== power-state ==="
qmicli -p -d qrtr://0 --dms-get-power-state 2>&1 | head -6
echo "=== band-capabilities ==="
qmicli -p -d qrtr://0 --dms-get-band-capabilities 2>&1 | head -30
echo "=== hardware-revision ==="
qmicli -p -d qrtr://0 --dms-get-hardware-revision 2>&1 | head -5
echo READS_DONE
' 2>&1
echo "SCRIPT_RC=$?"
