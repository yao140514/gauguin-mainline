#!/bin/bash
TR=/sys/kernel/debug/tracing
K=$(grep -E " wcd937x_connect_port(\.isra\.0)?$" /proc/kallsyms | awk '{print $3}' | head -1)
echo "symbol=$K"
echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
echo "p:conn $K port_idx=\$arg2 ch_id=\$arg3 en=\$arg4" >> $TR/kprobe_events
echo 'p:conn2 wcd937x_connect_port port_idx=$arg2 ch_id=$arg3 en=$arg4' >> $TR/kprobe_events 2>/dev/null
echo 1 > $TR/events/kprobes/enable 2>/dev/null
echo 1 > $TR/tracing_on

amixer -c 0 cset name='HPHL Switch' 0 >/dev/null
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR Switch' 0 >/dev/null
amixer -c 0 cset name='CLSH PA Switch' 0 >/dev/null
amixer -c 0 cset name='LO Switch' 0 >/dev/null

echo 0 > $TR/tracing_on
echo 0 > $TR/events/kprobes/enable 2>/dev/null
echo "=== TRACE ==="
grep -E "conn" $TR/trace | head -40
echo "=== kprobe_events ==="
cat $TR/kprobe_events
