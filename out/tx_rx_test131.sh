#!/bin/sh
for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do
		kill -STOP "$p" 2>/dev/null
	done
done

# ================= RX playback =================
dmesg -C >/dev/null 2>&1 || true

cat > /tmp/gw131.py <<'PYEOF'
import wave, struct, math
w = wave.open('/tmp/tone131.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
fr=bytearray()
for i in range(48000*6):
    v=int(14000*math.sin(2*math.pi*440*i/48000)); fr+=struct.pack('<hh',v,v)
w.writeframes(bytes(fr)); w.close()
PYEOF
python3 /tmp/gw131.py

amixer -c 0 cset name='RX HPH Mode' 'CLS_H_ULP' >/dev/null 2>&1
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null 2>&1
amixer -c 0 cset name='RX_MACRO RX1 MUX' 'AIF1_PB' >/dev/null 2>&1
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null 2>&1
amixer -c 0 cset name='RX INT1_1 MIX1 INP0' 'RX1' >/dev/null 2>&1
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null 2>&1
amixer -c 0 cset name='RX INT1 DEM MUX' 'CLSH_DSM_OUT' >/dev/null 2>&1
amixer -c 0 cset name='RX_COMP1 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='RX_COMP2 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='HPHL_COMP Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='HPHR_COMP Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='HPHL_RDAC Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHR_RDAC Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHR Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='HPHL Volume' 0 >/dev/null 2>&1
amixer -c 0 cset name='HPHR Volume' 0 >/dev/null 2>&1
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >/dev/null 2>&1
amixer -c 0 cset name='RX_RX1 Digital Volume' 84 >/dev/null 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null 2>&1

echo "=== RX: aplay start ==="
aplay -D hw:0,0 /tmp/tone131.wav >/tmp/aplay131.log 2>&1 &
AP=$!
sleep 3
echo "=== RX pcm status during play ==="
grep -E 'state|hw_ptr' /proc/asound/card0/pcm0p/sub0/status 2>/dev/null
echo "=== RX codec regs ==="
R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
for a in 3008 3009 30d3 30d6 344e 3465 3466; do grep -i "^$a:" "$R"; done
echo "=== RX master swr1 port1 (0x1124) ==="
grep -E '^(0x1124|0x1164):' /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
sleep 4
wait $AP
echo "=== RX aplay log ==="
cat /tmp/aplay131.log
echo "=== RX dmesg key ==="
dmesg | grep -E 'Q6EV|Q6RT|Q6TRIG|Q6DMA|Q6PREP|SWRPE|Q6RT|clash|error|fail' | head -30

# ================= TX capture =================
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
dmesg -C >/dev/null 2>&1 || true
amixer -c 0 cset name='ADC3_MIXER Switch' 1 >/dev/null
amixer -c 0 cset name='ADC3 Switch' 1 >/dev/null
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null
amixer -c 0 cset name='TX SMIC MUX1' 'ADC1' >/dev/null
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null

echo "=== TX: arecord 2ch ==="
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=96000 -d 1 /tmp/rec131.wav
echo "rc=$?"
python3 - <<'PY'
import wave, struct
try:
    w = wave.open('/tmp/rec131.wav')
    n = w.getnframes()
    data = w.readframes(n)
    vals = struct.unpack('<%dh' % (len(data)//2), data) if data else ()
    print('frames', n, 'bytes', len(data), 'peak', max(vals) if vals else None,
          'min', min(vals) if vals else None, 'nonzero', any(vals))
except Exception as e:
    print('ERR', e)
PY
echo "=== TX dmesg key ==="
dmesg | grep -E 'Q6EV|Q6RT|Q6TRIG|Q6DMA|Q6PREP|SWRPE|TXMDEC|WCDFX|clash|error|fail' | head -45

for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do
		kill -CONT "$p" 2>/dev/null
	done
done
echo DONE
