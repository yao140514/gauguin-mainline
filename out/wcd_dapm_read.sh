#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "=== widgets 2240-2320 ==="
sed -n '2240,2300p' $F
echo "=== routes 2360-2460 ==="
sed -n '2360,2460p' $F
echo "=== vendor: earpiece path ==="
grep -n "earpiece" /tmp/mixer_paths_gauguin.xml | head -20
echo WCD_DAPM_READ_DONE
