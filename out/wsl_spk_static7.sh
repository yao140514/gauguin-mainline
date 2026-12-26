#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
A=/home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0
D=$A/arch/arm64/boot/dts/vendor/qcom
echo "=== q6afe-dai.c 120-160 ==="; sed -n '120,160p' $K/sound/soc/qcom/qdsp6/q6afe-dai.c
echo "=== q6afe-dai.c 1077-1165 ==="; sed -n '1077,1165p' $K/sound/soc/qcom/qdsp6/q6afe-dai.c
echo "=== ack cs35l41 dts nodes ==="; sed -n '580,700p' $D/gauguin-sm6350.dtsi
echo "=== ack cs35l41 pinctrl ==="; sed -n '60,140p' $D/gauguin-pinctrl.dtsi
echo "=== ack tert_tdm grep ==="; grep -rn "tert_tdm\|tert_mi2s\|mi2s_2" $D/*.dtsi 2>/dev/null | head -20
echo "=== ack tert_tdm pinctrl def ==="; grep -rn -A12 "tert_tdm_clk_active:" $D/*.dtsi 2>/dev/null | head -80
echo "=== ack gauguin-sm6350 mi2s spk refs ==="; grep -n -i "mi2s\|spk\|cs35" $D/gauguin-sm6350.dtsi | head -40
echo "=== q6routing RX mixers macro ==="; sed -n '25,60p' $K/sound/soc/qcom/qdsp6/q6routing.c
echo "=== done ==="
