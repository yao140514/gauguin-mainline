#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7
echo "############ soc-core 中 channel_map 相关调用 ############"
grep -rn "set_channel_map\|get_channel_map\|ch_maps" $L/sound/soc/soc-core.c $L/sound/soc/soc-pcm.c $L/sound/soc/soc-dapm.c | head -30
echo
echo "############ q6dma_set_channel_map 的调用链（机器驱动/框架） ############"
grep -rn "set_channel_map" $L/sound/soc/qcom/ | head -20
