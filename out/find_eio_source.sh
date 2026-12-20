#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== ALSA core / soc-pcm 中 -EIO ==="
grep -rn "\-EIO" sound/core/pcm_lib.c sound/core/pcm_native.c sound/soc/soc-pcm.c sound/soc/soc-dapm.c 2>/dev/null | head -20
echo "=== q6adm/q6routing/q6afe-dai 返回错误相关 ==="
grep -n "EIO\|return ret\|return -" sound/soc/qcom/qdsp6/q6routing.c | head -20
grep -n "EIO" sound/soc/qcom/qdsp6/q6adm.c sound/soc/qcom/qdsp6/q6afe-dai.c | head
echo "=== q6routing trigger ==="
grep -n -A30 "q6routing_trigger\|static int.*trigger" sound/soc/qcom/qdsp6/q6routing.c | head -50
echo FIND_EIO_SOURCE_DONE
