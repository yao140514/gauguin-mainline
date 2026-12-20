#!/bin/bash
# 短信测试第一步：查看 messaging 选项并创建短信（发给自己号码）
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== --help-messaging ==="
mmcli --help-messaging 2>&1 | head -25
echo "=== create sms ==="
mmcli -m 0 --messaging-create-sms="text=Hello from gauguin mainline,number=+8619918863505" 2>&1
echo "=== list sms ==="
mmcli -m 0 --messaging-list-sms 2>&1 | head -10
echo SMS_CREATE_DONE
' 2>&1
echo "SCRIPT_RC=$?"
