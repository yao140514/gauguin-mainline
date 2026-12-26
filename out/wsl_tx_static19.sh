#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c
echo "=== SWRTP-HCTRL context ==="
grep -n -B12 -A12 "SWRTP-HCTRL" $F | head -50
echo "=== qualcomm-registers debugfs impl ==="
grep -n "qualcomm-registers\|qualcomm_registers\|qcom_swrm_debugfs\|registers_show" $F | head -10
echo "=== how read/write done (helper) ==="
grep -n "qcom_swrm_reg_read\|qcom_swrm_reg_write\|swrm_reg_read\|swrm_reg_write" $F | head -12
echo "=== done ==="
