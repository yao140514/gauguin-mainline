#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6asm-dai.c
echo "=== q6asm_dai_prepare 200-320 ==="
sed -n '200,320p' $F
echo Q6ASM_PREPARE_READ_DONE
