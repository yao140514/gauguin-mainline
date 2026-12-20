#!/bin/sh
for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do kill -STOP "$p" 2>/dev/null; done
done

R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
M=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
C=/sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers

if [ ! -f /tmp/hp.wav ]; then
python3 - <<'PY'
import wave, struct, math
w = wave.open('/tmp/hp.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*12):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PY
fi

aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap.log 2>&1 &
P=$!
sleep 3
echo "=== clk_summary rx/tx/macro/lpass/swr ==="
cat /sys/kernel/debug/clk/clk_summary | grep -iE 'rx|tx|macro|swr|lpass' | head -50
cat $C > /tmp/rxmacro_play2.txt 2>/dev/null
cat $M > /tmp/swr1_play2.txt 2>/dev/null
cat $R > /tmp/wcd_play2.txt 2>/dev/null
echo "=== rxmacro non-default key regs ==="
grep -iE '^(000|004|008|00c|03c|0a0|0a4|0c0|0c8|108|200|400|404|408|40c|410|414|418|41c|440|480|484|488|48c|490|494|498|49c|4c0|500|544):' $C
echo "=== swr1 global 0x0-0x30 ==="
head -25 $M
kill $P 2>/dev/null
wait $P 2>/dev/null

for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo DONE
