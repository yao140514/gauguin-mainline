#!/bin/bash
# 修复 ch_mask 后：播放中抓 SWR / 时钟 / dmesg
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
w = wave.open('/tmp/t5.wav','w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
w.writeframes(b''.join(struct.pack('<hh', int(20000*math.sin(2*math.pi*440*i/48000)), int(20000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*5)))
w.close()
EOF

dmesg -c > /tmp/dmesg_before.txt 2>/dev/null || true
aplay -D hw:0,0 /tmp/t5.wav >/tmp/ap5.log 2>&1 &
AP=$!
sleep 1.5
echo "=== pcm status ==="
head -3 /proc/asound/card0/pcm0p/sub0/status
echo "=== master port1 ctrl (0x1124 bank0 / 0x1164 bank1) ==="
grep -iE "^(0x)?1(124|164):" "$MR"
echo "=== slave DP1 ==="
sed -n '/^DP1$/,/^DP2$/p' "$SR"
echo "=== clk rx_mclk / lpass ==="
cat /sys/kernel/debug/clk/clk_summary 2>/dev/null | grep -iE "rx_mclk|rx_macro|mclk" | head -12
echo "=== dmesg during play ==="
dmesg | tail -15
wait $AP
echo "=== aplay ==="
cat /tmp/ap5.log
