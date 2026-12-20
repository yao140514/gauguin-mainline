#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6asm-dai.c
echo "=== trigger 300-380 ==="
sed -n '300,380p' $F
echo "=== 730-880 ==="
sed -n '730,880p' $F
echo Q6ASM_EIO_READ_DONE
