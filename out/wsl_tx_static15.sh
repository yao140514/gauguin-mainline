#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
F=$K/drivers/soundwire/qcom.c
echo "=== ssp_period ==="
grep -n -B3 -A18 "ssp_period" $F | head -60
echo "=== pre_bank_switch 1043-1060 ==="
sed -n '1043,1060p' $F
echo "=== 1167-1205 enable_port ==="
sed -n '1167,1205p' $F
echo "=== 1220-1290 transport params ==="
sed -n '1215,1290p' $F
echo "=== done ==="
