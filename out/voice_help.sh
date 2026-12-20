#!/bin/bash
# 查看 mmcli voice/call/sms 选项与 modem 的 voice 能力
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== --help-voice ==="
mmcli --help-voice 2>&1 | head -30
echo "=== --help-call ==="
mmcli --help-call 2>&1 | head -35
echo "=== modem Voice 接口属性 ==="
busctl introspect org.freedesktop.ModemManager1 /org/freedesktop/ModemManager1/Modem/0 org.freedesktop.ModemManager1.Modem.Voice 2>&1 | head -20
echo VOICE_HELP_DONE
' 2>&1
echo "SCRIPT_RC=$?"
