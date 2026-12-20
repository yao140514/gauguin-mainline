#!/bin/sh
dmesg -C >/dev/null 2>&1 || true

amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0
amixer -c 0 cset name='ADC3 Switch' 0
amixer -c 0 cset name='ADC3_MIXER Switch' 0
amixer -c 0 cset name='ADC2 MUX' 'INP3'
amixer -c 0 cset name='ADC2_MIXER Switch' 1
amixer -c 0 cset name='ADC2 Switch' 1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC'
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2'
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1

echo "=== codec regs before record (3008/3009) ==="
R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
for a in 3008 3009 30d3 30d6 344e 3465 3466; do grep -i "^$a:" "$R"; done

echo "=== arecord mono ==="
arecord -D hw:0,0 -f S16_LE -r 48000 -c 1 --buffer-size=32000 -d 1 /tmp/rec_g.wav
echo "rc=$?"

echo "=== codec regs after record ==="
for a in 3008 3009 30d3 30d6 344e 3465 3466; do grep -i "^$a:" "$R"; done

echo "=== full dmesg ==="
dmesg
echo DONE
