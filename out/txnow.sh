#!/bin/sh
echo "=== uname/uptime ==="; uname -a; uptime
echo "=== setup TX ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Volume' 10 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
N=$(dmesg | wc -l)
( timeout 6 arecord -D plughw:0,0 -f S16_LE -r 48000 -c 1 -d 2 /tmp/recA.wav >/tmp/arecA.log 2>&1; echo rc=$? >/tmp/arecA.rc ) &
sleep 0.25
echo "--- status @0.25:"; cat /proc/asound/card0/pcm0c/sub0/status 2>/dev/null | head -3
wait
echo "=== rc ==="; cat /tmp/arecA.rc 2>/dev/null; tail -1 /tmp/arecA.log
ls -la /tmp/recA.wav 2>/dev/null
echo "=== dmesg new ==="
dmesg | tail -n +$((N+1)) | grep -vE "watchdog did not stop" | head -26
amixer -c 0 cset name='ADC2 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 >/dev/null 2>&1
echo TXNOW_DONE
