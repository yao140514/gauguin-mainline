#!/bin/bash
# 重启后: 1) aplay 单测; 2) arecord 后台 + aplay 前台, 录 RX MACRO echo
set -e
echo "=== setup mixer ==="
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
amixer -c 0 cset name='RX MIX TX0 MUX' 'RX_MIX0' >/dev/null
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null
set +e

python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t5.wav','w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
w.writeframes(b''.join(struct.pack('<hh', int(20000*math.sin(2*math.pi*440*i/48000)), int(20000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*5)))
w.close()
EOF

echo "=== test1: aplay only 2s ==="
head -c 192000 /tmp/t5.wav > /tmp/t2.wav 2>/dev/null
aplay -D hw:0,0 /tmp/t2.wav 2>&1 | tail -1
echo "aplay_only_rc=$?"
dmesg | tail -4

echo "=== test2: arecord bg + aplay fg ==="
( arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 4 /tmp/rec.wav >/tmp/arec.log 2>&1 ) &
REC=$!
sleep 0.3
aplay -D hw:0,0 /tmp/t5.wav 2>&1 | tail -1
wait $REC
cat /tmp/arec.log
python3 - <<'EOF'
import struct
try:
    d=open('/tmp/rec.wav','rb').read()
    print("rec bytes=",len(d))
    if len(d)>44:
        pcm=d[44:]; ss=struct.unpack('<%dh'%(len(pcm)//2),pcm)
        if ss:
            rms=(sum(v*v for v in ss)/len(ss))**0.5
            print("nsamp",len(ss),"max",max(ss),"min",min(ss),"rms=%.1f"%rms,"nz",sum(1 for v in ss if abs(v)>100))
            seg=ss[:96000]
            zc=[i for i in range(1,len(seg)) if (seg[i-1]<0)!=(seg[i]<0)]
            if len(zc)>10:
                gap=(zc[-1]-zc[0])/(len(zc)-1)
                print("zc=%d gap=%.2f est_freq=%.1f"%(len(zc),gap,48000/gap/2))
            else:
                print("zc too few:",len(zc))
except Exception as e: print("ERR",e)
EOF
echo "=== dmesg tail ==="
dmesg | tail -10
