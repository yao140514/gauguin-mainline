#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
T=/home/yao14/gauguin/tmp
echo "=== q6afe-dai.c i2s_cfg/dma_cfg set ==="; grep -n "i2s_cfg\.\|dma_cfg\.\|i2s\." $K/sound/soc/qcom/qdsp6/q6afe-dai.c | head -40
echo "=== q6afe-dai.c lines 250-392 ==="; sed -n '250,392p' $K/sound/soc/qcom/qdsp6/q6afe-dai.c
echo "=== q6afe.c i2s prepare ==="; sed -n '1540,1680p' $K/sound/soc/qcom/qdsp6/q6afe.c
echo "=== sm8250.c full ==="; cat $K/sound/soc/qcom/sm8250.c
echo "=== gauguin-audio-overlay 119-280 ==="; sed -n '119,280p' $T/gauguin-audio-overlay.dtsi
echo "=== lagoon-audio.dtsi mi2s ==="; grep -n -B2 -A20 "dai_mi2s2" $T/lagoon-audio.dtsi $T/lagoon-lpi.dtsi $T/msm-audio-lpass.dtsi 2>/dev/null | head -80
echo "=== ack cs35l41 files ==="; find /home/yao14/gauguin/ack -iname "*cs35l41*" 2>/dev/null | head -20
echo "=== ack dts cs35l41 refs ==="; grep -rln "cs35l41" /home/yao14/gauguin/ack/arch/arm64/boot/dts 2>/dev/null | head -10
echo "=== vendor-extract tree ==="; ls $T/vendor-extract/ 2>/dev/null | head; find $T/vendor-extract -iname "*cs35l41*" 2>/dev/null | head -20
echo "=== done ==="
