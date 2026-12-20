#!/bin/sh
V=/home/yao14/gauguin/src/techpack/audio
echo "############ vendor msm-dai-q6-v2.c: data_format / PACKED_16B ############"
grep -n "PACKED_16B\|UNPACKED\|cdc_dma_format\|data_format" $V/asoc/msm-dai-q6-v2.c | head -30
echo
echo "############ 上下文 ############"
grep -n "cdc_dma_format" -B6 -A12 $V/asoc/msm-dai-q6-v2.c | head -60
echo
echo "############ vendor AFE 里 CDC DMA 配置 (afe_cdc_dma_cfg / data_format) ############"
grep -rn "data_format" $V/afe/afe* 2>/dev/null | head -20
grep -rn "cdc_dma" $V/afe/*.c 2>/dev/null | grep -i "cfg\|format" | head -20
