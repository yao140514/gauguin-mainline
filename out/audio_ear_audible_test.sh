#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
amixer -c 0 cset name="RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" 1 >/dev/null
amixer -c 0 cset name="RDAC3_MUX" 0 >/dev/null
amixer -c 0 cset name="EAR_RDAC Switch" 1 >/dev/null
echo "开始循环播放（听筒）"
for i in 1 2 3 4 5 6; do
  timeout 3 aplay -D hw:0,0 --buffer-size=32768 --period-size=8192 /tmp/long.wav >/dev/null 2>&1
done
echo "播放结束"
echo AUDIO_EAR_AUDIBLE_DONE
'
echo RC=$?
