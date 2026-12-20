#!/bin/sh
F=/home/yao14/gauguin/tmp/lagoon-audio-overlay.dtsi
echo "=== wcd937x 节点(含 supply) ==="
grep -n "wcd937x\|vdd-rxtx\|vdd-px\|vdd-buck\|vdd-mic-bias\|cdc-vdd" "$F" | head -40

echo "=== 打印 wcd9375 节点块 ==="
awk '/wcd9375-codec|wcd937x-codec/{f=1} f{print NR": "$0} f&&/^\t};/{exit}' "$F" | head -60

echo "=== mainline DTS 中 wcd9370 节点 ==="
M=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
grep -n "wcd9370\|vdd-rxtx\|vdd-px\|vdd-buck\|vdd-mic-bias" "$M" | head -20

echo "=== gauguin 相关 regulator 电压(l11a/l14a/bob) 来自 sm7225 dtsi ==="
grep -rn "vreg_l11a\|vreg_l14a\|vreg_bob:" /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225*.dts* /home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/pm*.dtsi 2>/dev/null | grep -i "regulator-(min|max)-microvolt" -B2 | head -40
