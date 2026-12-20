#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6
echo "=== q6asm.c 600-650 ==="
sed -n '600,650p' $D/q6asm.c
echo "=== q6asm.c 740-800 ==="
sed -n '740,800p' $D/q6asm.c
echo "=== apr 状态码定义 ==="
grep -rn "APR_ERR\|APR_STATUS\|apr_error" $D/apr.h $D/*.h 2>/dev/null | head -20
echo "=== session 分配 ==="
grep -n "session =" $D/q6asm.c | head -10
echo Q6ASM_RESP_READ2_DONE
