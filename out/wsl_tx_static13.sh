#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
F=$K/drivers/soundwire/qcom.c
echo "=== enum + layout v1_3 ==="
sed -n '170,262p' $F
echo "=== 1080-1160 ==="
sed -n '1080,1160p' $F
echo "=== v1.5.1 compatible / layout select ==="
grep -n "soundwire-v1.5.1\|v1_5_1\|swrm_v1_5\|qcom_swrm_data" $F | head -20
echo "=== done ==="
