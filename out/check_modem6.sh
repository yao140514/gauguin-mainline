#!/bin/sh
# 查询 DMS 电源状态与 UIM 引脚/状态
echo "=== dms power state ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-power-state 2>&1 | head -12
echo "=== dms uim state ==="
timeout 8 qmicli -p -d qrtr://0 --dms-uim-get-state 2>&1 | head -10
echo "=== dms pin status ==="
timeout 8 qmicli -p -d qrtr://0 --dms-uim-get-pin-status 2>&1 | head -20
echo "=== dms activation state ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-activation-state 2>&1 | head -6
