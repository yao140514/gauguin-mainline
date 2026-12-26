#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
A=/home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0
T=/home/yao14/gauguin/tmp
echo "=== q6afe-dai.c set_fmt/sd_line/set_tdm ==="; grep -n "set_fmt\|set_tdm\|sd_line_mask\|hw_params\|\.ops\|\.set_" $K/sound/soc/qcom/qdsp6/q6afe-dai.c | head -60
echo "=== q6afe-dai.c static funcs list ==="; grep -n "^static .*(" $K/sound/soc/qcom/qdsp6/q6afe-dai.c | head -50
echo "=== q6afe.h q6afe_i2s_cfg ==="; grep -n -B3 -A15 "struct q6afe_i2s_cfg" $K/include/linux/soundwire/*.h $K/sound/soc/qcom/qdsp6/q6afe.h 2>/dev/null | head -40
echo "=== routing TERT ==="; grep -n "TERT_MI2S\|TERTIARY" $K/sound/soc/qcom/qdsp6/q6routing.c | head -20
echo "=== common.c wcd_jack_setup ==="; grep -n -A40 "int qcom_snd_wcd_jack_setup" $K/sound/soc/qcom/common.c | head -70
echo "=== ack dts 35l41/spk/cirrus refs ==="; grep -rn "35l41\|cirrus" $A/arch/arm64/boot/dts/vendor/qcom/*.dtsi 2>/dev/null | head -20; grep -rln "tert_tdm\|tert_mi2s" $A/arch/arm64/boot/dts/vendor/qcom/*.dtsi 2>/dev/null | head
echo "=== ack mi2s2 pinctrl ==="; grep -rn -A12 "tert_tdm_clk_active\|tert_mi2s" $A/arch/arm64/boot/dts/vendor/qcom/lagoon-lpi.dtsi $A/arch/arm64/boot/dts/vendor/qcom/lagoon-pinctrl.dtsi 2>/dev/null | head -80
echo "=== vendor cs35l41 drv head ==="; sed -n '1,80p' $A/techpack/audio/asoc/codecs/cs35l41/cs35l41-i2c.c
echo "=== vendor cs35l41 txt ==="; head -80 $A/techpack/audio/asoc/codecs/cs35l41/cs35l41.txt 2>/dev/null
echo "=== audio_platform_info cs35 refs ==="; grep -n -i "cs35\|spk\|mi2s" $T/audio_platform_info.xml | head -20
echo "=== done ==="
