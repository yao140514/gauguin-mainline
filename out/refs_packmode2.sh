#!/bin/bash
L=/home/yao14/gauguin/los24
D=/home/yao14/gauguin/tmp/lagoon-audio-overlay.dtsi
echo "=== grep whole los24 for block-packing ==="
grep -rn "block-packing\|block_packing" $L/techpack $L/arch 2>/dev/null | head -20
echo "=== lagoon-audio-overlay.dtsi 75-140 ==="
sed -n '75,140p' $D
echo "=== mainline dts swr1 swr2 nodes ==="
grep -rn "ports-block-pack-mode\|block-pack\|swr1: soundwire\|swr2: soundwire\|soundwire@3210000\|soundwire@3230000" /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm6350.dtsi | head -20
echo "=== mainline gauguin dts swr ==="
grep -n "swr1\|swr2\|block-pack\|pconfig\|ports-" /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts | head -40
echo REFS_PACKMODE2_DONE
