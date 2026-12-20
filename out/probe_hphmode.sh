#!/bin/sh
echo "=== RX HPH Mode 当前值 ==="
amixer -c 0 sget 'RX HPH Mode' 2>&1 | tail -6
echo
echo "=== dmesg 中 clsh / 相关错误 ==="
dmesg | grep -iE 'clsh|cannot be used|not applicable' | tail -20
echo
echo "=== dmesg 里 wcd937x 最近日志 ==="
dmesg | grep -i wcd937 | tail -15
echo
echo "=== 当前关键开关 ==="
for c in "HPHL Switch" "HPHR Switch" "CLSH PA Switch" "EAR_RDAC Switch" "RX_EAR Mode Switch" "RDAC3_MUX" "RX INT0 DEM MUX" "RX INT1 DEM MUX"; do
  printf "  %-22s = " "$c"
  amixer -c 0 sget "$c" 2>/dev/null | sed -n 's/^  \(Items\|Mono\|Front\|Stereo\)[^:]*: *//p' | head -1
done
