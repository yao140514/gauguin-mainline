#!/bin/sh
L=/home/yao14/gauguin/linux-7.3.7
V=/home/yao14/gauguin/src/techpack/audio
echo "############ mainline q6afe.h 里 RX_CODEC_DMA_RX_0 / TX_CODEC_DMA_TX_3 ############"
grep -n "RX_CODEC_DMA_RX_0\|TX_CODEC_DMA_TX_3\|WCD_PLAYBACK\|RX_CODEC" $L/include/dt-bindings/sound/qcom,q6afe.h | head -20
echo
echo "############ mainline q6afe.c: 端口 ID 表 ############"
grep -n "RX_CODEC_DMA_RX_0\|TX_CODEC_DMA_TX_3" $L/sound/soc/qcom/qdsp6/q6afe.c $L/sound/soc/qcom/qdsp6/q6afe-dai.c | head -20
echo
echo "############ vendor: AFE port id 定义 ############"
grep -rn "AFE_PORT_ID_RX_CDC_DMA_RX_0\|AFE_PORT_ID_TX_CDC_DMA_TX_3" $V --include=*.h | head -10
echo
echo "############ vendor: RX_CDC_DMA_RX_0 在 afe dai 的端口 ID ############"
grep -rn "RX_CDC_DMA_RX_0" $V/asoc/msm-dai-q6-v2.c | head -10
