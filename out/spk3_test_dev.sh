#!/bin/sh
# CS35L41 扬声器 + TERTIARY MI2S2 上机验证（新内核启动后执行）
echo "=== uname ==="; uname -a; uptime
echo "=== dmesg cs35l41 ==="; dmesg | grep -iE "cs35l|cs_dsp|wm_adsp|adsp" | head -50
echo "=== i2c7 ==="; ls -l /sys/bus/i2c/devices/ 2>/dev/null | grep -E "i2c-7|7-0040"; ls /sys/bus/i2c/devices/7-0040/ 2>&1 | head -20
echo "=== regmap list ==="; ls /sys/kernel/debug/regmap/ 2>&1
if [ -f /sys/kernel/debug/regmap/7-0040/registers ]; then
  echo "--- regmap 7-0040 head"; head -8 /sys/kernel/debug/regmap/7-0040/registers
fi
echo "=== card ==="; cat /proc/asound/cards; aplay -l 2>&1 | head -10
echo "=== dmesg snd errors ==="; dmesg | grep -iE "sm8250|snd|asoc|q6afe|Q6PREP|Q6RT|q6adm|q6routing|cs35l" | tail -40
echo "=== controls TERT ==="; amixer -c 0 controls 2>/dev/null | grep -E "TERT_MI2S" | head -12
echo "=== cs35 controls ==="; amixer -c 0 scontrols 2>/dev/null | grep -iE "cs35|DSP1|AMP" | head -20
echo "=== make wav ==="
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t440.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
frames = b''.join(struct.pack('<hh', int(12000*math.sin(2*math.pi*440*i/48000)), int(12000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*5))
w.writeframes(frames); w.close()
print("wav ok")
EOF
echo "=== mixer set ==="
amixer -c 0 scontrols 2>/dev/null | grep -E "MultiMedia1 Mixer TERT_MI2S_RX|TERT_MI2S_RX Audio Mixer MultiMedia1"
amixer -c 0 cset name='MultiMedia1 Mixer TERT_MI2S_RX' 1 2>&1 | tail -2
echo "=== play 5s ==="
aplay -D plughw:0,0 /tmp/t440.wav >/tmp/aplay.log 2>&1 &
APID=$!
sleep 2.5
echo "=== mid-play: pcm status ==="; cat /proc/asound/card0/pcm0p/sub0/status 2>&1 | head -8
echo "=== mid-play: dmesg tail ==="; dmesg | tail -25
echo "=== mid-play: dapm active ==="
for f in /sys/kernel/debug/asoc/*/dapm/*; do [ -f "$f" ] && grep -iE "On" "$f" 2>/dev/null | grep -iE "TERT|cs35|ASP|AMP|PCM|SPK" | head -20; done 2>/dev/null
sleep 4
wait $APID; echo "aplay rc=$?"
cat /tmp/aplay.log
echo "=== after: dmesg tail ==="; dmesg | tail -50
echo "=== after: regmap 7-0040 non-zero rows (grep 000000..) ==="
[ -f /sys/kernel/debug/regmap/7-0040/registers ] && grep -E "^00000(000|004|008|110|114|11c|120)|^0000(0c|10)" /sys/kernel/debug/regmap/7-0040/registers | head -10
echo "=== SOUND_DONE ==="
