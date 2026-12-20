#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 最大 buffer 测试 (buffer bytes=524288) ==="
timeout 20 aplay -D hw:0,0 -v --buffer-size=524288 --period-size=16384 /tmp/long.wav 2>&1 | grep -E "buffer_size|period_size|aplay|error|错误|rc" | head -8
echo "rc=$?"
echo "=== 另一种单位（如果上面误解）: --buffer-time=2700000 ==="
timeout 20 aplay -D hw:0,0 -v --buffer-time=2700000 --period-time=85000 /tmp/long.wav 2>&1 | grep -E "buffer_size|period_size|aplay|错误" | head -8
echo "rc=$?"
echo AUDIO_MAXBUF_TEST_DONE
'
echo RC=$?
