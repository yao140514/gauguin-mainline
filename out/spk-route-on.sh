#!/bin/sh
# 开机设置 CS35L41 扬声器路由（等 card0 出现后）
for i in $(seq 1 90); do
  amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' >/dev/null 2>&1 && break
  sleep 1
done
sleep 2
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 >/dev/null 2>&1
amixer -c 0 cset name='Digital PCM Volume' 0dB >/dev/null 2>&1
amixer -c 0 cset name='Analog PCM Volume' 0.5dB >/dev/null 2>&1
exit 0
