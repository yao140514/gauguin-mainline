#!/bin/sh
# 尝试把 modem 切到 online，再看 UIM 会话与 MM 状态
echo "=== set operating-mode online ==="
timeout 10 qmicli -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -5
sleep 3
echo "=== operating mode now ==="
timeout 8 qmicli -d qrtr://0 --dms-get-operating-mode 2>&1 | head -6
echo "=== uim card status ==="
timeout 8 qmicli -d qrtr://0 --uim-get-card-status 2>&1 | head -30
echo "=== mm state ==="
mmcli -m 0 2>&1 | grep -aiE 'state|reason|power' | head -6
