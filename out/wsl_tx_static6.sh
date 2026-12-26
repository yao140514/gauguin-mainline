#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== q6asm-dai.c 40-110 (rtd struct) ==="
sed -n '40,110p' $K/sound/soc/qcom/qdsp6/q6asm-dai.c
echo "=== q6asm-dai.c 485-500 pointer ==="
sed -n '480,500p' $K/sound/soc/qcom/qdsp6/q6asm-dai.c
echo "=== q6asm.c 640-770 event handler ==="
sed -n '640,770p' $K/sound/soc/qcom/qdsp6/q6asm.c
echo "=== done ==="
