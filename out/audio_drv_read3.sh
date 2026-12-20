#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== va-macro probe 段 1520-1720 ==="
sed -n '1520,1720p' sound/soc/codecs/lpass-va-macro.c
echo "=== q6afe-clocks.c clk ops ==="
ls sound/soc/qcom/qdsp6/ | grep -i clk
grep -n "vote\|prepare\|enable\|static.*vs\|clk_ops\|q6afecc" sound/soc/qcom/qdsp6/q6afe-clocks.c 2>/dev/null | head -30
echo AUDIO_DRV_READ3_DONE
