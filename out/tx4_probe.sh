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
which strace
( timeout 6 strace -f -e trace=ioctl,read,write -o /tmp/arec_strace.txt arecord -D plughw:0,0 -f S16_LE -r 48000 -c 1 -d 3 /tmp/rec4.wav >/tmp/arec4.log 2>&1; echo "rc=$?" >/tmp/arec4.rc ) &
sleep 0.12
echo "--- @0.12 status:"; cat /proc/asound/card0/pcm0c/sub0/status 2>/dev/null | head -3
for w in "TX_AIF1 CAP" "TX DEC1 MUX" "TX SMIC MUX1" "TX SWR_ADC2"; do printf "txm %-16s: " "$w"; head -c 46 "$CARD/3220000.txmacro/dapm/$w" 2>&1 | tr '\n' ' '; echo; done
for w in "ADC2_OUTPUT" "ADC2" "MIC BIAS3"; do printf "codec %-14s: " "$w"; head -c 46 "$CARD/audio-codec-0/dapm/$w" 2>&1 | tr '\n' ' '; echo; done
wait
echo "=== rc ==="; cat /tmp/arec4.rc 2>/dev/null; tail -2 /tmp/arec4.log
echo "=== strace tail ==="; tail -25 /tmp/arec_strace.txt 2>/dev/null
echo "=== dmesg tail 45 ==="; dmesg | tail -45
amixer -c 0 cset name='ADC2 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 >/dev/null 2>&1
echo TX4_DONE
