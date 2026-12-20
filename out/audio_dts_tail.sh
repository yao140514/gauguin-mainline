#!/bin/bash
D=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== 当前 DTS 前 20 行 ==="
head -20 "$D"
echo "=== 当前 DTS 690-740 ==="
sed -n '690,740p' "$D"
echo "=== variant-b 是否含 volume keys ==="
grep -n "gpio-keys\|vol-up\|pm6350_resin\|KEY_VOLUME" /home/yao14/gauguin/tmp/gauguin-variant-b.dts | head
echo "=== variant-b 尾部 40 行 ==="
tail -40 /home/yao14/gauguin/tmp/gauguin-variant-b.dts
echo AUDIO_DTS_TAIL_DONE
