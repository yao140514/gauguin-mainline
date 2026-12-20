#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== G_MESSAGES_DEBUG=libssc 调试 proximity ==="
timeout 20 env G_MESSAGES_DEBUG=libssc ssccli -v --sensor proximity --timeout 6 2>&1 | grep -v "Qmi-DEBUG" | grep -vE "RAW:|length =|data   =|QMUX:|flags|service|client|transaction|message|TLV|type |value|translated|<<<" | head -40
echo "=== libssc 版本字符串/可用传感器? ==="
echo "=== sensorspd 日志 ==="
journalctl -u hexagonrpcd-adsp-sensorspd --since "-2min" --no-pager | tail -10
echo "=== 设备名/型号 ==="
cat /proc/device-tree/model; echo
echo SSC_PROX_DBG_DONE
'
echo RC=$?
