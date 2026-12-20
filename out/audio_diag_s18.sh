#!/bin/bash
B="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX_EAR Mode Switch' 1 >/dev/null
amixer -c 0 cset name='RDAC3_MUX' 'RX1' >/dev/null
amixer -c 0 cset name='EAR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='EAR_PA Volume' 0 >/dev/null
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX0 Mix Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null
aplay -D hw:0,0 /tmp/t5.wav >/dev/null 2>&1 &
AP=$!
sleep 1.0
echo "=== rxmacro widgets (relevant) ==="
for f in "$B"/3200000.rxmacro/dapm/*; do
  n=$(basename "$f")
  case "$n" in *RX*|*HPH*|*AUX*|*IIR*|*SRC*|*MCLK*) echo "$n => $(head -1 "$f")";; esac
done
echo
echo "=== codec-0 widgets (relevant) ==="
for f in "$B"/audio-codec-0/dapm/*; do
  n=$(basename "$f")
  case "$n" in *RX*|*EAR*|*RDAC*|*AIF*|*HPH*|*IN1*|*CLS*|*VDD*|*PGA*) echo "$n => $(head -1 "$f")";; esac
done
wait $AP
