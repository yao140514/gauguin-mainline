#!/bin/sh
# #148 (TX routing 修复) 麦克风验证
echo "=== uname ==="; uname -a
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== wdt-feed unit ==="; grep ExecStart /etc/systemd/system/wdt-feed.service; dmesg | grep -c "watchdog did not stop"
echo "=== mixer pre ==="; amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' 2>&1 | grep values
echo "=== setup TX mixers ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Volume' 10 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
( timeout 8 arecord -D plughw:0,0 -f S16_LE -r 48000 -c 1 -d 4 /tmp/rec6.wav >/tmp/arec6.log 2>&1; echo "rc=$?" >/tmp/arec6.rc ) &
sleep 0.30
echo "--- status @0.3"; cat /proc/asound/card0/pcm0c/sub0/status 2>/dev/null | head -3
for w in "TX_AIF1 CAP" "TX DEC1 MUX" "TX SMIC MUX1" "TX SWR_ADC2"; do printf "txm %-16s: " "$w"; head -c 42 "$CARD/3220000.txmacro/dapm/$w" 2>&1 | tr '\n' ' '; echo; done
for w in "ADC2_OUTPUT" "ADC2_MIXER" "ADC2" "MIC BIAS3" "AMIC3"; do printf "codec %-14s: " "$w"; head -c 42 "$CARD/audio-codec-0/dapm/$w" 2>&1 | tr '\n' ' '; echo; done
sleep 1
echo "--- status @1.3"; cat /proc/asound/card0/pcm0c/sub0/status 2>/dev/null | head -3
wait
echo "=== rc ==="; cat /tmp/arec6.rc 2>/dev/null; tail -3 /tmp/arec6.log
ls -la /tmp/rec6.wav
echo "=== wav stats ==="
python3 - <<'EOF'
import wave, array
try:
    w = wave.open('/tmp/rec6.wav','rb')
    n = w.getnframes(); data = w.readframes(n)
    if n:
        a = array.array('h'); a.frombytes(data[:len(data)//2*2])
        print("frames", n, "min", min(a), "max", max(a), "first10", list(a[:10]))
    else:
        print("no frames")
except Exception as e:
    print("err", e)
EOF
echo "=== dmesg tail 25 ==="; dmesg | tail -25
amixer -c 0 cset name='ADC2 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 >/dev/null 2>&1
echo TX6_DONE
