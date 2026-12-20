#!/bin/sh
# 尝试 SIM 上电后看 UIM 状态并再切 online
echo "=== sim power on slot 1 ==="
timeout 8 qmicli -p -d qrtr://0 --uim-sim-power-on=1 2>&1 | head -4
sleep 3
echo "=== card status key lines ==="
timeout 8 qmicli -p -d qrtr://0 --uim-get-card-status 2>&1 | grep -aE 'Card state|Application type|Application state|PIN1 state|Primary GW' | head -14
echo "=== set online ==="
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -4
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -5
