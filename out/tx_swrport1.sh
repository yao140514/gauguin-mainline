#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== check ADC2 Switch control ==="
amixer -c 0 cget name='ADC2 Switch' 2>&1 | head -4
echo "=== set TX-only path + SWR port ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 2>&1 | tail -1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
N=$(dmesg | wc -l)
echo "=== arecord 2s ==="
timeout 8 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=192000 -d 2 /tmp/rec_swr.wav >/tmp/arec_swr.log 2>&1
echo "rc=$?"
cat /tmp/arec_swr.log
ls -l /tmp/rec_swr.wav
od -An -tx1 -N32 /tmp/rec_swr.wav | head -4
echo "=== new dmesg ==="
M=$(dmesg | wc -l); echo "N=$N M=$M"
[ "$M" -gt "$N" ] && dmesg | tail -n +$((N+1)) | tail -60
echo "=== swr2 SWRTP lines ==="
dmesg | grep '3230000.soundwire' | tail -20
