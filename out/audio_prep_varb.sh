#!/bin/bash
set -e
T=/home/yao14/gauguin/tmp
D=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
echo "=== 备份当前稳定 DTS ==="
[ -f $T/gauguin-dts-apps39-stable.dts ] || cp "$D" $T/gauguin-dts-apps39-stable.dts
ls -la $T/gauguin-dts-apps39-stable.dts
echo "=== 生成 variant B（带音量键） ==="
python3 $WS/out/make_variant_b2.py "$D" $T/gauguin-full-v4.dts $T/gauguin-variant-b2.dts
cp $T/gauguin-variant-b2.dts "$D"
echo "=== 检查 DTS 里的关键节点 ==="
grep -n "codec v3\|vamacro:\|rxmacro:\|txmacro:\|swr1:\|swr2:\|wcd9370\|vol-up\|qcom,dmic-sample-rate" "$D" | head -20
echo "=== 检查稳定 DTS 备份 / 当前 ==="
diff <(grep -c . $T/gauguin-dts-apps39-stable.dts) <(echo 1) >/dev/null 2>&1 || true
wc -l "$D" $T/gauguin-dts-apps39-stable.dts
echo AUDIO_PREP_VARB_DONE
