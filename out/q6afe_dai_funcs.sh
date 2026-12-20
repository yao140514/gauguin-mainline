#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6afe-dai.c
echo "=== q6afe-dai.c 函数与 ops ==="
grep -n "^static int\|snd_soc_dai_ops\|\.hw_params\|\.prepare\|\.trigger\|\.startup\|RXDMA\|RX_CODEC" $F | head -40
echo "=== dais 定义（搜索 RX_CODEC_DMA_RX_0 的 dai 结构） ==="
grep -n "RX_CODEC_DMA_RX_0\|CODEC_DMA_RX" $F | head -20
echo "=== 设备 kallsyms q6afe ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'grep -E " T | t " /proc/kallsyms | grep -iE "q6afe" | head -25'
echo Q6AFE_DAI_FUNCS_DONE
