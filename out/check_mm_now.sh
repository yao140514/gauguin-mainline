#!/bin/sh
# 再看 modem 是否已被 MM 成功接管
sleep 5
mmcli -L 2>&1 | head -5
echo "=== state ==="
mmcli -m 0 2>&1 | head -40
echo "=== journal tail ==="
journalctl -u ModemManager --no-pager -n 12 2>&1 | tail -12
