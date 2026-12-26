#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== machine driver compat ==="; grep -rn "gauguin-sndcard\|xiaomi,gauguin" $K/sound/soc/qcom/ $K/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts | head -20
echo "=== qcom snd machine drivers in config ==="; grep -n "SND_SOC_SM8250\|SND_SOC_SM6350\|SND_SOC_QCOM_SDW\|SND_SOC_MSM8996\|SND_SOC_SDM845\|SND_SOC_SC7180\|SND_SOC_SM8250\|SND_SOC_SM8450" $K/.config | head
echo "=== sound/soc/qcom listing ==="; ls $K/sound/soc/qcom/ | head -60
echo "=== q6afe.c mi2s refs ==="; grep -n "mi2s\|MI2S\|i2s_cfg\|I2S" $K/sound/soc/qcom/qdsp6/q6afe.c | sed -n '1,120p'
echo "=== q6afe-dai mi2s ops ==="; grep -n "MI2S\|mi2s" $K/sound/soc/qcom/qdsp6/q6afe-dai.c $K/sound/soc/qcom/qdsp6/q6dsp-lpass-ports.c | grep -v "stream_name\|\.name\|\.id" | head -40
echo "=== dtsi sound node ==="; grep -n -B3 -A12 "sound {" $K/arch/arm64/boot/dts/qcom/sm6350.dtsi | head -40
echo "=== sm6350 pinctrl mi2s funcs ==="; grep -n "mi2s\|i2s" $K/drivers/pinctrl/qcom/pinctrl-sm6350.c | head -30
echo "=== vendor cs35l41 in overlay ==="; grep -n "cs35l41\|cirrus" /home/yao14/gauguin/tmp/gauguin-audio-overlay.dtsi /home/yao14/gauguin/tmp/lagoon-audio-overlay.dtsi 2>/dev/null | head -40
echo "=== tmp list ==="; ls /home/yao14/gauguin/tmp/ | head -60
echo "=== done ==="
