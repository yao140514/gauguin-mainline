#!/bin/sh
# ADSP 崩溃诊断（只读）
echo "=== crash counters ==="
for r in /sys/kernel/debug/remoteproc/remoteproc*; do
	echo "$r: $(cat $r/name 2>/dev/null)"
	cat $r/crash 2>/dev/null
done
echo "=== remoteproc dmesg ==="
dmesg | grep -iE 'remoteproc|adsp|q6v5' | tail -25
echo "=== rmtfs ==="
dmesg | grep -iE 'rmtfs|rproc|qcom_rproc' | tail -10
echo "=== uptime ==="
uptime
