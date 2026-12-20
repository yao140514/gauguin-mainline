#!/bin/sh
echo "=== before: relevant mixer values ==="
for c in 'RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 'MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 'ADC2_MIXER Switch' 'ADC2 MUX' 'TX DEC1 MUX' 'TX SMIC MUX1' 'TX_AIF1_CAP Mixer DEC1'; do
  printf "%-45s : " "$c"
  amixer -c 0 cget name="$c" 2>/dev/null | sed -n 's/^  : values=//p' | head -1
done
echo "=== set TX path (correct control name) ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 2>&1 | tail -1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 2>&1 | tail -1
amixer -c 0 cset name='ADC2 MUX' 'INP3' 2>&1 | tail -1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' 2>&1 | tail -1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' 2>&1 | tail -1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 2>&1 | tail -1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 2>&1 | tail -1
echo "=== after set ==="
amixer -c 0 cget name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 2>/dev/null | tail -1
echo "=== enable dyndbg ==="
D=/sys/kernel/debug/dynamic_debug/control
if [ -e $D ]; then
  for f in q6adm.c q6routing.c q6asm-dai.c q6asm.c q6afe.c q6afe-dai.c; do
    echo "file $f +p" > $D 2>/dev/null && echo "dbg $f ok"
  done
else
  echo "no dynamic_debug control"
fi
N=$(dmesg | wc -l)
echo "MARK lines=$N"
echo "=== arecord 2s ==="
timeout 8 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 2 /tmp/rec_tx.wav >/tmp/arec_tx.log 2>&1
echo "rc=$?"
cat /tmp/arec_tx.log
ls -l /tmp/rec_tx.wav 2>/dev/null
echo "=== dapm after arecord (txmacro/codec/routing) ==="
for comp in 'Xiaomi Redmi Note 9 Pro 5G/3220000.txmacro/dapm' 'Xiaomi Redmi Note 9 Pro 5G/3230000.soundwire/dapm' 'Xiaomi Redmi Note 9 Pro 5G/audio-codec-0/dapm' 'Xiaomi Redmi Note 9 Pro 5G/3000000.remoteproc:glink-edge:apr:service@8:routing/dapm' 'Xiaomi Redmi Note 9 Pro 5G/3000000.remoteproc:glink-edge:apr:service@4:dais/dapm'; do
  echo "--- $comp"
  grep -iE 'TX|ADC|DEC|SWR|AMIC|MIC|MM_UL|Capture|CODEC_DMA_TX_3' "/sys/kernel/debug/asoc/$comp" 2>/dev/null | head -40
done
echo "=== dmesg new lines ==="
dmesg | tail -n +$((N+1)) | grep -viE 'ath10k|drm|panel|msm_dsi|novatek' | tail -160
echo "=== disable dyndbg ==="
if [ -e $D ]; then
  for f in q6adm.c q6routing.c q6asm-dai.c q6asm.c q6afe.c q6afe-dai.c; do
    echo "file $f -p" > $D 2>/dev/null
  done
fi
