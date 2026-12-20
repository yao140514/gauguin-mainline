#!/bin/sh
echo "=== soundwire debugfs ==="
ls /sys/kernel/debug/soundwire/ 2>/dev/null
for d in /sys/kernel/debug/soundwire/master-*/; do
	echo "--- $d"
	ls "$d" 2>/dev/null
	ls "$d"/* 2>/dev/null | head -20
done
echo "=== regmap names ==="
ls /sys/kernel/debug/regmap/ 2>/dev/null | grep -i -E 'wcd|swr|macro|codec|3200|3210|3220|3230|3370' | head -30
echo "=== codec regmap full list ==="
ls /sys/kernel/debug/regmap/ 2>/dev/null | head -30
echo "=== mixer (HPH/CLSH/RX) ==="
amixer -c 0 scontrols 2>/dev/null | grep -i -E 'HPH|CLSH|RX|SWR|COMP' | head -60
echo "=== card0 pcm ==="
cat /proc/asound/card0/pcm0p/sub0/status 2>/dev/null | head -5
echo DONE
