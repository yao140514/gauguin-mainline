#!/bin/bash
TR=/sys/kernel/debug/tracing
echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
echo 'p:addslave sdw_stream_add_slave ports=$arg3' >> $TR/kprobe_events
echo 'r:addslave_r sdw_stream_add_slave ret=$retval' >> $TR/kprobe_events
echo 'p:addmaster sdw_stream_add_master ports=$arg3' >> $TR/kprobe_events
echo 'p:mporten qcom_swrm_port_enable port=$arg1' >> $TR/kprobe_events
echo 1 > $TR/events/kprobes/enable
echo 1 > $TR/tracing_on
pkill -f "aplay -D hw:0,0" 2>/dev/null; sleep 0.3
timeout 3 aplay -D hw:0,0 /tmp/long.wav 2>&1 | tail -2
sleep 0.5
echo 0 > $TR/tracing_on
echo 0 > $TR/events/kprobes/enable
echo "=== TRACE ==="
cat $TR/trace | grep -vE "^#|^$"
