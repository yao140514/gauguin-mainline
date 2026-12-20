#!/bin/bash
DTS=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== 当前 DTS 里的版本标记 ==="
grep -n "gauguin sound\|gauguin battery\|gauguin ipa\|gauguin wifi\|variant" $DTS | head -20
echo "=== DTS 行数 ==="
wc -l $DTS /home/yao14/gauguin/tmp/gauguin-full-v4.dts
echo "=== 当前 DTS 是否含 codec 相关节点 ==="
grep -n "vamacro\|rxmacro\|txmacro\|swr1\|swr2\|wcd9370\|wcd-playback\|wcd-capture" $DTS | head -20
echo "=== build-gauguin.sh 里所有 patch 调用 ==="
grep -n "patch_.*\.py\|python3 .*patch" /home/yao14/gauguin/scripts/build-gauguin.sh | head -40
echo "=== make_variant_b.py 头部 ==="
head -40 /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/make_variant_b.py 2>/dev/null
echo "=== make_audio_variant.py 头部 ==="
head -50 /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/make_audio_variant.py 2>/dev/null
echo DTS_STATE_DONE
