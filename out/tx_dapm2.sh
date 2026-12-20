#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== modem summary ==="
mmcli -m 0 2>&1 | sed -n '1,35p'
echo "=== dapm file sample ==="
head -25 "$CARD/3220000.txmacro/dapm"
echo "--- codec sample"
head -15 "$CARD/audio-codec-0/dapm"
echo "=== set TX-only ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
N=$(dmesg | wc -l)
echo "=== arecord big periods bg ==="
( timeout 6 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 --period-size=4800 --buffer-size=19200 -t 4 /tmp/rec_d2.wav >/tmp/arec_d2.log 2>&1 ) &
sleep 0.15
echo "--- pcm status at 0.15s"
cat /proc/asound/card0/pcm0c/sub0/status 2>&1 | head -12
echo "--- txmacro dapm TX/ADC/SWR lines"
grep -iE 'TX|ADC|SWR|On|Off' "$CARD/3220000.txmacro/dapm" | grep -iE 'TX|ADC|SWR' | head -60
echo "--- codec dapm TX lines"
grep -iE 'ADC|AMIC|MIC BIAS|WCD' "$CARD/audio-codec-0/dapm" | head -50
echo "--- routing dapm lines"
grep -iE 'TX_CODEC|MM_UL|MultiMedia1' "$CARD/3000000.remoteproc:glink-edge:apr:service@8:routing/dapm" | head -30
echo "--- afe-dai dapm lines"
grep -iE 'TX_CODEC_DMA_TX_3' "$CARD/3000000.remoteproc:glink-edge:apr:service@4:dais/dapm" | head -20
sleep 0.1
wait
cat /tmp/arec_d2.log
M=$(dmesg | wc -l); echo "N=$N M=$M"
[ "$M" -gt "$N" ] && dmesg | tail -n +$((N+1)) | tail -40
echo "=== swr2 logs tail ==="
dmesg | grep '3230000.soundwire' | tail -10
