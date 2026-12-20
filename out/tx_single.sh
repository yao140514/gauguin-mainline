#!/bin/sh
echo "=== ADC3 state before ==="
amixer -c 0 cget name='ADC3 Switch'
amixer -c 0 cget name='ADC3_MIXER Switch'

dmesg -C >/dev/null 2>&1 || true

amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0
amixer -c 0 cset name='ADC3 Switch' 0
amixer -c 0 cset name='ADC3_MIXER Switch' 0
amixer -c 0 cset name='ADC2 MUX' 'INP3'
amixer -c 0 cset name='ADC2_MIXER Switch' 1
amixer -c 0 cset name='ADC2 Switch' 1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC'
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2'
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1

echo "=== arecord mono ==="
arecord -D hw:0,0 -f S16_LE -r 48000 -c 1 --buffer-size=96000 -d 2 /tmp/rec_s.wav
echo "rc=$?"
ls -l /tmp/rec_s.wav 2>&1
python3 - <<'PY'
import wave, struct
try:
    w = wave.open('/tmp/rec_s.wav')
    print('frames', w.getnframes(), 'rate', w.getframerate(), 'ch', w.getnchannels())
    n = min(w.getnframes(), w.getframerate()*2)
    data = w.readframes(n)
    vals = struct.unpack('<%dh' % (len(data)//2), data) if data else ()
    print('samples', len(vals), 'peak', max(vals) if vals else None, 'min', min(vals) if vals else None, 'nonzero', any(vals))
except Exception as e:
    print('ERR', e)
PY

echo "=== dmesg ==="
dmesg | tail -60
echo DONE
