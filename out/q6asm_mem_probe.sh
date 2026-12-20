#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== q6asm.c Memory_map_regions 上下文 ==="
grep -n "Memory_map_regions\|map_memory\|asm_mmap\|dma_alloc\|Memory_map" sound/soc/qcom/qdsp6/q6asm.c | head -20
F=sound/soc/qcom/qdsp6/q6asm.c
L=$(grep -n "Memory_map_regions failed" $F | head -1 | cut -d: -f1)
sed -n "$((L-60)),$((L+10))p" $F
echo "=== sm6350.dtsi q6asm 节点 ==="
sed -n '1415,1475p' arch/arm64/boot/dts/qcom/sm6350.dtsi
echo "=== sm8250.dtsi 中 q6asm/q6asmdai 节点 ==="
grep -n "q6asm\|q6asm-dais" arch/arm64/boot/dts/qcom/sm8250.dtsi | head
L2=$(grep -n "q6asm: service" arch/arm64/boot/dts/qcom/sm8250.dtsi | head -1 | cut -d: -f1)
sed -n "${L2},$((L2+25))p" arch/arm64/boot/dts/qcom/sm8250.dtsi
echo Q6ASM_MEM_PROBE_DONE
