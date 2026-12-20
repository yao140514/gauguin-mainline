#!/bin/sh
# 对比历次启动的 ADSP crash 情况（只读）
echo "=== boots ==="
journalctl --list-boots 2>&1 | tail -10
echo "=== crash by boot ==="
for b in 0 -1 -2 -3 -4 -5; do
	cnt=$(journalctl -k -b $b --no-pager 2>/dev/null | grep -c 'crash detected in adsp')
	echo "boot $b: adsp_crash=$cnt"
done
echo "=== kernel version by boot ==="
for b in 0 -1 -2 -3; do
	v=$(journalctl -k -b $b --no-pager 2>/dev/null | grep -m1 'Linux version' | sed 's/.*#/#/;s/ SMP.*//')
	echo "boot $b: $v"
done
echo "=== current boot full adsp/crash ==="
journalctl -k -b 0 --no-pager | grep -iE 'adsp|sensor_process|crash' | head -30
