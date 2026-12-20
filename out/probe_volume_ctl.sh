#!/bin/sh
echo "=== RX_RX0 Digital Volume 控件 ==="
amixer -c 0 cget name='RX_RX0 Digital Volume' 2>&1 | head -10
echo "--- try set 84 ---"
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 2>&1 | tail -2
amixer -c 0 cget name='RX_RX0 Digital Volume' 2>&1 | head -10
echo "--- reg 0x414 now ---"
grep -E "^414:" /sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers
echo
echo "=== EAR_PA Volume 控件 ==="
amixer -c 0 cget name='EAR_PA Volume' 2>&1 | head -12
echo
echo "=== HPHL Volume ==="
amixer -c 0 cget name='HPHL Volume' 2>&1 | head -8
echo
echo "=== RX HPH Mode ==="
amixer -c 0 cget name='RX HPH Mode' 2>&1 | head -8
echo
echo "=== CLSH PA Switch ==="
amixer -c 0 cget name='CLSH PA Switch' 2>&1 | head -6
