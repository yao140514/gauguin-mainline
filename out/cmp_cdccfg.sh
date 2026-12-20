#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6afe.c
V=/home/yao14/gauguin/src/techpack/audio/include/dsp/apr_audio-v2.h
echo "############ mainline q6afe.c: cdc_dma 配置结构 ############"
grep -n "cdc_dma\|CDC_DMA" $L | head -40
echo
echo "############ mainline: struct afe_cdc_dma cfg 定义 ############"
grep -n "afe_cdc_dma" -B3 -A22 $L | head -60
echo
echo "############ vendor apr_audio-v2.h: cdc_dma cfg ############"
grep -n "cdc_dma" -B2 -A22 $V | head -80
