#!/bin/sh
LOG=/tmp/hp139.log
: > $LOG
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers

cat > /tmp/gw.py <<'PYEOF'
import wave, struct, math
w = wave.open('/tmp/hp.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*30):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PYEOF
python3 /tmp/gw.py

{
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_ULP'
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB'
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB'
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0'
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1'
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT'
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT'
amixer -c 0 cset name='RX_COMP1 Switch' 0
amixer -c 0 cset name='RX_COMP2 Switch' 0
amixer -c 0 cset name='HPHL_COMP Switch' 0
amixer -c 0 cset name='HPHR_COMP Switch' 0
amixer -c 0 cset name='HPHL_RDAC Switch' 1
amixer -c 0 cset name='HPHR_RDAC Switch' 1
amixer -c 0 cset name='HPHL Switch' 1
amixer -c 0 cset name='HPHR Switch' 1
amixer -c 0 cset name='HPHL Volume' 0
amixer -c 0 cset name='HPHR Volume' 0
amixer -c 0 cset name='RX_RX0 Digital Volume' 84
amixer -c 0 cset name='RX_RX1 Digital Volume' 84
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1
} >> $LOG 2>&1

aplay -D hw:0,0 /tmp/hp.wav >/tmp/apf.log 2>&1 &
P=$!
sleep 5
echo "=== status ===" >> $LOG
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status >> $LOG 2>&1
echo "=== codec ===" >> $LOG
grep -E '^(3008|3009|30d3|30d6|344e|3465|3466|346c|346f|3414):' "$REG" >> $LOG 2>&1
echo "=== aplay ===" >> $LOG
cat /tmp/apf.log >> $LOG 2>&1
sleep 25
wait $P
echo "=== dmesg ===" >> $LOG
dmesg | grep -iE 'clash|parity|underflow|WCDHWP' | tail -15 >> $LOG 2>&1
echo DONE >> $LOG
cat $LOG
