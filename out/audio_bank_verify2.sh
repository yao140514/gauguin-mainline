#!/bin/sh
echo "=== uname ==="
uname -a
echo "=== 可用工具 ==="
for t in speaker-test aplay python3 sox; do command -v $t || echo "no $t"; done

# 生成 440Hz 双声道 48k 16bit 8 秒 wav
if [ ! -f /tmp/t8.wav ]; then
  python3 - <<'PY'
import wave, math, struct
sr=48000; dur=8; f=440
w=wave.open('/tmp/t8.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr)
n=int(sr*dur)
buf=bytearray()
for i in range(n):
    v=int(12000*math.sin(2*math.pi*f*i/sr))
    buf += struct.pack('<hh', v, v)
w.writeframes(bytes(buf)); w.close()
print("wav ok")
PY
fi
ls -l /tmp/t8.wav

C="amixer -c 0 cset name"
$C='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
$C='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
$C='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
$C='RX_EAR Mode Switch' 1 >/dev/null
$C='RDAC3_MUX' 'RX1' >/dev/null
$C='EAR_RDAC Switch' 1 >/dev/null
$C='CLSH PA Switch' 1 >/dev/null
$C='EAR_PA Volume' 0 >/dev/null
$C='RX_RX0 Digital Volume' 84 >/dev/null
$C='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null

echo "=== 播放中 ==="
aplay -D hw:0,0 /tmp/t8.wav >/tmp/ap.log 2>&1 &
AP=$!
sleep 2
S=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
grep -E "^ *(120|130|122|132)	" "$S"
wait $AP
echo "--- aplay 结果 ---"
cat /tmp/ap.log
