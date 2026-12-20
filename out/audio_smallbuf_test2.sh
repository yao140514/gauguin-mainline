#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 当前 amixer 路由状态 ==="
amixer -c 0 cget name="RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" 2>&1 | tail -1
echo "=== 清 dmesg 并播放 ==="
dmesg -C 2>/dev/null || true
timeout 10 aplay -D hw:0,0 -v /tmp/t.wav 2>&1 | tail -12
echo "=== dmesg 新内容 ==="
dmesg | tail -20
echo AUDIO_SMALLBUF_TEST2_DONE
'
echo RC=$?
