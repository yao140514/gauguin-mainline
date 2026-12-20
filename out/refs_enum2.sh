#!/bin/bash
V=/home/yao14/gauguin/los24/techpack/audio/asoc/codecs/wcd937x/wcd937x.c
echo "=== vendor rx_hph_mode_mux_text ==="
grep -n "rx_hph_mode_mux_text" -A 10 $V | head -30
echo "=== vendor rx_hph_mode_put ==="
grep -n "wcd937x_rx_hph_mode_put" -A 35 $V | head -50
echo "=== find vendor clsh header ==="
find /home/yao14/gauguin/los24 -iname "*clsh*" 2>/dev/null | head -10
echo "=== vendor enum wcd_clsh_mode ==="
for f in $(find /home/yao14/gauguin/los24 -iname "wcd-clsh-v2.h" 2>/dev/null | head -2); do echo "--- $f"; grep -n "enum wcd_clsh_mode" -A 16 $f; done
echo "=== mainline build script head ==="
sed -n '1,60p' /home/yao14/gauguin/scripts/build-gauguin.sh 2>/dev/null | head -80
echo "=== mainline build script tail ==="
sed -n '60,200p' /home/yao14/gauguin/scripts/build-gauguin.sh 2>/dev/null | tail -80
echo REFS_ENUM2_DONE
