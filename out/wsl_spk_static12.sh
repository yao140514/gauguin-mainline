#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== cs35l41.c 640-920 ==="; sed -n '640,920p' $K/sound/soc/codecs/cs35l41.c
echo "=== wm_adsp2_component_probe ==="; grep -n -A50 "int wm_adsp2_component_probe" $K/sound/soc/codecs/wm_adsp.c | head -90
echo "=== sdw.c ==="; sed -n '1,140p' $K/sound/soc/qcom/sdw.c
echo "=== fp4 dts ==="; ls $K/arch/arm64/boot/dts/qcom/*fp4* 2>/dev/null; grep -n -i "mi2s\|pinctrl" $K/arch/arm64/boot/dts/qcom/sm7225-fairphone-fp4.dts 2>/dev/null | head -30
echo "=== gauguin dts gpio 60/72/73/74 usage ==="; grep -n "tlmm 6[0-9]\|tlmm 7[0-9]\|gpio60\|gpio72\|gpio73\|gpio74" $K/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts | head
echo "=== cs35l41 binding ==="; ls $K/Documentation/devicetree/bindings/sound/ | grep -i cs35; sed -n '1,120p' $K/Documentation/devicetree/bindings/sound/cirrus,cs35l41.yaml 2>/dev/null
echo "=== done ==="
