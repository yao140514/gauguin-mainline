#!/bin/sh
# 音频播放数据流检查（#144 主线）
echo "=== cards/pcms ==="
cat /proc/asound/cards
aplay -l 2>&1 | head -20
echo "=== debugfs ==="
mount | grep -i debugfs
ls /sys/kernel/debug/ 2>&1 | head -40
for d in /sys/kernel/debug/qdsp /sys/kernel/debug/qdsp6 /sys/kernel/debug/qcom /sys/kernel/debug/asoc /sys/kernel/debug/soundwire; do
  [ -e "$d" ] && { echo "--- $d"; find "$d" -maxdepth 2 2>/dev/null | head -40; }
done
echo "=== relevant mixer ==="
for m in "RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" "MultiMedia1 Mixer TX_CODEC_DMA_TX_3" "TX_CODEC_DMA_TX_3 Audio Mixer MultiMedia1"; do
  amixer -c 0 cget name="$m" 2>&1 | grep -E "name|: values" 
done
echo "=== dmesg before (tail 10) ==="
dmesg | tail -10
echo "=== make test wav ==="
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t440.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
frames = b''.join(struct.pack('<hh', int(12000*math.sin(2*math.pi*440*i/48000)), int(12000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*3))
w.writeframes(frames); w.close()
print('wav written')
EOF
echo "=== start aplay 3s ==="
aplay -D plughw:0,0 /tmp/t440.wav >/tmp/aplay.log 2>&1 &
APID=$!
sleep 1.5
echo "=== pcm status during (hw:0,0) ==="
for s in /proc/asound/card0/pcm0p/sub0/status /proc/asound/card0/pcm0p/sub0/hw_params; do echo "--- $s"; cat "$s" 2>&1; done
echo "=== aplay /proc status ==="
cat /proc/$APID/status 2>/dev/null | head -4
sleep 2.5
wait $APID
echo "aplay rc=$?"
echo "=== aplay log ==="
cat /tmp/aplay.log
echo "=== dmesg after (tail 40) ==="
dmesg | tail -40
echo "=== DONE ==="
