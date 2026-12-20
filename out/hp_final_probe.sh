#!/bin/sh
LOG=/tmp/hp_probe.log
: > $LOG
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
MST=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
SLV=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
[ -f "$REG" ] || REG=$(ls /sys/kernel/debug/regmap/*wcd937x_csr/registers 2>/dev/null | head -1)
echo "REG=$REG" >> $LOG
echo "=== cards ===" >> $LOG
cat /proc/asound/cards >> $LOG 2>&1
echo "=== dt cs35l41? ===" >> $LOG
grep -il 'cs35l41' /proc/device-tree/*/*/*/* 2>/dev/null | head >> $LOG 2>&1
find /proc/device-tree -name '*cs35l41*' 2>/dev/null | head >> $LOG 2>&1
echo "=== dmesg tail ===" >> $LOG
dmesg | grep -iE 'wcd|swr|q6afe|q6adm|q6asm' | tail -20 >> $LOG 2>&1

cat > /tmp/gw.py <<'PYEOF'
import wave, struct, math
w = wave.open('/tmp/hp.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*20):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PYEOF
python3 /tmp/gw.py
# vendor exact headphones path (ULP default mode per mixer_paths_lagoonqrd.xml)
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_ULP' >/dev/null 2>&1
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null 2>&1
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null 2>&1
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null 2>&1
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1' >/dev/null 2>&1
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null 2>&1
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT' >/dev/null 2>&1
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHL Volume' 0 >/dev/null 2>&1
amixer -c 0 cset name='HPHR Volume' 0 >/dev/null 2>&1
amixer -c 0 cset name='RX_RX0 Digital Volume' 100 >/dev/null 2>&1
amixer -c 0 cset name='RX_RX1 Digital Volume' 100 >/dev/null 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null 2>&1
echo "=== HPH Mode ===" >> $LOG
amixer -c 0 cget name='RX HPH Mode' >> $LOG 2>&1
aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap.log 2>&1 &
P=$!
sleep 5
echo "=== pcm ===" >> $LOG
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status >> $LOG 2>&1
echo "=== codec key regs ===" >> $LOG
grep -E '^(3001|3008|3009|30d1|30d3|30d6|30dd|30bf|30a4|3082|3083|3084|30d0|30b7|3446|3447|344e|344f|3450|3451|3452|3465|3466):' "$REG" | sed 's/^/codec /' >> $LOG 2>&1
echo "=== classh/ana (regmap path guess) ===" >> $LOG
ls /sys/kernel/debug/regmap/ >> $LOG 2>&1
echo "=== master dp1 ===" >> $LOG
grep -E '^0x1(124|128|134|164|174):' "$MST" >> $LOG 2>&1
echo "=== slave DP1 ===" >> $LOG
sed -n '/^DP1$/,/^DP2$/p' "$SLV" | head -25 >> $LOG 2>&1
sleep 15; wait $P
cat /tmp/ap.log >> $LOG 2>&1
echo "=== DONE ===" >> $LOG
cat $LOG
