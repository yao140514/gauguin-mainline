#!/bin/sh
for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do kill -STOP "$p" 2>/dev/null; done
done

REG=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers

# B 组合：不启用 CLS_H_ULP/CLSH_DSM_OUT，改走 NORMAL_DSM_OUT + CLS_H_NORMAL
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_NORMAL'
amixer -c 0 cset name='RX INT0 DEM MUX' 'NORMAL_DSM_OUT'
amixer -c 0 cset name='RX INT1 DEM MUX' 'NORMAL_DSM_OUT'
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB'
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB'
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0'
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1'
amixer -c 0 cset name='HPHL_RDAC Switch' 1
amixer -c 0 cset name='HPHR_RDAC Switch' 1
amixer -c 0 cset name='HPHL Switch' 1
amixer -c 0 cset name='HPHR Switch' 1
amixer -c 0 cset name='HPHL Volume' 0
amixer -c 0 cset name='HPHR Volume' 0
amixer -c 0 cset name='RX_RX0 Digital Volume' 84
amixer -c 0 cset name='RX_RX1 Digital Volume' 84
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1

if [ ! -f /tmp/hp.wav ]; then
python3 - <<'PY'
import wave, struct, math
w = wave.open('/tmp/hp.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*12):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PY
fi

aplay -D hw:0,0 /tmp/hp.wav >/tmp/apB.log 2>&1 &
P=$!
sleep 3
echo "=== play key regs ==="
grep -E '^(3008|3009|30d3|30d6|3465|3466|346f|3408|3409):' $REG
echo "=== status ==="
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status
wait $P
echo "=== dmesg ==="
dmesg | grep -iE 'underflow|clash|parity|fail|error' | tail -8

for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do kill -CONT "$p" 2>/dev/null; done
done
echo DONE
