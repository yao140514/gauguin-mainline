#!/bin/bash
# 设备意外重启后检查状态
sleep 8
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'uptime; cat /proc/loadavg; cat /sys/class/remoteproc/remoteproc1/state; qrtr-lookup 2>/dev/null | wc -l; mmcli -L 2>&1 | head -3; qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1; ip -br link | grep -E "wlan0|rmnet"' 2>&1
echo "RC=$?"
