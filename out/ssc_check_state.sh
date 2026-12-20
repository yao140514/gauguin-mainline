#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 现在时间 ==="; date +%T
echo "=== 服务状态 ==="
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd
ps -ef | grep hexagonrpcd | grep -v grep
echo "=== 最近 3 分钟 sensorspd 日志（计数） ==="
journalctl -u hexagonrpcd-adsp-sensorspd --since "-3min" --no-pager | tail -30
echo "=== 最近 3 分钟 rootpd 日志 ==="
journalctl -u hexagonrpcd-adsp-rootpd --since "-3min" --no-pager | tail -15
echo "=== dmesg 最近 crash ==="
dmesg | grep -E "sensor_process.*crash|USER-PD DOG" | tail -6
echo "=== 当前 uptime ==="; uptime
echo STATE_DONE
'
echo RC=$?
