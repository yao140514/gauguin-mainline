#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== send ==="
mmcli -s 0 --send 2>&1
sleep 6
echo "=== list after send ==="
mmcli -m 0 --messaging-list-sms 2>&1 | head -10
echo "=== sms 0 info ==="
mmcli -s 0 2>&1 | head -25
echo "=== MM log tail ==="
journalctl -u ModemManager --no-pager -n 8 2>&1 | tail -10
echo SMS_SEND_DONE
' 2>&1
echo "SCRIPT_RC=$?"
