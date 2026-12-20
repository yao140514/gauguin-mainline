#!/bin/sh
for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do kill -STOP "$p" 2>/dev/null; done
done

R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
M=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
C=/sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers
S=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers

cat > /tmp/gw.py <<'PYEOF'
import wave, struct, math
w = wave.open('/tmp/hp.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*10):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PYEOF
python3 /tmp/gw.py

dmesg -C >/dev/null 2>&1 || true
cat $R > /tmp/wcd_idle.txt 2>/dev/null
cat $M > /tmp/swr1_idle.txt 2>/dev/null
cat $C > /tmp/rxmacro_idle.txt 2>/dev/null
cat $S > /tmp/slv_idle.txt 2>/dev/null

aplay -D hw:0,0 /tmp/hp.wav >/tmp/apf.log 2>&1 &
P=$!
sleep 3
cat $R > /tmp/wcd_play.txt 2>/dev/null
cat $M > /tmp/swr1_play.txt 2>/dev/null
cat $C > /tmp/rxmacro_play.txt 2>/dev/null
cat $S > /tmp/slv_play.txt 2>/dev/null
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status > /tmp/pcm_play.txt 2>/dev/null
sleep 1
wait $P
cat /tmp/apf.log >> /tmp/pcm_play.txt
dmesg > /tmp/dmesg_play.txt

for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
wc -l /tmp/wcd_idle.txt /tmp/wcd_play.txt /tmp/swr1_idle.txt /tmp/swr1_play.txt /tmp/rxmacro_idle.txt /tmp/rxmacro_play.txt /tmp/slv_idle.txt /tmp/slv_play.txt
echo PLAY_DONE
