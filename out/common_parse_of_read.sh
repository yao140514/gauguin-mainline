#!/bin/bash
F=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/common.c
echo "=== common.c qcom_snd_parse_of ==="
L=$(grep -n "qcom_snd_parse_of" $F | head -1 | cut -d: -f1)
echo "L=$L"
sed -n "$((L-5)),$((L+130))p" $F
echo COMMON_PARSE_OF_READ_DONE
