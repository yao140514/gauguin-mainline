#!/bin/sh
# 检查 modem 状态与 QMI UIM（只读）
echo "=== mmcli -m 0 ==="
mmcli -m 0 2>&1 | head -50
echo "=== qrtr lookup ==="
timeout 5 qrtr-lookup 2>&1 | head -30
echo "=== qmicli dms ==="
timeout 8 qmicli -d qrtr://0 --dms-get-operating-mode 2>&1 | head -10
echo "=== qmicli uim ==="
timeout 8 qmicli -d qrtr://0 --uim-get-card-status 2>&1 | head -25
echo "=== sim in dmesg ==="
dmesg | grep -iE 'sim|uim|modem' | tail -10
