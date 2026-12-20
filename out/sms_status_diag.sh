#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== messaging-status ==="
mmcli -m 0 --messaging-status 2>&1
echo "=== MM 日志 22:33 之后 ==="
journalctl -u ModemManager --since "2026-12-18 22:33:00" --no-pager 2>&1 | tail -25
echo "=== list-sms ==="
mmcli -m 0 --messaging-list-sms 2>&1 | head -6
echo SMS_STATUS_DONE
' 2>&1
echo "SCRIPT_RC=$?"
