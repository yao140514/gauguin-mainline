#!/bin/bash
# 启动呼叫 Call/0 并观察状态（之后立即挂断）
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== start call 0 ==="
mmcli --call 0 --start 2>&1 || mmcli -m 0 --call 0 --start 2>&1
sleep 3
echo "=== list-calls (3s) ==="
mmcli -m 0 --voice-list-calls 2>&1 | head -10
echo "=== call 0 详情 ==="
mmcli --call 0 2>&1 | head -25
sleep 4
echo "=== list-calls (7s) ==="
mmcli -m 0 --voice-list-calls 2>&1 | head -10
echo "=== 挂断 ==="
mmcli --call 0 --hangup 2>&1 || mmcli -m 0 --voice-hangup-all 2>&1
sleep 1
echo "=== 挂断后 list-calls ==="
mmcli -m 0 --voice-list-calls 2>&1 | head -10
echo "=== MM 日志尾部 ==="
journalctl -u ModemManager --no-pager -n 20 2>&1 | tail -22
echo VOICE_START_DONE
' 2>&1
echo "SCRIPT_RC=$?"
