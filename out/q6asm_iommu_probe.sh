#!/bin/bash
echo "=== 设备 dmesg iommu/q6asm/apr ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'dmesg | grep -iE "iommu|smmu|q6asm|q6adm|q6afe|apr" | tail -30'
echo "=== WSL: q6asm-dai.c sid 与 phys ==="
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6asm-dai.c
sed -n '430,470p' $F
sed -n '620,670p' $F
grep -n "sid" $F | head -10
echo "=== WSL: q6asm.c DSP returned error 上下文 ==="
F2=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6asm.c
L=$(grep -n "DSP returned error" $F2 | head -1 | cut -d: -f1)
sed -n "$((L-30)),$((L+15))p" $F2
echo Q6ASM_IOMMU_PROBE_DONE
