#!/bin/bash
# 播放中抓取: rxmacro DAPM / swr master 寄存器 / codec 寄存器
M=/sys/kernel/debug/soundwire/master-2-0
echo "=== regmap list ==="
ls /sys/kernel/debug/regmap/ 2>/dev/null
echo
echo "=== rxmacro DAPM (3200000.rxmacro) ==="
D="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G/3200000.rxmacro/dapm"
ls "$D" 2>/dev/null | head -5
for n in "RX AIF1 PB" "RX_MACRO RX0 MUX" "RX_RX0" "RX INT0_1 MIX1 INP0" "RX INT0_1 MIX1" "RX INT0 DEM MUX" "RX INT0_1 INTERP" "RX_MCLK"; do
  f="$D/$n"; [ -e "$f" ] && echo "$n => $(head -2 "$f" | tr '\n' ' ')"
done
echo
echo "=== swr master qualcomm-registers ==="
cat "$M/qualcomm-sdw/qualcomm-registers" 2>/dev/null | head -60
echo
echo "=== swr slave registers (wcd937x rx) ==="
head -40 "$M/sdw:2:0:0217:010a:00:4/registers" 2>/dev/null
echo
echo "=== afi/rx macro clock status ==="
cat /sys/kernel/debug/clk/clk_summary 2>/dev/null | grep -iE "rx_mclk|rx_core|mclk" | head -10
