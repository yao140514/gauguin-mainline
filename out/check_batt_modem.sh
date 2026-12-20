#!/bin/sh
# 读 PM7250B ADC（vbat_sns）并查 modem 状态
for d in /sys/bus/iio/devices/iio:device*; do
	[ -f "$d/name" ] || continue
	n=$(cat "$d/name")
	case "$n" in
	*pmic@2*)
		echo "DEV=$d name=$n"
		for f in "$d"/in_voltage*_raw; do
			[ -f "$f" ] || continue
			b=$(basename "$f")
			lbl="${f%_raw}_label"
			lab=""
			[ -f "$lbl" ] && lab=$(cat "$lbl")
			sc="${f%_raw}_scale"
			s=""
			[ -f "$sc" ] && s=$(cat "$sc")
			echo "  $b=$(cat "$f") label=${lab:-none} scale=${s:-none}"
		done
		;;
	esac
done

echo "=== ModemManager ==="
mmcli -L 2>&1 | head -5
echo "=== rmnet ==="
ip -br addr show rmnet_ipa0 2>&1
