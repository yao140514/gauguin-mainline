#!/bin/sh
# 播放中抓 SWR master port1/2 两个 bank 的全部寄存器
for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -STOP "$p" 2>/dev/null; done
done

amixer -c 0 cset name='RX HPH Mode' 'CLS_H_LOHIFI' >/dev/null
amixer -c 0 cset name='RX_HPH PWR Mode' 'LOHIFI' >/dev/null
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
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

rm -f /tmp/hc.wav
python3 - <<'PY'
import wave, struct, math
w = wave.open('/tmp/hc.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*5):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PY

aplay -D hw:0,0 /tmp/hc.wav >/tmp/aphc.log 2>&1 &
P=$!
sleep 2
M=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
echo "=== port1 bank0 (0x1124..0x113c) ==="
grep -E "^0x11(24|28|2c|30|34|38|3c):" $M
echo "=== port1 bank1 (0x1164..0x117c) ==="
grep -E "^0x11(64|68|6c|70|74|78|7c):" $M
echo "=== port2 bank0 ==="
grep -E "^0x12(24|28|2c|30|34|38|3c):" $M
echo "=== port2 bank1 ==="
grep -E "^0x12(64|68|6c|70|74|78|7c):" $M
echo "=== frame/bus ==="
grep -E "^0x(101c|1044|105c|1090|10a0|10a4):" $M
wait $P

for c in wireplumber pipewire pipewire-pulse; do
  for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo HCTRL_CHECK_DONE
