#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
DTS=$K/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
DTSI=$K/arch/arm64/boot/dts/qcom/sm6350.dtsi
echo "=== dts mtime/size ==="; ls -l $DTS $DTSI
echo "=== dts sound section ==="; grep -n "sound\|audio\|cs35\|mi2s\|wcd\|swr\|lpass\|va-macro\|tx-macro\|rx-macro" $DTS | head -80
echo "=== sm6350.dtsi lpass/audio refs ==="; grep -n "lpass\|audio\|i2s\|mi2s\|va-macro\|tx-macro\|rx-macro\|soundwire\|swr" $DTSI | head -80
echo "=== cs35l41 driver files ==="; ls -l $K/sound/soc/codecs/cs35l41* 2>&1
echo "=== config cs35l41 ==="; grep -n "CS35L41\|SOUNDWIRE\|MI2S\|LPASS" $K/.config | head -30
echo "=== build script ==="; sed -n '1,80p' /home/yao14/gauguin/scripts/build-gauguin.sh 2>/dev/null
echo "=== tmp vendor audio files ==="; ls -l /home/yao14/gauguin/tmp/ | grep -iE "audio|lagoon|gauguin" | head -30
echo "=== out cs35 firmware? ==="; ls /home/yao14/gauguin/tmp/vendor-extract 2>/dev/null | head
echo "=== git status kernel ==="; cd $K && git status --short | head -40; git log --oneline -5
echo "=== done ==="
