#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
C="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== 不播放时的 widget 状态格式 ==="
ls $C/audio-codec-0/dapm/ 2>/dev/null | head -12
cat "$C/audio-codec-0/dapm/EAR" 2>/dev/null
echo "=== 4s buffer 长 wav 播放测试 ==="
timeout 15 aplay -D hw:0,0 --buffer-time=4000000 --period-time=500000 /tmp/long.wav > /tmp/aplay4.out 2>&1 &
AP=$!
sleep 1.5
echo "--- 播放中 widget 状态 ---"
for w in EAR EAR_RDAC "EAR PGA" RDAC3 RDAC3_MUX RX1 RX3 "WCD AIF Playback" IN1_HPHL CLS_H_PORT HPHL AUX; do
  f="$C/audio-codec-0/dapm/$w"
  [ -f "$f" ] && echo "$w = $(cat "$f" 2>/dev/null | tr "\n" " " | head -c 80)"
done
echo "--- 播放中所有 On 的 widget ---"
grep -l "^On" $C/audio-codec-0/dapm/* 2>/dev/null | xargs -n1 basename 2>/dev/null | tr "\n" " " | head -c 400; echo
wait $AP
echo "aplay4 rc=$?"
tail -2 /tmp/aplay4.out
echo AUDIO_DAPM_PLAY_WATCH2_DONE
'
echo RC=$?
