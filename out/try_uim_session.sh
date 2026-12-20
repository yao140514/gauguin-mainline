#!/bin/sh
# 尝试激活 USIM primary GW provisioning session（参考主线 qcom 设备做法）
echo "=== change provisioning session ==="
timeout 10 qmicli -d qrtr://0 --uim-change-provisioning-session="session-type=primary-gw-provisioning,activate=yes,slot=1" 2>&1 | head -8
sleep 2
echo "=== uim card status (head) ==="
timeout 8 qmicli -d qrtr://0 --uim-get-card-status 2>&1 | head -12
echo "=== set online ==="
timeout 10 qmicli -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -5
sleep 2
echo "=== operating mode ==="
timeout 8 qmicli -d qrtr://0 --dms-get-operating-mode 2>&1 | head -5
echo "=== mm state ==="
mmcli -m 0 2>&1 | grep -aiE 'state|reason|power' | head -6
