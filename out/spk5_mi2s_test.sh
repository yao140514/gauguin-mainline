#!/bin/sh
# #146: 正确设置 TERT_MI2S_RX mixer 后播放（MI2S2 → CS35L41）
echo "=== controls ==="
amixer -c 0 scontrols | grep -iE "TERT_MI2S_RX Audio Mixer|RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1"
echo "=== set mixer ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 2>&1 | tail -1
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 2>&1 | tail -1
echo "=== make wav (6s) ==="
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t440.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
frames = b''.join(struct.pack('<hh', int(12000*math.sin(2*math.pi*440*i/48000)), int(12000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*6))
w.writeframes(frames); w.close()
print("wav ok")
EOF
R=/sys/kernel/debug/regmap/0-0040/registers
echo "=== regmap pre (cs35l41 key regs) ==="
[ -f $R ] && grep -E "^000000(00|04|08) |^00000(110|114|11c|120|124|380|3d0)" $R | head -20
echo "=== list asoc debugfs ==="
ls /sys/kernel/debug/asoc/ 2>&1 | head -20
echo "=== play ==="
aplay -D plughw:0,0 /tmp/t440.wav >/tmp/aplay.log 2>&1 &
APID=$!
sleep 2.5
echo "=== during: q6 dmesg ==="
dmesg | grep -E "Q6PREP|Q6RT|q6afe|Q6DMA|i2s|MI2S|cs35|TERT|fail|error" | tail -25
echo "=== during: dapm files ==="
for f in /sys/kernel/debug/asoc/*/dapm/*; do case "$f" in *cs35l41*) echo "--- $f"; cat "$f" | grep -E "On|Off|Playback|Capture" | head -60;; esac; done 2>/dev/null
echo "=== during: regmap key regs ==="
[ -f $R ] && grep -E "^000000(00|04|08) |^00000(110|114|11c|120|124|380|3d0)" $R | head -20
echo "=== during: pcm status ==="
cat /proc/asound/card0/pcm0p/sub0/status 2>/dev/null | head -4
sleep 5
wait $APID; echo "aplay rc=$?"
cat /tmp/aplay.log
echo "=== after dmesg tail ==="
dmesg | tail -30
echo "=== SOUND2_DONE ==="
