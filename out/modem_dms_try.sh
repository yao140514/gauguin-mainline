#!/bin/bash
# 尝试 DMS online 并查看错误详情 + DMS/NAS 能力
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== 1) 尝试 dms-set-operating-mode=online ==="
qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1
echo "rc=$?"
echo "=== 2) dms-get-operating-mode ==="
qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1
echo "=== 3) dms-get-capabilities ==="
qmicli -p -d qrtr://0 --dms-get-capabilities 2>&1 | head -60
echo "=== 4) nas-get-serving-system ==="
qmicli -p -d qrtr://0 --nas-get-serving-system 2>&1 | head -40
echo "=== 5) dms-get-pin-status ==="
qmicli -p -d qrtr://0 --dms-get-pin-status 2>&1 | head -20
echo TRY_DONE
' 2>&1
echo "SCRIPT_RC=$?"
