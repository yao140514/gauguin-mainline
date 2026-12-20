#!/bin/sh
# ADSP sensor PD 崩溃相关诊断（只读）
echo "=== pd-mapper ==="
systemctl status pd-mapper 2>&1 | head -6
journalctl -u pd-mapper --no-pager -n 10 2>&1 | tail -10
echo "=== qcom_pd_mapper dmesg ==="
dmesg | grep -iE 'pd_mapper|pd-mapper|qcom_pd' | head -15
echo "=== sensor_process in firmware list ==="
ls /lib/firmware/qcom/ | head -30
echo "=== adsp pd names in DTS ==="
grep -rn 'protection-domain' /proc/device-tree/ 2>/dev/null | head -5
echo "=== remoteproc0 recovery ==="
cat /sys/kernel/debug/remoteproc/remoteproc0/recovery 2>/dev/null
echo "=== coredump ==="
ls -la /sys/kernel/debug/remoteproc/remoteproc0/coredump* 2>/dev/null
