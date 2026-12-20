#!/bin/bash
# 语音呼叫测试第一步：voice-status + 创建呼叫对象
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== voice-status ==="
mmcli -m 0 --voice-status 2>&1
echo "=== create-call 10000 ==="
mmcli -m 0 --voice-create-call="number=10000" 2>&1
echo "=== list-calls ==="
mmcli -m 0 --voice-list-calls 2>&1 | head -20
echo VOICE_CREATE_DONE
' 2>&1
echo "SCRIPT_RC=$?"
