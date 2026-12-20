#!/bin/bash
TR=/sys/kernel/debug/tracing
echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
# 连接端口调用参数: wcd937x_connect_port(wcd, port_idx, ch_id, enable)
echo 'p:conn wcd937x_connect_port port_idx=$arg2 ch_id=$arg3 en=$arg4' >> $TR/kprobe_events
# 传给 sdw 的 port config 内容 (num, ch_mask)
echo 'p:addslv sdw_stream_add_slave nports=$arg4 pnum=+0($arg3):u32 cmask=+4($arg3):u32' >> $TR/kprobe_events
echo 1 > $TR/events/kprobes/enable
echo 1 > $TR/tracing_on

# 重新设一遍 HPHL Switch 看 connect 参数
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR Switch' 0 >/dev/null
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR Switch' 0 >/dev/null

# 播 1 秒
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t1.wav','w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
w.writeframes(b''.join(struct.pack('<hh', int(20000*math.sin(2*math.pi*440*i/48000)), int(20000*math.sin(2*math.pi*440*i/48000))) for i in range(48000)))
w.close()
EOF
aplay -D hw:0,0 /tmp/t1.wav >/tmp/ap3.log 2>&1
echo 0 > $TR/tracing_on
echo 0 > $TR/events/kprobes/enable
echo "=== TRACE ==="
cat $TR/trace | grep -E "conn:|addslv:" | head -40
echo "=== aplay ==="
cat /tmp/ap3.log
