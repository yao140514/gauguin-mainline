#!/bin/sh
LOG=/tmp/txdiag.log
: > $LOG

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
sleep 0.6

MST=/sys/kernel/debug/soundwire/master-1-0/qualcomm-sdw/qualcomm-registers
SLV=/sys/kernel/debug/soundwire/master-1-0/sdw:1:0:0217:010a:00:3/registers

echo "=== soundwire debugfs dirs ===" >> $LOG
ls /sys/kernel/debug/soundwire/ >> $LOG 2>&1
ls /sys/kernel/debug/soundwire/master-*/ 2>/dev/null >> $LOG 2>&1
ls /sys/kernel/debug/soundwire/master-*/qualcomm-sdw/ 2>/dev/null >> $LOG 2>&1

for d in /sys/kernel/debug/soundwire/master-*; do
	echo "### $d" >> $LOG
	ls $d >> $LOG 2>&1
	for f in $d/qualcomm-sdw/qualcomm-registers; do
		[ -e "$f" ] || continue
		echo "--- $f port2 regs ---" >> $LOG
		grep -E '^0x12[2-7][0-9a-f]:' "$f" >> $LOG 2>&1
	done
	for f in $d/sdw:*; do
		[ -d "$f" ] || continue
		echo "--- $f DP2 ---" >> $LOG
		sed -n '/^DP2$/,/^DP3$/p' "$f/registers" 2>/dev/null | head -40 >> $LOG 2>&1
	done
done

echo "=== dmesg ===" >> $LOG
dmesg | tail -25 >> $LOG 2>&1
wait $AR
echo "=== arecord ===" >> $LOG
cat /tmp/arec.log >> $LOG 2>&1
echo DONE >> $LOG
cat $LOG
