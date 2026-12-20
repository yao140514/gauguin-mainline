#!/bin/sh
# 探查电池 ADC 与 iio 设备（只读，不做修改）
echo "=== iio devices ==="
for d in /sys/bus/iio/devices/iio:device*; do
	[ -d "$d" ] || continue
	echo "--- $d name=$(cat "$d/name" 2>/dev/null)"
	ls "$d" 2>/dev/null | grep -E 'in_voltage|in_temp' | head -12
done
echo "=== adc5 dmesg ==="
dmesg | grep -iE 'spmi-adc|adc5|vbat' | tail -10
echo "=== power_supply ==="
ls /sys/class/power_supply/ 2>/dev/null
echo "=== boot sha ==="
sha256sum /dev/disk/by-partlabel/boot 2>/dev/null || echo "no partlabel boot"
echo "=== uptime ==="
uptime
