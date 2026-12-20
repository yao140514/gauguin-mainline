#!/bin/bash
# RX MACRO ECHO 回环测试: 播 440Hz 同时用 TX_CODEC_DMA_TX_3 -> MultiMedia1 capture 录回来
echo "=== RX MIX TX0 MUX ==="
amixer -c 0 cget name='RX MIX TX0 MUX' 2>&1 | tr '\n' ' '; echo
echo "=== MultiMedia1 Mixer TX_CODEC_DMA_TX_3 ==="
amixer -c 0 cget name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 2>&1 | tr '\n' ' '; echo

# 播放路由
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

# echo 路由: RX INT0 SEC MIX -> RX MIX TX0 MUX (RX_MIX0) -> RX AIF_ECHO
amixer -c 0 cset name='RX MIX TX0 MUX' 'RX_MIX0' 2>&1 | tail -2
# capture 路由: TX_CODEC_DMA_TX_3 -> MultiMedia1 capture
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 2>&1 | tail -2

# 8k? echo 只支持 <=48k；用 48k
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t5.wav','w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
w.writeframes(b''.join(struct.pack('<hh', int(20000*math.sin(2*math.pi*440*i/48000)), int(20000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*5)))
w.close()
EOF

echo "=== start aplay (5s) + arecord (4s) ==="
aplay -D hw:0,0 /tmp/t5.wav >/tmp/ap_echo.log 2>&1 &
AP=$!
sleep 0.4
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 4 /tmp/rec.wav >/tmp/arec.log 2>&1
RC=$?
echo "arecord rc=$RC"
cat /tmp/arec.log
wait $AP
echo "aplay:"; cat /tmp/ap_echo.log

ls -la /tmp/rec.wav 2>/dev/null
python3 - <<'EOF'
import struct, wave
try:
    w = wave.open('/tmp/rec.wav','rb')
    n = w.getnframes(); ch = w.getnchannels(); sr = w.getframerate()
    data = w.readframes(n)
    s = struct.unpack('<%dH' % (len(data)//2), data)
    # 转成有符号并看统计
    ss = [v-65536 if v >= 32768 else v for v in s]
    if ss:
        rms = (sum(v*v for v in ss)/len(ss))**0.5
        mx = max(ss); mn = min(ss)
        nz = sum(1 for v in ss if abs(v) > 200)
        print("frames=%d ch=%d sr=%d rms=%.1f min=%d max=%d nonzero=%d" % (n, ch, sr, rms, mn, mx, nz))
        # 粗略看 440Hz: 取前 4800 个样本，算过零间隔
        seg = ss[:9600]
        zc = [i for i in range(1,len(seg)) if (seg[i-1] < 0) != (seg[i] < 0)]
        if len(zc) > 10:
            print("zero crossings=%d avg_gap=%.1f samples -> est freq=%.1f Hz" % (len(zc), (zc[-1]-zc[0])/(len(zc)-1), sr/((zc[-1]-zc[0])/(len(zc)-1))/2))
        else:
            print("zero crossings=%d (too few)" % len(zc))
    else:
        print("no samples")
except Exception as e:
    print("ERR", e)
EOF
