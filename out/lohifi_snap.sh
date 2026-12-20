#!/bin/sh
# 播放全程采样 class-H 寄存器变化 + DAPM 状态（#142）
for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -STOP "$p" 2>/dev/null; done
done

REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers

amixer -c 0 cset name='RX HPH Mode' 'CLS_H_LOHIFI' >/dev/null
amixer -c 0 cset name='RX_HPH PWR Mode' 'LOHIFI' >/dev/null
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX_COMP1 Switch' 0 >/dev/null
amixer -c 0 cset name='RX_COMP2 Switch' 0 >/dev/null
amixer -c 0 cset name='HPHL_COMP Switch' 0 >/dev/null
amixer -c 0 cset name='HPHR_COMP Switch' 0 >/dev/null
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Volume' 0 >/dev/null
amixer -c 0 cset name='HPHR Volume' 0 >/dev/null
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX1 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null

rm -f /tmp/lo3.wav
python3 - <<'PY'
import wave, struct, math
w = wave.open('/tmp/lo3.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*8):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PY

echo "=== pre-play regs ==="
grep -E '^(3008|3009|3098|3099|30af|3133|3138|30bf|30d1):' $REG | tr '\n' ' '; echo

echo "=== play 8s + sample every 0.2s ==="
aplay -D hw:0,0 /tmp/lo3.wav >/tmp/ap3.log 2>&1 &
P=$!
for i in $(seq 1 45); do
  v=$(grep -E '^(3008|3009|3098|3099|30af|3133|3138):' $REG | awk '{printf "%s=%s ", $1, $2}')
  st=$(grep -E '^state' /proc/asound/card0/pcm0p/sub0/status | awk '{print $2}')
  echo "i=$i [$st] $v"
  sleep 0.2
done
wait $P
echo "=== play log ==="
cat /tmp/ap3.log

echo "=== post-play regs (2s later) ==="
sleep 2
grep -E '^(3008|3009|3098|3099|30af|3133|3138):' $REG | tr '\n' ' '; echo

echo "=== asoc dir ==="
find /sys/kernel/debug/asoc -maxdepth 1 -type d 2>/dev/null
echo "=== dmesg audio last ==="
dmesg | grep -iE 'WCDHWP|Q6EV|clash|underflow' | tail -5

for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo LOHIFI_SNAP_DONE
