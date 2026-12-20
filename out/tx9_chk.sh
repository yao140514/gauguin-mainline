#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== lpass tlmm pins ==="
cat /sys/kernel/debug/pinctrl/33c0000.pinctrl/pinmux-pins 2>/dev/null | grep -E "pin [01] " 
echo "=== soundwire debugfs ==="
ls /sys/kernel/debug/soundwire/ 2>/dev/null
find /sys/kernel/debug/soundwire -maxdepth 3 -type f 2>/dev/null | head -20
echo "=== txmacro dapm list ==="
ls "$CARD/3220000.txmacro/dapm/" 2>/dev/null | tr '\n' ' ' | head -c 800; echo
echo "=== swr2 dapm ==="
ls "$CARD/3230000.soundwire/dapm/" 2>/dev/null | head -20
echo "=== txmacro node pinctrl check ==="
grep -n "txmacro\|tx_swr\|tx-swr" /proc/device-tree/soc@0/3220000.codec/../ 2>/dev/null | head -3
echo TX9_DONE
