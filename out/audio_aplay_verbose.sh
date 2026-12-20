#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== dmesg 行数 ==="
dmesg | wc -l
echo "=== dmesg tail ==="
dmesg | tail -5
echo "=== 播放（完整输出） ==="
dmesg -C 2>&1 | head -2
timeout 10 aplay -D hw:0,0 -v /tmp/t.wav > /tmp/aplay.out 2>&1
echo "aplay rc=$?"
head -30 /tmp/aplay.out
echo "..."
tail -5 /tmp/aplay.out
echo "=== dmesg 全部 ==="
dmesg | tail -25
echo "=== pcm status ==="
cat /proc/asound/card0/pcm0p/sub0/status 2>/dev/null
echo AUDIO_APLAY_VERBOSE_DONE
'
echo RC=$?
