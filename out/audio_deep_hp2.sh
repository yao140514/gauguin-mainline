#!/bin/sh
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
RXM=/sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers
MST=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
LOG=/tmp/deep.log
: > $LOG

{
echo "=== ctl list full ==="
amixer -c 0 scontrols 2>&1

echo "=== set path ==="
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_HIFI'
amixer -c 0 cset name='HPHL_COMP Switch' 0
amixer -c 0 cset name='HPHR_COMP Switch' 0
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB'
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1'
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT'
amixer -c 0 cset name='HPHL Switch' 1
amixer -c 0 cset name='HPHR Switch' 1
amixer -c 0 cset name='HPHL_RDAC Switch' 1
amixer -c 0 cset name='HPHR_RDAC Switch' 1
amixer -c 0 cset name='RX_RX1 Digital Volume' 84
amixer -c 0 cset name='RX_RX0 Digital Volume' 84
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1
} >> $LOG 2>&1

aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap.log 2>&1 &
APPID=$!
sleep 3

{
echo "=== pcm status (playing) ==="
cat /proc/asound/card0/pcm0p/sub0/status
echo "=== codec 3000-30FF ==="
sed -n '/^30[0-9a-f][0-9a-f]:/p' "$REG"
echo "=== codec 3400-34FF ==="
sed -n '/^34[0-9a-f][0-9a-f]:/p' "$REG"
echo "=== codec 3500-35FF ==="
sed -n '/^35[0-9a-f][0-9a-f]:/p' "$REG"
echo "=== rxmacro 400-49F ==="
sed -n '/^4[0-9a-f][0-9a-f]:/p' "$RXM"
echo "=== rxmacro 200-2FF ==="
sed -n '/^2[0-9a-f][0-9a-f]:/p' "$RXM"
echo "=== master 0x1000-0x11FF ==="
sed -n '/^0x1[01][0-9a-f][0-9a-f]:/p' "$MST"
} >> $LOG 2>&1

sleep 12
wait $APPID
{
echo "=== aplay log ==="
cat /tmp/ap.log
echo "=== dmesg tail ==="
dmesg | tail -40
echo "=== DONE ==="
} >> $LOG 2>&1
