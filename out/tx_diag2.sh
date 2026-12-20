#!/bin/sh
LOG=/tmp/txdiag2.log
: > $LOG
MST=/sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers
SLV=/sys/kernel/debug/soundwire/master-3-0/sdw:3:0:0217:010a:00:3/registers

amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1

arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=192000 -d 3 /tmp/rec.wav >/tmp/arec.log 2>&1 &
AR=$!

for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
	printf "t%d " "$i" >> $LOG
	grep -E '^0x1224:' "$MST" 2>/dev/null | tr -d '\n' >> $LOG
	printf " | " >> $LOG
	grep -E '^0x1264:' "$MST" 2>/dev/null | tr -d '\n' >> $LOG
	printf " | " >> $LOG
	awk -F'\t' '/^220\t|^222\t|^224\t|^226\t|^230\t|^232\t|^236\t/ {printf "%s=%s ", $1, $2}' "$SLV" 2>/dev/null >> $LOG
	echo "" >> $LOG
	usleep 100000 2>/dev/null || sleep 0.1
done

wait $AR 2>/dev/null
echo "arecord done" >> $LOG
cat /tmp/arec.log >> $LOG 2>&1
cat $LOG
