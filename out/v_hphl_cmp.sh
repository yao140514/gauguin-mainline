#!/bin/bash
V=/home/yao14/gauguin/los24/techpack/audio/asoc/codecs/wcd937x/wcd937x.c
K=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "=== vendor function names ==="
grep -nE "^static int wcd937x_codec_.*(hph|dac|pa)" $V | head -20
echo "=== vendor hphl_dac_event ==="
awk '/static int wcd937x_codec_hphl_dac_event/{f=1} f{print NR": "$0} f&&/^}/{exit}' $V | head -120
echo "=== vendor hphl_pa event ==="
awk '/static int wcd937x_codec_enable_hphl_pa/{f=1} f{print NR": "$0} f&&/^}/{exit}' $V | head -120
echo V_HPHL_CMP_DONE
