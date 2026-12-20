#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
amixer -c 0 cset name="RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" 1 >/dev/null
amixer -c 0 cset name="RDAC3_MUX" 0 >/dev/null
amixer -c 0 cset name="EAR_RDAC Switch" 1 >/dev/null
echo "开始播放 20s（每 0.7s 一段）"
for i in $(seq 1 28); do
  timeout 2 aplay -D hw:0,0 --buffer-size=32768 --period-size=8192 /tmp/long.wav >/dev/null 2>&1
done
echo "播放结束 $(date +%T)"
echo AUDIO_EAR_AUDIBLE2_DONE
'
echo RC=$?
