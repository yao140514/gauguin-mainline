#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== sm6350 相关 desc ==="
grep -n "sm6350\|sm7225" drivers/remoteproc/qcom_q6v5_pas.c
echo "=== 显示 desc 定义附近 ==="
grep -n "\.auto_boot" drivers/remoteproc/qcom_q6v5_pas.c | head -20
echo "=== sm6350 mpss desc 附近（行号前后 30 行）==="
L=$(grep -n "sm6350-mpss-pas" drivers/remoteproc/qcom_q6v5_pas.c | head -1 | cut -d: -f1)
echo "found at line $L"
sed -n "$((L-15)),$((L+30))p" drivers/remoteproc/qcom_q6v5_pas.c
echo "=== 构建脚本对 q6v5/modem 的配置 ==="
grep -n "Q6V5\|REMOTEPROC\|PAS" /home/yao14/gauguin/scripts/build-gauguin.sh | head -20
echo PAS_DESC_DONE
