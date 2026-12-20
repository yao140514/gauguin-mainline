#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== --help-sms ==="
mmcli --help-sms 2>&1 | head -25
echo "=== qrtr 含 ims/voice 的服务 ==="
qrtr-lookup 2>/dev/null | grep -iE "ims|voice"
echo "=== 当前 SMSC / SMS 列表 ==="
mmcli -m 0 --messaging-list-sms 2>&1 | head -8
echo SMS_IMS_DONE
' 2>&1
echo "SCRIPT_RC=$?"
echo "=== voice.json 中 Domain Preference 消息 ==="
grep -n -iE "domain|preference" /home/yao14/gauguin/mm-src/qmi-service-voice.json | head -20
grep -n -iE "domain|preference" /home/yao14/gauguin/mm-src/qmi-service-voice.json | head -20