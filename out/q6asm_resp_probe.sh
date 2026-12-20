#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6
echo "=== ASM_CMDRSP_SHARED_MEM_MAP_REGIONS 处理 ==="
grep -n "ASM_CMDRSP_SHARED_MEM_MAP_REGIONS\|result.status" $D/q6asm.c | head -20
L=$(grep -n "case ASM_CMDRSP_SHARED_MEM_MAP_REGIONS" $D/q6asm.c | head -1 | cut -d: -f1)
echo "L=$L"
sed -n "$((L-10)),$((L+30))p" $D/q6asm.c
echo "=== ASM 错误码定义 ==="
grep -rn "ASM_ERR\|ASM_SUCCESS\|AVS_ERR\|ASM_FATAL" $D/*.h $D/*.c 2>/dev/null | head -20
echo "=== 响应解析函数 ==="
grep -n "asm_callback\|q6asm_callback\|case APR" $D/q6asm.c | head -15
echo Q6ASM_RESP_PROBE_DONE
