#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
T=/sys/kernel/debug/tracing
cd $T
for f in events/kprobes/*/enable; do [ -f "$f" ] && echo 0 > $f 2>/dev/null; done
echo 0 > tracing_on 2>/dev/null
echo > kprobe_events 2>&1 || echo "CLEAR_BUSY"
echo "p:afe_prep q6afe_dai_prepare" >> kprobe_events 2>&1
echo "p:afe_start q6afe_port_start" >> kprobe_events 2>&1
echo "p:afe_shut q6afe_dai_shutdown" >> kprobe_events 2>&1
echo "p:afe_cdc q6afe_cdc_dma_port_prepare" >> kprobe_events 2>&1
echo "p:afe_hw q6afe_dai_prepare" >> kprobe_events 2>&1
cat kprobe_events | tail -6
for e in afe_prep afe_start afe_shut afe_cdc; do echo 1 > events/kprobes/$e/enable 2>/dev/null; done
echo > trace
echo 1 > tracing_on
timeout 20 aplay -D hw:0,0 --buffer-time=700000 --period-time=90000 /tmp/long.wav >/dev/null 2>&1
echo "aplay rc=$?"
sleep 0.5
echo 0 > tracing_on
echo "=== trace ==="
grep -vE "^#" trace | tail -25
for f in events/kprobes/*/enable; do [ -f "$f" ] && echo 0 > $f 2>/dev/null; done
echo > kprobe_events 2>/dev/null
echo Q6AFE_KPROBE_TEST_DONE
'
echo RC=$?
