#!/bin/sh
LOG=/tmp/txfull.log
: > $LOG
dmesg -C >/dev/null 2>&1 || true

amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >> $LOG 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >> $LOG 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >> $LOG 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >> $LOG 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >> $LOG 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >> $LOG 2>&1

echo "=== arecord ===" >> $LOG
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=192000 -d 2 /tmp/rec.wav >> $LOG 2>&1
echo "arecord rc=$?" >> $LOG

echo "=== dmesg full ===" >> $LOG
dmesg >> $LOG 2>&1

echo "=== dmesg filtered ==="
grep -iE 'soundwire|swr|wcd937|asoc|qcom-q6|q6asm|q6afe|q6adm|q6routing|apr|adsp|pcm|error|fail|clsh|underflow' /tmp/txfull.log | tail -120
echo "=== arecord ==="
grep -A3 '=== arecord ===' /tmp/txfull.log
echo DONE
