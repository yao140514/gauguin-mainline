#!/bin/sh
LOG=/tmp/hphreg.log
: > $LOG
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
RXM=/sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers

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

amixer -c 0 cset name='RX HPH Mode' 'CLS_H_HIFI' >/dev/null 2>&1
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null 2>&1
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='RX_RX1 Digital Volume' 124 >/dev/null 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null 2>&1

aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap7.log 2>&1 &
P=$!
sleep 5

echo "=== pcm ===" >> $LOG
cat /proc/asound/card0/pcm0p/sub0/status >> $LOG 2>&1
echo "=== codec 30C0-30FF ===" >> $LOG
sed -n '/^30[c-f][0-9a-f]:/p' "$REG" >> $LOG 2>&1
echo "=== codec 3008-3020 ===" >> $LOG
sed -n '/^300[8-9a-f]:/p;/^301[0-9a-f]:/p;/^302[0-9a-f]:/p' "$REG" >> $LOG 2>&1
echo "=== rxmacro 400-4FF ===" >> $LOG
sed -n '/^4[0-9a-f][0-9a-f]:/p' "$RXM" >> $LOG 2>&1
sleep 26
wait $P
echo "=== aplay ===" >> $LOG
cat /tmp/ap7.log >> $LOG 2>&1
echo "=== DONE ===" >> $LOG
