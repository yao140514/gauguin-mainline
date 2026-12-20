#!/bin/bash
echo "=== dmesg soundwire/swr lines ==="
dmesg | grep -iE "soundwire|swr|chn_en|Slave|Master chn|PortCtrl|program params|Program params" | tail -30
echo
echo "=== kallsyms sdw write/read ==="
grep -E "sdw_write_no_pm|sdw_update_no_pm|sdw_read_no_pm|sdw_enable_disable_slave_ports" /proc/kallsyms
echo
echo "=== kprobe trace sdw_write_no_pm during 2s playback ==="
TR=/sys/kernel/debug/tracing
echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
echo 'p:sdw_wr sdw_write_no_pm addr=$arg2 val=$arg3' >> $TR/kprobe_events 2>&1
echo 1 > $TR/events/kprobes/enable
echo 1 > $TR/tracing_on
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t2.wav','w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
w.writeframes(b''.join(struct.pack('<hh', int(20000*math.sin(2*math.pi*440*i/48000)), int(20000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*2)))
w.close()
EOF
aplay -D hw:0,0 /tmp/t2.wav >/tmp/ap2.log 2>&1
echo 0 > $TR/tracing_on
echo 0 > $TR/events/kprobes/enable
echo "=== trace (filtered 0x1xx channelen or all count) ==="
grep -c "sdw_wr:" $TR/trace
grep "sdw_wr:" $TR/trace | tail -60
echo "=== slave DP1 after stop ==="
sed -n '/^DP1$/,/^DP2$/p' /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
echo "=== aplay log ==="
cat /tmp/ap2.log
