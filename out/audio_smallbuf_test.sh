#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
python3 - <<"PY"
import wave, struct, math
w = wave.open("/tmp/t.wav", "wb")
w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
frames = b"".join(struct.pack("<hh", int(6000*math.sin(2*math.pi*440*i/48000)), int(6000*math.sin(2*math.pi*440*i/48000))) for i in range(48000))
w.writeframes(frames); w.close()
print("wav written")
PY
echo "=== 小 buffer: 16384/4096 ==="
timeout 10 aplay -D hw:0,0 --buffer-size=16384 --period-size=4096 /tmp/t.wav 2>&1 | tail -4
echo "rc=$?"
dmesg | tail -4
echo "=== 小 buffer: 32768/8192 ==="
timeout 10 aplay -D hw:0,0 --buffer-size=32768 --period-size=8192 /tmp/t.wav 2>&1 | tail -3
echo "rc=$?"
dmesg | tail -3
echo "=== 默认 buffer ==="
timeout 10 aplay -D hw:0,0 /tmp/t.wav 2>&1 | tail -3
echo "rc=$?"
dmesg | tail -3
echo AUDIO_SMALLBUF_TEST_DONE
'
echo RC=$?
