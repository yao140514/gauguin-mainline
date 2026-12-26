#!/bin/sh
echo "=== lpass tlmm mi2s pins 60/72/73/74 ==="
cat /sys/kernel/debug/pinctrl/33c0000.pinctrl/pinmux-pins 2>/dev/null | grep -E "pin (60|72|73|74) "
echo "=== lpass tlmm pinmux head ==="
cat /sys/kernel/debug/pinctrl/33c0000.pinctrl/pinmux-pins 2>/dev/null | sed -n '1,14p'
echo "=== cs35l41 regmap ==="
ls /sys/kernel/debug/regmap/0-0040/ 2>/dev/null
cat /sys/kernel/debug/regmap/0-0040/registers 2>/dev/null | head -70
echo DIAG4_DONE
