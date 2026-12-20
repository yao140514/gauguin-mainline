#!/bin/bash
C=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs
ls $C | grep -i wcd938
echo "=== wcd938x.c AIF/playback 相关 ==="
grep -n "AIF\|WCD AIF\|AIF1_PB\|AUDIO_IF" $C/wcd938x.c 2>/dev/null | head -20
echo "=== wcd938x routes 中含 RX1/AIF ==="
grep -n "RX1\|AIF" $C/wcd938x.c 2>/dev/null | grep -iE "route|dapm|\"" | head -30
echo "=== wcd937x dapm_widgets 中的 dai widget 命名 ==="
grep -n "SND_SOC_DAPM_AIF\|SND_SOC_DAPM_OUTPUT\|SND_SOC_DAPM_MIXER(" $C/wcd937x.c | head -30
echo WCD938X_AIF_COMPARE_DONE
