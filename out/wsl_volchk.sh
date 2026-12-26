#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6asm-dai.c
echo "=== matches ==="
grep -n "Digital PCM Volume\|digital_pcm\|PCM Volume" $F | head -20
echo "=== context ==="
grep -n -B8 -A42 "Digital PCM Volume" $F | head -100
echo "=== done ==="
