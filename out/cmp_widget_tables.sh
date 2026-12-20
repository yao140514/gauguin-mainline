#!/bin/sh
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "############ 两个 widget 数组的边界 ############"
grep -n "wcd937x_dapm_widgets\|wcd9375_dapm_widgets\|wcd937x_snd_controls\|wcd9375_snd_controls\|wcd937x_audio_routes\|wcd9375_audio_routes\|wcd937x_route\|wcd9375_route" $M | head -30
echo
echo "############ wcd9375_dapm_widgets 全文 ############"
sed -n '/static const struct snd_soc_dapm_widget wcd9375_dapm_widgets\[\]/,/^};/p' $M
