#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/sound/soc/qcom/qdsp6
echo "=== q6adm_matrix_map 定义 ==="
L=$(grep -n "^int q6adm_matrix_map" $D/q6adm.c | head -1 | cut -d: -f1)
sed -n "$((L)),$((L+80))p" $D/q6adm.c
echo "=== q6routing_stream_open ==="
L2=$(grep -n "^int q6routing_stream_open" $D/q6routing.c | head -1 | cut -d: -f1)
sed -n "$((L2)),$((L2+90))p" $D/q6routing.c
echo Q6ADM_MATRIX_MAP_READ_DONE
