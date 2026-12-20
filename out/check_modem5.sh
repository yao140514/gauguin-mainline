#!/bin/sh
# 尝试拉起 rmnet_ipa0 后再切 online，并列出 dms 相关选项
echo "=== dms help ==="
qmicli --help-all 2>&1 | grep -E '^\s+--dms-' | head -30
echo "=== ip link up rmnet_ipa0 ==="
ip link set rmnet_ipa0 up 2>&1
ip -br link show rmnet_ipa0
echo "=== dms set online again ==="
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -4
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -5
echo "=== dms get power state / features ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-software-version 2>&1 | head -6
timeout 8 qmicli -p -d qrtr://0 --dms-get-supported-messages 2>&1 | head -6
