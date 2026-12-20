#!/bin/bash
TR=/sys/kernel/debug/tracing
echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
echo 'p:hwp wcd937x_sdw_hw_params ci=+80($arg1):x64 c0p=+0(+80($arg1)):u32 c0m=+4(+80($arg1)):u32 c0mm=+8(+80($arg1)):u32 c1p=+12(+80($arg1)):u32 c1m=+16(+80($arg1)):u32 c1mm=+20(+80($arg1)):u32' >> $TR/kprobe_events
echo 1 > $TR/events/kprobes/enable
echo 1 > $TR/tracing_on
aplay -D hw:0,0 /tmp/t1.wav >/dev/null 2>&1
echo 0 > $TR/tracing_on
echo 0 > $TR/events/kprobes/enable
grep "hwp:" $TR/trace | tail -2
echo "--- try register fetch syntax ---"
echo > $TR/kprobe_events
echo 'p:conn wcd937x_connect_port.isra.0+0x38 mask=%x5:u32' >> $TR/kprobe_events 2>&1 || echo "REGFETCH_FAIL"
cat $TR/kprobe_events
