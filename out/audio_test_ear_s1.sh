#!/bin/bash
# Test earpiece playback with full RX-macro + WCD937x routing
set -x
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB'
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0'
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT'
amixer -c 0 cset name='RX_EAR Mode Switch' 1
amixer -c 0 cset name='HPHL Switch' 1
amixer -c 0 cset name='RDAC3_MUX' 'RX1'
amixer -c 0 cset name='EAR_RDAC Switch' 1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1
set +x

python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/long.wav','w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
w.writeframes(b''.join(struct.pack('<hh', int(20000*math.sin(2*math.pi*440*i/48000)), int(20000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*6)))
w.close()
EOF

echo "=== playing 6s wav ==="
( aplay -D hw:0,0 --buffer-time=2700000 /tmp/long.wav > /tmp/aplay.out 2>&1; echo "aplay_rc=$?" >> /tmp/aplay.out ) &
AP=$!
sleep 1
echo "--- status t=1s"; cat /proc/asound/card0/pcm0p/sub0/status 2>/dev/null
sleep 2
echo "--- status t=3s"; cat /proc/asound/card0/pcm0p/sub0/status 2>/dev/null
wait $AP
echo "=== aplay output ==="
cat /tmp/aplay.out
echo "=== hw_params ==="
cat /proc/asound/card0/pcm0p/sub0/hw_params 2>/dev/null
echo "=== dmesg tail ==="
dmesg | tail -8
