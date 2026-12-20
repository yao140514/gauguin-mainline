#!/bin/sh
# 验证电池 power_supply（只读）
echo "=== boot sha ==="
sha256sum /dev/disk/by-partlabel/boot 2>/dev/null
echo "=== power_supply ==="
ls /sys/class/power_supply/ 2>/dev/null
for f in /sys/class/power_supply/battery/*; do
	[ -f "$f" ] || continue
	echo "$(basename $f)=$(cat $f 2>/dev/null)"
done
echo "=== iiO ==="
for d in /sys/bus/iio/devices/iio:device*; do
	[ -d "$d" ] || continue
	echo "$d name=$(cat $d/name 2>/dev/null)"
	ls $d | grep vbat
done
echo "=== dmesg batt ==="
dmesg | grep -iE 'gauguin-battery|gauguin_batt|spmi-adc5' | tail -10
