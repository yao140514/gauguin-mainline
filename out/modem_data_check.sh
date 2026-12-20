#!/bin/bash
sleep 6
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== mmcli -L ==="
mmcli -L 2>&1
echo "=== mmcli -m 0 概要 ==="
mmcli -m 0 2>&1 | grep -E "state|power|Manufacturer|model|revision|equipment|own|operator|registr|signal|access|Bearers|profile|APN" | head -30
echo "=== 网络接口 ==="
ls /sys/class/net/ | tr "\n" " "; echo
ip -br addr 2>/dev/null | head -14
echo "=== 路由 ==="
ip route 2>/dev/null | head -10
echo "=== MM 最近日志 ==="
journalctl -u ModemManager --no-pager -n 15 2>&1 | tail -17
echo "=== 外网测试 ==="
which ping curl wget python3 2>/dev/null | tr "\n" " "; echo
python3 -c "import socket; s=socket.create_connection((\"223.5.5.5\",53),6); print(\"TCP_OK 223.5.5.5:53\")" 2>&1
python3 -c "import socket; s=socket.create_connection((\"www.baidu.com\",80),6); print(\"HTTP_OK baidu\")" 2>&1
echo DATA_CHECK_DONE
' 2>&1
echo "SCRIPT_RC=$?"
