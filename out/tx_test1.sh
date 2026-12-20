#!/bin/sh
echo "=== controls ADC/MIC/BIAS ==="
amixer -c 0 controls 2>/dev/null | grep -iE "ADC2_MIXER|MIC BIAS|TX_AIF1_CAP Mixer DEC1|MultiMedia1 Mixer TX_CODEC" | head -20
echo "=== clear RX mixer, set TX path ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 2>&1 | tail -1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' 2>&1 | tail -1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' 2>&1 | tail -1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 2>&1 | tail -1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 2>&1 | tail -1
amixer -c 0 cset name='ADC2 MUX' 'INP3' 2>&1 | tail -1
for n in "MIC BIAS1 Switch" "MIC BIAS2 Switch" "MIC BIAS3 Switch"; do amixer -c 0 cset name="$n" 1 2>&1 | tail -1; done
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 2>&1 | tail -1
echo "=== enable dyndbg ==="
if [ -e /sys/kernel/debug/dynamic_debug/control ]; then
  echo 'file q6adm.c +p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null && echo dbg-adm-ok
  echo 'file q6routing.c +p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null && echo dbg-routing-ok
  echo 'file q6asm-dai.c +p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null && echo dbg-asmdai-ok
  echo 'file q6asm.c +p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null && echo dbg-asm-ok
  echo 'file q6afe.c +p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null && echo dbg-afe-ok
  echo 'file q6afe-dai.c +p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null && echo dbg-afedai-ok
fi
N=$(dmesg | wc -l)
echo "MARK lines=$N"
echo "=== arecord 2s ==="
timeout 8 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 2 /tmp/rec_tx.wav >/tmp/arec_tx.log 2>&1
echo "rc=$?"
cat /tmp/arec_tx.log
ls -l /tmp/rec_tx.wav 2>/dev/null
echo "=== dmesg after arecord (new lines) ==="
dmesg | tail -n +$((N+1)) | tail -120
echo "=== disable dyndbg ==="
if [ -e /sys/kernel/debug/dynamic_debug/control ]; then
  echo 'file q6adm.c -p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null
  echo 'file q6routing.c -p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null
  echo 'file q6asm-dai.c -p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null
  echo 'file q6asm.c -p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null
  echo 'file q6afe.c -p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null
  echo 'file q6afe-dai.c -p' > /sys/kernel/debug/dynamic_debug/control 2>/dev/null
fi
