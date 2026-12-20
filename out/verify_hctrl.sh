#!/bin/sh
LOG=/tmp/verify_hctrl.log
: > $LOG
MST=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
SLV=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers

echo "=== kernel ===" >> $LOG
uname -rv >> $LOG

echo "=== STEP1 EAR (handset) ===" >> $LOG
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_NORMAL' >> $LOG 2>&1
for c in 'HPHR Switch' 'HPHL_RDAC Switch' 'HPHR_RDAC Switch' 'HPHL_COMP Switch' 'HPHR_COMP Switch'; do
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

aplay -D hw:0,0 /tmp/hp.wav >/tmp/v1.log 2>&1 &
P1=$!
sleep 4
echo "--- EAR playing: master port1/port2 ---" >> $LOG
grep -E '^0x1(124|134|164|174|224|234|264|274):' "$MST" >> $LOG 2>&1
echo "--- EAR playing: slave DP1/DP2 ---" >> $LOG
sed -n '/^DP1/,/^DP3/p' "$SLV" | grep -E '^DP|^(1|2)[0-9a-f][0-9a-f]\t' >> $LOG 2>&1
echo "--- EAR playing: codec ---" >> $LOG
grep -E '^(3008|3009|300a|300b|340d|340e|3450):' "$REG" >> $LOG 2>&1
sleep 8
wait $P1

echo "=== STEP2 HPH (headphone) ===" >> $LOG
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_HIFI' >> $LOG 2>&1
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >> $LOG 2>&1
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1' >> $LOG 2>&1
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT' >> $LOG 2>&1
amixer -c 0 cset name='HPHL Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='HPHR Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='RX_RX1 Digital Volume' 84 >> $LOG 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >> $LOG 2>&1

aplay -D hw:0,0 /tmp/hp.wav >/tmp/v2.log 2>&1 &
P2=$!
sleep 4
echo "--- HPH playing: master port1/port2 ---" >> $LOG
grep -E '^0x1(124|134|164|174|224|234|264|274):' "$MST" >> $LOG 2>&1
echo "--- HPH playing: slave DP1/DP2 ---" >> $LOG
sed -n '/^DP1/,/^DP3/p' "$SLV" | grep -E '^DP|^(1|2)[0-9a-f][0-9a-f]\t' >> $LOG 2>&1
echo "--- HPH playing: codec ---" >> $LOG
grep -E '^(3008|3009|300a|300b|340d|340e|3450):' "$REG" >> $LOG 2>&1
sleep 8
wait $P2

echo "=== dmesg SWRTP ===" >> $LOG
dmesg | grep -E 'SWRTP' | tail -30 >> $LOG 2>&1
echo "=== dmesg tail ===" >> $LOG
dmesg | tail -20 >> $LOG 2>&1
echo "=== DONE ===" >> $LOG
