#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
T=/sys/kernel/debug/tracing
cd $T
echo "p:trig q6asm_dai_trigger cmd=%x2" >> kprobe_events 2>&1
echo 1 > events/kprobes/trig/enable 2>/dev/null
echo 1 > events/kprobes/elapsed/enable 2>/dev/null
echo 1 > events/kprobes/hwp/enable 2>/dev/null
echo > trace
echo 1 > tracing_on
echo "START $(cat /proc/uptime)"
timeout 20 aplay -D hw:0,0 --buffer-size=131072 --period-size=4096 /tmp/long.wav; echo "aplay_rc=$?"
echo "END $(cat /proc/uptime)"
echo 0 > tracing_on
grep -vE "^#" trace | tail -60
echo AUDIO_TRACE_TIMING_FULL_DONE
'
echo RC=$?
