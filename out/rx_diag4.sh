#!/bin/sh
for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do kill -STOP "$p" 2>/dev/null; done
done

R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
M=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
C=/sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers
S=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers

# 确保 wav 存在（30s 440Hz；不存在则生成 12s）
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

dmesg -C >/dev/null 2>&1 || true
aplay -D hw:0,0 /tmp/hp.wav >/tmp/ap.log 2>&1 &
P=$!
sleep 3
cat $R > /tmp/wcd_play138.txt 2>/dev/null
cat $S > /tmp/slv_play138.txt 2>/dev/null
cat $C > /tmp/rxmacro_play138.txt 2>/dev/null
echo "=== play key regs ==="
grep -E '^(3008|3009|300a|300b|3098|30a4|30a8|30af|30be|30cb|30cd|30d1|30d2|30d3|30d6|3133|3136|3408|3409|340d|340e|340f|3465|3466|346c|346f|347f|3485):' $R
echo "=== swr1 port regs ==="
grep -iE '0x11(24|64)|0x12(24|64)|0x116[0-9a-f]|0x126[0-9a-f]|0x200:' $M | head -30
echo "=== pcm status ==="
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status
kill $P 2>/dev/null
wait $P 2>/dev/null
dmesg > /tmp/dmesg_138.txt
echo "=== dmesg errors ==="
grep -iE 'underflow|error|fail|clash|parity|WCDHWP' /tmp/dmesg_138.txt | head -20

for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo DONE
