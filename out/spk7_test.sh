#!/bin/sh
# #147: CS35L41 PLL(SCLK 1.536M) + TERT_MI2S_RX 播放验证
echo "=== uname ==="; uname -a; uptime
echo "=== cs35l41 dmesg ==="; dmesg | grep -iE "cs35l41|snd-sm8250|Main AMP" | tail -20
R=/sys/kernel/debug/regmap/0-0040/registers
RE="^(0000004|0002014|0002018|000242c|0002c04|0002c0c|0003804|0004808|0006000|0006c04|0010010):"
echo "=== regmap pre ==="; [ -f $R ] && grep -E "$RE" $R
echo "=== set mixer ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 2>&1 | tail -1
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 2>&1 | tail -1
echo "=== make wav ==="
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t440.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
frames = b''.join(struct.pack('<hh', int(12000*math.sin(2*math.pi*440*i/48000)), int(12000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*6))
w.writeframes(frames); w.close()
print("wav ok")
EOF
echo "=== play 6s ==="
aplay -D plughw:0,0 /tmp/t440.wav >/tmp/aplay.log 2>&1 &
APID=$!
sleep 3
echo "=== during: regmap ==="; [ -f $R ] && grep -E "$RE" $R
echo "=== during: dmesg ==="; dmesg | grep -E "Q6PREP|Q6RT|cs35l41|Main AMP|fail|Error" | tail -15
sleep 5
wait $APID; echo "aplay rc=$?"; cat /tmp/aplay.log
echo "=== after: dmesg tail ==="; dmesg | tail -10
echo "=== SOUND4_DONE ==="
