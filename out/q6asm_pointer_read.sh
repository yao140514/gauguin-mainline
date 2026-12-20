#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6
echo "=== q6asm-dai.c 475-560 ==="
sed -n '475,560p' $D/q6asm-dai.c
echo "=== q6asm.c write_done / pointer ==="
grep -n "write_done\|WRITE_DONE\|get_hw_pointer\|hw_ptr\|ack\|write_async" $D/q6asm.c | head -30
echo "=== q6asm.c q6asm_write_done 函数 ==="
L=$(grep -n "void q6asm_write_done\|q6asm_write_done(struct" $D/q6asm.c | head -1 | cut -d: -f1)
echo "L=$L"
[ -n "$L" ] && sed -n "$((L-10)),$((L+30))p" $D/q6asm.c
echo Q6ASM_POINTER_READ_DONE
