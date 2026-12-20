#!/bin/sh
C="amixer -c 0 cset name"
$C='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
$C='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
$C='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
$C='RX_EAR Mode Switch' 1 >/dev/null
$C='RDAC3_MUX' 'RX1' >/dev/null
$C='EAR_RDAC Switch' 1 >/dev/null
$C='CLSH PA Switch' 1 >/dev/null
$C='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null

echo "=== 播放前中断 ==="
grep -iE "soundwire|swr|wcd" /proc/interrupts
aplay -D hw:0,0 /tmp/t6.wav >/dev/null 2>&1 &
AP=$!
sleep 3
echo
echo "=== 播放中中断 ==="
grep -iE "soundwire|swr|wcd" /proc/interrupts
wait $AP
