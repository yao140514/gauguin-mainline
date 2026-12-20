#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 设置路由 ==="
amixer -c 0 cset name="RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" 1 2>&1 | tail -1
amixer -c 0 cset name="RDAC3_MUX" 0 2>&1 | tail -1
amixer -c 0 cset name="EAR_RDAC Switch" 1 2>&1 | tail -1
echo "=== 播放 3s 440Hz ==="
timeout 10 speaker-test -D hw:0,0 -c 2 -t sine -f 440 -l 1 2>&1 | tail -10
echo "speaker-test rc=$?"
echo "=== dmesg 尾部 ==="
dmesg | tail -12
echo "=== 状态 ==="
amixer -c 0 cget name="RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" 2>&1 | tail -2
amixer -c 0 cget name="EAR_RDAC Switch" 2>&1 | tail -2
echo AUDIO_TEST_EAR_DONE
'
echo RC=$?
