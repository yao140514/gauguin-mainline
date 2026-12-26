#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c
echo "=== reg_write def ==="
grep -n "reg_write\s*=\|static int qcom_swrm_reg_write\|reg_read\s*=\|static int qcom_swrm_reg_read" $F | head -10
echo "=== reg_write body ==="
grep -n -A28 "static int qcom_swrm_reg_write(" $F | head -40
echo "=== debugfs fops / show ==="
sed -n '1730,1790p' $F
echo "=== done ==="
