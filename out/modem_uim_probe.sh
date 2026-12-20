#!/bin/bash
# 移动网络深入探测：UIM 槽位状态、卡状态、DMS 模式
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== 0) qmicli ==="
which qmicli; qmicli --version 2>&1 | head -2
echo "=== 1) uim-get-slot-status ==="
qmicli -p -d qrtr://0 --uim-get-slot-status 2>&1 | head -80
echo "=== 2) dms-get-operating-mode ==="
qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -10
echo "=== 3) uim-get-card-status ==="
qmicli -p -d qrtr://0 --uim-get-card-status 2>&1 | head -100
echo PROBE_DONE
' 2>&1
echo "SCRIPT_RC=$?"
