#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7
echo "=== mainline wcd937x.c supply 定义 ==="
grep -n "vdd_px\|vdd_rxtx\|vdd_buck\|vdd_mic_bias\|vdd-io\|vddio" $L/sound/soc/codecs/wcd937x.c | head -30
echo
echo "=== wcd937x.c 里 vdd_px 的实际使用(regulator) ==="
grep -n "wcd937x_supplies\|regulator_bulk\|ARRAY_SIZE(wcd937x_supplies)" -A6 $L/sound/soc/codecs/wcd937x.c | head -40
echo
echo "=== mainline sm8250-mtp.dtsi 的 wcd938x 供电 ==="
grep -n "wcd938x" -A25 $L/arch/arm64/boot/dts/qcom/sm8250-mtp.dts 2>/dev/null | grep -E "supply|wcd938x" | head -20
echo
echo "=== gauguin: vreg_l11a / vreg_l14a 电压 ==="
grep -rn "vreg_l11a\|vreg_l14a" $L/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts $L/arch/arm64/boot/dts/qcom/sm7225*.dtsi 2>/dev/null | head -20
