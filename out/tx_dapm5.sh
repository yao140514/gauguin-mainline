#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== set TX-only ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
echo "=== arecord bg, sample status ==="
( timeout 8 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --period-size=48000 --buffer-size=192000 -d 3 /tmp/rec_d5.wav >/tmp/arec_d5.log 2>&1 ) &
for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do
  S=$(head -2 /proc/asound/card0/pcm0c/sub0/status 2>/dev/null | tr '\n' ' ')
  case "$S" in *RUNNING*|*PREPARED*) echo "i=$i $S"; break;; esac
  echo "i=$i $S"
  sleep 0.01
done
echo "--- widget states snapshot ---"
for w in "TX_AIF1 CAP" "TX_AIF1_CAP Mixer" "TX DEC1 MUX" "TX SMIC MUX1" "TX SWR_ADC2" "TX_SWR_CLK"; do
  printf "txmacro %-20s: " "$w"; head -c 90 "$CARD/3220000.txmacro/dapm/$w" 2>&1 | tr '\n' ' '; echo
done
for w in "ADC2_MIXER" "ADC2_OUTPUT" "MIC BIAS3" "MIC BIAS2" "WCD AIF Capture"; do
  printf "codec %-20s: " "$w"; head -c 90 "$CARD/audio-codec-0/dapm/$w" 2>&1 | tr '\n' ' '; echo
done
for w in "MultiMedia1 Mixer"; do
  printf "routing %-18s: " "$w"; head -c 110 "$CARD/3000000.remoteproc:glink-edge:apr:service@8:routing/dapm/$w" 2>&1 | tr '\n' ' '; echo
done
for w in "TX_CODEC_DMA_TX_3" "TX_CODEC_DMA_TX_3 Capture"; do
  printf "afedai %-22s: " "$w"; head -c 110 "$CARD/3000000.remoteproc:glink-edge:apr:service@4:dais/dapm/$w" 2>&1 | tr '\n' ' '; echo
done
echo "--- swr2 dapm dir ---"
ls "$CARD/3230000.soundwire/dapm" | head
wait
cat /tmp/arec_d5.log
