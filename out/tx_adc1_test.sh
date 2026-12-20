#!/bin/sh
for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do
		kill -STOP "$p" 2>/dev/null
	done
done

dmesg -C >/dev/null 2>&1 || true

amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null
amixer -c 0 cset name='ADC2_MIXER Switch' 0 >/dev/null
amixer -c 0 cset name='ADC2 Switch' 0 >/dev/null
amixer -c 0 cset name='ADC3_MIXER Switch' 0 >/dev/null
amixer -c 0 cset name='ADC3 Switch' 0 >/dev/null

# 改用 ADC1（AMIC1 / MIC BIAS1 / TX SWR_ADC0）
amixer -c 0 cset name='ADC1_MIXER Switch' 1 >/dev/null
amixer -c 0 cset name='ADC1 Switch' 1 >/dev/null
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null
amixer -c 0 cset name='TX SMIC MUX1' 'ADC0' >/dev/null
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null

echo "=== controls check ==="
amixer -c 0 cget name='ADC1 Switch' 2>&1 | tail -2
amixer -c 0 cget name='ADC1_MIXER Switch' 2>&1 | tail -2
amixer -c 0 cget name='TX SMIC MUX1' 2>&1 | tail -2

echo "=== arecord 1ch (ADC1) ==="
arecord -D hw:0,0 -f S16_LE -r 48000 -c 1 --buffer-size=48000 -d 1 /tmp/rec_a1.wav
echo "rc=$?"
python3 - <<'PY'
import wave, struct
try:
    w = wave.open('/tmp/rec_a1.wav')
    n = w.getnframes()
    data = w.readframes(n)
    vals = struct.unpack('<%dh' % (len(data)//2), data) if data else ()
    print('frames', n, 'bytes', len(data), 'peak', max(vals) if vals else None,
          'min', min(vals) if vals else None, 'nonzero', any(vals))
except Exception as e:
    print('ERR', e)
PY
echo "=== dmesg key ==="
dmesg | grep -E 'Q6EV|Q6RT|Q6TRIG|Q6DMA|Q6PREP|SWRPE|TXMDEC|WCDFX|SWRCMP|clash|error|fail' | head -40

for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do
		kill -CONT "$p" 2>/dev/null
	done
done
echo DONE
