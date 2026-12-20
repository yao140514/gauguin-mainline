#!/bin/sh
LOG=/tmp/ear.log
: > $LOG

echo "=== reset & set EAR handset path ===" >> $LOG
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_NORMAL' >> $LOG 2>&1
for c in 'HPHR Switch' 'HPHL Switch' 'HPHL_RDAC Switch' 'HPHR_RDAC Switch' 'HPHL_COMP Switch' 'HPHR_COMP Switch'; do
	amixer -c 0 cset name="$c" 0 >> $LOG 2>&1
done
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >> $LOG 2>&1
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >> $LOG 2>&1
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >> $LOG 2>&1
amixer -c 0 cset name='RX_EAR Mode Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='RDAC3_MUX' 'RX1' >> $LOG 2>&1
amixer -c 0 cset name='EAR_RDAC Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='CLSH PA Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='EAR_PA Volume' 0 >> $LOG 2>&1
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >> $LOG 2>&1
amixer -c 0 cset name='HPHL Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >> $LOG 2>&1

echo "=== verify controls ===" >> $LOG
for c in 'CLSH PA Switch' 'EAR_RDAC Switch' 'RDAC3_MUX' 'RX_EAR Mode Switch' 'HPHL Switch' 'RX HPH Mode'; do
	amixer -c 0 cget name="$c" >> $LOG 2>&1
done

echo "=== play ===" >> $LOG
aplay -D hw:0,0 /tmp/hp.wav >/tmp/ear_ap.log 2>&1 &
APPID=$!
sleep 4

echo "=== slave DP1/DP2 while playing ===" >> $LOG
sed -n '/^DP1/,/^DP3/p' /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers >> $LOG 2>&1

echo "=== master port1/port2 while playing ===" >> $LOG
grep -E '^0x1(124|134|224|234|264):' /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers >> $LOG 2>&1

echo "=== codec ana ===" >> $LOG
grep -E '^(3008|3009|300a|300b|340d|340e|3450):' /sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers >> $LOG 2>&1

sleep 11
wait $APPID
echo "=== aplay ===" >> $LOG
cat /tmp/ear_ap.log >> $LOG
echo "=== DONE ===" >> $LOG
