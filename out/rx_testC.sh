#!/bin/sh
for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do kill -STOP "$p" 2>/dev/null; done
done

dmesg -C >/dev/null 2>&1
REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers

amixer -c 0 cset name='RX HPH Mode' 'CLS_H_NORMAL' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'NORMAL_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX INT1 DEM MUX' 'NORMAL_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1' >/dev/null
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Volume' 0 >/dev/null
amixer -c 0 cset name='HPHR Volume' 0 >/dev/null
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX1 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null

python3 - <<'PY'
import wave, struct, math
w = wave.open('/tmp/t10.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*10):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PY

echo "=== aplay start $(date +%T) ==="
aplay -D hw:0,0 /tmp/t10.wav >/tmp/apC.log 2>&1 &
P=$!
sleep 3
echo "=== status ==="
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status
echo "=== regs ==="
grep -E '^(3008|3009|30d3|30d6|3465|3466|346f|3408|3409):' $REG
echo "=== apC.log (3s) ==="
cat /tmp/apC.log
wait $P
echo "=== apC.log (end) ==="
cat /tmp/apC.log
echo "=== dmesg ==="
dmesg | grep -vE 'Q6EV op=0x1009' | tail -45
echo "Q6EV_1009_count=$(dmesg | grep -c 'op=0x1009')"

for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo DONE
