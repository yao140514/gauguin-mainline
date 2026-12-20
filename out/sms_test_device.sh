#!/bin/sh
# 设备端：创建测试短信并列出
echo "=== create ==="
mmcli -m 0 --messaging-create-sms="text='Hello gauguin mainline',number=+8619918863505" 2>&1
echo "=== list ==="
mmcli -m 0 --messaging-list-sms 2>&1
echo SMS_DEVICE_DONE
