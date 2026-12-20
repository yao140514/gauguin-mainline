#!/bin/sh
echo "=== uname ==="; uname -a; uptime
echo "=== dmesg audio so far ==="
dmesg | grep -iE 'q6|asoc|apr|swr|txmacro|wcd937' | tail -30
echo "=== controls state ==="
for c in 'RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 'MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 'ADC2_MIXER Switch' 'ADC2 MUX' 'TX DEC1 MUX' 'TX SMIC MUX1' 'TX_AIF1_CAP Mixer DEC1'; do
  printf "%-45s : " "$c"
  amixer -c 0 cget name="$c" 2>/dev/null | sed -n 's/^  : values=//p' | head -1
done
echo "=== pcm status ==="
for f in /proc/asound/card0/pcm0p/sub0/status /proc/asound/card0/pcm0c/sub0/status; do echo "-- $f"; cat $f 2>&1; done
echo "=== set TX path ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
amixer -c 0 cget name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 2>/dev/null | tail -1
echo "=== enable dyndbg ==="
D=/sys/kernel/debug/dynamic_debug/control
if [ -e $D ]; then
  for f in q6adm.c q6routing.c q6asm-dai.c q6asm.c q6afe.c q6afe-dai.c; do echo "file $f +p" > $D 2>/dev/null; done
  echo dyndbg-ok
fi
N=$(dmesg | wc -l)
echo "N=$N"
echo "=== arecord 2s ==="
timeout 8 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 2 /tmp/rec1.wav >/tmp/arec1.log 2>&1
echo "rc=$?"
cat /tmp/arec1.log
ls -l /tmp/rec1.wav 2>/dev/null
echo "=== dmesg new lines ==="
M=$(dmesg | wc -l)
echo "M=$M"
dmesg | tail -n +$((N+1)) | tail -120
echo "=== disable dyndbg ==="
if [ -e $D ]; then
  for f in q6adm.c q6routing.c q6asm-dai.c q6asm.c q6afe.c q6afe-dai.c; do echo "file $f -p" > $D 2>/dev/null; done
fi
