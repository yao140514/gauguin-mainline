#!/bin/sh
systemctl is-active ModemManager
systemctl status ModemManager --no-pager 2>&1 | head -12
mmcli -L 2>&1
ps aux 2>/dev/null | grep -E "ModemManager|qmi-proxy" | grep -v grep
echo "=== journal tail ==="
journalctl -u ModemManager --no-pager -n 25 2>&1 | tail -26
echo "=== DONE ==="
