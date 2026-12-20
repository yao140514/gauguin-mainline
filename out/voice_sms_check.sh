#!/bin/bash
# 检查 ModemManager 的语音呼叫与短信能力
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== mmcli 选项中 voice/sms/call 相关 ==="
mmcli --help 2>&1 | grep -iE "voice|call|sms" | head -20
echo "=== mmcli -m 0 中 voice/sms 段 ==="
mmcli -m 0 2>&1 | grep -iE "voice|sms|call" | head -10
echo "=== voice-list-calls ==="
mmcli -m 0 --voice-list-calls 2>&1 | head -10
echo "=== messaging-list-sms ==="
mmcli -m 0 --messaging-list-sms 2>&1 | head -15
echo "=== DBus 接口（ModemManager1）==="
busctl tree org.freedesktop.ModemManager1 2>&1 | head -25
echo "=== Modem0 对象接口 ==="
busctl introspect org.freedesktop.ModemManager1 /org/freedesktop/ModemManager1/Modem/0 2>&1 | grep -iE "interface|Voice|Messaging" | head -20
echo CALL_CHECK_DONE
' 2>&1
echo "SCRIPT_RC=$?"
