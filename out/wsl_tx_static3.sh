#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== sm8250.dtsi swr2 block ==="
grep -n -A45 "swr2: soundwire@3230000" $K/arch/arm64/boot/dts/qcom/sm8250.dtsi | head -60
echo "=== sm8250 wcd938x tx mapping ==="
grep -rn "tx-port-mapping\|tx-channel-mapping\|rx-port-mapping\|rx-channel-mapping" $K/arch/arm64/boot/dts/qcom/sm8250*.dts* $K/arch/arm64/boot/dts/qcom/sm7225*.dts 2>/dev/null | head -12
echo "=== wcd937x mainline tx mapping parse (980-1065) ==="
sed -n '980,1065p' $K/sound/soc/codecs/wcd937x-sdw.c
echo "=== wcd937x-sdw tx port ids ==="
grep -n "WCD937X_ADC_1_PORT\|WCD937X_ADC_2_3_PORT\|WCD937X_DMIC_0_3\|WCD937X_DMIC_4_6" $K/sound/soc/codecs/wcd937x-sdw.c $K/sound/soc/codecs/wcd937x.h 2>/dev/null | head -12
echo "=== done ==="
