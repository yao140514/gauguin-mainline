#!/bin/bash
# 短播 3 秒，期间把 SWR 主/从寄存器整份 dump 到 /tmp 供主机分析
M=/sys/kernel/debug/soundwire/master-2-0
MR="$M/qualcomm-sdw/qualcomm-registers"
SR="$M/sdw:2:0:0217:010a:00:4/registers"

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

python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t3.wav','w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
w.writeframes(b''.join(struct.pack('<hh', int(20000*math.sin(2*math.pi*440*i/48000)), int(20000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*3)))
w.close()
EOF

aplay -D hw:0,0 /tmp/t3.wav >/tmp/ap.log 2>&1 &
AP=$!
sleep 1.2
head -3 /proc/asound/card0/pcm0p/sub0/status
cp "$MR" /tmp/master_regs.txt 2>/dev/null && echo "master dumped $(wc -l < /tmp/master_regs.txt)"
cp "$SR" /tmp/slave_regs.txt 2>/dev/null && echo "slave dumped $(wc -l < /tmp/slave_regs.txt)"
wait $AP
echo "=== aplay ==="; cat /tmp/ap.log
echo "=== dmesg tail ==="; dmesg | tail -5
