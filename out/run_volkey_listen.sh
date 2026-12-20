#!/bin/bash
cd /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
sed -i 's/\r$//' volkey_listen.py
scp -o ConnectTimeout=8 volkey_listen.py root@192.168.0.56:/root/volkey_listen.py
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
rm -f /root/volkey_test.log
nohup python3 /root/volkey_listen.py >/dev/null 2>&1 &
echo LISTEN_PID=$!
sleep 2
echo "--- modem 状态 ---"
mmcli -L 2>&1 | head -3
ip -br addr 2>/dev/null | grep -E "qmapmux|rmnet" || echo "no qmapmux yet"
systemctl is-active ModemManager
'
