#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== dapm dir listing ==="
ls "$CARD/3220000.txmacro/dapm" | head -20
echo "--- one file:"
F="$CARD/3220000.txmacro/dapm/$(ls "$CARD/3220000.txmacro/dapm" | head -1)"
head -10 "$F" 2>&1
echo "=== set TX-only ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
N=$(dmesg | wc -l)
( timeout 8 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --period-size=24000 --buffer-size=96000 -d 4 /tmp/rec_d3.wav >/tmp/arec_d3.log 2>&1 ) &
sleep 0.4
echo "--- status at 0.4s"
cat /proc/asound/card0/pcm0c/sub0/status 2>&1 | head -8
echo "--- txmacro widgets with state"
for d in "$CARD/3220000.txmacro/dapm"/*; do
  n=$(basename "$d")
  case "$n" in *TX*|*ADC*|*SWR*) printf "%s: " "$n"; tr '\n' ' ' < "$d" 2>/dev/null | head -c 200; echo;; esac
done | head -40
echo "--- codec widgets"
for d in "$CARD/audio-codec-0/dapm"/*; do
  n=$(basename "$d")
  case "$n" in *ADC*|*AMIC*|*MIC*|*WCD*) printf "%s: " "$n"; tr '\n' ' ' < "$d" 2>/dev/null | head -c 200; echo;; esac
done | head -40
echo "--- routing widgets"
for d in "$CARD/3000000.remoteproc:glink-edge:apr:service@8:routing/dapm"/*; do
  n=$(basename "$d")
  case "$n" in *MultiMedia1*|*MM_UL*|*TX_CODEC_DMA_TX_3*) printf "%s: " "$n"; tr '\n' ' ' < "$d" 2>/dev/null | head -c 200; echo;; esac
done | head -20
sleep 0.2
wait
cat /tmp/arec_d3.log
M=$(dmesg | wc -l); echo "N=$N M=$M"
[ "$M" -gt "$N" ] && dmesg | tail -n +$((N+1)) | tail -40
