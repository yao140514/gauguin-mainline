#!/bin/sh
echo "=== lpass tlmm mi2s pins ==="
cat /sys/kernel/debug/pinctrl/33c0000.pinctrl/pinmux-pins 2>/dev/null | grep -E "pin (60|72|73|74) "
echo "=== amixer controls (cs35/amp/boost/vol) ==="
amixer -c 0 scontrols 2>/dev/null | grep -iE "cs35|amp|boost|volume|spk|pcal|dac" | head -24
echo "=== amixer contents vol/boost ==="
amixer -c 0 contents 2>/dev/null | grep -iE -A2 "Digital Volume|Analog Volume|Boost|Volume" | head -40
echo "=== regmap dirs ==="
ls /sys/kernel/debug/regmap 2>/dev/null | grep -iE "0040|cs35|i2c" | head
echo "=== i2c names ==="
for d in /sys/bus/i2c/devices/0-0040 /sys/bus/i2c/devices/0-0041; do echo "$d -> $(cat $d/name 2>/dev/null)"; done
echo DIAG3_DONE
