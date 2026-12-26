#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 >/dev/null 2>&1
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t440.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr = b''.join(struct.pack('<hh', int(12000*math.sin(2*math.pi*440*i/48000)), int(12000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*2))
w.writeframes(fr); w.close()
EOF
chmod 644 /tmp/t440.wav
N=$(dmesg | wc -l)
( aplay -D plughw:0,0 /tmp/t440.wav >/tmp/ap1.log 2>&1; echo rc=$? >/tmp/ap1.rc ) &
sleep 0.7
echo "=== during aplay: card dapm ==="
for w in TERT_MI2S_RX 'Tertiary MI2S Playback' MultiMedia1; do printf "%-24s: " "$w"; head -c 46 "$CARD/dapm/$w" 2>&1 | tr '\n' ' '; echo; done
echo "--- cs35l41 dapm:"
ls "$CARD/cs35l41.0-0040/dapm/" 2>/dev/null | head -14
for f in "$CARD/cs35l41.0-0040/dapm/"*; do printf "%s: " "$(basename "$f")"; head -c 36 "$f" 2>&1 | tr '\n' ' '; echo; done | head -14
wait
echo "=== aplay rc ==="; cat /tmp/ap1.rc 2>/dev/null; tail -2 /tmp/ap1.log
echo "=== dmesg during aplay ==="; dmesg | tail -n +$((N+1)) | head -26
echo PLAYTEST1_DONE
