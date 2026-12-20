#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 大 buffer (2s) aplay ==="
timeout 15 aplay -D hw:0,0 --buffer-time=2000000 --period-time=200000 /tmp/t.wav 2>&1 | tail -4
echo "rc=${PIPESTATUS[0]}"
echo "=== 1s buffer ==="
timeout 15 aplay -D hw:0,0 --buffer-time=1000000 --period-time=130000 /tmp/t.wav 2>&1 | tail -4
echo "rc=${PIPESTATUS[0]}"
echo "=== dmesg ==="
dmesg | tail -8
echo AUDIO_BIGBUF_TEST_DONE
'
echo RC=$?
