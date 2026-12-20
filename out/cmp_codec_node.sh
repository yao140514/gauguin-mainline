#!/bin/sh
G=/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts
M=/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c
echo "############ 我们的 wcd9370 codec 节点 ############"
sed -n '/wcd9370: audio-codec-0 {/,/};/p' $G
echo
echo "############ mainline wcd937x.c 的 of_match / compatible ############"
grep -n 'wcd937x-codec\|wcd9370-codec\|wcd9375-codec\|of_device_id\|wcd937x_device_id\|of_match' $M | head -20
echo
echo "############ 我们的 DTS 中 rx-device/tx-device ############"
grep -n 'rx-device\|tx-device\|wcd937x_rx\|wcd937x_tx' $G | head
echo
echo "############ mainline wcd937x.c 怎么使用 rx-device/tx-device ############"
grep -n 'rx-device\|tx-device\|rx_device\|tx_device' $M | head -20
