#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
T=/sys/kernel/debug/tracing
cd $T
echo 0 > tracing_on 2>/dev/null
echo > kprobe_events 2>/dev/null
echo "p:elapsed snd_pcm_period_elapsed" >> kprobe_events 2>&1
echo "r:hwp q6asm_get_hw_pointer ret=\$retval" >> kprobe_events 2>&1
echo "p:run q6asm_run_nowait" >> kprobe_events 2>&1
cat kprobe_events
for e in elapsed hwp run; do echo 1 > events/kprobes/$e/enable 2>/dev/null; done
echo > trace
echo 1 > tracing_on
timeout 8 aplay -D hw:0,0 /tmp/t.wav >/dev/null 2>&1
sleep 1
echo 0 > tracing_on
echo "=== trace 摘要（去重计数） ==="
cat trace | grep -E "elapsed|hwp|run" | sed "s/.*: //" | sort | uniq -c | head -20
echo "=== trace 尾部 ==="
cat trace | grep -vE "^#" | tail -12
echo > kprobe_events 2>/dev/null
echo Q6ASM_KPROBE_ELAPSED_DONE
'
echo RC=$?
