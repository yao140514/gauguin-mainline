#!/bin/bash
C=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs
echo "=== wcd938x_codec_enable_rxclk 实现 ==="
L=$(grep -n "^static int wcd938x_codec_enable_rxclk" $C/wcd938x.c | head -1 | cut -d: -f1)
sed -n "$((L)),$((L+30))p" $C/wcd938x.c
echo "=== wcd937x 中 rxclk 相关 ==="
grep -n -i "rxclk\|rx_mclk\|rx_clk" $C/wcd937x.c $C/wcd937x.h | head
echo "=== wcd937x 中 enable_* 函数列表 ==="
grep -n "^static int wcd937x_codec_enable\|^static int wcd937x_enable\|wcd937x_codec_enable_" $C/wcd937x.c | head -20
echo "=== wcd938x 中 SND_SOC_DAPM_AIF ==="
grep -n "SND_SOC_DAPM_AIF" $C/wcd938x.c | head
echo RXCLK_IMPL_READ_DONE
