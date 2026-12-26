#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
A=/home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0
D=$A/arch/arm64/boot/dts/vendor/qcom
echo "=== ack pinctrl tert_tdm full ==="; sed -n '224,420p' $D/gauguin-pinctrl.dtsi
echo "=== mainline cs35l41.c lines 1180-1420 ==="; sed -n '1180,1420p' $K/sound/soc/codecs/cs35l41.c
echo "=== mainline cs35l41.c of/probe fw ==="; grep -n "firmware\|wmfw\|request_firmware\|regulator_bulk\|devm_regulator\|of_property\|device_property\|hw_cfg\|cs35l41_component_probe\|cs35l41_hw_params\|cs35l41_set_bias_level\|cs35l41_pcm_hw_params" $K/sound/soc/codecs/cs35l41.c | head -80
echo "=== include/sound/cs35l41.h ==="; cat $K/include/sound/cs35l41.h | head -150
echo "=== done ==="
