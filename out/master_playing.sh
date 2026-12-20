#!/bin/sh
MST=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
SLV=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
LOG=/tmp/playing.log
: > $LOG

amixer -c 0 cset name='RX HPH Mode' 'CLS_H_HIFI' >/dev/null 2>&1
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null 2>&1
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null 2>&1

aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap2.log 2>&1 &
APPID=$!
sleep 4

{
echo "=== PLAYING master 0x1100-0x11FF ==="
sed -n '/^0x11[0-9a-f][0-9a-f]:/p' "$MST"
echo "=== PLAYING master 0x1200-0x12FF ==="
sed -n '/^0x12[0-9a-f][0-9a-f]:/p' "$MST"
echo "=== PLAYING slave DP1 ==="
sed -n '/^DP1/,/^DP2/p' "$SLV"
echo "=== PLAYING slave DP2 ==="
sed -n '/^DP2/,/^DP3/p' "$SLV"
echo "=== pcm ==="
grep -E 'state|hw_ptr|avail' /proc/asound/card0/pcm0p/sub0/status
} >> $LOG 2>&1

sleep 10
wait $APPID
echo "=== aplay ===" >> $LOG
cat /tmp/ap2.log >> $LOG
echo "=== DONE ===" >> $LOG
