#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6
echo "=== q6asm.c 650-745 ==="
sed -n '650,745p' $D/q6asm.c
echo "=== q6asm-dai.c 回调/write_done ==="
grep -n "WRITE_DONE\|callback\|client_event\|ack" $D/q6asm-dai.c | head -25
echo "=== q6asm-dai.c q6asm_dai_callback 片段 ==="
L=$(grep -n "q6asm_dai_callback\|static void.*callback" $D/q6asm-dai.c | head -1 | cut -d: -f1)
echo "L=$L"
sed -n "$((L-5)),$((L+60))p" $D/q6asm-dai.c
echo Q6ASM_CB_READ_DONE
