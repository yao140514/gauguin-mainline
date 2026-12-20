#!/bin/sh
# 尝试 DMS reset / 查看 modem 是否被 IPA 认为 ready
echo "=== reset operating mode ==="
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=reset 2>&1 | head -4
sleep 3
echo "=== after reset mode ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -4
echo "=== try online after reset ==="
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -4
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -4
