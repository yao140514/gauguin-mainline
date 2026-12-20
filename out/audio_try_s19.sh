#!/bin/bash
# 试验：最大音量 + HPH mode 切换，播 5s
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX_EAR Mode Switch' 1 >/dev/null
amixer -c 0 cset name='RDAC3_MUX' 'RX1' >/dev/null
amixer -c 0 cset name='EAR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='EAR_PA Volume' 0 >/dev/null
amixer -c 0 cset name='RX_RX0 Digital Volume' 124 >/dev/null
amixer -c 0 cset name='RX_RX0 Mix Digital Volume' 124 >/dev/null
amixer -c 0 cset name='RX HPH Mode' 'CLS_H_HIFI' >/dev/null
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null
echo "mode=$(amixer -c 0 cget name='RX HPH Mode' | grep values=)"
aplay -D hw:0,0 /tmp/t5.wav 2>&1 | tail -1
