#!/bin/sh
# 抓取 TX 录音期间的关键寄存器，同时跑 arecord
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1

( arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=192000 -d 3 /tmp/rec2.wav >/tmp/arec2.log 2>&1 ) &
ARPID=$!
for i in 1 2 3 4 5 6 7 8 9 10; do
	usleep 150000 2>/dev/null || sleep 0.15
	M=$(grep -E '^0x1(1|2)2[048c]:' /sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers | tr '\n' ' ')
	S=$(grep -E '0x1(1|2)2[048c]:|^0x1124:|^0x1224:' /sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers | tr '\n' ' ')
	SL=$(sed -n '/^DP2$/,/^DP3$/p' /sys/kernel/debug/soundwire/master-3-0/sdw:3:0:0217:010a:00:3/registers | grep -E '^(220|222|224|226|230|232|234|236)[[:space:]]' | tr '\n' ' ')
	echo "t$i: $S"
	echo "    slave: $SL"
done
wait $ARPID
echo "--- arecord ---"
cat /tmp/arec2.log
echo "--- dmesg tail ---"
dmesg | tail -25
