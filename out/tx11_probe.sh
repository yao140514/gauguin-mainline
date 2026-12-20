#!/bin/sh
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Volume' 10 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
SL="/sys/kernel/debug/soundwire/master-3-0/sdw:3:0:0217:010a:00:3/registers"
head -5 "$SL" 2>&1
cat "$SL" > /tmp/slv_idle.txt 2>/dev/null; wc -l /tmp/slv_idle.txt
( timeout 10 arecord -D plughw:0,0 -f S16_LE -r 48000 -c 1 -d 4 /tmp/rec9.wav >/tmp/arec9.log 2>&1; echo "rc=$?" >/tmp/arec9.rc ) &
sleep 0.12
cat "$SL" > /tmp/slv_during.txt 2>/dev/null; wc -l /tmp/slv_during.txt
wait
echo "=== rc ==="; cat /tmp/arec9.rc 2>/dev/null; tail -1 /tmp/arec9.log
echo "=== diff slave idle vs during ==="
diff /tmp/slv_idle.txt /tmp/slv_during.txt | head -60
echo "=== slave during head 20 ==="
head -20 /tmp/slv_during.txt
amixer -c 0 cset name='ADC2 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 >/dev/null 2>&1
echo TX11_DONE
