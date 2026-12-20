#!/bin/bash
TR=/sys/kernel/debug/tracing
echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
# 尝试嵌套解引用读取 ch_info[0].ch_mask
echo 'p:hwp wcd937x_sdw_hw_params ch0mask=+4(+80($arg1)):u32 ch0port=+0(+80($arg1)):u32' >> $TR/kprobe_events 2>&1 || echo "nested deref failed"
echo 'p:hwp2 wcd937x_sdw_hw_params cimask=+4($arg1):u32' >> $TR/kprobe_events 2>&1
echo 1 > $TR/events/kprobes/enable 2>/dev/null
echo 1 > $TR/tracing_on
aplay -D hw:0,0 /tmp/t1.wav >/dev/null 2>&1
echo 0 > $TR/tracing_on
echo 0 > $TR/events/kprobes/enable
echo "=== trace ==="
grep -E "hwp" $TR/trace | tail -5
echo "=== /proc/kcore exists? ==="
ls -la /proc/kcore 2>/dev/null
