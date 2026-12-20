#!/bin/sh
echo "=== uname ==="; uname -a
echo "=== setup mixers (TX path) ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 2>&1 | tail -1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 2>&1 | tail -1
amixer -c 0 cset name='ADC2 MUX' 'INP3' 2>&1 | tail -1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' 2>&1 | tail -1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' 2>&1 | tail -1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 2>&1 | tail -1
amixer -c 0 cset name='ADC2 Switch' 1 2>&1 | tail -1
amixer -c 0 cset name='ADC2 Volume' 10 2>&1 | tail -1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 2>&1 | tail -1
echo "=== arecord 3s ==="
timeout 8 arecord -D plughw:0,0 -f S16_LE -r 48000 -c 1 -d 3 /tmp/rec2.wav >/tmp/arec2.log 2>&1 &
APID=$!
sleep 2.2
echo "=== dmesg during ==="; dmesg | tail -30
echo "=== pcm capture status ==="; cat /proc/asound/card0/pcm0c/sub0/status 2>/dev/null | head -4
wait $APID; echo "arecord rc=$?"; tail -3 /tmp/arec2.log
ls -la /tmp/rec2.wav
echo "=== dmesg after ==="; dmesg | tail -12
echo "=== restore (keep speaker route) ==="
amixer -c 0 cset name='ADC2 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 >/dev/null 2>&1
echo TX2_DONE
