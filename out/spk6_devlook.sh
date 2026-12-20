#!/bin/sh
echo "=== regmap 0-0040 head ==="
head -20 /sys/kernel/debug/regmap/0-0040/registers 2>&1
echo "=== regmap 0-0040 count ==="
wc -l /sys/kernel/debug/regmap/0-0040/registers 2>&1
echo "=== pinctrl dirs ==="
ls -d /sys/kernel/debug/pinctrl/* 2>&1
P=$(ls -d /sys/kernel/debug/pinctrl/*tlmm* 2>/dev/null | head -1)
echo "P=$P"
echo "=== pinmux 12/47/60/72/73/74 ==="
grep -E "pin (12|47|60|72|73|74) " "$P/pinmux-pins" 2>&1
echo "=== pinconf ==="
grep -E "pin (12|47|60|72|73|74) " "$P/pinconf-pins" 2>&1
echo "=== debugfs asoc ==="
ls /sys/kernel/debug/asoc/components/ 2>&1 | head -20
echo "=== done ==="
