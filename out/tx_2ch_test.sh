#!/bin/sh
dmesg -C >/dev/null 2>&1 || true

amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0
amixer -c 0 cset name='ADC3_MIXER Switch' 0
amixer -c 0 cset name='ADC3 Switch' 0
amixer -c 0 cset name='ADC2 MUX' 'INP3'
amixer -c 0 cset name='ADC2_MIXER Switch' 1
amixer -c 0 cset name='ADC2 Switch' 1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC'
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2'
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1

echo "=== TEST A: 1ch (ADC2 only) ==="
arecord -D hw:0,0 -f S16_LE -r 48000 -c 1 --buffer-size=32000 -d 1 /tmp/rec_a.wav
echo "rcA=$?"

# 打开 ADC3（第二通道）
amixer -c 0 cset name='ADC3_MIXER Switch' 1
amixer -c 0 cset name='ADC3 Switch' 1

echo "=== TEST B: 2ch (ADC2+ADC3) ==="
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=64000 -d 1 /tmp/rec_b.wav
echo "rcB=$?"

python3 - <<'PY'
import wave, struct
for f in ('/tmp/rec_a.wav', '/tmp/rec_b.wav'):
    try:
        w = wave.open(f)
        n = w.getnframes()
        data = w.readframes(n)
        vals = struct.unpack('<%dh' % (len(data)//2), data) if data else ()
        print(f, 'frames', n, 'size', len(data), 'peak', max(vals) if vals else None, 'nonzero', any(vals))
    except Exception as e:
        print(f, 'ERR', e)
PY

echo "=== master port3 regs ==="
grep -E '^0x1(3|4)2[0-9a-f]:' /sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers
echo "=== slave DP2 regs ==="
sed -n '/^DP2$/,/^DP3$/p' /sys/kernel/debug/soundwire/master-3-0/sdw:3:0:0217:010a:00:3/registers | grep -E '^(220|222|224|226|230|232|234|236)[[:space:]]'
echo "=== full dmesg ==="
dmesg
echo DONE
