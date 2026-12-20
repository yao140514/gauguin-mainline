#!/bin/sh
# 尝试设置 NAS 系统选择偏好，再试 DMS online
echo "=== nas get system selection preference ==="
timeout 8 qmicli -p -d qrtr://0 --nas-get-system-selection-preference 2>&1 | head -20
echo "=== set preference lte|gsm|umts ==="
timeout 8 qmicli -p -d qrtr://0 --nas-set-system-selection-preference="lte|gsm|umts" 2>&1 | head -6
sleep 2
echo "=== verify ==="
timeout 8 qmicli -p -d qrtr://0 --nas-get-system-selection-preference 2>&1 | head -12
echo "=== try dms online ==="
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -4
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -4
