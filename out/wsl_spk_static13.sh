#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== cs35l41.c 330-470 ==="; sed -n '330,470p' $K/sound/soc/codecs/cs35l41.c
echo "=== include/sound/cs35l41.h ==="; cat $K/include/sound/cs35l41.h
echo "=== binding rest ==="; sed -n '120,260p' $K/Documentation/devicetree/bindings/sound/cirrus,cs35l41.yaml
echo "=== q6afe.h dt-binding TERTIARY ==="; grep -n "TERTIARY_MI2S\|PRIMARY_MI2S_RX\|USB_RX\|RX_CODEC_DMA_RX_0" $K/include/dt-bindings/sound/qcom,q6afe.h | head
echo "=== enum in q6dsp-lpass-ports.h ==="; grep -n -B3 -A3 "TERTIARY_MI2S_RX" $K/sound/soc/qcom/qdsp6/q6dsp-lpass-ports.h $K/include/dt-bindings/sound/qcom,q6dsp-lpass-ports.h 2>/dev/null | head -20
echo "=== dts includes head ==="; sed -n '1,40p' $K/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
echo "=== done ==="
