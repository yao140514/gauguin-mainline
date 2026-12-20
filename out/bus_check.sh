#!/bin/sh
LOG=/tmp/bus.log
: > $LOG
MST=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
SLV=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers

amixer -c 0 cset name='RX HPH Mode' 'CLS_H_HIFI' >/dev/null 2>&1
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null 2>&1
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='RX_RX1 Digital Volume' 84 >/dev/null 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null 2>&1

aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap4.log 2>&1 &
P=$!
sleep 3

echo "=== pcm status ===" >> $LOG
cat /proc/asound/card0/pcm0p/sub0/status >> $LOG 2>&1
echo "=== aplay log ===" >> $LOG
cat /tmp/ap4.log >> $LOG 2>&1
echo "=== master MCP/BUS region 0x000-0x1060 ===" >> $LOG
sed -n '/^0x0[0-9a-f][0-9a-f]:/p;/^0x1[0-9a-f][0-9a-f]:/p' "$MST" | head -70 >> $LOG 2>&1
echo "=== master DP ports ===" >> $LOG
grep -E '^0x1(124|128|12c|130|134|138|13c|164|168|16c|170|174|178|17c):' "$MST" >> $LOG 2>&1
echo "=== slave DP1 ===" >> $LOG
sed -n '/^DP1$/,/^DP2$/p' "$SLV" >> $LOG 2>&1
echo "=== slave DP2 ===" >> $LOG
sed -n '/^DP2$/,/^DP3$/p' "$SLV" >> $LOG 2>&1
echo "=== codec key ===" >> $LOG
grep -E '^(3008|3009|300a|300b|340d|340e|340f|344e|3450|3465):' "$REG" >> $LOG 2>&1
sleep 11
wait $P
echo "=== aplay final ===" >> $LOG
cat /tmp/ap4.log >> $LOG 2>&1
echo "=== DONE ===" >> $LOG
