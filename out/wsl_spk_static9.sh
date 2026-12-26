#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== cs35l41.c 920-1180 ==="; sed -n '920,1180p' $K/sound/soc/codecs/cs35l41.c
echo "=== other dts qcom,sd-lines examples ==="; grep -rn -B4 -A2 "qcom,sd-lines" $K/arch/arm64/boot/dts/qcom/*.dts* | head -50
echo "=== i2c7 in sm6350.dtsi ==="; grep -n -B5 -A15 "i2c7:" $K/arch/arm64/boot/dts/qcom/sm6350.dtsi | head -50
echo "=== i2c7/regulators in gauguin dts ==="; grep -n "i2c7\|i2c10\|vreg_\|regulator" $K/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts | head -60
echo "=== common.c qcom_snd_headset_jack_init ==="; grep -n -A45 "qcom_snd_headset_jack_init" $K/sound/soc/qcom/common.c | head -80
echo "=== common.c qcom_snd_parse_of ==="; grep -n -A80 "int qcom_snd_parse_of" $K/sound/soc/qcom/common.c | head -130
echo "=== done ==="
