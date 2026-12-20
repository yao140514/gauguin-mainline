#!/bin/bash
# 重启后检查 modem_pr 是否被请求 + DMS 能力/online 是否变化
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== uptime/load ==="
uptime; cat /proc/loadavg
echo "=== tqftpserv 日志（本次启动，尾部）==="
journalctl -u tqftpserv -b --no-pager -n 30 2>&1 | tail -32
echo "=== dms-get-band-capabilities ==="
qmicli -p -d qrtr://0 --dms-get-band-capabilities 2>&1 | head -20
echo "=== dms-get-capabilities ==="
qmicli -p -d qrtr://0 --dms-get-capabilities 2>&1 | head -12
echo "=== dms-get-model ==="
qmicli -p -d qrtr://0 --dms-get-model 2>&1 | head -4
echo "=== dms-set-operating-mode=online ==="
qmicli -p -d qrtr://0 --dms-set-operating-mode=online 2>&1
echo "=== dms-get-operating-mode ==="
qmicli -p -d qrtr://0 --dms-get-operating-mode 2>&1
echo "=== mmcli 状态行 ==="
mmcli -m 0 2>&1 | grep -E "state|power|lock|own" | head -8
echo CHECK_EFFECT_DONE
' 2>&1
echo "SCRIPT_RC=$?"
