#!/bin/sh
P=/sys/kernel/debug/pinctrl/f100000.pinctrl
echo "=== pinmux 12/47/60/72/73/74 ==="
grep -E "pin (12|47|60|72|73|74) " "$P/pinmux-pins" 2>&1
echo "=== pinconf ==="
grep -E "pin (12|47|60|72|73|74) " "$P/pinconf-pins" 2>&1
echo "=== done ==="
