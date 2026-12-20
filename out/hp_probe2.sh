#!/bin/sh
LOG=/tmp/hp2.log
: > $LOG
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
MST=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
SLV=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
cat > /tmp/gw.py <<'PYEOF'
import wave, struct, math
w = wave.open('/tmp/hp.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*15):
    v=int(12000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PYEOF
python3 /tmp/gw.py
{
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_ULP'
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB'
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1'
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT'
amixer -c 0 cset name='HPHL Switch' 1
amixer -c 0 cset name='HPHR Switch' 1
amixer -c 0 cset name='HPHL_RDAC Switch' 1
amixer -c 0 cset name='HPHR_RDAC Switch' 1
amixer -c 0 cset name='RX_RX1 Digital Volume' 100
amixer -c 0 cset name='HPHL Volume' 0
amixer -c 0 cset name='HPHR Volume' 0
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1
} >> $LOG 2>&1
aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap2.log 2>&1 &
P=$!
sleep 4
echo "=== status ===" >> $LOG
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status >> $LOG 2>&1
echo "=== codec ===" >> $LOG
grep -E '^(3001|3008|3009|30d1|30d3|30d6|30dd|30bf|30a4|3082|3083|3084|30b7|344e|3465|3466):' "$REG" | sed 's/^/codec /' >> $LOG 2>&1
echo "=== master ===" >> $LOG
grep -E '^0x1(124|128|134|164|174):' "$MST" >> $LOG 2>&1
echo "=== slave DP1 ===" >> $LOG
sed -n '/^DP1$/,/^DP2$/p' "$SLV" | sed -n '1,25p' >> $LOG 2>&1
echo "=== dapm ===" >> $LOG
DP=$(ls -d /sys/kernel/debug/asoc/*/dapm/* 2>/dev/null | head -50)
grep -hE 'HPH|RX1|RDAC1|WCD|CLSH' /sys/kernel/debug/asoc/*/dapm/* 2>/dev/null | grep -E "On|Off" | grep -iE 'hph|rx1|rdac1|cls|ear' | head -40 >> $LOG 2>&1
sleep 12; wait $P
echo "=== aplay ===" >> $LOG
cat /tmp/ap2.log >> $LOG 2>&1
echo DONE >> $LOG
cat $LOG
