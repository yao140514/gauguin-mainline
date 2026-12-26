#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
A=/home/yao14/gauguin/ack/android_kernel_xiaomi_gauguin-lineage-24.0
echo "=== vendor swr2 node ==="
grep -rn "soundwire@3230000\|swr2:\|tx_swr\|3230000" $A/arch/arm64/boot/dts/vendor/qcom/lagoon-audio.dtsi $A/arch/arm64/boot/dts/vendor/qcom/msm-audio-lpass.dtsi 2>/dev/null | head -10
echo "=== vendor swr2 block ==="
awk '/soundwire@3230000/,/};/' $A/arch/arm64/boot/dts/vendor/qcom/lagoon-audio.dtsi 2>/dev/null | head -70
echo "=== wcd937x-sdw tx/mapping ==="
grep -n "tx-port-mapping\|tx-channel-mapping\|tx_ch_info\|connect_port\|ch_info\|tx_port_mapping\|tx_channel_mapping" $K/sound/soc/codecs/wcd937x-sdw.c | head -30
echo "=== wcd937x-sdw 34-60 ==="; sed -n '30,60p' $K/sound/soc/codecs/wcd937x-sdw.c
echo "=== qcom soundwire port cfg parse ==="
grep -n "ports-sinterval-low\|ports-offset1\|ports-hstart\|ports-hstop\|ports-word-length\|ports-block-pack-mode\|ports-block-group-count\|ports-lane-control\|din-ports\|dout-ports" $K/drivers/soundwire/qcom.c | head -20
echo "=== done ==="
