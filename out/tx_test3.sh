#!/bin/sh
date
cat /proc/uptime
echo "=== dmesg stats ==="
dmesg | wc -l
dmesg | tail -3
echo "=== dapm dir layout ==="
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
ls "$CARD/3220000.txmacro/dapm/" | head -20
ls "$CARD/audio-codec-0/dapm/" | head -20
ls "$CARD/3000000.remoteproc:glink-edge:apr:service@8:routing/dapm/" | head -20
echo "=== ensure path ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
N=$(dmesg | wc -l)
echo "N=$N"
echo "=== arecord in background 3s ==="
( arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 3 /tmp/rec_tx.wav >/tmp/arec_tx.log 2>&1; echo "arec_rc=$?" >>/tmp/arec_tx.log ) &
sleep 0.8
echo "--- pcm0c status ---"
cat /proc/asound/card0/pcm0c/sub0/status 2>&1
echo "--- pcm0c hw_params ---"
cat /proc/asound/card0/pcm0c/sub0/hw_params 2>&1
wait
cat /tmp/arec_tx.log
echo "=== dapm on-widgets during/after ==="
for comp in 3220000.txmacro 3230000.soundwire audio-codec-0 "3000000.remoteproc:glink-edge:apr:service@8:routing" "3000000.remoteproc:glink-edge:apr:service@4:dais" MultiMedia1; do
  echo "--- $comp"
  if [ -f "$CARD/$comp/dapm" ]; then grep -E 'On|Off' "$CARD/$comp/dapm" | grep -iE 'TX|ADC|DEC|SWR|AMIC|MIC|MM_UL|Capture|CODEC_DMA_TX_3' | head -30; else
    for d in "$CARD/$comp/dapm"/*; do [ -f "$d" ] && :; done
    ls "$CARD/$comp" | head -10
  fi
done
echo "=== new dmesg lines ==="
M=$(dmesg | wc -l)
echo "M=$M"
if [ "$M" -gt "$N" ]; then dmesg | tail -n +$((N+1)) | head -150; else echo "(no new dmesg)"; fi
echo "=== overall dmesg audio grep tail ==="
dmesg | grep -iE 'q6|asoc|apr|wcd937|swr|txmacro' | tail -25
