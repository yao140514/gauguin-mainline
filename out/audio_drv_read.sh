#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== q6afe.c 0x100f6 使用处 ==="
grep -n "AFE_CMD_REMOTE_LPASS_CORE_HW_DEVOTE_REQUEST" sound/soc/qcom/qdsp6/q6afe.c
grep -n -B8 -A25 "AFE_CMD_REMOTE_LPASS_CORE_HW_DEVOTE_REQUEST" sound/soc/qcom/qdsp6/q6afe.c | head -80
echo "=== lpass-macro-common.c 全文行数 ==="
wc -l sound/soc/codecs/lpass-macro-common.c
sed -n '1,120p' sound/soc/codecs/lpass-macro-common.c
echo AUDIO_DRV_READ_DONE
