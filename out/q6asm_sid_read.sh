#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6asm-dai.c
echo "=== q6asm-dai.c 1240-1340（probe/sid 初始化） ==="
sed -n '1240,1340p' $F
echo Q6ASM_SID_READ_DONE
