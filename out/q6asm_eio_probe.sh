#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6
echo "=== q6asm-dai.c/q6asm.c 中 EIO 来源 ==="
grep -n "EIO" $D/q6asm-dai.c $D/q6asm.c | head
echo "=== q6asm-dai.c 中 trigger / copy / pointer ==="
grep -n "trigger\|copy\|pointer\|q6asm_write\|q6asm_run" $D/q6asm-dai.c | head -30
echo "=== q6asm_run 错误路径 ==="
L=$(grep -n "^int q6asm_run(" $D/q6asm.c | head -1 | cut -d: -f1)
sed -n "$((L)),$((L+45))p" $D/q6asm.c
echo "=== q6asm_write 实现 ==="
L2=$(grep -n "^int q6asm_write(" $D/q6asm.c | head -1 | cut -d: -f1)
sed -n "$((L2)),$((L2+50))p" $D/q6asm.c
echo Q6ASM_EIO_PROBE_DONE
