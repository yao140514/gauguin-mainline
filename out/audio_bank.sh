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
S=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
echo "=== master FRAME_CTRL bank0(0x101c) / bank1(0x105c) ==="
grep -E "0x101c:|0x105c:" "$M"
echo "=== master 状态/中断 0x1040-0x104c ==="
grep -E "0x104[0-9a-f]:" "$M"
echo
echo "=== slave DP1 bank0/bank1 全段 ==="
awk '$1>=288 && $1<=320' "$S" | head -40
echo "--- 原始 0x120-0x13f ---"
grep -E "^ *(12[0-9a-f]|13[0-9a-f])	" "$S"
wait $AP
