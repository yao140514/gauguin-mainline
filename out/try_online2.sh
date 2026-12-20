#!/bin/sh
# USIM ready 后再试 online（直连/代理都试），并重启 MM
sleep 3
echo "=== direct (no proxy) set online ==="
timeout 8 qmicli -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -4
echo "=== proxy set online ==="
timeout 8 qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1 | head -4
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -4
echo "=== restart MM ==="
systemctl restart ModemManager
sleep 20
mmcli -L 2>&1 | head -4
mmcli -m 0 2>&1 | grep -aiE 'state|failed reason|power state|registered|operator|signal' | head -10
echo "=== MM journal tail ==="
journalctl -u ModemManager --no-pager -n 14 2>&1 | tail -14
