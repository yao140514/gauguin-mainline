#!/bin/bash
# modem online 后检查 MM 状态、网络注册、接口
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== mmcli -L ==="
mmcli -L 2>&1
echo "=== mmcli -m 0（前 60 行）==="
mmcli -m 0 2>&1 | head -60
echo "=== MM 日志尾部 ==="
journalctl -u ModemManager --no-pager -n 15 2>&1 | tail -18
echo "=== 网络注册状态 ==="
qmicli -p -d qrtr://0 --nas-get-serving-system 2>&1 | head -25
echo "=== 接口 ==="
ip -br link | grep -E "rmnet|wwan|wlan"
echo ONLINE_CHECK_DONE
' 2>&1
echo "SCRIPT_RC=$?"
