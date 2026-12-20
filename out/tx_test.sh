#!/bin/sh
LOG=/tmp/tx.log
: > $LOG

echo "=== controls ===" >> $LOG
amixer -c 0 scontrols 2>&1 | grep -iE 'ADC2|TX DEC1|TX SMIC|TX_AIF1|MultiMedia1 Mixer' >> $LOG 2>&1

echo "=== set tx path ===" >> $LOG
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >> $LOG 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >> $LOG 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >> $LOG 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >> $LOG 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >> $LOG 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >> $LOG 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >> $LOG 2>&1

echo "=== arecord ===" >> $LOG
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --buffer-size=192000 -d 3 /tmp/rec.wav >> $LOG 2>&1
echo "arecord rc=$?" >> $LOG
ls -l /tmp/rec.wav >> $LOG 2>&1

cat > /tmp/chkrec.py <<'PYEOF'
import wave, struct
try:
    w = wave.open('/tmp/rec.wav')
    print('frames', w.getnframes(), 'rate', w.getframerate(), 'ch', w.getnchannels())
    n = min(w.getnframes(), w.getframerate() * 2)
    data = w.readframes(n)
    vals = struct.unpack('<%dh' % (len(data) // 2), data)
    print('samples', len(vals), 'peak', max(vals) if vals else None, 'min', min(vals) if vals else None,
          'nonzero', any(vals))
except Exception as e:
    print('ERR', e)
PYEOF
python3 /tmp/chkrec.py >> $LOG 2>&1

echo "=== dmesg tail ===" >> $LOG
dmesg | tail -30 >> $LOG 2>&1

echo DONE >> $LOG
cat $LOG
