#!/bin/bash
echo "=== 设备 dmesg smmu fault / q6asm 细节 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
dmesg | grep -iE "arm-smmu|fault|q6asm" | tail -20
echo "--- iommu group 15 设备 ---"
ls -l /sys/kernel/iommu_groups/15/devices/ 2>/dev/null
echo "--- q6asm-dai 的 dma 相关 sysfs ---"
ls -l /sys/devices/platform/3000000.remoteproc/glink-edge/apr:service@7/dais 2>/dev/null | head
cat /sys/kernel/debug/dma-api 2>/dev/null | head -5
echo "--- 内存/DMA 可用 ---"
grep -iE "DMA|IOMMU|SWIOTLB" /proc/meminfo | head
'
echo "=== WSL: q6asm mem_pool_id 定义 ==="
grep -rn "ADSP_MEMORY_MAP_SHMEM8_4K_POOL\|MEM_POOL" /home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/*.h /home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6/q6asm.c | head
echo Q6ASM_FAULT_CHECK_DONE
