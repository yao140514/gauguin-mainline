#!/bin/bash
TR=/sys/kernel/debug/tracing
echo "=== uname ==="
uname -a
echo "=== set full earpiece routing ==="
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX_EAR Mode Switch' 1 >/dev/null
amixer -c 0 cset name='RDAC3_MUX' 'RX1' >/dev/null
amixer -c 0 cset name='EAR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='EAR_PA Volume' 0 >/dev/null
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX0 Mix Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null
echo "routing set"

python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t5.wav','w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
w.writeframes(b''.join(struct.pack('<hh', int(20000*math.sin(2*math.pi*440*i/48000)), int(20000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*5)))
w.close()
EOF

echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
echo 'p:hwp wcd937x_sdw_hw_params c0m=+4(+80($arg1)):u32 c0mm=+8(+80($arg1)):u32' >> $TR/kprobe_events
echo 'p:addslv sdw_stream_add_slave pnum=+0($arg3):u32 cmask=+4($arg3):u32' >> $TR/kprobe_events
echo 1 > $TR/events/kprobes/enable
echo 1 > $TR/tracing_on

echo "=== PLAY 5s (listening...) ==="
aplay -D hw:0,0 /tmp/t5.wav
echo 0 > $TR/tracing_on
echo 0 > $TR/events/kprobes/enable
echo "=== kprobe ==="
grep -E "hwp:|addslv:" $TR/trace | tail -4
echo "=== slave DP1 channelen after (should be 0 after stop) ==="
sed -n '/^DP1$/,/^DP2$/p' /sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers | head -12
echo "=== dmesg tail ==="
dmesg | tail -4
