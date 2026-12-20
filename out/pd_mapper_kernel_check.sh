#!/bin/bash
# 检查内核 .config 的 QCOM_PD_MAPPER 与源码 domains 定义
cd /home/yao14/gauguin/linux-7.3.7
echo "=== .config QCOM_PD_MAPPER / PDR ==="
grep -E "QCOM_PD_MAPPER|QCOM_PDR" .config
echo "=== drivers/soc/qcom/qcom_pd_mapper.c 大小 ==="
ls -la drivers/soc/qcom/qcom_pd_mapper.c
echo "=== sm6350 domains 定义 ==="
grep -n "sm6350" drivers/soc/qcom/qcom_pd_mapper.c | head -10
sed -n '/sm6350_domains/,/^};/p' drivers/soc/qcom/qcom_pd_mapper.c | head -120
echo KERNEL_PD_CHECK_DONE
