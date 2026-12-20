#!/bin/bash
echo "=== power supplies ==="
ls /sys/class/power_supply/ 2>/dev/null
for s in /sys/class/power_supply/*; do
  n=$(basename "$s")
  [ -f "$s/current_now" ] && echo "$n current_now=$(cat "$s/current_now" 2>/dev/null) uA"
  [ -f "$s/online" ] && echo "$n online=$(cat "$s/online" 2>/dev/null)"
done
# 复用现有 mixer 状态（verify 已设好）确认关键路由
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX_EAR Mode Switch' 1 >/dev/null
amixer -c 0 cset name='RDAC3_MUX' 'RX1' >/dev/null
amixer -c 0 cset name='EAR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='EAR_PA Volume' 0 >/dev/null
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null

echo "=== idle reading ==="
for i in 1 2 3; do cat /sys/class/power_supply/*/current_now 2>/dev/null | tr '\n' ' '; echo; sleep 0.5; done

echo "=== play 6s, sample current ==="
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t6.wav','w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
w.writeframes(b''.join(struct.pack('<hh', int(20000*math.sin(2*math.pi*440*i/48000)), int(20000*math.sin(2*math.pi*440*i/48000))) for i in range(48000*6)))
w.close()
EOF
aplay -D hw:0,0 /tmp/t6.wav >/dev/null 2>&1 &
AP=$!
for i in 1 2 3 4 5; do sleep 0.8; cat /sys/class/power_supply/*/current_now 2>/dev/null | tr '\n' ' '; echo; done
wait $AP
echo "=== after play ==="
for i in 1 2 3; do cat /sys/class/power_supply/*/current_now 2>/dev/null | tr '\n' ' '; echo; sleep 0.5; done
