#!/bin/bash
echo "=== dmesg tail 25 ==="
dmesg | tail -25
echo "=== try aplay only ==="
aplay -D hw:0,0 /tmp/t5.wav 2>&1 | tail -2
echo "=== try arecord only (2s) ==="
timeout 6 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 2 /tmp/rec2.wav 2>&1 | tail -3
ls -la /tmp/rec2.wav
python3 - <<'EOF'
import struct
try:
    d=open('/tmp/rec2.wav','rb').read()
    print("bytes=",len(d))
    if len(d)>44:
        pcm=d[44:]; ss=struct.unpack('<%dh'%(len(pcm)//2),pcm)
        print("nsamp",len(ss),"max",max(ss),"min",min(ss),"nz",sum(1 for v in ss if abs(v)>100))
except Exception as e: print("ERR", e)
EOF
echo "=== dmesg after ==="
dmesg | tail -12
