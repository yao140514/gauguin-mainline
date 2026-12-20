#!/bin/sh
echo "=== switch class ==="
ls /sys/class/switch/ 2>/dev/null
for s in /sys/class/switch/*/state /sys/class/switch/*/name; do
	[ -e "$s" ] && echo "$s: $(cat $s 2>/dev/null)"
done
echo "=== input headset ==="
cat /proc/bus/input/devices 2>/dev/null | grep -A6 -iE 'headset|jack'
echo "=== dmesg mbhc/headset ==="
dmesg | grep -iE 'mbhc|headset|jack|headphone|hph' | head -20
echo "=== codec ANA_HPH / 3008 during idle ==="
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
grep -E '^(3008|3009|300a|300e|3020|3021|3022|3023|3024|3025):' "$REG"
echo "=== DONE ==="
