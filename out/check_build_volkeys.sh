#!/bin/bash
cd /home/yao14/gauguin/out
echo "=== 产物 ==="
ls -la boot.img Image sm7225-xiaomi-gauguin.dtb 2>/dev/null
sha256sum boot.img
echo "=== DTB 中音量键相关字符串 ==="
strings sm7225-xiaomi-gauguin.dtb | grep -iE "Volume|gpio-keys|vol_up|key_vol" | head -10
echo "=== DTS 状态 ==="
DTS=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "volume keys v1: $(grep -c 'gauguin volume keys v1' $DTS)"
echo "codec v3: $(grep -c 'gauguin sound codec v3' $DTS)"
echo "vamacro: $(grep -c 'vamacro' $DTS)"
echo "sound card v2: $(grep -c 'gauguin sound card v2' $DTS)"
echo CHECK_BUILD_VOLKEYS_DONE
