#!/bin/sh
LOG=/tmp/bus2.log
: > $LOG
MST=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
SLV=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers

cat > /tmp/genwav.py <<'PYEOF'
import wave, struct, math
w = wave.open('/tmp/hp.wav', 'wb')
w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
n = 48000 * 30
fr = bytearray()
for i in range(n):
    v = int(14000 * math.sin(2 * math.pi * 440 * i / 48000))
    fr += struct.pack('<hh', v, v)
w.writeframes(bytes(fr)); w.close()
print("wav ok")
PYEOF
python3 /tmp/genwav.py >> $LOG 2>&1
ls -l /tmp/hp.wav >> $LOG 2>&1

echo "=== set HPH path ===" >> $LOG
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

echo "=== play ===" >> $LOG
aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap5.log 2>&1 &
P=$!
sleep 5

echo "=== pcm status ===" >> $LOG
cat /proc/asound/card0/pcm0p/sub0/status >> $LOG 2>&1
echo "=== aplay ===" >> $LOG
cat /tmp/ap5.log >> $LOG 2>&1
echo "=== master bus ctrl ===" >> $LOG
grep -E '^0x104[0-9a-f]:|^0x1090:' "$MST" >> $LOG 2>&1
echo "=== master DP1 ===" >> $LOG
grep -E '^0x1(124|128|12c|130|134|138|13c|164|168|16c|170|174|178|17c):' "$MST" >> $LOG 2>&1
echo "=== slave DP1 ===" >> $LOG
sed -n '/^DP1$/,/^DP2$/p' "$SLV" >> $LOG 2>&1
echo "=== codec ===" >> $LOG
grep -E '^(3008|3009|300a|300b|340d|340e|340f|344e|3450|3465):' "$REG" >> $LOG 2>&1

sleep 26
wait $P
echo "=== aplay final ===" >> $LOG
cat /tmp/ap5.log >> $LOG 2>&1
echo "=== DONE ===" >> $LOG
