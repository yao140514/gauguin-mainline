#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== debugfs tree ==="
ls "$CARD" | head -30
ls "$CARD/3220000.txmacro" 2>&1 | head -10
echo "=== set TX path (TX mixer last) ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
N=$(dmesg | wc -l)
( timeout 6 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 3 /tmp/rec_dapm.wav >/tmp/arec_dapm.log 2>&1 ) &
sleep 1.0
echo "=== pcm0c status during record ==="
cat /proc/asound/card0/pcm0c/sub0/status 2>&1
echo "=== DAPM states (on widgets matching TX/ADC/SWR/MIC) ==="
for comp in 3220000.txmacro audio-codec-0 3230000.soundwire "3000000.remoteproc:glink-edge:apr:service@8:routing" "3000000.remoteproc:glink-edge:apr:service@4:dais" MultiMedia1; do
  F="$CARD/$comp/dapm"
  echo "--- $comp ($F)"
  if [ -f "$F" ]; then
    awk '$0 ~ /On|Off/ && $0 ~ /TX|ADC|DEC|SWR|AMIC|MIC|MM_UL|Capture|CODEC_DMA_TX_3|CODEC_DMA/' "$F" | head -40
  else
    ls "$CARD/$comp" 2>/dev/null | head -10
  fi
done
wait
cat /tmp/arec_dapm.log
echo "=== new dmesg ==="
M=$(dmesg | wc -l); echo "N=$N M=$M"
if [ "$M" -gt "$N" ]; then dmesg | tail -n +$((N+1)) | tail -80; else echo "(none)"; fi
echo "=== SWR2 (3230000) dmesg all ==="
dmesg | grep '3230000.soundwire' | tail -20
