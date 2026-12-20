#!/bin/sh
V=/home/yao14/gauguin/src/techpack/audio/asoc/codecs/wcd937x/wcd937x.c
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "############ vendor enable_rx1 ############"
sed -n '1140,1255p' $V
echo
echo "############ mainline 有没有 enable_rx1 / enable_clsh ############"
grep -n "enable_rx\|enable_clsh\|RX1\b.*SND_SOC_DAPM\|SNK_RX\|IN1_HPHL" $M | head -40
