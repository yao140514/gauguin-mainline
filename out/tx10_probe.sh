#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Volume' 10 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
# capture swr2 snapshot before play
cat /sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers > /tmp/swr2_regs_idle.txt 2>/dev/null
wc -l /tmp/swr2_regs_idle.txt
( timeout 10 arecord -D plughw:0,0 -f S16_LE -r 48000 -c 1 -d 4 /tmp/rec8.wav >/tmp/arec8.log 2>&1; echo "rc=$?" >/tmp/arec8.rc ) &
sleep 0.12
echo "--- status @0.12:"; cat /proc/asound/card0/pcm0c/sub0/status 2>/dev/null | head -3
for w in "TX_AIF1 CAP" "TX_SWR_CLK" "TX_MCLK" "TX_AIF1_CAP Mixer"; do printf "txm %-18s: " "$w"; head -c 44 "$CARD/3220000.txmacro/dapm/$w" 2>&1 | tr '\n' ' '; echo; done
cat /sys/kernel/debug/soundwire/master-3-0/qualcomm-sdw/qualcomm-registers > /tmp/swr2_regs_during.txt 2>/dev/null
wc -l /tmp/swr2_regs_during.txt
wait
echo "=== rc ==="; cat /tmp/arec8.rc 2>/dev/null; tail -2 /tmp/arec8.log
echo "=== diff idle vs during (changed regs) ==="
diff /tmp/swr2_regs_idle.txt /tmp/swr2_regs_during.txt | head -40
echo "=== during regs of interest ==="
grep -nE "^(0x)?0*(000|004|014|200|210|1224|1228|1230|1264|1268|1270) " /tmp/swr2_regs_during.txt | head -20
amixer -c 0 cset name='ADC2 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 >/dev/null 2>&1
echo TX10_DONE
