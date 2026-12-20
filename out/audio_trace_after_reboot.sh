#!/bin/bash
echo "=== 重启设备 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'sync; reboot' 2>&1 || true
sleep 5
for i in $(seq 1 40); do
  sleep 4
  if timeout 8 ssh -o ConnectTimeout=5 -o BatchMode=yes root@192.168.0.56 'echo OK' 2>/dev/null | grep -q OK; then
    echo "SSH back $(date +%T)"; break
  fi
done
sleep 8
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 设置路由 ==="
amixer -c 0 cset name="RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" 1 >/dev/null
amixer -c 0 cset name="RDAC3_MUX" 0 >/dev/null
amixer -c 0 cset name="EAR_RDAC Switch" 1 >/dev/null
echo "=== trace 设置 ==="
T=/sys/kernel/debug/tracing
cd $T
echo 0 > tracing_on 2>/dev/null
echo > kprobe_events 2>/dev/null
echo "r:hwp q6asm_get_hw_pointer ret=\$retval" >> kprobe_events
echo "p:elapsed snd_pcm_period_elapsed" >> kprobe_events
for e in hwp elapsed; do echo 1 > events/kprobes/$e/enable; done
echo > trace
echo 1 > tracing_on
date +%s.%N
timeout 20 aplay -D hw:0,0 --buffer-size=131072 --period-size=4096 /tmp/long.wav 2>&1 | tail -2
date +%s.%N
echo 0 > tracing_on
echo "=== trace（最后 25 行） ==="
grep -vE "^#" trace | tail -25
echo > kprobe_events 2>/dev/null
echo AUDIO_TRACE_REBOOT_DONE
'
echo RC=$?
