#!/bin/bash
echo "=== RX_MACRO / RX_CDC / RX INT controls ==="
amixer -c 0 controls 2>/dev/null | grep -iE "RX_MACRO|RX_CDC|RX INT|RX0|RX1|RX2|RX3|SWR|HPH|EAR" | head -80
echo
echo "=== values of key controls ==="
for c in "RX_MACRO RX0 MUX" "RX_MACRO RX1 MUX" "RX_MACRO RX2 MUX" "RX_CDC_DMA_RX_0 Channels" "RX_CDC_DMA_RX_1 Channels" "RX INT0_1 MIX1 INP0" "RX INT0 DEM MUX" "RX INT1_1 MIX1 INP0" "RX INT1 DEM MUX" "RX_EAR Mode"; do
  amixer -c 0 cget name="$c" 2>/dev/null | tr '\n' ' '; echo
done
echo
echo "=== DAPM all widgets (brief on/off) ==="
D="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
ls "$D" 2>/dev/null
for comp in "$D"/*/dapm; do
  echo "--- $comp"
  for f in "$comp"/*; do
    n=$(basename "$f")
    s=$(head -3 "$f" 2>/dev/null | tr '\n' ' ')
    echo "$n: $s"
  done
done | grep -iE "RX|EAR|RDAC|AIF|MACRO|SWR|IN1|HPH|CDC" | head -80
