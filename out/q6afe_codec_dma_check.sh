#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6
echo "=== q6afe-dai.c codec dma 支持 ==="
grep -n "CODEC_DMA\|codec_dma" $D/q6afe-dai.c | head -30
echo "=== q6asm hardware params 定义 ==="
sed -n '100,132p' $D/q6asm-dai.c
echo "=== __q6asm_run 实现 ==="
L=$(grep -n "static int __q6asm_run" $D/q6asm.c | head -1 | cut -d: -f1)
sed -n "$((L)),$((L+60))p" $D/q6asm.c
echo Q6AFE_CODEC_DMA_CHECK_DONE
