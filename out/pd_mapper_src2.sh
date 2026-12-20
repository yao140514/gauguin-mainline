#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== adsp_sensor_pd / adsp_root_pd / adsp_audio_pd 定义 ==="
sed -n '/ static const struct qcom_pdm_domain_data adsp_sensor_pd/,/^};/p' drivers/soc/qcom/qcom_pd_mapper.c | head -40
grep -n "adsp_sensor_pd\|adsp_root_pd\|adsp_audio_pd" drivers/soc/qcom/qcom_pd_mapper.c | head -20
echo "=== 找这三个结构定义（可能是宏）==="
grep -n "sensor_pd\|audio_pd\|root_pd" drivers/soc/qcom/qcom_pd_mapper.c | head -30
echo "=== pr_debug 字符串 ==="
grep -n "pr_debug\|dev_dbg" drivers/soc/qcom/qcom_pd_mapper.c | head -20
echo SRC2_DONE
