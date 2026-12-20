#!/bin/bash
TR=/sys/kernel/debug/tracing
echo "=== kallsyms ch_info ==="
grep -E "wcd937x_sdw_rx_ch_info|wcd937x_sdw_tx_ch_info" /proc/kallsyms
echo "=== experiment: all switches off, then HPHL on only ==="
amixer -c 0 cset name='HPHL Switch' 0 >/dev/null
amixer -c 0 cset name='HPHR Switch' 0 >/dev/null
amixer -c 0 cset name='CLSH PA Switch' 0 >/dev/null
amixer -c 0 cset name='LO Switch' 0 >/dev/null
amixer -c 0 cset name='HPHL_COMP Switch' 0 >/dev/null
amixer -c 0 cset name='HPHR_COMP Switch' 0 >/dev/null
amixer -c 0 cset name='HPHL_RDAC Switch' 0 >/dev/null
amixer -c 0 cset name='HPHR_RDAC Switch' 0 >/dev/null

echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
echo 'p:hwp wcd937x_sdw_hw_params ci=+80($arg1):x64 pe=+88($arg1):x64 p0mask=+44($arg1):u32 aports=+164($arg1):s32' >> $TR/kprobe_events
echo 1 > $TR/events/kprobes/enable
echo 1 > $TR/tracing_on
aplay -D hw:0,0 /tmp/t1.wav >/dev/null 2>&1
echo "--- after all-off playback ---"
grep "hwp:" $TR/trace | tail -2

amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
echo > $TR/trace
echo 1 > $TR/tracing_on
aplay -D hw:0,0 /tmp/t1.wav >/dev/null 2>&1
echo "--- HPHL on playback ---"
grep "hwp:" $TR/trace | tail -2
echo 0 > $TR/tracing_on
echo 0 > $TR/events/kprobes/enable
