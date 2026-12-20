#!/bin/sh
# 麦克风 TX 现状探测（#147，#145-147 未改 TX 相关）
echo "=== uname ==="; uname -a
echo "=== controls TX ==="; amixer -c 0 controls 2>/dev/null | grep -E "TX_CODEC_DMA_TX_3|ADC2|MIC BIAS|TX SWR" | head -20
echo "=== capture devices ==="; arecord -l 2>&1 | head -12
echo "=== record try ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 2>&1 | tail -1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 2>&1 | tail -1
timeout 8 arecord -D plughw:0,0 -f S16_LE -r 48000 -c 1 -d 3 /tmp/rec1.wav >/tmp/arec.log 2>&1
echo "arecord rc=$?"
tail -5 /tmp/arec.log
ls -la /tmp/rec1.wav 2>&1
echo "=== dmesg tail ==="; dmesg | tail -25
echo "=== reset mixers ==="
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 2>&1 | tail -1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 2>&1 | tail -1
echo TX1_DONE
