#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
python3 - <<"PY"
import wave, struct, math
w = wave.open("/tmp/long.wav", "wb")
w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
frames = b"".join(struct.pack("<hh", int(4000*math.sin(2*math.pi*440*i/48000)), int(4000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*6))
w.writeframes(frames); w.close()
print("long wav ok")
PY
amixer -c 0 cset name="RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" 1 >/dev/null
amixer -c 0 cset name="RDAC3_MUX" 0 >/dev/null
amixer -c 0 cset name="EAR_RDAC Switch" 1 >/dev/null
T=/sys/kernel/debug/tracing
cd $T
echo 0 > tracing_on 2>/dev/null
echo > kprobe_events 2>/dev/null
echo "r:hwp q6asm_get_hw_pointer ret=\$retval" >> kprobe_events
echo "p:elapsed snd_pcm_period_elapsed" >> kprobe_events
for e in hwp elapsed; do echo 1 > events/kprobes/$e/enable; done
echo > trace
echo 1 > tracing_on
echo "start $(cut -d. -f1 /proc/uptime)"
timeout 20 aplay -D hw:0,0 --buffer-size=131072 --period-size=4096 /tmp/long.wav 2>&1 | tail -2
echo "end $(cut -d. -f1 /proc/uptime)"
echo 0 > tracing_on
echo "=== trace（最后 30 行） ==="
grep -vE "^#" trace | tail -30
echo "=== trace 事件计数 ==="
grep -c elapsed trace; grep -c hwp trace
echo > kprobe_events 2>/dev/null
echo AUDIO_TRACE_AGAIN_DONE
'
echo RC=$?
