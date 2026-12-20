#!/bin/bash
TR=/sys/kernel/debug/tracing
echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
echo 'p:hwp_in wcd937x_sdw_hw_params p0num=+40($arg1):u32 p0mask=+44($arg1):u32 aports=+164($arg1):s32' >> $TR/kprobe_events
echo 'p:addslv sdw_stream_add_slave nports=$arg4 pnum=+0($arg3):u32 cmask=+4($arg3):u32' >> $TR/kprobe_events
echo 'r:hwp_r wcd937x_sdw_hw_params ret=$retval' >> $TR/kprobe_events
echo 1 > $TR/events/kprobes/enable
echo 1 > $TR/tracing_on
# 保证状态：HPHL=1 其它 0
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR Switch' 0 >/dev/null
amixer -c 0 cset name='CLSH PA Switch' 0 >/dev/null
amixer -c 0 cset name='LO Switch' 0 >/dev/null
aplay -D hw:0,0 /tmp/t1.wav >/tmp/ap4.log 2>&1
echo 0 > $TR/tracing_on
echo 0 > $TR/events/kprobes/enable
echo "=== TRACE ==="
grep -E "hwp|addslv" $TR/trace | head -30
cat /tmp/ap4.log
