#!/bin/sh
# 读取电池电压（PM7250B VBAT_SNS）并估算电量
# 依赖 patch_battery_dts.py 启用 pm7250b adc

D=""
for d in /sys/bus/iio/devices/iio:device*; do
	[ -f "$d/name" ] || continue
	echo "IIO: $(cat "$d/name")"
	ls "$d" | grep -E "^in_voltage.*raw$" | while read -r f; do
		echo "  $f = $(cat "$d/$f")"
	done
done

echo "--- 按 label 找 vbat_sns ---"
for d in /sys/bus/iio/devices/iio:device*; do
	[ -f "$d/name" ] || continue
	for l in "$d"/in_voltage*_label; do
		[ -f "$l" ] || continue
		if grep -q vbat "$l" 2>/dev/null; then
			raw="${l%_label}_raw"
			scale="${l%_label}_scale"
			echo "channel=$(cat "$l") raw=$(cat "$raw" 2>/dev/null) scale=$(cat "$scale" 2>/dev/null)"
		fi
	done
done
