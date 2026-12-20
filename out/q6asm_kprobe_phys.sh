#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
mount -t debugfs none /sys/kernel/debug 2>/dev/null
T=/sys/kernel/debug/tracing
if [ ! -f $T/kprobe_events ]; then echo "NO_KPROBE_EVENTS"; exit 0; fi
cd $T
echo 0 > tracing_on 2>/dev/null
echo > kprobe_events 2>/dev/null
echo "p:q6asm_map q6asm_map_memory_regions dir=%x0 ac=%x1 phys=%x2 period=%x3 periods=%x4" > kprobe_events 2>&1 || echo KPROBE_ADD_FAIL
echo 1 > events/kprobes/q6asm_map/enable 2>/dev/null
echo > trace
echo 1 > tracing_on
timeout 10 speaker-test -D hw:0,0 -c 2 -t sine -f 440 -l 1 >/dev/null 2>&1
echo 0 > tracing_on
echo "=== trace ==="
cat trace | tail -15
echo 0 > events/kprobes/q6asm_map/enable 2>/dev/null
echo > kprobe_events 2>/dev/null
echo KPROBE_PHYS_DONE
'
echo RC=$?
