#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== wcd937x.c 580-720 (hphr tail + hphl event?) ==="
sed -n '580,720p' $K/sound/soc/codecs/wcd937x.c
echo "=== wcd937x.c DAPM routes hph ==="
grep -n "WCD937X_HPHL\|\"HPHL\"\|HPHL_DAC\|hphl_dac\|HPHR_DAC" $K/sound/soc/codecs/wcd937x.c | head -30
echo WCD937X_EVENT_L_DONE
