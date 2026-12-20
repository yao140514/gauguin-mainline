#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 大 buffer(65536 frames) + 小 period(2048) 播放 6s wav ==="
dmesg -C
time (timeout 20 aplay -D hw:0,0 --buffer-size=65536 --period-size=2048 /tmp/long.wav 2>&1 | tail -3)
echo "rc=${PIPESTATUS[0]}"
echo "=== dmesg ==="
dmesg | tail -6
echo "=== 另一种：buffer 131072 frames（最大） ==="
time (timeout 20 aplay -D hw:0,0 --buffer-size=131072 --period-size=4096 /tmp/long.wav 2>&1 | tail -3)
echo "rc=${PIPESTATUS[0]}"
dmesg | tail -4
echo AUDIO_BIGBUF_SMALLPERIOD_DONE
'
echo RC=$?
