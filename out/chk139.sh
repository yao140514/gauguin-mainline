#!/bin/sh
echo "=== SWR-FRAME ==="
dmesg | grep -E 'SWR-FRAME' | head -5
echo "=== soundwire devices ==="
ls /sys/bus/soundwire/devices/ 2>/dev/null
echo "=== swr master regs 0x101c (frame ctrl) ==="
M=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
grep -iE '0x10(1c|5c)|0x114[0-9a-f]' $M | head -10
echo "=== card ==="
ls /proc/asound/card0 2>/dev/null | head -5
amixer -c 0 scontrols 2>/dev/null | head -3
echo "=== wcd probe ==="
dmesg | grep -iE 'wcd9370|wcd937|codec' | head -10
echo DONE
