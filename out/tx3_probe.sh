#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== setup mixers ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Volume' 10 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
N=$(dmesg | wc -l)
( timeout 6 arecord -D plughw:0,0 -f S16_LE -r 48000 -c 1 -d 3 /tmp/rec3.wav >/tmp/arec3.log 2>&1; echo "rc=$?" > /tmp/arec3.rc ) &
sleep 0.15
echo "--- status @0.15s:"; cat /proc/asound/card0/pcm0c/sub0/status 2>&1 | head -4
sleep 0.35
echo "--- status @0.5s:"; cat /proc/asound/card0/pcm0c/sub0/status 2>&1 | head -4
echo "--- dapm @0.5s:"
for w in "TX_AIF1 CAP" "TX_AIF1_CAP Mixer" "TX DEC1 MUX" "TX SMIC MUX1" "TX SWR_ADC2"; do printf "txmacro %-20s: " "$w"; head -c 70 "$CARD/3220000.txmacro/dapm/$w" 2>&1 | tr '\n' ' '; echo; done
for w in "ADC2_MIXER" "ADC2_OUTPUT" "ADC2" "MIC BIAS3" "MIC BIAS2"; do printf "codec %-20s: " "$w"; head -c 70 "$CARD/audio-codec-0/dapm/$w" 2>&1 | tr '\n' ' '; echo; done
wait
echo "=== arecord rc ==="; cat /tmp/arec3.rc 2>/dev/null; tail -3 /tmp/arec3.log
ls -la /tmp/rec3.wav
echo "=== dmesg new (from $((N+1))) ==="
dmesg | tail -n +$((N+1)) | head -70
amixer -c 0 cset name='ADC2 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 >/dev/null 2>&1
echo TX3_DONE
