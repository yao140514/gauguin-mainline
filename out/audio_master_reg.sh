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

aplay -D hw:0,0 /tmp/t6.wav >/dev/null 2>&1 &
AP=$!
sleep 2
M=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
echo "=== master 播放中 0x11xx (port1) ==="
grep -E "0x11[0-9a-f][0-9a-f]:" "$M"
echo
echo "=== master 播放中 0x12xx (port2) ==="
grep -E "0x12[0-9a-f][0-9a-f]:" "$M"
echo
echo "=== master 播放中 0x1000-0x1040 (全局/帧) ==="
grep -E "0x10[0-4][0-9a-f]:" "$M"
wait $AP
