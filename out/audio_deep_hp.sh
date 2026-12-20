#!/bin/sh
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
RXM=/sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers
SLV=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
MST=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers

echo "=== STEP0 kernel ==="
uname -rv

echo "=== STEP1 regmap exist ==="
ls -l "$REG" "$RXM" "$SLV" "$MST" 2>&1 | sed 's/  */ /g'

echo "=== STEP2 gen wav ==="
python3 - <<'PYEOF'
import wave, struct, math
w = wave.open('/tmp/hp.wav', 'wb')
w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
n = 48000 * 14
fr = bytearray()
for i in range(n):
    v = int(12000 * math.sin(2 * math.pi * 440 * i / 48000))
    fr += struct.pack('<hh', v, v)
w.writeframes(bytes(fr)); w.close()
print("wav ok")
PYEOF

echo "=== STEP3 ctl list (HPH/codec related) ==="
amixer -c 0 scontrols 2>&1 | grep -iE "HPH|EAR|CLSH|RX_RX|Digital Volume|HPH Mode|RX_MACRO|INT._1|INT. DEM" | head -80

echo "=== STEP4 set HPH path ==="
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_HIFI' 2>&1 | tail -1
amixer -c 0 cset name='HPHL_COMP Switch' 0 2>&1 | tail -1
amixer -c 0 cset name='HPHR_COMP Switch' 0 2>&1 | tail -1
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' 2>&1 | tail -1
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1' 2>&1 | tail -1
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT' 2>&1 | tail -1
amixer -c 0 cset name='HPHL Switch' 1 2>&1 | tail -1
amixer -c 0 cset name='HPHR Switch' 1 2>&1 | tail -1
amixer -c 0 cset name='HPHL_RDAC Switch' 1 2>&1 | tail -1
amixer -c 0 cset name='HPHR_RDAC Switch' 1 2>&1 | tail -1
amixer -c 0 cset name='RX_RX1 Digital Volume' 84 2>&1 | tail -1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 2>&1 | tail -1

echo "=== STEP5 play in background ==="
aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap.log 2>&1 &
APPID=$!
sleep 3

echo "--- pcm status ---"
cat /proc/asound/card0/pcm0p/sub0/status 2>&1 | head -20

echo "--- codec 3000-30FF ---"
sed -n '/^30/p' "$REG" 2>/dev/null | head -160

echo "--- codec 3400-34FF ---"
sed -n '/^34/p' "$REG" 2>/dev/null | head -160

echo "--- rxmacro 400-4FF ---"
sed -n '/^4/p' "$RXM" 2>/dev/null | head -120

echo "--- rxmacro 000-2FF ---"
sed -n '/^0/p;/^1/p;/^2/p' "$RXM" 2>/dev/null | head -160

echo "--- slave regs ---"
cat "$SLV" 2>/dev/null | head -100

echo "--- master regs ---"
cat "$MST" 2>/dev/null | head -100

sleep 12
wait $APPID
echo "--- aplay log ---"
cat /tmp/ap.log
echo "=== DONE ==="
