#!/bin/sh
echo "=== 所有含 TX 的控件 ==="
amixer -c 0 scontrols 2>/dev/null | grep -iE "'TX|TX " | sed 's/^/  /'
echo
echo "=== 当前 RX 关键控件值 ==="
for c in "RX_EAR Mode Switch" "EAR_RDAC Switch" "RDAC3_MUX" "CLSH PA Switch" "HPHL Switch" "HPHR Switch" "HPHL_RDAC Switch" "HPHR_RDAC Switch" "RX HPH Mode" "RX INT0 DEM MUX" "RX INT1 DEM MUX"; do
  printf "  %-22s => " "$c"
  amixer -c 0 sget "$c" 2>/dev/null | sed -n 's/^  \(Items\|Mono\|Front\)[^:]*: *//p' | head -1
done
echo
echo "=== soundwire debugfs ==="
ls -1 /sys/kernel/debug/soundwire/ 2>/dev/null | head
echo
echo "=== 音频 dmesg 尾部 ==="
dmesg | grep -iE "wcd937|swr|soundwire|q6asm|q6afe|q6adm" | tail -12
