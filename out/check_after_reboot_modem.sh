#!/bin/sh
# 重启后检查 UIM 服务、MM 状态、DMS 模式
echo "=== gauguin-modem-uim ==="
systemctl is-active gauguin-modem-uim 2>&1
journalctl -u gauguin-modem-uim -b 0 --no-pager 2>&1 | tail -8
echo "=== dms mode ==="
timeout 8 qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1 | head -4
echo "=== mmcli ==="
mmcli -L 2>&1 | head -4
mmcli -m 0 2>&1 | grep -aiE 'state|failed reason|power state|registered|operator|signal|ports' | head -8
echo "=== MM journal ==="
journalctl -u ModemManager -b 0 --no-pager 2>&1 | tail -16
echo "=== wlan ==="
ip -br link show wlan0 2>&1 | head -2
