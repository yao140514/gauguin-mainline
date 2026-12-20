#!/bin/bash
set -e
W=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
cp $W/scripts/build-gauguin.sh /home/yao14/gauguin/scripts/build-gauguin.sh
chmod +x /home/yao14/gauguin/scripts/build-gauguin.sh
echo "=== patch_sound_codec 调用（应全是注释）==="
grep -n "patch_sound_codec" /home/yao14/gauguin/scripts/build-gauguin.sh || echo NONE
echo "=== 恢复 DTS 为 v2 ==="
python3 /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/restore_dts_v2.py
DTS=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "codec v3 出现次数: $(grep -c 'gauguin sound codec v3' $DTS || true)"
echo "volume keys 出现次数: $(grep -c 'gauguin volume keys v1' $DTS || true)"
echo SYNC2_DONE
