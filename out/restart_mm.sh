#!/bin/sh
# 重启 ModemManager 并查看 modem 状态
systemctl restart ModemManager
sleep 12
mmcli -L 2>&1 | head -5
echo "=== state ==="
mmcli -m 0 2>&1 | grep -aiE 'state|reason|power|registered|operator|signal' | head -12
echo "=== journal ==="
journalctl -u ModemManager --no-pager -n 20 2>&1 | tail -20
