#!/bin/sh
# 会话激活后再次查看 UIM 状态与 DMS 信息
echo "=== uim card status ==="
timeout 8 qmicli -p -d qrtr://0 --uim-get-card-status 2>&1 | head -25
echo "=== dms get ids ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-ids 2>&1 | head -12
echo "=== nas serving system ==="
timeout 8 qmicli -p -d qrtr://0 --nas-get-serving-system 2>&1 | head -25
echo "=== try low-power then online ==="
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=low-power 2>&1 | head -3
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -3
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -3
