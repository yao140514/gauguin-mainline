#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== mpss_resource_init 定义 ==="
L=$(grep -n "^static const struct qcom_pas_data mpss_resource_init" drivers/remoteproc/qcom_q6v5_pas.c | cut -d: -f1)
echo "line=$L"
sed -n "$((L)),$((L+40))p" drivers/remoteproc/qcom_q6v5_pas.c
echo "=== build-gauguin.sh 用法（尾 60 行）==="
tail -60 /home/yao14/gauguin/scripts/build-gauguin.sh
echo MPSS_VIEW_DONE
