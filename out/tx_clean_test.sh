#!/bin/sh
# 暂停 pipewire/wireplumber，避免周期性探测录音干扰测试
for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do
		kill -STOP "$p" 2>/dev/null && echo "STOPPED $c $p"
	done
done

dmesg -C >/dev/null 2>&1 || true

amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null
amixer -c 0 cset name='ADC3_MIXER Switch' 1 >/dev/null
amixer -c 0 cset name='ADC3 Switch' 1 >/dev/null
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null

echo "=== arecord 2ch (ADC2+ADC3) ==="
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=96000 -d 1 /tmp/rec_w.wav
echo "rc=$?"

python3 - <<'PY'
import wave, struct
try:
    w = wave.open('/tmp/rec_w.wav')
    n = w.getnframes()
    data = w.readframes(n)
    vals = struct.unpack('<%dh' % (len(data)//2), data) if data else ()
    print('frames', n, 'bytes', len(data), 'peak', max(vals) if vals else None,
          'min', min(vals) if vals else None, 'nonzero', any(vals))
except Exception as e:
    print('ERR', e)
PY

echo "=== dmesg ==="
dmesg | grep -vE 'novatek|ath10k' | head -40

# 恢复
for c in wireplumber pipewire pipewire-pulse; do
	for p in $(pgrep -x "$c" 2>/dev/null); do
		kill -CONT "$p" 2>/dev/null && echo "CONT $c $p"
	done
done
echo DONE
