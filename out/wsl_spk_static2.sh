#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== cs35l41.c head ==="; sed -n '1,60p' $K/sound/soc/codecs/cs35l41.c
echo "=== cs35l41.c compatible/probe ==="; grep -n "compatible\|cs35l41_probe\|cs35l41_hda\|firmware\|wmfw\|bin\|of_match\|ASoC\|dai_driver\|regmap\|reset" $K/sound/soc/codecs/cs35l41.c | head -60
echo "=== cs35l41-i2c.c ==="; cat $K/sound/soc/codecs/cs35l41-i2c.c
echo "=== Kconfig cs35l41 ==="; grep -n -A8 "config SND_SOC_CS35L41" $K/sound/soc/codecs/Kconfig | head -40
echo "=== Makefile cs35l41 ==="; grep -n "cs35l41" $K/sound/soc/codecs/Makefile
echo "=== cs35l41.h ==="; cat $K/sound/soc/codecs/cs35l41.h
echo "=== q6afe mi2s ==="; grep -n "mi2s\|MI2S\|i2s" $K/sound/soc/qcom/qdsp6/q6afe.c | head -60
echo "=== q6dsp-lpass-ports mi2s ==="; grep -n "MI2S\|mi2s" $K/sound/soc/qcom/qdsp6/q6dsp-lpass-ports.c $K/sound/soc/qcom/qdsp6/q6dsp-lpass-ports.h $K/include/dt-bindings/sound/qcom,q6dsp-lpass-ports.h 2>/dev/null | head -40
echo "=== config q6dsp ==="; grep -n "SND_SOC_QDSP6\|Q6AFE\|Q6ASM\|Q6ADM\|SND_SOC_QCOM\|SND_SOC_LPASS" $K/.config | head -40
echo "=== lpasscc sm6350 ==="; ls $K/drivers/clk/qcom/ | grep -i "lpass\|6350" | head -20; grep -n "LPASSCC\|LPASS_CORECC\|SM_LPASS" $K/.config | head
echo "=== sm6350.dtsi lpass wrap ==="; sed -n '1370,1476p' $K/arch/arm64/boot/dts/qcom/sm6350.dtsi
echo "=== dts sound full ==="; sed -n '655,980p' $K/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== done ==="
