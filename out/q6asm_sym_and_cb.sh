#!/bin/bash
echo "=== 设备 kallsyms 音频符号 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'grep -E "q6asm_|q6adm_|q6routing_|q6afe_dai" /proc/kallsyms | awk "{print \$3}" | sort -u | head -40'
echo "=== WSL q6asm-dai.c 160-215 ==="
sed -n '160,215p' /home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6asm-dai.c
echo "=== WSL q6asm-dai.c 540-620 ==="
sed -n '540,620p' /home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6asm-dai.c
echo Q6ASM_SYM_CB_DONE
