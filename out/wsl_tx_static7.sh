#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== Q6EV print location ==="
grep -rn "Q6EV" $K/sound/soc/qcom/qdsp6/*.c $K/sound/soc/qcom/qdsp6/*.h | head -5
echo "=== io_mode / SYNC_IO ==="
grep -rn "io_mode\|ASM_SYNC_IO_MODE" $K/sound/soc/qcom/qdsp6/q6asm.c $K/sound/soc/qcom/qdsp6/q6asm.h $K/sound/soc/qcom/qdsp6/q6asm-dai.c | head -25
echo "=== q6asm-dai.c 1-205 head (event handler) ==="
sed -n '1,205p' $K/sound/soc/qcom/qdsp6/q6asm-dai.c | grep -n "static\|q6asm_\|event\|read\|READ" | head -40
echo "=== q6asm-dai.c 370-485 ==="
sed -n '370,485p' $K/sound/soc/qcom/qdsp6/q6asm-dai.c
echo "=== done ==="
