#!/bin/bash
TR=/sys/kernel/debug/tracing
echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
echo 'p:addslave sdw_stream_add_slave n=$arg4' >> $TR/kprobe_events
echo 'p:addmaster sdw_stream_add_master n=$arg4' >> $TR/kprobe_events
echo 'p:slvporten sdw_slave_port_enable' >> $TR/kprobe_events 2>/dev/null
echo 'r:en sdw_enable_stream ret=$retval' >> $TR/kprobe_events
echo 1 > $TR/events/kprobes/enable
echo 1 > $TR/tracing_on
pkill -f "aplay -D hw:0,0" 2>/dev/null; sleep 0.3
timeout 3 aplay -D hw:0,0 /tmp/long.wav 2>&1 | tail -2
sleep 0.5
echo 0 > $TR/tracing_on
echo 0 > $TR/events/kprobes/enable
cat $TR/trace | grep -vE "^#|^$"
echo "=== DP1 regs after ==="
sed -n "/^DP1/,/^Bank0/p" /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
