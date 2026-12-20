#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== FP4 (sm7225) dts 文件 ==="
ls arch/arm64/boot/dts/qcom/ | grep -i fp4
F=$(ls arch/arm64/boot/dts/qcom/*fp4*.dts 2>/dev/null | head -1)
echo "F=$F"
grep -n "sound\|wcd937\|lpass\|swr\|q6asm\|audio" "$F" 2>/dev/null | head -30
echo "=== SID_MASK_DEFAULT ==="
grep -rn "SID_MASK_DEFAULT" sound/soc/qcom/qdsp6/
echo "=== q6asm_open_write 实现概要 ==="
grep -n "int q6asm_open_write\|int q6asm_open_read\|q6asm_open_write(" sound/soc/qcom/qdsp6/q6asm.c | head
L=$(grep -n "^int q6asm_open_write" sound/soc/qcom/qdsp6/q6asm.c | head -1 | cut -d: -f1)
sed -n "$((L)),$((L+60))p" sound/soc/qcom/qdsp6/q6asm.c
echo FP4_SID_CHECK_DONE
