#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
T=/home/yao14/gauguin/tmp
echo "=== vendor cs35l41 in all tmp dtsi/dts ==="; grep -n -i "cs35l41\|cs35l4\|cirrus" $T/*.dtsi $T/*.dts 2>/dev/null | head -40
echo "=== vendor mi2s2 / mi2s_2 pin refs in lagoon-lpi / overlay ==="; grep -n -i "mi2s_2\|mi2s2\|ter_mi2s\|tertiary" $T/gauguin-audio-overlay.dtsi $T/lagoon-audio-overlay.dtsi $T/lagoon-lpi.dtsi $T/gauguin-full-v4.dts $T/gauguin-dts-apps39-stable.dts 2>/dev/null | head -40
echo "=== vendor audio overlay head ==="; sed -n '1,120p' $T/gauguin-audio-overlay.dtsi
echo "=== sm8250.c size & sm7225 refs ==="; wc -l $K/sound/soc/qcom/sm8250.c; grep -n "sm7225\|gauguin\|qcom_snd_parse_of\|dai_links\|num_links\|be_hw_params\|codec2codec\|fixup" $K/sound/soc/qcom/sm8250.c | head -40
echo "=== q6afe-dai.c mi2s ops region ==="; sed -n '400,560p' $K/sound/soc/qcom/qdsp6/q6afe-dai.c
echo "=== q6afe-dai.c mi2s hw_params ==="; grep -n -B3 -A40 "static int q6afe_dai_prepare\|q6afe_mi2s_prepare\|q6afe_i2s_port_prepare" $K/sound/soc/qcom/qdsp6/q6afe-dai.c | head -120
echo "=== done ==="
