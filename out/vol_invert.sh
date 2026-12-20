#!/bin/sh
LOG=/tmp/vol2.log
: > $LOG
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers

cat > /tmp/genwav.py <<'PYEOF'
import wave, struct, math
w = wave.open('/tmp/hp.wav', 'wb')
w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
n = 48000 * 30
fr = bytearray()
for i in range(n):
    v = int(16000 * math.sin(2 * math.pi * 440 * i / 48000))
    fr += struct.pack('<hh', v, v)
w.writeframes(bytes(fr)); w.close()
PYEOF
python3 /tmp/genwav.py >> $LOG 2>&1

amixer -c 0 cset name='RX HPH Mode' 'CLS_H_HIFI' >> $LOG 2>&1
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >> $LOG 2>&1
amixer -c 0 cset name='HPHL Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='HPHR Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='HPHL Volume' 0 >> $LOG 2>&1
amixer -c 0 cset name='HPHR Volume' 0 >> $LOG 2>&1
amixer -c 0 cset name='RX_RX1 Digital Volume' 124 >> $LOG 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >> $LOG 2>&1

echo "=== cget ===" >> $LOG
amixer -c 0 cget name='HPHL Volume' >> $LOG 2>&1
amixer -c 0 cget name='HPHR Volume' >> $LOG 2>&1

echo "=== play ===" >> $LOG
aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap8.log 2>&1 &
P=$!
sleep 5
echo "=== pcm ===" >> $LOG
cat /proc/asound/card0/pcm0p/sub0/status >> $LOG 2>&1
echo "=== regs ===" >> $LOG
grep -E '^(3008|3009|300a|30d3|30d6|30df|30e0|344e):' "$REG" >> $LOG 2>&1
sleep 26
wait $P
echo "=== aplay ===" >> $LOG
cat /tmp/ap8.log >> $LOG 2>&1
echo "=== DONE ===" >> $LOG
