#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
F=sound/soc/qcom/qdsp6/q6asm-dai.c
echo "=== q6asm-dai.c dma 分配 ==="
grep -n "dma_alloc\|dma_map\|snd_dma\|dma_addr\|phys\|q6asm_map_memory_regions\|Memory_map\|alloc" $F | head -30
echo "=== prepare/hw_params 相关 ==="
L=$(grep -n "q6asm_map_memory_regions" $F | head -1 | cut -d: -f1)
echo "first use at $L"
sed -n "$((L-40)),$((L+25))p" $F
echo "=== __q6asm_memory_map_regions 报文 ==="
F2=sound/soc/qcom/qdsp6/q6asm.c
L2=$(grep -n "__q6asm_memory_map_regions" $F2 | head -1 | cut -d: -f1)
sed -n "$((L2)),$((L2+70))p" $F2
echo Q6ASM_DAI_READ_DONE
