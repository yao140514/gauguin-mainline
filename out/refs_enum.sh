#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== wcd-clsh-v2.h 25-60 ==="
sed -n '25,60p' $K/sound/soc/codecs/wcd-clsh-v2.h
echo "=== mainline wcd937x.c 1385-1420 ==="
sed -n '1385,1420p' $K/sound/soc/codecs/wcd937x.c
echo "=== vendor wcd937x.c path ==="
ls /home/yao14/gauguin/los24/techpack/audio/asoc/codecs/wcd937x.c 2>/dev/null || find /home/yao14/gauguin/los24 -name "wcd937x.c" 2>/dev/null | head -5
V=/home/yao14/gauguin/los24/techpack/audio/asoc/codecs/wcd937x.c
if [ -f "$V" ]; then
  echo "=== vendor rx_hph_mode_mux_text ==="
  grep -n "rx_hph_mode_mux_text" -A 12 $V | head -40
  echo "=== vendor rx_hph_mode_put ==="
  grep -n "rx_hph_mode_put" -A 40 $V | head -60
fi
echo "=== vendor wcd-clsh-v2.h enum ==="
find /home/yao14/gauguin/los24 -name "wcd-clsh-v2.h" 2>/dev/null | head -3
VC=$(find /home/yao14/gauguin/los24 -name "wcd-clsh-v2.h" 2>/dev/null | head -1)
if [ -n "$VC" ]; then grep -n "CLS_H_NORMAL" -B3 -A14 "$VC" | head -30; fi
echo REFS_ENUM_DONE
