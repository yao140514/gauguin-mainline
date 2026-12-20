#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
V=/home/yao14/gauguin/los24/techpack/audio/soc/swr-mstr-ctrl.c
echo "=== mainline enum SWRM_OFFSET ==="
grep -n "SWRM_OFFSET" $K/drivers/soundwire/qcom.c | head -30
echo "=== mainline layout arrays ==="
awk '/static const struct qcom_swrm_reg_layout/,/^};/' $K/drivers/soundwire/qcom.c | head -120
echo "=== debugfs qualcomm-registers ==="
grep -n "qualcomm-registers\|qualcomm_registers\|reg_read\b" $K/drivers/soundwire/qcom.c | head -20
echo "=== vendor 1320-1440 ==="
sed -n '1320,1440p' $V
echo REFS_HCTRL2_DONE
