#!/bin/sh
# 把活动卡槽切到 slot 1 再试 online
echo "=== switch slot 1 ==="
timeout 8 qmicli -p -d qrtr://0 --uim-switch-slot=1 2>&1 | head -4
sleep 2
echo "=== set online ==="
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -4
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -4
echo "=== modem slot status ==="
timeout 8 qmicli -p -d qrtr://0 --uim-get-slot-status 2>&1 | head -20
