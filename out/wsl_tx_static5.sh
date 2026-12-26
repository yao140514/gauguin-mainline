#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
F=$K/sound/soc/qcom/qdsp6/q6asm-dai.c
echo "=== snd_pcm_stop / xrun in q6asm-dai ==="
grep -n "snd_pcm_stop\|xrun\|SNDRV_PCM_STATE\|atomic\|ack" $F | head -30
echo "=== component_driver ops ==="
grep -n -B2 -A25 "static const struct snd_soc_component_driver" $F | head -45
echo "=== hw_params capture region ==="
sed -n '499,612p' $F
echo "=== READ_DONE/event ids in q6asm.c ==="
grep -n "DATA_READ_DONE\|DATA_WRITE_DONE\|0x100a\|0x100A\|0x1009" $K/sound/soc/qcom/qdsp6/q6asm.c $K/sound/soc/qcom/qdsp6/q6asm.h | head -12
echo "=== done ==="
