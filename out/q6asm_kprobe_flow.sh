#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 符号确认 ==="
grep -E "q6asm_stream_callback|q6asm_dai_ack|q6asm_dai_trigger|q6adm_matrix_map|q6routing_stream_open|q6asm_write_async|q6asm_run_nowait" /proc/kallsyms | head -12
mount -t debugfs none /sys/kernel/debug 2>/dev/null
T=/sys/kernel/debug/tracing
cd $T
echo 0 > tracing_on 2>/dev/null
echo > kprobe_events 2>/dev/null
echo "r:wr_ret q6asm_write_async ret=\$retval" >> kprobe_events 2>&1
echo "r:run_ret q6asm_run_nowait ret=\$retval" >> kprobe_events 2>&1
echo "r:open_ret q6routing_stream_open ret=\$retval" >> kprobe_events 2>&1
echo "p:mmap q6adm_matrix_map" >> kprobe_events 2>&1
echo "r:mmap_ret q6adm_matrix_map ret=\$retval" >> kprobe_events 2>&1
echo "p:cb q6asm_stream_callback" >> kprobe_events 2>&1
cat kprobe_events | tail -8
for e in wr_ret run_ret open_ret mmap mmap_ret cb; do echo 1 > events/kprobes/$e/enable 2>/dev/null; done
echo > trace
echo 1 > tracing_on
timeout 8 aplay -D hw:0,0 /tmp/t.wav >/dev/null 2>&1
sleep 1
echo 0 > tracing_on
echo "=== trace 摘要 ==="
cat trace | grep -vE "^#" | tail -40
echo 0 > events/kprobes/wr_ret/enable 2>/dev/null
echo > kprobe_events 2>/dev/null
echo Q6ASM_KPROBE_FLOW_DONE
'
echo RC=$?
