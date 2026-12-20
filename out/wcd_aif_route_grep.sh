#!/bin/bash
C=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs
echo "=== wcd937x 中 AIF/Playback 相关行 ==="
grep -n "AIF\|Playback\|Capture" $C/wcd937x.c | head -30
echo "=== wcd937x-sdw.c 中 AIF/Playback/DAPM ==="
grep -n "AIF\|Playback\|Capture\|dapm" $C/wcd937x-sdw.c | head -30
echo "=== wcd937x_component_drv 定义 ==="
grep -n -A25 "wcd937x_component_drv\|static const struct snd_soc_component_driver" $C/wcd937x.c | head -40
echo WCD_AIF_ROUTE_GREP_DONE
