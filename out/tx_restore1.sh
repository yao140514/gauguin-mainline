#!/bin/sh
echo "=== restore benign mixer state ==="
amixer -c 0 cset name='ADC2 Switch' 0 2>&1 | tail -1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 2>&1 | tail -1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 2>&1 | tail -1
amixer -c 0 cget name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' | tail -1
amixer -c 0 cget name='ADC2 Switch' | tail -1
echo "=== dmesg tail ==="
dmesg | tail -12
uname -r; uptime
