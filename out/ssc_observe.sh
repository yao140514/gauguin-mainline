#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
sleep 45
echo "=== 现在 $(date +%T) uptime: $(uptime) ==="
echo "crash 总数: $(dmesg | grep -cE "sensor_process.*crash")"
dmesg | grep -E "sensor_process.*crash|USER-PD|SNS_REG" | tail -4
echo "=== sensorspd 日志摘要（最近 2 分钟） ==="
journalctl -u hexagonrpcd-adsp-sensorspd --since "-2min" --no-pager | sed "s/.*hexagonrpcd\[[0-9]*\]: //" | sort | uniq -c | sort -rn | head -15
echo "=== rootpd 日志摘要 ==="
journalctl -u hexagonrpcd-adsp-rootpd --since "-2min" --no-pager | tail -6
echo "=== 服务状态 ==="
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd
echo "=== qrtr node5 ==="
qrtr-lookup 2>/dev/null | awk "\$4==5" | head -20
echo OBSERVE_DONE
'
echo RC=$?
