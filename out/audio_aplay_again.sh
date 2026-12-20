#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
T=/sys/kernel/debug/tracing
echo 0 > $T/tracing_on 2>/dev/null
echo > $T/kprobe_events 2>/dev/null
for e in $T/events/kprobes/*; do [ -d "$e" ] && echo 0 > $e/enable 2>/dev/null; done
echo "=== 播放 ==="
dmesg -C
timeout 10 aplay -D hw:0,0 /tmp/t.wav 2>&1 | tail -3
echo "rc=$?"
echo "=== dmesg ==="
dmesg | tail -10
echo "=== 状态 ==="
amixer -c 0 cget name="RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" 2>&1 | tail -1
amixer -c 0 cget name="EAR_RDAC Switch" 2>&1 | tail -1
echo AUDIO_APLAY_AGAIN_DONE
'
echo RC=$?
