#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
python3 - <<"PY"
import wave, struct, math
w = wave.open("/tmp/long.wav", "wb")
w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
frames = b"".join(struct.pack("<hh", int(4000*math.sin(2*math.pi*440*i/48000)), int(4000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*6))
w.writeframes(frames); w.close()
print("long wav ok")
PY
(aplay -D hw:0,0 --buffer-time=1000000 --period-time=200000 /tmp/long.wav >/tmp/aplay_long.out 2>&1 &)
sleep 2
D="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G/dapm"
echo "=== dapm 目录样例 ==="
ls $D 2>/dev/null | head -15
echo "=== 相关 widget 状态 ==="
find /sys/kernel/debug/asoc -maxdepth 4 -path "*dapm*" -name "*EAR*" 2>/dev/null | head -5
for w in EAR EAR_RDAC "EAR PGA" RDAC3 RDAC3_MUX RX1 RX3 "WCD AIF Playback" IN1_HPHL CLS_H_PORT "HPHL" "AUX"; do
  if [ -e "$D/$w" ]; then echo "--- $w: $(cat "$D/$w" 2>/dev/null | tr "\n" " " | head -c 120)"; fi
done
echo "=== 全部 On 的 widget ==="
grep -l "On" $D/* 2>/dev/null | xargs -n1 basename 2>/dev/null | head -30
sleep 5
cat /tmp/aplay_long.out 2>/dev/null | tail -3
echo AUDIO_DAPM_PLAY_WATCH_DONE
'
echo RC=$?
