#!/bin/sh
# 检查 rmtfs 服务日志与 ADSP sensor PD 状态（只读）
echo "=== rmtfs service ==="
systemctl show rmtfs -p ActiveEnterTimestamp -p ExecMainStatus -p Restart 2>&1
journalctl -u rmtfs --no-pager -n 20 2>&1 | tail -20
echo "=== rmtfs ps ==="
ps aux 2>/dev/null | head -30
echo "=== rmtfs debugfs? ==="
ls /sys/kernel/debug/qcom_rproc/ 2>/dev/null
echo "=== glink/rpmsg ==="
ls /sys/class/rpmsg/ 2>/dev/null
dmesg | grep -iE 'glink|smem|q6v5|sysmon' | head -25
