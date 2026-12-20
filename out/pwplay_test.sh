#!/bin/sh
echo "=== mixer ==="; amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' 2>&1 | grep values
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t440.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
frames = b''.join(struct.pack('<hh', int(12000*math.sin(2*math.pi*440*i/48000)), int(12000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*3))
w.writeframes(frames); w.close(); print("wav ok")
EOF
chmod 644 /tmp/t440.wav
echo "=== pw-play as gauguin ==="
su gauguin -s /bin/sh -c 'HOME=/home/gauguin XDG_RUNTIME_DIR=/run/user/1000 timeout 12 pw-play /tmp/t440.wav' 2>&1 | tail -3
echo "=== sink after ==="
su gauguin -s /bin/sh -c 'HOME=/home/gauguin XDG_RUNTIME_DIR=/run/user/1000 wpctl status 2>&1' | sed -n '13,26p'
echo "=== dmesg audio ==="; dmesg | grep -E "Q6RT open|Q6PREP|Q6EV op=0x1008|Main AMP|cs35l41" | tail -10
echo PWPLAY_DONE
