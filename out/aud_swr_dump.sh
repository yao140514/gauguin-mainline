#!/bin/sh
# SWR master/slave 寄存器对比：空闲 vs 播放中
R=/sys/kernel/debug/soundwire
python3 - <<'EOF'
import wave, struct, math, os
if not os.path.exists('/tmp/t440.wav'):
    w = wave.open('/tmp/t440.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
    frames = b''.join(struct.pack('<hh', int(12000*math.sin(2*math.pi*440*i/48000)), int(12000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*3))
    w.writeframes(frames); w.close()
print('wav ok')
EOF
echo "=== file sizes ==="
wc -l $R/master-2-0/qualcomm-sdw/qualcomm-registers "$R/master-2-0/sdw:2:0:0217:010a:00:4/registers" "$R/master-3-0/sdw:3:0:0217:010a:00:3/registers" 2>&1
cp $R/master-2-0/qualcomm-sdw/qualcomm-registers /tmp/swr_idle.txt
cp "$R/master-2-0/sdw:2:0:0217:010a:00:4/registers" /tmp/sdw2_idle.txt
cp "$R/master-3-0/sdw:3:0:0217:010a:00:3/registers" /tmp/sdw3_idle.txt 2>/dev/null
aplay -D plughw:0,0 /tmp/t440.wav >/dev/null 2>&1 &
APID=$!
sleep 1.5
cp $R/master-2-0/qualcomm-sdw/qualcomm-registers /tmp/swr_play.txt
cp "$R/master-2-0/sdw:2:0:0217:010a:00:4/registers" /tmp/sdw2_play.txt
cp "$R/master-3-0/sdw:3:0:0217:010a:00:3/registers" /tmp/sdw3_play.txt 2>/dev/null
echo "=== master diff idle->play ==="
diff /tmp/swr_idle.txt /tmp/swr_play.txt | head -100
echo "=== sdw2 diff idle->play ==="
diff /tmp/sdw2_idle.txt /tmp/sdw2_play.txt | head -80
echo "=== sdw3 diff idle->play ==="
diff /tmp/sdw3_idle.txt /tmp/sdw3_play.txt 2>/dev/null | head -60
sleep 1.6
wait $APID
echo "=== master idle (full, first 80 lines) ==="
head -80 /tmp/swr_idle.txt
echo "=== master play (full, first 80 lines) ==="
head -80 /tmp/swr_play.txt
echo "=== DONE ==="
